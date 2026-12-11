#!/usr/bin/env python3
"""One object, many viewpoints: does the painting keep it the same thing in the same place?
(round table 2026-12-06 zone 2, decision 7; designer.md 4.2 — «сверка предмета между точками», «силуэт точки касания»)

The blockout pass (tools/pano_geom.py, art_src/render_qa_pass.gd) gives every pixel of every viewpoint its world
position and mesh. With it, without a person:

  silhouette  For an object (a world box / obj_id from the YAML list) or a touch point (an anchor of
              data/world/pano_anchors.yaml) in one panorama: the blockout outline of the thing is laid over the
              edges of the painting. `match` = how much of the outline the painting supports (0 = the painted edges
              are no better than anywhere in the window, 1 = every outline pixel sits on a strong edge);
              `shift` = the offset (degrees) at which the outline fits the painting best.
              → «ящик стал дверью», a moved clue, a house from another story.
  pair        For an object seen from two viewpoints (or through a doorway into the next room): every pixel of it
              in viewpoint A is carried by its world position into viewpoint B; where B sees the same surface
              (depth agrees), the painted colours are compared: ΔE (CIE76 of the mean L*a*b*, after a gentle blur)
              and the correlation of the painted detail (band-pass lightness).
              → a cream smooth house from the pier vs honey stone from the alley.

Thresholds and the object list: game/data/qa/pano_qa.yaml (section obj_match). Libraries: numpy, scipy, Pillow,
PyYAML — commercial use allowed.

  python3 game/tools/obj_match.py [--zone zone1|zone2] [--pano-dir DIR] [--json out.json] [--sheet out.jpg]
Exit code: 0 — nothing over the thresholds, 1 — places listed («не годно»), 2 — setup error.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pano_geom as pg  # noqa: E402

CONFIG = pg.GAME / "data" / "qa" / "pano_qa.yaml"


def load_config(path: Path = CONFIG) -> dict:
    return yaml.safe_load(path.read_text(encoding="utf-8"))


# ------------------------------------------------------------------ masks

def mesh_select(G: pg.Geo, spec: dict) -> np.ndarray:
    """Lookup table mesh index → belongs to the object by its mesh path / obj_id (or None if the spec has neither)."""
    paths = spec.get("mesh_paths") or []
    oids = spec.get("obj_id")
    oids = [oids] if isinstance(oids, str) else (oids or [])
    if not paths and not oids:
        return None
    lut = np.zeros(len(G.meshes), bool)
    for i, m in enumerate(G.meshes):
        if i == 0:
            continue
        if m.get("obj_id") and m["obj_id"] in oids:
            lut[i] = True
        elif any(p in m.get("path", "") for p in paths):
            lut[i] = True
    return lut


def object_mask(G: pg.Geo, spec: dict, defaults: dict | None = None) -> np.ndarray:
    """Pixels of viewpoint G that show the object of a YAML spec: union of world boxes (`boxes: [[lo, hi], …]`)
    minus `minus` boxes, and/or meshes by `obj_id` / `mesh_paths`; never the meshes whose path contains one of
    `exclude_paths` (default: the terrain) and never tree crowns (the painting replaces them)."""
    defaults = defaults or {}
    m = np.zeros(G.rng.shape, bool)
    boxes = spec.get("boxes") or []
    for lo, hi in boxes:
        m |= G.box_mask(lo, hi)
    for lo, hi in spec.get("minus") or []:
        m &= ~G.box_mask(lo, hi)
    lut = mesh_select(G, spec)
    if lut is not None:
        sel = lut[G.mesh]
        m = (m & sel) if (boxes and spec.get("meshes_and_boxes")) else (m | sel)
    excl = spec.get("exclude_paths", defaults.get("exclude_paths", ["Terrain"]))
    if excl:
        bad = np.array([i > 0 and any(e in mm.get("path", "") for e in excl) for i, mm in enumerate(G.meshes)])
        m &= ~bad[G.mesh]
    m &= ~G.is_crown()
    m &= np.isfinite(G.rng)
    if spec.get("min_dist"):
        m &= G.rng >= float(spec["min_dist"])
    return m


def anchor_mask(G: pg.Geo, anchor: dict, grow: float = 1.25, composite_min_parts: int = 1 << 30,
                composite_part_max_m: float = 3.5, info: dict | None = None) -> np.ndarray:
    """The blockout thing at a touch point: the meshes that have the anchor sphere (radius × grow) under most of
    their visible pixels near it; if the mesh under the anchor centre carries an obj_id — every mesh of that obj_id.
    The sphere is a cut, not the outline: a mesh is taken whole (in the window) if ≥ 50 % of its pixels within
    2 × radius fall inside the sphere, so the outline is the thing's own edge.
    composite_min_parts: that many parts or more — a thing of many small parts (_composite_mask)."""
    pos = np.asarray(anchor["pos"], dtype=np.float64)
    r = float(anchor["radius"]) * grow
    x, y, dist = G.project(pos)
    xi, yi = int(round(float(x))) % G.width, int(np.clip(round(float(y)), 0, G.rng.shape[0] - 1))
    win = ang_window(G, float(x), float(y), max(3.0, 4.0 * math.degrees(math.atan2(r, max(float(dist), 0.1)))))
    sub = G.xyz[win]
    d = np.linalg.norm(sub - pos, axis=-1)
    inside = np.nan_to_num(d, nan=1e9) <= r
    near = np.nan_to_num(d, nan=1e9) <= 2 * r
    mesh = G.mesh[win]
    crown = G.is_crown()[win]
    m = np.zeros(G.rng.shape, bool)
    centre_mesh = int(G.mesh[yi, xi])
    oid = G.meshes[centre_mesh].get("obj_id", "") if centre_mesh else ""
    if oid:
        lut = np.array([i > 0 and mm.get("obj_id") == oid for i, mm in enumerate(G.meshes)])
        m[win] = lut[mesh]
        return m
    keep = np.zeros(len(G.meshes), bool)
    ids, cnt_near = np.unique(mesh[near & ~crown], return_counts=True)
    for i, c in zip(ids, cnt_near):
        if i == 0 or "Terrain" in G.meshes[i].get("path", ""):
            continue
        c_in = int(np.count_nonzero(inside & (mesh == i)))
        if c_in >= 0.5 * c and c_in >= 4:
            keep[i] = True
    if int(keep.sum()) >= composite_min_parts:
        if info is not None:
            info["composite"] = True
        return _composite_mask(G, keep, near, mesh, crown, composite_part_max_m)
    sub_m = keep[mesh] & near
    m[win] = sub_m
    return m


def _composite_mask(G: pg.Geo, keep: np.ndarray, near: np.ndarray, mesh: np.ndarray, crown: np.ndarray,
                    part_max_m: float) -> np.ndarray:
    """A thing of many small parts (a bookcase: a hundred spines) — the sphere picks single books, and their own edges
    are not the outline of the thing: the outline of book groups and of the sphere cut lies inside the painted
    bookcase, and the window full of spines lifts the baseline (06.12: 0.19 on the untouched blockout).
    The thing is taken whole: every part within 2 × radius that is not larger than part_max_m (books, sides, back,
    shelves, plinth, cornice — not the wall or the floor behind), all their pixels, gaps closed and holes filled.
    Its outline is then the outer edge of the furniture."""
    keep = keep.copy()
    for i in np.unique(mesh[near & ~crown]):
        if i == 0 or keep[i] or "Terrain" in G.meshes[i].get("path", ""):
            continue
        xyz = G.xyz[G.mesh == i]
        xyz = xyz[np.isfinite(xyz).all(-1)]
        if len(xyz) and float((xyz.max(0) - xyz.min(0)).max()) <= part_max_m:
            keep[i] = True
    m = keep[G.mesh] & ~G.is_crown()
    ppd = G.width / 360.0
    m = ndimage.binary_closing(m, iterations=max(1, int(round(0.5 * ppd))), border_value=0) | m
    return ndimage.binary_fill_holes(m)


def anchor_mask_cfg(G: pg.Geo, anchor: dict, oc: dict, info: dict | None = None) -> np.ndarray:
    """anchor_mask with the obj_match section of pano_qa.yaml; info["composite"] — a thing of many parts."""
    m = anchor_mask(G, anchor, oc.get("anchor_grow", 1.25), int(oc.get("touch_composite_min_parts", 1 << 30)),
                    float(oc.get("touch_composite_part_max_m", 3.5)), info)
    return m


def ang_window(G: pg.Geo, x: float, y: float, half_deg: float):
    """Index (rows slice, cols array with wrap) of a square window of ± half_deg around a pixel."""
    ppd = G.width / 360.0
    h = int(math.ceil(half_deg * ppd))
    H = G.rng.shape[0]
    y0, y1 = max(0, int(y) - h), min(H, int(y) + h + 1)
    hx = int(math.ceil(half_deg * ppd / max(0.2, math.cos(math.radians(abs(90 - (y + 0.5) / H * 180))))))
    hx = min(hx, G.width // 2 - 1)
    cols = np.arange(int(x) - hx, int(x) + hx + 1) % G.width
    return slice(y0, y1), cols


# ------------------------------------------------------------------ painted edges, outline fit

def lab_blur(P: np.ndarray, sigma: float) -> np.ndarray:
    lab = pg.srgb_to_lab(P)
    if sigma > 0:
        lab = np.stack([ndimage.gaussian_filter(lab[..., k], sigma, mode=("nearest", "wrap")) for k in range(3)], -1)
    return lab


def edge_strength(P: np.ndarray, sigma: float = 1.0) -> np.ndarray:
    """Gradient magnitude of the painting in L*a*b* (a, b weighted ×0.7)."""
    lab = lab_blur(P, sigma)
    g = 0.0
    for k, w in ((0, 1.0), (1, 0.7), (2, 0.7)):
        gx = ndimage.sobel(lab[..., k], axis=1, mode="wrap")
        gy = ndimage.sobel(lab[..., k], axis=0, mode="nearest")
        g = g + (w * np.hypot(gx, gy)) ** 2
    return np.sqrt(g) / 8.0


def _crop(a: np.ndarray, rows: slice, cols: np.ndarray) -> np.ndarray:
    return a[rows][:, cols]


def outline(mask: np.ndarray, ignore: np.ndarray | None = None) -> np.ndarray:
    """Boundary pixels of a mask (inside), not next to `ignore` (tree crowns in front: the painting has other trees)."""
    er = ndimage.binary_erosion(mask, iterations=1, border_value=1)
    b = mask & ~er
    if ignore is not None:
        b &= ~ndimage.binary_dilation(ignore, iterations=2)
    return b


def bbox_window(mask: np.ndarray, margin_deg: float, width: int):
    """Rows slice and wrapped cols of the mask's bounding box (circular in x) + margin."""
    ppd = width / 360.0
    ys, xs = np.nonzero(mask)
    if len(xs) == 0:
        return None
    # circular extent in x: the largest empty gap is outside
    ux = np.unique(xs)
    gaps = np.diff(np.concatenate([ux, [ux[0] + width]]))
    k = int(np.argmax(gaps))
    x0 = int(ux[(k + 1) % len(ux)])
    span = int((ux[k] - x0) % width) + 1
    m = int(math.ceil(margin_deg * ppd))
    cols = np.arange(x0 - m, x0 + span + m) % width
    y0, y1 = max(0, ys.min() - m), min(mask.shape[0], ys.max() + m + 1)
    return slice(y0, y1), cols


