"""Google Play feature graphic (1024x500).

    python -I tool/store_screenshots/feature_graphic.py <raw_dir> <out.png>

Left: app icon, name and tagline. Right: two real app screens (from
store_screenshots_test.dart) leaning out of the bottom edge.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1024, 500
SS = 2
GOLD = (233, 209, 160)
MUTED = (178, 164, 136)
RIM = (190, 154, 88)
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SERIF = os.path.join(ROOT, "assets", "fonts", "CormorantGaramond-SemiBold.ttf")
SANS = os.path.join(ROOT, "assets", "fonts", "Figtree-Regular.ttf")
ICON = os.path.join(ROOT, "assets", "icon", "app_icon_1024.png")


def background(w, h):
    left = Image.new("RGB", (w, h), (14, 15, 18))
    right = Image.new("RGB", (w, h), (34, 26, 17))
    ramp = Image.linear_gradient("L").rotate(90).resize((w, h)).transpose(Image.FLIP_LEFT_RIGHT)
    bg = Image.composite(right, left, ramp)
    glow = Image.new("L", (w, h), 0)
    ImageDraw.Draw(glow).ellipse((0.50 * w, 0.05 * h, 1.15 * w, 1.6 * h), fill=120)
    glow = glow.filter(ImageFilter.GaussianBlur(0.12 * w))
    return Image.composite(Image.new("RGB", (w, h), (150, 105, 45)), bg, glow).convert("RGBA")


def rounded(im, radius):
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *im.size), radius, fill=255)
    out = im.convert("RGBA")
    out.putalpha(mask)
    return out


def phone(raw_path, height):
    """A raw screen with a gold rim and rounded corners, on transparent."""
    scr = Image.open(raw_path).convert("RGB")
    w = round(scr.width * height / scr.height)
    scr = scr.resize((w, height), Image.LANCZOS)
    rim = round(height * 0.006)
    r = round(height * 0.055)
    out = Image.new("RGBA", (w + 2 * rim, height + 2 * rim), (0, 0, 0, 0))
    ImageDraw.Draw(out).rounded_rectangle((0, 0, *out.size), r + rim, fill=RIM)
    out.alpha_composite(rounded(scr, r), (rim, rim))
    return out


def place(canvas, ph, x, y, angle):
    ph = ph.rotate(angle, resample=Image.BICUBIC, expand=True)
    shadow = Image.new("L", canvas.size, 0)
    shadow.paste(ph.getchannel("A").point(lambda v: 150 if v else 0), (x + 10 * SS, y + 18 * SS))
    shadow = shadow.filter(ImageFilter.GaussianBlur(22 * SS))
    canvas.paste((0, 0, 0, 255), (0, 0), shadow)
    canvas.alpha_composite(ph, (x, y))


def main():
    raw_dir, out_path = sys.argv[1], sys.argv[2]
    w, h = W * SS, H * SS
    canvas = background(w, h)

    # Right: player in front, calendar behind, both cut by the bottom edge.
    back = phone(os.path.join(raw_dir, "02_calendar.png"), round(h * 1.02))
    front = phone(os.path.join(raw_dir, "01_player.png"), round(h * 1.10))
    place(canvas, back, round(w * 0.77), round(h * 0.16), -8)
    place(canvas, front, round(w * 0.575), round(h * 0.10), 6)

    # Left: icon + name + tagline, vertically centred.
    icon_px = round(h * 0.25)
    icon = Image.open(ICON).convert("RGB").resize((icon_px, icon_px), Image.LANCZOS)
    icon = rounded(icon, round(icon_px * 0.2237))
    x = round(w * 0.075)
    name_font = ImageFont.truetype(SERIF, round(h * 0.17))
    tag_font = ImageFont.truetype(SERIF, round(h * 0.085))
    sub_font = ImageFont.truetype(SANS, round(h * 0.042))
    block = icon_px + round(h * 0.04) + round(h * 0.17) + round(h * 0.03) + round(h * 0.2) + round(h * 0.07)
    y = (h - block) // 2
    canvas.alpha_composite(icon, (x, y))
    d = ImageDraw.Draw(canvas)
    y += icon_px + round(h * 0.03)
    d.text((x - round(h * 0.006), y), "LifeReel", font=name_font, fill=GOLD)
    y += round(h * 0.2)
    for line in ("One second a day.", "A film every month."):
        d.text((x, y), line, font=tag_font, fill=GOLD)
        y += round(h * 0.1)
    y += round(h * 0.03)
    d.text((x, y), "Made right on your phone.", font=sub_font, fill=MUTED)

    canvas.convert("RGB").resize((W, H), Image.LANCZOS).save(out_path, optimize=True)
    print(out_path)


if __name__ == "__main__":
    main()
