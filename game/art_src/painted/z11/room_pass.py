"""room_pass.py — the secret passages VP-PASS-1 / VP-PASS-2 for z10/pano_paint.py (slice-11 4.1–4.4, 5.1–5.5):
old brick walls and low vault with the remains of the cellar's lime wash (more bare brick than the cellar above,
soot along the crown where lanterns have passed), dry worn stone flags with dust, oak ladder, flight and panel
backs, plank niche door and hatch; iron, brass, wire, insulators, wax, crumbs, grease, the periscope's slits and the
first fork's stone keep the blockout with a material tint (they are puzzle objects or engine spots, 5.4/5.5).
Light: the lantern only (4.4) — the blockout's lantern pool, made to fall off faster into darkness.
The node is chosen by the environment variable NODE=1|2 (one spec for both, so the two read as one place)."""
import os, sys
import numpy as np, cv2
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "z10")); import wtex as T
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import tex11 as M11   # pass 2: photographed materials

NODE = os.environ.get("NODE", "1")
FP = float(os.environ.get("FLOOR", 0.85 - 3.0 - 2.2))   # the passages' floor (blockout_zone11.gd); close-up sets: their own
EYE = {"1": (-14.1, FP + 1.6, -58.0), "2": (8.4, FP + 1.6, -53.8)}[NODE]
TOWARD = {"1": 180.0, "2": 90.0}[NODE]
_a = np.radians(TOWARD)
LANT = (EYE[0] + np.sin(_a) * 0.25, FP + 1.15, EYE[2] - np.cos(_a) * 0.25)
if os.environ.get("LANT"):                                 # close-ups: the lantern by the camera (cu_paint11)
    LANT = tuple(float(v) for v in os.environ["LANT"].split(","))
REACH = float(os.environ.get("REACH", "3.5"))
P = "pass" + NODE
SMOOTH = {"mark": 25, "peristone": 6, "cell": 12, "soot": 12, "sill": 6, "wall": 9, "vault": 30, "floor": 5, "ceil": 30}
GAMMA = {"wall": 1.35, "vault": 1.35, "floor": 1.4, "ceil": 1.4}


def strips(m, walls, minspan=25):
    """The blockout's course strips (long, a few px thick meshes on the walls; prep11.py takes them out of the light):
    painted as the wall they lie on."""
    out = np.zeros(m.shape, bool)
    for i in np.unique(m[walls]):
        mi = m == i; ys, xs = np.nonzero(mi); span = xs.max() - xs.min() + 1
        if span > minspan and mi.sum() / span < max(7, 0.025 * m.shape[0]):
            out |= mi
    return out


def minspan(g):
    """Close-ups (their npz carries the camera, "eye"): only strips longer than 6 % of the frame, so a glyph's
    stroke on a tablet (an arrow's shaft) is never taken for a course."""
    return 0.06 * g["mesh"].shape[1] if "eye" in g else 25


