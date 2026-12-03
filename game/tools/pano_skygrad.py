"""Zone 1 art round 3 (decision 41): Upper sky made a plain gradient: between pitch P_LO and the zenith each sky pixel's slow light (normalised blur of
sky pixels) is replaced by a straight blend (in pitch) of the light at P_LO and at 86°, per column. Kills light rings
that read as swirls when looking up. python3 skymono.py IN OUT [P_LO]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
inp, outp = sys.argv[1], sys.argv[2]
plo = float(sys.argv[3]) if len(sys.argv) > 3 else 44.0
FULL = len(sys.argv) > 4 and sys.argv[4] == "full"
a = np.asarray(Image.open(inp).convert("RGB"), np.float32)
H, W = a.shape[:2]
mx, mn = a.max(-1), a.min(-1)
sat = (mx - mn) / np.maximum(mx, 1)
r_lo = int((0.5 - plo / 180) * H)
sky = (mx > 140) & (sat < 0.3)
sky = ndimage.binary_erosion(sky, iterations=3)
sky[r_lo + 60:] = False
w = sky.astype(np.float32)
sg = (24, 60)
den = ndimage.gaussian_filter(w, sg, mode=("nearest", "wrap"))
M = np.stack([ndimage.gaussian_filter(a[..., c] * w, sg, mode=("nearest", "wrap")) for c in range(3)], -1) / np.maximum(den, 1e-4)[..., None]
r_hi = int((0.5 - 86 / 180) * H)
rows = np.arange(H)
t = np.clip((rows - r_hi) / (r_lo - r_hi), 0, 1)[:, None, None]
lo = ndimage.gaussian_filter1d(M[r_lo], 160, axis=0, mode='wrap')
hi = M[r_hi].mean(0, keepdims=True)
T = hi[None] * (1 - t) + lo[None] * t
corr = T - M
fade = np.clip((r_lo - rows) / 40, 0, 1)[:, None, None]
alpha = ndimage.gaussian_filter(sky.astype(np.float32), 2)[..., None] * fade
out = a + (T - a + np.random.default_rng(3).normal(0, 0.8, a.shape)) * alpha if FULL else a + corr * alpha
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(outp, quality=93)
print("sky gradient", plo)
