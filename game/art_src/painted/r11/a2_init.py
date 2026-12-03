#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 — the starting picture for the one-shot repaint (eqpaint.py):
old painting (right content, patchy) + the clean round-11 views (fountain, front, barrel, tower foot) + clean ground
below -38° from the first one-shot + a smooth sky. Its patch edges do not matter much: the one-shot redraws everything.
  a2_init.py OLD.jpg CAN_M34.png ONE_SHOT.png BLK_PREFIX OUT.png"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

W, H = 4096, 2048


def L(p, size=(W, H), m="RGB"):
    return np.asarray(Image.open(p).convert(m).resize(size, Image.LANCZOS), np.float32)


def main():
    old, can, one, blk, outp = sys.argv[1:6]
    I = L(old)
    C = L(can)
    done = np.load(can + ".done.npy")
    dm = ndimage.binary_erosion(done, iterations=30)
    dm = ndimage.gaussian_filter(dm.astype(np.float32), 12)[..., None]
    I = I * (1 - dm) + C * dm
    E = L(one)
    yy = np.arange(H)[:, None] * np.ones((1, W))
    pitch = 90 - (yy + 0.5) / H * 180
    g = np.clip((-36 - pitch) / 6.0, 0, 1)[..., None]           # below -36° fade to the one-shot ground by -42°
    I = I * (1 - g) + E * g
    # path start (blockout): tan ground inside the lawn sector, filled with gravel texture from the one-shot nadir
    bb = L(blk + "_beauty.png")
    nrm = L(blk + "_normal.png") / 127.5 - 1
    r, gg, b = bb[..., 0], bb[..., 1], bb[..., 2]
    lawn = (gg > r) & (gg > b) & (nrm[..., 1] > 0.6)
    tan = (r > gg) & (gg > b) & (r - b > 18) & (nrm[..., 1] > 0.6)
    xs = np.arange(W)[None, :] * np.ones((H, 1))
    yaw = (xs + 0.5) / W * 360 - 180
    sector = (np.abs(yaw) < 70) & (pitch < -2) & (pitch > -45)
    near_lawn = ndimage.binary_dilation(lawn, iterations=40)
    path = tan & sector & near_lawn
    path = ndimage.binary_opening(path, iterations=3)
    tex = np.roll(E, -int(0.18 * H), axis=0)                     # gravel from 30-odd degrees lower
    pm = ndimage.gaussian_filter(path.astype(np.float32), 4)[..., None]
    I = I * (1 - pm) + tex * pm
    # smooth sky where the blockout has no geometry and the colour is sky-like
    dep = L(blk + "_depth.png", m="L")
    bsky = dep < 1
    sat = I.max(-1) - I.min(-1)
    skyc = (I.mean(-1) > 150) & (sat < 70) & (I[..., 2] >= I[..., 0] - 12)
    sky = bsky & skyc & (pitch > 0)
    sky = ndimage.binary_opening(sky, iterations=2)
    sv = np.nonzero(sky[::8, ::8])
    yv, xv = sv[0] * 8.0 / H, sv[1] * 8.0 / W
    X = lambda yv, xv: np.stack([np.ones_like(yv), yv, yv ** 2, yv ** 3, np.cos(2 * np.pi * xv), np.sin(2 * np.pi * xv),
                                 yv * np.cos(2 * np.pi * xv), yv * np.sin(2 * np.pi * xv)], -1)
    A = X(yv, xv)
    fit = np.zeros_like(I)
    YY, XX = np.mgrid[0:H, 0:W].astype(np.float32)
    F = X(YY / H, XX / W)
    for c in range(3):
        coef, *_ = np.linalg.lstsq(A, I[::8, ::8, c][sky[::8, ::8]], rcond=None)
        fit[..., c] = F @ coef
    sm = ndimage.gaussian_filter(sky.astype(np.float32), 3)[..., None]
    I = I * (1 - sm) + fit * sm
    Image.fromarray(np.clip(I, 0, 255).astype(np.uint8)).save(outp)
    Image.fromarray((path * 255).astype(np.uint8)).save(outp + ".path.png")
    print("path px", int(path.sum()), "sky frac", round(float(sky.mean()), 3))


if __name__ == "__main__":
    main()
