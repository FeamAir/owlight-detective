#!/usr/bin/env python3
"""Visibility check of active objects in the rendered art (designer.md п. 3.4, spec 5.2 «критерий приёмки», решение 9).

1. Panoramas: for every hotspot of every viewpoint (world/hotspots.yaml, angles from pano_anchors.yaml) the mean
   luminance (Pillow "L") inside the object's circle vs the ring around it on the equirect panorama, and its angular
   size. WARN when |ΔL| < 25 % or the zone is under 48 dp (≈ 9 dp per degree at FOV 90° in an 800 dp landscape).
2. PIER-01 scene (art_src/ids/cu_pier_scene_v14_id.png): top of the coat ≥ 25 % brighter than the boards, the damp
   underside (coat_hem) ≥ 25 % darker than the top, the oilskin and the sou'wester darker than the coat, the dry strip
   under the eave brighter than the boards. FAIL (exit 1) when an acceptance criterion is not met.

3. Interiors (zone 2, designer.md 2026-11-30 1.3 / 1.5) — for every hotspot of an interior viewpoint also:
   «on the light»: mean L of the object ≥ mean L of the screen around it (±50° yaw, ±28° pitch); the same ΔL ≥ 25 %
   after a deuteranopia simulation (Machado 2009 matrix) — flags, rims and tiles must not differ by colour only;
   pitch ≤ +25° (seen at the standard tilt); size — active ≥ 14° from at least one viewpoint, landmark of the room
   ≥ 20° from its entry viewpoint. WARN only.
4. House close-ups (art_src/ids/cu_{hall,corr,liv,din,kit,study}_*_id.png): every part of data/world/cu_zones.yaml
   vs the ring around it, ΔL ≥ 25 % (also after the deuteranopia simulation). WARN only.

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


# Machado et al. 2009, deuteranopia, severity 1.0 (linear RGB)
DEUTAN = np.array([[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]], dtype=np.float32)
LANDMARKS = {"VP-HALL-1": "HS-HALL-CLOCK", "VP-LIV-1": "HS-LIV-FIREPLACE", "VP-DIN-1": "HS-DIN-BUFFET",
             "VP-KIT-1": "HS-KIT-BELLBOARD", "VP-STUDY-1": "HS-STUDY-DESK"}
MIN_ACTIVE_DEG = 14.0
MIN_LANDMARK_DEG = 20.0
MAX_PITCH = 25.0


def lum_deutan(path: Path) -> np.ndarray:
    rgb = np.asarray(Image.open(path).convert("RGB"), dtype=np.float32) / 255.0
    lin = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
    sim = np.clip(lin @ DEUTAN.T, 0, 1)
    srgb = np.where(sim <= 0.0031308, sim * 12.92, 1.055 * sim ** (1 / 2.4) - 0.055)
    return (srgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)) * 255.0


def _ang_region(L: np.ndarray, yaw: float, pitch: float, r_deg: float, box: tuple[float, float] | None = None):
    """Pixels of an equirect image around (yaw, pitch): inner disc (≤ r), ring (r…1.8 r) and, with box, a screen box."""
    h, w = L.shape
    span = max(r_deg * 1.9, box[0] if box else 0) / 360.0 * w / max(math.cos(math.radians(pitch)), 0.2)
    vspan = max(r_deg * 1.9, box[1] if box else 0) / 180.0 * h
    cu = (0.5 + ((yaw + 180) % 360 - 180) / 360) * w
    cv = (0.5 - pitch / 180) * h
    xs = np.arange(int(cu - span), int(cu + span)) % w
    ys = np.arange(max(0, int(cv - vspan)), min(h, int(cv + vspan)))
    yy, xx = np.meshgrid(ys, xs, indexing="ij")
    py = (0.5 - (yy + 0.5) / h) * math.pi
    px = ((xx + 0.5) / w - 0.5) * 2 * math.pi
    y0, p0 = math.radians(yaw), math.radians(pitch)
    d = np.degrees(np.arccos(np.clip(np.sin(py) * math.sin(p0) + np.cos(py) * math.cos(p0) * np.cos(px - y0), -1, 1)))
    sub = L[yy, xx]
    inner = sub[d <= r_deg]
    ring = sub[(d > r_deg) & (d <= r_deg * 1.8)]
    frame = None
    if box:
        dyaw = np.abs(((np.degrees(px) - yaw) + 180) % 360 - 180)
        dpit = np.abs(np.degrees(py) - pitch)
        frame = sub[(dyaw <= box[0]) & (dpit <= box[1])]
    return inner, ring, frame


def interior_check() -> int:
    anchors = yaml.safe_load((DATA / "pano_anchors.yaml").read_text(encoding="utf-8"))["viewpoints"]
    vps = {v["id"]: v for v in yaml.safe_load((DATA / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]}
    warns = 0
    best_size: dict[str, float] = {}
    for vid, vp in vps.items():
        a_vp = anchors.get(vid) or {}
        p = GAME / "assets" / "pano" / f"{vp['panorama']}.jpg"
        if not a_vp.get("interior") or not p.exists():
            continue
        L = lum(p)
        D = lum_deutan(p)
        for hid in vp.get("hotspots", []):
            a = a_vp["anchors"].get(hid)
            if not a:
                continue
            best_size[hid] = max(best_size.get(hid, 0.0), a["size_deg"])
            r = max(a["size_deg"], 1.0) / 2
            inner, ring, frame = _ang_region(L, a["yaw"], a["pitch"], r, (50.0, 28.0))
            dinner, dring, _ = _ang_region(D, a["yaw"], a["pitch"], r)
            if inner.size == 0 or ring.size == 0:
                continue
            msgs = []
            if inner.mean() < frame.mean():
                msgs.append(f"not on the light (L {inner.mean():.0f} < frame {frame.mean():.0f})")
            dd = rel(float(dinner.mean()), float(dring.mean()))
            if dd < MIN_DL:
                msgs.append(f"deuteranopia ΔL {dd * 100:.0f} %")
            if a["pitch"] > MAX_PITCH:
                msgs.append(f"pitch {a['pitch']:.0f}° > +{MAX_PITCH:.0f}°")
            if LANDMARKS.get(vid) == hid and a["size_deg"] < MIN_LANDMARK_DEG:
                msgs.append(f"landmark {a['size_deg']:.1f}° < {MIN_LANDMARK_DEG:.0f}°")
            flag = "WARN" if msgs else "ok  "
            warns += bool(msgs)
            print(f"{flag} interior {vid:11s} {hid:22s} " + ("; ".join(msgs) if msgs else "on the light, deuteranopia ok"))
    for hid, sz in sorted(best_size.items()):
        if sz < MIN_ACTIVE_DEG:
            print(f"WARN interior {hid:22s} at most {sz:.1f}° from any viewpoint (< {MIN_ACTIVE_DEG:.0f}°: the close-up carries it)")
            warns += 1
    return warns


def closeup_parts_check() -> int:
    zf = DATA / "cu_zones.yaml"
    if not zf.exists():
        return 0
    from PIL import ImageFilter
    doc = yaml.safe_load(zf.read_text(encoding="utf-8")) or {}
    ids = GAME / "art_src" / "ids"
    warns = 0
    for asset in doc:
        jp, ip = GAME / "assets" / "cu" / f"{asset}.jpg", ids / f"{asset}_id.png"
        if not jp.exists() or not ip.exists():
            continue
        legend = json.loads((ids / f"{asset}_id.json").read_text())["ids"]
        idimg = np.asarray(Image.open(ip).convert("RGB")).astype(np.int16)
        L = np.asarray(Image.open(jp).convert("L").resize((idimg.shape[1], idimg.shape[0])), dtype=np.float32)
        D = lum_deutan(jp)
        D = np.asarray(Image.fromarray(D.astype(np.uint8)).resize((idimg.shape[1], idimg.shape[0])), dtype=np.float32)
        for oid in doc[asset].get("zones", {}):
            if oid not in legend:
                continue
            m = np.abs(idimg - np.array(legend[oid], dtype=np.int16)).sum(axis=2) <= 9
            if m.sum() < 50:
                continue
            big = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(15))) > 0
            ring = big & ~m
            if ring.sum() < 20:
                continue
            dl, dd = rel(float(L[m].mean()), float(L[ring].mean())), rel(float(D[m].mean()), float(D[ring].mean()))
            if dl < MIN_DL or dd < MIN_DL:
                warns += 1
                print(f"WARN close-up {asset:20s} {oid:18s} ΔL {dl * 100:4.0f} %  deuteranopia {dd * 100:4.0f} %")
    return warns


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
    iw = interior_check()
    cw = closeup_parts_check()
    fails = pier_check()
    print(f"contrast_check: {warns} panorama warning(s), {iw} interior warning(s), {cw} close-up part warning(s), "
          f"{fails} PIER-01 acceptance failure(s)")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
