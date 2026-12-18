#!/usr/bin/env python3
"""Zone 7 «День 2, ближе к вечеру: привратник, лодочный сарай, архив» (docs/levels/slice-07-spec.md v0.2): solvers,
checks (spec 11.2). data_build.py calls extend_load() and check(); tools/test_zone7_solvers.py calls the solvers on the
values of both profiles.

  work04_chain(v)          → the wheel of every axle from the drum and the drawing (easy: the teeth; normal: the sums;
                             hard: the wall sums + Ida's cards)
  work04_solutions(v)      → every placing of the tray's gears on the axles that turns (must be one — 11.2 п. 2)
  pier02_solutions(v)      → every set of weights equal to the pole (must be one — 11.2 п. 3)
  arch03_matches(v)        → every (rot, flip, cell) of the fragment where its holes are on pinholes, the owl on the
                             owl and the pendulum on the scraped patch (must be only `target` — 11.2 п. 5)
  pier04_waypoints(v)      → the cells of the route on the depth chart, in order (the last — the end of the jetty)
  arch05_latest(v)         → hard: the differences of the old photo that the late photo does not have yet — the ones
                             that changed after photo_year_late (must be only `answer` — 11.2 п. 11)

  python3 game/tools/zone7_data.py --report     # solver results for both profiles
"""
from __future__ import annotations

import argparse
import fnmatch
import itertools
import math
import re
import sys
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
ZONE7_PUZZLES = ("PZ-WORK-04", "PZ-PIER-02", "PZ-PIER-03", "PZ-PIER-04", "PZ-ARCH-01", "PZ-ARCH-02", "PZ-ARCH-03",
                 "PZ-ARCH-04", "PZ-ARCH-05")
# one blockout screen class, a mode per puzzle (scripts/puzzles/zone7_puzzle_screen.gd)
ZONE7_SCREENS = ("drive", "hoist", "shed_search", "depth_chart", "hatch", "patent_chest", "skylight", "stove",
                 "tower_door")
ROTS = (0, 90, 180, 270)
GAME = Path(__file__).resolve().parent.parent


def values(vals: dict, ident: str, lvl: str) -> dict:
    """As GameData.values: `all` + top-level keys + the level's dict."""
    e = vals.get(ident) or {}
    out = dict(e.get("all") or {})
    for k, v in e.items():
        if k not in LEVELS and k != "all":
            out[k] = v
    if isinstance(e.get(lvl), dict):
        out.update(e[lvl])
    return out


# ====================================================================== WORK-04: the doorman's drive (6.1)

def work04_sums(v: dict) -> list[int] | None:
    """The sums of the pairs from the drum to the arm (normal: the drawing; hard: the wall + Ida's cards)."""
    dr = v.get("drawing") or {}
    if "sums" in dr:
        return [int(x) for x in dr["sums"]]
    if "wall" in dr:
        return [int(x) for x in dr["wall"]] + [int(x) for x in dr.get("ida_cards") or []]
    return None


def work04_chain(v: dict) -> list[int]:
    """The wheel each axle needs: easy — the teeth on the drawing; else from the drum along the sums."""
    dr = v.get("drawing") or {}
    if "teeth" in dr:
        return [int(x) for x in dr["teeth"]]
    out, prev = [], int(v.get("drum", 0))
    for s in work04_sums(v) or []:
        prev = s - prev
        out.append(prev)
    return out


def work04_turns(v: dict, gears: list) -> int:
    """-1 when the drive turns with these gears on the axles (in order), else the first axle that does not mesh."""
    n = int(v.get("axles", 0))
    if len(gears) != n or any(g is None for g in gears):
        return next((i for i, g in enumerate(list(gears) + [None] * n) if g is None), 0)
    dr = v.get("drawing") or {}
    if "teeth" in dr:
        for i, t in enumerate(dr["teeth"]):
            if int(gears[i]) != int(t):
                return i
        return -1
    sums = work04_sums(v) or []
    prev = int(v.get("drum", 0))
    for i in range(n):
        if i >= len(sums) or prev + int(gears[i]) != sums[i]:
            return i
        prev = int(gears[i])
    return -1


def work04_tray_tells(tray: list, ans: list) -> list[str]:
    """How the tray's order would tell the answer (QA zone 7 r1 Б-2: the buttons stand in the tray's order, the sums
    row of the drawing above them column for column): a wheel at its own axle's place, or the answer in the tray in
    order (as a run or spread out). Empty — the order tells nothing."""
    out = []
    same = [g for i, g in enumerate(ans) if i < len(tray) and tray[i] == g]
    if same:
        out.append(f"{same} lie at their own axles' places (column for column under the sums)")
    it = iter(tray)
    if ans and all(g in it for g in ans):
        out.append("the answer's wheels come in the answer's order")
    return out


def work04_solutions(v: dict) -> list[tuple]:
    """Every placing of distinct gears of the tray (by place in the tray) on the axles that turns."""
    tray = [int(x) for x in v.get("tray") or []]
    n = int(v.get("axles", 0))
    out = set()
    for idx in itertools.permutations(range(len(tray)), n):
        g = [tray[i] for i in idx]
        if work04_turns(v, g) == -1:
            out.add(tuple(g))
    return sorted(out)


# ====================================================================== PIER-02: the hoist (6.2)

def pier02_solutions(v: dict) -> list[tuple]:
    ws = [int(x) for x in v.get("weights") or []]
    pole = int(v.get("pole", 0))
    out = []
    for r in range(1, len(ws) + 1):
        for c in itertools.combinations(ws, r):
            if sum(c) == pole:
                out.append(tuple(sorted(c)))
    return out


def distinct_sums(ws: list) -> bool:
    seen = set()
    for r in range(len(ws) + 1):
        for c in itertools.combinations(ws, r):
            if sum(c) in seen:
                return False
            seen.add(sum(c))
    return True


def pier02_marked(v: dict) -> list[int]:
    """The weights with notches (hard: one weight without — its weight is in the inventory)."""
    ws = [int(x) for x in v.get("weights") or []]
    if v.get("unmarked") is not None and int(v["unmarked"]) in ws:
        ws.remove(int(v["unmarked"]))
    return ws


