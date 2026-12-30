#!/usr/bin/env python3
"""resettle.py [--dry] [SPRITE…] — the settle pass redone (people-sweep r1 follow-up, 30.12): each painted figure from
its PRE-settle source (assets at b34af6f2; Martha in Ida's room — the un-occluded raw toned to it; Martha in the
kitchen — the relit render toned to it), laid onto the CURRENT canvas (r4/r5/PS geometry; extra rows at the bottom
kept transparent), the outline softened ~1 px, then corrected against the painting exactly as figure_check measures
it (tools/figure_check.measure, yaw 0 = the equirect's centre): highlights ×0.95…1.10 of the ring, warmth within ±8,
sharpness ≤ ×2.4 (blur or unsharp), contact shadow ≥ 0.2. Clara is not touched."""
import sys, io, subprocess, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
S = Path('/tmp/claude-0/s/765200107827/scratchpad'); G = S / 'wt13/game'
sys.path.insert(0, str(G / 'tools'))
import figure_check as fc, pano_geom as pg, obj_match as om
cfg = om.load_config(om.CONFIG)['figure']
dry = '--dry' in sys.argv; only = [a for a in sys.argv[1:] if not a.startswith('--')]
SP = yaml.safe_load((G / 'data/world/people_sprites.yaml').read_text())['sprites']
VP = pg.viewpoints(); P = {}
def git_png(rev, path):
    return np.asarray(Image.open(io.BytesIO(subprocess.check_output(['git', '-C', str(G.parent), 'show', f'{rev}:{path}']))).convert('RGBA')).astype(np.float32)
def tone(A, T):
    fa, ft = A[..., 3] > 128, T[..., 3] > 200
    for c in range(3):
        a0, a1 = np.percentile(A[..., c][fa], [2, 98]); b0, b1 = np.percentile(T[..., c][ft], [2, 98])
        A[..., c] = b0 + (A[..., c] - a0) * (b1 - b0) / max(a1 - a0, 1)
    return A
def meas(A, s):
    v = s['vp']
    if v not in P: P[v] = pg.load_pano(G / 'assets/pano' / f"{VP[v]}.jpg", fc.PANO_W)
    return fc.measure(P[v], np.clip(A, 0, 255).astype(np.uint8), s, cfg)
def shadow(A, op):
    h, w = A.shape[:2]; body = A[..., 3] > 0.85 * 255; bot = np.nonzero(body.any(1))[0].max()
    fcols = np.nonzero(body[max(0, bot - max(3, h // 25)):bot + 1].any(0))[0]
    cx, rx = (fcols.min() + fcols.max()) / 2, (fcols.max() - fcols.min()) / 2 * 1.25 + 2; ry = max(3.0, h / 28)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    e = np.clip(1 - ((xx - cx) / rx) ** 2 - ((yy - (bot + ry * 0.4)) / ry) ** 2, 0, 1) ** 0.7
    e = cv2.GaussianBlur(e, (0, 0), max(1.5, ry / 2.5)) * op
    a = A[..., 3] / 255; na = a + e * (1 - a); dark = np.array([14, 10, 7], np.float32)
    A[..., :3] = (A[..., :3] * a[..., None] + dark * (e * (1 - a))[..., None]) / np.maximum(na[..., None], 1e-4)
    A[..., 3] = na * 255; return A
rows = []
for s in SP:
    n = s['image']
    if n.startswith('car_') or (only and n not in only): continue
    cur = np.asarray(Image.open(G / 'assets/people' / f'{n}.png').convert('RGBA')).astype(np.float32)
    pre = git_png('b34af6f2', f'game/assets/people/{n}.png')
    if n in ('martha_ida@VP-IDA-1', 'cord_liv@VP-LIV-1'):
        src = tone(np.asarray(Image.open(G / 'art_src/painted/masks' / f'{n}.raw.png').convert('RGBA')).astype(np.float32), pre)
    elif n == 'martha_kit@VP-KIT-1':
        src = tone(np.asarray(Image.open(G / 'art_src/painted/masks' / f'{n}.relit.png').convert('RGBA')).astype(np.float32), pre)
    else:
        src = pre
    assert src.shape[1] == cur.shape[1] and src.shape[0] <= cur.shape[0], (n, src.shape, cur.shape)
    A = np.zeros_like(cur); A[:src.shape[0]] = src
    m0 = meas(cur, s)
    # outline: soft ~1 px (inside stays solid)
    al = A[..., 3] / 255; solid = cv2.erode((al > 0.9).astype(np.uint8), np.ones((5, 5))) > 0
    A[..., 3] = np.where(solid, al, cv2.GaussianBlur(al, (0, 0), 0.8)) * 255
    for it in range(6):
        m = meas(A, s); a = (A[..., 3:] / 255 > 0.02).astype(np.float32)
        done = True
        if abs(m['warm']) > 8:
            d = -(m['warm'] - np.sign(m['warm']) * 4) / 2; A[..., 0] += d * a[..., 0]; A[..., 2] -= d * a[..., 0]; done = False
        t = float(np.clip(m['light'], 0.95, 1.10))
        if abs(m['light'] - t) > 0.01:
            A[..., :3] *= (t / m['light']) ** 0.9; done = False
        if np.isfinite(m['sharp']) and m['sharp'] > 2.4:
            if m['sharp_fig'] > m['sharp_ring']: A[..., :3] = cv2.GaussianBlur(A[..., :3], (0, 0), 0.5 + 0.4 * it)
            else:
                b = cv2.GaussianBlur(A[..., :3], (0, 0), 1.0); A[..., :3] = A[..., :3] + 0.8 * (A[..., :3] - b)
            done = False
        if m['shadow'] < 0.22 and not m['cut_bottom']:
            A = shadow(A, 0.75); done = False
        A = np.clip(A, 0, 255)
        if done: break
    m1 = meas(A, s)
    rows.append((n, m0, m1))
    if not dry: Image.fromarray(A.astype(np.uint8), 'RGBA').save(G / 'assets/people' / f'{n}.png')
    f = lambda m: f"{m['light']:.2f} / {m['warm']:+5.1f} / {m['sharp']:.2f} / {m['shadow']:.2f}"
    print(f"| {n} | {f(m0)} | {f(m1)} |", flush=True)
