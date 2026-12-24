#!/usr/bin/env python3
"""Zone 9 (first artist): the 0/360 join where a real edge of the room (a shutter's side, a chair leg) falls exactly
on it. The painted edge is sharper than the blockout's and the join check reads it as a break; those rows only are
softened over a few columns either side, as the renderer's own antialiasing would (seam_check's threshold, 0.8×).
  seam9.py IN.png OUT.png [HALF=3]"""
import sys
import numpy as np
from PIL import Image
src, out = sys.argv[1], sys.argv[2]
k = int(sys.argv[3]) if len(sys.argv) > 3 else 3
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
L = np.asarray(Image.open(src).convert("L"), np.float32)
d = np.abs(L[:, 0] - L[:, -1]); typ = np.median(np.abs(np.diff(L, axis=1)), axis=1)
bad = d > 0.8 * np.maximum(18.0, 4 * typ)
bad = np.convolve(bad.astype(float), np.ones(5), "same") > 0
O = A.copy()
idx = np.r_[np.arange(-2 * k, 0), np.arange(0, 2 * k)] % A.shape[1]       # the columns either side of the join
band = A[:, idx]                                                          # rows × 4k × 3
w = np.exp(-0.5 * (np.arange(-2 * k, 2 * k) + 0.5) ** 2 / (k * k / 2.0))
for j, c in enumerate(idx):
    # each column moves towards the mean across the join, more the nearer it is
    pos = (j - 2 * k + 0.5)
    a = float(np.exp(-0.5 * pos * pos / (k * k)))
    O[bad, c] = A[bad, c] * (1 - a) + (band[bad] * w[None, :, None]).sum(1) / w.sum() * a
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
L2 = np.asarray(Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).convert("L"), np.float32)
d2 = np.abs(L2[:, 0] - L2[:, -1])
print("rows softened", int(bad.sum()), "still over", int((d2 > np.maximum(18.0, 4 * typ)).sum()))
