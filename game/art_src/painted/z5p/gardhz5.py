"""GARD-1 day, QA r2: tidy the new horizon strips after the flux passes (crop5, rows 105–107 of the log).
The flux boxes left lighter sky rectangles over the horizon and the old smeared streaks in the narrow columns
between boxes (beside the trunks and the lamp post). Sky above the horizon → the row's own clean sky;
between-box columns (not the trunk / post / crown, which are dark) → inpainted from the new meadow either side.

  python3 gardhz5.py IN OUT.png
"""
import sys

import cv2
import numpy as np

A = cv2.imread(sys.argv[1])
H, W = A.shape[:2]
L = cv2.cvtColor(A, cv2.COLOR_BGR2LAB)[..., 0].astype(np.int32)
out = A.astype(np.float32)

for (x0, x1), skycols, hz in [((905, 1228), (1300, 1420), 990), ((2690, 3590), (3400, 3560), 985)]:
    sky = np.median(A[:, skycols[0]:skycols[1]].astype(np.float32), axis=1)  # rows above 940 are open sky there
    for y in range(880, hz):
        r = sky[y] if y < 940 else None
        if r is None:  # 940…hz: the new strips' own sky near the horizon (median of the light pixels in the row)
            row = A[y, x0:x1].astype(np.float32)
            lt = L[y, x0:x1] > 150
            r = np.median(row[lt], axis=0) if lt.sum() > 20 else sky[y]
        sel = L[y, x0:x1] > 140  # sky, not trunk / post / crown
        seg = out[y, x0:x1]
        seg[sel] = r
        out[y, x0:x1] = seg

# above the east end of the hedge: a lavender ghost band (the dusk's hills) → the row's sky, hedge kept
Lab0 = cv2.cvtColor(A, cv2.COLOR_BGR2LAB).astype(np.int32)
for y in range(930, 992):
    seg = Lab0[y, 2690:2935]
    nong = ~((seg[:, 1] < 126) & (seg[:, 2] > 129))
    ref = np.median(out[y, 3400:3560], axis=0) if y < 975 else np.median(out[y, 3120:3250], axis=0)
    o = out[y, 2690:2935]
    o[nong] = ref
    out[y, 2690:2935] = o
out = np.clip(out + 0.5, 0, 255).astype(np.uint8)
# narrow columns between the flux boxes, and the box edges: inpaint the light (non-trunk, non-post) pixels
m = np.zeros((H, W), np.uint8)
for x0, x1 in [(1046, 1064), (1121, 1142), (2972, 2989), (3047, 3066), (3255, 3281), (3303, 3325), (3566, 3600)]:
    m[975:1112, x0:x1] = 255
L2 = cv2.cvtColor(out, cv2.COLOR_BGR2LAB)[..., 0]
dark = (L2 < 70).astype(np.uint8) * 255  # trunks, the post
m = cv2.bitwise_and(m, cv2.bitwise_not(cv2.dilate(dark, np.ones((3, 3), np.uint8))))
m[1040:1112, 3305:3358] = 255  # a grey wedge the flux pass put in the meadow
# fill along each row between the nearest kept pixels (the meadow and tree line run horizontally), + grain
o = out.astype(np.float32)
rng = np.random.default_rng(7)
for y in range(975, 1112):
    row = m[y] > 0
    if not row.any():
        continue
    xs = np.where(row)[0]
    runs = np.split(xs, np.where(np.diff(xs) > 1)[0] + 1)
    for r in runs:
        a, b = r[0] - 1, r[-1] + 1
        ca, cb = o[y, a], o[y, b]
        t = ((r - a) / (b - a))[:, None]
        o[y, r] = ca * (1 - t) + cb * t + rng.normal(0, 4, (len(r), 1))
out = np.clip(o + 0.5, 0, 255).astype(np.uint8)
out = np.where(m[..., None] > 0, cv2.GaussianBlur(out, (3, 3), 0), out)
# the flux meadow is too vivid for a far field: aerial perspective — less chroma, a little lighter
lab = cv2.cvtColor(out, cv2.COLOR_BGR2LAB).astype(np.float32)
fm = np.zeros((H, W), np.float32)
for x0, x1 in [(905, 1228), (2930, 3600)]:
    fm[975:1115, x0:x1] = 1
fm = cv2.GaussianBlur(fm, (0, 0), 4) * (lab[..., 0] > 85)  # not the trunks / post
k = 0.45 * fm
lab[..., 1] = lab[..., 1] * (1 - k) + 128 * k
lab[..., 2] = lab[..., 2] * (1 - k) + 128 * k + 4 * fm
lab[..., 0] = lab[..., 0] * (1 - 0.25 * fm) + 175 * 0.25 * fm
out = cv2.cvtColor(np.clip(lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR)
cv2.imwrite(sys.argv[2], out)
