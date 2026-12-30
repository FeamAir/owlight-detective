#!/usr/bin/env python3
"""Brief 98: cu_study_bookcase_open from its new camera (south-east of the doorway, toward VP-STUDY-1): the doorway
whole on the left — lime jambs and lintel, the shaft's dark back wall, the hole and the lantern's glow — and the back
of the swung case (plain vertical boards) on the right. Painted on the blockout of the new state (render_patches.sh
--kit, the 1298 px of the layer), surface by surface, in the colours of the painted study (bookcase98_q1.py); the far
room on the right and the 302 px left of the layer from the painted panorama pan_study_n1_day seen along the same
rays from VP-STUDY-1 (0.85 m away: only far or flat things are taken from it). No AI.
cu98_q1.py KITDIR OUT_CU.jpg OUT_LAYER.png"""
import sys
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__file__), "../../../tools"))
import cv2
import numpy as np
from PIL import Image
from scipy import ndimage
from pano_view import sample
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
import passage98_q1 as passage
kit, out_cu, out_layer = sys.argv[1:4]
d = f"{kit}/bookcase_open_at_cu_study_bookcase_open"
B = np.asarray(Image.open(f"{d}/patch.png").convert("RGB"), np.float32)
alpha = np.asarray(Image.open(f"{d}/alpha.png").convert("L"))
mesh = np.asarray(Image.open(f"{d}/mask_meshes.png").convert("L")) > 128
OX = 1600 - B.shape[1]
H, W = 720, 1600
# the camera (blockout_zone10.gd _closeups; KEEP_HEIGHT, vfov 50)
pos = np.array([12.2, 1.55, -51.6]); look = np.array([9.6, 0.8, -54.2])
fw = (look - pos) / np.linalg.norm(look - pos); rt = np.cross(fw, [0, 1, 0]); rt /= np.linalg.norm(rt); up = np.cross(rt, fw)
tv = np.tan(np.radians(25)); th = tv * W / H
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
ray = fw + ((xx + 0.5) / W * 2 - 1)[..., None] * th * rt + (1 - (yy + 0.5) / H * 2)[..., None] * tv * up
ray /= np.linalg.norm(ray, axis=-1, keepdims=True)
dirs = np.stack([ray[..., 0], ray[..., 1], -ray[..., 2]], -1)          # world → panorama (its z runs the other way)
eq = np.asarray(Image.open(sys.argv[0].replace("q1/cu98_q1.py", "pan_study_n1_day.jpg")).convert("RGB"), np.float32)
PV = sample(eq, dirs)
def proj(p):
    q = np.array(p, float) - pos; z = q @ fw
    return (0.5 + (q @ rt) / z / th * 0.5) * W, (0.5 - (q @ up) / z / tv * 0.5) * H
rng = np.random.default_rng(980)
def nz(s, sx=None, shape=(H, W)):
    n = ndimage.gaussian_filter(rng.standard_normal(shape).astype(np.float32), (s, sx or s))
    return n / (np.abs(n).max() + 1e-6)
# the blockout put into the full frame
Bf = np.zeros((H, W, 3), np.float32); Bf[:, OX:] = B
Mf = np.zeros((H, W), bool); Mf[:, OX:] = mesh
inframe = xx >= OX
LB = ndimage.gaussian_filter(Bf.mean(-1), 1.2)
LB[:, :OX] = np.median(LB[:, OX + 4:OX + 30], axis=1, keepdims=True)   # the light of the frame edge carried left
plaster = np.array([144, 127, 74], np.float32); wainc = np.array([70, 38, 21], np.float32)
parq = np.array([140, 86, 38], np.float32); rugc = np.array([93, 28, 22], np.float32)
lime = np.array([196, 188, 166], np.float32); stone = np.array([70, 61, 51], np.float32)
boards = np.array([96, 66, 42], np.float32)
hinge_x = proj((10.4, 0.0, -55.25))[0]
# classes
sat = Bf.max(-1) - Bf.min(-1)
cream = None
case = inframe & Mf & (xx > hinge_x - 70)
inop = inframe & Mf & ~case
rug = inframe & ~Mf & (Bf[..., 0] > 1.6 * Bf[..., 1]) & (Bf[..., 0] > 60)
rows_case = np.where(case.any(1), np.where(case, xx, 0).max(1), W)
far = inframe & ~Mf & (xx > rows_case[:, None] + 2)
door = np.zeros((H, W), np.uint8)
cv2.fillPoly(door, [np.int32([proj((10.0, 0, -52.4)), proj((10.0, 2.3, -52.4)), proj((10.0, 2.3, -55.1)), proj((10.0, 0, -55.1)),
                              proj((8.6, 0, -55.1)), proj((8.6, 2.3, -55.1)), proj((8.6, 2.3, -52.4)), proj((8.6, 0, -52.4))])], 1)
