#!/usr/bin/env python3
"""layfix.py KITDIR NAME OUT.png [--tex wood|iron|none] [--bottles] [--edge E] [--grow G]
Zone 10 painted patch layers (second artist) from the render_patches kit (render_patches.sh --kit). The layer covers
what the blockout says changes (alpha.png), split in two:
- only the light changes (a door opening lights the vault, a leaf's shadow moves): the painting itself, relit by the
  blockout's own ratio patch / base (smoothed) — painted bricks, flags and wood stay;
- the shape changes (a leaf turned, a new thing, an opening): found where that ratio is not smooth (an edge appears or
  goes) — grown, holes filled — and painted from the new state, graded into the painting's palette and light (ratio
  painted / base measured on the frame's unchanged pixels and carried in), with a fine material grain.
--bottles: the blockout's pale glass in the shape changes becomes the painting's dark green bottles."""
import argparse
import numpy as np, cv2
from PIL import Image
ap = argparse.ArgumentParser(); ap.add_argument("kit"); ap.add_argument("name"); ap.add_argument("out")
ap.add_argument("--tex", default="none"); ap.add_argument("--bottles", action="store_true")
ap.add_argument("--edge", type=float, default=0.18); ap.add_argument("--grow", type=int, default=4)
ap.add_argument("--sigma", type=float, default=30); ap.add_argument("--all", action="store_true")
ap.add_argument("--mesh", action="store_true", help="also repaint the patch meshes where they look the same in both states")
a = ap.parse_args(); d = f"{a.kit}/{a.name}"
rd = lambda f: np.asarray(Image.open(f"{d}/{f}").convert("RGB"), np.float32)
P, A, B = rd("painted.png"), rd("base.png"), rd("patch.png")
M = np.asarray(Image.open(f"{d}/mask_meshes.png").convert("L")) > 128
al = np.asarray(Image.open(f"{d}/alpha.png").convert("L")).astype(np.float32) / 255
H, W = M.shape
r = np.log((B.mean(2) + 8) / (A.mean(2) + 8))
rs = cv2.GaussianBlur(r, (0, 0), 4)
# shape change: the ratio has structure (edges of B not in A or the other way) — or the patch's own meshes
eA = cv2.Laplacian(cv2.GaussianBlur(A.mean(2), (0, 0), 1), cv2.CV_32F); eB = cv2.Laplacian(cv2.GaussianBlur(B.mean(2), (0, 0), 1), cv2.CV_32F)
st = (np.abs(r - rs) > a.edge) | (np.abs(eA - eB) > 6) | (M & a.mesh)
if a.all:
    st[:] = True
st &= al > 0.03
st = cv2.morphologyEx(st.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
st = cv2.dilate(st, np.ones((2 * a.grow + 1,) * 2, np.uint8))
st = cv2.morphologyEx(st, cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8))
# fill holes
ff = st.copy(); mk = np.zeros((H + 2, W + 2), np.uint8); cv2.floodFill(ff, mk, (0, 0), 1)
holes = (ff == 0); S = (st > 0) | holes
S &= al > 0.03
# grading for the shape change
wgt = ((al < 0.03) | (~S & (np.abs(rs) < 0.05))).astype(np.float32)
s = a.sigma
for _ in range(6):
    num = cv2.GaussianBlur(P * wgt[..., None], (0, 0), s); den = cv2.GaussianBlur(A * wgt[..., None], (0, 0), s) + 1e-3
    if (cv2.GaussianBlur(wgt, (0, 0), s) > 1e-3).all() or not wgt.any():
        break
    s *= 2
Q = np.clip(num / den, 0.2, 3.0) if wgt.any() else np.broadcast_to(P.reshape(-1, 3).mean(0) / (A.reshape(-1, 3).mean(0) + 1e-3), P.shape)
G = B * Q
if a.bottles:
    gl = S & (B[..., 2] - B[..., 0] > -4) & (B.mean(2) > 100)   # PIL: RGB — pale, not warm
    n_, lab_, st_, _ = cv2.connectedComponentsWithStats(gl.astype(np.uint8))
    small = np.isin(lab_, [i for i in range(1, n_) if st_[i, 4] < 8000])    # bottles are small; a lit opening is not
    gl &= small
    lum = B.mean(2, keepdims=True) / 255.0
    G = np.where(gl[..., None], np.array([30, 56, 32], np.float32)[None, None, ::-1] * 0 + np.array([30, 56, 32], np.float32) * (0.5 + 1.0 * lum) * Q.mean(2, keepdims=True), G)
rng = np.random.default_rng(10)
def nz(sx, sy):
    z = cv2.GaussianBlur(rng.normal(0, 1, (H, W)).astype(np.float32), (0, 0), sigmaX=sx, sigmaY=sy); return z / (np.abs(z).max() + 1e-6)
if a.tex == "wood":
    G = G * (1 + 0.14 * nz(0.8, 14) + 0.05 * nz(1, 1))[..., None]
elif a.tex == "iron":
    G = G * (1 + 0.10 * nz(1.2, 1.2) + 0.08 * nz(8, 8))[..., None]
G = G + rng.normal(0, 1.8, (H, W))[..., None]
relit = P * np.exp(np.clip(rs, -1.5, 1.5))[..., None]
Sw = cv2.GaussianBlur(S.astype(np.float32), (0, 0), 1.2)[..., None]
out = relit * (1 - Sw) + G * Sw
Image.fromarray(np.dstack([np.clip(out, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(a.out)
print(a.name, "shape", round(float(S.mean()), 3), "light-only", round(float(((al > 0.03) & ~S).mean()), 3))
