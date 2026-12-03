#!/usr/bin/env python3
"""Round 5: one narrow Kontext edit of a panorama, pasted back only where the edit changed the picture.

python3 kpatch.py CFG.json IN.jpg OUT.jpg
CFG: {vp, name, yaw, pitch, fov, px, prompt, seed, boxes: [[x0, y0, x1, y1], …] (view px, where a change may be
taken), diff_thr (default 18), grow (px, default 6), soft (px, default 5), keep_all_in: [[…]] (boxes taken whole),
lowfreq (sigma px: the view's low frequencies put back onto the edit), dir}
The view is the panorama seen through (yaw, pitch, fov); the Kontext result is shift-aligned to it, colour-matched
on the unchanged part, and only changed pixels inside BOXES (grown, softened) go back into the panorama.
fal requests go through fal_log.py (logged in docs/art/zone1-paint-log.md)."""
import json
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))
from pano_seq import _to_view, _from_view, _bilinear, _shift, W, H  # noqa: E402
from pano_paint import _dirs  # noqa: E402

cfg = json.loads(Path(sys.argv[1]).read_text())
pano = np.asarray(Image.open(sys.argv[2]).convert("RGB"), np.float32)
px = int(cfg.get("px", 1024))
e = {"yaw": cfg["yaw"], "pitch": cfg["pitch"], "fov": cfg["fov"]}
view = _to_view(pano, e, px)
d = Path(cfg["dir"])
d.mkdir(parents=True, exist_ok=True)
Image.fromarray(np.clip(view, 0, 255).astype(np.uint8)).save(d / "in.png")
if not (d / "k" / "00.png").exists():
    import base64, io
    b = io.BytesIO()
    Image.fromarray(np.clip(view, 0, 255).astype(np.uint8)).save(b, "PNG")
    payload = {"image_url": "data:image/png;base64," + base64.b64encode(b.getvalue()).decode(),
               "prompt": cfg["prompt"], "guidance_scale": cfg.get("guidance", 3.5), "num_images": 1,
               "output_format": "png", "seed": int(cfg.get("seed", 7))}
    what = f"{cfg['vp']}: правка «{cfg['name']}» (yaw {e['yaw']}, pitch {e['pitch']}, fov {e['fov']}), раунд 5"
    r = subprocess.run([sys.executable, str(HERE / "fal_log.py"), "fal-ai/flux-pro/kontext", what, "0.04", str(d / "k")],
                       input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip(), r.stderr.strip()[-300:])
res = np.asarray(Image.open(d / "k" / "00.png").convert("RGB").resize((px, px), Image.LANCZOS), np.float32)
boxm = np.zeros((px, px), bool)
for x0, y0, x1, y1 in cfg["boxes"]:
    boxm[y0:y1, x0:x1] = True
dy, dx = _shift(res, view, ~boxm if (~boxm).mean() > 0.25 else np.ones_like(boxm))
if (dy, dx) != (0, 0):
    res = ndimage.shift(res, (-dy, -dx, 0), order=1, mode="nearest")
print("shift", dy, dx)
# colour match on the part that should not change (ring round the boxes)
ring = ndimage.binary_dilation(boxm, iterations=40) & ~boxm
if ring.sum() > 500:
    res = res + (view[ring].mean(0) - res[ring].mean(0))
if cfg.get("lowfreq"):                          # keep the view's own slow light and colour, take only detail
    sg = float(cfg["lowfreq"])
    res = res + np.stack([ndimage.gaussian_filter((view - res)[..., c], sg) for c in range(3)], -1)
diff = np.abs(ndimage.gaussian_filter(res, (1.5, 1.5, 0)) - ndimage.gaussian_filter(view, (1.5, 1.5, 0))).max(-1)
ch = (diff > float(cfg.get("diff_thr", 18))) & boxm
ch = ndimage.binary_opening(ch, iterations=1)
ch = ndimage.binary_closing(ch, iterations=3)
ch = ndimage.binary_dilation(ch, iterations=int(cfg.get("grow", 6))) & boxm
for x0, y0, x1, y1 in cfg.get("keep_all_in", []):
    ch[y0:y1, x0:x1] = True
m = ndimage.gaussian_filter(ch.astype(np.float32), float(cfg.get("soft", 5)))
m = np.clip(m * 1.6, 0, 1) * ndimage.binary_dilation(boxm, iterations=4)
Image.fromarray((m * 255).astype(np.uint8)).save(d / "mask.png")
comp = view * (1 - m[..., None]) + res * m[..., None]
Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8)).save(d / "out_view.png")
dirs = _dirs(W)
x, y, inside = _from_view(e, px, dirs, 2)
mm = _bilinear(m, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1)) * inside
rr = _bilinear(res, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1))
out = pano * (1 - mm[..., None]) + rr * mm[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[3], quality=93)
print("patched", sys.argv[3])
