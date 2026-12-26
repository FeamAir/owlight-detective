#!/usr/bin/env python3
"""Zone 13 «Обсерватория и обвинение» — the finale (docs/levels/slice-13-spec.md v0.3, 6, 10, 11.2, 18, 19; brief
87, 88, 89): solvers, the pin generator of PZ-OBS-04, data_build checks.

    python3 game/tools/zone13_data.py --report              # the solvers over values/test.yaml and release.yaml
    python3 game/tools/zone13_data.py --gen obs04           # the globe pins of OBS-04 (seeds 10.1 / 10.2) as YAML

The same rules in GDScript: scripts/core/zone13_puzzles.gd (Zone13Puzzles) — tests/test_zone13.gd compares both on
the values.
"""
from __future__ import annotations

import argparse
import copy
import itertools
import json
import math
import random
import re
import sys
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402

LEVELS = ("easy", "normal", "hard")
GAME = Path(__file__).resolve().parent.parent
ROOT = GAME.parent
ZONE13_PUZZLES = ("PZ-OBS-01", "PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04", "PZ-OBS-05", "PZ-CASE-05", "PZ-STUDY-07")
ZONE13_SCREENS = ("obs_eyepiece", "obs_scope", "obs_table", "obs_pins", "obs_crown", "accusation", "gift_box")
MIN_SPACE = 300
SIDES = ("N", "NE", "E", "SE", "S", "SW", "W", "NW")                 # clockwise = sunwise on the rose (6.5)
SIDE_DEG = {s: 45 * i for i, s in enumerate(SIDES)}
# the colour of each sign (signs.yaml) by the name the values use (OBS-03 on hard: the glass, 6.3)
COLOR_NAME = {"owl": "white", "key": "yellow", "gear": "grey", "moon": "blue", "feather": "green",
              "pendulum": "red", "star": "violet", "wave": "light_blue"}
STARS = ("s1", "s2", "s3", "s4", "s5", "s6", "s7")
PHASES = ("new", "waxing_crescent", "first_quarter", "waxing_gibbous", "full", "waning_gibbous", "last_quarter",
          "waning_crescent")
# 6.2–6.6: the spec's table of sizes by level
O02_RINGS = {"easy": ["azimuth"], "normal": ["azimuth", "altitude", "phase"], "hard": ["azimuth", "altitude", "phase"]}
O03_TURNING = {"easy": 2, "normal": 3, "hard": 3}
O04_PINS = {"easy": 10, "normal": 14, "hard": 18}
C05_SLOTS = {"easy": [1, 2, 3], "normal": [1, 2, 3, 4, 5, 6], "hard": [1, 2, 3, 4, 5, 6, 7, 8]}
SOURCE_VIEW = {"easy": "near", "normal": "attach", "hard": "snapshots"}       # C.4 (decision 29)
CHECK = {"easy": "per_step", "normal": "whole", "hard": "whole"}               # decision 76
SUSPECTS = ("felix", "julian", "ida", "veronica", "cord")
CLAIM_TYPES = ("opportunity", "method", "motive")
# the cards that can never be chips (6.6 v0.3, texts 13 п. 2): the summaries of the boards
POOL_EXCLUDE = ("CL-CASE01", "CL-CASE02", "CL-CASE03", "CL-CASE04")
TOL = 0.02                       # OBS-04: a pin «is» a star when it stands within this of it (globe units)
# QA zone 13 r2 К-r2-1: the screens draw the hall painting as it is painted (cu_hall_painting, zone 5): its canvas
# (value_layers.gd HALL_CANVAS of the 1600 × 720 close-up) is wider than high, the moon painted at the upper left.
# star_pos are fractions of that canvas; the table's angles and the globe's figure follow the painted proportions.
PAINT_ASPECT = round(0.4038 * 1600 / (0.636 * 720), 3)     # 1.411 — width : height of the canvas
PAINT_MOON = (0.222, 0.144)                                # the painted moon's centre (fractions of the canvas)
PAINT_MOON_R = 0.10                                        # its radius, of the canvas height
STAR_MOON_GAP = 0.03                                       # a star at least this beyond the moon's edge (of the height)
O04_GAP = 0.064                  # QA zone 13 r1 С-2: two pins at least this apart (≈ 28 px on the screen's globe)
ANG_TOL = 4.0                    # OBS-03: degrees — a pinhole and a star of the projection meet
O03_MARGIN = 0.025               # OBS-03: a star not nearer than this to a ring's edge (spec v0.4 п. 1)
O03_MID_TOL = 0.0015             # OBS-03: a ring's edge midway between the neighbouring stars, rounded to 0.001

values = z10.values


def _signs(data_dir: Path = GAME / "data") -> list[dict]:
    p = data_dir / "world" / "signs.yaml"
    return list((yaml.safe_load(p.read_text(encoding="utf-8")) or {}).get("signs") or [])


def sign_side(signs: list[dict]) -> dict[str, str]:
    return {str(s["id"]): str(s["side"]) for s in signs}


def side_sign(signs: list[dict]) -> dict[str, str]:
    return {str(s["side"]): str(s["id"]) for s in signs}


# ================================================================ PZ-OBS-02 «Азимут и фаза» (6.2, 18.1)

def _vp_pos(vp: str) -> tuple[float, float] | None:
    """The viewpoint's place in the house (art_src/blockout_house.gd VP_POS — read only)."""
    p = GAME / "art_src" / "blockout_house.gd"
    if not p.exists():
        return None
    m = re.search(r'"%s":\s*Vector2\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)' % re.escape(vp), p.read_text(encoding="utf-8"))
    return (float(m.group(1)), float(m.group(2))) if m else None


def room_rect(room: str, data_dir: Path = GAME / "data") -> tuple[float, float, float, float] | None:
    """(x0, x1, z0, z1) of a ground-floor room in metres (world/floorplan_f1.json)."""
    p = data_dir / "world" / "floorplan_f1.json"
    if not p.exists():
        return None
    fp = json.loads(p.read_text(encoding="utf-8"))
    fr, (w, h) = fp["frame_m"], fp["size_px"]
    for r in fp.get("rooms") or []:
        if r.get("id") == room:
            xs = [fr["x0"] + u * w / fr["px_per_m"] for u, _ in r["poly"]]
            zs = [fr["z0"] + v * h / fr["px_per_m"] for _, v in r["poly"]]
            return min(xs), max(xs), min(zs), max(zs)
    return None


def wall_hit(pos: tuple[float, float], yaw: float, rect: tuple[float, float, float, float]) -> str | None:
    """The wall of the room a look along `yaw` from `pos` meets: N / E / S / W (azimuth 0° = north, −z; 90° = east)."""
    x, z = pos
    dx, dz = math.sin(math.radians(yaw)), -math.cos(math.radians(yaw))
    x0, x1, z0, z1 = rect
    best = None
    for wall, t in (("W", (x0 - x) / dx if dx < 0 else None), ("E", (x1 - x) / dx if dx > 0 else None),
                    ("N", (z0 - z) / dz if dz < 0 else None), ("S", (z1 - z) / dz if dz > 0 else None)):
        if t is not None and t > 0 and (best is None or t < best[1]):
            best = (wall, t)
    return best[0] if best else None


FACING = {"N": "S", "S": "N", "E": "W", "W": "E"}


