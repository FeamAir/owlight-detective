#!/usr/bin/env python3
"""Zone 8: keep the places of the engine's values plain (pano_anchors: the calendar page, the safe's plate, the phone
plate and counter — slice-08-spec 5.5, plan «места значений остаются чистыми»): marks the model drew there are taken
out by a median, and the result is blended only inside a disc round the anchor.
  MASK=geo.npz:o_obj (env) — a median pass inside that object's mask first (MASK_K px; the diary's blank pages)
  plain8.py PANO.png OUT.png VP "yaw:pitch:radius_deg[:median_px]" …   (yaw as in pano_anchors, relative to heading)"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

src, out, vp = sys.argv[1:4]
A = np.asarray(Image.open(src).convert("RGB"), np.float32)
H, W = A.shape[:2]
yy, xx = np.mgrid[0:H, 0:W]
lon = (xx + 0.5) / W * 360 - 180; lat = 90 - (yy + 0.5) / H * 180
import os
if os.environ.get("MASK"):
    g, o = os.environ["MASK"].split(":"); m = nd.binary_dilation(np.load(g)[o], iterations=1)
    k = int(os.environ.get("MASK_K", 9)); ys, xs = np.nonzero(m)
    sl = (slice(ys.min() - 8, ys.max() + 9), slice(xs.min() - 8, xs.max() + 9))
    med = np.stack([nd.median_filter(A[sl][..., c], size=k) for c in range(3)], -1)
    w = nd.gaussian_filter(m[sl].astype(np.float32), 1.0)[..., None]
    A[sl] = A[sl] * (1 - w) + med * w
for spec in sys.argv[4:]:
    q = [float(t) for t in spec.split(":")]
    y0 = ((q[0] + 180) % 360) - 180; p0, r = q[1], q[2]; k = int(q[3]) if len(q) > 3 else 9
    d = np.degrees(np.arccos(np.clip(np.sin(np.radians(lat)) * np.sin(np.radians(p0)) + np.cos(np.radians(lat))
                                     * np.cos(np.radians(p0)) * np.cos(np.radians(lon - y0)), -1, 1)))
    ys, xs = np.nonzero(d < r * 1.3)
    sl = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    if k > 0:
        med = np.stack([nd.median_filter(A[sl][..., c], size=k) for c in range(3)], -1)
        w = np.clip((r - d[sl]) / (r * 0.25), 0, 1)[..., None]
        A[sl] = A[sl] * (1 - w) + med * w
    else:   # k = 0: a light plate on a darker ground — the plate (closed, its marks inside) filled with its own smooth colour
        a = A[sl]; L = a.mean(-1); inside = d[sl] < r
        thr = (np.percentile(L[inside], 90) + np.percentile(L[inside], 30)) / 2
        pl = nd.binary_fill_holes(nd.binary_closing((L > thr) & inside, iterations=3))
        lab, n = nd.label(pl)
        if n:
            big = np.argmax(nd.sum(pl, lab, range(1, n + 1))) + 1
            pl = lab == big
            lit = pl & (L > thr)
            fill = np.stack([nd.gaussian_filter(a[..., c] * lit, 4) / np.maximum(nd.gaussian_filter(lit.astype(np.float32), 4), 1e-3) for c in range(3)], -1)
            w = nd.gaussian_filter(nd.binary_erosion(pl, iterations=1).astype(np.float32), 0.7)[..., None]
            A[sl] = a * (1 - w) + fill * w
    print(spec, "ok")
Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
