#!/usr/bin/env python3
"""Quality pass B, GATE-2 key box (revisit: «3D-заготовка рядом с живописной комнатой»; brief 97 п. 3 — the open box is
now shown for 1.5 s). No AI (two AI passes before broke the outlines and drew letters; fal row 4 of this pass mangled the
keys too). By hand, material by material, the geometry and the hooks/keys/tags untouched:
  wall — old plaster: mottling at two scales, faint brush strokes, warm lamp light falling off from the upper left;
  walnut frame and door — grain along the boards, darker pores, worn lighter edges;
  the back panel — its grain kept, tone a little deeper; the hooks row (keys, tags, the study-key layer rect) as it was.
  keybox_q1.py IN OUT [--pano] (--pano: the box on the GATE-2 panorama, box x0,y0,x1,y1 given by --box)"""
import argparse
import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

ap = argparse.ArgumentParser(); ap.add_argument("src"); ap.add_argument("out")
ap.add_argument("--box", default=None); ap.add_argument("--keys", default="615,205,880,320")
ap.add_argument("--seed", type=int, default=5)
ap.add_argument("--nowall", action="store_true", help="leave the wall (on the panorama the box sits on the painted room wall)")
a = ap.parse_args()
im = np.asarray(Image.open(a.src).convert("RGB")).astype(np.float32) / 255
H, W = im.shape[:2]
x0, y0, x1, y1 = (0, 0, W, H) if not a.box else (int(v) for v in a.box.split(","))
rng = np.random.default_rng(a.seed)
def noise(sig, shape=(H, W)):
    z = ndimage.gaussian_filter(rng.standard_normal(shape).astype(np.float32), sig)
    return z / (z.std() + 1e-6)
hsv = cv2.cvtColor(im, cv2.COLOR_RGB2HSV)
h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
wall = ((s < 0.38) & (v > 0.42) & (h > 15) & (h < 55)).astype(np.float32)
wood = ((v < 0.5) & (s > 0.35) & (h < 40)).astype(np.float32)
back = ((v >= 0.5) & (s > 0.45) & (h > 15) & (h < 40)).astype(np.float32)
roi = np.zeros((H, W), np.float32); roi[y0:y1, x0:x1] = 1
kx0, ky0, kx1, ky1 = (int(v) for v in a.keys.split(","))
keep = np.zeros((H, W), np.float32); keep[ky0:ky1, kx0:kx1] = 1
keep = ndimage.gaussian_filter(keep, 3)
wall, wood, back = (ndimage.gaussian_filter(m, 1.2) * roi * (1 - keep) for m in (wall, wood, back))
if a.nowall:
    wall = wall * 0
out = im.copy()
# plaster
mott = 0.016 * noise(30) + 0.009 * noise(6) + 0.006 * noise(1.2)
strokes = 0.008 * noise((2.5, 18))
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
light = 1.04 - 0.10 * np.hypot((xx - 0.15 * W) / W, (yy - 0.0 * H) / H)
out = out * (1 + (mott + strokes)[..., None] * wall[..., None]) * (1 + (light - 1)[..., None] * wall[..., None])
# walnut grain (vertical boards; the door edge too)
grain = 0.05 * noise((40, 1.0)) + 0.03 * noise((12, 0.6))
pores = np.clip(noise((3, 0.5)) - 1.6, 0, 3) * 0.08
gx = np.abs(ndimage.sobel(ndimage.gaussian_filter((im.mean(-1)), 1.5), 1)) + np.abs(ndimage.sobel(ndimage.gaussian_filter((im.mean(-1)), 1.5), 0))
wear = np.clip(gx * 2.5, 0, 1) * 0.10
f = (1 + grain - pores + wear)[..., None]
out = out * (1 - wood[..., None]) + np.clip(im * f * np.array([1.0, 0.97, 0.93]), 0, 1) * wood[..., None]
# back panel: a touch deeper and less orange
bk = im * np.array([0.93, 0.88, 0.80]) * (1 + 0.04 * noise((25, 2)))[..., None]
out = out * (1 - back[..., None]) + bk * back[..., None]
# a fine paint grain over the whole box area
out = out * (1 + 0.012 * noise(0.7)[..., None] * (roi * (1 - keep) * (0 if a.nowall else 1) + (wood + back))[..., None])
Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8)).save(a.out, quality=94)
