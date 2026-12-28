"""room_tow.py — zone 12, inside the tower (slice-12 4.1–4.4, 14.4), for z10/pano_paint.py; second artist.
The method of zone 11 pass 2: photographed flat materials (zone 11's set, z11/tex — fal never saw a frame) laid in
world space on the current blockout geometry. NODE=land|quiet|mech:
  land  — the lower landing VP-TOW-LANDING: the same old brick as the passage that leads to it (VP-PASS-2 stands in
          this tower's foot), stone flags, the plastered vault; oak door П37 with its iron; stone newel stair;
  quiet — the Silent Chamber: the same brick, damper and sootier (a candle stub, years shut), flags, oak bench;
  mech  — the mechanism room high up: drier brick, little damp, dust; oak plank floor.
Puzzle objects and everything small (the door's plate and discs, the notes, the bowl, the dials and their ink, the
frame, the panel, the levers, the keys, the grates, the cage, the bells) keep the blockout's own picture — every mark
as drawn and lit — only toned to old iron / wood / bronze and given the grain of the photographs («obj»: its shade is
1, the blockout already holds its light). People stay blockout (fig_*)."""
import os, sys
import numpy as np, cv2
_H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(_H, "..", "z10")); import wtex as T
sys.path.insert(0, os.path.join(_H, "..", "z11")); import tex11 as M11
_n = os.environ.get("NODE"); os.environ["NODE"] = "2"     # room_pass reads its own node at import
import room_pass as R                                     # packed painting, footprint, strips
if _n is None:
    del os.environ["NODE"]
else:
    os.environ["NODE"] = _n

NODE = os.environ.get("NODE", "land")
FLOOR = float(os.environ.get("FLOOR", {"mech": 16.8, "obs": 24.6}.get(NODE, 0.85 - 3.0 - 2.2 - 3.0)))
LANT = tuple(float(v) for v in os.environ.get("LANT", "0,0,0").split(","))
REACH = float(os.environ.get("REACH", {"mech": "5.0", "quiet": "5.0", "obs": "5.0"}.get(NODE, "3.5")))   # the chamber: candle + lantern
SMOOTH = {"deskwood": 2, "lime": 9, "wall": 9, "vault": 30, "floor": 5, "ceil": 30, "steps": 4, "bench": 3, "door": 3}
GAMMA = {"brass": 1.1, "deskwood": 1.1, "wall": 1.35, "vault": 1.35, "floor": 1.4, "ceil": 1.4}
WALLS = ("z12_land_walls", "z12_quiet_walls", "z12_mech_walls", "z12_partition", "z12_tambour", "z13_roof")
FLOORS = ("z12_land_floor", "z12_quiet_floor", "z12_mech_floor", "z13_floor")
PEOPLE = ("fig", "tarn", "people")


