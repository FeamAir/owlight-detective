#!/usr/bin/env python3
"""Touch zones and point thumbnails of the PIER-01 scene from the ID pass of the 3D blockout (designer.md п. 0, 1.5, 1.6).

Input (written by tools/render_closeups.sh): game/art_src/ids/<asset>_id.png + <asset>_id.json (obj_id → flat colour)
and the beauty render game/assets/cu/<asset>.jpg.
Output:
  game/data/puzzles/layouts.yaml   rect of every object of PZ-PIER-01 rewritten in place (comments kept);
                                    the zone is the bbox of the object's pixels; scattered things (leaves) — the
                                    densest window; coat/coat_hem at least 56 dp high (the hem grows down onto the
                                    boards — «притяжение тапа»), the rest at least 48 dp
  game/assets/cu/thumbs/<thumb>.png 192×192 cut-out of the render around the detail: outside the detail darkened by
                                    60 %, the detail outlined with the pen (LAMP), so two things never look alike
Prints ZONE<48dp for zones the engine would have to widen.

Zone 2 (house close-ups): --zones-yaml cu_hall_ cu_liv_ … — every ID pass whose asset starts with one of the prefixes
gives the touch zone (bbox in fractions of the 1600×720 frame) of every part seen in it (obj_id of blockout_house.gd:
clock_dial, tile_socket_N, cup_gap, ring_lock, bell_flag_dropped, cup, blotter, jar_empty, …) →
game/data/world/cu_zones.yaml (generated) for the puzzle and inspection screens (programmer B). Parts under 48 dp
are listed with small: true (the engine widens the touch zone).

Usage: python3 game/tools/cu_zones.py [--asset cu_pier_scene_v14] [--puzzle PZ-PIER-01]
       python3 game/tools/cu_zones.py --zones-yaml cu_hall_ cu_corr_ cu_liv_ cu_din_ cu_kit_ cu_study_
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageFilter

GAME = Path(__file__).resolve().parent.parent
IDS = GAME / "art_src" / "ids"
CU = GAME / "assets" / "cu"
THUMBS = CU / "thumbs"
LAYOUTS = GAME / "data" / "puzzles" / "layouts.yaml"
BASE_W, BASE_H = 1600.0, 720.0
LAMP = (242, 201, 138)
THUMB_PX = 192
IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=false\n'


def masks(asset: str) -> tuple[dict, tuple[int, int]]:
    legend = json.loads((IDS / f"{asset}_id.json").read_text())
    img = np.asarray(Image.open(IDS / f"{asset}_id.png").convert("RGB")).astype(np.int16)
    out = {}
    for oid, col in legend["ids"].items():
        d = np.abs(img - np.array(col, dtype=np.int16)).sum(axis=2)
        out[oid] = d <= 9
    return out, (img.shape[1], img.shape[0])


def densest(mask: np.ndarray, fw: float, fh: float) -> tuple[int, int, int, int]:
    """Window (fractions fw × fh of the image) with the most pixels of a scattered object → bbox inside it."""
    h, w = mask.shape
    ww, wh = max(1, int(w * fw)), max(1, int(h * fh))
    ii = np.pad(mask.astype(np.int32).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    best, bx, by = -1, 0, 0
    for y in range(0, h - wh + 1, max(1, h // 60)):
        for x in range(0, w - ww + 1, max(1, w // 120)):
            s = ii[y + wh, x + ww] - ii[y, x + ww] - ii[y + wh, x] + ii[y, x]
            if s > best:
                best, bx, by = s, x, y
    sub = mask[by:by + wh, bx:bx + ww]
    ys, xs = np.nonzero(sub)
    return bx + xs.min(), by + ys.min(), bx + xs.max() + 1, by + ys.max() + 1


def bbox(mask: np.ndarray) -> tuple[int, int, int, int] | None:
    ys, xs = np.nonzero(mask)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def thumb(beauty: Image.Image, mask: np.ndarray, box: tuple[int, int, int, int], dst: Path) -> None:
    w, h = beauty.size
    x0, y0, x1, y1 = box
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    side = max(x1 - x0, y1 - y0) * 1.3
    side = max(side, h * 0.16)
    side = min(side, h)
    l, t = int(max(0, min(w - side, cx - side / 2))), int(max(0, min(h - side, cy - side / 2)))
    crop_box = (l, t, int(l + side), int(t + side))
    pic = beauty.crop(crop_box).convert("RGB")
    m = Image.fromarray((mask[crop_box[1]:crop_box[3], crop_box[0]:crop_box[2]] * 255).astype(np.uint8))
    pic = pic.resize((THUMB_PX, THUMB_PX), Image.LANCZOS)
    m = m.resize((THUMB_PX, THUMB_PX), Image.NEAREST)
    dark = Image.eval(pic, lambda v: int(v * 0.4))
    out = Image.composite(pic, dark, m)
    edge = np.asarray(m.filter(ImageFilter.MaxFilter(5))).astype(np.int16) - np.asarray(m).astype(np.int16)
    arr = np.asarray(out).copy()
    arr[edge > 0] = LAMP
    THUMBS.mkdir(parents=True, exist_ok=True)
    Image.fromarray(arr).save(dst, optimize=True)
    imp = dst.with_name(dst.name + ".import")
    if not imp.exists():
        imp.write_text(IMPORT)


def zones_yaml(prefixes: list[str]) -> int:
    doc = {}
    small = 0
    for js in sorted(IDS.glob("*_id.json")):
        asset = js.name[:-len("_id.json")]
        if not any(asset.startswith(p) for p in prefixes):
            continue
        ms, (w, h) = masks(asset)
        zones = {}
        for oid, m in sorted(ms.items()):
            if m.sum() < 20:
                continue
            x0, y0, x1, y1 = bbox(m)
            z = {"x": round(float(x0) / w, 4), "y": round(float(y0) / h, 4), "w": round(float(x1 - x0) / w, 4), "h": round(float(y1 - y0) / h, 4)}
            if (x1 - x0) / w * BASE_W < 96 or (y1 - y0) / h * BASE_H < 96:
                z["small"] = True
                small += 1
            zones[oid] = z
        doc[asset] = {"size": [w, h], "zones": zones}
    # things the player takes are layers, not in the ID pass (rework 30.11): their zone is the layer's rect
    # (data/world/item_layers.yaml), under the item ID and under the part name the screens used before
    il = GAME / "data" / "world" / "item_layers.yaml"
    if il.exists():
        legacy = {"IT-JAR": "jar_empty", "IT-HAND-MIRROR": "hand_mirror", "IT-POKER": "poker", "IT-STUDY-KEY": "study_key"}
        for iid, ent in ((yaml.safe_load(il.read_text(encoding="utf-8")) or {}).get("items") or {}).items():
            for sh in ent.get("shown_in", []):
                asset = sh.get("closeup")
                if asset not in doc:
                    continue
                x, y, ww, hh = sh["rect"]
                z = {"x": x, "y": y, "w": ww, "h": hh, "layer": sh["image"]}
                if ww * BASE_W < 96 or hh * BASE_H < 96:
                    z["small"] = True
                doc[asset]["zones"][iid] = z
                if iid in legacy:
                    doc[asset]["zones"][legacy[iid]] = dict(z)
    # art pilot 01 (vision designer 4.1): sheets in the world carry their REAL text, written by the engine over the
    # paper (scripts/ui/sheet_text.gd) — RU and EN from the same strings; the paper's place is the render's zone
    for asset, sheets in SHEETS.items():
        if asset in doc:
            doc[asset]["sheets"] = [dict(zone=z, **v) for z, v in sheets.items() if z in doc[asset]["zones"]]
    out = GAME / "data" / "world" / "cu_zones.yaml"
    head = ("# GENERATED by game/tools/cu_zones.py --zones-yaml (ID passes of the house close-ups, tools/render_closeups.sh) —\n"
            "# do not edit. Touch zones of the parts of each close-up: x, y, w, h — fractions of the 1600×720 frame;\n"
            "# small: true — under 48 dp on one side (the engine widens the touch zone). Names = obj_id in blockout_house.gd.\n")
    out.write_text(head + yaml.safe_dump(doc, allow_unicode=True, sort_keys=False, width=140, default_flow_style=None), encoding="utf-8")
    print(f"cu_zones.yaml: {len(doc)} close-ups, {sum(len(v['zones']) for v in doc.values())} zones ({small} under 48 dp)")
    return 0


# paper (obj_id of the blockout) → which text the engine writes on it: title / text — string keys; rot — the
# sheet's tilt in the blockout (degrees, + = counter-clockwise on screen); top — share of the sheet's height above
# the title (the printed emblem); money — amounts get the currency mark as in the viewer (DocumentView.money)
SHEETS = {
    "cu_kit_notices": {"price_list_sheet": {"title": "doc.pricelist.title", "text": "doc.pricelist", "rot": -2.0,
                                            "top": 0.17, "money": True}},
}


LIV03_IDS = ["worker", "sign_board", "wall_clock", "crate_year", "cat", "worker_shadow_left", "two_mugs_one_man",
             "window_reflection", "two_aprons_one_man", "floorboard_seam", "lamp_shadow", "vice_handle"]


def liv03() -> int:
    """PZ-LIV-03 (spec v2.0-E 5.5): where each difference is on the photograph — the union of its pixels in the ID
    passes of the original and the hard copy (photo_workshop_orig / _copy_hard, 1600×1200) → layouts.yaml
    PZ-LIV-03.diffs {x, y, r} (centre and touch radius in fractions of the photo width; r ≥ 0.07 so the zone is
    ≥ 48 dp at 45 % of the screen). The block is rewritten in place, the rest of layouts.yaml is kept."""
    union: dict[str, np.ndarray] = {}
    size = None
    for asset in ("photo_workshop_orig", "photo_workshop_copy_hard"):
        if not (IDS / f"{asset}_id.json").exists():
            print(f"cu_zones --liv03: no ID pass {asset} (tools/render_closeups.sh)")
            return 1
        ms, size = masks(asset)
        for oid in LIV03_IDS:
            if oid in ms:
                union[oid] = union[oid] | ms[oid] if oid in union else ms[oid]
    w, h = size
    lines = ["PZ-LIV-03:", "  diffs:                # GENERATED by tools/cu_zones.py --liv03 from the photo ID passes"]
    missing = []
    zs: dict[str, list[float]] = {}
    for oid in LIV03_IDS:
        m = union.get(oid)
        if m is None or m.sum() < 20:
            missing.append(oid)
            continue
        x0, y0, x1, y1 = bbox(m)
        cx, cy = (x0 + x1) / 2 / w, (y0 + y1) / 2 / h
        r = max((x1 - x0) / 2 / w, (y1 - y0) / 2 / w, 0.07)   # ≥ 48 dp at 45 % of the screen width
        zs[oid] = [cx, cy, r]
    # one tap — one difference: no zone may hold the centre of another (measured as DifferencesLogic.tap does: x, y shares)
    clash = []
    for a_id, (ax, ay, ar) in zs.items():
        for b_id, (bx, by, _br) in zs.items():
            if a_id != b_id:
                d = ((ax - bx) ** 2 + (ay - by) ** 2) ** 0.5
                if d <= ar:
                    zs[a_id][2] = ar = max(d - 0.015, 0.07)
                    if d <= ar:
                        clash.append((a_id, b_id))
    for oid, (cx, cy, r) in zs.items():
        lines.append(f"    {oid + ':':20s} {{ x: {cx:.3f}, y: {cy:.3f}, r: {r:.3f} }}")
    if clash:
        print(f"cu_zones --liv03: differences too close to tell apart by a tap: {clash}")
        missing.append("clash")
    text = LAYOUTS.read_text(encoding="utf-8")
    start = text.index("PZ-LIV-03:")
    end = start + len("PZ-LIV-03:")
    rest = text[end:].split("\n")
    k = 1
    while k < len(rest) and (rest[k].startswith(" ") or rest[k] == ""):
        k += 1
    new = text[:start] + "\n".join(lines) + "\n" + "\n".join(rest[k:])
    LAYOUTS.write_text(new, encoding="utf-8")
    print(f"layouts.yaml PZ-LIV-03: {len(lines) - 2} differences from the photo ID passes" + (f"; MISSING {missing}" if missing else ""))
    return 1 if missing else 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--asset", default="cu_pier_scene_v14")
    ap.add_argument("--puzzle", default="PZ-PIER-01")
    ap.add_argument("--zones-yaml", nargs="+", metavar="PREFIX")
    ap.add_argument("--liv03", action="store_true")
    args = ap.parse_args()
    if args.liv03:
        return liv03()
    if args.zones_yaml:
        return zones_yaml(args.zones_yaml)
    if not (IDS / f"{args.asset}_id.png").exists():
        print(f"cu_zones: no ID pass for {args.asset} (run tools/render_closeups.sh)")
        return 1
    ms, (w, h) = masks(args.asset)
    beauty = Image.open(CU / f"{args.asset}.jpg").convert("RGB").resize((w, h))
    lay = yaml.safe_load(LAYOUTS.read_text(encoding="utf-8"))[args.puzzle]
    strip = float(lay.get("scene", {}).get("strip_px", 170))
    scene_h = BASE_H - strip                      # the scene is drawn into 1600 × (720 − strip)
    rects: dict[str, list[float]] = {}
    problems = 0
    for o in lay["objects"]:
        oid = o["id"]
        if o.get("background"):
            m = ms.get(oid)
            if m is not None and m.any():
                rects[oid] = [0.0, 0.0, 1.0, 1.0]
                bx = densest(m & ~np.logical_or.reduce([v for k, v in ms.items() if k != oid]), 0.16, 0.3)
                thumb(beauty, m, bx, THUMBS / f"{o['thumb']}.png")
            continue
        m = ms.get(oid)
        if m is None or not m.any():
            print(f"ERROR: {oid}: not in the ID pass of {args.asset} (meta obj_id in art_src/blockout.gd)")
            problems += 1
            continue
        bb = bbox(m)
        fill = m.sum() / max(1, (bb[2] - bb[0]) * (bb[3] - bb[1]))
        if (bb[2] - bb[0]) * (bb[3] - bb[1]) > 0.2 * w * h or fill < 0.3:
            bb = densest(m, 0.15, 0.26)           # scattered (leaves): the densest patch is the zone
        x0, y0, x1, y1 = (bb[0] / w, bb[1] / h, bb[2] / w, bb[3] / h)
        min_dp = 56 if oid in ("coat", "coat_hem") else 48
        min_h = min_dp * 2 / scene_h
        min_w = min_dp * 2 / BASE_W
        if y1 - y0 < min_h:
            if oid == "coat_hem":
                y1 = min(1.0, y0 + min_h)            # grows down onto the boards (tap attraction)
            else:
                c = (y0 + y1) / 2
                y0, y1 = max(0.0, c - min_h / 2), min(1.0, c + min_h / 2)
        if x1 - x0 < min_w:
            c = (x0 + x1) / 2
            x0, x1 = max(0.0, c - min_w / 2), min(1.0, c + min_w / 2)
        rects[oid] = [round(x0, 3), round(y0, 3), round(x1 - x0, 3), round(y1 - y0, 3)]
        thumb(beauty, m, bb, THUMBS / f"{o['thumb']}.png")
        if (x1 - x0) * BASE_W < 95 or (y1 - y0) * scene_h < 95:
            print(f"ZONE<48dp {oid}: {(x1 - x0) * BASE_W:.0f}×{(y1 - y0) * scene_h:.0f}")
    # rewrite rect: [...] of each object line, keep everything else
    text = LAYOUTS.read_text(encoding="utf-8")
    out, cur, in_pz = [], None, False
    for line in text.splitlines(keepends=True):
        if re.match(r"^\S", line):
            in_pz = line.startswith(args.puzzle + ":")
        mm = re.match(r"\s*- \{\s*id:\s*([\w-]+)", line)
        if in_pz and mm:
            cur = mm.group(1)
        if in_pz and cur in rects and "rect:" in line:
            r = rects[cur]
            line = re.sub(r"rect:\s*\[[^\]]*\]", "rect: [%.3f, %.3f, %.3f, %.3f]" % tuple(r), line)
        out.append(line)
    LAYOUTS.write_text("".join(out), encoding="utf-8")
    for k, r in rects.items():
        print(f"  {k:12s} {r}")
    print(f"layouts.yaml {args.puzzle}: {len(rects)} zones from the ID pass; thumbnails in {THUMBS.relative_to(GAME)}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
