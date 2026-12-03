#!/usr/bin/env python3
"""Zone 1 art round 3: stitch painted guide views with CUT seams instead of soft blending.

pano_paint.py stitch weighted every pixel from all views that see it. Where two paintings disagree (a tree in one,
sky in the other; the gatehouse wall a little further in one) the weighted mean shows both at half strength: the
ghost wall at GATE-1, crowns without trunks, half trees, bands. Here every pixel comes from ONE view:

  level ring (pitch 0 views)  between each pair of neighbours a seam from top to bottom through their overlap,
                              found by dynamic programming where the two paintings agree best (colour difference
                              + an edge term, so the cut avoids running through a tree or a wall); ±FEATHER px blend
  below LOW                   the ground: the down views (pitch −55) cut the same way among themselves, then a
                              horizontal seam between the level ring and them; the nadir view blended in under −72°
  above the ring              sky: each column's own painted sky (smoothed sideways) into a zenith blue, joined by a
                              horizontal seam through the band where the ring's top is sky; where a tree crown
                              reaches the top of the ring the upper views (pitch 40, if given, cut the same way)
                              continue it, else the crown fades

  stitch DIR SUB OUT.jpg [--views 0,1,…] [--up 14,15,16,17] [--gain]
Env: FEATHER (px at 4096, default 5), TOP (deg, start of the pure sky, default 44).
"""
from __future__ import annotations

import json
import math
import os
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pano_paint import _view_basis, _dirs  # noqa: E402

W = 4096
H = W // 2
FEATHER = float(os.environ.get("FEATHER", "5"))
TOP = float(os.environ.get("TOP", "44"))
MARGIN = int(os.environ.get("MARGIN", "10"))


def _sample(img: np.ndarray, dirs: np.ndarray, e: dict):
    b = _view_basis(e["yaw"], e["pitch"])
    loc = dirs @ b.T
    z = loc[..., 2]
    px = img.shape[1]
    f = (px / 2) / math.tan(math.radians(e["fov"] / 2))
    ok = z > 1e-3
    x = np.where(ok, loc[..., 0] / np.maximum(z, 1e-3) * f + px / 2 - 0.5, -1e6)
    y = np.where(ok, -loc[..., 1] / np.maximum(z, 1e-3) * f + px / 2 - 0.5, -1e6)
    inside = ok & (x >= MARGIN) & (x < px - 1 - MARGIN) & (y >= MARGIN) & (y < px - 1 - MARGIN)
    xi, yi = np.clip(x, 0, px - 1.001), np.clip(y, 0, px - 1.001)
    x0, y0 = np.floor(xi).astype(int), np.floor(yi).astype(int)
    fx, fy = (xi - x0)[..., None], (yi - y0)[..., None]
    x1, y1 = np.minimum(x0 + 1, px - 1), np.minimum(y0 + 1, px - 1)
    c = (img[y0, x0] * (1 - fx) * (1 - fy) + img[y0, x1] * fx * (1 - fy) + img[y1, x0] * (1 - fx) * fy
         + img[y1, x1] * fx * fy)
    return c.astype(np.float32), inside


def _cost(a: np.ndarray, b: np.ndarray, va: np.ndarray, vb: np.ndarray) -> np.ndarray:
    d = np.abs(a - b).sum(-1)
    ga = np.hypot(ndimage.sobel(a.mean(-1), 0), ndimage.sobel(a.mean(-1), 1))
    gb = np.hypot(ndimage.sobel(b.mean(-1), 0), ndimage.sobel(b.mean(-1), 1))
    c = ndimage.gaussian_filter(d, 2.0) + 0.15 * (ga + gb)
    return np.where(va & vb, c, 1e7)


def _vseam(cost: np.ndarray) -> np.ndarray:
    """Top-to-bottom seam (one column per row) through cost (rows × cols): DP, steps −1/0/+1."""
    h, w = cost.shape
    acc = cost.copy()
    back = np.zeros((h, w), np.int8)
    for r in range(1, h):
        prev = acc[r - 1]
        left = np.concatenate([[np.inf], prev[:-1]])
        right = np.concatenate([prev[1:], [np.inf]])
        st = np.stack([left, prev, right])
        k = np.argmin(st, 0)
        acc[r] += st[k, np.arange(w)]
        back[r] = k - 1
    s = np.zeros(h, int)
    s[-1] = int(np.argmin(acc[-1]))
    for r in range(h - 1, 0, -1):
        s[r - 1] = s[r] + back[r, s[r]]
    return s


