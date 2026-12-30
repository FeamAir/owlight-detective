#!/usr/bin/env python3
"""PIER-01 thumbs (assets/cu/thumbs/th_pier_*.png, 192²) re-cut from the repainted close-up: each old thumb is found in
the old close-up (template match over scales), the same box is cut from the new one. pier01_thumbs_q1.py OLD NEW"""
import sys, glob, cv2, numpy as np
from PIL import Image
old = cv2.cvtColor(np.asarray(Image.open(sys.argv[1]).convert("RGB")), cv2.COLOR_RGB2GRAY)
new = Image.open(sys.argv[2]).convert("RGB")
for p in sorted(glob.glob("game/assets/cu/thumbs/th_pier_*.png")):
    t = Image.open(p).convert("RGBA")
    tg = cv2.cvtColor(np.asarray(t.convert("RGB")), cv2.COLOR_RGB2GRAY)
    best = (-1, None)
    for side in range(60, 520, 4):
        tt = cv2.resize(tg, (side, side), interpolation=cv2.INTER_AREA)
        r = cv2.matchTemplate(old, tt, cv2.TM_CCOEFF_NORMED)
        _, v, _, loc = cv2.minMaxLoc(r)
        if v > best[0]:
            best = (v, (loc[0], loc[1], side))
    v, (x, y, side) = best
    print(p.split("/")[-1], f"match {v:.3f} at {x},{y} side {side}")
    if v < 0.8:
        print("  low match — left as it is"); continue
    c = new.crop((x, y, x + side, y + side)).resize(t.size, Image.LANCZOS).convert("RGBA")
    c.putalpha(t.getchannel("A"))
    c.save(p)
