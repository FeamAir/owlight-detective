#!/usr/bin/env python3
"""Zone 8, VP-MUS-1: the phonograph horn's bell seen from below shows its inside (the far wall of the cone above
the front rim — the blockout paints it as a flat cream cap). Inside: dark brass, darker at the throat, a lit rim.
The inside is found by the nearest point of each column (the front rim) (geometry, column by column).  horn8.py PANO GEO OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, geo, out = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB"), np.float32); z = np.load(geo)
m = z["o_mus_horn"]; R = np.nan_to_num(z["rng"], posinf=99)
inside = np.zeros_like(m)
for x in np.nonzero(m.any(0))[0]:
    col = np.nonzero(m[:, x])[0]
    if len(col) < 4:
        continue
    r = R[col, x]
    k = int(np.argmin(r))            # the front rim is the nearest point of the column: above it, the far inside wall
    if 2 < k < len(col) - 2:
        inside[col[:k], x] = True
inside = nd.binary_opening(inside, iterations=1)
L = A.mean(-1)
Lo = np.median(L[m & ~inside])
ys = np.nonzero(inside.any(1))[0]
t = np.clip((np.arange(A.shape[0])[:, None] - ys.min()) / max(1, ys.max() - ys.min()), 0, 1)
d = nd.distance_transform_edt(inside)
lum = Lo * (0.75 - 0.4 * t) * np.ones_like(L)
lum = np.where(d < 2.5, Lo * 1.15, lum)
brass = np.array([1.0, 0.70, 0.34]); new = lum[..., None] * brass / brass.mean()
w = nd.gaussian_filter(inside.astype(np.float32), 0.8)[..., None]
O = A * (1 - w) + new * w
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out); print("inside", inside.sum())
