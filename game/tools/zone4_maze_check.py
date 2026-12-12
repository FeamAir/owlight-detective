#!/usr/bin/env python3
"""Zone 4 maze visibility check (docs/levels/slice-04-spec.md v0.4 4.4): from the cube masks written by
art_src/render_zone4_check.gd → equirect masks laid over the accepted (painted) panoramas.

For each viewpoint: the number of panorama pixels where the maze (hedge green, statues/plaza blue, chapel red) is
VISIBLE in the blockout (mask pass, every other mesh occludes), and the same with nothing in front (x-ray pass, drawn as
an outline: where the maze would be if the painting differs from the blockout). Writes <out>/<VP>_overlay.jpg (whole
panorama), <VP>_crop.jpg (around the x-ray), report.json.

Usage: python3 game/tools/zone4_maze_check.py --in DIR --out DIR [--width 4096]
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw, ImageFilter

GAME = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(GAME / "tools"))
from pano_bake import FACES, cube_to_equirect  # noqa: E402

CLASSES = {"hedge": (0, 255, 0), "statue": (0, 0, 255), "chapel": (255, 0, 0),
           "annex": (255, 0, 255), "path": (0, 255, 255)}    # zone 5 A6 (slice-05-spec 4.4)


def classify(eq: np.ndarray) -> dict:
    out = {}
    for k, (r, g, b) in CLASSES.items():
        out[k] = (np.abs(eq[..., 0].astype(int) - r) < 60) & (np.abs(eq[..., 1].astype(int) - g) < 60) & (np.abs(eq[..., 2].astype(int) - b) < 60)
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="src", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--width", type=int, default=4096)
    a = ap.parse_args()
    src, out = Path(a.src), Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    info = json.loads((src / "check.json").read_text())
    vps_yaml = yaml.safe_load((GAME / "data/world/viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
    pano = {v["id"]: v.get("panorama") for v in vps_yaml}
    report = {}
    for vp in info:
        res = {}
        masks = {}
        for kind in ("mask", "xray"):
            faces = {f: np.asarray(Image.open(src / f"{vp}_{f}_{kind}.png").convert("RGB"), dtype=np.float32) for f in FACES}
            eq = cube_to_equirect(faces, a.width)
            masks[kind] = classify(eq)
            res[kind] = {k: int(m.sum()) for k, m in masks[kind].items()}
        name = pano.get(vp)
        base_p = GAME / "assets/pano" / f"{name}.jpg" if name else None
        if base_p and base_p.exists():
            base = Image.open(base_p).convert("RGB").resize((a.width, a.width // 2))
        else:
            base = Image.new("RGB", (a.width, a.width // 2), (40, 40, 40))
        res["panorama"] = name
        img = np.asarray(base, dtype=np.float32).copy()
        xr = np.zeros(img.shape[:2], bool)
        for k, m in masks["xray"].items():
            xr |= m
        # x-ray: outline in yellow; visible: solid class colour
        edge = np.asarray(Image.fromarray((xr * 255).astype(np.uint8)).filter(ImageFilter.FIND_EDGES)) > 0
        img[edge] = (255, 230, 0)
        for k, m in masks["mask"].items():
            img[m] = CLASSES[k]
        ov = Image.fromarray(img.clip(0, 255).astype(np.uint8))
        ov.save(out / f"{vp}_overlay.jpg", quality=85)
        ys, xs = np.nonzero(xr)
        if len(xs):
            # crop around the x-ray (the maze can straddle the seam: use the shorter arc)
            W = a.width
            xs_s = np.sort(xs)
            gaps = np.diff(np.concatenate([xs_s, [xs_s[0] + W]]))
            g = int(np.argmax(gaps))
            x0 = int(xs_s[(g + 1) % len(xs_s)])
            span = int(W - gaps[g])
            pad = 120
            y0, y1 = max(0, ys.min() - pad), min(W // 2, ys.max() + pad)
            arr = np.asarray(ov)
            idx = [(x0 - pad + i) % W for i in range(span + 2 * pad)]
            crop = Image.fromarray(arr[y0:y1][:, idx])
            if crop.width < 900:
                crop = crop.resize((900, int(crop.height * 900 / crop.width)), Image.NEAREST)
            d = ImageDraw.Draw(crop)
            d.text((8, 8), f"{vp}  visible px: {sum(res['mask'].values())}  (x-ray {sum(res['xray'].values())})", fill=(255, 255, 255))
            crop.save(out / f"{vp}_crop.jpg", quality=88)
        report[vp] = res
        print(f"{vp:12s} visible {res['mask']}  x-ray {res['xray']}  over {name}")
    (out / "report.json").write_text(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
