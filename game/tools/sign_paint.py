#!/usr/bin/env python3
"""Zone 1 art round 3 (owner notes art v1 п. 3, decision 41): the puzzle signs as painted carvings, not vector shapes.

  python3 game/tools/sign_paint.py WORK_DIR [sign …]

For each sign (owl, key, gear, moon, lantern) and relief style (values `medallions`: prominent — easy/normal, deeper
and crisper; standard — hard, shallow and weathered) the engine's own sign shape (scripts/ui/sign_draw.gd glyph,
same proportions) is shaded as a raised relief on a flat sandstone patch, and FLUX Kontext [pro] repaints it as a real
photographed stone carving — same shape, size and place. The photo is turned into a LIGHT-CODE texture for
relief.gdshader: r = brightness factor × 0.5 (photo luminance over the flat stone around it), g = warm light,
a = the sign's area (grown a little, soft edge). The texture covers the square c ± r of SignDraw.relief, so the
painted sign lands exactly where the vector one was, and it relights whatever stone or iron is under it (panorama,
close-up). Output: game/assets/signs/relief_<sign>_<style>.png (256×256 RGBA).
Prompts never name the project or the characters. fal requests go through env FAL_CLIENT (logged).
"""
from __future__ import annotations

import base64
import io
import json
import math
import os
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

FAL = os.environ.get("FAL_CLIENT", "")
GAME = Path(__file__).resolve().parent.parent
OUT = GAME / "assets" / "signs"
N = 1024                      # working size: the square c ± r
SIGNS = ["owl", "key", "gear", "moon", "lantern"]
STYLES = {
    "prominent": ("a deep, crisp, sharply cut relief with clean edges and strong clear shadows, well preserved",
                  0.085),
    "standard": ("a shallow, old, weathered relief, its edges softened and worn by a century of rain, a little "
                 "lichen in the recesses, still clearly readable", 0.06),
}
WHAT = {"owl": "a sitting owl seen from the front with two ear tufts, two round eyes and a small beak",
        "key": "an old key lying horizontally: a round ring bow on the left, a straight shank, two short teeth "
               "pointing down at the right end",
        "gear": "a cog wheel with eight square teeth and a round hole in the middle",
        "moon": "a crescent moon opening to the upper right",
        "lantern": "a square hanging lantern with a glass window, a short stem and a small ring on top"}
PROMPT = ("Make this a real close-up photograph of a symbol carved in relief in an old pale sandstone block: {what}. "
          "It is {style}. Keep exactly the same single symbol with the same outline, size, proportions and position; "
          "the symbol is raised from the flat stone. The flat stone around it stays plain, even and the same colour, "
          "evenly lit, no frame, no border, no extra ornaments, no text, no letters. Soft daylight from the top left.")


def _uri(im: Image.Image) -> str:
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def glyph_masks(sign: str, c=(N / 2, N / 2), r=N / 2, s=4):
    """(ink, cut) masks of SignDraw.glyph at c, r, drawn at s× and reduced (antialiased)."""
    W = N * s
    ink = Image.new("L", (W, W))
    cut = Image.new("L", (W, W))
    di, dc = ImageDraw.Draw(ink), ImageDraw.Draw(cut)
    cx, cy, R = c[0] * s, c[1] * s, r * s
    w = max(2.0, R * 0.12)

    def disc(d, x, y, rr, f=255):
        d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=f)

    def line(d, a, b, width):
        d.line([a, b], fill=255, width=int(width))
        disc(d, a[0], a[1], width / 2)
        disc(d, b[0], b[1], width / 2)

    if sign == "moon":
        disc(di, cx, cy, R * 0.62)                    # disc minus disc (= SignDraw.crescent)
        disc(dc, cx + R * 0.3, cy - R * 0.12, R * 0.52)
    elif sign == "owl":
        body = [(cx + math.cos(2 * math.pi * i / 64) * R * 0.48, cy + R * 0.08 + math.sin(2 * math.pi * i / 64) * R * 0.64)
                for i in range(64)]
        di.polygon(body, fill=255)
        for sg in (-1, 1):
            di.polygon([(cx + sg * R * 0.12, cy - R * 0.45), (cx + sg * R * 0.42, cy - R * 0.78),
                        (cx + sg * R * 0.44, cy - R * 0.3)], fill=255)
            disc(dc, cx + sg * R * 0.2, cy - R * 0.12, R * 0.15)
        dc.polygon([(cx - R * 0.08, cy + R * 0.12), (cx + R * 0.08, cy + R * 0.12), (cx, cy + R * 0.3)], fill=255)
    elif sign == "gear":
        pts = []
        for i in range(16):
            a = 2 * math.pi * i / 16
            rr = R * (0.68 if i % 2 == 0 else 0.5)
            pts.append((cx + math.cos(a - 0.15) * rr, cy + math.sin(a - 0.15) * rr))
            pts.append((cx + math.cos(a + 0.15) * rr, cy + math.sin(a + 0.15) * rr))
        di.polygon(pts, fill=255)
        disc(dc, cx, cy, R * 0.2)
    elif sign == "key":
        bx, rr, lw = cx - R * 0.35, R * 0.25, w * 1.4
        di.ellipse((bx - rr - lw / 2, cy - rr - lw / 2, bx + rr + lw / 2, cy + rr + lw / 2), fill=255)
        di.ellipse((bx - rr + lw / 2, cy - rr + lw / 2, bx + rr - lw / 2, cy + rr - lw / 2), fill=0)
        line(di, (cx - R * 0.1, cy), (cx + R * 0.65, cy), lw)
        line(di, (cx + R * 0.45, cy), (cx + R * 0.45, cy + R * 0.3), lw)
        line(di, (cx + R * 0.62, cy), (cx + R * 0.62, cy + R * 0.25), lw)
    elif sign == "lantern":
        di.rectangle((cx - R * 0.32, cy - R * 0.42, cx + R * 0.32, cy + R * 0.42), fill=255)
        dc.rectangle((cx - R * 0.18, cy - R * 0.27, cx + R * 0.18, cy + R * 0.27), fill=255)
        line(di, (cx, cy - R * 0.42), (cx, cy - R * 0.64), w)
        di.ellipse((cx - R * 0.09 - w * 0.4, cy - R * 0.7 - R * 0.09 - w * 0.4, cx + R * 0.09 + w * 0.4,
                    cy - R * 0.7 + R * 0.09 + w * 0.4), fill=255)
        di.ellipse((cx - R * 0.09 + w * 0.4, cy - R * 0.7 - R * 0.09 + w * 0.4, cx + R * 0.09 - w * 0.4,
                    cy - R * 0.7 + R * 0.09 - w * 0.4), fill=0)
    a = np.asarray(ink.resize((N, N), Image.LANCZOS), np.float32) / 255
    b = np.asarray(cut.resize((N, N), Image.LANCZOS), np.float32) / 255
    return np.clip(a - b, 0, 1)


