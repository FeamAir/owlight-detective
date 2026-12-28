#!/usr/bin/env python3
"""post13.py KIT LAYDIR — zone 13 (artist 2): touches on the layfix layers of VP-OBS-1 after QA r3 (in place).
- table_light: built from the kit's lit blockout (patch.png), highlights rolled off — the blurred points read
  (QA: «пересвеченный круг стола-экрана»);
- globe_pins: cut to the globe's outline (the dark disc in the painting, its convex hull) — no pin outside it;
- globe_face L / N: the owl toned to dull gilt with a dark engraved outline, so the small figure reads (same place);
- scope_lens: the glint less saturated and a little transparent (glass, not a ball)."""
import sys, numpy as np, cv2
from PIL import Image
K, D = sys.argv[1:3]
rd = lambda p, m="RGBA": np.asarray(Image.open(p).convert(m)).astype(np.float32)
sv = lambda a, p: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA").save(p)

n = "obs_table_light_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); P = rd(f"{K}/{n}/patch.png", "RGB"); al = rd(f"{K}/{n}/alpha.png", "L")
P = cv2.resize(P, (L.shape[1], L.shape[0])); x = P / 255.0
x = np.minimum(x, 0.5 + np.maximum(x - 0.5, 0) / (1 + 3 * np.maximum(x - 0.5, 0)))   # roll off
x = (0.85 * x + 0.15 * x.mean(-1, keepdims=True)) * np.array([1.0, 0.95, 0.85]) * 0.85
L[..., :3] = x * 255; L[..., 3] = cv2.resize(al, (L.shape[1], L.shape[0])); sv(L, f"{D}/{n}.png")

n = "obs_globe_pins_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); B = rd(f"{K}/{n}/painted.png", "RGB"); B = cv2.resize(B, (L.shape[1], L.shape[0]))
d = (B.mean(-1) < np.percentile(B.mean(-1), 45)).astype(np.uint8)
k, lab, st, _ = cv2.connectedComponentsWithStats(d)
big = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]); ys, xs = np.nonzero(lab == big)
hull = cv2.convexHull(np.stack([xs, ys], 1).astype(np.int32)); m = np.zeros(d.shape, np.uint8); cv2.fillConvexPoly(m, hull, 1)
m = cv2.GaussianBlur(cv2.erode(m, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0)
L[..., 3] *= m; sv(L, f"{D}/{n}.png")

for f in ("l", "n"):
    n = f"obs_globe_face_{f}_at_VP-OBS-1"
    L = rd(f"{D}/{n}.png"); a = L[..., 3] > 128; c = L[..., :3]
    lum = c.mean(-1, keepdims=True); yel = (c[..., 0] > c[..., 2] * 1.3) & a       # RGB: the owl's yellow body
    gilt = (0.35 * c + 0.65 * lum) * np.array([0.85, 0.68, 0.42]) * 0.8
    c = np.where(yel[..., None], gilt, c)
    edge = cv2.morphologyEx(yel.astype(np.uint8), cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)) > 0
    c = np.where(edge[..., None], c * 0.35, c)
    L[..., :3] = c; L[..., 3] = np.where(edge, np.maximum(L[..., 3], 220), L[..., 3]); sv(L, f"{D}/{n}.png")

n = "obs_scope_lens_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); c = L[..., :3]
L[..., :3] = (0.45 * c + 0.55 * c.mean(-1, keepdims=True)) * np.array([0.95, 1.0, 1.05]); L[..., 3] *= 0.8
sv(L, f"{D}/{n}.png")
print("ok")
