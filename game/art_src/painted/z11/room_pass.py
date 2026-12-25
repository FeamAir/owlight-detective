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
SMOOTH = {"mark": 25, "soot": 12, "sill": 6, "wall": 9, "vault": 9, "floor": 5, "ceil": 9}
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
    if NODE == "1":
        c["oak"] = o("pass1_ladder") | o("pass1_flight")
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
        ci = g["mesh"] * o("pass1_cache_inside"); ids = np.unique(ci[ci > 0])
        if len(ids):                                       # cloth, two loaves, the paper (its strokes, grease keep)
            rel = np.where(ci > 0, ci - ids.min(), -1)
            c["cloth"] = rel == 0; c["bread"] = (rel == 1) | (rel == 2)
    else:
        c["door"] = o("pass2_hatch")
        c["steps"] = o("pass2_maze_steps")
        c["mark"] = o("pass_mark")
        c["peri"] = o("pass2_periscope")                   # the shelf, caps and niche boxes: oak (slits, glass, bars keep)
    b = g["_blk"]
    lum = b.mean(2)
    # iron, brass, grease, wire, wax, emissive slits: never painted over (keep) — only their wooden parts above,
    # recognised by colour (iron parts are grey in the blockout: small chroma)
    grey = (np.abs(b[..., 2] - b[..., 0]) < 18) | (lum > 225) | ((b[..., 0] > 150) & (b[..., 1] > 200))
    for k in ("oak", "panel", "peri"):
        if k in c:
            c[k] = c[k] & ~(grey if k != "peri" else (np.abs(b[..., 2] - b[..., 0]) < 25))
    return c


def wall_uv(X, Y, Z, N):
    return np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), Z, X), Y


def limebrick(u, v, height, seed):
    """Old red brick under a worn lime wash: whole patches of bare brick, grey dust low down, soot higher up."""
    lime, _ = T.bricks(u, v, (104, 116, 126), (96, 106, 116), seed=seed, var=0.16)
    red, _ = T.bricks(u, v, (42, 54, 80), (70, 80, 92), seed=seed, var=0.35)
    row, col, _, _ = T.cell(u, v, 0.25, 0.075)
    hb = T._hash(row.astype(np.int64), col.astype(np.int64), seed + 3)        # brick by brick, not in clouds
    gone = np.clip((T.fbm(u, v, 0.35, 5, seed + 30) + 0.35 * (hb - 0.5) + 0.02) / 0.32, 0, 1)
    gone = (gone * (0.75 + 0.25 * T.fbm(u, v, 0.03, 2, seed + 31)))[..., None]   # thin wash left on bare brick
    a = lime * (1 - gone) + red * gone
    a = a * (1 + 0.12 * T.fbm(u, v, 0.6, 3, seed + 70))[..., None]
    dust = np.clip((0.45 - height) / 0.45 + 0.3 * T.fbm(u, v, 0.3, 3, seed + 40), 0, 1)[..., None]
    a = a * (1 - 0.25 * dust) + np.array([70, 80, 88], np.float32) * 0.25 * dust            # grey dust at the foot
    soot = np.clip((height - 1.55) / 0.6, 0, 1)[..., None] * (0.7 + 0.3 * T.fbm(u, v, 0.5, 3, seed + 80))[..., None]
    a = a * (1 - 0.45 * soot)
    stain = np.clip((T.fbm(u, v, 0.8, 4, seed + 50) - 0.25) / 0.2, 0, 1)[..., None]
    return a * (1 - 0.15 * stain)


