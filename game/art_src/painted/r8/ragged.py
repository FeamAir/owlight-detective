#!/usr/bin/env python3
"""Round 8 (artist): the round "ball" tree crowns get a natural ragged outline — no AI.

  ragged.py IN.png OUT.png [--rows=a:b] [--box=u0:v0:u1:v1 ...]

Crowns = saturated orange/red/yellow foliage pixels (above the ground band rows a..b of the equirect). Near their
outline a fractal-noise erosion cuts them into loose leaf clumps; what is cut away shows what lies behind it
(diffused from the non-crown neighbours: sky, hills, grass). Interiors and trunks stay as painted."""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, __import__("os").path.dirname(__file__))
from finish import pushpull  # noqa: E402


def noise(h, w, seed=3):
    rng = np.random.default_rng(seed)
    n = np.zeros((h, w), np.float32)
    for s, a in ((4, .35), (9, .3), (20, .22), (45, .13)):
        g = rng.standard_normal((h // s + 2, w // s + 2)).astype(np.float32)
        n += a * ndimage.zoom(g, s, order=3)[:h, :w]
    return (n - n.mean()) / n.std()


def main():
    a = sys.argv[1:]
    img = np.asarray(Image.open(a[0]).convert("RGB"), np.float32)
    H, W = img.shape[:2]
    r0, r1 = 0, int(H * 0.56)
    for s in a:
        if s.startswith("--rows="):
            r0, r1 = map(int, s[7:].split(":"))
    R, G, B = img[..., 0], img[..., 1], img[..., 2]
    fol = (R > G * 1.12) & (R > B * 1.45) & (R > 70)
    rows = np.arange(H)[:, None]
    fol &= (rows >= r0) & (rows < r1)
    boxes = [tuple(map(float, s[6:].split(":"))) for s in a if s.startswith("--box=")]
    if boxes:
        bm = np.zeros_like(fol)
        for u0, v0, u1, v1 in boxes:
            bm[int(v0 * H):int(v1 * H), int(u0 * W):int(u1 * W)] = True
        fol &= bm
    fol = ndimage.binary_closing(fol, iterations=3)
    fol = ndimage.binary_fill_holes(fol) & ndimage.binary_dilation(fol, iterations=6)
    lab, n = ndimage.label(fol)
    sizes = ndimage.sum(fol, lab, range(1, n + 1))
    fol = np.isin(lab, 1 + np.nonzero(sizes > 400)[0])
    din = ndimage.distance_transform_edt(fol)
    nz = noise(H, W)
    depth = np.clip(din / 22.0, 0, 1)
    cut = fol & (depth < np.clip(0.45 + 0.42 * nz, 0, 1.2))
    cut = ndimage.binary_opening(cut, iterations=1)
    bg_mask = ~ndimage.binary_dilation(fol, iterations=4)
    bg = pushpull(img, bg_mask.astype(np.float32))
    bg = ndimage.gaussian_filter(bg, (2, 2, 0))
    cw = ndimage.gaussian_filter(cut.astype(np.float32), 1.2)[..., None]
    out = img * (1 - cw) + bg * cw
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(a[1])
    print("crown px", int(fol.sum()), "cut", int(cut.sum()))


if __name__ == "__main__":
    main()