def fit_outline(E: np.ndarray, B: np.ndarray, tol_px: int, search_px: int, near_px: int = 0,
                ignore: np.ndarray | None = None) -> dict:
    """E: painted edge strength in a window, B: outline pixels in the same window. Returns the outline support at
    zero shift, the best support within near_px («in place»: the allowed drift), the best support anywhere within
    search_px and that shift — all normalised against the window's baseline.
    ignore: pixels that are no evidence (the inside of a thing of many parts) — out of the normalisation, and the
    outline sliding onto them finds nothing there."""
    if B.sum() < 8:
        return {"n": int(B.sum())}
    ok_px = ~ignore if ignore is not None else np.ones(E.shape, bool)
    p90 = float(np.percentile(E[ok_px], 90)) if ok_px.any() else 1.0
    p90 = p90 or 1.0
    En = np.clip(E / p90, 0.0, 1.0)
    Em = ndimage.maximum_filter(np.where(ok_px, En, 0.0), size=2 * tol_px + 1, mode="nearest")
    base = float(Em[ok_px].mean()) if ok_px.any() else float(Em.mean())
    ys, xs = np.nonzero(B)
    H, W = Em.shape
    best = (-1.0, 0, 0)
    near = -1.0
    s0 = float(Em[ys, xs].mean())
    for dy in range(-search_px, search_px + 1, 1):
        yy = ys + dy
        okY = (yy >= 0) & (yy < H)
        for dx in range(-search_px, search_px + 1, 1):
            xx = xs + dx
            ok = okY & (xx >= 0) & (xx < W)
            if ok.mean() < 0.8:
                continue
            s = float(Em[yy[ok], xx[ok]].mean())
            if dx * dx + dy * dy <= near_px * near_px:
                near = max(near, s)
            if s > best[0] + 1e-9 or (abs(s - best[0]) <= 1e-9 and dx * dx + dy * dy < best[1] ** 2 + best[2] ** 2):
                best = (s, dx, dy)
    norm = lambda s: float(np.clip((s - base) / max(1e-6, 1.0 - base), 0.0, 1.0))
    return {"n": int(B.sum()), "support": s0, "baseline": base, "contrast": p90,
            "outline_edge": float(np.percentile(E[ys, xs], 75)), "match0": norm(s0), "match": norm(max(near, s0)),
            "match_best": norm(best[0]),
            "dx": best[1], "dy": best[2]}


