#!/usr/bin/env python3
"""Round 10 (artist): PIER-1 — the soft near-deck patch (QA r7 З7: «размытая прямоугольная заплатка») is lighter and
greyer than the deck beyond it. In a view looking down the deck its colour statistics (per channel mean/contrast) are
matched to the deck just beyond, with a soft transition; the stray golden smear at its far edge is filled from the
rows. No AI.   pier_patch.py PANO_IN PANO_OUT [DEBUG.jpg]"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vlib import back, load, rowfill, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = 0, -55, 60, 800, 600
can = load(sys.argv[1])
v = view(can, YAW, PITCH, FOV, PW, PX)
pm = Image.new("L", (PW, PX), 0)
ImageDraw.Draw(pm).polygon([(55, 600), (745, 600), (632, 262), (178, 262)], fill=1)
deck = np.asarray(pm, bool)
yy = np.arange(PX)[:, None] * np.ones((1, PW))
ref = deck & (yy < 262)
pm2 = Image.new("L", (PW, PX), 0)
ImageDraw.Draw(pm2).polygon([(170, 200), (620, 200), (632, 262), (178, 262)], fill=1)
ref = np.asarray(pm2, bool)
near = deck & (yy >= 290)
o = v.copy()
for c in range(3):
    mr, sr = v[..., c][ref].mean(), v[..., c][ref].std()
    mn, sn = v[..., c][near].mean(), v[..., c][near].std()
    o[..., c] = (v[..., c] - mn) * (sr / max(sn, 1)) * 0.9 + mr
w = np.clip((yy - 268) / 30.0, 0, 1) * deck
w = ndimage.gaussian_filter(w.astype(np.float32), 3)
f = v * (1 - w[..., None]) + o * w[..., None]
smear = np.zeros((PX, PW), bool); smear[258:298, 205:340] = True
smear &= (f[..., 0] - f[..., 2] > 40) | (f.mean(-1) > 95)
smear = ndimage.binary_dilation(smear, iterations=3)
f = rowfill(f, smear)
m = np.maximum(w, smear.astype(np.float32))
out = back(can, f, m, YAW, PITCH, FOV, PW, PX, feather=1.5)
save(out, sys.argv[2])
if len(sys.argv) > 3:
    save(np.concatenate([v, f], 1), sys.argv[3])
print("near deck", int(near.sum()))
