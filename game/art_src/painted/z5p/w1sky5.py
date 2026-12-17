#!/usr/bin/env python3
"""QA zone5-paint r1 Н-9 (WORK-1): w1sky5.py IN OUT
- the roof-light openings get a clean morning sky (graded by pitch, soft cloud), no blurred tree blob;
- the springs and the dark corner wedge: crop5.py (flux inpaint of small crops, full resolution kept)."""
import sys

import cv2
import numpy as np
from scipy import ndimage as nd

SPRINGS = [(596, 345, 692, 472), (1300, 490, 1362, 596), (3194, 398, 3272, 552)]  # x0, y0, x1, y1 (4096 px)
WEDGES = [(570, 478, 642, 532)]  # dark corner wedges next to an opening (x0, y0, x1, y1)
ROLL = 1000


def main(src, out):
    A = cv2.imread(src).astype(np.float32)
    A = np.roll(A, ROLL, axis=1)  # the opening at yaw 180 straddles the wrap
    H, W = A.shape[:2]
    b, g, r = A[..., 0], A[..., 1], A[..., 2]
    L = A.mean(2)
    rows = np.arange(H)[:, None] * np.ones((1, W))
    sky = (rows < 800) & (L > 120) & (b - r > -6) & (np.abs(g - b) < 25)
    sky = cv2.morphologyEx(sky.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(sky)
    m = np.isin(lab, [i for i in range(1, n) if st[i, 4] > 5000])
    m = nd.binary_fill_holes(cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((25, 25), np.uint8)))
    m = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    pitch = (0.5 - (rows + 0.5) / H) * 180
    t = np.clip((pitch - 12) / 55, 0, 1)[..., None]
    hor = np.array([226, 220, 212], np.float32)   # BGR
    zen = np.array([214, 184, 150], np.float32)
    S = hor * (1 - t) + zen * t
    rng = np.random.default_rng(9)
    cl = cv2.GaussianBlur(rng.normal(0, 1, (H // 8, W // 8)).astype(np.float32), (0, 0), 6)
    cl = cv2.resize(cl, (W, H), interpolation=cv2.INTER_CUBIC)
    cl = np.clip(cl * 3.0, 0, 1)  # soft high cloud
    S = S * (1 - 0.35 * cl[..., None]) + np.array([240, 238, 236], np.float32) * 0.35 * cl[..., None]
    S += cv2.GaussianBlur(rng.normal(0, 1.2, (H, W)).astype(np.float32), (0, 0), 0.7)[..., None]
    f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.2)[..., None]
    A = A * (1 - f) + S * f
    A = np.roll(A, -ROLL, axis=1)
    cv2.imwrite(out, np.clip(A, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90])


if __name__ == "__main__":
    main(*sys.argv[1:3])
