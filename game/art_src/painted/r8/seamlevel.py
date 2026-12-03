#!/usr/bin/env python3
"""Round 8 (artist): a vertical stitching seam between two repainted views in smooth sky/water — no AI.
Per row, the seam column is found near X (±R px, smoothed along the rows) and the brightness/colour step across it
is spread out: half taken off each side, fading over F px. Rows ROW0..ROW1 only, smooth pixels only.
  seamlevel.py IN OUT X R ROW0 ROW1 [F]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
X, R, r0, r1 = map(int, sys.argv[3:7]); F = int(sys.argv[7]) if len(sys.argv) > 7 else 160
L = ndimage.gaussian_filter(a, (3, 2, 0))
g = L.mean(-1)
D = np.abs(g[:, X - R + 4:X + R + 4] - g[:, X - R - 4:X + R - 4])
D = ndimage.uniform_filter1d(D, 41, axis=0)
xs = X - R + np.argmax(D, 1)
xs = ndimage.median_filter(xs, 61).astype(int)
lum = a.mean(-1)
sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 9) - ndimage.uniform_filter(lum, 9) ** 2, 0))
out = a.copy()
for r in range(r0, r1):
    x = xs[r]
    step = L[r, x + 8] - L[r, x - 8]
    if np.abs(step).max() > 40:
        continue
    t = np.arange(F)
    ramp = (1 - t / F)[:, None]
    okR = (sd[r, x:x + F] < 8)[:, None]; okL = (sd[r, x - F:x][::-1] < 8)[:, None]
    out[r, x:x + F] -= step * 0.5 * ramp * okR
    out[r, x - F:x][::-1] += step * 0.5 * ramp * okL
w = ndimage.gaussian_filter((np.abs(out - a).sum(-1) > 0).astype(np.float32), 1)
out = ndimage.gaussian_filter(out, (2, 0, 0)) * w[..., None] + out * (1 - w[..., None])
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=92)
print("seam rows", r1 - r0, "x", int(xs[r0:r1].min()), int(xs[r0:r1].max()))
