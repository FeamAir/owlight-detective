#!/usr/bin/env python3
"""Round 8 (artist): edit pass over a finished repainted panorama — one perspective view at a time, FLUX Kontext in
edit mode (the input is already a photo), and only the pixels Kontext really changed go back into the canvas
(difference mask, dilated and feathered). Views run in order, each sees the previous edits → no ghosts.

  editpass.py IN.png CFG.json OUT.png
  CFG: {"name": "P1", "seed": 900, "views": [{"yaw": -120, "pitch": 0, "fov": 80, "prompt": "...", "tag": ""}]}
  fov is vertical; view is 768×1024 (portrait) unless "pw"/"px" given. Results cached in <IN dir>/edit_<name>/."""
import json, os, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from seqpaint2 import FAL, bilinear, dirs_all, project, uri, view_from_eq  # noqa: E402

TAIL = (" Keep everything else exactly as it is: same camera, framing, horizon, positions and sizes; "
        "add nothing else, no people, no text.")


def _shift(a, b):
    A = np.fft.fft2(a - a.mean()); B = np.fft.fft2(b - b.mean())
    r = np.fft.ifft2(A * np.conj(B) / (np.abs(A * np.conj(B)) + 1e-6)).real
    dy, dx = np.unravel_index(np.argmax(r), r.shape)
    h, w = a.shape
    return (dy - h if dy > h // 2 else dy), (dx - w if dx > w // 2 else dx), r.max()


def align(out, ref):
    """Best scale (0.9..1.1) + integer shift of OUT onto REF (edges of grey images, phase correlation)."""
    def edges(x):
        g = ndimage.gaussian_filter(x.mean(-1), 1.5)
        return np.hypot(ndimage.sobel(g, 0), ndimage.sobel(g, 1))
    er = edges(ref)
    h, w = ref.shape[:2]
    best = (-1, 1.0, 0, 0)
    for s in np.arange(0.90, 1.101, 0.01):
        yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
        sx = (xx - w / 2) / s + w / 2; sy = (yy - h / 2) / s + h / 2
        o = bilinear(out, sx, sy)
        dy, dx, pk = _shift(er, edges(o))
        if pk > best[0]:
            best = (pk, s, dy, dx)
    _, s, dy, dx = best
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    sx = (xx - dx - w / 2) / s + w / 2; sy = (yy - dy - h / 2) / s + h / 2
    print("align: scale %.2f shift %d,%d" % (s, dx, dy), flush=True)
    valid = (sx >= 0) & (sx <= w - 1) & (sy >= 0) & (sy <= h - 1)
    return bilinear(out, np.clip(sx, 0, w - 1), np.clip(sy, 0, h - 1)), ndimage.binary_erosion(valid, iterations=12)


def main():
    inp, cfg, outp = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3])
    canvas = np.asarray(Image.open(inp).convert("RGB"), np.float32)
    dirs = dirs_all()
    root = inp.parent / f"edit_{cfg['name']}"
    for i, e in enumerate(cfg["views"]):
        px, pw = e.get("px", 1024), e.get("pw", 768)
        cv = view_from_eq(canvas, e["yaw"], e["pitch"], e["fov"], px, pw=pw)
        if e.get("guide"):
            # blockout shapes pasted into the input where the painting lacks an object (Kontext paints them in place)
            gq = np.asarray(Image.open(cfg["guide_eq"]).convert("RGB").resize((canvas.shape[1], canvas.shape[0])),
                            np.float32)
            gm = np.zeros(canvas.shape[:2], np.float32)
            Hc, Wc = gm.shape
            for y0, y1, p0, p1 in e["guide"]:
                gm[int((0.5 - p1 / 180) * Hc):int((0.5 - p0 / 180) * Hc),
                   int((0.5 + y0 / 360) * Wc):int((0.5 + y1 / 360) * Wc)] = 1
            gv = view_from_eq(gq, e["yaw"], e["pitch"], e["fov"], px, pw=pw)
            mv = view_from_eq(gm[..., None], e["yaw"], e["pitch"], e["fov"], px, pw=pw)
            cv = cv * (1 - mv) + gv * mv
        od = root / f"v{i}_{e['yaw']}_{e['pitch']}{e.get('tag', '')}"
        od.mkdir(parents=True, exist_ok=True)
        Image.fromarray(np.clip(cv, 0, 255).astype(np.uint8)).save(od / "input.png")
        if os.environ.get("DRY") and not (od / "00.png").exists():
            print("dry", od); continue
        if not (od / "00.png").exists():
            payload = {"image_url": uri(Image.open(od / "input.png")), "prompt": e["prompt"] + TAIL,
                       "guidance_scale": 3.5, "num_images": 1, "output_format": "png",
                       "seed": cfg.get("seed", 900) + i}
            r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext",
                                f"{cfg['name']} правка вида yaw {e['yaw']} pitch {e['pitch']} (r8)", "0.04", str(od)],
                               input=json.dumps(payload), text=True, capture_output=True)
            print(r.stdout.strip()[-160:], r.stderr.strip()[-300:], flush=True)
            if not (od / "00.png").exists():
                continue
        out = np.asarray(Image.open(od / "00.png").convert("RGB").resize((pw, px), Image.LANCZOS), np.float32)
        # Kontext sometimes shifts or zooms the frame a little: align (scale + shift) to the input before diffing
        out, valid = align(out, cv)
        diff = ndimage.gaussian_filter(np.abs(out - cv).mean(-1), 3)
        keep = diff < e.get("thr", 14)                       # unchanged → colour reference
        if keep.sum() > 5000:
            a, b = out[keep], cv[keep]
            out = out - a.mean(0) + b.mean(0)
            diff = ndimage.gaussian_filter(np.abs(out - cv).mean(-1), 3)
        m = diff > e.get("thr", 14)
        m = ndimage.binary_opening(m, iterations=2)
        m = ndimage.binary_dilation(m, iterations=e.get("grow", 18))
        if e.get("full"):
            m[:] = True
        m &= valid
        mf = ndimage.gaussian_filter(m.astype(np.float32), 8)
        x, y, inside, _ = project(dirs, e["yaw"], e["pitch"], e["fov"], px, pw)
        sample = bilinear(out, x, y)
        mw = bilinear(mf[..., None], x, y)[..., 0]
        edge = np.clip(np.minimum.reduce([x, y, pw - 1 - x, px - 1 - y]) / 24.0, 0, 1)
        w = np.where(inside, mw * edge, 0.0)[..., None]
        canvas = canvas * (1 - w) + sample * w
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(outp)
        print("edit", i, "changed", round(float(m.mean()), 3), flush=True)


if __name__ == "__main__":
    main()