def painting_facing(d: dict | None = None, data_dir: Path = GAME / "data") -> str | None:
    """18.1: the side the painting's wall faces — where the owl, looking out of the frame at the viewer, looks."""
    hs = None
    if d is not None:
        hs = (d.get("hotspots") or {}).get("HS-HALL-PAINTING")
    if hs is None:
        p = data_dir / "world" / "hotspots.yaml"
        raw = yaml.safe_load(p.read_text(encoding="utf-8")) or {}
        hs = next((h for h in raw.get("hotspots") or [] if h.get("id") == "HS-HALL-PAINTING"), None)
    if not hs:
        return None
    pos, rect = _vp_pos(str(hs.get("vp", "VP-HALL-1"))), room_rect("hall", data_dir)
    if pos is None or rect is None:
        return None
    wall = wall_hit(pos, float((hs.get("pos") or {}).get("yaw", 0)), rect)
    return FACING.get(wall or "")


def obs02_answer(vals: dict, lvl: str) -> dict:
    a = dict(values(vals, "PZ-OBS-02", lvl).get("answer") or {})
    rings = list(values(vals, "PZ-OBS-02", lvl).get("rings") or [])
    return {k: a[k] for k in rings if k in a}


def obs02_faults(vals: dict, lvl: str, signs: list[dict], facing: str | None) -> list[str]:
    out = []
    v = values(vals, "PZ-OBS-02", lvl)
    a = v.get("answer") or {}
    rings = list(v.get("rings") or [])
    if rings != O02_RINGS[lvl]:
        out.append(f"rings {rings} ≠ {O02_RINGS[lvl]} (6.2)")
    if sorted(side_sign(signs)) != sorted(SIDES):
        out.append("signs.yaml: one sign on each side N…NW — the azimuth ring (9.1)")
    if facing is None:
        out.append("the painting's wall is not found (HS-HALL-PAINTING, floorplan_f1.json, VP_POS) — 18.1")
    elif sign_side(signs).get(str(a.get("azimuth"))) != facing:
        out.append(f"answer.azimuth {a.get('azimuth')!r}: the painting's wall faces {facing} — the sign of {facing} "
                   f"is {side_sign(signs).get(facing)!r} (6.2, 18.1)")
    hang = FACING.get(facing or "", "")
    if hang and side_sign(signs).get(hang) == a.get("azimuth"):
        out.append("answer.azimuth = the side the painting hangs on (the trap of 6.2)")
    marks = int(v.get("altitude_marks", 0) or 0)
    alt = a.get("altitude")
    if not isinstance(alt, int) or isinstance(alt, bool) or not 1 <= alt <= 6 or alt > marks:
        out.append(f"answer.altitude {alt!r}: whole discs 1…6 within {marks} marks (11.2 п. 2, 18.2)")
    if str(v.get("altitude_rule", "")) != "horizon_to_center":
        out.append("altitude_rule horizon_to_center (6.2, 18.2)")
    moon = (values(vals, "SNAP-HALL-PAINTING", lvl).get("moon") or {}).get("phase")
    if str(a.get("phase")) != str(moon) or str(a.get("phase")) not in PHASES:
        out.append(f"answer.phase {a.get('phase')!r} ≠ the painting's moon {moon!r} (6.2)")
    if list(v.get("phases") or []) != list(PHASES):
        out.append("phases: the eight filters in order (6.2)")
    if str(v.get("source_view", "")) != SOURCE_VIEW[lvl]:
        out.append(f"source_view {v.get('source_view')!r} ≠ {SOURCE_VIEW[lvl]!r} (C.4)")
    if str(v.get("check", "")) != CHECK[lvl]:
        out.append(f"check {v.get('check')!r} ≠ {CHECK[lvl]!r} (decision 76)")
    if bool(v.get("sides_shown")) != (lvl == "easy"):
        out.append("sides_shown: the compass points on the ring — easy only (6.2)")
    st = v.get("start") or {}
    for k in rings:
        if k not in st or st[k] == a.get(k):
            out.append(f"start.{k} {st.get(k)!r}: set and ≠ the answer (6.2)")
    if lvl != "easy" and 8 * marks * len(PHASES) < MIN_SPACE:
        out.append(f"space {8 * marks * len(PHASES)} < {MIN_SPACE}")
    return out


# ================================================================ PZ-OBS-03 «Проекция на карту» (6.3, 10.3)

def star_polar(vals: dict, lvl: str = "normal") -> dict[str, tuple[float, float]]:
    """The painting's stars around the owl's eye: {s: (distance, angle°)} — the angle clockwise from up, as the
    painting is seen (x right, y down)."""
    p = values(vals, "SNAP-HALL-PAINTING", lvl)
    ex, ey = (p.get("eye") or [0.5, 0.5])
    out = {}
    for s, (x, y) in (p.get("star_pos") or {}).items():
        dx, dy = float(x) - float(ex), float(y) - float(ey)
        # QA r2 К-r2-1: the angle as the painting is seen — the canvas is PAINT_ASPECT wide; the distance stays in
        # canvas fractions (ring_bounds, 10.1–10.3; the rings hold the same stars in either measure — painting_faults)
        out[str(s)] = (math.hypot(dx, dy), math.degrees(math.atan2(dx * PAINT_ASPECT, -dy)) % 360.0)
    return out


def painting_faults(vals: dict, lvl: str) -> list[str]:
    """QA r2 К-r2-1: every star clear of the painted moon (radius + STAR_MOON_GAP, in canvas heights); the rings of
    OBS-03 hold the same stars whether the distance is read in canvas fractions or in the painted proportions."""
    out = []
    p = values(vals, "SNAP-HALL-PAINTING", lvl)
    for s, (x, y) in sorted((p.get("star_pos") or {}).items()):
        d = math.hypot((float(x) - PAINT_MOON[0]) * PAINT_ASPECT, float(y) - PAINT_MOON[1])
        if d < PAINT_MOON_R + STAR_MOON_GAP:
            out.append(f"{s} {d:.3f} from the moon's centre — under {PAINT_MOON_R} + {STAR_MOON_GAP} (QA r2 К-r2-1)")
    ex, ey = p.get("eye") or [0.5, 0.5]
    frac = sorted(star_polar(vals, lvl).items(), key=lambda kv: kv[1][0])
    seen = sorted(frac, key=lambda kv: math.hypot((float(p["star_pos"][kv[0]][0]) - ex) * PAINT_ASPECT,
                                                   float(p["star_pos"][kv[0]][1]) - ey))
    rings = obs03_rings(vals, lvl)
    n0, n1 = len(rings[0]), len(rings[0]) + len(rings[1])
    for a, b in ((0, n0), (n0, n1), (n1, len(frac))):
        if {k for k, _ in frac[a:b]} != {k for k, _ in seen[a:b]}:
            out.append("the rings differ between canvas fractions and the painted proportions (QA r2 К-r2-1)")
            break
    return out


def obs03_rings(vals: dict, lvl: str = "normal") -> list[list[str]]:
    """The stars of each ring (inner, middle, outer) by the distance from the eye (ring_bounds)."""
    b = [float(x) for x in values(vals, "PZ-OBS-03", lvl).get("ring_bounds") or [0.2, 0.3]]
    rings: list[list[str]] = [[], [], []]
    for s, (r, _) in sorted(star_polar(vals, lvl).items()):
        rings[0 if r < b[0] else 1 if r < b[1] else 2].append(s)
    return rings


def _ang_eq(a: float, b: float) -> bool:
    return abs((a - b + 180.0) % 360.0 - 180.0) <= ANG_TOL