def classify(g):
    n = g["normal"]; y = g["xyz"][..., 1]; m = g["mesh"] > 0
    o = lambda k: g.get("o_" + k, np.zeros_like(m))
    walls = o(P + "_walls") | o("passmain")
    vault = o(P + "_vault")
    ny = np.abs(n[..., 1])
    floor = (o(P + "_floor") | (walls & (ny > 0.8) & (y < FP + 0.05)))
    st = strips(g["mesh"], walls, minspan(g))
    wall = (walls & ~floor & (ny < 0.3)) | st
    ceil = (walls | vault) & (ny > 0.9) & (y > FP + 1.5)
    vlt = (vault | (walls & (ny >= 0.3))) & ~ceil & ~floor & ~st
    c = {"wall": wall, "vault": vlt, "ceil": ceil, "floor": floor}
    def rel(k):                                            # a mesh's place in its object (blockout order)
        mi = g["mesh"] * o(k); ids = np.unique(mi[mi > 0])
        return np.where(mi > 0, mi - ids.min(), -1) if len(ids) else np.full(mi.shape, -1)
    if NODE == "1":
        # the trap (_flight_p34): strings 0-1, treads 2-18, floor 19, brick mass 20, oak landing 21, jamb 22, the
        # shaft's brick sides 23-27, soffit 28, lintel 29, iron handrails 30 on
        fr = rel("pass1_flight")
        c["oak"] = o("pass1_ladder") | ((fr >= 0) & (fr <= 18)) | (fr == 21)
        floor = floor | (fr == 19)
        wall = wall | np.isin(fr, (20, 22, 23, 24, 25, 26, 27, 29))
        ceil = ceil | (fr == 28)
        c["iron"] = fr >= 30
        # the shaft over the ladder's hole: black sides (sooty brick), its dark top; the cellar's glimpse (4) keeps
        sh = rel("pass1_shaft")
        wall = wall | ((sh >= 0) & (sh <= 3) & (ny < 0.5))
        ceil = ceil | ((sh >= 0) & (sh <= 3) & (ny >= 0.5))
        c["wall"] = wall & ~c["oak"]; c["floor"] = floor; c["ceil"] = ceil
        c["panel"] = o("pass1_p34")
        c["sill"] = o("pass1_crawl") & (ny > 0.8)
        c["soot"] = o("pass1_crawl") & (ny <= 0.8)   # the crawl's sooty brick sides (its dark back stays dark: its light)
        # the niche's meshes in blockout order (_niche, _niche_door): sill, back, jambs, lintel; the closed door's
        # three planks and two battens, its iron and brass; the open door's planks and battens 24 meshes on
        ni = g["mesh"] * o("pass1_niche"); ids = np.unique(ni[ni > 0])
        if len(ids):
            b0 = ids.min(); rel = np.where(ni > 0, ni - b0, -1)
            c["sill"] = c["sill"] | (rel == 0) if "sill" in c else (rel == 0)
            c["reveal"] = (rel >= 1) & (rel <= 4)
            c["door"] = np.isin(rel, (5, 6, 7, 24, 25, 26))
            c["batten"] = np.isin(rel, (8, 9, 27, 28))
            # the closed door's hasp (10) and shackle (11-13): iron; the padlock's body (14) and wheels (15-18): old
            # brass; its grooves «_ _ / _ _» (19-23) keep; the open door's iron and padlock (29 on) by colour
            bb = g["_blk"]; yel = (bb[..., 2] > bb[..., 0] * 1.35) & (bb[..., 1] > bb[..., 0] * 1.15)
            late = rel >= 29
            c["brass"] = np.isin(rel, (14, 15, 16, 17, 18)) | (late & yel)
            c["iron"] = np.isin(rel, (10, 11, 12, 13)) | (late & ~yel)
        ci = g["mesh"] * o("pass1_cache_inside"); ids = np.unique(ci[ci > 0])
        if len(ids):                                       # cloth, two loaves, the paper (its strokes, grease keep)
            rel = np.where(ci > 0, ci - ids.min(), -1)
            c["cloth"] = rel == 0; c["bread"] = (rel == 1) | (rel == 2); c["scrap"] = rel == 3
    else:
        # the hatch (_hatch): oak frame 0-2, plank leaf 3, iron straps 4-5, the landing's sooty box 6-9, its top 10
        hr = rel("pass2_hatch")
        c["door"] = (hr >= 0) & (hr <= 3)
        c["iron"] = np.isin(hr, (4, 5)) | ((rel("pass2_ladder") >= 0) & (rel("pass2_ladder") <= 14))
        c["wall"] = c["wall"] | ((hr >= 6) & (hr <= 9) & (ny < 0.5))
        c["ceil"] = c["ceil"] | ((hr >= 6) & (ny >= 0.5))
        c["steps"] = o("pass2_maze_steps")
        c["mark"] = o("pass_mark")
        c["peri"] = o("pass2_periscope")                   # sill and lintels: stone; the dark cells: niches in the wall
    b = g["_blk"]
    lum = b.mean(2)
    # iron, brass, grease, wire, wax, emissive slits: never painted over (keep) — only their wooden parts above,
    # recognised by colour (iron parts are grey in the blockout: small chroma)
    grey = ((np.abs(b[..., 2] - b[..., 0]) < 18) & (lum > 35)) | (lum > 225) | ((b[..., 0] > 150) & (b[..., 1] > 200))
    for k in ("oak", "panel"):
        if k in c:
            c[k] = c[k] & ~grey
    if "peri" in c:
        # _periscope in blockout order: the sill 0; the lantern's cell (box 1, lintel 2, soot over it 3); four mirror
        # cells (box, lintel, the mirror's edge) 4-15; the grating's cell (box 16, lintel 17, bars 18-22)
        pe = c.pop("peri"); pr = rel("pass2_periscope")
        c["cell"] = np.isin(pr, (1, 4, 7, 10, 13, 16))
        c["peristone"] = np.isin(pr, (0, 2, 5, 8, 11, 14, 17))
        c["soot"] = pr == 3
        c["iron"] = c["iron"] | (pr >= 18)
    return c


