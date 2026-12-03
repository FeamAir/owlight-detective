#!/usr/bin/env python3
"""Round 10 (artist): GATE-1 — the house at the end of the avenue is the same house as seen from ALLEY-1 (QA r7 Б2):
honey rubble stone, dark slate hipped roof, two chimneys, stone porch with the dark front door. Source: a Kontext
picture of the ALLEY-1 front with the owl fountain taken away (edit_A1r10/v2 — used only as a source). Cut out
(sky by colour, the neighbour wall and tree outside the facade), fitted to the blockout place (yaw −4.2…+4.2°,
ground −1.0°, ridge +5.5°, as r9/g1_house.py), toned to the haze of the distance, pasted over the panorama as it was
before round 9 (so nothing of the r9 house shows through).
  g1_house2.py KONTEXT_00.png PANO_BASE.jpg PANO_OUT.jpg"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

W, H = 4096, 2048
PPD = W / 360
src = np.asarray(Image.open(sys.argv[1]).convert("RGB").resize((1024, 1024), Image.LANCZOS), np.float32)
Y0, Y1, X0, X1 = 175, 748, 30, 966                     # chimney tops … ground line, eave tips
FX0, FX1, GY, RY = 52, 945, 742, 235                   # facade edges, ground line, ridge (source px)
house = src[Y0:Y1, X0:X1]
r, g, b = house[..., 0], house[..., 1], house[..., 2]
sky = ((b > r + 8) & (b > 150)) | ((house.mean(-1) > 185) & (house.max(-1) - house.min(-1) < 40))
a = ~sky
yy, xx = np.mgrid[Y0:Y1, X0:X1]
a &= ~(((xx < FX0) | (xx > FX1)) & (yy > 322))       # below the eaves: only the facade (no neighbour wall, no tree)
a &= ~((xx > 955) | (xx < 34))
from PIL import ImageDraw  # noqa: E402
top = Image.new("L", (X1 - X0, Y1 - Y0), 0)                 # above the eaves: only the hipped roof and the chimneys
d = ImageDraw.Draw(top)
d.polygon([(p[0] - X0, p[1] - Y0) for p in [(34, 322), (962, 322), (945, 298), (622, 230), (350, 232), (50, 298)]], fill=1)
d.rectangle([200 - X0, 182 - Y0, 263 - X0, 262 - Y0], fill=1); d.rectangle([698 - X0, 184 - Y0, 760 - X0, 262 - Y0], fill=1)
a &= np.asarray(top, bool) | (yy > 322)
a = ndimage.binary_opening(a, iterations=1)
a = ndimage.binary_fill_holes(a)
sx = 8.4 * PPD / (FX1 - FX0); sy = 6.5 * PPD / (GY - RY)
hw, hh = int(round(house.shape[1] * sx)), int(round(house.shape[0] * sy))
rgba = np.dstack([house, a * 255.0]).clip(0, 255).astype(np.uint8)
sm = np.asarray(Image.fromarray(rgba, "RGBA").resize((hw * 4, hh * 4), Image.LANCZOS).resize((hw, hh), Image.LANCZOS),
                np.float32)
col, al = sm[..., :3], sm[..., 3:] / 255
pano = np.asarray(Image.open(sys.argv[2]).convert("RGB"), np.float32)
x0 = int(round((0.5 + (-4.2) / 360) * W - (FX0 - X0) * sx))
y0 = int(round((0.5 - (-1.0) / 180) * H - (GY - Y0) * sy))
reg = pano[y0:y0 + hh, x0:x0 + hw]
al[:, max(0, 2096 - x0):] = 0                                            # the near gate pillar stays in front
haze = np.array([214, 206, 190], np.float32)
col = col * 0.82 + haze * 0.18                                               # distance haze (≈ 45 m)
col = col * 0.92 + reg.mean((0, 1)) * 0.08
pano[y0:y0 + hh, x0:x0 + hw] = reg * (1 - al) + col * al
Image.fromarray(np.clip(pano, 0, 255).astype(np.uint8)).save(sys.argv[3], quality=93)
print("house", hw, "x", hh, "px at", x0, y0)
