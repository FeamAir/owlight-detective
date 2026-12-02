#!/usr/bin/env python3
"""Brief 38 / pilot 02c: relight the figures of a painted viewpoint with IC-Light v2 (fal-ai/iclight-v2, $0.1/Mp,
commercial use through fal) before tools/sprite_match.py.

For each sprite of the viewpoint: the raw render (art_src/painted/masks/<sprite>.raw.png) and its silhouette (.S.png)
are placed on a square canvas over the painted panorama crop around the figure (the light context), IC-Light
re-renders the figure with a lighting prompt that describes the painting at that spot; only the figure (silhouette)
is taken back, its colours pulled to the original's per channel (identity and costume colours kept, light and shading
from IC-Light), the face region blended back from the original detail. Result: <sprite>.relit.png next to the raw
one; sprite_match.py uses it when present.

  FAL_CLIENT=/path/fal_logger.py python3 game/tools/figure_relight.py VP-ALLEY-1 [sprite …]
Prompts and light directions: art_src/painted/<VP>_relight.json {"<sprite>": {"prompt": …, "latent": "Left|Right|Top|None"}}.
"""
from __future__ import annotations

import base64
import io
import json
import os
import subprocess
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image
from scipy import ndimage

GAME = Path(__file__).resolve().parent.parent
PAINTED = GAME / "art_src" / "painted"
FAL = os.environ.get("FAL_CLIENT", "")
SIDE = 1024


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def main() -> int:
    vp = sys.argv[1]
    only = set(sys.argv[2:])
    # one look per character for every viewpoint (face identity): fixed seed + fixed subject text from
    # art_src/painted/characters_relight.json; the spot only says how the light falls there
    allc = json.loads((PAINTED / "characters_relight.json").read_text(encoding="utf-8"))
    cfg = {}
    for sp_name, spot in allc["spots"].items():
        if not sp_name.endswith("@" + vp):
            continue
        ch = allc["characters"][spot["character"]]
        cfg[sp_name] = {**allc.get("defaults", {}), **ch, **spot,
                        "prompt": f"{ch['subject']}, {spot['light']}, photorealistic, natural shadows"}
    vps = yaml.safe_load((GAME / "data" / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
    pano_name = next(v["panorama"] for v in vps if v["id"] == vp)
    pano = Image.open(PAINTED / f"{pano_name}.jpg").convert("RGB")
    PW, PH = pano.size
    sprites = yaml.safe_load((GAME / "data" / "world" / "people_sprites.yaml").read_text(encoding="utf-8"))["sprites"]
    for s in sprites:
        name = s["image"]
        if s["vp"] != vp or name not in cfg or (only and name not in only):
            continue
        c = cfg[name]
        raw = Image.open(PAINTED / "masks" / f"{name}.raw.png").convert("RGBA")
        sil = Image.open(PAINTED / "masks" / f"{name}.S.png").convert("L").resize(raw.size)
        w, h = raw.size
        k = (SIDE * 0.86) / max(w, h)
        fw, fh = int(w * k), int(h * k)
        ox, oy = (SIDE - fw) // 2, SIDE - fh - int(SIDE * 0.04)
        # the painting around the figure, scaled to the same degrees-per-pixel, as the backdrop
        deg_pp = s["height_deg"] / h / k
        span = SIDE * deg_pp
        cy = s["pitch"] + (oy + fh / 2 - SIDE / 2) * deg_pp
        x0 = ((0.5 + (s["yaw"] - span / 2) / 360.0) % 1.0) * PW
        y0 = (0.5 - (cy + span / 2) / 180.0) * PH
        sz = span / 360.0 * PW
        strip = Image.new("RGB", (int(sz) + 2, int(sz) + 2))
        strip.paste(pano.crop((int(x0), int(y0), int(x0 + sz) + 2, int(y0 + sz) + 2)), (0, 0))
        bg = strip.resize((SIDE, SIDE), Image.LANCZOS)
        fig = raw.resize((fw, fh), Image.LANCZOS)
        m = sil.resize((fw, fh), Image.LANCZOS).point(lambda v: 255 if v > 127 else 0)
        canvas = bg.copy()
        canvas.paste(fig.convert("RGB"), (ox, oy), m)
        mask = Image.new("L", (SIDE, SIDE), 0)
        mask.paste(m, (ox, oy))
        payload = {"prompt": c["prompt"], "image_url": _uri(canvas), "mask_image_url": _uri(mask),
                   "image_size": {"width": SIDE, "height": SIDE}, "num_inference_steps": 28, "seed": c.get("seed", 7),
                   "initial_latent": c.get("latent", "None"), "guidance_scale": c.get("guidance", 5.0),
                   "lowres_denoise": c.get("denoise", 0.9), "output_format": "png", "enable_safety_checker": True}
        out_dir = PAINTED / "masks" / f"{name}.iclight"
        r = subprocess.run([sys.executable, FAL, "fal-ai/iclight-v2", f"{vp} {name}: перелит IC-Light v2 (1 Мп)", "0.105",
                            str(out_dir)], input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
        res = next(iter(sorted(out_dir.glob("0*.png"))), None) or next(iter(sorted(out_dir.glob("0*.jp*g"))), None)
        if res is None:
            continue
        canvas.save(out_dir / "input.png")
        L0 = None
        lit = Image.open(res).convert("RGB").resize((SIDE, SIDE)).crop((ox, oy, ox + fw, oy + fh)).resize((w, h), Image.LANCZOS)
        L = np.asarray(lit, np.float32)
        O = np.asarray(raw.convert("RGB"), np.float32)
        S = np.asarray(sil, np.float32) / 255.0 > 0.5
        if c.get("mode", "direct") == "direct":
            # low denoise keeps the pose and costume exactly: take IC-Light's figure as it is (matte cloth, a real face)
            out = np.asarray(raw, np.float32).copy()
            fk = float(c.get("face_keep", 0.0))
            if fk > 0:                     # the face drifts between viewpoints: part of it back from the 3D render
                rows = np.where(S.any(1))[0]
                head = np.zeros(S.shape, np.float32)
                head[: rows.min() + int((rows.max() - rows.min()) * 0.13) + 1] = 1.0
                head = ndimage.gaussian_filter(head, 3) * S
                Lm, Om = L.reshape(-1, 3)[S.ravel()].mean(0), O.reshape(-1, 3)[S.ravel()].mean(0)
                L = L * (1 - fk * head[..., None]) + (O * (Lm / np.maximum(Om, 1))) * fk * head[..., None]
            out[..., :3] = np.where(S[..., None], L, out[..., :3])
            Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA").save(PAINTED / "masks" / f"{name}.relit.png")
            print(f"relit {name}: IC-Light figure taken directly")
            continue
        # colours: IC-Light's shading, the original's colours (per-channel mean/std inside the figure → no new costume)
        sm = ndimage.gaussian_filter
        Lb = np.stack([sm(L[..., i], 6) for i in range(3)], -1)
        Ob = np.stack([sm(O[..., i], 6) for i in range(3)], -1)
        shade = Lb.mean(-1, keepdims=True) / np.maximum(Ob.mean(-1, keepdims=True), 8.0)      # the new light, coarse
        tint = (Lb / np.maximum(Lb.mean(-1, keepdims=True), 1)) / np.maximum(Ob / np.maximum(Ob.mean(-1, keepdims=True), 1), 0.2)
        tint = np.clip(tint, 0.85, 1.18)
        new = O * np.clip(shade, 0.25, 2.2) * tint
        # fine detail from the original (faces stay the same person)
        new = new + (O - Ob) * (np.clip(shade, 0.4, 1.4) - 1.0) * 0.0
        out = np.asarray(raw, np.float32).copy()
        out[..., :3] = np.where(S[..., None], np.clip(new, 0, 255), out[..., :3])
        Image.fromarray(out.astype(np.uint8), "RGBA").save(PAINTED / "masks" / f"{name}.relit.png")
        print(f"relit {name}: light gain {float(np.median(shade[S])):.2f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
