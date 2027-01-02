#!/usr/bin/env python3
"""relight7.py [--out=DIR] [SPRITE…] — people round 7 (02.01, review docs/qa/people-pasted-review-r1.md: «flat frontal
studio light, no lit / shade side, no rim against a window, no cast shadow»). From the r6 assets (reshadow.py), per
sprite, with its light from relight7.json:
  1. clean again (reshadow.clean: the r6 contact shadow goes, the figure stays) and the r6 ±4…14 % gradient undone;
  2. directional light: per row, across the body, the side facing the light +lit, the far side shade (−12…−25 %),
     smooth; a warm rim light on the edge(s) where the light is behind the figure; optional top light (billiard lamp),
     green bounce in the shadows, night tint;
  3. overall values: gain / warmth / saturation / contrast / lift; whites capped at the lit floor round the feet
     (the apron may not out-shine the light tiles); painterly softening of the inside where the painting is softer;
  4. shadows: the dark contact spot (reshadow.shadow_layer) + a CAST shadow: the figure's own silhouette (chair
     included) laid onto the floor away from the light (affine: height above the soles → along the floor direction,
     foreshortened by the floor's perspective), dark, fading and softening with distance, peak 0.45 (taps stay on
     the figure: FIGURE_ALPHA_HIT 0.5); optional soft shadow on the wall / door behind (ver_boud);
  5. the canvas grows to hold the shadow on any side: relight7_pads.json → relight7_sync.py (box grows, figure stays).
  Extras: the lantern of ida_door_lantern a warm glow.
  Round 8 (02.01, review docs/qa/people-pasted-review-r2.md), same script, more keys in relight7.json:
  seat {desk_row, cut_row}: the figure sits behind a desk of the PANORAMA — the sprite's own desk and legs go, hands and
  book on the desk stay (ida_lib, now in the reading corner); gap [x0, x1, y0, y1]: holes between the legs (the room
  showed through and read as a furniture leg across the shin) filled with the chair's dark underside; after the hold
  loop: post_gain / post_warm, whites (apron) ×, face ×, shins ×, blur (px, the room's softness); night is a strength;
  erode (px) and, for every figure, a firm silhouette: 100 % inside, the edge 1–1.5 px (no light halo, no see-through
  shins); glow: strength of the lantern glow.
"""
import os, sys, json, numpy as np, cv2
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve().parent
src = (HERE / 'reshadow.py').read_text()
ns = {'__file__': str(HERE / 'reshadow.py'), '__name__': 'reshadow_lib'}
sys_argv = sys.argv; sys.argv = [sys.argv[0]]
exec(compile(src[:src.index('pads, rows_out = {}, []')], 'reshadow.py', 'exec'), ns)
sys.argv = sys_argv
G, SP, meas, pano, clean, soften, compose, shadow_layer, light_side_r6 = (ns[k] for k in
    ('G', 'SP', 'meas', 'pano', 'clean', 'soften', 'compose', 'shadow_layer', 'light_side'))
fc = ns['fc']
CFG = json.loads((HERE / 'relight7.json').read_text())
OUTDIR = next((Path(a[6:]) for a in sys.argv if a.startswith('--out=')), None)
only = [a for a in sys.argv[1:] if not a.startswith('--')]
DARK = np.array([12, 9, 7], np.float32)
RIM = np.array([255, 196, 130], np.float32)


def luma(a): return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def row_coord(core):
    """−1 … +1 across the body, per row (left edge → right edge of that row), smoothed."""
    h, w = core.shape; X = np.zeros((h, w), np.float32)
    xs = np.arange(w, dtype=np.float32)
    rows = np.nonzero(core.any(1))[0]
    L = np.full(h, np.nan); R = np.full(h, np.nan)
    for y in rows:
        c = np.nonzero(core[y])[0]; L[y], R[y] = c.min(), c.max()
    ok = ~np.isnan(L)
    yy = np.arange(h)
    L = np.interp(yy, yy[ok], L[ok]); R = np.interp(yy, yy[ok], R[ok])
    L = nd.gaussian_filter1d(L, 6); R = nd.gaussian_filter1d(R, 6)
    X = (xs[None, :] - (L + R)[:, None] / 2) / np.maximum((R - L)[:, None] / 2, 2)
    return np.clip(X, -1.2, 1.2)


