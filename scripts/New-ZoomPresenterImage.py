from __future__ import annotations

import itertools
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


PROJECT_ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = PROJECT_ROOT / "assets"
OUT_PNG = ASSET_DIR / "presenter-le-cri-du-soir-zoom.png"
OUT_JPG = ASSET_DIR / "presenter-le-cri-du-soir-zoom.jpg"

ZOOM_LINK = "https://us06web.zoom.us/j/83226656854?pwd=yRacgtj0oHlzR2WK7yjriqoBEy0G4z.1"
MEETING_ID = "832 2665 6854"
PASSCODE = "435543"
TIME_TEXT = "Lundi au Vendredi  |  8:00 PM - 9:30 PM"
TIME_ZONE = "Heure centrale"

W, H = 1920, 1080
FONT_DIR = Path("C:/Windows/Fonts")


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    candidates = [FONT_DIR / name, FONT_DIR / f"{name}.ttf", FONT_DIR / f"{name}.otf"]
    for path in candidates:
        if path.exists():
            return ImageFont.truetype(str(path), size)
    return ImageFont.truetype(str(FONT_DIR / "arial.ttf"), size)


FONTS = {
    "brand": font("georgiab.ttf", 42),
    "title": font("georgiab.ttf", 78),
    "serif": font("georgia.ttf", 44),
    "serif_i": font("georgiai.ttf", 46),
    "serif_b": font("georgiab.ttf", 54),
    "sans": font("segoeui.ttf", 33),
    "sans_b": font("segoeuib.ttf", 38),
    "small": font("segoeui.ttf", 27),
    "small_b": font("segoeuib.ttf", 29),
    "tiny_b": font("segoeuib.ttf", 23),
}


def centered_text(draw, xy, text, fnt, fill, shadow=True) -> None:
    box = draw.textbbox((0, 0), text, font=fnt)
    x = xy[0] - (box[2] - box[0]) // 2
    y = xy[1] - (box[3] - box[1]) // 2
    if shadow:
        draw.text((x + 3, y + 4), text, font=fnt, fill=(0, 0, 0, 190))
    draw.text((x, y), text, font=fnt, fill=fill)


def left_text(draw, xy, text, fnt, fill, shadow=False) -> None:
    if shadow:
        draw.text((xy[0] + 2, xy[1] + 3), text, font=fnt, fill=(0, 0, 0, 160))
    draw.text(xy, text, font=fnt, fill=fill)


def rounded_panel(base, box, radius, fill, outline=None, width=2) -> None:
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    d.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)
    base.alpha_composite(overlay)


def draw_background() -> Image.Image:
    img = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    px = img.load()
    c1 = (4, 18, 39)
    c2 = (4, 61, 91)
    for y in range(H):
        for x in range(W):
            ty = y / (H - 1)
            base = tuple(int(c1[i] + (c2[i] - c1[i]) * ty) for i in range(3))
            dist = math.sqrt(((x - 710) / 950) ** 2 + ((y - 370) / 570) ** 2)
            glow = max(0, 1 - dist) ** 2
            px[x, y] = (
                int(base[0] + (36 - base[0]) * glow * 0.55),
                int(base[1] + (95 - base[1]) * glow * 0.55),
                int(base[2] + (128 - base[2]) * glow * 0.55),
                255,
            )

    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    d.polygon([(0, 1010), (620, 830), (1920, 980), (1920, 1080), (0, 1080)], fill=(0, 8, 18, 125))
    d.ellipse((1060, -300, 2220, 920), fill=(238, 183, 93, 14))
    d.ellipse((-300, 660, 720, 1440), fill=(28, 172, 150, 16))
    img.alpha_composite(overlay.filter(ImageFilter.GaussianBlur(10)))
    return img


def draw_logo(draw, center_x, top_y) -> None:
    red = (237, 25, 49)
    cream = (255, 249, 236)
    gold = (236, 181, 96)
    centered_text(draw, (center_x, top_y + 28), "LE CRI DU SOIR", FONTS["brand"], red, False)
    draw.rounded_rectangle((center_x - 8, top_y + 72, center_x + 8, top_y + 145), radius=3, fill=red)
    draw.rounded_rectangle((center_x - 38, top_y + 94, center_x + 38, top_y + 110), radius=3, fill=red)
    book_y = top_y + 117
    left = [(center_x - 105, book_y), (center_x - 16, book_y + 22), (center_x - 16, book_y + 102), (center_x - 105, book_y + 84)]
    right = [(center_x + 105, book_y), (center_x + 16, book_y + 22), (center_x + 16, book_y + 102), (center_x + 105, book_y + 84)]
    draw.polygon(left, fill=cream, outline=red)
    draw.polygon(right, fill=cream, outline=red)
    draw.line((center_x, book_y + 18, center_x, book_y + 106), fill=red, width=5)
    centered_text(draw, (center_x - 58, book_y + 53), "Avec", FONTS["tiny_b"], (18, 18, 20), False)
    centered_text(draw, (center_x + 58, book_y + 53), "JESUS", FONTS["tiny_b"], (18, 18, 20), False)
    draw.line((center_x - 150, top_y + 174, center_x + 150, top_y + 174), fill=gold, width=2)


