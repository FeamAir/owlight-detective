#!/usr/bin/env python3
"""Round 9 (artist): prepare a blockout view for Kontext so it stops copying blockout shapes literally.

Kontext keeps the outlines and the flat colours of its input: smooth beige blockout walls came out as cream render,
tree balls as lollipops, dark rut strips as stone kerbs. Here the blockout view is pre-dressed with real texture,
mapped in perspective from the blockout depth (not tiled in screen space):
  * walls (vertical, beige)       → dressed limestone blocks (tex_stone.png), blockout shading kept;
  * level green ground            → grass (tex_grass.png);  level tan ground → gravel (tex_gravel2.png);
  * thin dark rut strips + their light edges on gravel → removed, replaced by soft darker tyre tracks in the gravel;
  * tree balls (_crowns.png)      → a ragged leafy silhouette with sky gaps, foliage texture, no ball shading;
  * "land": [[x, y]…] polygons    → grass bank drawn in (trees the blockout stands in the lake get a shore).

  apply(blk, base, far, entry) -> blk          (blk float32 H×W×3, base = render path prefix "<dir>/<VP>_v<k>")
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = Path(__file__).resolve().parent
_TEX = {}


def _tex(name):
    if name not in _TEX:
        t = np.asarray(Image.open(HERE / name).convert("RGB"), np.float32)
        t = np.concatenate([t, t[:, ::-1]], 1); t = np.concatenate([t, t[::-1]], 0)       # mirrored tile
        pyr = [t]
        while min(pyr[-1].shape[:2]) > 8:
            a = pyr[-1]; h, w = a.shape[0] // 2 * 2, a.shape[1] // 2 * 2
            a = a[:h, :w]
            pyr.append((a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4)
        _TEX[name] = pyr
    return _TEX[name]


def _sample(name, u, v, foot):
    """texture `name` at texel coords (u, v) of level 0, footprint `foot` texels per screen px (box mip)."""
    pyr = _tex(name)
    lev = np.clip(np.round(np.log2(np.maximum(foot, 1.0))), 0, len(pyr) - 1).astype(int)
    out = np.zeros(u.shape + (3,), np.float32)
    for L in np.unique(lev):
        s = lev == L
        a = pyr[L]; h, w = a.shape[:2]
        x = (u[s] / 2 ** L) % w; y = (v[s] / 2 ** L) % h
        x0 = np.floor(x).astype(int) % w; y0 = np.floor(y).astype(int) % h
        x1 = (x0 + 1) % w; y1 = (y0 + 1) % h
        fx = (x - np.floor(x))[:, None]; fy = (y - np.floor(y))[:, None]
        out[s] = (a[y0, x0] * (1 - fx) * (1 - fy) + a[y0, x1] * fx * (1 - fy) + a[y1, x0] * (1 - fx) * fy
                  + a[y1, x1] * fx * fy)
    return out


def _basis(yaw, pitch):
    y, p = math.radians(yaw), math.radians(pitch)
    fwd = np.array([math.cos(p) * math.sin(y), math.sin(p), math.cos(p) * math.cos(y)])
    right = np.array([math.cos(y), 0.0, -math.sin(y)])
    return np.stack([right, np.cross(fwd, right), fwd])


def geometry(base, e, far):
    """world points (rel. to camera) and normals from the blockout depth png."""
    dv = np.asarray(Image.open(base + "_depth.png").convert("L"), np.float32) / 255.0
    sky = dv < 1.5 / 255
    d = 1 - np.power(np.clip(dv, 1e-4, 1), 1 / 1.6)
    z = ndimage.gaussian_filter(d * far, 2.5)
    px, pw = e["px"], e["pw"]
    f = (px / 2) / math.tan(math.radians(e["fov"] / 2))
    xs = (np.arange(pw) + 0.5 - pw / 2) / f
    ys = (np.arange(px) + 0.5 - px / 2) / f
    X, Y = np.meshgrid(xs, -ys)
    loc = np.stack([X * z, Y * z, z], -1)
    P = loc @ _basis(e["yaw"], e["pitch"])
    dx = np.gradient(P, axis=1); dy = np.gradient(P, axis=0)
    n = np.cross(dx, dy)
    n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
    n *= np.where((n * P).sum(-1, keepdims=True) > 0, -1, 1)                   # facing the camera
    ray = np.stack([X, Y, np.ones_like(X)], -1) @ _basis(e["yaw"], e["pitch"])
    npng = Path(base + "_normal.png")
    if npng.exists():                       # exact world normals from the render (Godot frame; y is up as here)
        n = np.asarray(Image.open(npng).convert("RGB"), np.float32) / 127.5 - 1
    return P, n, sky, z, f, ray


def _nconv(val, m, s):
    """normalized gaussian smoothing of val (H×W[×C]) over mask m."""
    w = ndimage.gaussian_filter(m.astype(np.float32), s)
    if val.ndim == 3:
        out = np.stack([ndimage.gaussian_filter(val[..., c] * m, s) for c in range(val.shape[-1])], -1)
        return out / np.maximum(w, 1e-4)[..., None]
    return ndimage.gaussian_filter(val * m, s) / np.maximum(w, 1e-4)


def _foot(u, v):
    gu = np.hypot(np.gradient(u, axis=1), np.gradient(v, axis=1))
    gv = np.hypot(np.gradient(u, axis=0), np.gradient(v, axis=0))
    return ndimage.median_filter(np.maximum(gu, gv), 5)


def apply(blk, base, far, e):
    blk = blk.copy()
    H, W = blk.shape[:2]
    if e.get("land"):
        im = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(im)
        for poly in e["land"]:
            dr.polygon([tuple(p) for p in poly], fill=255)
        lm = ndimage.gaussian_filter(np.asarray(im, np.float32) / 255, 1.5)[..., None]
        blk = blk * (1 - lm) + np.array([77, 85, 61], np.float32) * lm
    P, n, sky, z, f, ray = geometry(base, e, far)
    g = blk.mean(-1)
    mu = ndimage.uniform_filter(g, 7); sd = np.sqrt(np.maximum(ndimage.uniform_filter(g * g, 7) - mu * mu, 0))
    crowns = np.zeros((H, W), bool)
    cp = Path(base + "_crowns.png")
    if cp.exists():
        crowns = np.asarray(Image.open(cp).convert("L")) > 127
    r, gg, b = blk[..., 0], blk[..., 1], blk[..., 2]
    green = (gg > r * 1.04) & (gg > b * 1.08)
    ny = n[..., 1]
    near = ~sky & (z < far * 0.97)
    # --- walls → limestone
    beige = (r - b >= 0) & (r - b < 62) & (gg - r < 8) & (g > 62) & (g < 222) & ~green
    wall = near & (np.abs(ny) < 0.3) & beige & ~crowns & (sd < 6) & (z < 45)
    wall = ndimage.binary_opening(wall, iterations=2)
    if wall.sum() > 300:
        # smooth plane per wall (8-bit depth is coarse): normal + offset averaged over the wall, ray ∩ plane
        ang = np.round(np.arctan2(n[..., 0], n[..., 2]) / (math.pi / 12)).astype(int) % 24
        nw = np.zeros_like(P)
        c = np.zeros(wall.shape, np.float32)
        for a in np.unique(ang[wall]):
            lab, nl = ndimage.label(wall & (ang == a))
            for i in range(1, nl + 1):
                m = lab == i
                if m.sum() < 30:
                    wall[m] = False
                    continue
                q = P[m][:, [0, 2]]; q0 = q.mean(0)
                _, _, vt = np.linalg.svd(q - q0, full_matrices=False)
                nn = vt[-1]
                if (nn * q0).sum() > 0:
                    nn = -nn
                ys = P[m][:, 1]
                if np.percentile(ys, 98) - np.percentile(ys, 2) < 1.7:      # low thing (fountain, barrel, kerb)
                    wall[m] = False
                    continue
                nw[m] = np.array([nn[0], 0, nn[1]]); c[m] = (q0 * nn).sum()
        Pw = ray * (c / np.minimum((ray * nw).sum(-1), -1e-3))[..., None]
        t = np.cross(nw, np.array([0.0, 1.0, 0.0]))
        S = 52.0                                                     # texels per metre (block ≈ 0.22 m tall)
        u = (Pw * t).sum(-1) * S; v = -Pw[..., 1] * S
        tx = _sample("tex_stone.png", u, v, _foot(u, v))
        tl = tx.mean(-1, keepdims=True) / _tex("tex_stone.png")[0].mean()
        lum = ndimage.median_filter(g, 3)[..., None]
        out = lum * (0.25 + 0.75 * tl) * np.array([1.1, 1.0, 0.8]) * 1.02
        wm = ndimage.gaussian_filter(wall.astype(np.float32), 1.0)[..., None]
        blk = blk * (1 - wm) + np.clip(out, 0, 255) * wm
    # --- level ground → grass / gravel (ruts → tyre tracks)
    ground = near & (ny > 0.86) & ~crowns
    gsel = {"grass": ground & green & (sd < 8), "gravel": ground & ~green & (b <= r + 2) & (r - b < 60)}
    for nm, sel in gsel.items():
        sel = ndimage.binary_opening(sel, iterations=2)
        if sel.sum() < 400:
            continue
        S = 120.0 if nm == "grass" else 260.0
        h = _nconv(-P[..., 1], sel, 70)
        Pg = ray * (h / np.maximum(-ray[..., 1], 1e-3))[..., None]
        u = Pg[..., 0] * S; v = Pg[..., 2] * S
        tx = _sample("tex_grass.png" if nm == "grass" else "tex_gravel2.png", u, v, _foot(u, v))
        tm = tx[sel].mean(0)
        det = tx.mean(-1, keepdims=True) / tm.mean()
        if nm == "gravel":
            # ruts: thin strips darker / lighter than the drive around them → out of the base colour, back as tracks
            # rut core: neutral grey strips on the tan drive; their light edges: brighter than the drive nearby
            gs = np.where(sel, g, np.nan)[::4, ::4]
            fillv = float(np.nanmedian(gs)) if np.isfinite(gs).any() else 128.0
            med = ndimage.median_filter(np.nan_to_num(gs, nan=fillv), 21)
            med = ndimage.zoom(med, 4, order=1)[:H, :W]
            core = sel & (g < med - 9) & (r - b < 11)
            core = ndimage.binary_opening(core, iterations=1)
            lab, nl = ndimage.label(core); dt = ndimage.distance_transform_edt(core)
            keep = np.zeros(nl + 1, bool)
            if nl:
                area = ndimage.sum(core, lab, np.arange(1, nl + 1)); mx = ndimage.maximum(dt, lab, np.arange(1, nl + 1))
                keep[1:] = (area / (2 * np.maximum(mx, 1)) > 4 * np.maximum(mx, 1)) & (mx < 26)   # thin long strips only
            core = keep[lab] & core
            if __import__('os').environ.get('PT_DBG'):
                Image.fromarray(((sel * 80) + (core * 170)).astype(np.uint8)).save(__import__('os').environ['PT_DBG'])
            plain = sel & ~ndimage.binary_dilation(core, iterations=3)
            gb = _nconv(g, plain & (g > 120), 15)
            light = sel & (g > med + 6) & ndimage.binary_dilation(core, iterations=25)
            rut = ndimage.binary_dilation(core, iterations=3) | ndimage.binary_dilation(light, iterations=2)
            ok = sel & ~rut
            basec = _nconv(blk, ok, 12)
            wok = ndimage.gaussian_filter(ok.astype(np.float32), 12)
            rut &= wok > 0.05
            sel = sel | (rut & ground)
            track = np.clip(ndimage.gaussian_filter(core.astype(np.float32), 2.0) * 1.5, 0, 1)
            colour = np.where(rut[..., None], basec, ndimage.gaussian_filter(blk, (4, 4, 0)))
            colour = colour * (1 - 0.17 * track)[..., None]
        else:
            colour = ndimage.gaussian_filter(blk, (6, 6, 0))
        tint = tm / tm.mean()
        if nm == "gravel":
            tint = 0.45 * tint + 0.55 * np.array([1.0, 0.985, 0.94])
            det = 0.6 * det + 0.4 * det.mean()
        out = colour * (0.55 * tint + 0.45) * (0.45 + 0.55 * det) * 1.12
        sm = ndimage.gaussian_filter(sel.astype(np.float32), 1.0)[..., None]
        blk = blk * (1 - sm) + np.clip(out, 0, 255) * sm
    # --- tree balls → ragged leafy crowns
    if crowns.any():
        rng = np.random.default_rng(7)
        noise = ndimage.gaussian_filter(rng.standard_normal((H, W)).astype(np.float32), 3)
        noise /= noise.std() + 1e-6
        fine = ndimage.gaussian_filter(rng.standard_normal((H, W)).astype(np.float32), 1.2)
        fine /= fine.std() + 1e-6
        din = ndimage.distance_transform_edt(crowns); dout = ndimage.distance_transform_edt(~crowns)
        sdist = np.where(crowns, din, -dout)
        size = max(4.0, float(np.sqrt(crowns.sum() / max(ndimage.label(crowns)[1], 1))) * 0.06)
        coarse = ndimage.gaussian_filter(rng.standard_normal((H, W)).astype(np.float32), max(3.0, size * 1.6))
        coarse /= coarse.std() + 1e-6
        leaf = (sdist + coarse * size * 2.2 + noise * size * 0.8 + fine * size * 0.3) > 0
        gaps = crowns & (din < size * 5) & (noise + 0.5 * coarse > 2.0)  # sky through the edge of the crown
        leaf &= ~gaps
        # what is behind removed ball pixels: nearest non-crown, non-leaf pixel
        bg_src = ~(crowns | leaf)
        behind = _nconv(blk, bg_src, 18)
        for s_ in (40, 90):                                   # big holes: wider support
            far_ = ndimage.gaussian_filter(bg_src.astype(np.float32), 18) < 0.02
            if far_.any():
                behind[far_] = _nconv(blk, bg_src, s_)[far_]
        lab, nl = ndimage.label(ndimage.binary_dilation(crowns, iterations=2))
        mean = np.zeros_like(blk)
        if nl:
            for c in range(3):
                mean[..., c] = np.asarray(ndimage.mean(blk[..., c], lab, np.arange(1, nl + 1)), np.float32)[
                    np.clip(lab - 1, 0, nl - 1)]
        idx2 = ndimage.distance_transform_edt(~crowns, return_distances=False, return_indices=True)
        mean = mean[idx2[0], idx2[1]]
        shade = ndimage.gaussian_filter(blk.mean(-1), 14)
        shade = shade[idx2[0], idx2[1]] / np.maximum(mean.mean(-1), 1)
        fol = np.asarray(Image.open(HERE / "foliage.png").convert("RGB"), np.float32)[0:260, 60:300]
        fl = fol.mean(-1); fl = fl / fl.mean()
        fl2 = np.concatenate([fl, fl[:, ::-1]], 1); fl2 = np.concatenate([fl2, fl2[::-1]], 0)
        det = np.tile(fl2, (H // fl2.shape[0] + 2, W // fl2.shape[1] + 2))[:H, :W]
        det = det * (1 + 0.12 * fine)
        out = mean * np.clip(0.7 + 0.3 * shade, 0.6, 1.2)[..., None] * (0.6 + 0.4 * det)[..., None]
        blk = np.where((crowns & ~leaf)[..., None], behind, blk)
        blk = np.where(leaf[..., None], np.clip(out, 0, 255), blk)
    return blk


if __name__ == "__main__":                      # preview: pretex2.py RENDER_DIR K OUT.png [land json]
    import json, sys
    d = Path(sys.argv[1]); vj = json.loads((d / "views.json").read_text())
    ve = [x for x in vj["views"] if x["k"] == int(sys.argv[2])][0]
    e = dict(yaw=ve["yaw"], pitch=ve["pitch"], fov=ve["fov"], px=vj["px"], pw=vj.get("pw", vj["px"]))
    if len(sys.argv) > 4:
        e["land"] = json.loads(sys.argv[4])
    base = str(d / f"{vj['vp']}_v{ve['k']}")
    blk = np.asarray(Image.open(base + "_beauty.png").convert("RGB"), np.float32)
    Image.fromarray(np.clip(apply(blk, base, vj.get("far_m", 90.0), e), 0, 255).astype(np.uint8)).save(sys.argv[3])