door = cv2.morphologyEx(door, cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8)) > 0
hull = cv2.convexHull(np.int32([proj((10.0, h, z)) for h in (0, 2.3) for z in (-52.4, -55.1)] + [proj((8.6, h, z)) for h in (0, 2.3) for z in (-52.4, -55.1)]))
door = np.zeros((H, W), np.uint8); cv2.fillPoly(door, [hull], 1); door = door > 0
tint = np.clip(Bf / np.maximum(Bf.mean(-1, keepdims=True), 1), 0.7, 1.4) ** 0.6
def shade(m, k=1.0):
    ref = np.median(LB[m]) if m.any() else 1.0
    return np.clip(LB / max(ref, 1.0), 0.3, 2.2)[..., None] * k
o = PV.copy()
# the wall round the doorway (x = 10.0) and the floor in front: classes by the projected lines
wx = lambda z, h: proj((10.0, h, z))
(xa, ya), (xb, yb) = wx(-50.0, 0.0), wx(-52.4, 0.0)
floor_y = lambda x: ya + (yb - ya) * (x - xa) / (xb - xa)
(xa2, ya2), (xb2, yb2) = wx(-50.0, 0.88), wx(-52.4, 0.88)
wain_y = lambda x: ya2 + (yb2 - ya2) * (x - xa2) / (xb2 - xa2)
cream = inframe & ~Mf & door & (yy < floor_y(xx) - 2)            # the jambs and lintel inside the doorway
rest = ~(inframe & Mf) & ~cream & ~rug & ~far
wallm = rest & (yy < floor_y(xx))
flom = rest & ~wallm
sw = shade(wallm)
pl = plaster * (1 + 0.05 * nz(2)[..., None] + 0.05 * nz(25)[..., None])
wn = wainc * (1 + 0.16 * nz(0.8, 9)[..., None])
wall = np.where((yy < wain_y(xx) - 5)[..., None], pl, np.where((yy < wain_y(xx) + 4)[..., None], wainc * 1.9, wn))
o[wallm] = (wall * sw)[wallm]
pq = parq * (1 + 0.10 * nz(1.2, 8)[..., None] + 0.04 * nz(20)[..., None])
o[flom] = (pq * shade(flom))[flom]
o[rug] = (rugc * (1 + 0.06 * nz(2)[..., None]) * shade(rug))[rug]
o[cream] = (lime * tint * (1 + 0.06 * nz(1.5)[..., None] + 0.09 * nz(18)[..., None]) * shade(cream) * 0.7)[cream]
st = stone * (1 + 0.12 * nz(3)[..., None] + 0.08 * nz(14)[..., None])
o[inop] = (st * tint * shade(inop))[inop]
# the case back: plain vertical boards, seams projected along the back face
c = np.array([10.4, 0, -55.25]); ax = np.array([np.sin(np.radians(34)), 0, np.cos(np.radians(34))])
nrm = np.array([np.cos(np.radians(34)), 0, -np.sin(np.radians(34))])
bk = boards * (1 + 0.12 * nz(0.7, 16)[..., None] + 0.05 * nz(12)[..., None])
seam = np.zeros((H, W), np.float32)
for s_ in np.arange(0.22, 3.0, 0.24):
    p0 = c + ax * s_ - nrm * 0.2
    x0, y0 = proj(p0); x1, y1 = proj(p0 + [0, 2.35, 0])
    if not (np.isfinite(x0) and np.isfinite(x1)):
        continue
    t = np.clip((yy - y0) / (y1 - y0 + 1e-6), -2, 3)
    xl = x0 + (x1 - x0) * t
    seam = np.maximum(seam, np.exp(-((xx - xl) / 1.6) ** 2))
bk = bk * (1 - 0.45 * seam)[..., None]
o[case] = (bk * shade(case))[case]
o, pm = passage.paint(o, pos, ray, case | far)        # the way through: the shaft into darkness (passage98_q1)
lw = cream & ~pm                                        # the cut's edge outside it: plaster in the study's olive
o[lw] = (plaster * 0.85 * (1 + 0.05 * nz(2)[..., None]) * np.clip(shade(lw), 0.5, 1.3))[lw]
o = np.where(~far[..., None], cv2.GaussianBlur(o, (0, 0), 0.7), o)
# the left strip and the far room: the panorama along the rays, toned to the blockout's light at the frame edge
cu = np.clip(o, 0, 255).astype(np.uint8)
Image.fromarray(cu).save(out_cu, quality=92)
lay = np.dstack([cu[:, OX:], alpha])
Image.fromarray(lay, "RGBA").save(out_layer)
print("hinge x", round(hinge_x), "OX", OX)
