#!/usr/bin/env python3
"""geosmooth11.py GEO.npz QA_PASS.json VP — zone 11: the blockout pass stores depth in ~1 cm steps, which is the size
of a mortar joint, so bricks painted from it break into dotted stair-steps. The ray length is smoothed inside each
mesh (normalised Gaussian, never across a mesh border) and the positions are rebuilt along the same rays (in place)."""
import sys, json
import numpy as np, cv2
p, meta, vp = sys.argv[1:4]
g = dict(np.load(p)); eye = g["eye"] if "eye" in g else np.array(json.load(open(meta))["viewpoints"][vp]["eye"], np.float32)
xyz, rng, mesh = g["xyz"], g["rng"].astype(np.float32), g["mesh"]
ok = np.isfinite(rng) & (mesh > 0)
d = (xyz - eye) / np.where(ok, rng, 1)[..., None]
out = rng.copy()
for i in np.unique(mesh[ok]):
    m = (mesh == i).astype(np.float32)
    ys, xs = np.nonzero(m); y0, y1, x0, x1 = max(ys.min() - 8, 0), ys.max() + 9, max(xs.min() - 8, 0), xs.max() + 9
    mm = m[y0:y1, x0:x1]; r = np.where(mm > 0, rng[y0:y1, x0:x1], 0)
    s = cv2.GaussianBlur(r, (0, 0), 3.0) / np.maximum(cv2.GaussianBlur(mm, (0, 0), 3.0), 1e-4)
    sub = out[y0:y1, x0:x1]; sub[mm > 0] = s[mm > 0]
g["xyz"] = np.where(ok[..., None], eye + d * out[..., None], xyz).astype(np.float32)
# the normals were estimated from the stepped positions (±0.3 noise): again from the smoothed ones, then smoothed
# inside each mesh, so a surface does not flicker between the classes split by its normal (vault / crown)
P_ = np.nan_to_num(g["xyz"]); gx = np.gradient(P_, axis=1); gy = np.gradient(P_, axis=0)
nn = np.cross(gx, gy); nn /= np.maximum(np.linalg.norm(nn, axis=-1, keepdims=True), 1e-9)
old = np.nan_to_num(g["normal"]); nn *= np.sign((nn * old).sum(-1, keepdims=True) + 1e-9)   # keep the facing
for i in np.unique(mesh[ok]):
    m = (mesh == i).astype(np.float32)
    ys, xs = np.nonzero(m); y0, y1, x0, x1 = max(ys.min() - 8, 0), ys.max() + 9, max(xs.min() - 8, 0), xs.max() + 9
    mm = m[y0:y1, x0:x1]
    for k in range(3):
        s_ = cv2.GaussianBlur(np.where(mm > 0, nn[y0:y1, x0:x1, k], 0), (0, 0), 2.0) / np.maximum(cv2.GaussianBlur(mm, (0, 0), 2.0), 1e-4)
        sub = nn[y0:y1, x0:x1, k]; sub[mm > 0] = s_[mm > 0]
nn /= np.maximum(np.linalg.norm(nn, axis=-1, keepdims=True), 1e-9)
g["normal"] = np.where(ok[..., None], nn, g["normal"]).astype(np.float32)
np.savez_compressed(p, **g)
print("smoothed", p)
