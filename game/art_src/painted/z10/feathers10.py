#!/usr/bin/env python3
"""Feather icons F1–F6 with their face signs readable at inventory size (slice-13-spec 14.3 B9, 18.3; signs from
the bible / slice-13 «Части»: F1 key, F2 feather, F3 gear, F4 star, F5 wave, F6 moon; shapes = SignDraw glyphs,
sign_draw.gd). One Kontext photo of the brass feather (rows 35–38 of the zone 10 log: feather2 for F2–F6, owlpath
for F1), then on the vane's middle a polished round boss with the sign cut deep and dark, a lit lower lip.
item_feather6_hard: F6 with a smear of graphite-black grease over the moon (5.4 of slice-10: black, glossy).
Writes art_src/painted/items/<asset>.png (1024, transparent) and finishes them with icon_finish.finish.
  feathers10.py WORKDIR   (WORKDIR/out/icon_item_feather2_5/final.png, …/icon_item_owlpath_5/final.png)"""
import sys
from pathlib import Path
import numpy as np, cv2
from PIL import Image
HERE = Path(__file__).resolve().parent
GAME = HERE.parents[2]
sys.path.insert(0, str(GAME / "tools"))
import icon_finish  # noqa: E402
wd = Path(sys.argv[1]); SS = 4


