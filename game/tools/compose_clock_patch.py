#!/usr/bin/env python3
"""The hall clock at a later hour over the PAINTED dial (QA zone 6 r1 М-7): a blockout clock patch (render_patches.sh)
covers the blockout's old hands with the blockout dial white — on the painted dial those covers read as a second pair
of white hands. The artist's clock_18 layer (art_src/painted/patches) covers the painted hands in the painted dial
colour; this takes those covers (the light pixels of clock_18, put into the frame of the new patch) and the new hands
(the dark pixels of the blockout render), the blockout's own light covers recoloured to the painted dial, and writes the
result as the painted version of the patch (render_patches.sh copies it instead of its render).

  python3 game/tools/compose_clock_patch.py clock_13     (needs assets/patches/clock_13_at_*.png rendered first)
"""
from __future__ import annotations

import sys
from pathlib import Path

import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
BASE = "clock_18"
LIGHT = 150          # luminance: a cover (dial colour) above, a hand below
RIM = 4              # px round clock_18's own hands: its light rim, not a cover


def _lum(px) -> float:
    return 0.299 * px[0] + 0.587 * px[1] + 0.114 * px[2]


def _offset(a: dict, b: dict) -> tuple[float, float]:
    """Pixels of frame b → frame a: (dx, dy) to add to b's coordinates (same scale)."""
    if "closeup" in a:
        sx = a["px"][0] / a["rect"][2]
        sy = a["px"][1] / a["rect"][3]
        return (b["rect"][0] - a["rect"][0]) * sx, (b["rect"][1] - a["rect"][1]) * sy
    ppd = a["px"][0] / a["width_deg"]
    top_a = a["pitch"] + a["height_deg"] / 2.0
    top_b = b["pitch"] + b["height_deg"] / 2.0
    left_a = a["yaw"] - a["width_deg"] / 2.0
    left_b = b["yaw"] - b["width_deg"] / 2.0
    return (left_b - left_a) * ppd, (top_a - top_b) * ppd


def compose(pid: str) -> list[str]:
    layers = yaml.safe_load((GAME / "data/world/patch_layers.yaml").read_text(encoding="utf-8"))["patches"]
    out = []
    for sh in layers[pid]["shown_in"]:
        key = "closeup" if "closeup" in sh else "vp"
        base = next(b for b in layers[BASE]["shown_in"] if b.get(key) == sh.get(key))
        new = Image.open(GAME / "assets/patches" / f"{sh['image']}.png").convert("RGBA")
        old = Image.open(GAME / "art_src/painted/patches" / f"{base['image']}.png").convert("RGBA")
        dx, dy = _offset(base, sh)
        covers = [old.getpixel((i, j)) for j in range(old.size[1]) for i in range(old.size[0])]
        covers = [px for px in covers if px[3] > 200 and _lum(px) > LIGHT]
        mean = tuple(int(sum(c[i] for c in covers) / max(len(covers), 1)) for i in range(3))
        res = Image.new("RGBA", new.size, (0, 0, 0, 0))
        rp, npx, op = res.load(), new.load(), old.load()
        # the light rim the artist drew round the 6 o'clock hands of clock_18 is not a cover: skip light pixels near them
        near_hand = set()
        for y in range(old.size[1]):
            for x in range(old.size[0]):
                o = op[x, y]
                if o[3] > 100 and _lum(o) <= LIGHT:
                    for ddx in range(-RIM, RIM + 1):
                        for ddy in range(-RIM, RIM + 1):
                            near_hand.add((x + ddx, y + ddy))
        w, h = new.size
        for y in range(h):
            for x in range(w):
                ox, oy = int(round(x + dx)), int(round(y + dy))
                if 0 <= ox < old.size[0] and 0 <= oy < old.size[1]:
                    o = op[ox, oy]
                    if o[3] > 0 and _lum(o) > LIGHT and (ox, oy) not in near_hand:
                        rp[x, y] = o                             # the artist's cover of the painted hands
                n = npx[x, y]
                if n[3] > 0 and _lum(n) > LIGHT and rp[x, y][3] < n[3]:
                    rp[x, y] = mean + (n[3],)                    # the blockout cover, in the painted dial colour
        for y in range(h):
            for x in range(w):
                n = npx[x, y]
                if n[3] > 0 and _lum(n) <= LIGHT:              # the new hands on top
                    r = rp[x, y]
                    a = n[3] / 255.0
                    rp[x, y] = tuple(int(n[i] * a + r[i] * (1 - a)) for i in range(3)) + (max(n[3], r[3]),)
        dst = GAME / "art_src/painted/patches" / f"{sh['image']}.png"
        res.save(dst, optimize=True)
        out.append(str(dst.relative_to(GAME)))
    return out


if __name__ == "__main__":
    for pid in sys.argv[1:] or ["clock_13"]:
        for p in compose(pid):
            print("wrote", p)
