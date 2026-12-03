#!/usr/bin/env python3
"""Round 11 (artist): remove the left/right join of a panorama generated as one equirect picture (the generator
does not know that x=0 and x=W meet): row-wise colour step spread over a wide ramp, then a short texture crossfade.
  wrapfix.py IN.png OUT.png [ramp=500] [xf=28]"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage


def main():
    a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
    ramp = int(sys.argv[3]) if len(sys.argv) > 3 else 500
    xf = int(sys.argv[4]) if len(sys.argv) > 4 else 28
    H, W, _ = a.shape
    k = 60
    left = a[:, W - k:].mean(1)            # just before the join (x → W)
    right = a[:, :k].mean(1)               # just after it (x = 0)
    d = ndimage.gaussian_filter1d(right - left, 6, axis=0)      # step per row
    # only on the ground (below -30°): higher up a building stands across the join and the «step» is the building
    pitch = 90 - (np.arange(H) + 0.5) / H * 180
    d *= np.clip((-30 - pitch) / 5.0, 0, 1)[:, None]
    x = np.arange(W, dtype=np.float32)
    # right side (x small) gets -d/2 fading out, left side (x large) gets +d/2 fading out
    wr = np.clip(1 - x / ramp, 0, 1); wl = np.clip(1 - (W - 1 - x) / ramp, 0, 1)
    b = a - (d[:, None, :] / 2) * wr[None, :, None] + (d[:, None, :] / 2) * wl[None, :, None]
    # texture crossfade across the join: roll so the join is in the middle, blend a mirrored band
    r = np.roll(b, W // 2, 1)
    c = W // 2
    out = r.copy()
    rows = pitch < -30
    for i in range(-xf, xf):
        t = (i + xf) / (2 * xf)
        # mix the column with its mirror on the other side of the join
        out[rows, c + i] = r[rows, c + i] * (0.5 + abs(t - 0.5)) + r[rows, c - 1 - i] * (0.5 - abs(t - 0.5))
    out = np.roll(out, -W // 2, 1)
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2])
    print("max step", float(np.abs(d).max()))


if __name__ == "__main__":
    main()
