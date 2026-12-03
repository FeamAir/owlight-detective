#!/usr/bin/env python3
"""Zone 1 art round 3: paint a viewpoint's panorama view after view, each view continuing what is already painted.

Rounds 1–2 (pano_paint.py) painted every guide view on its own and blended the overlaps: where two paintings
disagreed the blend showed half trees, crowns without trunks, ghost walls and bands. Here the views are painted in
order (STYLE "order"); before a view is sent to FLUX Kontext [pro], the part of it already painted is projected into
it from the panorama, the rest is the guide (blockout render or the step-1 image of the two-step method). Kontext
keeps what is already photographic and continues it; from its result only the NEW part goes into the panorama, with
a narrow feather at the border to the old part. Nothing is blended from two paintings, so nothing can double.

Above SKY_CUT the guide's tree crowns and sky are turned into sky before painting: tree tops end inside the level
views; the sky above TOP is a gradient that continues each column's painted sky (smoothed sideways, straight band).

  wrapseam IN.jpg OUT.jpg        (used) the step at yaw ±180 spread over both sides (see wrapseam())
  sky IN.jpg OUT.jpg [P0]        (used, last step) the sky above P0° (30) replaced by a smooth model of itself: per
                                 column block a cubic in pitch fitted to the sky pixels, smoothed sideways; a pixel
                                 is replaced as far as it is close to the model (branches, roofs and crowns differ
                                 and stay). Removes view-border arcs, bands and smears when the player looks up.
  clean STYLE.json OUT.jpg       (used) sequential Kontext clean-up of an existing painted panorama, see clean()
  run DIR STYLE.json OUT.jpg     (tried, not used: Kontext keeps grey blockout parts next to painted ones) STYLE: {prompt, view_hints{k}, view_prompts{k}, order[k…], start{k: image used as is},
                                 step1{k: guide image instead of the beauty render}, sky_cut, top, seed}
                                 State in DIR/seq/ (canvas.png, done.png, v<k>/00.png). A view whose v<k>/00.png
                                 exists is not requested again (delete it to repaint that view).

Every fal request goes through the logging client in env FAL_CLIENT (docs/art/zone1-paint-log.md).
"""
from __future__ import annotations

import base64
import io
import json
import math
import os
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pano_paint import _view_basis, _dirs  # noqa: E402

FAL = os.environ.get("FAL_CLIENT", "")
W = 4096
H = W // 2


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def _bilinear(img: np.ndarray, x: np.ndarray, y: np.ndarray) -> np.ndarray:
    h, w = img.shape[:2]
    xi = np.clip(x, 0, w - 1.001)
    yi = np.clip(y, 0, h - 1.001)
    x0, y0 = np.floor(xi).astype(int), np.floor(yi).astype(int)
    x1, y1 = np.minimum(x0 + 1, w - 1), np.minimum(y0 + 1, h - 1)
    fx, fy = xi - x0, yi - y0
    if img.ndim == 3:
        fx, fy = fx[..., None], fy[..., None]
    return (img[y0, x0] * (1 - fx) * (1 - fy) + img[y0, x1] * fx * (1 - fy) + img[y1, x0] * (1 - fx) * fy
            + img[y1, x1] * fx * fy)


def _view_dirs(e: dict, px: int) -> np.ndarray:
    f = (px / 2) / math.tan(math.radians(e["fov"] / 2))
    c = (np.arange(px) + 0.5 - px / 2) / f
    X, Y = np.meshgrid(c, c)
    loc = np.stack([X, -Y, np.ones_like(X)], -1)
    loc /= np.linalg.norm(loc, axis=-1, keepdims=True)
    return loc @ _view_basis(e["yaw"], e["pitch"])          # rows of the basis: right, up, fwd


