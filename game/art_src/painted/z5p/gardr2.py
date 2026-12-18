"""GARD-1 day, QA zone5-paint r2 №1: traces of the dusk painting in the day twin.

  python3 gardr2.py DAY.jpg DUSK.jpg OUT.png

- finials: the dusk's cream caps graded to day came out blown white with a grey halo — they read as lit lamps.
  Repainted as matt limestone on the dusk silhouette (top-lit, shaded underside, grain); halo → the row's sky;
- hedge: the dark dusk hedge faces, amplified by the grade, show big JPEG blocks — de-blocked, then the leaf
  grain of the lit face left of the gate is laid back on (mirrored tiles);
- lawn: grey blots on the lawns (desaturated patches from the flux pass) → the lawn's own green, texture kept.
"""
import sys

import cv2
import numpy as np

day, dusk, out = sys.argv[1:4]
A = cv2.imread(day)
D = cv2.imread(dusk)
H, W = A.shape[:2]
Lab = cv2.cvtColor(A, cv2.COLOR_BGR2LAB).astype(np.float32)
DL = cv2.cvtColor(D, cv2.COLOR_BGR2LAB).astype(np.float32)
rng = np.random.default_rng(66)

# ---------- finials ----------
for x0, x1 in [(1790, 1930), (2170, 2310)]:
    y0, y1 = 830, 930
    sl = np.s_[y0:y1, x0:x1]
    sil = (DL[sl][..., 0] > 120).astype(np.uint8)
    sil = cv2.morphologyEx(sil, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    a = Lab[sl]
    yrow = np.arange(y0, y1)[:, None]
    hedge = (a[..., 1] < 126) & (a[..., 2] > 130) & (a[..., 0] < 150) & (yrow >= 900) & (sil == 0)
    # sky of these rows: just left of the left finial / right of the right one, above the hedge
    sx = slice(1590, 1650) if x0 < 2000 else slice(2340, 2400)  # clear of the lamp
    sky = np.median(Lab[y0:y1, sx], axis=1)  # per row
    hh, ww = sil.shape
    yy, xx = np.mgrid[0:hh, 0:ww].astype(np.float32)
    ys, xs = np.where(sil > 0)
    top, bot = ys.min(), ys.max()
    cx = xs.mean()
    v = (yy - top) / max(bot - top, 1)               # 0 top … 1 bottom
    u = (xx - cx) / ((xs.max() - xs.min()) / 2 + 1)  # -1 … 1
    # matt limestone: lit from above and a little from the right (morning sun SE), darker under the rim
    L = 196 - 40 * v + 12 * u - 30 * np.clip(np.abs(u) - 0.6, 0, 1)
    # the cap's step (the dusk silhouette is a cap on a plinth): a darker band where it narrows
    width = sil.sum(1).astype(np.float32)
    dw = np.r_[0, np.diff(width)]
    band = np.zeros(hh, np.float32)
    band[np.abs(dw) > 6] = 1
    band = cv2.GaussianBlur(band[:, None], (1, 0), 0, sigmaY=2)[:, 0] if False else np.convolve(band, np.ones(5) / 5, "same")
    L = L - 22 * band[:, None]
    L = L + rng.normal(0, 3.0, L.shape).astype(np.float32)
    L = cv2.GaussianBlur(L, (0, 0), 0.8)
    st = np.stack([L, np.full_like(L, 129), np.full_like(L, 137)], -1)
    al = cv2.GaussianBlur(sil.astype(np.float32), (0, 0), 0.9)[..., None]
    # halo → sky filled in from the box border (continuous with the sky around it)
    hm = ((~hedge) & (cv2.dilate(sil, np.ones((41, 41), np.uint8)) > 0)).astype(np.uint8) * 255
    hm[:2] = 0; hm[-2:] = 0; hm[:, :2] = 0; hm[:, -2:] = 0
    crop = cv2.cvtColor(np.clip(a, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR)
    filled = cv2.cvtColor(cv2.inpaint(crop, hm, 9, cv2.INPAINT_TELEA), cv2.COLOR_BGR2LAB).astype(np.float32)
    base = np.where(hedge[..., None], a, filled)
    Lab[sl] = st * al + base * (1 - al)

# ---------- hedge de-block ----------
# hedge faces: west section, east section (lit faces next to the gate are fine)
HEDGE = [(1225, 880, 1712, 1300), (2165, 880, 2935, 1300)]
# leaf grain: high-pass of the lit faces beside the gate, laid down as random overlapping patches (no repeat lines)
dons = [A[935:1240, 1765:1925].astype(np.float32), A[935:1240, 2175:2370].astype(np.float32)]
hps = [d - cv2.GaussianBlur(d, (0, 0), 4) for d in dons]
P = 64
win = np.outer(np.hanning(P), np.hanning(P)).astype(np.float32)[..., None]
TH, TW = 440, 800
acc = np.zeros((TH + P, TW + P, 3), np.float32)
wsum = np.zeros((TH + P, TW + P, 1), np.float32)
for ty in range(0, TH, P // 2):
    for tx in range(0, TW, P // 2):
        hpd = hps[rng.integers(len(hps))]
        sy = rng.integers(0, hpd.shape[0] - P)
        sx_ = rng.integers(0, hpd.shape[1] - P)
        pt = hpd[sy:sy + P, sx_:sx_ + P]
        if rng.random() < 0.5:
            pt = pt[:, ::-1]
        acc[ty:ty + P, tx:tx + P] += pt * win
        wsum[ty:ty + P, tx:tx + P] += win
tile = (acc / np.maximum(wsum, 1e-3))[P // 2:P // 2 + TH, P // 2:P // 2 + TW] * 1.4  # overlap-add loses amplitude
for x0, y0, x1, y1 in HEDGE:
    sl = np.s_[y0:y1, x0:x1]
    a = Lab[sl]
    green = ((a[..., 1] < 127) & (a[..., 2] > 129) & (a[..., 0] > 40)).astype(np.uint8)
    green = cv2.morphologyEx(green, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    green = cv2.morphologyEx(green, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
    # not the plaque, its post, the lamp post
    for kx0, ky0, kx1, ky1 in [(2390, 1020, 2515, 1110), (2425, 1100, 2480, 1300), (1700, 680, 1760, 1300)]:
        ix0, iy0, ix1, iy1 = max(kx0, x0) - x0, max(ky0, y0) - y0, min(kx1, x1) - x0, min(ky1, y1) - y0
        if ix1 > ix0 and iy1 > iy0:
            green[iy0:iy1, ix0:ix1] = 0
    # only the hedge itself: above its base line on the lawn
    gx = np.arange(x0, x1)
    if x0 < 2000:
        yb = 1100 + (gx - 1225) / (1712 - 1225) * 180
    else:
        yb = 1270 - (gx - 2165) / (2880 - 2165) * 220
    green[np.arange(y0, y1)[:, None] > yb[None, :] - 4] = 0
    green = cv2.erode(green, np.ones((5, 5), np.uint8))
    crop = A[sl]
    dn = cv2.fastNlMeansDenoisingColored(crop, None, 9, 9, 7, 21).astype(np.float32)
    dn = cv2.GaussianBlur(dn, (0, 0), 2.0)  # no 8-px block edges left
    t = tile[: y1 - y0, : x1 - x0]
    new = dn + t * 0.8
    m = cv2.GaussianBlur(green.astype(np.float32), (0, 0), 2)[..., None]
    nl = cv2.cvtColor(np.clip(new, 0, 255).astype(np.uint8), cv2.COLOR_BGR2LAB).astype(np.float32)
    Lab[sl] = nl * m + a * (1 - m)

# ---------- lawn blots ----------
lo = 1080
a = Lab[lo:]
chroma = np.hypot(a[..., 1] - 128, a[..., 2] - 128)
green = (a[..., 1] < 122) & (a[..., 2] > 132)
gfrac = cv2.GaussianBlur(green.astype(np.float32), (0, 0), 30)
grey = (chroma < 12) & (a[..., 0] > 30) & (a[..., 0] < 140)
# not the paths and their edging stones: light, colourless, long → keep a 45 px margin round them
path = ((chroma < 15) & (a[..., 0] > 145)).astype(np.uint8)
path = cv2.morphologyEx(path, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
path = cv2.dilate(path, np.ones((91, 91), np.uint8)) > 0
# not the hedge: above its base line (west section 1225→1712, east section 2165→2935)
xx = np.arange(W)[None, :].astype(np.float32)
yy = np.arange(lo, H)[:, None].astype(np.float32)
base = np.full(W, -1.0, np.float32)
xw = np.arange(1200, 1730); base[xw] = 1100 + (xw - 1225) / (1712 - 1225) * 180 + 15
xe = np.arange(2150, 2950); base[xe] = 1270 - (xe - 2165) / (2880 - 2165) * 220 + 15
above = yy < base[None, :]
blot = grey & (gfrac > 0.3) & ~path & ~above
for bx0, by0, bx1, by1 in [(1000, 1085, 1180, 1200), (2950, 1110, 3062, 1225)]:  # grey slabs by the trunks' feet
    blot[by0 - lo:by1 - lo, bx0:bx1] |= grey[by0 - lo:by1 - lo, bx0:bx1]
blot = cv2.morphologyEx(blot.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
blot = cv2.dilate(blot, np.ones((9, 9), np.uint8)).astype(np.float32)
bm = cv2.GaussianBlur(blot, (0, 0), 6)
# local lawn colour: green pixels only, wide blur
gw = cv2.GaussianBlur(green.astype(np.float32), (0, 0), 40) + 1e-3
loc = np.stack([cv2.GaussianBlur(a[..., k] * green, (0, 0), 40) / gw for k in range(3)], -1)
glob = np.median(a[green], axis=0)
few = (gw < 0.08)[..., None]
loc = np.where(few, glob, loc)  # hardly any lawn nearby: the lawns' own median colour
Lw = loc[..., 0] + (a[..., 0] - cv2.GaussianBlur(a[..., 0], (0, 0), 6)) * 1.2  # lawn level, the blot's own grain
newl = np.stack([Lw, loc[..., 1], loc[..., 2]], -1)
Lab[lo:] = newl * bm[..., None] + a * (1 - bm[..., None])
print("lawn blot px:", int(blot.sum()))

cv2.imwrite(out, cv2.cvtColor(np.clip(Lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR))
