#!/usr/bin/env python3
"""«Кривая архитектура»: an eave or a roof edge that is straight in the blockout but bent in the painting
(owner, APK v7, ALLEY-1: the «round» east wing — its cornice bent down at the end; round table 2026-12-06
zone 2, decision 7).

A straight edge of the world is not a straight line in the panorama (nor on the Pannini screen): looking up, a long
eave is an arch. So the painting is never judged by its own straightness — it is compared with the projection of the
blockout edge, which bends exactly as a straight edge should:
  1. for every building object of the zone (pano_qa.yaml objects with curve: true, default — those given by boxes),
     its top outline against the sky in the blockout pass (tools/pano_geom.py): the eaves, gables, ridges;
  2. the outline is cut into pieces that are straight in the world (a straight edge and the eye are in one plane:
     its directions lie on one great circle, within straight_tol_deg) and span at least min_span_deg;
  3. along every piece, column by column, the painted sky → building border is looked for within ± search_deg of
     the blockout row (the strongest step of colour between the rows above and below);
  4. the offset painted − blockout (rows) is fitted by a line (a painting may sit a little higher or tilted: that is
     obj_match's business) and by a parabola: the bow = the largest gap between the two over the piece. A bow over
     bow_max_deg (and over bow_rel of the piece's span) is listed: the painted edge bends where the world's does not.
Covered columns below cover_min (the edge hidden by trees, a dark roof against a dark sky) — the piece is not judged.

  python3 game/tools/curve_check.py [--zone zone1] [--pano-dir DIR] [--only VP,…] [--sheet out.jpg]
Thresholds: game/data/qa/pano_qa.yaml (section curve). accepted: {what: curve, where: VP, object: id} explains one.
Exit code: 0 — годно, 1 — bent edges listed («не годно»), 2 — setup error.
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

DEFAULTS = {
    "width": 4096,
    "min_span_deg": 6.0,      # a piece of edge shorter than this is not judged
    "straight_tol_deg": 0.15, # outline pixels within this of one great circle = one straight edge of the world
    "search_deg": 2.5,        # the painted border is looked for within ± this of the blockout row
    "win_px": 3,              # rows above / below a border
    "step_min": 8.0,          # ΔE of the border
    "cover_min": 0.6,
    "median_deg": 1.0,        # the offsets are smoothed over this (single-column misses)
    "bow_max_deg": 0.5,
    "max_dist_m": 60.0,       # farther edges are not judged (haze; the house from the road is 80–90 m away)
    "rise_search_deg": 8.0,   # how far above the blockout outline a painted roof is looked for
    "rise_pitch_max": 45.0,   # steeper edges (a tower top overhead): a degree is metres there — not compared
    "rise_spread_m": 1.0,     # the same object painted taller from one viewpoint than from another by more than this
    "bow_rel": 0.03,
    "pitch_max": 75.0,
}


def config(cfg: dict) -> dict:
    c = dict(DEFAULTS)
    c.update(cfg.get("curve") or {})
    return c


def skyline(mask: np.ndarray, sky: np.ndarray) -> np.ndarray:
    """Per column: the top row of the object where the pixel right above it is sky (−1 elsewhere)."""
    H, W = mask.shape
    top = np.full(W, -1, int)
    has = mask.any(0)
    first = np.argmax(mask, axis=0)
    ok = has & (first > 0)
    above = np.where(ok, first - 1, 0)
    ok &= sky[above, np.arange(W)]
    top[ok] = first[ok]
    return top


def _gc_resid(D: np.ndarray) -> np.ndarray:
    """Angular distance (degrees) of unit directions D from the great circle that fits them best. A straight edge of
    the world lies in one plane with the eye: its directions are on one great circle, whatever the projection."""
    u, s, vt = np.linalg.svd(D, full_matrices=False)
    n = vt[-1]
    return np.degrees(np.abs(np.arcsin(np.clip(D @ n, -1.0, 1.0))))


def straight_pieces(G: pg.Geo, top: np.ndarray, c: dict) -> list[np.ndarray]:
    """Columns of the skyline cut into runs whose directions lie on one great circle (a straight edge), greedy."""
    W = len(top)
    H = W // 2
    cols = np.nonzero(top >= 0)[0]
    if not len(cols):
        return []
    runs = np.split(cols, np.nonzero(np.diff(cols) > 1)[0] + 1)
    if len(runs) > 1 and runs[0][0] == 0 and runs[-1][-1] == W - 1:
        runs = [np.concatenate([runs[-1], runs[0]])] + runs[1:-1]
    min_cols = int(float(c["min_span_deg"]) * W / 360.0)
    tol = float(c["straight_tol_deg"])
    out = []
    for run in runs:
        if len(run) < min_cols:
            continue
        yaw, pitch = pg.pix_to_angles(run, top[run], W)
        y, p = np.radians(yaw), np.radians(pitch)
        D = np.stack([np.sin(y) * np.cos(p), np.sin(p), -np.cos(y) * np.cos(p)], -1)
        n = len(run)
        step = max(1, min_cols // 8)
        i = 0
        while i <= n - min_cols:
            j = i + min_cols
            if _gc_resid(D[i:j]).max() > tol:
                i += step
                continue
            while j + step <= n and _gc_resid(D[i:j + step]).max() <= tol:
                j += step
            out.append(run[i:j])
            i = j
    return out


def painted_rows(Lb: np.ndarray, cols: np.ndarray, rows0: np.ndarray, c: dict, ppd: float):
    """Per column: the painted sky → building border nearest in strength to the blockout row (NaN if none)."""
    H = Lb.shape[0]
    s = int(round(float(c["search_deg"]) * ppd))
    up_ = int(round(float(c.get("_up_deg", c["search_deg"])) * ppd))
    w = int(c["win_px"])
    out = np.full(len(cols), np.nan)
    for i, (x, y0) in enumerate(zip(cols, rows0)):
        ys = np.arange(max(w, y0 - up_), min(H - w, y0 + s + 1))
        if not len(ys):
            continue
        col = Lb[:, x]
        cs = np.concatenate([np.zeros((1, 3)), np.cumsum(col, 0)])
        up = (cs[ys] - cs[ys - w]) / w          # rows y−w … y−1
        dn = (cs[ys + w] - cs[ys]) / w          # rows y … y+w−1
        st = np.linalg.norm(dn - up, axis=1)
        top_ = float(st.max())
        if top_ < float(c["step_min"]):
            continue
        # the outline against the sky is the topmost strong step (a cornice has a second one below it: its shadow)
        strong = np.nonzero(st >= 0.6 * top_)[0]
        k = int(strong[0])
        while k + 1 < len(st) and st[k + 1] >= st[k]:
            k += 1
        out[i] = ys[k]
    return out


def bow(xs: np.ndarray, d: np.ndarray):
    """Offsets d(x): (line coefficients, parabola coefficients, the largest gap parabola − line over the span)."""
    ok = np.isfinite(d)
    x, y = xs[ok].astype(float), d[ok]
    # robust: a chimney, a finial or a branch over the edge is a short step — drop the worst against a parabola
    keep = np.ones(len(x), bool)
    for _ in range(3):
        pq = np.polyfit(x[keep], y[keep], 2)
        r = np.abs(y - np.polyval(pq, x))
        keep = r <= np.quantile(r, 0.8) + 1.0
    pl = np.polyfit(x[keep], y[keep], 1)
    pq = np.polyfit(x[keep], y[keep], 2)
    t = np.linspace(x.min(), x.max(), 64)
    gap = np.abs(np.polyval(pq, t) - np.polyval(pl, t))
    return pl, pq, float(gap.max())


def _rise(Lb: np.ndarray, G: pg.Geo, cols: np.ndarray, rows0: np.ndarray, k: int, c: dict, ppd: float) -> dict:
    """The painted outline against the blockout one, in metres at the edge: + painted taller (a roof where the
    blockout has sky), − lower. Searched rise_search_deg up and down (the topmost strong step: the outline)."""
    H = Lb.shape[0]
    cc_ = dict(c, _up_deg=c["rise_search_deg"], search_deg=c["rise_search_deg"])
    pr = painted_rows(Lb, cols, rows0, cc_, ppd)
    rise = (rows0 - pr) / ppd
    p0 = np.radians(90.0 - (rows0 + 0.5) / H * 180.0)
    rr = G.rng[np.clip(rows0 // k, 0, G.rng.shape[0] - 1), np.asarray(cols) // k]
    rh = rr * np.cos(p0)
    p1 = p0 + np.radians(np.nan_to_num(rise, nan=0.0))
    dh = rh * (np.tan(np.clip(p1, -1.4, 1.4)) - np.tan(p0))
    ok_ = np.isfinite(rise) & np.isfinite(dh)
    return {"rise_deg": float(np.median(rise[ok_])) if ok_.any() else 0.0,
            "rise_m": float(np.median(dh[ok_])) if ok_.any() else 0.0,
            "rise_cover": float(ok_.mean()),
            "dist_m": float(np.median(rh[np.isfinite(rh)])) if np.isfinite(rh).any() else 0.0}


def check_object(P: np.ndarray, Lb: np.ndarray, G: pg.Geo, mask: np.ndarray, c: dict) -> list[dict]:
    W = P.shape[1]
    k = W // G.width
    ppd = W / 360.0
    m = np.repeat(np.repeat(mask, k, 0), k, 1) if k > 1 else mask
    sky = np.repeat(np.repeat(G.sky, k, 0), k, 1) if k > 1 else G.sky
    top = skyline(m, sky)
    H = P.shape[0]
    pitch_of = 90.0 - (np.arange(H) + 0.5) / H * 180.0
    top[(top >= 0) & (np.abs(pitch_of[np.clip(top, 0, H - 1)]) > float(c["pitch_max"]))] = -1
    out = []
    for cols in straight_pieces(G, top, c):
        rows0 = top[cols]
        pr = painted_rows(Lb, cols, rows0, c, ppd)
        cover = float(np.isfinite(pr).mean())
        span_deg = len(cols) / ppd
        yaw0, p0 = pg.pix_to_angles(cols[0], rows0[0], W)
        yaw1, p1 = pg.pix_to_angles(cols[-1], rows0[-1], W)
        rec = {"cols": [int(cols[0]), int(cols[-1])], "yaw_a": float(yaw0), "yaw_b": float(yaw1),
               "pitch_a": float(p0), "pitch_b": float(p1), "span_deg": span_deg, "cover": cover,
               "rise_bad": False, "bow_bad": False, "bow_deg": 0.0, "shift_deg": 0.0}
        rec.update(_rise(Lb, G, cols, rows0, k, c, ppd))
        far = rec["dist_m"] > float(c["max_dist_m"])
        if cover < float(c["cover_min"]) or far:
            rec.update(judged=False, bad=False, far=far)
            out.append(rec)
            continue
        xs = np.arange(len(cols))
        d = pr - rows0
        md = max(3, int(round(float(c["median_deg"]) * ppd)) | 1)
        fin = np.isfinite(d)
        if fin.sum() >= md:
            d = np.where(fin, ndimage.median_filter(np.where(fin, d, np.nanmedian(d)), md, mode="nearest"), np.nan)
        pl, pq, gap = bow(xs, d)
        rec.update(judged=True, bow_deg=gap / ppd, shift_deg=float(np.nanmedian(d)) / ppd,
                   _d=d.tolist(), _rows0=rows0.tolist(), _cols=cols.tolist())
        rec["bow_bad"] = rec["bow_deg"] > float(c["bow_max_deg"]) and rec["bow_deg"] > float(c["bow_rel"]) * span_deg
        rec["bad"] = rec["bow_bad"]
        out.append(rec)
    return out


def curve_objects(zone: dict) -> list[dict]:
    """Objects judged: curve: true, or (by default) the ones given by world boxes (buildings, not things by obj_id)."""
    return [o for o in zone.get("objects") or [] if o.get("curve", bool(o.get("boxes")))]


def _accepted(zone: dict, vp: str, obj: str) -> bool:
    for a in zone.get("accepted") or []:
        if a.get("what") == "curve" and a.get("where") in (vp, "*") and a.get("object", obj) == obj:
            return True
    return False


def run(zone_name: str, cfg: dict, pano_dir: Path | None = None, only: list | None = None) -> dict:
    zone = cfg["zones"][zone_name]
    c = config(cfg)
    pano_dir = Path(pano_dir) if pano_dir else pg.GAME / "assets" / "pano"
    pano_of = pg.viewpoints()
    res = {"edges": [], "fail": [], "_P": {}}
    objs = curve_objects(zone)
    if not objs or not zone.get("curve", True):
        return res
    for v in zone["viewpoints"]:
        if only and v not in only:
            continue
        f = pano_dir / f"{pano_of[v]}.jpg"
        if not f.exists():
            continue
        G = pg.load(v)
        P = pg.load_pano(f, int(c["width"]))
        Lb = pg.srgb_to_lab(P).astype(np.float32)
        res["_P"][v] = P
        for o in objs:
            if o.get("vps") and v not in o["vps"]:
                continue
            mask = om.object_mask(G, o)
            if mask.sum() * (360.0 / G.width) ** 2 < float(c.get("min_visible_deg2", 15.0)):
                continue
            for e in check_object(P, Lb, G, mask, c):
                e["vp"], e["object"] = v, o["id"]
                if e["bad"] and _accepted(zone, v, o["id"]):
                    e["bad"] = False
                    e["explained"] = True
                res["edges"].append(e)
                where = (f"{v}: {o['id']} — the edge at yaw {e['yaw_a']:.0f}…{e['yaw_b']:.0f}° "
                         f"(pitch {e['pitch_a']:+.0f}…{e['pitch_b']:+.0f}°)")
                if e["bad"] and e.get("bow_bad"):
                    res["fail"].append(f"{where} is bent by {e['bow_deg']:.1f}° where the blockout is straight")
    # decision 42: one object, one height — the painted rise over the blockout (metres) compared between viewpoints
    by_obj: dict = {}
    for e in res["edges"]:
        if (not e.get("far") and e["rise_cover"] >= float(c["cover_min"]) and e["span_deg"] >= float(c["min_span_deg"])
                and abs(max(e["pitch_a"], e["pitch_b"])) <= float(c["rise_pitch_max"])):
            by_obj.setdefault(e["object"], []).append(e)
    for obj, es in by_obj.items():
        vps = {e["vp"] for e in es}
        if len(vps) < 2:
            continue
        per_vp = {v: float(np.median([e["rise_m"] for e in es if e["vp"] == v])) for v in vps}
        lo = min(per_vp.values())
        for e in es:
            if e["rise_m"] - lo > float(c["rise_spread_m"]) and per_vp[e["vp"]] - lo > float(c["rise_spread_m"]):
                low = min(per_vp, key=per_vp.get)
                e["rise_bad"] = True
                if _accepted(zone, e["vp"], obj):
                    e["explained"] = True
                    continue
                e["bad"] = True
                res["fail"].append(f"{e['vp']}: {obj} — the edge at yaw {e['yaw_a']:.0f}…{e['yaw_b']:.0f}° is painted "
                                   f"{e['rise_m']:.1f} m above the blockout, on {low} only {per_vp[low]:.1f} m "
                                   f"(one object must look the same from every viewpoint)")
    return res


def report_lines(res: dict) -> list[str]:
    out = []
    for e in res["edges"]:
        if not e["judged"]:
            why = (f"дальше {e['dist_m']:.0f} м" if e.get("far") else f"край у каркаса найден на {e['cover'] * 100:.0f}%")
            tag = "BAD " if e["bad"] else "--  "
            out.append(f"  {tag} {e['vp']:11s} {e['object']:7s} yaw {e['yaw_a']:5.1f}…{e['yaw_b']:5.1f}° — изгиб не судим ({why}); "
                       f"контур росписи {e['rise_m']:+.1f} м к каркасу на {e['dist_m']:.0f} м"
                       f"{' — ВЫШЕ, ЧЕМ С ДРУГИХ ТОЧЕК' if e.get('rise_bad') else ''}")
            continue
        tag = "BAD " if e["bad"] else ("expl" if e.get("explained") else "ok  ")
        out.append(f"  {tag} {e['vp']:11s} {e['object']:7s} yaw {e['yaw_a']:5.1f}…{e['yaw_b']:5.1f}° pitch "
                   f"{e['pitch_a']:+5.1f}…{e['pitch_b']:+5.1f}°, длина {e['span_deg']:4.1f}°: изгиб {e['bow_deg']:.2f}°, "
                   f"сдвиг {e['shift_deg']:+.2f}°, контур росписи {e['rise_m']:+.1f} м к каркасу на {e['dist_m']:.0f} м{' — ВЫШЕ, ЧЕМ С ДРУГИХ ТОЧЕК' if e.get('rise_bad') else ''}, край найден на {e['cover'] * 100:.0f}%")
    return out


def sheet(res: dict, out: Path, only_bad: bool = True, limit: int = 30) -> int:
    """The painted edge with the blockout edge (blue, 4 px above it) and the found painted border (red dots)."""
    cells = []
    for e in res["edges"]:
        if not e.get("judged") or (only_bad and not e["bad"]):
            continue
        P = res["_P"][e["vp"]]
        H, W = P.shape[:2]
        cols = np.asarray(e["_cols"])
        rows0 = np.asarray(e["_rows0"])
        d = np.asarray(e["_d"], dtype=float)
        m = int(2 * W / 360)
        y0, y1 = max(0, int(rows0.min()) - 3 * m), min(H, int(rows0.max()) + 3 * m)
        span = np.arange(int(cols[0]) - m, int(cols[0]) + len(cols) + m) % W
        crop = P[y0:y1][:, span].astype(np.uint8).copy()
        for i, (x, r0, dd) in enumerate(zip(cols, rows0, d)):
            xi = i + m
            yb = int(r0) - y0 - 4
            if 0 <= yb < crop.shape[0]:
                crop[yb, xi] = (60, 120, 255)
            if np.isfinite(dd) and i % 3 == 0:
                yp = int(r0 + dd) - y0
                if 0 <= yp < crop.shape[0]:
                    crop[max(0, yp - 1):yp + 1, xi] = (255, 0, 0)
        im = Image.fromarray(crop)
        im.thumbnail((300, 300))
        cells.append((im, f"{e['vp']} {e['object']} yaw {e['yaw_a']:.0f}..{e['yaw_b']:.0f}",
                      f"bow {e['bow_deg']:.2f} deg over {e['span_deg']:.0f} deg", e["bad"]))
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
    a = ap.parse_args()
    cfg = om.load_config(Path(a.config))
    zone = a.zone if a.zone.startswith("zone") else f"zone{a.zone}"
    try:
        res = run(zone, cfg, Path(a.pano_dir) if a.pano_dir else None, a.only.split(",") if a.only else None)
    except (FileNotFoundError, KeyError, RuntimeError) as e:
        print(f"curve_check: setup error: {e}")
        return 2
    print(f"== curve_check {zone}")
    for ln in report_lines(res):
        print(ln)
    if a.sheet:
        sheet(res, Path(a.sheet), only_bad=False)
    if a.json:
        Path(a.json).write_text(json.dumps([{k: v for k, v in e.items() if not k.startswith("_")} for e in res["edges"]],
                                           ensure_ascii=False, indent=1, default=float))
    print(f"\ncurve_check: {'НЕ ГОДНО' if res['fail'] else 'годно'} — {len(res['fail'])} place(s)")
    return 1 if res["fail"] else 0


if __name__ == "__main__":
    sys.exit(main())