def paint(name, X, Y, Z, N, B, hard):
    if name == "bread":                                   # crust: browned, cracked, a dusting of flour on top
        cr = np.array([40, 82, 140], np.float32) * (1 + 0.22 * T.fbm(X * 3, Z * 3 + Y * 3, 0.05, 4, 51))[..., None]
        top = np.clip((N[..., 1] - 0.55) / 0.4, 0, 1)[..., None]
        flour = np.clip(T.fbm(X, Z, 0.02, 3, 52) * 2.5, 0, 1)[..., None] * top * 0.45
        crack = np.clip(1 - np.abs(T.fbm(X, Z, 0.06, 3, 53)) / 0.05, 0, 1)[..., None] * top
        a = cr * (1 - 0.35 * top) + np.array([36, 104, 170], np.float32) * 0.35 * top
        a = a * (1 - 0.3 * crack) + np.array([150, 170, 190], np.float32) * 0.3 * crack
        return a * (1 - flour) + np.array([170, 186, 200], np.float32) * flour
    if name == "cloth":                                   # unbleached linen: a fine weave, a few creases
        u, v = X, Z
        weave = 0.5 + 0.25 * (np.sin(u * 2400) + np.sin(v * 2400))
        crease = 0.1 * T.fbm(u, v, 0.05, 3, 55)
        return np.array([150, 170, 184], np.float32) * (0.9 + 0.08 * weave + crease)[..., None]
    if name == "soot":
        u, v = wall_uv(X, Y, Z, N)
        return limebrick(u, v, Y - FP + 1.0, 13) * 0.45
    if name == "reveal":
        u, v = wall_uv(X, Y, Z, N)
        return limebrick(u, v, Y - FP, 12) * 0.6
    if name == "batten":
        u, v = wall_uv(X, Y, Z, N)
        return T.planks(u, Y, (22, 32, 46), 0.07, 23, 0.2)
    if name == "wall":
        u, v = wall_uv(X, Y, Z, N)
        return limebrick(u, v, Y - FP, 7)
    if name == "vault":
        u, _ = wall_uv(X, Y, Z, N)
        return limebrick(u, (Y - FP) * 1.35, Y - FP, 8)
    if name == "ceil":
        a = limebrick(X, Z, 2.0 + 0 * X, 9)
        return a * (1 - 0.25 * np.clip(T.fbm(X, Z, 0.9, 3, 9) + 0.3, 0, 1))[..., None]
    if name in ("steps", "sill") and True:
        u, v = wall_uv(X, Y, Z, N)
        hor = (np.abs(N[..., 1]) > 0.7)[..., None]
        f = T.flags(X * 1.3, Z * 1.3, (64, 72, 80), (48, 52, 58))
        return np.where(hor, f, limebrick(u, v, Y - FP, 10))
    if name == "paper":                                   # a scrap of paper pinned up: off-white, fibres, the dash kept
        lum = B.mean(2); med = np.median(lum[hard]) if hard.any() else 1.0
        g = np.clip(lum / med, 0.1, 1.1)[..., None]
        u, v = wall_uv(X, Y, Z, N)
        return np.array([150, 176, 192], np.float32) * (1 + 0.05 * T.fbm(u, v, 0.01, 3, 71))[..., None] * g
    if name == "mark":                                     # the first fork's stone: grain, the grooves kept
        lum = B.mean(2); med = np.median(lum[hard]) if hard.any() else 1.0
        g = np.clip(lum / med, 0.12, 1.1)[..., None]
        u, v = wall_uv(X, Y, Z, N)
        st = np.array([92, 100, 108], np.float32) * (1 + 0.14 * T.fbm(u, v, 0.05, 4, 41) + 0.06 * T.fbm(u, v, 0.006, 2, 42))[..., None]
        return st * g
    if name == "floor":
        f = T.flags(X, Z, (70, 78, 86), (52, 57, 62))
        dust = np.clip(0.55 + 0.6 * T.fbm(X, Z, 0.5, 4, 16), 0, 1)[..., None]      # dry dust, thicker by the walls
        return (f * (1 + 0.08 * T.fbm(X, Z, 0.3, 3, 15))[..., None]) * (1 - 0.35 * dust) + np.array([74, 84, 92], np.float32) * 0.35 * dust
    if name == "peri":
        u, v = wall_uv(X, Y, Z, N)
        lum = B.mean(2); dark = (lum < np.median(lum[hard]) * 0.75)[..., None] if hard.any() else False
        hor = (np.abs(N[..., 1]) > 0.7)[..., None]
        a = np.where(hor, T.planks(Z, X, (30, 46, 66), 0.09, 61, 0.3), T.planks(u, Y, (28, 42, 62), 0.05, 62, 0.25))
        return np.where(dark, a * 0.55, a)
    if name == "oak":
        u, v = wall_uv(X, Y, Z, N)
        hor = (np.abs(N[..., 1]) > 0.7)[..., None]
        return np.where(hor, T.planks(Z, X, (26, 40, 60), 0.17, 12, 0.3), T.planks(Y + Z * 0.4, u, (24, 37, 56), 0.05, 11, 0.15))
    if name in ("panel", "door"):
        u, v = wall_uv(X, Y, Z, N)
        if np.abs(N[..., 1]).mean() > 0.5:                  # the hatch: boards seen from below
            return T.planks(Z, X, (28, 40, 56), 0.13, 21, 0.4)
        return T.planks(Y, u, (30, 42, 58), 0.16 if name == "panel" else 0.13, 21, 0.4)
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
    o = o * np.array([0.68, 0.88, 1.16])
    o = o * 0.86 * float(os.environ.get("EXPO", "1"))
    o = 0.025 + 0.975 * o ** 1.12
    return o * 255
