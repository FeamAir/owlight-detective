#!/usr/bin/env python3
"""Zone 10 (second artist; copy of z8/objfix8.py): paint one puzzle support from its blockout shape. The object's pixels are put back from the
blockout (exact place and shape), a close view is cut and sent to Kontext with a precise description, and only the
object's own mask (dilated a little) is written back — whatever Kontext adds around it is thrown away.
  objfix10.py run  PAINT BLK GEO.npz OUTDIR YAW PITCH FOV OBJS "PROMPT" [SEED]
  objfix10.py back PAINT GEO.npz OUTDIR YAW PITCH FOV OBJS OUT.png [DILATE_PX=3] [SRC=K/00.png]
OBJS: comma list of obj ids in GEO (o_<id>), or «rect:x0,y0,x1,y1» (pano px) for something without an id."""
import os
import json, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parents[0] / "r10")); sys.path.insert(0, str(HERE.parents[0] / "r8")); sys.path.insert(0, str(HERE.parents[0] / "z5p"))
import vlib  # noqa: E402
S = 1024


def omask(z, objs, H, W):
    m = np.zeros((H, W), bool)
    for o in objs.split(","):
        if o.startswith("rect:"):
            x0, y0, x1, y1 = map(int, o[5:].split(":"))
            m[y0:y1, x0:x1] = True
        else:
            a = z["o_" + o]
            if a.shape != (H, W):
                a = np.asarray(Image.fromarray(a.astype(np.uint8) * 255).resize((W, H), Image.NEAREST)) > 127
            m |= a
    return m


def main():
    mode = sys.argv[1]
    if mode == "run":
        paint, blk, geo, od, yaw, pitch, fov, objs, prompt = sys.argv[2:11]
        seed = int(sys.argv[11]) if len(sys.argv) > 11 else 5400
        A = vlib.load(paint); H, W = A.shape[:2]
        B = np.asarray(Image.open(blk).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
        z = np.load(geo); m = nd.binary_dilation(omask(z, objs, H, W), iterations=2)
        hyb = np.where(m[..., None], B, A)
        v = vlib.view(hyb, float(yaw), float(pitch), float(fov), S, S)
        od = Path(od); od.mkdir(parents=True, exist_ok=True)
        Image.fromarray(np.clip(v, 0, 255).astype(np.uint8)).save(od / "V.png")
        from seqpaint2 import uri
        payload = {"prompt": prompt, "image_url": uri(Image.open(od / "V.png")), "seed": seed, "guidance_scale": 3.5,
                   "num_images": 1, "output_format": "png", "safety_tolerance": "2", "aspect_ratio": "1:1"}
        r = subprocess.run([sys.executable, str(HERE / "fal_z10.py"), "fal-ai/flux-pro/kontext", f"предмет {od.name} (Kontext по каркасу)",
                            "0.040", str(od / "K")], input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-150:], r.stderr.strip()[-300:])
    else:
        import al
        paint, geo, od, yaw, pitch, fov, objs, outp = sys.argv[2:10]
        dil = int(sys.argv[10]) if len(sys.argv) > 10 else 3
        od = Path(od)
        src = sys.argv[11] if len(sys.argv) > 11 else str(od / "K" / "00.png")
        A = vlib.load(paint); H, W = A.shape[:2]
        z = np.load(geo); m = omask(z, objs, H, W)
        if dil:
            m = nd.binary_dilation(m, iterations=dil)
        yaw, pitch, fov = float(yaw), float(pitch), float(fov)
        v = np.asarray(Image.open(od / "V.png").convert("RGB"), np.float32)
        E = Image.open(src).convert("RGB").resize((S, S), Image.LANCZOS)
        lo, hi, lim = [float(x) for x in os.environ.get('FIT', '0.92,1.09,50').split(',')]
        b = al.fit(v, E, lo, hi) if 'FITM' not in os.environ else (0,)+tuple(float(x) for x in os.environ['FITM'].split(','))
        print('raw fit', b)
        if abs(b[2]) > lim or abs(b[3]) > lim:
            b = (0, 1.0, 0.0, 0.0)
        e, valid = al.place(v, E, *b[1:])
        mv = vlib.view(m[..., None].astype(np.float32) * 255, yaw, pitch, fov, S, S)[..., 0] / 255.0
        mv = nd.gaussian_filter(mv, 2.0) * valid
        o = vlib.back(A, e, mv, yaw, pitch, fov, S, S, feather=0)
        vlib.save(o, outp)
        print("fit s %.2f dx %.0f dy %.0f" % b[1:], "->", outp)


if __name__ == "__main__":
    main()
