"""GARD-1 day: remove two brass oval plates the flux pass invented on the lawn at the path edges
(not in the dusk painting, not in the blockout; engraved brass plates in the garden read as a false clue)
and the dark smudge beside the east one: inpaint the plate itself, then give back the ground's grain.

  python3 gardplug5.py IN.jpg OUT.png
"""
import sys

import cv2
import numpy as np

im = cv2.imread(sys.argv[1])
H, W = im.shape[:2]
mask = np.zeros((H, W), np.uint8)
# (cx, cy, rx, ry): the east plate, the dark smudge below it, the west plate
for cx, cy, rx, ry in [(3047, 1241, 38, 23), (3050, 1278, 27, 13), (1033, 1234, 32, 18), (3077, 1226, 9, 7)]:
    cv2.ellipse(mask, (cx, cy), (rx, ry), 0, 0, 360, 255, -1)
out = cv2.inpaint(im, mask, 7, cv2.INPAINT_TELEA).astype(np.float32)
# grain: high-pass of the ground just above each spot
f = im.astype(np.float32)
hp = f - cv2.GaussianBlur(f, (0, 0), 3)
grain = np.roll(hp, 70, axis=0)
mk = cv2.GaussianBlur(mask.astype(np.float32) / 255, (0, 0), 2)[..., None]
out = out + grain * mk * 0.9
cv2.imwrite(sys.argv[2], np.clip(out + 0.5, 0, 255).astype(np.uint8))
print('covered px:', int((mask > 0).sum()))
