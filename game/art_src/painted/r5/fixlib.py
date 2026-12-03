"""Zone 1 art round 5: free scripted panorama fixes (no fal). Shared helpers.

sky_refit(a, box, src_boxes, ridge, ...)  sky inside BOX above the RIDGE polyline refitted from a smooth model of the
                                          clean sky in SRC boxes (cubic in row, quadratic in column); tree pixels kept
tree_mask(a)                              orange/brown crowns and dark trunks/branches
"""
import numpy as np
from scipy import ndimage


def tree_mask(a, dark=95, warm=55, sat_min=0.33, tex=0.0):
    """TEX > 0: also any textured pixel (local std of light over 7 px above TEX; sky and haze are smooth)."""
    mx, mn = a.max(-1), a.min(-1)
    sat = (mx - mn) / np.maximum(mx, 1)
    t = ((a[..., 0] - a[..., 2] > warm) & (sat > sat_min)) | (mx < dark)
    if tex > 0:
        lum = a.mean(-1)
        sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 7) - ndimage.uniform_filter(lum, 7) ** 2, 0))
        t |= (sd > tex) & (a[..., 0] - a[..., 2] > 25)
    return ndimage.binary_opening(t, iterations=1) | (mx < dark - 15)


def ridge_mask(shape, ridge):
    """True above the polyline RIDGE [(x, y), …] (linear between points, flat beyond the ends)."""
    H, W = shape
    xs = np.array([p[0] for p in ridge], float)
    ys = np.array([p[1] for p in ridge], float)
    yr = np.interp(np.arange(W), xs, ys)
    return np.arange(H)[:, None] < yr[None, :]


def sky_model(a, src, x0, x1, y0, y1):
    yy, xx = np.mgrid[y0:y1, x0:x1]
    s = src[y0:y1, x0:x1]
    Y = (yy[s] - y0) / (y1 - y0)
    X = (xx[s] - x0) / (x1 - x0)
    A = np.stack([np.ones_like(Y), Y, Y ** 2, Y ** 3, X, X ** 2, X * Y, X * Y * Y, X * X * Y], 1)
    Yf = (yy - y0) / (y1 - y0)
    Xf = (xx - x0) / (x1 - x0)
    Af = np.stack([np.ones_like(Yf), Yf, Yf ** 2, Yf ** 3, Xf, Xf ** 2, Xf * Yf, Xf * Yf * Yf, Xf * Xf * Yf], -1)
    out = np.zeros((y1 - y0, x1 - x0, 3), np.float32)
    for c in range(3):
        k = np.linalg.lstsq(A, a[y0:y1, x0:x1, c][s], rcond=None)[0]
        out[..., c] = Af @ k
    return out


def soft_inside(mask, fe):
    """1 deep inside MASK, smooth ramp over FE px towards its border, 0 outside."""
    d = ndimage.distance_transform_edt(mask)
    t = np.clip(d / max(fe, 1), 0, 1)
    return (t * t * (3 - 2 * t)).astype(np.float32)


def grain(shape, s=1.2, seed=1):
    return ndimage.gaussian_filter(np.random.default_rng(seed).normal(0, s, shape), (0.7, 0.7, 0))


def sky_cand(a, lum_min=110, blue=-12, sd_max=7.0, specks=0, bright=True):
    """Sky-like pixels: smooth, and bright bluish/neutral or very bright pale (sunset glow). SPECKS > 0: islands of
    non-sky smaller than SPECKS px inside the sky (floating twigs, dots) count as sky too."""
    lum = a.mean(-1)
    mx, mn = a.max(-1), a.min(-1)
    sat = (mx - mn) / np.maximum(mx, 1)
    sd = np.sqrt(np.maximum(ndimage.uniform_filter(lum ** 2, 5) - ndimage.uniform_filter(lum, 5) ** 2, 0))
    c = (sd < sd_max) & (((lum > lum_min) & (a[..., 2] - a[..., 0] > blue) & (a[..., 2] >= a[..., 1] - 3))
                         | ((lum > 150) & (sat < 0.42) & (a[..., 1] <= (a[..., 0] + a[..., 2]) / 2 + 6))
                         | (bright & (lum > 205) & (sd < 4))
                         | ((lum > 232) & (sat < 0.12) & (sd < 9)))
    if specks:
        lab, n = ndimage.label(~c)
        sz = ndimage.sum(np.ones_like(lum), lab, np.arange(1, n + 1))
        small = np.zeros(n + 1, bool)
        small[1:] = sz < specks
        c |= small[lab]
    return c


