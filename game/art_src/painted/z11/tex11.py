"""tex11.py — zone 11 materials, pass 2: photographed surfaces (z11/tex/*.jpg, flux-pro, flat frames of a material
only, tex11.sh) laid on the blockout's geometry in world space, as the house (z9/proc9.py), with the weathering of an
old cellar drawn over them wall by wall. Every function takes world coordinates in metres and returns float32 BGR
albedo 0..255.

- brickwall: running bond, each brick's face cut from a random place of one of two brick photographs (so no two
  bricks and no two walls repeat), its own tone from a dull brown-red palette; chipped arrises, recessed and partly
  eroded lime mortar (photo); per wall (its plane: a hash) a different share of old whitewash in flaking patches with
  crisp edges, a damp band at the foot with a tide line of saltpetre, soot thickening upwards in streaks, grime.
- plaster: the vault's lime plaster (photo, two offset samples cross-faded by a slow noise, so the photo never shows a
  repeat), sooted along the crown, in places fallen off to the brick.
- oak: boards cut from the oak photograph board by board, worn arrises, darker dirt in the joints.
- surface(name, ...): a photographed material laid by the dominant axis of the normal (iron, stone, crust, linen,
  paper), recoloured round a given mean.
Textures are mip-mapped by the footprint of a screen pixel, so far walls do not shimmer."""
import os
import numpy as np, cv2

HERE = os.path.dirname(os.path.abspath(__file__))
_T = {}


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


