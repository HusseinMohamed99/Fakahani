#!/usr/bin/env python3
"""Generate Fakahani launcher icons (magenta fa monogram) as PNGs.

Run from the repo root on a machine with Pillow:
    python3 tool/generate_app_icons.py

Uses the bundled Cairo-Black font so the Arabic letter renders correctly.
Writes Android legacy mipmap PNGs and the full iOS AppIcon set.
The Android adaptive icon (API 26+) is vector XML and needs no generation.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT = ROOT / "assets/fonts/Cairo-Black.ttf"
MAGENTA = (162, 28, 175, 255)  # #A21CAF
YELLOW = (250, 204, 21, 255)  # #FACC15
WHITE = (255, 255, 255, 255)


def render(size: int) -> Image.Image:
    img = Image.new("RGBA", (size, size), MAGENTA)
    draw = ImageDraw.Draw(img)
    font = ImageFont.truetype(str(FONT), int(size * 0.62))
    draw.text((size / 2, size * 0.56), "ف", font=font, fill=WHITE, anchor="mm")
    r = size * 0.055
    cx, cy = size / 2, size * 0.27
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=YELLOW)
    return img


ANDROID = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
IOS = {
    "AppIcon-20@2x.png": 40, "AppIcon-20@3x.png": 60,
    "AppIcon-20~ipad.png": 20, "AppIcon-20@2x~ipad.png": 40,
    "AppIcon-29.png": 29, "AppIcon-29@2x.png": 58, "AppIcon-29@3x.png": 87,
    "AppIcon-29~ipad.png": 29, "AppIcon-29@2x~ipad.png": 58,
    "AppIcon-40@2x.png": 80, "AppIcon-40@3x.png": 120,
    "AppIcon-40~ipad.png": 40, "AppIcon-40@2x~ipad.png": 80,
    "AppIcon-60@2x~car.png": 120, "AppIcon-60@3x~car.png": 180,
    "AppIcon-83.5@2x~ipad.png": 167,
    "AppIcon@2x.png": 120, "AppIcon@3x.png": 180,
    "AppIcon~ipad.png": 76, "AppIcon@2x~ipad.png": 152,
    "AppIcon~ios-marketing.png": 1024, "Icon-App-1024x1024@1x.png": 1024,
}


def main() -> None:
    for folder, size in ANDROID.items():
        out = ROOT / "android/app/src/main/res" / folder / "ic_launcher.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        render(size).save(out)
        print(out.relative_to(ROOT), size)
    ios_dir = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for name, size in IOS.items():
        render(size).convert("RGB").save(ios_dir / name)
        print((ios_dir / name).relative_to(ROOT), size)
    render(1024).save(ROOT / "assets/icon/app_icon_1024.png")
    print("assets/icon/app_icon_1024.png 1024")


if __name__ == "__main__":
    main()
