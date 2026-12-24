#!/usr/bin/env python3
"""Zone 10 (second artist; copy of z8/lowfix8.py): even out the blockout's light on the plain room surfaces after the Kontext material pass
(kview8 keeps the base's low frequencies, and the blockout walls carry vertical bands of tone, the ceiling its
triangle seams, the floor the hard dark slashes of lamp fringes and stands). The fine detail stays; only the
low-pass light is replaced by a smoother one inside each surface:
  walls   — blurred wide along the wall (x), narrow up and down: the wainscot line and the lamp pools stay;
  ceiling — wide blur (the glow round the lamp stays, the seams go);
  floor   — dark thin slashes (shadows narrower than DARKW px) lifted to their surroundings.
  lowfix8.py PANO.png GEO.npz OUT.png [FLOOR_Y CEIL_Y]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, geo, out = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
z = np.load(geo)
P = z["xyz"]; N = np.nan_to_num(z["normal"]); y = np.nan_to_num(P[..., 1], nan=-9)
fin = np.isfinite(z["rng"]) & (z["mesh"] > 0)
objs = np.zeros(fin.shape, bool)
for k in z.files:
    if k.startswith("o_"):
        objs |= z[k]
objs = nd.binary_dilation(objs, iterations=3) | z["glass"]
fy = float(sys.argv[4]) if len(sys.argv) > 4 else np.percentile(y[fin], 1)
cy = float(sys.argv[5]) if len(sys.argv) > 5 else np.percentile(y[fin], 99)
ny = np.abs(N[..., 1])
wall = fin & ~objs & (ny < 0.3) & (y > fy + 0.03) & (y < cy - 0.03)
ceil = fin & ~objs & (y > cy - 0.03)
floor = fin & ~objs & (y < fy + 0.08) & (ny > 0.8)
PAD = 256
wp = lambda a: np.concatenate([a[:, -PAD:], a, a[:, :PAD]], 1)
un = lambda a: a[:, PAD:-PAD]


def mblur(a, m, s):
    a = wp(a); m = wp(m.astype(np.float32))
    return un(nd.gaussian_filter(a * m, s) / np.maximum(nd.gaussian_filter(m, s), 1e-4))


out_a = A.copy()
FLOOR_SIG = float(__import__("os").environ.get("FLOOR_SIG", 0))   # >0: the floor light itself is evened (no sun
#   patches through a window in the evening: the curtain is drawn), the wide glow of the lamps stays
jobs = [(wall, (16, 16), (16, 300)), (ceil, (3, 3), (70, 70))]
if FLOOR_SIG:
    M = z["mesh"]                                   # per floor mesh (carpet, boards): no mixing across them
    for i in np.unique(M[floor]):
        m = floor & (M == i)
        if m.sum() > 2000:
            jobs.append((m, (5, 5), (FLOOR_SIG, FLOOR_SIG)))
for m, s_lo, s_hi in jobs:
    for c in range(3):
        ch = A[..., c] + 1
        lo = mblur(ch, m, s_lo); hi = mblur(ch, m, s_hi)
        k = np.clip(hi / np.maximum(lo, 1), 0.5, 2.0)
        out_a[..., c][m] = (A[..., c] * k)[m]
# floor: thin dark slashes (fringe and stand shadows of the blockout) — a closing removes what is narrower than 15 px
L = out_a.mean(-1) + 1
lf = np.where(floor, L, 0)
cl = nd.grey_closing(lf, size=(15, 15))
gain = np.clip(cl / np.maximum(lf, 1), 1, 3)
gain = np.where(floor & (gain > 1.12), gain, 1.0)
gain = nd.gaussian_filter(gain, 2)
out_a[floor] *= gain[floor][:, None]
rng = np.random.default_rng(8)
gr = nd.gaussian_filter(rng.normal(0, 1, A.shape[:2]), 1.2) * 3.0 + nd.gaussian_filter(rng.normal(0, 1, A.shape[:2]), 6) * 6.0
out_a[ceil] += gr[ceil][:, None]   # plaster: fine grain and soft unevenness
# feather the edits into the untouched pixels
Image.fromarray(np.clip(out_a, 0, 255).astype(np.uint8)).save(out)
print("walls", wall.sum(), "ceil", ceil.sum(), "floor", floor.sum(), "fy %.2f cy %.2f" % (fy, cy))
