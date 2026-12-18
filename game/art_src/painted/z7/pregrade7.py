#!/usr/bin/env python3
"""Zone 7 (first artist): tone the blockout before the Kontext material pass (kview7 keeps the base's low
frequencies, so the base's colours are the painting's colours).
  pregrade7.py shed|arch BLOCKOUT.jpg GEO.npz OUT.png
shed: the flat ceiling (blockout dark slate) → dark weathered wood, light from the slip below; walls a little warmer.
arch: the roof's inner faces lose the blockout's moiré (blur) and go to aged warm wood; the floor a little warmer."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

kind, src, geo, out = sys.argv[1:5]
A = np.asarray(Image.open(src).convert('RGB'), np.float32)
z = np.load(geo)
y = z['xyz'][..., 1]
L = A.mean(-1, keepdims=True)


def blend(A, m, val, f=1.5):
    mm = nd.gaussian_filter(m.astype(np.float32), f)[..., None]
    return A * (1 - mm) + val * mm


if kind == 'shed':
    ceil = np.isfinite(y) & (y > -3.7)
    wood = np.array([0.86, 0.70, 0.55], np.float32)
    A = blend(A, ceil, np.clip(L * 0.85, 0, 255) * wood / wood.mean())
    walls = np.isfinite(y) & (y <= -3.7) & (y > -6.25) & (z['rng'] < 4)
    A = blend(A, walls, A * np.array([1.04, 1.0, 0.94], np.float32), 1.0)
else:
    roof = z['o_attic_roof']
    Lb = nd.gaussian_filter(L[..., 0], 2.5)[..., None]
    wood = np.array([0.95, 0.78, 0.60], np.float32)
    A = blend(A, roof, np.clip(Lb * 0.92, 0, 255) * wood / wood.mean(), 1.0)
    floor = np.isfinite(y) & (y < 7.7)
    A = blend(A, floor, A * np.array([1.08, 1.0, 0.9], np.float32), 1.0)
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
print('ok', out)
