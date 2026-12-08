"""앱 아이콘 PNG를 Android·iOS 크기별로 만든다.

원본: assets/app_icon/ (assets/icons/app_icon.svg 에서 뽑은 1024px PNG)
  icon.png            모서리까지 꽉 찬 사각형 (iOS)
  icon_rounded.png    둥근 사각형 (Android 7 이하)
  icon_foreground.png 우산만, 투명 배경 (Android 8 이상 적응형 전경)

실행: python tool/generate_app_icons.py  (Pillow 필요)
"""
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "app_icon"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"

DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def resized(image, size):
    return image.resize((size, size), Image.LANCZOS)


def main():
    full = Image.open(SRC / "icon.png").convert("RGB")
    rounded = Image.open(SRC / "icon_rounded.png").convert("RGBA")
    foreground = Image.open(SRC / "icon_foreground.png").convert("RGBA")

    for name, scale in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(exist_ok=True)
        resized(rounded, round(48 * scale)).save(folder / "ic_launcher.png")
        resized(foreground, round(108 * scale)).save(
            folder / "ic_launcher_foreground.png"
        )

    contents = json.loads((IOS / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        points = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        resized(full, round(points * scale)).save(IOS / entry["filename"])


if __name__ == "__main__":
    main()
