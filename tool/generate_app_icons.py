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
    # Separate the Cairo dot from the bowl before recolouring it.
    mask = Image.new("L", (1600, 1600))
    ImageDraw.Draw(mask).text((800, 800), "ف", font=ImageFont.truetype(str(FONT), 1200),
                              fill=255, anchor="mm")
    mask = mask.crop(mask.getbbox())
    split = next(y for y in range(mask.height)
                 if not mask.crop((0, y, mask.width, y + 1)).getbbox())
    dot = mask.crop((0, 0, mask.width, split)).getbbox()
    bowl = mask.crop((0, split, mask.width, mask.height))
    bowl = bowl.crop(bowl.getbbox())
    image = Image.new("RGBA", (1024, 1024), MAGENTA)
    width = 700
    height = round(width * bowl.height / bowl.width)
    top = (1024 - height + 192) // 2
    image.paste(WHITE, (162, top, 862, top + height), bowl.resize((width, height)))
    x = 162 + round(width * (dot[0] + dot[2]) / (2 * mask.width))
    ImageDraw.Draw(image).ellipse((x-72, top-192, x+72, top-48), fill=YELLOW)
    return image.resize((size, size), Image.Resampling.LANCZOS)


def splash(size: int) -> Image.Image:
    mark = render(1024)
    mask = Image.new("L", mark.size)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), 260, fill=255)
    mark.putalpha(mask)
    return mark.resize((size, size), Image.Resampling.LANCZOS)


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
        for night in ("", "night-"):
            directory = out.parent.parent / folder.replace("mipmap-", "drawable-" + night)
            splash(size * 3).save(directory / "splash.png")
            canvas = Image.new("RGBA", (size * 6, size * 6))
            canvas.paste(splash(size * 3), (size * 3 // 2,) * 2)
            canvas.save(directory / "android12splash.png")
        print(out.relative_to(ROOT), size)
    ios_dir = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for scale in (1, 2, 3):
        suffix = "" if scale == 1 else f"@{scale}x"
        for theme in ("", "Dark"):
            splash(144 * scale).save(ios_dir.parent / "LaunchImage.imageset" /
                                     f"LaunchImage{theme}{suffix}.png")
    splash(576).save(ROOT / "assets/images/splash.png")
    canvas.save(ROOT / "assets/images/splash_android12.png")
    for name, size in IOS.items():
        render(size).convert("RGB").save(ios_dir / name)
        print((ios_dir / name).relative_to(ROOT), size)
    render(1024).save(ROOT / "assets/icon/app_icon_1024.png")
    print("assets/icon/app_icon_1024.png 1024")


if __name__ == "__main__":
    main()
