"""World geometry of the VP-STUDY-1 equirect (blk_eq.py convention)."""
import math, numpy as np
from PIL import Image
EYE = np.array([12.8, 0.85 + 1.55, -51.0]); F = 0.85; C = F + 3.2; FAR = 20.0
def dirs(W):
    H = W // 2
    u = (np.arange(W) + 0.5) / W; v = (np.arange(H) + 0.5) / H
    Y, P = np.meshgrid((u - 0.5) * 2 * math.pi, (0.5 - v) * math.pi)
    return Y, P
def world(W, pre="eq"):
    Y, P = dirs(W)
    g = np.asarray(Image.open(f"{pre}_depth.png").convert("L").resize((W, W // 2), Image.BILINEAR), np.float32) / 255
    g = np.where(g <= 0.04045, g / 12.92, ((g + 0.055) / 1.055) ** 2.4)   # stored through sRGB
    r = (1 - np.power(np.clip(g, 0, 1), 1 / 1.6)) * FAR
    wd = np.stack([np.cos(P) * np.cos(Y), np.sin(P), np.cos(P) * np.sin(Y)], -1)   # world x, y, z
    pos = EYE + wd * r[..., None]
    nrm = np.asarray(Image.open(f"{pre}_normal.png").convert("RGB").resize((W, W // 2), Image.NEAREST), np.float32) / 127.5 - 1
    return Y, P, wd, r, pos, nrm
