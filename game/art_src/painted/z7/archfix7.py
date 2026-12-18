#!/usr/bin/env python3
"""Zone 7 (first artist), VP-ARCH-1 finishing touches on the painted attic:
- the folder by the stove (arch_invoice_folder): its blockout shape back, as worn cardboard (Kontext put its folder
  beside the stove; the place is the blockout's);
- the dust shaft (blockout mesh: a solid glowing slab): what is behind it filled row by row from both sides, then a
  soft beam of dust added (a quarter of the slab's light, feathered, with floating motes).
  archfix7.py PAINT.png BLOCKOUT.jpg GEO.npz OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

paint, blk, geo, out = sys.argv[1:5]
A = np.asarray(Image.open(paint).convert("RGB"), np.float32)
B = np.asarray(Image.open(blk).convert("RGB"), np.float32)
z = np.load(geo)
H, W = A.shape[:2]
rng = np.random.default_rng(3)
# folder
fm = z["o_arch_invoice_folder"]
L = B.mean(-1, keepdims=True)
n = nd.gaussian_filter(rng.normal(0, 1, (H, W)), 0.8)[..., None]
card = L / max(np.median(L[fm]), 1) * np.array([112, 92, 66], np.float32) * (1 + 0.07 * n)
f = nd.gaussian_filter(nd.binary_dilation(fm, iterations=1).astype(np.float32), 0.7)[..., None]
A = A * (1 - f) + card * f
# shaft
sm = z["mesh"] == 7162
sm = nd.binary_dilation(sm, iterations=6) & ~nd.binary_dilation(z["o_arch_board"] | z["o_arch_skylight"], iterations=1)
F = A.copy()
for r in np.nonzero(sm.any(1))[0]:
    xs = np.nonzero(sm[r])[0]
    x0, x1 = xs.min() - 1, xs.max() + 1
    a, b = A[r, max(x0 - 3, 0):x0 + 1].mean(0), A[r, x1:x1 + 4].mean(0)
    t = np.linspace(0, 1, x1 - x0 + 1)[:, None]
    F[r, x0:x1 + 1] = a * (1 - t) + b * t
# keep texture: add back high-pass from a shifted copy of the neighbourhood
hp = A - np.stack([nd.gaussian_filter(A[..., k], 3) for k in range(3)], -1)
sh = np.roll(hp, 40, 1)
F = np.where(sm[..., None], F + sh, A)
Fb = np.stack([nd.gaussian_filter1d(F[..., k], 3, axis=1) for k in range(3)], -1)
F = np.where(sm[..., None], Fb + sh * 0.6, F)
glow = nd.gaussian_filter(nd.binary_erosion(sm, iterations=5).astype(np.float32), 9)
motes = (rng.random((H, W)) > 0.9993).astype(np.float32)
motes = nd.gaussian_filter(motes, 0.9) * 1.6
beam = (glow * 0.30 + motes * glow)[..., None] * np.array([235, 228, 210], np.float32) / 255 * 255
A = F + beam * (1 - F / 300)
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(sm.sum()))
