#!/usr/bin/env python3
"""Zone 1 art round 3 (owner notes art v1 п. 7): the PIER-01 search close-up painted, the puzzle objects kept exact.

  python3 game/tools/cu_paint.py pier BASE.png OUT.jpg

BASE.png — the whole close-up made photographic by one FLUX Kontext [pro] pass (the pier, the water, the light;
padded to 21:9 so it is never painted in halves). Kontext keeps the blockout's simple shapes of the small objects,
so each object (or group) is then repainted on its own crop with a precise prompt, and pasted back ONLY inside its
ID-pass mask (art_src/ids/cu_pier_scene_v14_id.png) grown by a few pixels with a soft edge: every outline stays
where the touch zones (layouts.yaml PZ-PIER-01, tools/cu_zones.py) and the thumbnails expect it.
Leaves: the star shapes of the blockout are repainted as real wet leaves in the same spots.
fal requests go through env FAL_CLIENT (logged in docs/art/zone1-paint-log.md).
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
IDS = GAME / "art_src" / "ids"

STYLE = ("Make this a real photograph, photorealistic: soft overcast morning light after a night of rain on a wooden "
         "lakeside pier. Keep the camera and every outline exactly as it is; change only the materials so they look "
         "real. No text. ")
# group → (ids whose masks take the repaint, crop box in fractions x0, y0, x1, y1, prompt)
PIER = {
    "coat": (["coat", "coat_hem", "hat"], (0.44, 0.30, 0.74, 0.80),
             "The pale blocky shapes are a real light sand-grey camel wool overcoat lying folded on the planks with "
             "soft folds, sleeves and buttons; its top is dry and matte. On it lies a real brown felt hat with a "
             "ribbon, dry. One corner of the coat's hem is turned back and shows a darker, damp, wet-looking lining "
             "(the dark grey part)."),
    "oilskin": (["oilskin"], (0.20, 0.00, 0.40, 0.62),
                "The yellow shape is a real yellow oilskin fisherman's raincoat hanging on a hook on the wooden wall, "
                "glossy, creased, covered in rain drops, water dripping from its hem."),
    "lamp_bucket": (["lamp_post", "bucket"], (0.32, 0.00, 0.50, 0.28),
                    "A real old black iron storm lantern with glass panes on a short wooden post; a real dented "
                    "galvanised metal bucket filled to the brim with clear rainwater."),
    "souwester": (["sou_wester"], (0.62, 0.02, 0.76, 0.26),
                  "The yellow shape on the wooden post is a real yellow oilskin sou'wester rain hat, glossy and wet, "
                  "hanging on top of the mooring post."),
    "puddle_l": (["puddle"], (0.26, 0.40, 0.44, 0.72), ""),
    "puddle_r": (["puddle"], (0.66, 0.50, 0.87, 0.84), ""),
    "leaves": (["leaves"], (0.0, 0.0, 1.0, 1.0),
               "Every star-shaped flat thing on the planks is a real fallen autumn leaf (maple and oak), wet and "
               "glossy, yellow, orange and red, lying flat on the boards in the same spot and size."),
}


# groups painted by masked FLUX inpainting instead of Kontext (Kontext keeps their blocky shapes): prompt, strength
INPAINT = {
    "coat": ("photograph, photorealistic, overcast soft light: a real light sand-grey camel-hair wool overcoat lying "
             "loosely folded on wet wooden pier planks, soft natural folds, a collar, a sleeve and horn buttons, the "
             "top of the coat dry and matte; a real brown felt fedora hat with a dark ribbon lying on the coat; at the "
             "lower right one corner of the hem is turned back showing the dark grey damp wet lining", 0.82),
    "souwester": ("photograph, photorealistic: a real yellow oilskin sou'wester rain hat, glossy and wet with drops, "
                  "hanging on top of a wooden mooring post by a lake", 0.8),
    "puddle_l": ("photograph, photorealistic: shallow puddles of rainwater on wet wooden pier planks, reflecting the "
               "grey sky, natural soft irregular edges", 0.75),
}
INPAINT["puddle_r"] = INPAINT["puddle_l"]


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def _kontext(im: Image.Image, prompt: str, what: str, out: Path, seed: int = 43) -> Image.Image:
    if not (out / "00.png").exists():
        payload = {"image_url": _uri(im), "prompt": prompt, "guidance_scale": 3.5, "num_images": 1,
                   "output_format": "png", "seed": seed}
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext", what, "0.04", str(out)],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    return Image.open(out / "00.png").convert("RGB").resize(im.size, Image.LANCZOS)


def _inpaint(im: Image.Image, mask: np.ndarray, prompt: str, strength: float, what: str, out: Path,
             seed: int = 47) -> Image.Image:
    """flux-general inpainting inside mask at 2× (the crop's colours kept at `strength` < 1: light top, dark hem)."""
    w, h = im.size
    big = im.resize((w * 2 // 16 * 16, h * 2 // 16 * 16), Image.LANCZOS)
    mb = Image.fromarray((mask * 255).astype(np.uint8)).resize(big.size, Image.BILINEAR)
    if not (out / "00.png").exists():
        payload = {"prompt": prompt, "image_url": _uri(big), "mask_url": _uri(mb.convert("RGB")), "strength": strength,
                   "image_size": {"width": big.size[0], "height": big.size[1]}, "num_inference_steps": 32,
                   "guidance_scale": 3.5, "seed": seed, "num_images": 1, "enable_safety_checker": True,
                   "output_format": "png"}
        est = 0.075 * big.size[0] * big.size[1] / 1e6
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting", what, f"{est:.3f}", str(out)],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    return Image.open(out / "00.png").convert("RGB").resize((w, h), Image.LANCZOS)


def _masks(asset: str) -> dict:
    ids = json.loads((IDS / f"{asset}_id.json").read_text())["ids"]
    a = np.asarray(Image.open(IDS / f"{asset}_id.png").convert("RGB")).astype(np.int16)
    return {k: (np.abs(a - np.array(c)).sum(-1) < 12) for k, c in ids.items()}


def pier(base: Path, outp: Path, work: Path) -> None:
    m = _masks("cu_pier_scene_v14")
    H, W = next(iter(m.values())).shape
    src = Image.open(base).convert("RGB")
    if src.size != (W, H):                          # the 21:9 Kontext frame → crop the padding, back to 2400×825
        sw, sh = src.size
        ph = sh * H / (W * 9 / 21)
        top = (sh - ph) / 2
        src = src.crop((0, round(top), sw, round(top + ph))).resize((W, H), Image.LANCZOS)
    img = np.asarray(src, np.float32).copy()
    work.mkdir(parents=True, exist_ok=True)
    for name, (ids, box, prompt) in PIER.items():
        x0, y0, x1, y1 = int(box[0] * W), int(box[1] * H), int(box[2] * W), int(box[3] * H)
        crop = Image.fromarray(np.clip(img[y0:y1, x0:x1], 0, 255).astype(np.uint8))
        mask = np.zeros((H, W), bool)
        for i in ids:
            mask |= m[i]
        if name in INPAINT:
            im_mask = ndimage.binary_dilation(mask, iterations=4)[y0:y1, x0:x1]
            res = np.asarray(_inpaint(crop, im_mask, INPAINT[name][0], INPAINT[name][1],
                                      f"cu_pier_scene_v14: предмет «{name}» (раунд 3, дорисовка маской)",
                                      work / f"i_{name}"), np.float32)
        else:
            res = np.asarray(_kontext(crop, STYLE + prompt, f"cu_pier_scene_v14: предмет «{name}» (раунд 3)",
                                      work / f"k_{name}"), np.float32)
        grow = 3 if name == "leaves" else 5
        mm = ndimage.binary_dilation(mask, iterations=grow)[y0:y1, x0:x1].astype(np.float32)
        mm = ndimage.gaussian_filter(mm, 1.6)
        # colour of the repaint to the surroundings it sits in (a ring around the mask, both images)
        ring = (ndimage.binary_dilation(mm > 0.05, iterations=14) & ~(mm > 0.05))
        if ring.sum() > 200:
            res = res - res[ring].mean(0) + img[y0:y1, x0:x1][ring].mean(0)
        img[y0:y1, x0:x1] = img[y0:y1, x0:x1] * (1 - mm[..., None]) + res * mm[..., None]
        print("pasted", name, int(mask.sum()), "px")
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(outp, quality=92)
    print("wrote", outp)


def main() -> int:
    if sys.argv[1] == "pier":
        pier(Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[3]).with_suffix(".work"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
