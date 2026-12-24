#!/usr/bin/env python3
"""Zone 8, plan block 4: a window whose painting differs from the blockout (the study's, with its curtains on a rod —
the blockout glass is narrower and lower than the painted window) gets its drawn curtains from Kontext on one
close view; the layer is only what changed inside a hand rectangle round the window, so whatever stands in front
(the owl, the chair, the lamp) stays the painting's. The view is the layer's own camera (PanoMath.cam_frame), so
the picture is a crop of the answer, placed with cam rect.

  kwin8.py run   VP YAW PITCH FOV OUTDIR PROMPT [SEED]           → OUTDIR/V.png, OUTDIR/K/00.png (fal_z9.py, $0.04)
  kwin8.py layer VP YAW PITCH FOV OUTDIR IMAGE x0,y0,x1,y1[;…] [THR]  → OUTDIR/IMAGE.png, OUTDIR/IMAGE.yaml (one shown_in)
  kwin8.py unsun VP YAW PITCH FOV OUTDIR x0,y0,x1,y1[;…]            → OUTDIR/K/00.png: the sun on the floor taken out
  kwin8.py cloth VP YAW PITCH FOV OUTDIR x0,y0,x1,y1[;…] R,G,B        → OUTDIR/K/00.png: panes → a drawn curtain
     env DIL=n — grow the changed part n px; COLFILL=1 — each column of a rectangle filled from top to hem (2: to its bottom)
"""
from __future__ import annotations

import json
import math
import subprocess
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image
from scipy import ndimage as nd

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parents[0] / "r8"))
from eve9 import GAME, PANO, to_view  # noqa: E402

S = 1024


def view(vp, yaw, pitch, fov):
    A = np.asarray(Image.open(GAME / "assets" / "pano" / f"{PANO[vp]}.jpg").convert("RGB"), np.float32)
    t = math.tan(math.radians(fov / 2))
    return to_view(A, yaw, pitch, t, t, S, S), t