def silhouette(P: np.ndarray, G: pg.Geo, mask: np.ndarray, cfg: dict, E: np.ndarray | None = None) -> dict | None:
    """Fit of the blockout outline of `mask` to the painting P (both at the analysis width)."""
    ppd = G.width / 360.0
    win = bbox_window(mask, cfg.get("margin_deg", 2.0), G.width)
    if win is None:
        return None
    rows, cols = win
    if E is None:
        E = edge_strength(P, cfg.get("edge_sigma_px", 1.0))
    Ew = _crop(E, rows, cols)
    Mw = _crop(mask, rows, cols)
    Bw = outline(Mw, _crop(G.is_crown(), rows, cols))
    if cfg.get("inner_ignore_deg"):
        # a thing of many parts: its own inside detail (spines) is not evidence of its outline — neither in the
        # normalisation nor as a place the outline could slide to
        inner = ndimage.binary_erosion(Mw, iterations=max(1, int(round(float(cfg["inner_ignore_deg"]) * ppd))))
    else:
        inner = None
    # the outline against the sky/far and against nearer geometry counts; a cut by the window border does not
    Bw[[0, -1], :] = False
    Bw[:, [0, -1]] = False
    r = fit_outline(Ew, Bw, max(1, int(round(cfg.get("tol_deg", 0.35) * ppd))),
                    max(1, int(round(cfg.get("search_deg", 3.0) * ppd))),
                    int(round(cfg.get("shift_max_deg", 1.5) * ppd)), inner)
    if "match" not in r:
        return None
    if r["contrast"] < cfg.get("min_contrast", 2.0):
        return None                       # a dark or flat window: the outline cannot be judged
    lat = abs(90 - (rows.start + rows.stop) / 2 / G.rng.shape[0] * 180)
    r["shift_deg"] = round(math.hypot(r["dx"] / ppd * math.cos(math.radians(lat)), r["dy"] / ppd), 2)
    ys, xs = np.nonzero(Mw)
    cy, cx = rows.start + ys.mean(), cols[int(round(xs.mean()))]
    r["yaw"], r["pitch"] = [round(float(v), 1) for v in pg.pix_to_angles(cx, cy, G.width)]
    r["size_deg"] = round(max(len(np.unique(xs)), Mw.any(1).sum()) / ppd, 1)
    r["win"] = (rows.start, rows.stop, int(cols[0]), len(cols))
    return r


