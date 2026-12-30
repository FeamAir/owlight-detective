#!/usr/bin/env python3
"""Quality pass B: the item card of HS-TOW-HATCH (DLG-Z12-002 «Засов на окошке — снаружи»). Cut from pan_tow_landing it
came out ×8.4 — dark and soft. Painted here, no AI, after the painted view (the iron hatch plate on the plank door,
the bolt across it running out to a keeper on the plank, lantern light from the upper right): oak planks with grain
and seams, the iron plate with a raised rim, rivets and rust, the hatch's own gap and two hinge knuckles below, the
round bolt in two staples with its knob, shot into the keeper (the bolt is on this side — outside). 960×960.
card_hatch_q1.py OUT.jpg"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
N = 960
rng = np.random.default_rng(12)
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
def nz(s, sx=None):
    n = ndimage.gaussian_filter(rng.standard_normal((N, N)).astype(np.float32), (s, sx or s))
    return n / (np.abs(n).max() + 1e-6)
# planks
seams = [0, 170, 365, 540, 735, 905]
wood = np.array([92, 60, 36], np.float32)
grain = 0.16 * nz(18, 1.2) + 0.08 * nz(60, 3) + 0.05 * nz(2)
pid = np.digitize(xx, seams)
tone = (0.85 + 0.25 * np.sin(pid * 2.3))
img = wood * (tone * (1 + grain))[..., None]
for s in seams[1:]:
    d = np.abs(xx - s - 3 * np.sin(yy / 140))
    img *= (1 - 0.75 * np.exp(-(d / 3.0) ** 2))[..., None]
# knots
for kx, ky in ((90, 820), (640, 120)):
    r = np.hypot((xx - kx) / 1.0, (yy - ky) / 2.2)
    img *= (1 - 0.45 * np.exp(-(r / 16) ** 2))[..., None]
# the iron plate
X0, Y0, X1, Y1 = 150, 240, 800, 700
plate = (xx >= X0) & (xx < X1) & (yy >= Y0) & (yy < Y1)
iron = np.array([46, 41, 38], np.float32) * (1 + 0.10 * nz(1.5) + 0.12 * nz(25))[..., None]
rust = np.clip(nz(6) * 2.2 - 0.9, 0, 1) * np.clip(nz(40) + 0.4, 0, 1)
iron = iron * (1 - rust[..., None]) + np.array([88, 50, 30], np.float32) * rust[..., None]
# drop shadow of the plate on the planks (light from the upper right)
sh = ndimage.gaussian_filter(((xx >= X0 - 14) & (xx < X1 - 14) & (yy >= Y0 + 16) & (yy < Y1 + 16)).astype(np.float32), 8)
img *= (1 - 0.55 * sh * (~plate))[..., None]
img = np.where(plate[..., None], iron, img)
# the raised rim: lit top/right, dark bottom/left
rim = 22
inner = (xx >= X0 + rim) & (xx < X1 - rim) & (yy >= Y0 + rim) & (yy < Y1 - rim)
ring = plate & ~inner
lit = ring & ((yy < Y0 + rim) | (xx >= X1 - rim))
img[lit] *= 1.3
img[ring & ~lit] *= 0.7
# the hatch's own gap inside the rim
G = 46
gap = plate & ~((xx >= X0 + G + 3) & (xx < X1 - G - 3) & (yy >= Y0 + G + 3) & (yy < Y1 - G - 3)) & \
      (xx >= X0 + G) & (xx < X1 - G) & (yy >= Y0 + G) & (yy < Y1 - G)
img[gap] = np.array([10, 9, 8], np.float32)
# rivets
def rivet(cx, cy, r=9):
    d = np.hypot(xx - cx, yy - cy)
    m = d < r
    shade = np.clip(1.25 - ((xx - cx + r * 0.4) ** 2 + (yy - cy + r * 0.4) ** 2) ** 0.5 / r * 0.9, 0.35, 1.4)
    img[m] = (np.array([70, 63, 57], np.float32) * shade[..., None])[m]
    sm = (np.hypot(xx - cx + 3, yy - cy - 4) < r + 2) & ~m & plate
    img[sm] *= 0.75
for x in np.linspace(X0 + 11, X1 - 11, 7):
    rivet(x, Y0 + 11); rivet(x, Y1 - 11)
for y in np.linspace(Y0 + 11, Y1 - 11, 5)[1:-1]:
    rivet(X0 + 11, y); rivet(X1 - 11, y)
# two hinge knuckles under the hatch (it drops down to open)
for hx in (300, 620):
    m = (xx > hx - 40) & (xx < hx + 40) & (yy > Y1 - G - 14) & (yy < Y1 - G + 10)
    t = np.clip((yy - (Y1 - G - 14)) / 24, 0, 1)
    img[m] = (np.array([66, 60, 55], np.float32) * (0.6 + 0.8 * np.sin(np.pi * t))[..., None])[m]
# the bolt: a round bar across, in two staples, its knob, shot into a keeper on the plank
BY, BR = 468, 15
bx0, bx1 = 430, 905
bar = (xx >= bx0) & (xx < bx1) & (np.abs(yy - BY) < BR)
t = (yy - BY) / BR
cyl = np.clip(0.55 + 0.75 * np.cos(np.clip(t + 0.35, -1.5, 1.5) * 1.3), 0.25, 1.5)
steel = np.array([84, 80, 76], np.float32)
bsh = ndimage.gaussian_filter((((xx >= bx0 - 10) & (xx < bx1 - 10) & (np.abs(yy - BY - 14) < BR))).astype(np.float32), 6)
img *= (1 - 0.6 * bsh * (~bar))[..., None]
img[bar] = (steel * cyl[..., None])[bar]
img[bar & (rng.random((N, N)) < 0.02)] *= 0.6
def staple(cx, w=34, h=30, col=(60, 55, 50)):
    m = (np.abs(xx - cx) < w / 2) & (np.abs(yy - BY) < BR + h / 2)
    tt = (xx - cx) / (w / 2)
    img[m] = (np.array(col, np.float32) * np.clip(1.05 - 0.45 * tt, 0.5, 1.5)[..., None])[m]
    for sy in (BY - BR - h / 2 + 6, BY + BR + h / 2 - 6):
        rivet(cx, sy, 5)
staple(480); staple(720)
staple(870, w=40, h=36, col=(54, 49, 45))                 # the keeper on the plank, past the plate
# the knob, standing out of the bar toward us
kd = np.hypot(xx - 600, yy - BY)
km = kd < 24
img[km] = (np.array([96, 90, 84], np.float32) * np.clip(1.4 - np.hypot(xx - 592, yy - BY + 8) / 24, 0.4, 1.4)[..., None])[km]
img[(kd >= 24) & (kd < 30) & (yy > BY)] *= 0.6
# lantern light from the upper right, vignette
L = 0.55 + 0.75 * np.exp(-(((xx - 820) / 700) ** 2 + ((yy - 60) / 620) ** 2))
L *= 1 - 0.35 * (np.hypot(xx - 480, yy - 480) / 680) ** 2
grime = 1 + 0.10 * nz(3) + 0.08 * nz(12)
img = img * (L * grime)[..., None] * 0.78
img = ndimage.gaussian_filter(img, (0.7, 0.7, 0))
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(sys.argv[1], quality=93)
