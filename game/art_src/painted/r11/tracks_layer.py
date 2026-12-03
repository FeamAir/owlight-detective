#!/usr/bin/env python3
"""Round 11 (artist): painted source of the layer MARK-ALLEY-TRACKS at VP-ALLEY-2 (picked up by tools/sprite_match.py
from art_src/painted/layers/, like the coat and the key). The blockout render of the prints, seen from this point,
was one long dark bar across the lawn (read as a crack). Instead: a chain of shoe prints (sole, heel, a light rim of
pushed-up gravel) drawn on the ground plane in perspective, on the painted path, over the painted chain of prints.
Same place and size of the sprite (item_layers.yaml untouched): every layer pixel is mapped to its direction exactly
as the engine draws the sprite (PanoMath.sprite_frame / sprite_dir), then to the ground. Output is grey shading +
alpha; sprite_match presses it into the painted ground (ridges light, soles dark, heels darkest).
  tracks_layer.py OUT.png [scale=4]
  tracks_layer.py --press SRC.png PANO.jpg OUT.png   sprite_match's pressing (same formula), but with the ground
      colour sampled exactly under each pixel through the sprite's own projection — sprite_match samples the
      panorama as a flat yaw/pitch box, which on this 89°-wide sprite put lawn green into the prints."""
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

import os
# per viewpoint: the sprite as item_layers.yaml has it (unchanged), the raw render size, the frame of the ground plane
# (FY: yaw of "forward") and where the prints go
CFG = {
    "VP-ALLEY-2": dict(YAW=313.88, PITCH=-37.44, WD=89.39, HD=30.15, RAW_W=367, RAW_H=270, FY=0.0, KIND="path"),
    # ALLEY-1: the blockout prints land on the painted path here — each print of the raw render becomes a drawn
    # print (its centre); the chain on the left (walking to the lake) has toes to the lake, the right one back
    "VP-ALLEY-1": dict(YAW=259.64, PITCH=-18.12, WD=21.13, HD=19.91, RAW_W=383, RAW_H=348, FY=259.64, KIND="raw",
                       LAKE=+1, TRAMPLED=3.8, SHADE0=0.35),   # dark asphalt: deeper floor or the prints vanish
    # PATH-1: the raw render is four long smears (the path climbs to the fork); two chains drawn on the painted path,
    # the lake behind the camera: the lake chain (walker's left = our right) toes to the camera, the other away
    "VP-PATH-1": dict(YAW=182.79, PITCH=-20.07, WD=16.09, HD=47.26, RAW_W=371, RAW_H=756, FY=182.79, KIND="polys",
                      POLYS=[([(0.12, 1.85), (0.5, 4.0), (0.58, 6.2)], -1), ([(-0.25, 2.3), (-0.45, 4.0), (-0.5, 6.2)], +1)]),
}
VP = os.environ.get("VP", "VP-ALLEY-2")
SHADE0 = 0.78
globals().update(CFG[VP])
EYE = 1.6                                              # metres; only scales the plane, prints sized to the path
# the painted path on the ground (x right, f forward from the camera along yaw 0), the chain to the lake on it
PATH = [(-0.65, 1.2), (-0.56, 1.7), (-0.48, 2.2), (-0.38, 2.75), (-0.3, 3.15), (-0.21, 3.7), (-0.13, 4.3)]   # the painted dots
STRIDE, SPREAD, L = 0.5, 0.06, 0.28


def dir_from(y, p):
    y, p = math.radians(y), math.radians(p)
    return np.array([math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p)])


def looking_at(t):
    z = -t / np.linalg.norm(t)
    x = np.cross([0.0, 1.0, 0.0], z); x /= np.linalg.norm(x)
    y = np.cross(z, x)
    return np.stack([x, y, z], 1)                       # columns


def sprite_frame(yaw, pitch, w, h):
    bas = looking_at(dir_from(yaw, pitch)); inv = bas.T
    q = []
    for cx, cy in ((-0.5, 0.5), (0.5, 0.5), (0.5, -0.5), (-0.5, -0.5)):
        l = inv @ dir_from(yaw + cx * w, pitch + cy * h)
        z = max(-l[2], 1e-4)
        q.append((l[0] / z, l[1] / z))
    dx1 = q[1][0] - q[2][0]; dx2 = q[3][0] - q[2][0]; dx3 = q[0][0] - q[1][0] + q[2][0] - q[3][0]
    dy1 = q[1][1] - q[2][1]; dy2 = q[3][1] - q[2][1]; dy3 = q[0][1] - q[1][1] + q[2][1] - q[3][1]
    den = dx1 * dy2 - dx2 * dy1
    g = (dx3 * dy2 - dx2 * dy3) / den; hh = (dx1 * dy3 - dx3 * dy1) / den
    m = [q[1][0] - q[0][0] + g * q[1][0], q[3][0] - q[0][0] + hh * q[3][0], q[0][0],
         q[1][1] - q[0][1] + g * q[1][1], q[3][1] - q[0][1] + hh * q[3][1], q[0][1], g, hh]
    return bas, m


