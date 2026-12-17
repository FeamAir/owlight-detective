#!/usr/bin/env python3
"""Brief 66 details at 4096 (after ×2): day5b.py VP SRC_4K DUSK_4K OUT.jpg [PASS_DIR]
MAZE-C day: the dial top by day (square gnomon socket in the centre hole, noon line to the north hole, the cover
seam — as cu_maze_dial_day), the dial's morning shadow to the NW + contact shadow (Н-5), the round three-ring brass
lock on the chapel door (spec: day lock), the archive window in the north roof slope (blockout a2ada16), stone grain
on the smooth relit stone (dial column, pedestals).
GARD-1 day: Ida's window as on the dusk painting (dark upper glass, tracing sheets in the lower sash)."""
import math, sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "game" / "tools"))
W, H = 4096, 2048


def draw_aa(img, fn, box):
    """Draw with PIL at 8× inside box (x0, y0, x1, y1) and composite (RGBA)."""
    S = 8
    x0, y0, x1, y1 = box
    big = Image.new("RGBA", ((x1 - x0) * S, (y1 - y0) * S), (0, 0, 0, 0))
    fn(ImageDraw.Draw(big), lambda x: (x - x0) * S, lambda y: (y - y0) * S, S)
    sm = big.resize((x1 - x0, y1 - y0), Image.LANCZOS)
    base = Image.fromarray(img[y0:y1, x0:x1, ::-1].copy())
    base.paste(sm, (0, 0), sm)
    img[y0:y1, x0:x1] = np.asarray(base)[..., ::-1]
    return img


def grain(img, mask, amp, seed):
    rng = np.random.default_rng(seed)
    n = cv2.GaussianBlur(rng.normal(0, 1, img.shape[:2]).astype(np.float32), (0, 0), 0.9)
    n2 = cv2.GaussianBlur(rng.normal(0, 1, img.shape[:2]).astype(np.float32), (0, 0), 6) * 2.2
    f = img.astype(np.float32) + ((n + n2) * amp * mask)[..., None]
    return np.clip(f, 0, 255).astype(np.uint8)