def direct(A, core, c, side6, k6):
    al = A[..., 3:] / 255.0
    X = row_coord(core)
    # undo r6: g6 = 1 + 2 k6 xn side6 over the box-wide xn
    cols = np.nonzero(core.any(0))[0]; x0, x1 = cols.min(), cols.max(); w = core.shape[1]
    xn = np.clip((np.arange(w) - x0) / max(1, x1 - x0), 0, 1) - 0.5
    A[..., :3] /= (1 + 2 * k6 * xn * side6)[None, :, None]
    t = np.clip(X * c['side'], -1, 1)
    s = t * t * (3 - 2 * np.abs(t)) * np.sign(t)                 # smooth, full at the edges
    g = 1 + np.where(s > 0, c['lit'] * s, -c['shade'] * s)      # shade is negative: far side darker
    g = cv2.GaussianBlur(g.astype(np.float32), (0, 0), 3)
    A[..., :3] *= g[..., None]
    if c.get('top'):                                             # a lamp overhead: head and shoulders warmer / lighter
        rows = np.nonzero(core.any(1))[0]; top, bot = rows.min(), rows.max()
        v = np.clip(1 - (np.arange(core.shape[0]) - top) / max(1, 0.35 * (bot - top)), 0, 1)[:, None]
        A[..., 0] *= 1 + c['top'] * v; A[..., 1] *= 1 + 0.7 * c['top'] * v
    r = c.get('rim')
    if r:
        din = nd.distance_transform_edt(core)
        e = np.exp(-din / 1.8) * core
        side = {'both': np.ones_like(X), 'R': np.clip(X + 0.2, 0, 1), 'L': np.clip(-X + 0.2, 0, 1)}[r['sides']]
        if r['sides'] == 'both': side = np.clip(np.abs(X) * 1.2, 0.25, 1)
        m = (e * side * r['k'])[..., None]
        A[..., :3] = A[..., :3] + (RIM - A[..., :3]) * np.clip(m, 0, 0.8)
    return A


