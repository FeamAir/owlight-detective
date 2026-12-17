#!/usr/bin/env python3
"""CHAP-1: the photo in the memorial board frame is the album photo «Мастерская, 1901» (as on cu_chap_board),
not a group portrait. The close-up's photo (x 591..1000, y 320..601 of 1600×720) is scaled into the pano's photo
(cols 1325..1387, rows 1018..1063, 4096 pano) and toned to the old photo's colour and contrast.
  chapphoto5.py PANO CU_BOARD OUT"""
import sys
import numpy as np
from PIL import Image, ImageFilter

P = Image.open(sys.argv[1]).convert("RGB")
cu = Image.open(sys.argv[2]).convert("RGB").crop((591, 320, 1000, 601))
c0, r0, c1, r1 = 1325, 1018, 1388, 1064
ph = np.array(cu.resize((c1 - c0, r1 - r0), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.4))).astype(np.float32)
a = np.array(P).astype(np.float32)
old = a[r0:r1, c0:c1]
lum = ph.mean(axis=2, keepdims=True)
lum = (lum - lum.mean()) / (lum.std() + 1e-6)
tone = old.reshape(-1, 3).mean(0)              # the old photo's sepia grey
sd = old.mean(axis=2).std() * 0.9
new = tone[None, None, :] * (1 + lum * sd / tone.mean())
a[r0:r1, c0:c1] = new
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(sys.argv[3])
