"""Round 5, VP-PIER-1: the far slope and the water right of yaw ~48 were teal, left of it warm — a vertical colour
band. Chroma (not light) of teal pixels shifted towards the warm slope, ramped in yaw. python3 pier_teal.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
x = np.arange(W)
ramp = np.interp(x, [2540, 2700, 3250, 3650], [0, 1, 1, 0])
rows = np.interp(np.arange(H), [520, 620, 1250, 1400], [0, 1, 1, 0])
teal = np.clip((a[..., 1] - a[..., 0] + 4) / 12, 0, 1)
teal = ndimage.gaussian_filter(teal, 3)
w = teal * ramp[None, :] * rows[:, None]
delta = np.array([13.7, -7.7, -5.7], np.float32)
out = a + w[..., None] * delta[None, None, :]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
print("teal evened")
