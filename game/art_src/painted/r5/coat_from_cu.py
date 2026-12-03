#!/usr/bin/env python3
"""Round 5b: the pier coat layer cut from the puzzle picture (assets/cu/cu_pier_scene_v14.jpg), so the coat in the
world is the same coat as on the PZ-PIER-01 screen: matte, foreshortened for the low view from VP-PIER-1 (the hat less
than the flat coat), graded to the painted boards at the place, soft shadow on the boards.
python3 coat_from_cu.py PANO.jpg YAW PITCH WIDTH_DEG [HEIGHT_DEG]   (no HEIGHT_DEG: prints the one for the place)
Round 6: warm evening light, the railing shadows of the boards carried over the coat, firmer contact shadow."""
import math
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
GAME = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(GAME / "tools"))
from sprite_match import _pano_region  # noqa: E402

pano = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
yaw, pitch, wd = map(float, sys.argv[2:5])
HD = float(sys.argv[5]) if len(sys.argv) > 5 else None
SQ_COAT, SQ_HAT = 0.60, 0.85          # vertical foreshortening: flat coat vs upright hat (cu view ~40° down, here ~21°)
cu = Image.open(GAME / "assets" / "cu" / "cu_pier_scene_v14.jpg").convert("RGB")
X0, Y0 = 1080, 290
crop = np.asarray(cu.crop((X0, Y0, 1720, 610)), np.float32)
r, g, b = crop[..., 0], crop[..., 1], crop[..., 2]
lum = 0.299 * r + 0.587 * g + 0.114 * b
beige = (lum > 115) & (r - b > 22)
lining = (b > r - 4) & (lum < 120) & (lum > 25)
hatp = [(198, 75), (215, 60), (225, 28), (262, 18), (300, 26), (310, 55), (336, 70), (341, 86), (322, 106),
        (282, 114), (230, 111), (200, 96)]
hm = Image.new("L", (640, 320), 0)
ImageDraw.Draw(hm).polygon(hatp, fill=255)
hat = np.asarray(hm) > 0
m = beige | hat
m = ndimage.binary_closing(m, iterations=3)
m = ndimage.binary_fill_holes(m | (lining & ndimage.binary_dilation(m, iterations=6)))
m = ndimage.binary_fill_holes(ndimage.binary_closing(m, iterations=4))
lab, n = ndimage.label(m)
m = lab == (1 + int(np.argmax(ndimage.sum(m, lab, range(1, n + 1)))))
m = ndimage.binary_opening(m, iterations=4)
m = (ndimage.gaussian_filter(m.astype(np.float32), 3.0) > 0.5) | (hat & m)
lab, n = ndimage.label(m)
m = lab == (1 + int(np.argmax(ndimage.sum(m, lab, range(1, n + 1)))))
m = ndimage.binary_erosion(m, iterations=1)
alpha = np.clip(ndimage.gaussian_filter(m.astype(np.float32), 0.9) * 1.15, 0, 1)
ys, xs = np.nonzero(m)
bx0, bx1, by0, by1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
# board tone in the cu (around the coat) and in the painted pano at the place
ring = ndimage.binary_dilation(m, iterations=25) & ~ndimage.binary_dilation(m, iterations=6)
cu_board = np.median(crop[ring], axis=0)
rgba = np.dstack([crop, alpha * 255])[by0:by1, bx0:bx1]
hatm = (ndimage.binary_dilation(hat, iterations=2) & m)[by0:by1, bx0:bx1]
cw, ch = bx1 - bx0, by1 - by0
# foreshorten: whole thing by SQ_COAT; the hat by SQ_HAT, re-seated with its brim bottom where it was
OW = 900
sx = OW / cw
oh = int(round(ch * sx * SQ_COAT))
base = Image.fromarray(rgba.astype(np.uint8), "RGBA")
flat = base.resize((OW, oh), Image.LANCZOS)
hy, hx = np.nonzero(hatm)
h_x0, h_x1, h_y0, h_y1 = hx.min(), hx.max() + 1, hy.min(), hy.max() + 1
hat_rgba = rgba[h_y0:h_y1, h_x0:h_x1].copy()
hat_rgba[..., 3] *= hatm[h_y0:h_y1, h_x0:h_x1]
hw, hh = int(round((h_x1 - h_x0) * sx)), int(round((h_y1 - h_y0) * sx * SQ_HAT))
hat_im = Image.fromarray(hat_rgba.astype(np.uint8), "RGBA").resize((hw, hh), Image.LANCZOS)
bottom = int(round(h_y1 * sx * SQ_COAT))
PAD_X, PAD_TOP, PAD_BOT = 40, max(0, hh - bottom) + 10, 40
CW = OW + 2 * PAD_X
if HD:                                  # fit the canvas to the place's box (the extra goes under the coat: shadow room)
    PAD_BOT = max(PAD_BOT, int(round(CW * HD / (wd * math.cos(math.radians(pitch))))) - oh - PAD_TOP)
