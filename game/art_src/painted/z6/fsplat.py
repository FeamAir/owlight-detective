# Forward-splat a painted pano (with the blockout geometry of its viewpoint) into a pinhole close-up camera.
# fsplat.py VP PANO PASS_DIR cx cy cz lx ly lz vfov OUT [W]  -> OUT (colour), OUT.hole.png (pixels no pano point reached)
import sys, numpy as np
from pathlib import Path
from PIL import Image
from scipy import ndimage
sys.path.insert(0, '/home/user/owlight-detective/game/tools')
import pano_geom as pg
vp, pano, pdir = sys.argv[1], sys.argv[2], Path(sys.argv[3])
cam = np.array([float(v) for v in sys.argv[4:7]]); look = np.array([float(v) for v in sys.argv[7:10]]); vfov = float(sys.argv[10]); out = sys.argv[11]
Wp = int(sys.argv[12]) if len(sys.argv) > 12 else 4096
g = pg.load(vp, Wp, scene='house', pass_dir=pdir)
col = np.asarray(Image.open(pano).convert('RGB').resize((Wp, Wp // 2), Image.LANCZOS), np.float32)
import os
if os.environ.get('LABEL'):
    lab = np.asarray(Image.open(os.environ['LABEL']).convert('L').resize((Wp, Wp // 2), Image.NEAREST), np.float32)
    col = np.concatenate([col, lab[..., None]], -1)
P = g.xyz.reshape(-1, 3); C = col.reshape(-1, col.shape[-1])
ok = np.isfinite(P).all(1); P = P[ok]; C = C[ok]
W, H = 1600, 720
f = look - cam; f /= np.linalg.norm(f); r = np.cross(f, [0, 1., 0]); r /= np.linalg.norm(r); u = np.cross(r, f)
d = P - cam; z = d @ f; x = d @ r; y = d @ u
t = np.tan(np.radians(vfov / 2))
front = z > 0.05
px = (x / (z * t)) * (H / 2) + W / 2; py = -(y / (z * t)) * (H / 2) + H / 2
S = 2  # supersample
ix = np.floor(px * S).astype(np.int64); iy = np.floor(py * S).astype(np.int64)
m = front & (ix >= 0) & (ix < W * S) & (iy >= 0) & (iy < H * S)
ix, iy, zz, CC = ix[m], iy[m], z[m], C[m]
zb = np.full(W * S * H * S, np.inf); cb = np.zeros((W * S * H * S, C.shape[1]), np.float32)
lin = iy * W * S + ix
order = np.argsort(-zz)            # far first, near overwrites
lin, zz, CC = lin[order], zz[order], CC[order]
zb[lin] = zz; cb[lin] = CC
zb = zb.reshape(H * S, W * S); cb = cb.reshape(H * S, W * S, C.shape[1])
# splat holes: a pixel is a hole if empty, or much farther than a near neighbour (seen-through gaps)
empty = ~np.isfinite(zb)
zmin = ndimage.minimum_filter(np.where(empty, np.inf, zb), 5)
through = np.isfinite(zb) & (zb > zmin * 1.25 + 0.1)
hole = empty | through
idx = ndimage.distance_transform_edt(hole, return_distances=False, return_indices=True)
cb = cb[tuple(idx)]
img = Image.fromarray(np.clip(cb[..., :3], 0, 255).astype(np.uint8)).resize((W, H), Image.LANCZOS)
if cb.shape[-1] > 3:
    Image.fromarray(np.clip(cb[..., 3], 0, 255).astype(np.uint8)).resize((W, H), Image.NEAREST).save(out + '.label.png')
img.save(out, quality=94)
hm = ndimage.binary_opening(hole, iterations=2)
Image.fromarray((hm * 255).astype(np.uint8)).resize((W, H)).save(out + '.hole.png')
print('holes %.3f' % hm.mean())
