#!/usr/bin/env python3
"""Round 11 (artist): repaint a masked part of ONE perspective view of a panorama, the rest of the view kept as
context (FLUX inpainting, ControlNet union: blockout depth + edges of the current picture and the blockout).
The result goes back only under the mask, joined by multi-band blending.
  viewinp.py PANO RENDER_DIR K MASK.png PROMPT OUT.png [strength=1.0] [seed=1500]
MASK.png: view-size, white = repaint (blurred edges allowed)."""
import json, os, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "r8")); sys.path.insert(0, str(HERE))
from seqpaint2 import bilinear, dirs_all, project, uri, view_from_eq  # noqa: E402
from seqpaint3 import multiband, gain_field  # noqa: E402

FAL = os.environ.get("OWL_FAL") or str(HERE.parent / "r5" / "fal_r11.py")


def main():
    pano, rd, k, mp, prompt, outp = sys.argv[1:7]
    strength = float(sys.argv[7]) if len(sys.argv) > 7 else 1.0
    seed = int(sys.argv[8]) if len(sys.argv) > 8 else 1500
    rd = Path(rd); k = int(k)
    vj = json.loads((rd / "views.json").read_text())
    v = [x for x in vj["views"] if x["k"] == k][0]
    px, pw = vj["px"], vj.get("pw", vj["px"])
    base = rd / f"{vj['vp']}_v{k}"
    A = np.asarray(Image.open(pano).convert("RGB"), np.float32)
    cv = view_from_eq(A, v["yaw"], v["pitch"], v["fov"], px, pw=pw).astype(np.float32)
    m = np.asarray(Image.open(mp).convert("L").resize((pw, px)), np.float32) / 255.0
    mb = m > 0.5
    dep = np.asarray(Image.open(f"{base}_depth.png").convert("L"), np.float32)
    raw = np.asarray(Image.open(f"{base}_beauty.png").convert("L"), np.float32)
    g = lambda a: np.hypot(ndimage.sobel(ndimage.gaussian_filter(a, 1), 0), ndimage.sobel(ndimage.gaussian_filter(a, 1), 1))
    gb, gc = g(raw), g(cv.mean(-1))
    nrm = np.asarray(Image.open(f"{base}_normal.png").convert("RGB"), np.float32) / 127.5 - 1
    ground = ndimage.binary_erosion(nrm[..., 1] > 0.8, iterations=2)
    edges = np.where(mb, gb > np.percentile(gb, 91), gc > np.percentile(gc, 90)) & ~ground
    if os.environ.get("GROUND_EDGES"):      # e.g. the tyre ruts: dark bands drawn on the ground of the blockout
        edges |= ground & mb & (gb > np.percentile(gb[ground], 97))
    od = Path(outp + ".d"); od.mkdir(parents=True, exist_ok=True)
    g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
    g8(cv).save(od / "input.png"); g8(mb * 255.0).save(od / "mask.png"); g8(edges * 255.0).save(od / "edges.png")
    if not (od / "00.png").exists():
        controls = [{"control_image_url": uri(g8(dep)), "control_mode": "depth", "conditioning_scale": float(os.environ.get("DEPTH", 0.6)), "end_percentage": 0.8},
                    {"control_image_url": uri(g8(edges * 255.0)), "control_mode": "canny", "conditioning_scale": float(os.environ.get("CANNY", 0.45)), "end_percentage": 0.6}]
        payload = {"prompt": "A realistic photograph. " + prompt, "image_url": uri(g8(cv)), "mask_url": uri(g8(mb * 255.0)),
                   "strength": strength, "image_size": {"width": pw, "height": px}, "num_inference_steps": 30,
                   "guidance_scale": 3.5, "seed": seed, "num_images": 1, "enable_safety_checker": True, "output_format": "png",
                   "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting",
                            f"{vj['vp']} правка части вида yaw {v['yaw']} pitch {v['pitch']} (r11)", f"{0.075 * pw * px / 1e6:.3f}",
                            str(od)], input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:], flush=True)
        if not (od / "00.png").exists():
            sys.exit(1)
    out = np.asarray(Image.open(od / "00.png").convert("RGB").resize((pw, px), Image.LANCZOS), np.float32)
    ring = (ndimage.binary_dilation(mb, iterations=12) & ~mb).astype(np.float32)
    if os.environ.get("GAIN") == "inside":   # keep the old low-frequency colour everywhere, take only the new detail
        ring = ndimage.binary_erosion(mb, iterations=4).astype(np.float32)
    out = np.clip((out + 8) * np.exp(gain_field(out, cv, ring, s=float(os.environ.get("GAIN_S", 30)))) - 8, 0, 255)
    blend, reach = multiband(cv, out, ndimage.gaussian_filter(mb.astype(np.float32), 1.0), n=5)
    dirs = dirs_all()
    x, y, inside, _ = project(dirs, v["yaw"], v["pitch"], v["fov"], px, pw)
    rv = np.clip(ndimage.binary_dilation(mb, iterations=20).astype(np.float32), 0, 1)
    rv = ndimage.gaussian_filter(rv, 3)
    edge = np.clip(np.minimum.reduce([x, y, pw - 1 - x, px - 1 - y]) / 20.0, 0, 1)
    w = np.where(inside, bilinear(rv[..., None], x, y)[..., 0] * edge, 0.0)[..., None]
    A = A * (1 - w) + bilinear(blend, x, y) * w
    Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(outp)
    g8(np.concatenate([cv, blend], 1)).save(str(outp) + ".cmp.jpg")
    print("written")


if __name__ == "__main__":
    main()