def _sets_meet(holes: list[float], spots: list[float]) -> bool:
    return len(holes) == len(spots) and all(any(_ang_eq(h, s) for s in spots) for h in holes)


def ring_fits(vals: dict, lvl: str, ring: int, rot: int, mirror_on: bool) -> bool:
    """Ring `ring` turned `rot` steps (45°, clockwise) from its true place: do its pinholes meet the projected stars?
    The table shows the sky through one diagonal mirror — turned over — unless the second mirror turns it back."""
    pol = star_polar(vals, lvl)
    stars = obs03_rings(vals, lvl)[ring]
    holes = [(pol[s][1] + 45.0 * rot) % 360.0 for s in stars]
    spots = [pol[s][1] if mirror_on else (360.0 - pol[s][1]) % 360.0 for s in stars]
    return _sets_meet(holes, spots)


def obs03_answer(vals: dict, lvl: str) -> dict:
    """Turns of each ring clockwise to its place, the second mirror, the glass (hard)."""
    v = values(vals, "PZ-OBS-03", lvl)
    st = [int(x) for x in v.get("start_rot") or [0, 0, 0]]
    out = {"turns": [(8 - s) % 8 for s in st], "mirror": True}
    if v.get("filter"):
        out["filter"] = str(v["filter"])
    return out


def obs03_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    v = values(vals, "PZ-OBS-03", lvl)
    p = values(vals, "SNAP-HALL-PAINTING", lvl)
    if list(v.get("center") or []) != list(p.get("eye") or []) and str(v.get("center", "")) != "eye":
        out.append("center: the owl's eye of SNAP-HALL-PAINTING (6.3)")
    b = [float(x) for x in v.get("ring_bounds") or []]
    if len(b) != 2 or not 0 < b[0] < b[1]:
        out.append(f"ring_bounds {b}: inner < middle < outer (10.1)")
        return out
    margin = float(v.get("ring_margin", O03_MARGIN))
    if margin < O03_MARGIN - 1e-9:
        out.append(f"ring_margin {margin} < {O03_MARGIN} (v0.4 п. 1)")
    for s, (r, _) in star_polar(vals, lvl).items():
        if min(abs(r - b[0]), abs(r - b[1])) < margin - 1e-9:
            out.append(f"{s} at {r:.3f} — closer than {margin} to a ring's edge (11.2 п. 3)")
    # v0.4 п. 1: a ring's edge stands midway between the two neighbouring stars (by the distance from the eye)
    ds = sorted(r for r, _ in star_polar(vals, lvl).values())
    for e in b:
        lo = max((d for d in ds if d < e), default=None)
        hi = min((d for d in ds if d > e), default=None)
        if lo is None or hi is None or abs(e - (lo + hi) / 2.0) > O03_MID_TOL:
            mid = None if lo is None or hi is None else round((lo + hi) / 2.0, 4)
            out.append(f"ring edge {e}: midway between its neighbouring stars ({mid}) (v0.4 п. 1)")
    rings = obs03_rings(vals, lvl)
    if any(not r for r in rings):
        out.append(f"every ring has a star: {rings} (10.3)")
    st = [int(x) for x in v.get("start_rot") or []]
    if len(st) != 3 or any(not 0 <= x < 8 for x in st):
        out.append(f"start_rot {st}: three turns 0…7 (10.1)")
        return out
    turning = O03_TURNING[lvl]
    for i in range(3):
        fixed = i >= turning
        if fixed and st[i] != 0:
            out.append(f"ring {i}: stands on easy — start_rot 0 (6.3)")
        if not fixed and st[i] == 0:
            out.append(f"ring {i}: starts in its place — the trap is free (6.3)")
        fits = [k for k in range(8) if ring_fits(vals, lvl, i, k, True)]
        if fits != [0]:
            out.append(f"ring {i} {rings[i]}: with the second mirror it fits at {fits} — exactly one turn (11.2 п. 3)")
    # the answer is one: without the second mirror the three rings never fit together (a ring of one or two stars
    # alone may — v0.4); v0.5 п. 1: the middle ring ({s4…s7} on release) never fits without it
    if all(any(ring_fits(vals, lvl, i, k, False) for k in range(8)) for i in range(3)):
        out.append("every ring fits without the second mirror — the mirror is guessable (11.2 п. 3)")
    if lvl != "easy":
        off = [k for k in range(8) if ring_fits(vals, lvl, 1, k, False)]
        if off:
            out.append(f"the middle ring {rings[1]} fits without the second mirror at {off} — the bounds do not do (v0.5 п. 1)")
    mirror = str(v.get("second_mirror", ""))
    if mirror != ("preset_on" if lvl == "easy" else "lever"):
        out.append(f"second_mirror {mirror!r} (6.3: easy preset_on, normal / hard lever)")
    if lvl == "hard":
        az = str((values(vals, "PZ-OBS-02", lvl).get("answer") or {}).get("azimuth", ""))
        if str(v.get("filter", "")) != COLOR_NAME.get(az):
            out.append(f"filter {v.get('filter')!r} ≠ the colour of the OBS-02 side ({az} → {COLOR_NAME.get(az)}) (6.3)")
        if str(v.get("filter", "")) == COLOR_NAME["moon"]:
            out.append("filter = the moon's colour (the trap of 6.3)")
    elif v.get("filter"):
        out.append("filter — hard only (6.3)")
    if str(v.get("shutter", "")) != ("open" if lvl == "easy" else "closed"):
        out.append(f"shutter {v.get('shutter')!r} (6.3: easy open, normal / hard closed)")
    if str(v.get("check", "")) != ("per_ring" if lvl == "easy" else "whole"):
        out.append(f"check {v.get('check')!r} (6.3)")
    space = 8 ** turning * (1 if lvl == "easy" else 2) * (8 if lvl == "hard" else 1)
    if lvl != "easy" and space < MIN_SPACE:
        out.append(f"space {space} < {MIN_SPACE}")
    return out


# ================================================================ PZ-OBS-04 «Семь звёзд» (6.4)

def globe_at(p: tuple[float, float], mirrored: bool, k: float = 0.8) -> tuple[float, float]:
    """A point of the painting (0…1) on the globe's face: scale k (values globe_scale, 0.8), centred, in the painted
    proportions (QA r2 К-r2-1: the canvas is PAINT_ASPECT wide — the figure's height is k / PAINT_ASPECT); the x
    turned over when mirrored."""
    x, y = float(p[0]), float(p[1])
    return (round(0.5 + k * (((1.0 - x) if mirrored else x) - 0.5), 3), round(0.5 + k * (y - 0.5) / PAINT_ASPECT, 3))


def globe_scale(vals: dict, lvl: str) -> float:
    """QA zone 13 r1 С-2: the figure's scale on the globe (values PZ-OBS-04 globe_scale; hard 0.6 — the straight copy
    then sits clear of the seven)."""
    return float(values(vals, "PZ-OBS-04", lvl).get("globe_scale", 0.8))


def obs04_target(vals: dict, lvl: str) -> dict[str, tuple[float, float]]:
    sp = values(vals, "SNAP-HALL-PAINTING", lvl).get("star_pos") or {}
    mir = bool(values(vals, "PZ-OBS-04", lvl).get("mirrored"))
    return {str(s): globe_at(p, mir, globe_scale(vals, lvl)) for s, p in sp.items()}


def _near(a, b, tol=TOL) -> bool:
    return math.hypot(float(a[0]) - float(b[0]), float(a[1]) - float(b[1])) <= tol


