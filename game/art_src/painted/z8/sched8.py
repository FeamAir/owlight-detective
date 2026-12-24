#!/usr/bin/env python3
"""Zone 8, VP-SEC-1: the framed schedule (HS-SEC-SCHEDULE) as a clean ruled sheet — no writing (the text is the
document screen). Inside the blockout frame: cream paper under glass, a header band, 7 ruled rows, 3 column lines,
the room light kept (low-pass of the painted pixels).  sched8.py PANO.png GEO.npz OUT.png"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r10"))
import vlib  # noqa: E402

src, geo, out = sys.argv[1:4]
A = vlib.load(src); z = np.load(geo)
Y, P, F, S = 97.5, 0.5, 14.0, 1024
m = vlib.view(z["o_sec_schedule"][..., None].astype(np.float32).repeat(3, -1) * 255, Y, P, F, S, S)[..., 0] > 127
v = vlib.view(A, Y, P, F, S, S)
ys, xs = np.nonzero(m); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
fw = int((x1 - x0) * 0.09)
inner = np.zeros_like(m); inner[y0 + fw:y1 - fw, x0 + fw:x1 - fw] = True
inner &= nd.binary_erosion(m, iterations=fw)
iy, ix = np.nonzero(inner); a0, a1, b0, b1 = ix.min(), ix.max(), iy.min(), iy.max()
paper = np.array([138, 128, 106], np.float32)
light = nd.gaussian_filter(v.mean(-1), 30)
light = light / np.median(light[inner])
img = np.ones((S, S, 3), np.float32) * paper
ink = np.array([62, 54, 46], np.float32)
hh = b1 - b0; ww = a1 - a0
lines = np.zeros((S, S), np.float32)
hb = b0 + int(hh * 0.13)
lines[hb - 2:hb + 2, a0 + 6:a1 - 6] = 1.0                    # under the header
for k in range(1, 8):
    yy = hb + int((hh * 0.87 - 8) * k / 8)
    lines[yy - 1:yy + 1, a0 + 6:a1 - 6] = 0.6
for f in (0.28, 0.55, 0.78):
    xx = a0 + int(ww * f)
    lines[hb:b1 - 6, xx - 1:xx + 1] = 0.5
lines = nd.gaussian_filter(lines, 0.8)
rng = np.random.default_rng(5)
img = img * (1 + nd.gaussian_filter(rng.normal(0, 0.03, (S, S)), 3)[..., None])
img = img * (1 - lines[..., None]) + ink * lines[..., None]
img *= np.clip(light, 0.6, 1.4)[..., None]
img += 12 * np.clip(1 - np.abs(np.arange(S)[None, :] - (a0 + ww * 0.7)) / (ww * 0.2), 0, 1)[..., None] * 0.6  # glass sheen
w = nd.gaussian_filter(inner.astype(np.float32), 1.2)
o = vlib.back(A, img, w, Y, P, F, S, S, feather=0)
vlib.save(o, out); print("sheet", a0, a1, b0, b1)
