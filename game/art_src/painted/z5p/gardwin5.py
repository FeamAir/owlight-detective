#!/usr/bin/env python3
"""GARD-1 dusk (zone 4 painting): paint out the facade windows the blockout does not have (brief 65.2), so dusk
matches the blockout and the day twin. Each box (window + sill + its recess, 4096 pano px) is filled with plain
plaster: the low frequencies inpainted from around a larger box (window + glow halo), the plaster grain and the
string-course lines kept from the original outside the window itself.
  gardwin5.py IN OUT"""
import sys
import cv2
import numpy as np

BOXES = [  # c0, r0, c1, r1, halo — left facade (west wing), then right (east)
    (360, 736, 436, 842, 6), (508, 784, 570, 880, 18), (356, 898, 438, 1046, 20), (506, 920, 568, 1028, 6),
    (583, 930, 602, 952, 4),
    (3766, 740, 3848, 836, 6), (3874, 728, 3980, 834, 18), (3874, 894, 3948, 1030, 20), (3674, 915, 3714, 1024, 6),
]
im = cv2.imread(sys.argv[1])
out = im.astype(np.float32)
for c0, r0, c1, r1, h in BOXES:
    p = h + 24
    y0, y1, x0, x1 = r0 - p, r1 + p, c0 - p, c1 + p
    sub = im[y0:y1, x0:x1]
    win = np.zeros(sub.shape[:2], np.uint8)
    win[p:p + r1 - r0, p:p + c1 - c0] = 1
    big = cv2.dilate(win, np.ones((2 * h + 1, 2 * h + 1), np.uint8))
    low = cv2.inpaint(sub, big * 255, 12, cv2.INPAINT_TELEA).astype(np.float32)
    low = cv2.GaussianBlur(low, (0, 0), 2.0)
    s = sub.astype(np.float32)
    hf = s - cv2.GaussianBlur(s, (0, 0), 3.0)
    keep = 1 - cv2.dilate(win, np.ones((7, 7), np.uint8)).astype(np.float32)
    ring = (cv2.dilate(big, np.ones((15, 15), np.uint8)) - big).astype(bool)
    # plaster grain inside the window: fine noise with the ring's strength (borrowed grain carried reveal edges)
    rng = np.random.default_rng(c0 * 7 + r0)
    sd = 1.4826 * float(np.median(np.abs(hf[ring])))   # robust: edges in the ring do not count
    noise = cv2.GaussianBlur(rng.normal(0, 1, s.shape[:2]).astype(np.float32), (0, 0), 0.8)
    noise = noise / (noise.std() + 1e-6) * sd * 0.5
    hf = hf * keep[..., None] + noise[..., None] * (1 - keep[..., None])
    # the glow halo of a lit window: inside the inpainted box, the colour (a, b) goes to the ring's, and the
    # lightness follows a plane fitted to the ring (no warm blob left)
    fill = low + hf
    if h >= 12:
        lab = cv2.cvtColor(np.clip(fill, 0, 255).astype(np.uint8), cv2.COLOR_BGR2LAB).astype(np.float32)
        lr = cv2.cvtColor(sub, cv2.COLOR_BGR2LAB).astype(np.float32)
        yy, xx = np.mgrid[0:s.shape[0], 0:s.shape[1]].astype(np.float32)
        A = np.stack([xx[ring], yy[ring], np.ones(ring.sum())], 1)
        coef = np.linalg.lstsq(A, lr[..., 0][ring], rcond=None)[0]
        plane = coef[0] * xx + coef[1] * yy + coef[2]
        hfl = lab[..., 0] - cv2.GaussianBlur(lab[..., 0], (0, 0), 3.0)
        bm = big.astype(bool)
        lab[..., 0][bm] = (plane + hfl)[bm]
        for k in (1, 2):
            lab[..., k][bm] = np.median(lr[..., k][ring])
        fill = cv2.cvtColor(np.clip(lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR).astype(np.float32)
    f = np.clip(cv2.GaussianBlur(big.astype(np.float32), (0, 0), max(3.0, h / 2)) * 1.25, 0, 1)[..., None]
    out[y0:y1, x0:x1] = out[y0:y1, x0:x1] * (1 - f) + fill * f
cv2.imwrite(sys.argv[2], np.clip(out, 0, 255).astype(np.uint8))