def sky_clean(a, x0, x1, y0, y1, fe=40, cand=None, keep=None, iters=2, thr=14.0):
    """Sky inside the box x0..x1 (may wrap: x1 > W), y0..y1 replaced by a smooth robust model of its own sky
    pixels (CAND, default sky_cand); KEEP (bool mask) is never touched. Soft edge FE. Returns a new array."""
    H, W = a.shape[:2]
    pad = 2 * fe
    sh = -(x0 - pad)
    r = np.roll(a, sh, axis=1)
    bx0, bx1 = pad, pad + (x1 - x0)
    c = (sky_cand(a) if cand is None else cand)
    if keep is not None:
        c = c & ~keep
    c = np.roll(c, sh, axis=1)
    yy0, yy1 = max(y0 - fe, 0), min(y1 + fe, H)
    xx0, xx1 = bx0 - fe, min(bx1 + fe, W)
    src = np.zeros((H, W), bool)
    src[yy0:yy1, xx0:xx1] = c[yy0:yy1, xx0:xx1]
    model = sky_model(r, src, xx0, xx1, yy0, yy1)
    for _ in range(iters):                       # robust: drop the defects themselves from the fit
        dev = np.abs(r[yy0:yy1, xx0:xx1] - model).max(-1)
        src2 = src.copy()
        src2[yy0:yy1, xx0:xx1] &= dev < thr
        model = sky_model(r, src2, xx0, xx1, yy0, yy1)
    box = np.zeros((H, W), bool)
    box[y0:y1, bx0:bx1] = True
    if y0 == 0:
        box[0:1, bx0:bx1] = True                 # the zenith row is no border
    d = ndimage.distance_transform_edt(np.pad(box, ((1 if y0 > 0 else 0, 1), (0, 0)), constant_values=False))
    d = d[(1 if y0 > 0 else 0):(1 if y0 > 0 else 0) + H]
    t = np.clip(d / fe, 0, 1)
    al = (t * t * (3 - 2 * t)) * ndimage.gaussian_filter(c.astype(np.float32), 1.0)
    al = al[yy0:yy1, xx0:xx1, None]
    out = r.copy()
    g = grain((yy1 - yy0, xx1 - xx0, 3), 1.0)
    out[yy0:yy1, xx0:xx1] = r[yy0:yy1, xx0:xx1] * (1 - al) + (model + g) * al
    return np.roll(out, -sh, axis=1)


def sky_global(a, y0, y1, fe=60, cand=None, keep=None, blk=16, side=14, deg=3, iters=3, thr=12.0, xr=None, weight=None):
    """All round (or in columns XR=(x0, x1), may wrap): sky-like pixels between rows y0..y1 replaced by a smooth
    model: per column block a polynomial in row fitted to its sky (robust), coefficients smoothed sideways (wrap),
    weighted by how much sky each block saw. Rows near y1 feathered over FE."""
    H, W = a.shape[:2]
    c = sky_cand(a) if cand is None else cand.copy()
    if keep is not None:
        c &= ~keep
    rows = np.arange(y0, y1)
    t = (rows - y0) / max(y1 - y0, 1)
    V = np.stack([t ** i for i in range(deg + 1)], 1)
    nb = W // blk
    ok = c[y0:y1].copy()
    reg = a[y0:y1]
    model = reg.copy()
    for it in range(iters):
        coef = np.zeros((nb, 3, deg + 1), np.float32)
        cnt = np.zeros(nb, np.float32)
        for j in range(nb):
            sl = slice(j * blk, (j + 1) * blk)
            m = ok[:, sl]
            if m.sum() < 60:
                continue
            rr = np.repeat(np.arange(y1 - y0)[:, None], blk, 1)[m]
            for ch in range(3):
                coef[j, ch] = np.linalg.lstsq(V[rr], reg[:, sl, ch][m], rcond=None)[0]
            cnt[j] = min(m.sum(), 3000)
        wv = cnt[:, None, None]
        cs = (ndimage.gaussian_filter1d(coef * wv, side, axis=0, mode="wrap")
              / np.maximum(ndimage.gaussian_filter1d(np.broadcast_to(wv, coef.shape).copy(), side, axis=0, mode="wrap"), 1e-3))
        model = np.repeat(np.einsum("yk,jck->yjc", V, cs), blk, 1)
        if model.shape[1] < W:
            model = np.concatenate([model, model[:, -1:].repeat(W - model.shape[1], 1)], 1)
        ok = c[y0:y1] & (np.abs(reg - model).max(-1) < thr * (2.5 if it == 0 else 1.0))
    al = ndimage.gaussian_filter(c[y0:y1].astype(np.float32), 1.0)
    if weight is not None:
        al *= weight[y0:y1]
    fade = np.clip((y1 - rows) / max(fe, 1), 0, 1)
    fade = fade * fade * (3 - 2 * fade)
    al *= fade[:, None]
    if xr is not None:
        x0, x1 = xr
        cols = np.zeros(W, np.float32)
        idx = np.arange(x0, x1) % W
        cols[idx] = 1
        cols = np.clip(ndimage.gaussian_filter1d(cols, fe / 2, mode="wrap") * 2 - 0.0, 0, 1) * (cols > 0) + \
            np.clip(ndimage.gaussian_filter1d(cols, fe / 2, mode="wrap"), 0, 1) * (cols == 0)
        al *= cols[None, :]
    out = a.copy()
    g = grain((y1 - y0, W, 3), 1.0)
    out[y0:y1] = reg * (1 - al[..., None]) + (model + g) * al[..., None]
    return out


