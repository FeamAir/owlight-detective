#!/usr/bin/env python3
"""Round 11 (artist): level the clear sky of a panorama — tone steps left by patch edges are replaced by a smooth
gradient, the fine detail (wires, haze, grain) stays. Sky = blockout sky, minus tree crowns and anything dark or
coloured in the painting. Masked low-pass (normalised convolution): result = img − blur_small + blur_large.
  sky_level.py PANO BLK_PREFIX OUT YAW0 YAW1 [PITCH0=2] [PITCH1=75] [big=120]"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage


def nconv(a, m, s):
    P = int(3 * s) + 2
    ap = np.pad(a * m[..., None], ((0, 0), (P, P), (0, 0)), mode="wrap")
    mp = np.pad(m, ((0, 0), (P, P)), mode="wrap")
    num = ndimage.gaussian_filter(ap, (s, s, 0))[:, P:-P]
    den = ndimage.gaussian_filter(mp, s)[:, P:-P]
    return num / np.maximum(den, 1e-4)[..., None], den


def main():
    pp, blk, outp, y0, y1 = sys.argv[1:6]
    y0, y1 = float(y0), float(y1)
    p0 = float(sys.argv[6]) if len(sys.argv) > 6 else 2.0
    p1 = float(sys.argv[7]) if len(sys.argv) > 7 else 75.0
    big = float(sys.argv[8]) if len(sys.argv) > 8 else 120.0
    A = np.asarray(Image.open(pp).convert("RGB"), np.float32)
    H, W = A.shape[:2]
    dep = np.asarray(Image.open(blk + "_depth.png").convert("L").resize((W, H), Image.NEAREST))
    cr = np.asarray(Image.open(blk + "_crowns.png").convert("L").resize((W, H), Image.NEAREST)) > 127
    lum = A.mean(-1)
    sat = (A.max(-1) - A.min(-1)) / np.maximum(A.max(-1), 1)
    sky = (dep < 1) | (cr & (lum > 175) & (sat < 0.2))   # blockout crowns the painting has no tree in
    if __import__("os").environ.get("SKYPAINT"):   # also where the painting shows plain sky over blockout geometry
        sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 7) - ndimage.uniform_filter(lum, 7) ** 2, 0))
        sky |= ndimage.binary_opening((lum > 175) & (sat < 0.2) & (sd < 3.5), iterations=3)
    sky &= ~ndimage.binary_dilation((lum < 150) | (sat > 0.28), iterations=6)
    yy, xx = np.mgrid[0:H, 0:W]
    yaw = (xx + 0.5) / W * 360 - 180; pitch = 90 - (yy + 0.5) / H * 180
    yw = (yaw - y0) % 360
    region = (yw <= (y1 - y0) % 360) & (pitch > p0) & (pitch < p1)
    m = (sky).astype(np.float32)
    small, _ = nconv(A, m, float(__import__("os").environ.get("SMALL", 10)))
    large, _ = nconv(A, m, big)
    corr = (large - small)
    # fade the correction out towards the region border and off the sky
    reg = ndimage.gaussian_filter((region & sky).astype(np.float32), 25)
    out = A + corr * (reg * m)[..., None]
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(outp)
    print("sky px", int((region & sky).sum()))


if __name__ == "__main__":
    main()
