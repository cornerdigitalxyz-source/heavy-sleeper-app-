"""Draws the Wakara symbol (crescent moon over a horizon arc) and writes every
app icon size for Android and iOS, in the brand palette.

The app icon keeps the logo's night look: deep navy background, lavender-to-peach
crescent, lavender horizon. (The in-app day theme uses emerald/cream/gold; see
app/lib/core/theme/app_theme.dart.)
Run from the repo root: python3 tools/generate_brand_assets.py
"""
import json
import os

from PIL import Image, ImageChops, ImageDraw

NAVY = (0x14, 0x1C, 0x3A)
LAVENDER = (0xB9, 0xA7, 0xFF)
PEACH = (0xFF, 0xD3, 0xB6)
ROOT = os.path.join(os.path.dirname(__file__), "..")
APP = os.path.join(ROOT, "app")


def _vertical_gradient(size, top, bottom):
    w, h = size
    grad = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / max(1, h - 1)
        grad.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return grad.resize((w, h))


def symbol(size):
    """Transparent RGBA symbol filling a size x size canvas."""
    s = size * 4  # supersample for smooth edges
    # Crescent: a disc with an offset disc removed, opening to the upper right.
    cx, cy, r = s * 0.46, s * 0.44, s * 0.27
    outer = Image.new("L", (s, s), 0)
    ImageDraw.Draw(outer).ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    ir = r * 0.9
    ix, iy = cx + r * 0.3, cy - r * 0.26
    inner = Image.new("L", (s, s), 0)
    ImageDraw.Draw(inner).ellipse((ix - ir, iy - ir, ix + ir, iy + ir), fill=255)
    crescent = ImageChops.subtract(outer, inner)

    # Horizon: a thin dome-shaped sliver, thickest in the middle.
    hw, hy = s * 0.42, s * 0.735
    a = Image.new("L", (s, s), 0)
    ImageDraw.Draw(a).ellipse((s / 2 - hw, hy - s * 0.05, s / 2 + hw, hy + s * 0.25), fill=255)
    b = Image.new("L", (s, s), 0)
    ImageDraw.Draw(b).ellipse((s / 2 - hw * 1.04, hy - s * 0.035, s / 2 + hw * 1.04, hy + s * 0.29), fill=255)
    horizon = ImageChops.subtract(a, b)
    # The moon sits on the horizon: hide the part of the crescent below the arc.
    crescent = ImageChops.subtract(crescent, a)

    out = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    out.paste(_vertical_gradient((s, s), LAVENDER, PEACH), (0, 0), crescent)
    out.paste(Image.new("RGB", (s, s), LAVENDER), (0, 0), horizon)
    return out.resize((size, size), Image.LANCZOS)


def icon(size, inset=0.0):
    """Square navy icon with the symbol. iOS rounds the corners itself."""
    bg = Image.new("RGBA", (size, size), NAVY + (255,))
    inner = int(size * (1 - 2 * inset))
    sym = symbol(inner)
    bg.alpha_composite(sym, ((size - inner) // 2, (size - inner) // 2))
    return bg.convert("RGB")


def write_android():
    res = os.path.join(APP, "android", "app", "src", "main", "res")
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for density, px in legacy.items():
        d = os.path.join(res, f"mipmap-{density}")
        os.makedirs(d, exist_ok=True)
        icon(px, inset=0.04).save(os.path.join(d, "ic_launcher.png"))
        # Adaptive icon foreground: 108dp canvas, symbol inside the 66dp safe zone.
        fg_px = int(px * 108 / 48)
        canvas = Image.new("RGBA", (fg_px, fg_px), (0, 0, 0, 0))
        sym_px = int(fg_px * 66 / 108)
        canvas.alpha_composite(symbol(sym_px), ((fg_px - sym_px) // 2, (fg_px - sym_px) // 2))
        canvas.save(os.path.join(d, "ic_launcher_foreground.png"))
    anydpi = os.path.join(res, "mipmap-anydpi-v26")
    os.makedirs(anydpi, exist_ok=True)
    with open(os.path.join(anydpi, "ic_launcher.xml"), "w") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <background android:drawable="@color/ic_launcher_background" />\n'
            '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
            '    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />\n'
            "</adaptive-icon>\n"
        )
    values = os.path.join(res, "values")
    with open(os.path.join(values, "ic_launcher_background.xml"), "w") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
            '    <color name="ic_launcher_background">#141C3A</color>\n</resources>\n'
        )


def write_ios():
    d = os.path.join(APP, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
    with open(os.path.join(d, "Contents.json")) as f:
        contents = json.load(f)
    for img in contents["images"]:
        name = img.get("filename")
        if not name:
            continue
        pts = float(img["size"].split("x")[0])
        scale = int(img["scale"].rstrip("x"))
        icon(int(round(pts * scale)), inset=0.04).save(os.path.join(d, name))


def write_brand():
    d = os.path.join(APP, "assets", "brand")
    os.makedirs(d, exist_ok=True)
    symbol(512).save(os.path.join(d, "wakara_symbol.png"))
    icon(1024, inset=0.04).save(os.path.join(d, "wakara_icon_1024.png"))


if __name__ == "__main__":
    write_android()
    write_ios()
    write_brand()
    print("brand assets written")
