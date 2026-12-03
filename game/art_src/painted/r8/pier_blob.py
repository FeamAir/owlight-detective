#!/usr/bin/env python3
"""Round 8 (artist): PIER-1 — the grey blob on the deck right of the coat (the blockout coat, painted flat by Kontext,
peeks out from under the coat layer) becomes deck planks: copied from the planks just in front of it, in the
coat's own view, and put back into the panorama. pier_blob.py IN OUT"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from seqpaint2 import bilinear, dirs_all, project, view_from_eq  # noqa: E402
e = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
Y, P, F, N = 3.46, -18.52, 40.0, 600
v = view_from_eq(e, Y, P, F, N)
g = v.mean(-1); sat = (v.max(-1) - v.min(-1)) / np.maximum(v.max(-1), 1)
m = np.zeros(g.shape, bool); m[296:348, 350:475] = True
m &= (sat < 0.2) & (g > 70) & (g < 170)
m = ndimage.binary_closing(m, iterations=3)
m = ndimage.binary_dilation(ndimage.binary_opening(m, iterations=2), iterations=3)
src = np.roll(v, -40, axis=0)
out = np.where(m[..., None], src, v)
w = ndimage.gaussian_filter(m.astype(np.float32), 2)
x, y, inside, _ = project(dirs_all(), Y, P, F, N)
s = bilinear(out, x, y); ww = np.where(inside, bilinear(w[..., None], x, y)[..., 0], 0)[..., None]
Image.fromarray(np.clip(e * (1 - ww) + s * ww, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=90)
print("blob px", int(m.sum()))
