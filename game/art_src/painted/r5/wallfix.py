#!/usr/bin/env python3
"""Round 6: flat «sheets» of plaster on the gatehouse walls turned into the same rough lime plaster as the rest of the
wall (free, no requests). In a view of the panorama: inside each polygon the smooth panel is replaced by its own slow
light, matched at the edge to the plaster around it (harmonic fill of the difference), plus the fine relief of a
textured part of the wall (relative high-pass); thin dark things inside (rail, pipe, cable) are kept as they are.
python3 wallfix.py CFG.json IN.jpg OUT.jpg
CFG: {yaw, pitch, fov, px, polys: [[[x, y], …], …], tex: [x0, y0, x1, y1], match_from: [[x0, y0, x1, y1], …],
     keep: [[x0, y0, x1, y1], …] (kept as is), base_sigma, tex_gain, tex_off, dir}"""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))
from pano_seq import _to_view, _from_view, _bilinear, W  # noqa: E402
from pano_paint import _dirs  # noqa: E402

cfg = json.loads(Path(sys.argv[1]).read_text())
pano = np.asarray(Image.open(sys.argv[2]).convert("RGB"), np.float32)
px = int(cfg.get("px", 1024))
e = {"yaw": cfg["yaw"], "pitch": cfg["pitch"], "fov": cfg["fov"]}
v = _to_view(pano, e, px)
d = Path(cfg["dir"]); d.mkdir(parents=True, exist_ok=True)
pm = Image.new("L", (px, px), 0)
for poly in cfg["polys"]:
    ImageDraw.Draw(pm).polygon([tuple(p) for p in poly], fill=255)
P = np.asarray(pm) > 0
lum = v.mean(-1)
Ls = np.stack([ndimage.gaussian_filter(v[..., c], 14) for c in range(3)], -1)
# thin dark objects inside the panels are kept
obj = (lum < 0.72 * Ls.mean(-1)) & P
obj = ndimage.binary_opening(obj, iterations=1)
obj = ndimage.binary_dilation(obj, iterations=3)
for x0, y0, x1, y1 in cfg.get("keep", []):
    obj[y0:y1, x0:x1] = True
obj &= P
# slow light of the panel, matched at its edge to the plaster next to it
match = np.zeros((px, px), bool)
for x0, y0, x1, y1 in cfg.get("match_from", []):
    match[y0:y1, x0:x1] = True
ring = ndimage.binary_dilation(P, iterations=10) & ~ndimage.binary_dilation(P, iterations=3) & match
_sg = float(cfg.get("base_sigma", 20))
_wP = (P & ~obj).astype(np.float32)
Lin = np.stack([ndimage.gaussian_filter(v[..., c] * _wP, _sg) / np.maximum(ndimage.gaussian_filter(_wP, _sg), 1e-3) for c in range(3)], -1)
D = np.zeros((px, px, 3), np.float32)
if ring.sum() > 50:
    diff = (Ls - Lin) * ring[..., None]
    # harmonic fill of the edge difference over the panel (Jacobi on a coarse grid)
    s = 4
    h, w = px // s, px // s
    Pc = np.asarray(Image.fromarray(P.astype(np.uint8) * 255).resize((w, h), Image.BOX)) > 127
    Rc = np.asarray(Image.fromarray(ring.astype(np.uint8) * 255).resize((w, h), Image.BOX)) > 40
    Dc = np.stack([np.asarray(Image.fromarray(diff[..., c]).resize((w, h), Image.BOX)) /
                   np.maximum(np.asarray(Image.fromarray(ring.astype(np.float32)).resize((w, h), Image.BOX)), 1e-3)
                   for c in range(3)], -1)
    U = np.zeros_like(Dc)
    free = Pc & ~Rc
    for _ in range(1500):
        U = np.where(Rc[..., None], Dc, U)
        nb = (np.roll(U, 1, 0) + np.roll(U, -1, 0) + np.roll(U, 1, 1) + np.roll(U, -1, 1)) / 4
        U = np.where(free[..., None], nb, U)
        U = np.where((~Pc & ~Rc)[..., None], 0.0, U)
    # where no plaster edge constrains (beams, bricks) the fill decays to 0
    D = np.stack([np.asarray(Image.fromarray(U[..., c].astype(np.float32)).resize((px, px), Image.BILINEAR)) for c in range(3)], -1)
# fine relief of a textured part of the wall, relative to its own light
x0, y0, x1, y1 = cfg["tex"]
src = v[y0:y1, x0:x1]
sl = np.stack([ndimage.gaussian_filter(src[..., c], 6) for c in range(3)], -1)
rel = (src.mean(-1) - sl.mean(-1)) / np.maximum(sl.mean(-1), 8)
rel = np.clip(rel, -0.3, 0.3)
oy, ox = cfg.get("tex_off", [37, 53])
tile = np.pad(rel, ((0, px + oy), (0, px + ox)), mode="symmetric")
tex = tile[oy:oy + px, ox:ox + px]
sg = float(cfg.get("base_sigma", 20))
wP = (P & ~obj).astype(np.float32)
base = np.stack([ndimage.gaussian_filter(v[..., c] * wP, sg) / np.maximum(ndimage.gaussian_filter(wP, sg), 1e-3) for c in range(3)], -1) + D
new = base * (1 + cfg.get("tex_gain", 1.0) * tex)[..., None]
m = P & ~obj
mm = np.clip(ndimage.gaussian_filter(m.astype(np.float32), 3) * 1.4, 0, 1)
# outside the polygon, the matched light fades out softly (no new edge)
outfade = np.clip(ndimage.gaussian_filter(P.astype(np.float32), 18), 0, 1) * (~P) * (~obj)
comp = v * (1 - mm[..., None]) + new * mm[..., None]
comp = comp + D * (outfade * 0)[..., None]
Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8)).save(d / "out_view.png")
Image.fromarray(np.clip(v, 0, 255).astype(np.uint8)).save(d / "in.png")
dirs = _dirs(W)
x, y, inside = _from_view(e, px, dirs, 2)
mk = _bilinear(mm, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1)) * inside
rr = _bilinear(comp, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1))
out = pano * (1 - mk[..., None]) + rr * mk[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[3], quality=93)
print("patched", sys.argv[3], "obj px", int(obj.sum()), "ring", int(ring.sum()))