def main():
    mode, vp, yaw, pitch, fov, od = sys.argv[1], sys.argv[2], *map(float, sys.argv[3:6]), Path(sys.argv[6])
    od.mkdir(parents=True, exist_ok=True)
    V, t = view(vp, yaw, pitch, fov)
    if mode == "run":
        prompt = sys.argv[7]
        seed = int(sys.argv[8]) if len(sys.argv) > 8 else 8100
        Image.fromarray(np.clip(V, 0, 255).astype(np.uint8)).save(od / "V.png")
        from seqpaint2 import uri
        payload = {"prompt": prompt, "image_url": uri(Image.open(od / "V.png")), "seed": seed, "guidance_scale": 3.5,
                   "num_images": 1, "output_format": "png", "safety_tolerance": "2", "aspect_ratio": "1:1"}
        r = subprocess.run([sys.executable, str(HERE / "fal_z9.py"), "fal-ai/flux-pro/kontext",
                            f"шторы {od.name} (Kontext, один вид окна)", "0.040", str(od / "K")],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
        return
    import os
    if mode == "unsun":
        # sun on the floor (the window's day light) taken back to the floor round it: the local mean colour of a
        # sunny part is mapped to the masked-blur colour of its shaded neighbours; the grain stays. No request.
        rects = [[int(v) for v in r.split(",")] for r in sys.argv[7].split(";")]
        rect = np.zeros((S, S), bool)
        for x0, y0, x1, y1 in rects:
            rect[y0:y1, x0:x1] = True
        L = V.mean(-1)
        base = nd.percentile_filter(L, 30, size=71)
        rs = nd.gaussian_filter(L, 4) / np.maximum(nd.gaussian_filter(base, 4), 1)
        sun = nd.binary_opening((rs > 1.12) & rect, iterations=2)
        sun = nd.binary_dilation(sun, iterations=4) & rect
        if os.environ.get("POLY"):                          # or a hand polygon round the patch (x,y;x,y;… view px)
            from PIL import ImageDraw
            pim = Image.new("L", (S, S), 0)
            ImageDraw.Draw(pim).polygon([tuple(float(v) for v in q.split(",")) for q in os.environ["POLY"].split(";")], fill=1)
            sun = np.asarray(pim, bool) & rect
        keep = rect & ~nd.binary_dilation(sun, iterations=3)
        Cn = np.stack([nd.gaussian_filter(np.where(keep, V[..., c], 0), 45) for c in range(3)], -1)
        Cn = Cn / np.maximum(nd.gaussian_filter(keep.astype(np.float32), 45), 1e-3)[..., None]
        Cs = nd.gaussian_filter(V, (4, 4, 0))
        wgt = nd.gaussian_filter(sun.astype(np.float32), 6)[..., None]
        K = V * (1 - wgt) + V * np.clip(Cn / np.maximum(Cs, 1), 0.2, 1.0) * wgt
        (od / "K").mkdir(exist_ok=True)
        Image.fromarray(np.clip(K, 0, 255).astype(np.uint8)).save(od / "K" / "00.png")
        Image.fromarray(np.clip(V, 0, 255).astype(np.uint8)).save(od / "V.png")
        print("unsun", int(sun.sum()), "px")
        return
    if mode == "cloth":
        # a window Kontext would not close (the servant's room): the bright panes inside the rectangles become a
        # drawn curtain of colour R,G,B (relative to the wall's light), pleats ~PLEAT px, lit like the wall beside it
        rects = [[int(v) for v in r.split(",")] for r in sys.argv[7].split(";")]
        rel = np.array([float(v) for v in sys.argv[8].split(",")])
        pleat = float(os.environ.get("PLEAT", "14"))
        rect = np.zeros((S, S), bool)
        for x0, y0, x1, y1 in rects:
            rect[y0:y1, x0:x1] = True
        L = V.mean(-1)
        sat = V.max(-1) - V.min(-1)
        pane = rect & (L > np.percentile(L[rect], 45)) & (sat < 60)
        pane = nd.binary_closing(pane, iterations=6) & rect
        pane = nd.binary_fill_holes(pane)
        # each row: from its leftmost to its rightmost pane pixel (the mullions and the frame inside are covered)
        #   (the edges are straight lines fitted to the rows: the frame is a quad in the view)
        ys = np.nonzero(pane.sum(1) > 3)[0]
        lo = np.array([np.nonzero(pane[y])[0].min() for y in ys]); hi = np.array([np.nonzero(pane[y])[0].max() for y in ys])
        pl, ph_ = np.polyfit(ys, lo, 1), np.polyfit(ys, hi, 1)
        y0q, y1q = int(np.percentile(ys, 2)), int(np.percentile(ys, 98))
        pane[:] = False
        for y in range(y0q, y1q + 1):
            pane[y, int(round(np.polyval(pl, y))) - 2:int(round(np.polyval(ph_, y))) + 3] = True
        pane &= rect
        wall = rect & ~nd.binary_dilation(pane, iterations=8)
        wl = np.stack([nd.gaussian_filter(np.where(wall, L, 0), 30)], -1)[..., 0]
        wl = wl / np.maximum(nd.gaussian_filter(wall.astype(np.float32), 30), 1e-3)
        xx = np.arange(S)[None, :] + 3 * np.sin(np.arange(S)[:, None] / 37.0)
        ph = xx / pleat + 0.2 * np.sin(xx / 23.0)
        f = 0.65 + 0.35 * (0.5 + 0.5 * np.cos(2 * np.pi * ph)) ** 0.7
        f *= 1 + 0.05 * nd.gaussian_filter(np.random.default_rng(84).normal(0, 1, (S, S)), 1.0) / 0.25
        cl = wl[..., None] * f[..., None] * rel
        K = np.where(pane[..., None], cl, V)
        (od / "K").mkdir(exist_ok=True)
        Image.fromarray(np.clip(K, 0, 255).astype(np.uint8)).save(od / "K" / "00.png")
        print("cloth", int(pane.sum()), "px")
        return
    name = sys.argv[7]
    rects = [[int(v) for v in r.split(",")] for r in sys.argv[8].split(";")]
    thr = float(sys.argv[9]) if len(sys.argv) > 9 else 18.0
    K = np.asarray(Image.open(od / "K" / "00.png").convert("RGB").resize((S, S), Image.LANCZOS), np.float32)
    d = np.abs(nd.gaussian_filter(K, (2, 2, 0)) - nd.gaussian_filter(V, (2, 2, 0))).max(-1)
    rect = np.zeros((S, S), bool)
    for x0, y0, x1, y1 in rects:
        rect[y0:y1, x0:x1] = True
    m = (d > thr) & rect
    m = nd.binary_opening(m, iterations=2)
    lab, n = nd.label(m)
    if n:
        sz = nd.sum(m, lab, range(1, n + 1))
        m = np.isin(lab, 1 + np.nonzero(sz >= max(400, 0.02 * sz.max()))[0])
    m = nd.binary_closing(m, iterations=4) & rect
    m = nd.binary_fill_holes(m)
    import os
    if int(os.environ.get("DIL", "0")):
        m = nd.binary_dilation(m, iterations=int(os.environ["DIL"])) & rect
    if os.environ.get("COLFILL"):
        # curtains hang: each column of a rectangle is cloth from its top changed pixel to its lowest one (a dark
        # hem over dark panelling is no longer «changed» and would leave the bottom ragged)
        for x0, y0, x1, y1 in rects:
            sub = m[y0:y1, x0:x1]
            has = sub.any(0)
            lo = np.where(has, sub.shape[0] - 1 - np.argmax(sub[::-1], 0), -1)
            hi = np.where(has, np.argmax(sub, 0), sub.shape[0])
            if os.environ["COLFILL"] == "2":                # to the floor: down to the rectangle's bottom
                lo = np.where(has, sub.shape[0] - 1, -1)
            lo = nd.median_filter(lo, 9); hi = nd.median_filter(hi, 9)
            yy = np.arange(sub.shape[0])[:, None]
            m[y0:y1, x0:x1] = (yy >= hi[None, :]) & (yy <= lo[None, :])
    # the answer's tone to the painting's on what did not change round the window
    ring = rect & ~nd.binary_dilation(m, iterations=6)
    if ring.sum() > 500:
        g = np.median(V[ring], 0) / np.maximum(np.median(K[ring], 0), 1)
        K = K * np.clip(g, 0.8, 1.25)
    a = nd.gaussian_filter(m.astype(np.float32), 1.3) * rect
    # crop to the changed part (+ a margin), the cam rect in fractions of the view
    ys, xs = np.nonzero(a > 0.01)
    cx0, cx1 = max(xs.min() - 4, 0), min(xs.max() + 5, S)
    cy0, cy1 = max(ys.min() - 4, 0), min(ys.max() + 5, S)
    rgba = np.dstack([np.clip(K, 0, 255), a * 255])[cy0:cy1, cx0:cx1].round().astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(od / f"{name}.png", optimize=True)
    rect_f = [round(float(cx0) / S, 6), round(float(cy0) / S, 6), round(float(cx1) / S, 6), round(float(cy1) / S, 6)]
    # the sprite's own centre and size (patch_layers.yaml: yaw, pitch, width_deg, height_deg of the cut-out)
    # the sprite's centre and size as the game measures them (test_pano_math: the directions of the cut-out's
    #   centre and of the middles of its opposite edges, through PanoMath.cam_frame)
    f = np.array([math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)), math.sin(math.radians(pitch)),
                  -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch))])
    r = np.cross(f, [0, 1.0, 0]); r /= np.linalg.norm(r); up = np.cross(r, f)

    def sd(u, v):
        d = f + (2 * (rect_f[0] + u * (rect_f[2] - rect_f[0])) - 1) * t * r \
            + (1 - 2 * (rect_f[1] + v * (rect_f[3] - rect_f[1]))) * t * up
        return d / np.linalg.norm(d)

    ang = lambda a_, b_: math.degrees(math.acos(max(-1.0, min(1.0, float(a_ @ b_)))))
    dc = sd(0.5, 0.5)
    ent = {"cam": {"pitch": round(pitch, 2), "rect": rect_f, "tx": round(t, 6), "ty": round(t, 6), "yaw": round(yaw, 2)},
           "height_deg": round(ang(sd(0.5, 0), sd(0.5, 1)), 2), "image": name,
           "pitch": round(float(math.degrees(math.asin(dc[1]))), 2), "px": [int(cx1 - cx0), int(cy1 - cy0)], "vp": vp,
           "width_deg": round(ang(sd(0, 0.5), sd(1, 0.5)), 2),
           "yaw": round(float(math.degrees(math.atan2(dc[0], -dc[2]))) % 360, 2)}
    (od / f"{name}.yaml").write_text(yaml.safe_dump(ent, sort_keys=True))
    prev = V * (1 - a[..., None]) + K * a[..., None]
    Image.fromarray(np.clip(np.concatenate([V, prev], 1), 0, 255).astype(np.uint8)).save(od / f"{name}_prev.jpg", quality=88)
    print(name, "px", int(m.sum()), "crop", rect_f)


if __name__ == "__main__":
    main()
