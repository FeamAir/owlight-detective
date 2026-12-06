#!/usr/bin/env python3
"""«Лишний предмет»: strong painted shapes where the blockout has a plain surface
(round table 2026-12-06 zone 2, decision 7; designer.md 4.2 — ghosts, AI sockets, extra clocks, doubles).

The blockout pass (tools/pano_geom.py) tells, for every pixel, which mesh is there and how far. A pixel is on a
PLAIN surface when no blockout edge is within erode_deg: no mesh boundary, no depth break, no fold of the normal,
not a tree crown (the painting has its own trees) and not near one. On the plain surfaces of each mesh the
painting's edge strength is compared with that surface's own texture (median + edge_k × MAD of the same mesh):
what stands out is grouped into blobs; a blob larger than min_blob_deg is listed — something is painted there that
the blockout does not have. Thresholds: game/data/qa/pano_qa.yaml (section flat). Sky counts as a plain surface
(floating things), the terrain of an outdoor zone too.

  python3 game/tools/flat_check.py [--zone zone1|zone2] [--pano-dir DIR] [--ref-dir BLOCKOUT_DIR] [--only VP,…]
                                   [--sheet out.jpg]
--ref-dir: the blockout renders the painting was made over (zone 2: keep a copy of the blockout panoramas before
painting) — light pools, window patches and shadows they already have are not listed. Without it, those are
listed too (11 places on the zone 2 blockout itself on 06.12: lamp pools and window light).
Exit code: 0 — nothing listed, 1 — blobs listed («не годно»), 2 — setup error.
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


def blockout_edges(G: pg.Geo) -> np.ndarray:
    """Every place where the blockout itself has an edge: mesh boundary, depth break, normal fold."""
    m = G.mesh
    e = (m != np.roll(m, 1, 1)) | (m != np.roll(m, -1, 1))
    e[1:] |= m[1:] != m[:-1]
    e[:-1] |= m[:-1] != m[1:]
    n = G.normal
    bad = ~np.isfinite(n).all(-1) & np.isfinite(G.rng)
    e |= bad
    with np.errstate(invalid="ignore"):
        dot_x = (n * np.roll(n, 1, 1)).sum(-1)
        dot_y = np.ones_like(dot_x)
        dot_y[1:] = (n[1:] * n[:-1]).sum(-1)
    e |= (np.nan_to_num(dot_x, nan=1.0) < 0.985) | (np.nan_to_num(dot_y, nan=1.0) < 0.985)
    return e


def plain_mask(G: pg.Geo, erode_deg: float, crown_margin_deg: float = 2.0) -> np.ndarray:
    ppd = G.width / 360.0
    e = blockout_edges(G)
    # distance to the nearest blockout edge (wrap in x: pad)
    pad = int(math.ceil(erode_deg * ppd)) + 2
    ep = np.concatenate([e[:, -pad:], e, e[:, :pad]], 1)
    near = ndimage.binary_dilation(ep, iterations=max(1, int(round(erode_deg * ppd))))[:, pad:-pad]
    crown = G.is_crown()
    cp = np.concatenate([crown[:, -pad:], crown, crown[:, :pad]], 1)
    cnear = ndimage.binary_dilation(cp, iterations=max(1, int(round(crown_margin_deg * ppd))))[:, pad:-pad]
    plain = ~near & ~cnear
    # the poles: a row is a tiny circle on screen
    H = G.rng.shape[0]
    pitch = 90.0 - (np.arange(H) + 0.5) / H * 180.0
    plain[np.abs(pitch) > 75.0, :] = False
    return plain


def find_blobs(P: np.ndarray, G: pg.Geo, cfg: dict, ref: np.ndarray | None = None) -> list[dict]:
    """ref: the blockout render of the same viewpoint (the image the painting was made over) — its own light pools,
    window patches and shadows are expected in the painting and are not listed."""
    fc = cfg["flat"]
    ppd = G.width / 360.0
    plain = plain_mask(G, fc.get("erode_deg", 0.6))
    E = om.edge_strength(P, fc.get("edge_sigma_px", 1.0))
    if ref is not None:
        Er = om.edge_strength(ref, fc.get("edge_sigma_px", 1.0))
        thr_r = np.percentile(Er[plain], 90) if plain.any() else 1e9
        known = ndimage.binary_dilation(Er > max(thr_r, fc.get("edge_abs_min", 6.0)),
                                        iterations=max(1, int(round(0.5 * ppd))))
        plain = plain & ~known
    strong = np.zeros_like(plain)
    min_area = fc.get("min_surface_deg2", 20.0) * ppd * ppd
    surf = np.where(np.isfinite(G.rng), G.mesh, -1)            # the sky is one surface (-1)
    for k in np.unique(surf[plain]):
        sel = plain & (surf == k)
        if sel.sum() < min_area:
            continue
        v = E[sel]
        med = float(np.median(v))
        mad = float(np.median(np.abs(v - med))) * 1.4826 + 0.5
        thr = max(med + fc.get("edge_k", 4.0) * mad, fc.get("edge_abs_min", 6.0))
        strong |= sel & (E > thr)
    # group: close small gaps (≈0.3°), drop specks
    g = ndimage.binary_closing(strong, iterations=max(1, int(round(0.3 * ppd))))
    g &= plain
    lab, n = ndimage.label(g)
    out = []
    min_px = fc.get("min_blob_deg", 1.5) * ppd
    for i, sl in enumerate(ndimage.find_objects(lab), start=1):
        if sl is None:
            continue
        h = sl[0].stop - sl[0].start
        w = sl[1].stop - sl[1].start
        yc = (sl[0].start + sl[0].stop) / 2
        lat = abs(90.0 - yc / G.rng.shape[0] * 180.0)
        w_deg = w / ppd * math.cos(math.radians(lat))
        h_deg = h / ppd
        if max(w_deg, h_deg) < fc.get("min_blob_deg", 1.5) or min(w_deg, h_deg) < fc.get("min_thick_deg", 0.6):
            continue                    # a line (a shadow edge, a seam of the texture) is not a thing
        fill = float((lab[sl] == i).sum()) / max(1, h * w)
        if fill < fc.get("min_fill", 0.08):
            continue
        yaw, pitch = pg.pix_to_angles((sl[1].start + sl[1].stop) / 2, yc, G.width)
        mesh_k = int(np.bincount(G.mesh[sl][lab[sl] == i]).argmax())
        surf_name = "sky" if not np.isfinite(G.rng[sl][lab[sl] == i]).any() else G.meshes[mesh_k].get("path", "?")
        out.append({"vp": G.vp, "yaw": round(float(yaw), 1), "pitch": round(float(pitch), 1),
                    "w_deg": round(w_deg, 1), "h_deg": round(h_deg, 1), "fill": round(fill, 2),
                    "surface": surf_name, "box": [int(sl[0].start), int(sl[0].stop), int(sl[1].start), int(sl[1].stop)],
                    "mask": lab[sl] == i})
    out.sort(key=lambda b: -(b["w_deg"] * b["h_deg"]))
    return out


DECOR_KINDS = ("painting", "engraving", "photo", "mirror")   # «рамка на стене»; часы, календарь, газета — не рамка


def decor_frames(zone: dict, cfg: dict) -> list[dict]:
    """zone `decor_frames`: pictures in frames painted on the walls (decor, not a defect) — declared once in world
    metres, valid from every viewpoint. A blob inside a declared frame is listed as explained («рамка»), anything
    elsewhere on the wall is still listed: a clock, a calendar, an owl next to the frame. What the frame shows is not
    checked by pixels: the frames go to sheet_decor.jpg for the tester's look against spec v2.1-D (owls, signs, dates,
    words). A frame must be flat against a wall and picture-sized, of a kind in DECOR_KINDS, with a reason."""
    fc = cfg.get("flat") or {}
    max_m = float(fc.get("frame_max_m", 1.6))
    max_thick = float(fc.get("frame_max_thick_m", 0.2))
    out = []
    for f in zone.get("decor_frames") or []:
        w = f"decor_frames {f.get('id')}"
        if f.get("kind") not in DECOR_KINDS:
            raise RuntimeError(f"{w}: kind {f.get('kind')!r} is not a frame ({', '.join(DECOR_KINDS)})")
        if not f.get("why"):
            raise RuntimeError(f"{w}: no why")
        lo, hi = (np.asarray(x, float) for x in f["box"])
        ext = np.sort(np.abs(hi - lo))
        if ext[0] > max_thick or ext[2] > max_m:
            raise RuntimeError(f"{w}: box {ext.round(2).tolist()} m is not a frame on a wall "
                               f"(thickness ≤ {max_thick}, size ≤ {max_m})")
        out.append(dict(f, lo=np.minimum(lo, hi), hi=np.maximum(lo, hi)))
    return out


def in_frame(G: pg.Geo, b: dict, frames: list[dict], min_share: float = 0.8, grow_m: float = 0.05) -> str:
    """The id of the declared frame that holds the blob (≥ min_share of its strong pixels), or ''."""
    if not frames:
        return ""
    y0, y1, x0, x1 = b["box"]
    X = G.xyz[y0:y1][:, np.arange(x0, x1) % G.width].reshape(-1, 3)
    if b.get("mask") is not None:
        X = X[b["mask"].reshape(-1)]
    X = X[np.isfinite(X).all(1)]
    if not len(X):
        return ""
    for f in frames:
        inside = ((X >= f["lo"] - grow_m) & (X <= f["hi"] + grow_m)).all(1).mean()
        if inside >= min_share:
            return str(f["id"])
    return ""


def run(zone_name: str, cfg: dict, pano_dir: Path | None = None, only: list | None = None,
        ref_dir: Path | None = None) -> dict:
    zone = cfg["zones"][zone_name]
    frames = decor_frames(zone, cfg)
    pano_dir = Path(pano_dir) if pano_dir else pg.GAME / "assets" / "pano"
    pano_of = pg.viewpoints()
    res = {"blobs": [], "fail": [], "_P": {}, "_G": {}}
    for v in zone["viewpoints"]:
        if only and v not in only:
            continue
        f = pano_dir / f"{pano_of[v]}.jpg"
        if not f.exists():
            continue
        G = pg.load(v)
        P = pg.load_pano(f, G.width)
        res["_P"][v], res["_G"][v] = P, G
        rf = Path(ref_dir) / f"{pano_of[v]}.jpg" if ref_dir else None
        ref = pg.load_pano(rf, G.width) if rf is not None and rf.exists() else None
        for b in find_blobs(P, G, cfg, ref):
            b["decor"] = in_frame(G, b, frames)
            b.pop("mask", None)
            b["bad"] = not om._accepted(zone, "extra", v) and not _accepted_at(zone, b) and not b["decor"]
            res["blobs"].append(b)
            if b["bad"]:
                res["fail"].append(f"{v}: something on a plain surface ({b['surface'].split('/')[-1]}) at yaw "
                                   f"{b['yaw']:.0f}°, pitch {b['pitch']:+.0f}°, {b['w_deg']:.1f}×{b['h_deg']:.1f}°")
    return res


def _accepted_at(zone: dict, b: dict) -> bool:
    """accepted: {what: extra, where: VP, yaw: …, pitch: …} — one explained blob (± 3°)."""
    for a in zone.get("accepted") or []:
        if a.get("what") == "extra" and a.get("where") == b["vp"] and "yaw" in a:
            dy = (float(a["yaw"]) - b["yaw"] + 180) % 360 - 180
            if abs(dy) <= 3 and abs(float(a.get("pitch", 0)) - b["pitch"]) <= 3:
                return True
    return False


def sheet(res: dict, out: Path, only_bad: bool = True, limit: int = 40, decor: bool = False) -> int:
    """only_bad: the listed blobs; decor: the declared frames instead (for the look against spec v2.1-D)."""
    cells = []
    for b in res["blobs"][: limit * 3]:
        if decor and not b.get("decor"):
            continue
        if not decor and only_bad and not b["bad"]:
            continue
        P = res["_P"][b["vp"]]
        y0, y1, x0, x1 = b["box"]
        m = int(1.5 * P.shape[1] / 360)
        cols = np.arange(x0 - m, x1 + m) % P.shape[1]
        crop = P[max(0, y0 - m):min(P.shape[0], y1 + m)][:, cols].astype(np.uint8).copy()
        im = Image.fromarray(crop)
        im.thumbnail((300, 300))
        if im.width < 120:
            im = im.resize((im.width * 3, im.height * 3), Image.NEAREST)
            im.thumbnail((300, 300))
        cells.append((im, f"{b['vp']} yaw {b['yaw']:.0f} pitch {b['pitch']:+.0f}",
                      f"{b['w_deg']:.1f}x{b['h_deg']:.1f}° on {b['surface'].split('/')[-1][:24]}", b["bad"]))
        if len(cells) >= limit:
            break
    return om.write_sheet(cells, out)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--zone", default="zone2")
    ap.add_argument("--pano-dir", default="")
    ap.add_argument("--config", default=str(om.CONFIG))
    ap.add_argument("--only", default="")
    ap.add_argument("--json", default="")
    ap.add_argument("--sheet", default="")
    ap.add_argument("--ref-dir", default="", help="blockout renders the painting was made over (their own light "
                    "and shadow edges are expected)")
    a = ap.parse_args()
    cfg = om.load_config(Path(a.config))
    try:
        res = run(a.zone, cfg, Path(a.pano_dir) if a.pano_dir else None, a.only.split(",") if a.only else None,
                  Path(a.ref_dir) if a.ref_dir else None)
    except (FileNotFoundError, KeyError, RuntimeError) as e:
        print(f"flat_check: setup error: {e}")
        return 2
    print(f"== flat_check {a.zone}")
    for b in res["blobs"]:
        print(f"  {'BAD ' if b['bad'] else 'expl'} {b['vp']:11s} yaw {b['yaw']:5.1f}° pitch {b['pitch']:+5.1f}° "
              f"{b['w_deg']:4.1f}×{b['h_deg']:4.1f}° on {b['surface']}{' — рамка ' + b['decor'] if b.get('decor') else ''}")
    if a.sheet:
        sheet(res, Path(a.sheet))
    if a.json:
        Path(a.json).write_text(json.dumps(res["blobs"], ensure_ascii=False, indent=1))
    print(f"\nflat_check: {'НЕ ГОДНО' if res['fail'] else 'годно'} — {len(res['fail'])} place(s)")
    return 1 if res["fail"] else 0


if __name__ == "__main__":
    sys.exit(main())
