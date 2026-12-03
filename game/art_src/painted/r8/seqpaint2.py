#!/usr/bin/env python3
"""Round 8 (artist): a panorama repainted from the blockout, view by view, with FLUX Kontext — without ghosts.

Each view k (render_guides.gd render of the blockout) goes to Kontext as: the part of the panorama already painted
(re-projected from the canvas) + the blockout where nothing is painted yet, with a prompt saying what is in THIS view
only. Kontext continues the painted part instead of inventing its own, so neighbours agree. Back into the canvas
goes: everything not painted yet, plus the view's own region (pixels nearest to its centre) feathered over 24 px.
Nothing is ever blended from two independent paintings → no half-transparent copies.

  seqpaint2.py ROOT CFG.json OUT.png       ROOT holds render dirs (r5/render_sample.gd, may be non-square: views.json
                                          "pw" × "px", fov = vertical); CFG: {"views": [{"dir", "k", "desc"}…] in
                                          painting order, "seed", "tail", "crowns": true → tree-ball crowns of the
                                          blockout replaced by sky in the input, so real crowns get painted}
Fal requests through r5/fal_r8.py (logged; round limit). Results per view in DIR/seq/k<k>/00.png (reused)."""
import base64, io, json, math, subprocess, sys

from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pano_paint import _view_basis  # noqa: E402

FAL = __import__("os").environ.get("OWL_FAL") or str(Path(__file__).resolve().parents[1] / "r5" / "fal_r9.py")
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


def view_from_eq(eq, yaw, pitch, fov, px, wrap=True, pw=None):
    pw = pw or px
    b = _view_basis(yaw, pitch)
    f = (px / 2) / math.tan(math.radians(fov / 2))
    xs = (np.arange(pw) + 0.5 - pw / 2) / f
    ys = (np.arange(px) + 0.5 - px / 2) / f
    X, Y = np.meshgrid(xs, -ys)
    loc = np.stack([X, Y, np.ones_like(X)], -1)
    d = loc @ b
    d /= np.linalg.norm(d, axis=-1, keepdims=True)
    yy = np.arctan2(d[..., 0], d[..., 2]); pp = np.arcsin(np.clip(d[..., 1], -1, 1))
    u = (0.5 + yy / (2 * math.pi)) * eq.shape[1] - 0.5
    v = (0.5 - pp / math.pi) * eq.shape[0] - 0.5
    if wrap:
        u = u % eq.shape[1]
    return bilinear(eq, u, v)


def project(dirs, yaw, pitch, fov, px, pw=None):
    pw = pw or px
    b = _view_basis(yaw, pitch)
    loc = dirs @ b.T.astype(np.float32)
    z = loc[..., 2]
    f = (px / 2) / math.tan(math.radians(fov / 2))
    ok = z > 1e-3
    zz = np.maximum(z, 1e-3)
    x = loc[..., 0] / zz * f + pw / 2 - 0.5
    y = -loc[..., 1] / zz * f + px / 2 - 0.5
    inside = ok & (x >= 0) & (x <= pw - 1) & (y >= 0) & (y <= px - 1)
    return x, y, inside, z / np.linalg.norm(loc, axis=-1)


