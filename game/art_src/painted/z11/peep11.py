#!/usr/bin/env python3
"""peep11.py BLOCKOUT LIV_PANO OUT — zone 11 cu_pass_peephole: the living room through the peephole is the painted
living-room panorama (accepted), seen from its viewpoint in the peephole's direction (the sofa, the hall door), set
into the blockout's iris with a soft edge and the falloff of a small lens; the dark round it stays."""
import sys, os
import numpy as np, cv2
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "r10")); import vlib
blk, liv, out = sys.argv[1:4]
B = cv2.imread(blk).astype(np.float32); H, W = B.shape[:2]
m = (B.max(2) > 12).astype(np.uint8)
n, lab, st, cen = cv2.connectedComponentsWithStats(m)
k = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]); cx, cy = cen[k]; r = np.sqrt(st[k, cv2.CC_STAT_AREA] / np.pi)
S = int(2 * r) + 8
v = vlib.view(vlib.load(liv), -105, -6, 62, S, S)[..., ::-1].astype(np.float32)        # RGB → BGR
yy, xx = np.mgrid[0:H, 0:W]; d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / r
canvas = np.zeros_like(B); x0, y0 = int(cx - S / 2), int(cy - S / 2)
canvas[y0:y0 + S, x0:x0 + S] = v
a = np.clip((1.0 - d) / 0.04, 0, 1)[..., None]                                  # the hole's soft rim
vig = (1 - 0.35 * np.clip(d, 0, 1) ** 2.5)[..., None]                            # a small lens: darker to its edge
o = canvas * vig * a + B * 0.25 * (1 - a)
o = cv2.GaussianBlur(o, (0, 0), 0.6) + np.random.default_rng(11).normal(0, 1.5, o.shape)
cv2.imwrite(out, np.clip(o, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])
print("ok", out, "circle", round(cx), round(cy), round(r))
