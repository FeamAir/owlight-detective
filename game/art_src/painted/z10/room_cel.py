"""room_cel.py — the cellar VP-CEL-1 for pano_paint.py (slice-10 4.1, 5.1): cold whitewashed brick walls and vault
with damp stains low on the walls and flaking whitewash, worn stone flags (the blockout's dust path and the strip by
the racks stay — they are in its light), three identical oak racks with dark green bottles, an oak stair, an
iron-bound plank door to the boiler room, oak barrels with iron hoops; gauges, wire, pipes and bulbs keep the
blockout with a material tint."""
import numpy as np, cv2, sys, os
sys.path.insert(0, os.path.dirname(__file__)); import wtex as T
SMOOTH = {"wall": 8, "damp": 30, "floor": 4, "haunch": 6}
GAMMA = {"floor": 1.45, "wall": 1.45, "damp": 1.45, "ceil": 1.5}

def classify(g):
    n = g["normal"]; y = g["xyz"][..., 1]; m = g["mesh"] > 0
    o = lambda k: g.get("o_" + k, np.zeros_like(m))
    objs = np.zeros_like(m)
    for k in ("cel_rack_1", "cel_rack_2", "cel_rack_3", "cel_stairs", "cel_handrail", "cel_p31", "cel_p31_frame",
              "cel_p31_stem", "cel_barrels", "cel_gauges", "cel_smear", "cel_match"):
        objs |= o(k)
    flat = m & ~objs
    x, z = g["xyz"][..., 0], g["xyz"][..., 2]
    ceil = flat & (np.abs(n[..., 1]) > 0.8) & (y > -0.03)
    floor = flat & (np.abs(n[..., 1]) > 0.8) & (y < -2.1)
    # walls: only the four room planes — wire, insulators, cords and plates on them keep the blockout
    cnt = np.bincount(g["mesh"].ravel()); big = (cnt > 6000)[g["mesh"]]
    nearplane = (np.abs(x + 12.0) < 0.03) | (np.abs(z + 53.0) < 0.03)     # pilasters between the racks, damp patches
    wall = flat & ~ceil & ~floor & (np.abs(n[..., 1]) < 0.3) & (big | nearplane)
    damp = wall & ~big & (np.abs(z + 53.0) < 0.03)            # the blockout's damp decals: own class, so their flat
    wall = wall & ~damp                                        # tone is normalised away and only the painted damp shows
    hau = (o("cel_vault") | (flat & (y > -0.4) & ~big)) & ~ceil   # the vault's haunches and cornice strips along the walls
    rack = o("cel_rack_1") | o("cel_rack_2") | o("cel_rack_3")
    b = g["_blk"]; bottle = rack & (b[..., 2] - b[..., 0] < 8) & (b.sum(2) > 150)
    rack = rack & ~bottle
    return {"wall": wall, "damp": damp, "haunch": hau, "ceil": ceil, "floor": floor, "rack": rack, "bottle": bottle, "stairs": o("cel_stairs"),
            "door": o("cel_p31"), "barrels": o("cel_barrels")}

def wall_uv(X, Y, Z, N):
    return np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), Z, X), Y

def whitewash(u, v, height, seed):
    br, inb = T.bricks(u, v, (138, 150, 160), (122, 132, 140), seed=seed, var=0.12)
    red, _ = T.bricks(u, v, (84, 98, 124), (108, 116, 124), seed=seed)
    flake = 0.45 * np.clip((T.fbm(u, v, 0.22, 5, seed + 30) - 0.42) / 0.10, 0, 1)[..., None]       # whitewash gone: bare brick
    a = br * (1 - flake) + red * flake
    a = a * (1 + 0.10 * T.fbm(u, v, 0.7, 3, seed + 70))[..., None]                         # uneven coats of lime
    damp = np.clip((0.75 - height) / 0.6 + 0.35 * T.fbm(u, v, 0.4, 3, seed + 40), 0, 1)[..., None]   # rising damp
    a = a * (1 - 0.38 * damp * np.array([0.9, 1.0, 1.15]))
    stain = np.clip((T.fbm(u, v, 0.9, 4, seed + 50) - 0.25) / 0.2, 0, 1)[..., None]
    return a * (1 - 0.18 * stain * np.array([1.0, 1.0, 1.1]))

