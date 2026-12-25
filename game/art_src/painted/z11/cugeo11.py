#!/usr/bin/env python3
"""cugeo11.py DIR ASSET OUT.npz — zone 11: a close-up's blockout geometry (cu_geo11.gd: depth, mesh index, camera)
as the npz z10/pano_paint.py reads (xyz, normal, rng, mesh, o_<obj_id>, eye), at the close-up's own size; then
geosmooth11.py smooths it the same way as the panoramas."""
import sys, json
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
import pano_geom as pg
d, a, out = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
j = json.loads((d / f"{a}_geo.json").read_text())
W, H = j["size"]
dep = pg.decode_depth(np.asarray(Image.open(d / f"{a}_dz.png").convert("RGB")), float(j["far_m"]))
mesh = pg.decode_mesh(np.asarray(Image.open(d / f"{a}_mi.png").convert("RGB"))).astype(np.int32)
mesh[~np.isfinite(dep)] = 0
t = np.tan(np.radians(j["fov"]) / 2)                      # KEEP_HEIGHT: the fov is vertical
xs = (np.arange(W) + 0.5 - W / 2) / (H / 2) * t
ys = -(np.arange(H) + 0.5 - H / 2) / (H / 2) * t
cx, cy = np.meshgrid(xs, ys)
bx, by, bz = (np.array(j[k], np.float32) for k in "xyz")
o = np.array(j["origin"], np.float32)
ray = cx[..., None] * bx + cy[..., None] * by - bz          # camera looks down −Z, view depth 1
dd = np.where(np.isfinite(dep), dep, 0)[..., None]
xyz = np.where(np.isfinite(dep)[..., None], o + ray * dd, np.nan).astype(np.float32)
rng = np.where(np.isfinite(dep), np.linalg.norm(ray, axis=-1) * np.where(np.isfinite(dep), dep, 0), np.inf).astype(np.float32)
gx = np.gradient(np.nan_to_num(xyz), axis=1); gy = np.gradient(np.nan_to_num(xyz), axis=0)
n = np.cross(gx, gy); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
n *= -np.sign((n * ray).sum(-1, keepdims=True) + 1e-9)     # facing the camera
g = dict(xyz=xyz, normal=n.astype(np.float32), rng=rng, mesh=mesh, glass=np.zeros(mesh.shape, bool), eye=o)
names = [m.get("obj_id", "") for m in j["meshes"]]
for i in np.unique(mesh):
    if i and names[i]:
        k = "o_" + names[i]; g[k] = g.get(k, np.zeros(mesh.shape, bool)) | (mesh == i)
np.savez_compressed(out, **g)
print(a, W, H, "objects:", " ".join(sorted(k[2:] for k in g if k.startswith("o_"))))
