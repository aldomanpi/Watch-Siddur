
"""
Generate resources/fonts/hebrew.fnt + hebrew.png from Alef-Garmin.ttf.

Strategy for nikud (vowel marks)
---------------------------------
Garmin's drawText renders each Unicode code point as a separate glyph at
successive cursor positions, so combining characters (nikud) appear as
standalone boxes next to base letters rather than overlaid on them.

Fix: every (letter + combining-marks) sequence found in the Hebrew source
text is rendered as ONE pre-composed glyph by PIL/FreeType, then mapped to
a Private Use Area code point (U+E000+).  The generated file
source/BirchatHamazon.mc has those combining sequences replaced with their
PUA counterparts, so the Garmin font just looks them up as ordinary glyphs.

RTL rendering strategy
----------------------
PUA code points have Unicode BiDi class "L" (left-to-right), so Garmin's
BiDi engine would NOT reverse them.  If the prayer text contained a mix of
real Hebrew RTL chars and PUA chars, the display would be completely wrong.

Solution: bare Hebrew letters that appear WITHOUT nikud (e.g. plain resh,
yod) are ALSO mapped to PUA code points.  After normalisation, every Hebrew
character in the prayer strings is a PUA glyph — BiDi never fires.
SiddurView.mc then manually reverses both character order within each word
and word order on each display line.

Usage:
    pip install Pillow
    python tools/gen_font.py

Outputs (committed to repo, do not edit by hand):
    resources/fonts/hebrew.fnt
    resources/fonts/hebrew.png
    source/BirchatHamazon.mc      (regenerated, PUA-normalised)
"""

import math, os, re, subprocess, unicodedata
from PIL import Image, ImageFont, ImageDraw

# ── Paths ──────────────────────────────────────────────────────────────────────
ROOT      = os.path.join(os.path.dirname(__file__), "..")
FONT_TTF  = os.path.join(ROOT, "resources", "fonts", "Alef-Garmin.ttf")
OUT_FNT   = os.path.join(ROOT, "resources", "fonts", "hebrew.fnt")
OUT_PNG   = os.path.join(ROOT, "resources", "fonts", "hebrew.png")
SRC_MC    = os.path.join(ROOT, "source", "BirchatHamazon.mc")

FONT_SIZE = 22        # px — matches prior build
PUA_START = 0xE000   # first Private Use Area code point

