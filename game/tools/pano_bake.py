#!/usr/bin/env python3
"""Second half of tools/render_panos.sh: cube faces → equirectangular panoramas, map, anchors → YAML.

Input: the directory written by art_src/render_panos.gd (<VP>_<face>.png, map.png, bake.json).
Output:
  game/assets/pano/<panorama>.jpg        equirect 2:1 (contract of scripts/core/pano_math.gd:
                                          u = 0.5 + yaw/360, v = 0.5 - pitch/180, centre = yaw 0)
  game/assets/map/map_grounds.jpg        top view of the zone, north up
  game/data/world/pano_anchors.yaml      yaw/pitch/size_deg of every hotspot, overlay and transition mark
                                          from the 3D scene + viewpoint headings and map positions
  game/data/world/hotspots.yaml, viewpoints.yaml   yaw/pitch/size_deg rewritten in place from the anchors
                                          (comments and layout kept; data_build.py checks they still match)

Several scenes (zone 1 outdoors, zone 2 house — art_src/render_panos.gd --scene=…) are baked one at a time: the
viewpoints of this bake replace theirs in pano_anchors.yaml, the others are kept; the grounds map image comes only
from a bake that rendered map.png. A bake with depth faces (<VP>_<face>_depth.png, render_panos.gd --ao) gets
ambient occlusion multiplied into its faces before the equirect projection (the Compatibility renderer has no SSAO).
An anchor with `locked: true` in pano_anchors.yaml (placed by an artist on a painted panorama) keeps its numbers
through every bake; on painted viewpoints the bake notes unlocked anchors it moved (apply_locks).
A bake with a floor plan (house) also writes data/world/floorplan_f1.json and the pencil floor map
assets/map/map_floor1.png (designer.md 3.2), and the floor position of each of its viewpoints.

Usage: python3 game/tools/pano_bake.py --in DIR [--width 4096] [--quality 84] [--no-images]
"""
from __future__ import annotations

import argparse
import json
import math
import re
import shutil
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
DATA = GAME / "data"
PANO_OUT = GAME / "assets" / "pano"
MAP_OUT = GAME / "assets" / "map"

# must match art_src/render_panos.gd FACES
FACES = {
    "front": ((0, 0, -1), (0, 1, 0)),
    "right": ((1, 0, 0), (0, 1, 0)),
    "back": ((0, 0, 1), (0, 1, 0)),
    "left": ((-1, 0, 0), (0, 1, 0)),
    "up": ((0, 1, 0), (0, 0, 1)),
    "down": ((0, -1, 0), (0, 0, -1)),
}

