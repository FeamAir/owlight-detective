#!/usr/bin/env python3
"""Quality pass B: the PIER-01 close-up (cu_pier_scene_v14) — the flat render spots painted like the rest of the frame.

Every puzzle thing stays where layouts.yaml PZ-PIER-01 has it, with its own pixels (coat, hat, the turned hem, the
oilskin, the lantern, the bucket, the sou'wester, the leaves): only these spots change —
  * the right puddle by the coat (`puddle`, rect 0.682…0.844 × 0.581…0.781): the AI inpaint (fal row 3) — a shallow
    puddle on the boards, the plank seams through it; the render puddle spilled over the deck edge into the lake;
  * the drip puddle under the oilskin and the one under the bucket: the boards of the inpaint with the grey sky
    reflected in them (by hand, no AI);
  * the boards under the eave (`eave_dry`, hard: the trap — dry because of the roof): the flat orange render recoloured
    to matte, pale, weathered dry wood with grain; the board seams of the render kept.
  * a light overcast grade of the whole frame toward the VP-PIER-1 panorama (cool grey light, no warm cast).
  pier01_q1.py ORIG.jpg INPAINT.png MASK_DIR OUT.jpg
"""
import sys
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

orig_p, inp_p, mdir, out_p = sys.argv[1:5]
o = np.asarray(Image.open(orig_p).convert("RGB")).astype(np.float32) / 255
inp = np.asarray(Image.open(inp_p).convert("RGB")).astype(np.float32) / 255
H, W = o.shape[:2]


def poly_mask(polys, grow=15, blur=4):
    m = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(m)
    for p in polys:
        d.polygon(p, fill=255)
    if grow:
        m = m.filter(ImageFilter.MaxFilter(grow))
    m = m.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(m).astype(np.float32)[..., None] / 255


P_OIL = [(655, 462), (668, 438), (720, 430), (760, 425), (860, 378), (995, 392), (965, 445), (905, 492), (840, 525), (760, 538), (715, 515)]
P_BUCKET = [(945, 192), (975, 165), (1125, 160), (1180, 185), (1150, 208), (1000, 222)]
P_RIGHT = [(1660, 488), (1760, 478), (1900, 500), (2010, 530), (2025, 590), (1960, 630), (1800, 642), (1680, 610), (1655, 560)]
out = o.copy()
# the inpaint put dark lumps («stones») in the drip puddle: filled from the boards around them
_m = poly_mask([P_OIL, P_BUCKET], 9, 0)[..., 0] > 0.5
_dark = _m & ((inp * np.array([0.3, 0.59, 0.11], np.float32)).sum(-1) < 0.16)
_dark = ndimage.binary_dilation(_dark, iterations=4)
inp = cv2.inpaint((inp * 255).astype(np.uint8), _dark.astype(np.uint8) * 255, 9, cv2.INPAINT_TELEA).astype(np.float32) / 255
# right puddle: the inpaint as it is
m = poly_mask([P_RIGHT], 21, 6)
out = out * (1 - m) + inp * m
# drip puddles: dark water on the boards — the grey sky and the thing above mirrored in it (by hand)
m = poly_mask([P_BUCKET], 15, 4)  # under the bucket: the wet boards of the inpaint (its rag filled)
m *= np.clip((np.arange(H)[:, None, None] - 206) / 8.0, 0, 1)  # the bucket itself stays the render's
out = out * (1 - m) + inp * m
for poly, y_mirror, rw in ((P_OIL, 452, 1.0),):
    m = poly_mask([poly], 9, 5 if rw else 2)
    ys = np.arange(H)[:, None]
    src_y = np.clip(2 * y_mirror - ys, 0, H - 1)
    xs = np.arange(W)[None, :] + (2.0 * np.sin(ys / 3.0)).astype(int)  # a faint ripple
    refl = o[src_y, np.clip(xs, 0, W - 1)]
    refl = np.stack([ndimage.gaussian_filter(refl[..., k], (7, 2.5)) for k in range(3)], -1) * 0.8
    sky = np.array([0.66, 0.69, 0.72], np.float32)
    wood = np.array([0.20, 0.17, 0.14], np.float32)
    fade = np.clip(1 - (ys - y_mirror) / 120.0, 0.25, 1)[..., None]
    pud = inp * 0.55 + sky * 0.27 + refl * 0.18
    pud = pud * (1 - 0.2 * fade) + (refl * 0.6 + sky * 0.3) * 0.2 * fade
    rim = np.clip(m * (1 - m) * 4, 0, 1) * 0.08
    out = out * (1 - m) + (pud + rim) * m
# boards under the eave: the orange render → dry pale weathered wood (keep its seams)
P_EAVE = [(935, 165), (1015, 170), (990, 240), (950, 330), (905, 430), (870, 520), (845, 625), (525, 625), (590, 505),
          (760, 430), (800, 340), (860, 250)]
hsv = cv2.cvtColor(o, cv2.COLOR_RGB2HSV)
orange = ((hsv[..., 0] > 16) & (hsv[..., 0] < 44) & (hsv[..., 1] > 0.38) & (hsv[..., 2] > 0.4)).astype(np.float32)
orange = ndimage.binary_closing(ndimage.binary_opening(orange > 0.5, iterations=1), iterations=3).astype(np.float32)
orange = ndimage.gaussian_filter(orange, 1.5)[..., None] * poly_mask(P_EAVE and [P_EAVE], 25, 2)
lum = (o * np.array([0.3, 0.59, 0.11], np.float32)).sum(-1)
loc = ndimage.gaussian_filter(lum, 12)
rel = (lum - loc)  # seams and edges of the render boards
rng = np.random.default_rng(11)
g = rng.standard_normal((H, W // 6 + 2)).astype(np.float32)
g = ndimage.zoom(ndimage.gaussian_filter(g, (0.7, 1.5)), (1, 6), order=1)[:H, :W]  # grain along the boards
dry_base = np.array([0.50, 0.45, 0.39], np.float32)
dry = dry_base * (1 + 4.0 * rel[..., None] + 0.11 * g[..., None])
out = out * (1 - orange) + np.clip(dry, 0, 1) * orange
# never touch the puzzle things' own pixels: yellow oilskin / sou'wester, the light coat
yellow = ((hsv[..., 0] > 40) & (hsv[..., 0] < 70) & (hsv[..., 1] > 0.45)).astype(np.float32)
box = np.zeros((H, W), bool); box[0:452, 588:876] = True; box[40:200, 1540:1770] = True   # oilskin, sou'wester rects
keep = ndimage.gaussian_filter((ndimage.binary_dilation(yellow > 0.5, iterations=2) & box).astype(np.float32), 1.0)[..., None]
out = out * (1 - keep) + o * keep
# light overcast grade
lab = cv2.cvtColor(np.clip(out, 0, 1).astype(np.float32), cv2.COLOR_RGB2LAB)
lab[..., 1] *= 0.92
lab[..., 2] = lab[..., 2] * 0.9 - 1.0
res = np.clip(cv2.cvtColor(lab, cv2.COLOR_LAB2RGB), 0, 1)
Image.fromarray((res * 255 + 0.5).astype(np.uint8)).save(out_p, quality=94)
