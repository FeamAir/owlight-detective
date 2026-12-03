"""Round 5, VP-PIER-1: the bright halo band just above the far mountain ridge (reads as a light streak when looking
up) — per column, the sky between the ridge and 45 px above it takes the sky colour from 45–60 px above (smoothed
sideways, vertical gradient kept). python3 pier_halo.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
X0, X1 = 2230, 2960
lum = a.mean(-1)
ridge = np.zeros(W, int)
for x in range(X0, X1):
    col = lum[560:900, x]
    dark = col < 150
    run = np.convolve(dark.astype(float), np.ones(12), "valid") >= 11
    ridge[x] = 560 + (int(np.argmax(run)) if run.any() else 340)
r = ndimage.median_filter(ridge[X0:X1], 9).astype(float)
ridge[X0:X1] = r
REACH, S0, S1 = 48, 50, 70
ref = np.zeros((X1 - X0, 3), np.float32)
grad = np.zeros((X1 - X0, 3), np.float32)
for i, x in enumerate(range(X0, X1)):
    y = ridge[x]
    ref[i] = a[y - S1:y - S0, x].mean(0)
    grad[i] = (a[y - S0 - 5:y - S0, x].mean(0) - a[y - S1:y - S1 + 5, x].mean(0)) / (S1 - S0 - 5)
ref = ndimage.gaussian_filter1d(ref, 12, axis=0)
grad = ndimage.gaussian_filter1d(np.clip(grad, -1, 1), 20, axis=0)
out = a.copy()
side = np.clip(np.minimum(np.arange(X1 - X0), X1 - X0 - 1 - np.arange(X1 - X0)) / 40, 0, 1)
rng = np.random.default_rng(5)
for i, x in enumerate(range(X0, X1)):
    y = ridge[x]
    for k in range(1, REACH + S0):
        yy = y - k
        target = ref[i] + grad[i] * (S1 - S0) / 2 + grad[i] * (S0 - k)
        w = np.clip((REACH + S0 - k) / 20, 0, 1) * side[i]
        out[yy, x] = a[yy, x] * (1 - w) + (target + rng.normal(0, 0.8, 3)) * w
# the slope's warm vertical stripe: colour (not light) of the slope smoothed sideways, under the ridge, above the trees
hill = np.zeros((H, W), np.float32)
for x in range(X0, X1):
    hill[ridge[x] + 3:min(ridge[x] + 160, 768), x] = 1
hill = ndimage.gaussian_filter(hill, 4)
L = out.mean(-1, keepdims=True)
chroma = out - L
cs = ndimage.gaussian_filter(chroma * hill[..., None], (6, 90, 0)) / np.maximum(ndimage.gaussian_filter(hill, (6, 90)), 1e-3)[..., None]
Ls = ndimage.gaussian_filter(L[..., 0] * hill, (6, 60)) / np.maximum(ndimage.gaussian_filter(hill, (6, 60)), 1e-3)
Lb = ndimage.gaussian_filter(L[..., 0], (6, 12))
Lnew = L[..., 0] - Lb + (Lb * 0.4 + Ls * 0.6)
out = out * (1 - hill[..., None]) + (Lnew[..., None] + cs) * hill[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
print("halo evened")