def classify(g):
    n = g["normal"]; y = g["xyz"][..., 1]; m = g["mesh"] > 0
    o = lambda k: g.get("o_" + k, np.zeros_like(m))
    any_o = lambda ks: np.logical_or.reduce([o(k) for k in ks])
    ppl = np.zeros_like(m)
    for k in g:
        if k.startswith("o_") and any(p in k for p in PEOPLE):
            ppl |= g[k]
    walls = any_o(WALLS); fl = any_o(FLOORS)
    # unnamed big meshes (the passage from П36, lintels, the shaft's sides): structure, if they look like the walls
    named = np.logical_or.reduce([g[k] for k in g if k.startswith("o_")] or [np.zeros_like(m)])
    bb = g["_blk"]; sat_ = (bb.max(-1) - bb.min(-1)) / np.maximum(bb.mean(-1), 1)
    if walls.any() and NODE == "land":                    # (the landing only: in the mechanism room the great
        sw = float(np.median(sat_[walls]))               # dial's backing is such a mesh)
        for i in np.unique(g["mesh"][m & ~named]):
            mi = g["mesh"] == i
            if mi.sum() > 0.0015 * m.size and abs(float(np.median(sat_[mi])) - sw) < 0.4:   # 0.15 → 0.4 (28.12)
                walls = walls | mi
    ny = np.abs(n[..., 1])
    if NODE == "land":                                    # 28.12: a floor slab's sides (the П36 passage) are walls
        walls = walls | (fl & (ny < 0.3)); fl = fl & (ny >= 0.3)
    floor = fl | (walls & (ny > 0.8) & (y < FLOOR + 0.05))
    st = R.strips(g["mesh"], walls, R.minspan(g))
    wall = (walls & ~floor & (ny < 0.3)) | st
    ceil = walls & (ny > 0.9) & (y > FLOOR + 1.5)
    vault = walls & ~ceil & ~floor & ~st & (ny >= 0.3)
    b = g["_blk"]; lum = b.mean(2)
    grey = ((np.abs(b[..., 2] - b[..., 0]) < 18) & (lum > 25)) | (lum > 225)
    door = o("z12_door") & ~grey
    steps = o("z12_stair")
    bench = o("z12_quiet_bench") & ~grey
    c = {"wall": wall & ~ppl, "vault": vault, "ceil": ceil, "floor": floor & ~ppl, "door": door, "steps": steps,
         "bench": bench}
    c["lime"] = np.zeros_like(m)
    for k, mg in (("z12_quiet_notes", 0.18), ("z12_panel", 0.12)):
        nt = o(k)                                         # QUIET-02's charcoal notes and MECH-03's dark panel: on a
        if nt.any():                                      # patch of old limewash (on dark brick they would not read)
            P_ = g["xyz"][nt]; lo = np.nanmin(P_, 0) - mg; hi = np.nanmax(P_, 0) + mg
            inb = np.all((g["xyz"] >= lo) & (g["xyz"] <= hi), -1)
            c["lime"] = c["lime"] | (c["wall"] & inb); c["wall"] = c["wall"] & ~inb
    if NODE == "obs":                                     # zone 13: the glazed slits and oculi — moonlit glass, kept
        gl = g["glass"].astype(bool) if "glass" in g else np.zeros_like(m)
        lb = g["_blk"].mean(-1)                           # (the pass marks no glass: the slits and oculi are the
        for i in np.unique(g["mesh"][o("z13_roof")]):     # roof's bright meshes)
            mi = g["mesh"] == i
            if np.median(lb[mi]) > 170:
                gl = gl | mi
        for k in list(c):
            c[k] = c[k] & ~gl
        c["glass"] = gl & m
        c["screen"] = o("z13_table") & (ny > 0.8)          # the camera obscura's white table: dark in the base (4.5)
        c["eyepiece"] = o("z13_eyepiece")                 # OBS-01's socket: the blockout's own colour (its outline)
        # finishing pass 28.12: real materials on the observatory's things, lit by the blockout's own light
        bb = g["_blk"]; bl_ = np.maximum(bb[..., 0], 1.0); lum_ = bb.mean(-1)
        yel_ = (bb[..., 2] > bl_ * 1.3) & (bb[..., 1] > bl_ * 1.12) & (lum_ > 40)
        met = o("z13_telescope") | o("z13_crown") | o("z13_globe")
        br_ = np.zeros_like(m)                            # whole meshes (a ring's shaded steps too, not petals)
        for i in np.unique(g["mesh"][met]):
            mi = (g["mesh"] == i) & met
            if yel_[mi].mean() > 0.35:
                br_ |= mi
        c["brass"] = br_ & ~c["eyepiece"]                 # the telescope's stepped ring, the meridian, the crown
        c["globe"] = o("z13_globe") & ~c["brass"]          # the sphere: brighter than before, its varnish
        sat_d = (bb.max(-1) - bb.min(-1)) / np.maximum(lum_, 1)
        dk = o("z13_desk")
        c["paper"] = dk & (lum_ > 120) & (sat_d < 0.45)    # drawings on Tarn's desk
        c["deskwood"] = dk & ~c["paper"] & (sat_d >= 0.45) & (lum_ < 170)
    c["char"] = o("z12_quiet_notes")
    c["bells"] = o("z12_bells")
    tx = np.zeros_like(m)                                 # 28.12: things that get a real grain (wood / iron / clay)
    for k in ("z12_frame", "z12_cage", "z12_keys", "z12_quiet_bowl", "z13_table", "z13_mirror"):   # not the hatch: its outline (obj_match)
        tx |= o(k)
    taken0 = np.logical_or.reduce(list(c.values()))
    c["objtex"] = tx & ~taken0 & ~ppl
    taken = np.logical_or.reduce(list(c.values()))
    c["obj"] = m & ~taken & ~ppl                          # everything else but people: the blockout, toned + grain
    return c


