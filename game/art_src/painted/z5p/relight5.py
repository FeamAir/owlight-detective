#!/usr/bin/env python3
"""Brief 66: the day twins (GARD-1 day, MAZE-C day) are the SAME place as the accepted zone 4 dusk paintings —
relight the dusk painting to the zone 5 morning (sun SE, shadows NW), then one low-strength flux pass so it reads as
daylight; the structure comes from the dusk painting itself (its own edges), not from the blockout.

  relight5.py init  VP DUSK_PAINT DUSK_BLK DAY_BLK PASS_DIR OUT_DIR    → OUT_DIR/init.png, sky.png, ground.png
  relight5.py flux  OUT_DIR CFG.json                                    → OUT_DIR/<cfg.name>/00.png (fal)

Init:
- sky: where the blockout has no geometry and the painting is smooth (no painted crown) → the day blockout's sky;
- ground (horizontal, below the eye): dusk × (day blockout light / dusk blockout light) — the morning shadows of the
  hedges, statues and dial come from the blockout, the lamp pools of the dusk go;
- everything else: dusk × the same ratio blurred wide (no blockout shapes), colour cast of the dusk taken out;
- lit windows and lamp glass (warm and bright at dusk) → unlit dark glass."""
import json, subprocess, sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "game" / "tools"))
sys.path.insert(0, str(ROOT / "game" / "art_src" / "painted" / "r8"))
W, H = 2048, 1024


def ld(f):
    return cv2.resize(cv2.imread(str(f)), (W, H), interpolation=cv2.INTER_AREA).astype(np.float32)


def lum(x):
    return x.mean(axis=2) + 2.0


