#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-ARCH-1, QA zone7-paint-r1 С-3: the attic floor drawn again, whole, procedurally —
straight boards along world x (0.2 m, butt joints), wood grain from a stretched noise, supersampled 4× and softened
by the pixel's footprint on the floor (the old texture aliased into arcs and rings round the nadir). The light is the
blockout's own (its floor luminance), with the thin light streaks taken out (grey opening, only where a bright patch
is mostly a streak — the sun pools stay), at the painted floor's tone.
  floor7b.py PAINT.png BLOCKOUT.jpg GEO.npz OUT.png"""
import math
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

paint, blk, geo, out = sys.argv[1:5]
A = np.asarray(Image.open(paint).convert("RGB"), np.float32)
B = np.asarray(Image.open(blk).convert("RGB"), np.float32)
H, W = A.shape[:2]
z = np.load(geo)
P = z["xyz"]; N = z["normal"]
objs = np.zeros((H, W), bool)
for k in z.files:
    if k.startswith("o_") and k != "o_attic_roof":
        objs |= z[k]
y = P[..., 1]
# the floor by its height, not by the normal (the normal from the depth pass breaks along depth steps: those pixels
# would keep the old paint, dotted arcs round the nadir)
floor = np.isfinite(y) & (np.abs(y - 7.611) < 0.04) & ~objs
floor = nd.binary_closing(floor, iterations=2) & ~objs
EYE = np.array([0.0, 9.1, -77.0]); HEAD = 32.0; FY = float(np.nanmedian(y[floor]))

def floor_xz(dx, dy):
    """World x, z where the ray of pixel (col + dx, row + dy) meets the floor plane."""
    u = (np.arange(W) + 0.5 + dx) / W; v = (np.arange(H)[:, None] + 0.5 + dy) / H
    yaw = (u[None, :] - 0.5) * 2 * math.pi + math.radians(HEAD); pit = (0.5 - v) * math.pi
    d = np.stack(np.broadcast_arrays(np.sin(yaw) * np.cos(pit), np.sin(pit), -np.cos(yaw) * np.cos(pit)), -1)
    t = (FY - EYE[1]) / np.minimum(d[..., 1], -1e-4)
    return EYE[0] + t * d[..., 0], EYE[2] + t * d[..., 2]

rows = np.nonzero(floor.any(1))[0]; r0, r1 = rows.min(), rows.max() + 1
rr = np.random.default_rng(23)
T = rr.normal(0, 1, (1024, 4096)).astype(np.float32)
GR = [nd.gaussian_filter(T, (0.7, 10), mode="wrap"), nd.gaussian_filter(T, (2.0, 30), mode="wrap")]   # fine, soft grain
GR = [g / g.std() for g in GR]
KN = nd.gaussian_filter(rr.normal(0, 1, (1024, 4096)).astype(np.float32), (6, 24), mode="wrap"); KN /= KN.std()
BW = 0.2
MO = nd.gaussian_filter(rr.normal(0, 1, (512, 512)).astype(np.float32), 3, mode="wrap"); MO /= MO.std()
tone = rr.normal(1.0, 0.05, 4001); hue = rr.normal(0.0, 0.015, 4001)
blen = 1.8 + rr.random(4001) * 2.4; uoff = rr.random(4001) * 7

def albedo(x, zz, foot):
    row = np.floor(zz / BW); fr = zz / BW - row; ri = row.astype(np.int64) % 4001
    xs = x + uoff[ri]; seg = np.floor(xs / blen[ri]); segf = xs / blen[ri] - seg
    si = (ri * 7 + seg.astype(np.int64) * 13) % 4001
    gi = (ri * 41 % 1024) + fr * 60.0; gj = xs * 90.0 + si * 97.0
    fine = nd.map_coordinates(GR[0], [gi % 1024, gj % 4096], order=1, mode="grid-wrap")
    soft = nd.map_coordinates(GR[1], [gi % 1024, gj % 4096], order=1, mode="grid-wrap")
    kn = nd.map_coordinates(KN, [(gi * 0.5) % 1024, (gj * 0.3) % 4096], order=1, mode="grid-wrap")
    # footprint (m per px): fine grain (period ~3 mm across) fades out before it can alias
    kf = np.clip(1.0 - (foot - 0.002) / 0.004, 0, 1); ks = np.clip(1.0 - (foot - 0.008) / 0.02, 0, 1)
    lum = tone[si] * (1 + 0.08 * fine * kf + 0.045 * soft * ks + 0.03 * kn)
    lum = lum * (1 - 0.10 * np.clip(fine - 1.6, 0, 1.5) * kf)              # darker late-wood lines here and there
    # wear and dust: a mottle of ~0.3 m over the boards (world-fixed)
    mo = nd.map_coordinates(MO, [(zz * 12.0) % 512, (x * 12.0) % 512], order=1, mode="grid-wrap")
    lum = lum * (1 + 0.035 * mo)
    # nails: two per board on every joist (0.6 m), little dark heads
    jx = x / 0.6; jf = (jx - np.round(jx)) * 0.6
    for off in (0.055, 0.145):
        dz = (fr * BW - off); r = np.hypot(jf, dz)
        lum = lum * (1 - 0.45 * np.clip(1 - (r - 0.004) / np.maximum(foot, 0.0015), 0, 1) * (foot < 0.008))
    gap = np.clip(1 - np.minimum(fr, 1 - fr) * BW / max(1e-4, 1) / np.maximum(foot, 0.004) * 1.0, 0, 1)   # 1 at a joint
    gapx = np.clip(1 - np.minimum(segf, 1 - segf) * blen[ri] / np.maximum(foot, 0.004), 0, 1)
    lum = lum * (1 - 0.45 * np.clip(0.005 / np.maximum(foot, 1e-4), 0.35, 1.0) * np.maximum(gap, gapx))   # joints fade with distance
    col = np.stack([lum * (1 + hue[si]), lum, lum * (1 - hue[si])], -1)
    return col

x0, z0 = floor_xz(0, 0)
xr, zr = floor_xz(1, 0); xd, zd = floor_xz(0, 1)
foot = np.maximum(np.hypot(xr - x0, zr - z0), np.hypot(xd - x0, zd - z0))[r0:r1]
acc = np.zeros((r1 - r0, W, 3), np.float32)
for dx, dy in ((-0.25, -0.25), (0.25, -0.25), (-0.25, 0.25), (0.25, 0.25)):
    xx, zz = floor_xz(dx, dy)
    acc += albedo(xx[r0:r1], zz[r0:r1], foot)
alb = acc / 4
# light: the blockout floor's luminance, thin streaks opened away, then at the painted floor's tone
LB = B.mean(-1)
LBf = np.where(floor, LB, np.nan)
fill = nd.generic_filter if False else None
LBc = LB.copy(); LBc[~floor] = np.nanmedian(LBf)
# the light: the sun pools stay (under the skylight, by the walls); the thin streaks — bright patches of the blockout's
# floor narrower than 31 px — are opened away, the blockout's own board lines closed away
med = float(np.median(LB[floor]))
br = floor & (LB > med * 1.3)
lab, n = nd.label(br)
opened = nd.grey_opening(LBc, size=(31, 31))
streak = np.zeros_like(br)
for i, sl in enumerate(nd.find_objects(lab)):
    comp = lab[sl] == i + 1
    if comp.sum() > 200 and (opened[sl][comp] < LBc[sl][comp] * 0.85).mean() > 0.6:   # mostly opened away: a streak
        streak[sl] |= comp
streak = nd.binary_dilation(streak, iterations=6)
keep = np.where(streak, opened, LBc)
closed = nd.grey_closing(keep, size=(9, 9))
light = nd.gaussian_filter(closed, 10)                              # no fine pattern left to ring
paint_col = np.array([A[..., c][floor].mean() for c in range(3)], np.float32)
alb_mean = alb.reshape(-1, 3)[floor[r0:r1].ravel()].mean(0)
lmean = light[floor].mean()
new = alb * (paint_col / alb_mean) * (light[r0:r1] / lmean)[..., None]
# contact shade: whatever stands on the floor (stove, chest, chimney, walls, shelves) darkens the boards round its foot
#   — a top-down map of the geometry's low points, blurred at two widths
stand = np.isfinite(y) & (y > FY + 0.02) & (y < FY + 0.6)
G = 0.02; gx0, gz0 = -12.0, -95.0; GN = 1200
occ = np.zeros((GN, GN), np.float32)
ix = ((P[..., 0][stand] - gx0) / G).astype(int); iz = ((P[..., 2][stand] - gz0) / G).astype(int)
ok = (ix >= 0) & (ix < GN) & (iz >= 0) & (iz < GN)
occ[iz[ok], ix[ok]] = 1
ao = np.clip(nd.gaussian_filter(occ, 3) * 2.5, 0, 1) * 0.35 + np.clip(nd.gaussian_filter(occ, 12) * 3.0, 0, 1) * 0.2
fx = ((x0[r0:r1] - gx0) / G); fz = ((z0[r0:r1] - gz0) / G)
aos = nd.map_coordinates(ao, [np.clip(fz, 0, GN - 1), np.clip(fx, 0, GN - 1)], order=1)
new = new * (1 - aos)[..., None]
# the things standing on the floor keep a dark foot line where they meet it (the paint had it; the folder's outline
# against the new, lighter boards needs it)
foot_m = np.zeros((H, W), bool)
for k in ("o_arch_invoice_folder", "o_arch_chest", "o_arch_stove"):
    if k in z.files:
        foot_m |= nd.binary_dilation(z[k], iterations=4) & ~z[k]
fm = nd.gaussian_filter(foot_m.astype(np.float32), 1.0)[r0:r1]
new = new * (1 - 0.35 * fm)[..., None]
O = A.copy()
f = nd.gaussian_filter(floor.astype(np.float32), 1.2)[r0:r1, :, None] * floor[r0:r1, :, None] if False else \
    np.clip(nd.gaussian_filter(floor.astype(np.float32), 1.0) * 1.0, 0, 1)[r0:r1, :, None]
f = np.where(floor[r0:r1, :, None], np.maximum(f, 0.98), f * floor[r0:r1, :, None])
O[r0:r1] = A[r0:r1] * (1 - f) + new * f
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("ok", out, "floor px", int(floor.sum()), "FY", round(FY, 3))
