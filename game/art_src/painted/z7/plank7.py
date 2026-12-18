#!/usr/bin/env python3
"""Zone 7 (first artist): straight plank strip from the floor texture — level the boards (they lean 2.6°),
cut two clean boards (no joint inside), make each wrap along its length only, stack them.
  plank7.py tex_floor.png plank.png"""
import sys
import numpy as np
from PIL import Image

src, out = sys.argv[1:3]
im = Image.open(src).convert("RGB").rotate(-2.6, Image.BICUBIC)
A = np.asarray(im, np.float32)
rows = []
for y0, y1, x0 in ((84, 172, 120), (212, 296, 20)):   # the first board from past its knot
    b = Image.fromarray(A[y0:y1, x0:490].astype(np.uint8)).resize((512, 64), Image.LANCZOS)
    T = np.asarray(b, np.float32)
    R = np.roll(T, 256, 1)
    xx = np.minimum(np.arange(512), 511 - np.arange(512))[None, :] / 256
    m = np.clip(xx / 0.35, 0, 1)[..., None]
    T = T * m + R * (1 - m)
    T = T / T.mean((0, 1)) * A.mean((0, 1))
    rows.append(T)
Image.fromarray(np.clip(np.concatenate(rows), 0, 255).astype(np.uint8)).save(out)
print("ok", out)