def _ring(samples: dict, keys: list, yaws: dict, rows: slice) -> tuple[np.ndarray, np.ndarray]:
    """Composite of a ring of views (sorted by yaw) with vertical cut seams; returns colour and coverage."""
    keys = sorted(keys, key=lambda k: yaws[k] % 360)
    n = len(keys)
    R = np.arange(H)[rows]
    seams = []
    for i in range(n):
        a, b = keys[i], keys[(i + 1) % n]
        ya, yb = yaws[a] % 360, yaws[b] % 360
        if yb <= ya:
            yb += 360
        # columns between the two centres (unwrapped), the seam search window
        c0 = int(((0.5 + ya / 360) * W)) + 8
        c1 = int(((0.5 + yb / 360) * W)) - 8
        cols = np.arange(c0, c1) % W
        ca, va = samples[a]
        cb, vb = samples[b]
        cost = _cost(ca[rows][:, cols], cb[rows][:, cols], va[rows][:, cols], vb[rows][:, cols])
        # prefer the middle a little (no seam hugging a view border)
        mid = np.abs(np.linspace(-1, 1, len(cols)))
        cost = cost + 8.0 * mid[None] ** 4
        s = _vseam(cost)
        seams.append((c0 + s).astype(float))          # unwrapped column of the seam per row
        print(f"  seam {a}|{b}: cols {c0}…{c1}, mean cost {np.mean(cost[np.arange(len(s)), s]):.1f}")
    out = np.zeros((len(R), W, 3), np.float32)
    wsum = np.zeros((len(R), W), np.float32)
    X = np.arange(W)[None, :].astype(float)
    for i, k in enumerate(keys):
        left = seams[i - 1]               # seam with the previous view
        right = seams[i]
        yk = (0.5 + (yaws[k] % 360) / 360) * W
        # distances in unwrapped columns relative to the view centre
        xr = (X - yk + W / 2) % W - W / 2 + yk
        lft = ((left - yk + W / 2) % W - W / 2 + yk)[:, None]
        rgt = ((right - yk + W / 2) % W - W / 2 + yk)[:, None]
        wl = np.clip((xr - lft) / (2 * FEATHER) + 0.5, 0, 1)
        wr = np.clip((rgt - xr) / (2 * FEATHER) + 0.5, 0, 1)
        w = wl * wr * samples[k][1][rows]
        out += samples[k][0][rows] * w[..., None]
        wsum += w
    return out / np.maximum(wsum[..., None], 1e-6), wsum


def _hseam(top: np.ndarray, bot: np.ndarray, vt: np.ndarray, vb: np.ndarray) -> np.ndarray:
    """Left-to-right seam (one row per column) through a band, wrapping in x: transpose of _vseam."""
    cost = _cost(top, bot, vt, vb).T
    s = _vseam(cost)
    return s


