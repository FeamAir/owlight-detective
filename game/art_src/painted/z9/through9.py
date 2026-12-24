#!/usr/bin/env python3
"""Zone 9 (first artist): what one panorama sees of the next room through a doorway, taken from that room's own
painted panorama, so the two agree (the boudoir sees the nursery through the open П29). Each pixel's world point
(the geometry pass) is projected into the other viewpoint; it is used where that viewpoint sees the same point
(its own depth agrees), elsewhere the pixel stays.
  through9.py PANO.png GEO.npz OTHER.png OTHER_VP OUT.png X0,X1,Y0,Y1,Z0,Z1 [VP]"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[3] / "tools"))
import pano_geom as pg  # noqa: E402

src, geo, other, ovp, out, box = sys.argv[1:7]
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
Ob = np.asarray(Image.open(other).convert("RGB"), np.float32)
z = np.load(geo); P = z["xyz"]; H, W = A.shape[:2]
b = [float(v) for v in box.split(",")]
inb = np.isfinite(P).all(-1)
with np.errstate(invalid="ignore"):
    inb &= (P[..., 0] > b[0]) & (P[..., 0] < b[1]) & (P[..., 1] > b[2]) & (P[..., 1] < b[3]) & (P[..., 2] > b[4]) & (P[..., 2] < b[5])
g = pg.load(ovp, Ob.shape[1], "house", HERE.parents[4] / "builds" / "qa_pass" / "house")
x, y, d = pg.project(P[inb], g.eye, g.heading, Ob.shape[1])
ix = np.clip(np.round(x).astype(int) % Ob.shape[1], 0, Ob.shape[1] - 1); iy = np.clip(np.round(y).astype(int), 0, Ob.shape[0] - 1)
seen = np.abs(g.rng[iy, ix] - d) < 0.04 * d + 0.05
col = np.stack([nd.map_coordinates(Ob[..., k], [y, x % Ob.shape[1]], order=1, mode="grid-wrap") for k in range(3)], -1)
m = np.zeros((H, W), bool); m[np.nonzero(inb)[0][seen], np.nonzero(inb)[1][seen]] = True
new = A.copy(); new[m] = col[seen]
# a pixel the other room does not see keeps its own; the edge is softened by one pixel
w = nd.gaussian_filter(m.astype(np.float32), 0.6)[..., None]
w = np.where(m[..., None], 1.0, w * inb[..., None])
Image.fromarray(np.clip(A * (1 - w) + new * w, 0, 255).astype(np.uint8)).save(out)
print("through", int(inb.sum()), "seen", int(seen.sum()))
