"""Zone 1 art round 3 (decision 41): Sky inside BOX refilled from a smooth fit (poly in row, linear in column) of clean sky in SRC boxes; tree pixels kept.
python3 skyfill.py IN OUT x0,y0,x1,y1 sx0,sy0,sx1,sy1[;...] [feather]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
inp, outp = sys.argv[1], sys.argv[2]
x0, y0, x1, y1 = map(int, sys.argv[3].split(","))
srcs = [list(map(int, s.split(","))) for s in sys.argv[4].split(";")]
fe = int(sys.argv[5]) if len(sys.argv) > 5 else 24
a = np.asarray(Image.open(inp).convert("RGB"), np.float32)
H, W = a.shape[:2]
mx, mn = a.max(-1), a.min(-1)
sat = (mx - mn) / np.maximum(mx, 1)
tree = ((a[..., 0] - a[..., 2] > 60) & (sat > 0.35)) | (mx < 95)
tree = ndimage.binary_dilation(ndimage.binary_opening(tree, iterations=1) | (mx < 80), iterations=2)
yy, xx = np.mgrid[0:H, 0:W]
src = np.zeros((H, W), bool)
for s in srcs:
    src[s[1]:s[3], s[0]:s[2]] = True
src &= ~ndimage.binary_dilation(tree, iterations=6)
Y = yy[src] / H; X = xx[src] / W
A = np.stack([np.ones_like(Y), Y, Y ** 2, Y ** 3, X, X * Y], 1)
fill = np.zeros_like(a)
Yf, Xf = yy / H, xx / W
Af = np.stack([np.ones_like(Yf), Yf, Yf ** 2, Yf ** 3, Xf, Xf * Yf], -1)
for c in range(3):
    k = np.linalg.lstsq(A, a[..., c][src], rcond=None)[0]
    fill[..., c] = Af @ k
box = np.zeros((H, W), np.float32)
box[y0:y1, x0:x1] = 1
box = ndimage.gaussian_filter(box, fe / 2.5) * (box > 0) if False else ndimage.gaussian_filter(box, fe / 2.5)
alpha = box * ~tree
alpha = ndimage.gaussian_filter(alpha, 1.0)
out = a * (1 - alpha[..., None]) + (fill + np.random.default_rng(1).normal(0, 1.0, a.shape)) * alpha[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(outp, quality=93)
print("skyfill", sys.argv[3])