def obs04_answer(vals: dict, lvl: str) -> list[str]:
    """The ids of the pins standing on the seven stars (sorted)."""
    pins = values(vals, "PZ-OBS-04", lvl).get("layout") or []
    tgt = obs04_target(vals, lvl)
    return sorted(str(p["id"]) for p in pins if any(_near(p["at"], t) for t in tgt.values()))


def pattern_sets(pins: list[dict], pattern: dict[str, tuple[float, float]], tol: float = TOL) -> list[frozenset]:
    """Every set of pins that draws `pattern` moved anywhere on the globe (a shift; the same size and turn)."""
    keys = sorted(pattern)
    a0 = pattern[keys[0]]
    out = set()
    for p in pins:
        dx, dy = float(p["at"][0]) - a0[0], float(p["at"][1]) - a0[1]
        got = []
        for k in keys:
            want = (pattern[k][0] + dx, pattern[k][1] + dy)
            hit = [q["id"] for q in pins if _near(q["at"], want, tol)]
            if len(hit) != 1:
                break
            got.append(hit[0])
        else:
            out.add(frozenset(got))
    return sorted(out, key=sorted)


def obs04_generate(vals: dict, lvl: str, seed: int, overlap: int = 2) -> dict:
    """The pins of the globe: the seven stars (mirrored on normal / hard), the table's extra dots, random pins; on
    hard a straight copy shifted so that `overlap` of its pins are pins of the true seven, and signs on the heads
    (the true seven — the window's glint; the copy — at least four wrong)."""
    rng = random.Random(seed)
    sp = values(vals, "SNAP-HALL-PAINTING", lvl).get("star_pos") or {}
    glint = values(vals, "PZ-CHAP-02", lvl).get("glint") or {}
    signs = [str(s) for s in values(vals, "PZ-CHAP-02", lvl).get("slabs") or []]
    mir = lvl != "easy"
    k = globe_scale(vals, lvl)
    tgt = {s: globe_at(p, mir, k) for s, p in sp.items()}
    pins: list[dict] = [{"is": s, "at": list(tgt[s])} for s in sorted(tgt)]
    if lvl == "hard":
        straight = {s: globe_at(p, False, k) for s, p in sp.items()}
        best = None
        for a, b in itertools.product(sorted(straight), sorted(tgt)):
            dx, dy = tgt[b][0] - straight[a][0], tgt[b][1] - straight[a][1]
            moved = {s: (round(straight[s][0] + dx, 3), round(straight[s][1] + dy, 3)) for s in straight}
            if not all(math.hypot(x - 0.5, y - 0.5) <= 0.45 for x, y in moved.values()):     # on the globe's disc
                continue
            shared = {s: t for s, q in moved.items() for t, w in tgt.items() if _near(q, w)}
            # QA r1 С-2: the copy's own pins keep O04_GAP from the seven (their heads and signs must not overlap)
            apart = all(not _near(q, w, O04_GAP) for s, q in moved.items() if s not in shared for w in tgt.values())
            if len(shared) == overlap and apart and (best is None or (dx, dy) < best[0]):
                best = ((dx, dy), moved, shared)
        if best is None:
            raise ValueError(f"no shift of the straight copy shares {overlap} pins and keeps {O04_GAP} from the rest")
        _, moved, shared = best
        for s in sorted(moved):
            if s not in shared:
                pins.append({"is": f"copy:{s}", "at": list(moved[s])})
    n_extra = {"easy": 3, "normal": 3, "hard": 4}[lvl]
    n_rand = O04_PINS[lvl] - len(pins) - n_extra

    def free(pt) -> bool:
        return math.hypot(pt[0] - 0.5, pt[1] - 0.5) <= 0.44 and all(not _near(pt, q["at"], 0.07) for q in pins)   # on the disc

    for kind, n in (("extra", n_extra), ("noise", n_rand)):
        k = 0
        while k < n:
            pt = (round(rng.uniform(0.06, 0.94), 3), round(rng.uniform(0.06, 0.94), 3))
            if free(pt):
                pins.append({"is": kind, "at": list(pt)})
                k += 1
    rng.shuffle(pins)
    for i, p in enumerate(pins):
        p["id"] = f"p{i + 1:02d}"
    if lvl == "hard":
        others = {s: [x for x in signs if x != glint.get(s)] for s in sp}
        for p in pins:
            k = str(p["is"])
            if k in glint:
                p["sign"] = str(glint[k])
            elif k.startswith("copy:"):
                p["sign"] = rng.choice(others[k[5:]])
            else:
                p["sign"] = rng.choice(signs)
    return {"seed": seed, "pins": [{k: p[k] for k in ("id", "at", "is", "sign") if k in p} for p in pins]}


def obs04_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    v = values(vals, "PZ-OBS-04", lvl)
    pins = list(v.get("layout") or [])
    if not pins:
        return ["layout missing — tools/zone13_data.py --gen obs04 (6.4)"]
    if len(pins) != O04_PINS[lvl] or int(v.get("pins", 0)) != O04_PINS[lvl]:
        out.append(f"{len(pins)} pins (pins {v.get('pins')}) ≠ {O04_PINS[lvl]} (6.4)")
    if bool(v.get("mirrored")) != (lvl != "easy"):
        out.append("mirrored: normal / hard — the globe is the sky from outside (6.4)")
    ids = [str(p.get("id")) for p in pins]
    if len(set(ids)) != len(ids):
        out.append("pin ids repeat")
    gen = obs04_generate(vals, lvl, int(v.get("seed", 0)), int(v.get("overlap", 2) or 2))
    if gen["pins"] != [{k: p[k] for k in ("id", "at", "is", "sign") if k in p} for p in pins]:
        out.append(f"layout ≠ the pins of seed {v.get('seed')} — tools/zone13_data.py --gen obs04 (6.4)")
    tgt = obs04_target(vals, lvl)
    sets = pattern_sets(pins, tgt)
    on_stars = [s for s in sets if all(any(_near(p["at"], t) for t in tgt.values()) for p in pins if p["id"] in s)]
    if len(sets) != 1 or len(on_stars) != 1:
        out.append(f"{len(sets)} sets of 7 pins draw the {'mirrored ' if lvl != 'easy' else ''}stars — exactly one "
                   f"(11.2 п. 4)")
    for p in pins:
        if str(p.get("is")) in STARS and not _near(p["at"], tgt[str(p["is"])], 1e-6):
            out.append(f"pin {p['id']}: {p['is']} off its place")
    extras = [p for p in pins if p.get("is") == "extra"]
    if len(extras) != {"easy": 3, "normal": 3, "hard": 4}[lvl]:
        out.append(f"{len(extras)} extra dots (the table's, OBS-03) (6.4)")
    if lvl == "hard":
        glint = values(vals, "PZ-CHAP-02", lvl).get("glint") or {}
        straight = {s: globe_at(p, False, globe_scale(vals, lvl)) for s, p in (values(vals, "SNAP-HALL-PAINTING", lvl).get("star_pos") or {}).items()}
        copies = pattern_sets(pins, straight)
        if len(copies) != 1:
            out.append(f"{len(copies)} straight copies on hard — exactly one (6.4)")
        else:
            by_id = {p["id"]: p for p in pins}
            true_ids = set(on_stars[0]) if on_stars else set()
            shared = len(copies[0] & true_ids)
            if shared != int(v.get("overlap", 2) or 2):
                out.append(f"the copy shares {shared} pins with the seven, overlap {v.get('overlap')} (6.4)")
            # read as «the seven», the copy's star t is the pin at the copy's place of t
            # v0.4 п. 2: the copy's own pins (not among the seven), read as «the seven», each with a sign other than
            # the window's glint of that star — the signs tell the copy from the true seven
            own = {t: pid for t, pid in copy_stars(pins, straight).items() if pid not in true_ids}
            if len(own) != 7 - int(v.get("overlap", 2) or 2):
                out.append(f"the copy has {len(own)} pins of its own — 7 − overlap (v0.4 п. 2)")
            for t, pid in sorted(own.items()):
                if str(by_id[pid].get("sign")) == str(glint.get(t)):
                    out.append(f"pin {pid} (the copy's {t}): sign {by_id[pid].get('sign')!r} = the window's glint (v0.4 п. 2)")
        for p in pins:
            if str(p.get("is")) in STARS and str(p.get("sign")) != str(glint.get(p["is"])):
                out.append(f"pin {p['id']} ({p['is']}): sign {p.get('sign')!r} ≠ the window's {glint.get(p['is'])!r}")
            if not p.get("sign"):
                out.append(f"pin {p['id']}: no sign on hard (6.4)")
    for p in pins:
        if math.hypot(float(p["at"][0]) - 0.5, float(p["at"][1]) - 0.5) > 0.46:
            out.append(f"pin {p['id']} off the globe's disc")
    for i, a in enumerate(pins):
        for b in pins[i + 1:]:
            if _near(a["at"], b["at"], O04_GAP - 1e-9) and not (str(a.get("is")) in STARS and str(b.get("is")) in STARS):
                out.append(f"pins {a['id']} and {b['id']} closer than {O04_GAP} — their heads overlap (QA r1 С-2)")
    space = math.comb(O04_PINS[lvl], 7)
    if lvl != "easy" and space < MIN_SPACE:
        out.append(f"space {space} < {MIN_SPACE}")
    if str(v.get("check", "")) != ("per_pin" if lvl == "easy" else "whole"):
        out.append(f"check {v.get('check')!r} (6.4)")
    return out


