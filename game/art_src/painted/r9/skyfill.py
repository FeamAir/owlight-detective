#!/usr/bin/env python3
"""Round 9 (artist): like r8/skyrect.py, but the fill takes only bright sky pixels as its source (a ghost right
above a roof or wall no longer drags their dark colour into the sky). skyfill.py IN OUT yaw0:yaw1:p0:p1 [min_lum]"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "r8"))
from finish import pushpull  # noqa: E402
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
y0, y1, p0, p1 = map(float, sys.argv[3].split(":"))
lo = float(sys.argv[4]) if len(sys.argv) > 4 else 175
m = np.zeros((H, W), bool)
m[int((0.5 - p1 / 180) * H):int((0.5 - p0 / 180) * H), int((0.5 + y0 / 360) * W):int((0.5 + y1 / 360) * W)] = True
src = ~ndimage.binary_dilation(m, iterations=3) & (a.mean(-1) > lo) & (a.std(-1) < 30)
f = pushpull(a, src.astype(np.float32))
f = ndimage.gaussian_filter(f, (3, 3, 0))
w = ndimage.gaussian_filter(m.astype(np.float32), 3)[..., None]
Image.fromarray(np.clip(a * (1 - w) + f * w, 0, 255).astype(np.uint8)).save(sys.argv[2])
