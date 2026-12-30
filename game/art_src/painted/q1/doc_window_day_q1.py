#!/usr/bin/env python3
"""Quality pass B, zones 5–7 (revisit: «сумеречное окно гостевой доктора в дневных зонах»; decision 59 — a day state in
the quality pass). Writes the full-sphere layer art_src/painted/doc_window_day_at_VP-DOC-1.png: only the window panes
of pan_doc_n1_day (alpha elsewhere 0), the dusk outside turned to an overcast day — pale grey sky, the orangery's glass
roof catching it, the garden trees mid-green. compose_pano_layers.py lays it over the panorama → pan_doc_n1_noon
(viewpoints.yaml panorama_day, zone 5+ like VP-CONS-1). The frame, the curtains and the room are not in the layer.
No AI. doc_window_day_q1.py PANO OUT_LAYER.png"""
import sys
import cv2
import numpy as np
from PIL import Image
from scipy import ndimage
im = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32) / 255
H, W = im.shape[:2]
ox, oy = 2900, 680                      # the panes, measured on the painting (crop origin)
PANES = [(48, 35, 292, 131), (51, 163, 157, 482), (186, 163, 292, 482)]
box = np.zeros((H, W), bool)
for a0, b0, a1, b1 in PANES:
    box[oy + b0:oy + b1, ox + a0:ox + a1] = True
x0, x1, y0, y1 = ox + 48, ox + 292, oy + 35, oy + 482
r, g, b = im[..., 0], im[..., 1], im[..., 2]
frame = ((r - b) > 0.10) & (r > g)           # the lit wooden bars between the panes stay
pane = box & ~ndimage.binary_dilation(frame, iterations=1)
lab = cv2.cvtColor(im, cv2.COLOR_RGB2LAB)
Lc, A, B = lab[..., 0], lab[..., 1], lab[..., 2]
Y = np.arange(H, dtype=np.float32)[:, None] - oy  # crop rows
loc = ndimage.gaussian_filter(Lc, 6)
det = Lc - loc
sky = (Y < 131) | ((Y >= 163) & (Y < 232))
glass = (Y >= 232) & (Y < 345)
trees = Y >= 345
skyL = 70 - 0.03 * np.clip(Y - 35, 0, 200) + det * 0.6
nL = np.where(sky, skyL, np.where(glass, 42 + Lc * 0.9, 26 + Lc * 1.1))
nA = np.where(trees, A * 0.8 - 9, np.where(glass, A * 0.3 - 2, A * 0.1))
nB = np.where(trees, B * 0.6 + 12, np.where(glass, B * 0.3 - 3, B * 0.1 - 4))
nL = np.broadcast_to(nL, Lc.shape); nA = np.broadcast_to(nA, Lc.shape); nB = np.broadcast_to(nB, Lc.shape)
out = cv2.cvtColor(np.stack([nL, nA, nB], -1).astype(np.float32), cv2.COLOR_LAB2RGB)
out = np.clip(out, 0, 1)
a = ndimage.gaussian_filter(pane.astype(np.float32), 0.8)
rgba = np.zeros((H, W, 4), np.uint8)
rgba[..., :3] = (out * 255 + 0.5).astype(np.uint8)
rgba[..., 3] = (a * 255 + 0.5).astype(np.uint8)
Image.fromarray(rgba).save(sys.argv[2])
