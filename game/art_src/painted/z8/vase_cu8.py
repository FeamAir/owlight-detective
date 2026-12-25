# vase_cu8.py: cu_mus_boxes without the dark vase with twigs left of the case (QA r2 Н-r2-1; gone from the panorama
# since Н-1): the curtain and the case's frame there hang straight down, so each column is a ramp between the clean
# rows above and below, plus the column's own vertical grain from above. Also the warm oval spot on the curtain
# behind the upper shelf (x ≈ 800, y ≈ 205: it read as a glint / a hint) goes. By hand, no requests.
import numpy as np, cv2, sys
src, out = sys.argv[1], sys.argv[2]
a = cv2.imread(src).astype(np.float32)
x0, x1, y0, y1 = 20, 199, 196, 592
h = y1 - y0
T = a[y0 - 12:y0, x0:x1].mean(0); B = a[y1:y1 + 12, x0:x1].mean(0)
t = np.linspace(0, 1, h, dtype=np.float32)[:, None, None]
base = T[None] * (1 - t) + B[None] * t
g = cv2.resize(a[10:y0 - 12, x0:x1], (x1 - x0, h), interpolation=cv2.INTER_CUBIC)
grain = np.clip(g - cv2.GaussianBlur(g, (0, 0), 4), -5, 5)
full = a.copy(); full[y0:y1, x0:x1] = base + grain
m = np.zeros(a.shape[:2], np.float32); m[y0 + 2:y1 - 2, x0 + 2:x1] = 1
m = cv2.GaussianBlur(m, (0, 0), 2)[..., None]; m[:, x1:] = 0
a = a * (1 - m) + full * m
sp = np.zeros(a.shape[:2], np.uint8)
cv2.ellipse(sp, (801, 207), (13, 28), 0, 0, 360, 255, -1)
fill = cv2.inpaint(np.clip(a, 0, 255).astype(np.uint8), sp, 12, cv2.INPAINT_TELEA).astype(np.float32)
ms = cv2.GaussianBlur(sp.astype(np.float32) / 255, (0, 0), 3)[..., None]
a = a * (1 - ms) + fill * ms
cv2.imwrite(out, np.clip(a, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])
