#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-SHED-1, QA zone7-paint-r1 С-4: the hoist shelf by level. The base panorama keeps the
three weights on the left (easy: 3); weights 4–5 (normal) and 4–6 (hard) become patch layers cut from the painting
as it was. Here: the three right weights taken off the base — the wall boards above the shelf's back edge continue
from straight above (vertical boards, the light slits stay in line), the shelf top is filled along its rows from the
clean wood on both sides plus the grain of a clean stretch of the same shelf.
  weights7b.py PAINT.jpg OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, out = sys.argv[1:3]
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
O = A.copy()
# weights 4, 5, 6 (equirect px of the 4096 painting): x0, x1, y0, y1
BOX = [(1729, 1805, 1173, 1231), (1805, 1890, 1175, 1241), (1890, 1974, 1185, 1251)]   # with their shadows (light from the left)
back = lambda x: 1185 + (x - 1590) * 0.086          # shelf top meets the wall
front = lambda x: 1227 + (x - 1540) * 0.068         # front edge of the shelf top
rng = np.random.default_rng(3)
for x0, x1, y0, y1 in BOX:
    dh = y1 - y0 + 6
    for x in range(x0, x1):
        yb = int(round(back(x)))
        # tone: the source column matched to the wall just above the box (the light falls off downwards)
        off = A[y0 - 5:y0, x].mean(0) - A[y0 - 5 - dh:y0 - dh, x].mean(0)
        for y in range(y0, min(y1 + 1, yb + 1)):
            O[y, x] = A[y - dh, x] + off
# shelf top (from its back edge down to below the weights): along each row from the clean wood on both sides,
# with a fine horizontal grain of the shelf's own strength
g = nd.gaussian_filter(rng.normal(0, 1, A.shape[:2]), (0.6, 9.0)); g /= g.std()
for x0, x1, y0, y1 in [(BOX[0][0], BOX[-1][1], BOX[0][2], BOX[-1][3])]:   # one run along the shelf, no steps
    l, r = x0 - 3, x1 + 3
    for y in range(int(back(x0)) - 1, y1 + 3):
        cl, cr = A[y, l - 4:l].mean(0), A[y, r:r + 4].mean(0)
        for x in range(x0, x1):
            if y < back(x) + 0.5:
                continue
            t = (x - l) / (r - l)
            O[y, x] = cl * (1 - t) + cr * t + 4.0 * g[y, x]
# soften the seams of the fill
m = np.zeros(A.shape[:2], np.float32)
for x0, x1, y0, y1 in BOX:
    m[y0:y1 + 3, x0 - 1:x1 + 1] = 1
e = nd.gaussian_filter(m, 1.2)[..., None]
O = A * (1 - e) + O * e
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("ok", out)
