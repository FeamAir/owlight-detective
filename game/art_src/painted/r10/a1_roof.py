#!/usr/bin/env python3
"""Round 10 (artist): ALLEY-1 — the tower top gets the same steep slate pyramid with a spire as on PATH-1, PIER-1 and
GATE-1, instead of flat battlements (QA r7 Б3). The roof is cut from a Kontext picture of this tower (edit_A1r10/v1:
Kontext reframed the shot, so it is used only as a source) and put on by perspective: each of the two visible roof
faces is an affine map of its triangle (cornice corners + apex) onto the tower's wall-top corners and the apex on the
tower axis (towards the vertical vanishing point). The merlons above the wall top become sky first. No new AI.
  a1_roof.py KONTEXT_00.png PANO_IN PANO_OUT [DEBUG.jpg]"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vlib import back, bilinear, load, pushpull, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = 36, 66, 44, 800, 800
# target (this view): wall top under the merlons — left, front and right corner; vanishing point of the verticals
L, F, R = np.array([306., 478.]), np.array([452., 338.]), np.array([644., 446.])
V = np.array([324., -477.])
RISE = 0.75                                  # roof height in the view, × span L–R (steep pyramid seen from below)
# source (Kontext 00.png resized to 768×1024): wall top under the cornice, apex
Ls, Fs, Rs, As = np.array([145., 600.]), np.array([365., 470.]), np.array([660., 590.]), np.array([392., 160.])

C = (L + R) / 2
u = (V - C) / np.linalg.norm(V - C)
A = C + u * RISE * np.linalg.norm(R - L)


def affine(src, dst):
    """2×3 matrix M with dst = M @ [x, y, 1] for three point pairs."""
    S = np.c_[np.array(src), np.ones(3)]
    return np.linalg.solve(S, np.array(dst)).T


src = np.asarray(Image.open(sys.argv[1]).convert("RGB").resize((768, 1024), Image.LANCZOS), np.float32)
sr, sg, sb = src[..., 0], src[..., 1], src[..., 2]
sky_s = (sb - sr > 12) & (sb > 120)
spoly = Image.new("L", (768, 1024), 0)
ImageDraw.Draw(spoly).polygon([(95, 590), (378, 150), (376, 28), (410, 28), (408, 150), (706, 566), (692, 596),
                               tuple(Fs + [0, 4]), (120, 606)], fill=1)       # roof, cornice and spire only
cloud_s = (src.mean(-1) > 160) & (src.max(-1) - src.min(-1) < 50)
alpha_s = (np.asarray(spoly, bool) & ~sky_s & ~cloud_s).astype(np.float32)
alpha_s = ndimage.binary_opening(alpha_s > 0, iterations=1).astype(np.float32)
alpha_s = ndimage.gaussian_filter(alpha_s, 0.8)

pano = load(sys.argv[2])
v = view(pano, YAW, PITCH, FOV, PW, PX)
# 1) merlons → sky: everything above the wall-top polyline over the tower
yy, xx = np.mgrid[0:PX, 0:PW].astype(np.float32)
pm = Image.new("L", (PW, PX), 0)
ImageDraw.Draw(pm).polygon([tuple(L + [-14, 4]), tuple(L + [-14, -90]), tuple(F + [0, -90]),
                            tuple(R + [14, -90]), tuple(R + [14, 4]), tuple(F + [0, 4])], fill=1)
merl = np.asarray(pm, bool)
r, g, b = v[..., 0], v[..., 1], v[..., 2]
skyv = (b - r > 8) & ~merl
filled = pushpull(v, ndimage.binary_erosion(skyv, iterations=2).astype(np.float32))
filled = ndimage.gaussian_filter(filled, (2, 2, 0))
w0 = ndimage.gaussian_filter(merl.astype(np.float32), 1.0)[..., None]
v1 = v * (1 - w0) + filled * w0
# 2) the roof: two faces, each an affine map (target → source for sampling)
DROP = np.array([0., 7.])                       # the cornice sits a little over the wall top (no sky line under it)
M1 = affine([L + DROP, F + DROP, A], [Ls, Fs, As])
M2 = affine([F + DROP, R + DROP, A], [Fs, Rs, As])
side = (A[0] - F[0]) * (yy - F[1]) - (A[1] - F[1]) * (xx - F[0])   # <0 left of the hip line F→A
P = np.stack([xx, yy, np.ones_like(xx)], -1)
s1 = P @ M1.T; s2 = P @ M2.T
S = np.where((side < 0)[..., None], s1, s2)
sx = np.clip(S[..., 0], 0, 767); sy = np.clip(S[..., 1], 0, 1023)
inside = (S[..., 0] >= 0) & (S[..., 0] <= 767) & (S[..., 1] >= 0) & (S[..., 1] <= 1023)
roof = bilinear(src, sx, sy)
al = bilinear(alpha_s[..., None], sx, sy)[..., 0] * inside
# keep the roof only above the wall top (the source's walls below the cornice are not wanted)
low = Image.new("L", (PW, PX), 0)
ImageDraw.Draw(low).polygon([tuple(L + [-40, 26]), tuple(F + [0, 22]), tuple(R + [40, 26]), (PW, PX), (0, PX)], fill=1)
al *= ~np.asarray(low, bool)
# match the roof's light to this panorama (warm low sun): a little warmer and darker than the Kontext roof
roof = roof * np.array([1.02, 0.98, 0.92])
out = v1 * (1 - al[..., None]) + roof * al[..., None]
m = np.maximum(merl.astype(np.float32), al)
res = back(pano, out, m, YAW, PITCH, FOV, PW, PX, feather=0.8)
save(res, sys.argv[3])
if len(sys.argv) > 4:
    save(np.concatenate([v, out], 1), sys.argv[4])
print("apex", A.round(1))
