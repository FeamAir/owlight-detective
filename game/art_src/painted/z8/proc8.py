#!/usr/bin/env python3
"""Zone 8 (first artist), VP-MUS-1: the salon's floor and ceiling as one consistent surface each, in world
coordinates on the blockout's own meshes (the Kontext views each invented their own parquet and carpet, which
cross where the views meet):
  carpet (the big floor mesh) — warm brick-brown wool, a lattice of small lozenges, a medallion, a dark border band;
  parquet round it — oak herringbone;
  ceiling — dark stained boards along x.
Light: the blockout's own luminance on each surface, its thin hard shadows (lamp fringes, stands) closed away,
then blurred; the mean tone of each surface is the painted panorama's.
  proc8.py PANO.png BLOCKOUT.jpg GEO.npz OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, blk, geo, out = sys.argv[1:5]
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
B = np.asarray(Image.open(blk).convert("RGB"), np.float32)
z = np.load(geo); M = z["mesh"]; P = np.nan_to_num(z["xyz"]); y = P[..., 1]; X = P[..., 0]; Z = P[..., 2]
fin = np.isfinite(z["rng"]) & (M > 0)
objs = np.zeros(fin.shape, bool)
for k in z.files:
    if k.startswith("o_"):
        objs |= z[k]
H, W = M.shape
rng = np.random.default_rng(81)
# the depth pass comes from cube faces: its positions step a little at the face edges, which a board pattern shows
#   as creases. On the plane surfaces (floor, carpet, ceiling) the world position is taken from the ray instead.
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__file__), "..", "..", "..", "tools"))
import pano_geom as pg  # noqa: E402
VPN = __import__("os").environ.get("VP", "VP-MUS-1")
from pathlib import Path  # noqa: E402
_g = pg.load(VPN, 256, "house", Path(__file__).resolve().parents[4] / "builds" / "qa_pass" / "house")
D = pg.world_from_local(pg.local_dirs(W), float(_g.heading))
EYE = np.array(_g.eye, np.float64)


def on_plane(py):
    t = (py - EYE[1]) / np.where(np.abs(D[..., 1]) < 1e-4, 1e-4, D[..., 1])
    return EYE[0] + t * D[..., 0], EYE[2] + t * D[..., 2]
fy = np.percentile(y[fin], 1); cy = np.percentile(y[fin], 99)
inroom = (X > -14.8) & (X < -9.7) & (Z > -89.8) & (Z < -84.0)
carpet = fin & ~objs & np.isin(M, [8765]) & inroom
border = fin & ~objs & np.isin(M, [8766, 8767, 8768, 8769]) & inroom
parq = fin & ~objs & np.isin(M, [8614]) & inroom
ceil = fin & ~objs & (y > cy - 0.03) & inroom
# footprint (m per pixel) from the world positions
fx = np.hypot(np.gradient(X, axis=1), np.gradient(Z, axis=1)); fz = np.hypot(np.gradient(X, axis=0), np.gradient(Z, axis=0))
foot = np.clip(np.maximum(fx, fz), 1e-4, 0.05)
NZ = nd.gaussian_filter(rng.normal(0, 1, (1024, 1024)).astype(np.float32), 1.0, mode="wrap"); NZ /= NZ.std()
NS = nd.gaussian_filter(rng.normal(0, 1, (512, 512)).astype(np.float32), 4.0, mode="wrap"); NS /= NS.std()


def tex(T, u, v, s):
    return nd.map_coordinates(T, [(v * s) % T.shape[0], (u * s) % T.shape[1]], order=1, mode="grid-wrap")


def smooth_fade(f0):
    return np.clip(1 - (foot - f0) / (f0 * 2), 0, 1)


O = A.copy()


def light_of(m, close=61, blur=8):
    L = B.mean(-1)
    Lm = np.where(m, L, np.nan)
    fill = np.nanmedian(Lm[m])
    Lc = np.where(m, L, fill)
    Lc = nd.grey_closing(Lc, size=(close, close))                    # the thin dark slashes go
    Lc = nd.gaussian_filter(Lc, blur)
    return Lc / np.mean(Lc[m])


def put(m, alb, gain=1.0, close=61, blur=8):
    """alb carries its own hue; its mean luminance is the painted surface's (× gain)."""
    lum = A[m].mean() * gain
    am = alb[m].mean()
    new = alb * (lum / am) * light_of(m, close, blur)[..., None]
    w = nd.gaussian_filter(m.astype(np.float32), 0.8)[..., None]
    w = np.where(m[..., None], np.maximum(w, 0.97), w)
    O[:] = O * (1 - w) + new * w