def reed_solomon(data: list[int], ecc_len: int) -> list[int]:
    exp = [0] * 512
    log = [0] * 256
    x = 1
    for i in range(255):
        exp[i] = x
        log[x] = i
        x <<= 1
        if x & 0x100:
            x ^= 0x11D
    for i in range(255, 512):
        exp[i] = exp[i - 255]

    def mul(a: int, b: int) -> int:
        return 0 if a == 0 or b == 0 else exp[log[a] + log[b]]

    gen = [1]
    for i in range(ecc_len):
        gen = [mul(c, exp[i]) for c in gen] + [0]
        for j in range(len(gen) - 1):
            gen[j + 1] ^= gen[j]

    res = [0] * ecc_len
    for b in data:
        factor = b ^ res.pop(0)
        res.append(0)
        for i, c in enumerate(gen[1:]):
            res[i] ^= mul(c, factor)
    return res


def qr_bits(text: str, data_codewords: int) -> list[int]:
    payload = text.encode("iso-8859-1")
    bits: list[int] = []

    def append(value: int, length: int) -> None:
        for i in range(length - 1, -1, -1):
            bits.append((value >> i) & 1)

    append(0b0100, 4)
    append(len(payload), 8)
    for b in payload:
        append(b, 8)
    append(0, min(4, data_codewords * 8 - len(bits)))
    while len(bits) % 8:
        bits.append(0)
    pads = itertools.cycle([0xEC, 0x11])
    data = [sum(bits[i + j] << (7 - j) for j in range(8)) for i in range(0, len(bits), 8)]
    while len(data) < data_codewords:
        data.append(next(pads))
    return data


def make_qr_matrix(text: str) -> list[list[int]]:
    # Version 5-L: 37x37, 108 data codewords, 26 ECC codewords, byte capacity fits this Zoom URL.
    version = 5
    size = 21 + 4 * (version - 1)
    data_codewords = 108
    ecc_codewords = 26
    modules: list[list[int | None]] = [[None] * size for _ in range(size)]
    reserved = [[False] * size for _ in range(size)]

    def set_mod(x: int, y: int, val: int, reserve=True) -> None:
        if 0 <= x < size and 0 <= y < size:
            modules[y][x] = val
            if reserve:
                reserved[y][x] = True

    def finder(x: int, y: int) -> None:
        for dy in range(-1, 8):
            for dx in range(-1, 8):
                xx, yy = x + dx, y + dy
                if 0 <= xx < size and 0 <= yy < size:
                    dark = 0 <= dx <= 6 and 0 <= dy <= 6 and (dx in (0, 6) or dy in (0, 6) or (2 <= dx <= 4 and 2 <= dy <= 4))
                    set_mod(xx, yy, 1 if dark else 0)

    finder(0, 0)
    finder(size - 7, 0)
    finder(0, size - 7)
    for i in range(8, size - 8):
        set_mod(i, 6, 1 if i % 2 == 0 else 0)
        set_mod(6, i, 1 if i % 2 == 0 else 0)
    set_mod(8, size - 8, 1)

    for center in [(30, 30)]:
        cx, cy = center
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                dark = max(abs(dx), abs(dy)) != 1
                set_mod(cx + dx, cy + dy, 1 if dark else 0)

    for i in range(9):
        if i != 6:
            reserved[8][i] = reserved[i][8] = True
            reserved[8][size - 1 - i] = reserved[size - 1 - i][8] = True
    for i in range(8):
        reserved[size - 8 + i][8] = True
        reserved[8][size - 8 + i] = True

    codewords = qr_bits(text, data_codewords)
    codewords += reed_solomon(codewords, ecc_codewords)
    bits = [(b >> i) & 1 for b in codewords for i in range(7, -1, -1)]

    bit_i = 0
    upward = True
    x = size - 1
    while x > 0:
        if x == 6:
            x -= 1
        y_range = range(size - 1, -1, -1) if upward else range(size)
        for y in y_range:
            for xx in (x, x - 1):
                if not reserved[y][xx]:
                    bit = bits[bit_i] if bit_i < len(bits) else 0
                    if (xx + y) % 2 == 0:
                        bit ^= 1
                    set_mod(xx, y, bit, reserve=False)
                    bit_i += 1
        upward = not upward
        x -= 2

    # Format bits for ECC L, mask 0: 111011111000100.
    fmt = [int(c) for c in "111011111000100"]
    coords1 = [(8, 0), (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 7), (8, 8), (7, 8), (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8)]
    coords2 = [(size - 1, 8), (size - 2, 8), (size - 3, 8), (size - 4, 8), (size - 5, 8), (size - 6, 8), (size - 7, 8), (8, size - 8), (8, size - 7), (8, size - 6), (8, size - 5), (8, size - 4), (8, size - 3), (8, size - 2), (8, size - 1)]
    for bit, (x, y) in zip(fmt, coords1):
        modules[y][x] = bit
    for bit, (x, y) in zip(fmt, coords2):
        modules[y][x] = bit

    return [[0 if cell is None else int(cell) for cell in row] for row in modules]


