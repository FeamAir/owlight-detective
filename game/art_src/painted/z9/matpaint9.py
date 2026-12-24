#!/usr/bin/env python3
"""Zone 9 (first artist): an object painted on its own blockout shape — the blockout's pixels give the exact
outline and the light; a material photograph (tex/*.jpg) laid on each face by the face's world position and
normal gives the grain, the pile, the sheen. Used where Kontext re-draws a simple blockout shape into another piece
of furniture (the boudoir's secretaire, dressing table, armchair).
  matpaint9.py PANO.png BLOCKOUT.png GEO.npz OUT.png OBJ:MATERIAL[:R,G,B] ...
MATERIAL: walnut | velvet | brass | grain (the blockout's colour, a fine grain only) | keep (the blockout as it is)
R,G,B: a colour multiplier on the blockout's colour (default 1,1,1)."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = Path(__file__).resolve().parent
src, blk, geo, out = sys.argv[1:5]
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
B = np.asarray(Image.open(blk).convert("RGB"), np.float32)
z = np.load(geo); H, W = A.shape[:2]
P = np.nan_to_num(z["xyz"]); N = z["normal"]
# normals are blank at depth steps: take the nearest valid one
bad = ~np.isfinite(N).all(-1)
if bad.any():
    idx = nd.distance_transform_edt(bad, return_distances=False, return_indices=True)
    N = N[idx[0], idx[1]]
N = np.nan_to_num(N)
rng = np.random.default_rng(5)
fine = nd.gaussian_filter(rng.normal(0, 1, (H, W)).astype(np.float32), 0.7, mode=("nearest", "wrap")); fine /= fine.std()


def tex(name, metres):
    t = np.asarray(Image.open(HERE / "tex" / f"{name}.jpg").convert("RGB"), np.float32) / 255.0
    lo = np.stack([nd.gaussian_filter(t[..., k], 60, mode="wrap") for k in range(3)], -1)
    t = t / np.maximum(lo, 1e-3)                                   # its own uneven light divided out
    return t / t.reshape(-1, 3).mean(0), t.shape[0] / metres


def tri(T, s, m):
    """triplanar: the texture on each face by its dominant normal; vertical faces with the grain upright."""
    n = np.abs(N[m]); p = P[m]
    ax = np.argmax(n, -1)
    u = np.where(ax == 0, p[:, 2], p[:, 0]); v = np.where(ax == 1, p[:, 2], -p[:, 1])
    res = np.stack([nd.map_coordinates(T[..., k], [(v * s) % T.shape[0], (u * s) % T.shape[1]], order=1, mode="grid-wrap")
                    for k in range(3)], -1)
    return res


O = A.copy()
for spec in sys.argv[5:]:
    parts = spec.split(":")
    obj, mat = parts[0], parts[1]
    mul = np.array([float(x) for x in parts[2].split(",")]) if len(parts) > 2 else np.ones(3)
    m = np.zeros((H, W), bool)
    for o in obj.split("+"):
        m |= z["o_" + o]
    if not m.any():
        print("empty", obj); continue
    b = B[m]
    if mat == "keep":
        new = b
    elif mat == "grain":
        new = b * mul * (1 + 0.012 * fine[m])[:, None]
    elif mat == "brass":
        lum = b.mean(-1, keepdims=True)
        new = lum * np.array([1.25, 1.02, 0.62]) * mul * (1 + 0.03 * fine[m])[:, None]
    else:
        T, s = tex(mat, 1.0 if mat == "walnut" else 0.35)
        g = tri(T, s, m)
        k = 0.5 if mat == "walnut" else 0.6
        new = b * mul * (1 + (g - 1) * k) * (1 + 0.02 * fine[m])[:, None]
    if mat in ("walnut", "velvet"):
        # the small bright parts inside the object (brass knobs, a lamp's shade, the inlay band) stay as they are
        lum = b.mean(-1); hi = lum > 1.7 * np.median(lum)
        new[hi] = b[hi] * (1 + 0.02 * fine[m][hi])[:, None]
    full = A.copy(); full[m] = new
    O = np.where(m[..., None], full, O)
    print(obj, mat, int(m.sum()))
Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