def glyph(sign, c, r, S):
    """SignDraw.draw shapes (no background) as a mask of size S×S, centre c, radius r (supersampled)."""
    m = np.zeros((S * SS, S * SS), np.uint8); cx, cy = c[0] * SS, c[1] * SS; r = r * SS
    P = lambda x, y: (int(round(cx + x * r)), int(round(cy + y * r)))
    w = max(2.0, r * 0.12) * 1.7                                    # thicker than on a screen: read at inventory size
    if sign == "moon":
        cv2.circle(m, P(0, 0), int(r * 0.62), 255, -1, cv2.LINE_AA); cv2.circle(m, P(0.3, -0.12), int(r * 0.52), 0, -1, cv2.LINE_AA)
    elif sign == "gear":
        pts = []
        for i in range(16):
            a = 2 * np.pi * i / 16; rr = 0.68 if i % 2 == 0 else 0.5
            pts += [P(np.cos(a - 0.15) * rr, np.sin(a - 0.15) * rr), P(np.cos(a + 0.15) * rr, np.sin(a + 0.15) * rr)]
        cv2.fillPoly(m, [np.int32(pts)], 255, cv2.LINE_AA); cv2.circle(m, P(0, 0), int(r * 0.2), 0, -1, cv2.LINE_AA)
    elif sign == "key":
        t = int(w * 1.4)
        cv2.circle(m, P(-0.35, 0), int(r * 0.25), 255, t, cv2.LINE_AA)
        for a, b in (((-0.1, 0), (0.65, 0)), ((0.45, 0), (0.45, 0.3)), ((0.62, 0), (0.62, 0.25))):
            cv2.line(m, P(*a), P(*b), 255, t, cv2.LINE_AA)
    elif sign == "wave":
        for k in range(2):
            pts = [P(x, np.sin(x * 9.0) * 0.14 + (k * 0.35 - 0.17)) for x in np.linspace(-0.65, 0.65, 33)]
            cv2.polylines(m, [np.int32(pts)], False, 255, int(w * 0.75), cv2.LINE_AA)   # two lines must stay apart
    elif sign == "feather":
        cv2.line(m, P(-0.5, 0.5), P(0.5, -0.5), 255, int(w * 0.6), cv2.LINE_AA)
        cv2.fillPoly(m, [np.int32([P(0.5, -0.5), P(-0.05, -0.25), P(-0.3, 0.3), P(0.25, 0.05)])], 255, cv2.LINE_AA)
    elif sign == "star":
        pts = [P(np.cos(-np.pi / 2 + 2 * np.pi * i / 10) * (0.65 if i % 2 == 0 else 0.28),
                 np.sin(-np.pi / 2 + 2 * np.pi * i / 10) * (0.65 if i % 2 == 0 else 0.28)) for i in range(10)]
        cv2.fillPoly(m, [np.int32(pts)], 255, cv2.LINE_AA)
    return cv2.resize(m, (S, S), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def make(src, sign, c, R, smear=False):
    im = np.asarray(Image.open(src).convert("RGBA"), np.float32); S = im.shape[0]
    rgb, al = im[..., :3].copy(), im[..., 3]
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); rr = np.hypot(xx - c[0], yy - c[1])
    # the boss: the vane's own metal, smoothed (the bars go under it), a soft dome light, a dark rim
    vane = cv2.GaussianBlur(rgb, (0, 0), 18)
    base = np.median(rgb[(rr < R) & (al > 200)], 0)
    boss = base * (1.06 + 0.18 * np.clip(1 - rr / R, 0, 1) ** 0.5)[..., None] * (1 - 0.25 * np.clip((xx - c[0] + yy - c[1]) / (2 * R), 0, 1))[..., None]
    boss = boss + (rgb - vane) * 0.35                                              # keep a little of the grain
    w = np.clip((R - rr) / 2.0, 0, 1)[..., None]
    rim = np.exp(-((rr - R) / 3.5) ** 2)[..., None]
    rgb = rgb * (1 - w) + boss * w
    rgb = rgb * (1 - 0.55 * rim)
    # the sign: cut deep — a near-black floor, the lower-right lip lit, the upper-left edge in shadow
    g = glyph(sign, c, R * 1.1, S)
    d = max(2, int(R * 0.05))
    lit = np.clip(np.roll(np.roll(g, -d, 0), -d, 1) - g, 0, 1)[..., None]
    sh = np.clip(np.roll(np.roll(g, d, 0), d, 1) - g, 0, 1)[..., None]
    rgb = rgb * (1 - g[..., None]) + np.array([24, 18, 14], np.float32) * g[..., None]
    rgb = rgb * (1 - 0.5 * sh) + np.minimum(rgb * 1.6 + 30, 255) * lit * 0.8
    if smear:                                                                       # graphite-black grease over the sign
        rng = np.random.default_rng(6)
        sm = np.zeros((S, S), np.float32)
        for k in range(9):
            ox, oy = rng.normal(0, R * 0.25, 2)
            cv2.ellipse(sm, (int(c[0] + ox), int(c[1] + oy)), (int(R * rng.uniform(0.35, 0.6)), int(R * rng.uniform(0.18, 0.3))),
                        rng.uniform(20, 60), 0, 360, 1, -1, cv2.LINE_AA)
        sm = np.clip(cv2.GaussianBlur(sm, (0, 0), R * 0.06), 0, 1) * (al > 128)
        gloss = np.exp(-(((xx - c[0] + R * 0.25) * 0.8 + (yy - c[1] + R * 0.2) * 0.6) / (R * 0.12)) ** 2) * np.exp(-((rr) / (R * 0.9)) ** 2)
        black = np.array([22, 22, 24], np.float32) + gloss[..., None] * 120
        rgb = rgb * (1 - 0.94 * sm[..., None]) + black * 0.94 * sm[..., None]
    return np.dstack([np.clip(rgb, 0, 255), al]).astype(np.uint8)


F2 = wd / "out/icon_item_feather2_5/final.png"; F1 = wd / "out/icon_item_owlpath_5/final.png"
jobs = [("item_owlpath", F1, "key", (396, 370), 128, False), ("item_feather2", F2, "feather", (400, 380), 128, False),
        ("item_feather3", F2, "gear", (400, 380), 128, False), ("item_feather4", F2, "star", (400, 380), 128, False),
        ("item_feather5", F2, "wave", (400, 380), 128, False), ("item_feather6", F2, "moon", (400, 380), 128, False),
        ("item_feather6_hard", F2, "moon", (400, 380), 128, True)]
PAINT = GAME / "art_src" / "painted" / "items"; OUT = GAME / "assets" / "items"
for name, src, sign, c, R, sm in jobs:
    Image.fromarray(make(src, sign, c, R, sm)).save(PAINT / f"{name}.png")
    icon_finish.finish(PAINT / f"{name}.png", OUT / f"{name}.png", True)
    print(name, sign)
