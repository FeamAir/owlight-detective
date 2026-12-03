#!/usr/bin/env python3
"""Round 9 (artist): apply a cached Kontext edit (editpass view) only inside given rectangles of the view — for edits
where Kontext also changed things it was not asked to (ALLEY-1: it removed the box and also the path).
  maskedit.py PANO_IN VIEW_DIR yaw pitch fov pw px "x0,y0,x1,y1;…" (fractions of the view) PANO_OUT"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r8"))
from editpass import align  # noqa: E402
from seqpaint2 import bilinear, dirs_all, project, view_from_eq  # noqa: E402

pin, vd, yaw, pitch, fov, pw, px, rects, pout = sys.argv[1:10]
yaw, pitch, fov, pw, px = float(yaw), float(pitch), float(fov), int(pw), int(px)
can = np.asarray(Image.open(pin).convert("RGB"), np.float32)
cv = view_from_eq(can, yaw, pitch, fov, px, pw=pw)
out = np.asarray(Image.open(Path(vd) / "00.png").convert("RGB").resize((pw, px), Image.LANCZOS), np.float32)
if __import__("os").environ.get("NOALIGN"):          # r10: when the auto alignment is fooled (flat walls), use as is
    valid = np.ones((px, pw), bool)
else:
    out, valid = align(out, cv)
m = np.zeros((px, pw), np.float32)
for r in rects.split(";"):
    x0, y0, x1, y1 = [float(v) for v in r.split(",")]
    m[int(y0 * px):int(y1 * px), int(x0 * pw):int(x1 * pw)] = 1
# seamless (Poisson) cloning: inside the rectangles the edit's gradients, on their border the original's values —
# so the lake, shore and grass of the edit meet the original without steps
import scipy.sparse as sp
import scipy.sparse.linalg as spl
inner = (m > 0) & valid
inner[0, :] = inner[-1, :] = False; inner[:, 0] = inner[:, -1] = False
idx = -np.ones(inner.shape, np.int64); ys, xs = np.nonzero(inner); idx[ys, xs] = np.arange(len(ys))
N = len(ys)
rows, cols, vals = [], [], []
bvec = np.zeros((N, 3))
lap = 4 * out[ys, xs]
for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
    ny, nx = ys + dy, xs + dx
    lap -= out[ny, nx]
    nb = idx[ny, nx]
    isin = nb >= 0
    rows += list(np.arange(N)[isin]); cols += list(nb[isin]); vals += [-1.0] * int(isin.sum())
    bvec[~isin] += cv[ny[~isin], nx[~isin]]
rows += list(range(N)); cols += list(range(N)); vals += [4.0] * N
A = sp.csr_matrix((vals, (rows, cols)), shape=(N, N))
for c in range(3):
    sol = spl.cg(A, lap[:, c] + bvec[:, c], x0=out[ys, xs, c].astype(np.float64), rtol=1e-6, maxiter=3000)[0]
    out[ys, xs, c] = sol
m = ndimage.gaussian_filter(m * valid, 1.5)
x, y, inside, _ = project(dirs_all(), yaw, pitch, fov, px, pw)
w = np.where(inside, bilinear(m[..., None], x, y)[..., 0], 0)[..., None]
can = can * (1 - w) + bilinear(out, x, y) * w
Image.fromarray(np.clip(can, 0, 255).astype(np.uint8)).save(pout, quality=93)