def values(A, c, s):
    a = (A[..., 3:] / 255.0 > 0.02).astype(np.float32)
    rgb = A[..., :3]
    if c.get('gain'): rgb *= c['gain']
    if c.get('warm'): rgb[..., 0] += c['warm'] * 0.6; rgb[..., 1] += c['warm'] * 0.15; rgb[..., 2] -= c['warm'] * 0.6
    Y = luma(rgb)[..., None]
    if c.get('sat'): rgb[:] = Y + (rgb - Y) * c['sat']
    if c.get('con') or c.get('lift'):
        m = float(np.median(Y[a[..., 0] > 0])) if (a > 0).any() else 100
        rgb[:] = m + (rgb - m) * c.get('con', 1.0)
        if c.get('lift'): rgb[:] = rgb + (255 - rgb) * c['lift'] * (1 - np.clip(rgb / 160, 0, 1))
    if c.get('green'):                                           # green bounce of the room in the shadows
        sh = np.clip(1 - luma(rgb)[..., None] / 120, 0, 1)
        rgb[..., 1:2] += 255 * c['green'] * 0.25 * sh; rgb[..., 0:1] -= 255 * c['green'] * 0.1 * sh
    if c.get('night'):
        nv = 0.25 * float(c['night']); Y = luma(rgb)[..., None]; rgb[:] = rgb * (1 - nv) + Y * np.array([0.86, 0.98, 1.2]) * nv
    if c.get('cap'):                                             # whites no brighter than the lit floor round the feet
        P = pano(s['vp']); W = P.shape[1]; ppd = W / 360
        fp = s['pitch'] - s['height_deg'] / 2
        y0, y1 = int((90 - (fp + 1)) * ppd), int((90 - (fp - 10)) * ppd)
        hw = max(8, s['width_deg'])
        xs = (np.arange(int((s['yaw'] - hw) * ppd), int((s['yaw'] + hw) * ppd)) + W // 2) % W
        cap = float(np.percentile(fc.luma(P[y0:y1][:, xs]), 97)) * 0.95
        Y = luma(rgb); knee = 0.8 * cap
        Yn = np.where(Y > knee, knee + (cap - knee) * (1 - np.exp(-(Y - knee) / max(1, cap - knee))), Y)
        rgb *= (Yn / np.maximum(Y, 1))[..., None]
    A[..., :3] = np.clip(rgb, 0, 255)
    return A


def painterly(A, core, sig):
    inner = nd.binary_erosion(core, iterations=3)
    b = cv2.GaussianBlur(A[..., :3], (0, 0), sig)
    A[..., :3] = np.where(inner[..., None], b, A[..., :3])
    return A


def cast_layer(core_al, core, s, az, ln, op, M):
    """Cast shadow alpha on a canvas with margins M=(l,t,r,b) around the sprite."""
    h, w = core.shape; l, t, r, b = M; H, W = h + t + b, w + l + r
    ppd = h / s['height_deg']; dist = float(s.get('dist', 4.0))
    rows = np.nonzero(core.any(1))[0]; top, bot = rows.min(), rows.max()
    feet_pitch = s['pitch'] + s['height_deg'] / 2 - bot / ppd
    flat = float(np.clip(np.sin(np.radians(abs(feet_pitch))), 0.1, 0.75))
    sx, sy = np.sin(np.radians(az)), -np.cos(np.radians(az)) * flat   # screen direction per unit of height
    if abs(sy) < 0.08 * flat: sy = 0.08 * flat * (1 if sy >= 0 else -1)
    big = np.zeros((H, W), np.float32); big[t:t + h, l:l + w] = core_al
    B = bot + t
    Mx = np.float32([[1, -ln * sx, ln * sx * B + 0.0], [0, -ln * sy, B * (1 + ln * sy)]])
    # only the part above the soles casts (the silhouette's own rows); x offset of the canvas margin kept
    sh = cv2.warpAffine(big, Mx, (W, H), flags=cv2.INTER_LINEAR, borderValue=0)
    m_px = ppd * np.degrees(1.0 / dist)
    sh = cv2.dilate(sh, np.ones((max(1, int(0.2 * m_px * flat)) | 1, max(1, int(0.05 * m_px)) | 1), np.uint8))
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    fx = (np.nonzero(core[bot - 3:bot + 1].any(0))[0].mean() if core[bot - 3:bot + 1].any() else w / 2) + l
    dd = np.hypot((xx - fx) / max(1e-3, abs(sx) + 1e-3) if abs(sx) > 0.3 else (xx - fx), (yy - B) / max(0.05, flat))
    Lpx = ln * (bot - top)
    tt = np.clip(dd / max(1, Lpx), 0, 1)
    s1 = cv2.GaussianBlur(sh, (0, 0), max(1.0, 0.012 * m_px)); s2 = cv2.GaussianBlur(sh, (0, 0), max(2.0, 0.035 * m_px))
    a = (s1 * (1 - tt) + s2 * tt) * op * (1 - 0.55 * tt)
    return np.clip(a, 0, op)


def wall_layer(core_al, s, c, M):
    h, w = core_al.shape; l, t, r, b = M
    ppd = h / s['height_deg']; m_px = ppd * np.degrees(1.0 / float(s.get('dist', 4.0)))
    big = np.zeros((h + t + b, w + l + r), np.float32); big[t:t + h, l:l + w] = core_al
    dx = int(c['wall']['dx_m'] * m_px)
    Mx = np.float32([[1, 0, dx], [0, 1, -0.02 * m_px]])
    sh = cv2.warpAffine(big, Mx, (big.shape[1], big.shape[0]))
    return cv2.GaussianBlur(sh, (0, 0), max(3.0, 0.05 * m_px)) * c['wall']['op']


def lantern_glow(A, core, M, k=1.0):
    """ida_door_lantern: a warm glow round the brightest small blob (the lantern), beyond the figure only."""
    Y = luma(A[..., :3]) * core
    yy, xx = np.unravel_index(np.argmax(cv2.GaussianBlur(Y.astype(np.float32), (0, 0), 3)), Y.shape)
    l, t, r, b = M; H, W = A.shape[0] + t + b, A.shape[1] + l + r
    gy, gx = np.mgrid[0:H, 0:W].astype(np.float32)
    rad = 0.12 * core.shape[0] * k
    return np.exp(-((gx - xx - l) ** 2 + (gy - yy - t) ** 2) / (2 * rad ** 2)) * min(0.45, 0.28 * k), (yy, xx)


def seat_cut(A, c):
    """the sprite's own desk and everything under it go; on the desk rows only the light things (hands, book) stay."""
    d0, d1 = c['seat']['desk_row'], c['seat']['cut_row']
    Y = luma(A[..., :3])
    keep = np.zeros(A.shape[:2], bool); keep[:d0] = True
    keep[d0:d1] = Y[d0:d1] > 48
    keep = nd.binary_opening(keep, iterations=1) | (np.arange(A.shape[0])[:, None] < d0)
    lab, n = nd.label(keep); big = np.argmax(np.bincount(lab[lab > 0])) if n else 0
    keep &= nd.binary_dilation(lab == big, iterations=2) | (np.arange(A.shape[0])[:, None] < d0)
    A[..., 3] *= cv2.GaussianBlur(keep.astype(np.float32), (0, 0), 0.6)
    return A


def gap_fill(A, c):
    """holes between the legs, per row inside [x0, x1] × [y0, y1], closed with the chair's dark underside."""
    x0, x1, y0, y1 = c['gap']
    al = A[..., 3] > 127
    for y in range(y0, y1):
        xs = np.nonzero(al[y, x0:x1])[0]
        if len(xs) < 2: continue
        a, b = xs.min() + x0, xs.max() + x0
        hole = ~al[y, a:b]
        A[y, a:b][hole] = [34, 24, 18, 255]
    return A


def post(A, core, c):
    rows = np.nonzero(core.any(1))[0]; top, bot = rows.min(), rows.max(); H = max(1, bot - top)
    yy = np.arange(A.shape[0], dtype=np.float32)[:, None]
    rgb = A[..., :3]
    if c.get('post_gain'): rgb *= c['post_gain']
    if c.get('post_warm'): rgb[..., 0] += c['post_warm'] * 0.6; rgb[..., 2] -= c['post_warm'] * 0.6
    if c.get('face'):                                              # the head: the top 13 % of the figure
        v = np.clip((top + 0.16 * H - yy) / (0.04 * H), 0, 1)
        rgb *= (1 - (1 - c['face']) * v)[..., None]
    if c.get('shins'):                                             # the legs: the bottom 18 %
        v = np.clip((yy - (bot - 0.18 * H)) / (0.04 * H), 0, 1)
        rgb *= (1 - (1 - c['shins']) * v)[..., None]
    if c.get('whites'):                                            # the apron: light and unsaturated
        Y = luma(rgb); mx = rgb.max(2); sat = (mx - rgb.min(2)) / np.maximum(mx, 1)
        m = np.clip((Y - 95) / 50, 0, 1) * np.clip((0.35 - sat) / 0.15, 0, 1)
        m = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.5)
        rgb *= (1 - (1 - c['whites']) * m)[..., None]
    if c.get('blur'):
        inner = nd.binary_erosion(core, iterations=1)
        b = cv2.GaussianBlur(rgb, (0, 0), c['blur'])
        rgb[:] = np.where(inner[..., None], b, rgb)
    A[..., :3] = np.clip(rgb, 0, 255)
    return A


