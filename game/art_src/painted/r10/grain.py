#!/usr/bin/env python3
"""Round 10 (artist): where an edit left a too-smooth surface (Kontext fill of the asphalt), add back fine grain —
the high-pass of the same panorama a little to the side (same rows), scaled to the grain strength around. No AI.
  grain.py BEFORE AFTER OUT dx_px"""
import sys
import numpy as np
from scipy import ndimage
sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from vlib import load, save  # noqa: E402

a0, a1 = load(sys.argv[1]), load(sys.argv[2]); dx = int(sys.argv[4])
m = ndimage.gaussian_filter(np.abs(a1 - a0).mean(-1), 2) > 2.5
m = ndimage.binary_closing(m, iterations=6)
L0 = a0.mean(-1)
hp_src = np.roll(a0 - ndimage.gaussian_filter(a0, (2, 2, 0)), dx, 1)
hp_now = a1 - ndimage.gaussian_filter(a1, (2, 2, 0))
ring = ndimage.binary_dilation(m, iterations=20) & ~ndimage.binary_dilation(m, iterations=4)
want = (a0 - ndimage.gaussian_filter(a0, (2, 2, 0)))[ring].std()
have = hp_now[m].std()
add = max(want ** 2 - have ** 2, 0) ** 0.5 / max(hp_src[m].std(), 1e-3)
w = ndimage.gaussian_filter(m.astype(np.float32), 3)[..., None]
save(a1 + hp_src * add * w, sys.argv[3])
print("masked px", int(m.sum()), "grain gain %.2f" % add)
