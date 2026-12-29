#!/usr/bin/env python3
"""keys_martha.py CUT OUT — the characters pilot (artist 2, 28.12): Martha's bunch of keys drawn by hand on her
painted figure (832×1248 picture of martha_cut), on the apron strings at her right side above the kitchen table's
edge (the generator gave one small key that the table hides). A ring and three old iron keys fanned downwards."""
import sys, math, numpy as np, cv2
from PIL import Image
I = np.asarray(Image.open(sys.argv[1]).convert("RGBA")).astype(np.float32)
s = 4; H, W = I.shape[:2]; m = np.zeros((H * s, W * s), np.uint8); hi = np.zeros_like(m)
cx, cy = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (526, 612)                                                    # the ring, on the apron strings
cv2.circle(m, (cx * s, cy * s), 13 * s, 255, 4 * s)
cv2.line(m, (cx * s, (cy - 13) * s), ((cx - 3) * s, (cy - 40) * s), 255, 3 * s)          # the short chain up to the strings
for ang, ln in ((-18, 74), (2, 82), (22, 70)):
    a = math.radians(90 + ang); x0, y0 = cx + 13 * math.cos(a), cy + 13 * math.sin(a)
    bx, by = x0 + 10 * math.cos(a), y0 + 10 * math.sin(a)
    cv2.circle(m, (int(bx * s), int(by * s)), 9 * s, 255, 4 * s)                         # the bow
    ex, ey = bx + ln * math.cos(a), by + ln * math.sin(a)
    cv2.line(m, (int((bx + 9 * math.cos(a)) * s), int((by + 9 * math.sin(a)) * s)), (int(ex * s), int(ey * s)), 255, 5 * s)
    px, py = -math.sin(a), math.cos(a)                                               # the bit
    for t in (0, 9):
        q = (ex - t * math.cos(a), ey - t * math.sin(a))
        cv2.line(m, (int(q[0] * s), int(q[1] * s)), (int((q[0] + 11 * px) * s), int((q[1] + 11 * py) * s)), 255, 4 * s)
    cv2.line(hi, (int((bx + 9 * math.cos(a) - 1.5 * px) * s), int((by + 9 * math.sin(a) - 1.5 * py) * s)),
             (int((ex - 1.5 * px) * s), int((ey - 1.5 * py) * s)), 255, 1 * s)
M = cv2.resize(m.astype(np.float32), (W, H), interpolation=cv2.INTER_AREA)[..., None] / 255
Hl = cv2.resize(hi.astype(np.float32), (W, H), interpolation=cv2.INTER_AREA)[..., None] / 255
iron = np.array([52, 45, 40], np.float32); glint = np.array([150, 128, 96], np.float32)
rgb = I[..., :3] * (1 - M) + iron * M
rgb = rgb * (1 - Hl * 0.8) + glint * Hl * 0.8
I[..., :3] = rgb; I[..., 3] = np.maximum(I[..., 3], M[..., 0] * 255)
Image.fromarray(np.clip(I, 0, 255).astype(np.uint8), "RGBA").save(sys.argv[2])
