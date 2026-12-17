#!/usr/bin/env python3
"""The hall clock at a later hour over the PAINTED dial (QA zone 6 r1 М-7, r2): the painted version of a clock patch.

The blockout's dial centre is not the painted one, so nothing is taken from the blockout render. The patch is built from
the artist's clock_18 layer (art_src/painted/patches), which covers the painted hands of the panorama / close-up in the
painted dial colour and draws 18:00 round the painted dial centre:
  1. a clean dial: clock_18 with its own hands filled in from the dial colour round them;
  2. the new hands (time from world/patches.yaml `clock.shows`) drawn round the painted dial centre, in the colour, width
     and length of clock_18's hands (minute — its 12 o'clock hand, hour — its 6 o'clock hand).
The painted dial centre per frame (DIAL) is measured on the painted art: the 12/6 and 3/9 marks of
assets/pano/pan_hall_n1_day.jpg (yaw 0.00, pitch 3.82) and assets/cu/cu_hall_clock.jpg (x 800.0, y 168.0 of 1600x720);
clock_18's hands pivot on the same point. Result: art_src/painted/patches/<image>.png (render_patches.sh copies it
instead of its render; copy it to assets/patches yourself when the render is not rerun).

  python3 game/tools/compose_clock_patch.py clock_13 clock_20 clock_21 clock_22
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
BASE = "clock_18"
LIGHT = 150          # luminance: dial colour above, a hand below
GROW = 5             # px round clock_18's hands filled with the dial colour too (their soft edge and light rim)
SS = 4               # supersampling of the drawn hands
# painted dial centre: panorama — yaw/pitch, degrees; close-up — position in the close-up frame, 0..1
DIAL = {"VP-HALL-1": {"yaw": 0.0, "pitch": 3.823}, "cu_hall_clock": {"u": 800.0 / 1600.0, "v": 168.0 / 720.0}}


def _lum(a: np.ndarray) -> np.ndarray:
    return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def _centre(fr: dict) -> tuple[float, float]:
    """The painted dial centre in the pixels of patch frame fr (continuous coordinates)."""
    if "closeup" in fr:
        d = DIAL[fr["closeup"]]
        r = fr["rect"]
        return (d["u"] - r[0]) / r[2] * fr["px"][0], (d["v"] - r[1]) / r[3] * fr["px"][1]
    d = DIAL[fr["vp"]]
    dyaw = (d["yaw"] - fr["yaw"] + 180.0) % 360.0 - 180.0
    return ((dyaw + fr["width_deg"] / 2.0) / fr["width_deg"] * fr["px"][0],
            (fr["pitch"] + fr["height_deg"] / 2.0 - d["pitch"]) / fr["height_deg"] * fr["px"][1])


def _under(fr: dict) -> np.ndarray:
    """The painted panorama / close-up under patch frame fr, in the frame's pixels (RGB)."""
    W, H = fr["px"]
    if "closeup" in fr:
        img = Image.open(GAME / "assets/cu" / f"{fr['closeup']}.jpg").convert("RGB")
        r = fr["rect"]
        box = (r[0] * img.size[0], r[1] * img.size[1], (r[0] + r[2]) * img.size[0], (r[1] + r[3]) * img.size[1])
    else:
        vps = yaml.safe_load((GAME / "data/world/viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
        pano = next(v["panorama"] for v in vps if v["id"] == fr["vp"])
        img = Image.open(GAME / "assets/pano" / f"{pano}.jpg").convert("RGB")
        ppd = img.size[0] / 360.0
        yaw = (fr["yaw"] + 180.0) % 360.0 - 180.0           # u = 0.5 + yaw/360, v = 0.5 - pitch/180
        box = (img.size[0] / 2 + (yaw - fr["width_deg"] / 2) * ppd, img.size[1] / 2 - (fr["pitch"] + fr["height_deg"] / 2) * ppd,
               img.size[0] / 2 + (yaw + fr["width_deg"] / 2) * ppd, img.size[1] / 2 - (fr["pitch"] - fr["height_deg"] / 2) * ppd)
    return np.asarray(img.transform((W, H), Image.EXTENT, box, Image.BICUBIC)).astype(float)


def _clean(old: np.ndarray, under: np.ndarray) -> tuple[np.ndarray, dict]:
    """clock_18 without its hands (filled in from the dial round them, as seen over the painted art) and the hands' look."""
    lum, a = _lum(old), old[..., 3]
    hand = (a > 100) & (lum <= LIGHT)
    ys, xs = np.nonzero(hand)
    look = {"rgb": old[hand][:, :3].mean(0), "ys": ys, "xs": xs}
    grow = hand.copy()
    for _ in range(GROW):
        g = grow.copy()
        g[1:] |= grow[:-1]
        g[:-1] |= grow[1:]
        g[:, 1:] |= grow[:, :-1]
        g[:, :-1] |= grow[:, 1:]
        grow = g
    known = ~grow
    al = a[..., None] / 255.0
    rgb = old[..., :3] * al + under * (1 - al)               # what the player sees: clock_18 over the painted dial
    w = known.astype(float)
    todo = grow.copy()
    while todo.any():                    # fill from the outside in: mean of the known 8-neighbours
        acc = np.zeros_like(rgb)
        cnt = np.zeros_like(w)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx or dy:
                    acc += np.roll(np.roll(rgb * w[..., None], dy, 0), dx, 1)
                    cnt += np.roll(np.roll(w, dy, 0), dx, 1)
        step = todo & (cnt > 0)
        if not step.any():
            break
        rgb[step] = acc[step] / cnt[step][:, None]
        w[step] = 1.0
        todo &= ~step
    out = old.copy()
    out[..., :3][grow] = rgb[grow]
    out[..., 3][grow] = 255.0
    return out, look


def _hands_look(look: dict, cx: float, cy: float) -> dict:
    """Length and width of clock_18's minute hand (up from the centre) and hour hand (down)."""
    ys, xs = look["ys"], look["xs"]
    up, dn = ys < cy - 1, ys > cy + 1

    def width(sel):
        rows: dict = {}
        for y, x in zip(ys[sel], xs[sel]):
            rows.setdefault(y, []).append(x)
        return float(np.median([max(v) - min(v) + 1 for v in rows.values()]))
    return {"min_len": cy - ys[up].min(), "min_w": width(up), "hr_len": ys[dn].max() + 1 - cy, "hr_w": width(dn)}


def _draw_hands(size: tuple[int, int], cx: float, cy: float, shows: str, hl: dict) -> np.ndarray:
    """Alpha (0..1) of the two hands round (cx, cy), supersampled."""
    h, m = (int(t) for t in shows.split(":"))
    W, H = size
    yy, xx = np.mgrid[0:H * SS, 0:W * SS]
    px, py = (xx + 0.5) / SS - cx, (yy + 0.5) / SS - cy
    acc = np.zeros(px.shape, bool)
    for ang, ln, wd in (((h % 12 + m / 60.0) * 30.0, hl["hr_len"], hl["hr_w"]), (m * 6.0, hl["min_len"], hl["min_w"])):
        t = math.radians(ang)
        ux, uy = math.sin(t), -math.cos(t)               # clockwise from 12, screen y down
        along = px * ux + py * uy
        across = np.abs(px * uy - py * ux)
        acc |= (along >= -wd / 2.0) & (along <= ln) & (across <= wd / 2.0)
    return acc.reshape(H, SS, W, SS).mean(axis=(1, 3))


def compose(pid: str) -> list[str]:
    layers = yaml.safe_load((GAME / "data/world/patch_layers.yaml").read_text(encoding="utf-8"))["patches"]
    shows = yaml.safe_load((GAME / "data/world/patches.yaml").read_text(encoding="utf-8"))["patches"][pid]["clock"]["shows"]
    out = []
    for sh in layers[pid]["shown_in"]:
        key = "closeup" if "closeup" in sh else "vp"
        base = next(b for b in layers[BASE]["shown_in"] if b.get(key) == sh.get(key))
        old = np.asarray(Image.open(GAME / "art_src/painted/patches" / f"{base['image']}.png").convert("RGBA")).astype(float)
        clean, look = _clean(old, _under(base))
        bx, by = _centre(base)
        hl = _hands_look(look, bx, by)
        cx, cy = _centre(sh)
        W, H = sh["px"]
        # same scale: base pixel = new pixel + (bx - cx, by - cy); sub-pixel shift, premultiplied (no seams on the dial)
        src = Image.fromarray(clean.round().clip(0, 255).astype(np.uint8), "RGBA").convert("RGBa")
        res = np.asarray(src.transform((W, H), Image.AFFINE, (1, 0, bx - cx, 0, 1, by - cy), Image.BILINEAR)
                         .convert("RGBA")).astype(float)
        al = _draw_hands((W, H), cx, cy, shows, hl)[..., None]
        res[..., :3] = look["rgb"] * al + res[..., :3] * (1 - al)
        res[..., 3] = np.maximum(res[..., 3], al[..., 0] * 255.0)
        dst = GAME / "art_src/painted/patches" / f"{sh['image']}.png"
        Image.fromarray(res.round().clip(0, 255).astype(np.uint8), "RGBA").save(dst, optimize=True)
        out.append(f"{dst.relative_to(GAME)}  {shows}  centre ({cx:.1f}, {cy:.1f})  "
                   f"minute {hl['min_len']:.0f}x{hl['min_w']:.0f}  hour {hl['hr_len']:.0f}x{hl['hr_w']:.0f}")
    return out


if __name__ == "__main__":
    for pid in sys.argv[1:] or ["clock_13", "clock_20", "clock_21", "clock_22"]:
        for p in compose(pid):
            print("wrote", p)