def maze(img, pdir):
    import pano_geom as pg
    g = pg.load("VP-MAZE-C-DAY", W, scene="house", pass_dir=Path(pdir))
    dial = np.isin(g.mesh, [i for i, m in enumerate(g.meshes) if m and m.get("obj_id") == "dial"])
    # --- dial shadow (sun SE 135°, 28° up; shadow NW) + contact shadow
    c = np.array([9.0, 0.0, -109.25]); k = 1 / math.tan(math.radians(28)); d = np.array([-0.7071, 0, -0.7071])
    pts = []
    for h, r in [(0, 0.36), (0.12, 0.40), (0.9, 0.27), (1.0, 0.36)]:
        for a in np.linspace(0, 2 * math.pi, 48, endpoint=False):
            pts.append(c + np.array([r * math.cos(a), 0, r * math.sin(a)]) + d * h * k)
    x, y, _ = g.project(np.array(pts))
    hull = cv2.convexHull(np.stack([x, y], 1).astype(np.float32)).astype(np.int32)
    sh = np.zeros((H, W), np.uint8)
    cv2.fillPoly(sh, [hull], 255)
    sh = cv2.GaussianBlur(sh.astype(np.float32) / 255, (0, 0), 5)
    # contact: a soft ring hugging the base
    bx, by, _ = g.project(np.array([c + np.array([0.46 * math.cos(a), 0, 0.46 * math.sin(a)])
                                    for a in np.linspace(0, 2 * math.pi, 64, endpoint=False)]))
    ring = np.zeros((H, W), np.uint8)
    cv2.fillPoly(ring, [np.stack([bx, by], 1).astype(np.int32)], 255)
    ring = cv2.GaussianBlur(ring.astype(np.float32) / 255, (0, 0), 7)
    painted_dial = cv2.dilate(dial.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)
    # the painted column is narrower than the blockout: keep its stone (bright, low saturation, above the base line)
    f = img.astype(np.float32)
    L = f.mean(2)
    col = painted_dial & (L > 150) & (np.arange(H)[:, None] < by.max() - 6)
    near = cv2.dilate(painted_dial.astype(np.uint8), np.ones((61, 61), np.uint8)).astype(bool)
    lit_stone = cv2.dilate((near & (L > 185)).astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    dark = np.clip(sh * 0.28 + ring * 0.18, 0, 0.42) * (~(col | lit_stone))
    f *= (1 - dark)[..., None]
    f[..., 0] *= 1 + dark * 0.06  # cool shade
    img = np.clip(f, 0, 255).astype(np.uint8)
    # --- dial top: square socket in the centre hole, noon line to the north hole, the cover seam
    cx, cy = 2048, 1308
    def top(dr, X, Y, S):
        brass_dk = (92, 66, 30, 235)
        dr.ellipse([X(cx - 37), Y(cy - 16), X(cx + 37), Y(cy + 16)], outline=(120, 92, 48, 150), width=int(S * 0.9))
        dr.line([X(cx), Y(cy - 5), X(cx), Y(cy - 19.5)], fill=brass_dk, width=int(S * 1.6))
        dr.polygon([X(cx - 6), Y(cy - 3.2), X(cx + 6), Y(cy - 3.2), X(cx + 6.6), Y(cy + 3.4), X(cx - 6.6), Y(cy + 3.4)],
                   fill=(26, 22, 18, 255))
        dr.line([X(cx - 6), Y(cy - 3.2), X(cx + 6), Y(cy - 3.2)], fill=(150, 118, 64, 255), width=int(S * 0.7))
    # clear the round centre hole first (brass fill from around it)
    hole = np.zeros((H, W), np.uint8)
    cv2.ellipse(hole, (cx, cy), (9, 6), 0, 0, 360, 255, -1)
    img = cv2.inpaint(img, hole, 4, cv2.INPAINT_TELEA)
    img = draw_aa(img, top, (cx - 50, cy - 30, cx + 50, cy + 25))
    # --- chapel door: round three-ring brass lock (day), in place of the plate
    lx, ly = 2047, 1012
    plate = np.zeros((H, W), np.uint8)
    cv2.rectangle(plate, (lx - 13, ly - 12), (lx + 13, ly + 12), 255, -1)
    pm = plate.astype(bool)
    Lp = img.astype(np.float32).mean(2)
    door_tone = np.median(img[ly + 20:ly + 40, lx - 14:lx + 14].reshape(-1, 3), 0)
    blob = pm & (np.abs(Lp - door_tone.mean()) > 18)
    img = cv2.inpaint(img, cv2.dilate(blob.astype(np.uint8) * 255, np.ones((3, 3), np.uint8)), 4, cv2.INPAINT_TELEA)
    def lock(dr, X, Y, S):
        for r, col in [(10.5, (64, 48, 24, 255)), (9.5, (176, 138, 66, 255)), (7.2, (70, 52, 26, 255)),
                       (6.4, (190, 152, 76, 255)), (4.2, (70, 52, 26, 255)), (3.5, (200, 164, 86, 255))]:
            dr.ellipse([X(lx - r), Y(ly - r), X(lx + r), Y(ly + r)], fill=col)
        dr.ellipse([X(lx - 1.0), Y(ly - 1.2), X(lx + 1.0), Y(ly + 1.2)], fill=(40, 30, 18, 255))
        dr.arc([X(lx - 9), Y(ly - 9), X(lx + 9), Y(ly + 9)], 200, 290, fill=(236, 214, 150, 200), width=int(S * 0.8))
    img = draw_aa(img, lock, (lx - 16, ly - 16, lx + 16, ly + 16))
    # --- archive window in the north roof slope (left house, the slope right of the dormer)
    ax, ay = 104, 787
    def roofwin(dr, X, Y, S):
        q = [(ax - 10, ay - 3), (ax + 9, ay - 4), (ax + 11, ay + 5), (ax - 9, ay + 6)]
        dr.polygon([(X(a), Y(b)) for a, b in q], fill=(62, 60, 58, 255))
        qi = [(ax - 8, ay - 1.6), (ax + 7.5, ay - 2.5), (ax + 9, ay + 3.8), (ax - 7, ay + 4.6)]
        dr.polygon([(X(a), Y(b)) for a, b in qi], fill=(120, 136, 150, 255))
        dr.line([X(ax), Y(ay - 2), X(ax + 1), Y(ay + 4.2)], fill=(62, 60, 58, 255), width=int(S * 0.9))
        dr.line([X(ax - 7), Y(ay - 1.2), X(ax - 2), Y(ay - 1.8)], fill=(200, 210, 218, 200), width=int(S * 0.8))
    img = draw_aa(img, roofwin, (ax - 16, ay - 10, ax + 16, ay + 12))
    # --- stone grain on the smooth relit stone (dial column + pedestals)
    st = np.isin(g.mesh, [i for i, m in enumerate(g.meshes) if m and m.get("obj_id") == "statues"])
    st &= np.nan_to_num(g.xyz[..., 1], nan=9) < 1.12
    sm = cv2.GaussianBlur((col | st).astype(np.float32), (0, 0), 1.5)
    return grain(img, sm, 3.2, 66)


def gard_lawn(img, pdir, dusk):
    """The lawns kept a grey-violet cast of the dusk: give them a muted lawn green (luminance kept); the edging
    stones' violet goes grey."""
    import pano_geom as pg
    g = pg.load("VP-GARD-1-DAY", W, scene="house", pass_dir=Path(pdir))
    nrm = np.nan_to_num(g.normal)
    yy = np.nan_to_num(g.xyz[..., 1], nan=1e9)
    ground = (np.abs(nrm[..., 1]) > 0.6) & (yy < g.eye[1] - 1.0)
    f = img.astype(np.float32)
    L = f.mean(2)
    b, gr, r = f[..., 0], f[..., 1], f[..., 2]
    # lawn where the accepted dusk painting has lawn (green there), the paths stay
    D = cv2.GaussianBlur(cv2.imread(str(dusk)).astype(np.float32), (0, 0), 3)
    dgreen = (D[..., 1] > D[..., 2] + 4) & (D[..., 1] > D[..., 0] + 2)
    near = cv2.dilate(dgreen.astype(np.uint8), np.ones((41, 41), np.uint8)).astype(bool)
    lawn = ground & (dgreen | (near & (L < 120))) & (gr - np.maximum(b, r) < 14)
    lawn = cv2.morphologyEx(lawn.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(lawn)
    lawn = np.isin(lab, [i for i in range(1, n) if st[i, 4] > 4000])
    a = cv2.GaussianBlur(lawn.astype(np.float32), (0, 0), 3)[..., None]
    green = np.array([0.70, 1.08, 0.88], np.float32)  # BGR ratios to the mean
    tgt = L[..., None] * green + (f - L[..., None]) * 0.35
    f = f * (1 - a * 0.85) + tgt * a * 0.85
    violet = ground & ~lawn & (r > gr + 4) & (b > gr + 4)
    v = cv2.GaussianBlur(violet.astype(np.float32), (0, 0), 1.5)[..., None]
    f = f * (1 - v) + (f.mean(2, keepdims=True) * np.array([0.97, 1.0, 1.03])) * v
    return np.clip(f, 0, 255).astype(np.uint8)


def gard(img, dusk):
    # Ida's window: the dusk painting's panes (dark upper glass, tracing sheets in the lower sash) at day level
    x0, y0, x1, y1 = 26, 711, 88, 807
    D = cv2.imread(str(dusk)).astype(np.float32)[y0:y1, x0:x1]
    R = img[y0:y1, x0:x1].astype(np.float32)
    L = D.mean(2, keepdims=True)
    P = L * 1.35 + (D - L) * 0.35  # brighter, the dusk blue mostly gone
    mf = np.zeros((y1 - y0, x1 - x0), np.float32); mf[2:-2, 2:-2] = 1
    mf = cv2.GaussianBlur(mf, (0, 0), 1.0)[..., None]
    img[y0:y1, x0:x1] = np.clip(R * (1 - mf) + P * mf, 0, 255).astype(np.uint8)
    return img


if __name__ == "__main__":
    vp, src, dusk, out = sys.argv[1:5]
    pdir = sys.argv[5] if len(sys.argv) > 5 else "/tmp/qa_pass_house_yctkgk7o"
    img = cv2.imread(src)
    img = maze(img, pdir) if vp == "VP-MAZE-C-DAY" else gard(gard_lawn(img, pdir, dusk), dusk)
    cv2.imwrite(out, img, [cv2.IMWRITE_JPEG_QUALITY, 90])
