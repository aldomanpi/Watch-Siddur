#!/usr/bin/env python3
"""Generate on-demand JSON prayer resources from the PUA-encoded MonkeyC source.

This evaluates the small, regular subset of MonkeyC used in source/*.mc prayer
files (string literals, `+` concatenation, `var`/`+=`, `pages.add(...)`,
`return`, and if/else-if/else over `nusach == NUSACH_*`) and emits one JSON
array of pages per nusach.  String-literal bytes are copied verbatim, so the
Hebrew PUA content is preserved exactly.

Usage:
    python3 tools/gen_prayer_json.py source/BirchatHamazon.mc BirchatHamazon \
        resources/jsonData/birchas_hamazon.json
"""
import json
import re
import sys

NUSACH = {"NUSACH_ASHKENAZ": 0, "NUSACH_SEFARD": 1, "NUSACH_MIZRACH": 2}


def strip_comments(text):
    """Remove // line comments that are outside string literals."""
    out = []
    i, n, in_str = 0, len(text), False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1]); i += 2; continue
            if c == '"':
                in_str = False
            i += 1
        else:
            if c == '"':
                in_str = True; out.append(c); i += 1
            elif c == "/" and i + 1 < n and text[i + 1] == "/":
                while i < n and text[i] != "\n":
                    i += 1
            else:
                out.append(c); i += 1
    return "".join(out)


def extract_functions(text):
    """Return {name: body} for every (private) static function."""
    funcs = {}
    for m in re.finditer(r"(?:private\s+)?static\s+function\s+(\w+)\s*\([^)]*\)[^\{]*\{", text):
        name = m.group(1)
        i = m.end()  # just after the opening brace
        depth, start = 1, i
        while i < len(text) and depth:
            if text[i] == "{":
                depth += 1
            elif text[i] == "}":
                depth -= 1
            i += 1
        funcs[name] = text[start:i - 1]
    return funcs


def unescape(literal):
    """literal includes surrounding quotes; decode MonkeyC escapes only."""
    s = literal[1:-1]
    out, i, n = [], 0, len(s)
    table = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}
    while i < n:
        c = s[i]
        if c == "\\" and i + 1 < n:
            out.append(table.get(s[i + 1], s[i + 1])); i += 2
        else:
            out.append(c); i += 1
    return "".join(out)


def split_top(expr, sep):
    """Split on `sep` chars that are outside string literals."""
    parts, buf, i, n, in_str = [], [], 0, len(expr), False
    while i < n:
        c = expr[i]
        if in_str:
            buf.append(c)
            if c == "\\" and i + 1 < n:
                buf.append(expr[i + 1]); i += 2; continue
            if c == '"':
                in_str = False
            i += 1
        else:
            if c == '"':
                in_str = True; buf.append(c); i += 1
            elif expr.startswith(sep, i):
                parts.append("".join(buf)); buf = []; i += len(sep)
            else:
                buf.append(c); i += 1
    parts.append("".join(buf))
    return parts


def eval_term(term, funcs, nusach, env):
    term = term.strip()
    if term.startswith("["):  # `[]` or `[] as Array<String>`
        return []
    if term.startswith('"'):
        return unescape(term)
    call = re.match(r"(\w+)\s*\(\s*nusach\s*\)$", term)
    if call:
        return eval_function(call.group(1), funcs, nusach)
    if re.match(r"\w+$", term) and term in env:  # local variable reference
        return env[term]
    raise ValueError(f"unsupported term: {term!r}")


def eval_expr(expr, funcs, nusach, env):
    terms = [t for t in split_top(expr, "+") if t.strip()]
    values = [eval_term(t, funcs, nusach, env) for t in terms]
    if len(values) == 1:
        return values[0]  # may be a list (e.g. `return pages`) or a string
    return "".join(values)


def eval_cond(cond, nusach):
    for clause in split_top(cond, "||"):
        m = re.search(r"nusach\s*==\s*(NUSACH_\w+)", clause)
        if m and NUSACH[m.group(1)] == nusach:
            return True
    return False


