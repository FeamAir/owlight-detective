"""vinp.py PANO OUT YAW PITCH FOV MASK PROMPT STRENGTH SEED [INITSRC] — flux inpainting of one vlib view with depth
(eqx_depth) + canny (blockout id/beauty edges) control; back-projected under the mask. INITSRC=blk uses tinted blockout in the mask."""
import sys, json, subprocess, os, numpy as np
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r10"); import vlib
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r8"); from seqpaint2 import uri
from PIL import Image
from scipy import ndimage
pano_p, out, yaw, pitch, fov, mp, prompt, st, seed = sys.argv[1:10]; yaw, pitch, fov = float(yaw), float(pitch), float(fov)
init = sys.argv[10] if len(sys.argv) > 10 else ""
S = 1024
A = np.asarray(Image.open(pano_p).convert("RGB"), np.float32)
v = vlib.view(A, yaw, pitch, fov, S, S)
dep = vlib.view(np.repeat(np.asarray(Image.open("eqx_depth.png").convert("L"), np.float32)[..., None], 3, -1), yaw, pitch, fov, S, S)[..., 0]
bb = vlib.view(np.asarray(Image.open("eq_beauty.png").convert("RGB"), np.float32), yaw, pitch, fov, S, S)
ide = vlib.view(np.asarray(Image.open("eq_id.png").convert("RGB"), np.float32), yaw, pitch, fov, S, S)
m = np.asarray(Image.open(mp).convert("L").resize((S, S)), np.float32) / 255
mb = m > 0.5
g = lambda a: np.hypot(ndimage.sobel(ndimage.gaussian_filter(a, 1), 0), ndimage.sobel(ndimage.gaussian_filter(a, 1), 1))
idg = g(ide.sum(-1)) > 1; gb = g(bb.mean(-1)); gd = g(dep)
edges = idg | (gd > 30) | (gb > np.percentile(gb, 92))
if init == "blk":
    w = ndimage.gaussian_filter(mb.astype(np.float32), 4)[..., None]
    v = v * (1 - w) + bb * np.array([1.15, 1.03, 0.85]) * w
g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
od = out + ".d"; import os; os.makedirs(od, exist_ok=True)
g8(v).save(f"{od}/input.png"); g8(edges * 255.0).save(f"{od}/edges.png"); g8(dep).save(f"{od}/depth.png")
if not os.path.exists(f"{od}/00.png"):
    controls = [{"control_image_url": uri(g8(dep)), "control_mode": "depth", "conditioning_scale": 0.7, "end_percentage": 0.8},
                {"control_image_url": uri(g8(edges * 255.0)), "control_mode": "canny", "conditioning_scale": 0.5, "end_percentage": 0.6}]
    p = {"prompt": "A realistic photograph. " + prompt, "image_url": uri(g8(v)), "mask_url": uri(g8(mb * 255.0)),
         "strength": float(st), "image_size": {"width": S, "height": S}, "num_inference_steps": 30, "guidance_scale": 3.5,
         "seed": int(seed), "num_images": 1, "enable_safety_checker": True, "output_format": "png",
         "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
    r = subprocess.run([sys.executable, "/home/user/owlight-detective/game/art_src/painted/z2/fal_z2.py", "fal-ai/flux-general/inpainting",
                        f"{os.environ.get('VPN','VP-STUDY-2')} вид yaw {yaw:.0f} pitch {pitch:.0f} (глубина)", "0.079", od], input=json.dumps(p), text=True, capture_output=True)
    print(r.stdout.strip()[-120:], r.stderr.strip()[-300:])
e = np.asarray(Image.open(f"{od}/00.png").convert("RGB").resize((S, S)), np.float32)
wgt = ndimage.gaussian_filter(mb.astype(np.float32), 8) * mb
res = vlib.back(A, e, wgt, yaw, pitch, fov, S, S, feather=0)
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(out)
g8(np.concatenate([v, e], 1)).resize((1024, 512)).save(out + ".cmp.jpg")
