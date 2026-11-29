#!/usr/bin/env python3
"""Visibility check of active objects in the rendered art (designer.md п. 3.4, spec 5.2 «критерий приёмки», решение 9).

1. Panoramas: for every hotspot of every viewpoint (world/hotspots.yaml, angles from pano_anchors.yaml) the mean
   luminance (Pillow "L") inside the object's circle vs the ring around it on the equirect panorama, and its angular
   size. WARN when |ΔL| < 25 % or the zone is under 48 dp (≈ 9 dp per degree at FOV 90° in an 800 dp landscape).
2. PIER-01 scene (art_src/ids/cu_pier_scene_v14_id.png): top of the coat ≥ 25 % brighter than the boards, the damp
   underside (coat_hem) ≥ 25 % darker than the top, the oilskin and the sou'wester darker than the coat, the dry strip
   under the eave brighter than the boards. FAIL (exit 1) when an acceptance criterion is not met.

Usage: python3 game/tools/contrast_check.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
DATA = GAME / "data" / "world"
MIN_DL = 0.25
DP_PER_DEG = 9.0


def lum(path: Path) -> np.ndarray:
    return np.asarray(Image.open(path).convert("L"), dtype=np.float32)


def rel(a: float, b: float) -> float:
    return abs(a - b) / max(a, b, 1.0)


def pano_check() -> int:
    anchors = yaml.safe_load((DATA / "pano_anchors.yaml").read_text(encoding="utf-8"))["viewpoints"]
    vps = {v["id"]: v for v in yaml.safe_load((DATA / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]}
    warns = 0
    for vid, vp in vps.items():
        p = GAME / "assets" / "pano" / f"{vp['panorama']}.jpg"
        if not p.exists() or vid not in anchors:
            continue
        L = lum(p)
        h, w = L.shape
        for hid in vp.get("hotspots", []):
            a = anchors[vid]["anchors"].get(hid)
            if not a:
                continue
            yaw, pitch, size = math.radians(a["yaw"]), math.radians(a["pitch"]), max(a["size_deg"], 1.0)
            r = math.radians(size / 2)
            # pixels of a box around the object, angular distance to its centre
            span = math.degrees(r * 2.0) / 360.0 * w / max(math.cos(math.radians(a["pitch"])), 0.2)
            cu = (0.5 + ((a["yaw"] + 180) % 360 - 180) / 360) * w
            cv = (0.5 - a["pitch"] / 180) * h
            x0, x1 = int(cu - span * 1.2), int(cu + span * 1.2)
            y0, y1 = max(0, int(cv - span * 1.0)), min(h, int(cv + span * 1.0))
            xs = np.arange(x0, x1) % w
            ys = np.arange(y0, y1)
            yy, xx = np.meshgrid(ys, xs, indexing="ij")
            py = (0.5 - (yy + 0.5) / h) * math.pi
            px = ((xx + 0.5) / w - 0.5) * 2 * math.pi
            d = np.arccos(np.clip(np.sin(py) * math.sin(pitch) + np.cos(py) * math.cos(pitch) * np.cos(px - yaw), -1, 1))
            sub = L[yy, xx]
            inner = sub[d <= r]
            ring = sub[(d > r) & (d <= r * 1.8)]
            if inner.size == 0 or ring.size == 0:
                continue
            dl = rel(float(inner.mean()), float(ring.mean()))
            small = size * DP_PER_DEG < 48
            flag = "WARN" if dl < MIN_DL or small else "ok  "
            warns += flag == "WARN"
            print(f"{flag} {vid:11s} {hid:22s} ΔL {dl * 100:5.1f} %  size {size:5.1f}° ({size * DP_PER_DEG:4.0f} dp)"
                  + ("  < 48 dp" if small else "") + ("  low contrast" if dl < MIN_DL else ""))
    return warns


def pier_check() -> int:
    ids = GAME / "art_src" / "ids"
    asset = "cu_pier_scene_v14"
    if not (ids / f"{asset}_id.png").exists():
        print("pier: no ID pass (tools/render_closeups.sh)")
        return 0
    legend = json.loads((ids / f"{asset}_id.json").read_text())["ids"]
    idimg = np.asarray(Image.open(ids / f"{asset}_id.png").convert("RGB")).astype(np.int16)
    L = np.asarray(Image.open(GAME / "assets" / "cu" / f"{asset}.jpg").convert("L").resize((idimg.shape[1], idimg.shape[0])), dtype=np.float32)

    def mean(oid: str) -> float:
        m = np.abs(idimg - np.array(legend[oid], dtype=np.int16)).sum(axis=2) <= 9
        return float(L[m].mean()) if m.any() else float("nan")

    v = {k: mean(k) for k in legend}
    fails = 0
    crit = [
        ("top of the coat ≥ 25 % brighter than the boards", (v["coat"] - v["boards"]) / v["coat"] >= MIN_DL),
        ("damp underside ≥ 25 % darker than the top", (v["coat"] - v["coat_hem"]) / v["coat"] >= MIN_DL),
        ("oilskin darker than the coat", v["oilskin"] < v["coat"]),
        ("sou'wester darker than the coat", v["sou_wester"] < v["coat"]),
        ("dry strip under the eave brighter than the boards", v["eave_dry"] > v["boards"]),
    ]
    print("pier scene mean L: " + ", ".join(f"{k} {x:.0f}" for k, x in sorted(v.items())))
    for name, ok in crit:
        print(("ok   " if ok else "FAIL ") + "pier: " + name)
        fails += not ok
    return fails


def main() -> int:
    warns = pano_check()
    fails = pier_check()
    print(f"contrast_check: {warns} panorama warning(s), {fails} PIER-01 acceptance failure(s)")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
