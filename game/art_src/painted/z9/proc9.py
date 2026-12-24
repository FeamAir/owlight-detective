#!/usr/bin/env python3
"""Zone 9 (first artist): the room surfaces of the two new panoramas painted in world coordinates on the blockout's
own planes (walls, dado, floor, rug, ceiling), so that every view of the panorama shows one and the same wall —
the Kontext views each invent their own paper, boards and rug, which ghost where the views meet.
  proc9.py nurs|boud BASE.png BLOCKOUT.png GEO.npz OUT.png
Surfaces: flat photographs made for this (tex/*.jpg, flux-pro, logged in docs/art/zone9-paint-log.md), laid in metres
on each plane — papers and parquet as seamless tiles cut at their own repeat, boards row by row with a random
offset (no visible repeat), each rug whole on its own rectangle.
Light: the blockout's own light on each surface (its pixels over the blockout's colour of that surface: the
lantern's warm pool, the lamps' pools), thin hard shadow lines closed away, blurred inside the surface; a soft
shade into the room's corners and along the floor and ceiling lines. Each pixel of a plane is found by the ray from
the eye (no depth steps)."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd

room, src, blk, geo, out = sys.argv[1:6]
HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[3] / "tools"))
import pano_geom as pg  # noqa: E402
TEX = HERE.parent / "tex"
WR = ("nearest", "wrap")                     # filters on the panorama: rows clamp, columns wrap round

A = np.asarray(Image.open(src).convert("RGB"), np.float32)
B = np.asarray(Image.open(blk).convert("RGB"), np.float32)
z = np.load(geo)
H, W = A.shape[:2]
N = np.nan_to_num(z["normal"]); P = z["xyz"]
fin = np.isfinite(z["rng"]) & (z["mesh"] > 0) & np.isfinite(P[..., 0])
objs = np.zeros((H, W), bool)
for k in z.files:
    if k.startswith("o_"):
        objs |= z[k]
objs |= z["glass"]
VP = {"nurs": "VP-NURS-1", "boud": "VP-BOUD-1"}[room]
g = pg.load(VP, 256, "house", HERE.parents[4] / "builds" / "qa_pass" / "house")
D = pg.world_from_local(pg.local_dirs(W), float(g.heading)).astype(np.float64)
E = np.array(g.eye, np.float64)
FL = 4.075                                   # the floor and the planes as the pass measures them
if room == "nurs":
    X0, X1, Z0, Z1, CEIL, DADO = 4.62, 14.62, -77.885, -72.38, 7.49, 0.95
    RUG = (9.75 - 2.3, 9.75 + 2.3, -75.2 - 1.4, -75.2 + 1.4)
else:
    X0, X1, Z0, Z1, CEIL, DADO = 9.38, 16.62, -71.62, -65.12, 7.24, 0.9
    RUG = (12.8 - 2.1, 12.8 + 2.1, -68.6 - 1.6, -68.6 + 1.6)


def hit(axis, val):
    t = (val - E[axis]) / np.where(np.abs(D[..., axis]) < 1e-5, 1e-5, D[..., axis])
    return t, E[None, None, :] + t[..., None] * D


Pw = np.nan_to_num(P)
y = Pw[..., 1]
ny = np.abs(N[..., 1])
# the room's own plane meshes (walls, dado, rail, floor, ceiling): their pixels lie on the planes; casings, sills
#   and what is seen through a doorway do not, and are re-toned from the blockout instead (STUFF below)
M = z["mesh"]
dpl = np.nanmin(np.stack([np.abs(Pw[..., 0] - X0), np.abs(Pw[..., 0] - X1), np.abs(Pw[..., 2] - Z0), np.abs(Pw[..., 2] - Z1),
                          np.abs(Pw[..., 1] - CEIL), np.abs(Pw[..., 1] - FL)], -1), -1)
plane_mesh = np.zeros(M.max() + 1, bool)
for i in np.unique(M[fin & ~objs]):
    sel = (M == i) & fin & ~objs
    plane_mesh[i] = np.median(dpl[sel]) < 0.0125
onplane = plane_mesh[M] & fin
free = onplane & ~nd.binary_dilation(np.pad(objs, ((0, 0), (4, 4)), mode="wrap"), iterations=2)[:, 4:-4]
STUFF = fin & ~objs & ~onplane
# by the plane each pixel lies on (the pass's normals are blank at grazing angles, where depth steps fast)
floor = free & (np.abs(y - FL) < 0.06)
ceil = free & (np.abs(y - CEIL) < 0.08)
walls = {}
for name, ax, val in (("w_x0", 0, X0), ("w_x1", 0, X1), ("w_z0", 2, Z0), ("w_z1", 2, Z1)):
    t, Q = hit(ax, val)
    near = np.abs(Pw[..., ax] - val) < 0.06
    walls[name] = (free & near & ~floor & ~ceil & (t > 0), Q, t)
tf, Qf = hit(1, FL)
tc, Qc = hit(1, CEIL)
# BEHIND=obj: that object's pixels painted as the floor or wall behind it (its ray to the first room plane), for
#   halo9/behind use where a close view replaces a rough blockout lump by smaller things; their light is borrowed
#   from the room round them (LBAD: the blockout's own light there is the lump's)
LBAD = np.zeros((H, W), bool)
_bh = __import__("os").environ.get("BEHIND")
if _bh:
    bm = np.zeros((H, W), bool)
    for o in _bh.split(","):
        bm |= z["o_" + o]
    LBAD = bm
    inroom = lambda Q: (Q[..., 0] > X0 - 0.01) & (Q[..., 0] < X1 + 0.01) & (Q[..., 2] > Z0 - 0.01) & (Q[..., 2] < Z1 + 0.01)
    fhit = bm & (tf > 0) & inroom(Qf)
    floor |= fhit
    best = np.full((H, W), np.inf)
    for name, (m, Q, t) in walls.items():
        ok = bm & ~fhit & (t > 0) & inroom(Q) & (Q[..., 1] > FL) & (Q[..., 1] < CEIL) & (t < best)
        best[ok] = t[ok]
    for name, (m, Q, t) in walls.items():
        sel = bm & ~fhit & (t > 0) & (t == best)
        walls[name] = (m | sel, Q, t)
rug = floor & (Qf[..., 0] > RUG[0]) & (Qf[..., 0] < RUG[1]) & (Qf[..., 2] > RUG[2]) & (Qf[..., 2] < RUG[3])
dpp = np.radians(360.0 / W)


# ---------------------------------------------------------------- textures
def load(n, crop=None):
    a = np.asarray(Image.open(TEX / f"{n}.jpg").convert("RGB"), np.float32) / 255.0
    if crop:
        a = a[crop[1]:crop[3], crop[0]:crop[2]]
    return a


def seamless(a, P_, Q_, b=110):
    """A tile P_ × Q_ px cut from a (bigger) at its own repeat: over its first b px of each axis it cross-fades from
    what continues past the other end to itself, the lost contrast of the blend given back, so it wraps unseen."""
    def fade(t, n, axis):
        w = np.clip(np.arange(b) / b, 0, 1); w = w * w * (3 - 2 * w)
        sh = [1, 1, 1]; sh[axis] = b; w = w.reshape(sh)
        head = np.take(t, range(b), axis=axis); tail = np.take(t, range(n, n + b), axis=axis)
        mix = head * w + tail * (1 - w)
        mu = nd.gaussian_filter(mix, (8, 8, 0))
        mix = mu + (mix - mu) / np.sqrt(w * w + (1 - w) ** 2)
        t = t.copy()
        idx = [slice(None)] * 3; idx[axis] = slice(0, b); t[tuple(idx)] = mix
        idx[axis] = slice(0, n); return t[tuple(idx)]
    t = a[:Q_ + b, :P_ + b]
    return fade(fade(t, P_, 1), Q_, 0)


def mip(t, levels=7):
    """level L: the tile blurred to a footprint of 2^L px."""
    return [t] + [nd.gaussian_filter(t, (0.5 * 2 ** L, 0.5 * 2 ** L, 0), mode="wrap") for L in range(1, levels)]


def sample(T, u, v, fp, wrap=True):
    """T: list of ever more blurred tiles; u, v in tile px; fp: footprint in tile px → the blur level."""
    lv0 = np.log2(np.maximum(fp, 1.0))
    far = np.clip((lv0 - (len(T) - 1)) / 3.0, 0, 1)[..., None]      # past the last level: towards the tile's mean
    lv = np.clip(lv0, 0, len(T) - 1)
    lo = np.floor(lv).astype(int); fr = (lv - lo)[..., None]
    res = np.zeros(u.shape + (3,), np.float32)
    Hh, Ww = T[0].shape[:2]
    cu = u % Ww if wrap else u; cv = v % Hh if wrap else v
    for L in range(len(T)):
        m = (lo == L) | (lo + 1 == L)
        if not m.any():
            continue
        s = np.stack([nd.map_coordinates(T[L][..., k], [cv[m], cu[m]], order=1, mode="grid-wrap" if wrap else "nearest")
                      for k in range(3)], -1)
        wgt = np.where((lo[m] == L)[..., None], 1 - fr[m], fr[m])
        res[m] += s * wgt
    mean = T[-1].reshape(-1, 3).mean(0)
    return res * (1 - far) + mean * far


def recolour(t, alb, keep=1.0, flat=40.0):
    """The tile's own variation (× keep) round the given mean colour; its own uneven lighting (blur > flat px)
    divided out first, so the tiles do not show as a grid of lighter and darker squares."""
    if flat:
        lo = np.stack([nd.gaussian_filter(t[..., k], flat, mode="wrap") for k in range(3)], -1)
        t = t / np.maximum(lo, 1e-3) * lo.reshape(-1, 3).mean(0)
    mu = t.reshape(-1, 3).mean(0)
    return np.clip(alb * (1 + (t / mu - 1) * keep), 0, 2)


def hsh(i, k=1):
    return (np.sin(i * 12.9898 * k + 78.233 * k) * 43758.5453) % 1.0


ones = np.ones((H, W, 1), np.float32)
O = A.copy()
Lb = B.mean(-1)


def light(m, blk, close=41, blur=10):
    fill = np.median(Lb[m]) if m.any() else 1.0
    q = close
    Lc = nd.grey_closing(np.pad(np.where(m, Lb, fill), ((0, 0), (q, q)), mode="wrap"), size=(close, close))[:, q:-q]   # wraps in x
    r = np.clip(Lc / np.maximum(Lb, 1.0), 1.0, 4.0)
    mf = (m & ~LBAD).astype(np.float32)
    num = np.stack([nd.gaussian_filter(B[..., k] * r * mf, blur, mode=WR) for k in range(3)], -1)
    den = nd.gaussian_filter(mf, blur, mode=WR)[..., None]
    res = num / np.maximum(den, 1e-4)
    if LBAD.any():
        # where the borrowed pixels are far from any own one: a wide blur of the room round them
        num2 = np.stack([nd.gaussian_filter(B[..., k] * r * mf, 6 * blur, mode=WR) for k in range(3)], -1)
        den2 = nd.gaussian_filter(mf, 6 * blur, mode=WR)[..., None]
        a = np.clip(den / 0.3, 0, 1)
        res = res * a + num2 / np.maximum(den2, 1e-4) * (1 - a)
    return res / (np.asarray(blk, np.float32) * 255.0)


def put(m, alb, blk, close=41, blur=10, shade=None):
    if not m.any():
        return
    new = alb * light(m, blk, close, blur) * 255.0
    if shade is not None:
        new = new * shade[..., None]
    w = nd.gaussian_filter(m.astype(np.float32), 0.8, mode=WR)[..., None]
    w = np.where(m[..., None], 1.0, w)
    O[:] = O * (1 - w) + new * w


def hexc(h):
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (1, 3, 5)])


def corner(d, depth, width):
    return 1 - depth * np.exp(-np.maximum(d, 0) / width)


if room == "nurs":
    BK = {"paper": hexc("#5E6C78"), "dado": hexc("#6E5634"), "floor": hexc("#4E3E2E"), "ceil": hexc("#6A6A66"), "rug": hexc("#5A4A5A")}
    paper = mip(recolour(seamless(load("n_paper"), 821, 804), np.array([0.40, 0.46, 0.49]), 1.5)); PS = 821 / 0.55
    dado_t = recolour(load("n_dado", (0, 0, 1024, 528)), np.array([0.42, 0.32, 0.19]), 0.6); DS = 1024 / 1.4
    fl = np.rot90(load("n_floor")).copy(); fl = recolour(fl, np.array([0.30, 0.235, 0.18]), 0.5); FS = 1024 / 1.5
    rug_t = recolour(load("n_rug", (7, 13, 1434, 843)), np.array([0.37, 0.31, 0.33]), 0.9, 0)
    ceil_t = recolour(load("n_ceil", (40, 40, 984, 984)), np.array([0.43, 0.41, 0.37]), 0.8); CS = 944 / 2.4
    PLANK = 1024 / 10.0                       # px across one plank of n_floor
else:
    cr = hexc("#D8CCB2")
    BK = {"paper": cr, "dado": cr * 0.75, "floor": hexc("#4A3426"), "ceil": cr * 0.85, "rug": hexc("#5A4A44")}
    paper = mip(recolour(seamless(load("b_paper"), 771, 820), np.array([0.85, 0.79, 0.66]), 1.3)); PS = 771 / 0.70
    fl = recolour(seamless(load("b_floor"), 896, 896), np.array([0.29, 0.20, 0.14]), 0.6, 20); FS = 896 / 0.9
    rug_t = recolour(load("b_rug2", (3, 3, 1341, 1021)), np.array([0.36, 0.29, 0.26]), 1.0, 0)
    ceil_t = recolour(load("n_ceil", (40, 40, 984, 984)), np.array([0.73, 0.69, 0.60]), 0.45); CS = 944 / 2.4
# ---------------------------------------------------------------- walls
for name, (m, Q, t) in walls.items():
    ax = 2 if name.startswith("w_x") else 0
    u = Q[..., ax]; v = Q[..., 1] - FL
    fpm = np.abs(t) * dpp / np.maximum(np.abs(D[..., 0 if ax == 2 else 2]), 0.08)   # metres per px, grazing included
    lo_, hi_ = (Z0, Z1) if ax == 2 else (X0, X1)
    sh = (corner(v, 0.22, 0.25) * corner(CEIL - FL - v, 0.18, 0.3) * corner(u - lo_, 0.25, 0.35) * corner(hi_ - u, 0.25, 0.35))
    up = m & (v > DADO + 0.04)
    rail = m & (v <= DADO + 0.04) & (v > DADO - 0.03)
    low = m & (v <= DADO - 0.03)
    al = sample(paper, u * PS, -v * PS, fpm * PS)
    if room == "nurs":
        al = al * (1 + 0.06 * np.clip((v - 2.0) / 1.4, 0, 1))[..., None]     # sun-faded higher up
    put(up, al, BK["paper"], shade=sh)
    if room == "nurs":
        # boards: each board a random board of the photograph, shifted up or down
        bw = 1024 / 16.0
        col = np.floor(u * DS / bw); fr = (u * DS / bw) % 1
        sc = (np.floor(hsh(col) * 16) + fr) * bw
        sv = (hsh(col, 3) * 528 + (DADO - v) / DADO * 527) % 528
        al = sample(mip(dado_t), sc, sv, fpm * DS)
        put(low, al, BK["dado"], shade=sh)
        put(rail, np.array([0.40, 0.30, 0.18]) * ones, BK["dado"], shade=sh)
    else:
        # painted panels: a frame line round each 0.9 m panel
        pu = (u / 0.9) % 1; pv = v / DADO
        dd = np.minimum(np.minimum(pu, 1 - pu) * 0.9, np.minimum(pv - 0.15, 0.85 - pv) * DADO)
        edge = np.clip(1 - np.abs(dd - 0.06) / np.maximum(fpm * 1.2, 0.004), 0, 1)
        lit = np.clip(1 - np.abs(dd - 0.075) / np.maximum(fpm * 1.2, 0.004), 0, 1)
        al = np.array([0.66, 0.62, 0.55]) * (1 + 0.05 * (dd > 0.06) - 0.22 * edge + 0.08 * lit)[..., None]
        put(low, al, BK["dado"], shade=sh)
        put(rail, np.array([0.60, 0.55, 0.48]) * ones, BK["dado"], shade=sh)
# ---------------------------------------------------------------- floor
X = Qf[..., 0]; Zw = Qf[..., 2]; fpm = np.abs(tf) * dpp / np.maximum(np.abs(D[..., 1]), 0.08)
shf = (corner(X - X0, 0.30, 0.3) * corner(X1 - X, 0.30, 0.3) * corner(Zw - Z0, 0.30, 0.3) * corner(Z1 - Zw, 0.30, 0.3))
if room == "nurs":
    row = np.floor(Zw * FS / PLANK); fr = (Zw * FS / PLANK) % 1
    band = np.floor(hsh(row) * 10)
    al = sample(mip(fl), X * FS + hsh(row, 7) * 1024, (band + fr) * PLANK, fpm * FS)
    put(floor & ~rug, al, BK["floor"], shade=shf)
else:
    put(floor & ~rug, sample(mip(fl), X * FS, Zw * FS, fpm * FS), BK["floor"], shade=shf)
# the rug: the whole photograph on its rectangle (long side along x)
Hr, Wr = rug_t.shape[:2]
ru = (X - RUG[0]) / (RUG[1] - RUG[0]) * (Wr - 1); rv = (Zw - RUG[2]) / (RUG[3] - RUG[2]) * (Hr - 1)
al = sample(mip(rug_t), np.clip(ru, 0, Wr - 1), np.clip(rv, 0, Hr - 1), fpm * Wr / (RUG[1] - RUG[0]), wrap=False)
put(rug, al, BK["rug"], 61, 12, shade=shf)
# ---------------------------------------------------------------- ceiling
X = Qc[..., 0]; Zw = Qc[..., 2]; fpm = np.abs(tc) * dpp / np.maximum(np.abs(D[..., 1]), 0.08)
shc = (corner(X - X0, 0.2, 0.35) * corner(X1 - X, 0.2, 0.35) * corner(Zw - Z0, 0.2, 0.35) * corner(Z1 - Zw, 0.2, 0.35))
put(ceil, sample(mip(ceil_t), X * CS, Zw * CS, fpm * CS), BK["ceil"], 31, 30, shade=shc)
# casings, sills, frames, what is beyond a doorway: the blockout's own pixels with a fine grain and a warmer, less
#   flat colour (their shapes are exact; the objects keep what the base has)
gr = nd.gaussian_filter(np.random.default_rng(7).normal(0, 1, (H, W)).astype(np.float32), 0.8, mode=WR)
gr2 = nd.gaussian_filter(np.random.default_rng(8).normal(0, 1, (H, W)).astype(np.float32), 6.0, mode=WR)
st = B * (1 + 0.03 * gr / gr.std() + 0.025 * gr2 / gr2.std())[..., None] * np.array([1.02, 0.98, 0.94])
w = nd.gaussian_filter(STUFF.astype(np.float32), 0.7, mode=WR)[..., None]
w = np.where(STUFF[..., None], 1.0, w * (~onplane | ~free)[..., None])
O[:] = O * (1 - w) + st * w
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print(room, "floor", floor.sum(), "rug", rug.sum(), "ceil", ceil.sum(), {k: int(v[0].sum()) for k, v in walls.items()})
if __import__("os").environ.get("CLASSMAP"):
    cm = np.zeros((H, W, 3), np.uint8)
    cm[floor] = (90, 60, 30); cm[rug] = (150, 80, 120); cm[ceil] = (200, 200, 200)
    for k, (m, _, _) in walls.items():
        cm[m] = (60, 120, 160)
    cm[STUFF] = (255, 120, 0); cm[objs] = (255, 255, 0)
    Image.fromarray(cm).save(__import__("os").environ["CLASSMAP"])
