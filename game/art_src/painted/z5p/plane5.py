#!/usr/bin/env python3
"""Zone 5 (first artist): put the world-mapped planes back over the one-picture paint. The paint bends floor boards
and ceiling boards near the poles of the equirect; the rich layer (rich5.py) has them straight. Floor and ceiling are
taken from RICH, toned to the paint (its low frequencies: light, sun patches, colour); the walls keep the paint and get
the rich wall texture's fine detail (high-pass) so whitewashed stone does not go flat.
  plane5.py PAINT.png RICH.png MASKS.npz OUT.png [wall_detail=0.8] [floor_tone=0.6]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

paint, rich, mk, out = sys.argv[1:5]
kd = float(sys.argv[5]) if len(sys.argv) > 5 else 0.8
kt = float(sys.argv[6]) if len(sys.argv) > 6 else 0.6
A = np.asarray(Image.open(paint).convert("RGB"), np.float32)
R = np.asarray(Image.open(rich).convert("RGB").resize((A.shape[1], A.shape[0]), Image.LANCZOS), np.float32)
M = np.load(mk)
H, W = A.shape[:2]
def rs(m):
    return np.asarray(Image.fromarray(m.astype(np.uint8) * 255).resize((W, H), Image.NEAREST)) > 127
floor, ceil, wall = rs(M["floor"]), rs(M["ceil"]), rs(M["wall"])
lo = lambda a, s: np.stack([nd.gaussian_filter(a[..., k], s) for k in range(3)], -1)
o = A.copy()
for m, k in ((floor, kt), (ceil, kt)):
    mm = nd.binary_erosion(m, iterations=3)
    # tone: the rich plane scaled to the paint's low frequencies (k of the way), measured inside the plane only
    w = nd.gaussian_filter(mm.astype(np.float32), 18)[..., None] + 1e-4
    la = lo(A * mm[..., None], 18) / w; lr = lo(R * mm[..., None], 18) / w
    g = np.clip(la / np.maximum(lr, 1), 0.4, 2.5)
    t = R * (1 - k + k * g)
    f = nd.gaussian_filter(mm.astype(np.float32), 1.5)[..., None]
    o = o * (1 - f) + t * f
wm = nd.binary_erosion(wall, iterations=2)
hp = R - lo(R, 3.0)
f = nd.gaussian_filter(wm.astype(np.float32), 1.5)[..., None]
o = o + hp * kd * f
Image.fromarray(np.clip(o, 0, 255).astype(np.uint8)).save(out)
print("ok", out)
