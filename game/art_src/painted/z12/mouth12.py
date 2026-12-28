#!/usr/bin/env python3
"""mouth12.py PANO BLK GEO — zone 12, VP-TOW-LANDING (QA zone12-paint-r1 С-1, 28.12): the exit "back to the
passages" (yaw ~213°). The steps going down are beyond the painted geometry (the pass has no depth there past the
passage's end), so the painting left that strip black and the mouth read as a niche. In the mouth window, where the
pass sees deeper than 2.4 m, the blockout's own picture (its steps) is put in as dim stone, the painting's grade."""
import sys, os, numpy as np, cv2
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "r10"))
import vlib
pano, blk, geo = sys.argv[1:4]
P = cv2.imread(pano).astype(np.float32); B = cv2.imread(blk).astype(np.float32); H, W = P.shape[:2]
g = np.load(geo); R = cv2.resize(g["rng"].astype(np.float32), (W, H), interpolation=cv2.INTER_NEAREST)
c = np.asarray(vlib.view_coords(209, -14, 60, 240, 240, W=W, H=H))
x0, x1 = int(c[0].min()), int(c[0].max()); y0, y1 = int(c[1].min()), int(c[1].max())
win = np.zeros((H, W), np.float32); win[y0:y1, x0:x1] = 1
deep = ((R > 2.4) | ~np.isfinite(R)) & (win > 0) & (B.mean(-1) < 36)    # the dark steps, not the side wall (stays dark brick)
m = cv2.GaussianBlur(cv2.morphologyEx(deep.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)).astype(np.float32), (0, 0), 2.5)
lum = B.mean(-1, keepdims=True); ref = max(float(np.percentile(lum[deep], 90)) if deep.any() else 1.0, 1.0)
rng = np.random.default_rng(12); n = cv2.GaussianBlur(rng.random((H, W)).astype(np.float32), (0, 0), 1.2)[..., None]
stone = np.clip(lum / 36.0, 0, 1.0) ** 0.8 * np.array([46, 52, 60], np.float32) * (0.85 + 0.3 * n)          # BGR: cool grey stone
out = P * (1 - m[..., None]) + np.maximum(P, stone) * m[..., None]
cv2.imwrite(pano, np.clip(out, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 95])
print("mouth12:", int(deep.sum()), "px")
