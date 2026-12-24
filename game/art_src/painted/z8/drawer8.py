#!/usr/bin/env python3
"""Zone 8, VP-MUS-1: the pianola's little drawer (HS-MUS-PIANOLA, pianola_drawer_open) reads as a drawer — its front
in the blockout outline: a dark joint all round, a lit lower lip, the face a shade lighter, a small brass pull
in the middle (no keyhole, spec 5.2).  drawer8.py PANO GEO OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, geo, out = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB"), np.float32); z = np.load(geo)
m = z["o_mus_drawer"]
inner = nd.binary_erosion(m, iterations=2)
ring = nd.binary_dilation(m, iterations=2) & ~inner
O = A.copy()
face = np.array([A[..., c][inner].mean() for c in range(3)])
lo = np.stack([nd.gaussian_filter(np.where(inner, A[..., c], face[c]), 3) for c in range(3)], -1)
O[inner] = (A[inner] * 0.5 + lo[inner] * 0.5) * 1.3
O[ring] = O[ring] * 0.18
ys, xs = np.nonzero(m)
bot = inner & (np.arange(A.shape[0])[:, None] >= np.array([ys[xs == x].max() if (xs == x).any() else 0 for x in range(A.shape[1])])[None, :] - 3)
O[bot] = O[bot] * 1.25
cy, cx = int(ys.mean()), int(np.median(xs))
yy, xx = np.ogrid[:A.shape[0], :A.shape[1]]
knob = ((yy - cy) / 3.0) ** 2 + ((xx - cx) / 5.0) ** 2 < 1
O[knob] = np.array([150, 112, 58]); O[knob & (yy < cy)] = np.array([200, 160, 90])
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out); print("drawer", m.sum())