def shade(name, X, Y, Z, N, r):
    if name in ("obj", "char", "bells", "glass", "screen", "eyepiece", "globe", "paper", "objtex"):
        return np.ones_like(r)
    if name == "floor" and NODE == "mech":                # the grate's moon-shadow lattice on the boards: softer
        return r ** 0.6
    return r


def wall_uv(X, Y, Z, N):
    return np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), Z, X), Y


def _brick(X, Y, Z, N, **kw):
    u, v = wall_uv(X, Y, Z, N)
    if NODE == "mech":                                    # high and dry: no damp, little wash, dust not soot
        kw = {"damp": -1.0, "wash": 0.06, "soot": 0.25, **kw}
    elif NODE == "quiet":
        kw = {"soot": 0.9, **kw}
    return M11.brickwall(u, v, Y - FLOOR, M11.wall_id(X, Z, N), R._FP[0], **kw)


def paint(name, X, Y, Z, N, B, hard):
    return R.packed(_paint, name, X, Y, Z, N, B, hard)


def _paint(name, X, Y, Z, N, B, hard):
    fp = R._FP[0]
    if NODE == "obs" and name in ("wall", "vault", "ceil"):   # zone 13: the hip roof from inside — old pine boards
        u, v = wall_uv(X, Y, Z, N)                        # down the slope, dark with age, a little lighter by the oculi
        a_ = M11.oak(u, Y + 0.3 * (X + Z), fp, (26, 38, 54), 0.18, 51)
        return a_ * (0.85 + 0.15 * T.fbm(X, Z, 0.4, 3, 52))[..., None]
    if name == "wall":
        return _brick(X, Y, Z, N)
    if name in ("vault", "ceil"):
        u, v = wall_uv(X, Y, Z, N) if name == "vault" else (X, Z)
        h = Y - FLOOR if name == "vault" else np.full_like(Y, 2.2)
        return M11.plaster(u, v, np.maximum(h, 1.6), fp, soot=0.4 if NODE == "mech" else 0.85, fall=0.1)
    if name == "floor":
        if NODE in ("mech", "obs"):                       # worn oak boards, dust in the joints
            wear = M11.ss(-0.1, 0.5, T.fbm(X, Z, 0.15, 3, 13))
            return M11.oak(Z, X, fp, (34, 48, 66), 0.16, 41, wear) * 0.9
        f = T.flags(X, Z, (70, 78, 86), (52, 57, 62))
        f = f * (M11.samp("stone", X * 1200, Z * 1200, fp * 1200) / M11.tex("stone")[1]).mean(-1, keepdims=True) ** 0.7
        dust = np.clip(0.55 + 0.6 * T.fbm(X, Z, 0.5, 4, 16), 0, 1)[..., None]
        return f * (1 - 0.3 * dust) + np.array([70, 80, 88], np.float32) * 0.3 * dust
    if name == "steps":                                   # the newel stair: worn stone
        u, v = R._tri(X, Y, Z, N)
        s = M11.recolour(M11.samp("stone", u * 1500, v * 1500, fp * 1500), (60, 66, 70), 1.0, "stone")
        return s * (0.9 + 0.1 * T.fbm(X, Z, 0.2, 3, 17))[..., None]
    if name == "door":                                    # П37: oak planks, vertical
        u, v = wall_uv(X, Y, Z, N)
        return M11.oak(Y, u, fp, (30, 42, 58), 0.13, 21)
    if name == "bench":
        hor = (np.abs(N[..., 1]) > 0.7)[..., None]
        u, v = wall_uv(X, Y, Z, N)
        return np.where(hor, M11.oak(X, Z, fp, (32, 44, 60), 0.14, 27), M11.oak(u, Y, fp, (26, 36, 50), 0.14, 28))
    if name == "lime":                                    # old limewash over the brick, grey with grime
        u, v = wall_uv(X, Y, Z, N)
        pl = M11.plaster(u, v, np.full_like(Y, 1.2), fp, soot=0.0, fall=0.04)
        return pl * 1.15
    if name == "glass":                                   # moonlight through old glass: cool, not blown
        return (0.6 * B + 0.4 * B.mean(-1, keepdims=True)) * np.array([1.0, 0.92, 0.8], np.float32) * 0.8
    if name == "brass":                                   # old brass: the photo's grain in a brass colour, the
        u, v = R._tri(X, Y, Z, N)                         # blockout's own light (shade) gives the steps and glints
        return M11.recolour(M11.samp("iron", u * 2400, v * 2400, fp * 2400), (30, 76, 116), 0.3, "iron")
    if name == "globe":                                   # the varnished celestial sphere, a shade lighter
        u, v = R._tri(X, Y, Z, N)
        t = M11.samp("plaster", u * 1800, v * 1800, fp * 1800)
        gr = (t.mean(-1, keepdims=True) / max(float(M11.tex("plaster")[1].mean()), 1.0)) ** 0.5
        return _tone(B) * 1.3 * np.clip(gr, 0.75, 1.25)
    if name == "paper":                                   # drawings: the blockout's lines on old paper
        u, v = R._tri(X, Y, Z, N)
        t = M11.samp("paper", u * 2400, v * 2400, fp * 2400)
        gr = (t.mean(-1, keepdims=True) / max(float(M11.tex("paper")[1].mean()), 1.0)) ** 0.7
        return _tone(B) * np.array([0.9, 0.97, 1.0], np.float32) * np.clip(gr, 0.7, 1.3)
    if name == "deskwood":
        u, v = wall_uv(X, Y, Z, N)
        hor = (np.abs(N[..., 1]) > 0.7)[..., None]
        return np.where(hor, M11.oak(X, Z, fp, (30, 44, 62), 0.15, 61), M11.oak(u, Y, fp, (26, 38, 54), 0.15, 62))
    if name == "eyepiece":
        return B * 0.9
    if name == "objtex":                                  # the blockout's picture with a real grain: wood where it
        u, v = R._tri(X, Y, Z, N)                         # is warm, iron where grey (crockery: the same, clay-like)
        warm = (B[..., 2:3] > B[..., 0:1] * 1.25)
        w_ = M11.samp("oak", u * 2000, v * 300, fp * 2000)
        i_ = M11.samp("iron", u * 2400, v * 2400, fp * 2400)
        gw = (w_.mean(-1, keepdims=True) / max(float(M11.tex("oak")[1].mean()), 1.0)) ** 0.55
        gi = (i_.mean(-1, keepdims=True) / max(float(M11.tex("iron")[1].mean()), 1.0)) ** 0.5
        return _tone(B) * np.clip(np.where(warm, gw, gi), 0.6, 1.4)
    if name == "screen":                                  # the plaster-white table top in the dark: a dim grey,
        u, v = R._tri(X, Y, Z, N)                         # a gesso surface with its grain
        t = M11.samp("plaster", u * 1500, v * 1500, fp * 1500)
        gr = (t.mean(-1, keepdims=True) / max(float(M11.tex("plaster")[1].mean()), 1.0)) ** 0.6
        return _tone(B) * 0.45 * np.clip(gr, 0.7, 1.3)
    if name == "char":                                    # charcoal: neutral black-grey, the blockout's marks
        return np.repeat(B.mean(-1, keepdims=True), 3, -1) * 0.5
    if name in ("obj", "bells"):
        return _obj(X, Y, Z, N, B)
    return B


