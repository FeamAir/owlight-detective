#!/usr/bin/env python3
"""Zone 8 (first artist, QA r1 fixes): flux inpaint (+ canny of the crop) of one part of a layer frame, on a crop round it, pasted
back.  ci8.py BASE.png MASK.png X0,Y0,X1,Y1 OUTDIR OUT.png NOTE PROMPT [STRENGTH=0.9] [SEED=9730]
MASK: the part (white); BASE: the frame the part is painted into (the crop is sent, the answer replaces the mask)."""
import os, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
base, mk, box, od, out, note, prompt = sys.argv[1:8]
st = float(sys.argv[8]) if len(sys.argv) > 8 else 0.9; seed = sys.argv[9] if len(sys.argv) > 9 else "9730"
x0, y0, x1, y1 = map(int, box.split(","))
A = Image.open(base).convert("RGB"); M = Image.open(mk).convert("L")
od = Path(od); od.mkdir(parents=True, exist_ok=True)
A.crop((x0, y0, x1, y1)).save(od / "in.png"); M.crop((x0, y0, x1, y1)).save(od / "mask.png")
env = dict(os.environ, CANNY=os.environ.get("CANNY", "20,50"))
r = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "i2i8.py"), str(od / "in.png"), str(od / "K"), note, prompt,
                    str(st), "0.75", seed, str(od / "mask.png")], env=env, text=True, capture_output=True)
print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
K = np.asarray(Image.open(od / "K" / "00.png").convert("RGB").resize((x1 - x0, y1 - y0), Image.LANCZOS), np.float32)
a = np.asarray(A, np.float32).copy(); m = np.asarray(M.crop((x0, y0, x1, y1)), np.float32) / 255
m = nd.gaussian_filter(m, 0.8)[..., None]
a[y0:y1, x0:x1] = a[y0:y1, x0:x1] * (1 - m) + K * m
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(out)