def shaded(face: np.ndarray, depth: float) -> Image.Image:
    """The vector relief (shadow → light → face, relief.gdshader codes) on a flat sandstone patch."""
    rng = np.random.default_rng(5)
    stone = np.array([0.62, 0.58, 0.50], np.float32)
    grain = ndimage.gaussian_filter(rng.normal(0, 1, (N, N)), 2.0)[..., None] * 0.08
    base = stone * (1 + grain)
    d = depth * N / 2
    sh = ndimage.shift(face, (d, d), order=1)
    lt = ndimage.shift(face, (-d * 0.7, -d * 0.7), order=1)
    mul = np.ones((N, N), np.float32)
    mul = mul * (1 - sh) + 0.4 * sh
    mul = mul * (1 - lt) + 1.6 * lt
    mul = mul * (1 - face) + 1.18 * face
    img = np.clip(base * mul[..., None], 0, 1)
    return Image.fromarray((img * 255).astype(np.uint8))


def light_code(photo: Image.Image, face: np.ndarray, depth: float, size: int = 256) -> Image.Image:
    lum = np.asarray(photo.convert("RGB").resize((N, N), Image.LANCZOS), np.float32).mean(-1) + 1
    yy, xx = np.mgrid[0:N, 0:N]
    rad = np.hypot(xx - N / 2 + 0.5, yy - N / 2 + 0.5) / (N / 2)
    inner = rad < 0.86                       # Kontext may draw the stone block's own edges near the border: never used
    grow = int(depth * N / 2 * 2.2) + 8
    area = ndimage.binary_dilation(face > 0.3, iterations=grow)
    out = inner & ~ndimage.binary_dilation(area, iterations=24)
    # the flat stone's brightness under the sign: a plane fitted to the stone around it (the light's gradient)
    A = np.stack([np.ones(out.sum()), xx[out] / N, yy[out] / N], 1)
    k = np.linalg.lstsq(A, lum[out], rcond=None)[0]
    flat = k[0] + k[1] * xx / N + k[2] * yy / N
    mul = np.clip(lum / flat, 0, 2)
    # the carving as painted (it may reach a little past the vector shape: feet, wings) joins the sign's area
    carved = ndimage.binary_opening(np.abs(ndimage.gaussian_filter(mul, 3) - 1) > 0.12, iterations=3) & inner
    lab, _ = ndimage.label(carved | area)
    keep = np.isin(lab, np.unique(lab[area]))
    keep = ndimage.binary_fill_holes(ndimage.binary_dilation(keep, iterations=10)) & (rad < 0.95)
    warm = np.clip((mul - 1.05) * 0.35, 0, 0.22)   # lit edges catch real light (readable on dark iron too)
    alpha = ndimage.gaussian_filter(keep.astype(np.float32), 10) * np.clip((0.97 - rad) / 0.08, 0, 1)
    rgba = np.stack([mul * 0.5, warm, np.zeros_like(mul), alpha], -1)
    im = Image.fromarray((np.clip(rgba, 0, 1) * 255).astype(np.uint8), "RGBA")
    return im.resize((size, size), Image.LANCZOS)


def paint(work: Path, sign: str, style: str) -> None:
    desc, depth = STYLES[style]
    face = glyph_masks(sign)
    inp = shaded(face, depth)
    d = work / f"{sign}_{style}"
    d.mkdir(parents=True, exist_ok=True)
    inp.save(d / "input.png")
    if not (d / "00.png").exists():
        payload = {"image_url": _uri(inp), "prompt": PROMPT.format(what=WHAT[sign], style=desc), "guidance_scale": 3.5,
                   "num_images": 1, "output_format": "png", "seed": 11}
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext", f"знак «{sign}» резьбой в камне ({style})",
                            "0.04", str(d)], input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:])
    photo = Image.open(d / "00.png")
    OUT.mkdir(parents=True, exist_ok=True)
    light_code(photo, face, depth).save(OUT / f"relief_{sign}_{style}.png", optimize=True)
    print("sign", sign, style)


def main() -> int:
    work = Path(sys.argv[1])
    for s in (sys.argv[2:] or SIGNS):
        for st in STYLES:
            paint(work, s, st)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
