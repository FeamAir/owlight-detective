#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 — the upper part of the clock tower (shaft above the roofs, steep slate pyramid with
spire, dark blank dial) taken from the previous painting, which matches the blockout; the one-shot had drawn a
thinner tower there. Sky around is refitted. Works in one view (yaw 176, pitch 45, fov 80, 800x800). No AI.
  a2_tower.py PANO OLD OUT DEBUG.jpg"""
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r10"))
from vlib import back, load, save, view  # noqa: E402

YAW, PITCH, FOV, N = 176, 45, 80, 800
C0, C1, JOIN = 225, 530, 470      # tower column; rows above JOIN come from the old painting


def skym(v):
    lum = v.mean(-1); sat = v.max(-1) - v.min(-1)
    return (v[..., 2] > v[..., 0] + 2) & (lum > 150) & (sat < 60)


def main():
    A = load(sys.argv[1]); O = load(sys.argv[2])
    a = view(A, YAW, PITCH, FOV, N, N); o = view(O, YAW, PITCH, FOV, N, N)
    yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
    col = (xx >= C0) & (xx < C1) & (yy < JOIN + 30)
    tower = col & ~skym(o)
    tower = ndimage.binary_opening(tower, iterations=2)
    lab, n = ndimage.label(tower)
    keep = lab == (np.argmax(np.bincount(lab.ravel())[1:]) + 1)       # the tower, not specks
    tower = ndimage.binary_closing(keep, iterations=2)
    # sky fit from the composite's sky outside the column
    s = skym(a) & ~col & (yy < JOIN)
    X = np.stack([np.ones_like(xx), xx / N, yy / N, (xx / N) ** 2, (yy / N) ** 2, xx * yy / N / N], -1)
    fit = np.zeros_like(a)
    for c in range(3):
        coef, *_ = np.linalg.lstsq(X[s], a[..., c][s], rcond=None)
        fit[..., c] = X @ coef
    new = a.copy()
    region = col & (yy < JOIN)
    rf = ndimage.gaussian_filter(region.astype(np.float32), 10) * (~tower)
    rf = np.maximum(rf, (region & ~tower).astype(np.float32) * ndimage.gaussian_filter(region.astype(np.float32), 10))
    new = new * (1 - rf[..., None]) + fit * rf[..., None]
    region = ndimage.binary_dilation(region, iterations=25) & (yy < JOIN)
    # old tower; below JOIN it fades into the composite's tower foot over 30 rows
    wv = np.clip((JOIN + 30 - yy) / 30.0, 0, 1) * tower
    wv = ndimage.gaussian_filter(wv, 0.8)
    new = new * (1 - wv[..., None]) + o * wv[..., None]
    # front dial: a plain dark weathered-bronze disc like the side one (never a readable face)
    dc, dr = (380.0, 254.0), 36.0
    rr = np.hypot(xx - dc[0], (yy - dc[1]) * 1.0)
    disc = np.clip((dr - rr) / 2.5, 0, 1)
    lumv = new.mean(-1, keepdims=True)
    bronze = np.array([62, 56, 50], np.float32) * (0.85 + 0.3 * (lumv / max(float(lumv.max()), 1)))
    new = new * (1 - disc[..., None]) + ndimage.gaussian_filter(bronze, (1.5, 1.5, 0)) * disc[..., None]
    ring = np.clip(1 - np.abs(rr - dr) / 2.0, 0, 1) * 0.35
    new = new * (1 - ring[..., None])
    # two old pale specks on the shaft
    for cx, cy in ((345, 297), (330, 400)):
        sp = np.hypot(xx - cx, yy - cy) < 9
        med = ndimage.median_filter(new, size=(25, 25, 1))
        new[sp] = med[sp]
    m = (region | (wv > 0)).astype(np.float32)
    save(np.concatenate([a, o, new], 1)[::2, ::2], sys.argv[4])
    save(back(A, new, m, YAW, PITCH, FOV, N, N, feather=1.2), sys.argv[3])


if __name__ == "__main__":
    main()
