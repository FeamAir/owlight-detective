#!/usr/bin/env python3
"""Quality pass B, gatehouse from outside (revisit: «окно на южной стене изнутри высокое двустворчатое, снаружи небольшое»).
GATE-1: the south window made as tall as the inside one shows it (down to ~1.0 m above the ground) and split in two
casements by a mullion; the frame, the sill and the dark glass are the window's own pixels stretched; the recorder post
in front of it is kept. No AI. gate1_window_q1.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
o = a.copy()
x0, x1 = 2679, 2729          # window with its frame
yt, yb_old, yb_new = 950, 1030, 1062
win = o[yt:yb_old, x0:x1]
st = np.asarray(Image.fromarray(win.astype(np.uint8)).resize((x1 - x0, yb_new - yt), Image.BICUBIC)).astype(np.float32)
m = np.ones(st.shape[:2], np.float32); m[:, :1] = 0.5; m[:, -1:] = 0.5
a[yt:yb_new, x0:x1] = st * m[..., None] + a[yt:yb_new, x0:x1] * (1 - m[..., None])
# a mullion: the frame colour, 3 px, with a light edge
frame = o[yt + 2:yt + 6, x0 + 2:x1 - 2].reshape(-1, 3).mean(0)
xm = (x0 + x1) // 2
a[yt + 4:yb_new - 4, xm - 1:xm + 2] = frame
a[yt + 4:yb_new - 4, xm - 2] = a[yt + 4:yb_new - 4, xm - 2] * 0.6 + frame * 1.25 * 0.4
# the post in front (light head and the dark pole) stays as it was
post = np.zeros(a.shape[:2], bool)
post[995:1030, 2700:2740] = True
pl = (o.mean(-1) > 95) & post
pole = np.zeros_like(post); pole[1018:1100, 2716:2729] = True
head = np.zeros_like(post); head[997:1027, 2711:2737] = True
keep = ndimage.binary_dilation(pl, iterations=1) | pole | head
a[keep] = o[keep]
Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=95)
