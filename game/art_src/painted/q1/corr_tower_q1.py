#!/usr/bin/env python3
"""Quality pass B, zone 6 (revisit: «башня в окне коридора (pan_corr_n1_day) не та, что в зоне 1»). The tower seen
through the corridor window is made the zone 1 tower (ALLEY-1, PATH-1, PIER-1; zone1-paint-log r17): no battlements —
a steep dark slate pyramid roof with a small finial; the dials dark bronze, hands and numerals not readable
(DLG-CORR-002 «Циферблат тёмный, стрелок отсюда не разглядеть»); the stretched strip under the transom bar replaced by
the masonry below it. Only glass pixels change (the window frame is kept). No AI. corr_tower_q1.py IN OUT"""
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
im = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
o = im.copy()
OX, OY = 2600, 500
c = im[OY:OY + 500, OX:OX + 400]
co = c.copy()
r, g, b = co[..., 0], co[..., 1], co[..., 2]
L = co.mean(-1)
frame = ((r - b) > 8) & ((r - b) < 42) & ((r - g) < 16) & (L > 150)
frame = ndimage.binary_closing(ndimage.binary_opening(frame, iterations=2), iterations=2)
glass = ~frame
glass[:, :63] = False
for x in range(56, 400):                      # above the top bar of the frame is the room, not the glass
    col = frame[:140, x]
    ys = np.where(col)[0]
    if ys.size:
        y = ys[0]
        while y < 139 and col[y + 1]:
            y += 1
        glass[:y + 1, x] = False
# 1) the strip under the transom bar (rows 346–374): masonry from just below, shifted up
src = co[378:406, 56:262].copy()
blk = np.zeros((500, 400), bool); blk[346:374, 56:262] = True
c[346:374, 56:262] = np.where(glass[346:374, 56:262, None], src, c[346:374, 56:262])
# 2) battlements → sky: the sky of the right pane, row by row
sky_col = co[:, 320:390].mean(1)
bat = np.zeros((500, 400), bool); bat[40:112, 56:262] = True
c[bat & glass] = np.repeat(sky_col[:, None, :], 400, 1)[bat & glass]
# 3) the pyramid roof: two faces over the cornice, apex behind the frame top
m1 = Image.new("L", (400, 500), 0); m2 = Image.new("L", (400, 500), 0)
ImageDraw.Draw(m1).polygon([(60, 114), (152, 120), (160, -60)], fill=255)
ImageDraw.Draw(m2).polygon([(152, 120), (260, 112), (160, -60)], fill=255)
m1 = np.asarray(m1) > 0; m2 = np.asarray(m2) > 0
rng = np.random.default_rng(3)
yy, xx = np.mgrid[0:500, 0:400]
tiles = 0.06 * np.sin(yy / 3.2) + 0.04 * rng.standard_normal((500, 400))
tiles = ndimage.gaussian_filter(tiles, 0.8)
slate_l = np.array([64, 68, 76], np.float32); slate_r = np.array([92, 97, 106], np.float32)
for m, col in ((m1, slate_l), (m2, slate_r)):
    sel = m & glass
    c[sel] = (col * (1 + tiles[..., None]))[sel]
# eave line and the finial
eave = np.zeros((500, 400), bool)
for x in range(60, 260):
    y = int(round(114 + (x - 60) * 6 / 92)) if x < 152 else int(round(120 - (x - 152) * 8 / 108))
    eave[y - 1:y + 2, x] = True
c[eave & glass] = np.array([48, 46, 44], np.float32)
# 4) the dials: dark bronze discs, no numerals (inside the old rings)
for cx, cy, rx, ry in ((103, 178, 27, 35), (203, 160, 28, 27)):
    d = ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
    disc = (d < 1.0) & glass
    rim = (d >= 0.78) & (d < 1.0) & glass
    sh = np.clip(0.9 + 0.2 * (yy - cy) / ry, 0.7, 1.1)[..., None]
    c[disc] = (np.array([84, 70, 48], np.float32) * sh)[disc]
    c[rim] = np.array([112, 92, 58], np.float32)
c = ndimage.gaussian_filter(c, (0.5, 0.5, 0)) * glass[..., None] + co * (~glass)[..., None]
im[OY:OY + 500, OX:OX + 400] = c
Image.fromarray(np.clip(im + 0.5, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=95)
