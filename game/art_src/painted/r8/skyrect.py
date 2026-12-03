#!/usr/bin/env python3
"""Round 8 (artist): a ghost in the sky (a second copy of an object left by an earlier view) becomes sky again —
filled from the surrounding sky (push-pull), with a soft edge. skyrect.py IN OUT yaw0:yaw1:pitch0:pitch1 ..."""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from finish import pushpull  # noqa: E402
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
m = np.zeros((H, W), bool)
for r in sys.argv[3:]:
    y0, y1, p0, p1 = map(float, r.split(":"))
    m[int((0.5 - p1 / 180) * H):int((0.5 - p0 / 180) * H), int((0.5 + y0 / 360) * W):int((0.5 + y1 / 360) * W)] = True
f = pushpull(a, (~ndimage.binary_dilation(m, iterations=3)).astype(np.float32))
f = ndimage.gaussian_filter(f, (3, 3, 0))
w = ndimage.gaussian_filter(m.astype(np.float32), 3)[..., None]
Image.fromarray(np.clip(a * (1 - w) + f * w, 0, 255).astype(np.uint8)).save(sys.argv[2])