def chain(path=None, toe=+1, start=0.15):
    pts = np.array(PATH if path is None else path)
    seg = np.hypot(*np.diff(pts, axis=0).T); cum = np.r_[0, np.cumsum(seg)]
    out = []
    s, k = start, 0
    while s < cum[-1] - 0.1:
        i = min(np.searchsorted(cum, s) - 1, len(seg) - 1); i = max(i, 0)
        t = (s - cum[i]) / seg[i]
        c = pts[i] + (pts[i + 1] - pts[i]) * t
        d = (pts[i + 1] - pts[i]) / seg[i]
        n = np.array([d[1], -d[0]])                     # right of the walking direction
        side = 1 if k % 2 else -1
        ang = math.atan2(d[1], d[0]) - side * math.radians(6) + (0 if toe > 0 else math.pi)   # toes a little out
        out.append((c + n * side * SPREAD, ang, side))
        s += STRIDE; k += 1
    return out


def ground(R_w, R_h):
    """Plane point (x right, f forward in the frame FY) of every pixel centre of a sprite image of this size."""
    bas, m = sprite_frame(YAW, PITCH, WD, HD)
    uu, vv = np.meshgrid((np.arange(R_w) + 0.5) / R_w, (np.arange(R_h) + 0.5) / R_h)
    wq = m[6] * uu + m[7] * vv + 1.0
    x = (m[0] * uu + m[1] * vv + m[2]) / wq; y = (m[3] * uu + m[4] * vv + m[5]) / wq
    D = np.stack([x, y, -np.ones_like(x)], -1) @ bas.T
    D /= np.linalg.norm(D, axis=-1, keepdims=True)
    down = D[..., 1] < -1e-3
    t = np.where(down, EYE / np.maximum(-D[..., 1], 1e-3), 0)
    Xw = D[..., 0] * t; Fw = -D[..., 2] * t
    c, s = math.cos(math.radians(FY)), math.sin(math.radians(FY))
    return Xw * c - Fw * s, Xw * s + Fw * c, down


def prints():
    if KIND == "path":
        return chain()
    if KIND == "polys":
        out = []
        for path, toe in POLYS:
            out += chain(path, toe, start=0.1)
        return out
    raw = Path(__file__).resolve().parents[1] / "masks" / f"MARK-ALLEY-TRACKS_at_fork_at_{VP}.raw.png"
    R = np.asarray(Image.open(raw).convert("RGBA"), np.float32)
    X, F, _ = ground(R.shape[1], R.shape[0])
    lab, n = ndimage.label(R[..., 3] > 60)
    cs = []
    for i in range(1, n + 1):
        k = lab == i
        if k.sum() >= 6:
            cs.append((X[k].mean(), F[k].mean()))
    cs = np.array(sorted(cs, key=lambda q: q[1]))
    rng = np.random.default_rng(61)
    out = []
    tr = cs[cs[:, 1] < TRAMPLED]
    if len(tr):                                          # trampled by the drive: whole prints at random angles
        x0, x1 = tr[:, 0].min() - 0.15, tr[:, 0].max() + 0.15
        f0, f1 = tr[:, 1].min() - 0.2, tr[:, 1].max() + 0.2
        got = []
        for _ in range(400):                             # a few, overlapping only a little
            q = np.array([rng.uniform(x0, x1), rng.uniform(f0, f1)])
            if all(np.hypot(*(q - o)) > 0.24 for o in got):
                got.append(q)
                out.append((q, rng.uniform(0, 2 * math.pi), 1))
            if len(got) == 5:
                break
    ch = cs[cs[:, 1] >= TRAMPLED]
    # the two chains: left / right of a running centre line
    cen = np.array([ch[np.abs(ch[:, 1] - f) < 0.6, 0].mean() for f in ch[:, 1]])
    for left in (True, False):
        c = ch[(ch[:, 0] < cen) == left]
        for j in range(len(c)):
            a, b = c[max(j - 2, 0)], c[min(j + 2, len(c) - 1)]
            d = b - a
            ang = math.atan2(d[1], d[0])
            loc = c[max(j - 1, 0):j + 2, 0].mean()
            side = 1 if c[j, 0] > loc else -1
            toe = LAKE if left else -LAKE
            out.append((c[j], ang - side * math.radians(6) + (0 if toe > 0 else math.pi), side))
    return out


