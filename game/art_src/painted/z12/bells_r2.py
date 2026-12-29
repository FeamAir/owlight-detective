import numpy as np, cv2
I = cv2.imread('g.png').astype(np.float32); H, W = I.shape[:2]
b, g, r = I[..., 0], I[..., 1], I[..., 2]
L = I.mean(-1)
sky = (b >= r + 4) & (L > 70)
bells = [(np.array(c, np.float32), 78.0) for c in ((544, 136), (850, 220), (366, 404), (856, 540), (566, 644))]
yy0, xx0 = np.mgrid[0:H, 0:W]
disc = np.zeros((H, W), bool)
for c, R in bells: disc |= np.hypot(xx0 - c[0], yy0 - c[1]) < R * 1.1
# the grate's bars: rows / columns dark across the whole opening
x0, x1, y0, y1 = 307, 992, 121, 761
dark = L < 40
barmask = np.zeros((H, W), bool)
rows = np.where(dark[:, x0:x1].mean(1) > 0.85)[0]; cols = np.where(dark[y0:y1, :].mean(0) > 0.85)[0]
for y in rows:
    if y0 - 15 <= y <= y1 + 15: barmask[y, x0 - 20:x1 + 20] = True
for x in cols:
    if x0 - 15 <= x <= x1 + 15: barmask[y0 - 20:y1 + 20, x] = True
barmask = cv2.dilate(barmask.astype(np.uint8), np.ones((3, 3))) > 0
box = np.zeros((H, W), bool); box[y0 - 2:y1 + 3, x0 - 2:x1 + 3] = True
bars = ~(((cv2.dilate(sky.astype(np.uint8), np.ones((7, 7))) > 0) | disc) & box & ~barmask)
# the belfry above: no flat sky — the dark underside of the bell frame, a cold moon glow from the louvres at one side
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
glow = np.clip(1 - np.hypot(xx - W * 0.62, yy - H * 0.18) / (W * 0.55), 0, 1) ** 1.6
base = np.array([22, 24, 28], np.float32) + glow[..., None] * np.array([70, 62, 52], np.float32)   # BGR: grey-blue moonlight
rng = np.random.default_rng(3)
planks = cv2.GaussianBlur(rng.normal(0, 1, (H, 1)).repeat(W, 1).astype(np.float32), (0, 0), 3) * 6   # beam grain
base = base + planks[..., None] + cv2.GaussianBlur(rng.normal(0, 6, (H, W)).astype(np.float32), (0, 0), 2)[..., None]
out = I.copy()
for c, R in bells:
    R *= 1.06
    d = np.hypot(xx - c[0], yy - c[1]) / R
    # light from the glow side
    lx, ly = (W * 0.62 - c[0]), (H * 0.18 - c[1]); ln = np.hypot(lx, ly) + 1e-3; lx, ly = lx / ln, ly / ln
    ang = ((xx - c[0]) * lx + (yy - c[1]) * ly) / (R * np.maximum(d, 1e-3))      # cos to the light, per point
    bronze_dark = np.array([16, 28, 44], np.float32); bronze = np.array([34, 66, 104], np.float32); hi = np.array([120, 170, 205], np.float32)
    # lip (0.68…1.0): a thick rounded rim — shaded across its width, lit on the light side
    t = np.clip((d - 0.6) / 0.4, 0, 1); round_ = np.sin(t * np.pi)                # rounded section of the lip
    lip = bronze_dark + (bronze - bronze_dark) * (0.35 + 0.65 * round_)[..., None] * (0.55 + 0.45 * np.clip(ang, -1, 1)[..., None] * 0.9 + 0.45)
    spec = np.clip((ang - 0.55) / 0.45, 0, 1) * np.exp(-((t - 0.45) / 0.18) ** 2)
    lip = lip + (hi - lip) * (spec * 0.85)[..., None]
    # the hollow inside the mouth: dark, the far inner wall catching a little light
    inner = np.array([10, 14, 20], np.float32) + np.array([14, 26, 44], np.float32) * (np.clip(-ang, 0, 1) * (d / 0.6) ** 2)[..., None]
    # the clapper: a small bronze ball in the middle
    dc = np.hypot(xx - c[0] + lx * R * 0.05, yy - c[1] + ly * R * 0.05) / (R * 0.16)
    clap = bronze_dark * 1.2 + (hi * 0.7 - bronze_dark) * np.clip(1 - np.hypot((xx - c[0]) / (R * 0.16) - lx * 0.45, (yy - c[1]) / (R * 0.16) - ly * 0.45), 0, 1)[..., None] ** 2
    bell = np.where((d < 0.6)[..., None], inner, lip)
    bell = np.where((dc < 1)[..., None], clap, bell)
    # a soft dark contact line at the outer edge, anti-aliased
    a = np.clip((1.0 - d) * R / 1.5, 0, 1)
    edge = np.clip(1 - np.abs(d - 0.98) * R / 2.0, 0, 1) * 0.5
    bell = bell * (1 - edge[..., None])
    base = base * (1 - a[..., None]) + bell * a[..., None]
repl = ~bars
m = cv2.GaussianBlur(repl.astype(np.float32), (0, 0), 0.8)
out = I * (1 - m[..., None]) + base * m[..., None]
cv2.imwrite('g_ed.png', np.clip(out, 0, 255).astype(np.uint8))
