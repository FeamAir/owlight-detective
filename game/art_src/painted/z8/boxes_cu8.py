# boxes.py: cu_mus_boxes with the six music boxes taken out: each box's columns refilled with the columns of the
# curtain and the shelf in the gaps beside it (same rows: the folds hang straight down), cross-faded, the light
# matched to the columns at the box's edges. Tarn's plate and the glass stay.
import numpy as np, cv2, sys
src, msk, out = sys.argv[1:4]
a = cv2.imread(src).astype(np.float32)
M = cv2.imread(msk, 0) > 0
H, W = a.shape[:2]
res = a.copy()
# (rows of the band, the boxes' column spans, the gaps [x0, x1) used as sources)
bands = [((112, 316), [(356, 594), (704, 902), (1006, 1236)], [(596, 702), (904, 1004), (388, 452), (1238, 1300)]),
         ((346, 586), [(370, 598), (702, 898), (1002, 1236)], [(600, 700), (900, 1000), (1238, 1300)])]
for (y0, y1), spans, gaps in bands:
    for x0, x1 in spans:
        w = x1 - x0
        # sources: the nearest gaps on the left and right, each mirrored to fill
        lg = max([g for g in gaps if g[1] <= x0 + 2], key=lambda g: g[1], default=None)
        rg = min([g for g in gaps if g[0] >= x1 - 2], key=lambda g: g[0], default=None)
        def strip(g, flip):
            s = a[y0:y1, g[0]:g[1]]
            s = np.concatenate([s, s[:, ::-1]] * 4, 1)
            return s[:, ::-1][:, :w] if flip else s[:, :w]
        L = strip(lg, False) if lg else None
        R = strip(rg, True) if rg else None
        t = np.linspace(0, 1, w, dtype=np.float32)[None, :, None]
        fill = L * (1 - t) + R * t if (L is not None and R is not None) else (L if L is not None else R)
        # light: the brightness of the real columns at the edges, ramped across, per row (smoothed)
        el = a[y0:y1, x0 - 4:x0].mean(1); er = a[y0:y1, x1:x1 + 4].mean(1)
        want = el[:, None] * (1 - t) + er[:, None] * t
        have = np.concatenate([fill[:, :4].mean(1, keepdims=True)] * 1, 1) * (1 - t) + fill[:, -4:].mean(1, keepdims=True) * t
        g = cv2.GaussianBlur(want, (0, 0), 6) / (cv2.GaussianBlur(have, (0, 0), 6) + 1)
        fill = fill * np.clip(g, 0.6, 1.6)
        m = M[y0:y1, x0:x1, None].astype(np.float32)
        res[y0:y1, x0:x1] = res[y0:y1, x0:x1] * (1 - m) + fill * m
mm = cv2.GaussianBlur(M.astype(np.float32), (0, 0), 1.5)[..., None]
res = a * (1 - mm) + res * mm
cv2.imwrite(out, np.clip(res, 0, 255).astype(np.uint8))
