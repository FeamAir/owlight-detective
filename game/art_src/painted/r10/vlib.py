"""Round 10 (artist): small helpers — a perspective view of a panorama, and writing an edited view back into the
panorama only under a (feathered) mask. No AI."""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r8"))
from seqpaint2 import bilinear, dirs_all, project, view_from_eq  # noqa: E402,F401
from finish import pushpull  # noqa: E402,F401

_D = None


def load(p):
    return np.asarray(Image.open(p).convert("RGB"), np.float32)


def save(a, p):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(p, quality=93)


def view(can, yaw, pitch, fov, pw, px):
    return view_from_eq(can, yaw, pitch, fov, px, pw=pw).astype(np.float32)


def back(can, v, m, yaw, pitch, fov, pw, px, feather=1.2):
    """Write view v back into can where mask m (view size, 0..1) is set."""
    global _D
    if _D is None:
        _D = dirs_all()
    if feather:
        m = ndimage.gaussian_filter(m.astype(np.float32), feather)
    x, y, inside, _ = project(_D, yaw, pitch, fov, px, pw)
    w = np.where(inside, bilinear(m[..., None].astype(np.float32), x, y)[..., 0], 0)[..., None]
    return can * (1 - w) + bilinear(v, x, y) * w


def rowfill(img, m):
    """Fill masked pixels row by row, linear between the nearest unmasked pixels left and right (keeps horizontal
    structure such as planks)."""
    out = img.copy()
    H, W = m.shape
    xs = np.arange(W)
    for y in np.nonzero(m.any(1))[0]:
        good = ~m[y]
        if good.sum() < 2:
            continue
        for c in range(3):
            out[y, m[y], c] = np.interp(xs[m[y]], xs[good], img[y, good, c])
    return out


def view_coords(yaw, pitch, fov, pw, px, W=4096, H=2048):
    """Equirect pixel (x, y) of every view pixel (nearest)."""
    xs = np.arange(W, dtype=np.float32); ys = np.arange(H, dtype=np.float32)
    co = np.stack([np.broadcast_to(np.cos(xs / W * 2 * np.pi)[None, :], (H, W)),
                   np.broadcast_to(np.sin(xs / W * 2 * np.pi)[None, :], (H, W)),
                   np.broadcast_to(ys[:, None], (H, W))], -1).astype(np.float32)
    v = view_from_eq(co, yaw, pitch, fov, px, pw=pw)
    ex = (np.arctan2(v[..., 1], v[..., 0]) / (2 * np.pi) * W) % W
    return ex, v[..., 2]
