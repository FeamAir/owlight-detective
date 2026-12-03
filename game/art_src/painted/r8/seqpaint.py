#!/usr/bin/env python3
"""Round 8 (artist): a panorama repainted from the blockout, view by view, with FLUX Kontext — without ghosts.

Each view k (render_guides.gd render of the blockout) goes to Kontext as: the part of the panorama already painted
(re-projected from the canvas) + the blockout where nothing is painted yet, with a prompt saying what is in THIS view
only. Kontext continues the painted part instead of inventing its own, so neighbours agree. Back into the canvas
goes: everything not painted yet, plus the view's own region (pixels nearest to its centre) feathered over 24 px.
Nothing is ever blended from two independent paintings → no half-transparent copies.

  seqpaint.py DIR CFG.json OUT.png        DIR: render_guides views + views.json; CFG: {"order": [k…],
                                          "desc": {"k": "what is in the view"}, "seed": 5, "tail": "light"}
Fal requests through r5/fal_r8.py (logged; round limit). Results per view in DIR/seq/k<k>/00.png (reused)."""
import base64, io, json, math, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from pano_paint import _view_basis  # noqa: E402

FAL = str(Path(__file__).resolve().parents[1] / "r5" / "fal_r8.py")
W, H = 4096, 2048
HEAD = ("Turn the flat-shaded 3D blockout parts of this image into a realistic photograph. Parts that are already "
        "photographic stay exactly as they are, and the new parts continue them seamlessly. Keep the exact camera, "
        "horizon, composition, positions, sizes and outlines of everything; add nothing, remove nothing; no people, "
        "no text. In this view: ")


def dirs_all():
    u = (np.arange(W) + 0.5) / W
    v = (np.arange(H) + 0.5) / H
    Y, P = np.meshgrid((u - 0.5) * 2 * math.pi, (0.5 - v) * math.pi)
    return np.stack([np.cos(P) * np.sin(Y), np.sin(P), np.cos(P) * np.cos(Y)], -1).astype(np.float32)


def bilinear(img, x, y):
    h, w = img.shape[:2]
    x0 = np.clip(np.floor(x).astype(int), 0, w - 1); y0 = np.clip(np.floor(y).astype(int), 0, h - 1)
    x1 = np.clip(x0 + 1, 0, w - 1); y1 = np.clip(y0 + 1, 0, h - 1)
    fx = (x - x0)[..., None]; fy = (y - y0)[..., None]
    return (img[y0, x0] * (1 - fx) * (1 - fy) + img[y0, x1] * fx * (1 - fy) + img[y1, x0] * (1 - fx) * fy
            + img[y1, x1] * fx * fy)


def view_from_eq(eq, yaw, pitch, fov, px, wrap=True):
    b = _view_basis(yaw, pitch)
    f = (px / 2) / math.tan(math.radians(fov / 2))
    xs = (np.arange(px) + 0.5 - px / 2) / f
    X, Y = np.meshgrid(xs, -xs)
    loc = np.stack([X, Y, np.ones_like(X)], -1)
    d = loc @ b
    d /= np.linalg.norm(d, axis=-1, keepdims=True)
    yy = np.arctan2(d[..., 0], d[..., 2]); pp = np.arcsin(np.clip(d[..., 1], -1, 1))
    u = (0.5 + yy / (2 * math.pi)) * eq.shape[1] - 0.5
    v = (0.5 - pp / math.pi) * eq.shape[0] - 0.5
    if wrap:
        u = u % eq.shape[1]
    return bilinear(eq, u, v)


def project(dirs, yaw, pitch, fov, px):
    b = _view_basis(yaw, pitch)
    loc = dirs @ b.T.astype(np.float32)
    z = loc[..., 2]
    f = (px / 2) / math.tan(math.radians(fov / 2))
    ok = z > 1e-3
    zz = np.maximum(z, 1e-3)
    x = loc[..., 0] / zz * f + px / 2 - 0.5
    y = -loc[..., 1] / zz * f + px / 2 - 0.5
    inside = ok & (x >= 0) & (x <= px - 1) & (y >= 0) & (y <= px - 1)
    return x, y, inside, z / np.linalg.norm(loc, axis=-1)


