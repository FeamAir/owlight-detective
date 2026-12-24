#!/usr/bin/env python3
"""Zone 9 close-ups (second artist): the first artist's panorama method (z8/kview8.py) for one 1600x720 frame.
  kcu9.py run  BASE OUTDIR "NOTE" PROMPT_FILE X0S [SIDE]  — square windows (left edge x0, side SIDE=720 px, 0 = top)
                 of BASE upscaled to 1024, each to Kontext «materials only» (seed KSEED + x0)
  kcu9.py comp BASE OUTDIR OUT X0S [SIDE] [LF] [PROTECT.png] — every answer fit back: global scale/shift on edges
                 (0.6..1.3), then a smooth field of local shifts; LF (0..1) = how much of the base's low frequencies
                 (tone and light) the answer takes; windows feathered by distance to their centre; PROTECT (white =
                 base kept) for the exact puzzle marks."""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[0] / "z5p"))
S = 1024


def uri(im):
    import base64, io
    b = io.BytesIO(); im.save(b, "JPEG", quality=94)
    return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()


def win(base, x0, side):
    return base.crop((x0, 0, x0 + side, side)).resize((S, S), Image.LANCZOS)


def run(base_p, od, note, pfile, x0s, side=720):
    base = Image.open(base_p).convert("RGB"); side = int(side); p = Path(pfile).read_text().strip()
    od = Path(od); od.mkdir(parents=True, exist_ok=True)
    def one(x0):
        d = od / f"K_{x0}"
        if (d / "00.png").exists(): return x0, "have"
        v = win(base, x0, side); v.save(od / f"V_{x0}.png")
        pay = {"prompt": p, "image_url": uri(v), "seed": int(os.environ.get("KSEED", 900)) + x0, "guidance_scale": 3.5,
               "num_images": 1, "output_format": "png", "safety_tolerance": "2", "aspect_ratio": "1:1"}
        r = subprocess.run([sys.executable, str(HERE / "fal_z9b.py"), "fal-ai/flux-pro/kontext", f"{note} окно x0={x0}", "0.040", str(d)],
                           input=json.dumps(pay), text=True, capture_output=True)
        return x0, (r.stdout + r.stderr).strip()[-140:]
    with ThreadPoolExecutor(4) as ex:
        for x0, msg in ex.map(one, [int(x) for x in x0s.split(",")]):
            print(x0, msg, flush=True)


def comp(base_p, od, outp, x0s, side=720, lf=1.0, prot_p=None):
    import al, flow
    side = int(side); lf = float(lf)
    B = Image.open(base_p).convert("RGB"); base = np.asarray(B, np.float32); H, W = base.shape[:2]
    num = np.zeros_like(base); den = np.zeros((H, W), np.float32)
    lo = lambda a, s: np.stack([nd.gaussian_filter(a[..., k], s) for k in range(3)], -1)
    for x0 in [int(x) for x in x0s.split(",")]:
        src = Path(od) / f"K_{x0}" / "00.png"
        if not src.exists(): print("missing", src); continue
        vv = np.asarray(win(B, x0, side), np.float32)
        E = Image.open(src).convert("RGB").resize((S, S), Image.LANCZOS)
        b = al.fit(vv, E, 0.6, 1.3)
        e, valid = al.place(vv, E, *b[1:])
        e2, mx, my = flow.refine(vv, e, valid)
        g = lo(vv, 24) / np.maximum(lo(e2, 24), 1)
        e2 = e2 * np.clip(g, 0.4, 2.5) ** lf
        yy, xx = np.mgrid[0:S, 0:S] / S
        rr = np.maximum(np.abs(xx - 0.5), np.abs(yy - 0.5))
        c = (np.clip((0.5 - rr) / 0.14, 0, 1) ** 2 * nd.binary_erosion(valid, iterations=8)).astype(np.float32)
        if x0 == 0: c[:, :S // 2] = np.maximum(c[:, :S // 2], (np.clip((0.5 - np.abs(yy - 0.5)) / 0.14, 0, 1) ** 2 * valid)[:, :S // 2])
        if x0 + side >= W: c[:, S // 2:] = np.maximum(c[:, S // 2:], (np.clip((0.5 - np.abs(yy - 0.5)) / 0.14, 0, 1) ** 2 * valid)[:, S // 2:])
        es = np.asarray(Image.fromarray(np.clip(e2, 0, 255).astype(np.uint8)).resize((side, side), Image.LANCZOS), np.float32)
        cs = np.asarray(Image.fromarray(c).resize((side, side), Image.BILINEAR), np.float32)
        x1 = min(W, x0 + side); num[:side, x0:x1] += es[:, :x1 - x0] * cs[:, :x1 - x0, None]; den[:side, x0:x1] += cs[:, :x1 - x0]
        print(x0, "fit s %.2f dx %.0f dy %.0f, local %.1f/%.1f px" % (b[1], b[2], b[3], mx, my), flush=True)
    K = np.where((den > 1e-6)[..., None], num / np.maximum(den, 1e-6)[..., None], base)
    m = np.clip(den * 4, 0, 1)
    if prot_p:
        pm = np.asarray(Image.open(prot_p).convert("L").resize((W, H)), np.float32) / 255
        m = m * (1 - pm)
    Image.fromarray(np.clip(base * (1 - m[..., None]) + K * m[..., None], 0, 255).astype(np.uint8)).save(outp)
    print("ok", outp)


if __name__ == "__main__":
    (run if sys.argv[1] == "run" else comp)(*sys.argv[2:])
