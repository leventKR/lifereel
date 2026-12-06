"""LifeReel app icon: 3x3 calendar grid, empty centre holding a cream play triangle.

Renders every master file into assets/icon/ (re-run after any tweak):

    python tool/icon/make_icons.py

Then `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`
turn them into the iOS/Android icon sets and launch screens.
"""

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "icon"

SS = 4  # supersampling factor for smooth edges

BACKGROUND = (18, 19, 22)  # #121316
TRIANGLE = (239, 223, 184)  # #EFDFB8, lighter than every cell
# Diagonal gradient, top-left -> bottom-right: "the month fills up".
# The last stop is slightly less saturated than the source art (it read orange).
STOPS = [
    (0.00, (92, 61, 22)),  # #5C3D16 dark bronze
    (0.50, (190, 154, 88)),  # #BE9A58
    (1.00, (242, 204, 118)),  # #F2CC76 light gold
]

GAP_RATIO = 0.18  # gap / cell (from the source art)
CELL_RADIUS = 0.18  # corner radius / cell
TRI_HEIGHT = 0.96  # triangle height / cell (source ~0.87, +10%)
TRI_ASPECT = 0.88  # width / height of an equilateral-ish play glyph
TRI_ROUND = 0.05  # triangle corner radius / cell
TRI_OPTICAL_SHIFT = 0.08  # move right by 8% of its width so it *looks* centred


def gradient(size: int, extent: float) -> Image.Image:
    """Diagonal gradient spanning the grid (not the canvas), so the first cell
    gets the darkest bronze and the last one the lightest gold."""
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    grid = size * extent
    x0 = (size - grid) / 2
    t = (((xx - x0) + (yy - x0)) / (2 * grid)).clip(0, 1)
    img = np.zeros((size, size, 3), np.float32)
    for (t0, c0), (t1, c1) in zip(STOPS, STOPS[1:]):
        m = (t >= t0) & (t <= t1)
        k = ((t - t0) / (t1 - t0))[m][:, None]
        img[m] = np.array(c0) * (1 - k) + np.array(c1) * k
    return Image.fromarray(img.clip(0, 255).astype(np.uint8), "RGB")


def rounded_triangle_mask(size: int, pts, r: float) -> Image.Image:
    """Triangle mask with softly rounded corners: blur a sharp triangle, then
    threshold. Straight edges stay put; only the corners round off."""
    sharp = Image.new("L", (size, size), 0)
    ImageDraw.Draw(sharp).polygon(pts, fill=255)
    soft = sharp.filter(ImageFilter.GaussianBlur(r))
    return soft.point(lambda v: 255 if v >= 128 else 0)


def glyph_masks(size: int, extent: float):
    """Masks for the 8 cells and the triangle; the grid spans `extent` of the canvas."""
    grid = size * extent
    cell = grid / (3 + 2 * GAP_RATIO)
    gap = cell * GAP_RATIO
    x0 = (size - grid) / 2
    cells = Image.new("L", (size, size), 0)
    dc = ImageDraw.Draw(cells)
    for row in range(3):
        for col in range(3):
            if row == 1 and col == 1:
                continue
            left = x0 + col * (cell + gap)
            top = x0 + row * (cell + gap)
            dc.rounded_rectangle(
                [left, top, left + cell, top + cell], radius=cell * CELL_RADIUS, fill=255
            )
    h = cell * TRI_HEIGHT
    w = h * TRI_ASPECT
    cx = size / 2 + w * TRI_OPTICAL_SHIFT
    cy = size / 2
    pts = [(cx - w / 2, cy - h / 2), (cx - w / 2, cy + h / 2), (cx + w / 2, cy)]
    tri = rounded_triangle_mask(size, pts, cell * TRI_ROUND)
    return cells, tri


def render(size: int, extent: float, background) -> Image.Image:
    big = size * SS
    cells, tri = glyph_masks(big, extent)
    grad = gradient(big, extent)
    if background is None:
        base = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    else:
        base = Image.new("RGBA", (big, big), background + (255,))
    base.paste(grad, (0, 0), cells)
    base.paste(Image.new("RGB", (big, big), TRIANGLE), (0, 0), tri)
    return base.resize((size, size), Image.LANCZOS)


def render_mono(size: int, extent: float) -> Image.Image:
    big = size * SS
    cells, tri = glyph_masks(big, extent)
    alpha = Image.fromarray(np.maximum(np.array(cells), np.array(tri)))
    img = Image.new("RGBA", (big, big), (255, 255, 255, 0))
    img.putalpha(alpha)
    return img.resize((size, size), Image.LANCZOS)


def squircle_mask(size: int) -> Image.Image:
    """Approximation of the iOS icon mask, for previews only."""
    big = size * SS
    m = Image.new("L", (big, big), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, big - 1, big - 1], radius=big * 0.2237, fill=255)
    return m.resize((size, size), Image.LANCZOS)


def circle_mask(size: int) -> Image.Image:
    big = size * SS
    m = Image.new("L", (big, big), 0)
    ImageDraw.Draw(m).ellipse([0, 0, big - 1, big - 1], fill=255)
    return m.resize((size, size), Image.LANCZOS)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    # iOS / store master: full-bleed background, ~11% margin each side.
    ios = render(1024, 0.78, BACKGROUND).convert("RGB")
    ios.save(OUT / "app_icon_1024.png")
    ios.resize((512, 512), Image.LANCZOS).save(OUT / "play_store_512.png")

    # Android adaptive foreground (108dp canvas). The grid's rounded corners stay
    # inside the 66dp safe circle, so circle masks (Pixel) don't clip it.
    render(1024, 0.48, None).save(OUT / "android_foreground.png")
    render_mono(1024, 0.48).save(OUT / "android_monochrome.png")

    # Launch screen logo (transparent, tight).
    render(480, 0.92, None).save(OUT / "splash_logo.png")  # @3x on iOS = 160 pt

    # Preview sheet: iOS mask at several sizes + Android circle/squircle masks.
    sheet = Image.new("RGB", (1500, 620), (40, 42, 48))
    x = 30
    for s in (512, 180, 120, 87, 58, 40, 29):
        icon = ios.resize((s, s), Image.LANCZOS)
        sheet.paste(icon, (x, 40 + (512 - s)), squircle_mask(s))
        x += s + 24
    fg = Image.open(OUT / "android_foreground.png").resize((288, 288), Image.LANCZOS)
    # Visible adaptive area is the centre 72/108 of the canvas.
    full = Image.new("RGBA", (432, 432), BACKGROUND + (255,))
    full.alpha_composite(Image.open(OUT / "android_foreground.png").resize((432, 432), Image.LANCZOS))
    visible = full.crop((72, 72, 360, 360)).resize((160, 160), Image.LANCZOS).convert("RGB")
    del fg
    ax = 1500 - 2 * 180 - 20
    sheet.paste(visible, (ax, 380), circle_mask(160))
    sheet.paste(visible, (ax + 180, 380), squircle_mask(160))
    sheet.save(OUT / "preview.png")
    print("written to", OUT)


if __name__ == "__main__":
    main()
