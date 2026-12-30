#!/usr/bin/env python3
"""Quality pass B, zone 1: a painted overcast sky above ~30° instead of the plain gradient (revisit: «небо выше 35°»).

No AI ($0). A soft cloud layer is built on a flat sky plane (so it has no seam at 0/360 and no pinch at the zenith),
then laid over the panorama only where the pixel IS sky: the fx sky mask (G) and the colour of the pixel close to the
smoothed sky around it (branches, roofs, the tower keep their pixels). Strength ramps in from pitch LO to HI.

  sky_q1.py IN.jpg FX.png OUT.jpg [--seed N] [--amp 0.09] [--lo 22] [--hi 38]
"""
import argparse
import numpy as np
from PIL import Image
from scipy import ndimage


def fbm(n, octaves, seed, base=6):
    rng = np.random.default_rng(seed)
    out = np.zeros((n, n), np.float32)
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        k = base * 2 ** o
        g = rng.standard_normal((k + 3, k + 3)).astype(np.float32)
        z = ndimage.zoom(g, n / k, order=3)[:n, :n]
        out += amp * z
        tot += amp
        amp *= 0.55
    out /= tot
    return (out - out.mean()) / (out.std() + 1e-6)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("fx"); ap.add_argument("out")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--amp", type=float, default=0.09)
    ap.add_argument("--lo", type=float, default=22.0)
    ap.add_argument("--hi", type=float, default=38.0)
    ap.add_argument("--base", type=int, default=10)
    a = ap.parse_args()
    im = np.asarray(Image.open(a.src).convert("RGB")).astype(np.float32) / 255
    H, W = im.shape[:2]
    fx = Image.open(a.fx).convert("RGB").resize((W, H), Image.BILINEAR)
    sky_m = np.asarray(fx).astype(np.float32)[..., 1] / 255
    rows = H // 2  # only the upper half is touched
    pitch = 90.0 - (np.arange(rows) + 0.5) * 180.0 / H
    yaw = (np.arange(W) + 0.5) * 2 * np.pi / W
    P, Y = np.meshgrid(np.radians(pitch), yaw, indexing="ij")
    # flat cloud plane at height 1: horizontal distance = cot(pitch)
    r = np.cos(P) / np.maximum(np.sin(P), 0.05)
    u, v = r * np.sin(Y), r * np.cos(Y)
    N = 2048
    span = 3.0  # plane half-size covered by the noise texture (pitch ≥ ~18°; below LO nothing is laid)
    big = fbm(N, 6, a.seed, base=a.base)
    wx = fbm(N, 3, a.seed + 1, base=4) * 0.12
    wy = fbm(N, 3, a.seed + 2, base=4) * 0.12
    def tex(t, uu, vv):
        x = np.clip((uu / span * 0.5 + 0.5) * (N - 1), 0, N - 1)
        y = np.clip((vv / span * 0.5 + 0.5) * (N - 1), 0, N - 1)
        return ndimage.map_coordinates(t, [y, x], order=1, mode="nearest")
    du, dv = tex(wx, u, v), tex(wy, u, v)
    c = tex(big, u + du, v + dv)
    # billows: soft-bright tops, darker bellies; overcast — low contrast, a few darker bands
    c = np.tanh(c * 0.8)
    shade = np.tanh(tex(big, u + du + 0.03, v + dv + 0.03) * 0.8)
    lum = c + 0.6 * (c - shade)          # light from one side: soft volume on the billows
    lum = ndimage.gaussian_filter(lum, 3.0, mode="wrap")
    ramp = np.clip((pitch[:, None] - a.lo) / (a.hi - a.lo), 0, 1) ** 1.5 * np.ones((1, W))
    # «is this pixel sky»: the mask and the colour close to the smoothed sky around it
    top = im[:rows]
    m = sky_m[:rows]
    m = ndimage.grey_erosion(m, size=(5, 5))
    wsum = ndimage.gaussian_filter(m, 18, mode="wrap")
    smooth = np.stack([ndimage.gaussian_filter(top[..., k] * m, 18, mode="wrap") for k in range(3)], -1) / (wsum[..., None] + 1e-4)
    dist = np.linalg.norm(top - smooth, axis=-1)
    is_sky = np.exp(-(dist / 0.05) ** 2) * np.clip(m * 1.2, 0, 1)
    is_sky = ndimage.gaussian_filter(is_sky, 1.0)
    w = (ramp * is_sky)[..., None]
    base = top
    # overcast tint: cool grey light, a touch of warmth on the bright tops
    tint = np.array([1.0, 1.0, 1.02], np.float32)
    dark = np.array([0.93, 0.95, 0.99], np.float32)
    f = 1.0 + a.amp * lum[..., None]
    k = np.clip(-lum[..., None], 0, 1)
    col = base * f * (tint * (1 - k) + dark * k)
    out = im.copy()
    out[:rows] = base * (1 - w) + np.clip(col, 0, 1) * w
    Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8)).save(a.out, quality=95)


if __name__ == "__main__":
    main()
