#!/usr/bin/env python3
"""celdoor10.py KITDIR LAYFIX_OUT.png OUT.png — cellar_door_open at VP-KIT-1 (П24), refined over layfix.py:
the painted closed door itself is turned onto the open leaf (perspective by the leaf's corners; its cellar-side face
is the mirror of the kitchen side), lit by the blockout's ratio; the dark landing behind (spec 10 v0.5 4.1: back and
side walls, 0.3 deep floor, no steps in view) is painted as old lime-washed plaster and worn oak boards in the spill
of the kitchen light, darkest at the lintel and in the far corners."""
import sys
import numpy as np, cv2
from PIL import Image
kit, lf, out = sys.argv[1:4]
d = f"{kit}/cellar_door_open_at_VP-KIT-1"
rd = lambda f: np.asarray(Image.open(f"{d}/{f}").convert("RGB"), np.float32)
P, A, B = rd("painted.png"), rd("base.png"), rd("patch.png")
L = np.asarray(Image.open(lf).convert("RGBA"), np.float32)
H, W = B.shape[:2]
rng = np.random.default_rng(24)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
def noise(sig):
    n = cv2.GaussianBlur(rng.standard_normal((H, W)).astype(np.float32), (0, 0), sig)
    return n / (n.std() + 1e-6)
out_rgb = L[..., :3].copy()

# 1. the leaf: the painted door (closed, kitchen face) → the open leaf, mirrored (hinge on the west jamb)
qa = np.float32([(470, 192), (654, 188), (654, 1160), (470, 1135)])      # closed: hinge-top, latch-top, latch-foot, hinge-foot
qb = np.float32([(485, 200), (95, 192), (115, 1046), (477, 1020)])       # open: the same corners on the leaf
Hm = cv2.getPerspectiveTransform(qb, qa)
fl = cv2.WARP_INVERSE_MAP | cv2.INTER_LINEAR
Pw = cv2.warpPerspective(P, Hm, (W, H), flags=fl, borderMode=cv2.BORDER_REPLICATE)
gA = cv2.cvtColor(A.astype(np.uint8), cv2.COLOR_RGB2GRAY).astype(np.float32)
gB = cv2.cvtColor(B.astype(np.uint8), cv2.COLOR_RGB2GRAY).astype(np.float32)
Aw = cv2.warpPerspective(gA, Hm, (W, H), flags=fl, borderMode=cv2.BORDER_REPLICATE)
lm = np.zeros((H, W), np.uint8); cv2.fillConvexPoly(lm, qb.astype(np.int32), 1)
am = np.zeros((H, W), np.uint8); cv2.fillConvexPoly(am, qa.astype(np.int32), 1)
k = np.median(gB[lm > 0]) / np.median(gA[am > 0])                           # the leaf turned from the light: darker
gs = cv2.GaussianBlur(gB, (0, 0), 30)
leaf = Pw * (k * np.clip(gs / np.median(gs[lm > 0]), 0.6, 1.4) ** 0.6)[..., None]
leaf *= (0.82 - 0.22 * np.clip((xx - 380) / 105, 0, 1))[..., None]   # turned from the window; the hinge side in the jamb's shade
lm = cv2.GaussianBlur(cv2.erode(lm, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 0.8)[..., None]
out_rgb = out_rgb * (1 - lm) + leaf * lm

# 2. the landing: the blockout's dark interior of the doorway
dark = (gB < 34) & (xx > 486) & (xx < 652) & (yy > 195) & (yy < 1160)
dark = cv2.morphologyEx(dark.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)) > 0
floor = dark & (B[..., 2] - B[..., 0] >= 0.5) & (yy > 1000)
side = dark & ~floor & (xx >= 612)
back = dark & ~floor & ~side
spill = 0.10 + 0.32 * np.exp(-(1130 - yy) / 330.0)                          # the kitchen light from low in front
spill *= np.clip((yy - 200) / 160.0, 0.35, 1.0)                              # the lintel's shadow
plaster = np.stack([118, 110, 94], -1) * (1 + 0.05 * noise(2) + 0.06 * noise(16))[..., None]
plaster *= (1 - 0.25 * np.clip((yy - 850) / 300, 0, 1) * (0.6 + 0.4 * noise(5)))[..., None]   # grime low on the walls
wall = plaster * spill[..., None]
corner = np.exp(-np.abs(xx - 612) / 6.0)                                     # the far corner between back and side
wall_b = wall * (0.78 - 0.25 * corner)[..., None]
wall_s = wall * (1.05 - 0.25 * corner)[..., None]
grain = 0.1 * noise(1.2) + 0.06 * cv2.GaussianBlur(rng.standard_normal((H, W)).astype(np.float32), (0, 0), sigmaX=6, sigmaY=0.8) * 8
boards = np.stack([64, 44, 28], -1) * (1 + grain)[..., None]
boards *= (1 - 0.35 * (np.abs(((xx - 488) % 38) - 19) > 18))[..., None]      # board joints
fl_c = boards * (0.30 + 0.25 * np.clip((yy - 1000) / 140, 0, 1))[..., None]
land = np.zeros_like(out_rgb)
land[back] = wall_b[back]; land[side] = wall_s[side]; land[floor] = fl_c[floor]
dm = cv2.GaussianBlur(dark.astype(np.float32), (0, 0), 0.7)[..., None]
out_rgb = out_rgb * (1 - dm) + land * dm
Image.fromarray(np.dstack([np.clip(out_rgb, 0, 255), L[..., 3]]).astype(np.uint8), "RGBA").save(out)
print("landing px", int(dark.sum()), "floor", int(floor.sum()), "side", int(side.sum()))
