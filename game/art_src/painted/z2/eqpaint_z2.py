#!/usr/bin/env python3
"""Round 11 (artist): paint a whole panorama in ONE picture — FLUX (flux-general, ControlNet union) on the
equirect blockout (blk_eq.py), so there is no view-to-view stitching at all. Depth locks the layout; edges come from
the id pass and depth steps only (none on the ground, none inside tree crowns: those made «balls» and kerbs).
  eqpaint.py BLK_PREFIX CFG.json OUT_DIR
  CFG: prompt, seed, strength, depth_scale, canny_scale, depth_end, canny_end, steps, guidance, w (2048), note"""
import json, os, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = Path("/home/user/owlight-detective/game/art_src/painted/r11")
sys.path.insert(0, str(HERE.parent / "r8"))
from seqpaint2 import uri  # noqa: E402

FAL = "/home/user/owlight-detective/game/art_src/painted/z2/fal_z2.py"


def main():
    pre, cfg, od = sys.argv[1], json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3])
    od.mkdir(parents=True, exist_ok=True)
    W = cfg.get("w", 2048); H = W // 2
    rd = lambda p, m="RGB": Image.open(f"{pre}_{p}.png").convert(m).resize((W, H), Image.LANCZOS if m != "RGB" or p not in ("id",) else Image.NEAREST)
    beauty = np.asarray(rd("beauty"), np.float32)
    dep = np.asarray(rd("depth", "L"), np.float32)
    crowns = np.asarray(rd("crowns", "L"), np.float32) > 127
    idm = np.asarray(Image.open(f"{pre}_id.png").convert("RGB").resize((W, H), Image.NEAREST), np.int32)
    nrm = np.asarray(rd("normal"), np.float32) / 127.5 - 1
    # stored depth is (1 - r/far)^1.6 → near ground is all white; remap to log distance for contrast
    far = cfg.get("far", 120.0)
    r = np.clip(1 - np.power(dep / 255.0, 1 / 1.6), 1e-4, 1) * far
    dep = np.where(dep < 1, 0.0, np.clip(1 - np.log(np.maximum(r, 1.0)) / np.log(far), 0, 1) * 255)
    lum = ndimage.gaussian_filter(beauty.mean(-1), 1)
    gb = np.hypot(ndimage.sobel(lum, 0), ndimage.sobel(lum, 1))
    idk = idm[..., 0] * 65536 + idm[..., 1] * 256 + idm[..., 2]
    ide = (idk != np.roll(idk, 1, 0)) | (idk != np.roll(idk, 1, 1))
    gd = np.hypot(ndimage.sobel(dep, 0), ndimage.sobel(dep, 1))
    edges = ide | (gd > 40) | (gb > np.percentile(gb, 93))
    ground = ndimage.binary_erosion(nrm[..., 1] > cfg.get("ground_ny", 0.8), iterations=2)
    cz = ndimage.binary_dilation(crowns, iterations=3)
    edges &= ~ground & ~cz
    # crowns: soften the depth inside so spheres are not read as balls
    if cfg.get("crown_blur", 6):
        bl = ndimage.gaussian_filter(dep, cfg.get("crown_blur", 6))
        dep = np.where(cz, bl, dep)
    # 8-bit depth bands on the ground: smooth them out there
    dep = np.where(ground, ndimage.gaussian_filter(dep, cfg.get("ground_blur", 8)), dep)
    ceil = ndimage.binary_erosion(nrm[..., 1] < -cfg.get("ground_ny", 0.8), iterations=2)
    edges &= ~ceil
    dep = np.where(ceil, ndimage.gaussian_filter(dep, cfg.get("ground_blur", 8)), dep)
    g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
    g8(dep).save(od / "ctl_depth.png"); g8(edges * 255.0).save(od / "ctl_edges.png")
    inp = Image.open(cfg["init"]).convert("RGB").resize((W, H)) if cfg.get("init") else g8(beauty)
    inp.save(od / "input.png")
    mask = np.full((H, W), 255.0)
    if cfg.get("keep_mask"):
        mask = np.asarray(Image.open(cfg["keep_mask"]).convert("L").resize((W, H)), np.float32)
    g8(mask).save(od / "mask.png")
    if (od / "00.png").exists():
        print("cached", od); return
    controls = [{"control_image_url": uri(g8(dep)), "control_mode": "depth",
                 "conditioning_scale": cfg.get("depth_scale", 0.6), "end_percentage": cfg.get("depth_end", 0.7)}]
    if cfg.get("canny_scale", 0.4) > 0:
        controls.append({"control_image_url": uri(g8(edges * 255.0)), "control_mode": "canny",
                         "conditioning_scale": cfg.get("canny_scale", 0.4), "end_percentage": cfg.get("canny_end", 0.5)})
    payload = {"prompt": cfg["prompt"], "image_url": uri(inp), "mask_url": uri(g8(mask)),
               "strength": cfg.get("strength", 0.95), "image_size": {"width": W, "height": H},
               "num_inference_steps": cfg.get("steps", 30), "guidance_scale": cfg.get("guidance", 3.5),
               "seed": cfg.get("seed", 1300), "num_images": 1, "enable_safety_checker": True, "output_format": "png",
               "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
    if cfg.get("loras"):
        payload["loras"] = cfg["loras"]
    est = 0.075 * W * H / 1e6
    r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting", cfg.get("note", "панорама одним кадром (r11)"),
                        f"{est:.3f}", str(od)], input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip()[-200:], r.stderr.strip()[-400:], flush=True)


if __name__ == "__main__":
    main()
