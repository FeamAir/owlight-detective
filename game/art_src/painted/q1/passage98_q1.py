"""Brief 98 (owner/director review): what is behind the swung bookcase must read as a way through, not a niche. The
doorway (x = 10.0, z −55.1…−52.4, up to F + 2.3) opens on the shaft of zone 10 (x 8.6…10.0): a narrow threshold of
old boards, then the drop with the iron rungs down its west wall (7 rungs from F − 0.25, every 0.32 m; grease on the
top one), dark stone all round (slice-10 / slice-11 spec 4.1). Each pixel's ray is traced into that box (F = 0 here):
the surface it meets gets its material, lit by Clara's lantern at the threshold and the study light through the
doorway, both falling off into darkness with depth — and black far down the drop. The doorway's cut in the study wall
is a plaster return in the study's olive. Used by bookcase98_q1.py and cu98_q1.py."""
import numpy as np
from scipy import ndimage

X0, X1, Z0, Z1, TOP = 8.62, 10.0, -55.1, -52.4, 2.3
LANTERN = np.array([9.6, 0.4, -53.75])


def _noise(shape, s, seed):
    r = np.random.default_rng(seed)
    n = ndimage.gaussian_filter(r.standard_normal(shape).astype(np.float32), s)
    return n / (np.abs(n).max() + 1e-6)


def trace(eye, rays):
    """→ (inside mask, hit point (H,W,3), surface id): 1 far wall, 2/3 side walls, 4 sill, 5 shaft bottom/black, 6 lintel."""
    H, W = rays.shape[:2]
    dx = rays[..., 0]
    with np.errstate(divide="ignore", invalid="ignore"):
        t0 = (X1 - eye[0]) / dx
    p0 = eye + rays * t0[..., None]
    inside = (dx < 0) & (t0 > 0) & (p0[..., 2] > Z0) & (p0[..., 2] < Z1) & (p0[..., 1] < TOP) & (p0[..., 1] > 0.0)   # below 0 the ray met the study floor first
    best = np.full((H, W), np.inf, np.float32); sid = np.zeros((H, W), np.int8)
    def cand(t, ok, k):
        nonlocal best, sid
        ok = ok & inside & (t > t0 + 1e-4) & (t < best)
        best = np.where(ok, t, best); sid = np.where(ok, k, sid)
    with np.errstate(divide="ignore", invalid="ignore"):
        t = (X0 - eye[0]) / dx; p = eye + rays * t[..., None]
        cand(t, (p[..., 2] > Z0) & (p[..., 2] < Z1), 1)
        for z, k in ((Z0, 2), (Z1, 3)):
            t = (z - eye[2]) / rays[..., 2]; p = eye + rays * t[..., None]
            cand(t, (p[..., 0] > X0) & (p[..., 0] < X1), k)
        t = (0.01 - eye[1]) / rays[..., 1]; p = eye + rays * t[..., None]
        cand(t, (p[..., 0] > 9.6) & (p[..., 0] < X1) & (p[..., 2] > Z0) & (p[..., 2] < Z1), 4)
        t = (TOP - eye[1]) / rays[..., 1]; p = eye + rays * t[..., None]
        cand(t, (p[..., 0] > X0) & (p[..., 0] < X1) & (p[..., 2] > Z0) & (p[..., 2] < Z1), 6)
        t = (-3.2 - eye[1]) / rays[..., 1]; p = eye + rays * t[..., None]
        cand(t, (p[..., 0] > X0) & (p[..., 0] < X1) & (p[..., 2] > Z0) & (p[..., 2] < Z1), 5)
    hit = eye + rays * np.where(np.isfinite(best), best, 0)[..., None]
    return inside & (sid > 0), hit, sid, p0


def paint(img, eye, rays, keep, seed=7):
    """Paint the passage into img (H,W,3 float, 0..255) where the rays enter the doorway and keep is False."""
    H, W = img.shape[:2]
    ins, hit, sid, p0 = trace(eye, rays)
    m = ins & ~keep
    o = img.copy()
    x, y, z = hit[..., 0], hit[..., 1], hit[..., 2]
    n1, n2, n3 = _noise((H, W), 1.2, seed), _noise((H, W), 6, seed + 1), _noise((H, W), 0.6, seed + 2)
    # stone: rough courses on the walls (0.3 m courses, joints dark), lime-washed near the top
    u = np.where(sid == 1, z, x)                                   # along the wall
    yj = y + 0.03 * n2
    course = (np.mod(yj + 10, 0.3) < 0.016) | (np.mod(u + 0.04 * n2 + np.floor((yj + 10) / 0.3) * 0.17, 0.45) < 0.014)
    stone = np.array([104, 86, 64], np.float32) * (1 + 0.16 * n1 + 0.12 * n2)[..., None]
    stone = np.where(course[..., None], stone * 0.7, stone)
    boards = np.array([88, 66, 44], np.float32) * (1 + 0.12 * n3 + 0.06 * n2)[..., None]
    boards = np.where((np.mod(z + 10, 0.16) < 0.012)[..., None], boards * 0.5, boards)
    lintel = np.array([120, 110, 92], np.float32) * (1 + 0.08 * n1)[..., None]
    col = np.where((sid == 4)[..., None], boards, np.where((sid == 6)[..., None], lintel, stone))
    # light: the lantern (warm, 1/d²) + the study light through the doorway (falls off with depth and downward)
    dl = np.linalg.norm(hit - LANTERN, axis=-1)
    lan = 0.5 / (0.25 + dl ** 2) * np.exp(-np.clip(X1 - x, 0, 2) / 1.3)
    depth = np.clip(X1 - x, 0, 1.4)
    study = 1.0 * np.exp(-depth / 0.32) * np.clip(1 + y / 1.0, 0, 1) ** 2
    down = np.clip(1 + y / 0.6, 0, 1) ** 2.2 * np.clip(1 - (y - 1.2) / 2.0, 0.35, 1)   # black down the drop, dim up high                        # the drop goes black
    k = (lan[..., None] * np.array([1.0, 0.78, 0.5]) + study[..., None] * np.array([0.95, 0.85, 0.7])) * down[..., None]
    k = np.where((sid == 5)[..., None], 0.0, k)
    out = col * np.clip(k, 0, 1.3) + 2.0
    # the rungs on the west wall: iron bars catching the lantern
    for j in range(7):
        ry = -0.25 - j * 0.32
        rung = (sid == 1) & (np.abs(y - ry) < 0.022) & (z > -54.0) & (z < -53.5)
        g = np.clip(0.55 / (0.25 + np.linalg.norm(hit - LANTERN, axis=-1) ** 2), 0, 1) * down * 1.6 + 0.08
        c = np.array([120, 110, 100], np.float32) if j else np.array([60, 52, 40], np.float32)   # the top one greased black
        out = np.where(rung[..., None], c * g[..., None] + 6, out)
        sh = (sid == 1) & (np.abs(y - ry + 0.04) < 0.015) & (z > -54.0) & (z < -53.5)
        out = np.where(sh[..., None], out * 0.5, out)
    # the plaster return of the cut (4 cm at the study wall face), olive like the study, in the study light
    ret = m & (((sid == 2) | (sid == 3) | (sid == 6)) & (x > X1 - 0.05))
    out = np.where(ret[..., None], np.array([120, 106, 64], np.float32) * (0.75 + 0.1 * n1)[..., None], out)
    out = ndimage.gaussian_filter(out, (0.6, 0.6, 0))
    o[m] = out[m]
    return o, m