def paint(name, X, Y, Z, N, B, hard):
    if name in ("wall", "damp"):
        u, v = wall_uv(X, Y, Z, N); a = whitewash(u, v, Y + 2.15, 7)
        # south wall: the blockout's damp patches as real damp — soft grey-green bloom, ragged edge
        dm = np.zeros(X.shape, np.float32)
        for cx, cy, r in ((-11.2, -0.6, 0.45), (-11.3, -0.9, 0.35), (-10.4, -0.75, 0.35), (-9.2, -0.4, 0.5), (-9.35, -1.0, 0.45),
                          (-8.0, -0.95, 0.5), (-7.6, -0.9, 0.4), (-6.8, -1.25, 0.3), (-9.4, -1.95, 0.25)):
            dd = np.sqrt((X - cx) ** 2 + (Y - cy) ** 2) / r + 0.45 * T.fbm(X, Y, 0.12, 4, 61)
            dm = np.maximum(dm, np.clip(1.2 - dd, 0, 1))
        dm *= (np.abs(Z + 53.0) < 0.05)
        return a * (1 - 0.2 * dm[..., None] * np.array([1.05, 1.0, 0.95]))
    if name == "haunch":
        u = np.where(np.abs(X + 8.8) > 2.9, Z, X); return whitewash(u, Z * 0 + X * 0 + Y * 3 + u * 0, 2.0 + 0 * X, 8)
    if name == "ceil":
        a = whitewash(X, Z, 2.0 + 0 * X, 8)
        return a * (1 - 0.22 * np.clip(T.fbm(X, Z, 1.2, 3, 9), 0, 1))[..., None]           # soot patches
    if name == "floor":
        return T.flags(X, Z, (86, 94, 102), (56, 60, 64))
    if name in ("rack", "stairs"):
        u, v = wall_uv(X, Y, Z, N)
        hor = np.abs(N[..., 1]) > 0.7
        oak = (24, 38, 58) if name == "rack" else (22, 34, 54)
        vert = T.planks(Y, u, oak, 0.09, 11, 0.2)               # uprights: grain runs up
        flat = T.planks(u, np.where(np.abs(N[..., 0]) > 0.5, Z, X) if False else v, oak, 0.12, 12, 0.25)
        top = T.planks(np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), Z, X), np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), X, Z), oak, 0.12, 13, 0.25)
        a = np.where(hor[..., None], top, np.where((np.abs(B[..., 0] - B[..., 2]) < 0)[..., None], flat, vert))
        return a
    if name == "bottle":                                          # dark green glass under dust
        return np.array([34, 52, 30], np.float32) * (1 + 0.25 * T.fbm(X, Z + Y, 0.04, 2, 14))[..., None]
    if name == "door":
        u, v = wall_uv(X, Y, Z, N)
        return T.planks(Y, u, (30, 40, 52), 0.16, 21, 0.4)
    if name == "barrels":
        u = np.arctan2(Z + 53.4, X + 8.0) * 3.0                   # around the row: vertical staves
        return T.planks(Y, u * 0.4 + X, (26, 40, 62), 0.07, 31, 0.35)
    return B

def keep(B):
    """Unpainted parts (gauges, pipes, wire, insulators, bulbs, hoops): the blockout, colder and a little darker."""
    return B * np.array([0.92, 0.9, 0.88], np.float32)

LIGHTS = [(-8.08, -0.40, -56.42), (-9.09, -0.40, -59.32)]       # the two bare bulbs (blockout, brightest points)

def light(X, Y, Z):
    return sum(1.0 / (1.0 + ((X - x) ** 2 + (Y - y) ** 2 + (Z - z) ** 2) / 4.0) for x, y, z in LIGHTS)

def shade(name, X, Y, Z, N, r):
    """The vault: the blockout lights it in flat facets; here the two bulbs light it directly (distance and angle),
    and only the blockout's real darks (the stairwell opening) are kept."""
    if name not in ("ceil", "haunch"):
        return r
    f = sum((0.4 / np.maximum(0.4 ** 2 + (X - x) ** 2 + (Z - z) ** 2, 1e-3)) ** 1.0 * 0.4 for x, y, z in LIGHTS)
    f = np.minimum((f / np.median(f)) ** 0.38, 1.45)
    return f * np.clip(r / 0.3, 0, 1)

def finish(out, B, L, xyz, M):
    X, Y, Z, N = xyz
    # the bulbs' own falloff: the blockout lights the cellar almost evenly; real 40 W bulbs leave the corners dim
    f = sum(1.0 / (1.0 + ((X - x) ** 2 + (Y - y) ** 2 + (Z - z) ** 2) / 4.0) for x, y, z in LIGHTS)
    lit = np.clip(0.42 + 0.9 * f, 0.4, 1.35)
    any_surface = np.zeros(L.shape, bool)
    for m in M.values():
        any_surface |= m
    out = out * np.where(any_surface, lit, 1.0)[..., None]
    bulb = cv2.GaussianBlur(((B.min(2) > 238) & (L > 240)).astype(np.float32), (0, 0), 1.0)[..., None]
    out = out * (1 - bulb) + np.array([225, 248, 255], np.float32) * bulb
    core = cv2.GaussianBlur(((B.min(2) > 238) & (L > 240)).astype(np.float32), (0, 0), 6)[..., None]
    out = out + core * np.array([90, 150, 200], np.float32)
    halo = cv2.GaussianBlur((B.min(2) > 238).astype(np.float32), (0, 0), 30)
    out = out + (np.clip(halo * 6, 0, 1) * 60)[..., None] * np.array([0.45, 0.8, 1.0])
    # the house's warm dark grade (decision 53): lift blacks a touch, warm the lights, pull the midtones down
    o = out / 255.0
    o = o * 0.78
    o = 0.03 + 0.97 * o ** 1.15
    o = o * np.array([0.88, 0.96, 1.07])
    return o * 255
