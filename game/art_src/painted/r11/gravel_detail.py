#!/usr/bin/env python3
"""Round 11 (artist): give blurry gravel real grain without changing its tone or shadows. In a straight-down view
the ground plane has the same scale everywhere, so the fine detail (high-pass) of a sharp gravel area of the same
picture can be laid over the blurry parts in random overlapping tiles. No AI.
  gravel_detail.py PANO OUT [fov=150] [n=2048]"""
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r10"))
from vlib import back, load, save, view  # noqa: E402


def main():
    A = load(sys.argv[1])
    fov = float(sys.argv[3]) if len(sys.argv) > 3 else 150
    N = int(sys.argv[4]) if len(sys.argv) > 4 else 2048
    V = view(A, 0, -90, fov, N, N)
    import os
    SIG = float(os.environ.get("SIG", 3))
    lo = ndimage.gaussian_filter(V, (3, 3, 0))
    hf = V - lo
    e = ndimage.gaussian_filter(np.abs(hf).mean(-1), 8)
    lo2 = ndimage.gaussian_filter(V, (SIG, SIG, 0))
    hf2 = V - lo2
    r, g, b = V[..., 0], V[..., 1], V[..., 2]
    gravel = ~((g > r + 4) & (g > b + 4))                       # not lawn
    gravel = ndimage.binary_erosion(gravel, iterations=6)
    yy, xx = np.mgrid[0:N, 0:N]
    rad = np.hypot(xx - N / 2, yy - N / 2)
    gravel &= rad < N * 0.48
    sharp_t = np.percentile(e[gravel], 85)
    blur_t = np.percentile(e[gravel], 45)
    ex = gravel & (e > sharp_t) & (e < sharp_t * 2.2)            # sharp gravel, no leaves/edges
    ex = ndimage.binary_erosion(ex, iterations=10)
    print("exemplar px", int(ex.sum()), "thr", round(float(sharp_t), 2), round(float(blur_t), 2))
    T, O = 96, 24
    if os.environ.get("EXEMPLAR"):        # file,x0,y0,x1,y1,scale: a clean sharp gravel picture instead
        from PIL import Image
        f, x0e, y0e, x1e, y1e, sc = os.environ["EXEMPLAR"].split(",")
        im = Image.open(f).convert("RGB").crop((int(x0e), int(y0e), int(x1e), int(y1e)))
        im = im.resize((max(T + 2, int(im.width * float(sc))), max(T + 2, int(im.height * float(sc)))), Image.LANCZOS)
        E = np.asarray(im, np.float32)
        hf2 = E - ndimage.gaussian_filter(E, (SIG, SIG, 0))
        exm = np.zeros(E.shape[:2], bool); exm[T // 2:-T // 2, T // 2:-T // 2] = True
        cand = np.argwhere(exm)
    else:
        cand = np.argwhere(ex[T // 2:-T // 2, T // 2:-T // 2]) + T // 2
    rng = np.random.default_rng(11)
    acc = np.zeros_like(V); wacc = np.zeros(V.shape[:2], np.float32)
    win = np.ones(T, np.float32); win[:O] = np.linspace(0, 1, O); win[-O:] = np.linspace(1, 0, O)
    w2 = np.outer(win, win)
    step = T - O
    for y0 in range(-O, N, step):
        for x0 in range(-O, N, step):
            cy, cx = cand[rng.integers(len(cand))]
            t = hf2[cy - T // 2:cy + T // 2, cx - T // 2:cx + T // 2]
            t = np.rot90(t, rng.integers(4))           # no common grain direction
            if rng.integers(2):
                t = t[:, ::-1]
            ys, xs = slice(max(y0, 0), min(y0 + T, N)), slice(max(x0, 0), min(x0 + T, N))
            ty, tx = slice(ys.start - y0, ys.stop - y0), slice(xs.start - x0, xs.stop - x0)
            acc[ys, xs] += t[ty, tx] * w2[ty, tx, None]; wacc[ys, xs] += w2[ty, tx]
    q = acc / np.maximum(wacc, 1e-3)[..., None]
    # strength: full where the picture is blurry, none where it is already sharp
    k = np.clip((sharp_t * 0.8 - e) / max(sharp_t * 0.8 - blur_t * 0.6, 1e-3), 0, 1) * gravel
    k = ndimage.gaussian_filter(k.astype(np.float32), 6)
    if os.environ.get("REPLACE"):          # replace the grain (and the swirl pattern of the upscaler) everywhere
        keep = np.zeros_like(gravel)
        if os.environ.get("KEEP"):         # eq mask (npy) of areas to leave alone (the prints)
            km = np.load(os.environ["KEEP"]).astype(np.float32)[..., None]
            keep = view(km, 0, -90, fov, N, N)[..., 0] > 0.5
        k = ndimage.gaussian_filter((gravel & ~keep).astype(np.float32), 6)
        new = V - (V - lo2) * k[..., None] + q * k[..., None]
    else:
        new = V + q * k[..., None]
    # tone steps between earlier repaints (straight view borders): flatten the gravel's mid frequencies
    gm = ndimage.binary_erosion(gravel, iterations=20).astype(np.float32)
    def nblur(a, s):
        w = ndimage.gaussian_filter(gm, s)
        return np.stack([ndimage.gaussian_filter(a[..., c] * gm, s) for c in range(3)], -1) / np.maximum(w, 1e-4)[..., None]
    lo1, lo2 = nblur(new, 25), nblur(new, 110)
    hk = ndimage.gaussian_filter(gm, 10)[..., None]
    new = new + (lo2 - lo1) * hk
    k = np.maximum(k, hk[..., 0])
    save(np.concatenate([V, new], 1)[::4, ::4], sys.argv[2] + ".cmp.jpg")
    save(back(A, new, (k > 0.01).astype(np.float32), 0, -90, fov, N, N, feather=2), sys.argv[2])


if __name__ == "__main__":
    main()
