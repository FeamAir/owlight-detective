"""wtex.py: world-space procedural materials for the zone 10 panoramas (second artist). Every function takes world
coordinates in metres (u, v on the surface) and returns float32 BGR albedo 0..255, so a pattern stays put on a wall
whichever way the panorama looks at it. Value-noise fbm, bricks, stone flags, planks."""
import numpy as np

def _hash(ix, iy, seed):
    h = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF).astype(np.float32) / 65535.0

def vnoise(u, v, seed=0):
    iu = np.floor(u).astype(np.int64); iv = np.floor(v).astype(np.int64)
    fu = u - iu; fv = v - iv; fu = fu * fu * (3 - 2 * fu); fv = fv * fv * (3 - 2 * fv)
    a = _hash(iu, iv, seed); b = _hash(iu + 1, iv, seed); c = _hash(iu, iv + 1, seed); d = _hash(iu + 1, iv + 1, seed)
    return (a + (b - a) * fu + (c - a) * fv + (a - b - c + d) * fu * fv) * 2 - 1

def fbm(u, v, scale, oct=4, seed=0, su=1.0, sv=1.0):
    o = np.zeros_like(u, dtype=np.float32); amp = 1.0; tot = 0.0; f = 1.0 / scale
    for k in range(oct):
        o += amp * vnoise(u * f * su, v * f * sv, seed + 17 * k); tot += amp; amp *= 0.5; f *= 2.0
    return o / tot

def cell(u, v, w, h, stagger=0.5):
    """Running-bond cells: row, column, position inside the cell (du, dv in metres)."""
    row = np.floor(v / h); off = (row % 2) * w * stagger; col = np.floor((u + off) / w)
    return row, col, (u + off) - col * w, v - row * h

def bricks(u, v, base, mortar, w=0.25, h=0.075, m=0.011, seed=1, var=0.3):
    row, col, du, dv = cell(u, v, w, h)
    jit = 0.003 * fbm(u, v, 0.05, 2, seed + 5)
    edge = np.minimum(np.minimum(du, w - du), np.minimum(dv, h - dv)) + jit
    inb = np.clip((edge - m / 2) / 0.002, 0, 1)[..., None]
    tone = (1 - var / 2 + var * _hash(row.astype(np.int64), col.astype(np.int64), seed))[..., None]
    grain = 1 + 0.10 * fbm(u, v, 0.012, 3, seed + 1)[..., None]
    b = np.asarray(base, np.float32) * tone * grain * (0.88 + 0.12 * np.clip(edge / 0.012, 0, 1))[..., None]
    mo = np.asarray(mortar, np.float32) * (1 + 0.08 * fbm(u, v, 0.01, 2, seed + 2))[..., None]
    return mo * (1 - inb) + b * inb, inb[..., 0]

def flags(u, v, base, joint, seed=3):
    """Worn stone flags ~0.55 m, rows of uneven width, dark joints, per-slab tone, a few cracks."""
    row, col, du, dv = cell(u + 0.07 * fbm(u, v, 0.8, 2, seed), v, 0.62, 0.5, 0.37)
    w = 0.62; h = 0.5
    edge = np.minimum(np.minimum(du, w - du), np.minimum(dv, h - dv)) + 0.006 * fbm(u, v, 0.06, 2, seed + 4)
    inb = np.clip((edge - 0.006) / 0.004, 0, 1)[..., None]
    tone = (0.82 + 0.3 * _hash(row.astype(np.int64), col.astype(np.int64), seed))[..., None]
    t = np.asarray(base, np.float32) * tone * (1 + 0.12 * fbm(u, v, 0.08, 4, seed + 1)[..., None] + 0.06 * fbm(u, v, 0.008, 2, seed + 2)[..., None])
    crack = np.clip(1 - np.abs(fbm(u, v, 0.5, 4, seed + 9)) / 0.006, 0, 1) * np.clip(fbm(u, v, 1.5, 2, seed + 10) * 3, 0, 1)
    t = t * (1 - 0.25 * crack[..., None])
    return np.asarray(joint, np.float32) * (1 - inb) + t * inb

def planks(u, v, base, width=0.14, seed=5, joint=0.35):
    """Boards running along u: per-board tone, long grain, dark joints between boards (along v)."""
    b = np.floor(v / width); dv = v - b * width
    tone = (0.8 + 0.35 * _hash(b.astype(np.int64), np.zeros_like(b, np.int64), seed))[..., None]
    g = fbm(u + 3.1 * b, v, 0.5, 3, seed + 1, su=0.08, sv=1.0)
    ring = 0.5 + 0.5 * np.sin((v * 90 + 6 * g) * 2)
    t = np.asarray(base, np.float32) * tone * (1 + 0.18 * g[..., None] + 0.08 * ring[..., None])
    j = np.clip(np.minimum(dv, width - dv) / 0.004, 0, 1)[..., None]
    return t * (1 - joint + joint * j)
