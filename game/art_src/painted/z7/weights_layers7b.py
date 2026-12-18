#!/usr/bin/env python3
"""Zone 7 r2 (first artist), VP-SHED-1, QA zone7-paint-r1 С-4: the hoist shelf's weights by level as patch layers.
The base panorama shows the easy count (3, values PZ-PIER-02 easy weights); on normal weights 4–5 stand beside them,
on hard 4–6 (normal 5, hard 6 — the same counts in test and release). Each layer is the painting as it was (all six
weights, weights7b.py took three off the base) seen through a patch camera, kept only over the boxes of its weights
(with their shadows), feathered. Written as «painted» layers: render_patches.sh copies them and keeps their entries.
  weights_layers7b.py WITH_WEIGHTS.jpg GAME_DIR          → art_src/painted/patches, assets/patches, patch_layers.yaml"""
import math
import sys
from pathlib import Path
import numpy as np
import yaml
from PIL import Image
from scipy import ndimage as nd

src, game = sys.argv[1], Path(sys.argv[2])
A = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
H, W = A.shape[:2]
BOX = [(1729, 1805, 1173, 1231), (1805, 1890, 1175, 1241), (1890, 1974, 1185, 1251)]   # = weights7b.py
LAYERS = {"shed_weights_normal": BOX[:2], "shed_weights_hard": BOX}
CAM = {"yaw": 342.7, "pitch": -16.4, "hfov": 28.0, "vfov": 12.0}
PX = (480, 206)

def cam_dir(cam, u, v):
    yaw, pitch = math.radians(cam["yaw"]), math.radians(cam["pitch"])
    f = np.array([math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)])
    r = np.cross(f, [0.0, 1.0, 0.0]); r /= np.linalg.norm(r)
    up = np.cross(r, f)
    u0, v0, u1, v1 = cam["rect"]
    X = (2 * (u0 + np.asarray(u) * (u1 - u0)) - 1) * cam["tx"]
    Y = (1 - 2 * (v0 + np.asarray(v) * (v1 - v0))) * cam["ty"]
    d = f + np.asarray(X)[..., None] * r + np.asarray(Y)[..., None] * up
    return d / np.linalg.norm(d, axis=-1, keepdims=True)

cam = {"yaw": CAM["yaw"], "pitch": CAM["pitch"], "tx": round(math.tan(math.radians(CAM["hfov"] / 2)), 6),
       "ty": round(math.tan(math.radians(CAM["vfov"] / 2)), 6), "rect": [0.0, 0.0, 1.0, 1.0]}
w, h = PX
uu, vv = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
d = cam_dir(cam, uu, vv)
yaw = np.degrees(np.arctan2(d[..., 0], -d[..., 2])); pit = np.degrees(np.arcsin(np.clip(d[..., 1], -1, 1)))
px = np.mod(yaw / 360 + 0.5, 1) * W - 0.5; py = (0.5 - pit / 180) * H - 0.5
rgb = np.stack([nd.map_coordinates(A[..., c], [py, px], order=1, mode="nearest") for c in range(3)], -1)

def yp(v):
    return math.degrees(math.atan2(v[0], -v[2])) % 360.0, math.degrees(math.atan2(v[1], math.hypot(v[0], v[2])))

def ang(a, b):
    return math.degrees(math.acos(max(-1.0, min(1.0, float(np.dot(a, b))))))

yc, pc = yp(cam_dir(cam, 0.5, 0.5))
box = {"yaw": round(yc, 2), "pitch": round(pc, 2),
       "width_deg": round(ang(cam_dir(cam, 0.0, 0.5), cam_dir(cam, 1.0, 0.5)), 2),
       "height_deg": round(ang(cam_dir(cam, 0.5, 0.0), cam_dir(cam, 0.5, 1.0)), 2)}
ypath = game / "data" / "world" / "patch_layers.yaml"
text = ypath.read_text(encoding="utf-8")
head = "".join(l + "\n" for l in text.split("\n") if l.startswith("#"))
data = yaml.safe_load(text)
for pid, boxes in LAYERS.items():
    m = np.zeros((H, W), np.float32)
    for x0, x1, y0, y1 in boxes:
        m[y0 - 2:y1 + 4, x0 - 1:x1 + 1] = 1
    m = nd.gaussian_filter(m, 1.5)
    a = nd.map_coordinates(m, [py, px], order=1, mode="nearest")
    name = f"{pid}_at_VP-SHED-1"
    img = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), np.clip(a * 255, 0, 255)]).astype(np.uint8), "RGBA")
    for out in (game / "art_src" / "painted" / "patches" / f"{name}.png", game / "assets" / "patches" / f"{name}.png"):
        out.parent.mkdir(parents=True, exist_ok=True)
        img.save(out, optimize=True)
    imp = game / "assets" / "patches" / f"{name}.png.import"
    if not imp.exists():
        imp.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n')
    data["patches"][pid] = {"shown_in": [{"vp": "VP-SHED-1", **box, "cam": {**cam, "rect": list(cam["rect"])}, "image": name, "px": [w, h]}]}
    print(pid, name, box)
ypath.write_text(head + yaml.safe_dump(data, allow_unicode=True, sort_keys=True, width=160, default_flow_style=None))
