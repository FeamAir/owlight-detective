import numpy as np, cv2
V = cv2.imread('/tmp/claude-0/s/765200107827/scratchpad/liv/v.png'); H, W = V.shape[:2]
poly = np.array([(105,180),(140,150),(275,105),(272,40),(300,12),(330,10),(522,66),(535,95),(495,190),(490,345),(472,365),(335,495),(300,488),(280,425),(160,355),(148,332),(108,200)], np.int32) + [400, 500]
M = np.zeros((H, W), np.uint8); cv2.fillPoly(M, [poly], 255); M = cv2.dilate(M, np.ones((15, 15)))
cx = 400 + 440                                     # the rug's corner, roughly behind the chair's back
out = V.copy()
for side, (dx, dy) in (('L', (-1.0, 0.53)), ('R', (1.0, 0.286))):
    part = M.copy()
    if side == 'L': part[:, cx:] = 0
    else: part[:, :cx] = 0
    if not part.any(): continue
    L = 330 if side == 'L' else 300
    sx, sy = int(dx * L), int(dy * L)
    src = np.roll(np.roll(out, -sy, 0), -sx, 1)    # pixel at p comes from p + (sx, sy)
    ys, xs = np.nonzero(part); c = (int((xs.min() + xs.max()) / 2), int((ys.min() + ys.max()) / 2))
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    out = cv2.seamlessClone(src[y0:y1, x0:x1], out, part[y0:y1, x0:x1], c, cv2.NORMAL_CLONE)
cv2.imwrite('/tmp/claude-0/s/765200107827/scratchpad/liv/v_ed.png', out)
cv2.imwrite('/tmp/claude-0/s/765200107827/scratchpad/liv/zoom_ed.jpg', np.concatenate([V[500:1050, 400:1000], out[500:1050, 400:1000]], 1))
