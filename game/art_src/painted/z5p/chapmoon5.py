#!/usr/bin/env python3
"""CHAP-1: the stained glass must show the FULL moon (brief 65.1). The ceiling hides the top of the glass, so the
glass picture (inside the frame: cols 1980..2114, rows 792..976 of the 4096 pano) is moved down by SHIFT px; the
top band is refilled with the sky of the glass (row medians, owl and moon taken out) and the moon is drawn whole
(same place across, same size as the close-up cu_chap_glass: r ≈ 5 % of the glass height) with a lead outline.
  chapmoon5.py IN OUT [shift]"""
import sys
import cv2
import numpy as np

P = cv2.imread(sys.argv[1]).astype(np.float32)
S = int(sys.argv[3]) if len(sys.argv) > 3 else 20
c0, c1, r0, r1 = 1980, 2115, 792, 977          # glass inside the frame (r1 exclusive: lead/sill below)
g = P[r0:r1, c0:c1].copy()
out = P.copy()
# sky band rows of the glass: per-row median of the sky (moon cols 2000..2018, owl cols 2048..2078 left out)
keep = np.ones(c1 - c0, bool)
keep[2000 - c0:2018 - c0] = False
keep[2048 - c0:2078 - c0] = False
sky = np.median(g[:S + 6][:, keep], axis=1)          # (S+6, 3)
top = np.repeat(sky[6:6 + S][:, None, :], c1 - c0, axis=1)   # use rows below the very edge (cleaner)
# fine glass grain from the sky rows (high-pass), so the band is not flat
hp = g[6:6 + S] - cv2.GaussianBlur(g[6:6 + S], (0, 0), 3)
idx = np.arange(c1 - c0)
src = np.where(keep, idx, np.clip(idx - 34, 0, None))           # owl / moon columns borrow grain from the left
src = np.where(keep[src], src, np.clip(idx + 40, 0, c1 - c0 - 1))
hp = hp[:, src]
# lead lines in the moved-in sky band would be copies; damp strong dark lines out of the grain
hp = np.clip(hp, -12, 12)
top = top + 0.7 * hp
new = np.concatenate([top, g[:-S]], axis=0)
# take the old moon sliver out of the moved picture (it now sits at rows S..S+4): sky colour there
mr = slice(S - 2, S + 5); mc = slice(1999 - c0, 2019 - c0)
new[mr, mc] = np.median(g[4:10][:, keep], axis=(0, 1))
# the full moon
cx, cy, R = 2008 - c0, 794 + S - 7 - r0 + 0, 9.5    # centre col as painted; row so the disc sits clear of the top
cy = 806 - r0
yy, xx = np.mgrid[0:new.shape[0], 0:new.shape[1]].astype(np.float32)
d = np.hypot(xx - cx, yy - cy)
disc = np.clip(R - d + 0.5, 0, 1)[..., None]
limb = np.clip(1 - 0.18 * (d / R) ** 2, 0, 1)[..., None]
moon = np.array([226, 236, 240], np.float32) * limb       # BGR, pale cream like the painting's moon
new = new * (1 - disc) + moon * disc
ring = np.clip(1.2 - np.abs(d - R - 0.6), 0, 1)[..., None]
new = new * (1 - ring) + np.array([45, 48, 52], np.float32) * ring
out[r0:r1, c0:c1] = new
# the old moon's cut top showed above the glass (rows 786..791, on the frame head): frame colour from the left
L, Rr = P[780:792, 1992:1997].mean(axis=1), P[780:792, 2021:2026].mean(axis=1)
w = np.linspace(0, 1, 2021 - 1997)[None, :, None]
out[780:792, 1997:2021] = L[:, None, :] * (1 - w) + Rr[:, None, :] * w
cv2.imwrite(sys.argv[2], np.clip(out, 0, 255).astype(np.uint8))