def _tone(B):
    """The blockout's colour toned to the house: saturated yellow → old dull brass, saturated orange → a little
    browner, the rest nearly as it is. Soft weights (a hard threshold left ragged patches on the pale great dial)."""
    lum = B.mean(-1, keepdims=True)
    sat = (B.max(-1, keepdims=True) - B.min(-1, keepdims=True)) / np.maximum(lum, 1)
    bl = np.maximum(B[..., 0:1], 1.0)
    w_s = M11.ss(0.55, 0.85, sat)
    w_y = w_s * M11.ss(1.15, 1.45, B[..., 1:2] / bl) * M11.ss(1.1, 1.35, B[..., 2:3] / bl)
    w_w = w_s * M11.ss(1.1, 1.35, B[..., 2:3] / bl) * (1 - w_y)
    g = 0.8 * B + 0.2 * lum
    brass = (0.3 * B + 0.7 * lum) * np.array([0.42, 0.5, 0.56] if NODE != "obs" else [0.32, 0.52, 0.68], np.float32)
    return g * (1 - w_y - w_w) * np.array([0.98, 0.98, 1.0], np.float32) + brass * w_y \
        + g * np.array([0.95, 0.9, 0.82], np.float32) * w_w


def _obj(X, Y, Z, N, B):
    """The blockout's own picture (lit, every mark kept), toned (_tone), with the photographs' fine grain."""
    u, v = R._tri(X, Y, Z, N)
    t = M11.samp("iron", u * 2600, v * 2600, R._FP[0] * 2600)
    gr = (t.mean(-1, keepdims=True) / max(float(M11.tex("iron")[1].mean()), 1.0)) ** 0.15
    return _tone(B) * np.clip(gr, 0.8, 1.2)


