"""grade.py IN OUT — warm evening grade of the study panorama: warm white balance, a little more contrast and
saturation, darker upper walls / ceiling, soft warm pools of light around the lamps (world positions)."""
import sys, math, numpy as np
from PIL import Image
from scipy import ndimage
p = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32) / 255.0
H, W = p.shape[:2]
E = np.array([12.8, 2.4, -51.0])
u = (np.arange(W) + 0.5) / W; v = (np.arange(H) + 0.5) / H
Y, P = np.meshgrid((u - 0.5) * 2 * math.pi, (0.5 - v) * math.pi)
D = np.stack([np.cos(P) * np.cos(Y), np.sin(P), np.cos(P) * np.sin(Y)], -1)
lin = p ** 2.2
# lamp pools: (world pos, strength, width deg)
lamps = [((15.55, 1.95, -50.85), 0.55, 9), ((9.7, 2.35, -49.2), 0.7, 11), ((11.95, 2.97, -56.8), 0.35, 7),
         ((14.95, 2.97, -56.8), 0.35, 7), ((16.4, 2.15, -44.9), 0.35, 9)]
glow = np.zeros((H, W), np.float32); wide = np.zeros((H, W), np.float32)
for pos, s, wdeg in lamps:
    d = np.array(pos) - E; d /= np.linalg.norm(d)
    ang = np.degrees(np.arccos(np.clip((D * d).sum(-1), -1, 1)))
    glow += s * np.exp(-(ang / wdeg) ** 2); wide += s * np.exp(-(ang / (wdeg * 4)) ** 2)
warm = np.array([1.0, 0.72, 0.42])
lin = lin * (1 + 0.55 * wide[..., None] * warm) + 0.05 * glow[..., None] * warm
# darker towards the ceiling and the far corners (lamp-lit room), keep the floor pools
vert = np.clip(1 - 0.32 * np.clip((P - 0.15) / 0.9, 0, 1), 0.6, 1)[..., None]
lin = lin * vert * 0.9
lin = lin * np.array([1.07, 1.0, 0.86])                       # warm white balance
out = np.clip(lin, 0, 1) ** (1 / 2.2)
g = out.mean(-1, keepdims=True); out = g + (out - g) * 1.12  # saturation
out = np.clip((out - 0.5) * 1.06 + 0.5, 0, 1)                # contrast
Image.fromarray((out * 255).astype(np.uint8)).save(sys.argv[2])
