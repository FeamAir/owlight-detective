#!/usr/bin/env python3
"""Round 9 (artist): five small brass hooks in the GATE-2 key box (as in cu_gate_keybox_open), the middle one under
the bow of the IT-STUDY-KEY layer (bow centre 340.26°/4.23°), so the key reads as hanging on a hook; the hooks stay
when the key is taken.   keybox_hooks.py IN.jpg OUT.jpg"""
import sys
import numpy as np
from PIL import Image, ImageDraw

W, H = 4096, 2048
SS = 8
im = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
x0, y0 = int((0.5 - 24 / 360) * W), int((0.5 - 5.5 / 180) * H)       # local patch yaw -24..-15, pitch 5.5..3
pw, ph = int(9 / 360 * W), int(2.5 / 180 * H)
lay = Image.new("RGBA", (pw * SS, ph * SS), (0, 0, 0, 0))
d = ImageDraw.Draw(lay)


def px(yaw, pitch):
    return (((0.5 + yaw / 360) * W - x0) * SS, ((0.5 - pitch / 180) * H - y0) * SS)


DK, BR, HI = (40, 28, 12, 255), (150, 112, 48, 255), (205, 165, 85, 255)
for yaw in (-22.94, -21.34, -19.74, -18.14, -16.54):
    sx, sy = px(yaw, 4.47)                               # screw plate
    r = 0.09 * W / 360 * SS
    d.ellipse([sx - r - SS, sy - r - SS, sx + r + SS, sy + r + SS], fill=DK)
    d.ellipse([sx - r, sy - r, sx + r, sy + r], fill=BR)
    bx, by = px(yaw, 4.24)                               # hook bottom
    w = 0.035 * W / 360 * SS
    d.line([sx, sy, bx, by], fill=DK, width=int(w * 2 + 2 * SS))
    d.line([sx, sy, bx, by], fill=BR, width=int(w * 2))
    tx, ty = px(yaw + 0.1, 4.33)                         # curl up
    d.line([bx, by, tx, ty], fill=DK, width=int(w * 2 + 2 * SS))
    d.line([bx, by, tx, ty], fill=HI, width=int(w * 2))
lay = np.asarray(lay.resize((pw, ph), Image.LANCZOS), np.float32) / 255
a = lay[..., 3:4] * 0.9                                   # behind the glass
im[y0:y0 + ph, x0:x0 + pw] = im[y0:y0 + ph, x0:x0 + pw] * (1 - a) + lay[..., :3] * 255 * a
Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
