#!/usr/bin/env python3
"""Zone 7 (first artist), VP-ARCH-1: the near floor from the rich blockout only (one consistent board layout in world
coordinates); the Kontext views' own boards run their own ways and cross where the views meet. Far floor (pitch above
LO) keeps the Kontext paint, fading in between; the roof above pitch 22 the same way.  floorblend7.py COMP.png RICH.png GEO.npz OUT.png [HI=-14] [LO=-26]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

c, r, geo, out = sys.argv[1:5]
hi = float(sys.argv[5]) if len(sys.argv) > 5 else -14.0
lo = float(sys.argv[6]) if len(sys.argv) > 6 else -26.0
C = np.asarray(Image.open(c).convert("RGB"), np.float32)
R = np.asarray(Image.open(r).convert("RGB"), np.float32)
z = np.load(geo)
H, W = C.shape[:2]
pitch = (0.5 - (np.arange(H) + 0.5) / H)[:, None] * 180.0
y = z["xyz"][..., 1]
floor = np.isfinite(y) & (y < 7.75) & (np.abs(z["normal"][..., 1]) > 0.85)
objs = np.zeros((H, W), bool)
for k in z.files:
    if k.startswith("o_") and k != "o_attic_roof":
        objs |= z[k]
floor &= ~nd.binary_dilation(objs, iterations=6)
w = np.clip((hi - pitch) / (hi - lo), 0, 1) * nd.gaussian_filter(floor.astype(np.float32), 2.0)
# the rich floor at the comp's local tone (the views carry the light: sun patch, shade by the walls)
lo_c = np.stack([nd.gaussian_filter(C[..., k], 20) for k in range(3)], -1)
lo_r = np.stack([nd.gaussian_filter(R[..., k], 20) for k in range(3)], -1)
R2 = R * np.clip(lo_c / np.maximum(lo_r, 1), 0.6, 1.6)
# the roof above pitch 22 (full from 34) likewise from the rich base: the level views ghost the hips up there
top = np.isfinite(y) & (y > 9.0) & ~nd.binary_dilation(objs | np.isin(z["mesh"], [7162, 1209]), iterations=6)
w = np.maximum(w, np.clip((pitch - 22.0) / 12.0, 0, 1) * nd.gaussian_filter(top.astype(np.float32), 2.0))
o = C * (1 - w[..., None]) + R2 * w[..., None]
Image.fromarray(np.clip(o, 0, 255).astype(np.uint8)).save(out)
print("ok", out)
