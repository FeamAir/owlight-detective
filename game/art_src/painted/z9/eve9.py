#!/usr/bin/env python3
"""Zone 8 (slice-08-spec 4.5, plan block 4): the evening layers eve_<vp> on the ten painted day panoramas — the
curtains drawn over every window to the outside. No image model: a Kontext test on eve_corr_1 invented a new room
(docs/art/zone8-paint-log.md), so the curtains are drawn here, in the world.

For each window the glass of the blockout geometry (pano_geom, the depth pass of builds/qa_pass/house) gives its
plane; the curtain hangs a little in front of the glass (`off` m into the room) over the glass and its frame (`ex` m
to the sides, `top` above, `bot` below). A pixel is curtain where its ray meets that rectangle before anything else
in the depth pass, so whatever stands in front of the window (a desk, the owl, a chair, a door jamb) stays in front.
The cloth is in world metres: pleats ~0.11 m with an irregular rhythm, a gathered heading, a hem, the two panels
meeting in the middle; its light is the painted wall's round the window (a masked blur), times the cloth's colour
(sampled from the red curtains already painted beside the corridor and study windows; the other rooms get a cloth
that suits them). Painted in day tone like the panorama: the engine tones both in the evening (pano_evening.gdshader).
Glass doors are not here: the terrace door is terrace_shutters (block 5), the orangery door orangery_lit (zone 4).

  eve8.py VP OUTDIR [--preview]      → OUTDIR/<image>.png (RGBA perspective layer) and OUTDIR/<vp>.yaml (shown_in)
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image
from scipy import ndimage as nd

GAME = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(GAME / "tools"))
import pano_geom as pg  # noqa: E402

W, H = 4096, 2048
# cloth colours, relative to the luminance of the wall round the window (corridor / study: measured on the painting)
CLOTH = {
    "corr": (0.76, 0.21, 0.22),    # the corridor's red curtains
    "study": (0.42, 0.15, 0.08),   # the study's dark red curtains on the rod
    "din": (0.55, 0.14, 0.15),     # wine red, like the dining chairs
    "hall": (0.24, 0.30, 0.20),    # deep olive green
    "liv": (0.56, 0.17, 0.15),     # dark red, like the carpet
    "lib": (0.18, 0.32, 0.22),     # bottle green, like the reading lamps
    "gal": (0.50, 0.14, 0.12),     # dark red velvet
    "kit": (0.86, 0.79, 0.63),     # plain cream linen
    "jul": (0.46, 0.43, 0.26),     # faded olive cotton
}
# windows by the glass mesh of the house (the same mesh from every viewpoint): cloth, off, ex, top, bot (m)
WINDOW = {
    1016: ("din", 0.10, 0.10, 0.14, 0.04),
    860: ("hall", 0.10, 0.10, 0.14, 0.04), 873: ("hall", 0.10, 0.10, 0.14, 0.04), 886: ("hall", 0.10, 0.10, 0.14, 0.04),
    938: ("corr", 0.12, 0.12, 0.16, 0.04),
    1029: ("study", 0.12, 0.16, 0.30, 0.04),
    990: ("liv", 0.10, 0.10, 0.14, 0.04), 1003: ("liv", 0.10, 0.10, 0.14, 0.04),
    1042: ("lib", 0.10, 0.10, 0.14, 0.04), 1055: ("lib", 0.10, 0.10, 0.14, 0.04),
    1148: ("gal", 0.10, 0.10, 0.14, 0.04), 1160: ("gal", 0.10, 0.10, 0.14, 0.04), 1172: ("gal", 0.10, 0.10, 0.14, 0.04),
    951: ("kit", 0.08, 0.08, 0.10, 0.03), 964: ("kit", 0.08, 0.08, 0.10, 0.03),
    1136: ("jul", 0.08, 0.08, 0.10, 0.03),
}
PANO = {"VP-DIN-1": "pan_din_n1_day", "VP-HALL-1": "pan_hall_n1_day", "VP-CORR-1": "pan_corr_n1_day",
        "VP-STUDY-1": "pan_study_n1_day", "VP-STUDY-2": "pan_study_n2_day", "VP-LIV-1": "pan_liv_n1_day",
        "VP-LIB-1": "pan_lib_n1_day", "VP-GAL-1": "pan_gal_n1_day", "VP-KIT-1": "pan_kit_n1_day",
        "VP-JUL-1": "pan_jul_n1_day"}
MIN_PX = 150          # a window seen as a sliver through a far door is left as it is
RES = 1.3             # layer pixels per panorama pixel
GROUP_DEG = 40.0      # windows closer than this in yaw share one layer picture


def lum(a):
    return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def noise(shape, sig, seed):
    r = np.random.default_rng(seed).normal(0, 1, shape).astype(np.float32)
    r = nd.gaussian_filter(r, sig, mode="wrap")
    return r / (r.std() + 1e-6)


TEX = noise((512, 512), 1.0, 81)
TEX2 = noise((256, 256), 6.0, 82)


def tex(T, u, v, s):
    return nd.map_coordinates(T, [(v * s) % T.shape[0], (u * s) % T.shape[1]], order=1, mode="grid-wrap")


def cloth(u, v, u0, u1, v0, v1, seed):
    """Albedo factor of a drawn pair of curtains at plane coords (u along, v up), rectangle u0..u1 × v0..v1."""
    um = 0.5 * (u0 + u1)
    side = np.where(u < um, u - u0, u1 - u)              # from the outer edge of each panel
    ph = (np.abs(u - um) / 0.11) + 0.18 * np.sin(u * 23.0 + seed) + 0.10 * np.sin(u * 61.0 + 2 * seed)
    ph = ph + 0.25 * np.clip((v1 - v) / max(v1 - v0, 1e-3), 0, 1) ** 2 * np.sin(u * 9.0 + seed)  # pleats fan out
    c = 0.5 + 0.5 * np.cos(2 * math.pi * ph)
    f = 0.62 + 0.38 * c ** 0.7                         # lit crest, shaded hollow
    f *= 1.0 - 0.22 * np.exp(-((ph % 1.0 - 0.5) / 0.06) ** 2)   # the deep line of each fold
    # the two panels overlap in the middle: a shadow line and a lit edge
    dm = u - um
    f *= 1.0 - 0.35 * np.exp(-(dm / 0.012) ** 2)
    f *= 1.0 + 0.10 * np.exp(-((dm - 0.02) / 0.01) ** 2)
    # heading (gathered, a touch darker under the rod), hem
    top = v1 - v
    f *= np.where(top < 0.07, 0.80 + 0.12 * (0.5 + 0.5 * np.cos(2 * math.pi * np.abs(u - um) / 0.045)), 1.0)
    f *= np.where(top < 0.015, 0.55, 1.0)
    f *= np.where((v - v0) < 0.035, 0.85, 1.0)
    f *= 0.92 + 0.08 * np.clip((v - v0) / max(v1 - v0, 1e-3), 0, 1)    # a little darker near the floor
    f *= 1.0 - 0.18 * np.exp(-(side / 0.03) ** 2)                       # outer edges turn away from the light
    f *= 1.0 + 0.05 * tex(TEX, u, v, 300) + 0.05 * tex(TEX2, u, v, 9)   # weave and a soft unevenness
    return f


def render(vp: str):
    g = pg.load(vp, W, "house", GAME.parent / "builds" / "qa_pass" / "house")
    A = np.asarray(Image.open(GAME / "assets" / "pano" / f"{PANO[vp]}.jpg").convert("RGB"), np.float32)
    D = pg.world_from_local(pg.local_dirs(W), g.heading)
    eye = np.asarray(g.eye, np.float64)
    rng = np.where(np.isfinite(g.rng), g.rng, 1e9)
    normal = np.nan_to_num(g.normal)
    glass_all = np.zeros((H, W), bool)
    for i, m in enumerate(g.meshes):
        if m and m.get("glass"):
            glass_all |= g.mesh == i
    col = np.zeros((H, W, 3), np.float32)
    alpha = np.zeros((H, W), np.float32)
    wins = []
    for mid, (cl, off, ex, top, bot) in WINDOW.items():
        pix = g.mesh == mid
        if pix.sum() < MIN_PX:
            continue
        P = eye + D[pix] * g.rng[pix][:, None]
        n = np.median(normal[pix], 0); n[1] = 0; n /= np.linalg.norm(n)
        p0 = np.median(P, 0)
        if np.dot(eye - p0, n) < 0:
            n = -n                                         # towards the room (the eye)
        a = np.cross([0.0, 1.0, 0.0], n); a /= np.linalg.norm(a)
        uu, vv = (P - p0) @ a, P[:, 1]
        u0, u1 = uu.min() - ex, uu.max() + ex
        v0, v1 = vv.min() - bot, vv.max() + top
        q0 = p0 + n * off
        dn = D @ n
        t = np.where(np.abs(dn) > 1e-6, ((q0 - eye) @ n) / np.where(np.abs(dn) > 1e-6, dn, 1), -1)
        Hh = eye + D * t[..., None]
        hu, hv = (Hh - p0) @ a, Hh[..., 1]
        inside = (t > 0) & (hu >= u0) & (hu <= u1) & (hv >= v0) & (hv <= v1)
        cur = inside & (rng >= t - 0.03)
        if cur.sum() == 0:
            continue
        # the light: the painted wall round the curtain (masked blur, the window and its frame left out)
        ys, xs = np.nonzero(cur)
        y0, y1 = max(ys.min() - 120, 0), min(ys.max() + 120, H)
        x0, x1 = xs.min() - 120, xs.max() + 120
        cols = np.arange(x0, x1) % W
        sub = A[y0:y1][:, cols]
        keep = ~(nd.binary_dilation(inside[y0:y1][:, cols] | glass_all[y0:y1][:, cols], iterations=6))
        L = lum(sub)
        sig = max(8.0, 0.25 * (ys.max() - ys.min()))
        num = nd.gaussian_filter(np.where(keep, L, 0), sig)
        den = nd.gaussian_filter(keep.astype(np.float32), sig)
        lit = num / np.maximum(den, 1e-3)
        lit = np.where(den > 0.02, lit, np.median(L[keep]) if keep.any() else 100.0)
        f = cloth(hu[y0:y1][:, cols], hv[y0:y1][:, cols], u0, u1, v0, v1, seed=mid % 7)
        c = np.array(CLOTH[cl], np.float32)
        rgb = lit[..., None] * f[..., None] * c
        m = cur[y0:y1][:, cols]
        blk = col[y0:y1][:, cols]
        blk[m] = rgb[m]
        col[y0:y1, cols] = blk
        al = alpha[y0:y1][:, cols]
        al[m] = 1.0
        alpha[y0:y1, cols] = al
        yaw = float((np.median(xs) / W - 0.5) * 360.0) % 360.0
        wins.append({"mesh": mid, "cloth": cl, "yaw": yaw, "px": int(cur.sum())})
        print(f"  {vp} window {mid} ({cl}): yaw {yaw:.0f}, {cur.sum()} px, {u1 - u0:.2f} × {v1 - v0:.2f} m")
    al = nd.gaussian_filter(alpha, 0.6)
    return A, col, np.clip(al * 1.15, 0, 1) * (alpha > 0) + al * (alpha == 0), wins


def to_view(eq: np.ndarray, yaw, pitch, tx, ty, w, h):
    """Equirect → the layer picture of a cam frame (PanoMath.cam_frame, rect [0, 0, 1, 1]), bilinear."""
    import cv2
    y, p = math.radians(yaw), math.radians(pitch)
    f = np.array([math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p)])
    r = np.cross(f, [0, 1.0, 0]); r /= np.linalg.norm(r); up = np.cross(r, f)
    U, V = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
    X, Y = (2 * U - 1) * tx, (1 - 2 * V) * ty
    d = f[None, None] + X[..., None] * r + Y[..., None] * up
    yy = np.degrees(np.arctan2(d[..., 0], -d[..., 2]))
    pp = np.degrees(np.arctan2(d[..., 1], np.hypot(d[..., 0], d[..., 2])))
    mx = (((0.5 + yy / 360) % 1) * W - 0.5).astype(np.float32)
    my = ((0.5 - pp / 180) * H - 0.5).astype(np.float32)
    return cv2.remap(eq, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)


def main():
    vp, out = sys.argv[1], Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    A, col, al, wins = render(vp)
    lid = "eve_" + vp[3:].lower().replace("-", "_")
    # group windows by yaw into pictures
    groups: list[list[dict]] = []
    for w_ in sorted(wins, key=lambda x: x["yaw"]):
        if groups and abs((w_["yaw"] - groups[-1][-1]["yaw"] + 180) % 360 - 180) < GROUP_DEG:
            groups[-1].append(w_)
        else:
            groups.append([w_])
    if len(groups) > 1 and abs((groups[0][0]["yaw"] - groups[-1][-1]["yaw"] + 180) % 360 - 180) < GROUP_DEG:
        groups[0] = groups.pop() + groups[0]
    lab, _ = nd.label(al > 0.01)
    shown = []
    premul = np.dstack([col * al[..., None], al]).astype(np.float32)
    for gi, grp in enumerate(groups):
        # the pixels of this group: alpha within GROUP_DEG/2 of its windows' yaws
        xs = np.arange(W)
        yawx = ((xs + 0.5) / W - 0.5) * 360.0 % 360.0
        near = np.zeros(W, bool)
        for w_ in grp:
            near |= np.abs((yawx - w_["yaw"] + 180) % 360 - 180) < GROUP_DEG * 0.75
        m = (al > 0.01) & near[None, :]
        ys, xs_ = np.nonzero(m)
        xr = np.unwrap(((xs_ + 0.5) / W - 0.5) * 2 * math.pi)
        ymid = float(np.degrees((xr.min() + xr.max()) / 2)) % 360.0
        pt = (0.5 - (ys.min() - 2) / H) * 180.0
        pb = (0.5 - (ys.max() + 3) / H) * 180.0
        pmid = 0.5 * (pt + pb)
        half_w = math.degrees((xr.max() - xr.min()) / 2) + 0.6
        half_h = 0.5 * (pt - pb) + 0.6
        # tangent half-extents of a frame centred there that holds the whole group (checked on the pixels)
        tx = math.tan(math.radians(half_w)) * 1.04
        ty = math.tan(math.radians(half_h)) * 1.04 / max(math.cos(math.radians(abs(pmid))), 0.5)
        fpx = W / (2 * math.pi) * RES
        w, h = int(math.ceil(2 * tx * fpx)), int(math.ceil(2 * ty * fpx))
        img = f"{lid}{'' if len(groups) == 1 else 'abcdef'[gi]}_at_{vp}"
        sub = np.where(near[None, :, None], premul, 0)
        v = to_view(sub, ymid, pmid, tx, ty, w, h)
        a = np.clip(v[..., 3], 0, 1)
        rgb = np.where(a[..., None] > 1e-3, v[..., :3] / np.maximum(a[..., None], 1e-3), 0)
        # the frame must hold all of it: no alpha on the border rows / columns
        edge = max(a[0].max(), a[-1].max(), a[:, 0].max(), a[:, -1].max())
        if edge > 0.02:
            print(f"  WARNING {img}: the curtain touches the frame edge ({edge:.2f})")
        rgba = np.dstack([np.clip(rgb, 0, 255), a * 255]).round().astype(np.uint8)
        Image.fromarray(rgba, "RGBA").save(out / f"{img}.png", optimize=True)
        ymid, pmid, tx, ty = float(ymid), float(pmid), float(tx), float(ty)
        cam = {"pitch": round(pmid, 2), "rect": [0.0, 0.0, 1.0, 1.0], "tx": round(tx, 6), "ty": round(ty, 6),
               "yaw": round(ymid, 2)}
        shown.append({"cam": cam, "height_deg": round(2 * math.degrees(math.atan(ty)), 2), "image": img,
                      "pitch": cam["pitch"], "px": [w, h], "vp": vp,
                      "width_deg": round(2 * math.degrees(math.atan(tx)), 2), "yaw": cam["yaw"]})
        print(f"  {img}: {w}×{h} px, yaw {ymid:.1f} pitch {pmid:.1f}, windows {[x['mesh'] for x in grp]}")
    (out / f"{lid}.yaml").write_text(yaml.safe_dump({lid: {"shown_in": shown}}, sort_keys=True, allow_unicode=True))
    if "--preview" in sys.argv:
        comp = A * (1 - al[..., None]) + col * al[..., None]
        Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8)).save(out / f"{lid}_eq.jpg", quality=90)


if __name__ == "__main__":
    main()
