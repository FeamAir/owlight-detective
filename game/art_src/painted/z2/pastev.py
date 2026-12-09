"""pastev.py SPEC.json — paste a painted perspective view (rendered by render_sample_z2.gd, painted by Kontext) into
the panorama inside the view's object mask (ID colours + world boxes from the exact distance pass). No AI."""
import sys, json, math, numpy as np
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r10")
import vlib, geo
from PIL import Image
from scipy import ndimage
sp = json.load(open(sys.argv[1]))
rd = sp["dir"]; k = sp["k"]; meta = json.load(open(f"{rd}/views.json")); v = meta["views"][k]
S = meta["px"]; far = meta["far_m"]; heading = meta["heading"]
pre = f"{rd}/{meta['vp']}_v{k}"
ids = np.asarray(Image.open(f"{pre}_id.png").convert("RGB"), np.int32)
m = np.zeros((S, S), bool)
for hx in sp.get("ids", []):
    c = np.array([int(hx[i:i + 2], 16) for i in (0, 2, 4)]); m |= np.abs(ids - c).max(-1) <= 2
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/z2")
import distcode   # format 2 (exact near the eye) and the old format 1
dist = distcode.decode(np.asarray(Image.open(f"{pre}_dist.png").convert("RGB")), far, meta)
f = (S / 2) / math.tan(math.radians(v["fov"] / 2))
xs = (np.arange(S) + 0.5 - S / 2) / f
X, Y = np.meshgrid(xs, -xs)
d = np.stack([X, Y, -np.ones_like(X)], -1); d /= np.linalg.norm(d, axis=-1, keepdims=True)
a = math.radians(-heading - v["yaw"]); p = math.radians(v["pitch"])
Rp = np.array([[1, 0, 0], [0, math.cos(p), -math.sin(p)], [0, math.sin(p), math.cos(p)]])
Ry = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]])
wd = d @ (Ry @ Rp).T
pos = geo.EYE + wd * dist[..., None]
np.save(f"{pre}_pos.npy", pos.astype(np.float32))
for b in sp.get("boxes", []):
    m |= (pos[..., 0] >= b[0]) & (pos[..., 0] <= b[1]) & (pos[..., 1] >= b[2]) & (pos[..., 1] <= b[3]) & (pos[..., 2] >= b[4]) & (pos[..., 2] <= b[5])
for extra in sp.get("extra_masks", []):
    m |= np.load(extra)
m = ndimage.binary_closing(m, iterations=2)
m = ndimage.binary_dilation(m, iterations=sp.get("grow", 2))
painted = np.asarray(Image.open(sp["painted"]).convert("RGB").resize((S, S), Image.LANCZOS), np.float32)
if sp.get("gain"):
    painted = painted * np.array(sp["gain"], np.float32)
w = ndimage.gaussian_filter(m.astype(np.float32), sp.get("feather", 1.5))
pano = np.asarray(Image.open(sp["src"]).convert("RGB"), np.float32)
if sp.get("match"):   # plaster: mean/std transfer to the panorama plaster; objects: luminance gain only
    pv = vlib.view(pano, v["yaw"], v["pitch"], v["fov"], S, S)
    pw = np.stack([np.abs(pos[..., 0] - 9.35), np.abs(pos[..., 0] - 16.65), np.abs(pos[..., 2] + 44.35),
                   np.abs(pos[..., 2] + 56.91), np.abs(pos[..., 0] - 10.0) + 99 * (pos[..., 2] > -51.5)], 0).min(0)
    onw = (pw < 0.13) & (pos[..., 1] > geo.F + 1.05) & (pos[..., 1] < geo.C - 0.15)
    med = np.median(painted[onw & m], 0)
    plas = onw & (np.abs(painted - med).max(-1) < 38)
    ring = ndimage.binary_dilation(m, iterations=40) & ~ndimage.binary_dilation(m, iterations=4)
    pref = onw & ring & (np.abs(pv - np.median(pv[onw & ring], 0)).max(-1) < 38)
    a, b = painted[plas], pv[pref]
    tr = (painted - a.mean(0)) / (a.std(0) + 1) * (b.std(0) + 1) + b.mean(0)
    lg = float(np.clip(b.mean() / max(a.mean(), 1), 0.85, sp.get("gmax", 1.35)))
    print("plaster", a.mean(0).round(), "->", b.mean(0).round(), "obj gain", round(lg, 2), int(plas.sum()), int(pref.sum()))
    pm = ndimage.gaussian_filter(ndimage.binary_opening(plas, iterations=1).astype(np.float32), 1.0)[..., None]
    painted = pm * tr + (1 - pm) * painted * lg
    if sp.get("keep_plaster", True):   # where both are plain plaster keep the panorama's own wall
        pp = onw & (np.abs(pv - np.median(pv[onw & ring], 0)).max(-1) < 30) & (pv[..., 1] > pv[..., 0] + 4)
        keep = ndimage.binary_erosion(plas, iterations=3) & ndimage.binary_erosion(pp, iterations=3)
        Wk = keep.astype(np.float32); sg = sp.get("lf_sigma", 45)
        bw = ndimage.gaussian_filter(Wk, sg) + 1e-4
        rat = np.stack([ndimage.gaussian_filter(pv[..., c] * Wk, sg) / bw for c in range(3)], -1) / \
              np.maximum(np.stack([ndimage.gaussian_filter(painted[..., c] * Wk, sg) / bw for c in range(3)], -1), 1)
        rat = np.clip(np.where((bw > 0.02)[..., None], rat, 1.0), 0.6, 1.6)
        painted = painted * (pm * rat + (1 - pm))
        keep = ndimage.binary_opening(keep, iterations=4)
        m = m & ~keep
        if sp.get("objects_only"):   # only what stands off the wall (furniture), grown a little
            m = ndimage.binary_dilation(m & (pw >= 0.13) & (pos[..., 1] > geo.F + 0.03), iterations=sp.get("ogrow", 5))
        w = ndimage.gaussian_filter(m.astype(np.float32), max(sp.get("feather", 1.5), 3))
Image.fromarray((m * 255).astype(np.uint8)).save(sp["tag"] + "_m.png")
res = vlib.back(pano, painted, w, v["yaw"], v["pitch"], v["fov"], S, S, feather=0)
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(sp["out"])
chk = vlib.view(res, v["yaw"], v["pitch"], v["fov"], S, S)
Image.fromarray(np.clip(chk, 0, 255).astype(np.uint8)).save(sp["tag"] + "_chk.jpg")
print("pasted", int(m.sum()), "px")