def copy_stars(pins: list[dict], straight: dict) -> dict[str, str]:
    """The straight copy (hard) star by star: {star: pin id}; the shift is read from any pin of its own."""
    own = next((p for p in pins if str(p.get("is", "")).startswith("copy:")), None)
    if own is None:
        return {}
    s0 = str(own["is"])[5:]
    dx, dy = own["at"][0] - straight[s0][0], own["at"][1] - straight[s0][1]
    out = {}
    for t, q in straight.items():
        hit = [p["id"] for p in pins if _near(p["at"], (q[0] + dx, q[1] + dy))]
        if len(hit) == 1:
            out[t] = hit[0]
    return out


# ================================================================ PZ-OBS-05 «Крылья Совиного пути» (6.5)

FEATHERS = ("IT-FEATHER-1", "IT-FEATHER-2", "IT-FEATHER-3", "IT-FEATHER-4", "IT-FEATHER-5", "IT-FEATHER-6")


def obs05_parts(vals: dict, lvl: str = "normal") -> dict[str, str]:
    """{part: sign} — the six feathers, the signet, the seal (values PZ-OBS-05.all.parts)."""
    return {str(k): str(s) for k, s in (values(vals, "PZ-OBS-05", lvl).get("parts") or {}).items()}


def back_marks(vals: dict, lvl: str = "normal") -> dict[str, int]:
    return {f: int(values(vals, f, lvl).get("back_mark", 0) or 0) for f in FEATHERS}


def obs05_placement(vals: dict, lvl: str, signs: list[dict]) -> dict[str, str]:
    """Stage 1: {side: part} — every sign to its own side (9.1)."""
    side = sign_side(signs)
    return {side[s]: p for p, s in obs05_parts(vals, lvl).items()}


def cipher(marks: list[int]) -> list[int] | None:
    """9.2: 1–9 a digit, 10 → 0, 11 → the digit before; 12 is the end (not on a feather)."""
    out: list[int] = []
    for m in marks:
        if 1 <= m <= 9:
            out.append(m)
        elif m == 10:
            out.append(0)
        elif m == 11 and out:
            out.append(out[-1])
        else:
            return None
    return out


def obs05_order(vals: dict, lvl: str, signs: list[dict], start: str = "N", sunwise: bool = True) -> list[str]:
    """Stage 2: the feathers sunwise (clockwise on the rose) from the owl's socket; the masters' signs have no mark."""
    pl = obs05_placement(vals, lvl, signs)
    i0 = SIDES.index(start)
    seq = [SIDES[(i0 + (k if sunwise else -k)) % 8] for k in range(8)]
    return [pl[s] for s in seq if pl.get(s) in FEATHERS]


def obs05_answer(vals: dict, lvl: str, signs: list[dict]) -> list[int] | None:
    bm = back_marks(vals, lvl)
    return cipher([bm[f] for f in obs05_order(vals, lvl, signs)])


def obs05_traps(vals: dict, lvl: str, signs: list[dict]) -> dict[str, list[int] | None]:
    bm = back_marks(vals, lvl)
    out = {"by_number": cipher([bm[f] for f in FEATHERS]),
           "against_sun": cipher([bm[f] for f in obs05_order(vals, lvl, signs, sunwise=False)])}
    # «not from the owl»: from another feather's socket (NE is the first one read anyway, SW holds the seal)
    pl = obs05_placement(vals, lvl, signs)
    for s in SIDES[2:]:
        if pl.get(s) in FEATHERS:
            out[f"from_{s}"] = cipher([bm[f] for f in obs05_order(vals, lvl, signs, start=s)])
    # «11» read as the figures «1 1»: a longer code, never the answer — named for the report
    out["eleven_as_1_1"] = [d for f in obs05_order(vals, lvl, signs) for d in
                            ([1, 1] if bm[f] == 11 else ([0] if bm[f] == 10 else [bm[f]]))]
    return out


def obs05_faults(vals: dict, lvl: str, signs: list[dict], other: dict | None = None) -> list[str]:
    out = []
    v = values(vals, "PZ-OBS-05", lvl)
    parts = obs05_parts(vals, lvl)
    want = {"IT-SIGNET": "owl", "IT-WELD-SEAL": "pendulum"}
    for p, s in want.items():
        if parts.get(p) != s:
            out.append(f"parts.{p} {parts.get(p)!r} ≠ {s!r} — the eyes of the owl (6.5)")
    if sorted(parts) != sorted(list(FEATHERS) + list(want)) or len(set(parts.values())) != 8:
        out.append(f"parts: the six feathers, the signet and the seal, eight different signs (11.2 п. 5)")
        return out
    if "answer" in v:
        out.append("answer is read from IT-FEATHER-N.back_mark and the order — not duplicated (10.1)")
    bm = back_marks(vals, lvl)
    for f, m in bm.items():
        if not 1 <= m <= 11:
            out.append(f"{f}.back_mark {m}: 1…11 (9.2)")
    order = obs05_order(vals, lvl, signs)
    if bm.get(order[0] if order else "", 0) == 11:
        out.append("the first mark read is 11 — a repeat of nothing (9.2)")
    ans = obs05_answer(vals, lvl, signs)
    if ans is None or len(ans) != 6:
        out.append(f"the code {ans}: six figures (6.5)")
        return out
    for k, t in obs05_traps(vals, lvl, signs).items():
        if t == ans:
            out.append(f"the trap «{k}» gives the answer {ans} (11.2 п. 5)")
    if 11 not in bm.values() or 10 not in bm.values():
        out.append("the marks use 10 and 11 (the legend of CL-HALL-DIAL is needed, 6.5)")
    if other is not None and obs05_answer(other, lvl, signs) == ans:
        out.append("the code is the same in test and release (11.2 п. 5)")
    if bool(v.get("auto_place")) != (lvl == "easy"):
        out.append("auto_place: easy only (6.5)")
    sm = list(v.get("smeared") or [])
    if sm != (["IT-FEATHER-6"] if lvl == "hard" else []):
        out.append(f"smeared {sm}: [IT-FEATHER-6] on hard only (6.5, bible 6.7)")
    if bool(v.get("numbered")) != (lvl == "easy"):
        out.append("numbered: the sockets 1…6 in the reading order — easy only (6.5)")
    if str(v.get("check", "")) != CHECK[lvl]:
        out.append(f"check {v.get('check')!r} ≠ {CHECK[lvl]!r}")
    if int(v.get("drums", 0) or 0) != 6:
        out.append("six drums")
    return out


