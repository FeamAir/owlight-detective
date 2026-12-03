#!/usr/bin/env python3
"""Round 9 (artist): IT-STUDY-KEY layer on VP-GATE-2 — a readable brass key hanging by its bow on a hook.
The layer rect (0.96° × 0.33°, from the blockout) is kept; only the picture changes: 4× resolution (204×68),
drawn 4× supersampled: bow ring (hook shows through it from the panorama), collar, shaft drooping ~6°, bit with
two teeth; brass with a lit top edge and a dark outline so it reads against the dark box.
  key_layer.py OUT.png"""
import sys
import numpy as np
from PIL import Image, ImageDraw

SS, W, H = 4, 204, 68
im = Image.new("RGBA", (W * SS, H * SS), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
ang = np.radians(6)
cx, cy = 22, 22


def P(x, y):                       # key frame (ring centre origin, shaft along +x) → image, rotated by droop
    X = x * np.cos(ang) - y * np.sin(ang); Y = x * np.sin(ang) + y * np.cos(ang)
    return ((cx + X) * SS, (cy + Y) * SS)


def poly(pts, fill):
    d.polygon([P(*p) for p in pts], fill=fill)


OUT, BR, HI, SH = (52, 34, 12, 255), (196, 152, 62, 255), (246, 212, 128, 255), (130, 92, 30, 255)
for grow, col in ((2.2, OUT), (0, BR)):
    g = grow
    d.ellipse([(cx - 17 - g) * SS, (cy - 15 - g) * SS, (cx + 17 + g) * SS, (cy + 15 + g) * SS], fill=col)
    poly([(14 - g, -6 - g), (24 + g, -6 - g), (24 + g, 6 + g), (14 - g, 6 + g)], col)          # collar
    poly([(24, -4 - g), (150 + g, -4 - g), (150 + g, 4 + g), (24, 4 + g)], col)                 # shaft
    poly([(126 - g, 3), (150 + g, 3), (150 + g, 22 + g), (142 - g, 22 + g), (142 - g, 14 + g),
          (134 + g, 14 + g), (134 + g, 22 + g), (126 - g, 22 + g)], col)                          # bit, two teeth
    poly([(150, -6 - g), (156 + g, -6 - g), (156 + g, 6 + g), (150, 6 + g)], col)               # tip
# lit upper edges, shade below
poly([(24, -4), (150, -4), (150, -1.5), (24, -1.5)], HI)
poly([(24, 2), (150, 2), (150, 4), (24, 4)], SH)
poly([(14, -6), (24, -6), (24, -3), (14, -3)], HI)
d.arc([(cx - 15) * SS, (cy - 13) * SS, (cx + 15) * SS, (cy + 13) * SS], 190, 330, fill=HI, width=3 * SS)
# the hole of the bow (transparent: the hook in the panorama shows through)
d.ellipse([(cx - 9) * SS, (cy - 8) * SS, (cx + 9) * SS, (cy + 8) * SS], fill=OUT)
d.ellipse([(cx - 7.5) * SS, (cy - 6.5) * SS, (cx + 7.5) * SS, (cy + 6.5) * SS], fill=(0, 0, 0, 0))
im = im.resize((W, H), Image.LANCZOS)
im.save(sys.argv[1])
