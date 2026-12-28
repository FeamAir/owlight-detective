#!/usr/bin/env python3
"""post13.py KIT LAYDIR — zone 13 (artist 2): touches on the layfix layers of VP-OBS-1 after QA r3 (in place).
- table_light: built from the kit's lit blockout (patch.png), highlights rolled off — the blurred points read
  (QA: «пересвеченный круг стола-экрана»);
- globe_pins: cut to the globe's outline (the dark disc in the painting, its convex hull) — no pin outside it;
- globe_face L / N: a real small owl drawn in gilt with engraved lines in the blockout owl's box (same place, same
  size, facing as it faces; finishing pass 28.12);
- scope_lens: the glint less saturated and a little transparent (glass, not a ball)."""
import sys, numpy as np, cv2
from PIL import Image
K, D = sys.argv[1:3]
rd = lambda p, m="RGBA": np.asarray(Image.open(p).convert(m)).astype(np.float32)
sv = lambda a, p: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA").save(p)

n = "obs_table_light_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); P = rd(f"{K}/{n}/patch.png", "RGB"); al = rd(f"{K}/{n}/alpha.png", "L")
P = cv2.resize(P, (L.shape[1], L.shape[0])); x = P / 255.0
x = np.minimum(x, 0.5 + np.maximum(x - 0.5, 0) / (1 + 3 * np.maximum(x - 0.5, 0)))   # roll off
x = (0.85 * x + 0.15 * x.mean(-1, keepdims=True)) * np.array([1.0, 0.95, 0.85]) * 0.85
bl = cv2.GaussianBlur(x, (0, 0), 3)                         # the blurred points: local contrast ×6 (28.12)
x = np.clip(bl + (x - bl) * 6.0, 0, 1)
L[..., :3] = x * 255; L[..., 3] = cv2.resize(al, (L.shape[1], L.shape[0])); sv(L, f"{D}/{n}.png")

