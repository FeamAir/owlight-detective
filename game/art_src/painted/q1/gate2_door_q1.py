#!/usr/bin/env python3
"""Quality pass B, gatehouse (revisit: «на двери изнутри две ручки, снаружи одна»). Outside (GATE-1) the door on the
west wall has one lever handle, on its right edge; seen from inside the same edge is on the left — so on GATE-2 the
right-hand handle (equirect x 104–146, y 1150–1252) is painted out with the plain stile just above it. No AI.
gate2_door_q1.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
x0, x1, y0, y1 = 104, 147, 1150, 1252
src = a[y0 - (y1 - y0) - 4:y0 - 4, x0:x1]
m = np.zeros((y1 - y0, x1 - x0), np.float32); m[3:-3, 2:-2] = 1
m = ndimage.gaussian_filter(m, 2.0)[..., None]
a[y0:y1, x0:x1] = a[y0:y1, x0:x1] * (1 - m) + src * m
Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=95)