def _pano_xy(dirs: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    yaw = np.arctan2(dirs[..., 0], dirs[..., 2])
    pitch = np.arcsin(np.clip(dirs[..., 1], -1, 1))
    return (0.5 + yaw / (2 * math.pi)) * W - 0.5, (0.5 - pitch / math.pi) * H - 0.5


def _to_view(pano: np.ndarray, e: dict, px: int) -> np.ndarray:
    x, y = _pano_xy(_view_dirs(e, px))
    x = np.mod(x, W)
    ext = np.concatenate([pano, pano[:, :1]], axis=1)       # wrap for the bilinear neighbour
    return _bilinear(ext, x, y)


def _from_view(e: dict, px: int, dirs: np.ndarray, margin: int):
    b = _view_basis(e["yaw"], e["pitch"])
    loc = dirs @ b.T
    z = loc[..., 2]
    f = (px / 2) / math.tan(math.radians(e["fov"] / 2))
    ok = z > 1e-3
    x = np.where(ok, loc[..., 0] / np.maximum(z, 1e-3) * f + px / 2 - 0.5, -1e6)
    y = np.where(ok, -loc[..., 1] / np.maximum(z, 1e-3) * f + px / 2 - 0.5, -1e6)
    inside = ok & (x >= margin) & (x < px - 1 - margin) & (y >= margin) & (y < px - 1 - margin)
    return x, y, inside


def _kontext(im: Image.Image, prompt: str, what: str, out: Path, seed: int) -> Image.Image:
    if not (out / "00.png").exists():
        payload = {"image_url": _uri(im), "prompt": prompt, "guidance_scale": 3.5, "num_images": 1,
                   "output_format": "png", "seed": seed}
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext", what, "0.04", str(out)],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    return Image.open(out / "00.png").convert("RGB").resize(im.size, Image.LANCZOS)


def _inpaint(im: Image.Image, mask: np.ndarray, depth: np.ndarray, canny: np.ndarray, st: dict, prompt: str,
             what: str, out: Path, seed: int) -> Image.Image:
    if not (out / "00.png").exists():
        g = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
        controls = [{"control_image_url": _uri(g(depth * 255)), "control_mode": "depth",
                     "conditioning_scale": st.get("depth_scale", 0.7), "end_percentage": st.get("depth_end", 0.8)},
                    {"control_image_url": _uri(g(canny * 255)), "control_mode": "canny",
                     "conditioning_scale": st.get("canny_scale", 0.55), "end_percentage": st.get("canny_end", 0.7)}]
        payload = {"prompt": prompt, "image_url": _uri(im), "mask_url": _uri(g(mask * 255)),
                   "strength": st.get("strength", 1.0), "image_size": {"width": im.size[0], "height": im.size[1]},
                   "num_inference_steps": st.get("steps", 30), "guidance_scale": st.get("guidance", 3.5), "seed": seed,
                   "num_images": 1, "enable_safety_checker": True, "output_format": "png",
                   "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
        est = 0.075 * im.size[0] * im.size[1] / 1e6
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting", what, f"{est:.3f}", str(out)],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    return Image.open(out / "00.png").convert("RGB").resize(im.size, Image.LANCZOS)


def run(d: Path, st: dict, outp: Path) -> None:
    v = json.loads((d / "views.json").read_text())
    vp, px = v["vp"], v["px"]
    views = {e["k"]: e for e in v["views"]}
    sd = d / st.get("dir", "seq")
    sd.mkdir(exist_ok=True)
    dirs = _dirs(W)
    pitch_px = np.degrees(np.arcsin(np.clip(dirs[..., 1], -1, 1)))
    canvas = np.zeros((H, W, 3), np.float32)
    done = np.zeros((H, W), bool)
    sky_cut, top = float(st.get("sky_cut", 34)), float(st.get("top", 40))
    margin = int(st.get("margin", 40))
    feather = float(st.get("feather", 22))
    lo_level = float(st.get("level_lo", -38))
    stop_after = st.get("stop_after")
    for k in st["order"]:
        e = views[k]
        base = d / f"{vp}_v{k}"
        vdirs = _view_dirs(e, px)
        vpitch = np.degrees(np.arcsin(np.clip(vdirs[..., 1], -1, 1)))
        start = st.get("start", {}).get(str(k))
        if start:
            out_img = np.asarray(Image.open(start).convert("RGB").resize((px, px), Image.LANCZOS), np.float32)
        else:
            g = st.get("step1", {}).get(str(k))
            guide = np.asarray(Image.open(g if g else f"{base}_beauty.png").convert("RGB").resize((px, px)),
                               np.float32)
            dep = np.asarray(Image.open(f"{base}_depth.png").convert("L"), np.float32) / 255.0
            cp = Path(f"{base}_crowns.png")
            cro = (np.asarray(Image.open(cp).convert("L")) > 127) if cp.exists() else np.zeros((px, px), bool)
            # crowns / sky above the sky cut → sky (tree tops end below it)
            skyish = np.clip((vpitch - sky_cut) / 4.0, 0, 1) * ((dep <= 0.004) | cro)
            skycol = np.array(st.get("sky_rgb", [150, 180, 220]), np.float32)
            if done.any():
                band = done & (pitch_px > sky_cut - 4) & (pitch_px < top)
                if band.sum() > 500:
                    skycol = np.median(canvas[band], axis=0)
            guide = guide * (1 - skyish[..., None]) + skycol * skyish[..., None]
            if done.any():
                cv = _to_view(canvas, e, px)
                dv = _to_view(done.astype(np.float32), e, px) > 0.5
                dv = ndimage.binary_erosion(dv, iterations=2)
                inp = np.where(dv[..., None], cv, guide)
            else:
                inp = guide
            prompt = st["view_prompts"].get(str(k)) if str(k) in st.get("view_prompts", {}) else \
                st["prompt"] + " " + st.get("view_hints", {}).get(str(k), "")
            if done.any():
                prompt += " " + st.get("continue", "")
            Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)).save(sd / f"in_v{k}.png")
            if st.get("mode") == "inpaint" and done.any():
                mask = ndimage.binary_dilation(~dv, iterations=int(st.get("mask_grow", 24))).astype(np.float32)
                dc = np.asarray(Image.open(f"{base}_depthc.png").convert("L"), np.float32) / 255.0
                cn = np.asarray(Image.open(f"{base}_canny.png").convert("L"), np.float32) / 255.0
                dc = dc * (1 - skyish)
                cn = cn * (skyish < 0.5)
                ip = st.get("inpaint_prompt", st["prompt"]) + " " + st.get("view_hints", {}).get(str(k), "")
                if str(k) in st.get("inpaint_view_prompts", {}):
                    ip = st["inpaint_view_prompts"][str(k)]
                res = _inpaint(Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)), mask, dc, cn, st, ip,
                               f"{vp} вид {k} (yaw {e['yaw']}, pitch {e['pitch']}): раунд 3, дорисовка маской",
                               sd / f"v{k}", int(st.get("seed", 5)) + k)
                out_img = np.asarray(res, np.float32)
            else:
              res = _kontext(Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)), prompt,
                           f"{vp} вид {k} (yaw {e['yaw']}, pitch {e['pitch']}): раунд 3, по порядку", sd / f"v{k}",
                           int(st.get("seed", 5)) + k)
              out_img = np.asarray(res, np.float32)
        # into the panorama: only the part not painted yet
        x, y, inside = _from_view(e, px, dirs, margin)
        if e["pitch"] > -30:
            inside &= pitch_px >= lo_level
        if e["pitch"] < -70:
            inside &= pitch_px < -50
        samp = _bilinear(out_img, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1))
        ov = inside & done
        if ov.sum() > 2000 and not start:                    # colour to the painted overlap
            a, bb = samp[ov], canvas[ov]
            gain = np.clip((bb.std(0) + 1) / (a.std(0) + 1), 0.85, 1.18)
            samp = (samp - a.mean(0)) * gain + bb.mean(0)
            print(f"  v{k}: colour {np.round(a.mean(0)).tolist()} → {np.round(bb.mean(0)).tolist()}")
        new = inside & ~done
        if not new.any():
            continue
        dist = ndimage.distance_transform_edt(~done) if done.any() else np.full(done.shape, 1e9)
        w = np.clip(dist / feather, 0, 1)
        w = (w * w * (3 - 2 * w))[..., None]
        reg = inside & (~done | (dist < feather))
        canvas = np.where(reg[..., None], np.where(done[..., None], canvas * (1 - w) + samp * w, samp), canvas)
        done |= new
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(sd / "canvas.png")
        Image.fromarray((done * 255).astype(np.uint8)).save(sd / "done.png")
        print(f"v{k} placed, done {done.mean():.3f}")
        if stop_after is not None and k == stop_after:
            break
    # sky above: each column's painted sky just below TOP (smoothed sideways) → zenith blue
    if st.get("sky_fill", True):
        rows = np.arange(H)
        prow = 90.0 - (rows + 0.5) / H * 180.0
        band = (prow > top - 5) & (prow < top - 1)
        bm = done[band]
        cols = np.where(bm.any(0)[:, None], (canvas[band] * bm[..., None]).sum(0) / np.maximum(bm.sum(0), 1)[:, None], np.nan)
        good = ~np.isnan(cols[:, 0])
        idx = np.arange(W)
        for c in range(3):
            cols[:, c] = np.interp(idx, idx[good], cols[good, c], period=W)
        cols = ndimage.gaussian_filter1d(cols, 120, axis=0, mode="wrap")
        zen = np.median(cols, axis=0) * np.array([0.86, 0.92, 1.03])
        for r in range(H // 2):
            if prow[r] < top - 6:
                break
            t = np.clip((prow[r] - (top - 2)) / (90 - (top - 2)), 0, 1)
            t = t * t * (3 - 2 * t)
            sky = cols * (1 - t) + zen[None] * t
            k = np.clip((prow[r] - (top - 6)) / 5.0, 0, 1)        # straight band top-6 … top-1
            k = np.where(done[r], k, 1.0)[:, None]
            canvas[r] = canvas[r] * (1 - k) + sky * k
        noise = np.random.default_rng(3).normal(0, 1.0, canvas.shape)
        canvas = canvas + noise * (prow[:, None, None] > top - 6)
    hole = ~done & (pitch_px < 30) if st.get("sky_fill", True) else ~done
    if hole.any():
        print("WARNING holes", int(hole.sum()))
        filled = canvas.copy()
        idx = ndimage.distance_transform_edt(hole, return_distances=False, return_indices=True)
        filled = canvas[idx[0], idx[1]]
        canvas = np.where(hole[..., None], filled, canvas)
    Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(outp, quality=90)
    print("wrote", outp)


def _shift(a: np.ndarray, b: np.ndarray, m: np.ndarray, r: int = 12) -> tuple[int, int]:
    """Integer shift (dy, dx) that best moves image a onto b inside mask m (gradient correlation, ±r px)."""
    ga = np.hypot(*np.gradient(ndimage.gaussian_filter(a.mean(-1), 1.5)))
    gb = np.hypot(*np.gradient(ndimage.gaussian_filter(b.mean(-1), 1.5)))
    m = ndimage.binary_erosion(m, iterations=r + 2)
    if m.sum() < 5000:
        return 0, 0
    best, arg = -1e18, (0, 0)
    ys, xs = np.where(m)
    sel = np.random.default_rng(1).choice(len(ys), min(len(ys), 60000), replace=False)
    ys, xs = ys[sel], xs[sel]
    for dy in range(-r, r + 1, 1):
        for dx in range(-r, r + 1, 1):
            v = float((ga[np.clip(ys - dy, 0, a.shape[0] - 1), np.clip(xs - dx, 0, a.shape[1] - 1)] * gb[ys, xs]).sum())
            if v > best:
                best, arg = v, (dy, dx)
    return arg


def _gain_field(samp: np.ndarray, canvas: np.ndarray, inside: np.ndarray, ref: np.ndarray, s: float = 60.0) -> np.ndarray:
    """Multiplicative colour field: where the new view overlaps the finished part, canvas / new (blurred); spread
    over the whole view by normalised convolution — the exposure of the new view follows its neighbours smoothly."""
    m = (inside & ref).astype(np.float32)
    if m.sum() < 2000:
        return samp
    num = np.stack([ndimage.gaussian_filter(canvas[..., c] * m, s) for c in range(3)], -1)
    den = np.stack([ndimage.gaussian_filter(samp[..., c] * m, s) for c in range(3)], -1)
    wm = ndimage.gaussian_filter(m, s)
    ratio = np.clip((num + 1) / (den + 1), 0.6, 1.6)
    # outside the overlap: the overlap's ratio, spread wider
    big = 260.0
    rn = np.stack([ndimage.gaussian_filter(ratio[..., c] * wm, big) for c in range(3)], -1)
    rw = ndimage.gaussian_filter(wm, big)[..., None]
    far = np.where(rw > 1e-4, rn / np.maximum(rw, 1e-4), 1.0)
    a = np.clip(wm / 0.5, 0, 1)[..., None]
    field = ratio * a + far * (1 - a)
    return samp * field


def _was_done(sd: Path, k: int) -> bool:
    return (sd / f"done_v{k}").exists()


def _side_of_seam(canvas, samp, inside, done, yk: float, yn: float) -> np.ndarray:
    """Mask of the pixels on the new view's side of a top-to-bottom cut seam between the view centres yk, yn."""
    from pano_cut import _cost, _vseam
    ck = (0.5 + ((yk + 180) % 360 - 180) / 360) * W
    cn = (0.5 + ((yn + 180) % 360 - 180) / 360) * W
    d = (cn - ck + W / 2) % W - W / 2                     # signed column distance to the neighbour's centre
    lo_c, hi_c = (ck + d * 0.12, ck + d * 0.88) if d > 0 else (ck + d * 0.88, ck + d * 0.12)
    cols = (np.arange(int(lo_c), int(hi_c)) % W)
    rows = np.where(inside[:, cols].any(1))[0]
    r0, r1 = rows.min(), rows.max() + 1
    va = done[r0:r1][:, cols]
    vb = inside[r0:r1][:, cols]
    cost = _cost(canvas[r0:r1][:, cols], samp[r0:r1][:, cols], va, vb)
    cost = np.where(va & vb, cost, 50.0)                  # outside the overlap: cheap to pass, no preference
    s = _vseam(cost)
    seam = np.full(H, int((lo_c + hi_c) / 2), float)
    seam[r0:r1] = int(lo_c) + s
    seam[:r0] = seam[r0]
    seam[r1:] = seam[r1 - 1]
    X = np.arange(W)[None, :].astype(float)
    xr = (X - ck + W / 2) % W - W / 2                     # column relative to the new view's centre
    sr = ((seam[:, None] - ck + W / 2) % W - W / 2)
    return (xr < sr) if d > 0 else (xr > sr)


def clean(st: dict, outp: Path) -> None:
    """Sequential Kontext clean-up of an existing painted panorama (STYLE: source, views, order, prompt, …).

    Every view is the SOURCE panorama projected into it, with the part already cleaned (canvas) in place of the
    source; Kontext removes the defects (ghost walls, bands, cut trees, floating leaves, sky swirls) and continues
    the cleaned part; only the new part goes into the canvas (shift-aligned to the input, colour-matched to the
    cleaned overlap, narrow feather). Pixels no view cleaned keep the source; the sky above TOP is a gradient that
    continues each column's sky."""
    sd = Path(st["dir"])
    sd.mkdir(parents=True, exist_ok=True)
    px = int(st.get("px", 1024))
    src = np.asarray(Image.open(st["source"]).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    views = {int(e["k"]): e for e in st["views"]}
    dirs = _dirs(W)
    pitch_px = np.degrees(np.arcsin(np.clip(dirs[..., 1], -1, 1)))
    canvas = src.copy()
    done = np.zeros((H, W), bool)
    margin = int(st.get("margin", 24))
    feather = float(st.get("feather", 12))
    top = float(st.get("top", 50))
    lo = float(st.get("lo", -90))
    for k in st["order"]:
        e = views[k]
        cv = _to_view(canvas, e, px)
        dv = _to_view(done.astype(np.float32), e, px) > 0.5
        inp = cv
        prompt = st["prompt"] + " " + st.get("view_hints", {}).get(str(k), "")
        if dv.any():
            prompt += " " + st.get("continue", "")
        Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)).save(sd / f"in_v{k}.png")
        res = _kontext(Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)), prompt,
                       f"{st['vp']} вид {k} (yaw {e['yaw']}, pitch {e['pitch']}, fov {e['fov']}): раунд 3, чистка по порядку",
                       sd / f"v{k}", int(st.get("seed", 5)) + k)
        out_img = np.asarray(res, np.float32)
        dy, dx = _shift(out_img, inp, np.ones(dv.shape, bool) if not dv.any() else dv)
        if (dy, dx) != (0, 0):
            out_img = ndimage.shift(out_img, (-dy, -dx, 0), order=1, mode="nearest")
        print(f"  v{k}: shift to the input {dy, dx}")
        x, y, inside = _from_view(e, px, dirs, margin)
        inside &= (pitch_px <= float(e.get("hi", top + 4))) & (pitch_px >= float(e.get("lo", lo)))
        samp = _bilinear(out_img, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1))
        if st.get("gain_ref") == "all":                 # the source is good everywhere: follow its exposure
            _, _, vis = _from_view(e, px, dirs, margin)
            samp = _gain_field(samp, canvas, vis, vis, float(st.get("gain_sigma", 120)))
        else:
            samp = _gain_field(samp, canvas, inside, done if done.any() else inside)
        # which pixels the new view takes: right / left of a cut seam through the overlap with each finished
        # neighbour (where the two agree best), never pixels deep inside the finished part
        take = inside.copy()
        if done.any() and not e.get("noseam"):
            yk = e["yaw"]
            for nb in st["order"]:
                if nb == k or not _was_done(sd, nb) or views[nb].get("noseam"):
                    continue
                yn = views[nb]["yaw"]
                dyaw = (yn - yk + 540) % 360 - 180
                if abs(dyaw) > float(st.get("nb_max", 60)):
                    continue
                take &= _side_of_seam(canvas, samp, inside, done, yk, yn)
            take &= ~(done & ~inside)
        # bottom / view borders: wide feather into what is there (the source ground)
        dist_o = ndimage.distance_transform_edt(take)
        w = np.clip(dist_o / feather, 0, 1)
        w = (w * w * (3 - 2 * w))[..., None]
        canvas = canvas * (1 - w) + samp * w
        done |= take & (dist_o >= feather * 0.6)
        (sd / f"done_v{k}").write_text("1")
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(sd / "canvas.jpg", quality=92)
        print(f"v{k} placed, done {done.mean():.3f}")
        if st.get("stop_after") is not None and k == st["stop_after"]:
            break
    # sky: above TOP−6 a gradient continuing each column's sky (sky-coloured samples only, smoothed sideways)
    if st.get("sky_fill", True):
        prow = 90.0 - (np.arange(H) + 0.5) / H * 180.0
        band = (prow > top - 8) & (prow < top - 3)
        cols = canvas[band].mean(0)
        lum = cols.mean(-1)
        blu = cols[:, 2] - cols[:, 0]
        skyref = np.median(cols[(lum > np.percentile(lum, 40))], axis=0)
        bad = (lum < skyref.mean() * 0.85) | (blu < (skyref[2] - skyref[0]) * 0.5)
        cols = np.where(bad[:, None], skyref[None], cols)
        cols = ndimage.gaussian_filter1d(cols, 160, axis=0, mode="wrap")
        zen = np.median(cols, axis=0) * np.array([0.86, 0.92, 1.03])
        for r in range(H // 2):
            if prow[r] < top - 8:
                break
            t = np.clip((prow[r] - (top - 4)) / (90 - (top - 4)), 0, 1)
            t = t * t * (3 - 2 * t)
            sky = cols * (1 - t) + zen[None] * t
            kk = np.clip((prow[r] - (top - 8)) / 6.0, 0, 1)
            kk = kk * kk * (3 - 2 * kk)
            canvas[r] = canvas[r] * (1 - kk) + sky * kk
        canvas += np.random.default_rng(3).normal(0, 1.0, canvas.shape) * (prow[:, None, None] > top - 8)
    Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(outp, quality=90)
    print("wrote", outp)


def patch(st: dict, inp: Path, outp: Path) -> None:
    """One local fix: the panorama seen through a view (yaw, pitch, fov), edited by Kontext (prompt), pasted back
    only inside BOX (fractions of the view: x0, y0, x1, y1) with a soft edge, colour-matched around the box."""
    px = int(st.get("px", 1024))
    pano = np.asarray(Image.open(inp).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    e = {"yaw": st["yaw"], "pitch": st["pitch"], "fov": st["fov"]}
    view = _to_view(pano, e, px)
    sd = Path(st["dir"])
    sd.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(view, 0, 255).astype(np.uint8)).save(sd / "in.png")
    res = np.asarray(_kontext(Image.fromarray(np.clip(view, 0, 255).astype(np.uint8)), st["prompt"],
                              f"{st['vp']}: правка «{st['name']}» (yaw {e['yaw']}, pitch {e['pitch']}, fov {e['fov']})",
                              sd / "k", int(st.get("seed", 7))), np.float32)
    x0, y0, x1, y1 = [int(round(v * px)) for v in st["box"]]
    m = np.zeros((px, px), np.float32)
    m[y0:y1, x0:x1] = 1
    soft = float(st.get("soft", 24))
    m = ndimage.gaussian_filter(m, soft / 2)
    m = np.clip((m - 0.02) / 0.5, 0, 1)
    ring = (ndimage.gaussian_filter((m > 0).astype(np.float32), soft) > 0.01) & (m < 0.05)
    if ring.sum() > 500:
        res = (res - res[ring].mean(0)) * 1.0 + view[ring].mean(0)
    lf = st.get("lowfreq")
    if lf:
        # the view's own slow light and colour (sky gradient) put back onto the repaint, except inside EXCLUDE (the
        # defect being removed): normalised blur of (view − repaint) with the defect left out
        wgt = np.ones((px, px), np.float32)
        ex = [int(round(v * px)) for v in lf.get("exclude", [0, 0, 0, 0])]
        wgt[ex[1]:ex[3], ex[0]:ex[2]] = 0
        sg = float(lf.get("sigma", 80))
        den = ndimage.gaussian_filter(wgt, sg)
        corr = np.stack([ndimage.gaussian_filter((view - res)[..., c] * wgt, sg) for c in range(3)], -1)
        res = res + corr / np.maximum(den, 1e-3)[..., None]
    dirs = _dirs(W)
    x, y, inside = _from_view(e, px, dirs, 2)
    mm = _bilinear(m, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1)) * inside
    rr = _bilinear(res, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1))
    out = pano * (1 - mm[..., None]) + rr * mm[..., None]
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(outp, quality=92)
    print("patched", outp)


