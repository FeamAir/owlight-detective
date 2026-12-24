#!/usr/bin/env python3
"""Zone 9 (first artist): a «Ночь 2» frame from a painted panorama of the same room, so the frame shows the very
gallery / desk the player has walked through. Every pixel of the panorama is put at its world point (the blockout's
geometry pass of that viewpoint) and projected into the frame's camera (the blockout's cu camera: Godot, vertical
fov, KEEP_HEIGHT), nearest first; small holes are closed, larger ones (what the viewpoint does not see) are marked.
  reproj9.py PANO.jpg GEO.npz EYE_X,EYE_Y,EYE_Z HEADING CAM_X,CAM_Y,CAM_Z LOOK_X,LOOK_Y,LOOK_Z FOV OUT.png HOLES.png
GEO.npz: «xyz» world points of the panorama's pixels (any width; resampled to the panorama's)."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

pano, geo, eye, heading, cam, look, fov, out, holes = sys.argv[1:10]
A = np.asarray(Image.open(pano).convert("RGB"), np.float32)
P = np.load(geo)["xyz"].astype(np.float64)
if P.shape[:2] != A.shape[:2]:
    A = np.asarray(Image.fromarray(A.astype(np.uint8)).resize((P.shape[1], P.shape[0]), Image.LANCZOS), np.float32)
C = np.array([float(v) for v in cam.split(",")]); T = np.array([float(v) for v in look.split(",")])
W, H = 1600, 720
f = (H / 2) / np.tan(np.radians(float(fov)) / 2)
fw = T - C; fw /= np.linalg.norm(fw)
rt = np.cross(fw, [0, 1, 0]); rt /= np.linalg.norm(rt)
up = np.cross(rt, fw)
ok = np.isfinite(P).all(-1)
Q = P[ok] - C; col = A[ok]
zc = Q @ fw; xc = Q @ rt; yc = Q @ up
front = zc > 0.05
zc, xc, yc, col = zc[front], xc[front], yc[front], col[front]
u = W / 2 + f * xc / zc; v = H / 2 - f * yc / zc
ins = (u >= 0) & (u < W) & (v >= 0) & (v < H)
u, v, zc, col = u[ins], v[ins], zc[ins], col[ins]
order = np.argsort(-zc)                      # far first: the near ones overwrite them
iu = u[order].astype(int); iv = v[order].astype(int)
img = np.zeros((H, W, 3), np.float32); dep = np.full((H, W), np.inf, np.float32)
import os
k = int(os.environ.get("SPLAT", "1"))         # a frame camera much nearer than the viewpoint: each point as a k×k block
for dy in range(k):
    for dx in range(k):
        jv = np.clip(iv + dy - k // 2, 0, H - 1); ju = np.clip(iu + dx - k // 2, 0, W - 1)
        # far first order already: a later (nearer) point wins; blocks only overwrite what is farther
        img[jv, ju] = col[order]; dep[jv, ju] = zc[order]
got = np.isfinite(dep)
# a far point seen through the gaps between near ones: drop it where the near surface around is much closer
dmin = nd.grey_erosion(np.where(got, dep, np.inf), size=(5, 5))
behind = got & (dep > dmin * 1.15 + 0.05)
got &= ~behind
# close the small holes from their neighbours (normalised convolution)
w = got.astype(np.float32)
num = np.stack([nd.gaussian_filter(img[..., k] * w, 1.2) for k in range(3)], -1)
den = nd.gaussian_filter(w, 1.2)
fill = num / np.maximum(den, 1e-6)[..., None]
small = ~got & (den > 0.08)
img = np.where(got[..., None], img, np.where(small[..., None], fill, 0))
hole = ~(got | small)
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(out)
Image.fromarray((hole * 255).astype(np.uint8)).save(holes)
if os.environ.get("DEPTH"):
    np.save(os.environ["DEPTH"], np.where(got, dep, np.inf).astype(np.float32))
print(out, "holes %.1f%%" % (100 * hole.mean()))
