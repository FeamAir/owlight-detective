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
# an uneven outline: the blockout's ellipsoids pushed in and out by low-frequency noise
wob = cv2.GaussianBlur(rng.standard_normal((H, W)).astype(np.float32), (0, 0), 3.5)
wob /= wob.std() + 1e-6
dist = cv2.distanceTransform(m, cv2.DIST_L2, 3) - cv2.distanceTransform(1 - m, cv2.DIST_L2, 3)
m = (dist + 1.3 * wob > 0).astype(np.uint8)
m[:, JAMB:] = 0
# a dome per loaf: height from the ellipse of the loaf, light from the upper left and the front
yy0, xx0 = np.mgrid[0:H, 0:W].astype(np.float32)
s = np.ones((H, W), np.float32)
n_, lb_, st_, cen_ = cv2.connectedComponentsWithStats(m)
for i in range(1, n_):
    x0, y0, w0, h0 = st_[i, :4]
    cx, cy = x0 + w0 / 2.0, y0 + h0 * 0.58            # the foot is flatter: the crown sits high
    ax, ay = w0 / 2.0 + 1, h0 * 0.62 + 1
    u, v = (xx0 - cx) / ax, (yy0 - cy) / ay
    r2 = np.clip(u * u + v * v, 0, 1)
    z = np.sqrt(1 - r2)
    nx, ny, nz = u, v * 1.3, z + 0.35
    nn = np.sqrt(nx * nx + ny * ny + nz * nz)
    lx, ly, lz = -0.45, -0.75, 0.5
    dif = np.clip((nx * lx + ny * ly + nz * lz) / nn / np.sqrt(lx * lx + ly * ly + lz * lz), 0, 1)
    sh_i = 0.38 + 0.95 * dif ** 1.2                    # shaded foot, lit crown
    sh_i *= 1 - 0.45 * np.clip((v - 0.35) / 0.65, 0, 1)    # the underside turns away into the shelf's shadow
    rim = np.exp(-((np.sqrt(r2) - 0.86) ** 2) / 0.006) * np.clip(-v - 0.1, 0, 1)   # light caught on the upper edge
    sh_i += 0.55 * rim
    s = np.where(lb_ == i, sh_i, s)
s = cv2.GaussianBlur(s, (0, 0), 0.7)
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
foot = cv2.erode(np.roll(m, 2, 0), np.ones((1, 5), np.uint8)).astype(np.float32)
sh = 0.75 * cv2.GaussianBlur(foot, (0, 0), 1.6) + 0.35 * cv2.GaussianBlur(np.roll(m, 4, 0).astype(np.float32), (0, 0), 5)
sh[:, JAMB:] = 0
base_sh = P * (1 - np.clip(sh, 0, 0.8))[..., None]
with_bread = base_sh * (1 - me) + loaf * me
# the morning: the bread gone, crumbs on the shelf where it lay
crumbs = P.copy()
for i in range(1, lab_n):
    ys_, xs_ = np.nonzero(lab == i)
    fy = ys_.max() - 2
    for _ in range(7):
        x = int(rng.uniform(xs_.min() + 4, xs_.max() - 4)); y = int(fy + rng.uniform(-3, 1))
        if not (0 <= y < H - 1 and x < JAMB - 1):
            continue
        col = np.float32([62, 40, 22]) if rng.random() < 0.6 else np.float32([64, 54, 40])   # crust / crumb
        a = rng.uniform(0.2, 0.35)                      # dim: barely above the shelf
        for dy, dx in [(0, 0)] + [(int(rng.integers(0, 2)), int(rng.integers(-1, 2)))][: int(rng.integers(0, 2))]:
            crumbs[y + dy, x + dx] = crumbs[y + dy, x + dx] * (1 - a) + col * a
cu2 = cu.copy(); cu2[FY:FY + H, FX:FX + W] = with_bread
Image.fromarray(np.clip(cu2, 0, 255).astype(np.uint8)).save(out_cu, quality=92)
# the layer covers its alpha; outside the bread it is the painted close-up as it stands
Image.fromarray(np.dstack([np.clip(crumbs, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out_layer)
print("loaves:", lab_n - 1, "px", int(m.sum()))
