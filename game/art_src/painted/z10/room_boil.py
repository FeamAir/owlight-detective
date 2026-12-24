"""room_boil.py — the boiler room VP-BOIL-1 for pano_paint.py (slice-10 4.2, 5.2–5.5): sooty red brick walls, the
west wall by the steps in old grey lime plaster, a ceiling of sooty boards between dark beams, worn flags with coal
dust, a firebrick bed under the black cast-iron boiler, stone steps up to the cellar door. The puzzle pieces (panel,
distributor, scheme and tube, cover, the firebox door) and the shafts and pipes keep the blockout's drawing with a
material tint, so they stay as their close-ups show them; the engine draws the panel's teeth and numbers."""
import numpy as np, cv2, sys, os
sys.path.insert(0, os.path.dirname(__file__)); import wtex as T
WALLS = {10711, 10712, 10713}; WEST = {10714, 10715}; FLOOR = 10709; CEIL = 10710
SMOOTH = {"wall": 8, "west": 8, "floor": 4, "ceil": 14}
GAMMA = {"floor": 1.4, "wall": 1.4, "west": 1.4, "ceil": 1.3}
LAMP = (0.17, -0.78, -59.9); FIRE = (2.05, -2.4, -58.0)

def classify(g):
    m = g["mesh"]; y = g["xyz"][..., 1]
    o = lambda k: g.get("o_" + k, np.zeros(m.shape, bool))
    isin = lambda s: np.isin(m, list(s))
    shell = o("boil_shell")
    beam = shell & ~isin(WALLS | WEST | {FLOOR, CEIL}) & (y > -0.5)
    return {"wall": isin(WALLS), "west": isin(WEST), "floor": m == FLOOR, "ceil": m == CEIL, "beam": beam,
            "boiler": o("boil_boiler"), "bed": o("boil_bed"), "steps": o("boil_steps"),
            "door": o("boil_p31") | o("cel_p31")}

def wall_uv(X, Y, Z, N):
    return np.where(np.abs(N[..., 0]) > np.abs(N[..., 2]), Z, X), Y

def paint(name, X, Y, Z, N, B, hard):
    u, v = wall_uv(X, Y, Z, N)
    if name == "wall":
        a, _ = T.bricks(u, v, (46, 56, 98), (66, 72, 80), seed=41, var=0.3)
        a = a * (1 + 0.12 * T.fbm(u, v, 0.8, 3, 40))[..., None]
        soot = np.clip((Y + 1.6) / 1.3, 0, 1) * (0.6 + 0.4 * T.fbm(u, v, 0.6, 3, 42))     # soot thickens towards the ceiling
        a = a * (1 - 0.55 * soot)[..., None]
        efl = np.clip((T.fbm(u, v, 0.5, 4, 43) - 0.35) / 0.2, 0, 1) * np.clip((-2.3 - Y) / 0.6, 0, 1)   # salt bloom low down
        return a * (1 - 0.2 * efl[..., None]) + np.array([110, 118, 122], np.float32) * 0.2 * efl[..., None]
    if name == "west":
        a = np.array([96, 104, 108], np.float32) * (1 + 0.12 * T.fbm(u, v, 0.3, 5, 44))[..., None]
        br, _ = T.bricks(u, v, (50, 62, 104), (80, 86, 92), seed=45)
        chip = 0.6 * np.clip((T.fbm(u, v, 0.25, 5, 46) - 0.38) / 0.08, 0, 1)[..., None]
        a = a * (1 - chip) + br * chip
        return a * (1 - 0.4 * np.clip((Y + 1.4) / 1.2, 0, 1))[..., None]
    if name == "ceil":
        a = T.planks(Z, X, (26, 32, 38), 0.16, 47, 0.45)
        return a * (1 - 0.3 * np.clip(T.fbm(X, Z, 1.0, 3, 48), 0, 1))[..., None]
    if name == "beam":
        return T.planks(Z, Y + X, (18, 22, 26), 0.3, 49, 0.1)
    if name == "floor":
        a = T.flags(X, Z, (70, 76, 82), (32, 34, 36), seed=50)
        coal = np.clip(T.fbm(X, Z, 0.6, 4, 51) * 1.5 + 0.2 - np.sqrt((X - 2.4) ** 2 + (Z + 58) ** 2) / 4, 0, 1)
        return a * (1 - 0.45 * coal)[..., None]
    if name == "bed":
        hor = np.abs(N[..., 1]) > 0.7
        b1, _ = T.bricks(u, v, (54, 80, 140), (60, 70, 80), w=0.23, h=0.068, seed=52)
        b2, _ = T.bricks(X, Z, (48, 64, 110), (60, 66, 72), w=0.23, h=0.11, seed=53)
        return np.where(hor[..., None], b2, b1)
    if name == "boiler":
        a = np.array([20, 20, 22], np.float32) * (1 + 0.25 * T.fbm(X + Z, Y, 0.05, 3, 54))[..., None]
        rust = np.clip((T.fbm(X + Z, Y, 0.25, 4, 55) - 0.3) / 0.2, 0, 1)[..., None]
        a = a * (1 - 0.2 * rust) + np.array([22, 30, 44], np.float32) * 0.2 * rust
        lum = B.mean(2, keepdims=True); light_band = (lum > np.median(lum[hard]) * 1.6) if hard.any() else lum * 0
        return a * (1 + 0.5 * light_band)                       # the riveted bands stay lighter, as drawn
    if name == "steps":
        hor = np.abs(N[..., 1]) > 0.7
        a = T.flags(X * 1.0, Z * 1.0, (78, 84, 90), (44, 46, 50), seed=56)
        return np.where(hor[..., None], a, a * 0.85)
    if name == "door":
        return T.planks(Y, u, (30, 40, 52), 0.16, 21, 0.4)
    return B

def keep(B):
    return B * np.array([0.8, 0.82, 0.84], np.float32)

def finish(out, B, L, xyz, M):
    X, Y, Z, N = xyz
    d2 = (X - LAMP[0]) ** 2 + (Y - LAMP[1]) ** 2 + (Z - LAMP[2]) ** 2
    f = 1.0 / (1.0 + d2 / 6.0)
    fire = 1.0 / (1.0 + ((X - FIRE[0]) ** 2 + (Y - FIRE[1]) ** 2 + (Z - FIRE[2]) ** 2) / 1.5)
    surf = np.zeros(L.shape, bool)
    for k in ("wall", "west", "floor", "ceil", "beam", "bed", "steps", "door", "boiler"):
        surf |= M[k]
    lit = np.clip(0.45 + 0.85 * f, 0.4, 1.3)
    out = out * np.where(surf, lit, 1.0)[..., None]
    out = out + (np.where(surf & ~M["boiler"], fire, 0.3 * fire) * 70)[..., None] * np.array([0.15, 0.45, 1.0])   # the firebox's orange glow
    o = out / 255.0
    o = o * 0.82
    o = 0.025 + 0.975 * o ** 1.12
    o = o * np.array([0.88, 0.96, 1.07])
    o = o * 255
    bright = (B.min(2) > 225)[..., None]
    return np.where(bright, B, o)
