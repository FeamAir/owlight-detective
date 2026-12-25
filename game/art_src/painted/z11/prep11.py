#!/usr/bin/env python3
"""prep11.py BLOCKOUT.jpg GEO.npz OUT.jpg — zone 11: the blockout's brick courses (thin dark strips on the walls,
blockout_zone11.gd _courses) are taken out of the light before painting, so the painted brick is not crossed by
stray dark bands: the strips' pixels are filled from the wall round them (cv2.inpaint)."""
import sys
import numpy as np, cv2
b_path, g_path, out = sys.argv[1:4]
B = cv2.imread(b_path); H, W = B.shape[:2]
g = np.load(g_path); m = g["mesh"]
walls = np.zeros(m.shape, bool)
for k in g.files:
    if k.startswith("o_") and (k.endswith("_walls") or k == "o_passmain"):
        walls |= g[k]
if not walls.any():                                   # close-up sets (fork, valve, tower): one obj id, vertical faces
    walls = (m > 0) & (np.abs(g["normal"][..., 1]) < 0.5)
strip = np.zeros(m.shape, bool)
for i in np.unique(m[walls]):
    mi = m == i; ys, xs = np.nonzero(mi); span = xs.max() - xs.min() + 1
    if span > (0.06 * m.shape[1] if "eye" in g.files else 25) and mi.sum() / span < max(7, 0.025 * m.shape[0]):            # long and a few px thick: a course strip
        strip |= mi
mk = cv2.resize(strip.astype(np.uint8) * 255, (W, H), interpolation=cv2.INTER_NEAREST)
mk = cv2.dilate(mk, np.ones((5, 5), np.uint8))
cv2.imwrite(out, cv2.inpaint(B, mk, 6, cv2.INPAINT_TELEA), [cv2.IMWRITE_JPEG_QUALITY, 95])
print("strips", int(strip.sum()), "px →", out)
