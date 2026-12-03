#!/usr/bin/env python3
"""Round 9 (artist): gradient-domain seam removal for a seqpaint2 canvas — no AI.

Exposure steps between views live in the low-frequency part of the image gradient across the view borders. In a band
around every border between two views (owner map as in seqpaint2), the smooth part of the gradient (Gaussian σ=10)
is removed, detail stays; the image is rebuilt from the edited gradients with a weak pull to the original colours
(screened Poisson, solved with FFT; horizontal wrap is periodic, vertical mirrored). The steps become gentle
transitions spread over the whole view instead of lines.

  seamfix.py ROOT CFG.json CANVAS.png OUT.png [band_px=40] [lam=2e-5] [BASE.jpg]
  BASE: pixels the canvas never painted (CANVAS.done.npy false, eroded 12 px) come from BASE (e.g. the previous
  panorama: its zenith and nadir), and the border to it is treated like a view border.
"""
import json, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gaincomp import owners  # noqa: E402


def main():
    root, cfg = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text())
    can = np.asarray(Image.open(sys.argv[3]).convert("RGB"), np.float32)
    band = float(sys.argv[5]) if len(sys.argv) > 5 else 40.0
    lam = float(sys.argv[6]) if len(sys.argv) > 6 else 2e-5
    own = owners(root, cfg)
    dn = Path(sys.argv[3] + ".done.npy")
    if dn.exists():
        own[~np.load(dn)] = -1
    H, W = own.shape
    if len(sys.argv) > 7:
        base = np.asarray(Image.open(sys.argv[7]).convert("RGB").resize((W, H)), np.float32)
        newer = ndimage.binary_erosion(own >= 0, iterations=12)
        can = np.where(newer[..., None], can, base)
        own = np.where(newer, own, len(cfg["views"])).astype(own.dtype)
    bx = own != np.roll(own, -1, 1)
    by = np.zeros_like(bx); by[:-1] = own[:-1] != own[1:]
    valid = own >= 0
    bx &= valid & np.roll(valid, -1, 1)
    by[:-1] &= valid[:-1] & valid[1:]
    border = bx | by
    dist = ndimage.distance_transform_edt(~border)
    wb = np.clip(1 - dist / band, 0, 1)                   # 1 at the border → 0 at band px
    wb = (wb * wb * (3 - 2 * wb)).astype(np.float32)
    out = np.empty_like(can)
    ky = np.fft.fftfreq(2 * H)[:, None]; kx = np.fft.fftfreq(W)[None, :]
    eig = (2 - 2 * np.cos(2 * np.pi * ky)) + (2 - 2 * np.cos(2 * np.pi * kx))
    for c in range(3):
        f = can[..., c]
        gx = np.roll(f, -1, 1) - f
        gy = np.zeros_like(f); gy[:-1] = f[1:] - f[:-1]
        gx -= wb * ndimage.gaussian_filter(gx, 10, mode="wrap")
        gy -= wb * ndimage.gaussian_filter(gy, 10, mode="nearest")
        div = gx - np.roll(gx, 1, 1)
        div += gy - np.concatenate([np.zeros((1, W), np.float32), gy[:-1]], 0)
        # mirror vertically → periodic; solve (lam + L) u = lam f - div   (L = −Δ)
        F = np.concatenate([f, f[::-1]], 0)
        D = np.concatenate([div, div[::-1]], 0)
        rhs = np.fft.fft2(lam * F - D)
        u = np.fft.ifft2(rhs / (lam + eig)).real[:H]
        out[..., c] = u
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[4])


if __name__ == "__main__":
    main()
