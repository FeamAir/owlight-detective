#!/usr/bin/env python3
"""bilp34.py KITDIR OUT.png — zone 11 layer bil_p34_open at VP-BIL-1 (slice-11 5.3; render_patches.sh --kit): the
second-from-west south panel of the billiard room's panelling has swung open on its hinge. Built from the kit's
blockout states and the painted room:
- the opening: found row by row between the frame's posts (the kit's alpha misses it — the hollow behind is as dark
  as the closed panel in the blockout); filled with the dark of the passage behind, a faint warm edge of light on
  the oak landing behind the panel (slice-11 4.1 v0.4: 0.6 m before the trap's head) at the room's floor, its boards
  lit at the threshold and lost in the dark within (the room's light falling in);
- the frame: the panel's cut edges — the painted panelling's oak, darker end grain, lit as the blockout;
- the leaf: its back faces the room now — rough oak planks with a batten (as cu_bil_p34), its iron latch from the
  blockout; light and shade from the blockout leaf; set into its quad by a homography (boards run along it)."""
import sys, os
import numpy as np, cv2
from PIL import Image
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "z10")); import wtex as T
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import tex11 as M11
kit, out = sys.argv[1:3]
d = f"{kit}/bil_p34_open_at_VP-BIL-1"
rd = lambda f: np.asarray(Image.open(f"{d}/{f}").convert("RGB"), np.float32)
P, A, B = rd("painted.png"), rd("base.png"), rd("patch.png")          # RGB
M = np.asarray(Image.open(f"{d}/mask_meshes.png").convert("L")) > 128
H, W = M.shape
lumB = B.mean(2); lumA = A.mean(2)

# --- the frame: the bright posts and head left of the leaf; the leaf: the big mesh run right of them
n, lab, st, _ = cv2.connectedComponentsWithStats(M.astype(np.uint8))
# split M by the opening: per row, M runs; the first run is the left post, the run after the gap is the right post
# (or the leaf touching it)
opening = np.zeros((H, W), bool)
rows = []
for y in range(H):
    xs = np.nonzero(M[y])[0]
    if len(xs) < 2:
        continue
    gaps = np.nonzero(np.diff(xs) > 3)[0]
    if len(gaps) == 0:
        continue
    x0, x1 = xs[gaps[0]] + 1, xs[gaps[0] + 1]
    if x1 - x0 > 20:
        opening[y, x0:x1] = True; rows.append((y, x0, x1))
# keep the opening's main body (no stray rows above the head)
k = cv2.connectedComponentsWithStats(opening.astype(np.uint8))
lab2, st2 = k[1], k[2]
big = 1 + np.argmax(st2[1:, cv2.CC_STAT_AREA]); opening = lab2 == big
ys, xs = np.nonzero(opening); oy0, oy1 = ys.min(), ys.max()
hinge_x = int(np.percentile(xs, 99))                   # the opening's right edge: the hinge side

# the leaf: M pixels right of the hinge; the frame: M pixels left of it and below the head's top
leaf = M & (np.arange(W)[None, :] > hinge_x + 2)
frame = M & ~leaf & (np.arange(H)[:, None] > oy0 - 30)
upper = M & ~leaf & ~frame                              # the fixed panel above: keeps the painting

# palette of the painted panelling (around the panel, unchanged)
ring = cv2.dilate((M | opening).astype(np.uint8), np.ones((25, 25), np.uint8)).astype(bool) & ~(M | opening)
oak = np.median(P[ring], 0)
ratio = np.median(P[ring].mean(1) / np.maximum(A[ring].mean(1), 1))      # painted / blockout light on the panelling

