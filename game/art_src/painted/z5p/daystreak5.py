#!/usr/bin/env python3
"""GARD-1 day: a ghost branch (thin yellow line) in the sky left of the east wing, ~yaw 133°, +5…+10°:
warm pixels, or pixels off the smooth sky, in the box are inpainted from the sky.  daystreak5.py IN OUT"""
import sys
import cv2
import numpy as np

im = cv2.imread(sys.argv[1])
y0, y1, x0, x1 = 830, 968, 3540, 3646
sub = im[y0:y1, x0:x1]
b = cv2.cvtColor(sub, cv2.COLOR_BGR2LAB)[..., 2].astype(np.float32)
g = sub.astype(np.float32)
dev = np.abs(g - cv2.medianBlur(sub, 15).astype(np.float32)).max(axis=2)
m = ((b > np.median(b) + 3) | (dev > 7)).astype(np.uint8)
m = cv2.dilate(m, np.ones((5, 5), np.uint8))
im[y0:y1, x0:x1] = cv2.inpaint(sub, m * 255, 5, cv2.INPAINT_TELEA)
print("px", int(m.sum()))
cv2.imwrite(sys.argv[2], im)
