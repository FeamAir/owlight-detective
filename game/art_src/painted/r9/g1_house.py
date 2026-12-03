#!/usr/bin/env python3
"""Round 9 (artist): GATE-1 — the manor front at the end of the avenue, under the tower, as in the blockout
(yaw −4.2…+4.2°, ground at pitch −1.0°, ridge +5.5°). The house is cut from a Kontext picture of this very view
(edit_G1r9/v0, which reframed the shot and so could not be pasted as is), squeezed to the blockout size, sky
removed by colour, a little distance haze, and pasted into the panorama. No fountain (the generated one is a
different design than the owl fountain of ALLEY-2; at 45 m it is a few pixels).
  g1_house.py KONTEXT.png PANO_IN.jpg PANO_OUT.jpg"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

W, H = 4096, 2048
PPD = W / 360
src = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
house = src[170 + 20:170 + 378, 320 + 20:320 + 510]              # chimneys … ground line, facade edges
r, g, b = house[..., 0], house[..., 1], house[..., 2]
sky = (b > r + 12) & (b > 120)
lawn = (g > r + 6) & (g > b + 6)
a = (~sky & ~lawn).astype(np.float32)
a = ndimage.binary_opening(a > 0.5, iterations=1).astype(np.float32)
# facade x 25..505 of the crop → 8.4°; ground y 378 → −1.0°, ridge y 75 → +5.5°
sx = 8.4 * PPD / (505 - 25); sy = 6.5 * PPD / (378 - 75)
hw, hh = int(round(house.shape[1] * sx)), int(round(house.shape[0] * sy))
rgba = np.dstack([house, a * 255]).clip(0, 255).astype(np.uint8)
sm = np.asarray(Image.fromarray(rgba, "RGBA").resize((hw * 4, hh * 4), Image.LANCZOS).resize((hw, hh), Image.LANCZOS),
                np.float32)
col, al = sm[..., :3], sm[..., 3:] / 255
pano = np.asarray(Image.open(sys.argv[2]).convert("RGB"), np.float32)
x_face0 = (0.5 + (-4.2) / 360) * W - (25 - 20) * sx * 0 - 5 * sx      # crop x 20 is 5 px left of facade start
x0 = int(round((0.5 + (-4.2) / 360) * W - 5 * sx))
y_ground = (0.5 - (-1.0) / 180) * H
y0 = int(round(y_ground - (378 - 20) * sy))
reg = pano[y0:y0 + hh, x0:x0 + hw]
haze = np.array([214, 206, 190], np.float32)
col = (col * np.array([1.0, 0.95, 0.84])) * 0.8 + haze * 0.2                 # honey tone, distance haze
col = col * 0.9 + reg.mean((0, 1)) * 0.1
pano[y0:y0 + hh, x0:x0 + hw] = reg * (1 - al) + col * al
Image.fromarray(np.clip(pano, 0, 255).astype(np.uint8)).save(sys.argv[3], quality=93)
print("house", hw, "x", hh, "px at", x0, y0)
