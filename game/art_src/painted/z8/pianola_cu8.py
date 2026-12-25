# pianola.py: the five coloured squares on cu_mus_pianola -> five identical plain light-felt blocks
# (the engine draws each hammer's colour and shape over them; ValueLayers8.HAMMERS)
import numpy as np, cv2, sys
src, out = sys.argv[1], sys.argv[2]
a = cv2.imread(src).astype(np.float32)
H, W = a.shape[:2]
cents = [(390, 405), (561, 410), (756, 413), (947, 416), (1140, 419)]
rng = np.random.default_rng(7)
a0 = a.copy()
for cx, cy in cents:
    # 1) clear the old square and its shadow: per row a ramp between the wood left and right of it, plus the grain
    #    (high-pass) of the same rows beside it (the grain runs across)
    x0, x1, y0, y1 = cx - 36, cx + 78, cy - 34, cy + 42
    w = x1 - x0
    L = a[y0:y1, x0 - 8:x0].mean(1); R = a[y0:y1, x1:x1 + 8].mean(1)
    t = np.linspace(0, 1, w, dtype=np.float32)[None, :, None]
    base = L[:, None] * (1 - t) + R[:, None] * t
    base = cv2.GaussianBlur(base, (0, 0), 2)
    g = cv2.resize(a0[y0:y1, 470:512], (w, y1 - y0), interpolation=cv2.INTER_CUBIC)   # clean wood between sq 1 and 2
    grain = g - cv2.GaussianBlur(g, (0, 0), 6)
    m = np.zeros((H, W), np.float32); m[y0 + 2:y1 - 2, x0 + 2:x1 - 2] = 1
    m = cv2.GaussianBlur(m, (0, 0), 2.5)[..., None]
    full = a.copy(); full[y0:y1, x0:x1] = base + grain
    a = a * (1 - m) + full * m
    # 2) a felt block: front face 42x44, a darker right side 6 px, a soft shadow down-right
    sh = np.zeros((H, W), np.float32)
    cv2.rectangle(sh, (cx - 18, cy - 18), (cx + 30, cy + 28), 1, -1)
    sh = cv2.GaussianBlur(sh, (0, 0), 6)[..., None]
    a *= 1 - 0.45 * sh
    face = np.array([120, 138, 154], np.float32)        # BGR warm light grey felt
    yy, xx = np.mgrid[0:44, 0:42].astype(np.float32)
    light = 1.06 - 0.10 * (yy / 43) - 0.04 * (xx / 41)
    tex = cv2.GaussianBlur(rng.normal(0, 1, (44, 42)).astype(np.float32), (0, 0), 0.7) * 0.035
    f = face[None, None] * (light + tex)[..., None]
    f[:2] *= 1.08; f[:, :2] *= 1.04                      # the lit top and left edges
    f[-2:] *= 0.86
    side = face[None, None] * (0.62 + tex[:, :6, None] * 0.5) * np.ones((44, 6, 1), np.float32)
    blk = np.concatenate([f, side], 1)
    bx0, by0 = cx - 21, cy - 22
    al = np.ones(blk.shape[:2], np.float32); al[0, :] = al[-1, :] = al[:, 0] = al[:, -1] = 0.5
    a[by0:by0 + 44, bx0:bx0 + 48] = a[by0:by0 + 44, bx0:bx0 + 48] * (1 - al[..., None]) + blk * al[..., None]
cv2.imwrite(out, np.clip(a, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])
