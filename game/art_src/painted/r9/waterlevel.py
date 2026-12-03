#!/usr/bin/env python3
"""Round 9 (artist): level calm lake water inside a window — vertical bands where views met become a smooth
gradient (as skylevel.py, for water: smooth, low-saturation pixels below the horizon).
  waterlevel.py IN OUT yaw0:yaw1:p0:p1 [BIG=90]"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "r5"))
from fixlib import sky_cand  # noqa: E402

a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
y0, y1, p0, p1 = map(float, sys.argv[3].split(":"))
big = float(sys.argv[4]) if len(sys.argv) > 4 else 90.0
win = np.zeros((H, W), bool)
win[int((0.5 - p1 / 180) * H):int((0.5 - p0 / 180) * H), int((0.5 + y0 / 360) * W):int((0.5 + y1 / 360) * W)] = True
wat = sky_cand(a, lum_min=95, blue=-20, sd_max=9.0, specks=30) & win
wat = ndimage.binary_erosion(wat, iterations=2)
m = wat.astype(np.float32)


def nconv(s):
    w = ndimage.gaussian_filter(m, s)
    return np.stack([ndimage.gaussian_filter(a[..., c] * m, s) for c in range(3)], -1) / np.maximum(w, 1e-4)[..., None]


# horizontal smoothing mostly (water bands are vertical; the vertical gradient of the lake is real)
loc = nconv(5)
w = ndimage.gaussian_filter(m, (4, big))
smo = np.stack([ndimage.gaussian_filter(a[..., c] * m, (4, big)) for c in range(3)], -1) / np.maximum(w, 1e-4)[..., None]
wf = ndimage.gaussian_filter(m, 2)[..., None]
out = a + (smo - loc) * wf
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
print("water px", int(wat.sum()))