X0, Z0 = X.copy(), Z.copy()
fy_c = float(np.median(y[carpet])); fy_p = float(np.median(y[parq])); cy_c = float(np.median(y[ceil]))
xc, zc = on_plane(fy_c); X = np.where(carpet | border, xc, X); Z = np.where(carpet | border, zc, Z)
xp, zp = on_plane(fy_p); X = np.where(parq, xp, X); Z = np.where(parq, zp, Z)
xk, zk = on_plane(cy_c); X = np.where(ceil, xk, X); Z = np.where(ceil, zk, Z)
fx = np.hypot(np.gradient(X, axis=1), np.gradient(Z, axis=1)); fz = np.hypot(np.gradient(X, axis=0), np.gradient(Z, axis=0))
foot = np.clip(np.maximum(fx, fz), 1e-4, 0.05)
# carpet: centred on its own rectangle
cx, cz = (-14.18 - 10.32) / 2, (-89.08 - 84.92) / 2
u = X - cx; v = Z - cz
lat = np.abs(((u + v) / 0.30) % 1 - 0.5) + np.abs(((u - v) / 0.30) % 1 - 0.5)       # lozenge lattice
lz = np.clip((0.5 - lat) / 0.08, 0, 1) * smooth_fade(0.006) * 0.4
rr = np.hypot(u / 1.1, v / 1.25)
med = np.clip((0.35 - np.abs(rr - 0.55)) / 0.06, 0, 1) * 0.6 + np.clip((0.3 - rr) / 0.06, 0, 1)
band = np.minimum(np.minimum(u + 1.93, 1.93 - u), np.minimum(v + 2.08, 2.08 - v))   # distance to the carpet's edge
bd = (band < 0.32).astype(np.float32) * 0.8 + ((np.abs(band - 0.16) < 0.03)).astype(np.float32) * 0.6
wool = 1 + 0.10 * tex(NZ, u, v, 300) * smooth_fade(0.003) + 0.06 * tex(NS, u, v, 30)
base = np.array([1.0, 0.45, 0.30]); dark = np.array([0.45, 0.17, 0.12]); gold = np.array([0.95, 0.62, 0.36])
alb = base * np.ones((H, W, 1))
alb = alb * (1 - 0.35 * lz[..., None]) + dark * 0.35 * lz[..., None]
alb = alb * (1 - np.clip(med, 0, 1)[..., None] * 0.3) + gold * 0.3 * np.clip(med, 0, 1)[..., None]
alb = alb * (1 - np.clip(bd, 0, 1)[..., None]) + dark * np.clip(bd, 0, 1)[..., None]
alb *= wool[..., None]
put(carpet, alb, 0.85, 121, 10)
put(border, (dark * 0.9 * (1 + 0.08 * tex(NS, X, Z, 40))[..., None]) * np.ones((H, W, 1)))
# parquet: herringbone, blocks 0.36 × 0.09 m
q = 0.09; Lb = 0.36
a = (X + Z) / np.sqrt(2); b = (X - Z) / np.sqrt(2)
col_i = np.floor(a / Lb)
off = np.where(col_i % 2 == 0, b, b + q / 2)
row = np.floor(off / q)
along = (a / Lb) % 1; across = (off / q) % 1
alt = (col_i % 2 == 0)
gr = tex(NZ, np.where(alt, a * 3, off * 3), np.where(alt, off * 40, a * 40), 20) * smooth_fade(0.004)
tone = 1 + 0.10 * np.sin(row * 12.9898 + col_i * 78.233) * 1.0
joint = np.clip(1 - np.minimum(np.minimum(along, 1 - along) * Lb, np.minimum(across, 1 - across) * q) / np.maximum(foot, 0.003), 0, 1)
lp = tone * (1 + 0.07 * gr) * (1 - 0.35 * joint * np.clip(0.004 / foot, 0.3, 1))
put(parq, np.array([1.0, 0.66, 0.42]) * lp[..., None], 0.9)
# ceiling: dark stained boards along x, 0.12 m
bw = 0.12; rowc = np.floor(Z / bw); frc = (Z / bw) % 1
gc = tex(NZ, X * 2, rowc * 7.3 + frc * 3, 25) * smooth_fade(0.004)
tc = 1 + 0.07 * np.sin(rowc * 3.7) + 0.05 * np.sin(rowc * 11.1)
jc = np.clip(1 - np.minimum(frc, 1 - frc) * bw / np.maximum(foot, 0.003), 0, 1)
lc = tc * (1 + 0.06 * gc) * (1 - 0.4 * jc * np.clip(0.004 / foot, 0.3, 1))
put(ceil, np.array([1.0, 0.62, 0.40]) * lc[..., None], 0.55, 61, 40)
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("carpet", carpet.sum(), "border", border.sum(), "parquet", parq.sum(), "ceiling", ceil.sum())
