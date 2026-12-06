#!/usr/bin/env python3
"""The player's view of a panorama in Python (the same projection as scripts/core/pano_math.gd: by default
PROJECTION "B" — generalized Pannini, d = 0.8, the camera turns up/down; a viewpoint may have its own projection in
viewpoints.yaml — decision 52: the street is d 0.6, vertical squeeze 0.2, level camera with the pitch as a shift;
mode_of(vp) gives it, pass it as mode=…; vfov 75° on a 2340×1080 phone). Used by the panorama auto-checks (cut_check.py,
curve_check.py) to look at a panorama the way the owner sees it in the APK.

  view_dirs(cam_yaw, cam_pitch)        → unit directions (H, W, 3) of every screen pixel (local frame, -Z = yaw 0)
  sample(equirect, dirs, nearest)      → the screen image (bilinear for paintings, nearest for blockout labels)
  dir_to_screen(dirs, cam_yaw, …)      → screen (x, y) of directions (NaN behind the camera)
  frames(step=15)                      → the camera yaws of the sweep (0, 15, … 345)
  mode_of(vp)                          → {d, s, shift} of a viewpoint (viewpoints.yaml projection; PanoMath.view_mode)

  python3 game/tools/pano_view.py PANO.jpg --yaw 180 [--pitch 0] [--vp VP-ALLEY-1] [--out view.jpg]
Libraries: numpy, scipy, Pillow (BSD / HPND) — commercial use allowed.
"""
from __future__ import annotations

import argparse
import math
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

SCREEN = (2340, 1080)       # w, h — the owner's phone
VFOV = 75.0                 # panorama_view.gd vfov
PANNINI_D = 0.8             # pano_math.gd PROJECTIONS["B"]


def dir_from(yaw, pitch):
    y = np.radians(yaw)
    p = np.radians(pitch)
    return np.stack([np.sin(y) * np.cos(p), np.sin(p), -np.cos(y) * np.cos(p)], axis=-1)


def basis(cam_yaw: float, cam_pitch: float):
    f = dir_from(cam_yaw, cam_pitch)
    r = dir_from(cam_yaw + 90.0, 0.0)
    u = np.cross(r, f)
    return f, r, u


def _pannini_inv(x, d: float):
    """Plane X → (azimuth φ, S) at the middle row (pano_math.gd _pannini_inv)."""
    x = np.asarray(x, dtype=np.float64)
    if d <= 0.0:
        return np.arctan(x), np.sqrt(1.0 + x * x)
    k = x * x / ((d + 1.0) ** 2)
    c = (-k * d + np.sqrt(1.0 + k * (1.0 - d * d))) / (k + 1.0)
    return np.sign(x) * np.arccos(np.clip(c, -1.0, 1.0)), (d + 1.0) / (d + c)


def mode_of(vp: str | None) -> dict:
    """{d, s, shift} of a viewpoint — viewpoints.yaml `projection` (PanoMath.view_mode); absent — the default."""
    m = {"d": PANNINI_D, "s": 0.0, "shift": False}
    if not vp:
        return m
    import yaml
    f = Path(__file__).resolve().parent.parent / "data" / "world" / "viewpoints.yaml"
    for v in yaml.safe_load(f.read_text(encoding="utf-8"))["viewpoints"]:
        if v["id"] == vp:
            pj = v.get("projection") or {}
            m = {"d": float(pj.get("pannini", PANNINI_D)), "s": min(1.0, max(0.0, float(pj.get("squeeze", 0.0)))),
                 "shift": str(pj.get("pitch", "turn")) == "shift"}
    return m


def view_dirs(cam_yaw: float, cam_pitch: float = 0.0, size=SCREEN, vfov: float = VFOV, d: float = PANNINI_D,
              scale: float = 1.0, mode: dict | None = None) -> np.ndarray:
    """Directions of the screen pixels (pano_math.gd screen_to_dir). scale < 1 — a smaller image of the same view.
    mode — mode_of(vp): its d, vertical squeeze s and level camera (shift) override d."""
    sq, shift = 0.0, False
    if mode:
        d, sq, shift = float(mode["d"]), float(mode["s"]), bool(mode["shift"])
    w, h = int(round(size[0] * scale)), int(round(size[1] * scale))
    f, r, u = basis(cam_yaw, 0.0 if shift else cam_pitch)
    t = math.tan(math.radians(vfov) * 0.5)
    aspect = size[0] / size[1]
    nx = (np.arange(w) + 0.5) / w * 2.0 - 1.0
    ny = 1.0 - (np.arange(h) + 0.5) / h * 2.0
    px, py = np.meshgrid(nx * t * aspect, ny * t)
    if shift:
        py = py + math.tan(math.radians(cam_pitch))
    if d <= 0.0 and sq <= 0.0:
        dd = f + r * px[..., None] + u * py[..., None]
    else:
        phi, s = _pannini_inv(px, d)
        sy = (1.0 - sq) * s + sq / np.maximum(np.cos(phi), 1e-4)
        dd = f * np.cos(phi)[..., None] + r * np.sin(phi)[..., None] + u * (py / sy)[..., None]
    return dd / np.linalg.norm(dd, axis=-1, keepdims=True)


