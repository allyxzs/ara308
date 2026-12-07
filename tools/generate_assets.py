"""Gera logo, banner, prints e GIF demonstrativo do ARA 308.

Uso:  python tools/generate_assets.py
Requer Pillow (apenas para gerar os assets; o agente em si não precisa dele).
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
ASSETS.mkdir(exist_ok=True)

BG = (18, 8, 38)
CARD = (30, 15, 61)
LINE = (76, 42, 133)
TEXT = (243, 239, 255)
MUTED = (196, 181, 253)
CYAN = (139, 92, 246)
VIOLET = (192, 132, 252)
PINK = (251, 191, 36)
GREEN = (74, 222, 128)

FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")


def font(size: int, bold: bool = False, mono: bool = False) -> ImageFont.FreeTypeFont:
    name = ("DejaVuSansMono" if mono else "DejaVuSans") + ("-Bold" if bold else "") + ".ttf"
    return ImageFont.truetype(str(FONT_DIR / name), size)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(size, stops=(CYAN, VIOLET, PINK)) -> Image.Image:
    width, height = size
    img = Image.new("RGB", size)
    px = img.load()
    for y in range(height):
        for x in range(width):
            t = (x / max(width - 1, 1) + y / max(height - 1, 1)) / 2
            if t < 0.5:
                px[x, y] = lerp(stops[0], stops[1], t * 2)
            else:
                px[x, y] = lerp(stops[1], stops[2], (t - 0.5) * 2)
    return img


def rounded_gradient(size, radius) -> Image.Image:
    base = gradient(size).convert("RGBA")
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=255)
    base.putalpha(mask)
    return base


def glow_background(size) -> Image.Image:
    img = Image.new("RGB", size, BG)
    glow = Image.new("RGB", size, (0, 0, 0))
    draw = ImageDraw.Draw(glow)
    draw.ellipse([-220, -260, 620, 420], fill=(90, 40, 160))
    draw.ellipse([size[0] - 560, -240, size[0] + 240, 420], fill=(140, 90, 30))
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    return Image.blend(img, Image.blend(img, glow, 0.85), 0.9)


def draw_logo(size: int = 1024) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    tile = rounded_gradient((size, size), int(size * 0.23))
    img.alpha_composite(tile)
    draw = ImageDraw.Draw(img)
    white = (255, 255, 255, 255)
    # símbolo dos primos em branco, com a base em dourado
    f = font(int(size * 0.52), bold=True)
    draw.text((size / 2, size * 0.44), "ℙ", font=f, fill=white, anchor="mm")
    draw.line([(size*0.30, size*0.70), (size*0.70, size*0.70)], fill=(251, 191, 36, 255), width=max(5, size//70))
    f2 = font(int(size * 0.115), bold=True)
    draw.text((size / 2, size * 0.865), "ARA 308", font=f2, fill=white, anchor="mm")
    return img


def save_logo() -> None:
    draw_logo(1024).save(ASSETS / "logo.png")
    (ASSETS / "logo.svg").write_text(
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#8b5cf6"/><stop offset=".55" stop-color="#c084fc"/>
    <stop offset="1" stop-color="#fbbf24"/></linearGradient></defs>
  <rect width="1024" height="1024" rx="235" fill="url(#g)"/>
  <text x="512" y="620" text-anchor="middle" font-family="Georgia,serif" font-size="520" font-weight="bold" fill="#ffffff">ℙ</text>
  <rect x="307" y="700" width="410" height="26" fill="#fbbf24"/>
  <text x="512" y="905" text-anchor="middle" font-family="Arial,sans-serif" font-size="118" font-weight="bold" fill="#ffffff">ARA 308</text>
</svg>
""",
        encoding="utf-8",
    )


def save_banner() -> None:
    img = glow_background((1600, 520))
    draw = ImageDraw.Draw(img)
    img.paste(draw_logo(340), (90, 90), draw_logo(340))
    draw.text((500, 118), "ARA 308", font=font(104, bold=True), fill=TEXT)
    draw.text((504, 246), "Um agente com uma função específica:", font=font(38), fill=MUTED)
    draw.text((504, 300), "teoria dos números em Ada, passo a passo.", font=font(38, bold=True), fill=CYAN)
    chips = ["primos", "mdc · mmc", "totiente", "RSA", "congruências"]
    x = 504
    for chip in chips:
        w = draw.textlength(chip, font=font(26, bold=True)) + 42
        draw.rounded_rectangle([x, 392, x + w, 452], 30, outline=LINE, width=2, fill=CARD)
        draw.text((x + w / 2, 422), chip, font=font(26, bold=True), fill=TEXT, anchor="mm")
        x += w + 16
    img.save(ASSETS / "banner.png")


