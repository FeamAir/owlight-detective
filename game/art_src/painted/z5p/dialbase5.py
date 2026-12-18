"""MAZE-C day, QA zone5-paint r2 Н-5: the sundial column's foot is see-through (a ghost disc and the
column's lower end overlap). Paint it solid from the geometry, ray-cast per pixel:
- the column (blockout dial mesh below the bowl): matt stone, lit by the morning sun (SE, 28° up);
- a round plinth under it (r 0.36 m, 0.10 m high, centred on the column), same stone; soft contact shadow on the paving.
The dial top (bowl, holes, gnomon socket) is not touched.

  python3 dialbase5.py IN.jpg OUT.png PASS_DIR      (game/tools on sys.path)
"""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
import pano_geom as pg  # noqa: E402

src, dst, pdir = sys.argv[1:4]
A = cv2.imread(src)
H, W = A.shape[:2]
g = pg.load("VP-MAZE-C-DAY", W, scene="house", pass_dir=Path(pdir))
e = np.asarray(g.eye, np.float64)
C = np.array([9.0, -109.25])  # column axis (x, z)
R, HT = 0.36, 0.10            # plinth (covers the ghost disc of the dusk painting)
ids = [i for i, m in enumerate(g.meshes) if m.get("obj_id") == "dial"]
dial = np.isin(g.mesh, ids)
py = g.xyz[..., 1]
col = dial & (py < 0.78)

# per-pixel ray directions from the geometry pass itself (exact for this pano's convention)
d = g.xyz.astype(np.float64) - e
nd = np.linalg.norm(d, axis=-1, keepdims=True)
ok = np.isfinite(nd[..., 0]) & (nd[..., 0] > 1e-6)
d = np.where(ok[..., None], d / np.where(ok[..., None], nd, 1), 0)
tg = np.where(ok, nd[..., 0], np.inf)  # distance to the geometry

# plinth: top cap and side
with np.errstate(divide="ignore", invalid="ignore"):
    tc = (HT - e[1]) / d[..., 1]
    px, pz = e[0] + tc * d[..., 0], e[2] + tc * d[..., 2]
    cap = ok & (tc > 0) & ((px - C[0]) ** 2 + (pz - C[1]) ** 2 <= R * R)
    ox, oz = e[0] - C[0], e[2] - C[1]
    a = d[..., 0] ** 2 + d[..., 2] ** 2
    b = 2 * (ox * d[..., 0] + oz * d[..., 2])
    c = ox * ox + oz * oz - R * R
    disc = b * b - 4 * a * c
    ts = (-b - np.sqrt(np.maximum(disc, 0))) / (2 * a)
    ys = e[1] + ts * d[..., 1]
    side = ok & (disc > 0) & (ts > 0) & (ys >= 0) & (ys <= HT) & ~cap
tp = np.where(cap, tc, np.where(side, ts, np.inf))
plinth = (cap | side) & (tp < tg + 0.02) & ~(dial & (py > HT + 0.005))
cap &= plinth  # only where the plinth is what the ray sees (not the column in front of it)
side &= plinth
# normals
nside = np.stack([(e[0] + ts * d[..., 0] - C[0]) / R, np.zeros_like(ts), (e[2] + ts * d[..., 2] - C[1]) / R], -1)
N = np.where(cap[..., None], np.array([0, 1.0, 0]), np.where(side[..., None], nside, g.normal.astype(np.float64)))

sun = np.array([np.cos(np.radians(28)) * 0.7071, np.sin(np.radians(28)), np.cos(np.radians(28)) * 0.7071])
lam = np.nan_to_num(np.clip((N * sun).sum(-1), 0, 1)).astype(np.float32)
lam = np.where(col, cv2.GaussianBlur(lam, (0, 0), 6), lam)  # the blockout column is faceted; the stone is round

lab = cv2.cvtColor(A, cv2.COLOR_BGR2LAB).astype(np.float32)
ref = lab[dial & (py > 0.4) & (py < 0.7)]
Lmax = np.percentile(lab[dial & (py > 0.72) & (py < 0.78)][:, 0], 75)  # level of the stone just under the bowl
ab = np.median(ref[:, 1:], axis=0)
rng = np.random.default_rng(55)
grain = cv2.GaussianBlur(rng.normal(0, 1, (H, W)).astype(np.float32), (0, 0), 1.0) * 4
L = np.minimum(Lmax * 1.22 * (0.72 + 0.28 * lam), 228) + grain
L = np.where(cap, Lmax * 1.1 + grain, L)  # the plinth top faces the sky
L = np.where(side, L * 0.85, L)  # its edge a little darker
paint = col | plinth
new = np.stack([L, np.full_like(L, ab[0]), np.full_like(L, ab[1])], -1)
al = cv2.GaussianBlur(paint.astype(np.float32), (0, 0), 0.8)
al = np.where(col & ~plinth, al * np.clip((0.80 - py) / 0.08, 0, 1), al)[..., None]  # fade into the painted top
lab = new * al + lab * (1 - al)

# contact shadow on the paving just outside the plinth
with np.errstate(divide="ignore", invalid="ignore"):
    tgnd = -e[1] / d[..., 1]
    gx, gz = e[0] + tgnd * d[..., 0], e[2] + tgnd * d[..., 2]
rr = np.hypot(gx - C[0], gz - C[1])
ground = ok & (tgnd > 0) & ~paint & (np.abs(py) < 0.03)
rr = np.nan_to_num(rr, nan=99.0)
sh = np.where(ground, np.clip(1 - (rr - R) / 0.09, 0, 1), 0) * (rr >= R - 0.01)
sh = cv2.GaussianBlur(sh.astype(np.float32), (0, 0), 1.5)
lab[..., 0] *= 1 - 0.35 * np.nan_to_num(sh)
lab = np.nan_to_num(lab)
# the ghost of the dusk painting's wider foot, beside the column above the plinth's far edge → paving
out = cv2.cvtColor(np.clip(lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR)
gm = np.zeros((H, W), np.uint8)
for x0, y0, x1, y1 in [(1880, 1440, 1975, 1570), (2125, 1440, 2225, 1570)]:
    Ls = lab[y0:y1, x0:x1, 0]
    bright = (Ls > np.median(Ls[~paint[y0:y1, x0:x1]]) + 12) & ~paint[y0:y1, x0:x1]
    gm[y0:y1, x0:x1] = cv2.dilate(bright.astype(np.uint8), np.ones((7, 7), np.uint8)) * 255
gm &= (~cv2.dilate(paint.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)).astype(np.uint8) * 255
out = cv2.inpaint(out, gm, 7, cv2.INPAINT_TELEA)
lab = cv2.cvtColor(out, cv2.COLOR_BGR2LAB).astype(np.float32)
cv2.imwrite(dst, cv2.cvtColor(np.clip(lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR))
print("column px", int(col.sum()), "plinth px", int(plinth.sum()), "Lmax", round(float(Lmax), 1))
