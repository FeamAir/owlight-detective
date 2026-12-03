#!/usr/bin/env python3
"""Round 9 (artist): gradient-domain removal of hand-given vertical seams (as seamfix.py, but the borders are
given: lines at fixed yaw between two pitches, where two old views meet with different exposure).
  seamlines.py IN OUT "yaw:p0:p1;…" [band_px=40] [lam=2e-5]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

can = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = can.shape[:2]
band = float(sys.argv[4]) if len(sys.argv) > 4 else 40.0
lam = float(sys.argv[5]) if len(sys.argv) > 5 else 2e-5
border = np.zeros((H, W), bool)
for s in sys.argv[3].split(";"):
    yaw, p0, p1 = map(float, s.split(":"))
    x = int((0.5 + yaw / 360) * W)
    border[int((0.5 - p1 / 180) * H):int((0.5 - p0 / 180) * H), x] = True
dist = ndimage.distance_transform_edt(~border)
wb = np.clip(1 - dist / band, 0, 1)
wb = (wb * wb * (3 - 2 * wb)).astype(np.float32)
ky = np.fft.fftfreq(2 * H)[:, None]; kx = np.fft.fftfreq(W)[None, :]
eig = (2 - 2 * np.cos(2 * np.pi * ky)) + (2 - 2 * np.cos(2 * np.pi * kx))
out = np.empty_like(can)
for c in range(3):
    f = can[..., c]
    gx = np.roll(f, -1, 1) - f
    gy = np.zeros_like(f); gy[:-1] = f[1:] - f[:-1]
    gx -= wb * ndimage.gaussian_filter(gx, 10, mode="wrap")           # soft ramps across the seams
    hard = ndimage.binary_dilation(border, structure=np.ones((1, 7), bool))
    gx = np.where(hard, (np.roll(gx, 6, 1) + np.roll(gx, -6, 1)) / 2, gx)  # the step itself: neighbours' slope
    div = gx - np.roll(gx, 1, 1)
    div += gy - np.concatenate([np.zeros((1, W), np.float32), gy[:-1]], 0)
    F = np.concatenate([f, f[::-1]], 0); D = np.concatenate([div, div[::-1]], 0)
    out[..., c] = np.fft.ifft2(np.fft.fft2(lam * F - D) / (lam + eig)).real[:H]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
