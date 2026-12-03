"""Zone 1 art round 3 (decision 41): An internal vertical light step in a panorama evened (multiplicative, per row, spread over REACH columns each side).
python3 vseam.py IN OUT X R0 R1 [REACH]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
inp, outp, X, r0, r1 = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:6])
reach = int(sys.argv[6]) if len(sys.argv) > 6 else 80
a = np.asarray(Image.open(inp).convert("RGB"), np.float32)
L = a[:, X - 12:X - 3].mean(1) + 1
R = a[:, X + 3:X + 12].mean(1) + 1
lr = np.log(R / L)
w = np.zeros(a.shape[0], np.float32)
w[r0:r1] = 1
w = ndimage.gaussian_filter1d(w, 10)
lr = ndimage.gaussian_filter1d(lr, 4, axis=0) * w[:, None]
t = np.clip(1 - np.arange(reach) / reach, 0, 1)
t = t * t * (3 - 2 * t)
a[:, X - reach:X] *= np.exp(lr[:, None, :] * 0.5 * t[::-1][None, :, None])
a[:, X:X + reach] *= np.exp(-lr[:, None, :] * 0.5 * t[None, :, None])
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(outp, quality=93)
print("vseam", X, r0, r1)