def wall_uv(X, Y, Z, N):
    return np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), Z, X), Y


def limebrick(u, v, height, seed):
    """pass 1's material (kept for reference; pass 2 paints tex11.brickwall)."""
    a, _ = T.bricks(u, v, (42, 54, 80), (70, 80, 92), seed=seed, var=0.35)
    return a


def _brick(X, Y, Z, N, **kw):
    u, v = wall_uv(X, Y, Z, N)
    return M11.brickwall(u, v, Y - FP, M11.wall_id(X, Z, N), _FP[0], **kw)


_FP = [None]
_G = [None]
_FPC = {}


def _footprint3d(X, Y, Z):
    """Metres of surface under one screen pixel, from the 3D points of neighbouring pixels (clipped at edges)."""
    P = np.stack([X, Y, Z], -1)
    dx = np.linalg.norm(np.diff(P, axis=1, append=P[:, -1:]), axis=-1)
    dy = np.linalg.norm(np.diff(P, axis=0, append=P[-1:, :]), axis=-1)
    fp = np.minimum(np.minimum(dx, dy), 0.02)
    return cv2.medianBlur(fp.astype(np.float32), 5)


def paint(name, X, Y, Z, N, B, hard):
    return packed(_paint, name, X, Y, Z, N, B, hard)


def packed(fn, name, X, Y, Z, N, B, hard):
    """Paint only the pixels of the class (and a rim for its soft border), packed into rows of 4096 so the
    materials' noise is not evaluated over the whole panorama for every class."""
    key = id(X)
    if key not in _FPC:
        _FPC.clear(); _FPC[key] = _footprint3d(X, Y, Z)
    fp = _FPC[key]
    m = cv2.dilate(hard.astype(np.uint8), np.ones((7, 7), np.uint8)).astype(bool)
    idx = np.flatnonzero(m)
    if len(idx) == 0:
        return np.zeros(X.shape + (3,), np.float32)
    n = len(idx); Wp = 4096; k = -(-n // Wp); pad = k * Wp - n
    def pk(a):
        f = a.reshape(-1, *a.shape[2:])[idx]
        if pad:
            f = np.concatenate([f, np.repeat(f[-1:], pad, 0)], 0)
        return f.reshape(k, Wp, *a.shape[2:])
    _FP[0] = pk(fp)
    if name in ("mark", "paper"):                          # the marks on a plate: found on the whole frame
        _G[0] = pk(_strokes(B, hard, name)[..., 0])[..., None]
    r = fn(name, pk(X), pk(Y), pk(Z), pk(N), pk(B), pk(hard))
    out = np.zeros((X.size, 3), np.float32)
    out[idx] = np.broadcast_to(r, (k, Wp, 3)).reshape(-1, 3)[:n]
    return out.reshape(X.shape + (3,))


def _tri(X, Y, Z, N):
    """Plaster and stone laid by the dominant axis of the normal."""
    ax = np.argmax(np.abs(N), -1)
    return np.where(ax == 0, Z, X), np.where(ax == 1, Z, Y)


def _strokes(B, hard, k):
    """The blockout's dark marks on a plate as a 0..1 albedo factor; THICK=px thickens them (the meaning kept)."""
    lum = B.mean(2); med = np.median(lum[hard]) if hard.any() else 1.0
    g = np.clip(lum / med, 0.12, 1.1)
    t = int(os.environ.get("THICK", "0"))
    if t and k == "mark":
        d = ((g < 0.75) & hard).astype(np.uint8)
        # only the small strokes (the record): the north sign (the largest mark) keeps its drawing — its filled
        # point is the meaning
        n_, lab, st, _ = cv2.connectedComponentsWithStats(d, connectivity=8)
        if n_ > 2:
            big = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])
            d = ((lab > 0) & (lab != big) & (st[lab, cv2.CC_STAT_AREA] < 0.5 * st[big, cv2.CC_STAT_AREA])).astype(np.uint8)
        d = cv2.dilate(d, cv2.getStructuringElement(cv2.MORPH_CROSS, (2 * t + 1, 2 * t + 1)))
        d = cv2.GaussianBlur(d.astype(np.float32), (0, 0), 0.5)
        g = np.minimum(g, 1 - 0.8 * d)
    return g[..., None]


