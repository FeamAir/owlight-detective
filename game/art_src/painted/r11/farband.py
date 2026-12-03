#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 — the far gravel (pitch −3..−16) had stayed a flat blurry beige with a hard edge at −15
(the down-view grain pass did not reach it). The grain pass is re-run with a near-horizon down view (fov 172,
gravel_detail.py → G) and laid in only on the blockout ground of that band, minus the fountain basin and the
door steps (yaw/pitch boxes). No AI.
  farband.py BASE G BLK_PREFIX OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

W, H = 4096, 2048
EXCL = [(-168, -146, -8.5, 10)]                               # door steps (yaw ~ -157)
base, gp, blk, outp = sys.argv[1:5]
C = np.asarray(Image.open(base).convert("RGB"), np.float32)
G = np.asarray(Image.open(gp).convert("RGB"), np.float32)
nrm = np.asarray(Image.open(blk + "_normal.png").convert("RGB").resize((W, H), Image.NEAREST), np.float32) / 127.5 - 1
yy, xx = np.mgrid[0:H, 0:W]
pitch = 90 - (yy + 0.5) / H * 180; yaw = (xx + 0.5) / W * 360 - 180
m = nrm[..., 1] > 0.8
for y0, y1, p0, p1 in EXCL:
    m &= ~((yaw >= y0) & (yaw <= y1) & (pitch >= p0) & (pitch <= p1))
# fountain: where the blockout differs from its ground colour inside the fountain box (as in a2_comp.py)
bb = np.asarray(Image.open(blk + "_beauty.png").convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
yw = np.where(yaw < 0, yaw + 360, yaw)
box = (yw > 125) & (yw < 190) & (pitch > -32) & (pitch < 8)
gcol = np.median(bb[box & m], 0)
fz = box & ((bb.mean(-1) > gcol.mean() + 25) | (bb[..., 2] > bb[..., 0] + 20))   # white stone / blue water, not the dark ruts
fz = ndimage.binary_fill_holes(ndimage.binary_dilation(ndimage.binary_erosion(fz, iterations=2), iterations=4))
lab, n = ndimage.label(fz)
if n > 1:
    fz = lab == (np.argmax(np.bincount(lab.ravel())[1:]) + 1)
m &= ~ndimage.binary_dilation(fz, iterations=6)
P = 64
wp = lambda a: np.pad(a, ((0, 0), (P, P)), mode="wrap")
m = ndimage.binary_erosion(wp(m), iterations=3)[:, P:-P]
m = ndimage.gaussian_filter(wp(m.astype(np.float32)), 2)[:, P:-P]
band = np.clip((-pitch - 3) / 2, 0, 1) * np.clip((18 + pitch) / 4, 0, 1)
w = (m * band)[..., None]
Image.fromarray(np.clip(C * (1 - w) + G * w, 0, 255).astype(np.uint8)).save(outp)
