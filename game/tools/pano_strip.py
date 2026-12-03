#!/usr/bin/env python3
"""Zone 1 art round 3: paint a viewpoint's panorama as ONE equirectangular belt instead of 8–18 separate views.

Round 1–2 painted every view of art_src/render_guides.gd on its own and blended them (pano_paint.py stitch): the
neighbours never quite agreed — half trees, crowns without trunks, ghost walls, bands where views met, swirls in the
sky. Here the guide views are reprojected into one equirect belt (pitch HI … LO) and painted in one go, so nothing
can disagree inside it; only the wrap at yaw ±180 is reconciled by one extra pass.

  guide   DIR [--w 2048]         views of DIR (render_guides.gd + pano_paint.py prep) → DIR/strip/w<W>_{beauty,depth,
                                 id,canny,crowns}.png: the belt rows of a W×W/2 equirect, each pixel from the view whose
                                 centre is nearest (exact: all views are renders of one 3D scene). Depth is re-encoded as
                                 radial distance (views store camera z). Above SKY_CUT° crowns and sky are forced to sky in
                                 the control and the start image: tree tops end inside the belt, the cap above is sky.
  base    DIR STYLE.json         flux-general image-to-image (start = belt beauty, strength ~0.9) with ControlNet Union
                                 depth + canny at 2048 → DIR/strip/base.png
  wrap    DIR STYLE.json         the belt rolled half a turn, a 1024-wide window over the old wrap repainted (strength
                                 ~0.55) and feathered in → DIR/strip/base_w.png
  refine  DIR STYLE.json         ×2 to 4096 and repaint in overlapping tiles at low strength (detail; tiles start from the
                                 same image, so they agree) → DIR/strip/fine.png
  ktiles  DIR STYLE.json         step 2: the step-1 belt ×2 (4096) made photographic by FLUX Kontext [pro] in 90° tiles, one
                                 after the other round the circle; each tile gets the finished edge of the one before it
                                 (Kontext keeps what is already photographic), so neighbours continue each other instead
                                 of being blended → DIR/strip/kont.png
  compose DIR OLD.jpg OUT.jpg    belt into the old panorama: below the belt the old ground (colour matched per column),
                                 above it a sky gradient continuing the belt's own sky column by column (straight band,
                                 no view borders → no swirls)
  idcheck DIR [IMG]              per touchable thing (ID pass): median / p90 distance of its outline to painted edges

Belt rows (equirect, v = 0.5 − pitch/180): HI = 56.25°, LO = −78.75° by default (env BELT_HI / BELT_LO).
Every fal request goes through the logging client given in env FAL_CLIENT (docs/art/zone1-paint-log.md).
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

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pano_paint import _view_basis, _edges  # noqa: E402

FAL = os.environ.get("FAL_CLIENT", "")
HI = float(os.environ.get("BELT_HI", "56.25"))
LO = float(os.environ.get("BELT_LO", "-78.75"))
SKY_CUT = float(os.environ.get("SKY_CUT", "46"))


def _rows(W: int) -> tuple[int, int]:
    H = W // 2
    return int(round((90 - HI) / 180 * H)), int(round((90 - LO) / 180 * H))


def _belt_dirs(W: int) -> tuple[np.ndarray, np.ndarray]:
    H = W // 2
    r0, r1 = _rows(W)
    u = (np.arange(W) + 0.5) / W
    v = (np.arange(r0, r1) + 0.5) / H
    yaw = (u - 0.5) * 2 * math.pi
    pitch = (0.5 - v) * math.pi
    Y, P = np.meshgrid(yaw, pitch)
    return np.stack([np.cos(P) * np.sin(Y), np.sin(P), np.cos(P) * np.cos(Y)], -1), np.degrees(P)


def _load(p: Path, mode: str) -> np.ndarray:
    return np.asarray(Image.open(p).convert(mode), dtype=np.float32)


def guide(d: Path, W: int) -> None:
    v = json.loads((d / "views.json").read_text())
    far = float(v["far_m"])
    dirs, pitch = _belt_dirs(W)
    best = np.full(dirs.shape[:2], -1.0)
    out = {"beauty": np.zeros(dirs.shape[:2] + (3,)), "id": np.zeros(dirs.shape[:2] + (3,)),
           "depth": np.zeros(dirs.shape[:2]), "crowns": np.zeros(dirs.shape[:2])}
    for e in v["views"]:
        base = d / f"{v['vp']}_v{e['k']}"
        b = _view_basis(e["yaw"], e["pitch"])
        loc = dirs @ b.T
        z = loc[..., 2]
        px = Image.open(f"{base}_beauty.png").size[0]
        f = (px / 2) / math.tan(math.radians(e["fov"] / 2))
        ok = z > 1e-3
        x = np.where(ok, loc[..., 0] / np.maximum(z, 1e-3) * f + px / 2, -1)
        y = np.where(ok, -loc[..., 1] / np.maximum(z, 1e-3) * f + px / 2, -1)
        inside = ok & (x >= 1) & (x < px - 2) & (y >= 1) & (y < px - 2)
        cosang = z / np.linalg.norm(loc, axis=-1)
        take = inside & (cosang > best)
        if not take.any():
            continue
        xi, yi = np.clip(np.round(x).astype(int), 0, px - 1), np.clip(np.round(y).astype(int), 0, px - 1)
        bea = _load(Path(f"{base}_beauty.png"), "RGB")
        idp = _load(Path(f"{base}_id.png"), "RGB")
        dep = _load(Path(f"{base}_depth.png"), "L") / 255.0
        cp = Path(f"{base}_crowns.png")
        cro = _load(cp, "L") / 255.0 if cp.exists() else np.zeros((px, px))
        dz = (1.0 - np.clip(dep, 0, 1) ** (1 / 1.6)) * far            # camera z in metres (far = sky)
        sky = dep <= 0.004
        zz = dz[yi, xi]
        rad = np.where(sky[yi, xi], 1e9, zz / np.maximum(cosang, 1e-3))
        out["beauty"][take] = bea[yi, xi][take]
        out["id"][take] = idp[yi, xi][take]
        out["depth"][take] = (1.0 - np.clip(rad / far, 0, 1))[take] ** 1.6
        out["crowns"][take] = cro[yi, xi][take]
        best = np.where(take, cosang, best)
    # sky cap: above SKY_CUT crowns / sky become sky (tops of the trees end inside the belt)
    soft = np.clip((pitch - SKY_CUT) / 6.0, 0, 1)
    cut = (out["crowns"] > 0.5) | (out["depth"] <= 0.004)
    skyish = soft * cut
    sky_col = np.array([150.0, 178.0, 215.0]) * (1 - np.clip((pitch - 20) / 50, 0, 1))[..., None] + \
        np.array([120.0, 150.0, 205.0]) * np.clip((pitch - 20) / 50, 0, 1)[..., None]
    out["beauty"] = out["beauty"] * (1 - skyish[..., None]) + sky_col * skyish[..., None]
    out["depth"] = out["depth"] * (1 - skyish)
    out["crowns"] = out["crowns"] * (1 - skyish)
    # canny as in pano_paint.prep, on the belt
    dep, idp, bea = out["depth"], out["id"].astype(np.int32), out["beauty"].mean(-1) / 255.0
    idk = idp[..., 0] * 65536 + idp[..., 1] * 256 + idp[..., 2]
    crown = out["crowns"] > 0.5
    crown_zone = ndimage.binary_dilation(crown, iterations=max(4, W // 170))
    depc = np.where(crown_zone, ndimage.gaussian_filter(dep, W / 110), dep)
    e1 = _edges(dep, 0.10)
    e2 = (np.abs(np.diff(idk, axis=0, prepend=idk[:1])) + np.abs(np.diff(idk, axis=1, prepend=idk[:, :1]))) > 0
    e3 = _edges(ndimage.gaussian_filter(bea, 1.0), 0.35) & (dep > 0.02)
    sky = dep <= 0.004
    e4 = sky ^ ndimage.binary_erosion(sky, iterations=1)
    edge = (e1 & ~ndimage.binary_dilation(sky, iterations=2)) | e2 | e3 | (e4 & ~crown_zone)
    edge = edge & ~crown_zone & (skyish < 0.5)
    if W > 2048:
        edge = ndimage.binary_dilation(edge, iterations=1)
    sd = d / "strip"
    sd.mkdir(exist_ok=True)
    Image.fromarray(np.clip(out["beauty"], 0, 255).astype(np.uint8)).save(sd / f"w{W}_beauty.png")
    Image.fromarray(out["id"].astype(np.uint8)).save(sd / f"w{W}_id.png")
    Image.fromarray((np.clip(depc, 0, 1) * 255).astype(np.uint8)).save(sd / f"w{W}_depth.png")
    Image.fromarray((edge * 255).astype(np.uint8)).save(sd / f"w{W}_canny.png")
    Image.fromarray((crown * 255).astype(np.uint8)).save(sd / f"w{W}_crowns.png")
    print("guide", sd, f"w{W}", out["beauty"].shape[:2])


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def _gen(start: Image.Image, depth: Image.Image, canny: Image.Image, st: dict, strength: float, what: str,
         out: Path, ds: float | None = None, cs: float | None = None, seed: int | None = None) -> Image.Image:
    w, h = start.size
    controls = [{"control_image_url": _uri(depth), "control_mode": "depth",
                 "conditioning_scale": st.get("depth_scale", 0.75) if ds is None else ds,
                 "end_percentage": st.get("depth_end", 0.9)}]
    c = st.get("canny_scale", 0.55) if cs is None else cs
    if c > 0:
        controls.append({"control_image_url": _uri(canny), "control_mode": "canny", "conditioning_scale": c,
                         "end_percentage": st.get("canny_end", 0.7)})
    payload = {"prompt": st["prompt"], "image_url": _uri(start), "strength": strength,
               "image_size": {"width": w, "height": h}, "num_inference_steps": st.get("steps", 28),
               "guidance_scale": st.get("guidance", 3.5), "seed": st.get("seed", 5) if seed is None else seed,
               "num_images": 1, "enable_safety_checker": True, "output_format": "png",
               "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
    est = 0.075 * w * h / 1e6
    r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/image-to-image", what, f"{est:.3f}", str(out)],
                       input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
    im = Image.open(out / "00.png").convert("RGB")
    return im.resize((w, h), Image.LANCZOS) if im.size != (w, h) else im


def _vp(d: Path) -> str:
    return json.loads((d / "views.json").read_text())["vp"]


def base(d: Path, st: dict) -> None:
    sd = d / "strip"
    imgs = [Image.open(sd / f"w2048_{n}.png") for n in ("beauty", "depth", "canny")]
    im = _gen(imgs[0].convert("RGB"), imgs[1].convert("RGB"), imgs[2].convert("RGB"), st, st.get("strength", 0.9),
              f"{_vp(d)} пояс 360° (раунд 3, шаг 1: img2img+depth/canny, 2048)", sd / "gen_base")
    im.save(sd / "base.png")


def _roll(im: Image.Image, dx: int) -> Image.Image:
    return Image.fromarray(np.roll(np.asarray(im), dx, axis=1))


def wrap(d: Path, st: dict) -> None:
    sd = d / "strip"
    b = Image.open(sd / "base.png").convert("RGB")
    W, H = b.size
    half = W // 2
    rb = _roll(b, half)
    rd = _roll(Image.open(sd / "w2048_depth.png").convert("RGB"), half)
    rc = _roll(Image.open(sd / "w2048_canny.png").convert("RGB"), half)
    x0 = half - 512
    box = (x0, 0, x0 + 1024, H)
    g = _gen(rb.crop(box), rd.crop(box), rc.crop(box), st, st.get("wrap_strength", 0.6),
             f"{_vp(d)} пояс: шов на 180° (раунд 3)", sd / "gen_wrap")
    a = np.asarray(rb, np.float32)
    gg = np.asarray(g, np.float32)
    xs = np.arange(1024)
    wgt = np.clip(np.minimum(xs, 1023 - xs) / 300.0, 0, 1) ** 1.2
    a[:, x0:x0 + 1024] = a[:, x0:x0 + 1024] * (1 - wgt[None, :, None]) + gg * wgt[None, :, None]
    Image.fromarray(np.clip(np.roll(a, -half, axis=1), 0, 255).astype(np.uint8)).save(sd / "base_w.png")
    print("wrap ok")


def refine(d: Path, st: dict) -> None:
    sd = d / "strip"
    src = sd / ("base_w.png" if (sd / "base_w.png").exists() else "base.png")
    b = Image.open(src).convert("RGB")
    W = 4096
    r0, r1 = _rows(W)
    H = r1 - r0
    up = b.resize((W, H), Image.LANCZOS)
    dep = Image.open(sd / f"w{W}_depth.png").convert("RGB")
    can = Image.open(sd / f"w{W}_canny.png").convert("RGB")
    # one row of tiles over the part with things in it (the sky cap above SKY_CUT keeps the base)
    top = max(0, int(round((HI - (SKY_CUT + 4)) / 180 * (W // 2))))
    th = min(H - top, int(st.get("tile_h", 1200)))
    top = H - th
    tw = int(st.get("tile_w", 1024))
    n = int(math.ceil(W / (tw - st.get("overlap", 200))))
    stride = W / n
    acc = np.zeros((H, W, 3))
    wsum = np.zeros((H, W))
    base_arr = np.asarray(up, np.float32)
    xs = np.arange(tw)
    ys = np.arange(th)
    wx = np.clip(np.minimum(xs, tw - 1 - xs) / 180.0, 0.02, 1)
    wy = np.clip(np.minimum(ys, th - 1 - ys) / 120.0, 0.02, 1)
    wy[ys < 120] = np.clip(ys[ys < 120] / 120.0, 0.0, 1)     # top border into the base
    wyb = wy.copy()
    wyb[ys > th - 2] = 1.0                                     # bottom border is the belt's own border
    wt = wyb[:, None] * wx[None, :]
    for i in range(n):
        x0 = int(round(i * stride))
        idx = (np.arange(tw) + x0) % W
        crop = lambda im: Image.fromarray(np.asarray(im)[top:top + th][:, idx])
        g = _gen(crop(up), crop(dep), crop(can), st, st.get("refine_strength", 0.35),
                 f"{_vp(d)} пояс: доводка плитка {i + 1}/{n} (раунд 3, 4096)", sd / f"gen_fine_{i}",
                 ds=st.get("refine_depth", 0.5), cs=st.get("refine_canny", 0.4), seed=st.get("seed", 5) + i)
        ga = np.asarray(g, np.float32)
        # keep the base's colour: the tile's low frequencies replaced by the base's
        lo_t = ndimage.gaussian_filter(ga, (24, 24, 0))
        lo_b = ndimage.gaussian_filter(np.asarray(crop(up), np.float32), (24, 24, 0))
        ga = ga - lo_t + lo_b
        acc[top:top + th][:, idx] += ga * wt[..., None]
        wsum[top:top + th][:, idx] += wt
    k = np.clip(wsum, 0, 1)[..., None]
    out = np.where(wsum[..., None] > 1e-6, acc / np.maximum(wsum[..., None], 1e-6), base_arr)
    out = out * k + base_arr * (1 - k)
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sd / "fine.png")
    print("refine ok", n, "tiles", tw, "x", th)


def _kontext(im: Image.Image, prompt: str, what: str, out: Path, seed: int) -> Image.Image:
    payload = {"image_url": _uri(im), "prompt": prompt, "guidance_scale": 3.5, "num_images": 1,
               "output_format": "png", "seed": seed}
    r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext", what, "0.04", str(out)],
                       input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    return Image.open(out / "00.png").convert("RGB").resize(im.size, Image.LANCZOS)


def ktiles(d: Path, st: dict) -> None:
    sd = d / "strip"
    src = sd / st.get("step1", "base.png")
    W = 4096
    r0, r1 = _rows(W)
    H = r1 - r0
    canvas = np.asarray(Image.open(src).convert("RGB").resize((W, H), Image.LANCZOS), np.float32).copy()
    # one row of tiles from the sky cut down to KT_LO (the ground below stays from step 1 / the old painting)
    top = max(0, int(round((HI - st.get("kt_hi", SKY_CUT + 6)) / 180 * (W // 2))))
    bot = min(H, int(round((HI - st.get("kt_lo", -40.0)) / 180 * (W // 2))))
    th = bot - top
    tw = int(st.get("tile_w", 1024))
    ov = int(st.get("overlap", 256))
    n = int(math.ceil(W / (tw - ov)))
    step = W / n
    done = np.zeros(W, bool)
    start = int(st.get("start_x", W // 2 - tw // 2))
    order = [0]
    for j in range(1, n):                               # out from the start tile, alternately right and left
        order.append((j + 1) // 2 if j % 2 else -(j // 2))
    for c, j in enumerate(order):
        x0 = int(round(start + j * step)) % W
        idx = (np.arange(tw) + x0) % W
        tile = canvas[top:bot][:, idx]
        g = _kontext(Image.fromarray(np.clip(tile, 0, 255).astype(np.uint8)), st["kontext_prompt"],
                     f"{_vp(d)} пояс: шаг 2 Kontext, плитка {c + 1}/{n} (раунд 3)", sd / f"gen_k_{c}",
                     st.get("seed", 5) + c)
        ga = np.asarray(g, np.float32)
        dm = done[idx]
        if dm.any():                                    # colour of the new tile to the finished overlap
            a, b = ga[:, dm].reshape(-1, 3), tile[:, dm].reshape(-1, 3)
            ga = (ga - a.mean(0)) * np.clip((b.std(0) + 1) / (a.std(0) + 1), 0.85, 1.15) + b.mean(0)
        # weight of the new tile: 0 deep inside finished parts, ramping to 1 across the overlap
        dist_done = ndimage.distance_transform_edt(dm) if dm.any() else np.zeros(tw)
        w = np.clip(1 - dist_done / (ov * 0.6), 0, 1)
        w = w * w * (3 - 2 * w)
        ys = np.arange(th)
        wy = np.ones(th)
        if top > 0:
            wy = np.clip(ys / 60.0, 0, 1)                 # fade into the sky above
        if bot < H:
            wy = wy * np.clip((th - 1 - ys) / 60.0, 0, 1)
        ww = (w[None, :] * wy[:, None])[..., None]
        canvas[top:bot][:, idx] = tile * (1 - ww) + ga * ww
        done[idx] = True
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(sd / "kont.png")
    print("ktiles ok", n)


def compose(d: Path, old: Path, outp: Path, belt_name: str = "fine.png") -> None:
    sd = d / "strip"
    belt = Image.open(sd / belt_name).convert("RGB")
    W = 4096
    if belt.size[0] != W:
        r0, r1 = _rows(W)
        belt = belt.resize((W, r1 - r0), Image.LANCZOS)
    r0, r1 = _rows(W)
    H = W // 2
    o = np.asarray(Image.open(old).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    b = np.asarray(belt, np.float32)
    pitch_row = 90.0 - (np.arange(H) + 0.5) / H * 180.0
    # 1) ground below: match the old painting's low frequencies to the belt's in the overlap band (per column)
    lo_band = (pitch_row[r0:r1] < LO + 14) & (pitch_row[r0:r1] > LO + 3)
    rows_b = np.where(lo_band)[0]
    bm = ndimage.gaussian_filter1d(b[rows_b].mean(0), 60, axis=0)          # (W,3)
    om = ndimage.gaussian_filter1d(o[r0 + rows_b].mean(0), 60, axis=0)
    gain = np.clip((bm + 1) / (om + 1), 0.6, 1.6)
    oc = o * gain[None]
    eq = oc.copy()
    t = np.clip((pitch_row[r0:r1] - (LO + 3)) / 9.0, 0, 1)[:, None, None]  # belt fades out over its last 9°
    eq[r0:r1] = b * t + oc[r0:r1] * (1 - t)
    # 2) sky above: per column, the belt's sky near its top continued upward into a zenith blue
    top_rows = np.where((pitch_row[r0:r1] > HI - 10) & (pitch_row[r0:r1] < HI - 2))[0]
    col = ndimage.gaussian_filter1d(np.median(b[top_rows], axis=0), 80, axis=0, mode="wrap")
    zen = np.median(col, axis=0) * np.array([0.84, 0.91, 1.03])
    for r in range(0, r0 + int((HI - SKY_CUT) / 180 * H) + 1):
        tt = np.clip((pitch_row[r] - (HI - 6)) / (90 - (HI - 6)), 0, 1)
        tt = tt * tt * (3 - 2 * tt)
        sky = col * (1 - tt) + zen[None] * tt
        if r < r0:
            eq[r] = sky
        else:
            k = np.clip((pitch_row[r] - (HI - 9)) / 7.0, 0, 1)     # belt → gradient over its top 9°
            eq[r] = eq[r] * (1 - k) + sky * k
    noise = np.random.default_rng(3).normal(0, 1.2, eq.shape)       # no banding in the gradient
    eq = eq + noise * (pitch_row[:, None, None] > HI - 12)
    Image.fromarray(np.clip(eq, 0, 255).astype(np.uint8)).save(outp, quality=90)
    print("composed", outp)


def idcheck(d: Path, img: str) -> None:
    v = json.loads((d / "views.json").read_text())
    sd = d / "strip"
    p = Image.open(sd / img).convert("L")
    idp = np.asarray(Image.open(sd / "w2048_id.png").convert("RGB"), np.int32)
    if p.size != (idp.shape[1], idp.shape[0]):
        p = p.resize((idp.shape[1], idp.shape[0]), Image.LANCZOS)
    pa = np.asarray(p, np.float32) / 255
    idk = idp[..., 0] * 65536 + idp[..., 1] * 256 + idp[..., 2]
    pe = _edges(ndimage.gaussian_filter(pa, 1.0), 0.25)
    dist = ndimage.distance_transform_edt(~pe)
    print(f"{'thing':24} {'px':>7} {'median':>7} {'p90':>6}  (px at 2048 = 5.7 px/°)")
    for oid, colr in v["ids"].items():
        c = int(colr[:2], 16) * 65536 + int(colr[2:4], 16) * 256 + int(colr[4:6], 16)
        m = idk == c
        if m.sum() < 60:
            continue
        border = m & ~ndimage.binary_erosion(m, iterations=1)
        dd = dist[border]
        print(f"{oid:24} {int(m.sum()):>7} {np.median(dd):7.1f} {np.percentile(dd, 90):6.1f}")


def main() -> int:
    cmd, d = sys.argv[1], Path(sys.argv[2])
    if cmd == "guide":
        guide(d, int(sys.argv[sys.argv.index("--w") + 1]) if "--w" in sys.argv else 2048)
    elif cmd in ("base", "wrap", "refine", "ktiles"):
        st = json.loads(Path(sys.argv[3]).read_text())
        {"base": base, "wrap": wrap, "refine": refine, "ktiles": ktiles}[cmd](d, st)
    elif cmd == "compose":
        compose(d, Path(sys.argv[3]), Path(sys.argv[4]), sys.argv[5] if len(sys.argv) > 5 else "fine.png")
    elif cmd == "idcheck":
        idcheck(d, sys.argv[3] if len(sys.argv) > 3 else "base.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