def main():
    outp = sys.argv[1]
    sc = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    w, h = RAW_W * sc, RAW_H * sc
    ss = 2                                              # supersampling
    X, F, down = ground(w * ss, h * ss)                 # ground point: x right, f forward
    pl = prints()
    hgt = np.zeros(X.shape, np.float32); alpha = np.zeros(X.shape, np.float32)
    for c, ang, side in pl:
        ca, sa = math.cos(ang), math.sin(ang)
        dx, df = X - c[0], F - c[1]
        a = dx * ca + df * sa + L / 2                   # along the foot: heel 0, toe L
        b = -dx * sa + df * ca
        sole = ((a - 0.18) / 0.1) ** 2 + (b / (0.04 + 0.05 * np.clip(a - 0.1, 0, 0.2))) ** 2
        heel = ((a - 0.045) / 0.045) ** 2 + (b / 0.036) ** 2
        s_in = np.clip((1.0 - sole) * 5, 0, 1); h_in = np.clip((1.0 - heel) * 5, 0, 1)
        inside = np.minimum(sole, heel)
        rim = np.clip(1 - np.abs(inside - 1.25) / 0.25, 0, 1)
        tread = (np.sin(a * 2 * math.pi / 0.025) > 0.2) * s_in * 0.0012
        hgt += -0.010 * s_in - 0.014 * h_in + tread + 0.004 * rim
        alpha = np.maximum(alpha, np.maximum(np.maximum(s_in, h_in) * 0.95, rim * 0.6))
    hgt += ndimage.gaussian_filter(np.random.default_rng(7).normal(0, 0.0012, hgt.shape), 1.5) * (alpha > 0.3)
    # relief light from the far side: walls of the print facing the camera lit, the far walls in shadow
    gy = np.gradient(hgt, axis=0) / np.minimum(np.gradient(F, axis=0), -1e-5)
    shade = np.clip(SHADE0 - 0.9 * gy * 30 + hgt * 18, 0.2, 1.0)
    alpha *= down
    g = (shade * 255.0).astype(np.float32)
    img = np.dstack([g, g, g, alpha * 255.0])
    img = img.reshape(h, ss, w, ss, 4).mean((1, 3))
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGBA").save(outp, optimize=True)
    print(VP, "prints", len(pl), "size", w, h)


def press(src, pano, outp):
    L = np.asarray(Image.open(src).convert("RGBA"), np.float32); h, w = L.shape[:2]
    bas, m = sprite_frame(YAW, PITCH, WD, HD)
    uu, vv = np.meshgrid((np.arange(w) + .5) / w, (np.arange(h) + .5) / h)
    wq = m[6] * uu + m[7] * vv + 1
    x = (m[0] * uu + m[1] * vv + m[2]) / wq; y = (m[3] * uu + m[4] * vv + m[5]) / wq
    D = np.stack([x, y, -np.ones_like(x)], -1) @ bas.T; D /= np.linalg.norm(D, axis=-1, keepdims=True)
    yaw = np.degrees(np.arctan2(D[..., 0], -D[..., 2])); pit = np.degrees(np.arcsin(D[..., 1]))
    P = np.asarray(Image.open(pano).convert("RGB"), np.float32); H, W = P.shape[:2]
    u = ((0.5 + yaw / 360) % 1) * W; v = (0.5 - pit / 180) * H
    g = np.stack([ndimage.map_coordinates(P[..., c], [v, u], order=1, mode="wrap") for c in range(3)], -1)
    a = L[..., 3] / 255.0
    lum = L[..., :3].mean(-1)
    top = max(np.percentile(lum[a > 0.1], 95) if (a > 0.1).any() else 1.0, 1.0)
    rel = np.clip(lum / top, 0, 1.2)
    col = g * (0.32 + 0.78 * rel[..., None])
    Image.fromarray(np.dstack([np.clip(col, 0, 255), np.clip(a * 0.95, 0, 1) * 255]).astype(np.uint8), "RGBA").save(outp, optimize=True)
    print("pressed", outp)


if __name__ == "__main__":
    if sys.argv[1] == "--press":
        press(*sys.argv[2:5])
    else:
        main()