# ====================================================================== PIER-04: the depth chart (6.4)

def pier04_waypoints(v: dict) -> list[tuple[int, int]]:
    return [tuple(int(c) for c in s["at"]) for s in v.get("route") or []]


def pier04_faults(v: dict) -> list[str]:
    """Every step names a place of the chart: the sign pile, the islet, a pile by its number, the water by the shore,
    the end of the jetty (the last step)."""
    out = []
    piles = {str(k): tuple(p) for k, p in (v.get("piles") or {}).items()}
    jetty = [tuple(c) for c in v.get("jetty") or []]
    route = v.get("route") or []
    gx, gy = (v.get("grid") or [8, 6])
    for i, s in enumerate(route):
        at = tuple(int(c) for c in s.get("at") or [])
        if len(at) != 2 or not (0 <= at[0] < gx and 0 <= at[1] < gy):
            out.append(f"step {i + 1}: {at} off the chart")
            continue
        st = s.get("step")
        if st == "from_sign" and at != tuple((v.get("sign_pile") or {}).get("at") or ()):
            out.append(f"step {i + 1}: from_sign is not the pile with the sign")
        elif st == "to_islet" and at != tuple(v.get("islet") or ()):
            out.append(f"step {i + 1}: to_islet is not the islet")
        elif st == "to_pile" and piles.get(str(s.get("n"))) != at:
            out.append(f"step {i + 1}: pile No. {s.get('n')} is not at {at}")
        elif st == "turn_shore" and at[1] != int(v.get("shore_row", gy - 1)) - 1:
            out.append(f"step {i + 1}: turn_shore is not the water by the shore")
        elif st == "along_shore" and (not jetty or at != jetty[-1] or i != len(route) - 1):
            out.append(f"step {i + 1}: along_shore is not the last step at the end of the jetty")
    if route and str(route[-1].get("step")) != "along_shore":
        out.append("the route does not end at the end of the jetty")
    cells = [tuple(p) for p in piles.values()] + [tuple(v.get("islet") or ()), tuple((v.get("sign_pile") or {}).get("at") or ())]
    if len(set(cells)) != len(cells):
        out.append("two places of the chart in one cell")
    return out


# ====================================================================== ARCH-03: the patent against the light (6.7)

