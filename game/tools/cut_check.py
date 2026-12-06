#!/usr/bin/env python3
"""«Срез по вертикали»: a long straight vertical border in the painting where the blockout has trees or sky
(owner, APK v7, ALLEY-1: tree crowns cut by straight vertical lines — the borders of pasted strips; round table
2026-12-06 zone 2, decision 7).

Where the blockout pass (tools/pano_geom.py) has sky or a tree crown, nothing in the world ends on a long straight
vertical line. Two kinds of evidence:
  crown edge — the border plain sky → texture (plain = mean |∇L| over 5×5 below smooth_max) is joined along straight
     lines (vertical or tilted up to tilt_max_deg: looking up, a screen-vertical leans) within ± tol_px, fill_min of
     the rows over min_len_deg, the hits within resid_max_px of the line;
  sky step — a colour step at one column across plain sky on both sides, averaged over sky_seg_deg of rows (sky
     changes smoothly; a pasted strip's own sky does not match its neighbour's): sky_step_min over sky_min_len_deg.
The same line seen from several views is one place; a crown edge is a cut when, by the median over its views:
  open sky beyond it (plain_min over beyond_deg), texture before it (texture_min), not a band (a parallel border of
  the other kind within band_max_deg: a trunk, a pole), no bark grain along it (grain_max), and SOFT (soft_max: fine
  detail / coarse contrast on the crown side — a pasted, stretched strip is softer than the painted crowns; a
  natural ragged crown keeps its grain). Mesh edges of the blockout (walls, roofs, trunks) are kept margin_deg away.
Calibrated on ALLEY-1 v7 (the owner's two places) and r24 (the three places QA r9 confirmed, the five ragged edges
rejected) — game/data/qa/pano_qa.yaml, section cut.

Two looks at every panorama: the equirect itself and the player's views (tools/pano_view.py: Pannini d 0.8, vfov
75°, 2340×1080, yaw every frame_step_deg, pitch frame_pitch_deg: looking up at the crowns, as the owner did) — a
line straight on the screen is caught even where it bends in the equirect. A cut seen in several is listed once.

  python3 game/tools/cut_check.py [--zone zone1] [--pano-dir DIR] [--only VP,…] [--sheet out.jpg] [--no-frames]
Thresholds: game/data/qa/pano_qa.yaml (section cut). accepted: {what: cut, where: VP, yaw: …} explains one place.
Exit code: 0 — годно, 1 — cuts listed («не годно»), 2 — setup error.
Libraries: numpy, scipy, Pillow, PyYAML — commercial use allowed.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import obj_match as om  # noqa: E402
import pano_geom as pg  # noqa: E402
import pano_view as pv  # noqa: E402

DEFAULTS = {
    "width": 4096,            # analysis width of the equirect (11.4 px per degree)
    "smooth_max": 1.5,        # mean |∇L| (5×5) of a plain pixel
    "tilt_max_deg": 8.0,
    "tilt_step_deg": 1.0,
    "tol_px": 2,              # a hit within ± tol_px of the line
    "gap_deg": 1.0,           # rows missing inside a line
    "min_len_deg": 6.0,
    "fill_min": 0.8,
    "resid_max_px": 1.5,
    "side_deg": 1.0,
    "beyond_deg": 1.5,        # open sky this far beyond the line
    "plain_min": 0.95,
    "texture_min": 0.5,
    "band_max_deg": 4.0,
    "band_fill": 0.4,
    "grain_max": 1.6,
    "soft_max": 0.66,
    "margin_deg": 2.5,        # away from every blockout mesh that is not sky / crown
    "pitch_max": 70.0,
    "sky_steps": True,
    "sky_win_px": 3,          # at half size of the frame
    "sky_seg_deg": 4.0,
    "sky_step_min": 2.5,
    "sky_min_len_deg": 8.0,
    "equirect": True,
    "frames": True,
    "frame_step_deg": 15.0,
    "frame_pitch_deg": [0.0, 25.0],
    "frame_scale": 0.75,
    "merge_deg": 2.5,
}


def config(cfg: dict) -> dict:
    c = dict(DEFAULTS)
    c.update(cfg.get("cut") or {})
    return c


def allowed_mask(G: pg.Geo, margin_deg: float, width: int) -> np.ndarray:
    """Sky or tree crown in the blockout, margin_deg away from everything else (at the analysis width)."""
    ok = G.sky | G.is_crown()
    k = width // G.width
    if k > 1:
        ok = np.repeat(np.repeat(ok, k, 0), k, 1)
    ppd = width / 360.0
    it = max(1, int(round(margin_deg * ppd)))
    pad = it + 2
    bad = ~ok
    bp = np.concatenate([bad[:, -pad:], bad, bad[:, :pad]], 1)
    near = ndimage.binary_dilation(bp, iterations=it)[:, pad:-pad]
    return ~near


def _side_means(A: np.ndarray, w: int, wrap: bool):
    """Mean of A over the w columns right of every column border x (x … x+w−1) and left of it (x−w … x−1)."""
    W = A.shape[1]
    pad = ((0, 0), (w, w)) + ((0, 0),) * (A.ndim - 2)
    Ap = np.pad(A, pad, mode="wrap" if wrap else "edge")
    cs = np.cumsum(Ap, axis=1, dtype=np.float64)
    cs = np.concatenate([np.zeros_like(cs[:, :1]), cs], axis=1)
    xs = np.arange(W) + w
    return (cs[:, xs + w] - cs[:, xs]) / w, (cs[:, xs] - cs[:, xs - w]) / w


def plain_map(img: np.ndarray, c: dict):
    """Smooth parts of the painting (sky): mean |∇L| over 5×5 below smooth_max, specks removed; and |∂L/∂x|,
    |∂L/∂y| (the grain of the texture: bark runs along the trunk, a crown has no direction)."""
    L = pg.srgb_to_lab(img)[..., 0]
    gx = np.abs(np.diff(L, axis=1, append=L[:, -1:]))
    gy = np.abs(np.diff(L, axis=0, append=L[-1:]))
    T = ndimage.uniform_filter(gx + gy, 5)
    pl = T < float(c["smooth_max"])
    return ndimage.binary_opening(pl, np.ones((3, 3), bool)), gx.astype(np.float32), gy.astype(np.float32), L


def softness_maps(L: np.ndarray):
    """Fine detail (|L − blur σ 1|) and coarse contrast (|blur σ 1.5 − blur σ 5|): a pasted, upscaled strip is soft —
    little fine detail for its contrast — where a painted crown keeps its grain."""
    fine = np.abs(L - ndimage.gaussian_filter(L, 1.0))
    coarse = np.abs(ndimage.gaussian_filter(L, 1.5) - ndimage.gaussian_filter(L, 5.0))
    return fine.astype(np.float32), coarse.astype(np.float32)


def borders(pl: np.ndarray, wrap: bool):
    """(sky on the left: plain → texture, sky on the right: texture → plain) at the column of the texture pixel."""
    left = np.roll(pl, 1, 1)
    right = np.roll(pl, -1, 1)
    a = left & ~pl
    b = right & ~pl
    if not wrap:
        a[:, 0] = False
        b[:, -1] = False
    return a, b


def _shear_cols(H: int, W: int, t: float, wrap: bool, yc: float | None = None):
    yc = H / 2.0 if yc is None else yc
    sh = np.round((np.arange(H) - yc) * math.tan(math.radians(t))).astype(int)
    cols = np.arange(W)[None, :] + sh[:, None]
    return cols % W if wrap else np.clip(cols, 0, W - 1)


def find_lines(E: np.ndarray, ppd_v: float, c: dict, wrap: bool) -> list[dict]:
    """Straight near-vertical lines through the border pixels E.
    Returns [{x0, x1 (columns at y0, y1), y0, y1, fill, resid, tilt}] in image pixels."""
    rows = np.nonzero(E.any(1))[0]
    if not len(rows):
        return []
    if rows[0] > 0 or rows[-1] < E.shape[0] - 1:
        # only the rows with borders (the shear is about the middle row of the whole image: keep it)
        return find_lines_rows(E, int(rows[0]), int(rows[-1]) + 1, ppd_v, c, wrap)
    return find_lines_rows(E, 0, E.shape[0], ppd_v, c, wrap)


def find_lines_rows(E: np.ndarray, r0: int, r1: int, ppd_v: float, c: dict, wrap: bool) -> list[dict]:
    """find_lines on the rows r0 … r1 of E (coordinates stay those of the whole image)."""
    Hfull, W = E.shape
    E = E[r0:r1]
    H = E.shape[0]
    yc = Hfull / 2.0 - r0               # the shear centre in the sub-image
    min_len = int(round(float(c["min_len_deg"]) * ppd_v))
    gap = max(1, int(round(float(c["gap_deg"]) * ppd_v)))
    tol = int(c["tol_px"])
    tmax = float(c["tilt_max_deg"])
    Ei = E.astype(np.uint8)
    found = []
    for t in np.arange(-tmax, tmax + 1e-6, float(c["tilt_step_deg"])):
        cols = _shear_cols(H, W, t, wrap, yc)
        Es = np.take_along_axis(Ei, cols, axis=1)
        if not wrap:
            sh_ok = (np.arange(W)[None, :] + np.round((np.arange(H) - yc) * math.tan(math.radians(t))).astype(int)[:, None])
            Es = Es * ((sh_ok >= 0) & (sh_ok < W))
        Ed = ndimage.maximum_filter1d(Es, 2 * tol + 1, axis=1, mode="wrap" if wrap else "constant").astype(bool)
        Ec = ndimage.binary_closing(Ed, structure=np.ones((gap + 1, 1), bool))
        Ec |= Ed
        d = np.diff(np.concatenate([np.zeros((1, W), np.int8), Ec.astype(np.int8), np.zeros((1, W), np.int8)]), axis=0)
        st = np.argwhere(d == 1)
        en = np.argwhere(d == -1)
        if not len(st):
            continue
        st = st[np.lexsort((st[:, 0], st[:, 1]))]
        en = en[np.lexsort((en[:, 0], en[:, 1]))]
        keep = (en[:, 0] - st[:, 0]) >= min_len
        tt = math.tan(math.radians(t))
        for (y0, x), (y1, _x) in zip(st[keep], en[keep]):
            fill = float(Ed[y0:y1, x].mean())
            if fill < float(c["fill_min"]):
                continue
            found.append((int(y1 - y0) * fill, float(t), int(x), int(y0), int(y1), fill, tt))
    found.sort(key=lambda f: -f[0])
    out: list[dict] = []
    for _n, t, x, y0, y1, fill, tt in found:
        xa = x + (y0 - yc) * tt
        xb = x + (y1 - yc) * tt
        dup = False
        for o in out:
            if min(y1, o["y1"]) - max(y0, o["y0"]) > 0.3 * min(y1 - y0, o["y1"] - o["y0"]):
                dx = abs((xa + xb) / 2.0 - (o["x0"] + o["x1"]) / 2.0)
                if wrap:
                    dx = min(dx, W - dx)
                if dx < 2 * tol + 3 + abs(xa - xb) / 2 + abs(o["x0"] - o["x1"]) / 2:
                    dup = True
                    break
        if dup:
            continue
        # straightness: the nearest border pixel of every row against the line
        ys = np.arange(y0, y1)
        xl = x + (ys - yc) * tt
        offs = np.arange(-tol, tol + 1)
        idx = np.round(xl).astype(int)[:, None] + offs[None, :]
        idx = idx % W if wrap else np.clip(idx, 0, W - 1)
        hit = E[ys[:, None], idx]
        has = hit.any(1)
        if has.sum() < 3:
            continue
        dist = np.where(hit, np.abs(offs[None, :]).astype(float), 99.0)
        pos = offs[np.argmin(dist, 1)][has].astype(float) + (np.round(xl) - xl)[has]
        resid = float(np.sqrt(np.mean((pos - pos.mean()) ** 2)))
        out.append({"x0": float(xa), "x1": float(xb), "y0": int(y0), "y1": int(y1), "fill": fill, "resid": resid,
                    "tilt": float(t)})
    return [dict(o, y0=o["y0"] + r0, y1=o["y1"] + r0) for o in out if o["resid"] <= float(c["resid_max_px"])]


def _side_frac(M: np.ndarray, ln: dict, off0: int, off1: int, wrap: bool) -> float:
    """Mean of M over the columns line+off0 … line+off1 along the rows of the line."""
    H, W = M.shape
    ys = np.arange(ln["y0"], ln["y1"])
    xs = ln["x0"] + (ys - ln["y0"]) * (ln["x1"] - ln["x0"]) / max(1, ln["y1"] - ln["y0"])
    lo, hi = min(off0, off1), max(off0, off1)
    idx = np.round(xs).astype(int)[:, None] + np.arange(lo, hi + 1)[None, :]
    if wrap:
        idx %= W
    else:
        inside = (idx >= 0) & (idx < W)
        idx = np.clip(idx, 0, W - 1)
        return float(M[ys[:, None], idx][inside].mean()) if inside.any() else 0.0
    return float(M[ys[:, None], idx].mean())


def check_lines(pm, ok: np.ndarray, ppd: float, c: dict, wrap: bool) -> list[dict]:
    """Candidate lines of one image (equirect or frame) with their measures; plain_map pm, allowed area ok, pixels
    per degree ppd. The verdict is taken per place over all the views (judge)."""
    pl, gx, gy, L = pm
    a, b = borders(pl, wrap)
    a &= ok
    b &= ok
    side = max(3, int(round(float(c["side_deg"]) * ppd)))
    beyond = max(side, int(round(float(c["beyond_deg"]) * ppd)))
    band = int(round(float(c["band_max_deg"]) * ppd))
    lines = {"L": find_lines(a, ppd, c, wrap), "R": find_lines(b, ppd, c, wrap)}
    if not lines["L"] and not lines["R"]:
        return []
    fine, coarse = softness_maps(L)
    out = []
    other = {"L": b, "R": a}
    for kind, lns in lines.items():
        sgn = -1 if kind == "L" else 1             # the plain side: left of an «L» line, right of an «R» line
        for ln in lns:
            ln["kind"] = "sky left" if kind == "L" else "sky right"
            ln["plain"] = _side_frac(pl, ln, sgn * 3, sgn * beyond, wrap)
            ln["texture"] = 1.0 - _side_frac(pl, ln, -sgn * 0, -sgn * side, wrap)
            # a band: the other kind of border, parallel, on the texture side within band_max_deg
            ln["band"] = 0.0
            o = other[kind]
            for off in range(3, band + 1):
                ln["band"] = max(ln["band"], _side_frac(o, ln, -sgn * (off - 1), -sgn * (off + 1), wrap))
            # the grain on the texture side: bark (a trunk, a pole) has its strokes along the line
            gxs = _side_frac(gx, ln, -sgn * 2, -sgn * side, wrap)
            gys = _side_frac(gy, ln, -sgn * 2, -sgn * side, wrap)
            ln["grain"] = gxs / max(gys, 1e-3)
            fi = _side_frac(fine, ln, -sgn * 3, -sgn * side, wrap)
            co = _side_frac(coarse, ln, -sgn * 3, -sgn * side, wrap)
            ln["soft"] = fi / max(co, 1e-3)
            out.append(ln)
    return out


def sky_steps(img: np.ndarray, pl: np.ndarray, ok: np.ndarray, ppd: float, c: dict) -> list[dict]:
    """Straight vertical tone steps across plain sky (the border of a pasted strip where it runs through open sky:
    v7 ALLEY-1 at 149°): the signed colour step between win_px columns on each side, both sides plain, averaged over
    sky_seg_deg of rows — real sky changes smoothly, a strip border steps at one column row after row."""
    Lb = pg.srgb_to_lab(img).astype(np.float32)
    H, W = pl.shape
    w = int(c["sky_win_px"])
    seg = max(3, int(round(float(c["sky_seg_deg"]) * ppd)))
    min_len = float(c["sky_min_len_deg"]) * ppd
    thr = float(c["sky_step_min"])
    P = (pl & ok).astype(np.float32)
    found = []
    tmax = float(c["tilt_max_deg"])
    for t in np.arange(-tmax, tmax + 1e-6, float(c["tilt_step_deg"])):
        cols = _shear_cols(H, W, t, False)
        Ps = np.take_along_axis(P, cols, 1)
        Ls = np.take_along_axis(Lb, cols[..., None], 1)
        r, l = _side_means(Ls, w, False)
        pr, plf = _side_means(Ps, w, False)
        both = (pr > 0.99) & (plf > 0.99)
        D = np.where(both[..., None], r - l, 0.0)
        num = ndimage.uniform_filter1d(D, seg, axis=0, mode="constant")
        den = ndimage.uniform_filter1d(both.astype(np.float32), seg, axis=0, mode="constant")
        M = np.linalg.norm(num, axis=-1) / np.maximum(den, 1e-3)
        M[den < 0.7] = 0.0
        far = np.maximum(np.roll(M, 3 * w, 1), np.roll(M, -3 * w, 1))
        hit = (M >= thr) & (M >= ndimage.maximum_filter1d(M, 2 * w + 1, axis=1) - 1e-6) & (far < 0.5 * M)
        hit = ndimage.maximum_filter1d(hit.astype(np.uint8), 3, axis=1).astype(bool)
        lab_, _n = ndimage.label(hit, structure=[[0, 1, 0], [0, 1, 0], [0, 1, 0]])
        tt = math.tan(math.radians(t))
        for sl in ndimage.find_objects(lab_):
            if sl is None:
                continue
            n = sl[0].stop - sl[0].start + seg
            if n < min_len:
                continue
            x = (sl[1].start + sl[1].stop) // 2
            y0 = max(0, sl[0].start - seg // 2)
            y1 = min(H, sl[0].stop + seg // 2)
            found.append({"x0": x + (y0 - H / 2.0) * tt, "x1": x + (y1 - H / 2.0) * tt, "y0": int(y0), "y1": int(y1),
                          "tilt": float(t), "step": float(np.median(M[sl[0], x])), "kind": "sky step"})
    found.sort(key=lambda f: -(f["y1"] - f["y0"]) * f["step"])
    out: list[dict] = []
    for f in found:
        if any(min(f["y1"], o["y1"]) - max(f["y0"], o["y0"]) > 0 and
               abs((f["x0"] + f["x1"]) / 2 - (o["x0"] + o["x1"]) / 2) < 3 * w + abs(f["x0"] - f["x1"]) / 2 + 4
               for o in out):
            continue
        out.append(f)
    return out


def cuts_equirect(P: np.ndarray, G: pg.Geo, c: dict) -> list[dict]:
    H, W = P.shape[:2]
    ok = allowed_mask(G, float(c["margin_deg"]), W)
    pitch = 90.0 - (np.arange(H) + 0.5) / H * 180.0
    ok[np.abs(pitch) > float(c["pitch_max"])] = False
    out = []
    for ln in check_lines(plain_map(P, c), ok, W / 360.0, c, wrap=True):
        yaw, _ = pg.pix_to_angles((ln["x0"] + ln["x1"]) / 2.0, 0, W)
        _, p0 = pg.pix_to_angles(0, ln["y0"], W)
        _, p1 = pg.pix_to_angles(0, ln["y1"], W)
        out.append(dict(ln, yaw=float(yaw), pitch_top=float(p0), pitch_bot=float(p1), len_deg=float(p0 - p1),
                        view="развёртка"))
    return out


def _yaw_pitch(d: np.ndarray):
    return math.degrees(math.atan2(d[0], -d[2])) % 360.0, math.degrees(math.asin(max(-1.0, min(1.0, float(d[1])))))


def cuts_frames(P: np.ndarray, G: pg.Geo, c: dict) -> list[dict]:
    """The same in the player's views (pano_view.py)."""
    W = P.shape[1]
    ok = allowed_mask(G, float(c["margin_deg"]), W)
    sc = float(c["frame_scale"])
    mode = pv.mode_of(G.vp)                      # the viewpoint's projection, as in the game (decision 52)
    out = []
    for fp in c["frame_pitch_deg"]:
        for yaw in pv.frames(float(c["frame_step_deg"])):
            d = pv.view_dirs(yaw, float(fp), scale=sc, mode=mode)
            okf = pv.sample(ok, d, nearest=True)
            if not okf.any():
                continue
            Hh, Ww = okf.shape
            okf[:, : Ww // 6] = False             # the middle 2/3 (the frames overlap every 15°)
            okf[:, Ww - Ww // 6:] = False
            el = np.degrees(np.arcsin(np.clip(d[..., 1], -1, 1)))
            okf &= np.abs(el) <= float(c["pitch_max"])
            img = pv.sample(P, d)
            ppd = Hh / pv.VFOV
            pm = plain_map(img, c)
            lines = check_lines(pm, okf, ppd, c, wrap=False)
            if c.get("sky_steps", True):
                # at half size: a strip border in the sky is a long soft step, the full size only costs time
                h2, w2 = (Hh // 2) * 2, (Ww // 2) * 2
                img2 = img[:h2, :w2].reshape(h2 // 2, 2, w2 // 2, 2, 3).mean((1, 3))
                pl2 = pm[0][:h2:2, :w2:2] & pm[0][1:h2:2, 1:w2:2]
                ok2 = okf[:h2:2, :w2:2] & okf[1:h2:2, 1:w2:2]
                for ln in sky_steps(img2, pl2, ok2, ppd / 2.0, c):
                    lines.append(dict(ln, x0=ln["x0"] * 2, x1=ln["x1"] * 2, y0=ln["y0"] * 2, y1=min(Hh, ln["y1"] * 2)))
            for ln in lines:
                yt, pt = _yaw_pitch(d[min(ln["y0"], Hh - 1), int(np.clip(round(ln["x0"]), 0, Ww - 1))])
                yb, pb = _yaw_pitch(d[min(ln["y1"] - 1, Hh - 1), int(np.clip(round(ln["x1"]), 0, Ww - 1))])
                ym = (yt + (((yb - yt) + 180) % 360 - 180) / 2.0) % 360
                out.append(dict(ln, yaw=float(ym), pitch_top=pt, pitch_bot=pb, len_deg=float(pt - pb),
                                view=f"кадр yaw {yaw:.0f} pitch {fp:+.0f}", cam=(yaw, float(fp))))
    return out


def merge(cuts: list[dict], merge_deg: float) -> list[dict]:
    """One place per line: the equirect and the frames that see the same line (same kind, yaw ± merge_deg, rows
    overlapping); members keeps every view's measures."""
    out: list[dict] = []
    for k in sorted(cuts, key=lambda k: -k["len_deg"]):
        for o in out:
            if o["kind"] != k["kind"]:
                continue
            dy = abs(((k["yaw"] - o["yaw"]) + 180) % 360 - 180)
            ov = min(k["pitch_top"], o["pitch_top"]) - max(k["pitch_bot"], o["pitch_bot"])
            if dy <= merge_deg and ov > -1.0:
                o["views"].append(k["view"])
                o["members"].append(k)
                o["pitch_top"] = max(o["pitch_top"], k["pitch_top"])
                o["pitch_bot"] = min(o["pitch_bot"], k["pitch_bot"])
                o["len_deg"] = o["pitch_top"] - o["pitch_bot"]
                break
        else:
            out.append(dict(k, views=[k["view"]], members=[k]))
    return out


def judge(place: dict, c: dict) -> bool:
    """A place is a cut by the medians over its views (one view can be fooled by its neighbours in the frame).
    Crown edge («sky left/right»): open sky beyond, texture before, not a band (trunk), no bark grain, and soft —
    the pasted strip has less fine detail for its contrast than the painted crowns around (soft_max).
    Sky step: the colour step itself (sky_step_min) over sky_min_len_deg."""
    ms = place["members"]
    med = lambda key: float(np.median([m[key] for m in ms]))
    if place["kind"] == "sky step":
        place["step"] = med("step")
        return True
    for key in ("plain", "texture", "band", "grain", "soft", "fill", "resid"):
        place[key] = med(key)
    return (place["plain"] >= float(c["plain_min"]) and place["texture"] >= float(c["texture_min"])
            and place["band"] < float(c["band_fill"]) and place["grain"] <= float(c["grain_max"])
            and place["soft"] <= float(c["soft_max"]))


def find_cuts(P: np.ndarray, G: pg.Geo, c: dict) -> list[dict]:
    cuts = cuts_equirect(P, G, c) if c.get("equirect", True) else []
    if c.get("frames", True):
        cuts += cuts_frames(P, G, c)
    places = merge(cuts, float(c["merge_deg"]))
    for p in places:
        p["cut"] = judge(p, c)
    return places


def _accepted_at(zone: dict, vp: str, yaw: float) -> bool:
    for a in zone.get("accepted") or []:
        if a.get("what") == "cut" and a.get("where") == vp:
            if "yaw" not in a:
                return True
            if abs(((float(a["yaw"]) - yaw) + 180) % 360 - 180) <= float(a.get("tol", 3.0)):
                return True
    return False


def run(zone_name: str, cfg: dict, pano_dir: Path | None = None, only: list | None = None,
        frames: bool | None = None) -> dict:
    zone = cfg["zones"][zone_name]
    c = config(cfg)
    if frames is not None:
        c["frames"] = frames
    pano_dir = Path(pano_dir) if pano_dir else pg.GAME / "assets" / "pano"
    pano_of = pg.viewpoints()
    res = {"cuts": [], "fail": [], "_P": {}}
    if not zone.get("cut", True):
        return res
    for v in zone["viewpoints"]:
        if only and v not in only:
            continue
        f = pano_dir / f"{pano_of[v]}.jpg"
        if not f.exists():
            continue
        G = pg.load(v)
        P = pg.load_pano(f, int(c["width"]))
        res["_P"][v] = P
        for k in find_cuts(P, G, c):
            k["vp"] = v
            if not k["cut"]:
                res.setdefault("rejected", []).append(k)
                continue
            k["bad"] = not _accepted_at(zone, v, k["yaw"])
            res["cuts"].append(k)
            if k["bad"]:
                res["fail"].append(f"{v}: straight vertical cut through trees / sky at yaw {k['yaw']:.0f}°, "
                                   f"pitch {k['pitch_bot']:+.0f}…{k['pitch_top']:+.0f}° ({k['len_deg']:.0f}°)")
    return res


def report_lines(res: dict) -> list[str]:
    out = []
    for k in res["cuts"]:
        head = (f"  {'BAD ' if k['bad'] else 'expl'} {k['vp']:11s} yaw {k['yaw']:5.1f}° pitch {k['pitch_bot']:+5.1f}"
                f"…{k['pitch_top']:+5.1f}° длина {k['len_deg']:4.1f}° ({k['kind']})")
        if k["kind"] == "sky step":
            tail = f"скачок тона в небе {k['step']:.1f}"
        else:
            tail = (f"мягкость {k['soft']:.2f}, небо за линией {k['plain'] * 100:.0f}%, полоса {k['band']:.2f}, "
                    f"волокно {k['grain']:.2f}")
        out.append(f"{head}, {tail}; видов: {len(k['views'])} ({k['views'][0]}{', …' if len(k['views']) > 1 else ''})")
    return out


def sheet(res: dict, out: Path, only_bad: bool = True, limit: int = 30) -> int:
    """Every cut as the player sees it: the Pannini view turned to the cut (its middle at the screen centre), a crop
    of 30° × 30°, red ticks on both sides of the line's ends (the line itself is left clean)."""
    cells = []
    for k in res["cuts"]:
        if only_bad and not k["bad"]:
            continue
        P = res["_P"][k["vp"]]
        pm = (k["pitch_top"] + k["pitch_bot"]) / 2.0
        cam_p = float(k.get("cam", (0.0, 0.0))[1]) if k.get("cam") else 0.0
        mode = pv.mode_of(k["vp"])
        d = pv.view_dirs(k["yaw"], cam_p, scale=0.5, mode=mode)
        img = pv.sample(P, d)
        Hh, Ww = img.shape[:2]
        ppd = Hh / pv.VFOV
        dt = pv.dir_from(np.array([k["yaw"]]), np.array([k["pitch_top"]]))
        db = pv.dir_from(np.array([k["yaw"]]), np.array([k["pitch_bot"]]))
        xt, yt = pv.dir_to_screen(dt, k["yaw"], cam_p, scale=0.5, mode=mode)
        xb, yb = pv.dir_to_screen(db, k["yaw"], cam_p, scale=0.5, mode=mode)
        cx, cy = Ww / 2.0, (float(yt[0]) + float(yb[0])) / 2.0 if np.isfinite(yt[0]) else Hh / 2.0
        half = int(15 * ppd)
        x0, x1 = int(max(0, cx - half)), int(min(Ww, cx + half))
        y0, y1 = int(max(0, cy - half)), int(min(Hh, cy + half))
        im = np.clip(img, 0, 255).astype(np.uint8).copy()
        for (xx, yy) in ((xt[0], yt[0]), (xb[0], yb[0])):
            if np.isfinite(xx) and np.isfinite(yy):
                xi, yi = int(round(xx)), int(np.clip(round(yy), 1, Hh - 2))
                for side in (-1, 1):
                    xa, xb_ = sorted((xi + side * 6, xi + side * 18))
                    im[yi - 1:yi + 2, max(0, xa):min(Ww, xb_)] = (255, 0, 0)
        crop = Image.fromarray(im[y0:y1, x0:x1])
        crop.thumbnail((300, 300))
        cells.append((crop, f"{k['vp']} yaw {k['yaw']:.0f} pitch {k['pitch_bot']:+.0f}…{k['pitch_top']:+.0f}",
                      f"{k['len_deg']:.0f} deg, {k['kind']}, view pitch {cam_p:+.0f}", k["bad"]))
        if len(cells) >= limit:
            break
    return om.write_sheet(cells, out)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--zone", default="zone1")
    ap.add_argument("--pano-dir", default="")
    ap.add_argument("--config", default=str(om.CONFIG))
    ap.add_argument("--only", default="")
    ap.add_argument("--json", default="")
    ap.add_argument("--sheet", default="")
    ap.add_argument("--no-frames", action="store_true")
    ap.add_argument("--all", action="store_true", help="list the rejected lines too (calibration)")
    a = ap.parse_args()
    cfg = om.load_config(Path(a.config))
    try:
        zone = a.zone if a.zone.startswith("zone") else f"zone{a.zone}"
        res = run(zone, cfg, Path(a.pano_dir) if a.pano_dir else None, a.only.split(",") if a.only else None,
                  False if a.no_frames else None)
    except (FileNotFoundError, KeyError, RuntimeError) as e:
        print(f"cut_check: setup error: {e}")
        return 2
    print(f"== cut_check {a.zone}")
    for ln in report_lines(res):
        print(ln)
    if a.all:
        print("-- отброшено (не срез):")
        for ln in report_lines({"cuts": [dict(k, bad=False) for k in res.get("rejected", [])]}):
            print(ln)
    if a.sheet:
        sheet(res, Path(a.sheet))
    if a.json:
        Path(a.json).write_text(json.dumps([{k: v for k, v in c.items()} for c in res["cuts"]],
                                           ensure_ascii=False, indent=1, default=float))
    print(f"\ncut_check: {'НЕ ГОДНО' if res['fail'] else 'годно'} — {len(res['fail'])} place(s)")
    return 1 if res["fail"] else 0


if __name__ == "__main__":
    sys.exit(main())