def sky(inp: Path, outp: Path, p0: float = 30.0, p1: float = 37.0, thr: float = 38.0, deg: int = 2) -> None:
    """See the module doc (sky): a smooth sky above p0, everything that is not sky kept."""
    a = np.asarray(Image.open(inp).convert("RGB"), np.float32)
    h, w, _ = a.shape
    pitch = 90.0 - (np.arange(h) + 0.5) * 180.0 / h
    y0 = int((0.5 - p0 / 180) * h)
    reg = a[:y0]
    lum = reg.mean(-1)
    sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 7) - ndimage.uniform_filter(lum, 7) ** 2, 0))
    # sky: bright and smooth; blue — or, low over the sunset, warm (a crown is darker or busier, a lit wall warmer)
    warm_ok = (pitch[:y0] < 30)[:, None]
    cand = ((reg[..., 2] > reg[..., 0] - 5) | (warm_ok & (reg[..., 0] - reg[..., 2] < 70))) & (lum > 110) & (sd < 6)
    t = (pitch[:y0] - 60) / 30
    vand = np.stack([t ** i for i in range(deg + 1)], 1)
    blk = 8
    nb = w // blk
    coef = np.zeros((nb, 3, deg + 1), np.float32)
    ok = cand
    rows_all = np.repeat(np.arange(y0)[:, None], blk, 1)
    model = reg
    cnt = np.zeros(nb, np.float32)
    for _ in range(2):
        for j in range(nb):
            sl = slice(j * blk, (j + 1) * blk)
            m = ok[:, sl]
            rows = rows_all[m]
            cnt[j] = len(rows)
            if len(rows) < 40:
                coef[j] = 0
                cnt[j] = 0
                continue
            for c in range(3):
                coef[j, c] = np.linalg.lstsq(vand[rows], reg[:, sl, c][m], rcond=None)[0]
        # sideways: weighted by how much sky each block saw (a block mostly behind a tower or a crown counts little)
        wv = np.minimum(cnt, 4000.0)[:, None, None]
        cs = (ndimage.gaussian_filter1d(coef * wv, 24, axis=0, mode="wrap")
              / np.maximum(ndimage.gaussian_filter1d(np.broadcast_to(wv, coef.shape).copy(), 24, axis=0, mode="wrap"), 1e-3))
        model = np.repeat(np.einsum("yk,jck->yjc", vand, cs), blk, 1)
        ok = cand & (np.abs(reg - model).max(-1) < thr * 0.6)
    # high up only sky, crowns' tips and a tower top are expected: dark streaks there go too (a lit stone stays)
    thr_p = thr * (1 + np.clip((pitch[:y0] - 40) / 10, 0, 0.6))[:, None]
    wgt = np.clip(1.6 - np.abs(reg - model).max(-1) / thr_p, 0, 1)
    wgt = ndimage.gaussian_filter(wgt, 1.0)
    ramp = np.clip((pitch[:y0] - p0) / (p1 - p0), 0, 1)[:, None]
    wgt = np.maximum(wgt * ramp, (pitch[:y0] > 78)[:, None].astype(np.float32))
    grain = ndimage.gaussian_filter(np.random.default_rng(3).normal(0, 2.0, (y0, w)), 0.8)[..., None]
    out = a.copy()
    out[:y0] = reg * (1 - wgt[..., None]) + (model + grain) * wgt[..., None]
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(outp, quality=93)
    print("sky smoothed", outp)


