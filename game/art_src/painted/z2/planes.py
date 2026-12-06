"""Analytic hits of the VP-STUDY-1 rays with the study's floor, ceiling and wall planes + masks (from the blockout
depth / normal passes: a pixel belongs to a plane when the rendered depth agrees with the plane hit)."""
import numpy as np, geo
from PIL import Image
X0, X1, Z0, Z1 = 9.35, 16.65, -56.91, -44.35     # inner faces
def hits(W):
    Y, P, wd, r, pos, n = geo.world(W)
    r = np.load("eq_distc.npy") if W == 2048 else np.asarray(Image.fromarray(np.load("eq_distc.npy")).resize((W, W // 2), Image.NEAREST))
    E = geo.EYE
    big = 1e9
    out = {}
    dy = wd[..., 1]
    tf = np.where(dy < -1e-4, (geo.F - E[1]) / np.minimum(dy, -1e-4), big)
    tc = np.where(dy > 1e-4, (geo.C - E[1]) / np.maximum(dy, 1e-4), big)
    # walls: list of (axis, value, (lo, hi) range on the other horizontal axis)
    walls = [("x", X1, (Z0, Z1)), ("x", X0, (-51.5, Z1)), ("x", X0, (Z0, -56.0)), ("x", 10.0, (-56.0, -51.5)),
             ("z", Z0, (X0, X1)), ("z", Z1, (X0, X1)), ("z", -56.0, (X0, 10.0)), ("z", -51.5, (X0, 10.0))]
    tw = np.full(dy.shape, big); wid = np.full(dy.shape, -1)
    for k, (ax, v, (lo, hi)) in enumerate(walls):
        i, j = (0, 2) if ax == "x" else (2, 0)
        d = wd[..., i]
        t = np.where(np.abs(d) > 1e-5, (v - E[i]) / np.where(np.abs(d) > 1e-5, d, 1), big)
        o = E[j] + t * wd[..., j]
        ok = (t > 0) & (o >= lo - 1e-3) & (o <= hi + 1e-3)
        better = ok & (t < tw)
        tw = np.where(better, t, tw); wid = np.where(better, k, wid)
    rr = np.maximum(r, 0.05)
    out["floor"] = (n[..., 1] > 0.9) & (tf < big) & (rr / tf > 0.94) & (tf < tw)
    out["ceil"] = (n[..., 1] < -0.9) & (tc < big) & (rr / tc > 0.94) & (tc < tw)
    out["wall"] = (np.abs(n[..., 1]) < 0.3) & (rr / np.minimum(tw, 1e8) > 0.95) & (tw < np.minimum(tf, tc))
    out["tf"], out["tc"], out["tw"], out["wid"] = tf, tc, tw, wid
    out["wd"], out["r"], out["n"] = wd, r, n
    def at(t): return E + wd * np.minimum(t, 50)[..., None]
    out["pf"], out["pc"], out["pw"] = at(tf), at(tc), at(tw)
    return out
