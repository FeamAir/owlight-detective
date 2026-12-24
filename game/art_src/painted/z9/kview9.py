#!/usr/bin/env python3
"""Zone 9 panoramas (first artist; copy of z8/kview8.py): material pass with Kontext on player views, composited back.
  kview5.py run  BASE.png OUTDIR "NOTE" PROMPT_FILE VIEWS   — cut the views of BASE and send each to Kontext
  kview5.py comp BASE.png OUTDIR OUT.png VIEWS [PROTECT.npy]  — fit each answer back (global scale/shift fit + local
            flow), keep the base's low frequencies (light and tone stay the base's, so the views agree), feathered
            windows by distance to the view centre; PROTECT (bool, base size) = pixels never written (puzzle supports).
EXCL (env, JSON {view tag: [[x0,y0,x1,y1],…]}): rectangles of an answer that are not written back.
VIEWS: "yaw:pitch:fov,yaw:pitch:fov,…". Views are 1024², the prompt file may hold lines «up: …» / «down: …» for views
with pitch > 30 / < -30 (else the first line)."""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parents[0] / "r10")); sys.path.insert(0, str(HERE.parents[0] / "z5p")); sys.path.insert(0, str(HERE.parents[0] / "r8"))
import vlib  # noqa: E402
S = 1024
# EXCL='{"180_0_90": [[x0,y0,x1,y1]]}' (view px): parts of an answer never written back
EXCL = json.loads(os.environ.get("EXCL", "{}"))
# GATE (env, float): an answer pixel is not written where it differs from the blockout at a middle scale by more than
#   GATE (relative luminance or hue) — the things Kontext invents (an extra lantern, a draped chair on a bare wall)
GATE = float(os.environ.get("GATE", "0"))


def views(spec):
    return [tuple(float(x) for x in v.split(":")) for v in spec.split(",") if v]


def tag(v):
    return f"{v[0]:g}_{v[1]:g}_{v[2]:g}".replace("-", "m")


def run(base, od, note, pfile, spec):
    from seqpaint2 import uri
    lines = Path(pfile).read_text().strip().split("\n")
    pr = {"band": lines[0]}
    for l in lines[1:]:
        k, _, t = l.partition(":")
        pr[k.strip()] = t.strip()
    can = vlib.load(base)
    od = Path(od); od.mkdir(parents=True, exist_ok=True)

    def one(v):
        d = od / f"K_{tag(v)}"
        vv = vlib.view(can, v[0], v[1], v[2], S, S)
        Image.fromarray(np.clip(vv, 0, 255).astype(np.uint8)).save(od / f"V_{tag(v)}.png")
        p = pr.get("up") if v[1] > 30 and "up" in pr else pr.get("down") if v[1] < -30 and "down" in pr else pr["band"]
        payload = {"prompt": p, "image_url": uri(Image.fromarray(np.clip(vv, 0, 255).astype(np.uint8))), "seed": int(os.environ.get("KSEED", 7300)) + int(v[0]) + int(v[1]),
                   "guidance_scale": 3.5, "num_images": 1, "output_format": "png", "safety_tolerance": "2", "aspect_ratio": "1:1"}
        r = subprocess.run([sys.executable, str(HERE / "fal_z9.py"), "fal-ai/flux-pro/kontext", f"{note} вид {tag(v)}", "0.040", str(d)],
                           input=json.dumps(payload), text=True, capture_output=True)
        return tag(v), r.stdout.strip()[-120:]
    with ThreadPoolExecutor(6) as ex:
        for t, msg in ex.map(one, views(spec)):
            print(t, msg, flush=True)


def comp(base_p, od, outp, spec, prot_p=None):
    import al, flow
    base = vlib.load(base_p); H, W = base.shape[:2]
    prot = np.load(prot_p) if prot_p else np.zeros((H, W), bool)
    if prot.shape != (H, W):
        prot = np.asarray(Image.fromarray(prot.astype(np.uint8) * 255).resize((W, H), Image.NEAREST)) > 127
    num = np.zeros_like(base); den = np.zeros((H, W), np.float32); one = np.zeros((H, W, 1), np.float32)
    od = Path(od)
    for v in views(spec):
        src = od / f"K_{tag(v)}" / "00.png"
        if not src.exists():
            print("missing", src); continue
        vv = vlib.view(base, v[0], v[1], v[2], S, S)
        E = Image.open(src).convert("RGB").resize((S, S), Image.LANCZOS)
        b = al.fit(vv, E, 0.9, 1.12)
        if abs(b[1] - 1) > 0.08 or abs(b[2]) > 60 or abs(b[3]) > 60:
            b = (0, 1.0, 0.0, 0.0)
        e, valid = al.place(vv, E, *b[1:])
        e2, mx, my = flow.refine(vv, e, valid)
        lo = lambda a, s: np.stack([nd.gaussian_filter(a[..., k], s) for k in range(3)], -1)
        gk = lo(vv, 24) / np.maximum(lo(e2, 24), 1)
        e2 = e2 * np.clip(gk, 0.5, 2.0)
        yy, xx = np.mgrid[0:S, 0:S] / S
        rr = np.maximum(np.abs(xx - 0.5), np.abs(yy - 0.5))
        c = (np.clip((0.5 - rr) / 0.14, 0, 1) ** 2 * nd.binary_erosion(valid, iterations=8)).astype(np.float32)
        ex = np.zeros((S, S), np.float32)
        for x0, y0, x1, y1 in EXCL.get(tag(v), []):          # invented things in this answer (a lamp, an open window)
            ex[y0:y1, x0:x1] = 1
        c *= 1 - np.clip(nd.gaussian_filter(ex, 12) * 2, 0, 1)
        if GATE > 0:
            a6, b6 = lo(vv, 7), lo(e2, 7)
            la, lb = a6.mean(-1) + 8, b6.mean(-1) + 8
            dl = np.abs(np.log(lb / la))
            dh = np.abs(b6 / lb[..., None] - a6 / la[..., None]).sum(-1)
            bad = np.maximum(dl, dh * 1.5) > GATE
            bad = nd.binary_dilation(nd.binary_opening(bad, iterations=2), iterations=10)
            c *= 1 - nd.gaussian_filter(bad.astype(np.float32), 6)
            print(tag(v), "gate %.1f%%" % (100 * bad.mean()))
        num += vlib.back(np.zeros_like(base), e2, c, v[0], v[1], v[2], S, S, feather=0)
        den += vlib.back(one, np.ones((S, S, 1), np.float32), c, v[0], v[1], v[2], S, S, feather=0)[..., 0]
        print(tag(v), "fit s %.2f dx %.0f dy %.0f, local %.1f/%.1f px" % (b[1], b[2], b[3], mx, my), flush=True)
    K = np.where((den > 1e-6)[..., None], num / np.maximum(den, 1e-6)[..., None], base)
    cov = np.clip(den * 4, 0, 1)
    pm = nd.gaussian_filter(nd.binary_dilation(prot, iterations=3).astype(np.float32), 2.0)
    m = (cov * (1 - pm))[..., None]
    vlib.save(base * (1 - m) + K * m, outp)
    print("ok", outp)


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(*sys.argv[2:7])
    else:
        comp(*sys.argv[2:6], *(sys.argv[6:7] or [None]))