def dir_to_screen(dirs: np.ndarray, cam_yaw: float, cam_pitch: float = 0.0, size=SCREEN, vfov: float = VFOV,
                  d: float = PANNINI_D, scale: float = 1.0, mode: dict | None = None):
    """Directions (…, 3) → screen (x, y) in pixels of the (scaled) view; NaN behind the camera (dir_to_screen)."""
    sq, shift = 0.0, False
    if mode:
        d, sq, shift = float(mode["d"]), float(mode["s"]), bool(mode["shift"])
    f, r, u = basis(cam_yaw, 0.0 if shift else cam_pitch)
    z = dirs @ f
    x = dirs @ r
    y = dirs @ u
    with np.errstate(invalid="ignore", divide="ignore"):
        if d > 0.0 or sq > 0.0:
            hn = np.sqrt(x * x + z * z)
            c = z / hn
            s = (d + 1.0) / (d + c) if d > 0.0 else 1.0 / c
            px = s * x / hn
            py = (y / hn) * ((1.0 - sq) * s + sq / np.maximum(c, 1e-4))
        else:
            px, py = x / z, y / z
        if shift:
            py = py - math.tan(math.radians(cam_pitch))
        t = math.tan(math.radians(vfov) * 0.5)
        aspect = size[0] / size[1]
        w, h = size[0] * scale, size[1] * scale
        sx = (px / (t * aspect) + 1.0) * 0.5 * w - 0.5
        sy = (1.0 - py / t) * 0.5 * h - 0.5
    bad = z <= 0.01
    return np.where(bad, np.nan, sx), np.where(bad, np.nan, sy)


def eq_coords(dirs: np.ndarray, width: int):
    """Directions → fractional equirect pixel (x, y) (u = 0.5 + yaw/360, v = 0.5 − pitch/180)."""
    yaw = np.degrees(np.arctan2(dirs[..., 0], -dirs[..., 2]))
    pitch = np.degrees(np.arcsin(np.clip(dirs[..., 1], -1.0, 1.0)))
    x = np.mod(yaw / 360.0 + 0.5, 1.0) * width - 0.5
    y = (0.5 - pitch / 180.0) * (width // 2) - 0.5
    return x, y


def sample(eq: np.ndarray, dirs: np.ndarray, nearest: bool = False) -> np.ndarray:
    """Equirect (H, W[, C]) → screen image along dirs (x wraps around)."""
    hh, ww = eq.shape[:2]
    x, y = eq_coords(dirs, ww)
    if nearest:
        xi = np.mod(np.round(x).astype(int), ww)
        yi = np.clip(np.round(y).astype(int), 0, hh - 1)
        return eq[yi, xi]
    # pad one column on each side for the wrap, then bilinear
    pad = np.concatenate([eq[:, -1:], eq, eq[:, :1]], axis=1)
    coords = [np.clip(y, 0, hh - 1), x + 1.0]
    if eq.ndim == 2:
        return ndimage.map_coordinates(pad.astype(np.float32), coords, order=1, mode="nearest")
    return np.stack([ndimage.map_coordinates(pad[..., c].astype(np.float32), coords, order=1, mode="nearest")
                     for c in range(eq.shape[2])], axis=-1)


def frames(step: float = 15.0) -> list[float]:
    return [float(a) for a in np.arange(0.0, 360.0, step)]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("pano")
    ap.add_argument("--yaw", type=float, default=0.0)
    ap.add_argument("--pitch", type=float, default=0.0)
    ap.add_argument("--scale", type=float, default=1.0)
    ap.add_argument("--out", default="view.jpg")
    ap.add_argument("--vp", default="", help="viewpoint id: its projection (viewpoints.yaml), as in the game")
    a = ap.parse_args()
    eq = np.asarray(Image.open(a.pano).convert("RGB"))
    img = sample(eq, view_dirs(a.yaw, a.pitch, scale=a.scale, mode=mode_of(a.vp) if a.vp else None))
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(a.out, quality=90)
    print(a.out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
