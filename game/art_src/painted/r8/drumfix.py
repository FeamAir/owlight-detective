#!/usr/bin/env python3
"""Round 8 (artist): GATE-2 weather recorder in the panorama — hand-made (no AI): the drum gets a paper chart
(fine grid, no dots) and two pen arms from the clockwork box with two ink traces. Pixel coords of the drum
measured on the repainted panorama (axis x 2693, radius 57, side from y≈1254..1367).
  drumfix.py IN.png OUT.png"""
import math, sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

im = Image.open(sys.argv[1]).convert("RGB")
a = np.asarray(im, np.float32).copy()
cx, R = 2693.0, 57.0
x0, x1 = int(cx - R) + 2, int(cx + R) - 2


def s_of(x):
    t = (x - cx) / R
    return math.sqrt(max(0.0, 1 - t * t))


def yt(x): return 1254 + 7 * s_of(x) + 4
def yb(x): return 1356 + 11 * s_of(x) - 3


for x in range(x0, x1 + 1):
    t0, t1 = int(yt(x)), int(yb(x))
    col = a[t0:t1, x]
    bright = col[col.mean(-1) > np.percentile(col.mean(-1), 40)]
    base = np.median(bright, 0)
    n = t1 - t0
    ramp = np.linspace(1.02, 0.94, n)[:, None]
    a[t0:t1, x] = base * ramp
    # fine grid: horizontal lines follow the ellipse curvature
    for k in range(1, 14):
        yy = t0 + k * n / 14
        a[int(yy), x] *= 0.94
    ang = math.degrees(math.asin(max(-1, min(1, (x - cx) / R))))
    if abs((ang + 90) % 12 - 6) > 5.2:
        a[t0:t1, x] *= 0.94
img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
d = ImageDraw.Draw(img)
# ink traces drawn on the front-left part of the drum (where the pens rest)
for lvl, ink, ph in ((0.32, (70, 40, 90), 0.0), (0.66, (40, 60, 110), 1.7)):
    pts = []
    for x in range(x0 + 6, int(cx) + 20):
        y = yt(x) + lvl * (yb(x) - yt(x)) + 2.2 * math.sin(x / 7.0 + ph) + 1.2 * math.sin(x / 2.9 + ph)
        pts.append((x, y))
    d.line(pts, fill=ink, width=1)
# two pen arms from the clockwork box at the left to the drum
for lvl in (0.32, 0.66):
    tx = x0 + 6
    ty = yt(tx) + lvl * (yb(tx) - yt(tx))
    sx, sy = 2606, ty - 6
    d.line([(sx, sy), (tx, ty)], fill=(92, 72, 34), width=2)
    d.line([(sx, sy - 1), (tx, ty - 1)], fill=(196, 160, 82), width=1)
    d.ellipse([tx - 2, ty - 2, tx + 1, ty + 1], fill=(40, 30, 20))
sm = img.filter(ImageFilter.GaussianBlur(0.5))
mask = Image.new("L", img.size, 0)
ImageDraw.Draw(mask).rectangle([2600, 1240, x1 + 1, 1372], fill=255)
im.paste(Image.composite(sm, img, Image.new("L", img.size, 90)), (0, 0), mask)
im.save(sys.argv[2])
