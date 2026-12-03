#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 fountain — the front bowl's dish was missing (only its stem stood in front of the owl's
pedestal): copy the left bowl's dish onto that stem, so the fountain shows its bowls like on ALLEY-1 (the fourth one
is behind the owl from here, as in the blockout). Works in one view (yaw 160, pitch -5, fov 50, 800x600). No AI.
  a2_bowl.py PANO OUT DEBUG.jpg"""
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r10"))
from vlib import back, bilinear, load, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = 160, -5, 50, 800, 600
SRC_C, DST_C, SC = (250.5, 293.0), (387.5, 322.0), 1.05


def main():
    A = load(sys.argv[1])
    v = view(A, YAW, PITCH, FOV, PW, PX)
    yy, xx = np.mgrid[0:PX, 0:PW].astype(np.float32)
    # dish shape around the source centre: flat ellipse on top, tapering underside down to the stem
    ex, ey = xx - SRC_C[0], yy - SRC_C[1]
    top = (ex / 46) ** 2 + (ey / 8.5) ** 2 <= 1
    t = np.clip(ey / 17.0, 0, 1)
    under = (ey >= 0) & (ey <= 17) & (np.abs(ex) <= 46 * (1 - t) + 16 * t)
    dish = (top | under).astype(np.float32)
    # destination pixel → source pixel
    sx = (xx - DST_C[0]) / SC + SRC_C[0]; sy = (yy - DST_C[1]) / SC + SRC_C[1]
    patch = bilinear(v, sx, sy)
    m = bilinear(dish[..., None], sx, sy)[..., 0]
    m = ndimage.gaussian_filter(m, 0.8)
    new = v * (1 - m[..., None]) + patch * m[..., None]
    # its shadow on the water/stem right below
    sh = ndimage.gaussian_filter(np.roll(m, 6, 0), 3) * (1 - m) * 0.35
    new = new * (1 - sh[..., None])
    save(np.concatenate([v, new], 1)[200:450], sys.argv[3])
    save(back(A, new, np.clip(m + sh, 0, 1), YAW, PITCH, FOV, PW, PX, feather=0.8), sys.argv[2])


def speck(pano, out):
    """dark blob and a smeared strip at the tower foot (left over from an earlier view): ground copied from the
    right, where it is clean."""
    from PIL import Image, ImageDraw
    A = load(pano)
    v = view(A, YAW, PITCH, FOV, PW, PX)
    im = Image.new("L", (PW, PX), 0)
    ImageDraw.Draw(im).polygon([(640, 337), (705, 323), (732, 317), (732, 364), (640, 364)], fill=255)
    m = np.asarray(im) > 127
    f = v.copy()
    for x in range(PW - 1, -1, -1):              # right to left: every source is clean or already filled
        col = m[:, x]
        if col.any():
            f[col, x] = f[col, min(x + 62, PW - 1)]
    # keep only the grain of the copy; the tone comes from the surroundings (no repeated marks, no step)
    ok = (~m).astype(np.float32)
    wsum = ndimage.gaussian_filter(ok, 10)
    low = np.stack([ndimage.gaussian_filter(v[..., c] * ok, 10) for c in range(3)], -1) / np.maximum(wsum, 1e-4)[..., None]
    grain = f - ndimage.gaussian_filter(f, (2, 2, 0))
    f = np.where(m[..., None], low + grain * 0.8, v)
    mf = ndimage.gaussian_filter(m.astype(np.float32), 3.0)
    f = v * (1 - mf[..., None]) + f * mf[..., None]
    save(back(A, f, mf, YAW, PITCH, FOV, PW, PX, feather=0.8), out)
    print("speck px", int(m.sum()))

if __name__ == "__main__":
    main()
    speck(sys.argv[2], sys.argv[2])
