"""seam5.py IN OUT [n=24] — soften the panorama's wrap seam (yaw 180): the left and right edges meet smoothly.
Prints the mean edge difference before and after."""
import sys
import numpy as np
from PIL import Image

src, out = sys.argv[1:3]
n = int(sys.argv[3]) if len(sys.argv) > 3 else 24
A = np.asarray(Image.open(src).convert('RGB'), np.float32).copy()
W = A.shape[1]
print('edge diff before %.1f' % np.abs(A[:, 0] - A[:, -1]).mean())
L = A[:, :n].copy(); R = A[:, W - n:][:, ::-1].copy()      # R[:, d] = column W-1-d
for d in range(n):
    w = 0.5 * (1 - d / n)
    a = R[:, d]; b = L[:, d]
    A[:, W - 1 - d] = a * (1 - w) + b * w
    A[:, d] = b * (1 - w) + a * w
print('edge diff after  %.1f' % np.abs(A[:, 0] - A[:, -1]).mean())
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