def firm(a, erode=0):
    """a firm silhouette: 100 % inside (holes of the body filled), the edge a 1–1.5 px ramp."""
    body = nd.binary_fill_holes(a > 0.5)
    if erode: body = nd.binary_erosion(body, iterations=int(erode))
    inner = nd.binary_erosion(body, iterations=1)
    ramp = np.clip((a - 0.3) / 0.45, 0, 1) * nd.binary_dilation(body, iterations=1)
    out = np.where(inner, 1.0, np.where(body, np.maximum(ramp, 0.6), ramp * 0.6))
    return cv2.GaussianBlur(out.astype(np.float32), (0, 0), 0.5)


pads, report = {}, []
def occlude_pass():
    """--occlude: a figure standing behind something nearer in the painting (martha_porch@VP-ALLEY-2 behind the
    rain barrel) loses the part of the figure and of its shadow that the nearer thing covers: relight7.json 'occlude'
    = polygon in the final asset's pixels. Idempotent (erasing twice changes nothing); runs on the finished assets."""
    for n, c in CFG.items():
        if 'occlude' not in c: continue
        f = G / 'assets/people' / f'{n}.png'; A = np.asarray(Image.open(f).convert('RGBA')).astype(np.float32)
        m = np.zeros(A.shape[:2], np.float32); cv2.fillPoly(m, [np.array(c['occlude'], np.int32)], 1.0)
        m = cv2.GaussianBlur(m, (0, 0), 0.8)
        A[..., 3] *= 1 - m
        Image.fromarray(np.clip(A, 0, 255).astype(np.uint8), 'RGBA').save(f); print('occluded', n)


