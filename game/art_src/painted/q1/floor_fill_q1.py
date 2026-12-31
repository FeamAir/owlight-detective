#!/usr/bin/env python3
"""Floor touch-up on a painted panorama (coordinator, 31.12): a blotchy / patched part of a board floor is refilled
with the same floor seen elsewhere, moved along the boards on the floor plane (the boards stay continuous: a shift
along their run keeps every joint line), and given the light of its surroundings (normalised blur of the floor
around the region). Floor plane from the eye: a direction (yaw, pitch<0) meets it at r = 1/tan(−pitch) (the height
only scales the plane, the shift is in the same units).

  floor_fill_q1.py PANO.jpg OUT.jpg --poly x,y x,y ... --board 45 --shift 1.2 [--feather 6] [--sigma 30]
  x may run past the width (wraps). --board: the boards' run as a yaw (either end). --shift: along the run, + toward
  the board yaw."""
import argparse
import numpy as np, cv2
from PIL import Image
from scipy import ndimage

ap = argparse.ArgumentParser()
ap.add_argument("src"); ap.add_argument("dst")
ap.add_argument("--poly", nargs="+", required=True)
ap.add_argument("--board", type=float, required=True)
ap.add_argument("--shift", type=float, required=True)
ap.add_argument("--across", type=float, default=0.0)
ap.add_argument("--feather", type=float, default=6.0)
ap.add_argument("--sigma", type=float, default=30.0)
ap.add_argument("--keep", nargs="*", default=[])
a = ap.parse_args()
eq = np.asarray(Image.open(a.src).convert("RGB")).astype(np.float32)
H, W = eq.shape[:2]
pts = np.array([[float(v) for v in p.split(",")] for p in a.poly])
x0 = int(np.floor(pts[:, 0].min())) - 80
x1 = int(np.ceil(pts[:, 0].max())) + 80
y0 = max(0, int(pts[:, 1].min()) - 80); y1 = min(H, int(pts[:, 1].max()) + 80)
# work in a strip (wrapping)
cols = np.arange(x0, x1) % W
strip = eq[y0:y1][:, cols]
mask = np.zeros(strip.shape[:2], np.uint8)
cv2.fillPoly(mask, [np.round(pts - [x0, y0]).astype(np.int32)], 1)
for kp in a.keep:                               # polygons inside to leave as they are (rugs, furniture feet…)
    kpts = np.array([[float(v) for v in p.split(",")] for p in kp.split(";")])
    cv2.fillPoly(mask, [np.round(kpts - [x0, y0]).astype(np.int32)], 0)
ys, xs = np.mgrid[y0:y1, x0:x1].astype(np.float32)
yaw = np.radians((xs + 0.5) / W * 360.0 - 180.0)
pitch = np.radians(90.0 - (ys + 0.5) / H * 180.0)
r = 1.0 / np.tan(np.clip(-pitch, 1e-3, None))
X, Z = r * np.sin(yaw), -r * np.cos(yaw)
b = np.radians(a.board)
d = np.array([np.sin(b), -np.cos(b)]); n_ = np.array([d[1], -d[0]])
X2 = X + a.shift * d[0] + a.across * n_[0]; Z2 = Z + a.shift * d[1] + a.across * n_[1]
yaw2 = np.degrees(np.arctan2(X2, -Z2)); r2 = np.hypot(X2, Z2); pitch2 = -np.degrees(np.arctan(1.0 / r2))
sx = np.mod(yaw2 / 360.0 + 0.5, 1.0) * W - 0.5; sy = (0.5 - pitch2 / 180.0) * H - 0.5
pad = np.concatenate([eq[:, -1:], eq, eq[:, :1]], axis=1)
src = np.stack([ndimage.map_coordinates(pad[..., c], [sy, sx + 1.0], order=1, mode="nearest") for c in range(3)], -1)
# light: normalised blur of the surroundings (outside the mask) vs the blur of the source
m = mask.astype(np.float32)
ring = cv2.dilate(mask, np.ones((61, 61), np.uint8)).astype(np.float32) - m
def nblur(img, w):
    num = cv2.GaussianBlur(img * w[..., None], (0, 0), a.sigma)
    den = cv2.GaussianBlur(w, (0, 0), a.sigma)[..., None] + 1e-4
    return num / den
tgt_light = nblur(strip, ring)
src_light = cv2.GaussianBlur(src, (0, 0), a.sigma)
# far from the ring the normalised blur fades: fill by repeated blur
fill = tgt_light.copy()
for s_ in (2, 4, 8):
    w = cv2.GaussianBlur(ring, (0, 0), a.sigma * s_)
    est = cv2.GaussianBlur(strip * ring[..., None], (0, 0), a.sigma * s_) / (w[..., None] + 1e-4)
    weak = cv2.GaussianBlur(ring, (0, 0), a.sigma)[..., None] < 0.02
    fill = np.where(weak, est, fill)
res = src * (fill / (src_light + 1.0))
alpha = cv2.GaussianBlur(m, (0, 0), a.feather)[..., None] if a.feather > 0 else m[..., None]
alpha = np.clip(alpha * (cv2.erode(mask, np.ones((3, 3), np.uint8)) | (alpha[..., 0] > 0.5))[..., None] * 1.0, 0, 1) if False else alpha
outstrip = strip * (1 - alpha) + res * alpha
out = eq.copy()
out[y0:y1][:, cols] = outstrip
out[y0:y1, :] = out[y0:y1, :]
o2 = eq.copy(); 
for i, c in enumerate(cols):
    o2[y0:y1, c] = outstrip[:, i]
Image.fromarray(np.clip(o2, 0, 255).astype(np.uint8)).save(a.dst, quality=95)
print("filled", int(mask.sum()), "px")
