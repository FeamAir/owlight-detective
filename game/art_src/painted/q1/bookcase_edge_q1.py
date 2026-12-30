#!/usr/bin/env python3
"""Quality pass B, zone 10 (revisit: «дальний край створки на 2 см выходит за frame_box слоя»). Checked: on both
panorama layers the alpha does not reach the layer border (nothing is cut off); the close-up layer runs off its frame by
design. On VP-STUDY-1 a pale grey-green halo of the old cut was left round the cornice corner: recoloured to the cornice wood
(median of the wood round it, shading kept, alpha kept). The light strip down the front stile (in both views) is kept. No AI.
bookcase_edge_q1.py IN OUT"""
import sys
import cv2
import numpy as np
from PIL import Image
a = np.asarray(Image.open(sys.argv[1]).convert("RGBA")).copy()
rgb = a[..., :3].astype(np.int32)
r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
zone = np.zeros(r.shape, bool); zone[75:150, 90:185] = True          # the cornice corner only
halo = zone & (a[..., 3] > 0) & (g > 0.70 * r) & (r > 100) & ((r - b) < 70)
m = cv2.dilate(halo.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
wood = zone & (a[..., 3] > 200) & ~m & ((r - b) > 70)
wc = np.median(rgb[wood], 0)                                          # the cornice wood
Lh = rgb.mean(-1)
shade = np.clip(Lh / max(Lh[m].mean(), 1.0), 0.75, 1.15)[..., None]
new = np.clip(wc * shade, 0, 255)
a[..., :3] = np.where(m[..., None], new, rgb).astype(np.uint8)
print("halo px", int(halo.sum()))
Image.fromarray(a).save(sys.argv[2])
