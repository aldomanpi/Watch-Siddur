"""
Generates resources/fonts/hebrew.fnt + hebrew.png from Alef-Garmin.ttf.

Run from the project root:
    python tools/gen_font.py

Requires: pip install Pillow
Re-run whenever the character set or font size needs to change.
"""
from PIL import Image, ImageFont, ImageDraw
import math, os

FONT_PATH = os.path.join(os.path.dirname(__file__), "..", "resources", "fonts", "Alef-Garmin.ttf")
OUT_FNT   = os.path.join(os.path.dirname(__file__), "..", "resources", "fonts", "hebrew.fnt")
OUT_PNG   = os.path.join(os.path.dirname(__file__), "..", "resources", "fonts", "hebrew.png")
FONT_SIZE = 22

CHARS = (
    " !\"#$%&'()*+,-./0123456789:;<=>?@"
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`"
    "abcdefghijklmnopqrstuvwxyz{|}~"
    # Hebrew letters (alef–tav) + final forms
    "אבגדהוזחטיכךלמםנןסעפףצץקרשת"
    # Nikud (vowel marks)
    "ְֱֲֳִֵֶַָֹֻּ"
    # Hebrew punctuation
    "־׀׃׳״"
)

def next_pow2(n):
    p = 1
    while p < n:
        p <<= 1
    return p

def main():
    font = ImageFont.truetype(FONT_PATH, FONT_SIZE)

    PADDING = 2
    glyphs = {}
    for ch in CHARS:
        bbox = font.getbbox(ch)
        w = max(bbox[2] - bbox[0], 1)
        h = max(bbox[3] - bbox[1], 1)
        glyphs[ch] = {
            "bbox": bbox, "w": w, "h": h,
            "adv": int(font.getlength(ch)) + 1,
            "xoff": -bbox[0], "yoff": -bbox[1],
        }

    COL_W = FONT_SIZE + PADDING * 2
    COL_H = FONT_SIZE + PADDING * 2
    COLS  = 16
    ROWS  = math.ceil(len(glyphs) / COLS)
    IMG_W = next_pow2(COLS * COL_W)
    IMG_H = next_pow2(ROWS * COL_H)

    img  = Image.new("RGBA", (IMG_W, IMG_H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    char_data = []
    for idx, (ch, g) in enumerate(glyphs.items()):
        col = idx % COLS
        row = idx // COLS
        px  = col * COL_W + PADDING
        py  = row * COL_H + PADDING
        draw.text((px + g["xoff"], py + g["yoff"]), ch, font=font, fill=(255, 255, 255, 255))
        char_data.append((ord(ch), px, py, g["w"] + 1, g["h"] + 1,
                          -g["xoff"], -g["yoff"], g["adv"]))

    img.save(OUT_PNG)
    print(f"Sprite sheet: {IMG_W}x{IMG_H}, {len(char_data)} glyphs → {OUT_PNG}")

    ascent, descent = font.getmetrics()
    line_height = ascent + descent + 2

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

if __name__ == "__main__":
    main()
