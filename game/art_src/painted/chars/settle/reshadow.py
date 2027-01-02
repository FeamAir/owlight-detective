#!/usr/bin/env python3
"""reshadow.py [--dry] [SPRITE…] — people pass r6 (01.01, owner: «she still reads as a cut-out»): the contact shadow
and the light of every painted figure redone. Clara (car_*) is not touched.

The old shadow was one big flat disc (alpha ≈ 0.8 over the whole width of the canvas): over the hall's checker it read
as a tan spotlight, not a shadow. Per sprite, from the current asset:
  1. clean — the figure alone: the solid body (alpha ≥ 0.93, the old disc stays under 0.9), its anti-aliased edge kept
     only within ~2 px of it (wider for figures painted soft); around the feet strictly 2 px, so the old disc and the
     pale fringe of the render's background go; specks away from the body go;
  2. light — from the painting round the figure (the ring at the figure's height, left vs right): the side facing the
     brighter side a little lighter, the far side darker (±4…14 %), then highlights / warmth held to the painting
     (figure_check.measure: light 0.92…1.04 — a touch darker than before —, warmth −2…+6 — a touch warmer);
  3. edge — softened ~1 px (premultiplied blur on the outline only, inside stays as painted);
  4. shadow — a soft DARK contact shadow: a tight core under each sole / chair foot (peak 0.7, falls off fast) and a
     faint ambient ellipse the size of the footprint (peak 0.34), flattened by the floor's perspective (ratio =
     sin of the feet's depression angle) and shifted a little away from the light. Colour near black, so it only
     darkens the floor under it. None where the figure is cut by furniture at its bottom (figure_check cut_bottom).
  If the shadow needs rows below the canvas, the canvas is padded; the sprite's box (height, pitch) grows by exactly
  those rows, the figure itself stays where it was (pad.json → sync).
"""
import sys, json, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
G = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(G / 'tools'))
import figure_check as fc, pano_geom as pg, obj_match as om
cfg = om.load_config(om.CONFIG)['figure']
dry = '--dry' in sys.argv
OUTDIR = next((Path(a[6:]) for a in sys.argv if a.startswith('--out=')), None)   # preview: write there, not to assets
only = [a for a in sys.argv[1:] if not a.startswith('--')]
SP = yaml.safe_load((G / 'data/world/people_sprites.yaml').read_text())['sprites']
VP = pg.viewpoints(); P = {}
DARK = np.array([12, 9, 7], np.float32)
NO_SHADOW = set()                       # (none: julian_bil's left foot stands on the floor beside the table's corner)


def pano(v):
    if v not in P: P[v] = pg.load_pano(G / 'assets/pano' / f"{VP[v]}.jpg", fc.PANO_W)
    return P[v]


def meas(A, s):
    return fc.measure(pano(s['vp']), np.clip(A, 0, 255).astype(np.uint8), s, cfg)


