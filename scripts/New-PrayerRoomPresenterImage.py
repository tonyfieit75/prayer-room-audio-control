from __future__ import annotations

import io
import math
import sys
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


PROJECT_ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = PROJECT_ROOT / "assets"
OUT_PNG = ASSET_DIR / "presenter-le-cri-du-soir.png"
OUT_JPG = ASSET_DIR / "presenter-le-cri-du-soir.jpg"
WHATSAPP_LINK = "https://chat.whatsapp.com/HzsHWOtqC1kH4OnI6IAzrz"

W, H = 1920, 1080


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    candidates = [
        Path("C:/Windows/Fonts") / name,
        Path("C:/Windows/Fonts") / f"{name}.ttf",
        Path("C:/Windows/Fonts") / f"{name}.otf",
    ]
    for path in candidates:
        if path.exists():
            return ImageFont.truetype(str(path), size)
    return ImageFont.truetype("C:/Windows/Fonts/arial.ttf", size)


FONTS = {
    "title": font("georgiab.ttf", 98),
    "title_small": font("georgiab.ttf", 72),
    "serif": font("georgia.ttf", 46),
    "serif_i": font("georgiai.ttf", 48),
    "serif_b": font("georgiab.ttf", 58),
    "sans": font("segoeui.ttf", 34),
    "sans_b": font("segoeuib.ttf", 40),
    "small": font("segoeui.ttf", 26),
    "small_b": font("segoeuib.ttf", 28),
    "tiny": font("segoeui.ttf", 22),
    "tiny_b": font("segoeuib.ttf", 23),
    "emblem": font("georgiab.ttf", 33),
}


def lerp(a: int, b: int, t: float) -> int:
    return int(a + (b - a) * t)


def text_size(draw: ImageDraw.ImageDraw, text: str, fnt: ImageFont.FreeTypeFont) -> tuple[int, int]:
    box = draw.textbbox((0, 0), text, font=fnt)
    return box[2] - box[0], box[3] - box[1]


def centered_text(
    draw: ImageDraw.ImageDraw,
    xy: tuple[int, int],
    text: str,
    fnt: ImageFont.FreeTypeFont,
    fill: tuple[int, int, int],
    shadow: bool = True,
) -> None:
    x, y = xy
    tw, th = text_size(draw, text, fnt)
    pos = (x - tw // 2, y - th // 2)
    if shadow:
        draw.text((pos[0] + 3, pos[1] + 4), text, font=fnt, fill=(0, 0, 0))
    draw.text(pos, text, font=fnt, fill=fill)


def fit_centered_text(
    draw: ImageDraw.ImageDraw,
    xy: tuple[int, int],
    text: str,
    font_names: list[str],
    max_width: int,
    fill: tuple[int, int, int],
) -> None:
    for key in font_names:
        fnt = FONTS[key]
        if text_size(draw, text, fnt)[0] <= max_width:
            centered_text(draw, xy, text, fnt, fill)
            return
    centered_text(draw, xy, text, FONTS[font_names[-1]], fill)


def rounded_panel(base: Image.Image, box: tuple[int, int, int, int], radius: int, fill, outline=None, width=2):
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    d.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)
    base.alpha_composite(overlay)


def draw_background() -> Image.Image:
    img = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    px = img.load()
    c1 = (5, 20, 41)
    c2 = (3, 47, 78)
    c3 = (13, 23, 50)
    for y in range(H):
        for x in range(W):
            ty = y / (H - 1)
            tx = x / (W - 1)
            base = (
                lerp(c1[0], c2[0], ty),
                lerp(c1[1], c2[1], ty),
                lerp(c1[2], c2[2], ty),
            )
            cx, cy = 840, 410
            dist = math.sqrt(((x - cx) / 900) ** 2 + ((y - cy) / 520) ** 2)
            glow = max(0, 1 - dist) ** 2
            px[x, y] = (
                lerp(base[0], 31, glow * 0.55),
                lerp(base[1], 83, glow * 0.55),
                lerp(base[2], 117, glow * 0.55),
                255,
            )
            if tx + ty < 0.28:
                px[x, y] = (
                    lerp(px[x, y][0], c3[0], 0.35),
                    lerp(px[x, y][1], c3[1], 0.35),
                    lerp(px[x, y][2], c3[2], 0.35),
                    255,
                )
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for i in range(0, W, 80):
        d.line((i - 500, H, i + 250, 0), fill=(255, 255, 255, 9), width=1)
    d.ellipse((1060, -250, 2260, 950), fill=(255, 194, 92, 18))
    d.ellipse((-300, 650, 700, 1450), fill=(18, 126, 112, 24))
    img.alpha_composite(overlay.filter(ImageFilter.GaussianBlur(14)))
    return img


