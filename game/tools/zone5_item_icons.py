#!/usr/bin/env python3
"""Zone 5 bag icons (slice-05-spec 8.1) until the blockout has their models in IconModels (tools/render_icons.sh):
the boiler-room key with its tag, the sundial rod and the spare rod, the seal «a pendulum in a square», the fourth brass
feather. Drawn flat here, then finished by tools/icon_finish.py (crop, fit, outline, shadow) into game/assets/items.
render_icons.sh overwrites them as soon as IconModels has models of the same names.

Usage: python3 game/tools/zone5_item_icons.py [--force]   (by default an existing icon is kept)
"""
from __future__ import annotations

import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icon_finish  # noqa: E402

OUT = Path(__file__).resolve().parent.parent / "assets" / "items"
BRASS = (176, 138, 62, 255)
BRASS_DK = (122, 92, 38, 255)
STEEL = (150, 156, 162, 255)
STEEL_DK = (92, 98, 104, 255)
PAPER = (226, 212, 178, 255)
INK = (52, 44, 36, 255)
N = 512


def _canvas():
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def valve_key():
    im, d = _canvas()
    d.ellipse((60, 190, 190, 320), fill=STEEL, outline=STEEL_DK, width=8)       # the bow
    d.ellipse((100, 230, 150, 280), fill=(0, 0, 0, 0))
    d.rectangle((180, 240, 420, 270), fill=STEEL, outline=STEEL_DK, width=6)    # the long shank
    d.rectangle((380, 270, 420, 330), fill=STEEL, outline=STEEL_DK, width=6)    # the long bit
    d.rectangle((345, 270, 375, 310), fill=STEEL, outline=STEEL_DK, width=6)
    d.line((120, 320, 150, 400), fill=INK, width=4)                             # the tag on a string
    d.rectangle((110, 390, 220, 460), fill=PAPER, outline=INK, width=4)
    d.rounded_rectangle((140, 405, 190, 445), radius=10, outline=INK, width=4)  # a boiler, drawn
    d.line((165, 405, 165, 395), fill=INK, width=4)
    return im


def gnomon(spare: bool):
    im, d = _canvas()
    d.polygon([(120, 380), (400, 380), (140, 110)], fill=BRASS, outline=BRASS_DK)   # the blade
    d.line([(120, 380), (400, 380), (140, 110), (120, 380)], fill=BRASS_DK, width=8)
    d.rectangle((110, 380, 190, 440), fill=BRASS_DK)                                # the square heel
    if spare:
        d.rectangle((60, 440, 460, 470), fill=(120, 110, 96, 255))                  # the cloth it lay on
    return im


def weld_seal():
    im, d = _canvas()
    d.rectangle((215, 80, 295, 300), fill=BRASS, outline=BRASS_DK, width=6)         # the handle
    d.ellipse((150, 280, 360, 460), fill=BRASS, outline=BRASS_DK, width=8)          # the face
    d.rectangle((215, 320, 295, 420), outline=INK, width=8)                         # a pendulum in a square
    d.line((255, 330, 255, 390), fill=INK, width=6)
    d.ellipse((240, 380, 270, 410), fill=INK)
    return im


def feather():
    im, d = _canvas()
    d.line((120, 440, 400, 80), fill=BRASS_DK, width=10)                            # the quill
    d.polygon([(400, 80), (330, 120), (170, 360), (150, 420), (210, 380), (380, 160)], fill=BRASS, outline=BRASS_DK)
    for i in range(6):
        y = 140 + i * 45
        d.line((380 - i * 38, y - 30, 330 - i * 38, y + 10), fill=BRASS_DK, width=4)
    return im


ICONS = {"item_valve_key": valve_key, "item_gnomon": lambda: gnomon(False), "item_gnomon_spare": lambda: gnomon(True),
         "item_weld_seal": weld_seal, "item_feather4": feather}


def main() -> int:
    force = "--force" in sys.argv
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for name, fn in ICONS.items():
            if (OUT / f"{name}.png").exists() and not force:
                continue
            src = Path(tmp) / f"{name}.png"
            fn().save(src)
            icon_finish.finish(src, OUT / f"{name}.png")
            print("icon", name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