CH = oh + PAD_TOP + PAD_BOT
can = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
can.alpha_composite(flat, (PAD_X, PAD_TOP))
# hide the squashed hat, then put the taller one back
hole = np.zeros((CH, CW), bool)
hm2 = Image.fromarray((hatm * 255).astype(np.uint8)).resize((OW, oh), Image.NEAREST)
hole[PAD_TOP:PAD_TOP + oh, PAD_X:PAD_X + OW] = np.asarray(hm2) > 0
can.alpha_composite(hat_im, (PAD_X + int(round(h_x0 * sx)), PAD_TOP + bottom - hh))
a = np.asarray(can, np.float32)
col, A = a[..., :3], a[..., 3] / 255.0
# grade to the painted boards at the place
CH_DEG = HD or wd * CH / CW * math.cos(math.radians(pitch))
ground = _pano_region(pano, yaw, pitch, wd, CH_DEG)
gimg = np.asarray(Image.fromarray(ground.astype(np.uint8)).resize((CW, CH), Image.BILINEAR), np.float32)
pb = np.median(gimg.reshape(-1, 3), axis=0)
# light on the boards here: plank gaps removed (vertical max over a plank), slow part only -> railing shadow bands
gl = gimg.mean(-1)
gl = ndimage.maximum_filter(gl, size=(int(CH * 0.09) | 1, 1))
gl = ndimage.gaussian_filter(gl, CW / 160)
lit = np.percentile(gl, 88)
shade = np.clip((gl / lit) ** 1.3, 0.35, 1.0)
lit_col = np.median(gimg[gl >= np.percentile(gl, 75)].reshape(-1, 3), axis=0)
# warm low sun: the coat takes the boards' lit hue (relative to the cu's grey daylight), a bit less bright than paper-white
warm = (lit_col / lit_col.mean()) / (cu_board / cu_board.mean())
warm = 1 + 0.9 * (warm - 1)
gain = float(np.clip(0.72 * lit_col.mean() / cu_board.mean(), 0.6, 1.4))
col = col * gain * warm
L = col.mean(-1, keepdims=True)
col = L + (col - L) * 1.05
# the cloth on top stays dry (spec: the dry coat is the clue); only a touch more contrast in the folds
Lm = ndimage.gaussian_filter(col.mean(-1), 6)[..., None]
col = Lm + (col - Lm) * 1.18
col = col * shade[..., None]
ao = np.clip(ndimage.gaussian_filter(1 - (A > 0.5).astype(np.float32), 3.0) * 2.2, 0, 1)
edge_low = np.clip(np.cumsum(np.ones((CH, 1)), 0) / CH * 1.6, 0, 1)
col = col * (1 - 0.35 * ao * edge_low)[..., None]
col = np.clip(col, 0, 255)
# contact + cast shadow (sun ahead and low: shadow falls toward the viewer)
sol = (A > 0.5).astype(np.float32)
cast = ndimage.shift(ndimage.gaussian_filter(sol, 9), (16, 5), order=1)
contact = ndimage.gaussian_filter(ndimage.shift(ndimage.binary_dilation(sol > 0, iterations=2).astype(np.float32), (6, 1), order=0), 4.0)
contact = np.maximum(contact, 0.35 * ndimage.gaussian_filter(sol, 2.0))
shd = np.clip(0.55 * cast + 0.85 * contact, 0, 1) * 0.9 * (1 - A)
At = A + shd * (1 - A)
rgb = (col * A[..., None] + gimg * 0.22 * shd[..., None]) / np.maximum(At[..., None], 1e-4)
out = np.dstack([np.clip(rgb, 0, 255), np.clip(At, 0, 1) * 255]).astype(np.uint8)
im = Image.fromarray(out, "RGBA")
for d in (GAME / "art_src" / "painted" / "layers", GAME / "assets" / "layers"):
    im.save(d / "MARK-PIER-COAT_at_pier_at_VP-PIER-1.png", optimize=True)
print(f"size {CW}x{CH}  yaw {yaw} pitch {pitch} width_deg {wd} height_deg {CH_DEG:.2f}  gain {gain:.2f} warm {np.round(warm, 2)}")