n = "obs_globe_pins_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); B = rd(f"{K}/{n}/painted.png", "RGB"); B = cv2.resize(B, (L.shape[1], L.shape[0]))
d = (B.mean(-1) < np.percentile(B.mean(-1), 45)).astype(np.uint8)
k, lab, st, _ = cv2.connectedComponentsWithStats(d)
big = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]); ys, xs = np.nonzero(lab == big)
hull = cv2.convexHull(np.stack([xs, ys], 1).astype(np.int32)); m = np.zeros(d.shape, np.uint8); cv2.fillConvexPoly(m, hull, 1)
m = cv2.GaussianBlur(cv2.erode(m, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0)
L[..., 3] *= m; sv(L, f"{D}/{n}.png")

def owl(Lr, Ln):
    """A small engraved gilt owl drawn in the blockout owl's own box (same place, same size), facing as it faces:
    body, round head with ear tufts, facial disc, two eyes, beak, a wing line, the branch under it."""
    a = Lr[..., 3] > 128; c = Lr[..., :3]; lum = c.mean(-1)
    yel = a & (c[..., 0] > c[..., 2] * 1.3) & (lum > 60)
    ys, xs = np.nonzero(yel)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    bkm = a & (c[..., 0] > c[..., 1] * 1.6) & (lum > 40); bk_x = np.nonzero(bkm)[1]   # the orange beak
    face = -1 if (len(bk_x) and bk_x.mean() < (x0 + x1) / 2) else 1          # the beak's side
    S = 6; H, W = Lr.shape[:2]
    m = np.zeros((H * S, W * S), np.uint8); ln = np.zeros_like(m)
    X0, X1, Y0, Y1 = x0 * S, (x1 + 1) * S, y0 * S, (y1 + 1) * S; bw, bh = X1 - X0, Y1 - Y0
    cx = (X0 + X1) // 2
    cv2.ellipse(m, (cx, Y0 + int(bh * 0.62)), (int(bw * 0.36), int(bh * 0.3)), 0, 0, 360, 255, -1)        # body
    hr = int(min(bw * 0.33, bh * 0.2)); hc = (cx + face * int(bw * 0.16), Y0 + int(bh * 0.08) + hr)   # head turned to its side
    cv2.circle(m, hc, hr, 255, -1)                                                                          # head
    for sgn in (-1, 1):                                                                                      # tufts
        tx = hc[0] + sgn * int(hr * 0.6)
        cv2.fillPoly(m, [np.array([[tx - int(hr * 0.3), hc[1] - int(hr * 0.6)], [tx + int(hr * 0.3), hc[1] - int(hr * 0.6)],
                                   [tx + sgn * int(hr * 0.15), Y0]], np.int32)], 255)
    t = max(2, S // 2)
    cv2.ellipse(ln, (hc[0] + face * int(hr * 0.3), hc[1] + int(hr * 0.1)), (int(hr * 0.62), int(hr * 0.7)), 0, 0, 360, 255, t)   # facial disc
    for sgn in (-1, 1):
        cv2.circle(ln, (hc[0] + face * int(hr * 0.3) + sgn * int(hr * (0.3 if sgn == face else 0.36)), hc[1]),
                   max(2, int(hr * (0.24 if sgn == face else 0.18))), 255, -1)                              # eyes, 3/4 turn
    bk = hc[0] + face * int(hr * 0.72)                                                                       # beak to its side
    beak = np.array([[bk, hc[1] + int(hr * 0.05)], [bk + face * int(hr * 0.55), hc[1] + int(hr * 0.3)],
                     [bk, hc[1] + int(hr * 0.5)]], np.int32)
    cv2.fillPoly(m, [beak], 255); cv2.fillPoly(ln, [beak], 160)                                              # beak
    cv2.ellipse(ln, (cx - face * int(bw * 0.06), Y0 + int(bh * 0.62)), (int(bw * 0.22), int(bh * 0.22)), 0,
                -60 if face > 0 else 60, 120 if face > 0 else 240, 255, t)                                   # wing
    by = Y0 + int(bh * 0.93)
    cv2.line(m, (X0, by - face * int(bh * 0.04)), (X1, by + face * int(bh * 0.04)), 255, max(3, int(bh * 0.05)))   # branch
    m = cv2.resize(m.astype(np.float32), (W, H), interpolation=cv2.INTER_AREA) / 255
    ln = cv2.resize(ln.astype(np.float32), (W, H), interpolation=cv2.INTER_AREA) / 255
    gilt = np.array([178, 138, 72], np.float32) * (0.85 + 0.15 * np.random.default_rng(3).random((H, W, 1)))
    rgb = gilt * (1 - 0.75 * ln[..., None])
    edge = np.clip(cv2.dilate(m, np.ones((3, 3), np.uint8)) - m, 0, 1)                                   # engraved rim
    al = np.clip(np.maximum(m, edge * 0.8), 0, 1)
    rgb = rgb * (1 - edge[..., None] * 0.7)
    out = np.zeros_like(Lr); out[..., :3] = rgb; out[..., 3] = al * 255
    sv(out, Ln)


for f in ("l", "n"):
    n = f"obs_globe_face_{f}_at_VP-OBS-1"
    Lr = rd(f"{D}/{n}.png"); P = cv2.resize(rd(f"{K}/{n}/patch.png", "RGB"), (Lr.shape[1], Lr.shape[0]))
    A = cv2.resize(rd(f"{K}/{n}/alpha.png", "L"), (Lr.shape[1], Lr.shape[0]))
    owl(np.dstack([P, A]), f"{D}/{n}.png")             # from the kit's blockout owl (place, size, facing)

n = "obs_scope_lens_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); c = L[..., :3]
L[..., :3] = (0.45 * c + 0.55 * c.mean(-1, keepdims=True)) * np.array([0.95, 1.0, 1.05]); L[..., 3] *= 0.8
sv(L, f"{D}/{n}.png")
print("ok")

# scope_aimed (QA zone13-paint-r1 С-1, 28.12): the roof slit behind the aimed tube came out bright blue while the
# panorama's slits are pale; the tube carried blue / rainbow glints. Slit → the panorama's own slit tone (the pale,
# unsaturated pixels of the painted crop), lit as it is; every other off-hue pixel → brass at its own brightness.
n = "obs_scope_aimed_at_VP-OBS-1"
L = rd(f"{D}/{n}.png"); Pn = cv2.resize(rd(f"{K}/{n}/painted.png", "RGB"), (L.shape[1], L.shape[0]))
hsv = cv2.cvtColor(np.clip(L[..., :3], 0, 255).astype(np.uint8), cv2.COLOR_RGB2HSV).astype(np.float32)
hue, sat, val = hsv[..., 0], hsv[..., 1], hsv[..., 2]
a = L[..., 3] > 8
off = a & (sat > 40) & ((hue > 30) & (hue < 165))                # not orange / brass / red-brown
blue = a & (hue > 85) & (hue < 135) & (sat > 60)                 # the sky in the slit: saturated blue, in blocks
slit = cv2.morphologyEx(blue.astype(np.uint8), cv2.MORPH_OPEN, np.ones((7, 7), np.uint8)).astype(bool)
slit = cv2.dilate(slit.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool) & blue
pl = Pn.mean(-1); ps = Pn.max(-1) - Pn.min(-1)
pale = (pl > np.percentile(pl, 97)) & (ps < 40)
sc = np.median(Pn[pale], 0) if pale.sum() > 20 else np.array([196, 200, 204], np.float32)
lum = L[..., :3].mean(-1, keepdims=True)
L[..., :3] = np.where(slit[..., None], sc * np.clip(lum / max(float(lum[slit].max()) if slit.any() else 1, 1) * 1.1, 0.55, 1.0), L[..., :3])
glint = (a & (((hue > 28) & (hue < 168)) | ((sat < 60) & (val > 90)))) & ~slit   # blue/lilac/rainbow, silvery bands
brass = np.array([1.0, 0.74, 0.42], np.float32)
L[..., :3] = np.where(glint[..., None], lum * brass * 1.15, L[..., :3])
L[..., :3] = np.where((a & ~slit)[..., None], L[..., :3] * 0.85, L[..., :3])   # the tube as dark as the painted one
sv(L, f"{D}/{n}.png")
print("scope_aimed: slit px", int(slit.sum()), "glints px", int(glint.sum()), "slit tone", sc.round())
