#!/usr/bin/env python3
"""Round 5: effect mask of a painted panorama re-derived from the painting (the blockout mask no longer matches it:
fog and ripples drawn over the pier deck and the hut read as a grey ghost band).
python3 fx_from_paint.py PANO.jpg OLD_FX.png OUT_FX.png
R water = the blockout water, minus the painted deck/railings/huts near the camera, lowered in the horizon band;
G sky = the painting's own sky (smooth, bright, above each column's skyline);
B crowns = the blockout crowns only where the painting has foliage (textured, green/orange)."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, __file__.rsplit("/", 1)[0])
from fixlib import sky_cand, skyline_keep

pano = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
old = np.asarray(Image.open(sys.argv[2]).convert("RGB"), np.float32) / 255.0
h, w = old.shape[:2]
H, W = pano.shape[:2]
cand = sky_cand(pano)
sky = cand & ~skyline_keep(pano, cand, margin=0)
sky_s = np.asarray(Image.fromarray((sky * 255).astype(np.uint8)).resize((w, h), Image.BOX), np.float32) / 255.0
a = np.asarray(Image.fromarray(pano.astype(np.uint8)).resize((w, h), Image.BOX), np.float32)
lum = a.mean(-1)
mx, mn = a.max(-1), a.min(-1)
sat = (mx - mn) / np.maximum(mx, 1)
sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 3) - ndimage.uniform_filter(lum, 3) ** 2, 0))
wood = (a[..., 0] - a[..., 2] > 28) & (sat > 0.22) & (lum > 30) & (lum < 210)
wood = ndimage.binary_opening(wood, iterations=1)
wood = ndimage.binary_dilation(wood, iterations=1)
rows = np.arange(h)[:, None]
pitch = 90.0 - (rows + 0.5) * 180.0 / h
# near the camera (below -16°) the deck, the railings and the huts are not water; further down the lake the warm
# reflections look like wood to the colour test, so there the blockout water stays
near = pitch < -16
# the horizon band, where the engine's fog wisps are drawn over the water: water weight lowered (the painting has its
# own haze there; full-strength wisps over it read as a grey ghost band)
band = 0.35 + 0.65 * np.clip((np.abs(pitch + 6.0) - 8.0) / 6.0, 0, 1)
R = old[..., 0] * np.where(near, ~wood, True) * (rows > h // 2 - 2) * band
R = ndimage.gaussian_filter(R, 0.8)
G = np.clip(sky_s, 0, 1)
G = ndimage.gaussian_filter(G, 0.8)
foliage = (sd > 4) & (((a[..., 1] > a[..., 2] + 8)) | ((a[..., 0] - a[..., 2] > 40) & (sat > 0.35)))
B = old[..., 2] * ndimage.gaussian_filter(foliage.astype(np.float32), 1.0)
out = np.dstack([R, G, B])
Image.fromarray(np.clip(out * 255, 0, 255).astype(np.uint8)).save(sys.argv[3])
print("fx mask from the painting:", sys.argv[3], "water %.3f sky %.3f crowns %.3f" % (R.mean(), G.mean(), B.mean()))
