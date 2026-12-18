#!/usr/bin/env python3
"""Zone 7, hard (QA zone 7 blockout r1 Б-1; slice-07-spec 6.1): Ida's gear inventory on her desk, as a layer.

The painted close-up assets/cu/cu_ida_desk.jpg is only read. On hard, from the entry of zone 7, a small stack of
index cards lies on the free corner of the desk right of the folder: the top card shows a gear drawn in ink and two
lines of figures (the cards of DOC-IDA-GEARCARDS — the tap `gearcards` opens them). Drawn here, nothing generated
by a model: card paper and ink in the colours of the catalogue cards of the same painting, the lamp's light from the
upper left, a soft shadow on the wood.

The layer is a «painted» patch layer (tools/render_patches.sh keeps it with its entry in patch_layers.yaml):
  art_src/painted/patches/ida_gearcards_at_cu_ida_desk.png   the layer (RGBA, the size of RECT)
  assets/patches/ida_gearcards_at_cu_ida_desk.png            the same bytes (what the game shows)
RECT (px of the 1600×720 frame) → patch_layers.yaml `rect`; TAP — the centre of the cards (hotspots.yaml gearcards).

  python3 game/tools/make_ida_gearcards.py            write the layer (both copies)
  python3 game/tools/make_ida_gearcards.py --check    exit 1 if the layer in the tree differs from a fresh build
"""
from __future__ import annotations

import io
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

GAME = Path(__file__).resolve().parent.parent
CU = GAME / "assets" / "cu" / "cu_ida_desk.jpg"
NAME = "ida_gearcards_at_cu_ida_desk"
OUTS = [GAME / "art_src" / "painted" / "patches" / f"{NAME}.png", GAME / "assets" / "patches" / f"{NAME}.png"]
RECT = (990, 270, 170, 120)            # x, y, w, h in px of the close-up (the free corner of the desk)
TAP = (0.657, 0.451, 0.070)            # x, y, size of the tap point (fractions) = hotspots.yaml gearcards
SS = 4                                 # supersampling
PAPER = (226, 210, 182)
INK = (58, 44, 36)
CARD = (84, 52)                        # px of one card (before the tilt)
TILT = 15.0                           # degrees: the cards lie along the front edge of the desk
SQUASH = 0.72                          # foreshortening of the desk top


def _card(top: bool, seed: int) -> Image.Image:
    w, h = CARD[0] * SS, CARD[1] * SS
    im = Image.new("RGBA", (w, h), PAPER + (255,))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w - 1, h - 1], outline=(170, 152, 124, 255), width=SS)
    d.line([4 * SS, 11 * SS, w - 4 * SS, 11 * SS], fill=(176, 92, 84, 255), width=SS)       # the red rule of a card
    rng = np.random.default_rng(seed)
    if top:
        cx, cy, r = 22 * SS, 34 * SS, 13 * SS                                             # a gear in ink
        teeth = 10
        pts = []
        for i in range(teeth * 2):
            a = math.pi * i / teeth
            rr = r if i % 2 == 0 else r * 0.78
            pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
        d.polygon(pts, outline=INK + (255,), width=int(1.6 * SS))
        d.ellipse([cx - r * 0.3, cy - r * 0.3, cx + r * 0.3, cy + r * 0.3], outline=INK + (255,), width=int(1.4 * SS))
        for k, y in enumerate((25, 38)):                                                  # two lines in pencil
            x = 42 * SS
            for j in range(3 + k):                                                        # handwriting, unreadable
                gw = int(rng.integers(8, 13)) * SS
                pts = [(x + gw * t / 6, (y + 3 * math.sin(t * 1.9 + j) * (0.6 + 0.4 * (t % 2))) * SS) for t in range(7)]
                d.line(pts, fill=INK + (225,), width=int(1.3 * SS), joint="curve")
                x += gw + 4 * SS
    else:
        for y in (20, 30, 40):
            d.line([6 * SS, y * SS, (CARD[0] - 10) * SS, y * SS], fill=(196, 182, 156, 255), width=SS)
    return im


def _place(canvas: Image.Image, card: Image.Image, at: tuple, angle: float) -> None:
    c = card.resize((card.width, int(card.height * SQUASH)), Image.LANCZOS).rotate(angle, Image.BICUBIC, expand=True)
    canvas.alpha_composite(c, (int(at[0] * SS - c.width / 2), int(at[1] * SS - c.height / 2)))


def build() -> bytes:
    x0, y0, w, h = RECT
    base = Image.open(CU).convert("RGB").crop((x0, y0, x0 + w, y0 + h))
    cards = Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))
    centre = (w * 0.36, h * 0.44)
    for i, (dx, dy, da) in enumerate(((5, 4, -7), (2, 2, 5), (-2, 1, -3))):             # the stack under the top card
        _place(cards, _card(False, i), (centre[0] + dx, centre[1] + dy), TILT + da)
    _place(cards, _card(True, 7), centre, TILT)
    cards = cards.resize((w, h), Image.LANCZOS)
    a = np.asarray(cards).astype(np.float32)
    alpha = a[..., 3:4] / 255.0
    # light: brighter toward the lamp (upper left), the paper a touch warmer than white in the lamp's light
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    light = (1.04 - 0.18 * (xx / w) - 0.10 * (yy / h))[..., None]
    rgb = a[..., :3] * light * np.array([1.0, 0.97, 0.9])
    # the shadow of the stack on the wood (down-right, away from the lamp)
    sh = Image.fromarray((alpha[..., 0] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3.0))
    sh = np.asarray(sh.transform(sh.size, Image.AFFINE, (1, 0, -4, 0, 1, -3))).astype(np.float32)[..., None] / 255.0
    wood = np.asarray(base).astype(np.float32)
    out = wood * (1 - 0.55 * sh)
    out = out * (1 - alpha) + rgb * alpha
    grain = np.random.default_rng(3).normal(0.0, 2.0, (h, w, 1)).astype(np.float32)
    out = np.clip(out + grain * alpha, 0, 255)
    # the layer: the cards and their shadow; the rest transparent
    lay_a = np.clip(np.maximum(alpha[..., 0], sh[..., 0] * 0.9) * 255, 0, 255)
    im = Image.fromarray(np.dstack([out, lay_a]).astype(np.uint8), "RGBA").filter(ImageFilter.SMOOTH)
    b = io.BytesIO()
    im.save(b, "PNG", optimize=True)
    return b.getvalue()


def main(argv: list) -> int:
    data = build()
    if "--check" in argv:
        bad = []
        for p in OUTS:
            if not p.exists():
                bad.append(f"{p.relative_to(GAME)} missing")
            elif np.abs(np.asarray(Image.open(p)).astype(np.int16)
                        - np.asarray(Image.open(io.BytesIO(data))).astype(np.int16)).max() > 2:
                bad.append(f"{p.relative_to(GAME)} differs")
        for b in bad:
            print("make_ida_gearcards:", b, "(python3 game/tools/make_ida_gearcards.py)")
        return 1 if bad else 0
    for p in OUTS:
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
        print("wrote", p.relative_to(GAME))
    x0, y0, w, h = RECT
    print(f"rect: [{x0 / 1600:.4f}, {y0 / 720:.4f}, {w / 1600:.4f}, {h / 720:.4f}]  px: [{w}, {h}]")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