IMPORT_LOSSY = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=1
compress/lossy_quality=0.82
mipmaps/generate=false
"""


def cube_to_equirect(faces: dict[str, np.ndarray], width: int) -> np.ndarray:
    hgt = width // 2
    s = next(iter(faces.values())).shape[0]
    u = (np.arange(width, dtype=np.float32) + 0.5) / width
    v = (np.arange(hgt, dtype=np.float32) + 0.5) / hgt
    yaw = (u - 0.5) * 2.0 * math.pi
    pitch = (0.5 - v) * math.pi
    yaw, pitch = np.meshgrid(yaw, pitch)
    d = np.stack([np.sin(yaw) * np.cos(pitch), np.sin(pitch), -np.cos(yaw) * np.cos(pitch)], axis=-1)
    out = np.zeros((hgt, width, 3), dtype=np.float32)
    best = np.full((hgt, width), -np.inf, dtype=np.float32)
    for name, (f, up) in FACES.items():
        f = np.array(f, dtype=np.float32)
        up = np.array(up, dtype=np.float32)
        r = np.cross(f, up)
        z = d @ f
        mask = z > best
        best = np.where(mask, z, best)
        sel = mask & (z > 1e-6)
        if not sel.any():
            continue
        ds = d[sel]
        zs = z[sel]
        x = (ds @ r) / zs
        y = (ds @ up) / zs
        px = np.clip((x + 1.0) * 0.5 * s - 0.5, 0, s - 1.001)
        py = np.clip((1.0 - y) * 0.5 * s - 0.5, 0, s - 1.001)
        x0 = np.floor(px).astype(np.int32)
        y0 = np.floor(py).astype(np.int32)
        fx = (px - x0)[:, None]
        fy = (py - y0)[:, None]
        img = faces[name]
        c = (img[y0, x0] * (1 - fx) * (1 - fy) + img[y0, x0 + 1] * fx * (1 - fy)
             + img[y0 + 1, x0] * (1 - fx) * fy + img[y0 + 1, x0 + 1] * fx * fy)
        out[sel] = c
    return np.clip(out, 0, 255).astype(np.uint8)


# ------------------------------------------------------------------ ambient occlusion from the depth faces

AO_FACE = 512           # art_src/render_panos.gd AO_FACE / AO_MARGIN / DEPTH_FAR
AO_MARGIN = 40
DEPTH_FAR = 40.0
AO_RADIUS_M = 0.45      # world radius of the occlusion search
AO_STRENGTH = 0.85
AO_MIN = 0.42           # never darker than this factor (darkest point of the room stays readable)


def decode_depth(path: Path) -> np.ndarray:
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    d = (a[:, :, 0] + a[:, :, 1] / 255.0) / 255.0 * DEPTH_FAR
    sky = (a[:, :, 0] == 255) & (a[:, :, 1] == 255) & (a[:, :, 2] == 0)
    d[sky] = 1e4
    return d


def ao_face(depth: np.ndarray) -> np.ndarray:
    """Occlusion 0…1 of the central AO_FACE² of a widened depth face (horizon-style SSAO on reconstructed points)."""
    h, w = depth.shape
    t = w / AO_FACE                                   # tan of the widened half-angle (the 90° face has tan 1)
    jj, ii = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
    xn = ((jj + 0.5) / w * 2 - 1) * t
    yn = (1 - (ii + 0.5) / h * 2) * t
    P = np.stack([xn * depth, yn * depth, -depth], axis=-1)
    dx = np.zeros_like(P)
    dy = np.zeros_like(P)
    dx[:, 1:-1] = P[:, 2:] - P[:, :-2]
    dy[1:-1] = P[2:] - P[:-2]
    n = np.cross(dx, dy)
    n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
    flip = (n * P).sum(-1) > 0                        # normals towards the camera
    n[flip] *= -1
    occ = np.zeros((h, w), dtype=np.float32)
    k_dirs = 12
    count = 0
    r_px = np.clip(AO_RADIUS_M * AO_FACE / (2.0 * np.maximum(depth, 0.05)), 1.5, AO_MARGIN - 1)
    for k in range(k_dirs):
        a = 2 * math.pi * (k + 0.37) / k_dirs
        for frac in (0.35, 0.7, 1.0):
            oj = np.clip(np.round(jj + np.cos(a) * r_px * frac).astype(np.int32), 0, w - 1)
            oi = np.clip(np.round(ii + np.sin(a) * r_px * frac).astype(np.int32), 0, h - 1)
            v = P[oi, oj] - P
            dist = np.linalg.norm(v, axis=-1) + 1e-6
            cosv = (v * n).sum(-1) / dist
            fall = np.clip(1.0 - dist / (AO_RADIUS_M * 1.6), 0.0, 1.0)
            occ += np.clip(cosv - 0.15, 0.0, 1.0) * fall
            count += 1
    occ /= count
    occ[depth > 1e3] = 0.0
    m = AO_MARGIN
    return occ[m:-m, m:-m] if m else occ


def apply_ao(faces: dict, src: Path, vp: str) -> bool:
    if not all((src / f"{vp}_{f}_depth.png").exists() for f in FACES):
        return False
    for f in FACES:
        occ = ao_face(decode_depth(src / f"{vp}_{f}_depth.png"))
        s = faces[f].shape[0]
        im = Image.fromarray(np.clip(occ * 255, 0, 255).astype(np.uint8)).resize((s, s), Image.BILINEAR)
        from PIL import ImageFilter
        im = im.filter(ImageFilter.GaussianBlur(radius=max(1, s // 400)))
        k = np.clip(1.0 - AO_STRENGTH * np.asarray(im, dtype=np.float32) / 255.0 * 1.6, AO_MIN, 1.0)
        faces[f] = faces[f] * k[:, :, None]
    return True


def write_import(path: Path) -> None:
    imp = path.with_name(path.name + ".import")
    if not imp.exists():
        imp.write_text(IMPORT_LOSSY, encoding="utf-8")


# ------------------------------------------------------------------ YAML rewriting

NUM = r"-?\d+(?:\.\d+)?"


def fmt(x: float) -> str:
    r = round(x, 1)
    return str(int(r)) if r == int(r) else f"{r:.1f}"


def set_nums(line: str, vals: dict) -> str:
    for k, v in vals.items():
        line = re.sub(rf"(\b{k}:\s*){NUM}", lambda m: m.group(1) + fmt(v), line, count=1)
    return line


def rewrite_hotspots(text: str, anchors: dict) -> tuple[str, int]:
    out, n = [], 0
    cur_id = cur_vp = cur_anchor = None
    for line in text.splitlines(keepends=True):
        m = re.match(r"\s*- id:\s*(HS-[\w-]+)", line)
        if m:
            cur_id, cur_vp, cur_anchor = m.group(1), None, None
        m = re.match(r"\s*vp:\s*(VP-[\w-]+)", line)
        if m and cur_id:
            cur_vp = m.group(1)
        m = re.match(r"\s*anchor:\s*(HS-[\w-]+)", line)     # a twin zone names the scene's anchor
        if m and cur_id:
            cur_anchor = m.group(1)
        if cur_id and cur_vp and re.match(r"\s*pos:\s*\{", line):
            a = anchors.get(cur_vp, {}).get(cur_anchor or cur_id)
            if a:
                new = set_nums(line, {"yaw": a["yaw"], "pitch": a["pitch"], "size_deg": a["size_deg"]})
                n += new != line
                line = new
        m = re.search(r"visible_from:\s*\[\s*\{\s*vp:\s*(VP-[\w-]+)", line)
        if m and cur_id:
            a = anchors.get(m.group(1), {}).get(cur_id)
            if a:
                new = set_nums(line, {"yaw": a["yaw"], "pitch": a["pitch"]})
                n += new != line
                line = new
        out.append(line)
    return "".join(out), n


def rewrite_viewpoints(text: str, anchors: dict) -> tuple[str, int]:
    out, n = [], 0
    cur = None
    for line in text.splitlines(keepends=True):
        m = re.match(r"\s*- id:\s*(VP-[\w-]+)", line)
        if m:
            cur = m.group(1)
        if cur:
            for m in re.finditer(r"\{\s*to:\s*(VP-[\w-]+)", line):
                a = anchors.get(cur, {}).get(f"exit:{cur}>{m.group(1)}")
                if a:
                    # only the part of the line belonging to this mapping
                    start = m.start()
                    end = line.find("}", start)
                    seg = set_nums(line[start:end], {"yaw": a["yaw"], "pitch": a["pitch"]})
                    if seg != line[start:end]:
                        n += 1
                    line = line[:start] + seg + line[end:]
            m = re.search(r"\{\s*id:\s*([\w-]+),\s*kind:", line)
            if m:
                a = anchors.get(cur, {}).get(m.group(1))
                if a:
                    new = set_nums(line, {"yaw": a["yaw"], "pitch": a["pitch"], "size_deg": a["size_deg"]})
                    n += new != line
                    line = new
        out.append(line)
    return "".join(out), n


ANCHOR_KEYS = ("yaw", "pitch", "size_deg")
MOVE_NOTE_DEG = 0.5   # an unlocked anchor on a painted viewpoint moved by more than this → a note to lock it


def painted_vps(pano_name: dict) -> set:
    """Viewpoints whose panorama is painted by an artist (art_src/painted/<panorama>.jpg)."""
    return {vp for vp, name in pano_name.items() if name and (GAME / "art_src" / "painted" / f"{name}.jpg").exists()}


def apply_locks(old_vps: dict, new_vps: dict, painted: set = frozenset()) -> list[str]:
    """Anchors marked `locked: true` in the previous pano_anchors.yaml keep their yaw/pitch/size_deg and the flag:
    an artist placed them on the painted panorama, the blockout must not move them (QA zone4-blockout-r1,
    HS-STUDY-TERRACE). Applied after the painted/<VP>_anchors.json overrides, so a lock wins over everything.
    A locked anchor the blockout no longer has stays as it was. On painted viewpoints an unlocked anchor that the
    bake moved is reported (a hint to lock it), not kept. Changes new_vps in place; returns the messages."""
    msgs = []
    for vp, e in new_vps.items():
        old_anc = ((old_vps.get(vp) or {}).get("anchors")) or {}
        anc = e.setdefault("anchors", {})
        for aid, oa in old_anc.items():
            if not (isinstance(oa, dict) and oa.get("locked")):
                continue
            na = anc.get(aid)
            kept = {k: oa[k] for k in ANCHOR_KEYS if k in oa}
            if na is None:
                anc[aid] = {**kept, "locked": True}
                msgs.append(f"{vp}: {aid} locked, not in the blockout any more — kept as it was")
                continue
            if any(k in na and abs(float(na[k]) - float(kept[k])) > 1e-6 for k in kept):
                msgs.append(f"{vp}: {aid} locked — kept {kept}, the blockout has "
                            f"{ {k: na[k] for k in ANCHOR_KEYS if k in na} }")
            na.update(kept)
            na["locked"] = True
        if vp in painted:
            for aid, na in anc.items():
                oa = old_anc.get(aid)
                if na.get("locked") or not isinstance(oa, dict):
                    continue
                d = max((abs((float(na[k]) - float(oa[k]) + 180.0) % 360.0 - 180.0) for k in ("yaw", "pitch")
                         if k in na and k in oa), default=0.0)
                if d > MOVE_NOTE_DEG:
                    msgs.append(f"note: {vp} has a painted panorama — {aid} moved by {d:.1f}° from the blockout; "
                                f"if an artist placed it, set `locked: true` on it in pano_anchors.yaml")
    return msgs


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="src", required=True)
    ap.add_argument("--width", type=int, default=4096)
    ap.add_argument("--quality", type=int, default=84)
    ap.add_argument("--no-images", action="store_true")
    args = ap.parse_args()
    src = Path(args.src)
    bake = json.loads((src / "bake.json").read_text(encoding="utf-8"))
    vps_yaml = yaml.safe_load((DATA / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
    pano_name = {v["id"]: v.get("panorama") for v in vps_yaml}

    anchors = {vp: e["anchors"] for vp, e in bake["viewpoints"].items()}
    problems = [f"{vp}: {aid} occluded by {a['occluded_by']}" for vp, e in anchors.items() for aid, a in e.items() if a["occluded_by"]]

    pa_path = DATA / "world" / "pano_anchors.yaml"
    old = yaml.safe_load(pa_path.read_text(encoding="utf-8")) if pa_path.exists() else {}
    if not args.no_images:
        PANO_OUT.mkdir(parents=True, exist_ok=True)
        for vp in bake["viewpoints"]:
            faces = {}
            for f in FACES:
                p = src / f"{vp}_{f}.png"
                if not p.exists():
                    break
                faces[f] = np.asarray(Image.open(p).convert("RGB"), dtype=np.float32)
            if len(faces) != 6:
                continue
            if apply_ao(faces, src, vp):
                print(f"{vp}: ambient occlusion from the depth faces")
            # viewpoints.yaml wins; the blockout marker's meta panorama names a new point (zone 5) or a day twin
            name = pano_name.get(vp) if not bake["viewpoints"][vp].get("variant_of") else None
            name = name or bake["viewpoints"][vp].get("panorama")
            if not name:
                print(f"warning: {vp} has no panorama in viewpoints.yaml, skipped")
                continue
            eq = cube_to_equirect(faces, args.width)
            dst = PANO_OUT / f"{name}.jpg"
            painted = GAME / "art_src" / "painted" / f"{name}.jpg"
            if painted.exists():
                # art pilot 02 (brief 34): an AI-painted panorama over this blockout wins; the render is only its skeleton
                shutil.copyfile(painted, dst)
                write_import(dst)
                print(f"{dst.relative_to(GAME)}  painted panorama kept (art_src/painted/{painted.name})")
                continue
            Image.fromarray(eq).save(dst, quality=args.quality, optimize=True, progressive=True)
            write_import(dst)
            print(f"{dst.relative_to(GAME)}  {eq.shape[1]}x{eq.shape[0]}  {dst.stat().st_size // 1024} KB")
        import render_guard
        if (src / "map.png").exists() and render_guard.is_protected("assets/map/map_grounds.jpg"):
            print("assets/map/map_grounds.jpg  painted map kept (art_src/painted/protected.txt)")
        elif (src / "map.png").exists():
            MAP_OUT.mkdir(parents=True, exist_ok=True)
            dst = MAP_OUT / "map_grounds.jpg"
            Image.open(src / "map.png").convert("RGB").save(dst, quality=86, optimize=True)
            write_import(dst)
            print(f"{dst.relative_to(GAME)}  {dst.stat().st_size // 1024} KB")

    # anchors file (generated; data_build.py reads it): this bake's viewpoints replace theirs, the rest are kept
    new_map = {"image": "map_grounds", **{k: bake["map"][k] for k in ("size_px", "center_m", "px_per_m")}}
    doc = {"generated_by": "game/tools/render_panos.sh from game/art_src/slice01_blockout.tscn and house_blockout.tscn",
           "map": new_map if (src / "map.png").exists() or not old.get("map") else old["map"], "viewpoints": {}}
    for vp, e in (old.get("viewpoints") or {}).items():
        if vp not in bake["viewpoints"]:
            doc["viewpoints"][vp] = e
    floor = write_floorplan(bake, bake["floorplan"]) if bake.get("floorplan") else {}
    for fk in ("floorplan_f2", "floorplan_f3", "floorplan_basement"):   # zone 3: floor 2 (f2); zone 7: the attic (f3); zone 10: the basement
        if bake.get(fk):
            floor.update(write_floorplan(bake, bake[fk]))
    for vp, e in bake["viewpoints"].items():
        if e.get("variant_of"):                     # a day twin (zone 5 A5): same place as its viewpoint, no anchors
            continue
        m = bake["map"]["viewpoints"].get(vp, {})
        doc["viewpoints"][vp] = {
            "heading": e["heading"], "interior": e["interior"],
            "map": {"u": m.get("u"), "v": m.get("v")},
            "anchors": {aid: {"yaw": a["yaw"], "pitch": a["pitch"], "size_deg": a["size_deg"]} for aid, a in sorted(e["anchors"].items())},
        }
        if vp in floor:
            doc["viewpoints"][vp]["floor"] = floor[vp]
    doc["viewpoints"] = dict(sorted(doc["viewpoints"].items()))
    # brief 38: a viewpoint with an AI-painted panorama — touch zones moved onto where the painting put the thing
    # (art_src/painted/<VP>_anchors.json: {"<anchor id>": {"yaw": …, "pitch": …, "size_deg": …}}, checked by eye)
    for vp, e in doc["viewpoints"].items():
        ov = GAME / "art_src" / "painted" / f"{vp}_anchors.json"
        if ov.exists():
            for aid, a in json.loads(ov.read_text(encoding="utf-8")).items():
                if aid in e["anchors"]:
                    e["anchors"][aid].update({k: a[k] for k in ("yaw", "pitch", "size_deg") if k in a})
                    print(f"{vp}: {aid} moved to the painting {a}")
    for msg in apply_locks(old.get("viewpoints") or {}, doc["viewpoints"], painted_vps(pano_name)):
        print(msg)
    anchors = {vp: e["anchors"] for vp, e in doc["viewpoints"].items()}
    header = ("# GENERATED by game/tools/render_panos.sh (3D blockouts game/art_src/slice01_blockout.tscn, house_blockout.tscn) — do not edit.\n"
              "# yaw/pitch/size_deg of hotspots, overlays and transition marks as seen from each viewpoint;\n"
              "# heading — world direction of the viewpoint's yaw 0 (clockwise from north); map — position on the zone map (0..1).\n"
              "# hotspots.yaml / viewpoints.yaml are rewritten from this file; data_build.py fails if they diverge.\n"
              "# The one hand edit allowed: `locked: true` on an anchor an artist placed on a painted panorama — the bake\n"
              "# then keeps its yaw/pitch/size_deg (tools/pano_bake.py apply_locks).\n")
    (DATA / "world" / "pano_anchors.yaml").write_text(header + yaml.safe_dump(doc, allow_unicode=True, sort_keys=False, width=140), encoding="utf-8")

    hp = DATA / "world" / "hotspots.yaml"
    t, n1 = rewrite_hotspots(hp.read_text(encoding="utf-8"), anchors)
    hp.write_text(t, encoding="utf-8")
    vpp = DATA / "world" / "viewpoints.yaml"
    t, n2 = rewrite_viewpoints(vpp.read_text(encoding="utf-8"), anchors)
    vpp.write_text(t, encoding="utf-8")
    print(f"pano_anchors.yaml written; updated {n1} hotspot and {n2} viewpoint lines")
    for p in problems:
        print("OCCLUDED:", p)
    return 1 if problems else 0


# ------------------------------------------------------------------ floor plan (designer.md 3.2)

FLOOR_PX_PER_M = 24
FLOOR_MARGIN_M = 1.5
FLOOR_TINT = {"hall": (140, 135, 124), "liv": (94, 100, 80), "din": (110, 60, 58), "pass": (170, 160, 140),
              "kit": (190, 180, 160), "corr": (122, 114, 102), "study": (74, 82, 52),
              "gal": (120, 96, 80), "jul": (106, 100, 86), "archive": (118, 104, 84),
              "cellar": (128, 118, 100), "boiler": (96, 84, 72), "passages": (84, 70, 58)}
INK_RGB = (52, 56, 66)
OPEN_TINT = (112, 92, 70)            # a closed room once opened (map overlays): warm, like the gallery


def write_floorplan(bake: dict, fp: dict) -> dict:
    """floorplan_<page>.json (rooms, doors, windows, stairs, landmarks, viewpoints in image fractions u/v) + the pencil
    image assets/map/map_floor<N>.png; page = fp["floor"] (f1 ground floor, f2 — zone 3 second floor). A viewpoint is
    on the page whose level its eye stands on. Returns {vp: {page, u, v}} for pano_anchors.yaml."""
    from PIL import ImageDraw
    page = fp.get("floor", "f1")
    level = float(fp.get("level_y") or 0.0)
    xs = [p[0] for r in fp["rooms"] for p in r["poly"]]
    zs = [p[1] for r in fp["rooms"] for p in r["poly"]]
    x0, x1 = min(xs) - FLOOR_MARGIN_M, max(xs) + FLOOR_MARGIN_M
    z0, z1 = min(zs) - FLOOR_MARGIN_M, max(zs) + FLOOR_MARGIN_M
    W, H = int((x1 - x0) * FLOOR_PX_PER_M), int((z1 - z0) * FLOOR_PX_PER_M)

    def px(x: float, z: float) -> tuple[float, float]:
        return ((x - x0) * FLOOR_PX_PER_M, (z - z0) * FLOOR_PX_PER_M)

    rng = np.random.default_rng(7)
    img = Image.new("RGB", (W, H), (237, 229, 207))
    dr = ImageDraw.Draw(img, "RGBA")
    for gx in range(0, W, 24):                                     # squared paper
        dr.line([(gx, 0), (gx, H)], fill=(160, 170, 180, 40), width=1)
    for gy in range(0, H, 24):
        dr.line([(0, gy), (W, gy)], fill=(160, 170, 180, 40), width=1)

    def pencil(a, b, width=2, col=INK_RGB, alpha=220):
        """A wobbly pencil stroke: two slightly offset passes."""
        for k in range(2):
            n = max(2, int(math.dist(a, b) / 18))
            pts = []
            for i in range(n + 1):
                t = i / n
                j = rng.normal(0, 0.7, 2) if 0 < i < n else rng.normal(0, 0.35, 2)
                pts.append((a[0] + (b[0] - a[0]) * t + j[0], a[1] + (b[1] - a[1]) * t + j[1]))
            dr.line(pts, fill=col + (alpha if k == 0 else alpha // 3,), width=width, joint="curve")

    rooms = []
    for r in fp["rooms"]:
        poly = [px(p[0], p[1]) for p in r["poly"]]
        tint = FLOOR_TINT.get(r["id"])
        if tint:
            dr.polygon(poly, fill=tint + (40,))
        else:                                                      # closed: hatching
            minx, maxx = min(p[0] for p in poly), max(p[0] for p in poly)
            miny, maxy = min(p[1] for p in poly), max(p[1] for p in poly)
            mask = Image.new("L", (W, H), 0)
            ImageDraw.Draw(mask).polygon(poly, fill=255)
            hatch = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            hd = ImageDraw.Draw(hatch)
            for k in range(int(minx - (maxy - miny)), int(maxx), 14):
                hd.line([(k, maxy), (k + (maxy - miny), miny)], fill=INK_RGB + (60,), width=1)
            img.paste(hatch, (0, 0), Image.composite(hatch, Image.new("RGBA", (W, H)), mask).split()[3])
        rooms.append({"id": r["id"], "name_key": r["name_key"], "state": r["state"],
                      "poly": [[round(p[0] / W, 4), round(p[1] / H, 4)] for p in poly]})
    # walls: every room edge (shared edges drawn twice → slightly heavier, like a sketch); exterior heavier
    for r in fp["rooms"]:
        pts = r["poly"]
        for i in range(len(pts)):
            a, b = pts[i], pts[(i + 1) % len(pts)]
            pencil(px(*a), px(*b), 3)
    # doors: gap in the line + swing arc; key — keyhole; event — palm; boundary — cross
    doors = []
    for d in fp["doors"]:
        c, w_ = d["c"], d["w"]
        if d["ax"] == "x":
            a, b = px(d["at"], c - w_ / 2), px(d["at"], c + w_ / 2)
        else:
            a, b = px(c - w_ / 2, d["at"]), px(c + w_ / 2, d["at"])
        dr.line([a, b], fill=(237, 229, 207), width=9)
        mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        r_ = w_ * FLOOR_PX_PER_M
        if d["kind"] in ("open", "front", "terrace"):                 # swing arc of an openable door
            q = r_ * 0.9
            dr.arc([a[0] - q, a[1] - q, a[0] + q, a[1] + q], 0, 90 if d["ax"] == "z" else 270, fill=INK_RGB + (70,), width=1)
        if d["kind"] == "key":
            dr.ellipse([mid[0] - 4, mid[1] - 7, mid[0] + 4, mid[1] + 1], outline=INK_RGB, width=2)
            dr.polygon([(mid[0] - 3, mid[1] + 1), (mid[0] + 3, mid[1] + 1), (mid[0], mid[1] + 8)], outline=INK_RGB)
        elif d["kind"] == "event":
            dr.ellipse([mid[0] - 6, mid[1] - 6, mid[0] + 6, mid[1] + 6], outline=INK_RGB, width=2)
            for k in range(4):
                dr.line([(mid[0] - 4 + k * 2.7, mid[1] - 2), (mid[0] - 4 + k * 2.7, mid[1] - 10)], fill=INK_RGB, width=2)
        elif d["kind"] == "boundary":
            box = (int(mid[0]) - 7, int(mid[1]) - 7, int(mid[0]) + 8, int(mid[1]) + 8)
            d = {**d, "_unmarked": (box, img.crop(box))}               # for a map overlay that opens this door
            dr.line([(mid[0] - 5, mid[1] - 5), (mid[0] + 5, mid[1] + 5)], fill=INK_RGB, width=2)
            dr.line([(mid[0] - 5, mid[1] + 5), (mid[0] + 5, mid[1] - 5)], fill=INK_RGB, width=2)
        doors.append({**d, "u": round(mid[0] / W, 4), "v": round(mid[1] / H, 4)})
    doors_out = [{k: v for k, v in d.items() if k != "_unmarked"} for d in doors]
    for wdw in fp["windows"]:                                       # windows: thin double line in the wall
        c, w_ = wdw["c"], wdw["w"]
        if wdw["ax"] == "x":
            a, b = px(wdw["at"], c - w_ / 2), px(wdw["at"], c + w_ / 2)
            off = (3, 0)
        else:
            a, b = px(c - w_ / 2, wdw["at"]), px(c + w_ / 2, wdw["at"])
            off = (0, 3)
        dr.line([a, b], fill=(237, 229, 207), width=6)
        for s_ in (-1, 1):
            dr.line([(a[0] + off[0] * s_, a[1] + off[1] * s_), (b[0] + off[0] * s_, b[1] + off[1] * s_)], fill=INK_RGB + (180,), width=1)
    for st in fp.get("stairs", []):                                 # stairs: treads
        sa, sb = px(st["x0"], st["z0"]), px(st["x1"], st["z1"])
        dr.rectangle([sa, sb], outline=INK_RGB + (200,), width=2)
        for k in range(1, 12):
            y = sa[1] + (sb[1] - sa[1]) * k / 12
            dr.line([(sa[0], y), (sb[0], y)], fill=INK_RGB + (140,), width=1)
    for lm in fp.get("landmarks", []):                              # landmark pictograms (shape, not colour)
        cx, cy = px(lm["x"], lm["z"])
        ic = lm["icon"]
        if ic == "clock":
            dr.rectangle([cx - 5, cy - 14, cx + 5, cy + 12], outline=INK_RGB, width=2)
            dr.ellipse([cx - 7, cy - 22, cx + 7, cy - 8], outline=INK_RGB, width=2)
        elif ic == "fireplace":
            dr.rectangle([cx - 14, cy - 8, cx + 14, cy + 8], outline=INK_RGB, width=2)
            dr.arc([cx - 7, cy - 4, cx + 7, cy + 12], 180, 360, fill=INK_RGB, width=2)
        elif ic == "buffet":
            dr.rectangle([cx - 14, cy - 6, cx + 14, cy + 6], outline=INK_RGB, width=2)
            for k in range(5):
                dr.ellipse([cx - 12 + k * 5, cy - 3, cx - 9 + k * 5, cy], outline=INK_RGB, width=1)
        elif ic == "bell":
            dr.pieslice([cx - 9, cy - 9, cx + 9, cy + 9], 180, 360, outline=INK_RGB, width=2)
            dr.line([(cx - 10, cy), (cx + 10, cy)], fill=INK_RGB, width=2)
        elif ic == "owl":
            dr.ellipse([cx - 7, cy - 10, cx + 7, cy + 10], outline=INK_RGB, width=2)
            dr.ellipse([cx - 5, cy - 6, cx - 1, cy - 2], outline=INK_RGB, width=1)
            dr.ellipse([cx + 1, cy - 6, cx + 5, cy - 2], outline=INK_RGB, width=1)
    vps = {}
    for vp, e in bake["viewpoints"].items():
        # zone 11: a page may hold several levels (the basement: the cellar, the boiler room, the passages below)
        if not e.get("interior") or not any(lv + 1.0 < e["eye"][1] < lv + 2.5 for lv in (fp.get("level_ys") or [level])):
            continue
        if not (x0 <= e["eye"][0] <= x1 and z0 <= e["eye"][2] <= z1):   # zone 5: the chapel is not in the house
            continue
        cx, cy = px(e["eye"][0], e["eye"][2])
        dr.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], outline=INK_RGB + (200,), width=2)
        vps[vp] = {"page": page, "u": round(cx / W, 4), "v": round(cy / H, 4)}
    MAP_OUT.mkdir(parents=True, exist_ok=True)
    # overlays (zone 6, Ida's room): a closed room in its own tint, shown by the map when `when` holds — the room's
    # inside redrawn (paper, squares, tint, viewpoint rings) over the hatching, its walls and doors left to the sheet
    overlays = []
    for ov in fp.get("overlays", []):
        r = next(r for r in fp["rooms"] if r["id"] == ov["room"])
        poly = [px(p[0], p[1]) for p in r["poly"]]
        inner = Image.new("RGB", (W, H), (237, 229, 207))           # RGB: the draw blends the translucent fills
        idr = ImageDraw.Draw(inner, "RGBA")
        for gx in range(0, W, 24):
            idr.line([(gx, 0), (gx, H)], fill=(160, 170, 180, 40), width=1)
        for gy in range(0, H, 24):
            idr.line([(0, gy), (W, gy)], fill=(160, 170, 180, 40), width=1)
        idr.polygon(poly, fill=OPEN_TINT + (40,))
        for vp, v in vps.items():
            cx, cy = v["u"] * W, v["v"] * H
            idr.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], outline=INK_RGB + (200,), width=2)
        mask = Image.new("L", (W, H), 0)
        ImageDraw.Draw(mask).polygon(poly, fill=255)
        from PIL import ImageFilter
        mask = mask.filter(ImageFilter.MinFilter(9))                   # 4 px inside the walls
        for d in doors:                                                # the room's crossed door: the gap without the cross
            if ov["room"] not in (d.get("a"), d.get("b")) or "_unmarked" not in d:
                continue
            box, snap = d["_unmarked"]
            inner.paste(Image.composite(inner.crop(box), snap, mask.crop(box)), box[:2])   # the sheet's gap, the room's own inside
            mask.paste(255, box)
        inner = inner.convert("RGBA")
        inner.putalpha(mask)
        od = MAP_OUT / f"{ov['image']}.png"
        inner.save(od, optimize=True)
        oimp = od.with_name(od.name + ".import")
        if not oimp.exists():
            oimp.write_text(IMPORT_LOSSY.replace("compress/mode=1", "compress/mode=0"), encoding="utf-8")
        overlays.append({"image": ov["image"], "when": ov["when"], "room": ov["room"]})
    image = f"map_floor{page[1:]}" if page[:1] == "f" and page[1:].isdigit() else f"map_{page}"   # zone 10: map_basement
    dst = MAP_OUT / f"{image}.png"
    img.save(dst, optimize=True)
    imp = dst.with_name(dst.name + ".import")
    if not imp.exists():
        imp.write_text(IMPORT_LOSSY.replace("compress/mode=1", "compress/mode=0"), encoding="utf-8")
    out = {"generated_by": "game/tools/render_panos.sh from game/art_src/house_blockout.tscn (blockout_house.gd ROOMS/DOORS/WINDOWS)",
           "page": page, "image": image, "size_px": [W, H],
           "frame_m": {"x0": x0, "z0": z0, "px_per_m": FLOOR_PX_PER_M}, "level_y": fp.get("level_y"),
           "rooms": rooms, "doors": doors_out,
           "windows": [{**w_, **dict(zip(("u", "v"), [round(v / s, 4) for v, s in zip(px(*((w_["at"], w_["c"]) if w_["ax"] == "x" else (w_["c"], w_["at"]))), (W, H))]))} for w_ in fp["windows"]],
           "stairs": fp.get("stairs", []), "overlays": overlays, "landmarks": [{**lm, "u": round(px(lm["x"], lm["z"])[0] / W, 4), "v": round(px(lm["x"], lm["z"])[1] / H, 4)} for lm in fp.get("landmarks", [])],
           "viewpoints": {vp: {"u": v["u"], "v": v["v"], "heading": bake["viewpoints"][vp]["heading"]} for vp, v in vps.items()}}
    (DATA / "world" / f"floorplan_{page}.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{dst.relative_to(GAME)} {W}x{H}, data/world/floorplan_{page}.json ({len(rooms)} rooms, {len(doors)} doors)")
    return vps


if __name__ == "__main__":
    sys.exit(main())
