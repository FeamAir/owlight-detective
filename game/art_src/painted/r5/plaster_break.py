#!/usr/bin/env python3
"""Round 6: a patch of fallen plaster on a flat wall: inside an irregular blob the brick shows (texture from a brick
part of the same view, matched to the wall's own light), a light lip of broken plaster with thickness along the edge
and a soft shadow the lip casts onto the brick (light from above-right). Free, no requests.
python3 plaster_break.py CFG.json IN.jpg OUT.jpg
CFG: {yaw, pitch, fov, px, blob: [cx, cy, rx, ry], seed, anchor_left (x: the blob is clipped to x >= it), brick: [x0, y0, x1, y1], dir}"""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image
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
rng = np.random.default_rng(int(cfg.get("seed", 3)))
Y, X = np.mgrid[0:px, 0:px].astype(np.float32)
n2 = ndimage.gaussian_filter(rng.standard_normal((px, px)), 2.5); n2 /= n2.std()
B = np.zeros((px, px), bool)
if "blob" in cfg:
    cx, cy, rx, ry = cfg["blob"]
    r = np.sqrt(((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2)
    n1 = ndimage.gaussian_filter(rng.standard_normal((px, px)), 14); n1 /= n1.std()
    B |= r + 0.22 * n1 + 0.06 * n2 < 1.0
    if "anchor_left" in cfg:
        B &= X >= cfg["anchor_left"]
for ed in cfg.get("edges", []):       # plaster broken back from a straight edge (x, side ±1, y0, y1, depth, amp)
    n1d = ndimage.gaussian_filter1d(rng.standard_normal(px), ed.get("wave", 18)); n1d /= n1d.std()
    n1e = ndimage.gaussian_filter1d(rng.standard_normal(px), 5); n1e /= n1e.std()
    off = np.maximum(ed["depth"] + ed["amp"] * n1d + 0.25 * ed["amp"] * n1e, 2)[:, None] + 1.5 * n2
    dist = (X - ed["x"]) * ed["side"]
    taper = np.clip(np.minimum(Y - ed["y0"], ed["y1"] - Y) / 40.0, 0, 1)
    B |= (dist >= -2) & (dist < off * taper) & (Y >= ed["y0"]) & (Y < ed["y1"])
B = ndimage.binary_fill_holes(B)
lab, n = ndimage.label(B)
if n > 1 and "edges" not in cfg:
    B = lab == (1 + int(np.argmax(ndimage.sum(B, lab, range(1, n + 1)))))
# brick texture, tiled (symmetric), relative to its own light, laid on the wall's light
x0, y0, x1, y1 = cfg["brick"]
src = v[y0:y1, x0:x1]
sl = np.stack([ndimage.gaussian_filter(src[..., c], 12) for c in range(3)], -1)
relc = src / np.maximum(sl, 4)
reps = (px // relc.shape[0] + 2, px // relc.shape[1] + 2, 1)
tile = np.tile(relc, reps)
ty, tx = int(cfg.get("tile_off", [0, 0])[0]) % relc.shape[0], int(cfg.get("tile_off", [0, 0])[1]) % relc.shape[1]
tile = tile[relc.shape[0] - ty:relc.shape[0] - ty + px, relc.shape[1] - tx:relc.shape[1] - tx + px]
wl = np.stack([ndimage.gaussian_filter(v[..., c], 20) for c in range(3)], -1).mean(-1)
bmed = np.median(src.reshape(-1, 3), 0)
bcol = bmed / max(bmed.mean(), 1)
bcol = 1 + float(cfg.get("brick_sat", 0.75)) * (bcol - 1)
brick = (wl * float(cfg.get("brick_level", 0.55)))[..., None] * bcol * tile   # brick darker than the plaster
# plaster lip (thickness, lit) and its shadow on the brick (light from above-right: shadow below-left of the lip)
inner = B & ~ndimage.binary_erosion(B, iterations=3)
lip = ndimage.binary_dilation(B, iterations=3) & ~B
if "lip_box" in cfg:
    lb = np.zeros((px, px), bool); a0, b0, a1, b1 = cfg["lip_box"]; lb[b0:b1, a0:a1] = True
    lip &= lb
    B &= lb
sh = np.clip(ndimage.gaussian_filter(ndimage.shift((~B).astype(np.float32), (5, -4), order=0), 2.5), 0, 1) * B
out = v.copy()
out = np.where(B[..., None], brick * (1 - 0.55 * sh)[..., None], out)
out = np.where(inner[..., None], out * 0.82, out)
out = np.where(lip[..., None], np.minimum(v * 1.18 + 6, 255), out)
m = np.clip(ndimage.gaussian_filter((B | lip).astype(np.float32), 0.8) * 1.5, 0, 1)
comp = v * (1 - m[..., None]) + out * m[..., None]
Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8)).save(d / "out_view.png")
dirs = _dirs(W)
x, y, inside = _from_view(e, px, dirs, 2)
mk = _bilinear(m, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1)) * inside
rr = _bilinear(comp, np.clip(x, 0, px - 1), np.clip(y, 0, px - 1))
res = pano * (1 - mk[..., None]) + rr * mk[..., None]
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(sys.argv[3], quality=93)
print("patched", sys.argv[3], "blob px", int(B.sum()))