def uri(im):
    b = io.BytesIO(); im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def main():
    root, cfg, outp = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3])
    vlist = cfg["views"]
    meta = {}
    for e in vlist:
        if e["dir"] not in meta:
            meta[e["dir"]] = json.loads((root / e["dir"] / "views.json").read_text())
        vj = meta[e["dir"]]
        ve = [x for x in vj["views"] if x["k"] == e["k"]][0]
        e.update(yaw=ve["yaw"], pitch=ve["pitch"], fov=ve["fov"], px=vj["px"], pw=vj.get("pw", vj["px"]),
                 base=str(root / e["dir"] / f"{vj['vp']}_v{e['k']}"), vp=vj["vp"])
    dirs = dirs_all()
    cos_best = np.full((H, W), -2.0, np.float32)
    owner = np.full((H, W), -1, np.int16)
    for i, e in enumerate(vlist):
        x, y, inside, c = project(dirs, e["yaw"], e["pitch"], e["fov"], e["px"], e["pw"])
        t = inside & (c > cos_best)
        owner[t] = i; cos_best[t] = c[t]
    canvas = np.zeros((H, W, 3), np.float32)
    done = np.zeros((H, W), bool)
    bdep = np.full((H, W), -1.0, np.float32)
    seq = root / ("seq_" + cfg.get("name", "x"))
    for i, e in enumerate(vlist):
        px, pw = e["px"], e["pw"]
        x, y, inside, _ = project(dirs, e["yaw"], e["pitch"], e["fov"], px, pw)
        blk = np.asarray(Image.open(e["base"] + "_beauty.png").convert("RGB"), np.float32)
        cp = Path(e["base"] + "_crowns.png")
        if cfg.get("pretex2"):
            # r9: perspective-mapped stone / grass / gravel, ruts → tyre tracks, ragged crowns, "land" banks
            import pretex2
            blk = pretex2.apply(blk, e["base"], meta[e["dir"]].get("far_m", 90.0), e)
        elif cfg.get("crowns") and cp.exists():
            # tree-ball crowns: blockout colour × real foliage texture (Kontext then paints trees, not balls)
            cr = np.asarray(Image.open(cp).convert("L")) > 127
            cr = ndimage.binary_dilation(cr, iterations=1)
            if cr.any():
                fol = np.asarray(Image.open(Path(__file__).with_name("foliage.png")).convert("RGB"), np.float32)
                fol = fol[0:260, 60:300]
                lum = fol.mean(-1, keepdims=True)
                tex = fol / np.maximum(lum.mean(), 1) * 0.6 + lum / lum.mean() * 0.4
                th, tw = tex.shape[:2]
                tl = np.tile(tex, (blk.shape[0] // th + 2, blk.shape[1] // tw + 2, 1))[:blk.shape[0], :blk.shape[1]]
                ball = ndimage.gaussian_filter(blk, (3, 3, 0))
                tinted = np.clip(ball * tl * np.array([1.0, 0.95, 0.85]), 0, 255)
                blk = np.where(cr[..., None], tinted, blk)
        if (cfg.get("pretex") or e.get("pretex")) and not cfg.get("pretex2"):
            # flat untextured blockout areas (shaded grass slopes, gravel): colour × real texture detail, otherwise
            # Kontext keeps them flat or turns them into slabs
            g = blk.mean(-1)
            mu = ndimage.uniform_filter(g, 9); sd = np.sqrt(np.maximum(ndimage.uniform_filter(g * g, 9) - mu * mu, 0))
            flat = ndimage.binary_opening(sd < 1.5, iterations=3)
            flat = ndimage.binary_erosion(flat, iterations=2)
            dpp0 = np.asarray(Image.open(e["base"] + "_depth.png").convert("L"), np.float32)
            flat &= (dpp0 > 2) & (dpp0 < 250) & ~((blk[..., 2] > blk[..., 0]) & (g > 150))      # not sky
            green = (blk[..., 1] > blk[..., 0] * 1.02) & (blk[..., 1] > blk[..., 2] * 1.05)
            for nm, sel in (("grass", flat & green), ("gravel", flat & ~green)):
                if sel.sum() < 500:
                    continue
                t = np.asarray(Image.open(Path(__file__).with_name(f"tex_{nm}.png")).convert("RGB"), np.float32)
                l = t.mean(-1); l = l / l.mean()
                l2 = np.concatenate([l, l[:, ::-1]], 1); l2 = np.concatenate([l2, l2[::-1]], 0)
                det = np.tile(l2, (blk.shape[0] // l2.shape[0] + 2,
                              blk.shape[1] // l2.shape[1] + 2))[:blk.shape[0], :blk.shape[1]]
                col = t.reshape(-1, 3).mean(0); col = col / col.mean()
                base = ndimage.gaussian_filter(blk, (6, 6, 0))
                tinted = np.clip(base * (0.7 + 0.3 * col) * (0.55 + 0.45 * det)[..., None] * 1.25, 0, 255)
                blk = np.where(sel[..., None], tinted, blk)
        if done.any():
            cv = view_from_eq(canvas, e["yaw"], e["pitch"], e["fov"], px, pw=pw)
            dv = view_from_eq(done.astype(np.float32)[..., None], e["yaw"], e["pitch"], e["fov"], px, pw=pw)[..., 0]
            m = ndimage.binary_erosion(dv > 0.98, iterations=2).astype(np.float32)
            inp = cv * m[..., None] + blk * (1 - m[..., None])
        else:
            m = np.zeros(blk.shape[:2], np.float32)
            inp = blk
        od = seq / f"{e['dir']}_k{e['k']}{e.get('tag', '')}"
        od.mkdir(parents=True, exist_ok=True)
        Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)).save(od / "input.png")
        if __import__("os").environ.get("DRY") and not (od / "00.png").exists():
            print("dry", od); return
        if not (od / "00.png").exists():
            payload = {"image_url": uri(Image.open(od / "input.png")), "prompt": HEAD + e.get("extra", "") + e["desc"] + " " +
                       cfg.get("tail", ""), "guidance_scale": 3.5, "num_images": 1, "output_format": "png",
                       "seed": cfg.get("seed", 5) + i}
            r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext",
                                f"{e['vp']} вид {e['dir']}/{e['k']} (yaw {e['yaw']}, pitch {e['pitch']}): "
                                f"перерисовка по блокауту по порядку ({cfg.get('round', 'r8')})", "0.04", str(od)],
                               input=json.dumps(payload), text=True, capture_output=True)
            print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
        out = np.asarray(Image.open(od / "00.png").convert("RGB").resize((pw, px), Image.LANCZOS), np.float32)
        if m.sum() > 2000 and cfg.get("match", True):
            sel = m > 0.5
            a, b = out[sel], inp[sel]
            out = (out - a.mean(0)) * np.clip((b.std(0) + 1) / (a.std(0) + 1), 0.85, 1.15) + b.mean(0)
        sample = bilinear(out, x, y)
        # new view: everything not painted yet + a 24 px ramp into the painted part at its border (no overwrite
        # of painted objects → no doubles where Kontext moved something a little)
        ramp = 1 - np.clip(ndimage.distance_transform_edt(done) / 24.0, 0, 1)
        ramp = ramp * ramp * (3 - 2 * ramp)
        edge = np.clip(np.minimum.reduce([x, y, pw - 1 - x, px - 1 - y]) / 16.0, 0, 1)
        w = np.where(done, ramp, 1.0) * edge
        w = np.where(inside, w, 0.0)[..., None]
        dpp = Path(e["base"] + "_depth.png")
        dvw = np.asarray(Image.open(dpp).convert("L"), np.float32)[..., None]
        bd = bilinear(dvw, x, y)[..., 0]
        first = inside & ~done & (edge > 0.99)
        bdep[first] = bd[first]
        canvas = canvas * (1 - w) + sample * w
        done = done | (inside & (w[..., 0] > 0.99))
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(outp)
        print("view", e["dir"], e["k"], "done", i + 1, "/", len(vlist), flush=True)
    np.save(str(outp) + ".done.npy", done)
    np.save(str(outp) + ".bdep.npy", bdep)


if __name__ == "__main__":
    main()