def ss(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def tex(name, crop=0.84):
    """The photograph, its centre (no frame edges), its own uneven light divided out (blur 90 px), as mip levels
    (level L: blurred to a footprint of 2^L px) and its mean colour."""
    if name not in _T:
        t = cv2.imread(os.path.join(HERE, "tex", name + ".jpg")).astype(np.float32)
        h, w = t.shape[:2]; c0 = int(h * (1 - crop) / 2); c1 = int(w * (1 - crop) / 2)
        t = t[c0:h - c0, c1:w - c1]
        if name == "oak":                                  # one board of the photograph (it has a joint at ~48 %)
            t = t[int(0.04 * t.shape[0]):int(0.40 * t.shape[0])]
        low = cv2.GaussianBlur(t, (0, 0), 90)
        mean = t.reshape(-1, 3).mean(0)
        t = t / np.maximum(low, 1) * mean
        lv = [t] + [cv2.GaussianBlur(t, (0, 0), 2 ** k / 2) for k in range(1, 7)]
        _T[name] = (lv, mean)
    return _T[name]


def _mirror(p, n):
    q = np.mod(p, 2 * n)
    return np.where(q < n, q, 2 * n - q - 1).astype(np.float32)


def samp(name, px, py, fp):
    """Sample the photograph at texture pixels (px, py), mirrored repeat, mip level by the footprint fp (tex px per
    screen px)."""
    lv, mean = tex(name)
    h, w = lv[0].shape[:2]
    mx, my = _mirror(px, w), _mirror(py, h)
    L = np.clip(np.log2(np.maximum(fp, 1.0)), 0, len(lv) - 1.001)
    l0 = np.floor(L).astype(np.int32); f = (L - l0)[..., None]
    out = np.zeros(px.shape + (3,), np.float32)
    for k in np.unique(l0):
        m = l0 == k
        if not m.any():
            continue
        a = cv2.remap(lv[k], mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
        b = cv2.remap(lv[k + 1], mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
        out[m] = (a * (1 - f) + b * f)[m]
    return out


def footprint(u, v):
    """Metres of surface under one screen pixel (from the coordinate maps), clipped at geometry edges."""
    gu = np.abs(np.diff(u, axis=1, append=u[:, -1:])); gv = np.abs(np.diff(v, axis=0, append=v[-1:, :]))
    gu2 = np.abs(np.diff(u, axis=0, append=u[-1:, :])); gv2 = np.abs(np.diff(v, axis=1, append=v[:, -1:]))
    fp = np.sqrt(np.minimum(gu, 0.02) ** 2 + np.minimum(gv, 0.02) ** 2 + np.minimum(gu2, 0.02) ** 2 + np.minimum(gv2, 0.02) ** 2) / 1.41
    return cv2.medianBlur(fp.astype(np.float32), 5)


def wall_id(X, Z, N):
    """One id per wall plane: the axis it faces, the side, its offset (25 cm bins)."""
    ax = np.abs(N[..., 0]) > np.abs(N[..., 2])
    d = np.where(ax, X, Z)
    s = np.where(ax, N[..., 0], N[..., 2]) > 0
    return (np.round(d * 4).astype(np.int64) * 4 + ax * 2 + s).astype(np.int64)


def recolour(t, mean_bgr, keep=1.0, name=None):
    """The photograph's own variation (× keep) round a given mean colour."""
    m = tex(name)[1] if name else t.reshape(-1, 3).mean(0)
    r = t / np.maximum(m, 1)
    lum = r.mean(-1, keepdims=True)
    r = lum ** keep * (r / np.maximum(lum, 1e-3)) ** (0.35 * keep)      # mostly its light and dark, little of its hue
    return np.asarray(mean_bgr, np.float32) * r


PALETTE = np.array([(40, 50, 74), (44, 56, 80), (50, 64, 86), (30, 35, 46), (38, 44, 64), (46, 54, 70)], np.float32)


def brickwall(u, v, h, wid, fp, seed=7, wash=None, damp=None, soot=None):
    """Old cellar brick (see the module). u along the wall, v up, h height above the floor (m), wid wall ids,
    fp metres per screen pixel. wash / damp / soot: per-wall overrides (0..1) or None (from the wall's hash)."""
    W_, H_, M_ = 0.25, 0.08, 0.013
    p1 = _hash(wid, np.zeros_like(wid), seed + 1); p2 = _hash(wid, np.zeros_like(wid), seed + 2)
    p3 = _hash(wid, np.zeros_like(wid), seed + 3); po = _hash(wid, np.zeros_like(wid), seed + 4)
    nu = u + 97.0 * _hash(wid, np.zeros_like(wid), seed + 5); nv = v + 53.0 * _hash(wid, np.zeros_like(wid), seed + 6)
    vv = v + po * 0.3
    row = np.floor(vv / H_); off = (row % 2) * W_ * 0.5 + po * 0.7
    col = np.floor((u + off) / W_)
    du = (u + off) - col * W_; dv = vv - row * H_
    ri, ci = row.astype(np.int64), col.astype(np.int64)
    hb = _hash(ri, ci, seed + wid % 997); hc = _hash(ri, ci, seed + 11); hd = _hash(ri, ci, seed + 12)
    he = _hash(ri, ci, seed + 13)
    S = 1700.0                                              # tex px per metre on the brick
    fpx = fp * S
    lvA = tex("brick_a")[0][0]; Wt, Ht = lvA.shape[1], lvA.shape[0]
    ox = hc * (Wt - W_ * S - 4); oy = hd * (Ht - H_ * S - 4)
    flip = he > 0.5
    px = ox + np.where(flip, W_ - du, du) * S; py = oy + np.where(flip, H_ - dv, dv) * S
    fa = samp("brick_a", px, py, fpx); fb = samp("brick_b", px, py, fpx)
    which = (hb > 0.55)[..., None]
    face = np.where(which, fb, fa)
    mean = np.where(which, tex("brick_b")[1], tex("brick_a")[1])
    det = face / np.maximum(mean, 1)
    k = np.minimum((_hash(ri, ci, seed + 14) * len(PALETTE)).astype(np.int64), len(PALETTE) - 1)
    base = PALETTE[k] * (0.86 + 0.28 * _hash(ri, ci, seed + 15))[..., None]
    dl = det.mean(-1, keepdims=True)
    brick = base * dl ** 1.15 * (det / np.maximum(dl, 1e-3)) ** 0.5
    g = brick.mean(-1, keepdims=True); brick = brick * 0.8 + g * 0.2       # duller than the photographs
    # chipped arrises: the edge distance broken by a fine noise, deeper chips at random corners
    jit = 0.0025 * fbm(u, v, 0.012, 3, seed + 20) + 0.004 * np.clip(fbm(u, v, 0.03, 2, seed + 21) - 0.2, 0, 1)
    edge = np.minimum(np.minimum(du, W_ - du), np.minimum(dv, H_ - dv)) - M_ / 2 - jit
    inb = np.clip(edge / np.maximum(fp, 0.0012), 0, 1)[..., None]
    bevel = (0.72 + 0.28 * ss(0.0, 0.012, edge))[..., None]
    mo = recolour(samp("mortar", u * 1400.0, v * 1400.0, fp * 1400.0), (104, 116, 124), 0.8, "mortar")
    ero = ss(0.1, 0.5, fbm(u, v, 0.4, 4, seed + 22))[..., None]
    mo = mo * (0.62 - 0.22 * ero)                          # recessed, deeper where it has eroded
    a = mo * (1 - inb) + brick * bevel * inb
    # whitewash: flaking patches with crisp edges, more on some walls than others; it lingers in the joints
    A = (0.03 + 0.24 * p1 ** 1.5) if wash is None else wash
    nW = fbm(nu, nv, 0.7, 6, seed + 30) + 0.35 * fbm(nu, nv, 0.09, 3, seed + 31) + 0.12 * fbm(nu, nv, 0.012, 2, seed + 35)   # ragged, not blobs
    thr = 0.42 - 0.9 * A
    wm = ss(thr - 0.012, thr + 0.012, nW)
    wm = np.maximum(wm, (1 - inb[..., 0]) * ss(thr - 0.25, thr - 0.05, nW))
    flake = ss(0.47, 0.50, fbm(nu, nv, 0.05, 3, seed + 32))
    wm = wm * (1 - 0.85 * flake) * (0.35 + 0.4 * ss(-0.3, 0.3, fbm(nu, nv, 0.25, 3, seed + 34)))   # thin: brick shows through
    pl = recolour(samp("plaster", u * 900.0, v * 900.0, fp * 900.0), (138, 146, 150), 0.7, "plaster")
    wcol = pl * (0.78 + 0.22 * inb) * (0.72 + 0.28 * fbm(nu, nv, 0.3, 3, seed + 33))[..., None]   # dirty
    a = a * (1 - wm[..., None]) + wcol * wm[..., None]
    # damp at the foot, its edge wavering; a tide line of saltpetre crystals just above it
    hd_ = (0.22 + 0.5 * p2 if damp is None else damp) + 0.1 * fbm(nu, nv, 0.5, 3, seed + 40)
    dmp = ss(0.0, 0.14, hd_ - h)
    a = a * (1 - 0.42 * dmp)[..., None]
    a = a + (a - a.mean(-1, keepdims=True)) * 0.15 * dmp[..., None]
    band = np.exp(-((h - hd_ - 0.03) / 0.055) ** 2) * ss(-0.2, 0.3, fbm(nu, nv, 0.25, 3, seed + 41))
    cry = ss(0.1, 0.5, fbm(nu, nv, 0.006, 2, seed + 42)) * ss(-0.3, 0.4, fbm(nu, nv, 0.02, 2, seed + 43))
    salt = np.clip(band * (0.35 + 0.65 * cry), 0, 1)[..., None] * 0.75
    a = a * (1 - salt) + np.array([168, 176, 180], np.float32) * salt
    # soot: thicker high up, in vertical streaks where the smoke of lanterns licked the wall; grime overall
    S0 = (0.5 + 0.5 * p3) if soot is None else soot
    st = ss(1.0, 2.3, h + 0.25 * fbm(nu, nv, 0.4, 3, seed + 50)) * S0
    streak = 0.65 + 0.35 * fbm(nu, nv, 0.5, 4, seed + 51, su=6.0, sv=0.4)
    sm = np.clip(st * streak, 0, 1)[..., None]
    a = a * (1 - 0.72 * sm) + np.array([14, 16, 19], np.float32) * 0.72 * sm
    a = a * (0.82 + 0.18 * fbm(nu, nv, 1.2, 3, seed + wid % 991 + 60))[..., None]
    return a


def plaster(u, v, h, fp, seed=8, soot=0.6, fall=0.12, wid=None):
    """The vault's lime plaster, sooted, with fallen patches showing the brick behind."""
    S = 650.0
    a1 = samp("plaster", u * S, v * S, fp * S)
    a2 = samp("plaster", u * S * 0.83 + 377.0, -v * S * 0.83 + 911.0, fp * S * 0.83)
    w = ss(-0.25, 0.25, fbm(u, v, 0.9, 3, seed + 1))[..., None]
    p = recolour(a1 * (1 - w) + a2 * w, (100, 108, 112), 1.0, "plaster")
    p = p * (0.8 + 0.2 * fbm(u, v, 0.6, 4, seed + 2))[..., None]
    nf = fbm(u, v, 0.45, 6, seed + 3) + 0.3 * fbm(u, v, 0.06, 3, seed + 4)
    thr = 0.55 - 1.2 * fall
    hole = ss(thr - 0.01, thr + 0.01, nf)
    rim = np.exp(-((nf - thr + 0.03) / 0.02) ** 2) * (1 - hole)
    if wid is None:
        wid = np.zeros(u.shape, np.int64)
    br = brickwall(u, v, h, wid, fp, seed + 9, wash=0.0, damp=-1.0, soot=0.0)
    a = p * (1 - hole[..., None]) * (1 - 0.25 * rim[..., None]) + br * 0.8 * hole[..., None]
    sm = np.clip(soot * (0.55 + 0.45 * fbm(u, v, 0.8, 4, seed + 5)) * ss(1.3, 2.4, h), 0, 0.92)[..., None]
    return a * (1 - 0.8 * sm) + np.array([12, 14, 17], np.float32) * 0.8 * sm


def oak(u, v, fp, base=(32, 46, 64), width=0.11, seed=11, wear=None):
    """Old oak boards along u (each board a different cut of the photograph), worn arrises, dirty joints. wear: an
    optional 0..1 map of where hands and feet have polished it (lighter, smoother)."""
    S = 1800.0
    b = np.floor(v / width); dv = v - b * width; bi = b.astype(np.int64)
    lv = tex("oak")[0][0]; Ht = lv.shape[0]
    ox = _hash(bi, np.zeros_like(bi), seed) * 5000.0; oy = _hash(bi, np.ones_like(bi), seed) * max(Ht - width * S, 1)
    t = samp("oak", ox + u * S, oy + dv * S, fp * S)
    a = recolour(t, base, 1.2, "oak") * (0.8 + 0.35 * _hash(bi, np.zeros_like(bi), seed + 5))[..., None]
    e = np.minimum(dv, width - dv)
    a = a * (0.55 + 0.45 * ss(0.0, 0.006, e))[..., None]                 # dark joint
    arr = np.exp(-(e - 0.007) ** 2 / 0.003 ** 2) * 0.12                  # rubbed arris, a shade lighter
    a = a * (1 + arr)[..., None]
    if wear is not None:
        a = a * (1 + 0.28 * wear)[..., None]
    return a * (0.85 + 0.15 * fbm(u, v, 0.4, 3, seed + 7))[..., None]


def surface(name, X, Y, Z, N, mean, S, fp, keep=1.0):
    """A photographed material laid by the dominant axis of the normal (triplanar, no blend)."""
    ax = np.argmax(np.abs(N), -1)
    u = np.where(ax == 0, Z, X); v = np.where(ax == 1, Z, Y)
    return recolour(samp(name, u * S, v * S, fp * S), mean, keep, name)
