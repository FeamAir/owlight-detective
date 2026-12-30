#!/usr/bin/env python3
"""Quality pass B, zone 5 (revisit: «WORK-1: форма гномона читается слабо»). On pan_work_n1_day the spare gnomon on its
cloth (HS-WORK-GNOMON, yaw 84.6, pitch −15.1) read as a brass bar. Repainted as the close-up cu_work_bench shows it: a
flat brass triangle lying on the cloth, point to the left, the high edge to the right lit from the window, a thin
shadow on the cloth. The cloth under the old block is filled from the cloth round it. No AI. work_gnomon_q1.py IN OUT"""
import sys
import cv2
import numpy as np
from PIL import Image, ImageDraw
im = np.asarray(Image.open(sys.argv[1]).convert("RGB")).copy()
X0, Y0 = 2940, 1170
c = im[Y0:Y0 + 70, X0:X0 + 130].copy()
r, g, b = (c[..., i].astype(int) for i in range(3))
brass = ((r - b) > 45) & (r > 110) & (g > 0.72 * r)             # brass is yellower than the wood
box = np.zeros_like(brass); box[18:48, 46:92] = True
brass &= box
m = cv2.dilate(brass.astype(np.uint8), np.ones((5, 5), np.uint8))
c = cv2.inpaint(c, m * 255, 5, cv2.INPAINT_TELEA)
c = cv2.GaussianBlur(c, (0, 0), 0.6) * (m[..., None] > 0) + c * (m[..., None] == 0)
c = c.astype(np.uint8)
S = 8                                                          # paint at 8× and shrink (clean edges)
big = Image.fromarray(c).resize((130 * S, 70 * S), Image.BICUBIC)
d = ImageDraw.Draw(big, "RGBA")
P = lambda pts: [(x * S, y * S) for x, y in pts]
apex, bt, bb, ridge = (52, 40), (85, 20), (88, 36), (86, 27)
d.polygon(P([(apex[0] + 1, apex[1] + 2), (bt[0] + 2, bt[1] + 3), (bb[0] + 2, bb[1] + 4)]), fill=(40, 34, 28, 110))  # shadow
d.polygon(P([apex, bt, ridge]), fill=(222, 178, 86, 255))     # the lit upper face
d.polygon(P([apex, ridge, bb]), fill=(150, 108, 44, 255))      # the face away from the window
d.line(P([apex, ridge]), fill=(250, 214, 130, 255), width=S)   # the sharp edge catches the light
d.line(P([bt, bb]), fill=(120, 84, 34, 255), width=S)
c2 = np.asarray(big.resize((130, 70), Image.LANCZOS))
im[Y0:Y0 + 70, X0:X0 + 130] = c2
Image.fromarray(im).save(sys.argv[2], quality=95)