# ------------------------------------------------------------------ the same object from two viewpoints

def pair(PA: np.ndarray, GA: pg.Geo, MA: np.ndarray, PB: np.ndarray, GB: pg.Geo, MB: np.ndarray, cfg: dict,
         max_pts: int = 40000) -> dict:
    """Carry the object's pixels of A into B by world position; compare the painted colours where B sees the same
    surface. Returns n (common pixels), dE (CIE76 of the means), dE_ab (chroma only), corr (band-pass detail)."""
    ys, xs = np.nonzero(MA)
    if len(ys) == 0:
        return {"n": 0}
    if len(ys) > max_pts:
        k = np.random.default_rng(0).choice(len(ys), max_pts, replace=False)
        ys, xs = ys[k], xs[k]
    X = GA.xyz[ys, xs]
    xb, yb, db = GB.project(X)
    xi = np.round(xb).astype(int) % GB.width
    yi = np.clip(np.round(yb).astype(int), 0, GB.rng.shape[0] - 1)
    rb = GB.rng[yi, xi]
    tol = cfg.get("depth_tol_rel", 0.03) * db + cfg.get("depth_tol_m", 0.25)
    common = np.isfinite(rb) & (np.abs(rb - db) <= tol) & MB[yi, xi]
    n = int(common.sum())
    out = {"n": n, "nA": int(MA.sum()), "nB": int(MB.sum())}
    if n < cfg.get("min_common_px", 150):
        return out
    sig = cfg.get("colour_blur_deg", 0.4) * GA.width / 360.0
    la = _lab_cache(PA, sig)
    lb = _lab_cache(PB, sig)
    A = la[ys[common], xs[common]]
    Bc = lb[yi[common], xi[common]]
    d = A.mean(0) - Bc.mean(0)
    out["dE"] = float(np.linalg.norm(d))
    out["dE_ab"] = float(np.linalg.norm(d[1:]))
    out["dL"] = float(d[0])
    # patches: the worst part of the object (tiles of tile_deg in A) — a «house from pieces» keeps the mean colour
    ppd = GA.width / 360.0
    t = max(4, int(cfg.get("tile_deg", 4.0) * ppd))
    ya, xa = ys[common], xs[common]
    key = (ya // t) * 10000 + (xa // t)
    worst, where = 0.0, None
    dl = A - Bc
    for k in np.unique(key):
        sel = key == k
        if sel.sum() < cfg.get("tile_min_px", 120):
            continue
        e = float(np.linalg.norm(dl[sel].mean(0) - d))       # the tile's colour difference beyond the object's own
        if e > worst:
            worst = e
            where = pg.pix_to_angles(float(xa[sel].mean()), float(ya[sel].mean()), GA.width)
    out["dE_tile"] = worst
    if where is not None:
        out["tile_yaw"], out["tile_pitch"] = round(float(where[0]), 1), round(float(where[1]), 1)
    # detail: band-pass lightness (0.4° … 2°) correlation at the common pixels
    ha = _band(PA, GA.width)
    hb = _band(PB, GB.width)
    a1, b1 = ha[ys[common], xs[common]], hb[yi[common], xi[common]]
    if a1.std() > 1e-3 and b1.std() > 1e-3:
        out["corr"] = float(np.corrcoef(a1, b1)[0, 1])
    return out


_LAB: dict = {}
_BAND: dict = {}


def _lab_cache(P: np.ndarray, sigma: float) -> np.ndarray:
    """Per-image cache; the image itself is kept with the entry (an id() alone can be reused by a new array)."""
    k = (id(P), round(sigma, 2))
    if k not in _LAB or _LAB[k][0] is not P:
        _LAB[k] = (P, lab_blur(P, sigma))
    return _LAB[k][1]


def _band(P: np.ndarray, width: int) -> np.ndarray:
    k = id(P)
    if k not in _BAND or _BAND[k][0] is not P:
        L = _lab_cache(P, 0.0)[..., 0]
        ppd = width / 360.0
        _BAND[k] = (P, ndimage.gaussian_filter(L, 0.4 * ppd, mode=("nearest", "wrap")) - ndimage.gaussian_filter(
            L, 2.0 * ppd, mode=("nearest", "wrap")))
    return _BAND[k][1]


# ------------------------------------------------------------------ the check of a zone

def _vp_list(zone: dict) -> list[str]:
    return list(zone["viewpoints"])


def run(zone_name: str, cfg: dict, pano_dir: Path | None = None, only: list[str] | None = None,
        pass_dirs: dict | None = None) -> dict:
    """All objects and touch points of a zone. Returns {"objects": […], "touch": […], "pairs": […], "fail": […]}."""
    zone = cfg["zones"][zone_name]
    oc = cfg["obj_match"]
    pano_dir = Path(pano_dir) if pano_dir else pg.GAME / "assets" / "pano"
    pano_of = pg.viewpoints()
    vps = [v for v in _vp_list(zone) if not only or v in only]
    P, G, E = {}, {}, {}
    for v in vps:
        f = pano_dir / f"{pano_of[v]}.jpg"
        if not f.exists():
            continue
        G[v] = pg.load(v, pass_dir=(pass_dirs or {}).get(pg.scene_of_vp(v)))
        P[v] = pg.load_pano(f, G[v].width)
        E[v] = edge_strength(P[v], oc.get("edge_sigma_px", 1.0))
    res = {"objects": [], "touch": [], "pairs": [], "fail": []}
    ppd = pg.WIDTH / 360.0
    min_px = oc.get("min_visible_deg2", 1.0) * ppd * ppd
    # --- objects from the list
    for spec in zone.get("objects") or []:
        masks = {}
        for v in G:
            if spec.get("vps") and v not in spec["vps"]:
                continue
            m = object_mask(G[v], spec)
            if m.sum() >= min_px:
                masks[v] = m
        for v, m in masks.items():
            if spec.get("silhouette", True) is False:
                continue                  # a whole room seen through a doorway: only the colour pairs
            s = silhouette(P[v], G[v], m, oc, E[v])
            if not s:
                continue
            s.update({"object": spec["id"], "vp": v})
            bad = s["match"] < oc["silhouette_min"] or (s["shift_deg"] > oc["shift_max_deg"]
                                                      and s["match_best"] - s["match"] > oc["shift_gain"])
            s["bad"] = bool(bad) and not _accepted(zone, spec["id"], v)
            res["objects"].append(s)
            if s["bad"]:
                res["fail"].append(f"{spec['id']} @ {v}: outline match {s['match']:.2f}, best shift {s['shift_deg']:.1f}° "
                                   f"(yaw {s['yaw']:.0f}°, pitch {s['pitch']:+.0f}°)")
        pmin = oc.get("pair_min_deg2", 0.0) * ppd * ppd
        names = [v for v in masks if masks[v].sum() >= pmin]
        for i in range(len(names)):
            for j in range(i + 1, len(names)):
                a, b = names[i], names[j]
                r1 = pair(P[a], G[a], masks[a], P[b], G[b], masks[b], oc)
                if "dE" not in r1:
                    r1b = pair(P[b], G[b], masks[b], P[a], G[a], masks[a], oc)
                    if "dE" in r1b:
                        r1 = r1b
                r1.update({"object": spec["id"], "a": a, "b": b})
                if "dE" in r1:
                    over = (r1["dE"] > oc["dE_max"] or r1.get("corr", 1.0) < oc["corr_min"]
                            or r1.get("dE_tile", 0.0) > oc.get("dE_tile_max", 1e9))
                    ex = _pairs_exempt(spec)
                    exempt = bool({(a, b), (a, "*"), ("*", b), (b, "*"), ("*", a)} & ex) or _accepted(
                        zone, spec["id"], f"{a}~{b}")
                    r1["bad"] = bool(over) and not exempt
                    r1["exempt"] = bool(over) and exempt
                    if r1["bad"]:
                        res["fail"].append(f"{spec['id']}: {a} ↔ {b}: ΔE {r1['dE']:.1f}, detail corr "
                                           f"{r1.get('corr', float('nan')):.2f} over {r1['n']} px")
                res["pairs"].append(r1)
    # --- touch points: the blockout thing under every anchor of a hotspot
    if zone.get("touch", True):
        placed = hotspot_vps()
        for v in G:
            for aid, an in G[v].anchors.items():
                if not (aid.startswith("HS-") or aid.startswith("IT-")):
                    continue
                if aid in placed and v not in placed[aid]:
                    continue              # the blockout marks it from here too, but the game touches it elsewhere
                if float(an["radius"]) > oc.get("touch_max_radius_m", 2.0):
                    continue
                info: dict = {}
                m = anchor_mask_cfg(G[v], an, oc, info)
                if m.sum() < oc.get("touch_min_px", 30):
                    continue
                s = silhouette(P[v], G[v], m, dict(oc, margin_deg=oc.get("touch_margin_deg", 1.5),
                                                  search_deg=oc.get("touch_search_deg", 2.5),
                                                  inner_ignore_deg=oc.get("touch_composite_inner_deg", 1.0)
                                                  if info.get("composite") else 0.0), E[v])
                if not s:
                    continue
                s.update({"anchor": aid, "vp": v})
                bad = s["match"] < oc["touch_silhouette_min"] or (s["shift_deg"] > oc["shift_max_deg"] and
                                                                s["match_best"] - s["match"] > oc["shift_gain"])
                s["bad"] = bool(bad) and not _accepted(zone, aid, v)
                res["touch"].append(s)
                if s["bad"]:
                    res["fail"].append(f"touch {aid} @ {v}: outline match {s['match']:.2f}, best shift "
                                       f"{s['shift_deg']:.1f}° (yaw {s['yaw']:.0f}°, pitch {s['pitch']:+.0f}°)")
    res["_P"], res["_G"] = P, G
    return res


def hotspot_vps() -> dict:
    """Hotspot id → the viewpoints where the game has it (data/world/hotspots.yaml: vp + visible_from)."""
    f = pg.GAME / "data" / "world" / "hotspots.yaml"
    if not f.exists():
        return {}
    out: dict = {}
    for h in (yaml.safe_load(f.read_text(encoding="utf-8")) or {}).get("hotspots") or []:
        vs = {h.get("vp")} | {x.get("vp") for x in h.get("visible_from") or []}
        # a twin zone (anchor: HS-…) is the same thing seen from another viewpoint
        out.setdefault(h.get("anchor") or h["id"], set()).update(x for x in vs if x)
    return out


def _pairs_exempt(spec: dict) -> set:
    return {tuple(p) for p in spec.get("pairs_exempt") or []} | {tuple(reversed(p)) for p in spec.get("pairs_exempt") or []}


def _accepted(zone: dict, what: str, where: str) -> bool:
    """Places a person has looked at and explained (zone `accepted`: [{what, where, why}]) — listed, not failing."""
    for a in zone.get("accepted") or []:
        if a.get("what") == what and a.get("where") in (where, "*"):
            return True
    return False


# ------------------------------------------------------------------ contact sheet

def crop_pair(P: np.ndarray, G: pg.Geo, mask: np.ndarray, size: int = 300, margin_deg: float = 2.0) -> Image.Image:
    """Painting crop around a mask with the blockout outline drawn in red (wrap-safe)."""
    win = bbox_window(mask, margin_deg, G.width)
    rows, cols = win
    c = _crop(P, rows, cols).astype(np.uint8).copy()
    b = outline(_crop(mask, rows, cols))
    c[b] = [255, 40, 40]
    im = Image.fromarray(c)
    im.thumbnail((size, size))
    return im


def sheet(res: dict, cfg: dict, zone_name: str, out: Path, only_bad: bool = False) -> int:
    """One cell per object view / touch point: painting + blockout outline, caption with the numbers; bad = red frame."""
    P, G = res["_P"], res["_G"]
    zone = cfg["zones"][zone_name]
    specs = {s["id"]: s for s in zone.get("objects") or []}
    cells = []
    for s in res["objects"]:
        if only_bad and not s["bad"]:
            continue
        m = object_mask(G[s["vp"]], specs[s["object"]])
        cells.append((crop_pair(P[s["vp"]], G[s["vp"]], m), f"{s['object']} @ {s['vp']}",
                      f"match {s['match']:.2f} shift {s['shift_deg']:.1f}°", s["bad"]))
    for s in res["touch"]:
        if only_bad and not s["bad"]:
            continue
        m = anchor_mask_cfg(G[s["vp"]], G[s["vp"]].anchors[s["anchor"]], cfg["obj_match"])
        cells.append((crop_pair(P[s["vp"]], G[s["vp"]], m, margin_deg=1.5), f"{s['anchor']} @ {s['vp']}",
                      f"match {s['match']:.2f} shift {s['shift_deg']:.1f}°", s["bad"]))
    return write_sheet(cells, out)


def write_sheet(cells: list, out: Path, cell: int = 300, ncol: int = 5) -> int:
    if not cells:
        return 0
    rows = math.ceil(len(cells) / ncol)
    sh = Image.new("RGB", (ncol * (cell + 8), rows * (cell + 44)), (40, 40, 40))
    d = ImageDraw.Draw(sh)
    for k, (im, t1, t2, bad) in enumerate(cells):
        x, y = (k % ncol) * (cell + 8), (k // ncol) * (cell + 44)
        if bad:
            d.rectangle((x, y, x + cell + 7, y + cell + 43), fill=(170, 20, 20))
        sh.paste(im, (x + 4 + (cell - im.width) // 2, y + 4 + (cell - im.height) // 2))
        d.text((x + 6, y + cell + 8), t1, fill=(255, 255, 0))
        d.text((x + 6, y + cell + 24), t2, fill=(255, 255, 255))
    out.parent.mkdir(parents=True, exist_ok=True)
    sh.save(out, quality=86)
    return len(cells)


def report_lines(res: dict) -> list[str]:
    L = []
    for s in res["objects"]:
        L.append(f"  {'BAD ' if s['bad'] else 'ok  '}{s['object']:12s} @ {s['vp']:11s} yaw {s['yaw']:5.1f}° pitch "
                 f"{s['pitch']:+5.1f}° size {s['size_deg']:4.1f}°  outline match {s['match']:.2f} "
                 f"(best {s['match_best']:.2f} at shift {s['shift_deg']:.1f}°)")
    for r in res["pairs"]:
        if "dE" in r:
            L.append(f"  {'BAD ' if r['bad'] else ('expl' if r.get('exempt') else 'ok  ')}{r['object']:12s} "
                     f"{r['a']} ↔ {r['b']}: ΔE {r['dE']:5.1f} (ab {r['dE_ab']:4.1f}, dL {r['dL']:+5.1f}), worst tile "
                     f"{r.get('dE_tile', 0):4.1f} (info), "
                     f"detail corr {r.get('corr', float('nan')):+.2f}, {r['n']} px in common")
        else:
            L.append(f"  --  {r['object']:12s} {r['a']} ↔ {r['b']}: no common surface ({r['n']} px)")
    for s in res["touch"]:
        L.append(f"  {'BAD ' if s['bad'] else 'ok  '}touch {s['anchor']:22s} @ {s['vp']:11s} yaw {s['yaw']:5.1f}° "
                 f"pitch {s['pitch']:+5.1f}°  outline match {s['match']:.2f} (best {s['match_best']:.2f} at shift "
                 f"{s['shift_deg']:.1f}°)")
    return L


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--zone", default="zone1")
    ap.add_argument("--pano-dir", default="")
    ap.add_argument("--config", default=str(CONFIG))
    ap.add_argument("--only", default="", help="viewpoints, comma separated")
    ap.add_argument("--json", default="")
    ap.add_argument("--sheet", default="")
    a = ap.parse_args()
    cfg = load_config(Path(a.config))
    try:
        res = run(a.zone, cfg, Path(a.pano_dir) if a.pano_dir else None, a.only.split(",") if a.only else None)
    except (FileNotFoundError, KeyError, RuntimeError) as e:
        print(f"obj_match: setup error: {e}")
        return 2
    print(f"== obj_match {a.zone} ({a.pano_dir or 'game/assets/pano'})")
    print("\n".join(report_lines(res)))
    if a.sheet:
        sheet(res, cfg, a.zone, Path(a.sheet))
    if a.json:
        Path(a.json).write_text(json.dumps({k: v for k, v in res.items() if not k.startswith("_")}, ensure_ascii=False,
                                           indent=1, default=float))
    print(f"\nobj_match: {'НЕ ГОДНО' if res['fail'] else 'годно'} — {len(res['fail'])} place(s)")
    for f in res["fail"]:
        print("  - " + f)
    return 1 if res["fail"] else 0


if __name__ == "__main__":
    sys.exit(main())