# ================================================================ PZ-CASE-05 «Обвинение» (6.6, 6.7, 19.1)

def case05_slots(vals: dict, lvl: str) -> list[dict]:
    v = values(vals, "PZ-CASE-05", lvl)
    allslots = {int(k): s for k, s in (v.get("slot_defs") or {}).items()}
    return [dict(allslots[n], n=n) for n in v.get("slots") or [] if n in allslots]


def case05_answer(vals: dict, lvl: str) -> dict:
    return {"accused": str(values(vals, "PZ-CASE-05", lvl).get("accused", "")),
            "cards": {s["n"]: str(s.get("card")) for s in case05_slots(vals, lvl)}}


def in_pool(card: str) -> bool:
    return card.startswith("CL-") and card not in POOL_EXCLUDE


def case05_faults(vals: dict, lvl: str, clues: dict | None = None, nodes: dict | None = None,
                  required: set | None = None) -> list[str]:
    """clues — notebook.yaml clues by id (claim tags); nodes — progression nodes (the cards' sources)."""
    out = []
    v = values(vals, "PZ-CASE-05", lvl)
    if str(v.get("accused")) != "felix":
        out.append("accused: felix (6.6)")
    if list(v.get("suspects") or []) != list(SUSPECTS):
        out.append(f"suspects {v.get('suspects')} ≠ {list(SUSPECTS)} (6.6)")
    ref = v.get("refute") or {}
    for s in SUSPECTS[1:]:
        r = ref.get(s) or {}
        if not r.get("cards") or len(r.get("lines") or []) != 2:
            out.append(f"refute.{s}: a card and two lines (6.6, texts 5.2)")
    slots = case05_slots(vals, lvl)
    if [s["n"] for s in slots] != C05_SLOTS[lvl]:
        out.append(f"slots {[s['n'] for s in slots]} ≠ {C05_SLOTS[lvl]} (6.6)")
    for s in slots:
        if str(s.get("type")) not in CLAIM_TYPES:
            out.append(f"slot {s['n']}: type {s.get('type')!r}")
        card = str(s.get("card", ""))
        if not in_pool(card):
            out.append(f"slot {s['n']}: {card} is not a chip (CL-* without the boards' summaries, 6.6 v0.3)")
        decoys = [str(x) for x in s.get("decoys") or []]
        if not decoys or card in decoys or any(not in_pool(x) for x in decoys):
            out.append(f"slot {s['n']}: decoys {decoys} — cards of the pool, not the answer (11.2 п. 6)")
        if not str(s.get("text", "")).startswith("pz.case05.s"):
            out.append(f"slot {s['n']}: text pz.case05.sN")
        if lvl == "easy" and not str(s.get("fb_easy", "")).startswith("FB-CASE05-E-"):
            out.append(f"slot {s['n']}: fb_easy FB-CASE05-E-N (texts 10А.2)")
    if lvl == "easy":
        tray = [str(x) for x in v.get("tray") or []]
        want = sorted([str(s["card"]) for s in slots] + [str(s["decoys"][0]) for s in slots])
        if sorted(tray) != want:
            out.append(f"tray {tray}: the 3 answers + the first decoy of each slot (6.6: 3 + 3)")
    if str(v.get("chips", "")) != {"easy": "tray", "normal": "notebook", "hard": "notebook_shuffled"}[lvl]:
        out.append(f"chips {v.get('chips')!r} (6.6, C.4)")
    if str(v.get("check", "")) != ("per_slot" if lvl == "easy" else "whole"):
        out.append(f"check {v.get('check')!r} (decision 76)")
    if not bool(v.get("count_mistakes")):
        out.append("count_mistakes on every level (decision 88)")
    if clues is not None:
        tags: dict[str, list[str]] = {}
        for cid, c in clues.items():
            if c.get("claim"):
                tags.setdefault(str(c["claim"]), []).append(cid)
        for s in slots:
            got = tags.get(str(s.get("claim")), [])
            if got != [str(s.get("card"))]:
                out.append(f"slot {s['n']} claim {s.get('claim')!r}: cards {got} — exactly {s.get('card')} "
                           f"(11.2 п. 6, 19.1)")
            for x in [s.get("card")] + list(s.get("decoys") or []):
                if str(x) not in clues:
                    out.append(f"slot {s['n']}: {x} is not a card of notebook.yaml")
        for r in ref.values():
            for x in r.get("cards") or []:
                if str(x) not in clues:
                    out.append(f"refute: {x} is not a card")
        if nodes is not None:
            need = [str(s.get("card")) for s in slots] + [str(x) for r in ref.values() for x in r.get("cards") or []]
            for cid in need:
                out += [f"{cid}: {f}" for f in mandatory_faults(cid, clues, nodes, required or set())]
    return out


def mandatory_faults(card: str, clues: dict, nodes: dict, required: set = frozenset()) -> list[str]:
    """6.7, 11.2 п. 7: the card comes from a mandatory node of zones 1–11 on every level, under every branch —
    a node gives it (unlocks / source) with no `levels` limit and is mandatory (puzzle) or an event."""
    givers = [n for n in nodes.values() if card in [str(u) for u in n.get("unlocks") or []]]
    src = str((clues.get(card) or {}).get("source", ""))
    if src in nodes and nodes[src] not in givers:
        givers.append(nodes[src])
    if not givers and src.startswith("HS-"):
        return []                                   # read in the world without a puzzle (a hotspot)
    ok = [n for n in givers if int(n.get("zone", 0) or 0) <= 12 and not n.get("levels")
          and (n.get("kind") != "puzzle" or n.get("mandatory") or n.get("id") in required)]
    if not ok:
        return [f"no mandatory source on every level (givers {[n.get('id') for n in givers]}) (6.7, 11.2 п. 7)"]
    return []


# ================================================================ PZ-STUDY-07 «Подарок Тарна» (15.3)

def study07_answer(vals: dict, lvl: str) -> dict:
    parts = obs05_parts(vals, lvl)
    return {"sign": parts.get("IT-FEATHER-1"), "melody": list(values(vals, "PZ-HALL-01", lvl).get("melody") or []),
            "dial": list(values(vals, "PZ-STUDY-07", lvl).get("dial") or [])}


