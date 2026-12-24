#!/usr/bin/env python3
"""pano_paint.py SPEC.py BLOCKOUT.jpg GEO.npz OUT.jpg — zone 10 panoramas (second artist).
Kontext recomposed every view of these rooms (log rows 1–20), so the panoramas are painted in world space instead:
each pixel keeps the blockout's light (its luminance over the median of its surface class) and takes its albedo from
a procedural material evaluated at the pixel's 3D point (wtex.py), so bricks, flags and boards are fixed to the walls
and agree between every view and with the close-ups. Classes come from the blockout geometry (obj ids and normals,
geo10.py); borders between classes are blended at sub-pixel weight. The SPEC module lists the classes:
classify(g) -> {name: mask at analysis width}, paint(name, X, Y, Z, N, blk) -> albedo BGR at full width, and
finish(out, blk, g) for room-specific touches."""
import sys, importlib.util
import numpy as np, cv2
spec_path, blk_path, geo_path, out_path = sys.argv[1:5]
sp = importlib.util.spec_from_file_location("roomspec", spec_path); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
B = cv2.imread(blk_path).astype(np.float32); H, W = B.shape[:2]
g = dict(np.load(geo_path)); h, w = g["mesh"].shape
up = lambda a, it=cv2.INTER_LINEAR: cv2.resize(a.astype(np.float32), (W, H), interpolation=it)
g['_blk'] = cv2.resize(B, (w, h), interpolation=cv2.INTER_AREA)
classes = S.classify(g)                                   # name -> bool (h, w); disjoint; the rest keeps the blockout
X, Y, Z = (up(np.nan_to_num(g["xyz"][..., k])) for k in range(3))
N = np.stack([up(g["normal"][..., k], cv2.INTER_NEAREST) for k in range(3)], -1)
L = cv2.cvtColor(np.clip(B, 0, 255).astype(np.uint8), cv2.COLOR_BGR2GRAY).astype(np.float32) + 1.0
out = np.zeros_like(B); wsum = np.zeros((H, W), np.float32)
for name, m in classes.items():
    if not m.any():
        continue
    wt = cv2.GaussianBlur(up(m), (0, 0), 0.8)
    hard = up(m, cv2.INTER_NEAREST) > 0.5
    med = np.median(L[hard]) if hard.any() else 1.0
    gamma = getattr(S, "GAMMA", {}).get(name, 1.25)
    r = L / med
    sm = getattr(S, "SMOOTH", {}).get(name, 0)
    if sm:                                    # the blockout's faceted light and flat decals: smoothed inside the class only
        hm = hard.astype(np.float32)
        r = cv2.GaussianBlur(r * hm, (0, 0), sm) / np.maximum(cv2.GaussianBlur(hm, (0, 0), sm), 1e-3)
    if hasattr(S, "shade"):
        r = S.shade(name, X, Y, Z, N, r)
    shade = (r ** gamma) / (1 + 0.25 * np.maximum(r - 1, 0) ** 2)      # soft shoulder: no blown halos round the bulbs
    alb = S.paint(name, X, Y, Z, N, B, hard)
    out += alb * shade[..., None] * wt[..., None]; wsum += wt
rest = np.clip(1 - wsum, 0, 1)[..., None]
out = out / np.maximum(wsum, 1e-6)[..., None] * (1 - rest) + S.keep(B) * rest
out = S.finish(out, B, L, (X, Y, Z, N), {k: up(v, cv2.INTER_NEAREST) > 0.5 for k, v in classes.items()})
rng = np.random.default_rng(10)
out += rng.normal(0, 1.6, (H, W))[..., None]
cv2.imwrite(out_path, np.clip(out, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 93])
print("ok", out_path)
