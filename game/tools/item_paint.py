#!/usr/bin/env python3
"""Zone 1 art round 3 (owner notes art v1 п. 7): item pictures in the realistic style of the painted world.

  python3 game/tools/item_paint.py RENDER_DIR [asset …]

RENDER_DIR holds the 512 px renders of art_src/render_icons.gd (transparent). Each render is laid on a flat grey
backdrop and made photographic by FLUX Kontext [pro] (same object, angle and framing), the backdrop is cut away by
BiRefNet v2 (fal), and the result is kept at full size in art_src/painted/items/<asset>.png. tools/icon_finish.py
(called by render_icons.sh) takes a painted picture there instead of the render: soft shadow, no ink outline,
256×256 → assets/items/<asset>.png (bag, reward, inspect, notebook).
Only zone 1 items are described here; prompts never name the project or the characters. fal requests go through
env FAL_CLIENT (logged in docs/art/zone1-paint-log.md).
"""
from __future__ import annotations

import base64
import io
import json
import os
import subprocess
import sys
from pathlib import Path

from PIL import Image

FAL = os.environ.get("FAL_CLIENT", "")
GAME = Path(__file__).resolve().parent.parent
OUT = GAME / "art_src" / "painted" / "items"

COMMON = ("Turn this simple 3D render into a photorealistic studio photograph of the same object: keep exactly the "
          "same object, shape, proportions, viewing angle, position and framing. Real materials with fine wear, "
          "scratches and texture, warm soft light from the top left, a soft natural shadow. The background is a plain "
          "flat medium grey studio backdrop, evenly lit, no gradient. Sharp focus, no text, no letters, no logos. ")
ITEMS = {
    "item_owl": "The object: a small old clockwork toy owl about nine centimetres tall, cast and polished brass worn "
                "to a warm glow with scratches and a rubbed edge, two big round dark glass eyes with an amber glint, "
                "small feather ear tufts, folded wings engraved with feathers, sitting on a round dark wooden base, a "
                "small brass butterfly winding key on its back.",
    "doc_ticket": "The object: an old 1930s railway ticket — one thin flat card of cream cardboard lying flat, slightly "
                  "worn and bent corners, faded printed ink on its surface: a row of dark printed bars and three small "
                  "printed dots exactly where the render has the dark shapes, flat ink, not raised objects (no legible "
                  "letters), a small punched hole, a fine printed border line.",
    "item_glasses": "The object: old round reading glasses with a thin dark bronze metal frame and clear lenses with "
                    "soft reflections, thin curved temples.",
    "item_study_key": "The object: an old brass door key about ten centimetres long, a round ring bow, a plain "
                      "shank and a notched bit, worn polished brass with darker patina in the recesses.",
}


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def _call(model: str, payload: dict, what: str, est: str, out: Path) -> None:
    if (out / "00.png").exists():
        return
    r = subprocess.run([sys.executable, FAL, model, what, est, str(out)], input=json.dumps(payload), text=True,
                       capture_output=True)
    print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])


def paint(rd: Path, asset: str) -> None:
    rgba = Image.open(rd / f"{asset}.png").convert("RGBA")
    flat = Image.new("RGBA", rgba.size, (128, 128, 128, 255))
    flat.alpha_composite(rgba)
    flat = flat.convert("RGB").resize((1024, 1024), Image.LANCZOS)
    gd = rd / f"gen_{asset}"
    _call("fal-ai/flux-pro/kontext", {"image_url": _uri(flat), "prompt": COMMON + ITEMS[asset], "guidance_scale": 3.5,
                                      "num_images": 1, "output_format": "png", "seed": 31},
          f"предмет {asset}: рендер → фото (Kontext)", "0.04", gd)
    photo = Image.open(gd / "00.png").convert("RGB").resize((1024, 1024), Image.LANCZOS)
    md = rd / f"matte_{asset}"
    _call("fal-ai/birefnet/v2", {"image_url": _uri(photo), "operating_resolution": "1024x1024", "output_format": "png",
                                 "refine_foreground": True}, f"предмет {asset}: вырезать фон (BiRefNet)", "0.002", md)
    res = Image.open(md / "00.png").convert("RGBA").resize((1024, 1024), Image.LANCZOS)
    OUT.mkdir(parents=True, exist_ok=True)
    res.save(OUT / f"{asset}.png", optimize=True)
    print("painted item", OUT / f"{asset}.png")


def main() -> int:
    rd = Path(sys.argv[1])
    for a in (sys.argv[2:] or list(ITEMS)):
        paint(rd, a)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
