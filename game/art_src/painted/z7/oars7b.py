#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-SHED-1, QA zone7-paint-r1 С-4: four pairs of oars on the numbered hooks (values
PZ-PIER-04 oars [1..4]: «all the oars are in place»). The board carried three; the fourth pair hangs on its hook
right of the third, on the wall boards, its blades behind the raised lid of the rigging chest. Its pixels are the second
pair's (hook and both oars), moved along the wall, with a soft shadow to the right (the light comes from the left).
  oars7b.py IN.png OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, out = sys.argv[1:3]
A = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
L = A.mean(-1)
SX0, SX1, SY0, SY1 = 2712, 2770, 884, 1240      # the second pair: hook and shafts (equirect px)
DX, DY = 226, -12                               # to the fourth hook, right of the third
LID = 1214                                      # the chest lid's top edge there: the blades go behind it
win = A[SY0:SY1, SX0:SX1]
lw = L[SY0:SY1, SX0:SX1]
tan = (win[..., 0] - win[..., 2] > 34) & (lw > 90)
hook = np.zeros_like(tan); hook[892 - SY0:910 - SY0, 2726 - SX0:2755 - SX0] = True   # the iron hook block
m = nd.binary_closing(tan, iterations=1) | nd.binary_dilation(hook, iterations=1)
m = nd.binary_fill_holes(m)
a = np.clip(nd.gaussian_filter(m.astype(np.float32), 0.7) * 1.3, 0, 1)
O = A.copy()
ty0, tx0 = SY0 + DY, SX0 + DX
h, w = m.shape
keep = (np.arange(h)[:, None] + ty0) < LID
a = a * keep
# shadow on the wall, to the right and a little down
sh = nd.gaussian_filter(np.roll(np.roll(m.astype(np.float32), 5, 1), 3, 0), 2.0) * keep * (1 - a)
reg = O[ty0:ty0 + h, tx0:tx0 + w]
reg *= (1 - 0.35 * sh)[..., None]
O[ty0:ty0 + h, tx0:tx0 + w] = reg * (1 - a[..., None]) + win * a[..., None]
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(m.sum()))
