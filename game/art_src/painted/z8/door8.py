#!/usr/bin/env python3
"""Zone 8 (first artist, QA r1 С-2): the drawing room seen from the salon (VP-MUS-1) through the open salon door,
taken from the drawing room's own painted panorama (with its evening layers pasted in, z8/f2p8.py) — without the
Godot depth pass (the lock queue timed it out): the drawing room is the blockout's box (blockout_house.gd ROOMS liv:
x −15…−4.5, z −84…−78, floor F = 0.85, ceiling F + 3.2) and the door the blockout's opening (z −84, x −12.3 ± 0.75,
2.4 m high). A salon pixel whose ray passes the opening is given the colour VP-LIV-1 sees where that ray meets the
room's walls or ceiling; things standing in the room are where VP-LIV-1 sees them (small parallax).
With --eve the drawing room gets the engine's evening tone (pano_evening.gdshader), since the salon panorama is an
evening one the engine does not tone.
  door8.py SALON.png LIV.png OUT.png MASKOUT.png [--eve]   (also MASKOUT_floor.png)"""
import sys
import numpy as np, cv2
EVE = "--eve" in sys.argv; a = [x for x in sys.argv[1:] if x != "--eve"]
src, liv, out, mko = a[:4]
A = cv2.imread(src).astype(np.float32); B = cv2.imread(liv).astype(np.float32); H, W = A.shape[:2]
F, EYE = 0.85, 1.55
e_m = np.array([-12.25, F + EYE, -87.0]); e_l = np.array([-8.4, F + EYE, -81.2])  # MUS heading 0, LIV heading 180
X, Y = np.meshgrid((np.arange(W) + 0.5), (np.arange(H) + 0.5))
yaw = np.radians((X / W - 0.5) * 360); pit = np.radians((0.5 - Y / H) * 180)
d = np.stack([np.sin(yaw) * np.cos(pit), np.sin(pit), -np.cos(yaw) * np.cos(pit)], -1)
with np.errstate(divide="ignore", invalid="ignore"):
    t0 = (-84.0 - e_m[2]) / d[..., 2]
    p0 = e_m + d * t0[..., None]
    thru = (d[..., 2] > 1e-3) & (np.abs(p0[..., 0] + 12.3) < 0.75) & (p0[..., 1] > F) & (p0[..., 1] < F + 2.4)
    ts = []
    for ax, v in ((0, -15.0), (0, -4.5), (2, -78.0), (1, F), (1, F + 3.2)):
        t = (v - e_m[ax]) / d[..., ax]; ts.append(np.where(t > t0, t, np.inf))
    t1 = np.min(np.stack(ts), 0)
P = e_m + d * t1[..., None]
# the floor: the painted drawing room has an armchair just inside the door and a sofa further in, which VP-LIV-1
#   sees in front of the boards — so the floor is not taken from there: its pixels are written to FLOOR.png (mask) and
#   painted afresh (z8/ci8.py inpaint, prompt: the parquet and the carpet edge)
floor = np.abs(P[..., 1] - F) < 1e-3
q = P - e_l
wy = np.degrees(np.arctan2(q[..., 0], -q[..., 2])); ly = np.mod(wy - 180.0, 360.0)
lp = np.degrees(np.arctan2(q[..., 1], np.hypot(q[..., 0], q[..., 2])))
mx = ((ly / 360 + 0.5) % 1 * B.shape[1] - 0.5).astype(np.float32); my = ((0.5 - lp / 180) * B.shape[0] - 0.5).astype(np.float32)
mx[~thru] = 0; my[~thru] = 0
if EVE:
    c = B / 255; c = c[..., ::-1]  # RGB
    lin = np.maximum(c, 0) ** 2.2 * 2 ** -1.2 * np.array([1.10, 0.95, 0.76]); eve = lin ** (1 / 2.2)
    m_ = c.max(-1)
    sm = lambda lo, hi, x: (lambda u: u * u * (3 - 2 * u))(np.clip((x - lo) / (hi - lo), 0, 1))
    warmth = sm(0.04, 0.22, c[..., 0] - c[..., 2])
    key = np.clip(np.maximum(sm(0.8, 0.96, m_) * warmth, sm(0.7, 0.88, m_) * sm(0.3, 0.5, c[..., 0] - c[..., 2]) * 0.55), 0, 1)
    lamp = np.minimum(c * np.array([1.0, 0.98, 0.93]), 1)
    B = ((eve * (1 - key[..., None]) + lamp * key[..., None]) * 255)[..., ::-1].astype(np.float32)
col = cv2.remap(B, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)
cv2.imwrite(mko, (thru * 255).astype(np.uint8))
cv2.imwrite(mko.replace(".png", "_floor.png"), ((thru & floor) * 255).astype(np.uint8))
m = cv2.GaussianBlur(thru.astype(np.float32), (0, 0), 0.7)[..., None]
cv2.imwrite(out, np.clip(A * (1 - m) + col * m, 0, 255).astype(np.uint8))
print("through px", int(thru.sum()))
