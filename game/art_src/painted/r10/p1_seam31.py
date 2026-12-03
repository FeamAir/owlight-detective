#!/usr/bin/env python3
"""Round 10 (artist): PATH-1, the vertical join near yaw 31° (first frame of the point and the intro shot, QA r7 Д1):
Kontext could not heal it (it reframes or keeps the join). In a view across the join, a 70 px band around it is
rebuilt: sky by push-pull from clean sky only (the cut tips of the bare branches fade into sky), hills and water row
by row from both sides (their structure is horizontal); row interpolation also evens out the exposure step;
the image is written back only in the band. No AI.
  p1_seam31.py PANO_IN PANO_OUT [DEBUG.jpg]"""
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vlib import back, load, pushpull, rowfill, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = 31, 2, 40, 1024, 1024
HALF = 36
pano = load(sys.argv[1])
v = view(pano, YAW, PITCH, FOV, PW, PX)
# the join: per row, the column of the strongest vertical edge near the expected line
yy = np.arange(PX)
exp = 528 + yy / PX * 20
gx = np.abs(np.diff(ndimage.gaussian_filter(v.mean(-1), (2, 0)), axis=1))
sx = np.array([int(e) - 15 + int(np.argmax(gx[y, int(e) - 15:int(e) + 15])) for y, e in zip(yy, exp)])
sx = ndimage.median_filter(ndimage.uniform_filter1d(sx.astype(float), 41), 61).astype(int)
X = np.arange(PW)[None, :]
band = np.abs(X - sx[:, None]) <= HALF
sat = v.max(-1) - v.min(-1)
L = v.mean(-1)
skyrow = yy < 415                                   # above the far hills in this view
skyc = (L > 175) & (sat < 45) & ~band
f = pushpull(v, ndimage.binary_erosion(skyc, iterations=2).astype(np.float32))
f = ndimage.gaussian_filter(f, (3, 3, 0))
out = v.copy()
mb = band & skyrow[:, None]
out[mb] = f[mb]
low = band & ~skyrow[:, None]
out = np.where(low[..., None], rowfill(out, low), out)
# soft transition sky → hills inside the band, and a little vertical smoothing of the filled rows
out = np.where(band[..., None], ndimage.gaussian_filter(out, (1.5, 0.8, 0)), out)
m = ndimage.gaussian_filter(band.astype(np.float32), 4)
res = back(pano, out, m, YAW, PITCH, FOV, PW, PX, feather=2)
save(res, sys.argv[2])
if len(sys.argv) > 3:
    save(np.concatenate([v, out], 1)[::2, ::2], sys.argv[3])
print("join x from", sx.min(), "to", sx.max())
