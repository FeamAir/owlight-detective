#!/usr/bin/env python3
"""Zone 9 (first artist): light that a layer throws on painted surfaces (the lamplight of the boudoir falling through the
opened П29 on the nursery floor): the painted frame times the blockout layer's light over the blockout room's, softly.
  spill9.py WORK PART.png SRC OUT [SOFT=4]"""
import sys
import numpy as np, cv2
from PIL import Image
w, part, src, out = sys.argv[1:5]; soft = float(sys.argv[5]) if len(sys.argv) > 5 else 4.0
P = np.asarray(Image.open(f"{w}/P.png").convert("RGB"), np.float32)
B = np.asarray(Image.open(f"{w}/B.png").convert("RGB"), np.float32)
L = np.asarray(Image.open(f"{w}/L.png").convert("RGB"), np.float32)
S = np.asarray(Image.open(src).convert("RGB"), np.float32)
m = (np.asarray(Image.open(part).convert("L")) > 127).astype(np.float32)
r = np.clip(cv2.GaussianBlur(L * m[..., None], (0, 0), 2) / np.maximum(cv2.GaussianBlur(B * m[..., None], (0, 0), 2), 1), 1, 4)
r = 1 + (r - 1) * 0.85
r = cv2.GaussianBlur(r, (0, 0), soft)
mw = cv2.GaussianBlur(m, (0, 0), soft)[..., None]
O = S * (1 - mw) + P * r * mw
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("light ×", r[m > 0.5].mean(0).round(2))
