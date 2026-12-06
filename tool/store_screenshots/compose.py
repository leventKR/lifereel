"""Builds store screenshots from raw app screens.

    python -I tool/store_screenshots/compose.py <raw_dir> <out_dir> [ios|play]

Raw screens come from store_screenshots_test.dart (1320x2868 each).
  ios  -> 1320x2868 (App Store, iPhone 6.9")
  play -> 1080x1920 (Google Play phone; Play rejects anything taller than 2:1)
Each output: dark brand background, warm glow, serif headline on top,
the app screen scaled down with rounded corners and a thin gold rim.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RAW_W, RAW_H = 1320, 2868
BG_TOP = (14, 15, 18)
BG_BOTTOM = (28, 22, 16)
GOLD = (233, 209, 160)
RIM = (190, 154, 88)
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SERIF = os.path.join(ROOT, "assets", "fonts", "CormorantGaramond-SemiBold.ttf")

# (raw screen, headline, overlay) — overlay = (raw screen, crop box) of a real
# UI card floated over the empty lower part of the main screen.
SHOTS = [
    ("01_player", "One second a day.\nA film every month.", None),
    ("02_calendar", "Your month,\none day at a time", None),
    ("03_scrubber", "Slide. Pick your second.\nSave.", None),
    ("04_film_ready", "Add music.\nShare in one tap.", ("05_music", (0, 600, RAW_W, 1300))),
]

SIZES = {
    # W, H, headline size, line height, headline top, screen height / H, bottom margin
    "ios": (1320, 2868, 118, 138, 170, 0.75, 100),
    "play": (1080, 1920, 84, 98, 80, 0.78, 40),
}


def background(w, h):
    top = Image.new("RGB", (w, h), BG_TOP)
    bottom = Image.new("RGB", (w, h), BG_BOTTOM)
    ramp = Image.linear_gradient("L").resize((w, h))
    bg = Image.composite(bottom, top, ramp)
    glow = Image.new("L", (w, h), 0)
    ImageDraw.Draw(glow).ellipse((-0.15 * w, 0.52 * h, 1.15 * w, 1.15 * h), fill=110)
    glow = glow.filter(ImageFilter.GaussianBlur(0.2 * w))
    warm = Image.new("RGB", (w, h), (150, 105, 45))
    return Image.composite(warm, bg, glow)


def rounded(im, radius):
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *im.size), radius, fill=255)
    out = im.copy()
    out.putalpha(mask)
    return out


def framed(canvas, im, x0, y0, radius, rim, shadow_off, shadow_blur):
    w, h = canvas.size
    sw, sh = im.size
    shadow = Image.new("L", (w, h), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        (x0, y0 + shadow_off, x0 + sw, y0 + sh + shadow_off), radius, fill=170
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(shadow_blur))
    canvas.paste((0, 0, 0, 255), (0, 0), shadow)
    ImageDraw.Draw(canvas).rounded_rectangle(
        (x0 - rim, y0 - rim, x0 + sw + rim, y0 + sh + rim), radius + rim, fill=RIM
    )
    canvas.alpha_composite(rounded(im, radius), (x0, y0))


def compose(raw_dir, name, headline, overlay, size, out_path):
    w, h, fsize, lh, top, screen_frac, bottom = SIZES[size]
    canvas = background(w, h).convert("RGBA")
    draw = ImageDraw.Draw(canvas)

    font = ImageFont.truetype(SERIF, fsize)
    y = top
    for line in headline.split("\n"):
        tw = draw.textlength(line, font=font)
        draw.text(((w - tw) / 2, y), line, font=font, fill=GOLD)
        y += lh

    sh = round(h * screen_frac)
    scale = sh / RAW_H
    sw = round(RAW_W * scale)
    screen = Image.open(os.path.join(raw_dir, name + ".png")).convert("RGB")
    screen = screen.resize((sw, sh), Image.LANCZOS)
    x0, y0 = (w - sw) // 2, h - sh - bottom
    framed(canvas, screen, x0, y0, round(78 * scale / 0.75), max(3, round(5 * w / 1320)),
           round(30 * w / 1320), round(50 * w / 1320))

    if overlay:
        oname, box = overlay
        card = Image.open(os.path.join(raw_dir, oname + ".png")).convert("RGB").crop(box)
        cw = round(w * 0.86)
        ch = round(card.height * cw / card.width)
        card = card.resize((cw, ch), Image.LANCZOS)
        # below the film page's buttons, but never off the bottom edge
        cy = min(y0 + round(sh * 0.70), h - ch - round(bottom * 1.6))
        framed(canvas, card, (w - cw) // 2, cy, round(48 * w / 1320), max(3, round(5 * w / 1320)),
               round(24 * w / 1320), round(40 * w / 1320))

    canvas.convert("RGB").save(out_path, optimize=True)


def main():
    raw_dir, out_dir = sys.argv[1], sys.argv[2]
    size = sys.argv[3] if len(sys.argv) > 3 else "ios"
    os.makedirs(out_dir, exist_ok=True)
    for i, (name, headline, overlay) in enumerate(SHOTS, 1):
        out = os.path.join(out_dir, f"en_{i:02d}_{name[3:]}.png")
        compose(raw_dir, name, headline, overlay, size, out)
        print(out)


if __name__ == "__main__":
    main()
