#!/usr/bin/env python3
"""Zone 7 panoramas (first artist; copy of z5p/eqp5.py, scene by viewpoint): paint a whole panorama in ONE picture — flux-general inpainting with ControlNet
union (depth + edges) over the blockout, so there is no view-to-view stitching. Geometry comes from the QA pass
(tools/pano_geom.py: ray length, mesh index, normals); the colour start is the blockout panorama or cfg["init"].
  eqp5.py VP BLOCKOUT_JPG CFG.json OUT_DIR
  CFG: prompt, seed, strength, depth_scale, canny_scale, depth_end, canny_end, steps, guidance, w (2048), far, note,
       init (optional start picture), keep_mask (optional: white = repaint)"""
import json, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "game" / "tools"))
sys.path.insert(0, str(ROOT / "game" / "art_src" / "painted" / "r8"))
import pano_geom as pg  # noqa: E402
from seqpaint2 import uri  # noqa: E402

FAL = str(Path(__file__).resolve().parent / "fal_z7.py")


def controls(vp, blk, cfg, W):
    H = W // 2
    pd = cfg.get("pass_dir")
    g = pg.load(vp, W, scene=pg.scene_of_vp(vp), pass_dir=Path(pd) if pd else None)
    beauty = np.asarray(Image.open(blk).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    far = cfg.get("far", 120.0)
    r = np.where(np.isfinite(g.rng), g.rng, np.inf)
    lr = np.log(np.maximum(r, 0.3))
    fin = np.isfinite(r)
    lo, hi = np.percentile(lr[fin], 1), min(np.percentile(lr[fin], 99.5), np.log(far))
    dep = np.where(fin, np.clip(1 - (lr - lo) / (hi - lo), 0, 1) * 235 + 20, 0.0)
    nrm = np.nan_to_num(g.normal)
    crown_ids = {i for i, m in enumerate(g.meshes) if m and m.get("crown")}
    crowns = np.isin(g.mesh, list(crown_ids)) if crown_ids else np.zeros((H, W), bool)
    lum = ndimage.gaussian_filter(beauty.mean(-1), 1)
    gb = np.hypot(ndimage.sobel(lum, 0), ndimage.sobel(lum, 1))
    idk = g.mesh
    ide = (idk != np.roll(idk, 1, 0)) | (idk != np.roll(idk, 1, 1))
    gd = np.hypot(ndimage.sobel(dep, 0), ndimage.sobel(dep, 1))
    edges = ide | (gd > 40) | (gb > np.percentile(gb, cfg.get("grad_pct", 93)))
    horiz = np.abs(nrm[..., 1]) > 0.8          # pano_geom normals may face away from the eye: use |ny| and the half
    yy = np.nan_to_num(g.xyz[..., 1], nan=1e9)
    low = yy < g.eye[1] - cfg.get("ground_below", 1.25)   # the floor / the ground only (not table tops)
    ground = ndimage.binary_erosion(horiz & low, iterations=2)
    ceil = ndimage.binary_erosion(horiz & (yy > g.eye[1]) & (yy < 1e8), iterations=2)
    cz = ndimage.binary_dilation(crowns, iterations=3)
    if cfg.get("ground_edges_off", True):
        flat = horiz & low & (gd < 25)
        edges &= ~(ground | ndimage.binary_dilation(flat, iterations=1) & ~ndimage.binary_dilation(gd >= 25, iterations=1))
    edges &= ~cz
    if cfg.get("ground_id_edges"):            # paths / lawn / kerbs: mesh borders on the ground stay (not shadows)
        edges |= ide & ground
    keep = cfg.get("keep_ids") or []
    if keep:                                  # puzzle supports: all their edges stay, also on the floor
        ids = [i for i, m in enumerate(g.meshes) if m and any(m.get("obj_id", "").startswith(k) for k in keep)]
        om = ndimage.binary_dilation(np.isin(g.mesh, ids), iterations=2)
        edges |= (ide | (gb > np.percentile(gb, 90))) & om
    if cfg.get("ceil_edges_off", False):
        edges &= ~ceil
    dep = np.where(cz, ndimage.gaussian_filter(dep, 6), dep)
    dep = np.where(ground | ceil, ndimage.gaussian_filter(dep, 8), dep)
    return g, beauty, dep, edges


def obj_mask(g, keep):
    ids = [i for i, m in enumerate(g.meshes) if m and any(m.get("obj_id", "").startswith(k) for k in keep)]
    return np.isin(g.mesh, ids)


def main():
    vp, blk, cfg, od = sys.argv[1], sys.argv[2], json.loads(Path(sys.argv[3]).read_text()), Path(sys.argv[4])
    od.mkdir(parents=True, exist_ok=True)
    W = cfg.get("w", 2048); H = W // 2
    g, beauty, dep, edges = controls(vp, blk, cfg, W)
    g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
    g8(dep).save(od / "ctl_depth.png"); g8(edges * 255.0).save(od / "ctl_edges.png")
    inp = Image.open(cfg["init"]).convert("RGB").resize((W, H), Image.LANCZOS) if cfg.get("init") else g8(beauty)
    inp.save(od / "input.png")
    mask = np.full((H, W), 255.0)
    if cfg.get("keep_mask"):
        mask = np.asarray(Image.open(cfg["keep_mask"]).convert("L").resize((W, H)), np.float32)
    g8(mask).save(od / "mask.png")
    if (od / "00.png").exists():
        print("cached", od); return
    ctl = [{"control_image_url": uri(g8(dep)), "control_mode": "depth",
            "conditioning_scale": cfg.get("depth_scale", 0.6), "end_percentage": cfg.get("depth_end", 0.7)}]
    if cfg.get("canny_scale", 0.4) > 0:
        ctl.append({"control_image_url": uri(g8(edges * 255.0)), "control_mode": "canny",
                    "conditioning_scale": cfg.get("canny_scale", 0.4), "end_percentage": cfg.get("canny_end", 0.5)})
    payload = {"prompt": cfg["prompt"], "image_url": uri(inp), "mask_url": uri(g8(mask)),
               "strength": cfg.get("strength", 0.9), "image_size": {"width": W, "height": H},
               "num_inference_steps": cfg.get("steps", 30), "guidance_scale": cfg.get("guidance", 3.5),
               "seed": cfg.get("seed", 5100), "num_images": 1, "enable_safety_checker": True, "output_format": "png",
               "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": ctl}]}
    est = 0.075 * W * H / 1e6
    r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting", cfg.get("note", vp), f"{est:.3f}", str(od)],
                       input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip()[-200:], r.stderr.strip()[-400:], flush=True)


if __name__ == "__main__":
    main()
