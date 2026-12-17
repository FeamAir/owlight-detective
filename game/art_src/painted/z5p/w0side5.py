#!/usr/bin/env python3
"""WORK-0, the house side wall at yaw ~190 (pano_qa zone5 extra): put back what the blockout has there.
- hedge box and back hedge (blockout meshes 243, 241): the painting made a grey arched slab, a white wall and
  ghost cars in the gap; refilled with the painted big hedge (mesh 6169, same rows, 300 px to the left), shaded by
  the blockout light ratio;
- side wall: the painted window was too big, too high and cut the string course; wall + string course refilled
  along the courses (dx +50, dy -45), then the blockout's narrow window (frame meshes 1031-1034) drawn in;
- plinth (1191): the grey vent box removed (dx +60, dy +22, along its top).
  w0side5.py PAINTED BLOCKOUT MESH_NPZ OUT"""
import sys
import cv2
import numpy as np

P = cv2.imread(sys.argv[1]).astype(np.float32)
B = cv2.resize(cv2.imread(sys.argv[2]), (P.shape[1], P.shape[0])).astype(np.float32)
M = np.load(sys.argv[3])["mesh"]
H, W = M.shape
out = P.copy()
lumB = B.mean(axis=2) + 1.0


def feather(mask, s=1.2):
    return np.clip(cv2.GaussianBlur(mask.astype(np.float32), (0, 0), s) * 1.5, 0, 1)[..., None]


# 1. hedges: work on a rolled copy so the box (cols 0..122) and the back hedge (4050..4096) are contiguous
R = 400
Pr, Br, Mr, Or = (np.roll(a, R, axis=1) for a in (P, B, M, out))
hm = np.isin(Mr, [241, 243])
hm[:1000] = False; hm[1110:] = False
# the gap above the back hedge between the two hedges showed ghost cars: blockout there is hedge/sky/path
src_dx = -300
ys, xs = np.where(hm)
sx = xs + src_dx
# the source hedge stands rows 1020..1076; each target column's hedge rows are mapped onto that span
sy = ys.copy()
for c in np.unique(xs):
    k = xs == c
    r0, r1 = ys[k].min(), ys[k].max()
    sy[k] = (1020 + (ys[k] - r0) * (56.0 / max(1, r1 - r0))).astype(int)
ratio = np.clip(Br[ys, xs].mean(axis=1) / (Br[sy, sx].mean(axis=1) + 1.0), 0.85, 1.35)
fill = np.zeros_like(Pr)
fill[ys, xs] = Pr[sy, sx] * ratio[:, None]
f = feather(hm)
Or = Or * (1 - f) + fill * f
# path gap above the back hedge (rows 1000..1017, blockout = sky/trees behind): take the blockout-free painted sky/tree
# from the same columns is already right; only the ghost band inside the hedge rows mattered.
out = np.roll(Or, -R, axis=1)

# 2. side wall + string course: cols 84..160, rows 770..1068 where the blockout is wall/course/window frame
reg = np.zeros((H, W), bool)
reg[800:1058, 90:153] = True
wall = reg & np.isin(M, [1188, 1190, 1031, 1032, 1033, 1034])
ys, xs = np.where(wall)
dx, dy = 50, -45
f = feather(wall, 1.0)
cx = np.arange(W, dtype=np.float32)
ramp = np.clip((153 - cx) / 10.0, 0, 1) * np.clip((cx - 89) / 4.0, 0, 1)     # soft right / left edges
ry = np.clip((np.arange(H, dtype=np.float32) - 799) / 10.0, 0, 1)           # soft top edge
f = f * ramp[None, :, None] * ry[:, None, None]
fill = np.zeros_like(P)
fill[ys, xs] = P[ys + dy, xs + dx]
out = out * (1 - f) + fill * f

# 3. plinth vent: shift along the plinth top (blockout slope 0.36)
pl = np.zeros((H, W), bool)
pl[1050:1122, 112:156] = True
pl &= np.isin(M, [1191, 1188])
ys, xs = np.where(pl)
fill = np.zeros_like(P)
fill[ys, xs] = P[ys + 22, xs + 60]
f = feather(pl, 1.0) * np.clip((156 - cx) / 8.0, 0, 1)[None, :, None]
out = out * (1 - f) + fill * f

# a dark joint line left at the seam of the two fills (row 1048-1049): blend in the rows around it
for r in (1048, 1049):
    out[r, 121:156] = 0.5 * (out[r - 3, 121:156] + out[r + 3, 121:156])

# 4. the blockout window: cream frame (1031..1034), dark glass between, one glazing bar half way
frame = np.isin(M, [1031, 1032, 1033, 1034])
cream = np.array([200, 222, 232], np.float32)        # BGR, like the painted frames on this wall
glass = np.zeros((H, W), bool)
for r in range(905, 1042):
    cs = np.where(frame[r, 130:156])[0]
    if len(cs) >= 2:
        glass[r, 130 + cs.min() + 1:130 + cs.max()] = True
glass &= ~frame
glass[:919] = False; glass[1036:] = False
# shade along the wall: frames lit like the wall (blockout light), glass dark blue-grey with a soft sky reflection
lit = (lumB / lumB[880:1060, 100:160].mean())[..., None]
fr = cream[None, None, :] * np.clip(lit, 0.8, 1.1)
yy = np.arange(H, dtype=np.float32)[:, None, None]
gl = np.array([92, 80, 66], np.float32)[None, None, :] + (1035 - yy) / 116.0 * np.array([40, 34, 26], np.float32)
bar = np.zeros((H, W), bool)
bar[975:979, 137:150] = True
f = feather(frame, 0.6)
out = out * (1 - f) + fr * f
f = feather(glass & ~bar, 0.5)
out = out * (1 - f) + gl * f
f = feather(bar & (glass | frame), 0.5)
out = out * (1 - f) + fr * f
cv2.imwrite(sys.argv[4], np.clip(out, 0, 255).astype(np.uint8))
# (applied after, by hand, 2026-12-17: blobfix5.py on the lawn stone 837,845,1793,1816 and a copy of the wall
#  rows 994..1036, cols 548..642 from 90 px to the left over an invented recessed panel at yaw 231)
