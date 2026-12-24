#!/usr/bin/env python3
"""Zone 8, plan block 4: how a day panorama looks in the evening of zone 8 — its patch layers drawn where the
engine draws them (patch_layers.yaml cam → PanoMath.cam_frame / sprite_dir), then the evening tone of
pano_evening.gdshader (exposure, warmth, the cold-window dim, lamps kept; the screen-space floor and corner shadow
on each view). For the before / after sheets and the check of the eve_* layers.

  eveprev.py VP OUT.jpg "yaw:pitch:fov,…" [--layers eve_a,eve_b] [--day]   (--day: no tone, no layers = as painted)
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from eve8 import GAME, PANO, W, H, to_view  # noqa: E402


def dirs():
    u = (np.arange(W) + 0.5) / W
    v = (np.arange(H) + 0.5) / H
    yaw, pitch = np.meshgrid((u - 0.5) * 2 * math.pi, (0.5 - v) * math.pi)
    return np.stack([np.sin(yaw) * np.cos(pitch), np.sin(pitch), -np.cos(yaw) * np.cos(pitch)], -1)


def put_layer(A, D, ent, img):
    c = ent["cam"]
    y, p = math.radians(c["yaw"]), math.radians(c["pitch"])
    f = np.array([math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p)])
    r = np.cross(f, [0, 1.0, 0]); r /= np.linalg.norm(r); up = np.cross(r, f)
    df = D @ f
    x = (D @ r) / np.where(df > 1e-6, df, 1e-6)
    yy = (D @ up) / np.where(df > 1e-6, df, 1e-6)
    u0, v0, u1, v1 = c["rect"]
    ux = (((x / c["tx"]) + 1) / 2 - u0) / (u1 - u0)
    vy = (((1 - yy / c["ty"]) / 2) - v0) / (v1 - v0)
    ok = (df > 0) & (ux >= 0) & (ux < 1) & (vy >= 0) & (vy < 1)
    ih, iw = img.shape[:2]
    xi = np.clip((ux[ok] * iw).astype(int), 0, iw - 1)
    yi = np.clip((vy[ok] * ih).astype(int), 0, ih - 1)
    px = img[yi, xi].astype(np.float32)
    a = px[:, 3:4] / 255.0
    A[ok] = A[ok] * (1 - a) + px[:, :3] * a


def tone(v):
    """pano_evening.gdshader on one view (sRGB 0..255 → 0..255)."""
    src = np.clip(v / 255.0, 0, 1)
    lin = src ** 2.2 * 2 ** -1.2 * np.array([1.10, 0.95, 0.76])
    mx = src.max(-1)
    ss = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((x - a) / (b - a), 0, 1))
    cold = ss(0.5, 0.85, mx) * (1 - ss(-0.03, 0.04, src[..., 0] - src[..., 2]))
    lum = lin @ np.array([0.2126, 0.7152, 0.0722])
    lin = lin * (1 - cold[..., None]) + (lum[..., None] * np.array([0.8, 0.9, 1.15]) * 0.45) * cold[..., None]
    h, w = v.shape[:2]
    qy, qx = np.meshgrid(np.linspace(-1, 1, h), np.linspace(-1, 1, w), indexing="ij")
    low = ss(0.15, 1.0, qy)
    corner = ss(0.55, 1.35, np.hypot(qx * 0.85, qy))
    lin *= ((1 - 0.32 * low) * (1 - 0.28 * corner))[..., None]
    eve = lin ** (1 / 2.2)
    warmth = ss(0.04, 0.22, src[..., 0] - src[..., 2])
    key = np.maximum(ss(0.8, 0.96, mx) * warmth, ss(0.7, 0.88, mx) * ss(0.3, 0.5, src[..., 0] - src[..., 2]) * 0.55)
    lamp = np.minimum(src * np.array([1.0, 0.98, 0.93]), 1)
    out = eve * (1 - key[..., None]) + lamp * key[..., None]
    return np.clip(out, 0, 1) * 255


def main():
    vp, out, spec = sys.argv[1], sys.argv[2], sys.argv[3]
    day = "--day" in sys.argv
    only = None
    if "--layers" in sys.argv:
        only = set(sys.argv[sys.argv.index("--layers") + 1].split(","))
    A = np.asarray(Image.open(GAME / "assets" / "pano" / f"{PANO[vp]}.jpg").convert("RGB"), np.float32).copy()
    if not day:
        D = dirs()
        L = yaml.safe_load((GAME / "data" / "world" / "patch_layers.yaml").read_text(encoding="utf-8"))["patches"]
        for pid, e in L.items():
            if only is not None and pid not in only:
                continue
            for sh in e.get("shown_in", []):
                if sh.get("vp") == vp:
                    img = np.asarray(Image.open(GAME / "assets" / "patches" / f"{sh['image']}.png").convert("RGBA"))
                    put_layer(A, D, sh, img)
    views = []
    for s in spec.split(","):
        y, p, fov = (float(x) for x in s.split(":"))
        t = math.tan(math.radians(fov / 2))
        v = to_view(A, y, p, t, t, 480, 480)
        views.append(v if day else tone(v))
    Image.fromarray(np.clip(np.concatenate(views, 1), 0, 255).astype(np.uint8)).save(out, quality=88)


if __name__ == "__main__":
    main()
