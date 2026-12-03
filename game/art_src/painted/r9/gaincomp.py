#!/usr/bin/env python3
"""Round 9 (artist): exposure / colour compensation of a seqpaint2 canvas — no AI.

Kontext exposes every view a little differently, so the stitched canvas shows steps along the view borders (sky
bands, a dark view next to a bright one). Each pixel belongs to the first view in painting order that covered it
(as in seqpaint2). For every pair of neighbouring views and every pitch band, the mean colour just inside each
side of their border is compared; per-view, per-band RGB gains (log domain, least squares, pulled towards 1 and
smooth across bands) make both sides meet. Optionally the overall level per band is matched to a reference pano.

  gaincomp.py ROOT CFG.json CANVAS.png OUT.png [REF.jpg]
"""
import json, math, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r8"))
from seqpaint2 import H, W, dirs_all, project  # noqa: E402

BAND = 8.0                     # degrees of pitch per band


def owners(root, cfg):
    dirs = dirs_all()
    own = np.full((H, W), -1, np.int16)
    meta = {}
    for i, e in enumerate(cfg["views"]):
        if e["dir"] not in meta:
            meta[e["dir"]] = json.loads((root / e["dir"] / "views.json").read_text())
        vj = meta[e["dir"]]
        ve = [x for x in vj["views"] if x["k"] == e["k"]][0]
        px, pw = vj["px"], vj.get("pw", vj["px"])
        x, y, inside, _ = project(dirs, ve["yaw"], ve["pitch"], ve["fov"], px, pw)
        edge = np.minimum.reduce([x, y, pw - 1 - x, px - 1 - y]) >= 16
        t = inside & edge & (own < 0)
        own[t] = i
    return own


def main():
    root, cfg = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text())
    can = np.asarray(Image.open(sys.argv[3]).convert("RGB"), np.float32)
    own = owners(root, cfg)
    dn = Path(sys.argv[3] + ".done.npy")
    if dn.exists():
        own[~np.load(dn)] = -1                               # never painted (zenith / nadir holes)
    own[can.max(-1) < 6] = -1
    n = len(cfg["views"])
    B = np.log(np.maximum(ndimage.gaussian_filter(can, (3, 3, 0)), 4.0))
    pitch = (0.5 - (np.arange(H) + 0.5) / H) * 180
    nb = int(math.ceil(180 / BAND))
    band = np.clip(((90 - pitch) / BAND).astype(int), 0, nb - 1)
    bandmap = np.repeat(band[:, None], W, 1)
    rows = []              # (i, j, b, diff[3], weight)
    for i in range(n):
        mi = own == i
        if not mi.any():
            continue
        di = ndimage.distance_transform_edt(~mi)
        for j in range(i + 1, n):
            mj = own == j
            if not mj.any():
                continue
            dj = ndimage.distance_transform_edt(~mj)
            si = mi & (dj > 3) & (dj < 14)               # i side, close to j
            sj = mj & (di > 3) & (di < 14)
            if si.sum() < 200 or sj.sum() < 200:
                continue
            for b in range(nb):
                a = si & (bandmap == b); c = sj & (bandmap == b)
                if a.sum() < 60 or c.sum() < 60:
                    continue
                rows.append((i, j, b, B[c].mean(0) - B[a].mean(0), min(a.sum(), c.sum())))
    print("pairs", len(rows))
    # unknowns: log gain per (view, band, channel); solve per channel
    nv = n * nb
    G = np.zeros((n, nb, 3))
    for ch in range(3):
        A, y, w = [], [], []
        for i, j, b, d, wt in rows:
            r = np.zeros(nv); r[i * nb + b] = 1; r[j * nb + b] = -1
            A.append(r); y.append(d[ch]); w.append(math.sqrt(min(wt, 4000) / 4000))
        for i in range(n):                                   # pull to 1 (weak), smooth over bands
            for b in range(nb):
                r = np.zeros(nv); r[i * nb + b] = 1; A.append(r); y.append(0.0); w.append(0.08)
                if b + 1 < nb:
                    r = np.zeros(nv); r[i * nb + b] = 1; r[i * nb + b + 1] = -1; A.append(r); y.append(0.0); w.append(0.5)
        A = np.array(A) * np.array(w)[:, None]; y = np.array(y) * np.array(w)
        sol = np.linalg.lstsq(A, y, rcond=None)[0]
        G[..., ch] = np.clip(sol.reshape(n, nb), math.log(0.6), math.log(1.6))
    # per-pixel gain: owner's band gains, linear in pitch between band centres, owner edges feathered 4 px
    cen = 90 - (np.arange(nb) + 0.5) * BAND
    logg = np.zeros((H, W, 3), np.float32)
    wsum = np.zeros((H, W), np.float32)
    for i in range(n):
        m = (own == i).astype(np.float32)
        if not m.any():
            continue
        prof = np.stack([np.interp(pitch, cen[::-1], G[i, ::-1, ch]) for ch in range(3)], -1)   # H×3
        mf = ndimage.gaussian_filter(m, 4)
        logg += mf[..., None] * prof[:, None, :]
        wsum += mf
    logg /= np.maximum(wsum, 1e-4)[..., None]
    out = can * np.exp(logg)
    if len(sys.argv) > 5:                                     # overall level per pitch band from a reference
        ref = np.asarray(Image.open(sys.argv[5]).convert("RGB").resize((W, H)), np.float32)
        lo = np.log(np.maximum(ndimage.uniform_filter1d(out.mean(1), 101, axis=0), 4))
        lr = np.log(np.maximum(ndimage.uniform_filter1d(ref.mean(1), 101, axis=0), 4))
        out = out * np.exp(np.clip(lr - lo, -0.5, 0.5) * 0.6)[:, None, :]
    print("gain range", float(np.exp(G).min()), float(np.exp(G).max()))
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[4])


if __name__ == "__main__":
    main()