def transform(at, rot: int, flip: bool) -> tuple[int, int]:
    """As zone 6: flip (mirror in x) then rotation clockwise (y down), relative to the fragment's cell."""
    x, y = int(at[0]), int(at[1])
    if flip:
        x = -x
    for _ in range((int(rot) // 90) % 4):
        x, y = -y, x
    return x, y


def arch03_pins(v: dict) -> set:
    pins = {tuple(p["at"]) for p in v.get("patent") or [] if p.get("f") == "pin"}
    pins |= {tuple(p) for p in v.get("decoy_pins") or []}
    return pins


def arch03_fits(v: dict, rot: int, flip: bool, cell) -> bool:
    pins = arch03_pins(v)
    marks = {p["f"]: tuple(p["at"]) for p in v.get("patent") or [] if p.get("f") != "pin"}
    for p in v.get("fragment") or []:
        x, y = transform(p["at"], rot, flip)
        at = (x + int(cell[0]), y + int(cell[1]))
        f = p["f"]
        if f == "hole":
            if at not in pins:
                return False
        elif f == "owl_circle":
            if marks.get("owl_circle") != at:
                return False
        elif f == "pendulum_square":
            if marks.get("scraped") != at:
                return False
    return True


def arch03_matches(v: dict) -> list:
    gx, gy = v.get("grid") or [7, 7]
    return [(r, f, (x, y)) for r in ROTS for f in (False, True) for x in range(gx) for y in range(gy)
            if arch03_fits(v, r, f, (x, y))]


def arch03_holes_only(v: dict) -> list:
    """Positions where the two holes alone sit on pinholes (the reperes and, on hard, the pins of the decoys)."""
    w = dict(v)
    w["fragment"] = [p for p in v.get("fragment") or [] if p.get("f") == "hole"]
    return arch03_matches(w)


def arch03_start_unclear(v: dict) -> list[str]:
    """QA zone 7 r1 Б-3: at the start the whole fragment is seen — every sign of it on the grid, none on a sign or a
    pinhole of the patent (the pendulum over the patent's owl hid both). Empty — clear."""
    rot, flip, cell = _pos(v.get("start") or {})
    gx, gy = v.get("grid") or [7, 7]
    signs = {tuple(p["at"]) for p in v.get("patent") or []} | arch03_pins(v)
    out = []
    for p in v.get("fragment") or []:
        x, y = transform(p["at"], rot, flip)
        at = (x + int(cell[0]), y + int(cell[1]))
        if not (0 <= at[0] < int(gx) and 0 <= at[1] < int(gy)):
            out.append(f"its {p['f']} at {at} is off the grid")
        elif at in signs:
            out.append(f"its {p['f']} at {at} lies on a sign of the patent")
    return out


def _pos(d: dict) -> tuple:
    return int(d.get("rot", 0)) % 360, bool(d.get("flip", False)), tuple(int(x) for x in d.get("cell", [0, 0]))


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_07.yaml → d["slice7"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_07.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice7"] = raw.get("slice") or {}
    for ev in raw.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            have.update(ev)
    dbg = d["slice"].setdefault("debug", {})
    for key in ("start_points", "test_starts"):
        lst = dbg.setdefault(key, dbg.get(key) or [])
        known = {sp.get("id") for sp in lst}
        for sp in (d["slice7"].get("debug") or {}).get(key, []) or []:
            if sp.get("id") not in known:
                lst.append(sp)


def zone7_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice7") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zones 4, 6): a new zone-7 viewpoint whose blockout panorama (programmer 2, blockout_zone7.gd)
    is not rendered yet — its close-ups and anchors wait for that render; a missing picture is a warning. Turns back
    into an error by itself once assets/pano/<panorama> exists."""
    if not zone7_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice7") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def item_awaiting_render(d: dict, iid: str) -> bool:
    return iid in ((d.get("slice7") or {}).get("items_new") or []) and blockout_pending(d)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    """A zone-7 close-up / sprite / anchor named in slice_07.yaml (assets_new, anchors_new, sprites_new) while the
    zone-7 blockout is not rendered."""
    s7 = d.get("slice7") or {}
    names = set(s7.get("assets_new") or []) | set(s7.get("anchors_new") or []) | set(s7.get("sprites_new") or [])
    return asset in names and blockout_pending(d)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    """A transition into or out of a new zone-7 viewpoint (PIER-1 ↔ SHED-1, GAL-1 ↔ ARCH-1) before the render: its mark
    anchor comes with the blockout (exit:<from>><to>)."""
    return (zone7_vp(d, vid) or zone7_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    """A zone-7 patch layer (slice_07.yaml layers) before the blockout render."""
    ids = {str(l.get("id")) for l in (d.get("slice7") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


# ====================================================================== data_build: checks (spec 11.2)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE7_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def check_work04(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-WORK-04", lvl)
        w = f"values/{prof}.yaml PZ-WORK-04 ({lvl})"
        chain = work04_chain(v)
        ans = [int(x) for x in v.get("answer") or []]
        tray = [int(x) for x in v.get("tray") or []]
        if len(chain) != int(v.get("axles", 0)) or chain != ans:
            rep.err(f"{w}: the drawing gives {chain}, answer {ans} (11.2 п. 2)")
        for g in ans:
            if tray.count(g) != 1:
                rep.err(f"{w}: the wheel {g} is in the tray {tray.count(g)} times, must be once (11.2 п. 2)")
        for g in tray:
            if g not in ans and g in chain:
                rep.err(f"{w}: the spare {g} equals a wheel of the chain (11.2 п. 2)")
        for why in work04_tray_tells(tray, ans):
            rep.err(f"{w}: the tray {tray} gives the answer away — {why} (QA zone 7 r1 Б-2)")
        sols = work04_solutions(v)
        if sols != [tuple(ans)]:
            rep.err(f"{w}: {len(sols)} placings turn the drive ({sols[:3]}), must be one (11.2 п. 2)")
        if lvl == "easy" and "teeth" not in (v.get("drawing") or {}):
            rep.err(f"{w}: easy shows the teeth of every axle (6.1)")
        if lvl == "hard" and not (v.get("drawing") or {}).get("ida_cards"):
            rep.err(f"{w}: hard — the bottom of the drawing is in Ida's cards (6.1)")


def check_pier02(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-PIER-02", lvl)
        w = f"values/{prof}.yaml PZ-PIER-02 ({lvl})"
        marked = pier02_marked(v)
        if not distinct_sums(marked):
            rep.err(f"{w}: the weights with notches {marked} have two sets of one weight (11.2 п. 3)")
        sols = pier02_solutions(v)
        if sols != [tuple(sorted(int(x) for x in v.get("answer") or []))]:
            rep.err(f"{w}: sets equal to the pole {sols}, must be one = answer (11.2 п. 3)")
        if v.get("unmarked") is not None:
            if sum(marked) >= int(v.get("pole", 0)):
                rep.err(f"{w}: the pole can be balanced without the unmarked weight (6.2: it must be needed)")
            if int(v["unmarked"]) not in [int(x) for x in v.get("answer") or []]:
                rep.err(f"{w}: the unmarked weight is not in the answer")
        if not v.get("measure_gate"):
            rep.err(f"{w}: measure_gate: true — the exception from ≥ 300 (decision 63 п. 3)")


def check_arch02(d, rep, prof, vals) -> None:
    code_lists = []
    for k, e in vals.items():
        if k == "PZ-ARCH-02" or not isinstance(e, dict):
            continue
        for lvl in ("all",) + LEVELS:
            for kk, x in (e.get(lvl) or {}).items() if isinstance(e.get(lvl), dict) else []:
                if isinstance(x, list) and len(x) == 5 and all(isinstance(i, int) for i in x):
                    code_lists.append((k, kk, x))
    for lvl in LEVELS:
        v = values(vals, "PZ-ARCH-02", lvl)
        w = f"values/{prof}.yaml PZ-ARCH-02 ({lvl})"
        pat = [int(x) for x in v.get("patent_no") or []]
        if len(pat) != 5 or not all(0 <= x <= 9 for x in pat):
            rep.err(f"{w}: patent_no is 5 digits")
        start = [int(x) for x in v.get("wheels_start") or []]
        if len(start) != 5 or any(a == b for a, b in zip(start, pat)):
            rep.err(f"{w}: wheels_start {start} must differ from the patent on every wheel (11.2 п. 4)")
        ser = v.get("serial_no")
        if lvl == "easy" and ser:
            rep.err(f"{w}: easy has no serial number on the plate (6.6)")
        if lvl != "easy" and (not ser or [int(x) for x in ser] == pat):
            rep.err(f"{w}: serial_no must be on the plate and ≠ the patent (11.2 п. 4)")
        for k, kk, x in code_lists:
            if x == pat:
                rep.err(f"{w}: the patent number repeats {k}.{kk} (11.2 п. 4)")


def check_arch03(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-ARCH-03", lvl)
        w = f"values/{prof}.yaml PZ-ARCH-03 ({lvl})"
        tgt = _pos(v.get("target") or {})
        m = arch03_matches(v)
        if m != [tgt]:
            rep.err(f"{w}: the fragment fits at {m}, must be only the target {tgt} (11.2 п. 5)")
        if _pos(v.get("start") or {}) == tgt:
            rep.err(f"{w}: the start is the answer")
        for why in arch03_start_unclear(v):
            rep.err(f"{w}: the start {v.get('start')} — {why} (QA zone 7 r1 Б-3)")
        dec = [tuple(p) for p in v.get("decoy_pins") or []]
        if lvl == "hard":
            if len(dec) != 2:
                rep.err(f"{w}: hard has 2 false pinholes (6.7)")
            else:
                real = [tuple(p["at"]) for p in v.get("patent") or [] if p.get("f") == "pin"]
                dist = lambda a, b: sorted((abs(a[0] - b[0]), abs(a[1] - b[1])))
                if len(real) == 2 and dist(*dec) == dist(*real):
                    rep.err(f"{w}: the false pinholes are as far apart as the register marks (11.2 п. 5)")
        elif dec:
            rep.err(f"{w}: false pinholes only on hard (6.7)")


def check_arch04(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-ARCH-04", lvl)
        w = f"values/{prof}.yaml PZ-ARCH-04 ({lvl})"
        if int(v.get("sum_true", 0)) == int(v.get("sum_altered", 0)):
            rep.err(f"{w}: sum_true = sum_altered (11.2 п. 8)")
        if not str(v.get("invoice_no", "")):
            rep.err(f"{w}: invoice_no — one number on both copies (11.2 п. 8)")
        n = int(v.get("pieces", 0)) + int(v.get("foreign", 0))
        if len(v.get("start_rot") or []) != n:
            rep.err(f"{w}: start_rot has {len(v.get('start_rot') or [])} turns for {n} scraps")
        if not v.get("rotate") and any(int(r) for r in v.get("start_rot") or []):
            rep.err(f"{w}: no turning on this level — the scraps lie straight")
        if not set(v.get("differ") or []) <= set(v.get("fields") or []):
            rep.err(f"{w}: differ ⊄ fields")
        if "stamp" in (v.get("fields") or []) or "stamp" in (v.get("differ") or []):
            rep.err(f"{w}: the stamp {{felix_reg_no}} is not a field of the comparison (decision 71 п. 6)")
    # decision 71 п. 6: Felix's registration number — one key PZ-SEC-02.all.felix_reg_no (the stamp on the folder's
    # invoice here, the safe letters of SEC-02 and PASS-04 later), the same on every level
    reg = {lvl: str(values(vals, "PZ-SEC-02", lvl).get("felix_reg_no", "")) for lvl in LEVELS}
    w = f"values/{prof}.yaml PZ-SEC-02.all.felix_reg_no"
    if not reg["easy"]:
        rep.err(f"{w}: missing — the stamp on the ARCH-04 invoice needs it (decision 71 п. 6)")
    elif len(set(reg.values())) != 1:
        rep.err(f"{w}: one number on every level (the stamp and the letters are the same paper trail)")
    elif not re.fullmatch(r"[0-9]{2}/[0-9]{2}", reg["easy"]):
        rep.err(f"{w}: '{reg['easy']}' — digits only, NN/NN (decision 72; the words are in the string)")
    else:
        first = int(re.split(r"[/\-]", reg["easy"])[0])
        for lvl in LEVELS:                     # slice-08-spec 11.2 п. 4: the first part is not a mark of SEC-02's calendar
            sv = values(vals, "PZ-SEC-02", lvl)
            if any(first in (sv.get(k) or []) for k in ("felix_dots", "tarn_dots", "felix_circles")):
                rep.err(f"{w}: the first part {first} is a mark of the SEC-02 calendar ({lvl})")


def check_pier04(d, rep, prof, vals) -> None:
    want = {"easy": 3, "normal": 5, "hard": 7}
    for lvl in LEVELS:
        v = values(vals, "PZ-PIER-04", lvl)
        w = f"values/{prof}.yaml PZ-PIER-04 ({lvl})"
        for f in pier04_faults(v):
            rep.err(f"{w}: {f}")
        if len(v.get("route") or []) != want[lvl]:
            rep.err(f"{w}: {len(v.get('route') or [])} steps, the spec has {want[lvl]} (6.4)")


SEARCH_PX = (1600, 720)          # cu_shed_search
SEARCH_MIN_PX = 96


def check_search(d, rep, prof, vals) -> None:
    for pz, key, want in (("PZ-PIER-03", "targets", {"easy": 4, "normal": 6, "hard": 8}),):
        for lvl in LEVELS:
            v = values(vals, pz, lvl)
            w = f"values/{prof}.yaml {pz} ({lvl})"
            spots = v.get("spots") or {}
            tg = v.get(key) or []
            if len(tg) != want[lvl]:
                rep.err(f"{w}: {len(tg)} {key}, the spec has {want[lvl]}")
            for t in tg:
                if t not in spots:
                    rep.err(f"{w}: {t} has no place")
            r = float(v.get("radius", 0.05))
            pts = [tuple(spots[t]["at"]) for t in tg if t in spots] + [tuple(p) for p in v.get("decoys") or []]
            # QA zone 7 paint r1 Б-1: places are fractions of the painted picture cu_shed_search (1600×720); two of
            # them (targets, decoys) at least 96 px apart there — the game's tap radius is ≥ 48 dp on the screen
            for a, b in itertools.combinations(pts, 2):
                d_px = (((a[0] - b[0]) * SEARCH_PX[0]) ** 2 + ((a[1] - b[1]) * SEARCH_PX[1]) ** 2) ** 0.5
                if d_px < SEARCH_MIN_PX:
                    rep.err(f"{w}: two places {a} {b} are {d_px:.0f} px apart on the picture, < {SEARCH_MIN_PX}")
            for t in tg:
                at = (spots.get(t) or {}).get("at") or [-1, -1]
                if not (0 <= float(at[0]) <= 1 and 0 <= float(at[1]) <= 1):
                    rep.err(f"{w}: {t} at {at} is off the picture")
                sp = spots.get(t) or {}
                for dec in v.get("decoys") or []:                  # a decoy never inside a target's zone
                    e = (((float(dec[0]) - float(at[0])) / float(sp.get("rx", r))) ** 2
                         + ((float(dec[1]) - float(at[1])) / float(sp.get("ry", r))) ** 2) ** 0.5
                    if e <= 1.0:
                        rep.err(f"{w}: the decoy {dec} lies in the zone of {t}")
            # the places the artist drew (docs/art/zone7/pier03_targets.yaml) — the values follow the picture
            art = (GAME.parent / "docs/art/zone7/pier03_targets.yaml")
            if art.exists():
                drawn = yaml.safe_load(art.read_text(encoding="utf-8")) or {}
                for t, e in (drawn.get("targets") or {}).items():
                    sp = spots.get(t) or {}
                    if [float(x) for x in sp.get("at") or []] != [float(x) for x in e["at"]] or \
                            float(sp.get("rx", -1)) != float(e["rx"]) or float(sp.get("ry", -1)) != float(e["ry"]):
                        rep.err(f"{w}: {t} {sp} ≠ the drawn place {e} (docs/art/zone7/pier03_targets.yaml)")
                want_dec = sorted(tuple(float(x) for x in d_["at"]) for d_ in drawn.get("decoys") or [])
                if sorted(tuple(float(x) for x in p) for p in v.get("decoys") or []) != want_dec:
                    rep.err(f"{w}: decoys {v.get('decoys')} ≠ the drawn ones {want_dec}")
        for lvl in LEVELS:                                        # decision 70: the pause against guessing — N / H
            g = values(vals, pz, lvl).get("guess")
            w = f"values/{prof}.yaml {pz} ({lvl})"
            if lvl == "easy":
                if g:
                    rep.err(f"{w}: easy has no pause against guessing (decision 70)")
            elif not g or int(g.get("taps", 0)) < 2 or not g.get("pauses") or \
                    any(float(a) <= 0 or float(b) < float(a) for a, b in zip(g["pauses"], list(g["pauses"])[1:] + [g["pauses"][-1]])):
                rep.err(f"{w}: guess {{taps, pauses: growing}} — the pause against guessing (decision 70a)")
        hard = values(vals, pz, "hard")
        if "net_pressed" not in (hard.get("targets") or []):
            rep.err(f"values/{prof}.yaml {pz}: hard — the eighth target is the pressed net (6.3 v0.2)")


# ====================================================================== ARCH-05: the tower door (6.9 v0.3)

ARCH05_DIFFS = {"easy": 3, "normal": 5, "hard": 6}
ARCH05_PICTURE = (770, 346)     # px of each picture on the 1600×720 screen (zone7_puzzle_screen.gd _photo_rects)
ARCH05_MIN_PX = 72              # 1.5 × the 48 px hit radius
ARCH05_GONE = ("obs_shutter_ajar", "CL-TOWER-SHUTTER", "Q-TOWER-SHUTTER")     # v0.2 → v0.3 (11.2 п. 11)


def arch05_latest(v: dict) -> list:
    """Hard: what the old photo shows and the late one does not yet — what changed after photo_year_late."""
    late = set(v.get("late_differences") or [])
    return [d for d in v.get("differences") or [] if d in late]


def tower_photo_spots() -> dict:
    """SPOTS and ORDER of tools/make_tower_photos.py (read as text: the tool needs numpy / PIL, data_build does not)."""
    import ast
    src = (GAME / "tools" / "make_tower_photos.py").read_text(encoding="utf-8")
    out = {}
    for node in ast.parse(src).body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Name) \
                and node.targets[0].id in ("SPOTS", "ORDER"):
            out[node.targets[0].id] = ast.literal_eval(node.value)
    return out


def arch05_faults(v_by_level: dict) -> list[str]:
    """11.2 п. 11 on the values of one profile: {easy: v, normal: v, hard: v}."""
    out = []
    diffs = {lvl: list(v_by_level[lvl].get("differences") or []) for lvl in LEVELS}
    for lvl in LEVELS:
        v = v_by_level[lvl]
        if len(diffs[lvl]) != ARCH05_DIFFS[lvl]:
            out.append(f"{lvl}: {len(diffs[lvl])} differences, the spec has {ARCH05_DIFFS[lvl]}")
        spots = v.get("spots") or {}
        for t in diffs[lvl]:
            if t not in spots:
                out.append(f"{lvl}: {t} has no place")
        if "door" not in diffs[lvl]:
            out.append(f"{lvl}: d1 «door» (the ring and the keyhole) is a difference on every level")
        want_photos = ["old", "late"] if lvl == "hard" else ["old"]
        if list(v.get("photos") or []) != want_photos:
            out.append(f"{lvl}: photos {v.get('photos')}, the spec has {want_photos}")
        if lvl != "hard" and (v.get("mode") != "find_all" or not v.get("counter")):
            out.append(f"{lvl}: find_all with a counter (6.9)")
    for a, b in (("easy", "normal"), ("normal", "hard")):
        if not set(diffs[a]) <= set(diffs[b]):
            out.append(f"differences {a} ⊄ {b}")
    spots = v_by_level["hard"].get("spots") or {}
    if not set(diffs["hard"]) <= set(spots):
        out.append("differences hard ⊄ spots")
    hard = v_by_level["hard"]
    ans = hard.get("answer")
    if hard.get("mode") != "answer_one" or hard.get("counter"):
        out.append("hard: answer_one, no counter (6.9)")
    if ans != "door" or ans not in diffs["hard"]:
        out.append(f"hard: the answer is d1 «door», one of the differences (got {ans})")
    if list(hard.get("late_differences") or []) != [ans]:
        out.append(f"hard: late_differences must be exactly [answer] (got {hard.get('late_differences')})")
    if arch05_latest(hard) != [ans]:
        out.append(f"hard: what changed after the late photo is {arch05_latest(hard)}, must be only the answer")
    r = float(hard.get("radius", 0.05))
    pts = [(k, tuple(spots[k]["at"])) for k in spots]
    for (ka, a), (kb, b) in itertools.combinations(pts, 2):
        if ((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2) ** 0.5 < 2 * r:
            out.append(f"spots {ka} {a} and {kb} {b} closer than two radii")
    # QA z7 r1: on the screen (each picture ≈ ARCH05_PICTURE px) a tap reaches ≥ 48 dp (UiKit.TAP / 2 = 48 px) and the
    # nearest difference wins — two of them closer than ARCH05_MIN_PX would share a fingertip
    pw, ph = ARCH05_PICTURE
    for (ka, a), (kb, b) in itertools.combinations(pts, 2):
        if math.hypot((a[0] - b[0]) * pw, (a[1] - b[1]) * ph) < ARCH05_MIN_PX:
            out.append(f"spots {ka} and {kb}: {math.hypot((a[0] - b[0]) * pw, (a[1] - b[1]) * ph):.0f} px apart on the "
                       f"screen picture {pw}×{ph}, need ≥ {ARCH05_MIN_PX}")
    for k, (x, y) in pts:
        if not (r <= x <= 1 - r and r <= y <= 1 - r):
            out.append(f"spot {k} ({x}, {y}) too close to the edge of cu_alley_tower")
    y0, y1 = hard.get("photo_year"), hard.get("photo_year_late")
    if not (isinstance(y0, int) and isinstance(y1, int) and y0 < y1 <= 1930):
        out.append(f"photo_year {y0} < photo_year_late {y1} ≤ 1930")
    return out


ZONE7_SNAPS_DRAWN = {"SNAP-ARCH-PATENT": "snap_arch_patent", "SNAP-ARCH-INVOICE": "snap_arch_invoice",
                     "SNAP-BLUEPRINT": "snap_blueprint"}   # zone7_snaps.gd
ZONE7_SNAPS_PICTURES = ("SNAP-ARCH-TOWER-OLD", "SNAP-ARCH-TOWER-LATE")


def _picture(asset: str) -> bool:
    return any((GAME / "assets" / kind / f"{asset}.{e}").exists() for kind in ("snap", "cu", "items")
               for e in ("png", "webp", "jpg"))


def check_snaps(d, rep) -> None:
    """QA zone 7 paint r1 С-6: every zone-7 snapshot shows what it is about — a value snapshot is drawn by
    scripts/ui/zone7_snaps.gd (its asset names that), a photograph is a picture of its own for every level."""
    snaps = d.get("snapshots") or {}
    for sid, asset in ZONE7_SNAPS_DRAWN.items():
        if sid in snaps and snaps[sid].get("asset") != asset:
            rep.err(f"notebook {sid}: asset {snaps[sid].get('asset')} — drawn from values, asset must be {asset} (С-6)")
    for sid in ZONE7_SNAPS_PICTURES:
        s = snaps.get(sid) or {}
        names = [s.get("asset")] + list((s.get("asset_by_level") or {}).values())
        if sid == "SNAP-ARCH-TOWER-OLD" and set((s.get("asset_by_level") or {})) != set(LEVELS):
            rep.err(f"notebook {sid}: asset_by_level for {list(LEVELS)} — the old print has the level's differences")
        for a in names:
            if not a or str(a).startswith("cu_arch_") or not _picture(str(a)):
                rep.err(f"notebook {sid}: picture {a} missing or not the photograph (tools/make_tower_photos.py, С-6)")
    # revisit 18.12: on hard the drive drawing is torn at the bottom (DLG-WORK-125) — on the snapshot too
    hard = ((snaps.get("SNAP-WORK-DRIVE") or {}).get("asset_by_level") or {}).get("hard")
    if "SNAP-WORK-DRIVE" in snaps and (hard != "work_drive_torn" or not _picture(str(hard))):
        rep.err("notebook SNAP-WORK-DRIVE: hard shows the torn drawing work_drive_torn (tools/make_drive_snap.py)")
    for k, par in (("snap.arch_tower_old", "photo_year"), ("snap.arch_tower_late", "photo_year_late")):
        for lang in ("ru", "en"):
            if "{%s}" % par not in str(((d.get("strings") or {}).get(k) or {}).get(lang) or ""):
                rep.err(f"string {k}.{lang}: the title names the year {{{par}}} from values (revisit 18.12)")
    t, r = (d["values"].get("test") or {}), (d["values"].get("release") or {})
    if "PZ-ARCH-05" in r:
        for lvl in LEVELS:
            if (values(t, "PZ-ARCH-05", lvl).get("differences") != values({**t, **r}, "PZ-ARCH-05", lvl).get("differences")):
                rep.err(f"values PZ-ARCH-05 ({lvl}): differences differ between test and release — the snapshot "
                        f"assets/snap/arch_tower_old_{lvl}.jpg is one picture for both")


def check_arch05(d, rep, prof, vals) -> None:
    w = f"values/{prof}.yaml PZ-ARCH-05"
    for f in arch05_faults({lvl: values(vals, "PZ-ARCH-05", lvl) for lvl in LEVELS}):
        rep.err(f"{w}: {f}")
    tp = tower_photo_spots()
    spots = values(vals, "PZ-ARCH-05", "hard").get("spots") or {}
    if list(spots) != list(tp.get("ORDER", [])):
        rep.err(f"{w}: spots {list(spots)} ≠ the layers d1…d6 of tools/make_tower_photos.py {tp.get('ORDER')}")
    for k, at in (tp.get("SPOTS") or {}).items():
        if k in spots and [round(float(x), 3) for x in spots[k].get("at", [])] != [round(float(x), 3) for x in at]:
            rep.err(f"{w}: spot {k} {spots[k].get('at')} ≠ make_tower_photos.py {list(at)}")


# ---------------------------------------------------------------- texts (spec 11.2 п. 7; texts 14.2)

ZONE7_RULES = {
    "ru": [r"смаз\w*", r"масл\w*", r"потайн\w*\s+ход\w*", r"ход\w*\s+в\s+стен\w*", r"23[:.]30", r"Гримм\w*",
           r"соавтор\w*"],
    "en": [r"grease\w*", r"\boil\w*", r"lubric\w*", r"secret\s+passage\w*", r"passage\w*\s+in\s+the\s+wall\w*",
           r"23[:.]30", r"11[:.]30\s*p\.?m", r"Grimm\w*", r"co-?author\w*"],
}
ZONE7_TOGETHER = [("ru", r"Феликс\w*|\bРом\w*", r"виноват\w*|украл\w*|сжёг|сжег|подделал\w*"),
                  ("en", r"\bFelix\b|\bRom\b", r"guilty|stole|burn(ed|t)|forged")]


def _zone7_fields() -> list[tuple[str, str, str]]:
    """(id or key, lang, text) of every zone-7 line and UI string (lines_zone7.yaml, strings_zone7.yaml)."""
    out = []
    lp = GAME / "data" / "lines" / "lines_zone7.yaml"
    sp = GAME / "data" / "ui" / "strings_zone7.yaml"
    if lp.exists():
        for e in (yaml.safe_load(lp.read_text(encoding="utf-8")) or {}).get("lines", []):
            out.append((e["line_id"], "ru", str(e.get("text_ru") or "")))
            out.append((e["line_id"], "en", str(e.get("text_en") or "")))
    if sp.exists():
        for k, e in ((yaml.safe_load(sp.read_text(encoding="utf-8")) or {}).get("strings") or {}).items():
            if isinstance(e, dict):
                out.append((k, "ru", str(e.get("ru") or "")))
                out.append((k, "en", str(e.get("en") or "")))
    return out


def check_texts(d, rep) -> None:
    """11.2 п. 7: no line or string of zone 7 names Felix guilty, the passages, the grease, the second key time 23:30;
    «Гримм» nowhere in zone 7 (texts 14.2); numbers of the puzzles only from values."""
    for ident, lang, t in _zone7_fields():
        for rx in ZONE7_RULES[lang]:
            if re.search(rx, t, re.IGNORECASE | re.UNICODE):
                rep.err(f"zone 7 text {ident}.{lang}: «{rx}» (slice-07-texts 14.2, spec 11.2 п. 7)")
        for lg, a, b in ZONE7_TOGETHER:
            if lg == lang and re.search(a, t, re.I | re.U) and re.search(b, t, re.I | re.U):
                rep.err(f"zone 7 text {ident}.{lang}: Felix with an accusation (slice-07-texts 14.2 п. 4)")
    st = d.get("strings") or {}
    for k in ("doc.shed.inventory.unmarked", "plate.patent", "plate.serial", "doc.arch.invoice",
              "doc.arch.invoice_folder", "doc.arch.photo.back", "doc.arch.photo.back_late", "map.route.to_pile"):
        e = st.get(k) or {}
        for lang in ("ru", "en"):
            t = str(e.get(lang) or "")
            if t and "{" not in t:
                rep.err(f"string {k}.{lang}: the number must come from values (11.2 п. 8)")


    # ARCH-04 (QA zone 7 r1): the invoice's year — {invoice_year}, the year in values invoice_no (release 1928/062)
    for k in ("card.cl_altered_invoice", "snap.arch_invoice"):
        for lang in ("ru", "en"):
            t = str((st.get(k) or {}).get(lang) or "")
            if "{invoice_year}" not in t or any(y in t for y in ("1927", "1928")):
                rep.err(f"string {k}.{lang}: the year is {{invoice_year}} from values (invoice_no)")

    # decision 71 п. 6: the stamp text takes the number from values
    for lang in ("ru", "en"):
        if "{felix_reg_no}" not in str((st.get("doc.arch.invoice_stamp") or {}).get(lang) or ""):
            rep.err(f"string doc.arch.invoice_stamp.{lang}: the number is {{felix_reg_no}} from values")
    regs = [str(((d["values"].get(p) or {}).get("PZ-SEC-02") or {}).get("all", {}).get("felix_reg_no", ""))
            for p in ("test", "release") if p in d["values"]]
    if len(regs) == 2 and regs[0] and regs[0] == regs[1]:
        rep.err("values PZ-SEC-02.all.felix_reg_no: test and release must differ")
    for p in ("test", "release"):
        fp = GAME / "data" / "values" / f"{p}.yaml"
        if fp.exists() and len(re.findall(r"(?m)^PZ-SEC-02:", fp.read_text(encoding="utf-8"))) > 1:
            rep.err(f"values/{p}.yaml: PZ-SEC-02 twice — the second block hides felix_reg_no (one block)")

    # ARCH-05 (11.2 п. 11): the years of the photographs only from values
    for k, par in (("doc.arch.photo.back", "photo_year"), ("doc.arch.photo.back_late", "photo_year_late")):
        for lang in ("ru", "en"):
            if "{%s}" % par not in str((st.get(k) or {}).get(lang) or ""):
                rep.err(f"string {k}.{lang}: the year is {{{par}}} from values (11.2 п. 11)")
    lines = d.get("lines") or {}
    for lid in ("DLG-ARCH-052-H", "LOGIC-ARCH-05-H", "FB-ARCH05-OLD"):
        ln = lines.get(lid) or {}
        for lang in ("ru", "en"):
            if "{photo_year_late}" not in str(ln.get(f"template_{lang}") or ""):
                rep.err(f"line {lid}.{lang}: the year is {{photo_year_late}} from values (11.2 п. 11)")
    for f in sorted((GAME / "data").rglob("*.yaml")):
        txt = f.read_text(encoding="utf-8")
        for gone in ARCH05_GONE:
            if gone in txt:
                rep.err(f"{f.relative_to(GAME)}: «{gone}» — gone in slice-07-spec v0.3 (11.2 п. 11)")


# ---------------------------------------------------------------- flow and graph

def check_flow(d, rep) -> None:
    nodes = d.get("progression", {}).get("nodes", []) or []
    for n in nodes:
        if n.get("zone") != 7 or n.get("kind") != "puzzle":
            continue
        if n.get("screen") not in ZONE7_SCREENS:
            rep.err(f"{n.get('id')}: zone-7 screen '{n.get('screen')}' is not built (Zone7PuzzleScreen)")
        if n.get("item_gate") and n.get("id") != "PZ-ARCH-01":
            rep.err(f"{n.get('id')}: item_gate — only ARCH-01 (11.2 п. 10)")
    s7 = d.get("slice7") or {}
    for vid in s7.get("viewpoints_new") or []:
        if vid not in d.get("viewpoints", {}):
            rep.err(f"slice_07 viewpoints_new: {vid} is not in viewpoints.yaml")
    # 11.2 п. 6: after EV-FRAG-IDA no puzzle needs the fragment
    for n in nodes:
        if int(n.get("zone", 0) or 0) >= 7 and n.get("id") != "PZ-ARCH-03" \
                and "IT-BLUEPRINT-FRAG" in ((n.get("requires") or {}).get("items") or []):
            rep.err(f"{n['id']}: needs IT-BLUEPRINT-FRAG after EV-FRAG-IDA (11.2 п. 6)")
    frag = (s7.get("fragment_scene") or {})
    if "IT-BLUEPRINT-FRAG" not in (frag.get("takes") or []) or "SNAP-BLUEPRINT" not in (frag.get("keeps") or []):
        rep.err("slice_07 fragment_scene: takes IT-BLUEPRINT-FRAG, keeps SNAP-BLUEPRINT (11.2 п. 6)")
    # 11.2 п. 9: the topic «Мансарда» only after the hatch was seen
    dialogs = (d.get("npcs") or {}).get("dialogs") or {}
    for dl in (dialogs.values() if isinstance(dialogs, dict) else dialogs):
        if dl.get("id") != "FELIXSTUDY":
            continue
        for t in dl.get("topics", []) or []:
            if t.get("id") == "FELIXSTUDY.archive":
                flat = yaml.safe_dump(t.get("when"))
                if "HS-GAL-HATCH" not in flat:
                    rep.err("FELIXSTUDY.archive: opens only after the hatch was seen (11.2 п. 9)")


def _req_ok(req: dict, done: set) -> bool:
    req = req or {}
    if not all(str(x) in done for x in req.get("all_of") or []):
        return False
    anys = req.get("any_of") or []
    if anys and not any(all(str(x) in done for x in (grp if isinstance(grp, list) else [grp])) for grp in anys):
        return False
    for key in ("clues", "items"):
        if not all(str(x) in done for x in req.get(key) or []):
            return False
    return all(str(f) in done for f in req.get("flags") or [])


def graph_walk(d: dict, branch: str) -> list:
    """11.2 п. 1: the zone from its entry to EV-ZONE7-END by one branch of Ф-IV-2 — "study" (the plate on Midnight)
    or "hall" (the plate in the hall clock). The bonuses and ARCH-04 are walked too when they can be."""
    nodes = d.get("progression", {}).get("nodes", []) or []
    done = {"ev.EV-ZONE7-ENTER", "IT-BLUEPRINT-FRAG", "SNAP-BLUEPRINT", "SNAP-WORK-DRIVE"}
    for n in nodes:
        if int(n.get("zone", 0) or 0) < 7:
            done.add(n["id"])
            done.update(str(u) for u in n.get("unlocks") or [])
    pool = [n for n in nodes if int(n.get("zone", 0) or 0) == 7]
    looks = {"study": "seen.z7_plate_study", "hall": "seen.z7_plate_hall"}
    order: list = []
    progress = True
    while progress:
        progress = False
        if "IT-ANCHOR-KEY" in done and "GT-P06" not in done:
            done.add("GT-P06")
            order.append("GT-P06")
            progress = True
        if "GT-P30" in done and looks[branch] not in done:
            done.update([looks[branch], "CL-PATENT-NO"])        # Ф-IV-2: a plate on the way
            progress = True
        if "PZ-ARCH-02" in done and "seen.hs.HS-ARCH-PHOTOS" not in done:
            done.update(["seen.hs.HS-ARCH-PHOTOS", "SNAP-ARCH-TOWER-OLD"])
            progress = True
        for n in pool:
            nid = n["id"]
            if nid in done or not _req_ok(n.get("requires") or {}, done):
                continue
            done.add(nid)
            done.update(str(u) for u in n.get("unlocks") or [])
            if nid.startswith("EV-"):
                done.add("ev." + nid)
            order.append(nid)
            progress = True
    return order


def check_graph(d, rep) -> None:
    mand = [n["id"] for n in d.get("progression", {}).get("nodes", []) or []
            if int(n.get("zone", 0) or 0) == 7 and n.get("mandatory")]
    for branch in ("study", "hall"):
        order = graph_walk(d, branch)
        if "EV-ZONE7-END" not in order:
            rep.err(f"zone 7 graph ({branch}): stuck after {order} (11.2 п. 1)")
        miss = [m for m in mand if m not in order]
        if miss:
            rep.err(f"zone 7 graph ({branch}): mandatory {miss} not reached")


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE7_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE7_PUZZLES):
        rep.err("values/release.yaml: no zone 7 values (spec 10.2)")
    for prof, vals in _profiles(d):
        check_work04(d, rep, prof, vals)
        check_pier02(d, rep, prof, vals)
        check_pier04(d, rep, prof, vals)
        check_search(d, rep, prof, vals)
        check_arch05(d, rep, prof, vals)
        check_arch02(d, rep, prof, vals)
        check_arch03(d, rep, prof, vals)
        check_arch04(d, rep, prof, vals)
    check_texts(d, rep)
    check_snaps(d, rep)
    check_flow(d, rep)
    check_graph(d, rep)
    return {}


# ====================================================================== report

def report(data_dir: Path) -> int:
    test = yaml.safe_load((data_dir / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    for prof in ("test", "release"):
        vals = dict(test)
        vals.update(yaml.safe_load((data_dir / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
        print(f"== {prof}")
        for lvl in LEVELS:
            w4 = values(vals, "PZ-WORK-04", lvl)
            p2 = values(vals, "PZ-PIER-02", lvl)
            a3 = values(vals, "PZ-ARCH-03", lvl)
            print(f"  {lvl}: WORK-04 chain {work04_chain(w4)}, placings that turn {work04_solutions(w4)}; "
                  f"PIER-02 sets = pole {pier02_solutions(p2)}; ARCH-03 fits {arch03_matches(a3)}, "
                  f"holes alone on pins at {len(arch03_holes_only(a3))} positions; "
                  f"PIER-04 route {pier04_waypoints(values(vals, 'PZ-PIER-04', lvl))}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
