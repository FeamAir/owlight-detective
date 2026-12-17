#!/usr/bin/env python3
"""Zone 5 «rich blockout» (first artist): before the one-picture paint, the flat planes of an interior get real
material — floor boards / flagstones on the floor, boards on the ceiling, lime plaster on the walls — mapped in world
coordinates from the QA pass, lit by the blockout's own light (smoothed luminance), so sun patches and shade stay.
Objects keep their blockout pixels (the paint does them). Planes are found geometrically: horizontal by height,
walls as the dominant vertical planes (big meshes without obj_id only, so a drawing on a wall stays an object).
  rich5.py VP BLOCKOUT_JPG PASS_DIR CFG.json OUT.png
  CFG: floor_y, ceil_y, floor {tex, m, rot, tint}, ceil {...}, wall {...}, wall2 {tex, alpha} (optional overlay)"""
import json, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
import pano_geom as pg  # noqa: E402


def tileable(T):
    """Make a texture wrap: blend it with itself rolled by half, the rolled copy at the borders (no mirror kaleidoscope)."""
    h, w = T.shape[:2]
    R = np.roll(T, (h // 2, w // 2), (0, 1))
    yy = np.minimum(np.arange(h), h - 1 - np.arange(h))[:, None] / (h / 2)
    xx = np.minimum(np.arange(w), w - 1 - np.arange(w))[None, :] / (w / 2)
    m = np.clip(np.minimum(yy, xx) / 0.35, 0, 1)[..., None]
    return T * m + R * (1 - m)


def tex_sample(T, u, v):
    """Wrapped bilinear sample of a tileable texture T (h, w, 3) at texture coordinates u, v (1 = one tile)."""
    h, w = T.shape[:2]
    def fold(a):
        return np.mod(a, 1.0)
    x = fold(u) * w; y = fold(v) * h
    x = np.minimum(x, w - 1e-3); y = np.minimum(y, h - 1e-3)
    x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int)
    x1 = (x0 + 1) % w; y1 = (y0 + 1) % h
    fx = (x - x0)[..., None]; fy = (y - y0)[..., None]
    return (T[y0, x0] * (1 - fx) * (1 - fy) + T[y0, x1] * fx * (1 - fy) + T[y1, x0] * (1 - fx) * fy + T[y1, x1] * fx * fy)


def main():
    vp, blk, pdir, cfg, out = sys.argv[1], sys.argv[2], Path(sys.argv[3]), json.loads(Path(sys.argv[4]).read_text()), sys.argv[5]
    W = cfg.get("w", 2048); H = W // 2
    g = pg.load(vp, W, scene="house", pass_dir=pdir)
    B = np.asarray(Image.open(blk).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    P = np.nan_to_num(g.xyz, nan=0.0); N = np.nan_to_num(g.normal)
    fin = np.isfinite(g.rng) & (g.mesh > 0)
    ny = np.abs(N[..., 1])
    L = ndimage.gaussian_filter(B @ np.array([0.299, 0.587, 0.114], np.float32), cfg.get("light_blur", 1.2))
    ids, cnt = np.unique(g.mesh, return_counts=True)
    excl = cfg.get("exclude_meshes", [])   # e.g. a door leaf that lies in a wall plane
    big = np.isin(g.mesh, [i for i, c in zip(ids, cnt) if c >= cfg.get("big_px", 15000) and i > 0
                           and not g.meshes[i].get("obj_id") and not any(g.meshes[i]["path"].endswith(e) for e in excl)])
    floor = fin & (ny > 0.8) & (P[..., 1] < cfg["floor_y"] + 0.08) & big
    ceil = fin & (ny > 0.7) & (P[..., 1] > cfg["ceil_y"]) & big & (L < cfg.get("ceil_lmax", 150))   # not the roof-light glass
    vert = fin & (ny < 0.3) & big
    noid = np.isin(g.mesh, [i for i in ids if i > 0 and not g.meshes[i].get("obj_id")])
    tops = fin & (ny > 0.8) & noid & (P[..., 1] > cfg["floor_y"] + 0.35) & (P[..., 1] < cfg["floor_y"] + 1.2)
    wall = np.zeros((H, W), bool); along = np.zeros((H, W), np.float32)
    for ax in (0, 2):
        nn = np.abs(N[..., ax]) > 0.95
        sel = vert & nn
        if sel.sum() < 1000:
            continue
        vals = np.round(P[..., ax][sel] / 0.02) * 0.02
        u, c = np.unique(vals, return_counts=True)
        for k in np.argsort(-c)[:6]:
            if c[k] < 0.004 * W * H:
                continue
            d = np.abs(P[..., ax] - u[k])
            m = sel & ((d < cfg.get("plane_tol", 0.015)) | ((d < 0.07) & (P[..., 1] < cfg["floor_y"] + 1.0)))   # + the dado band
            wall |= m
            along = np.where(m, P[..., 2 - ax], along)
    res = B.copy()
    masks = {"floor": floor, "ceil": ceil, "wall": wall, "tops": tops}
    for key, m in masks.items():
        c = cfg.get(key)
        if not c or not m.any():
            continue
        T = tileable(np.asarray(Image.open(c["tex"]).convert("RGB"), np.float32))
        s = c.get("m", 1.5)
        if key == "wall":
            uu, vv = along / s, -P[..., 1] / s
        else:
            a, b = (P[..., 0], P[..., 2]) if not c.get("rot") else (P[..., 2], P[..., 0])
            uu, vv = a / s, b / s
        t = tex_sample(T, uu, vv)
        if c.get("tex2"):
            T2 = tileable(np.asarray(Image.open(c["tex2"]).convert("RGB"), np.float32))
            s2 = c.get("m2", s)
            t2 = tex_sample(T2, (along if key == "wall" else P[..., 0]) / s2, (-P[..., 1] if key == "wall" else P[..., 2]) / s2)
            al = c.get("alpha2", 0.3)
            t = t * (1 - al) + t2 * al
        t = t / max(np.median(t[m].mean(-1)), 1) * np.array(c.get("tint", [1, 1, 1]), np.float32)
        ref = np.median(L[m])
        shade = np.clip(L / max(ref, 1), 0.15, 3.0)[..., None]
        lvl = c.get("level", ref)
        val = t * shade * lvl
        if c.get("dado"):     # darker lower band on walls (dirt, a lime band)
            y = P[..., 1]
            dd = c["dado"]
            band = np.clip((dd["y"] - y) / 0.04 + 0.5, 0, 1)[..., None]
            val = val * (1 - band * dd.get("dark", 0.25))
        mm = ndimage.gaussian_filter(m.astype(np.float32), 0.7)[..., None]
        res = res * (1 - mm) + val * mm
    if cfg.get("masks_out"):
        np.savez_compressed(cfg["masks_out"], floor=floor, ceil=ceil, wall=wall, tops=tops if cfg.get("tops") else np.zeros_like(tops))
    im = Image.fromarray(np.clip(res, 0, 255).astype(np.uint8))
    if cfg.get("out_w") and cfg["out_w"] != W:   # supersampled: textures without aliasing far away
        im = im.resize((cfg["out_w"], cfg["out_w"] // 2), Image.LANCZOS)
    im.save(out)
    print("floor", int(floor.sum()), "ceil", int(ceil.sum()), "wall", int(wall.sum()))


if __name__ == "__main__":
    main()
