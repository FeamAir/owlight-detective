# safe.py: cu_sec_safe without the five painted brass rings: the band of the door between y0 and y1 rebuilt as even
# steel (per column a ramp between the steel above and below, plus the grain of the door higher up); the mark by the
# fifth ring (the handle's stub) and the plate are kept. The engine draws the level's rings (ValueLayers8.RINGS).
import numpy as np, cv2, sys
src, out = sys.argv[1], sys.argv[2]
a = cv2.imread(src).astype(np.float32)
H, W = a.shape[:2]
x0, x1, y0, y1 = 594, 1036, 252, 368
h = y1 - y0
T = a[y0 - 10:y0].mean(0); B = a[y1:y1 + 10].mean(0)
T = cv2.GaussianBlur(T[None], (0, 0), 4)[0]; B = cv2.GaussianBlur(B[None], (0, 0), 4)[0]
t = np.linspace(0, 1, h, dtype=np.float32)[:, None, None]
base = T[None] * (1 - t) + B[None] * t
g = a[y0 - 125:y0 - 125 + h]
grain = np.clip(g - cv2.GaussianBlur(g, (0, 0), 5), -7, 7)   # no copied specks
full = a.copy()
full[y0:y1] = base + grain
m = np.zeros((H, W), np.float32); m[y0 + 3:y1 - 3, x0:x1] = 1
m[338:360, 958:976] = 0                       # the handle's stub
m = cv2.GaussianBlur(m, (0, 0), 3)
m[:, :x0] = 0; m[:, x1:] = 0
m = m[..., None]
a = a * (1 - m) + full * m
cv2.imwrite(out, np.clip(a, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])