def statements(body):
    """Yield ('if', cond, block, rest_handled) or ('stmt', text). Sequential."""
    i, n = 0, len(body)
    while i < n:
        while i < n and body[i] in " \t\r\n":
            i += 1
        if i >= n:
            break
        if body.startswith("if", i) and re.match(r"if\s*\(", body[i:]):
            chain, i = parse_if_chain(body, i)
            yield ("if", chain)
        else:
            j, in_str = i, False
            while j < n:
                c = body[j]
                if in_str:
                    if c == "\\":
                        j += 2; continue
                    if c == '"':
                        in_str = False
                elif c == '"':
                    in_str = True
                elif c == ";":
                    break
                j += 1
            yield ("stmt", body[i:j])
            i = j + 1


def parse_if_chain(body, i):
    """Parse if/else-if/else starting at i; return (list_of_(cond,block)), end_idx).
    A trailing else has cond None."""
    chain = []
    n = len(body)
    while True:
        lp = body.index("(", i)
        depth, k = 1, lp + 1
        while k < n and depth:
            if body[k] == "(":
                depth += 1
            elif body[k] == ")":
                depth -= 1
            k += 1
        cond = body[lp + 1:k - 1]
        ob = body.index("{", k)
        depth, b = 1, ob + 1
        while b < n and depth:
            if body[b] == "{":
                depth += 1
            elif body[b] == "}":
                depth -= 1
            b += 1
        block = body[ob + 1:b - 1]
        chain.append((cond, block))
        rest = body[b:]
        m = re.match(r"\s*else\s+if\s*\(", rest)
        if m:
            i = b + rest.index("if")
            continue
        m = re.match(r"\s*else\s*\{", rest)
        if m:
            ob2 = b + rest.index("{")
            depth, b2 = 1, ob2 + 1
            while b2 < n and depth:
                if body[b2] == "{":
                    depth += 1
                elif body[b2] == "}":
                    depth -= 1
                b2 += 1
            chain.append((None, body[ob2 + 1:b2 - 1]))
            return chain, b2
        return chain, b


_RETURN = object()


def exec_block(body, funcs, nusach, env):
    for kind, payload in statements(body):
        if kind == "if":
            for cond, block in payload:
                if cond is None or eval_cond(cond, nusach):
                    r = exec_block(block, funcs, nusach, env)
                    if r is not None:
                        return r
                    break
            continue
        stmt = payload.strip()
        if stmt.startswith("return"):
            return (eval_expr(stmt[len("return"):], funcs, nusach, env),)
        m = re.match(r"var\s+(\w+)\s*=\s*(.*)$", stmt, re.S)
        if m:
            env[m.group(1)] = eval_expr(m.group(2), funcs, nusach, env)
            continue
        m = re.match(r"(\w+)\s*\.add\s*\((.*)\)$", stmt, re.S)
        if m:
            env[m.group(1)].append(eval_expr(m.group(2), funcs, nusach, env))
            continue
        m = re.match(r"(\w+)\s*\+=\s*(.*)$", stmt, re.S)
        if m:
            env[m.group(1)] += eval_expr(m.group(2), funcs, nusach, env)
            continue
        if stmt:
            raise ValueError(f"unsupported statement: {stmt!r}")
    return None


_FUNCS = {}


def eval_function(name, funcs, nusach):
    env = {}
    r = exec_block(funcs[name], funcs, nusach, env)
    return r[0] if r else ""


def main():
    src, cls, out = sys.argv[1], sys.argv[2], sys.argv[3]
    text = strip_comments(open(src, encoding="utf-8").read())
    funcs = extract_functions(text)
    names = ["ashkenaz", "sefard", "mizrach"]
    base = out[:-5] if out.endswith(".json") else out
    for nusach in (0, 1, 2):
        env = {}
        r = exec_block(funcs["getPages"], funcs, nusach, env)
        pages = r[0]
        path = f"{base}_{names[nusach]}.json"
        with open(path, "w", encoding="utf-8") as f:
            json.dump(pages, f, ensure_ascii=False)
            f.write("\n")
        cps = {ord(c) for p in pages for c in p if c not in "\n \t"}
        bad = [hex(c) for c in cps if not (0xE000 <= c <= 0xF8FF)]
        print(f"{path}: {len(pages)} pages, {sum(len(p) for p in pages)} chars, "
              f"non-PUA glyphs: {bad if bad else 'none'}")


if __name__ == "__main__":
    main()
