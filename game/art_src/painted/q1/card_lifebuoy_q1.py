#!/usr/bin/env python3
"""HS-PIER-LIFEBUOY card (QA full-run r2): the rail beam crossed the lifebuoy. The beam is taken out (door planks and
floor continued by mirroring the rows next to it; planks are vertical) and the ring is painted whole, red-white
(slice-01-spec 3.x: «красно-белый круг»), its light carried over from the visible part. Shapes set by hand on the
960 × 960 cut. Usage: card_lifebuoy_q1.py SRC.jpg OUT.jpg"""
import sys
import numpy as np, cv2
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
H, W = im.shape[:2]
xs = np.arange(W)
yy = np.arange(H)[:, None]
TOP = lambda x: 528 - (528 - 126) * x / 692.0           # beam: upper edge of its dark top face
BOT = lambda x: 806 - (806 - 262) * x / 735.0           # beam: lower edge of its front
X_END = 742
FLOOR = lambda x: 600 + 0.127 * x                       # door / floor joint (light strip)
beam = (yy > TOP(xs)[None, :]) & (yy < BOT(xs)[None, :]) & (xs[None, :] < X_END)
out = im.copy()
lum0 = im.mean(-1)
# ring: the front face ellipse and the back one (the tube's side), their hull; the hole
def ell(c, ax, a):
    m = np.zeros((H, W), np.uint8); cv2.ellipse(m, (c, ax, a), 1, -1); return m > 0
front = ell((470, 488), (300, 640), 8)
back = ell((444, 500), (300, 640), 8)
hull_pts = cv2.findNonZero((front | back).astype(np.uint8))
hull = np.zeros((H, W), np.uint8); cv2.fillConvexPoly(hull, cv2.convexHull(hull_pts), 1)
hole = ell((478, 500), (46, 282), 8)
ring = (hull > 0) & ~hole
# 1) background under the beam
for x in range(X_END):
    y0, y1 = int(TOP(x)) - 2, int(BOT(x)) + 3
    fy = FLOOR(x)
    ma = im[max(0, y0 - 24):max(1, y0 - 2), x].mean(0)            # door brightness above and below the beam
    sel = slice(min(H - 2, y1 + 2), min(H - 1, y1 + 24))
    okb = ~(hull[sel, x] > 0)
    mb = im[sel, x][okb].mean(0) if y1 + 24 < fy and okb.sum() > 10 else ma
    for y in range(max(0, y0), min(H, y1)):
        if y < fy:
            ya = y0 - (y - y0) - 1
            k = (y - y0) / max(1.0, min(fy, y1) - y0)
            out[y, x] = im[max(0, ya), x] * ((1 - k) + k * (mb.mean() + 1) / (ma.mean() + 1))
        else:
            yb = y1 + (y1 - y)
            out[y, x] = im[min(H - 1, yb), x]
    # the light joint strip
    for y in range(int(fy) - 1, int(fy) + 3):
        if y0 <= y < y1:
            out[y, x] = 0.5 * out[y, x] + 0.5 * np.array([150, 150, 148])
blur = cv2.GaussianBlur(out, (0, 0), 1.0)
bm = beam & ~ring
out[bm] = 0.6 * out[bm] + 0.4 * blur[bm]
# the hole under the beam: dark planks seen through
hb = hole & beam
dark = np.median(im[hole & ~beam & (lum0 < 80)], axis=0)
out[hb] = dark + np.random.default_rng(5).normal(0, 2, (hb.sum(), 3))
hs = cv2.GaussianBlur(hole.astype(np.float32), (0, 0), 6)
inner_sh = hole & (hs < 0.75)                               # the tube's inner side darkens toward the hole edge

# 2) the ring: its visible light, inpainted under the beam
lum = im.mean(-1)
vis = ring & ~beam & (lum > 120)
Lsrc = np.where(vis, lum, 0).astype(np.float32)
miss = (ring & ~vis).astype(np.uint8)
L = cv2.inpaint(np.clip(Lsrc, 0, 255).astype(np.uint8), miss, 25, cv2.INPAINT_TELEA).astype(np.float32)
L = np.where(vis, lum, cv2.GaussianBlur(L, (0, 0), 8))
L = cv2.GaussianBlur(L, (0, 0), 1.5) / 225.0
# rim darkening: a round tube
dist = cv2.distanceTransform(ring.astype(np.uint8), cv2.DIST_L2, 5)
tube = 0.78 + 0.22 * np.clip(dist / 9.0, 0, 1) ** 0.6
# red-white quarters, by the angle around the ring's axis (front ellipse normalised)
t = np.deg2rad(8)
X = xs[None, :] - 461.0; Y = yy - 494.0
u = (X * np.cos(t) + Y * np.sin(t)) / 150.0; v = (-X * np.sin(t) + Y * np.cos(t)) / 320.0
phi = np.degrees(np.arctan2(v, u)) % 360
red_q = np.abs(((phi - 45.0) % 90.0) - 45.0) > 29.0           # four red bands, 32° each, at 45° + k·90°
white = np.array([230, 226, 216], np.float32); redc = np.array([182, 40, 34], np.float32)
base = np.where(red_q[..., None], redc, white)
col = base * (np.clip(L, 0.5, 1.08) * tube)[..., None]
col += np.random.default_rng(3).normal(0, 2.0, col.shape)
aa = cv2.GaussianBlur(ring.astype(np.float32), (0, 0), 0.9)[..., None]
out = out * (1 - aa) + col * aa
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(dst, quality=92)
