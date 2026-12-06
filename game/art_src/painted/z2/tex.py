"""Procedural floor (oak boards + rug) and ceiling (plaster + walnut beams) of the study, in world metres."""
import numpy as np
from scipy import ndimage
RUG = (11.0, 16.3, -55.6, -48.6)
C0 = 0.85 + 3.2 - 0.06            # ceiling surface
BEAM_H, BEAM_W, BEAM_X = 0.17, 0.17, np.arange(9.35 + 0.7, 16.65, 1.3)

def h2(i, j, s=0):
    v = np.sin(i * 127.1 + j * 311.7 + s * 74.7) * 43758.5453
    return v - np.floor(v)

def vnoise(x, y, s=0):
    i, j = np.floor(x), np.floor(y); fx, fy = x - i, y - j
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
    a, b, c, d = h2(i, j, s), h2(i + 1, j, s), h2(i, j + 1, s), h2(i + 1, j + 1, s)
    return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy

def fbm(x, y, s=0, o=4):
    t, a, f, n = 0, 0.5, 1, 0
    for k in range(o):
        t = t + a * vnoise(x * f, y * f, s + k); n += a; a *= 0.5; f *= 2.03
    return t / n

def srgb(h):
    h = h.lstrip("#"); return np.array([int(h[k:k + 2], 16) for k in (0, 2, 4)], np.float32)

def boards(x, z, fp=None):
    fp = np.full(x.shape, 0.001) if fp is None else fp
    bw = 0.125
    j = np.floor(z / bw)
    sh = h2(j, 3.0) * 3.0
    L = 1.3 + h2(j, 5.0) * 1.4
    i = np.floor((x + sh) / L)
    u = (x + sh) / L - i; v = z / bw - j
    tone = h2(i, j, 9)
    base = srgb("#7A5534") * (0.78 + 0.4 * tone)[..., None] + (srgb("#5E3E24") - srgb("#7A5534")) * (h2(i, j, 11) > 0.7)[..., None] * 0.6
    g = fbm(x * 1.2 + h2(i, j) * 50, z * 40, 2, 4)
    amp = np.clip(1 - fp / 0.012, 0, 1)                                    # fine grain fades out where a pixel covers it
    grain = 0.82 + 0.15 * (1 - amp) + 0.3 * amp * (np.sin((z * 260 + g * 9 + h2(i, j, 4) * 6.28)) * 0.5 + 0.5) * fbm(x * 6, z * 18, 7, 3)
    c = base * grain[..., None]
    # antialiased joints: a joint 5 mm wide darkens the pixel by the share of it the joint covers
    dg = np.minimum(v, 1 - v) * bw; db = np.minimum(u, 1 - u) * L
    def cov(d, w):
        f = np.maximum(fp, w)
        return np.clip((f / 2 - d) / np.maximum(fp, 1e-4) + 0.5, 0, 1) * (w / f)
    k = np.maximum(cov(dg, 0.005), cov(db, 0.006) * 0.8)
    c = c * (1 - 0.65 * k)[..., None]
    wear = fbm(x * 0.6, z * 0.6, 21, 3)
    c = c * (0.9 + 0.2 * wear)[..., None]
    return c

def rug(x, z):
    x0, x1, z0, z1 = RUG
    d = np.minimum(np.minimum(x - x0, x1 - x), np.minimum(z - z0, z1 - z))
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    field = srgb("#6A2820"); navy = srgb("#232B3E"); ivory = srgb("#C7B088"); band = srgb("#5C2219"); ochre = srgb("#B07A3A")
    c = np.zeros(x.shape + (3,), np.float32) + field
    # field: soft lattice of lozenges (darker madder), the medallion
    lx, lz = (x - cx) / 0.55, (z - cz) / 0.55
    lat = np.abs((lx - np.round(lx))) + np.abs((lz - np.round(lz)))
    c = np.where((np.abs(lat - 0.42) < 0.02)[..., None], field * 0.93, c)
    md = np.abs(x - cx) / 1.25 + np.abs(z - cz) / 1.9
    c = np.where((md < 1.0)[..., None], srgb("#6E2620"), c)
    c = np.where((np.abs(md - 1.0) < 0.03)[..., None], navy, c)
    c = np.where((np.abs(md - 0.94) < 0.012)[..., None], ivory * 0.9, c)
    c = np.where((md < 0.3)[..., None], navy, c)
    c = np.where((np.abs(md - 0.3) < 0.02)[..., None], ochre, c)
    # borders
    c = np.where((d < 0.34)[..., None], band, c)
    t = np.where(np.minimum(x - x0, x1 - x) < np.minimum(z - z0, z1 - z), z, x)   # along the border
    pe = (t / 0.2) - np.floor(t / 0.2)
    loz = np.abs(pe - 0.5) * 0.2 + np.abs(d - 0.2) < 0.07
    c = np.where(((d < 0.31) & (d > 0.09) & loz)[..., None], ochre * 0.85, c)
    c = np.where(((d < 0.31) & (d > 0.09) & (np.abs(pe - 0.5) * 0.2 + np.abs(d - 0.2) < 0.035))[..., None], navy, c)
    c = np.where((np.abs(d - 0.32) < 0.012)[..., None], ivory, c)
    c = np.where((np.abs(d - 0.075) < 0.012)[..., None], ivory, c)
    c = np.where((d < 0.06)[..., None], navy, c)
    wool = 0.86 + 0.22 * fbm(x * 90, z * 90, 31, 2) * fbm(x * 4, z * 4, 33, 2) * 2
    wear = 1.0 + 0.12 * np.exp(-((x - 12.8) ** 2 / 2.0 + (z + 51.5) ** 2 / 4.0))   # walked path desk ↔ door
    c = c * (wool * wear)[..., None]
    fr = (d < 0) & (d > -0.05)
    return c, (d >= -0.0)

def floor_rgb(x, z, fp=None):
    c = boards(x, z, fp)
    r, inside = rug(x, z)
    return np.where(inside[..., None], r, c), inside

def ceiling_rgb(x, z):
    # v2: warm boarded ceiling (narrow boards along z, between the beams), like the gatehouse
    w = boards(z * 1.0 + 700, x * 1.6)
    g = w.mean(-1, keepdims=True)
    return (g + (w - g) * 0.9) * np.array([1.08, 0.97, 0.85]) * 0.72