if '--occlude' in sys.argv:
    occlude_pass(); sys.exit(0)


for s in SP:
    n = s['image']
    if n.startswith('car_') or n not in CFG or (only and n not in only): continue
    c = CFG[n]
    A0 = np.asarray(Image.open(G / 'assets/people' / f'{n}.png').convert('RGBA')).astype(np.float32)
    if c.get('seat'): A0 = seat_cut(A0, c)
    if c.get('gap'): A0 = gap_fill(A0, c)
    m0 = meas(A0, s)
    A, core, soft = clean(A0)
    a_keep = A0[..., 3].astype(np.float32).copy()      # a figure cut by the room's furniture keeps its outline exactly (figure_check cut)
    side6, k0 = light_side_r6(s); k6 = 0.04 + 0.10 * k0
    A = direct(A, core, c, side6, k6)
    A = values(A, c, s)
    # hold the figure to the room: highlights 0.82…1.0 of the painting's, warmth 0…+6 (night −12…−4)
    wlo, whi = (-12 * float(c['night']), -4 * float(c['night'])) if c.get('night') else (0, 6)
    for it in range(6):
        m = meas(A, s); fa = (A[..., 3:] / 255 > 0.02).astype(np.float32); done = True
        if not (wlo <= m['warm'] <= whi):
            d = ((wlo + whi) / 2 - m['warm']) / 2; A[..., 0] += d * fa[..., 0]; A[..., 2] -= d * fa[..., 0]; done = False
        tl = float(np.clip(m['light'], 0.82, 1.0))
        if abs(m['light'] - tl) > 0.01: A[..., :3] *= (tl / m['light']) ** 0.9; done = False
        A = np.clip(A, 0, 255)
        if done: break
    A = post(A, core, c)
    if c.get('soft'): A = painterly(A, core, c['soft'])
    A = soften(A)
    if c.get('feather'):
        al = A[..., 3] / 255; solid = nd.binary_erosion(al > 0.93, iterations=2)
        A[..., 3] = np.where(solid, al, cv2.GaussianBlur(al, (0, 0), c['feather'] * 0.7)) * 255
    if 'cast' not in c and not c.get('glow'): A[..., 3] = a_keep
    A[..., 3] = firm(A[..., 3] / 255.0, c.get('erode', 0)) * 255
    fig_al = A[..., 3] / 255.0
    h, w = core.shape
    cut = 'cast' not in c or meas(A, s)['cut_bottom']   # the desk stands on the rug: it is cut by the canvas only
    # margins for the shadows
    rows = np.nonzero(core.any(1))[0]; top, bot = rows.min(), rows.max(); H = bot - top
    l = t = r = b = 0
    if not cut:
        az, ln = c['cast']['az'], c['cast']['len']
        ppd = h / s['height_deg']; fp = s['pitch'] + s['height_deg'] / 2 - bot / ppd
        flat = float(np.clip(np.sin(np.radians(abs(fp))), 0.1, 0.75))
        ex = abs(np.sin(np.radians(az))) * ln * H * 1.15 + 0.1 * H
        ey = abs(np.cos(np.radians(az))) * ln * H * flat * 1.15 + 0.08 * H
        if np.sin(np.radians(az)) > 0: r = int(ex)
        else: l = int(ex)
        if np.cos(np.radians(az)) < 0: b = int(ey) + int(0.06 * H)
        else: b = int(0.06 * H)
        if c.get('wall'): r = max(r, int(0.1 * H))
    if c.get('glow'): l, t, r, b = max(l, int(0.15 * H)), max(t, int(0.1 * H)), max(r, int(0.15 * H)), max(b, int(0.05 * H))
    M = (l, t, r, b)
    B0 = np.zeros((h + t + b, w + l + r, 4), np.float32); B0[t:t + h, l:l + w] = A
    ppx0, ppy0 = w / s['width_deg'], h / s['height_deg']
    sB = dict(s); sB['width_deg'] = B0.shape[1] / ppx0; sB['height_deg'] = B0.shape[0] / ppy0
    sB['yaw'] = s['yaw'] + ((r - l) / 2) / ppx0; sB['pitch'] = s['pitch'] - ((b - t) / 2) / ppy0
    B = B0
    if not cut:
        ca = cast_layer(fig_al, core, s, c['cast']['az'], c['cast']['len'], c['cast'].get('op', 0.62), M)
        if c.get('wall'): ca = 1 - (1 - ca) * (1 - wall_layer(fig_al, s, c, M))
        for grow in (1.0, 1.15, 1.3, 1.45, 1.6, 1.8):     # the contact spot: the smallest that reads (≥ 0.17 measured)
            cs, _, _ = shadow_layer(np.pad(core, ((0, b), (0, 0))), s, c['side'], 0.5, 0, grow)
            cs = 1 - (1 - cs) ** c.get('contact', 1.0)          # a denser spot where the light is hard (the gate lawn)
            cs_big = np.zeros(B0.shape[:2], np.float32); hh = min(h + b, cs.shape[0]); cs_big[t:t + hh, l:l + w] = cs[:hh]
            B = compose(B0.copy(), 1 - (1 - cs_big) * (1 - ca))
            if meas(B, sB)['shadow'] >= 0.17: break
    if c.get('glow'):
        gl, _ = lantern_glow(A, core, M, float(c['glow']))
        a = B[..., 3] / 255.0; ga = gl * (1 - a); na = a + ga
        warm = np.array([255, 178, 96], np.float32)
        B[..., :3] = (B[..., :3] * a[..., None] + warm * ga[..., None]) / np.maximum(na[..., None], 1e-4); B[..., 3] = na * 255
    # crop to what is there (at least the original canvas)
    al = B[..., 3] > 2
    ys, xs = np.nonzero(al)
    y0, y1 = min(ys.min(), t), max(ys.max() + 1, t + h); x0, x1 = min(xs.min(), l), max(xs.max() + 1, l + w)
    B = B[y0:y1, x0:x1]
    pl, pt, pr, pb = l - x0, t - y0, (x1 - l - w), (y1 - t - h)
    s2 = dict(s); ppx, ppy = w / s['width_deg'], h / s['height_deg']
    s2['width_deg'] = B.shape[1] / ppx; s2['height_deg'] = B.shape[0] / ppy
    s2['yaw'] = s['yaw'] + ((pr - pl) / 2) / ppx; s2['pitch'] = s['pitch'] - ((pb - pt) / 2) / ppy
    if (pl, pt, pr, pb) != (0, 0, 0, 0):
        pads[n] = {'l': int(pl), 't': int(pt), 'r': int(pr), 'b': int(pb), 'w_px': w, 'h_px': h}
    m1 = meas(B, s2)
    f = lambda m: f"{m['light']:.2f} / {m['warm']:+5.1f} / {m['sharp']:.2f} / {m['shadow']:.2f}"
    print(f"| {n} | {f(m0)} | {f(m1)} | pads {pl},{pt},{pr},{pb} |", flush=True)
    Image.fromarray(np.clip(B, 0, 255).astype(np.uint8), 'RGBA').save((OUTDIR or G / 'assets/people') / f'{n}.png')
pj = (OUTDIR / 'pads.json') if OUTDIR else HERE / 'relight7_pads.json'
old = json.loads(pj.read_text()) if pj.exists() else {}
old.update(pads); pj.write_text(json.dumps(old, indent=1) + '\n')