def light_side(s):
    """+1: brighter to the figure's screen right, −1: left; strength 0…1 (log ratio of the rings)."""
    Pn = pano(s['vp']); W = Pn.shape[1]; ppd = W / 360
    L = fc.luma(Pn)
    y0 = int((90 - (s['pitch'] + s['height_deg'] / 2)) * ppd); y1 = int((90 - (s['pitch'] - s['height_deg'] / 2)) * ppd)
    def strip(a, b):
        xs = (np.arange(int((s['yaw'] + a) * ppd), int((s['yaw'] + b) * ppd)) + W // 2) % W
        return float(np.percentile(L[max(0, y0):y1][:, xs], 75))
    hw = s['width_deg'] / 2
    feet = s['pitch'] - s['height_deg'] / 2
    y0 = int((90 - min(85, feet + 60)) * ppd); y1 = int((90 - (feet + 4)) * ppd)
    def strip(a, b):
        xs = (np.arange(int((s['yaw'] + a) * ppd), int((s['yaw'] + b) * ppd)) + W // 2) % W
        return float(np.percentile(L[max(0, y0):y1][:, xs], 97))
    l, r = strip(-70, -hw), strip(hw, 70)
    lr = np.log(max(r, 1) / max(l, 1))
    return (1 if lr > 0 else -1), float(min(1.0, abs(lr) / 0.5))


def clean(A):
    al = A[..., 3] / 255.0; h, w = al.shape
    core = al >= 0.93
    lab, k = nd.label(core)
    if k > 1:
        sz = nd.sum(core, lab, range(1, k + 1)); main = lab == (1 + int(np.argmax(sz)))
        near = nd.binary_dilation(main, iterations=4)
        for i, z in enumerate(sz, 1):
            if (lab == i).any() and not (lab == i)[near].any() and z < 300: core[lab == i] = False
    rows = np.nonzero(core.any(1))[0]; bot = rows.max(); top = rows.min()
    d, (iy, ix) = nd.distance_transform_edt(~core, return_indices=True)
    # how soft the painted edge is: mid-alpha pixels outside the core per core outline pixel (above the feet zone)
    up = np.zeros_like(core); up[:int(bot - 0.15 * (bot - top))] = True
    outline = (core & ~nd.binary_erosion(core)) & up
    mid = (al > 0.35) & (al < 0.93) & (d < 8) & up
    soft = float(np.clip(mid.sum() / max(1, outline.sum()), 1.0, 4.0))
    reach = np.full_like(al, 1.2 + soft)
    feet = np.zeros_like(core); feet[int(bot - 0.12 * (bot - top)):] = True
    reach[feet] = 2.0
    wgt = np.clip((reach - d) / 1.2, 0, 1)
    wgt[(d > 1.5) & (al < 0.25)] = 0                 # a faint veil (the render's background) off the outline
    A = A.copy(); A[..., 3] = al * wgt * 255
    # edge colour from the body, not from the render's pale background (no light fringe): the nearest solid pixel,
    # blended with the pixel's own colour by how solid it is
    near = A[iy, ix, :3]; t = np.clip((al - 0.3) / 0.63, 0, 1)[..., None]
    A[..., :3] = np.where(core[..., None], A[..., :3], near * (1 - t) + A[..., :3] * t)
    return A, core, soft


def relight(A, core, side, k):
    h, w = core.shape
    cols = np.nonzero(core.any(0))[0]; x0, x1 = cols.min(), cols.max()
    xn = np.clip((np.arange(w) - x0) / max(1, x1 - x0), 0, 1) - 0.5        # −0.5 … 0.5 across the body
    g = 1 + 2 * k * xn * side
    A = A.copy(); A[..., :3] *= g[None, :, None]
    return A


def soften(A):
    al = A[..., 3] / 255.0
    solid = cv2.erode((al > 0.93).astype(np.uint8), np.ones((5, 5))) > 0
    pre = A[..., :3] * al[..., None]
    pb = cv2.GaussianBlur(pre, (0, 0), 0.9); ab = cv2.GaussianBlur(al, (0, 0), 0.9)
    rgb = np.where(solid[..., None], A[..., :3], pb / np.maximum(ab[..., None], 1e-4))
    a = np.where(solid, al, ab)
    A = A.copy(); A[..., :3] = rgb; A[..., 3] = a * 255
    return A


def shadow_layer(core, s, side, k, pad_rows=0, grow=1.0):
    """alpha (h+pad, w) of the contact shadow for a figure whose solid body is `core`."""
    h, w = core.shape; H = h + pad_rows
    ppd = h / s['height_deg']                                     # sprite px per degree (before padding)
    dist = float(s.get('dist', 4.0))
    rows = np.nonzero(core.any(1))[0]; bot = rows.max(); top = rows.min()
    feet_pitch = s['pitch'] + s['height_deg'] / 2 - bot / ppd      # pitch of the soles
    flat = float(np.clip(np.sin(np.radians(abs(feet_pitch))), 0.12, 0.7))
    m_px = ppd * np.degrees(1.0 / dist)                           # one metre on the floor, across, in sprite px
    band = max(4, int(0.08 * m_px))
    fb = core.copy(); fb[:bot - band] = False
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    fcols = np.nonzero(fb.any(0))[0]
    # contact: the feet's own footprint, squashed flat onto the floor at the sole line, spread a little and blurred —
    # dark right under the soles, gone within a few centimetres
    strip = fb[bot - band:bot + 1].astype(np.float32)
    hf = bot - top                                                # the figure's height in px
    fh = max(2, int(round(band * 0.45)), int(hf / 45))
    fp = cv2.resize(strip, (w, fh), interpolation=cv2.INTER_AREA)
    c = np.zeros((H, w), np.float32); y1 = min(H, bot + 2); c[y1 - fh:y1] = fp[:fh - max(0, bot + 2 - H)] if y1 - fh >= 0 else 0
    sp = max(3, int(0.03 * m_px)) | 1
    c = cv2.dilate(c, np.ones((max(1, sp // 3), sp), np.uint8))
    c = cv2.GaussianBlur(c, (0, 0), sigmaX=max(1.2, 0.022 * m_px), sigmaY=max(1.0, 0.022 * m_px * flat))
    c = 0.85 * np.clip(c / max(1e-4, c.max()), 0, 1) ** 0.7
    # ambient: the footprint, a little away from the light, fading out fast
    cx = (fcols.min() + fcols.max()) / 2; span = (fcols.max() - fcols.min()) / 2
    rx = span + 0.12 * m_px; ry = max(2.5, rx * flat, hf / 14)      # far figures: a small soft smudge, not a hairline
    ry = min(ry * grow, hf / 8)
    cx -= side * (0.15 + 0.2 * k) * rx; rxx = rx * (1 + 0.2 * k)
    cy = bot - 0.25 * ry
    r2 = ((xx - cx) / rxx) ** 2 + ((yy - cy) / ry) ** 2
    amb = min(0.75, 0.55 * grow) * np.exp(-2.0 * r2) * np.clip((2.4 - r2) / 0.6, 0, 1)
    sa = 1 - (1 - c) * (1 - amb)
    sa = cv2.GaussianBlur(sa, (0, 0), 0.8) * np.clip((H - 1 - yy) / 4.0, 0, 1)   # no hard cut at the canvas edge
    return sa, bot, ry


def compose(A, sa):
    a = A[..., 3] / 255.0; na = a + sa * (1 - a)
    out = A.copy()
    out[..., :3] = (A[..., :3] * a[..., None] + DARK * (sa * (1 - a))[..., None]) / np.maximum(na[..., None], 1e-4)
    out[..., 3] = na * 255
    return out


pads, rows_out = {}, []
for s in SP:
    n = s['image']
    if n.startswith('car_') or (only and n not in only): continue
    A0 = np.asarray(Image.open(G / 'assets/people' / f'{n}.png').convert('RGBA')).astype(np.float32)
    m0 = meas(A0, s)
    A, core, soft = clean(A0)
    side, k0 = light_side(s); k = 0.04 + 0.10 * k0
    A = relight(A, core, side, k)
    A = soften(A)
    m = meas(A, s)
    cut = m['cut_bottom'] or n in NO_SHADOW
    pad = 0
    if not cut:
        B = A
        for grow in (1.0, 1.15, 1.3, 1.45, 1.6):      # the smallest shadow that still reads as contact (≥ 0.17 measured)
            sa, bot, ry = shadow_layer(core, s, side, k0, 0, grow)
            need = min(int(np.ceil(bot + 1.45 * ry + 3)), int(bot + max(6, 0.07 * (bot - core.any(1).argmax())))) - B.shape[0]
            pad = max(0, need)
            A = np.concatenate([B, np.zeros((pad, B.shape[1], 4), np.float32)], 0) if pad else B
            if pad: sa, bot, ry = shadow_layer(core, s, side, k0, pad, grow)
            A = compose(A, sa)
            st = dict(s)
            if pad:
                dh = pad * s['height_deg'] / core.shape[0]; st['height_deg'] += dh; st['pitch'] -= dh / 2
            if meas(A, st)['shadow'] >= 0.17: break
    s2 = dict(s)
    if pad:
        dh = pad * s['height_deg'] / core.shape[0]
        s2['height_deg'] = s['height_deg'] + dh; s2['pitch'] = s['pitch'] - dh / 2
        pads[n] = {'rows': pad, 'old_h_px': core.shape[0], 'dh_deg': round(dh, 4)}
    # highlights / warmth / sharpness against the painting, as the player sees it (with the shadow)
    for it in range(8):
        m = meas(A, s2); a = (A[..., 3:] / 255 > 0.02).astype(np.float32); done = True
        if not (-2 <= m['warm'] <= 6):
            d = (2 - m['warm']) / 2; A[..., 0] += d * a[..., 0]; A[..., 2] -= d * a[..., 0]; done = False
        t = float(np.clip(m['light'], 0.92, 1.04))
        if abs(m['light'] - t) > 0.01:
            A[..., :3] *= (t / m['light']) ** 0.9; done = False
        if np.isfinite(m['sharp']) and m['sharp'] > 2.4:
            if m['sharp_fig'] > m['sharp_ring']: A[..., :3] = cv2.GaussianBlur(A[..., :3], (0, 0), 0.5 + 0.3 * it)
            else:
                b = cv2.GaussianBlur(A[..., :3], (0, 0), 1.0); A[..., :3] = A[..., :3] + 0.6 * (A[..., :3] - b)
            done = False
        A = np.clip(A, 0, 255)
        if done: break
    m1 = meas(A, s2)
    f = lambda m: f"{m['light']:.2f} / {m['warm']:+5.1f} / {m['sharp']:.2f} / {m['shadow']:.2f}"
    print(f"| {n} | {f(m0)} | {f(m1)} | side {'R' if side > 0 else 'L'} {k:.2f} | soft {soft:.1f} | {'cut' if cut else 'shadow'} | pad {pad} |", flush=True)
    if not dry: Image.fromarray(np.clip(A, 0, 255).astype(np.uint8), 'RGBA').save((OUTDIR or G / 'assets/people') / f'{n}.png')
if not dry and pads:
    pj = OUTDIR / 'pads.json' if OUTDIR else Path(__file__).with_name('reshadow_pads.json')
    old = json.loads(pj.read_text()) if pj.exists() else {}
    old.update(pads); pj.write_text(json.dumps(old, indent=1) + '\n')
    print('padded:', pads)
