#!/usr/bin/env python3
"""Zone 5 (first artist): world-mapped planes (rich5.py) over the one-picture paint — floor, ceiling and walls from RICH
(straight boards and stones, no pole bending), toned halfway to the paint's low frequencies; objects keep the paint.
  planes5.py PAINT.png RICH.png MASKS.npz OUT.png [sigma=60] [k=0.5] [keep.npy: pixels that stay the paint]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
A = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
R = np.asarray(Image.open(sys.argv[2]).convert("RGB").resize((A.shape[1], A.shape[0]), Image.LANCZOS), np.float32)
M = np.load(sys.argv[3]); out = sys.argv[4]
sig = float(sys.argv[5]) if len(sys.argv) > 5 else 60.0
k = float(sys.argv[6]) if len(sys.argv) > 6 else 0.5
pl = M["floor"] | M["ceil"] | M["wall"] | (M["tops"] if "tops" in M.files else False)
if len(sys.argv) > 7:
    pl &= ~np.load(sys.argv[7])
lo = lambda a, s: np.stack([nd.gaussian_filter(a[..., c], s) for c in range(3)], -1)
mm = nd.binary_erosion(pl, iterations=2)
w = nd.gaussian_filter(mm.astype(np.float32), sig)[..., None] + 1e-4
g = np.clip((lo(A * mm[..., None], sig) / w) / np.maximum(lo(R * mm[..., None], sig) / w, 1), 0.5, 2.0)
T = R * (1 - k + k * g)
f = nd.gaussian_filter(mm.astype(np.float32), 1.2)[..., None]
Image.fromarray(np.clip(A * (1 - f) + T * f, 0, 255).astype(np.uint8)).save(out)
print("ok", out)
