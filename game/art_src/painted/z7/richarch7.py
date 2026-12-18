#!/usr/bin/env python3
"""Zone 7 (first artist): the attic archive (VP-ARCH-1) as a «rich blockout» — real materials mapped in world
coordinates on the blockout's own surfaces, lit by the blockout's own light (its luminance, blurred against the
roof's moiré), so nothing moves and nothing is invented:
  floor  — worn pine boards (a Kontext close view of this floor, texprep7.py), boards along x;
  roof   — the same boards, darker and greyer (the inner faces of the truncated pyramid, boards along the eaves);
  timber — rafters, purlins, the tie beams: dark wood (the board texture small, along the member);
  knee walls — lime plaster; chimneys — brick (procedural courses, the blockout's red);
  the dust shaft and the skylight glass keep the blockout (added back as light).
Objects with an obj_id other than attic_roof keep the blockout (painted next, objfix7.py).
  richarch7.py BLOCKOUT.jpg GEO.npz TEX_FLOOR.png TEX_PLASTER.png OUT.png"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__file__), "..", "z5p"))
from rich5 import tileable, tex_sample  # noqa: E402

blk, geo, tf, tp, out = sys.argv[1:6]
B = np.asarray(Image.open(blk).convert("RGB"), np.float32)
H, W = B.shape[:2]
z = np.load(geo)
M = z["mesh"]; P = np.nan_to_num(z["xyz"]); N = np.nan_to_num(z["normal"])
fin = np.isfinite(z["rng"]) & (M > 0)
objs = np.zeros((H, W), bool)
for k in z.files:
    if k.startswith("o_") and k != "o_attic_roof":
        objs |= z[k]
L0 = B.mean(-1)
L = nd.gaussian_filter(L0, 1.0)
ids, cnt = np.unique(M, return_counts=True)
redids = [i for i, c in zip(ids, cnt) if c > 1000 and i > 0 and (lambda col: col[0] > col[1] + 20)(B[M == i].mean(0))]
red = np.isin(M, redids) & ~objs
y = P[..., 1]
ny = np.abs(N[..., 1])
shaft = M == 7162
glass = M == 1209
roof = z["o_attic_roof"]
floor = fin & (ny > 0.85) & (y < 7.75) & ~objs
bigv = np.isin(M, [i for i, c in zip(*np.unique(M, return_counts=True)) if c > 8000])
knee = fin & (ny < 0.3) & (y < 9.62) & (y > 7.55) & ~objs & ~red & bigv & ~shaft & ~roof   # the knee walls run up to 9.58
timber = fin & ~roof & ~floor & ~knee & ~objs & ~red & ~shaft & ~glass & (y > 9.05)
shelf = fin & ~roof & ~floor & ~knee & ~objs & ~red & (y > 7.55) & (y <= 9.05) & ~bigv
chim = red
TF = tileable(np.asarray(Image.open(tf).convert("RGB"), np.float32))
TPL = np.asarray(Image.open(__import__("os").environ.get("PLANK", "plank.png")).convert("RGB"), np.float32)  # plank7.py
TP = tileable(np.asarray(Image.open(tp).convert("RGB"), np.float32))
res = B.copy()


def shade(m, blur=0):
    l = nd.gaussian_filter(L0, blur) if blur else L
    ref = np.median(l[m])
    return np.clip(l / max(ref, 1), 0.12, 2.2)[..., None], ref


def put(m, val, f=0.7):
    global res
    mm = nd.gaussian_filter(m.astype(np.float32), f)[..., None]
    res = res * (1 - mm) + val * mm


def norm(t, m, chroma=0.6):
    """texture → a multiplier around 1 per channel (its own colour mostly taken out, the target colour is given)"""
    mu = np.maximum(t[m].mean(0), 1)
    t = t / mu
    g = t.mean(-1, keepdims=True)
    return g + (t - g) * chroma


# floor: boards along x, 0.75 m a tile (≈ 3.5 boards)
# boards 0.2 m wide along x, butt joints every 1.8–4 m; each board its own strip of the texture and its own tone
BW = 0.2
row = np.floor(P[..., 2] / BW)
fr = P[..., 2] / BW - row
ri = row.astype(np.int64) % 997
rr = np.random.default_rng(5)
voff, uoff, tone, blen = rr.random(997), rr.random(997) * 9, rr.normal(1, 0.07, 997), 1.8 + rr.random(997) * 2.2
xs = P[..., 0] + uoff[ri]
seg = np.floor(xs / blen[ri])
segf = xs / blen[ri] - seg
t = tex_sample(TPL, xs / 1.6, (ri % 2) * 0.5 + 0.04 + fr * 0.42)   # one straight board of the strip per floor board
t = t * (tone[ri] * (1 + 0.05 * np.sin(seg * 12.9898)))[..., None]
gap = (fr < 0.035) | (fr > 0.985) | (segf < 0.004)
gm = nd.gaussian_filter(gap.astype(np.float32), 0.8)[..., None]
t = t * (1 - 0.2 * gm)
s, ref = shade(floor)
put(floor, norm(t, floor) * s * np.array([108, 88, 70], np.float32))
# roof: boards along the eave — N/S slopes: u = x, v = y; E/W slopes: u = z, v = y; the flat top: x, z
nx, nz = np.abs(N[..., 0]), np.abs(N[..., 2])
top = roof & (ny > 0.97)
ns = roof & ~top & (nz >= nx)
ew = roof & ~top & (nx > nz)
u = np.where(ns | top, P[..., 0], P[..., 2])
v = np.where(top, P[..., 2], P[..., 1] * 1.4)
t = tex_sample(TF, u / 0.9, v / 0.9)
g = t.mean(-1, keepdims=True)
t = t * 0.75 + g * 0.25                                  # older, greyer than the floor
s, ref = shade(roof, 2.5)
put(roof, norm(t, roof) * s * np.array([92, 74, 58], np.float32), 1.0)
# timber: dark wood along the member (triplanar: the axis the member runs along is the one its normal is not)
uu = np.where(nx > nz, P[..., 2], P[..., 0]) / 0.5
vv = P[..., 1] / 0.12
t = tex_sample(TF, uu, vv)
s, ref = shade(timber)
put(timber, norm(t, timber) * s * np.array([58, 46, 36], np.float32))
# knee walls: lime plaster, the dado darker
uu = np.where(nx > nz, P[..., 2], P[..., 0]) / 1.6
rngp = np.random.default_rng(11)
TPp = np.stack([nd.gaussian_filter(rngp.normal(0, 1, (512, 512)), sg, mode="wrap") for sg in (1.0, 6.0, 24.0)], 0)
TPp = 1 + 0.035 * TPp[0] / TPp[0].std() + 0.05 * TPp[1] / TPp[1].std() + 0.06 * TPp[2] / TPp[2].std()
t = tex_sample(np.repeat(TPp[..., None], 3, -1) * 160, uu, P[..., 1] / 1.6)
s, ref = shade(knee, 30)
s = np.clip(s, 0.5, 1.25)
dado = np.clip((7.95 - y) / 0.2 + 0.5, 0, 1)[..., None]
val = norm(t, knee) * s * np.array([172, 166, 152], np.float32) * (1 - 0.14 * dado)
put(knee, val)
# chimneys: brick courses 0.075 m, bricks 0.24 m, half-bond, mortar 0.012
uu = np.where(nx > nz, P[..., 2], P[..., 0]); vv = P[..., 1]
row = np.floor(vv / 0.075)
uo = uu + (row % 2) * 0.12
mort = (np.mod(vv, 0.075) < 0.011) | (np.mod(uo, 0.24) < 0.011)
rng = np.random.default_rng(7)
tone = rng.normal(1.0, 0.09, 4096)
bid = (np.floor(uo / 0.24).astype(np.int64) * 7919 + row.astype(np.int64) * 104729) % 4096
brick = np.array([150, 72, 52], np.float32) * tone[bid][..., None]
val = np.where(mort[..., None], np.array([150, 140, 128], np.float32), brick)
n = nd.gaussian_filter(rng.normal(0, 1, (H, W)), 1.0)
val = val * (1 + 0.06 * n[..., None])
s, ref = shade(chim)
put(chim, val * s * 0.8)
# the shelves of folders: the blockout's boxes, a little paper grain and edge dark (painted again by Kontext)
n = nd.gaussian_filter(rng.normal(0, 1, (H, W)), 0.8)
put(shelf, B * (1 + 0.08 * n[..., None]) * np.array([1.02, 1.0, 0.96], np.float32), 0.5)
# the shaft and the glass: the blockout's light added back over the new surfaces
for m in (shaft, glass):
    put(m, B)
# far surfaces: a little blur by distance (the textures alias past ~6 m)
r = np.nan_to_num(z["rng"], nan=0.0)
bl = np.stack([nd.gaussian_filter(res[..., k], 1.6) for k in range(3)], -1)
a = np.clip((r - 5.0) / 6.0, 0, 1)[..., None] * (~objs)[..., None]
res = res * (1 - a) + bl * a
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(out)
print("red ids", redids); print("floor", floor.sum(), "roof", roof.sum(), "timber", timber.sum(), "knee", knee.sum(), "chim", chim.sum())
