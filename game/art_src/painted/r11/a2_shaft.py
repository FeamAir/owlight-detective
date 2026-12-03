#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 — the clock-tower shaft between the old upper part (a2_tower.py) and the one-shot foot
did not meet: the upper part was wider and offset, with a window stub and blur at the joint. The shaft from the
joint down to the roofs is rebuilt from the stone of the upper part (front and side faces mapped separately, edges
interpolated to the foot's edges, rows mirrored), sky refilled beside it. No AI. View: yaw 176, pitch 40, fov 70,
768x1024.
  a2_shaft.py PANO OUT DEBUG.jpg"""
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r10"))
from vlib import back, load, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = 176, 40, 70, 768, 1024
Y0, Y1 = 532, 705                      # rebuilt rows
TOP = (258.0, 433.0, 523.0)            # left edge, front/side corner, right edge at Y0
BOT = (238.0, 440.0, 512.0)            # the same at Y1 (the one-shot foot)
SRC_Y = (395, 530)                     # plain stone rows of the upper part
SRC = (268.0, 432.0, 520.0)            # its edges


def main():
    A = load(sys.argv[1])
    v = view(A, YAW, PITCH, FOV, PW, PX)
    new = v.copy()
    yy, xx = np.mgrid[0:PX, 0:PW].astype(np.float32)
    t = np.clip((yy - Y0) / (Y1 - Y0), 0, 1)
    L = TOP[0] + (BOT[0] - TOP[0]) * t
    M = TOP[1] + (BOT[1] - TOP[1]) * t
    R = TOP[2] + (BOT[2] - TOP[2]) * t
    # source coordinates: front face [L, M] → [SRC0, SRC1], side face [M, R] → [SRC1, SRC2]
    uf = (xx - L) / (M - L); us = (xx - M) / (R - M)
    sx = np.where(xx < M, SRC[0] + uf * (SRC[1] - SRC[0]), SRC[1] + us * (SRC[2] - SRC[1]))
    sy = SRC_Y[0] + np.clip((yy - Y0) / (Y1 - Y0), 0, 1) * (SRC_Y[1] - SRC_Y[0])   # stone rows stretched down
    stone = np.stack([ndimage.map_coordinates(v[..., c], [sy, np.clip(sx, 0, PW - 1)], order=1) for c in range(3)], -1)
    band = (yy >= Y0 - 6) & (yy < Y1 + 12)
    inside = np.clip(np.minimum(xx - L, R - xx) + 0.5, 0, 1) * band
    # vertical fades: into the upper part at the top, into the foot at the bottom
    fv = np.clip((yy - (Y0 - 6)) / 8.0, 0, 1) * np.clip((Y1 + 12 - yy) / 34.0, 0, 1)
    # tone: match the foot at the bottom rows so the join is not a step
    side = band & (((xx < L) & (xx > L - 30)) | ((xx > R) & (xx < R + 45) & (yy < 680))) & (yy < Y1 - 10)
    # sky beside the shaft: per row, the sky just outside the strip (smoothed down the rows)
    rows = np.arange(PX)
    lx = np.clip((L[:, 0] - 36).astype(int), 0, PW - 1); rx = np.clip((R[:, 0] + 52).astype(int), 0, PW - 1)
    sl = ndimage.gaussian_filter1d(v[rows, lx], 6, axis=0); sr = ndimage.gaussian_filter1d(v[rows, rx], 6, axis=0)
    skyfill = np.where((xx < M)[..., None], sl[:, None], sr[:, None])
    ws = ndimage.gaussian_filter(side.astype(np.float32), 2.0) * (1 - inside) * fv
    new = new * (1 - ws[..., None]) + skyfill * ws[..., None]
    w = inside * fv
    new = new * (1 - w[..., None]) + stone * w[..., None]
    mask = np.clip(ndimage.gaussian_filter((band & (xx > L - 50) & (xx < R + 60)).astype(np.float32), 2), 0, 1)
    save(np.concatenate([v, new], 1)[300:800:1, :][::1], sys.argv[3])
    save(back(A, new, mask, YAW, PITCH, FOV, PW, PX, feather=1.0), sys.argv[2])


if __name__ == "__main__":
    main()
