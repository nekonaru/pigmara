"""Builds every launcher icon from the Pigmara brand renders.

Inputs (committed brand assets):
    brand/app-icon-1024.png            full icon with the cream tile
    brand/app-icon-foreground-1024.png transparent adaptive foreground

Outputs:
    android/app/src/main/res/mipmap-*/ic_launcher.png
    android/app/src/main/res/mipmap-*/ic_launcher_foreground.png
    ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png

Run from the repository root:
    python tool/generate_icons.py
"""

import json
import os
import re

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

ANDROID_DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}


def resize(src, size):
    return src.resize((size, size), Image.LANCZOS)


def main():
    icon = Image.open(os.path.join(ROOT, "brand", "app-icon-1024.png")).convert("RGBA")
    fg = Image.open(
        os.path.join(ROOT, "brand", "app-icon-foreground-1024.png")
    ).convert("RGBA")

    res = os.path.join(ROOT, "android", "app", "src", "main", "res")
    for density, scale in ANDROID_DENSITIES.items():
        folder = os.path.join(res, f"mipmap-{density}")
        os.makedirs(folder, exist_ok=True)
        resize(icon, round(48 * scale)).save(os.path.join(folder, "ic_launcher.png"))
        resize(fg, round(108 * scale)).save(
            os.path.join(folder, "ic_launcher_foreground.png")
        )
        print(f"android mipmap-{density} done")

    ios_dir = os.path.join(
        ROOT, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset"
    )
    with open(os.path.join(ios_dir, "Contents.json"), encoding="utf-8") as f:
        contents = json.load(f)
    for entry in contents.get("images", []):
        filename = entry.get("filename")
        size = entry.get("size")
        if not filename or not size:
            continue
        base = float(size.split("x")[0])
        scale = float(re.sub("[^0-9.]", "", entry.get("scale", "1x")))
        px = round(base * scale)
        resize(icon, px).save(os.path.join(ios_dir, filename))
    print("ios app icon set done")

    store = resize(icon, 512)
    store.save(os.path.join(ROOT, "brand", "app-icon-512.png"))
    print("brand/app-icon-512.png done")


if __name__ == "__main__":
    main()