def wrapseam(inp: Path, outp: Path, reach: int = 220) -> None:
    """The panorama's own edge (yaw ±180) made continuous: the light and colour step between the first and the last
    columns (per row, smoothed) is spread half to each side over REACH columns. (The views' exposure fields are
    computed without wrapping round, so a view centred on yaw 180 can leave a step there.)"""
    a = np.asarray(Image.open(inp).convert("RGB"), np.float32)
    h, w, _ = a.shape
    k = 6
    d = a[:, -k:].mean(1) - a[:, :k].mean(1)
    d = np.clip(ndimage.gaussian_filter1d(d, 8, axis=0), -70, 70)
    t = np.clip(1 - np.arange(reach) / reach, 0, 1)
    t = t * t * (3 - 2 * t)
    a[:, :reach] += d[:, None, :] * 0.5 * t[None, :, None]
    a[:, w - reach:] -= d[:, None, :] * 0.5 * t[::-1][None, :, None]
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(outp, quality=93)
    print("wrap seam evened", outp)


def main() -> int:
    if sys.argv[1] == "run":
        run(Path(sys.argv[2]), json.loads(Path(sys.argv[3]).read_text()), Path(sys.argv[4]))
    elif sys.argv[1] == "patch":
        patch(json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3]), Path(sys.argv[4]))
    elif sys.argv[1] == "wrapseam":
        wrapseam(Path(sys.argv[2]), Path(sys.argv[3]))
    elif sys.argv[1] == "sky":
        sky(Path(sys.argv[2]), Path(sys.argv[3]), *(float(x) for x in sys.argv[4:5]))
    elif sys.argv[1] == "clean":
        clean(json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