def stitch(d: Path, sub: str, outp: Path, level: list, down: list, nadir: list, up: list, gain: bool,
           old: Path | None) -> None:
    v = json.loads((d / "views.json").read_text())
    ev = {e["k"]: e for e in v["views"]}
    dirs = _dirs(W)
    pitch_row = 90.0 - (np.arange(H) + 0.5) / H * 180.0
    samples = {}
    for k in level + down + nadir + up:
        p = d / sub / f"v{k}.png"
        img = np.asarray(Image.open(p).convert("RGB"), np.float32)
        samples[k] = _sample(img, dirs, ev[k])
    if gain:                                              # brightness of every view to agree with its neighbours
        g = {k: 1.0 for k in samples}
        for _ in range(6):
            for k in samples:
                num = den = 0.0
                for k2 in samples:
                    if k2 == k:
                        continue
                    m = samples[k][1] & samples[k2][1]
                    if m.sum() < 2000:
                        continue
                    num += (samples[k2][0][m].mean() * g[k2]) * m.sum()
                    den += (samples[k][0][m].mean() * g[k]) * m.sum()
                if den > 0:
                    g[k] *= float(np.clip((num / den) ** 0.5, 0.85, 1.18))
        for k in samples:
            samples[k] = (samples[k][0] * g[k], samples[k][1])
        print("gains", {k: round(x, 3) for k, x in g.items()})
    eq = np.zeros((H, W, 3), np.float32)
    have = np.zeros((H, W), bool)
    # level ring
    r0 = int((90 - 46) / 180 * H)
    r1 = int((90 + 46) / 180 * H)
    lv, lw = _ring(samples, level, {k: ev[k]["yaw"] for k in level}, slice(r0, r1))
    eq[r0:r1] = lv
    have[r0:r1] = lw > 0.5
    # ground
    if old is not None:
        o = np.asarray(Image.open(old).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
        ground, gv = o, np.ones((H, W), bool)
    else:
        g0 = int((90 + 12) / 180 * H)
        g1 = H
        ground = np.zeros((H, W, 3), np.float32)
        gw = np.zeros((H, W), np.float32)
        dv, dw = _ring(samples, down, {k: ev[k]["yaw"] for k in down}, slice(g0, g1))
        ground[g0:g1] = dv
        gw[g0:g1] = dw
        for k in nadir:                                   # the nadir under −72° blended into the down ring
            c, ok = samples[k]
            t = np.clip((-pitch_row[:, None] - 70) / 8.0, 0, 1) * ok
            ground = ground * (1 - t[..., None]) + c * t[..., None]
            gw = np.maximum(gw, t)
        gv = gw > 0.5
    # horizontal seam between the ring and the ground, in the band −44 … −26
    b0, b1 = int((90 + 26) / 180 * H), int((90 + 44) / 180 * H)
    band_ok_t = have[b0:b1]
    s = _hseam(eq[b0:b1], ground[b0:b1], band_ok_t, gv[b0:b1])
    rows = np.arange(H)[:, None]
    seam_row = (b0 + s)[None, :]
    wg = np.clip((rows - seam_row) / (2 * FEATHER) + 0.5, 0, 1)
    wg = np.where(have, wg, np.where(gv, 1.0, 0.0))
    eq = eq * (1 - wg[..., None]) + ground * wg[..., None]
    have = have | gv
    # sky above the ring: a straight band TOP-6 … TOP
    band = (pitch_row > TOP - 8) & (pitch_row < TOP - 4)
    bm = have[band]
    cols = np.where(bm.any(0)[:, None], (eq[band] * bm[..., None]).sum(0) / np.maximum(bm.sum(0), 1)[:, None], np.nan)
    good = ~np.isnan(cols[:, 0])
    idx = np.arange(W)
    for c in range(3):
        cols[:, c] = np.interp(idx, idx[good], cols[good, c], period=W)
    # bright (sky) samples only: a crown reaching the top does not darken the sky above it
    lum = cols.mean(-1)
    skyref = np.median(cols[lum > np.percentile(lum, 50)], axis=0)
    cols = np.where((lum < skyref.mean() * 0.8)[:, None], skyref[None], cols)
    cols = ndimage.gaussian_filter1d(cols, 160, axis=0, mode="wrap")
    zen = np.median(cols, axis=0) * np.array([0.86, 0.92, 1.03])
    upc = None
    if up:
        ur0, ur1 = 0, int((90 - (TOP - 14)) / 180 * H)
        upc, uw = _ring(samples, up, {k: ev[k]["yaw"] for k in up}, slice(ur0, ur1))
    for r in range(0, int((90 - (TOP - 10)) / 180 * H)):
        t = np.clip((pitch_row[r] - (TOP - 4)) / (90 - (TOP - 4)), 0, 1)
        t = t * t * (3 - 2 * t)
        sky = cols * (1 - t) + zen[None] * t
        if upc is not None and r < upc.shape[0]:
            ku = np.clip((pitch_row[r] - (TOP - 14)) / 6.0, 0, 1)
            ku = ku * np.clip(uw[r], 0, 1) * np.clip((80 - pitch_row[r]) / 10.0, 0, 1)
            sky = sky * (1 - ku[:, None]) + upc[r] * ku[:, None]
        k = np.clip((pitch_row[r] - (TOP - 8)) / 5.0, 0, 1)
        k = np.where(have[r], k, 1.0)[:, None]
        eq[r] = eq[r] * (1 - k) + sky * k
    eq += np.random.default_rng(3).normal(0, 1.0, eq.shape) * (pitch_row[:, None, None] > TOP - 8)
    Image.fromarray(np.clip(eq, 0, 255).astype(np.uint8)).save(outp, quality=90)
    print("wrote", outp)


def main() -> int:
    a = sys.argv
    d, sub, outp = Path(a[2]), a[3], Path(a[4])
    opt = lambda n, dflt: [int(x) for x in a[a.index(n) + 1].split(",") if x] if n in a else dflt
    level = opt("--level", [0, 1, 2, 3, 4, 5, 6, 7])
    down = opt("--down", [8, 9, 10, 11])
    nadir = opt("--nadir", [13])
    up = opt("--up", [])
    old = Path(a[a.index("--old") + 1]) if "--old" in a else None
    stitch(d, sub, outp, level, down, nadir, up, "--gain" in a, old)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
