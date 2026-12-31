#!/usr/bin/env python3
"""HS-ALLEY-RUTS card (QA full-run r2): the two tyre ruts across the alley barely read. Painted over the faint
lines of the cut, as slice-01-spec 5.3 describes them: sharp edges, the gravel at the sides pushed into ridges, no
water (fair play of ALLEY-01: the reference of a fresh rut). Each rut: a pressed, smoother, darker floor; the far wall
in shadow, the near wall lit; a ridge of loose gravel on both sides. Usage: card_ruts_q1.py SRC.jpg OUT.jpg"""
import sys
import numpy as np, cv2
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
H, W = im.shape[:2]
xs = np.arange(W, dtype=np.float32)
yy = np.arange(H, dtype=np.float32)[:, None]
soft = cv2.GaussianBlur(im, (0, 0), 2.2)
sharp = np.clip(im * 1.6 - cv2.GaussianBlur(im, (0, 0), 1.5) * 0.6, 0, 255)
rng = np.random.default_rng(7)
noise = cv2.GaussianBlur(rng.normal(0, 1, (H, W)).astype(np.float32), (0, 0), 1.2)
out = im.copy()
def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
# (upper edge at x=0, at x=W), width — the far rut higher and narrower (perspective)
for (e0, e1, w) in ((552.0, 513.0, 58.0), (858.0, 822.0, 90.0)):
    edge = e0 + (e1 - e0) * xs / W                       # upper (far) wall line
    wob = 1.0 * np.sin(xs / 41.0) + 0.5 * np.sin(xs / 13.0 + 1.0)
    d = (yy - (edge + wob)[None, :])                     # 0 at the far wall, w at the near wall
    inside = ss(-1.2, 1.2, d) * (1 - ss(w - 1.2, w + 1.2, d))
    floor_ = soft * (0.66 + 0.04 * noise[..., None])
    # tread: faint cross ribs in the pressed floor
    floor_ *= (1 - 0.06 * (np.sin(xs / 5.5)[None, :] > 0.3))[..., None]
    far_wall = np.exp(-np.clip(d, 0, None) / 5.0) * (d >= 0)          # shadow under the far edge
    near_wall = np.exp(-np.clip(w - d, 0, None) / 4.0) * (d <= w)     # lit near edge
    layer = floor_ * (1 - 0.55 * far_wall)[..., None] + np.array([60, 50, 38]) * (0.55 * near_wall)[..., None]
    out = out * (1 - inside[..., None]) + layer * inside[..., None]
    # ridges of pushed gravel outside both edges
    for dd in (-d, d - w):
        rid = ss(0.0, 2.0, dd) * (1 - ss(10.0, 18.0, dd))
        crest = sharp * (1.12 + 0.05 * noise[..., None])
        out = out * (1 - rid[..., None]) + crest * rid[..., None]
    # a thin crisp line at the far rim (the sharp edge, seen from above)
    rim = np.exp(-((d + 1.5) ** 2) / 1.2)
    out = out * (1 - 0.5 * rim[..., None])
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(dst, quality=92)
