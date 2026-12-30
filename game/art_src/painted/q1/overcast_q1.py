#!/usr/bin/env python3
"""Quality pass B, zone 1: the lake side under the canon light (slice-01-spec 3.5: «холодный, туман над водой»;
the director, 03.12: the pier overcast and wet, the coat's cloth stays dry — it is the clue).

No AI ($0). 1) Overcast grade: low sun gone — warm highlights cooled and flattened, contrast of lit/shaded faces
lowered, the whole picture a little cooler and greyer. 2) --wet: the boards and rails of the pier darker and richer,
with a soft sheen of the grey sky on them, stronger toward the horizon (grazing angle). Light things (the coat, the
lifebuoy, the bucket) are left out of the wet pass by their lightness; --keep x0,y0,x1,y1 boxes are left out of both.

  overcast_q1.py IN.jpg FX.png OUT.jpg [--k 1.0] [--wet] [--keep x0,y0,x1,y1 ...]
"""
import argparse
import numpy as np
from PIL import Image
from scipy import ndimage
import cv2


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("fx"); ap.add_argument("out")
    ap.add_argument("--k", type=float, default=1.0, help="strength of the overcast grade 0…1")
    ap.add_argument("--wet", action="store_true")
    ap.add_argument("--keep", nargs="*", default=[])
    ap.add_argument("--dry", nargs="*", default=[], help="x0,y0,x1,y1 boxes left out of the wet pass only")
    ap.add_argument("--seed", type=int, default=3)
    ap.add_argument("--wrapfix", type=int, default=0, help="rows from here down: a bright ridge at the 0/360 join smoothed (±8 px)")
    a = ap.parse_args()
    rgb = np.asarray(Image.open(a.src).convert("RGB")).astype(np.float32) / 255
    H, W = rgb.shape[:2]
    fx = np.asarray(Image.open(a.fx).convert("RGB").resize((W, H), Image.BILINEAR)).astype(np.float32) / 255
    water, sky = fx[..., 0], fx[..., 1]
    lab = cv2.cvtColor(rgb, cv2.COLOR_RGB2LAB)
    L, A, B = lab[..., 0], lab[..., 1], lab[..., 2]
    k = a.k
    # 1) overcast: local contrast of light (sun vs shade) down, warm chroma down, a cooler white
    base = ndimage.gaussian_filter(L, 40)
    detail = L - base
    Lm = np.average(L, weights=1 - sky + 1e-3)
    base2 = base + (Lm - base) * 0.22 * k
    nL = base2 + detail * (1 - 0.12 * k)
    warm = np.clip(B / 40, 0, 1) * np.clip((L - 35) / 40, 0, 1)   # sunlit warm faces
    nB = B * (1 - 0.30 * k) - 6 * k * warm - 1.5 * k
    nA = A * (1 - 0.22 * k)
    nL = nL - 4 * k * warm
    out = np.stack([nL, nA, nB], -1)
    # 2) wet wood
    if a.wet:
        pitch = 90.0 - (np.arange(H) + 0.5) * 180.0 / H
        Pg = np.repeat(pitch[:, None], W, 1)
        hue = np.degrees(np.arctan2(B, A)) % 360
        chroma = np.hypot(A, B)
        wood = ((hue > 35) & (hue < 95) & (chroma > 2.5) & (L < 70) & (Pg < -12) & (water < 0.35) & (sky < 0.3)).astype(np.float32)
        green = (hue > 95) & (hue < 170) & (chroma > 10)
        wood[green] = 0
        wood = ndimage.binary_closing(ndimage.binary_opening(wood > 0.5, iterations=2), iterations=4)
        for box in a.dry:
            x0, y0, x1, y1 = (int(v) for v in box.split(","))
            wood[y0:y1, x0:x1] = False
        wood = ndimage.gaussian_filter(wood.astype(np.float32), 2.0) * np.clip((70 - L) / 8, 0, 1)
        rng = np.random.default_rng(a.seed)
        def pnoise(sig):  # periodic in x: no seam at 0/360
            z = ndimage.gaussian_filter(rng.standard_normal((H // 4, W // 4)).astype(np.float32), sig, mode="wrap")
            z = ndimage.zoom(z / (z.std() + 1e-6), 4, order=1, mode="grid-wrap")[:H, :W]
            return z
        patch = np.clip(0.45 + 0.4 * pnoise((6, 24)), 0, 1)
        fres = np.clip(1.0 - (-Pg - 12) / 60, 0.2, 1.0) ** 1.5
        wl = out[..., 0] * 0.74 - 2.0
        wa, wb = out[..., 1] * 1.08, out[..., 2] * 1.05
        sheen = 0.36 * patch * fres
        sky_L, sky_A, sky_B = 74.0, -1.0, -4.0
        wl = wl * (1 - sheen) + sky_L * sheen
        wa = wa * (1 - sheen) + sky_A * sheen
        wb = wb * (1 - sheen) + sky_B * sheen
        out[..., 0] = out[..., 0] * (1 - wood) + wl * wood
        out[..., 1] = out[..., 1] * (1 - wood) + wa * wood
        out[..., 2] = out[..., 2] * (1 - wood) + wb * wood
    res = np.clip(cv2.cvtColor(out.astype(np.float32), cv2.COLOR_LAB2RGB), 0, 1)
    for box in a.keep:
        x0, y0, x1, y1 = (int(v) for v in box.split(","))
        m = np.zeros((H, W), np.float32); m[y0:y1, x0:x1] = 1
        m = ndimage.gaussian_filter(m, 6)[..., None]
        res = res * (1 - m) + rgb * m
    if a.wrapfix:
        r = 8
        lft, rgt = res[a.wrapfix:, W - r - 1], res[a.wrapfix:, r]
        for i in range(2 * r):
            t = (i + 1) / (2 * r + 1)
            x = (W - r + i) % W
            res[a.wrapfix:, x] = lft * (1 - t) + rgt * t
    Image.fromarray((res * 255 + 0.5).astype(np.uint8)).save(a.out, quality=95)


if __name__ == "__main__":
    main()
