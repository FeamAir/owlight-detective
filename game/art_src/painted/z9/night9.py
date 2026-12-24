#!/usr/bin/env python3
"""Zone 9 (first artist): a «Ночь 2» frame from the painted room reprojected into the frame's camera (reproj9.py):
its detail is kept and its light replaced by the blockout night frame's (moonlight strips, the dark corners): the
frame's low frequencies over the painting's low frequencies, a cool moonlight tint where the moon falls, a little
film grain. Holes (what the panorama does not see) are filled from round them first. Optional: an open door leaf
painted on a quad of the frame (the door stands ajar in this frame only), walnut with two panels and a handle.
  night9.py REPROJ.png HOLES.png BLK_NIGHT.jpg OUT.jpg [LEAF=x0,y0,x1,y1,x2,y2,x3,y3 (tl,tr,br,bl)] [HANDLE=x,y]"""
import os
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve().parent
rp, hp, bp, out = sys.argv[1:5]
A = np.asarray(Image.open(rp).convert("RGB"), np.float32)
hole = np.asarray(Image.open(hp).convert("L")) > 127
B = np.asarray(Image.open(bp).convert("RGB"), np.float32)
H, W = A.shape[:2]
# holes: normalised convolution at growing scales
w = (~hole).astype(np.float32)
for s in (2, 4, 8, 16, 32):
    if not hole.any():
        break
    num = np.stack([nd.gaussian_filter(A[..., k] * w, s) for k in range(3)], -1); den = nd.gaussian_filter(w, s)
    f = hole & (den > 0.05)
    A[f] = num[f] / den[f, None]; hole &= ~f; w = (~hole).astype(np.float32)
leaf = os.environ.get("LEAF")
if leaf:
    q = np.array([float(v) for v in leaf.split(",")]).reshape(4, 2)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    # inverse bilinear of the quad, by iterating (the quad is near a trapezoid)
    u = (xx - q[0, 0]) / (q[1, 0] - q[0, 0]); v = np.zeros_like(u)
    for _ in range(6):
        top = q[0] + (q[1] - q[0]) * u[..., None]; bot = q[3] + (q[2] - q[3]) * u[..., None]
        v = (yy - top[..., 1]) / np.maximum(bot[..., 1] - top[..., 1], 1e-3)
        lft = q[0] + (q[3] - q[0]) * v[..., None]; rgt = q[1] + (q[2] - q[1]) * v[..., None]
        u = (xx - lft[..., 0]) / np.maximum(rgt[..., 0] - lft[..., 0], 1e-3)
    m = (u >= 0) & (u <= 1) & (v >= 0) & (v <= 1)
    T = np.asarray(Image.open(HERE / "tex" / "walnut.jpg").convert("RGB"), np.float32)
    T = T / T.reshape(-1, 3).mean(0)
    ty = (v * 2.2 * T.shape[0] / 2) % T.shape[0]; tx = (u * 0.9 * T.shape[1] / 2) % T.shape[1]
    g = np.stack([nd.map_coordinates(T[..., k], [ty, tx], order=1, mode="grid-wrap") for k in range(3)], -1)
    # two raised panels: a dark groove and a lit edge round each
    pu = np.minimum(u - 0.16, 0.84 - u) * 0.9
    pv = np.where(v < 0.47, np.minimum(v - 0.08, 0.42 - v), np.minimum(v - 0.53, 0.92 - v)) * 2.1
    d = np.minimum(pu, pv)
    sh = 1 - 0.35 * np.exp(-(d / 0.012) ** 2) + 0.12 * np.exp(-((d - 0.02) / 0.008) ** 2) * (d > 0)
    sh *= 1 - 0.25 * np.exp(-(np.minimum(u, 1 - u) / 0.02) ** 2)
    door = np.array([96.0, 58.0, 36.0]) * g * sh[..., None]
    hd = os.environ.get("HANDLE")
    if hd:
        hx, hy = (float(v_) for v_ in hd.split(","))
        r = np.hypot((xx - hx) / 7.0, (yy - hy) / 4.0)
        hm = r < 1
        door[hm] = np.array([170.0, 130.0, 60.0]) * (0.75 + 0.4 * (1 - r[hm]))[:, None]
    mw = nd.gaussian_filter(m.astype(np.float32), 0.7)[..., None]
    A = A * (1 - mw) + door * mw
# the night light: blockout's low frequencies over the painting's
sg = float(os.environ.get("SIGMA", "9"))
La = A.mean(-1); Lb = B.mean(-1)
la = nd.gaussian_filter(La, sg); lb = nd.gaussian_filter(Lb, sg)
gain = (lb + 0.6) / np.maximum(la, 4.0)
O = A * gain[..., None]
# moonlight tint where the moon falls (the brighter low frequencies of the night frame), warm kept in the dark
moon = np.clip((lb - np.percentile(lb, 60)) / max(np.percentile(lb, 99) - np.percentile(lb, 60), 1e-3), 0, 1)[..., None]
lum = O.mean(-1, keepdims=True)
cool = lum * np.array([0.86, 0.97, 1.18])
O = O * (1 - 0.55 * moon) + cool * 0.55 * moon
O = O * (1 - 0.35 * (1 - moon)) + lum * np.array([1.05, 0.98, 0.92]) * 0.35 * (1 - moon)
gr = nd.gaussian_filter(np.random.default_rng(3).normal(0, 1, (H, W)), 0.6); gr /= gr.std()
O = O + gr[..., None] * 1.2
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out, quality=92)
print(out, "mean", O.mean((0, 1)).round(1), "blockout", B.mean((0, 1)).round(1))
