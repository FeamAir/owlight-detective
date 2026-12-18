#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-SHED-1, QA zone7-paint-r1 С-4: the counterweight hook hangs empty (spec 6.2) — the rope
and the net bag the paint had hung from it down to the iron block on the floor are taken out; the block on the floor
stays as the blockout has it.
  wall (vertical boards): a band along the rope's path is copied from the same rows one board aside (left wall: one
    board to the left; the wall right of the corner: from beyond the oar blades), so seams and rail run on;
  the block's top: the light net lines over the dark iron inpainted from the iron round them.
  hook7b.py IN.png OUT.png"""
import sys
import cv2
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, out = sys.argv[1:3]
A = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
H, W = A.shape[:2]
L = A.mean(-1)
# the rope's path (equirect px) and the half width of the band round it
PATH = [(2587, 972, 8), (2582, 1030, 9), (2587, 1130, 10), (2597, 1230, 12), (2605, 1290, 24), (2606, 1330, 44),
        (2607, 1372, 50)]
band = np.zeros((H, W), bool)
for (xa, ya, wa), (xb, yb, wb) in zip(PATH, PATH[1:]):
    for y in range(ya, yb + 1):
        t = (y - ya) / max(1, yb - ya)
        xc, w = xa + (xb - xa) * t, wa + (wb - wa) * t
        band[y, int(xc - w):int(xc + w) + 1] = True
oar = (A[..., 0] - A[..., 2] > 38) & (L > 100)                        # the oar blades in front stay
oar = nd.binary_dilation(nd.binary_opening(oar, iterations=1), iterations=1)
oar[:, :2618] = False
oarw = nd.binary_dilation(oar, iterations=4)                          # sources and the blend ring keep clear of a blade's edge                                                 # the oars hang right of x 2618 (the rope is tan too)
iron = np.zeros((H, W), bool); iron[1366:1460, 2550:2665] = True       # the block's top and side
iron &= (L < 70) | nd.binary_dilation(L < 70, iterations=3)
band[1220:1318, 2619:] = False                                        # the first oar blade (the net passed left of it)
fillm = band & ~nd.binary_dilation(oar, iterations=2) & ~iron
CORNER = 2602                                                         # the corner of the two walls (equirect x)
O = A.copy()
# the boards repeat every ~36 px: the left wall is filled from one board further left, the wall right of the corner
# (behind the oar blades) from 60 px further right; the oars' own pixels are kept
ring = nd.binary_dilation(fillm, iterations=3) & ~fillm & ~oarw & ~iron
both = fillm | ring
ys_, xs_ = np.nonzero(both)
C = A.copy()
for y, x in zip(ys_, xs_):
    if x < CORNER:
        sx = x - 36
    else:
        sx = x + 60
        while oarw[y, sx] and sx < x + 140:
            sx += 12
    C[y, x] = A[y, sx]
# membrane: the copy's tone difference on the ring round the band spread smoothly over the band (a Poisson-like blend)
y0, y1, x0, x1 = ys_.min() - 2, ys_.max() + 3, xs_.min() - 2, xs_.max() + 3
D = np.zeros((y1 - y0, x1 - x0, 3), np.float32)
rg, fm = ring[y0:y1, x0:x1], fillm[y0:y1, x0:x1]
D[rg] = (A - C)[y0:y1, x0:x1][rg]
for _ in range(400):
    Db = nd.uniform_filter(D, size=(3, 3, 1))
    wb = nd.uniform_filter((rg | fm).astype(np.float32), size=3)[..., None]
    D = np.where(fm[..., None], Db / np.maximum(wb, 1e-3) * (wb > 0), D)
    D[rg] = (A - C)[y0:y1, x0:x1][rg]
O = A.copy()
O[y0:y1, x0:x1][fm] = (C[y0:y1, x0:x1] + D)[fm]
# the net over the block: light lines on the dark iron
blk = np.zeros((H, W), bool); blk[1360:1470, 2545:2670] = True
med = nd.median_filter(L, size=(9, 9))
net = blk & (L > med + 6)
net = nd.binary_dilation(net, iterations=1)
O8 = np.clip(O, 0, 255).astype(np.uint8)
O8 = cv2.inpaint(O8[..., ::-1].copy(), net.astype(np.uint8) * 255, 3, cv2.INPAINT_TELEA)[..., ::-1]
e = nd.gaussian_filter((fillm | net).astype(np.float32), 0.8)[..., None]
R = A * (1 - e) + O8.astype(np.float32) * e
Image.fromarray(np.clip(R, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(fillm.sum()), int(net.sum()))
