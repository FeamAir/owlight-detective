#!/usr/bin/env python3
"""ESRGAN ×2 through the proxy: esr5.py SRC.png OUT_DIR NOTE"""
import json, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r8"))
from seqpaint2 import uri  # noqa: E402
from PIL import Image
src, od, note = sys.argv[1:4]
p = {"image_url": uri(Image.open(src).convert("RGB")), "scale": 2, "model": "RealESRGAN_x4plus", "output_format": "png"}
r = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "fal_z5p.py"), "fal-ai/esrgan", note, "0.010", od],
                   input=json.dumps(p), text=True, capture_output=True)
print(r.stdout[-200:], r.stderr[-300:])