def _paint(name, X, Y, Z, N, B, hard):
    if name == "bread":                                   # crust (photo), flour on top
        u, v = _tri(X, Y, Z, N)
        cr = M11.recolour(M11.samp("crust", 260 + u * 1900, 180 + v * 1900, _FP[0] * 1900), (34, 70, 120), 1.0, "crust")
        return cr
    if name == "cloth":                                   # unbleached linen (photo)
        u, v = X, Z
        return M11.recolour(M11.samp("linen", u * 2600, v * 2600, _FP[0] * 2600), (128, 146, 158), 1.0, "linen")
    if name == "scrap":                                   # the scrap of paper in the cache (its strokes keep)
        u, v = X, Z
        return M11.recolour(M11.samp("paper", u * 2400, v * 2400, _FP[0] * 2400), (120, 150, 168), 1.0, "paper")
    if name in ("brass", "iron"):                         # old dull brass with dark patina; black iron with rust
        u, v = _tri(X, Y, Z, N)
        t = M11.samp("iron", u * 3000, v * 3000, _FP[0] * 3000)
        if name == "brass":
            return M11.recolour(t, (40, 74, 96), 0.9, "iron")
        return M11.recolour(t, (56, 60, 66), 1.0, "iron")      # lit by the lantern: the ladder must read
    if name == "soot":
        return _brick(X, Y, Z, N, soot=1.0, wash=0.0) * 0.55
    if name == "reveal":
        return _brick(X, Y, Z, N, wash=0.05) * 0.7
    if name == "batten":
        u, v = wall_uv(X, Y, Z, N)
        return M11.oak(u, Y, _FP[0], (22, 31, 44), 0.06, 23)
    if name == "wall":
        return _brick(X, Y, Z, N)
    if name in ("vault", "ceil"):                         # lime plaster on the vault, sooted along the crown
        # the chamfers' normals sit near 45°: laid along the wall (a per-pixel axis choice would stripe them)
        u, v = wall_uv(X, Y, Z, N) if name == "vault" else (X, Z)
        h = Y - FP if name == "vault" else np.full_like(Y, 2.2)
        return M11.plaster(u, v, np.maximum(h, 1.6), _FP[0], soot=0.85, fall=0.1)
    if name in ("steps", "sill"):
        hor = (np.abs(N[..., 1]) > 0.7)[..., None]
        f = T.flags(X * 1.3, Z * 1.3, (64, 72, 80), (48, 52, 58))
        u, v = _tri(X, Y, Z, N)
        f = f * (M11.samp("stone", u * 1500, v * 1500, _FP[0] * 1500) / M11.tex("stone")[1]).mean(-1, keepdims=True) ** 0.8
        return np.where(hor, f, _brick(X, Y, Z, N, wash=0.0))
    if name == "paper":                                   # a scrap of paper pinned up: the dash kept
        u, v = wall_uv(X, Y, Z, N)
        p = M11.recolour(M11.samp("paper", u * 2400, v * 2400, _FP[0] * 2400), (126, 154, 170), 0.9, "paper")
        return p * _G[0]
    if name == "mark":                                     # a plate of grey limestone; the grooves and glyphs kept
        u, v = wall_uv(X, Y, Z, N)
        st = M11.recolour(M11.samp("stone", u * 2200, v * 2200, _FP[0] * 2200), (76, 80, 80), 1.0, "stone")
        return st * _G[0]
    if name == "peristone":                                # the periscope's sill and lintels: stone set in the wall
        u, v = _tri(X, Y, Z, N)
        return M11.recolour(M11.samp("stone", u * 1800, v * 1800, _FP[0] * 1800), (50, 53, 55), 1.0, "stone")
    if name == "cell":                                     # the dark of a niche cut into the wall: its depth
        # the cells of _periscope (z centre, width, height; bottom at PERI_Y - 0.16): local coordinates in each,
        # a sooty brick reveal seen at its edges, black deep in, the lantern's light on the lip of its floor
        a = np.zeros(X.shape + (3,), np.float32)
        y0 = FP + 1.4 - 0.16
        d = np.full(X.shape, 1.0, np.float32)
        for zc, w, h in ((-54.38, 0.24, 0.28), (-54.08, 0.14, 0.2), (-53.85, 0.14, 0.2), (-53.62, 0.14, 0.2),
                         (-53.39, 0.14, 0.2), (-53.12, 0.2, 0.24)):
            lu = np.abs(Z - zc) / (w / 2); lv = (Y - y0) / h
            inside = (lu <= 1.05) & (lv >= -0.05) & (lv <= 1.05)
            e = np.minimum(1 - lu, np.minimum(lv, 1 - lv))                   # 0 at the edge, 0.5 in the middle
            d = np.where(inside, np.clip(e / 0.18, 0, 1), d)
            lip = inside & (lv < 0.12)
            d = np.where(lip, np.minimum(d, 0.35 + lv * 2), d)
        rv = _brick(X, Y, Z, N, wash=0.0, soot=1.0) * 0.5
        a = rv * (1 - d[..., None]) * 0.9 + np.array([7, 8, 9], np.float32) * d[..., None]
        return a
    if name == "floor":
        f = T.flags(X, Z, (70, 78, 86), (52, 57, 62))
        f = f * (M11.samp("stone", X * 1200, Z * 1200, _FP[0] * 1200) / M11.tex("stone")[1]).mean(-1, keepdims=True) ** 0.7
        dust = np.clip(0.55 + 0.6 * T.fbm(X, Z, 0.5, 4, 16), 0, 1)[..., None]      # dry dust, thicker by the walls
        return (f * (1 + 0.08 * T.fbm(X, Z, 0.3, 3, 15))[..., None]) * (1 - 0.35 * dust) + np.array([74, 84, 92], np.float32) * 0.35 * dust
    if name == "oak":                                      # the ladder's poles and rungs, the flight: worn oak
        u, v = wall_uv(X, Y, Z, N)
        hor = (np.abs(N[..., 1]) > 0.7)
        wear = M11.ss(-0.1, 0.5, T.fbm(X, Z, 0.15, 3, 13))
        a_h = M11.oak(Z, X, _FP[0], (30, 44, 62), 0.17, 12, wear)
        a_v = M11.oak(Y + Z * 0.4, u, _FP[0], (26, 38, 56), 0.05, 11, wear * 0.5)
        return np.where(hor[..., None], a_h, a_v)
    if name in ("panel", "door"):
        u, v = wall_uv(X, Y, Z, N)
        if np.abs(N[..., 1]).mean() > 0.5:                  # the hatch: boards seen from below
            return M11.oak(Z, X, _FP[0], (28, 40, 56), 0.13, 21)
        return M11.oak(Y, u, _FP[0], (30, 42, 58), 0.16 if name == "panel" else 0.13, 21)
    return B


