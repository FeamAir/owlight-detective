#!/usr/bin/env python3
"""The back of the brass feathers F1–F6 (slice-13-spec 14.3 B9, 18.3, 17: «одна стрелка на циферблате, без цифр, как
окошки часов холла»): the feather turned over (mirror of the F2 photo, log row 35) with the boss on the back of the
vane engraved as an EMPTY dial — a cut ring, twelve hour ticks, a pivot. The hand is not painted: back_mark differs
between test and release (slice-13 10.1 / 10.2), so the engine draws one hand from values over this picture.
Writes art_src/painted/items/item_feather_back.png and assets/items/item_feather_back.png (finished, 256), and prints
the dial's centre and radius in the finished icon's pixels for the code that draws the hand.
  featherback10.py WORKDIR"""
import sys
from pathlib import Path
import numpy as np, cv2
from PIL import Image
HERE = Path(__file__).resolve().parent; GAME = HERE.parents[2]
sys.path.insert(0, str(GAME / "tools")); sys.path.insert(0, str(HERE))
import icon_finish  # noqa: E402
import importlib.util
wd = Path(sys.argv[1])
src = np.asarray(Image.open(wd / "out/icon_item_feather2_5/final.png").convert("RGBA"), np.float32)[:, ::-1].copy()
S = src.shape[0]; c = (S - 1 - 400, 380); R = 128
rgb, al = src[..., :3].copy(), src[..., 3]
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); rr = np.hypot(xx - c[0], yy - c[1])
# the back is plainer: the vane a little duller (no polish), the boss smooth, a dark rim
rgb = rgb * 0.9
vane = cv2.GaussianBlur(rgb, (0, 0), 18)
base = np.median(rgb[(rr < R) & (al > 200)], 0)
boss = base * (1.04 + 0.14 * np.clip(1 - rr / R, 0, 1) ** 0.5)[..., None] * (1 - 0.22 * np.clip((xx - c[0] + yy - c[1]) / (2 * R), 0, 1))[..., None]
boss = boss + (rgb - vane) * 0.3
w = np.clip((R - rr) / 2.0, 0, 1)[..., None]
rim = np.exp(-((rr - R) / 3.5) ** 2)[..., None]
rgb = rgb * (1 - w) + boss * w
rgb = rgb * (1 - 0.55 * rim)
# engraving (supersampled): ring at 0.82 R, 12 ticks 0.62–0.78 R (the 12 o'clock one longer), pivot
SS = 4; m = np.zeros((S * SS, S * SS), np.uint8); C = (c[0] * SS, c[1] * SS); r = R * SS
cv2.circle(m, (int(C[0]), int(C[1])), int(r * 0.82), 255, int(r * 0.05), cv2.LINE_AA)
for k in range(12):
    a = np.pi / 2 - 2 * np.pi * k / 12; r0 = 0.56 if k == 0 else 0.62
    p0 = (int(C[0] + np.cos(a) * r * r0), int(C[1] - np.sin(a) * r * r0)); p1 = (int(C[0] + np.cos(a) * r * 0.76), int(C[1] - np.sin(a) * r * 0.76))
    cv2.line(m, p0, p1, 255, int(r * (0.07 if k % 3 == 0 else 0.045)), cv2.LINE_AA)
cv2.circle(m, (int(C[0]), int(C[1])), int(r * 0.07), 255, -1, cv2.LINE_AA)
g = cv2.resize(m, (S, S), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
d = 3
lit = np.clip(np.roll(np.roll(g, -d, 0), -d, 1) - g, 0, 1)[..., None]
sh = np.clip(np.roll(np.roll(g, d, 0), d, 1) - g, 0, 1)[..., None]
rgb = rgb * (1 - g[..., None]) + np.array([30, 22, 16], np.float32) * g[..., None]
rgb = rgb * (1 - 0.5 * sh) + np.minimum(rgb * 1.6 + 30, 255) * lit * 0.8
out = np.dstack([np.clip(rgb, 0, 255), al]).astype(np.uint8)
PAINT = GAME / "art_src/painted/items"; OUT = GAME / "assets/items"
Image.fromarray(out).save(PAINT / "item_feather_back.png")
icon_finish.finish(PAINT / "item_feather_back.png", OUT / "item_feather_back.png", True)
# where the dial lands in the finished icon: finish a copy with a marker at the centre and at the ring
mk = out.copy(); mk[c[1] - 3:c[1] + 4, c[0] - 3:c[0] + 4] = [255, 0, 255, 255]
mk[c[1] - 3:c[1] + 4, int(c[0] + R * 0.82) - 3:int(c[0] + R * 0.82) + 4] = [0, 255, 255, 255]
Image.fromarray(mk).save(wd / "back_marker.png"); icon_finish.finish(wd / "back_marker.png", wd / "back_marker_256.png", True)
f = np.asarray(Image.open(wd / "back_marker_256.png").convert("RGB")).astype(int)
def loc(col):
    dd = np.abs(f - np.array(col)).sum(2); y, x = np.unravel_index(np.argmin(dd), dd.shape); return x, y
(cx, cy), (rx, _) = loc((255, 0, 255)), loc((0, 255, 255))
print(f"dial in the {f.shape[1]}x{f.shape[0]} icon: centre ({cx}, {cy}) px, ring radius {rx - cx} px (ticks 0.76/0.82 of it)")
