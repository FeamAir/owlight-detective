#!/usr/bin/env python3
"""Zone 7 (first artist): the attic knee walls (whole height) from the rich base — the material pass
read their top as a brick band (the blockout has plaster to the plate) and spread brick onto the far shelves.
  kneeblend7.py COMP.png RICH.png geo_arch.npz OUT.png   (again with SHELVES_ONLY=1 after chain_arch)"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

comp, rich, geo, out = sys.argv[1:5]
C = np.asarray(Image.open(comp).convert("RGB"), np.float32)
R = np.asarray(Image.open(rich).convert("RGB"), np.float32)
PAD = 128                                                           # wrap the 0/360 join so the blurs run across it
wp = lambda a: np.concatenate([a[:, -PAD:], a, a[:, :PAD]], 1)
z0 = np.load(geo)
class Z(dict):
    files = z0.files
z = Z({k: wp(z0[k]) for k in z0.files})
C, R = wp(C), wp(R)
M = z["mesh"]; P = np.nan_to_num(z["xyz"]); N = np.nan_to_num(z["normal"])
y = P[..., 1]
m = np.isin(M, [7126, 7127, 7128, 7129]) & (np.abs(N[..., 1]) < 0.3) & (y > 7.62) & ~z["o_attic_roof"]
for k in z.files:
    if k.startswith("o_") and k != "o_attic_roof":
        m &= ~z[k]
lower = m & (y > 8.0) & (y < 8.8)                                  # tone from the material pass's own plaster
a = nd.gaussian_filter(m.astype(np.float32), 2.0)
a = np.where(m, np.maximum(a, 0.5), a) * nd.binary_dilation(m, iterations=4)
a = np.clip(a * 1.6, 0, 1)[..., None]
Rs = np.stack([nd.gaussian_filter(R[..., c], 25) for c in range(3)], -1)
g = (C[lower].mean(0) + 1) / (Rs[lower].mean(0) + 1)
S = Rs * g + (R - Rs) * 0.35                                       # the base's light, the plaster's tone, calmer grain
O = C * (1 - a) + S * a if not __import__("os").environ.get("SHELVES_ONLY") else C.copy()   # SHELVES_ONLY=1: after the object chain
# the far shelves beside the chimney: the material pass spread the brick onto them — those back from the base
ids, cnt = np.unique(M, return_counts=True)
small = np.isin(M, [i for i, c in zip(ids, cnt) if 0 < c <= 8000 and i not in (7154, 7155, 7162, 1209)])
objs = np.zeros(M.shape, bool)
for k in z.files:
    if k.startswith("o_") and k not in ("o_shelves", "o_attic_roof"):   # puzzle objects stay as painted
        objs |= z[k]
sh = small & ~objs & (y > 7.55) & (y < 9.05) & (O[..., 0] - O[..., 1] > 35)
sh = nd.binary_dilation(sh, iterations=2) & small & ~objs
b = np.clip(nd.gaussian_filter(sh.astype(np.float32), 1.0) * 1.5, 0, 1)[..., None]
O = O * (1 - b) + R * b
O = O[:, PAD:-PAD]
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
print("ok", out, int(m.sum()), g.round(3), "shelves back", int(sh.sum()))
