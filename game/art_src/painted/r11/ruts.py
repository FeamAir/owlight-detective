#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 tyre ruts on the gravel, drawn where the blockout has them (dark bands on the ground):
the gravel in the rut is pressed down — a little darker, smoother (less grain), with a faint lighter ridge of pushed-up
gravel along both edges. No AI, so no kerbs or cracks can appear.
  ruts.py PANO BLK_PREFIX OUT"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

W, H = 4096, 2048


def main():
    A = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
    blk = sys.argv[2]
    bb = np.asarray(Image.open(blk + "_beauty.png").convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    nr = np.asarray(Image.open(blk + "_normal.png").convert("RGB").resize((W, H), Image.NEAREST), np.float32) / 127.5 - 1
    ground = ndimage.binary_erosion(nr[..., 1] > 0.8, iterations=3)
    lum = bb.mean(-1)
    med = ndimage.median_filter(lum, size=31)
    rut = ground & (lum < med - 22)
    rut = ndimage.binary_opening(rut, iterations=1)
    lab, n = ndimage.label(rut)
    sizes = np.bincount(lab.ravel()); keep = np.nonzero(sizes > 400)[0]; keep = keep[keep > 0]
    rut = np.isin(lab, keep)
    print("rut px", int(rut.sum()), "parts", len(keep))
    wide = ndimage.binary_dilation(rut, iterations=5)                 # a tyre is a hand wide, not a hairline
    core = ndimage.gaussian_filter(wide.astype(np.float32), 3.0)
    ridge = ndimage.gaussian_filter(ndimage.binary_dilation(wide, iterations=4).astype(np.float32), 2.5) - core
    ridge = np.clip(ridge, 0, 1)
    lo = ndimage.gaussian_filter(A, (2, 2, 0))
    smooth = lo + (A - lo) * 0.45                           # pressed gravel: less grain
    out = A * (1 - core[..., None]) + smooth * 0.82 * core[..., None]
    out = out * (1 + 0.06 * ridge[..., None])
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[3])
    Image.fromarray((rut * 255).astype(np.uint8)).save(sys.argv[3] + ".ruts.png")


if __name__ == "__main__":
    main()