def draw_emblem(draw: ImageDraw.ImageDraw, center_x: int, top_y: int) -> None:
    red = (235, 19, 43)
    cream = (255, 249, 236)
    gold = (237, 181, 96)
    draw.text((center_x - 122, top_y), "LE CRI DU SOIR", font=FONTS["emblem"], fill=red)
    cross_x = center_x
    draw.rounded_rectangle((cross_x - 9, top_y + 48, cross_x + 9, top_y + 122), radius=4, fill=red)
    draw.rounded_rectangle((cross_x - 40, top_y + 73, cross_x + 40, top_y + 91), radius=4, fill=red)
    book_y = top_y + 95
    left = [(center_x - 115, book_y), (center_x - 18, book_y + 22), (center_x - 18, book_y + 118), (center_x - 115, book_y + 98)]
    right = [(center_x + 115, book_y), (center_x + 18, book_y + 22), (center_x + 18, book_y + 118), (center_x + 115, book_y + 98)]
    draw.polygon(left, fill=cream, outline=red)
    draw.polygon(right, fill=cream, outline=red)
    draw.line((center_x, book_y + 17, center_x, book_y + 122), fill=red, width=5)
    draw.arc((center_x - 122, book_y + 74, center_x + 3, book_y + 148), 0, 180, fill=red, width=8)
    draw.arc((center_x - 3, book_y + 74, center_x + 122, book_y + 148), 0, 180, fill=red, width=8)
    centered_text(draw, (center_x - 66, book_y + 61), "Avec", FONTS["small"], (24, 22, 24), False)
    centered_text(draw, (center_x + 66, book_y + 61), "JESUS", FONTS["small_b"], (24, 22, 24), False)
    draw.line((center_x - 160, top_y + 155, center_x + 160, top_y + 155), fill=gold, width=2)


def download_qr() -> Image.Image:
    encoded = urllib.parse.quote(WHATSAPP_LINK, safe="")
    urls = [
        f"https://api.qrserver.com/v1/create-qr-code/?size=460x460&margin=1&data={encoded}",
        f"https://quickchart.io/qr?size=460&margin=1&text={encoded}",
    ]
    last_error = None
    for url in urls:
        try:
            with urllib.request.urlopen(url, timeout=20) as response:
                data = response.read()
            return Image.open(io.BytesIO(data)).convert("RGBA")
        except Exception as exc:  # pragma: no cover - best effort network fallback
            last_error = exc
    raise RuntimeError(f"Could not download QR code: {last_error}")


def build() -> None:
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    img = draw_background()
    draw = ImageDraw.Draw(img)

    gold = (238, 183, 93)
    cream = (255, 248, 236)
    soft = (232, 239, 242)
    red = (235, 19, 43)
    green = (32, 176, 98)

    draw.rounded_rectangle((50, 48, W - 50, H - 48), radius=38, outline=gold, width=5)
    draw.rounded_rectangle((66, 64, W - 66, H - 64), radius=30, outline=(235, 19, 43), width=2)
    draw.rounded_rectangle((82, 80, W - 82, H - 80), radius=22, outline=(255, 255, 255, 32), width=1)

    rounded_panel(img, (122, 138, 1210, 942), 36, (0, 13, 31, 96), (255, 255, 255, 30), 2)
    rounded_panel(img, (1272, 178, 1778, 936), 34, (255, 248, 236, 238), (238, 183, 93, 255), 4)

    draw_emblem(draw, 666, 110)
    fit_centered_text(draw, (666, 405), "Bienvenue au Cri du Soir", ["title", "title_small"], 1000, cream)
    centered_text(draw, (666, 492), "Une communauté de prière et de la Parole", FONTS["serif_i"], soft)
    draw.line((280, 555, 1052, 555), fill=(238, 183, 93), width=3)

    centered_text(draw, (666, 624), "Heures de service", FONTS["serif_b"], cream)
    centered_text(draw, (666, 704), "Lundi au Vendredi", FONTS["title_small"], cream)
    centered_text(draw, (666, 786), "8:00 PM - 9:30 PM  |  Heure centrale", FONTS["serif"], soft)

    centered_text(draw, (666, 878), "Que toute voix s'élève en prière du soir !", FONTS["serif_i"], (255, 231, 198))

    qr = download_qr()
    qr = qr.resize((376, 376), Image.Resampling.NEAREST)
    qr_box = (1337, 244, 1713, 620)
    draw.rounded_rectangle((1318, 226, 1732, 640), radius=26, fill=(255, 255, 255), outline=(16, 54, 83), width=3)
    img.alpha_composite(qr, qr_box[:2])

    draw.rounded_rectangle((1324, 672, 1728, 752), radius=24, fill=green)
    centered_text(draw, (1526, 702), "Rejoignez le groupe", FONTS["small_b"], (255, 255, 255), False)
    centered_text(draw, (1526, 732), "WhatsApp", FONTS["small_b"], (255, 255, 255), False)
    centered_text(draw, (1526, 802), "Scannez le code", FONTS["sans_b"], (7, 35, 51), False)
    centered_text(draw, (1526, 840), "ou ouvrez le lien :", FONTS["small"], (42, 59, 70), False)
    centered_text(draw, (1526, 876), "chat.whatsapp.com", FONTS["tiny_b"], (7, 35, 51), False)
    centered_text(draw, (1526, 904), "HzsHWOtqC1kH4OnI6IAzrz", FONTS["tiny_b"], (7, 35, 51), False)

    draw.rounded_rectangle((137, 964, W - 137, 1016), radius=18, fill=(0, 13, 31, 170), outline=(255, 255, 255, 42), width=1)
    centered_text(
        draw,
        (W // 2, 990),
        "Le Cri du Soir  |  Prière, Parole, communion",
        FONTS["small_b"],
        (255, 238, 210),
        False,
    )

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
