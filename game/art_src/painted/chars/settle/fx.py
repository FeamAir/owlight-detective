#!/usr/bin/env python3
"""fx.py NAME [bright=K] [blur=S] [shadow=A] [src=PNG] [feet=P top=P] [tone=PNG] — people-sweep r1 fixes on a
painted sprite (assets/people/<NAME>.png + its people_sprites.yaml entry): K× brightness of the figure, a slight blur,
a contact shadow under the shoes (the canvas gets room below the feet when the feet touch its bottom), or a fresh
figure from SRC placed with its feet / crown at the given pitches (tone matched per channel to TONE)."""
import sys, re, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
G = Path('/tmp/claude-0/s/765200107827/scratchpad/wt12/game')
name = sys.argv[1]; o = dict(a.split('=', 1) for a in sys.argv[2:])
yp = G / 'data/world/people_sprites.yaml'; txt = yp.read_text()
s = {x['image']: x for x in yaml.safe_load(txt)['sprites']}[name]
new = {k: s[k] for k in ('pitch', 'width_deg', 'height_deg')}
A = np.asarray(Image.open(o.get('src', G / 'assets/people' / f'{name}.png')).convert('RGBA')).astype(np.float32)
if 'tone' in o:
    T = np.asarray(Image.open(o['tone']).convert('RGBA')).astype(np.float32); fa, ft = A[..., 3] > 128, T[..., 3] > 200
    for c in range(3):
        a0, a1 = np.percentile(A[..., c][fa], [2, 98]); b0, b1 = np.percentile(T[..., c][ft], [2, 98])
        A[..., c] = b0 + (A[..., c] - a0) * (b1 - b0) / max(a1 - a0, 1)
h, w = A.shape[:2]
body = A[..., 3] > 0.85 * 255; rows = np.nonzero(body.any(1))[0]; top, bot = rows.min(), rows.max()
if 'feet' in o:
    pf, pt = float(o['feet']), float(o['top']); dpp = (pt - pf) / (bot - top)
    new['height_deg'] = h * dpp; new['width_deg'] = w * dpp; new['pitch'] = pt + top * dpp - new['height_deg'] / 2
dpp = new['height_deg'] / h
if 'shadow' in o and h - 1 - bot < h // 12:                  # room under the feet
    p = h // 10; A = np.concatenate([A, np.zeros((p, w, 4), np.float32)], 0)
    new['height_deg'] += p * dpp; new['pitch'] -= p * dpp / 2; h += p; body = np.concatenate([body, np.zeros((p, w), bool)], 0)
if 'bright' in o:
    k = float(o['bright']); A[..., :3] *= k
if 'blur' in o:
    sg = float(o['blur']); a = A[..., 3:] / 255
    pm = cv2.GaussianBlur(A[..., :3] * a, (0, 0), sg); pa = cv2.GaussianBlur(a[..., 0], (0, 0), sg)[..., None]
    A[..., :3] = np.where(pa > 1e-3, pm / np.maximum(pa, 1e-3), A[..., :3])
if 'shadow' in o:
    op = float(o['shadow']); fc = np.nonzero(body[max(0, bot - max(3, h // 25)):bot + 1].any(0))[0]
    cx, rx = (fc.min() + fc.max()) / 2, (fc.max() - fc.min()) / 2 * 1.25 + 2; ry = max(3.0, h / 28)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    e = np.clip(1 - ((xx - cx) / rx) ** 2 - ((yy - (bot + ry * 0.4)) / ry) ** 2, 0, 1) ** 0.7
    e = cv2.GaussianBlur(e, (0, 0), max(1.5, ry / 2.5)) * op
    a = A[..., 3] / 255; na = a + e * (1 - a)
    dark = np.array([14, 10, 7], np.float32)
    A[..., :3] = (A[..., :3] * a[..., None] + dark * (e * (1 - a))[..., None]) / np.maximum(na[..., None], 1e-4)
    A[..., 3] = na * 255
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8), 'RGBA').save(G / 'assets/people' / f'{name}.png')
i = txt.index('  image: ' + name + '\n'); j = txt.find('\n- id:', i); j = len(txt) if j < 0 else j; blk = txt[i:j]
for k, v in new.items(): blk = re.sub(r'(\n  %s: )[^\n]+' % k, r'\g<1>%s' % round(v, 2), blk)
yp.write_text(txt[:i] + blk + txt[j:])
print(name, {k: round(v, 2) for k, v in new.items()})
