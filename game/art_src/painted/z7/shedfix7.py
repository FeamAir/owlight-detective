#!/usr/bin/env python3
"""Zone 7 (first artist), VP-SHED-1 finishing touches:
- the net by the door (shed_search_net): the wall under it from the boards 240 px to the right (same rows, the boards
  are vertical), then a hemp net drawn exactly in the blockout's outline (border cord + diamond mesh + its shadow),
  so the outline the search close-up is cut against stays the blockout's;
- the slip water: Kontext put a reflection of trees in it (there are none under the roof) — dark green water with a
  soft glint of the water gate instead.
  The net hangs on a dark backing board (the blockout's panel), so no daylight gaps show through it.
  shedfix7.py PAINT.png GEO.npz OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

paint, geo, out = sys.argv[1:4]
A = np.asarray(Image.open(paint).convert("RGB"), np.float32).copy()
z = np.load(geo)
H, W = A.shape[:2]
rng = np.random.default_rng(9)
# --- the net
n = z["o_shed_search_net"]
nd2 = nd.binary_dilation(n, iterations=4)
A[nd2] = np.roll(A, -240, 1)[nd2]
# a tarred backing board behind the net (the blockout's panel): no daylight gaps through it
bk = np.stack([nd.gaussian_filter1d(A[..., k], 14, axis=1) for k in range(3)], -1) * 0.62
fb = nd.gaussian_filter(n.astype(np.float32), 0.8)[..., None]
A = A * (1 - fb) + bk * fb
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
dx = nd.gaussian_filter(rng.normal(0, 1, (H, W)), 9) * 40
P = 30.0
u, v = xx + dx * 0.25, yy + np.abs(dx) * 0.35
d1 = np.abs(np.mod(u + v, P) - P / 2)
d2 = np.abs(np.mod(u - v, P) - P / 2)
cord = np.clip(1.5 - np.minimum(P / 2 - d1, P / 2 - d2), 0, 1)       # lines where d≈P/2
inner = nd.binary_erosion(n, iterations=3)
edge = n & ~nd.binary_erosion(n, iterations=4)
cm = np.where(inner, cord, 0) + edge * 1.0
cm = np.clip(nd.gaussian_filter(cm, 0.5), 0, 1)
sh = nd.shift(cm, (3, 2), order=1) * n
L = A.mean(-1, keepdims=True)
A = A * (1 - 0.35 * sh[..., None])
tone = (1 + 0.15 * nd.gaussian_filter(rng.normal(0, 1, (H, W)), 1.0))[..., None]
hemp = np.array([70, 58, 44], np.float32) * tone
A = A * (1 - cm[..., None]) + hemp * cm[..., None]
# --- the slip water
y = z["xyz"][..., 1]
box = np.zeros((H, W), bool); box[1350:1700, 3300:3900] = True
wm = np.isfinite(y) & (y < -6.55) & (np.abs(z["normal"][..., 1]) > 0.9) & box & ~nd.binary_dilation(z["o_shed_watergate"], iterations=2)
Lw = nd.gaussian_filter(A.mean(-1), 6)
base = np.array([22, 32, 30], np.float32)[None, None] * (0.8 + 0.4 * (Lw / max(Lw[wm].mean(), 1)))[..., None]
rip = nd.gaussian_filter(rng.normal(0, 1, (H, W)), (1.0, 6.0))
val = base * (1 + 0.12 * rip[..., None])
f = nd.gaussian_filter(wm.astype(np.float32), 1.0)[..., None]
A = A * (1 - f * 0.92) + val * f * 0.92
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(n.sum()), int(wm.sum()))
