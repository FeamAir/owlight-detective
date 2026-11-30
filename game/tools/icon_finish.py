#!/usr/bin/env python3
"""Finish the rendered item icons (designer 3.1): crop to the item, fit it to 80 % of a 256×256 canvas, a dark outline
#2A2420 (3 px at 256) so the silhouette reads on any cell, a soft shadow below. Writes <dst>/<asset>.png + .import.

Usage: python3 game/tools/icon_finish.py SRC_DIR DST_DIR
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image, ImageFilter

SIZE = 256
FILL = 0.8
OUTLINE = (0x2A, 0x24, 0x20)
IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n'


def finish(src: Path, dst: Path) -> None:
    im = Image.open(src).convert("RGBA")
    bb = im.getchannel("A").point(lambda a: 255 if a > 10 else 0).getbbox()
    if not bb:
        raise SystemExit(f"{src.name}: empty render")
    im = im.crop(bb)
    k = SIZE * FILL / max(im.size)
    im = im.resize((max(1, round(im.size[0] * k)), max(1, round(im.size[1] * k))), Image.LANCZOS)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ox, oy = (SIZE - im.size[0]) // 2, (SIZE - im.size[1]) // 2 - 6
    # soft shadow below
    a = Image.new("L", (SIZE, SIZE), 0)
    a.paste(im.getchannel("A"), (ox + 4, oy + 10))
    a = a.filter(ImageFilter.GaussianBlur(7)).point(lambda v: int(v * 0.45))
    canvas.paste(Image.new("RGBA", (SIZE, SIZE), (0x2A, 0x24, 0x20, 255)), (0, 0), a)
    # outline: the alpha grown by 3 px
    al = Image.new("L", (SIZE, SIZE), 0)
    al.paste(im.getchannel("A"), (ox, oy))
    ring = al.filter(ImageFilter.MaxFilter(7)).point(lambda v: 255 if v > 40 else 0)
    canvas.paste(Image.new("RGBA", (SIZE, SIZE), OUTLINE + (255,)), (0, 0), ring)
    canvas.alpha_composite(im, (ox, oy))
    canvas.save(dst, optimize=True)
    imp = dst.with_name(dst.name + ".import")
    if not imp.exists():
        imp.write_text(IMPORT)


def main() -> int:
    src, dst = Path(sys.argv[1]), Path(sys.argv[2])
    names = json.loads((src / "icons.json").read_text())
    dst.mkdir(parents=True, exist_ok=True)
    for n in names:
        finish(src / f"{n}.png", dst / f"{n}.png")
    print(f"{len(names)} icons → {dst}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
