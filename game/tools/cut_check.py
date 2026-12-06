#!/usr/bin/env python3
"""«Срез по вертикали»: a long straight vertical border in the painting where the blockout has trees or sky
(owner, APK v7, ALLEY-1: tree crowns cut by straight vertical lines — the borders of pasted strips; round table
2026-12-06 zone 2, decision 7).

Where the blockout pass (tools/pano_geom.py) has sky or a tree crown, nothing in the world ends on a long straight
vertical line: a crown against the sky is ragged — its last twigs stand out at a different column on every row.
A pasted strip cuts the crown: the texture stops at the same column row after row, plain sky beyond.
  1. plain = the smooth parts of the painting (mean |∇L| below smooth_max over 5×5, cleaned): sky, mostly;
  2. on every row the borders plain → texture (sky on the left) and texture → plain (sky on the right);
  3. borders of one kind are joined along straight lines — vertical or tilted up to tilt_max_deg (looking up, a
     screen-vertical leans a little) — within ± tol_px; a line hit on fill_min of its rows over min_len_deg,
     its hits within resid_max_px of the line, is a candidate;
  4. not a cut when it is a band: a parallel border of the other kind within band_max_deg (a trunk, a pole, a
     chimney), or when the plain side is not open sky (plain_min of the side_deg beyond the line) or the other side
     is not texture (texture_min) — gaps between branches;
  5. kept margin_deg away from every blockout mesh that is not sky / crown: a wall corner is straight by right.
A cut across plain sky only (a tone step with no texture on either side) is the seam check's business.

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
    "plain_min": 0.85,
    "texture_min": 0.5,
    "band_max_deg": 4.0,
    "band_fill": 0.4,
    "grain_max": 1.6,
    "near_deg": 0.4,
    "edge_fill_min": 0.0,
    "margin_deg": 2.5,        # away from every blockout mesh that is not sky / crown
    "pitch_max": 70.0,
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
    return ndimage.binary_opening(pl, np.ones((3, 3), bool)), gx.astype(np.float32), gy.astype(np.float32)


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
    """The cuts of one image (equirect or frame): plain_map pm, allowed area ok, pixels per degree ppd."""
    pl, gx, gy = pm
    a, b = borders(pl, wrap)
    a &= ok
    b &= ok
    side = max(3, int(round(float(c["side_deg"]) * ppd)))
    band = int(round(float(c["band_max_deg"]) * ppd))
    out = []
    lines = {"L": find_lines(a, ppd, c, wrap), "R": find_lines(b, ppd, c, wrap)}
    other = {"L": b, "R": a}
    for kind, lns in lines.items():
        sgn = -1 if kind == "L" else 1             # the plain side: left of an «L» line, right of an «R» line
        for ln in lns:
            ln["kind"] = "sky left" if kind == "L" else "sky right"
            ln["plain"] = _side_frac(pl, ln, sgn * 1, sgn * side, wrap)
            ln["texture"] = 1.0 - _side_frac(pl, ln, -sgn * 0, -sgn * side, wrap)
            # right at the line: a cut crown is full to the edge, a natural one thins out into twig tips
            near = max(2, int(round(float(c["near_deg"]) * ppd)))
            ln["edge_fill"] = 1.0 - _side_frac(pl, ln, -sgn * 0, -sgn * near, wrap)
            # a band: the other kind of border, parallel, on the texture side within band_max_deg
            ln["band"] = 0.0
            o = other[kind]
            for off in range(3, band + 1):
                f = _side_frac(o, ln, -sgn * off, -sgn * off, wrap)
                f = max(f, _side_frac(o, ln, -sgn * (off - 1), -sgn * (off + 1), wrap))
                ln["band"] = max(ln["band"], f)
            # the grain on the texture side: bark (a trunk, a pole) has its strokes along the line
            gxs = _side_frac(gx, ln, -sgn * 2, -sgn * side, wrap)
            gys = _side_frac(gy, ln, -sgn * 2, -sgn * side, wrap)
            ln["grain"] = gxs / max(gys, 1e-3)
            ln["cut"] = (ln["plain"] >= float(c["plain_min"]) and ln["texture"] >= float(c["texture_min"])
                         and ln["band"] < float(c["band_fill"]) and ln["grain"] <= float(c["grain_max"])
                         and ln["edge_fill"] >= float(c["edge_fill_min"]))
            out.append(ln)
    return [o for o in out if o["cut"]]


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
    out = []
    for fp in c["frame_pitch_deg"]:
        for yaw in pv.frames(float(c["frame_step_deg"])):
            d = pv.view_dirs(yaw, float(fp), scale=sc)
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
            for ln in check_lines(plain_map(img, c), okf, ppd, c, wrap=False):
                yt, pt = _yaw_pitch(d[min(ln["y0"], Hh - 1), int(np.clip(round(ln["x0"]), 0, Ww - 1))])
                yb, pb = _yaw_pitch(d[min(ln["y1"] - 1, Hh - 1), int(np.clip(round(ln["x1"]), 0, Ww - 1))])
                ym = (yt + (((yb - yt) + 180) % 360 - 180) / 2.0) % 360
                out.append(dict(ln, yaw=float(ym), pitch_top=pt, pitch_bot=pb, len_deg=float(pt - pb),
                                view=f"кадр yaw {yaw:.0f} pitch {fp:+.0f}", cam=(yaw, float(fp))))
    return out


def merge(cuts: list[dict], merge_deg: float) -> list[dict]:
    """One place per cut: the equirect and the frames that see the same line (yaw ± merge_deg, rows overlapping)."""
    out: list[dict] = []
    for k in sorted(cuts, key=lambda k: -k["len_deg"]):
        for o in out:
            dy = abs(((k["yaw"] - o["yaw"]) + 180) % 360 - 180)
            ov = min(k["pitch_top"], o["pitch_top"]) - max(k["pitch_bot"], o["pitch_bot"])
            if dy <= merge_deg and ov > -1.0:
                o["views"].append(k["view"])
                o["pitch_top"] = max(o["pitch_top"], k["pitch_top"])
                o["pitch_bot"] = min(o["pitch_bot"], k["pitch_bot"])
                o["len_deg"] = o["pitch_top"] - o["pitch_bot"]
                break
        else:
            out.append(dict(k, views=[k["view"]]))
    return out


def find_cuts(P: np.ndarray, G: pg.Geo, c: dict) -> list[dict]:
    cuts = cuts_equirect(P, G, c)
    if c.get("frames", True):
        cuts += cuts_frames(P, G, c)
    return merge(cuts, float(c["merge_deg"]))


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
            k["bad"] = not _accepted_at(zone, v, k["yaw"])
            res["cuts"].append(k)
            if k["bad"]:
                res["fail"].append(f"{v}: straight vertical cut through trees / sky at yaw {k['yaw']:.0f}°, "
                                   f"pitch {k['pitch_bot']:+.0f}…{k['pitch_top']:+.0f}° ({k['len_deg']:.0f}°)")
    return res


def report_lines(res: dict) -> list[str]:
    out = []
    for k in res["cuts"]:
        out.append(f"  {'BAD ' if k['bad'] else 'expl'} {k['vp']:11s} yaw {k['yaw']:5.1f}° pitch {k['pitch_bot']:+5.1f}"
                   f"…{k['pitch_top']:+5.1f}° длина {k['len_deg']:4.1f}° ({k['kind']}), попаданий {k['fill'] * 100:.0f}%, "
                   f"отклонение {k['resid']:.1f} px, полоса {k['band']:.2f}, волокно {k['grain']:.2f}, у края {k['edge_fill']:.2f}; виды: {len(k['views'])}"
                   f" ({k['views'][0]}{', …' if len(k['views']) > 1 else ''})")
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
        d = pv.view_dirs(k["yaw"], cam_p, scale=0.5)
        img = pv.sample(P, d)
        Hh, Ww = img.shape[:2]
        ppd = Hh / pv.VFOV
        dt = pv.dir_from(np.array([k["yaw"]]), np.array([k["pitch_top"]]))
        db = pv.dir_from(np.array([k["yaw"]]), np.array([k["pitch_bot"]]))
        xt, yt = pv.dir_to_screen(dt, k["yaw"], cam_p, scale=0.5)
        xb, yb = pv.dir_to_screen(db, k["yaw"], cam_p, scale=0.5)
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
    a = ap.parse_args()
    cfg = om.load_config(Path(a.config))
    try:
        res = run(a.zone, cfg, Path(a.pano_dir) if a.pano_dir else None, a.only.split(",") if a.only else None,
                  False if a.no_frames else None)
    except (FileNotFoundError, KeyError, RuntimeError) as e:
        print(f"cut_check: setup error: {e}")
        return 2
    print(f"== cut_check {a.zone}")
    for ln in report_lines(res):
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