def qr_image(text: str, px_size: int = 424, border: int = 4) -> Image.Image:
    matrix = make_qr_matrix(text)
    n = len(matrix)
    scale = px_size // (n + border * 2)
    img = Image.new("RGB", ((n + border * 2) * scale, (n + border * 2) * scale), "white")
    d = ImageDraw.Draw(img)
    for y, row in enumerate(matrix):
        for x, value in enumerate(row):
            if value:
                d.rectangle(((x + border) * scale, (y + border) * scale, (x + border + 1) * scale - 1, (y + border + 1) * scale - 1), fill="black")
    return img.resize((px_size, px_size), Image.Resampling.NEAREST).convert("RGBA")


def build() -> None:
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    img = draw_background()
    draw = ImageDraw.Draw(img)

    gold = (238, 183, 93)
    cream = (255, 248, 236)
    soft = (232, 239, 242)
    blue = (18, 108, 181)
    green = (34, 177, 105)
    ink = (9, 33, 49)

    draw.rounded_rectangle((44, 42, W - 44, H - 42), radius=36, outline=gold, width=5)
    draw.rounded_rectangle((61, 59, W - 61, H - 59), radius=29, outline=(237, 25, 49), width=2)
    draw.rounded_rectangle((78, 76, W - 78, H - 76), radius=22, outline=(255, 255, 255, 44), width=1)
    rounded_panel(img, (112, 118, 1168, 934), 34, (0, 13, 31, 112), (255, 255, 255, 30), 2)
    rounded_panel(img, (1236, 126, 1792, 952), 34, (255, 248, 236, 244), (238, 183, 93, 255), 4)

    draw_logo(draw, 640, 104)
    centered_text(draw, (640, 358), "Bienvenue au Cri du Soir", FONTS["title"], cream)
    centered_text(draw, (640, 442), "Réunion Zoom de prière", FONTS["serif_i"], soft)
    draw.line((250, 504, 1030, 504), fill=gold, width=3)
    centered_text(draw, (640, 578), TIME_TEXT, FONTS["serif_b"], cream)
    centered_text(draw, (640, 642), TIME_ZONE, FONTS["serif"], soft)

    rounded_panel(img, (214, 708, 1066, 878), 28, (255, 255, 255, 22), (255, 255, 255, 44), 1)
    left_text(draw, (260, 740), "Comment rejoindre :", FONTS["sans_b"], (255, 239, 207), True)
    left_text(draw, (260, 795), "1. Scannez le code QR avec votre téléphone", FONTS["small"], soft)
    left_text(draw, (260, 834), "2. Ou ouvrez Zoom et entrez l’ID + le code", FONTS["small"], soft)

    qr = qr_image(ZOOM_LINK, 392)
    draw.rounded_rectangle((1298, 164, 1730, 612), radius=28, fill=(255, 255, 255), outline=(12, 54, 82), width=3)
    img.alpha_composite(qr, (1318, 184))
    draw.rounded_rectangle((1302, 632, 1726, 714), radius=22, fill=blue)
    centered_text(draw, (1514, 661), "Rejoindre avec Zoom", FONTS["small_b"], (255, 255, 255), False)
    centered_text(draw, (1514, 691), "Scannez le code", FONTS["small_b"], (255, 255, 255), False)
    draw.rounded_rectangle((1306, 746, 1722, 878), radius=20, fill=(255, 255, 255, 150), outline=(18, 108, 181), width=2)
    centered_text(draw, (1514, 774), "Meeting ID", FONTS["tiny_b"], ink, False)
    centered_text(draw, (1514, 818), MEETING_ID, FONTS["sans_b"], ink, False)
    centered_text(draw, (1514, 854), f"Passcode: {PASSCODE}", FONTS["small_b"], ink, False)
    draw.rounded_rectangle((1294, 900, 1734, 934), radius=17, fill=green)
    centered_text(draw, (1514, 917), "Les micros sont coupés à l’entrée", FONTS["tiny_b"], (255, 255, 255), False)
    draw.rounded_rectangle((146, 966, W - 146, 1018), radius=18, fill=(0, 13, 31, 170), outline=(255, 255, 255, 42), width=1)
    centered_text(draw, (W // 2, 992), "Lien Zoom permanent du service  |  Lundi au Vendredi à 8:00 PM", FONTS["small_b"], (255, 238, 210), False)

    rgb = img.convert("RGB")
    rgb.save(OUT_PNG, "PNG")
    rgb.save(OUT_JPG, "JPEG", quality=94, optimize=True)
    print(OUT_PNG)
    print(OUT_JPG)


if __name__ == "__main__":
    try:
        build()
    except Exception as exc:
        print(str(exc), file=sys.stderr)
        sys.exit(1)
