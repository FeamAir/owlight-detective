#!/usr/bin/env python3
"""Old-photo finish for rendered photographs (designer 9.2): sepia toning that keeps the contrast (the key things stay
≥ 30 % apart in brightness), a soft vignette and a little grain. Applied once to the fresh render of
art_src/render_closeups.gd (photo_* close-ups) by tools/render_closeups.sh.

Usage: python3 game/tools/photo_finish.py SRC.jpg DST.jpg
"""
from __future__ import annotations

import sys

import numpy as np
from PIL import Image


def finish(src: str, dst: str) -> None:
    im = np.asarray(Image.open(src).convert("RGB"), dtype=np.float32) / 255.0
    lum = im @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    lum = np.clip((lum - 0.04) / 0.92, 0, 1) ** 0.92                     # a touch more contrast before toning
    tone = np.stack([lum * 1.0 + 0.06, lum * 0.86 + 0.04, lum * 0.66 + 0.02], axis=-1)
    h, w = lum.shape
    yy, xx = np.mgrid[0:h, 0:w]
    r = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2)
    vig = np.clip(1.0 - 0.28 * np.clip(r - 0.55, 0, 1) ** 1.6, 0.6, 1)
    rng = np.random.default_rng(1901)
    grain = rng.normal(0, 0.018, (h, w, 1)).astype(np.float32)
    out = np.clip(tone * vig[..., None] + grain, 0, 1)
    Image.fromarray((out * 255).astype(np.uint8)).save(dst, quality=88, optimize=True)


if __name__ == "__main__":
    finish(sys.argv[1], sys.argv[2])
