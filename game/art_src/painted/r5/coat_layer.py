#!/usr/bin/env python3
"""Round 5: the pier coat layer (assets/layers/MARK-PIER-COAT_at_pier_at_VP-PIER-1.png) matched to the painted
ground at a given place — the object branch of tools/sprite_match.py layers(), for one item, with the place passed
here (the proposed new place for item_layers.yaml) instead of read from data.
python3 coat_layer.py PANO.jpg YAW PITCH WIDTH_DEG HEIGHT_DEG"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage
GAME = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(GAME / "tools"))
from sprite_match import _pano_region  # noqa: E402

pano = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
yaw, pitch, wd, hd = map(float, sys.argv[2:6])
src = GAME / "art_src" / "painted" / "layers" / "MARK-PIER-COAT_at_pier_at_VP-PIER-1.png"
dst = GAME / "assets" / "layers" / "MARK-PIER-COAT_at_pier_at_VP-PIER-1.png"
im = np.asarray(Image.open(src).convert("RGBA"), np.float32)
h, w = im.shape[:2]
ground = _pano_region(pano, yaw, pitch, wd, hd)
g = np.asarray(Image.fromarray(ground.astype(np.uint8)).resize((w, h), Image.BILINEAR), np.float32)
a = im[..., 3] / 255.0
gy = float(np.median(g.mean(-1)))
rgb = im[..., :3]
fy = float(rgb[a > 0.5].mean())
gain = float(np.clip(max(gy * 1.35 / max(fy, 1), 0.75), 0.75, 1.15))
tint = np.median(g.reshape(-1, 3), axis=0)
tint = tint / max(tint.mean(), 1)
col = rgb * gain * (0.85 + 0.15 * tint)
for k in range(3):
    col[..., k] = ndimage.gaussian_filter(col[..., k], 0.6)
obj = ndimage.gaussian_filter(a, 0.8)
shd = np.clip(ndimage.gaussian_filter(ndimage.binary_dilation(a > 0.5, iterations=3).astype(np.float32), 2.5) - obj, 0, 1) * 0.45
A = obj + shd * (1 - obj)
out = (col * obj[..., None] + g * 0.35 * (shd * (1 - obj))[..., None]) / np.maximum(A[..., None], 1e-4)
Image.fromarray(np.dstack([np.clip(out, 0, 255), np.clip(A, 0, 1) * 255]).astype(np.uint8), "RGBA").save(dst, optimize=True)
print(f"coat layer matched at yaw {yaw} pitch {pitch} ({wd}×{hd}°), gain {gain:.2f}")
