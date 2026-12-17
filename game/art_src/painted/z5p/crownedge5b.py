"""WORK-0 day: the crown's east edge at x≈2760, y 680–760 is a smeared straight vertical line (QA: «срез»).
Replace it with a piece of the same crown's own ragged east outline from higher up (y≈600, x≈2790),
shifted onto the line: its leaves over the row's open sky.

  python3 crownedge5b.py IN.jpg OUT.png
"""
import sys

import cv2
import numpy as np

im = cv2.imread(sys.argv[1]).astype(np.float32)
sky = np.median(im[:, 2860:2910], axis=1)  # open sky per row, east of the crown

sy0, sx0, h, w = 590, 2725, 96, 90          # source: crown outline, leaves on the left, sky on the right
ty0, tx0 = 676, 2688                        # target: the straight smeared edge
S = im[sy0:sy0 + h, sx0:sx0 + w]
d = np.abs(S - sky[sy0:sy0 + h, None, :]).sum(2)
leaf = np.clip((d - 25) / 35, 0, 1)
leaf = cv2.GaussianBlur(leaf, (0, 0), 0.7)
new = S * leaf[..., None] + sky[ty0:ty0 + h, None, :] * (1 - leaf[..., None])
# feather: left 18 px into the existing leaves, top and bottom 14 px
fx = np.clip(np.arange(w) / 18, 0, 1)
fy = np.clip(np.minimum(np.arange(h), h - 1 - np.arange(h)) / 14, 0, 1)
a = (fy[:, None] * fx[None, :])[..., None]
T = im[ty0:ty0 + h, tx0:tx0 + w]
im[ty0:ty0 + h, tx0:tx0 + w] = new * a + T * (1 - a)
# anything of the old smear right of the pasted box on these rows → sky
for y in range(ty0, ty0 + h):
    k = fy[y - ty0]
    im[y, tx0 + w:tx0 + w + 30] = im[y, tx0 + w:tx0 + w + 30] * (1 - k) + sky[y] * k
cv2.imwrite(sys.argv[2], np.clip(im + 0.5, 0, 255).astype(np.uint8))
