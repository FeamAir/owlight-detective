#!/usr/bin/env python3
"""Cuckoo-clock layers over the finished close-up game/assets/cu/cu_gal_cuckoo.jpg (slice-04-spec 5.8): the painting is
not redrawn — every state is a full-frame transparent PNG (same 1600 × 720) made from the painting's own pixels, laid
over it by the engine:

  cuckoo_dial          the closed cuckoo door in the hood rail over the dial (the dial and 12:00 are already painted)
  cuckoo_third         the third brass cylinder on the right hook, hanging as low as the other two  (after GAL-02)
  cuckoo_wound         all three weights pulled up under the dial, the long cords and the old weights gone (wood)
  cuckoo_open          the door open, the bird with a rolled paper (over cuckoo_wound)
  cuckoo_one_removed   hard: the left weight taken off — its cord ends in an empty hook like the right one

Output: game/assets/cu/cuckoo/<layer>.png and a contact sheet (--sheet). Positions are measured on the painting
(weights 28 × 76 px, cords x 735 / 800 / 866, the empty hook at 860…870 × 452…472, the dial frame bottom y ≈ 221).

Usage: python3 game/tools/cuckoo_layers.py [--sheet /abs/sheet.jpg]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

GAME = Path(__file__).resolve().parent.parent
SRC = GAME / "assets/cu/cu_gal_cuckoo.jpg"
OUT = GAME / "assets/cu/cuckoo"

CORDS = (735, 800, 866)
W_BOX = (719, 476, 752, 560)          # the left weight with its cord end (x0, y0, x1, y1)
SHADOW = (714, 556, 756, 578)
HOOK = (857, 448, 873, 476)
CORD_TOP = 222
CASE = (704, 222, 892, 590)           # the case board the weights hang over


def feather(mask: np.ndarray, r: float = 1.2) -> np.ndarray:
    im = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))
    return np.asarray(im, dtype=np.float32) / 255.0


def layer(rgb: np.ndarray, alpha: np.ndarray) -> Image.Image:
    a = (alpha.clip(0, 1) * 255).astype(np.uint8)
    return Image.fromarray(np.dstack([rgb.clip(0, 255).astype(np.uint8), a]), "RGBA")


def weight_patch(src: np.ndarray):
    """RGB and silhouette of the left weight (brass is brighter and warmer than the case wood)."""
    x0, y0, x1, y1 = W_BOX
    p = src[y0:y1, x0:x1].copy()
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    wood = np.median(src[300:420, 760:780].reshape(-1, 3), axis=0)
    sil = ((r + g + b) / 3.0 > wood.mean() * 1.25) | ((r - b) > (wood[0] - wood[2]) + 18)
    sil = np.asarray(Image.fromarray((sil * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))) > 0
    cols = np.where(sil.sum(0) > (y1 - y0) * 0.5)[0]           # the cylinder: full columns
    m = np.zeros_like(sil)
    if len(cols):
        m[4:, cols.min():cols.max() + 1] = True                # body from the cord end down
    m |= sil
    return p, m.astype(np.float32)


CLEAN = ((752, 784), (820, 850))       # strips of the case board with no cord, weight or hook in them


def wood_fill(img: np.ndarray, box, src_dy: int = 0) -> None:
    """Replace a box by clean case board from the same rows (same light): the nearest clean strip, tiled across."""
    x0, y0, x1, y1 = box
    cx = (x0 + x1) * 0.5
    sx0, sx1 = min(CLEAN, key=lambda s: abs((s[0] + s[1]) * 0.5 - cx))
    strip = img[y0:y1, sx0:sx1].copy()
    w = sx1 - sx0
    for x in range(x0, x1):
        k = (x - x0) % (2 * w)
        img[y0:y1, x] = strip[:, k if k < w else 2 * w - 1 - k]
    for x in (x0, x1 - 1):                       # soften the two seams
        img[y0:y1, x] = (img[y0:y1, x - 1] + img[y0:y1, x + 1]) * 0.5


def erase_cord(img: np.ndarray, x: int, y0: int, y1: int, w: int = 4) -> None:
    for y in range(y0, y1):
        left = img[y, x - w - 3:x - w]
        right = img[y, x + w + 1:x + w + 4]
        avg = (left.mean(0) + right.mean(0)) * 0.5
        for k in range(-w, w + 1):
            t = (k + w) / (2 * w)
            img[y, x + k] = left.mean(0) * (1 - t) + right.mean(0) * t if abs(k) < w else img[y, x + k] * 0.5 + avg * 0.5


def paste(img: np.ndarray, alpha: np.ndarray, patch: np.ndarray, m: np.ndarray, x: int, y: int) -> None:
    h, w = m.shape
    f = feather(m, 0.8)[..., None]
    img[y:y + h, x:x + w] = img[y:y + h, x:x + w] * (1 - f) + patch * f
    alpha[y:y + h, x:x + w] = np.maximum(alpha[y:y + h, x:x + w], f[..., 0])


def door(img: np.ndarray, alpha: np.ndarray, open_: bool) -> None:
    """The little cuckoo door in the light rail between the cornice and the dial frame (x 784…816, y 46…61)."""
    x0, y0, x1, y1 = 784, 46, 816, 62
    im = Image.fromarray(img.clip(0, 255).astype(np.uint8))
    d = ImageDraw.Draw(im)
    wood = tuple(int(v) for v in np.median(img[30:44, 760:840].reshape(-1, 3), axis=0))
    dark = tuple(int(v * 0.45) for v in wood)
    if not open_:
        d.rectangle((x0, y0, x1, y1), fill=tuple(int(v * 0.8) for v in wood), outline=dark)
        d.line((800, y0 + 1, 800, y1 - 1), fill=dark)
        d.ellipse((796, 52, 799, 55), fill=(200, 160, 80))
    else:
        d.rectangle((x0, y0, x1, y1), fill=(22, 16, 12))
        d.rectangle((x0 - 10, y0, x0 - 2, y1), fill=tuple(int(v * 0.8) for v in wood), outline=dark)   # left leaf open
        d.rectangle((x1 + 2, y0, x1 + 10, y1), fill=tuple(int(v * 0.8) for v in wood), outline=dark)
        d.ellipse((793, 47, 809, 60), fill=(92, 64, 40))                # the bird
        d.ellipse((803, 48, 810, 54), fill=(110, 78, 50))
        d.polygon([(810, 51), (816, 52), (810, 54)], fill=(200, 150, 60))  # beak
        d.rectangle((806, 55, 826, 60), fill=(236, 228, 210), outline=(170, 160, 140))   # the rolled paper
    img[:] = np.asarray(im, dtype=np.float32)
    a = np.zeros(alpha.shape, bool)
    a[y0 - 1:y1 + 2, x0 - 12:x1 + 14] = True
    alpha[:] = np.maximum(alpha, feather(a.astype(np.float32), 0.6))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sheet", default="")
    a = ap.parse_args()
    src = np.asarray(Image.open(SRC).convert("RGB"), dtype=np.float32)
    H, W = src.shape[:2]
    OUT.mkdir(parents=True, exist_ok=True)
    wp, wm = weight_patch(src)
    sh = src[SHADOW[1]:SHADOW[3], SHADOW[0]:SHADOW[2]].copy()
    layers = {}

    # cuckoo_dial: only the closed door (the painting already has the dial at 12:00)
    img, al = src.copy(), np.zeros((H, W), np.float32)
    door(img, al, False)
    layers["cuckoo_dial"] = layer(img, al)

    # cuckoo_third: the left weight copied under the right hook (cord x 866), top at the hook
    img, al = src.copy(), np.zeros((H, W), np.float32)
    dx = CORDS[2] - CORDS[0]
    dy = -4
    sm = np.zeros(sh.shape[:2], np.float32)
    sm[2:-2, 3:-3] = 0.85
    paste(img, al, sh, sm, SHADOW[0] + dx, SHADOW[1] + dy)
    paste(img, al, wp, wm, W_BOX[0] + dx, W_BOX[1] + dy)
    layers["cuckoo_third"] = layer(img, al)

    # cuckoo_wound: cords short, weights up under the dial, the lower case board clean
    img, al = src.copy(), np.zeros((H, W), np.float32)
    top = CORD_TOP + 10
    for i, cx in enumerate(CORDS):
        x0 = cx - 18
        x1 = cx + 19
        wood_fill(img, (x0, top + 82, x1, 585))                         # cords, old weights, shadows, the hook
    region = np.zeros((H, W), np.float32)
    for cx in CORDS:
        region[top + 78:588, cx - 20:cx + 21] = 1.0
    al = np.maximum(al, feather(region, 2.0))
    for cx in CORDS:
        paste(img, al, wp, wm, cx - (CORDS[0] - W_BOX[0]), top - 4)
    layers["cuckoo_wound"] = layer(img, al)

    # cuckoo_open: the door open with the bird and the paper (drawn over cuckoo_wound by the engine)
    img2, al2 = src.copy(), np.zeros((H, W), np.float32)
    door(img2, al2, True)
    layers["cuckoo_open"] = layer(img2, al2)

    # cuckoo_one_removed: the left weight gone, its cord ends in an empty hook (the right hook's pixels)
    img, al = src.copy(), np.zeros((H, W), np.float32)
    wood_fill(img, (W_BOX[0] - 4, 474, W_BOX[2] + 4, 585))
    hk = src[HOOK[1]:HOOK[3], HOOK[0]:HOOK[2]].copy()
    hm = np.zeros(hk.shape[:2], np.float32)
    hm[:, 2:-2] = 1.0
    reg = np.zeros((H, W), np.float32)
    reg[472:588, W_BOX[0] - 5:W_BOX[2] + 5] = 1.0
    al = np.maximum(al, feather(reg, 1.5))
    paste(img, al, hk, hm, HOOK[0] - dx, HOOK[1] + 4)
    layers["cuckoo_one_removed"] = layer(img, al)

    for k, im in layers.items():
        im.save(OUT / f"{k}.png", optimize=True)
        print(f"assets/cu/cuckoo/{k}.png")
    if a.sheet:
        base = Image.open(SRC).convert("RGBA")
        states = [("painted", []), ("cuckoo_dial", ["cuckoo_dial"]), ("cuckoo_third", ["cuckoo_dial", "cuckoo_third"]),
                  ("cuckoo_wound", ["cuckoo_dial", "cuckoo_wound"]), ("cuckoo_open", ["cuckoo_wound", "cuckoo_open"]),
                  ("cuckoo_one_removed (hard)", ["cuckoo_dial", "cuckoo_one_removed"])]
        tiles = []
        for name, ls in states:
            t = base.copy()
            for l in ls:
                t = Image.alpha_composite(t, layers[l])
            t = t.crop((620, 0, 980, 640)).convert("RGB")
            ImageDraw.Draw(t).text((6, 620), name, fill=(255, 255, 255))
            tiles.append(t)
        sheet = Image.new("RGB", (360 * len(tiles), 640))
        for i, t in enumerate(tiles):
            sheet.paste(t, (360 * i, 0))
        sheet.save(a.sheet, quality=88)
        print("sheet", a.sheet)
    return 0


if __name__ == "__main__":
    sys.exit(main())
