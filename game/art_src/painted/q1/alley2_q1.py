#!/usr/bin/env python3
"""Quality pass B, ALLEY-2 small item (revisit: «статуя на гравии без тени»): a soft contact shadow under the plinth of
the statue (equirect ≈ x 2925–3075, y 1298), darker right at the edge, fading 14 px down and a little to the right
(the light comes from the lawn side; the cast shadow to the right was already painted). No AI. alley2_q1.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
im = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
H, W = im.shape[:2]
m = np.zeros((H, W), np.float32)
x0, x1, yb = 2922, 3078, 1297
for y in range(yb - 2, yb + 18):
    t = (y - (yb - 2)) / 20.0
    a = (1 - t) ** 1.6
    m[y, x0 - 6 + int(4 * t): x1 + int(30 * t)] = a
m = ndimage.gaussian_filter(m, (2.5, 5))
im *= (1 - 0.42 * m)[..., None]
Image.fromarray(np.clip(im + 0.5, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=95)
