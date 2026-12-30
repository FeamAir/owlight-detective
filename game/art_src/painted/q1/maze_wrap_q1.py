#!/usr/bin/env python3
"""Quality pass B, MAZE-C by day (checking the archive window, revisit zone 7): the window in the roof is there — small,
dark glass in its frame. At the 0/360 join right next to it a half-transparent ghost of a second dormer and a pale
vertical streak in the sky were left from an old pass: inpainted from around (OpenCV Telea; the image rolled so the
join is inside), the two real dormers and the roof window kept. No AI. maze_wrap_q1.py IN OUT"""
import sys
import cv2
import numpy as np
from PIL import Image
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"))
H, W = a.shape[:2]
R = 400
b = np.roll(a, R, axis=1).copy()
sky = b[:, R - 60].astype(np.float32)                  # the sky column left of the left dormer, row by row
def put_sky(y0, y1, x0, x1):
    b[y0:y1, x0:x1] = sky[y0:y1, None, :].astype(np.uint8)
put_sky(300, 750, R - 6, R + 12)                       # the streak and the ghost between the dormers, above the roof
put_sky(700, 721, R + 12, R + 46)                      # the ghost over the right dormer's ridge
b[750:792, R - 6:R + 12] = b[750:792, R - 70:R - 52]   # the main roof between the dormers, from the roof on the left
m = np.zeros((H, W), np.uint8); m[300:792, R - 8:R - 4] = 255; m[300:792, R + 10:R + 14] = 255
b = cv2.inpaint(b, m, 3, cv2.INPAINT_TELEA)            # soften the two edges of the fill
out = np.roll(b, -R, axis=1)
Image.fromarray(out).save(sys.argv[2], quality=95)
