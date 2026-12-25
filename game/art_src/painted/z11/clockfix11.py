#!/usr/bin/env python3
"""clockfix11.py KITDIR NAME LAYFIX.png OUT.png — finish a clock-hands layer made by z10/layfix.py: where the old
hands are covered, the painted face is inpainted (no ghost of the old hands); the new hands (dark in the blockout
state) take the colour of the painted hands. Shapes stay the blockout's."""
import sys
import numpy as np, cv2
from PIL import Image
kit, name, lf, out = sys.argv[1:5]
d = f"{kit}/{name}"
P = np.asarray(Image.open(f"{d}/painted.png").convert("RGB"))
B = np.asarray(Image.open(f"{d}/patch.png").convert("RGB")).astype(float)
L = np.asarray(Image.open(lf).convert("RGBA")).copy()
a = L[..., 3] > 8
lumP = P.astype(float).mean(2); lumB = B.mean(2)
face = np.median(lumP[a])
old = a & (lumP < face * 0.85)                       # the painted old hands under the layer
new = a & (lumB < np.median(lumB[a]) * 0.6)          # the blockout's new hands
fill = cv2.inpaint(P, cv2.dilate(old.astype(np.uint8), np.ones((5, 5), np.uint8)), 5, cv2.INPAINT_TELEA)
hand = np.percentile(P[old].reshape(-1, 3), 25, 0) if old.any() else np.array([50, 50, 50])
soft = cv2.GaussianBlur(new.astype(np.float32), (0, 0), 0.6)[..., None]
rgb = fill * (1 - soft) + hand[None, None, :] * soft
L[..., :3] = np.where(a[..., None], rgb, L[..., :3]).astype(np.uint8)
Image.fromarray(L, "RGBA").save(out)
print("ok", out, "old", int(old.sum()), "new", int(new.sum()), "hand", hand)
