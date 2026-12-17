#!/usr/bin/env python3
"""QA zone5-paint r1 М-1 (WORK-0, yaw 66°, +29…+34°): the crown's blurred halo ended in a straight vertical line.
crownedge5.py IN OUT — in the box, everything that is not the crown itself (saturated orange leaves) fades to the sky
of its row within a few px of the leaves, so the edge follows the leaves, not a line."""
import sys

import cv2
import numpy as np

X0, Y0, X1, Y1 = 2730, 580, 2880, 740  # 4096 px


def main(src, dst):
    A = cv2.imread(src)
    R = A[Y0:Y1, X0:X1].astype(np.float32)
    hsv = cv2.cvtColor(A[Y0:Y1, X0:X1], cv2.COLOR_BGR2HSV).astype(np.float32)
    crown = (hsv[..., 1] > 110) & (hsv[..., 0] < 30)
    crown = cv2.morphologyEx(crown.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    d = cv2.distanceTransform(1 - crown, cv2.DIST_L2, 3)
    sky = np.stack([np.median(A[Y0 + y, X1 + 10:X1 + 60].astype(np.float32), 0) for y in range(Y1 - Y0)])[:, None, :]
    w = np.clip((d - 1.5) / 6.0, 0, 1)[..., None]
    fx = np.ones((Y1 - Y0, X1 - X0), np.float32)  # fade the effect out at the box border
    fx[:, :12] = 0; fx[:8] = 0; fx[-8:] = 0
    fx = cv2.GaussianBlur(fx, (0, 0), 4)[..., None]
    w = w * fx
    rng = np.random.default_rng(4)
    S = sky + rng.normal(0, 1.0, R.shape).astype(np.float32)
    A[Y0:Y1, X0:X1] = np.clip(R * (1 - w) + S * w, 0, 255).astype(np.uint8)
    cv2.imwrite(dst, A, [cv2.IMWRITE_JPEG_QUALITY, 95])


if __name__ == "__main__":
    main(*sys.argv[1:3])