def study07_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    a = study07_answer(vals, lvl)
    if a["sign"] != "key":
        out.append(f"stage 1: the first feather's sign {a['sign']!r} — key (bible 6.7)")
    if len(a["melody"]) != 5:
        out.append(f"stage 2: PZ-HALL-01.all.melody {a['melody']} — five notes (15.3)")
    if a["dial"] != [1, 5, 12]:
        out.append(f"stage 3: dial {a['dial']} — 15 October by the cipher [1, 5, 12] (15.3)")
    if str(values(vals, "PZ-STUDY-07", lvl).get("check", "")) != "per_stage":
        out.append("check per_stage — a bonus (15.3)")
    return out


# ================================================================ decision 73: codes against zones 1–12

def codes_faults(vals: dict, signs: list[dict]) -> list[str]:
    out = []
    ints = {k: s for k, s in z10._int_seqs(vals).items() if not k.startswith(ZONE13_PUZZLES)}
    for lvl in LEVELS:
        a = obs05_answer(vals, lvl, signs) or []
        for k2, s2 in ints.items():
            if a == s2:
                out.append(f"PZ-OBS-05.{lvl} {a} = {k2}")
            elif (run := z10._shares_run(a, s2)) is not None:
                out.append(f"PZ-OBS-05.{lvl} {a} shares {run} with {k2} {s2}")
    return out


