#!/usr/bin/env python3
"""Zone 8, VP-SEC-1: surface detail in world coordinates where the material pass left plain colour (a smooth
surface reads as CG): the green carpet gets wool (fine fibre noise and a soft mottle of wear), a narrow darker
border band with a thin light line; the boards round it their joints; the plaster ceiling a trowelled
unevenness. Colour and light stay the painted ones (multiplicative detail only).
  texture8.py PANO.png GEO.npz OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, geo, out = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB"), np.float32); z = np.load(geo)
M = z["mesh"]; P = np.nan_to_num(z["xyz"]); X, Y, Zc = P[..., 0], P[..., 1], P[..., 2]
fin = np.isfinite(z["rng"]) & (M > 0)
objs = np.zeros(fin.shape, bool)
for k in z.files:
    if k.startswith("o_"):
        objs |= z[k]
objs = nd.binary_dilation(objs, iterations=2)
rng = np.random.default_rng(88)
NZ = nd.gaussian_filter(rng.normal(0, 1, (1024, 1024)).astype(np.float32), 0.8, mode="wrap"); NZ /= NZ.std()
NS = nd.gaussian_filter(rng.normal(0, 1, (512, 512)).astype(np.float32), 5.0, mode="wrap"); NS /= NS.std()
fx = np.hypot(np.gradient(X, axis=1), np.gradient(Zc, axis=1)); fz = np.hypot(np.gradient(X, axis=0), np.gradient(Zc, axis=0))
foot = np.clip(np.maximum(fx, fz), 1e-4, 0.05)
fade = lambda f0: np.clip(1 - (foot - f0) / (2 * f0), 0, 1)
tex = lambda T, u, v, s: nd.map_coordinates(T, [(v * s) % T.shape[0], (u * s) % T.shape[1]], order=1, mode="grid-wrap")
g = np.ones(A.shape[:2], np.float32)
carpet = fin & ~objs & (M == 5650)
# carpet x 12.32..15.28, z -66.48..-59.52: border band 0.22 m, a thin line inside it
d = np.minimum(np.minimum(X - 12.32, 15.28 - X), np.minimum(Zc + 66.48, -59.52 - Zc))
band = (d < 0.22).astype(np.float32) * 0.18 - (np.abs(d - 0.26) < 0.015).astype(np.float32) * 0.12
wool = 0.09 * tex(NZ, X, Zc, 260) * fade(0.003) + 0.07 * tex(NS, X, Zc, 25)
g = np.where(carpet, (1 - band) * (1 + wool), g)
boards = fin & ~objs & (M == 5621)
bw = 0.11; fr = (X / bw) % 1
joint = np.clip(1 - np.minimum(fr, 1 - fr) * bw / np.maximum(foot, 0.003), 0, 1) * np.clip(0.004 / foot, 0.3, 1)
row = np.floor(X / bw)
gb = (1 + 0.06 * np.sin(row * 7.7)) * (1 + 0.06 * tex(NZ, Zc * 0.2, X * 4, 40) * fade(0.004)) * (1 - 0.35 * joint)
g = np.where(boards, gb, g)
cy = np.percentile(Y[fin], 99)
ceil = fin & ~objs & (Y > cy - 0.03)
gc = 1 + 0.035 * tex(NS, X, Zc, 9) + 0.02 * tex(NZ, X, Zc, 60) * fade(0.004)
g = np.where(ceil, gc, g)
g = nd.gaussian_filter(g, 0.5)
O = A * g[..., None]
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out); print("carpet", carpet.sum(), "boards", boards.sum(), "ceil", ceil.sum())
