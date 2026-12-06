"""LifeReel app icon: 3x3 calendar grid with a big play triangle cutting through it.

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
TRIANGLE_STOPS = [  # play glyph: one step lighter than the cells so it reads at 29 px
    (0.00, (226, 196, 128)),
    (1.00, (250, 230, 182)),
]
# Diagonal gradient, top-left -> bottom-right: "the month fills up".
STOPS = [
    (0.00, (120, 84, 38)),  # #785426 bronze
    (0.50, (196, 160, 96)),  # #C4A060
    (1.00, (238, 204, 128)),  # #EECC80 light gold
]

GAP_RATIO = 0.16  # gap / cell
CELL_RADIUS = 0.20  # corner radius / cell
TRI_HEIGHT = 0.56  # triangle height / grid size: big, it cuts into neighbours
TRI_ASPECT = 0.90  # width / height
TRI_ROUND = 0.06  # triangle corner radius / cell
MOAT = 1.0  # dark outline around the triangle, in gaps
BEVEL = 0.10  # strength of the soft top-left highlight / bottom-right shade


def gradient(size: int, extent: float, stops) -> np.ndarray:
    """Diagonal gradient spanning the grid (not the canvas)."""
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    grid = size * extent
    x0 = (size - grid) / 2
    t = (((xx - x0) + (yy - x0)) / (2 * grid)).clip(0, 1)
    img = np.zeros((size, size, 3), np.float32)
    for (t0, c0), (t1, c1) in zip(stops, stops[1:]):
        m = (t >= t0) & (t <= t1)
        k = ((t - t0) / (t1 - t0))[m][:, None]
        img[m] = np.array(c0) * (1 - k) + np.array(c1) * k
    return img


def rounded_polygon_mask(size: int, pts, r: float) -> Image.Image:
    """Polygon with softly rounded corners: blur a sharp one, then threshold."""
    sharp = Image.new("L", (size, size), 0)
    ImageDraw.Draw(sharp).polygon(pts, fill=255)
    soft = sharp.filter(ImageFilter.GaussianBlur(r))
    return soft.point(lambda v: 255 if v >= 128 else 0)


def grow_triangle(pts, d: float):
    """Offset a triangle outward by d: scale it about its incentre."""
    (ax, ay), (bx, by), (cx, cy) = pts
    a = np.hypot(bx - cx, by - cy)
    b = np.hypot(ax - cx, ay - cy)
    c = np.hypot(ax - bx, ay - by)
    per = a + b + c
    ix, iy = (a * ax + b * bx + c * cx) / per, (a * ay + b * by + c * cy) / per
    s = per / 2
    r = np.sqrt(s * (s - a) * (s - b) * (s - c)) / s
    k = (r + d) / r
    return [(ix + (x - ix) * k, iy + (y - iy) * k) for x, y in pts]


def glyph_masks(size: int, extent: float):
    """Masks for the cells (with the triangle's moat cut out) and the triangle."""
    grid = size * extent
    cell = grid / (3 + 2 * GAP_RATIO)
    gap = cell * GAP_RATIO
    x0 = (size - grid) / 2
    cells = Image.new("L", (size, size), 0)
    dc = ImageDraw.Draw(cells)
    for row in range(3):
        for col in range(3):
            if row == 1 and col == 1:
                continue  # hidden under the triangle
            left = x0 + col * (cell + gap)
            top = x0 + row * (cell + gap)
            dc.rounded_rectangle(
                [left, top, left + cell, top + cell], radius=cell * CELL_RADIUS, fill=255
            )
    h = grid * TRI_HEIGHT
    w = h * TRI_ASPECT
    left = x0 + cell + gap  # flat side lines up with the middle column
    cy = size / 2
    pts = [(left, cy - h / 2), (left, cy + h / 2), (left + w, cy)]
    tri = rounded_polygon_mask(size, pts, cell * TRI_ROUND)
    moat = rounded_polygon_mask(size, grow_triangle(pts, gap * MOAT), cell * TRI_ROUND * 2)
    cells = Image.fromarray(np.where(np.array(moat) > 0, 0, np.array(cells)).astype(np.uint8))
    return cells, tri


def bevel(rgb: np.ndarray, mask: Image.Image, cell_px: float) -> np.ndarray:
    """Soft emboss: lighten edges facing the top-left, darken bottom-right."""
    r = max(1.0, cell_px * 0.06)
    b = np.array(mask.filter(ImageFilter.GaussianBlur(r)), np.float32) / 255
    o = max(1, int(r))
    light = b - np.roll(b, (o, o), axis=(0, 1))  # >0 where the edge faces top-left
    return rgb * (1 + BEVEL * 4 * light[..., None])


def render(size: int, extent: float, background) -> Image.Image:
    big = size * SS
    cells, tri = glyph_masks(big, extent)
    cell_px = big * extent / (3 + 2 * GAP_RATIO)
    if background is None:
        base = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    else:
        base = Image.new("RGBA", (big, big), background + (255,))
    for mask, stops in ((cells, STOPS), (tri, TRIANGLE_STOPS)):
        rgb = bevel(gradient(big, extent, stops), mask, cell_px)
        layer = Image.fromarray(rgb.clip(0, 255).astype(np.uint8), "RGB")
        base.paste(layer, (0, 0), mask)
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