def wrap_soften(a, r=5, s=1.6):
    """The panorama's own edge (yaw 180): a one-column step there shows as a thin line from top to bottom. The
    columns within R of the edge are blurred sideways (wrap), fading out with distance."""
    H, W = a.shape[:2]
    rr = np.concatenate([a[:, -3 * r:], a[:, :3 * r]], 1)
    b = ndimage.gaussian_filter1d(rr, s, axis=1)
    d = np.abs(np.arange(6 * r) - (3 * r - 0.5))
    w = np.clip(1 - d / r, 0, 1)[None, :, None]
    rr = rr * (1 - w) + b * w
    out = a.copy()
    out[:, -3 * r:] = rr[:, :3 * r]
    out[:, :3 * r] = rr[:, 3 * r:]
    return out


def detail_equalize(a, protect=None, sig_e=30.0, sig_t=220.0, max_gain=2.2, band=1.3, y0=0, y1=None):
    """Soft and sharp patches side by side read as seams: the fine detail (band-pass at BAND px) is raised where the
    local detail energy is below that of the wider neighbourhood (ratio, capped at MAX_GAIN). PROTECT (bool) — sky
    and other smooth areas that must not get grain."""
    H, W = a.shape[:2]
    y1 = H if y1 is None else y1
    reg = a[y0:y1]
    lum = reg.mean(-1)
    lo = np.stack([ndimage.gaussian_filter(reg[..., c], band, mode=("nearest", "wrap")) for c in range(3)], -1)
    hp = reg - lo
    e = np.sqrt(ndimage.gaussian_filter(np.abs(hp).mean(-1) ** 2, sig_e, mode=("nearest", "wrap")) + 1e-3)
    pm = np.zeros(lum.shape, bool) if protect is None else protect[y0:y1]
    wgt = (~pm).astype(np.float32)
    t = np.sqrt(ndimage.gaussian_filter(np.abs(hp).mean(-1) ** 2 * wgt, sig_t, mode=("nearest", "wrap"))
                / np.maximum(ndimage.gaussian_filter(wgt, sig_t, mode=("nearest", "wrap")), 1e-3) + 1e-3)
    g = np.clip(t / e, 1.0, max_gain)
    g = 1 + (g - 1) * ndimage.gaussian_filter((~pm).astype(np.float32), 3)
    out = a.copy()
    out[y0:y1] = lo + hp * g[..., None]
    return out


def skyline_keep(a, cand, y_hor=None, run=40, frac=0.7, margin=6):
    """Everything from each column's skyline down: the topmost row from which RUN rows below are at least FRAC
    non-sky (a hill, a crown, a roof — not a floating speck). Returns a bool mask to KEEP."""
    H, W = a.shape[:2]
    y_hor = H // 2 if y_hor is None else y_hor
    ns = (~cand[:y_hor]).astype(np.float32)
    k = np.ones((run, 1), np.float32) / run
    dens = ndimage.convolve(ns, k, mode="nearest", origin=(-(run // 2), 0))   # mean of rows y..y+run-1
    solid = dens >= frac
    top = np.where(solid.any(0), solid.argmax(0), y_hor).astype(np.float32)
    top = np.minimum(top, ndimage.gaussian_filter1d(top, 4, mode="wrap"))
    top = np.maximum(top - margin, 0)
    rows = np.arange(H)[:, None]
    return rows >= top[None, :]
