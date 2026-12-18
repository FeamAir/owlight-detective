#!/usr/bin/env python3
"""ESRGAN ×2 through the proxy: esr5.py SRC.png OUT_DIR NOTE"""
import json, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path("/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt6/game/art_src/painted/r8")))
from seqpaint2 import uri  # noqa: E402
from PIL import Image
src, od, note = sys.argv[1:4]
p = {"image_url": uri(Image.open(src).convert("RGB")), "scale": 4, "model": "RealESRGAN_x4plus", "output_format": "png"}
r = subprocess.run([sys.executable, str(Path("/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt6/game/art_src/painted/z6/fal_z6.py")), "fal-ai/esrgan", note, "0.010", od],
                   input=json.dumps(p), text=True, capture_output=True)
print(r.stdout[-200:], r.stderr[-300:])