# ── Base character set (standalone glyphs) ─────────────────────────────────────
BASE_CHARS = (
    " !\"#$%&'()*+,-./0123456789:;<=>?@"
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`"
    "abcdefghijklmnopqrstuvwxyz{|}~"
    "אבגדהוזחטיכךלמםנןסעפףצץקרשת"
    "־׀׃׳״’"          # maqaf, paseq, sof-pasuk, geresh, gershayim, right-single-quote
)

# ── Helpers ───────────────────────────────────────────────────────────────────

def is_combining(c):
    return unicodedata.combining(c) > 0

def extract_combining_seqs(text):
    """Return every unique (base_char, *combining_marks) tuple in text."""
    seqs = set()
    i = 0
    while i < len(text):
        ch = text[i]
        if not is_combining(ch):
            seq = [ch]
            j = i + 1
            while j < len(text) and is_combining(text[j]):
                seq.append(text[j])
                j += 1
            if len(seq) > 1:
                seqs.add(tuple(seq))
        i += 1
    return seqs

def render_glyph(text, font, padding=3, base=0):
    """
    Render a string (may include combining chars) to a white-on-transparent
    RGBA tile.  Returns (image, xoffset, yoffset, xadvance).

    yoffset is computed so the glyph sits on the shared font baseline
    regardless of whether it carries nikud above or below the letter.
    Formula: yoffset = base + bbox[1] - padding
      where base = font ascent (pixels from line top to baseline)
            bbox[1] = glyph top offset from PIL cursor (≤ 0 for above-baseline)
    """
    # getbbox / getlength handle combining characters via FreeType
    bbox  = font.getbbox(text)
    w     = max(bbox[2] - bbox[0], 1) + padding * 2
    h     = max(bbox[3] - bbox[1], 1) + padding * 2
    img   = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw  = ImageDraw.Draw(img)
    draw.text((-bbox[0] + padding, -bbox[1] + padding),
              text, font=font, fill=(255, 255, 255, 255))
    xoff  = -(padding)
    yoff  = bbox[1] - padding          # per-glyph baseline alignment
    xadv  = int(font.getlength(text)) + 1
    return img, xoff, yoff, xadv

def next_pow2(n):
    p = 1
    while p < n:
        p <<= 1
    return p

# ── Recover original nikud source from git ────────────────────────────────────

print("Recovering original nikud source from git …")
raw_mc = subprocess.run(
    ["git", "-C", ROOT, "show", "2f3330e:source/BirchatHamazon.mc"],
    capture_output=True, text=True, encoding="utf-8"
).stdout

# All text inside double-quoted string literals (multi-line aware via re.DOTALL)
quoted_strings = re.findall(r'"((?:[^"\\]|\\.)*)"', raw_mc)
full_text = "\n".join(quoted_strings)

# ── Build PUA map ─────────────────────────────────────────────────────────────

combining_seqs = sorted(extract_combining_seqs(full_text),
                        key=lambda s: (-len(s), s))   # longest first

pua_map = {}     # str sequence → single PUA character
for i, seq in enumerate(combining_seqs):
    pua_map["".join(seq)] = chr(PUA_START + i)

print(f"  {len(combining_seqs)} combining sequences → PUA U+{PUA_START:04X}…"
      f"U+{PUA_START + len(combining_seqs) - 1:04X}")

# PUA aliases for bare Hebrew letters/punctuation that appear without nikud.
# Assigning them to PUA ensures the entire prayer text uses PUA code points,
# so Garmin's BiDi engine never sees a real RTL character and SiddurView.mc
# can control display direction entirely through manual reversal.
BARE_HEBREW = (
    "אבגדהוזחטיכךלמםנןסעפףצץקרשת"   # all 27 Hebrew consonants
    "׳"                                # geresh U+05F3
)
_pua_base_start = PUA_START + len(combining_seqs)
pua_base_map = {}   # plain Hebrew char → PUA char
for i, ch in enumerate(BARE_HEBREW):
    pua_base_map[ch] = chr(_pua_base_start + i)

print(f"  {len(pua_base_map)} bare-Hebrew chars → PUA U+{_pua_base_start:04X}…"
      f"U+{_pua_base_start + len(pua_base_map) - 1:04X}")

# ── Collect all glyphs to render ──────────────────────────────────────────────

# List of (render_string, code_point) pairs.
# render_string is what PIL/FreeType draws; code_point is the .fnt entry.
# A Hebrew character appears twice: once at its natural code point (for
# general font coverage) and once at its PUA alias (for prayer text).
glyph_list = []

for ch in BASE_CHARS:
    glyph_list.append((ch, ord(ch)))

for seq_str, pua_ch in pua_map.items():
    glyph_list.append((seq_str, ord(pua_ch)))

for ch, pua_ch in pua_base_map.items():
    glyph_list.append((ch, ord(pua_ch)))

print(f"  Total glyphs in font: {len(glyph_list)}")

# ── Render glyphs and pack into sprite sheet ──────────────────────────────────

pil_font    = ImageFont.truetype(FONT_TTF, FONT_SIZE)
ascent, descent = pil_font.getmetrics()
line_height = ascent + descent + 2
PADDING     = 3
COLS        = 24
ROWS        = math.ceil(len(glyph_list) / COLS)
CELL_W      = FONT_SIZE + PADDING * 4
CELL_H      = FONT_SIZE + PADDING * 4
IMG_W       = next_pow2(COLS * CELL_W)
IMG_H       = next_pow2(ROWS * CELL_H)

img  = Image.new("RGBA", (IMG_W, IMG_H), (0, 0, 0, 0))
draw = ImageDraw.Draw(img)

char_data = []
for idx, (display_str, code_point) in enumerate(glyph_list):
    col = idx % COLS
    row = idx // COLS
    px  = col * CELL_W
    py  = row * CELL_H

    glyph_img, xoff, yoff, xadv = render_glyph(display_str, pil_font, PADDING, ascent)
    gw, gh = glyph_img.size
    img.paste(glyph_img, (px, py), glyph_img)

    char_data.append((code_point, px, py, gw, gh, xoff, yoff, xadv))

img.save(OUT_PNG)
print(f"Sprite sheet: {IMG_W}×{IMG_H} → {OUT_PNG}")

with open(OUT_FNT, "w", encoding="utf-8") as f:
    f.write(f'info face="AlefGarmin" size={FONT_SIZE} bold=0 italic=0 '
            f'charset="" unicode=1 stretchH=100 smooth=1 aa=1 '
            f'padding={PADDING},{PADDING},{PADDING},{PADDING} spacing=1,1\n')
    f.write(f'common lineHeight={line_height} base={ascent} '
            f'scaleW={IMG_W} scaleH={IMG_H} pages=1 packed=0\n')
    f.write(f'page id=0 file="hebrew.png"\n')
    f.write(f'chars count={len(char_data)}\n')
    for cid, x, y, w, h, xoff, yoff, xadv in char_data:
        f.write(f'char id={cid} x={x} y={y} width={w} height={h} '
                f'xoffset={xoff} yoffset={yoff} xadvance={xadv} page=0 chnl=15\n')

print(f"Font descriptor → {OUT_FNT}")

# ── Normalise BirchatHamazon.mc ───────────────────────────────────────────────
#
# Replace every (letter + combining-marks) sequence *inside string literals*
# with its PUA code point.  Comments and non-string code are left unchanged
# so the source remains human-readable.

def normalise_string_content(s):
    """Replace combining sequences and bare Hebrew chars with PUA code points."""
    # Combining sequences first (longest first to handle overlapping)
    for seq_str, pua_ch in sorted(pua_map.items(), key=lambda kv: -len(kv[0])):
        s = s.replace(seq_str, pua_ch)
    # Remaining bare Hebrew letters → PUA aliases
    for ch, pua_ch in pua_base_map.items():
        s = s.replace(ch, pua_ch)
    return s

def normalise_mc(source):
    """Process the full .mc file, normalising only inside double-quoted strings."""
    result = []
    i = 0
    while i < len(source):
        if source[i] == '"':
            # Scan to closing quote, respecting \" escapes
            j = i + 1
            while j < len(source):
                if source[j] == '\\':
                    j += 2
                    continue
                if source[j] == '"':
                    break
                j += 1
            inner   = source[i+1:j]
            normed  = normalise_string_content(inner)
            result.append('"' + normed + '"')
            i = j + 1
        else:
            result.append(source[i])
            i += 1
    return "".join(result)

print("Normalising BirchatHamazon.mc …")
normalised_mc = normalise_mc(raw_mc)

# Prepend a note so developers know not to edit the generated file directly
header = (
    "// GENERATED FILE — DO NOT EDIT DIRECTLY\n"
    "// Edit tools/gen_font.py (source text section) then re-run:\n"
    "//   python tools/gen_font.py\n"
    "//\n"
    "// Hebrew strings use Private Use Area (U+E000+) code points for\n"
    "// pre-composed letter+nikud glyphs; see tools/gen_font.py for the\n"
    "// full PUA mapping.  The original Unicode source (with nikud) is\n"
    "// in git history at commit 2f3330e.\n\n"
)

with open(SRC_MC, "w", encoding="utf-8") as f:
    f.write(header + normalised_mc)

print(f"Normalised source → {SRC_MC}")
print("Done.")
