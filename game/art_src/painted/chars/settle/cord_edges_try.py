# cord_liv: the chair ran off the canvas on the left (seat/arm) and the right (wing) — the canvas widened and the chair's
# sides closed with a rounded edge in shadow (mirrored neighbouring columns, darkened); the light fringe of the raw matte
# eroded by 1 px. people_sprites.yaml: width / yaw adjusted so the figure stays where it is.
import re, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
G = Path('/tmp/claude-0/s/765200107827/scratchpad/wt13/game'); n = 'cord_liv@VP-LIV-1'
A = np.asarray(Image.open(G / 'assets/people' / f'{n}.png').convert('RGBA')).astype(np.float32)
a = A[..., 3]; A[..., 3] = np.minimum(a, cv2.erode(a, np.ones((3, 3))))              # fringe
h, w = A.shape[:2]
def side(A, cols, E, left):
    a = A[..., 3] > 128
    edge = A[:, 0] if left else A[:, -1]
    rows = np.nonzero(edge[:, 3] > 128)[0]
    r0, r1 = rows.min(), rows.max()
    ext = np.zeros((h, E, 4), np.float32)
    src = A[:, :E][:, ::-1] if left else A[:, -E:][:, ::-1]
    for r in range(r0, r1 + 1):
        t = (r - r0) / max(r1 - r0, 1)
        e = E * np.clip(min(t / 0.12, (1 - t) / 0.08, 1.0), 0, 1) ** 0.5              # rounded top and bottom
        k = np.arange(E) if left else np.arange(E)[::-1]
        k = (E - 1 - k) if left else (E - 1 - k)                                     # distance from the old edge
        # columns nearer the old edge are kept; the rest fall off past e
        dist = np.arange(E)[::-1] if left else np.arange(E)
        al = np.clip(e - dist, 0, 1) * (edge[r, 3] / 255)
        shade = 0.72 - 0.25 * (dist / E)                                             # the side turning away: darker
        ext[r, :, :3] = src[r, :, :3] * shade[:, None]
        ext[r, :, 3] = al * 255
    return np.concatenate([ext, A], 1) if left else np.concatenate([A, ext], 1)
EL, ER = 18, 10
A = side(A, None, EL, True); A = side(A, None, ER, False)
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8), 'RGBA').save(G / 'assets/people' / f'{n}.png')
yp = G / 'data/world/people_sprites.yaml'; t = yp.read_text(); s = {x['image']: x for x in yaml.safe_load(t)['sprites']}[n]
dpp = s['width_deg'] / w; W2 = s['width_deg'] + (EL + ER) * dpp; yaw = s['yaw'] + (ER - EL) / 2 * dpp
i = t.index('  image: ' + n + '\n'); j = t.index('\n- id:', i); blk = t[i:j]
blk = re.sub(r'(\n  width_deg: )[^\n]+', r'\g<1>%s' % round(W2, 2), blk); blk = re.sub(r'(\n  yaw: )[^\n]+', r'\g<1>%s' % round(yaw, 2), blk)
yp.write_text(t[:i] + blk + t[j:]); print('width', round(W2, 2), 'yaw', round(yaw, 2))
