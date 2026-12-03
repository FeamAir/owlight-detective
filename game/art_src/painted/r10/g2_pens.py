#!/usr/bin/env python3
"""Round 10 (artist): GATE-2 weather recorder — after the Kontext drum (brass caps, chart paper; the tube to the rain
gauge kept), the two pens and their ink traces are drawn back by hand (spec: «барабан, два пера»): two thin brass
pen arms from the clockwork box to the paper and two wavy ink lines around the drum (blue, dark red). No AI.
  g2_pens.py PANO_IN PANO_OUT"""
import math, sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vlib import back, load, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = 54, -16, 36, 1024, 768
pano = load(sys.argv[1])
v = view(pano, YAW, PITCH, FOV, PW, PX)
S = 4                                                  # draw supersampled
lay = Image.new("RGBA", (PW * S, PX * S), (0, 0, 0, 0))
d = ImageDraw.Draw(lay)


def P(x, y):
    return (x * S, y * S)


def wavy(x0, y0, x1, y1, amp, n=24, ph=0.0):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = x0 + (x1 - x0) * t + amp * math.sin(t * 9 + ph) * (0.6 + 0.4 * math.sin(t * 23 + ph))
        y = y0 + (y1 - y0) * t
        pts.append(P(x, y))
    return pts


# pen arms (brass, thin) from the box to the paper
for (bx, by), (tx, ty) in (((514, 452), (642, 476)), ((514, 474), (690, 474))):
    d.line([P(bx, by), P(tx, ty)], fill=(150, 118, 52, 255), width=2 * S)
    d.line([P(bx, by - 0.6), P(tx, ty - 0.6)], fill=(214, 182, 104, 255), width=1 * S)
    d.ellipse([P(tx - 1.6, ty - 1.6), P(tx + 1.6, ty + 1.6)], fill=(60, 50, 40, 255))
# ink traces around the drum (seen as arcs bending down the paper)
d.line(wavy(642, 478, 652, 620, 3.0, ph=0.3), fill=(40, 60, 150, 235), width=int(1.6 * S))
d.line(wavy(690, 476, 700, 606, 2.4, ph=1.7), fill=(130, 30, 40, 235), width=int(1.6 * S))
lay = lay.filter(ImageFilter.GaussianBlur(0.6 * S)).resize((PW, PX), Image.LANCZOS)
L = np.asarray(lay, np.float32)
al = L[..., 3:] / 255
out = v * (1 - al) + L[..., :3] * al
save(back(pano, out, al[..., 0] > 0.01, YAW, PITCH, FOV, PW, PX, feather=0) if False else
     back(pano, out, al[..., 0], YAW, PITCH, FOV, PW, PX, feather=0), sys.argv[2])
