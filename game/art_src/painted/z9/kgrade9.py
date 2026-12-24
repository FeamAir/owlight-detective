#!/usr/bin/env python3
"""Zone 9 (first artist): a close view's answer graded to the view it was asked from, so the part written back
(the object's outline) meets the painted room round it without a step: the per-channel ratio of the view to the
answer outside the object (blurred), spread smoothly over the object, multiplies the answer.
  kgrade9.py V.png K.png GEO.npz YAW PITCH FOV OBJS OUT.png [SIGMA=24]"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parents[0] / "r10")); sys.path.insert(0, str(HERE.parents[0] / "r8")); sys.path.insert(0, str(HERE.parents[0] / "z5p"))
import vlib  # noqa: E402
from objfix9 import omask  # noqa: E402
vp, kp, geo, yaw, pitch, fov, objs, out = sys.argv[1:9]
sg = float(sys.argv[9]) if len(sys.argv) > 9 else 24.0
V = np.asarray(Image.open(vp).convert("RGB"), np.float32); S = V.shape[0]
K = np.asarray(Image.open(kp).convert("RGB").resize((S, S), Image.LANCZOS), np.float32)
z = np.load(geo); H, W = z["mesh"].shape
m = omask(z, objs, H, W)
mv = vlib.view(nd.binary_dilation(m, iterations=6)[..., None].astype(np.float32) * 255, float(yaw), float(pitch), float(fov), S, S)[..., 0] > 20
ring = nd.binary_dilation(mv, iterations=40) & ~mv
# only where the view and the answer show the same kind of thing (no invented objects in the ring)
d = np.abs(nd.gaussian_filter(V.mean(-1), 3) - nd.gaussian_filter(K.mean(-1), 3))
ring &= d < 40
w = ring.astype(np.float32)
sv = np.stack([nd.gaussian_filter(V[..., c] * w, sg) for c in range(3)], -1)
sk = np.stack([nd.gaussian_filter(K[..., c] * w, sg) for c in range(3)], -1)
ws = nd.gaussian_filter(w, sg)[..., None]
ok = ws[..., 0] > 0.05
r = np.ones_like(V); r[ok] = sv[ok] / np.maximum(sk[ok], 1.0)
r = np.clip(r, 0.6, 1.6)
k = ok.astype(np.float32)
R = 1 + np.stack([nd.gaussian_filter((r[..., c] - 1) * k, 2 * sg) for c in range(3)], -1) / np.maximum(nd.gaussian_filter(k, 2 * sg), 1e-3)[..., None]
Image.fromarray(np.clip(K * R, 0, 255).astype(np.uint8)).save(out)
print("ring", int(ring.sum()), "ratio mean", R[mv].mean(0).round(3))
