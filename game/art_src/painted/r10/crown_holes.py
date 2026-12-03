#!/usr/bin/env python3
"""Round 10 (artist): white / grey rectangular «holes» inside autumn crowns (QA r7 З8 — ghosts of old patches).
Crown = warm foliage colour; a hole = a pale, low-saturation blob that the crowns enclose (closing), flat (no leaf
speckle inside) and mostly ringed by foliage. Each hole is filled with foliage copied from beside it (the nearest
offset where the source is all foliage), its mean matched to the ring, soft edge. No AI.
  crown_holes.py PANO_IN PANO_OUT yaw0:yaw1 [yaw0:yaw1 …] [--debug=PATH]"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vlib import load, save  # noqa: E402

args = [a for a in sys.argv[1:] if not a.startswith("--")]
dbg = [a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--debug=")]
a = load(args[0]); H, W = a.shape[:2]
yaw = ((np.arange(W) + .5) / W - .5) * 360
pitch = (0.5 - (np.arange(H) + .5) / H) * 180
r, g, b = a[..., 0], a[..., 1], a[..., 2]
sat = a.max(-1) - a.min(-1)
crown = (r - b > 45) & (r > 70) & (r >= g)
crown = ndimage.binary_opening(crown, iterations=1)
region = np.zeros((H, W), bool)
for s in args[2:]:
    y0, y1 = map(float, s.split(":"))
    region |= ((yaw >= y0) & (yaw <= y1))[None, :] & (pitch > -5)[:, None] & (pitch < 70)[:, None]
enc = ndimage.binary_closing(crown, structure=np.ones((3, 3)), iterations=int(next((x.split("=")[1] for x in sys.argv if x.startswith("--close=")), 30))) & ~crown
pale = (sat < 40) & (a.mean(-1) > 120)
cand = enc & pale & region
cand = ndimage.binary_opening(cand, iterations=2)
lab, n = ndimage.label(cand)
L = a.mean(-1)
out = a.copy()
mask = np.zeros((H, W), bool)
kept = 0
for i, sl in enumerate(ndimage.find_objects(lab), 1):
    blob = lab[sl] == i
    area = blob.sum()
    if area < 120:
        continue
    inner = ndimage.binary_erosion(blob, iterations=2)
    if inner.sum() < 20 or L[sl][inner].std() > 10:        # a flat patch, not a speckled gap between leaves
        continue
    pad = 8
    Y0, Y1 = max(sl[0].start - pad, 0), min(sl[0].stop + pad, H)
    X0, X1 = max(sl[1].start - pad, 0), min(sl[1].stop + pad, W)
    bb = lab[Y0:Y1, X0:X1] == i
    bd = ndimage.binary_dilation(bb, iterations=4)
    ring = ndimage.binary_dilation(bb, iterations=7) & ~bd
    if crown[Y0:Y1, X0:X1][ring].mean() < 0.35:
        continue
    ys, xs = np.nonzero(bd); ys = ys + Y0; xs = xs + X0
    hgt, wid = Y1 - Y0, X1 - X0
    done = False
    for dy, dx in [(0, wid), (0, -wid), (hgt, 0), (-hgt, 0), (hgt, wid), (hgt, -wid), (0, 2 * wid), (0, -2 * wid)]:
        sy, sx = ys + dy, (xs + dx) % W
        if sy.min() < 0 or sy.max() >= H:
            continue
        if crown[sy, sx].mean() > 0.7 and not cand[sy, sx].any():
            ry, rx = np.nonzero(ring); ry = ry + Y0; rx = rx + X0
            off = a[ry, rx].mean(0) - a[ry + dy, (rx + dx) % W].mean(0)
            out[ys, xs] = a[sy, sx] + np.clip(off, -25, 25)
            done = True
            break
    if not done:
        continue
    mask[ys, xs] = True
    kept += 1
w = ndimage.gaussian_filter(mask.astype(np.float32), 1.5)[..., None]
res = a * (1 - w) + out * w
save(res, args[1])
print("holes filled", kept)
if dbg:
    d = a.copy(); d[mask] = d[mask] * 0.3 + np.array([0, 255, 0]) * 0.7
    np.save(dbg[0] + ".npy", mask)
    save(d, dbg[0])