def browser_frame(title: str) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = glow_background((1400, 900))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([60, 50, 1340, 850], 28, fill=(20, 10, 40), outline=LINE, width=2)
    for i, color in enumerate([(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
        draw.ellipse([92 + i * 34, 82, 112 + i * 34, 102], fill=color)
    draw.rounded_rectangle([220, 74, 820, 110], 18, fill=CARD)
    draw.text((244, 92), title, font=font(20, mono=True), fill=MUTED, anchor="lm")
    return img, draw


def save_screenshot_web() -> None:
    img, draw = browser_frame("127.0.0.1:3080")
    logo = draw_logo(92)
    img.paste(logo, (130, 160), logo)
    draw.text((130, 286), "ARA 308", font=font(64, bold=True), fill=TEXT)
    draw.text((132, 366), "Teoria dos números em Ada, passo a passo.", font=font(28), fill=MUTED)
    draw.rounded_rectangle([130, 430, 1270, 790], 26, fill=CARD, outline=LINE, width=2)
    draw.rounded_rectangle([165, 465, 1010, 535], 18, fill=(20, 10, 40), outline=CYAN, width=2)
    draw.text((190, 500), "fatorar 360", font=font(30, mono=True), fill=TEXT, anchor="lm")
    draw.rounded_rectangle([1030, 465, 1235, 535], 18, fill=CYAN)
    draw.text((1132, 500), "Resolver", font=font(28, bold=True), fill=(20, 10, 40), anchor="mm")
    draw.text((165, 575), "FATORAÇÃO", font=font(21, bold=True), fill=CYAN)
    draw.text((165, 612), "2³ · 3² · 5", font=font(54, bold=True), fill=TEXT)
    draw.text((165, 692), "1. Divido por 2 até não dar mais, depois pelos ímpares", font=font(27), fill=MUTED)
    draw.text((165, 734), "2. 360 = 2³ · 3² · 5", font=font(27), fill=MUTED)
    img.save(ASSETS / "screenshot-web.png")


def save_screenshot_cli() -> None:
    img, draw = browser_frame("terminal — ara308")
    lines = [
        ("$ ara308 \"rsa com p 61 e q 53 cifrar 42\"", CYAN, True),
        ("", TEXT, False),
        ("ARA 308 · RSA (cifrar)", TEXT, True),
        ("  Entrada  : p = 61, q = 53", MUTED, False),
        ("  Resultado: 2557", GREEN, True),
        ("  Passo a passo:", MUTED, False),
        ("    1. n = p · q = 3233.", MUTED, False),
        ("    2. φ(n) = (p − 1)(q − 1) = 3120.", MUTED, False),
        ("    3. Chave pública e = 17, privada d = 2753.", MUTED, False),
        ("    4. c = m^e mod n = 42^17 mod 3233 = 2557.", MUTED, False),
        ("  LaTeX    : c = 2557", PINK, False),
        ("", TEXT, False),
        ("$ ara308 \"primo 97\"", CYAN, True),
        ("  Resultado: Sim, 97 é primo", GREEN, True),
    ]
    y = 175
    for text, color, bold in lines:
        draw.text((120, y), text, font=font(30, bold=bold, mono=True), fill=color)
        y += 48
    img.save(ASSETS / "screenshot-cli.png")


def save_screenshot_graph() -> None:
    """Distribuição dos primos: π(x) até 100 e a aproximação x / ln x."""
    import math as _math
    img = glow_background((1400, 900))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([60, 50, 1340, 850], 28, fill=(20, 10, 40), outline=LINE, width=2)
    draw.text((120, 100), "π(x): quantos primos há até x   ·   π(100) = 25",
              font=font(38, bold=True), fill=TEXT)
    left, top, right, bottom = 150, 190, 1250, 770
    for i in range(11):
        x = left + i * (right - left) / 10
        y = top + i * (bottom - top) / 10
        draw.line([x, top, x, bottom], fill=(76, 42, 133), width=1)
        draw.line([left, y, right, y], fill=(76, 42, 133), width=1)
    # barras: π(x) para x = 10, 20, ..., 100
    # π(10)=4, π(20)=8, π(30)=10, π(40)=12, π(50)=15,
    # π(60)=17, π(70)=19, π(80)=22, π(90)=24, π(100)=25
    pi_values = [4, 8, 10, 12, 15, 17, 19, 22, 24, 25]
    bw = 76
    for i, count in enumerate(pi_values):
        x0 = left + 55 + i * (right - left - 110) / 10 - bw // 2
        y0 = bottom - count / 25 * (bottom - top - 120)
        draw.rounded_rectangle([x0, y0, x0 + bw, bottom], 12, fill=(139, 92, 246, 220))
        draw.text((x0 + bw / 2, y0 - 34), str(count), font=font(30, bold=True), fill=TEXT, anchor="mm")
        draw.text((x0 + bw / 2, bottom + 34), str((i + 1) * 10), font=font(28), fill=MUTED, anchor="mm")
    # curva x / ln x (do centro da barra de x=10 ao centro da de x=100)
    points = []
    for i in range(401):
        x = 10 + 90 * i / 400
        approx = x / _math.log(x)
        px = left + 55 + ((x - 10) / 10) * (right - left - 110) / 10
        py = bottom - approx / 25 * (bottom - top - 120)
        points.append((px, py))
    draw.line(points, fill=PINK, width=6, joint="curve")
    draw.rounded_rectangle([170, 215, 500, 315], 18, fill=CARD, outline=LINE)
    draw.rectangle([200, 240, 255, 262], fill=CYAN)
    draw.text((270, 251), "π(x) real", font=font(27, bold=True), fill=TEXT, anchor="lm")
    draw.line([200, 288, 255, 288], fill=PINK, width=6)
    draw.text((270, 288), "x / ln x", font=font(27, bold=True), fill=TEXT, anchor="lm")
    img.save(ASSETS / "screenshot-stats.png")


def save_demo_gif() -> None:
    prompt = "primo 97"
    frames: list[Image.Image] = []
    total = 42
    for frame_no in range(total):
        img = glow_background((960, 540))
        draw = ImageDraw.Draw(img)
        logo = draw_logo(72)
        img.paste(logo, (56, 44), logo)
        draw.text((148, 58), "ARA 308", font=font(42, bold=True), fill=TEXT)
        draw.text((150, 108), "teoria dos números", font=font(21), fill=MUTED)
        draw.rounded_rectangle([56, 168, 904, 486], 24, fill=CARD, outline=LINE, width=2)
        draw.rounded_rectangle([86, 198, 744, 262], 16, fill=(20, 10, 40), outline=CYAN, width=2)
        typed = prompt[: max(0, int(len(prompt) * min(frame_no, 20) / 20))]
        cursor = "▌" if frame_no < 22 and frame_no % 2 == 0 else ""
        draw.text((108, 230), typed + cursor, font=font(25, mono=True), fill=TEXT, anchor="lm")
        draw.rounded_rectangle([762, 198, 874, 262], 16, fill=CYAN)
        draw.text((818, 230), "Resolver", font=font(22, bold=True), fill=(20, 10, 40), anchor="mm")
        if frame_no >= 24:
            draw.text((86, 292), "PRIMALIDADE", font=font(18, bold=True), fill=CYAN)
        if frame_no >= 27:
            draw.text((86, 330), "Sim, 97 é primo", font=font(44, bold=True), fill=GREEN)
        if frame_no >= 31:
            draw.text((86, 404), "Miller-Rabin determinístico para 64 bits…", font=font(24), fill=MUTED)
        if frame_no >= 35:
            draw.text((86, 442), "97 ∈ ℙ", font=font(24), fill=MUTED)
        frames.append(img)
    frames[0].save(
        ASSETS / "demo.gif", save_all=True, append_images=frames[1:],
        duration=95, loop=0, optimize=True,
    )


if __name__ == "__main__":
    save_logo()
    save_banner()
    save_screenshot_web()
    save_screenshot_cli()
    save_screenshot_graph()
    save_demo_gif()
    print(f"Assets gerados em {ASSETS}")
