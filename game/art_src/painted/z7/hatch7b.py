#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-ARCH-1, QA zone7-paint-r1 С-2: the hatch reads as an opening in the floor, as the
blockout has it (blockout_zone7.gd _hatch_top: the dark hole 0.78 m, the leaf standing open on its hinges at the far
edge, the ladder's two rails and top bar). Painted by the blockout's own surfaces (geometry pass, world coordinates):
  the hole — dark, the cut ends of the floorboards as a pale rim at the near edge, the shaft's far wall a little lit,
    the ladder's rungs going down between the rails (seen through the opening);
  the leaf — a planked trapdoor (vertical boards, two battens, iron strap hinges at the floor) instead of a dark panel;
  the rails and the top bar keep their paint.
  hatch7b.py IN.png GEO.npz OUT.png"""
import math
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, geo, out = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
H, W = A.shape[:2]
z = np.load(geo)
m = z["o_arch_hatch"]; P = np.nan_to_num(z["xyz"]); y = P[..., 1]
FY = 7.611; HX, HZ = -1.0, -83.2
leaf = m & (np.abs(P[..., 2] + 83.605) < 0.03) & (y > FY + 0.004)
hole = m & (y < FY + 0.012) & ~leaf
O = A.copy()
rng = np.random.default_rng(9)
# --- the leaf: planks 0.13 m along x, battens, hinges; lit as the paint lit it (low-pass of its luminance)
lx, ly = P[..., 0] - (HX - 0.4), y - FY
pl = np.floor(lx / 0.133); pf = lx / 0.133 - pl
tone = 1 + 0.06 * rng.normal(0, 1, 16)[np.clip(pl.astype(int), 0, 15)]
gr = nd.gaussian_filter(rng.normal(0, 1, (H, W)), (5.0, 0.5)); gr /= gr.std()
alb = np.array([92, 66, 46], np.float32)[None, None, :] * (tone * (1 + 0.07 * gr))[..., None]
gap = (pf < 0.06) | (pf > 0.96)
alb = np.where(gap[..., None], alb * 0.45, alb)
bat = ((np.abs(ly - 0.16) < 0.045) | (np.abs(ly - 0.64) < 0.045))
alb = np.where(bat[..., None], np.array([104, 78, 56], np.float32) * (1 + 0.05 * gr[..., None]), alb)
batedge = (np.abs(np.abs(ly - 0.16) - 0.045) < 0.006) | (np.abs(np.abs(ly - 0.64) - 0.045) < 0.006)
alb = np.where(batedge[..., None], alb * 0.6, alb)
hinge = (ly < 0.2) & ((np.abs(lx - 0.17) < 0.03) | (np.abs(lx - 0.63) < 0.03))
alb = np.where(hinge[..., None], np.array([42, 40, 40], np.float32), alb)
Lp = A.mean(-1)
lit = nd.gaussian_filter(np.where(leaf, Lp, 0), 3) / np.maximum(nd.gaussian_filter(leaf.astype(np.float32), 3), 1e-3)
lit = lit / max(1.0, float(lit[leaf].mean())) * 0.9 + 0.1 * 1.0
O[leaf] = (alb * lit[..., None] / 1.0)[leaf] * (float(Lp[leaf].mean()) / float(alb[leaf].mean(-1).mean()) * 1.15)
# --- the hole (with the thin strip of floor the blockout shows between its far edge and the leaf's foot: the leaf is
#     hinged at that edge, so the strip is the opening's dark too)
cl = nd.binary_closing(hole | leaf, structure=np.ones((9, 1), bool))
hole = hole | (cl & ~m)
d = np.zeros((H, W, 3), np.float32) + np.array([13, 11, 9], np.float32)
O[hole] = d[hole]
hz = P[..., 2]
near = hole & (hz > HZ + 0.35)                                   # the near rim: cut board ends, pale
far = hole & (hz < HZ - 0.33)                                    # the far side: the shaft's wall a little lit
O[near] = np.array([96, 76, 58], np.float32)
O[far] = np.array([38, 31, 25], np.float32)
# the near edge: one pale row of cut board ends right under the opening
rim = nd.binary_dilation(hole, structure=np.array([[0], [1], [1]], bool)) & ~hole & ~m
O[rim] = np.array([112, 90, 68], np.float32)
hole = hole | rim
# the ladder's rungs below the floor, between the rails, where the opening shows them
EYE = np.array([0.0, 9.1, -77.0]); HEAD = 32.0
def proj(p):
    q = p - EYE
    yaw = (math.degrees(math.atan2(q[0], -q[2])) - HEAD) % 360.0
    pit = math.degrees(math.atan2(q[1], math.hypot(q[0], q[2])))
    return (yaw / 360.0 + 0.5) % 1.0 * W - 0.5, (0.5 - pit / 180.0) * H - 0.5
def visible(p):                                                  # the ray meets the floor inside the opening
    q = p - EYE; t = (FY - EYE[1]) / q[1]; hit = EYE + t * q
    return abs(hit[0] - HX) < 0.38 and abs(hit[2] - HZ) < 0.38
for ry in (FY - 0.26, FY - 0.54):
    for s in np.linspace(-0.22, 0.22, 60):
        p = np.array([HX + s, ry, HZ + 0.25])
        if visible(p):
            x, yy = proj(p)
            xi, yi = int(round(x)), int(round(yy))
            if hole[yi, xi]:
                O[yi - 1:yi + 1, xi] = np.array([70, 56, 42], np.float32) * (0.8 if ry < FY - 0.4 else 1.0)
e = nd.gaussian_filter((leaf | hole).astype(np.float32), 0.6)[..., None]
R = A * (1 - e) + O * e
R[leaf | hole] = O[leaf | hole]
Image.fromarray(np.clip(R, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(leaf.sum()), int(hole.sum()), int(near.sum()), int(far.sum()))
