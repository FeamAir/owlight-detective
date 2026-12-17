#!/usr/bin/env python3
"""Brief 66 composite: the flux daylight pass everywhere, except the puzzle supports and named landmarks, which keep
the relit dusk painting (init.png) — their shape and colour stay exactly as at dusk (statues verdigris, dial top, chapel,
gate, plaque).  comp5.py VP OUT_DIR FLUX_PNG  → OUT_DIR/comp.png, keep.png
Keep = geometry silhouettes of the named objects (dilated, feathered) + extra boxes [x, y, w, h] at 2048 px."""
import sys
from pathlib import Path

import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "game" / "tools"))
W, H = 2048, 1024
KEEP = {
    "VP-MAZE-C-DAY": {"objs": [["statues", 1.12], "dial", "chapel"],
                      "boxes": []},
    "VP-GARD-1-DAY": {"objs": ["maze_gate", "chapel"],
                      "boxes": [[1190, 505, 62, 150], [915, 480, 50, 50], [1085, 480, 50, 50]]},  # plaque, finials
}


def neutral(F, sky):
    """Flux keeps some of the dusk's blue/violet: hedge spots → local hedge green (luminance kept); blue metal → grey."""
    L = F.mean(2, keepdims=True) + 1
    ok = (F[..., 1] > F[..., 0] + 4) & ~sky
    w = cv2.GaussianBlur(ok.astype(np.float32), (0, 0), 10) + 1e-3
    ch = cv2.GaussianBlur(F / L * ok[..., None], (0, 0), 10) / w[..., None]
    loc = cv2.GaussianBlur(F, (0, 0), 10)
    green = (loc[..., 1] > loc[..., 0] + 6) & (w > 0.4)
    spot = cv2.dilate(((F[..., 0] > F[..., 1] - 2) & green & ~sky).astype(np.uint8), np.ones((3, 3), np.uint8))
    a = cv2.GaussianBlur(spot.astype(np.float32), (0, 0), 1.2)[..., None]
    F = F * (1 - a) + ch * L * 0.9 * a
    b, g, r = F[..., 0], F[..., 1], F[..., 2]
    mx = np.maximum(r, g)
    nb = np.where((b > mx) & ~sky, mx * 0.97 + (b - mx) * 0.15, b)
    return np.stack([nb, g, r], axis=2)


def main(vp, od, fx):
    import pano_geom as pg
    od = Path(od)
    pdir = sys.argv[4] if len(sys.argv) > 4 else "/tmp/qa_pass_house_yctkgk7o"
    g = pg.load(vp, W, scene="house", pass_dir=Path(pdir))
    F = cv2.resize(cv2.imread(str(fx)), (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32)
    I = cv2.imread(str(od / "init.png")).astype(np.float32)
    F = neutral(F, cv2.imread(str(od / "sky.png"), 0) > 0)
    k = KEEP[vp]
    m = np.zeros((H, W), np.uint8)
    yy = np.nan_to_num(g.xyz[..., 1], nan=1e9)
    for o in k["objs"]:  # [obj_id, ymax]: only the part below ymax (pedestals keep, figures from the flux pass)
        oid, ymax = (o, 1e9) if isinstance(o, str) else o
        sel = [i for i, mm in enumerate(g.meshes) if mm and mm.get("obj_id") == oid]
        m |= (np.isin(g.mesh, sel) & (yy < ymax)).astype(np.uint8)
    for x, y, w, h in k["boxes"]:
        m[y:y + h, x:x + w] = 1
    m = cv2.dilate(m, np.ones((5, 5), np.uint8))
    m[cv2.imread(str(od / "sky.png"), 0) > 0] = 0
    m[cv2.imread(str(od / "ground.png"), 0) > 0] = 0
    f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 2.5)[..., None]
    out = F * (1 - f) + I * f
    cv2.imwrite(str(od / "comp.png"), np.clip(out, 0, 255).astype(np.uint8))
    cv2.imwrite(str(od / "keep.png"), (f[..., 0] * 255).astype(np.uint8))


if __name__ == "__main__":
    main(*sys.argv[1:4])
