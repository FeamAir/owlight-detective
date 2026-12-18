#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-ARCH-1, QA zone7-paint-r1 С-3 (and the first artist's own note): the dark greenish
patch in the far corner of the slopes (yaw ≈ 60–75, pitch ≈ 30–40). In the blockout it is the sun's shadow of the
chimney on the roof boards; the paint turned it into a murky green blot. It stays a shadow, but a soft one in the
wood's own colour: inside the blockout's shadow shape (and the green tint) the paint keeps its luminance, lifted toward
0.82 of the boards round it, in their hue.
  roofshadow7b.py IN.png BLOCKOUT.jpg OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, blk, out = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
B = np.asarray(Image.open(blk).convert("RGB")).astype(np.float32)
y0, y1, x0, x1 = 560, 860, 2500, 2920
LB = B[y0:y1, x0:x1].mean(-1)
sh = LB < 0.78 * nd.gaussian_filter(LB, 30)
sh = nd.binary_opening(sh, iterations=2)
lab, n = nd.label(sh)
if n:
    big = np.argmax(nd.sum(sh, lab, range(1, n + 1))) + 1
    sh = lab == big
Pc = A[y0:y1, x0:x1]
Lc = Pc.mean(-1)
rg = nd.gaussian_filter(Pc[..., 0], 5) / np.maximum(nd.gaussian_filter(Pc[..., 1], 5), 1)
dark = nd.gaussian_filter(Lc, 5) / np.maximum(nd.gaussian_filter(Lc, 45), 1)
# how much of the blot a pixel is: hue gone olive (red/green below the boards' ~1.5) and darker than round it
gate = np.zeros(Lc.shape, np.float32); gate[40:250, 45:370] = 1                       # the blot: yaw 44–72, pitch 19–37
gate = nd.gaussian_filter(gate, 12)
w = np.clip((1.50 - rg) / 0.14, 0, 1) * gate
w = nd.gaussian_filter(w, 3)[..., None]
wood = np.array([84.0, 55.4, 33.4]); wood = wood / wood.mean()        # the boards' own hue round the blot
new = (Lc * 1.18)[..., None] * wood[None, None, :]
A[y0:y1, x0:x1] = Pc * (1 - w) + new * w
sh = w[..., 0] > 0.3; k = np.array([float(w.max())])
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(sh.sum()), k.round(2))
