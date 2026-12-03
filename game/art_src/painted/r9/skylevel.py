#!/usr/bin/env python3
"""Round 9 (artist): level the sky of a panorama — steps and bands left where views met become a smooth gradient.
Sky = sky-like pixels (fixlib.sky_cand) above PITCH_MIN, as one connected region with the zenith. Its colour at two
scales (normalized Gaussian over sky only, σ 6 px and σ BIG px): the difference (local minus smooth) is removed, so
small detail (thin clouds, noise) stays, steps disappear. Wraps around in yaw.
  skylevel.py IN OUT [PITCH_MIN=4] [BIG=70]"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "r5"))
from fixlib import sky_cand  # noqa: E402

a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
pmin = float(sys.argv[3]) if len(sys.argv) > 3 else 4.0
big = float(sys.argv[4]) if len(sys.argv) > 4 else 70.0
pitch = (0.5 - (np.arange(H) + 0.5) / H) * 180
sky = sky_cand(a, specks=40) & (pitch[:, None] > pmin)
lab, n = ndimage.label(sky)
top = set(np.unique(lab[: H // 12])) - {0}
sky = np.isin(lab, list(top))
sky = ndimage.binary_erosion(sky, iterations=2)
pad = int(big * 3)


def nconv(v, m, s):
    vv = np.concatenate([v[:, -pad:], v, v[:, :pad]], 1); mm = np.concatenate([m[:, -pad:], m, m[:, :pad]], 1)
    w = ndimage.gaussian_filter(mm, s)
    o = np.stack([ndimage.gaussian_filter(vv[..., c] * mm, s) for c in range(3)], -1) / np.maximum(w, 1e-4)[..., None]
    return o[:, pad:-pad], w[:, pad:-pad]


m = sky.astype(np.float32)
loc, _ = nconv(a, m, 6)
smo, _ = nconv(a, m, big)
wf = ndimage.gaussian_filter(m, 2)[..., None]
out = a + (smo - loc) * wf
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
print("sky px", int(sky.sum()))