# ================================================================ data_build: loading, checks (spec 11.2)

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_13.yaml → d["slice13"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_13.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice13"] = raw.get("slice") or {}
    for ev in raw.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            have.update(ev)
    dbg = d["slice"].setdefault("debug", {})
    own: dict = {}
    for key in ("start_points", "test_starts"):
        lst = dbg.setdefault(key, dbg.get(key) or [])
        known = {sp.get("id") for sp in lst}
        for sp in (d["slice13"].get("debug") or {}).get(key, []) or []:
            sp = _start_from_base(sp, own, dbg, rep)
            own.setdefault(sp.get("id"), sp)
            if key == "test_starts" or sp.get("id") not in known:
                lst.append(sp)
        if key == "test_starts":
            d["slice13"].setdefault("debug", {})["test_starts"] = [s for s in lst if s.get("id") in own]


def _start_from_base(sp: dict, own: dict, dbg: dict, rep) -> dict:
    if "base" not in sp:
        return sp
    base = own.get(sp["base"]) or next((b for b in dbg.get("start_points") or [] if b.get("id") == sp["base"]), None)
    if base is None:
        rep.err(f"slice_13.yaml debug start {sp.get('id')}: base {sp['base']} unknown")
        return sp
    out = copy.deepcopy(base)
    for k, v in (sp.get("add") or {}).items():
        out[k] = list(out.get(k) or []) + [x for x in v if x not in (out.get(k) or [])]
    for k, v in sp.items():
        if k not in ("base", "add"):
            out[k] = v
    return out


def zone13_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice13") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zones 7–12): a new zone-13 viewpoint whose blockout panorama is not rendered yet (the tower's
    top waits for programmer 5's zone 12, coordinator 25.12)."""
    if not zone13_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice13") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    s = d.get("slice13") or {}
    return asset in set(s.get("assets_new") or []) and blockout_pending(d)


def item_awaiting_render(d: dict, iid: str) -> bool:
    asset = str(((d.get("items") or {}).get(iid) or {}).get("inspect", {}).get("asset", ""))
    return asset_awaiting_render(d, asset)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    return (zone13_vp(d, vid) or zone13_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    ids = {str(l.get("id")) for l in (d.get("slice13") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE13_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def _clues(d: dict) -> dict:
    return {str(k): c for k, c in (d.get("clues") or {}).items()}


def _required_if(d: dict) -> set:
    """Puzzles a later zone makes mandatory when they were skipped (slice_11 required_if: BIL-03)."""
    out = set()
    for k, s in d.items():
        if re.fullmatch(r"slice\d+", str(k)) and isinstance(s, dict):
            out |= {str(r.get("puzzle")) for r in s.get("required_if") or []}
    return out


def _nodes(d: dict) -> dict:
    if d.get("nodes_list"):
        return {n["id"]: n for n in d["nodes_list"]}
    return dict(d.get("nodes") or {})


def check_values(d, rep) -> None:
    signs = _signs()
    facing = painting_facing(d)
    profs = dict(_profiles(d))
    clues, nodes, required = _clues(d), _nodes(d), _required_if(d)
    for prof, vals in profs.items():
        w = f"values/{prof}.yaml"
        other = profs.get("test") if prof == "release" else None
        for lvl in LEVELS:
            for f in obs02_faults(vals, lvl, signs, facing):
                rep.err(f"{w} PZ-OBS-02.{lvl}: {f} (spec 11.2 п. 2)")
            for f in obs03_faults(vals, lvl):
                rep.err(f"{w} PZ-OBS-03.{lvl}: {f} (spec 11.2 п. 3)")
            for f in painting_faults(vals, lvl):
                rep.err(f"{w} SNAP-HALL-PAINTING.{lvl}: {f}")
            for f in obs04_faults(vals, lvl):
                rep.err(f"{w} PZ-OBS-04.{lvl}: {f} (spec 11.2 п. 4)")
            for f in obs05_faults(vals, lvl, signs, other):
                rep.err(f"{w} PZ-OBS-05.{lvl}: {f} (spec 11.2 п. 5)")
            for f in case05_faults(vals, lvl, clues, nodes, required):
                rep.err(f"{w} PZ-CASE-05.{lvl}: {f} (spec 11.2 п. 6–7)")
            for f in study07_faults(vals, lvl):
                rep.err(f"{w} PZ-STUDY-07.{lvl}: {f} (spec 15.3)")
        for f in codes_faults(vals, signs):
            rep.err(f"{w}: {f} (spec 11.2 п. 9, decision 73)")
    # 11.2 п. 2 / decision 87 п. 3: the telescope reads the painted hall — one answer in test and release
    if "release" in profs:
        for lvl in LEVELS:
            if obs02_answer(profs["test"], lvl) != obs02_answer(profs["release"], lvl):
                rep.err(f"values PZ-OBS-02.{lvl}: the answer differs in test and release — it is the painted hall "
                        f"(decision 87 п. 3)")


# texts 14: the forbidden words of the zone and who may say them
ZONE13_RULES = [
    # 1: the name as the culprit — only from the accusation on
    ({"ru": [r"Феликс\w*"], "en": [r"Felix\w*"]},
     ["pz.case05.*", "DLG-CASE05-WIN-*", "FB-CASE05-N", "DLG-EPI-*", "card.cl_accused", "q.tower_door.closed",
      "nb.casepage.*"], None),
    # 2: no leaks, no «Grimm» in the globe's documents
    ({"ru": [r"утечк\w*", r"Гримм\w*"], "en": [r"leak\w*", r"Grimm\w*"]}, [],
     ["doc.will", "doc.confession", "doc.blueprints"]),
    # 4: no score on the final screen (decision 87 п. 2, 88)
    ({"ru": [r"оценк\w*"], "en": [r"score\w*", r"\brating\b"]}, [], None),
    # 5: no spoiler of the final film
    ({"ru": [r"умер\w*"], "en": [r"\bdied\b", r"\bdead\b"]}, [], None),
    # 6: the moon's height is read from the horizon, never a shore (17 п. 14)
    ({"ru": [r"берег\w*"], "en": [r"\bshore\w*"]}, [], None),
]


def _zone13_fields() -> list[tuple[str, str, str]]:
    out = []
    lp = GAME / "data" / "lines" / "lines_zone13.yaml"
    sp = GAME / "data" / "ui" / "strings_zone13.yaml"
    if lp.exists():
        for e in (yaml.safe_load(lp.read_text(encoding="utf-8")) or {}).get("lines", []):
            out.append((e["line_id"], "ru", str(e.get("text_ru") or e.get("template_ru") or "")))
            out.append((e["line_id"], "en", str(e.get("text_en") or e.get("template_en") or "")))
    if sp.exists():
        for k, e in ((yaml.safe_load(sp.read_text(encoding="utf-8")) or {}).get("strings") or {}).items():
            if isinstance(e, dict):
                out.append((k, "ru", str(e.get("ru") or "")))
                out.append((k, "en", str(e.get("en") or "")))
    return out


def text_faults(fields: list[tuple[str, str, str]]) -> list[str]:
    import fnmatch
    out = []
    for ident, lang, t in fields:
        for rx, allow, only in ZONE13_RULES:
            if only is not None and ident not in only:
                continue
            if any(fnmatch.fnmatchcase(ident, a) for a in allow):
                continue
            for r in rx.get(lang) or []:
                if re.search(r, t, re.IGNORECASE | re.UNICODE):
                    out.append(f"zone 13 text {ident}.{lang}: «{r}» (slice-13-texts 14)")
        if re.search(r"\d{1,2}:\d{2}", re.sub(r"\{[a-z_]+\}", "", t)):
            out.append(f"zone 13 text {ident}.{lang}: an hour in figures — a substitution from values (texts 14 п. 3)")
    return out


def check_texts(d, rep) -> None:
    for f in text_faults(_zone13_fields()):
        rep.err(f)
    st = d.get("strings") or {}
    for k in ("pz.case05.s3",):
        for lang in ("ru", "en"):
            if "{felix_reg_no}" not in str((st.get(k) or {}).get(lang) or ""):
                rep.err(f"{k}.{lang}: the number is {{felix_reg_no}} (spec 9, 11.2 п. 8)")
    for lang in ("ru", "en"):
        if "{telegram_time}" not in str((st.get("pz.case05.s5") or {}).get(lang) or ""):
            rep.err(f"pz.case05.s5.{lang}: the time is {{telegram_time}} (spec 9, 11.2 п. 8)")


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE13_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE13_PUZZLES):
        rep.err("values/release.yaml: no zone 13 values (spec 10.2)")
    check_values(d, rep)
    check_texts(d, rep)
    if check_line:
        s13 = d.get("slice13") or {}
        for ev in s13.get("events") or []:
            for ln in ev.get("lines") or []:
                check_line(d, rep, ln, f"slice_13.events.{ev.get('id')}")
        for pz, rules in (s13.get("blocked_lines") or {}).items():
            for r in rules:
                check_line(d, rep, r.get("line"), f"slice_13.blocked_lines.{pz}")
        for e in s13.get("epilogue_optional") or []:
            check_line(d, rep, e.get("line"), "slice_13.epilogue_optional")
            for ln in e.get("then") or []:
                check_line(d, rep, ln, "slice_13.epilogue_optional")
    return {}


# ====================================================================== report, generator

SEEDS = {("test", "easy"): 1301, ("test", "normal"): 1302, ("test", "hard"): 1303,
         ("release", "easy"): 2301, ("release", "normal"): 2302, ("release", "hard"): 2303}


def gen_obs04(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = z10._vals(data_dir, prof)
        print(f"# {prof}")
        for lvl in LEVELS:
            ov = int(values(vals, "PZ-OBS-04", lvl).get("overlap", 2) or 2)
            g = obs04_generate(vals, lvl, SEEDS[(prof, lvl)], ov)
            print(f"  {lvl}:   # seed {g['seed']}")
            print("    layout:")
            for p in g["pins"]:
                sg = f", sign: {p['sign']}" if "sign" in p else ""
                print(f"      - {{ id: {p['id']}, at: [{p['at'][0]}, {p['at'][1]}], is: '{p['is']}'{sg} }}")
    return 0


def _obs04_row(lvl: str, row: dict, pins: list[dict]) -> list[str]:
    out = [f"  {lvl}:"]
    for k, v in row.items():
        if k != "layout":
            out.append(f"    {k}: {str(v).lower() if isinstance(v, bool) else v}")
    out.append(f"    layout:   # tools/zone13_data.py --gen obs04 --write (seed {row.get('seed')})")
    for p in pins:
        sg = f", sign: {p['sign']}" if "sign" in p else ""
        out.append(f"      - {{ id: {p['id']}, at: [{p['at'][0]}, {p['at'][1]}], is: '{p['is']}'{sg} }}")
    return out


def write_obs04(data_dir: Path) -> int:
    """Rewrite the level rows of PZ-OBS-04 in test.yaml and release.yaml with the pins of their seeds."""
    for prof in ("test", "release"):
        path = data_dir / "values" / f"{prof}.yaml"
        lines = path.read_text(encoding="utf-8").split("\n")
        i0 = next(i for i, ln in enumerate(lines) if ln.startswith("PZ-OBS-04:"))
        i1 = next((i for i in range(i0 + 1, len(lines)) if lines[i] and not lines[i][0].isspace()), len(lines))
        block = yaml.safe_load("\n".join(lines[i0:i1]))["PZ-OBS-04"]
        keep = [ln for ln in lines[i0 + 1:i1] if ln.lstrip().startswith("#") and not ln.startswith("    ")
                and not ln.startswith("  " + "easy") ]
        vals = z10._vals(data_dir, prof)
        new = [lines[i0]] + [ln for ln in keep]
        for lvl in LEVELS:
            row = {k: v for k, v in (block.get(lvl) or {}).items() if k != "layout"}
            g = obs04_generate(vals, lvl, int(row.get("seed", SEEDS[(prof, lvl)])), int(row.get("overlap", 2) or 2))
            new += _obs04_row(lvl, row, g["pins"])
        lines[i0:i1] = new
        path.write_text("\n".join(lines), encoding="utf-8")
        print(f"wrote {path.relative_to(ROOT)} PZ-OBS-04")
    return 0


def report(data_dir: Path) -> int:
    signs = _signs(data_dir)
    facing = painting_facing(None, data_dir)
    print(f"the painting's wall faces {facing}")
    for prof in ("test", "release"):
        vals = z10._vals(data_dir, prof)
        print(f"== {prof}  codes: {codes_faults(vals, signs) or 'ok'}")
        for lvl in LEVELS:
            print(f"  {lvl}: OBS-02 {obs02_answer(vals, lvl)}; OBS-03 rings {obs03_rings(vals, lvl)} "
                  f"{obs03_answer(vals, lvl)}; OBS-04 {obs04_answer(vals, lvl)}; OBS-05 "
                  f"{obs05_answer(vals, lvl, signs)} traps {obs05_traps(vals, lvl, signs)}; "
                  f"CASE-05 {case05_answer(vals, lvl)}; STUDY-07 {study07_answer(vals, lvl)}")
            for f in (obs02_faults(vals, lvl, signs, facing) + obs03_faults(vals, lvl) + obs04_faults(vals, lvl)
                      + obs05_faults(vals, lvl, signs) + case05_faults(vals, lvl) + study07_faults(vals, lvl)):
                print(f"     ! {f}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--gen", choices=("obs04",))
    ap.add_argument("--write", action="store_true", help="with --gen obs04: write the pins into values/*.yaml")
    args = ap.parse_args()
    if args.gen == "obs04":
        return write_obs04(GAME / "data") if args.write else gen_obs04(GAME / "data")
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