def keep(B):
    return _tone(B) * 0.94


def finish(out, B, L, xyz, M):
    X, Y, Z, N = xyz
    d2 = (X - LANT[0]) ** 2 + (Y - LANT[1]) ** 2 + (Z - LANT[2]) ** 2
    lit = 0.45 + 0.7 / (1.0 + d2 / REACH)
    if os.environ.get("LITOFF"):
        lit = np.ones_like(d2)
    if NODE == "mech":                                    # the moon through the grated ceiling: the bells and the
        sky = ~np.isfinite(Y) | ((X == 0) & (Y == 0) & (Z == 0))          # sky above keep their light
        up_ = np.where(sky, 1.0, M11.ss(FLOOR + 2.4, FLOOR + 3.2, Y))
        lit = lit * (1 - up_) + np.maximum(lit, 0.95) * up_
    if "eyepiece" in M:
        lit = np.where(M["eyepiece"], 1.0, lit)
    if "obj" in M:                                        # puzzle objects: never darker than the blockout shows them
        lit = np.where(M["obj"], np.maximum(lit, 0.85), lit)
    out = out * lit[..., None]
    o = out / 255.0
    o = o * np.array([0.74, 0.92, 1.05])                  # zone 11's grade: browner, less orange
    o = o * 0.85 + o.mean(-1, keepdims=True) * 0.15
    o = o * 0.86 * float(os.environ.get("EXPO", "1.45" if NODE == "obs" else "1"))
    o = 0.025 + 0.975 * o ** 1.12
    if NODE == "obs":                                     # zone 13: no white blown patch at the apex (QA r3) —
        hi = np.maximum(o - 0.55, 0)                      # highlights rolled off
        o = np.minimum(o, 0.55 + hi / (1 + 2.5 * hi))
    if NODE == "mech":                                    # the moonlit sky and the bells against it: the blockout's
        sky = ~np.isfinite(Y) | ((X == 0) & (Y == 0) & (Z == 0))          # own light and colour, a little duller
        w = ((M["bells"] if "bells" in M else np.zeros_like(sky)) | (sky & ~np.logical_or.reduce(list(M.values()))))
        w = cv2.GaussianBlur(w.astype(np.float32), (0, 0), 1.0)[..., None] * 0.9
        k = (0.85 * B + 0.15 * B.mean(-1, keepdims=True)) / 255.0 * 0.92     # not keep(): bronze is not brass
        o = o * (1 - w) + k * w
    return o * 255
