#!/usr/bin/env python3
"""Zone 9 (first artist): one Kontext edit of a picture, logged by fal_z9.py.  k9.py IN.png OUTDIR NOTE PROMPT [SEED]"""
import base64, json, subprocess, sys
from pathlib import Path
src, od, note, prompt = sys.argv[1:5]; seed = int(sys.argv[5]) if len(sys.argv) > 5 else 9700
uri = "data:image/png;base64," + base64.b64encode(open(src, "rb").read()).decode()
p = {"prompt": prompt, "image_url": uri, "seed": seed, "guidance_scale": 3.5, "num_images": 1, "output_format": "png", "safety_tolerance": "2"}
r = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "fal_z9.py"), "fal-ai/flux-pro/kontext", note, "0.040", od],
                   input=json.dumps(p), text=True, capture_output=True)
print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