def uri(im):
    b = io.BytesIO(); im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def main():
    d, cfg, outp = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3])
    v = json.loads((d / "views.json").read_text())
    views = {e["k"]: e for e in v["views"]}
    order = cfg["order"]
    dirs = dirs_all()
    cos_best = np.full((H, W), -2.0, np.float32)
    owner = np.full((H, W), -1, np.int16)
    proj = {}
    for k in order:
        e = views[k]
        px = Image.open(d / f"{v['vp']}_v{k}_beauty.png").size[0]
        x, y, inside, c = project(dirs, e["yaw"], e["pitch"], e["fov"], px)
        proj[k] = px
        t = inside & (c > cos_best)
        owner[t] = k; cos_best[t] = c[t]
    canvas = np.zeros((H, W, 3), np.float32)
    done = np.zeros((H, W), bool)
    seq = d / "seq"
    for n, k in enumerate(order):
        e = views[k]
        px = proj[k]
        x, y, inside, _ = project(dirs, e["yaw"], e["pitch"], e["fov"], px)
        blk = np.asarray(Image.open(d / f"{v['vp']}_v{k}_beauty.png").convert("RGB"), np.float32)
        if done.any():
            cv = view_from_eq(canvas, e["yaw"], e["pitch"], e["fov"], px)
            dv = view_from_eq(done.astype(np.float32)[..., None], e["yaw"], e["pitch"], e["fov"], px)[..., 0]
            m = np.clip((dv - 0.02) / 0.96, 0, 1)
            m = ndimage.binary_erosion(m > 0.98, iterations=2).astype(np.float32)
            inp = cv * m[..., None] + blk * (1 - m[..., None])
        else:
            m = np.zeros(blk.shape[:2], np.float32)
            inp = blk
        od = seq / f"k{k}"
        od.mkdir(parents=True, exist_ok=True)
        Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)).save(od / "input.png")
        if not (od / "00.png").exists():
            payload = {"image_url": uri(Image.open(od / "input.png")), "prompt": HEAD + cfg["desc"][str(k)] + " " +
                       cfg.get("tail", ""), "guidance_scale": 3.5, "num_images": 1, "output_format": "png",
                       "seed": cfg.get("seed", 5) + k}
            r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext",
                                f"{v['vp']} вид {k} (yaw {e['yaw']}, pitch {e['pitch']}): перерисовка по блокауту, "
                                f"по порядку (r8)", "0.04", str(od)], input=json.dumps(payload), text=True,
                               capture_output=True)
            print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
        out = np.asarray(Image.open(od / "00.png").convert("RGB").resize((px, px), Image.LANCZOS), np.float32)
        if m.sum() > 2000:                                   # colour of the new view to the painted part it saw
            sel = m > 0.5
            a, b = out[sel], inp[sel]
            out = (out - a.mean(0)) * np.clip((b.std(0) + 1) / (a.std(0) + 1), 0.85, 1.15) + b.mean(0)
        sample = bilinear(out, x, y)
        own = owner == k
        feather = np.clip(ndimage.distance_transform_edt(own) / 24.0, 0, 1)
        feather = feather * feather * (3 - 2 * feather)
        edge = np.clip(np.minimum.reduce([x, y, px - 1 - x, px - 1 - y]) / 16.0, 0, 1)   # view border
        w = np.where(done, feather, 1.0) * edge
        w = np.where(inside, w, 0.0)[..., None]
        canvas = canvas * (1 - w) + sample * w
        done = done | (inside & (w[..., 0] > 0.99))
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(outp)
        print("view", k, "done", n + 1, "/", len(order))
    np.save(str(outp) + ".done.npy", done)


if __name__ == "__main__":
    main()
