#!/usr/bin/env python3
"""Zone 1 art round 3 (owner notes art v1 п. 4, decision 39): dialog portraits from the renders of the 3D models.

  python3 game/tools/portrait_finish.py RENDER_DIR OUT_DIR [name …]

RENDER_DIR holds <name>_render.png from art_src/render_portraits.gd (transparent, bust, turned to the middle of the
screen). Each render is laid on a flat grey backdrop and made photographic by FLUX Kontext [pro] — same pose, same
clothes and colours as the model in the world; Clara gets her chosen face (candidate 06) as a second reference image
(kontext/multi). The grey backdrop is then cut away by BiRefNet v2 (fal segmentation, refined foreground), so the
result is a transparent PNG: OUT_DIR/<name>.png (game/assets/portraits/, DialogueBox.portrait_texture).
Prompts never name the project or the characters. fal requests go through env FAL_CLIENT (logged).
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
from PIL import Image
from scipy import ndimage

FAL = os.environ.get("FAL_CLIENT", "")
GAME = Path(__file__).resolve().parent.parent
BG = np.array([128, 128, 128], np.float32)
FACE_REF = GAME / "art_src/characters/clara/candidates/clara_cand_06_34.png"

COMMON = ("Turn this 3D render into a photorealistic cinematic portrait photograph of the same person, 1930s. Keep "
          "exactly the same pose, head turn, framing, crop, clothes, colours and hair as in the render. Real skin with "
          "fine pores and natural colour, real eyes with catchlights, real hair strands, real fabric with weave and "
          "folds. Warm low golden-hour sunlight from the front left, a soft warm rim light from behind, gentle "
          "shadows. The background is a plain flat solid medium grey studio backdrop, evenly lit, no gradient, no "
          "shadow on it. Sharp focus, no text, no frame. ")
PEOPLE = {
    "martha": "A sturdy housekeeper of about sixty with rosy cheeks, grey-white hair in a tight bun, strict face with "
              "warm wrinkles around the eyes, a knitted orange-ochre cardigan over a dark green dress and a white "
              "apron. She looks towards the right of the frame.",
    "veronica": "A tall composed woman of about forty, dark brown hair in waves to the chin under a burgundy beret, "
                "thin lips, a cool reserved expression, a belted crimson wool coat. She looks towards the right of "
                "the frame.",
    "felix": "A man of about thirty-five, dark hair combed back with a parting, a thin moustache, an obliging "
             "half-smile whose eyes do not smile, an impeccable grey three-piece suit, a white shirt and a dark tie. "
             "He looks towards the right of the frame.",
    "clara": "A woman of about thirty-four: the face from the second image — long oval face, high cheekbones, "
             "grey-green eyes, straight natural brows, faint freckles, a small mole on her left cheekbone under the "
             "outer corner of the eye, copper-auburn hair in a low knot with two loose strands at her right temple — "
             "under a dark green beret, a mustard-ochre double-breasted wool coat. Keep the pose, clothes and framing "
             "of the first image, give it the face of the second image. She looks towards the left of the frame.",
}


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def finish(rd: Path, od: Path, name: str, seed: int = 21) -> None:
    rgba = Image.open(rd / f"{name}_render.png").convert("RGBA")
    w, h = rgba.size
    flat = Image.new("RGBA", (w, h), tuple(int(c) for c in BG) + (255,))
    flat.alpha_composite(rgba)
    flat = flat.convert("RGB")
    gd = rd / f"gen_{name}"
    if not (gd / "00.png").exists():
        prompt = COMMON + PEOPLE[name]
        if name == "clara":
            face = Image.open(FACE_REF).convert("RGB")
            face.thumbnail((832, 1248))
            payload = {"image_urls": [_uri(flat), _uri(face)], "prompt": prompt, "guidance_scale": 3.5,
                       "num_images": 1, "output_format": "png", "seed": seed, "aspect_ratio": "3:4"}
            model = "fal-ai/flux-pro/kontext/multi"
        else:
            payload = {"image_url": _uri(flat), "prompt": prompt, "guidance_scale": 3.5, "num_images": 1,
                       "output_format": "png", "seed": seed}
            model = "fal-ai/flux-pro/kontext"
        r = subprocess.run([sys.executable, FAL, model, f"портрет для диалога: {name} (рендер модели → Kontext)",
                            "0.04", str(gd)], input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    out = Image.open(gd / "00.png").convert("RGB").resize((w, h), Image.LANCZOS)
    md = rd / f"matte_{name}"
    if not (md / "00.png").exists():                  # BiRefNet v2 (fal): the figure's matte, colours de-fringed
        payload = {"image_url": _uri(out), "operating_resolution": "1024x1024", "output_format": "png",
                   "refine_foreground": True}
        r = subprocess.run([sys.executable, FAL, "fal-ai/birefnet/v2", f"портрет {name}: вырезать фон (BiRefNet)",
                            "0.002", str(md)], input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    res = np.asarray(Image.open(md / "00.png").convert("RGBA").resize((w, h), Image.LANCZOS)).copy()
    # the bottom edge: the bust is cut by the frame — fade the last 4 % so it never ends in a hard line
    fade = np.clip((h - 1 - np.arange(h)) / (h * 0.04), 0, 1)
    res[..., 3] = (res[..., 3] * fade[:, None]).astype(np.uint8)
    od.mkdir(parents=True, exist_ok=True)
    Image.fromarray(res, "RGBA").save(od / f"{name}.png", optimize=True)
    print("portrait", od / f"{name}.png", res.shape)


def main() -> int:
    rd, od = Path(sys.argv[1]), Path(sys.argv[2])
    for n in (sys.argv[3:] or list(PEOPLE)):
        finish(rd, od, n)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
