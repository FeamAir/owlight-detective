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
FLOOR = float(os.environ.get("FLOOR", {"mech": 16.8}.get(NODE, 0.85 - 3.0 - 2.2 - 3.0)))
LANT = tuple(float(v) for v in os.environ.get("LANT", "0,0,0").split(","))
REACH = float(os.environ.get("REACH", "5.0" if NODE == "mech" else "3.5"))
SMOOTH = {"lime": 9, "wall": 9, "vault": 30, "floor": 5, "ceil": 30, "steps": 4, "bench": 3, "door": 3}
GAMMA = {"wall": 1.35, "vault": 1.35, "floor": 1.4, "ceil": 1.4}
WALLS = ("z12_land_walls", "z12_quiet_walls", "z12_mech_walls", "z12_partition", "z12_tambour")
FLOORS = ("z12_land_floor", "z12_quiet_floor", "z12_mech_floor")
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
    if walls.any():
        sw = float(np.median(sat_[walls]))
        for i in np.unique(g["mesh"][m & ~named]):
            mi = g["mesh"] == i
            if mi.sum() > 0.0015 * m.size and abs(float(np.median(sat_[mi])) - sw) < 0.15:
                walls = walls | mi
    ny = np.abs(n[..., 1])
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
    nt = o("z12_quiet_notes")
    if nt.any():                                          # QUIET-02: the charcoal notes are on a limewashed patch
        P_ = g["xyz"][nt]; lo = np.nanmin(P_, 0) - 0.18; hi = np.nanmax(P_, 0) + 0.18
        inb = np.all((g["xyz"] >= lo) & (g["xyz"] <= hi), -1)
        c["lime"] = c["wall"] & inb; c["wall"] = c["wall"] & ~inb
        c["char"] = nt
    taken = np.logical_or.reduce(list(c.values()))
    c["obj"] = m & ~taken & ~ppl                          # everything else but people: the blockout, toned + grain
    return c


def shade(name, X, Y, Z, N, r):
    return np.ones_like(r) if name in ("obj", "char") else r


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
    if name == "wall":
        return _brick(X, Y, Z, N)
    if name in ("vault", "ceil"):
        u, v = wall_uv(X, Y, Z, N) if name == "vault" else (X, Z)
        h = Y - FLOOR if name == "vault" else np.full_like(Y, 2.2)
        return M11.plaster(u, v, np.maximum(h, 1.6), fp, soot=0.4 if NODE == "mech" else 0.85, fall=0.1)
    if name == "floor":
        if NODE == "mech":                                # worn oak boards, dust in the joints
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
    if name == "char":                                    # charcoal: neutral black-grey, the blockout's marks
        return np.repeat(B.mean(-1, keepdims=True), 3, -1) * 0.5
    if name == "obj":
        return _obj(X, Y, Z, N, B)
    return B


def _obj(X, Y, Z, N, B):
    """The blockout's own picture (lit, every mark kept): its orange cast pulled toward old iron, wood or bronze by
    hue, and the photographs' grain laid on it (a mild factor around 1)."""
    lum = B.mean(-1, keepdims=True)
    sat = (B.max(-1, keepdims=True) - B.min(-1, keepdims=True)) / np.maximum(lum, 1)
    warm = (B[..., 2:3] > B[..., 0:1] * 1.25)
    g = 0.8 * B + 0.2 * lum
    brass = (0.3 * B + 0.7 * lum) * np.array([0.42, 0.5, 0.56], np.float32)          # yellow → old dull brass
    yel = warm & (sat > 0.6) & (B[..., 1:2] > B[..., 0:1] * 1.3)
    g = np.where(yel, brass, np.where(warm & (sat > 0.6), g * np.array([0.95, 0.9, 0.82], np.float32), g * np.array([0.98, 0.98, 1.0], np.float32)))
    u, v = R._tri(X, Y, Z, N)
    t = M11.samp("iron", u * 2600, v * 2600, R._FP[0] * 2600)
    gr = (t.mean(-1, keepdims=True) / max(float(M11.tex("iron")[1].mean()), 1.0)) ** 0.3
    return g * np.clip(gr, 0.7, 1.3)


def keep(B):
    g = B.mean(2, keepdims=True)
    lum = g; sat = (B.max(-1, keepdims=True) - B.min(-1, keepdims=True)) / np.maximum(lum, 1)
    yel = (B[..., 2:3] > B[..., 0:1] * 1.25) & (sat > 0.6) & (B[..., 1:2] > B[..., 0:1] * 1.3)
    brass = (0.3 * B + 0.7 * lum) * np.array([0.42, 0.5, 0.56], np.float32)
    return np.where(yel, brass, (0.8 * B + 0.2 * g) * np.array([0.92, 0.92, 0.94], np.float32))


def finish(out, B, L, xyz, M):
    X, Y, Z, N = xyz
    d2 = (X - LANT[0]) ** 2 + (Y - LANT[1]) ** 2 + (Z - LANT[2]) ** 2
    lit = 0.45 + 0.7 / (1.0 + d2 / REACH)
    if os.environ.get("LITOFF"):
        lit = np.ones_like(d2)
    if NODE == "mech":                                    # the moon through the grated ceiling: the bells and the
        sky = ~np.isfinite(Y) | ((X == 0) & (Y == 0) & (Z == 0))          # sky above keep their light
        lit = np.where(sky | (Y > FLOOR + 2.8), np.maximum(lit, 0.95), lit)
    if "obj" in M:                                        # puzzle objects: never darker than the blockout shows them
        lit = np.where(M["obj"], np.maximum(lit, 0.85), lit)
    out = out * lit[..., None]
    o = out / 255.0
    o = o * np.array([0.74, 0.92, 1.05])                  # zone 11's grade: browner, less orange
    o = o * 0.85 + o.mean(-1, keepdims=True) * 0.15
    o = o * 0.86 * float(os.environ.get("EXPO", "1"))
    o = 0.025 + 0.975 * o ** 1.12
    return o * 255
