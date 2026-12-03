#!/usr/bin/env python3
"""Round 8 (artist): effect mask (1024×512, R water, G sky, B crowns) of a repainted panorama, from the painting
itself (the repaint follows the blockout, but Kontext moved shores and crowns a little).
  fx_r8.py PANO.jpg OUT_FX.png [MIN_WATER_PITCH]"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, __file__.rsplit("/", 2)[0] + "/r5")
from fixlib import sky_cand  # noqa: E402

pano = Image.open(sys.argv[1]).convert("RGB")
H, W = pano.size[1], pano.size[0]
w, h = 1024, 512
P = np.asarray(pano, np.float32)
sky = sky_cand(P, bright=False) & (np.arange(H)[:, None] < H // 2)
sky = ndimage.binary_opening(sky, iterations=2)
a = np.asarray(pano.resize((w, h), Image.BOX), np.float32)
sky_s = np.asarray(Image.fromarray((sky * 255).astype(np.uint8)).resize((w, h), Image.BOX), np.float32) / 255
lum = a.mean(-1)
mx, mn = a.max(-1), a.min(-1)
sat = (mx - mn) / np.maximum(mx, 1)
sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 3) - ndimage.uniform_filter(lum, 3) ** 2, 0))
rows = np.arange(h)[:, None]
pitch = 90.0 - (rows + 0.5) * 180.0 / h
wood = (a[..., 0] - a[..., 2] > 28) & (sat > 0.22) & (lum > 30) & (lum < 210)
wood = ndimage.binary_dilation(ndimage.binary_opening(wood, iterations=1), iterations=1)
green = a[..., 1] > a[..., 2] + 10
pmin = float(sys.argv[3]) if len(sys.argv) > 3 else -62
water = (~wood) & (~green) & (lum > 40) & (lum < 235) & (sd < 14) & (pitch < 1.0) & (pitch > pmin)
water = ndimage.binary_opening(water, iterations=2)
lab, n = ndimage.label(water)
sz = ndimage.sum(water, lab, range(1, n + 1))
water = np.isin(lab, 1 + np.nonzero(sz > 300)[0])
band = 0.35 + 0.65 * np.clip((np.abs(pitch + 6.0) - 8.0) / 6.0, 0, 1)
R = ndimage.gaussian_filter(water.astype(np.float32) * band * np.clip((pitch - pmin) / 6.0, 0, 1), 0.8)
G = ndimage.gaussian_filter(np.clip(sky_s, 0, 1), 1.5)
foliage = (sd > 6) & (a[..., 0] > a[..., 1] * 1.25) & (a[..., 0] - a[..., 2] > 50) & (sat > 0.42) & (pitch > -5)
B = ndimage.gaussian_filter(ndimage.binary_closing(foliage, iterations=2).astype(np.float32), 1.0)
out = np.dstack([R, G, B])
Image.fromarray(np.clip(out * 255, 0, 255).astype(np.uint8)).save(sys.argv[2])
print(sys.argv[2], "water %.3f sky %.3f crowns %.3f" % (R.mean(), G.mean(), B.mean()))
