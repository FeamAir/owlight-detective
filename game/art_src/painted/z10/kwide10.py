#!/usr/bin/env python3
"""Zone 10 (second artist): material pass on wide player views. The square 90° views of kview10 made Kontext
recompose the plain blockout (new vaults, doors, a zoom-out); a wide 21:9 view, like a close-up, keeps the frame.
  kwide10.py run  PANO OUTDIR NOTE PROMPT VIEWS        VIEWS "yaw:pitch:hfov,…" → OUTDIR/V_<tag>.png, K_<tag>/00.png
Seeds: KSEED env (default 10500) + yaw."""
import io, base64, json, os, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[0] / "r10"))
import vlib  # noqa: E402
PW, PH = 1680, 720


def tag(v):
    return f"{v[0]:g}_{v[1]:g}_{v[2]:g}".replace("-", "m")


def views(spec):
    return [tuple(float(x) for x in s.split(":")) for s in spec.split(",") if s]


if sys.argv[1] == "run":
    pano, od, note, prompt, spec = sys.argv[2:7]
    can = vlib.load(pano); od = Path(od); od.mkdir(parents=True, exist_ok=True)
    for v in views(spec):
        vv = np.clip(vlib.view(can, v[0], v[1], v[2], PW, PH), 0, 255).astype(np.uint8)
        Image.fromarray(vv).save(od / f"V_{tag(v)}.png")
        b = io.BytesIO(); Image.fromarray(vv).save(b, "JPEG", quality=94)
        p = {"prompt": prompt, "image_url": "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode(),
             "aspect_ratio": "21:9", "output_format": "png", "safety_tolerance": "2",
             "seed": int(os.environ.get("KSEED", 10500)) + int(v[0])}
        r = subprocess.run([sys.executable, str(HERE / "fal_z10.py"), "fal-ai/flux-pro/kontext", f"{note}: широкий вид {tag(v)}",
                            "0.04", str(od / f"K_{tag(v)}")], input=json.dumps(p), text=True, capture_output=True)
        print(tag(v), r.stdout.strip()[-110:], r.stderr.strip()[-200:], flush=True)
