#!/usr/bin/env python3
"""bread10.py KITDIR PANTRY_PNG(no bread, 1600x720) OUT_CU.jpg OUT_LAYER.png — two round loaves on the lower pantry
shelf of cu_kit_pantry (zones 2–9: the bread is there, as in the blockout), and the pantry_morning layer (zone 10: the
same shelf empty, a few crumbs). Shapes and shading come from the blockout's loaves (kit base.png of the layer, the
frame at FRAME); crust is painted procedurally in the pantry's dim light; the door jamb of the painted close-up
(x >= JAMB) hides what is behind it."""
import sys
import numpy as np, cv2
from PIL import Image
kit, src, out_cu, out_layer = sys.argv[1:5]
d = f"{kit}/pantry_morning_at_cu_kit_pantry"
FX, FY = 675, 486                     # the layer's frame in the close-up (patch_layers.yaml: rect × 1600 × 720)
JAMB = 142                            # frame x where the painted jamb starts
cu = np.asarray(Image.open(src).convert("RGB"), np.float32)
A = np.asarray(Image.open(f"{d}/base.png").convert("RGB"), np.float32)
al = np.asarray(Image.open(f"{d}/alpha.png").convert("L"), np.float32) / 255
H, W = A.shape[:2]
P = cu[FY:FY + H, FX:FX + W].copy()
rng = np.random.default_rng(10)
# the loaves of the blockout: orange
m = ((A[..., 0] - A[..., 2] > 105) & (A[..., 0] > 120)).astype(np.uint8)
m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
m[:, JAMB:] = 0
n_, lb_, st_, _ = cv2.connectedComponentsWithStats(m)
m = np.isin(lb_, [i for i in range(1, n_) if st_[i, 4] > 200]).astype(np.uint8)
L = A.mean(2)
s = np.clip(L / np.median(L[m > 0]), 0.45, 1.35)
s = cv2.GaussianBlur(s, (0, 0), 1.2)
# crust: golden brown, darker and redder at the base, flour dust on top, fine crackle
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
def noise(sig, k=1.0):
    n = cv2.GaussianBlur(rng.standard_normal((H, W)).astype(np.float32), (0, 0), sig)
    return n / (n.std() + 1e-6) * k
n1, n2, n3 = noise(0.8), noise(2.5), noise(6)
ys = np.where(m > 0, yy, np.nan)
top = np.nanmin(ys, 0); bot = np.nanmax(ys, 0)
v = np.clip((yy - top[None]) / np.maximum(bot - top, 1)[None], 0, 1)          # 0 at the top of a loaf, 1 at its foot
v = np.nan_to_num(v)
crust = np.stack([118 - 30 * v, 74 - 26 * v, 36 - 14 * v], -1)               # RGB
crust *= (1 + 0.10 * n2 + 0.06 * n3)[..., None]
crust += (rng.random((H, W)) < 0.03)[..., None] * 18 * (1 - v)[..., None]      # flour specks on the top
# two score marks across each loaf (darker grooves with a lit lip)
lab_n, lab = cv2.connectedComponents(m)
for i in range(1, lab_n):
    ys_, xs_ = np.nonzero(lab == i)
    cx, cy = xs_.mean(), ys_.mean() - 0.12 * (ys_.max() - ys_.min())
    rw = 0.5 * (xs_.max() - xs_.min())
    for k in (-0.28, 0.22):
        x0 = cx + k * rw * 2
        g = np.exp(-(((xx - x0) - 0.45 * (yy - cy)) ** 2) / 4.0) * np.exp(-((yy - cy) ** 2) / (0.09 * rw * rw + 1))
        crust *= (1 - 0.45 * g)[..., None]
        crust += 14 * np.exp(-(((xx - x0 - 2.2) - 0.45 * (yy - cy)) ** 2) / 2.0)[..., None] * np.exp(-((yy - cy) ** 2) / (0.09 * rw * rw + 1))[..., None]
crust *= (1 + 0.05 * n1)[..., None]
loaf = crust * s[..., None] * 0.52                                            # the pantry's dim light
# soft edge, contact shadow on the shelf
me = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 0.8)[..., None]
sh = cv2.GaussianBlur(np.roll(m, 3, 0).astype(np.float32), (0, 0), 4)
sh[:, JAMB:] = 0
base_sh = P * (1 - 0.5 * np.clip(sh, 0, 1))[..., None]
with_bread = base_sh * (1 - me) + loaf * me
# the morning: the bread gone, crumbs on the shelf where it lay
crumbs = P.copy()
for i in range(1, lab_n):
    ys_, xs_ = np.nonzero(lab == i)
    fy = ys_.max() - 3
    for _ in range(9):
        x = int(rng.uniform(xs_.min() + 4, xs_.max() - 4)); y = int(fy + rng.uniform(-3, 2))
        if 0 <= y < H and x < JAMB:
            crumbs[y, x] = crumbs[y, x] * 0.4 + np.float32([58, 40, 24]) * 0.6
cu2 = cu.copy(); cu2[FY:FY + H, FX:FX + W] = with_bread
Image.fromarray(np.clip(cu2, 0, 255).astype(np.uint8)).save(out_cu, quality=92)
# the layer covers its alpha; outside the bread it is the painted close-up as it stands
Image.fromarray(np.dstack([np.clip(crumbs, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out_layer)
print("loaves:", lab_n - 1, "px", int(m.sum()))
