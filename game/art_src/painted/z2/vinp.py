"""vinp.py SPEC.json — one object pass in a perspective view of the panorama (method of the r16 gatehouse furnishing):
view of the current panorama + the blockout's depth and edges in the same view → flux-general inpainting inside the
object's mask only → written back into the panorama under the feathered mask. SPEC: tag, src, out, yaw, pitch, fov,
prompt, strength, seed, boxes [[x0,x1,y0,y1,z0,z1],…] (world AABBs of the object), ids [hex…], grow, depth, canny, note."""
import sys, json, subprocess, numpy as np
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r10")
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r8")
import vlib
from seqpaint2 import uri
from PIL import Image
from scipy import ndimage
import geo
S = 1024
sp = json.load(open(sys.argv[1])); tag = sp["tag"]
pano = np.asarray(Image.open(sp["src"]).convert("RGB"), np.float32)
v = vlib.view(pano, sp["yaw"], sp["pitch"], sp["fov"], S, S)
# blockout passes in the same view
def eqv(name, mode="RGB"):
    a = np.asarray(Image.open(name).convert(mode).resize((4096, 2048), Image.NEAREST if "id" in name else Image.BILINEAR), np.float32)
    if a.ndim == 2: a = a[..., None].repeat(3, -1)
    return vlib.view(a, sp["yaw"], sp["pitch"], sp["fov"], S, S)
dist = np.load("eq_distc.npy"); Y, P = geo.dirs(2048)
wd = np.stack([np.cos(P) * np.cos(Y), np.sin(P), np.cos(P) * np.sin(Y)], -1)
pos = geo.EYE + wd * dist[..., None]
m_eq = np.zeros(dist.shape, bool)
for b in sp.get("boxes", []):
    m_eq |= (pos[..., 0] >= b[0]) & (pos[..., 0] <= b[1]) & (pos[..., 1] >= b[2]) & (pos[..., 1] <= b[3]) & (pos[..., 2] >= b[4]) & (pos[..., 2] <= b[5])
if sp.get("ids"):
    ids = np.asarray(Image.open("eq_id.png").convert("RGB"), np.int32)
    for hx in sp["ids"]:
        c = np.array([int(hx[k:k + 2], 16) for k in (0, 2, 4)])
        m_eq |= np.abs(ids - c).max(-1) <= 2
mv = eqv_m = vlib.view(np.asarray(Image.fromarray((m_eq * 255).astype(np.uint8)).resize((4096, 2048), Image.NEAREST), np.float32)[..., None].repeat(3, -1), sp["yaw"], sp["pitch"], sp["fov"], S, S)[..., 0] > 127
mv = ndimage.binary_dilation(mv, iterations=sp.get("grow", 10))
if sp.get("poly_only"):
    from PIL import ImageDraw
    c = Image.new("L", (S, S), 0); ImageDraw.Draw(c).polygon([tuple(q) for q in sp["poly_only"]], fill=255)
    mv &= np.asarray(c) > 127
if sp.get("keep_floor"):   # the procedural floor / ceiling stay (blockout masks)
    for nm in ("floor", "ceil"):
        fm = np.load(f"m_{nm}.npy")
        fv = vlib.view(fm[..., None].repeat(3, -1).astype(np.float32) * 255, sp["yaw"], sp["pitch"], sp["fov"], S, S)[..., 0] > 127
        mv &= ~ndimage.binary_erosion(fv, iterations=4)
dep = np.load("eq_distc.npy"); dep = np.clip(1 - np.log(np.maximum(dep, 0.3)) / np.log(20), 0, 1) * 255
dv = vlib.view(np.asarray(Image.fromarray(dep.astype(np.float32)).resize((4096, 2048), Image.BILINEAR), np.float32)[..., None].repeat(3, -1), sp["yaw"], sp["pitch"], sp["fov"], S, S)[..., 0]
bv = eqv("eq_beauty.png"); iv = eqv("eq_id.png")
lum = ndimage.gaussian_filter(bv.mean(-1), 1)
gb = np.hypot(ndimage.sobel(lum, 0), ndimage.sobel(lum, 1))
idk = iv[..., 0] * 65536 + iv[..., 1] * 256 + iv[..., 2]
ide = (idk != np.roll(idk, 1, 0)) | (idk != np.roll(idk, 1, 1))
gd = np.hypot(ndimage.sobel(dv, 0), ndimage.sobel(dv, 1))
edges = ide | (gd > 30) | (gb > np.percentile(gb, 90))
g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
vin = v.copy()
if sp.get("init_from_blockout"):   # the blockout's shapes inside the mask as the start (when the painting lost them)
    k = float(sp["init_from_blockout"]); vin[mv] = (v * (1 - k) + bv * k)[mv]
g8(vin).save(f"{tag}_v.png"); g8(mv * 255.0).save(f"{tag}_m.png"); g8(dv).save(f"{tag}_d.png"); g8(edges * 255.0).save(f"{tag}_e.png")
od = f"{tag}.d"
payload = {"prompt": sp["prompt"], "image_url": uri(g8(vin)), "mask_url": uri(g8(mv * 255.0)), "strength": sp["strength"],
           "image_size": {"width": S, "height": S}, "num_inference_steps": 30, "guidance_scale": 3.5, "seed": sp["seed"],
           "num_images": 1, "enable_safety_checker": True, "output_format": "png",
           "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": [
               {"control_image_url": uri(g8(dv)), "control_mode": "depth", "conditioning_scale": sp.get("depth", 0.6), "end_percentage": 0.8},
               {"control_image_url": uri(g8(edges * 255.0)), "control_mode": "canny", "conditioning_scale": sp.get("canny", 0.5), "end_percentage": 0.6}]}]}
r = subprocess.run([sys.executable, "/home/user/owlight-detective/game/art_src/painted/z2/fal_z2.py", "fal-ai/flux-general/inpainting",
                    sp["note"], "0.079", od], input=json.dumps(payload), text=True, capture_output=True)
print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
vr = np.asarray(Image.open(f"{od}/00.png").convert("RGB").resize((S, S)), np.float32)
w = ndimage.gaussian_filter(ndimage.binary_dilation(mv, iterations=3).astype(np.float32), 2.5)
w[:4] = 0; w[-4:] = 0; w[:, :4] = 0; w[:, -4:] = 0
g8(v * (1 - w[..., None]) + vr * w[..., None]).save(f"{tag}_vr.jpg")
res = vlib.back(pano, vr, w, sp["yaw"], sp["pitch"], sp["fov"], S, S, feather=0)
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(sp["out"])
print("wrote", sp["out"])
