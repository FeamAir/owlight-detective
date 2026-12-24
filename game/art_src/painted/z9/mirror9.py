#!/usr/bin/env python3
"""Zone 9 (first artist), VP-BOUD-1: the dressing table's mirror shows the room. Each mirror pixel's ray is
reflected on the glass (x = const), run to the room's box, and the point it meets is looked up in the panorama
itself; old silvering: a little darker, warmer, a soft bloom at the edges.
  mirror9.py PANO.png GEO.npz MESH_ID OUT.png"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[3] / "tools"))
import pano_geom as pg  # noqa: E402

src, geo, mid, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
A = np.asarray(Image.open(src).convert("RGB"), np.float32); H, W = A.shape[:2]
z = np.load(geo); m = z["mesh"] == mid; P = z["xyz"][m].astype(np.float64)
g = pg.load("VP-BOUD-1", 256, "house", HERE.parents[4] / "builds" / "qa_pass" / "house")
E = np.asarray(g.eye, np.float64)
xm = float(np.median(P[:, 0]))
d = P - E; d /= np.linalg.norm(d, axis=1, keepdims=True); d[:, 0] *= -1
box = [(0, 9.38), (0, 16.62), (1, 4.075), (1, 7.24), (2, -71.62), (2, -65.12)]
t = np.full(len(P), np.inf)
for ax, val in box:
    with np.errstate(divide="ignore", invalid="ignore"):
        tt = (val - P[:, ax]) / d[:, ax]
    tt[~np.isfinite(tt) | (tt < 0.05)] = np.inf
    t = np.minimum(t, tt)
Q = P + d * t[:, None]
x, y, _ = pg.project(Q, g.eye, g.heading, W)
col = np.stack([nd.map_coordinates(A[..., k], [y, x % W], order=1, mode="grid-wrap") for k in range(3)], -1)
col = nd.gaussian_filter(col, (1.0, 0))
O = A.copy()
O[m] = col * np.array([0.78, 0.74, 0.66])
edge = m & ~nd.binary_erosion(m, iterations=4)
O[edge] = O[edge] * 0.85
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("mirror", int(m.sum()), "x", xm)
