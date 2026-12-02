#!/usr/bin/env python3
"""Art pilot 02 (brief 34): paint a viewpoint's panorama over the 3D blockout with FLUX + structure control (fal).

  prep   DIR                       canny edges for every view of art_src/render_guides.gd (from depth + ID + beauty)
  paint  DIR STYLE.json [k …]      one FLUX [dev] generation per view (fal-ai/flux-general, ControlNet Union:
                                   depth + canny); STYLE.json: {prompt, seed, depth_scale, canny_scale, steps, …}
  stitch DIR OUT.jpg [--width W]   views → equirect (pano_math contract: u = 0.5 + yaw/360, v = 0.5 − pitch/180),
                                   weights falling off to each view's border (seams blended), the colour of every
                                   view matched to its neighbours in the overlaps first
  idcheck DIR                      how well the painting kept the skeleton: per view the edges of the ID pass
                                   (things with touch zones) against the edges of the painting (chamfer distance)

Every fal request goes through the pilot's logger (docs/art/pilot-02-log.md, cap from the env PILOT_CAP).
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
from PIL import Image, ImageFilter
from scipy import ndimage

FAL = os.environ.get("FAL_CLIENT", "")
SEAM_POW = float(os.environ.get("SEAM_POW", "1.5"))
BORDER = int(os.environ.get("BORDER", "6"))
SKIP = {int(x) for x in os.environ.get("SKIP_VIEWS", "").split(",") if x}   # views left out of the stitch   # higher: each pixel from the nearest view centre (less ghosting)          # path of the logging client (scratch tool), set by the caller


def views(d: Path) -> dict:
    return json.loads((d / "views.json").read_text())


def _edges(a: np.ndarray, thr: float) -> np.ndarray:
    gx = ndimage.sobel(a, 1)
    gy = ndimage.sobel(a, 0)
    return np.hypot(gx, gy) > thr


def prep(d: Path) -> None:
    v = views(d)
    for e in v["views"]:
        k = e["k"]
        base = d / f"{v['vp']}_v{k}"
        dep = np.asarray(Image.open(f"{base}_depth.png").convert("L"), dtype=np.float32) / 255.0
        idp = np.asarray(Image.open(f"{base}_id.png").convert("RGB"), dtype=np.int32)
        bea = np.asarray(Image.open(f"{base}_beauty.png").convert("L"), dtype=np.float32) / 255.0
        idk = idp[..., 0] * 65536 + idp[..., 1] * 256 + idp[..., 2]
        cp = Path(f"{base}_crowns.png")
        crown = np.asarray(Image.open(cp).convert("L")) > 127 if cp.exists() else np.zeros_like(dep, bool)
        crown_zone = ndimage.binary_dilation(crown, iterations=12)
        if crown.any():                     # tree crowns: only a soft blob in the depth (real trees get painted there)
            soft = ndimage.gaussian_filter(dep, 18)
            dep = np.where(crown_zone, soft, dep)
            Image.fromarray((dep * 255).astype(np.uint8)).save(f"{base}_depthc.png")
        else:
            Image.fromarray((dep * 255).astype(np.uint8)).save(f"{base}_depthc.png")
        e1 = _edges(dep, 0.10)
        e2 = (np.abs(np.diff(idk, axis=0, prepend=idk[:1])) + np.abs(np.diff(idk, axis=1, prepend=idk[:, :1]))) > 0
        e3 = _edges(ndimage.gaussian_filter(bea, 1.0), 0.35) & (dep > 0.02)   # blockout outlines; not in the sky
        sky = dep <= 0.004
        e4 = sky ^ ndimage.binary_erosion(sky, iterations=1)                    # the skyline
        edge = (e1 & ~ndimage.binary_dilation(sky, iterations=2)) | e2 | e3 | e4
        edge = ndimage.binary_dilation(edge & ~crown_zone, iterations=1)
        Image.fromarray((edge * 255).astype(np.uint8)).save(f"{base}_canny.png")
        print("canny", base.name)


def _data_uri(p: Path) -> str:
    return "data:image/png;base64," + base64.b64encode(p.read_bytes()).decode()


def paint(d: Path, style_path: Path, only: list[int]) -> None:
    v = views(d)
    st = json.loads(style_path.read_text())
    out = d / st.get("out", "paint")
    out.mkdir(exist_ok=True)
    px = v["px"]
    mp = px * px / 1e6
    for e in v["views"]:
        k = e["k"]
        if only and k not in only:
            continue
        base = d / f"{v['vp']}_v{k}"
        prompt = st["prompt"] + (" " + st["view_hints"].get(str(k), "") if st.get("view_hints") else "")
        if str(k) in st.get("view_prompts", {}):     # looking down / up: its own prompt (no walls on the ground)
            prompt = st["view_prompts"][str(k)]
        controls = [{"control_image_url": _data_uri(Path(f"{base}_depthc.png")), "control_mode": "depth",
                     "conditioning_scale": st.get("depth_scale", 0.6), "end_percentage": st.get("depth_end", 0.8)}]
        if st.get("canny_scale", 0) > 0:
            controls.append({"control_image_url": _data_uri(Path(f"{base}_canny.png")), "control_mode": "canny",
                             "conditioning_scale": st["canny_scale"], "end_percentage": st.get("canny_end", 0.6)})
        payload = {"prompt": prompt, "image_size": {"width": px, "height": px}, "num_inference_steps": st.get("steps", 28),
                   "guidance_scale": st.get("guidance", 3.5), "seed": st.get("seed", 7), "num_images": 1,
                   "enable_safety_checker": True, "output_format": "png",
                   "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
        model = "fal-ai/flux-general"
        if st.get("kontext"):                       # FLUX Kontext [pro]: restyle the render, keep the composition
            model = "fal-ai/flux-pro/kontext"
            payload = {"image_url": _data_uri(Path(f"{base}_beauty.png")), "prompt": prompt, "guidance_scale": st.get("guidance", 3.5),
                       "num_images": 1, "output_format": "png", "seed": st.get("seed", 11)}
            r = subprocess.run([sys.executable, FAL, model, f"{v['vp']} вид {k} (yaw {e['yaw']}, pitch {e['pitch']}): {st.get('name', '')}",
                                "0.04", str(out / f"v{k}")], input=json.dumps(payload), text=True, capture_output=True)
            print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
            src = out / f"v{k}" / "00.png"
            if src.exists():
                im = Image.open(src).convert("RGB")
                if im.size != (px, px):
                    im = im.resize((px, px), Image.LANCZOS)
                im.save(out / f"v{k}.png")
            continue
        if st.get("img2img"):                       # restyle the blockout render itself (its light and colours)
            model = "fal-ai/flux-general/image-to-image"
            payload["image_url"] = _data_uri(Path(f"{base}_beauty.png"))
            payload["strength"] = st.get("view_strength", {}).get(str(k), st["img2img"])
            payload.pop("image_size")
        if st.get("style_image"):
            payload["ip_adapters"] = [{"path": "XLabs-AI/flux-ip-adapter", "image_encoder_path": "openai/clip-vit-large-patch14",
                                       "image_url": st["style_image"], "scale": st.get("style_scale", 0.4)}]
        what = f"{v['vp']} вид {k} (yaw {e['yaw']}, pitch {e['pitch']}): {st.get('name', 'роспись')}"
        r = subprocess.run([sys.executable, FAL, model, what, f"{0.075 * mp:.3f}", str(out / f"v{k}")],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-300:], r.stderr.strip()[-300:])
        src = out / f"v{k}" / "00.png"
        if src.exists():
            src.replace(out / f"v{k}.png")


# ------------------------------------------------------------------ stitching

def _view_basis(yaw: float, pitch: float) -> np.ndarray:
    """rows: right, up, forward of the view camera in the panorama frame (x right at yaw 90, y up, z ahead)."""
    y, p = math.radians(yaw), math.radians(pitch)
    fwd = np.array([math.cos(p) * math.sin(y), math.sin(p), math.cos(p) * math.cos(y)])
    right = np.array([math.cos(y), 0.0, -math.sin(y)])
    up = np.cross(fwd, right)
    return np.stack([right, up, fwd])


def _sample(img: np.ndarray, dirs: np.ndarray, yaw: float, pitch: float, fov: float):
    b = _view_basis(yaw, pitch)
    loc = dirs @ b.T                                   # (…, 3): right, up, fwd
    f = (img.shape[1] / 2) / math.tan(math.radians(fov / 2))
    z = loc[..., 2]
    ok = z > 1e-3
    x = np.where(ok, loc[..., 0] / np.maximum(z, 1e-3) * f + img.shape[1] / 2, -1)
    yv = np.where(ok, -loc[..., 1] / np.maximum(z, 1e-3) * f + img.shape[0] / 2, -1)
    m = BORDER                                         # generated views often have a dark 1–4 px frame
    inside = ok & (x >= m) & (x < img.shape[1] - 1 - m) & (yv >= m) & (yv < img.shape[0] - 1 - m)
    # weight: distance to the border of the view (feathered seams)
    bx = np.minimum(x, img.shape[1] - 1 - x) / (img.shape[1] / 2)
    by = np.minimum(yv, img.shape[0] - 1 - yv) / (img.shape[0] / 2)
    w = np.where(inside, np.clip(np.minimum(bx, by), 0, 1) ** SEAM_POW, 0.0)
    xi = np.clip(x, 0, img.shape[1] - 2)
    yi = np.clip(yv, 0, img.shape[0] - 2)
    x0, y0 = np.floor(xi).astype(int), np.floor(yi).astype(int)
    fx, fy = (xi - x0)[..., None], (yi - y0)[..., None]
    c = (img[y0, x0] * (1 - fx) * (1 - fy) + img[y0, x0 + 1] * fx * (1 - fy) + img[y0 + 1, x0] * (1 - fx) * fy
         + img[y0 + 1, x0 + 1] * fx * fy)
    return c, w


def _smooth(x: np.ndarray, a: float, b: float) -> np.ndarray:
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def _dirs(W: int) -> np.ndarray:
    H = W // 2
    u = (np.arange(W) + 0.5) / W
    v = (np.arange(H) + 0.5) / H
    yaw = (u - 0.5) * 2 * math.pi
    pitch = (0.5 - v) * math.pi
    Y, P = np.meshgrid(yaw, pitch)
    return np.stack([np.cos(P) * np.sin(Y), np.sin(P), np.cos(P) * np.cos(Y)], -1)


def stitch(d: Path, out_path: Path, width: int, sub: str = "paint", gain_match: bool = True) -> None:
    v = views(d)
    dirs = _dirs(width)
    imgs = {}
    for e in v["views"]:
        p = d / sub / f"v{e['k']}.png"
        if p.exists() and e["k"] not in SKIP:
            imgs[e["k"]] = np.asarray(Image.open(p).convert("RGB"), dtype=np.float32)
    samples = {}
    pitch_px = np.degrees(np.arcsin(np.clip(dirs[..., 1], -1, 1)))
    for e in v["views"]:
        if e["k"] in imgs:
            c, w = _sample(imgs[e["k"]], dirs, e["yaw"], e["pitch"], e["fov"])
            # rings have priority by pitch: the level ring owns the band ±35°, the upper / lower rings only beyond,
            # the straight-down view only near the nadir — fewer ghosts where two paintings disagree
            p0 = e["pitch"]
            if p0 >= 30:
                w = w * (0.03 + 0.97 * _smooth(pitch_px, 26.0, 44.0))
            elif -70 < p0 <= -30:
                w = w * (0.03 + 0.97 * _smooth(-pitch_px, 30.0, 46.0))
            elif p0 <= -70:
                w = w * (0.03 + 0.97 * _smooth(-pitch_px, 60.0, 76.0))
            boost = dict(x.split(":") for x in os.environ.get("VIEW_BOOST", "").split(",") if x)   # "k:factor"
            if str(e["k"]) in boost:
                w = w * float(boost[str(e["k"])])
            samples[e["k"]] = (c, w)
    # the upper / lower / nadir views take the level ring's colour where they overlap it (mean and spread of each
    # channel): their sky and ground then continue the level ring's instead of making a band
    level = [e["k"] for e in v["views"] if e["k"] in samples and abs(e["pitch"]) < 30]
    matched: set = set()
    if level:
        lacc = np.zeros(dirs.shape[:2] + (3,))
        lw = np.zeros(dirs.shape[:2])
        for k in level:
            c, w = samples[k]
            lacc += c * w[..., None]
            lw += w
        lref = lacc / np.maximum(lw[..., None], 1e-6)
        for e in v["views"]:
            k = e["k"]
            if k not in samples or k in level:
                continue
            c, w = samples[k]
            m = (w > 1e-5) & (lw > 1e-5)
            if m.sum() < 2000:
                continue
            src, ref = c[m], lref[m]
            sm, ss = src.mean(0), src.std(0) + 1e-3
            rm, rs = ref.mean(0), ref.std(0) + 1e-3
            scale = np.clip(rs / ss, 0.7, 1.4)
            samples[k] = ((c - sm) * scale + rm, w)
            matched.add(k)
            print(f"  view {k}: colour to the level ring {np.round(sm).tolist()} → {np.round(rm).tolist()}")
        # the straight-down view: to the level + lower rings around it
        for e in v["views"]:
            k = e["k"]
            if k not in samples or e["pitch"] > -70:
                continue
            racc = np.zeros(dirs.shape[:2] + (3,))
            rw = np.zeros(dirs.shape[:2])
            for k2, (c2, w2) in samples.items():
                if k2 != k:
                    racc += c2 * w2[..., None]
                    rw += w2
            c, w = samples[k]
            m = (w > 1e-5) & (rw > 1e-5)
            if m.sum() > 2000:
                ref = racc[m] / rw[m][..., None]
                src = c[m]
                samples[k] = ((c - src.mean(0)) * np.clip((ref.std(0) + 1e-3) / (src.std(0) + 1e-3), 0.7, 1.4) + ref.mean(0), w)
                matched.add(k)
                print(f"  view {k}: nadir colour to its neighbours")
    gains = {k: np.ones(3) for k in samples}
    if gain_match and len(samples) > 1:
        # per-view colour gain so the overlaps agree (a few rounds of averaging towards the neighbours)
        for _ in range(6):
            for k, (c, w) in samples.items():
                if k in matched:
                    continue
                num = np.zeros(3)
                den = np.zeros(3)
                for k2, (c2, w2) in samples.items():
                    if k2 == k:
                        continue
                    m = (w > 0.05) & (w2 > 0.05)
                    if m.sum() < 500:
                        continue
                    num += (c2[m] * gains[k2]).mean(0) * m.sum()
                    den += (c[m] * gains[k]).mean(0) * m.sum()
                if den.sum() > 0:                  # one factor for all channels: brightness only, no colour casts
                    gains[k] = gains[k] * float(np.clip((num.sum() / max(den.sum(), 1e-3)) ** 0.5, 0.8, 1.25))
    acc = np.zeros(dirs.shape[:2] + (3,))
    wsum = np.zeros(dirs.shape[:2])
    for k, (c, w) in samples.items():
        acc += c * gains[k] * w[..., None]
        wsum += w
    eq = acc / np.maximum(wsum[..., None], 1e-6)
    holes = wsum < 1e-6
    if os.environ.get("SKY_FILL", "1") == "1":
        # the sky above the paintings: a gradient from the painted sky at 35–50° to a deeper zenith blue; where the
        # views thin out at their upper borders the painting fades into it (no smeared columns)
        H = eq.shape[0]
        pitch_row = 90.0 - (np.arange(H) + 0.5) / H * 180.0
        band = (pitch_row > 35) & (pitch_row < 50)
        sky_px = eq[band][(wsum[band] ** (1.0 / SEAM_POW) > 0.3)]
        lum = sky_px.mean(-1) if len(sky_px) else np.array([0.0])
        base = np.median(sky_px[lum > np.percentile(lum, 40)], axis=0) if len(sky_px) > 100 else np.array([150.0, 170.0, 200.0])
        zen = base * np.array([0.82, 0.9, 1.04])
        t = np.clip((pitch_row - 35.0) / 50.0, 0, 1)[:, None]
        sky_row = base[None, :] * (1 - t) + zen[None, :] * t
        cover = np.clip(wsum, 0, None) ** (1.0 / SEAM_POW)            # back to «how deep inside a view»
        blend = np.clip((cover - 0.08) / 0.3, 0, 1) ** 1.5
        blend = np.where(pitch_row[:, None] > 28, blend, 1.0)
        blend = blend * np.clip((84.0 - pitch_row[:, None]) / 10.0, 0, 1)   # the zenith is always the gradient
        blend = blend[..., None]
        eq = eq * blend + sky_row[:, None, :] * (1 - blend)
        holes = holes & (pitch_row[:, None] <= 28)
    if holes.any():
        eq[holes] = 0
    Image.fromarray(np.clip(eq, 0, 255).astype(np.uint8)).save(out_path, quality=88)
    print("stitched", out_path, {k: np.round(g, 3).tolist() for k, g in gains.items()}, "holes", int(holes.sum()))


def idcheck(d: Path, sub: str = "paint") -> None:
    """Chamfer distance (px at 1024) from the ID-pass edges to the nearest painted edge, per view and per thing."""
    v = views(d)
    rows = []
    for e in v["views"]:
        k = e["k"]
        p = d / sub / f"v{k}.png"
        if not p.exists():
            continue
        base = d / f"{v['vp']}_v{k}"
        idp = np.asarray(Image.open(f"{base}_id.png").convert("RGB"), dtype=np.int32)
        idk = idp[..., 0] * 65536 + idp[..., 1] * 256 + idp[..., 2]
        pa = np.asarray(Image.open(p).convert("L"), dtype=np.float32) / 255.0
        pe = _edges(ndimage.gaussian_filter(pa, 1.5), 0.25)
        dist = ndimage.distance_transform_edt(~pe)
        for oid, col in v["ids"].items():
            c = int(col[:2], 16) * 65536 + int(col[2:4], 16) * 256 + int(col[4:6], 16)
            m = idk == c
            if m.sum() < 400:
                continue
            border = m & ~ndimage.binary_erosion(m, iterations=2)
            dd = dist[border]
            rows.append((k, oid, int(m.sum()), float(np.median(dd)), float(np.percentile(dd, 90))))
    print(f"{'view':>4} {'thing':24} {'px':>7} {'median':>7} {'p90':>6}")
    for r in rows:
        print(f"{r[0]:>4} {r[1]:24} {r[2]:>7} {r[3]:7.1f} {r[4]:6.1f}")
    (d / sub / "idcheck.json").write_text(json.dumps(rows, indent=1))


def main() -> int:
    cmd, d = sys.argv[1], Path(sys.argv[2])
    if cmd == "prep":
        prep(d)
    elif cmd == "paint":
        paint(d, Path(sys.argv[3]), [int(x) for x in sys.argv[4:]])
    elif cmd == "stitch":
        w = int(sys.argv[sys.argv.index("--width") + 1]) if "--width" in sys.argv else 4096
        sub = sys.argv[sys.argv.index("--sub") + 1] if "--sub" in sys.argv else "paint"
        stitch(d, Path(sys.argv[3]), w, sub)
    elif cmd == "idcheck":
        idcheck(d, sys.argv[3] if len(sys.argv) > 3 else "paint")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