o = P.copy()
# opening: the passage's dark; at its foot the landing's oak deck (floor level), lit at the threshold, boards running
# in (their joints converge a little), lost in the dark ~0.6 m in, where the trap goes down
t = (np.arange(H)[:, None] - oy0) / max(oy1 - oy0, 1)
dark = np.array([12, 9, 7], np.float32)[None, None, :] * np.ones((H, W, 1), np.float32)
deck = np.clip((t - 0.86) / 0.14, 0, 1)                 # 0 at the deck's far edge, 1 at the threshold
xs_ = np.arange(W)[None, :] * np.ones((H, 1)); cx = xs.mean()
jt = np.abs(np.sin(((xs_ - cx) / (1 + 0.6 * (1 - deck)) / 9.0) * np.pi))
board = (0.75 + 0.25 * np.clip(jt * 3, 0, 1)) * (t > 0.86)
dark = dark + (deck ** 1.6 * board)[..., None] * np.array([40, 30, 20], np.float32)
dark *= (1 + 0.08 * T.fbm(np.arange(W)[None, :] * np.ones((H, 1)) * 0.01, np.arange(H)[:, None] * np.ones((1, W)) * 0.01, 0.2, 3, 5))[..., None]
o[opening] = dark[opening]

# frame: end grain of the panel's oak, lit as the blockout frame
lf = (lumB / max(np.median(lumB[frame]), 1)) if frame.any() else np.ones((H, W))
eg = oak * 0.5
fr = eg[None, None, :] * np.clip(lf, 0.4, 1.6)[..., None] * (1 + 0.1 * T.fbm(np.arange(W)[None, :] * np.ones((H, 1)) * 0.02, np.arange(H)[:, None] * np.ones((1, W)) * 0.004, 0.3, 3, 9))[..., None]
o[frame] = fr[frame]

# leaf: planks along its height, by a homography from the leaf's quad to a unit board
cs, _ = cv2.findContours(leaf.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
c = max(cs, key=cv2.contourArea)
q = cv2.approxPolyDP(c, 0.02 * cv2.arcLength(c, True), True).reshape(-1, 2).astype(np.float32)
if len(q) != 4:
    q = cv2.boxPoints(cv2.minAreaRect(c)).astype(np.float32)
s = q[np.argsort(q[:, 0])]; L2, R2 = s[:2][np.argsort(s[:2, 1])], s[2:][np.argsort(s[2:, 1])]
src = np.float32([L2[0], R2[0], R2[1], L2[1]])          # tl, tr, br, bl of the leaf in the frame
Hm = cv2.getPerspectiveTransform(src, np.float32([[0, 0], [1, 0], [1, 1], [0, 1]]))
gx, gy = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))
uv = cv2.perspectiveTransform(np.stack([gx, gy], -1).reshape(-1, 1, 2), Hm).reshape(H, W, 2)
u, v = uv[..., 0] * 0.42, uv[..., 1] * 2.0                # the panel ~0.42 m wide, ~2 m tall
pl = M11.oak(v.astype(np.float32), u.astype(np.float32), np.full(u.shape, 0.002, np.float32), (40, 56, 76), 0.105, 31)[..., ::-1]   # photographed oak, BGR → RGB; boards run up the leaf
bat = (np.abs(v - 1.2) < 0.06) | (np.abs(v - 0.35) < 0.06)
pl = np.where(bat[..., None], pl * 0.7, pl)
ll = np.clip(lumB / max(np.median(lumB[leaf]), 1), 0.3, 1.6)
iron = leaf & (np.abs(B[..., 0] - B[..., 2]) < 14) & (lumB < np.median(lumB[leaf]) * 0.8)   # the latch (grey)
lv = pl / np.maximum(np.median(pl[leaf], 0), 1) * (oak * 0.62) * ll[..., None]   # the panelling's oak, a shade darker (rough back)
o[leaf] = lv[leaf]
o[iron] = (np.array([40, 38, 36], np.float32) * ll[..., None])[iron]
# a soft shadow of the leaf on the floor / panelling right of it, from the blockout ratio there
al = (opening | frame | leaf).astype(np.float32)
al = cv2.GaussianBlur(al, (0, 0), 0.7)
o = o + np.random.default_rng(34).normal(0, 1.4, o.shape)
rgba = np.dstack([np.clip(o, 0, 255), al * 255]).astype(np.uint8)
Image.fromarray(rgba, "RGBA").save(out)
print("ok", out, "opening rows", oy0, oy1, "hinge x", hinge_x, "leaf quad", src.round(0).tolist())
