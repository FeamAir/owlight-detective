#!/usr/bin/env python3
"""Zone 7 (first artist): a flat, tileable texture from a Kontext close view — rotate so the boards run
horizontally, crop the middle, take the light out (divide by a wide blur), keep the mean colour.
  texprep7.py SRC.png OUT.png ANGLE_DEG CROP_PX [OUT_PX=512]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, out, ang, crop = sys.argv[1], sys.argv[2], float(sys.argv[3]), int(sys.argv[4])
op = int(sys.argv[5]) if len(sys.argv) > 5 else 512
im = Image.open(src).convert("RGB").rotate(ang, Image.BICUBIC)
w, h = im.size
im = im.crop(((w - crop) // 2, (h - crop) // 2, (w + crop) // 2, (h + crop) // 2)).resize((op, op), Image.LANCZOS)
A = np.asarray(im, np.float32)
L = A.mean(-1)
flat = nd.gaussian_filter(L, op / 6)
A = A / np.maximum(flat, 1)[..., None] * L.mean()
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
print("ok", out, A.reshape(-1, 3).mean(0).round(1))