def keep(B):
    """Puzzle objects and small things (iron, brass, wire, insulators, wax, crumbs, grease, the stone of the first
    fork, the periscope): the blockout, its orange cast pulled toward the lantern's warm white, a little darker."""
    g = B.mean(2, keepdims=True)
    return (0.72 * B + 0.28 * g) * np.array([0.9, 0.9, 0.92], np.float32)


def finish(out, B, L, xyz, M):
    X, Y, Z, N = xyz
    d2 = (X - LANT[0]) ** 2 + (Y - LANT[1]) ** 2 + (Z - LANT[2]) ** 2
    # the lantern's pool: bright within ~1.5 m, falling into darkness by ~4 m (4.4); the blockout's omni is too even
    lit = 0.4 + 0.75 / (1.0 + d2 / REACH)
    if os.environ.get("LITOFF"):                           # close-up sets: the blockout's spot is the light
        lit = np.ones_like(d2)
    sky = ~np.isfinite(X) | (X == 0) & (Y == 0) & (Z == 0)
    any_surface = np.zeros(L.shape, bool)
    for m in M.values():
        any_surface |= m
    out = out * np.where(any_surface, lit, np.clip(lit, 0.35, 1.2))[..., None]
    # the warm oil-lantern grade, the house's dark grade on top (decision 53, as the cellar)
    o = out / 255.0
    o = o * np.array([0.74, 0.92, 1.05])                    # pass 2: browner, less orange
    o = o * 0.85 + o.mean(-1, keepdims=True) * 0.15        # and a little duller
    o = o * 0.86 * float(os.environ.get("EXPO", "1"))
    o = 0.025 + 0.975 * o ** 1.12
    return o * 255