def init(vp, dusk, dblk, yblk, pdir, od):
    import pano_geom as pg
    od.mkdir(parents=True, exist_ok=True)
    g = pg.load(vp, W, scene="house", pass_dir=Path(pdir))
    D, Bd, By = ld(dusk), ld(dblk), ld(yblk)
    fin = np.isfinite(g.rng)
    # painted crowns / roofs where the blockout has sky: textured or green → not sky
    L = lum(D)
    sd = np.sqrt(np.maximum(cv2.GaussianBlur(L * L, (0, 0), 2) - cv2.GaussianBlur(L, (0, 0), 2) ** 2, 0))
    green = (D[..., 1] > D[..., 0] + 4)
    rows = np.arange(H)[:, None] * np.ones((1, W))
    sky = (~fin) & (sd < 10) & ~green
    # crowns of the blockout trees: the painting decides (smooth blue = sky)
    crown_ids = [i for i, m in enumerate(g.meshes) if m and m.get("crown")]
    crown = np.isin(g.mesh, crown_ids)
    sky |= crown & (sd < 8) & ~green
    # the dusk sky itself (deep blue / horizon violet), whatever the blockout has there (its crowns, trunks, lamps)
    blue = (D[..., 0] > D[..., 1] + 10) & (D[..., 0] > D[..., 2] + 4) & (sd < 14)
    violet = (D[..., 0] > D[..., 1] + 4) & (D[..., 2] > D[..., 1] + 4) & (sd < 10) & (rows > H * 0.4)
    sky |= blue | violet
    # statue figures (above the pedestals): verdigris is blue-green, never sky
    st_ids = [i for i, m in enumerate(g.meshes) if m and m.get("obj_id") == "statues"]
    yy0 = np.nan_to_num(g.xyz[..., 1], nan=-1)
    figure = cv2.dilate((np.isin(g.mesh, st_ids) & (yy0 > 1.12)).astype(np.uint8), np.ones((9, 9), np.uint8)).astype(bool)
    figure &= ~((D[..., 0] > D[..., 1] + 20) & (L < 75))  # not the plain dark-blue dusk sky next to it
    sky &= ~figure
    sky &= rows < H * 0.55
    sky = cv2.morphologyEx(sky.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(bool)
    # ground
    nrm = np.nan_to_num(g.normal)
    yy = np.nan_to_num(g.xyz[..., 1], nan=1e9)
    ground = (np.abs(nrm[..., 1]) > 0.8) & (yy < g.eye[1] - 1.0) & fin
    ground = cv2.erode(ground.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    R = np.clip(lum(By) / cv2.GaussianBlur(lum(Bd), (0, 0), 4), 0.4, 6.0)
    Rw = cv2.GaussianBlur(np.where(sky, np.nan, R).astype(np.float32), (0, 0), 1)  # noqa
    Rw = np.clip(cv2.GaussianBlur(np.where(sky, 1.0, R), (0, 0), 40), 0.6, 4.0)
    gfe = cv2.GaussianBlur(ground.astype(np.float32), (0, 0), 3)
    gain = gfe * R + (1 - gfe) * Rw
    out = D * gain[..., None]
    # colour cast: the dusk's low-frequency chroma → neutral warm daylight
    lo = cv2.GaussianBlur(out, (0, 0), 30)
    cast = lo / (lo.mean(axis=2, keepdims=True) + 1)
    out = out / np.clip(cast, 0.6, 1.6) * np.array([0.97, 1.0, 1.03], np.float32)
    # dusk blue / violet left in shadows and metal → neutral (no daylight surface here is blue or purple)
    verd = figure
    pre = out.copy()
    b, gch, r = out[..., 0], out[..., 1], out[..., 2]
    mx = np.maximum(r, gch)
    b2 = np.where(b > mx, mx * 0.97 + (b - mx) * 0.15, b)
    mg = (r > gch) & (b2 > gch)
    hi = np.minimum(r, b2)
    out = np.stack([np.where(mg, gch + (b2 - gch) * 0.3, b2), gch, np.where(mg, gch + (r - gch) * 0.55, r)], axis=2)
    # statue bronze stays verdigris (blue-green) as at dusk; only warm lamp light on it goes
    sv = pre[verd]
    sv[:, 2] = np.minimum(sv[:, 2], sv[:, 1] * 0.92)
    out[verd] = sv
    # overall level: non-sky median → 125
    m = np.median(lum(out)[~sky])
    out = out * (125.0 / max(m, 1))
    # lit windows / lamp glass: warm and bright at dusk → dark glass
    hsv = cv2.cvtColor(np.clip(D, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32)
    lit = (hsv[..., 2] > 150) & (hsv[..., 1] > 60) & (hsv[..., 0] > 6) & (hsv[..., 0] < 38) & ~ground
    lit = cv2.dilate(lit.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool) & ~sky
    statue_ids = [i for i, m in enumerate(g.meshes) if m and m.get("obj_id") in ("statues", "dial", "chapel", "maze_gate")]
    lit &= ~cv2.dilate(np.isin(g.mesh, statue_ids).astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)
    glass = np.array([72, 68, 62], np.float32) + (out - cv2.GaussianBlur(out, (0, 0), 2)) * 0.3
    out[lit] = glass[lit]
    # sky: the day blockout's
    # sunset left at the horizon (warm saturated streaks in the far band) → neutral distant haze
    hs = cv2.cvtColor(np.clip(out, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32)
    far = np.where(fin, g.rng, 1e9) > 40
    warm = (rows > H * 0.44) & (rows < H * 0.53) & far & (hs[..., 1] > 70) & ((hs[..., 0] < 22) | (hs[..., 0] > 150))
    warm = cv2.dilate(warm.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)
    haze = np.array([150, 160, 150], np.float32)
    out[warm] = 0.35 * out[warm].mean(axis=1, keepdims=True) + 0.65 * haze
    # a clean day sky: per-row median of the blockout's open sky (no blockout crowns/trunks/lamps in it)
    open_ = ~fin
    S = np.zeros_like(By)
    last = np.array([200, 170, 140], np.float32)
    for y in range(H):
        sel = open_[y]
        if sel.sum() > 20:
            last = np.median(By[y][sel], axis=0)
        S[y] = last
    S = cv2.GaussianBlur(S, (0, 0), 3)
    f = cv2.GaussianBlur(sky.astype(np.float32), (0, 0), 1.2)[..., None]
    out = out * (1 - f) + S * f
    out8 = np.clip(out, 0, 255).astype(np.uint8)
    # the dusk's dark grain is amplified by the gain → denoise (sky and smooth areas unaffected)
    out8 = cv2.fastNlMeansDenoisingColored(out8, None, 4, 4, 5, 15)
    cv2.imwrite(str(od / "init.png"), out8)
    cv2.imwrite(str(od / "sky.png"), sky.astype(np.uint8) * 255)
    cv2.imwrite(str(od / "ground.png"), ground.astype(np.uint8) * 255)
    cv2.imwrite(str(od / "lit.png"), lit.astype(np.uint8) * 255)
    # controls: the painting's own edges (from the dusk painting, brightened), depth from the geometry
    Lp = cv2.GaussianBlur(np.clip(L * (110.0 / np.median(L)), 0, 255).astype(np.uint8), (0, 0), 1.0)
    edges = cv2.Canny(Lp, 30, 80)
    edges[sky] = 0
    cv2.imwrite(str(od / "ctl_edges.png"), edges)
    r = np.where(fin, g.rng, np.inf)
    lr = np.log(np.maximum(r, 0.3))
    lo_, hi_ = np.percentile(lr[fin], 1), min(np.percentile(lr[fin], 99.5), np.log(120))
    dep = np.where(fin, np.clip(1 - (lr - lo_) / (hi_ - lo_), 0, 1) * 235 + 20, 0.0)
    cv2.imwrite(str(od / "ctl_depth.png"), cv2.GaussianBlur(dep.astype(np.float32), (0, 0), 2).astype(np.uint8))


def flux(od, cfg):
    from seqpaint2 import uri
    c = json.loads(Path(cfg).read_text())
    sub = od / c["name"]
    if (sub / "00.png").exists():
        print("cached", sub); return
    rgb = lambda p: Image.open(p).convert("RGB")
    mask = rgb(od / c["mask"]) if c.get("mask") else Image.new("RGB", (W, H), (255, 255, 255))
    ctl = [{"control_image_url": uri(rgb(od / "ctl_depth.png")), "control_mode": "depth",
            "conditioning_scale": c.get("depth_scale", 0.35), "end_percentage": c.get("depth_end", 0.6)},
           {"control_image_url": uri(rgb(od / "ctl_edges.png")), "control_mode": "canny",
            "conditioning_scale": c.get("canny_scale", 0.55), "end_percentage": c.get("canny_end", 0.6)}]
    payload = {"prompt": c["prompt"], "image_url": uri(rgb(od / c.get("init", "init.png"))), "mask_url": uri(mask),
               "strength": c.get("strength", 0.45), "image_size": {"width": W, "height": H},
               "num_inference_steps": c.get("steps", 30), "guidance_scale": c.get("guidance", 3.5),
               "seed": c.get("seed", 6600), "num_images": 1, "enable_safety_checker": True, "output_format": "png",
               "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": ctl}]}
    r = subprocess.run([sys.executable, str(HERE / "fal_z5p.py"), "fal-ai/flux-general/inpainting", c["note"], "0.157",
                        str(sub)], input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip()[-300:], r.stderr.strip()[-600:])


if __name__ == "__main__":
    if sys.argv[1] == "init":
        init(sys.argv[2], *sys.argv[3:7], Path(sys.argv[7]))
    else:
        flux(Path(sys.argv[2]), sys.argv[3])
