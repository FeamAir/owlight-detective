#!/usr/bin/env python3
"""Remove small pale blobs (stones / plaster spots invented by the painting) on lawn or floor boards.
For each box [y0,y1,x0,x1] (2048×1024 pano coords, as pano_qa extra reports), pixels that are pale and grey
(low saturation, lighter than the local median) are masked, grown, and refilled from a horizontally shifted
clean patch of the same surface with a feathered edge.
On boards the patch is taken along the grain (structure tensor of the box surroundings), so the seams line up.
  blobfix5.py IN OUT 'y0,y1,x0,x1;…' [lmin_delta] [sat_max] [patch|inpaint]"""
import sys
import cv2
import numpy as np

src, dst, boxes = sys.argv[1], sys.argv[2], sys.argv[3]
dl = float(sys.argv[4]) if len(sys.argv) > 4 else 25
smax = float(sys.argv[5]) if len(sys.argv) > 5 else 90
MODE = sys.argv[6] if len(sys.argv) > 6 else "patch"   # patch | inpaint
im = cv2.imread(src)
H, W = im.shape[:2]
s = W / 2048
hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB)
out = im.astype(np.float32)
for b in boxes.split(";"):
    y0, y1, x0, x1 = [int(round(float(v) * s)) for v in b.split(",")]
    p = 12
    y0, y1, x0, x1 = max(0, y0 - p), min(H, y1 + p), max(0, x0 - p), min(W, x1 + p)
    L = lab[y0:y1, x0:x1, 0].astype(np.float32)
    S = hsv[y0:y1, x0:x1, 1].astype(np.float32)
    med = np.median(L)
    m = ((L > med + dl) & (S < smax)).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    if m.sum() == 0:
        print("box", b, "nothing"); continue
    m = cv2.dilate(m, np.ones((7, 7), np.uint8))
    bw, bh = x1 - x0, y1 - y0
    g = cv2.cvtColor(im[max(0, y0 - 40):y1 + 40, max(0, x0 - 40):x1 + 40], cv2.COLOR_BGR2GRAY).astype(np.float32)
    gx, gy = cv2.Sobel(g, cv2.CV_32F, 1, 0), cv2.Sobel(g, cv2.CV_32F, 0, 1)
    jxx, jyy, jxy = (gx * gx).sum(), (gy * gy).sum(), (gx * gy).sum()
    th = 0.5 * np.arctan2(2 * jxy, jxx - jyy) + np.pi / 2      # along the grain
    coh = np.hypot(jxx - jyy, 2 * jxy) / (jxx + jyy + 1e-6)
    cands = []
    for k in (1.2, 1.6, 2.2, 3.0):
        r = k * max(bw, bh)
        if coh > 0.25:
            cands += [(int(round(sg * r * np.sin(th))), int(round(sg * r * np.cos(th)))) for sg in (1, -1)]
        else:
            cands += [(0, int(sg * r)) for sg in (1, -1)]
    best = None
    for dy, dx in cands:
        a, c, e, f2 = x0 + dx, x1 + dx, y0 + dy, y1 + dy
        if a < 0 or c > W or e < 0 or f2 > H: continue
        Ls = lab[e:f2, a:c, 0].astype(np.float32); Ss = hsv[e:f2, a:c, 1].astype(np.float32)
        bad = ((Ls > med + dl) & (Ss < smax)).sum()
        if best is None or bad < best[0]: best = (bad, dy, dx)
    _, dy, dx = best
    if MODE == "inpaint":   # knots / no clean patch: fill smoothly, then the shifted patch's fine grain on top
        sub = im[y0:y1, x0:x1].copy()
        fill = cv2.inpaint(sub, m * 255, 6, cv2.INPAINT_TELEA).astype(np.float32)
        pat = im[y0 + dy:y1 + dy, x0 + dx:x1 + dx].astype(np.float32)
        fill += 0.6 * (pat - cv2.GaussianBlur(pat, (0, 0), 3.0))
        f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.5)[..., None]
        f = np.clip(f * 1.6, 0, 1)
        out[y0:y1, x0:x1] = out[y0:y1, x0:x1] * (1 - f) + fill * f
        print("box", b, "px", int(m.sum()), "inpaint"); continue
    f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 2.0)[..., None]
    f = np.clip(f * 1.6, 0, 1)
    out[y0:y1, x0:x1] = out[y0:y1, x0:x1] * (1 - f) + im[y0 + dy:y1 + dy, x0 + dx:x1 + dx].astype(np.float32) * f
    print("box", b, "px", int(m.sum()), "d", (dy, dx), "coh", round(float(coh), 2), "src bad", best[0])
cv2.imwrite(dst, np.clip(out, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90] if dst.endswith(".jpg") else [])
