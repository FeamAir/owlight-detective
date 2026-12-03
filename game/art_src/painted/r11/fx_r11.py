#!/usr/bin/env python3
"""Round 11 (artist): effect masks for the round-11 ALLEY-2 and PATH-1. New mask from the painting (r8/fx_r8.py),
then: PATH-1 — water only where the previous mask had the lake (fx_r8 took autumn leaves and the path for water);
ALLEY-2 — crowns only near the blockout crowns (the tower stone read as crowns), water = the fountain basin
(an ellipse on the painted basin, light stone left out) plus the far lake strip found by fx_r8.
  fx_r11.py path|alley NEW_FX.png OLD_FX.png PANO.jpg BLK_PREFIX OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

kind, newp, oldp, pano, blk, outp = sys.argv[1:7]
N = np.asarray(Image.open(newp).convert("RGB")).copy()
h, w = N.shape[:2]
O = np.asarray(Image.open(oldp).convert("RGB").resize((w, h), Image.NEAREST))


def dil(m, n):
    P = 40
    return ndimage.binary_dilation(np.pad(m, ((0, 0), (P, P)), mode="wrap"), iterations=n)[:, P:-P]


if kind == "path":
    N[..., 0] = np.where(dil(O[..., 0] > 40, 6), N[..., 0], 0)
else:
    cr = np.asarray(Image.open(blk + "_crowns.png").convert("L").resize((w, h), Image.NEAREST)) > 127
    N[..., 2] = np.where(dil(cr, 6), N[..., 2], 0)
    p = np.asarray(Image.open(pano).convert("RGB").resize((w, h), Image.BOX), np.float32)
    yy, xx = np.mgrid[0:h, 0:w]
    s = w / 1024.0
    e = ((xx - 961 * s) / (49.0 * s)) ** 2 + ((yy - 280.8 * s) / (8.0 * s)) ** 2 < 1
    lum = p.mean(-1)
    far = yy < h * (0.5 + 5 / 180.0)                       # the lake strip at the end of the avenue stays as found
    N[..., 0] = np.where(e & (lum < np.median(lum[e]) + 18), 255, np.where(far, N[..., 0], 0))
Image.fromarray(N).save(outp)
print(kind, "water", round(float((N[..., 0] > 40).mean()), 4), "sky", round(float((N[..., 1] > 127).mean()), 3),
      "crowns", round(float((N[..., 2] > 127).mean()), 4))
