"""Zone 1 art round 5: free scripted panorama fixes (no fal). Shared helpers.

sky_refit(a, box, src_boxes, ridge, ...)  sky inside BOX above the RIDGE polyline refitted from a smooth model of the
                                          clean sky in SRC boxes (cubic in row, quadratic in column); tree pixels kept
tree_mask(a)                              orange/brown crowns and dark trunks/branches
"""
import numpy as np
from scipy import ndimage


def tree_mask(a, dark=95, warm=55, sat_min=0.33):
    mx, mn = a.max(-1), a.min(-1)
    sat = (mx - mn) / np.maximum(mx, 1)
    t = ((a[..., 0] - a[..., 2] > warm) & (sat > sat_min)) | (mx < dark)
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
