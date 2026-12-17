#!/usr/bin/env python3
"""Flux inpaint of a crop at full resolution: crop5.py IN OUT X0 Y0 X1 Y1 'x0,y0,x1,y1;…' NOTE SEED PROMPT
The boxes (pano px) are masked (rounded, feathered); only they change. Canny of the crop keeps the boards' lines.
Env: CROP5_STRENGTH (default 1.0), CROP5_EDGES_INSIDE=1 keeps the canny lines inside the mask too (a light repaint)."""
import os
import json, subprocess, sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "painted" / "r8"))
from seqpaint2 import uri  # noqa: E402

src, dst, X0, Y0, X1, Y1, boxes, note, seed, prompt = sys.argv[1:11]
X0, Y0, X1, Y1, seed = int(X0), int(Y0), int(X1), int(Y1), int(seed)
A = cv2.imread(src)
C = A[Y0:Y1, X0:X1].copy()
h, w = C.shape[:2]
m = np.zeros((h, w), np.uint8)
for b in boxes.split(";"):
    x0, y0, x1, y1 = [int(v) for v in b.split(",")]
    cv2.rectangle(m, (x0 - X0, y0 - Y0), (x1 - X0, y1 - Y0), 255, -1)
m = cv2.GaussianBlur(cv2.dilate(m, np.ones((9, 9), np.uint8)), (0, 0), 3)
ed = cv2.Canny(cv2.GaussianBlur(cv2.cvtColor(C, cv2.COLOR_BGR2GRAY), (0, 0), 1.2), 30, 80)
if os.environ.get("CROP5_EDGES_INSIDE") != "1":
    ed[m > 40] = 0
od = Path(dst).with_suffix("")
rgb = lambda a: Image.fromarray(cv2.cvtColor(a, cv2.COLOR_BGR2RGB) if a.ndim == 3 else a).convert("RGB")
payload = {"prompt": prompt, "image_url": uri(rgb(C)), "mask_url": uri(rgb(m)), "strength": float(os.environ.get("CROP5_STRENGTH", "1.0")),
           "image_size": {"width": w, "height": h}, "num_inference_steps": 30, "guidance_scale": 3.5, "seed": seed,
           "num_images": 1, "enable_safety_checker": True, "output_format": "png",
           "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": [
               {"control_image_url": uri(rgb(ed)), "control_mode": "canny", "conditioning_scale": 0.4, "end_percentage": 0.5}]}]}
r = subprocess.run([sys.executable, str(HERE / "fal_z5p.py"), "fal-ai/flux-general/inpainting", note, "0.157", str(od)],
                   input=json.dumps(payload), text=True, capture_output=True)
print(r.stdout.strip()[-200:], r.stderr.strip()[-400:])
R = cv2.resize(cv2.imread(str(od / "00.png")), (w, h), interpolation=cv2.INTER_CUBIC).astype(np.float32)
f = (m.astype(np.float32) / 255)[..., None]
A[Y0:Y1, X0:X1] = np.clip(C * (1 - f) + R * f, 0, 255).astype(np.uint8)
cv2.imwrite(dst, A, [cv2.IMWRITE_JPEG_QUALITY, 95])
