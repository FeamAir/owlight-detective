#!/usr/bin/env python3
"""Zone 9 (first artist), VP-NURS-1: the storm lantern hangs right over the eye, so the panorama's zenith is the
underside of its tin fount (a 14-sided disc in the blockout). Painted here round, as spun tin: dark (its underside
gets no direct light, only what comes back from the floor), fine lathe rings, a soldered seam, the filler screw,
a warm rim where the globe's light grazes the edge, and the globe's glow just showing round it on the ceiling.
  lantern9.py PANO.png GEO.npz OUT.png"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[0] / "r10"))
import vlib  # noqa: E402

src, geo, out = sys.argv[1:4]
A = vlib.load(src); H, W = A.shape[:2]
m = np.load(geo)["o_nurs_lantern"]
S, FOV = 1024, 40.0
v = vlib.view(A, 0.0, 90.0, FOV, S, S)
mv = vlib.view(m[..., None].astype(np.float32) * 255, 0.0, 90.0, FOV, S, S)[..., 0] > 127
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
cy, cx = yy[mv].mean(), xx[mv].mean()
rr = np.hypot(yy - cy, xx - cx)
R = np.percentile(rr[mv & ~nd.binary_erosion(mv, iterations=2)], 95)       # the polygon's corners
r = rr / R; th = np.arctan2(yy - cy, xx - cx)
rng = np.random.default_rng(19)
nz = nd.gaussian_filter(rng.normal(0, 1, (S, S)).astype(np.float32), 1.2); nz /= nz.std()
tin = np.array([44.0, 40.0, 34.0])
lath = 1 + 0.05 * np.sin(r * 160) * np.clip(1 - r, 0, 1) + 0.03 * np.sin(r * 61 + 1.3)
shade = 1 + 0.25 * np.clip((r - 0.2) / 0.8, 0, 1) ** 2 + 0.08 * np.cos(th - 0.7) * r      # floor's bounce, stronger out
col = tin[None, None, :] * (lath * shade * (1 + 0.04 * nz))[..., None]
col *= np.array([1.0, 0.97, 0.92])
# the soldered seam and the beaded rim; the rim lit warm by the globe from above
rim = np.clip(1 - np.abs(r - 0.93) / 0.035, 0, 1)
col = col * (1 - 0.6 * rim[..., None]) + np.array([118.0, 90.0, 60.0]) * 0.6 * rim[..., None] * (0.8 + 0.2 * np.cos(th * 3))[..., None]
seam = np.clip(1 - np.abs(r - 0.62) / 0.012, 0, 1)
col *= (1 - 0.35 * seam)[..., None]
dot = np.clip(1 - np.hypot(yy - cy - 0.18 * R, xx - cx + 0.22 * R) / (0.07 * R), 0, 1)       # filler screw
col = col * (1 - 0.5 * dot[..., None]) + np.array([70.0, 62.0, 50.0]) * 0.5 * dot[..., None]
disc = np.clip((1.0 - r) / 0.012 + 0.5, 0, 1)
# the globe's glow on the ceiling just past the fount's edge
glow = np.clip(np.exp(-((r - 1.0) / 0.35) ** 2), 0, 1) * (r > 1.0)
outside = v * (1 + 0.22 * glow[..., None] * np.array([1.0, 0.85, 0.6]))
res = outside * (1 - disc[..., None]) + col * disc[..., None]
wv = np.clip((1.6 - r) / 0.3, 0, 1)
o = vlib.back(A, res, wv, 0.0, 90.0, FOV, S, S, feather=0)
vlib.save(o, out)
print("lantern fount r %.0f px of %d" % (R, S))
