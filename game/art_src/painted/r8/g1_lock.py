#!/usr/bin/env python3
"""Round 8 (artist): GATE-1 by hand — the little window left of the new gatehouse door becomes brick again, and a
small brass code-lock plate with a keypad is painted on the wall beside the door (HS-GATE-LOCK 36.5°/−2.3°).
  g1_lock.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32).copy()
W = a.shape[1]; ppd = W / 360.0
X = lambda yaw: int(round(W / 2 + yaw * ppd))
Y = lambda p: int(round(a.shape[0] / 2 - p * ppd))
x0, x1, y0, y1 = X(34.6), X(36.05), Y(3.1), Y(-0.7)
a[y0:y1, x0:x1] = a[y0:y1, x0 - 44:x1 - 44]                       # brick from 4° to the left
m = np.zeros(a.shape[:2], np.float32); m[y0:y1, x0:x1] = 1
m = ndimage.gaussian_filter(m, 1.2)[..., None]
b = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
a = b * (1 - m) + a * m
px0, px1, py0, py1 = X(35.0), X(35.85), Y(-1.2), Y(-3.3)
sh = a[py0 + 2:py1 + 2, px0 + 2:px1 + 2] * 0.6                   # its shadow
a[py0 + 2:py1 + 2, px0 + 2:px1 + 2] = sh
plate = np.zeros((py1 - py0, px1 - px0, 3), np.float32)
hh, ww = plate.shape[:2]
g = np.linspace(1.08, 0.82, hh)[:, None, None]
plate[:] = np.array([170, 132, 62]) * g
plate[0, :] *= 1.2; plate[:, 0] *= 1.15; plate[-1, :] *= 0.7; plate[:, -1] *= 0.75
for r in range(4, hh - 3, 4):                                       # keypad: small dark keys
    for c in (2, ww - 4):
        plate[r:r + 2, c:c + 2] = (60, 45, 25)
a[py0:py1, px0:px1] = plate
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(sys.argv[2])
