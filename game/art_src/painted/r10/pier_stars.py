#!/usr/bin/env python3
"""Round 10 (artist): PIER-1 — remove the five-pointed «star» leaves painted on the wet deck (QA r7 З7). In two
perspective views where the planks run horizontally, the yellow/red stars are found by colour inside the deck
polygon and filled row by row from the plank to their left and right; only those pixels go back. No AI.
  pier_stars.py PANO_IN PANO_OUT [DEBUG_DIR]"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vlib import back, load, rowfill, save, view  # noqa: E402

VIEWS = [  # yaw, pitch, fov, deck polygon (view px, 1000×800)
    (0, -20, 40, [(40, 800), (950, 800), (760, 280), (360, 280)]),
    (0, -62, 80, [(140, 800), (860, 800), (650, 0), (350, 0)]),
]
EXCL = [[(250, 0, 372, 420)], [(682, 0, 712, 382)]]   # raincoat (view 0), rope (view 1)


def shiftfill(v, m, deck):
    """Each blob is filled from the same rows a little to the side (the plank continues along the row), the copy's
    mean matched to the blob's surroundings; a soft 2 px edge."""
    f = v.copy()
    lab, n = ndimage.label(m)
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        b = lab[sl] == i
        y0, y1 = sl[0].start, sl[0].stop; x0, x1 = sl[1].start, sl[1].stop
        w = x1 - x0
        for dx in (w + 4, -(w + 4), 2 * w + 8, -(2 * w + 8)):
            if x0 + dx < 0 or x1 + dx > v.shape[1]:
                continue
            src_m = m[y0:y1, x0 + dx:x1 + dx]; src_d = deck[y0:y1, x0 + dx:x1 + dx]
            if not (src_m[b].any()) and src_d[b].all():
                ys, xs = np.nonzero(b)
                ring = ndimage.binary_dilation(b, iterations=3) & ~b
                ry, rx = np.nonzero(ring)
                ry = ry + y0; rx = rx + x0
                okr = (rx + dx >= 0) & (rx + dx < v.shape[1]) & ~m[ry, np.clip(rx + dx, 0, v.shape[1] - 1)] & ~m[ry, rx]
                off = (v[ry[okr], rx[okr]].mean(0) - v[ry[okr], rx[okr] + dx].mean(0)) if okr.sum() > 5 else 0
                f[ys + y0, xs + x0] = v[ys + y0, xs + x0 + dx] + off
                break
        else:
            f[y0:y1, x0:x1][b] = rowfill(v, m)[y0:y1, x0:x1][b]
    return f


can = load(sys.argv[1])
dbg = Path(sys.argv[3]) if len(sys.argv) > 3 else None
for k, (yaw, pitch, fov, poly) in enumerate(VIEWS):
    v = view(can, yaw, pitch, fov, 1000, 800)
    pm = Image.new("L", (1000, 800), 0); ImageDraw.Draw(pm).polygon(poly, fill=1)
    deck = np.asarray(pm, bool)
    r, g, b = v[..., 0], v[..., 1], v[..., 2]
    for x0, y0, x1, y1 in EXCL[k]:
        deck[y0:y1, x0:x1] = False
    star = deck & (r > 120) & (r - b > 45) & (np.maximum(r - g, g - b) > 18)
    halo = deck & (r - b > 30) & (r > 90)
    star = ndimage.binary_opening(star, iterations=1)
    lab, n = ndimage.label(star)
    sz = ndimage.sum(star, lab, range(1, n + 1))
    star = np.r_[False, (sz >= 6) & (sz < 3000)][lab]
    m = ndimage.binary_dilation(star, iterations=3)
    m = (m | (ndimage.binary_dilation(m, iterations=4) & halo))
    m = ndimage.binary_dilation(m, iterations=2) & deck
    if k == 0:
        f = shiftfill(v, m, deck)
    else:                       # the near deck is a soft (blurred) copy already: row interpolation, wider margin
        m = ndimage.binary_dilation(m, iterations=4) & deck
        f = rowfill(v, m)
        f = np.where(m[..., None], ndimage.gaussian_filter(f, (1.5, 3, 0)), f)
    can = back(can, f, m.astype(np.float32), yaw, pitch, fov, 1000, 800)
    print("view", k, "stars", int((sz >= 6).sum()), "px", int(m.sum()))
    if dbg:
        o = v.copy(); o[m] = o[m] * 0.3 + np.array([0, 255, 0]) * 0.7
        save(np.concatenate([o, f], 1), dbg / f"stars_{k}.jpg")
save(can, sys.argv[2])
