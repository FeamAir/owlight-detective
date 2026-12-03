#!/usr/bin/env python3
"""Round 11 (artist): assemble the blockout passes (beauty, depth, id, normal, crowns) of one viewpoint into
equirect images (W x W/2) from a set of perspective renders (render_sample.gd). Each pano pixel is taken from the
view where it is most central. Depth is converted from planar to radial so the faces join.
  blk_eq.py RENDER_DIR OUT_PREFIX [W=2048]"""
import json, math, sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r8"))
from seqpaint2 import bilinear, project  # noqa: E402


def dirs(W):
    H = W // 2
    u = (np.arange(W) + 0.5) / W; v = (np.arange(H) + 0.5) / H
    Y, P = np.meshgrid((u - 0.5) * 2 * math.pi, (0.5 - v) * math.pi)
    return np.stack([np.cos(P) * np.sin(Y), np.sin(P), np.cos(P) * np.cos(Y)], -1).astype(np.float32)


def main():
    rd, outp = Path(sys.argv[1]), sys.argv[2]
    W = int(sys.argv[3]) if len(sys.argv) > 3 else 2048
    meta = json.loads((rd / "meta.json" if (rd / "meta.json").exists() else rd / "views.json").read_text())
    far = meta["far_m"]; px = meta["px"]; pw = meta.get("pw", px)
    D = dirs(W)
    best = np.full(D.shape[:2], -1.0, np.float32)
    out = {p: np.zeros(D.shape[:2] + (3,), np.float32) for p in ("beauty", "id", "normal", "crowns")}
    dep = np.zeros(D.shape[:2], np.float32)
    for v in meta["views"]:
        x, y, inside, c = project(D, v["yaw"], v["pitch"], v["fov"], px, pw)
        sel = inside & (c > best)
        base = rd / f"{meta['vp']}_v{v['k']}"
        for p in out:
            im = np.asarray(Image.open(f"{base}_{p}.png").convert("RGB"), np.float32)
            if p == "id":   # nearest for ids
                s = im[np.clip(np.round(y).astype(int), 0, px - 1), np.clip(np.round(x).astype(int), 0, pw - 1)]
            else:
                s = bilinear(im, x, y)
            out[p][sel] = s[sel]
        g = np.asarray(Image.open(f"{base}_depth.png").convert("L"), np.float32) / 255.0
        d = 1 - np.power(np.clip(g, 0, 1), 1 / 1.6)                     # planar z / far
        s = bilinear(d[..., None], x, y)[..., 0] / np.maximum(c, 1e-3)   # radial / far
        dep[sel] = s[sel]
        best = np.where(sel, c, best)
    print("uncovered", int((best < 0).sum()))
    for p, a in out.items():
        Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(f"{outp}_{p}.png")
    Image.fromarray((np.power(1 - np.clip(dep, 0, 1), 1.6) * 255).astype(np.uint8)).save(f"{outp}_depth.png")


if __name__ == "__main__":
    main()
