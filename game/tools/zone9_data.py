#!/usr/bin/env python3
"""Zone 9 «Поздний вечер дня 2: детская, будуар, „Ночь 2“» (docs/levels/slice-09-spec.md v0.2; brief 74, 75): solvers,
checks (spec 11.2). data_build.py calls extend_load() and check(); tools/test_zone9_solvers.py calls the solvers on the
values of both profiles.

  nurs01_solutions(v, colours) → the top faces whose sign has the colour of its carriage (must be one)
  nurs02_mirror(room, wall)    → the wall of the plan for a door seen in the doll's house (it stands back to Clara)
  nurs03_solutions(v)          → every set of rails + switch positions that takes the engine to the tunnel (must be one)
  boud01_subsets(v)            → the pens whose grams make the counterweight (must be one)
  boud03_solutions(v, branch)  → every grid the documents of one Ф-IV-1 branch allow (must be one)
  case04_solutions(v, lvl, owned) → every filling of the board with the clue cards owned (must be one)

  python3 game/tools/zone9_data.py --report     # solver results for both profiles
"""
from __future__ import annotations

import argparse
import itertools
import re
import sys
from pathlib import Path

import yaml

import zone5_data

LEVELS = ("easy", "normal", "hard")
ZONE9_PUZZLES = ("PZ-NURS-01", "PZ-NURS-02", "PZ-NURS-03", "PZ-BOUD-01", "PZ-BOUD-02", "PZ-BOUD-03", "PZ-CASE-04")
# one blockout screen class, a mode per puzzle (scripts/puzzles/zone9_puzzle_screen.gd); CASE-04 — the board of zone 4
ZONE9_SCREENS = ("cubes", "dollhouse", "train", "secretaire", "ballerina", "leaks_grid")
GAME = Path(__file__).resolve().parent.parent
WALLS = ("N", "E", "S", "W")
MIRROR = {"N": "N", "S": "S", "E": "W", "W": "E"}   # back to Clara: west of the house is on her right (6.2)
FACINGS = ("front", "right", "back", "left")
ARMS = ("down", "side", "up")
CONFUSED = ({"moon", "wave"}, {"owl", "gear"})       # blue / light blue, white / grey on one cube — never (6.1)
NOTE_DATE = [14, 10]                                  # the doctor's note of CONS-02: «14 окт.» (the plot, zone 4)
RAIL_KINDS = ("s1", "s2", "c1", "c2", "x", "b", "r")
STOPS = ("end", "loop", "derail")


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


def signs_table() -> dict[str, dict]:
    p = GAME / "data" / "world" / "signs.yaml"
    raw = yaml.safe_load(p.read_text(encoding="utf-8")) or {}
    return {str(s["id"]): s for s in raw.get("signs") or []}


# ====================================================================== NURS-01: the cubes (6.1)

def nurs01_colours(v: dict, signs: dict) -> list[str]:
    """The carriages of the drawing, left to right: the colours of the answer's signs (the engine draws them so)."""
    return [str((signs.get(str(s)) or {}).get("color", "")) for s in v.get("answer") or []]


def nurs01_solutions(v: dict, colours: list[str], signs: dict) -> list[list[str]]:
    """For each cube, the faces whose sign has its carriage's colour; every combination of them."""
    per = []
    for i, cube in enumerate(v.get("cubes") or []):
        c = colours[i] if i < len(colours) else ""
        per.append([str(f) for f in cube if str((signs.get(str(f)) or {}).get("color", "")) == c])
    return [list(x) for x in itertools.product(*per)]


def nurs01_faults(v: dict, signs: dict) -> list[str]:
    out = []
    cubes = [[str(f) for f in c] for c in v.get("cubes") or []]
    ans = [str(a) for a in v.get("answer") or []]
    if len(cubes) != len(ans):
        out.append(f"{len(cubes)} cubes, {len(ans)} answer signs")
    for i, c in enumerate(cubes):
        if len(c) != 4 or len(set(c)) != 4:
            out.append(f"cube {i + 1}: 4 different signs (now {c})")
        for f in c:
            if f not in signs:
                out.append(f"cube {i + 1}: unknown sign {f}")
        for pair in CONFUSED:
            if pair <= set(c):
                out.append(f"cube {i + 1}: {sorted(pair)} on one cube — the colours are confused on a phone")
        if i < len(ans):
            if c.count(ans[i]) != 1:
                out.append(f"cube {i + 1}: the answer {ans[i]} is on it {c.count(ans[i])} times (must be once)")
            elif c[0] == ans[i]:
                out.append(f"cube {i + 1}: the answer is on top at the start")
    if "wave" not in ans:
        out.append("the wave (sign 8) is not in the answer")
    for l in v.get("links") or []:
        if len(l) != 2 or int(l[1]) != int(l[0]) + 1 or not (1 <= int(l[0]) and int(l[1]) <= len(cubes)):
            out.append(f"coupling {l}: two neighbouring cubes, left → right")
    sols = nurs01_solutions(v, nurs01_colours(v, signs), signs)
    if sols != [ans]:
        out.append(f"{len(sols)} top rows have the carriages' colours (must be one: the answer)")
    return out


# ====================================================================== NURS-02: the doll's house (6.2)

def nurs02_mirror(room: str, wall: str) -> tuple[str, str]:
    return room, MIRROR[wall]


def nurs02_faults(v: dict, cel: dict) -> list[str]:
    out = []
    exits = {str(r): str(w) for r, w in (v.get("exits") or {}).items()}
    rooms = [str(r) for r in v.get("rooms") or []]
    ans = [(str(a[0]), str(a[1])) for a in v.get("answer") or []]
    for r, w in ans:
        if exits.get(r) != w:
            out.append(f"answer {r}:{w} is not an exit of the house {exits}")
        if r not in rooms:
            out.append(f"answer {r}: not a room of the plan")
    for r, w in exits.items():
        if w not in WALLS:
            out.append(f"exit {r}: wall {w}")
    for d in v.get("decoy_cupboards") or []:
        r, w = str(d[0]), str(d[1])
        if exits.get(r) == w:
            out.append(f"cupboard {r}:{w} is an exit")
        if r not in rooms:
            out.append(f"cupboard {r}: not a room of the plan")
    if len(set(ans)) != len(ans):
        out.append("the same exit twice")
    if not cel.get("scheme"):
        out.append("PZ-CEL-03.scheme missing — the cellar rack of the doll's house (11.2 п. 3)")
    return out


# ====================================================================== NURS-03: the clockwork train (6.3)

def _drive(layout: dict, pos: dict) -> tuple[str, list[str]]:
    """From the depot along the layout with the switches set as `pos`: (where it stops, the nodes passed)."""
    node = layout.get("depot")
    seen: list[str] = []
    while True:
        if node is None:
            return "lost", seen
        node = str(node)
        if node == "tunnel" or node in STOPS:
            return node, seen
        if node in seen:
            return "loop", seen
        seen.append(node)
        nxt = layout.get(node)
        if isinstance(nxt, dict):
            nxt = nxt.get(pos.get(node, ""))
        node = nxt


def nurs03_fits(kind: str, rail: str) -> bool:
    """A rail stands in a gap only when its ends and length are the gap's (the hump `r` stands nowhere)."""
    return rail != "r" and rail == kind


def nurs03_solutions(v: dict) -> list[dict]:
    """Every (rails in the gaps, switch positions) that brings the engine into the tunnel; identical rails are one."""
    gaps = [str(g) for g in v.get("gaps") or []]
    box = [str(b) for b in v.get("box") or []]
    layout = v.get("layout") or {}
    levers = {str(k): [str(s) for s in ss] for k, ss in (v.get("levers") or {}).items()}
    coupled = {s for ss in levers.values() for s in ss}
    switches = [str(n) for n, x in layout.items() if isinstance(x, dict)]
    free = [s for s in switches if s not in coupled]
    controls = sorted(levers) + free
    fillings = set()
    for perm in itertools.permutations(range(len(box)), len(gaps)):
        rails = tuple(box[i] for i in perm)
        if all(nurs03_fits(g, r) for g, r in zip(gaps, rails)):
            fillings.add(rails)
    out = []
    for rails in sorted(fillings):
        for combo in itertools.product(("left", "right"), repeat=len(controls)):
            ctl = dict(zip(controls, combo))
            pos = {s: ctl[s] for s in free}
            for lv, ss in levers.items():
                for s in ss:
                    pos[s] = ctl[lv]
            stop, seen = _drive(layout, pos)
            gnodes = [n for n in seen if n.startswith("G")]
            if stop == "tunnel" and len(gnodes) == len(gaps):
                out.append({"rails": list(rails), "controls": ctl, "path": seen})
    return out


def nurs03_faults(v: dict) -> list[str]:
    out = []
    gaps = [str(g) for g in v.get("gaps") or []]
    box = [str(b) for b in v.get("box") or []]
    for k in gaps + box:
        if k not in RAIL_KINDS:
            out.append(f"unknown rail {k}")
    for i, g in enumerate(gaps):
        kinds = {b for b in box if nurs03_fits(g, b)}
        if len(kinds) != 1:
            out.append(f"gap G{i + 1} ({g}): {len(kinds)} kinds of rail fit (must be one)")
        if box.count(g) < gaps.count(g):
            out.append(f"gap G{i + 1} ({g}): not enough {g} rails in the box")
    if "r" in box and any(nurs03_fits(g, "r") for g in gaps):
        out.append("the hump r stands in a gap")
    sols = nurs03_solutions(v)
    if len(sols) != 1:
        out.append(f"{len(sols)} ways to the tunnel (must be one)")
        return out
    sol = sols[0]
    layout = v.get("layout") or {}
    for n, x in layout.items():
        if isinstance(x, dict) and str(n) not in sol["path"]:
            out.append(f"switch {n} is off the way (11.2 п. 4: every switch lies on it)")
    want = {str(k): str(x) for k, x in (v.get("switches") or {}).items()}
    if want != {k: x for k, x in sol["controls"].items()}:
        out.append(f"switches {want} ≠ the way to the tunnel {sol['controls']}")
    return out


# ====================================================================== BOUD-01: the secretaire (6.4)

def boud01_drawers(v: dict) -> list[int]:
    """«From bud to flower»: drawer numbers (1 = left) in the order of their petals 1…N."""
    p = [int(x) for x in v.get("petals") or []]
    return [p.index(k) + 1 for k in range(1, len(p) + 1)] if sorted(p) == list(range(1, len(p) + 1)) else []


def boud01_subsets(v: dict) -> list[list[int]]:
    pens = [int(x) for x in v.get("pens") or []]
    cw = int(v.get("counterweight", 0))
    out = []
    for k in range(1, len(pens) + 1):
        for c in itertools.combinations(pens, k):
            if sum(c) == cw:
                out.append(sorted(c))
    return out


def boud01_faults(v: dict, pier02: dict) -> list[str]:
    out = []
    p = [int(x) for x in v.get("petals") or []]
    if sorted(p) != list(range(1, len(p) + 1)):
        out.append(f"petals {p}: not 1…{len(p)}")
    elif [int(x) for x in v.get("drawer_answer") or []] != boud01_drawers(v):
        out.append(f"drawer_answer {v.get('drawer_answer')} ≠ the petals' order {boud01_drawers(v)}")
    if v.get("side_decoy") is not None and int(v["side_decoy"]) <= len(p):
        out.append(f"side_decoy {v['side_decoy']}: the flower over no drawer must have more petals than drawers")
    subs = boud01_subsets(v)
    ans = sorted(int(x) for x in v.get("pens_answer") or [])
    if subs != [ans]:
        out.append(f"pens summing to {v.get('counterweight')}: {subs} (must be one: {ans})")
    if v.get("unmarked") is not None:
        um = int(v["unmarked"])
        if um not in ans:
            out.append(f"the unmarked pen {um} is not in the answer")
        if int(v.get("case_label", -1)) != um:
            out.append(f"case_label {v.get('case_label')} ≠ the unmarked pen {um}")
    pa = sorted(int(x) for x in pier02.get("answer") or [])
    if pa and pa == ans:
        out.append(f"pens {ans} = the answer of PIER-02 {pa}")
    if sorted(int(x) for x in pier02.get("weights") or []) == sorted(int(x) for x in v.get("pens") or []):
        out.append("the pens are the weights of PIER-02")
    lock = v.get("date_lock") or {}
    la = [int(x) for x in lock.get("answer") or []]
    if la != NOTE_DATE:
        out.append(f"date_lock {la} ≠ the doctor's note {NOTE_DATE} (CONS-02)")
    st = [int(x) for x in lock.get("start") or []]
    if len(st) != 2 or any(a == b for a, b in zip(st, la)):
        out.append(f"date_lock.start {st}: every wheel off the answer")
    if not v.get("measure_gate"):
        out.append("measure_gate: the scale stage is < 300 — the exception of decision 74.2")
    return out


# ====================================================================== BOUD-02: the ballerina (6.5)

def boud02_faults(v: dict) -> list[str]:
    out = []
    poses = [tuple(str(x) for x in p) for p in v.get("poses") or []]
    for p in poses:
        if len(p) != 2 or p[0] not in FACINGS or p[1] not in ARMS:
            out.append(f"pose {list(p)}: not one of the 12")
    for a, b in zip(poses, poses[1:]):
        if a == b:
            out.append(f"neighbouring poses {list(a)} the same")
    cr = v.get("crossed")
    if cr:
        k = int(cr.get("after", 0))
        c = tuple(str(x) for x in cr.get("pose") or [])
        if not (1 <= k < len(poses)):
            out.append(f"crossed.after {k}: between two poses")
        elif c in (poses[k - 1], poses[k]):
            out.append(f"crossed pose {list(c)} = a neighbour")
        if c in poses:
            out.append(f"crossed pose {list(c)} is in the answer")
    return out


# ====================================================================== BOUD-03: two leaks (6.6)

def _invoice_year(arch04: dict) -> int | None:
    m = re.match(r"\s*(\d{4})", str(arch04.get("invoice_no", "")))
    return int(m.group(1)) if m else None


def boud03_facts(v: dict, lvl: str, branch: str, sec02: dict, arch04: dict) -> dict:
    """What the documents of one Ф-IV-1 branch fix: sum → year from the letters (safe) or the invoice (archive); the
    list's rule «one supplier, in order, one every two years» (all levels; on easy also «the first in 1927»); the
    contract — the patent rights, 1931, «В. Т.»."""
    fixed: dict[int, int] = {}
    if branch == "safe":
        sums = [sec02.get(k) for k in ("grimm_sum_a", "grimm_sum_b", "grimm_sum_c")]
        for s, y in zip(sums, sec02.get("letters_years") or []):
            fixed[int(s)] = int(y)
    else:
        y = _invoice_year(arch04)
        if y is not None:
            fixed[int(arch04.get("sum_altered", 0)) - int(arch04.get("sum_true", 0))] = y
    first = int(v["first_year"]) if lvl == "easy" else None
    return {"fixed": fixed, "first": first, "step": int(v.get("step_years", 2)),
            "contract": int(v.get("contract_year", 0))}


def boud03_row_sum(v: dict, sec02: dict, row: str) -> int:
    key = str(((v.get("rows") or {}).get(row) or {}).get("sum", ""))
    return int(v.get(key, sec02.get(key, 0)) or 0)


def boud03_solutions(v: dict, lvl: str, branch: str, sec02: dict, arch04: dict) -> list[dict]:
    rows = [str(r) for r in v.get("rows_used") or []]
    years = [int(y) for y in v.get("years") or []]
    f = boud03_facts(v, lvl, branch, sec02, arch04)
    sums = {r: boud03_row_sum(v, sec02, r) for r in rows}
    out = []
    for ys in itertools.product(years, repeat=len(rows)):
        for sup in itertools.product(("reg", "vt"), repeat=len(rows)):
            g = {r: (y, s) for r, y, s in zip(rows, ys, sup)}
            ok = True
            for r in rows:
                y, s = g[r]
                if (v.get("rows") or {}).get(r, {}).get("item") == "foreign_rights":
                    ok = ok and y == f["contract"] and s == "vt"           # the contract: June 1931, «В. Т.»
                else:
                    ok = ok and s == "reg"                                 # «from one supplier» — the number
                    if sums[r] in f["fixed"]:
                        ok = ok and y == f["fixed"][sums[r]]
            copies = [r for r in rows if (v.get("rows") or {}).get(r, {}).get("item") != "foreign_rights"]
            cy = [g[r][0] for r in copies]
            ok = ok and all(b - a == f["step"] for a, b in zip(cy, cy[1:]))   # in order, one every two years
            if f["first"] is not None and cy:
                ok = ok and cy[0] == f["first"]
            # the list is complete in order (A, B, C…): a missing row on easy keeps the step from the list's own order
            if ok and len(copies) < 3 and cy:
                full = ["A", "B", "C"]
                idx = [full.index(r) for r in copies if r in full]
                ok = all(cy[i] - cy[0] == (idx[i] - idx[0]) * f["step"] for i in range(len(cy)))
            if ok:
                out.append({r: list(g[r]) for r in rows})
    return out


def boud03_faults(v: dict, lvl: str, sec02: dict, arch04: dict) -> list[str]:
    out = []
    ans = {str(r): [int(a[0]), str(a[1])] for r, a in (v.get("answer") or {}).items()}
    for branch in ("safe", "archive"):
        sols = boud03_solutions(v, lvl, branch, sec02, arch04)
        if sols != [ans]:
            out.append(f"{branch} branch: {len(sols)} grids {sols[:2]} (must be one: the answer {ans})")
    a = [int(sec02.get(k, 0)) for k in ("grimm_sum_a", "grimm_sum_b", "grimm_sum_c")]
    vs = int(v.get("veronica_sum", 0))
    if len(set(a)) != 3 or vs in a:
        out.append(f"sums A–C {a} and veronica_sum {vs}: all different")
    diff = int(arch04.get("sum_altered", 0)) - int(arch04.get("sum_true", 0))
    if a and diff != a[0]:
        out.append(f"grimm_sum_a {a[0]} ≠ ARCH-04 sum_altered − sum_true {diff}")
    dy = v.get("decoy_year")
    if dy is not None and any(int(x[0]) == int(dy) for x in ans.values()):
        out.append(f"decoy_year {dy} is an answer")
    return out


# ====================================================================== CASE-04: the board (6.7)

# what each chip says in the world (spec 6.7): a chip fits a blank when it is of the blank's type and says what it needs
CASE04_TRUTH = {"meter": {"cl_phone_night"}, "telegram": {"cl_telegram_phone"}, "call_from": {"from_inside"},
                "gate": {"cl_gate_2310"}, "wicket": {"cl_watergate"}, "came": {"nobody_came"},
                "leak": {"cl_grimm_letters", "cl_altered_invoice"}, "two": {"cl_two_leaks"},
                "since": {"since_1927"}, "verdict": {"insider_long"}}


def case04_pool(v: dict, lvl: str, owned: set) -> dict[str, str]:
    """chip → type, on the level, the evidence only from a clue card owned (as Zone4Puzzles.case02_pool)."""
    out = {}
    for typ, chips in (v.get("chips") or {}).items():
        for cid, c in (chips or {}).items():
            src = c if isinstance(c, str) else str((c or {}).get("from", ""))
            levels = (c or {}).get("levels") if isinstance(c, dict) else None
            if levels and lvl not in levels:
                continue
            if src != "always" and src not in owned:
                continue
            out[str(cid)] = str(typ)
    return out


def case04_blanks(v: dict) -> list[tuple[str, str, dict]]:
    blanks = v.get("blanks") or {}
    rep = v.get("report") or {}
    out = []
    for para in list(rep.get("paragraphs") or []):
        pb = blanks.get(para) or {}
        for s in rep.get(f"{para}_sentences") or list(pb):
            out.append((str(para), str(s), pb.get(s) or {}))
    return out


def case04_solutions(v: dict, lvl: str, owned: set) -> list[dict]:
    pool = case04_pool(v, lvl, owned)
    rows = case04_blanks(v)
    choices = [[c for c, t in pool.items() if t == str(b.get("type")) and c in CASE04_TRUTH.get(bid, set())]
               for _, bid, b in rows]
    return [dict(zip([r[1] for r in rows], combo)) for combo in itertools.product(*choices)]


def case04_faults(v: dict, lvl: str, owned: set) -> list[str]:
    out = []
    pool = case04_pool(v, lvl, owned)
    sols = case04_solutions(v, lvl, owned)
    if len(sols) != 1:
        out.append(f"{len(sols)} fillings with the cards owned (must be one)")
    for _, bid, b in case04_blanks(v):
        ans = [str(a) for a in b.get("answer") or []]
        typ = str(b.get("type", ""))
        have = [a for a in ans if a in pool]
        if len(have) != 1:
            out.append(f"blank {bid}: {len(have)} right chips on the board (must be one: {ans})")
        for a in ans:
            if a not in CASE04_TRUTH.get(bid, set()):
                out.append(f"blank {bid}: answer {a} does not say what the blank needs")
        if not any(t == typ and c not in ans for c, t in pool.items()):
            out.append(f"blank {bid}: no false chip of its type")
    return out


def gate_faults(vals: dict) -> list[str]:
    """11.2 п. 8a: the call came between the evening gate mark and the night one, with no other mark in between."""
    t = values(vals, "PZ-SEC-01", "easy").get("telegram_time")
    marks = [str(m) for m in values(vals, "SNAP-GATE-TAPE", "easy").get("marks_14") or []]
    if not t or len(marks) < 2:
        return [f"telegram_time {t} / marks_14 {marks} missing"]
    hm = lambda s: int(s.split(":")[0]) * 60 + int(s.split(":")[1])
    out = []
    if not (hm(marks[0]) < hm(str(t)) < hm(marks[1])):
        out.append(f"telegram_time {t} is not between the gate marks {marks[0]} and {marks[1]}")
    for m in marks[2:]:
        if hm(marks[0]) < hm(m) < hm(marks[1]):
            out.append(f"another gate mark {m} between {marks[0]} and {marks[1]}")
    return out


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_09.yaml → d["slice9"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_09.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice9"] = raw.get("slice") or {}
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
        for sp in (d["slice9"].get("debug") or {}).get(key, []) or []:
            if sp.get("id") not in known:
                lst.append(sp)


def zone9_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice9") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zones 7, 8): a new zone-9 viewpoint whose blockout panorama (programmer 2) is not rendered yet."""
    if not zone9_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice9") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def item_awaiting_render(d: dict, iid: str) -> bool:
    return iid in ((d.get("slice9") or {}).get("items_new") or []) and blockout_pending(d)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    s9 = d.get("slice9") or {}
    names = set(s9.get("assets_new") or []) | set(s9.get("anchors_new") or []) | set(s9.get("sprites_new") or [])
    return asset in names and blockout_pending(d)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    return (zone9_vp(d, vid) or zone9_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    ids = {str(l.get("id")) for l in (d.get("slice9") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


# ====================================================================== data_build: checks (spec 11.2)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE9_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


BRANCH_OWNED = {"safe": {"CL-GRIMM-LETTERS"}, "archive": {"CL-ALTERED-INVOICE"}}
BOARD_OWNED = {"CL-PHONE-NIGHT", "CL-TELEGRAM-PHONE", "CL-TELEGRAM-COPY", "CL-GATE-2310", "CL-WATERGATE", "CL-SHALLOW",
               "CL-COAT-SHED", "CL-SEDIMENT", "CL-BELL", "CL-VER-SALE", "CL-TWO-LEAKS", "CL-COAUTHOR"}


FIRST_LEAK_YEAR = 1927        # the story's first leak (slice-09-spec 10.2, 11.2 п. 6a; the board «Утечки с 1927 года»)


def year_faults(vals) -> list[str]:
    """11.2 п. 6a: the ARCH-04 invoice year (digits before «/»), PZ-BOUD-03.first_year and the first year of the SEC-02
    letters are one year, 1927 — on every level, in test and in release."""
    out = []
    inv = _invoice_year(values(vals, "PZ-ARCH-04", "easy"))
    letters = values(vals, "PZ-SEC-02", "easy").get("letters_years") or []
    first_letter = int(letters[0]) if letters else None
    if inv != FIRST_LEAK_YEAR:
        out.append(f"PZ-ARCH-04.all.invoice_no {values(vals, 'PZ-ARCH-04', 'easy').get('invoice_no')!r}: the year {inv}, "
                   f"must be {FIRST_LEAK_YEAR}")
    if first_letter != FIRST_LEAK_YEAR:
        out.append(f"PZ-SEC-02.all.letters_years[0] = {first_letter}, must be {FIRST_LEAK_YEAR}")
    for lvl in LEVELS:
        fy = values(vals, "PZ-BOUD-03", lvl).get("first_year")
        if fy is None or int(fy) != FIRST_LEAK_YEAR:
            out.append(f"PZ-BOUD-03.{lvl}.first_year = {fy}, must be {FIRST_LEAK_YEAR}")
    return out


def check_values(d, rep) -> list[str]:
    """Returns the soft notes (warnings) — the rest goes to rep.err."""
    signs = signs_table()
    notes = []
    for prof, vals in _profiles(d):
        w = f"values/{prof}.yaml"
        for f in gate_faults(vals):
            rep.err(f"{w}: {f} (spec 11.2 п. 8a — the board's «nobody came before the call» would be false)")
        sec02 = values(vals, "PZ-SEC-02", "easy")
        arch04 = values(vals, "PZ-ARCH-04", "easy")
        for f in year_faults(vals):
            rep.err(f"{w}: {f} (spec 11.2 п. 6a)")
        for lvl in LEVELS:
            for f in nurs01_faults(values(vals, "PZ-NURS-01", lvl), signs):
                rep.err(f"{w} PZ-NURS-01.{lvl}: {f} (spec 11.2 п. 2)")
            for f in nurs02_faults(values(vals, "PZ-NURS-02", lvl), values(vals, "PZ-CEL-03", lvl)):
                rep.err(f"{w} PZ-NURS-02.{lvl}: {f} (spec 11.2 п. 3)")
            for f in nurs03_faults(values(vals, "PZ-NURS-03", lvl)):
                rep.err(f"{w} PZ-NURS-03.{lvl}: {f} (spec 11.2 п. 4)")
            for f in boud01_faults(values(vals, "PZ-BOUD-01", lvl), values(vals, "PZ-PIER-02", lvl)):
                rep.err(f"{w} PZ-BOUD-01.{lvl}: {f} (spec 11.2 п. 5)")
            for f in boud02_faults(values(vals, "PZ-BOUD-02", lvl)):
                rep.err(f"{w} PZ-BOUD-02.{lvl}: {f} (spec 11.2 п. 7)")
            b3 = values(vals, "PZ-BOUD-03", lvl)
            for f in boud03_faults(b3, lvl, sec02, arch04):
                rep.err(f"{w} PZ-BOUD-03.{lvl}: {f} (spec 11.2 п. 6)")
            c4 = values(vals, "PZ-CASE-04", lvl)
            for branch, own in BRANCH_OWNED.items():
                for f in case04_faults(c4, lvl, BOARD_OWNED | own):
                    rep.err(f"{w} PZ-CASE-04.{lvl} ({branch}): {f} (spec 11.2 п. 8)")
        check_codes(rep, prof, vals)
    return notes


def check_codes(rep, prof, vals) -> None:
    """11.2 п. 2 (decision 73): the cubes' answer is not IT-OWL.owl_base_signs and shares no run of 3 signs with the
    sign answers of zones 1–8 of the same set; the drawers are not the volume orders of zone 3."""
    signs = set(signs_table())
    seqs = zone5_data._sign_seqs(vals, signs)
    owl = [str(s) for s in values(vals, "IT-OWL", "easy").get("owl_base_signs") or []]
    for lvl in LEVELS:
        ans = [str(s) for s in values(vals, "PZ-NURS-01", lvl).get("answer") or []]
        if ans == owl:
            rep.err(f"values/{prof}.yaml PZ-NURS-01.{lvl}: the answer = IT-OWL.owl_base_signs (spec 11.2 п. 2)")
        for k2, s2 in seqs.items():
            if k2.split(".")[0] in ZONE9_PUZZLES:
                continue
            s2 = [str(x) for x in s2]
            for i in range(len(ans) - 2):
                run = ans[i:i + 3]
                if any(s2[j:j + 3] == run for j in range(len(s2) - 2)):
                    rep.err(f"values/{prof}.yaml PZ-NURS-01.{lvl} {ans} shares {run} with {k2} {s2} (spec 11.2 п. 2)")
                    break


ZONE9_RULES = {"ru": [r"Феликс\w*", r"секретар\w*", r"смазк\w*", r"23:30", r"Хальд\w*", r"винова\w*", r"украл\w*",
                      r"\bвор\b", r"\bкраж\w*"],
               "en": [r"\bFelix\b", r"\bsecretary\b", r"\bgrease\b", r"23:30", r"\bHald\b", r"guilty", r"\bstole\b",
                      r"\bthief\b", r"\btheft\b"]}
GRIMM_OK = ("doc.boud.contract", "doc.boud.list", "pz.boud03", "pz.case04")


def _zone9_fields() -> list[tuple[str, str, str]]:
    out = []
    lp = GAME / "data" / "lines" / "lines_zone9.yaml"
    sp = GAME / "data" / "ui" / "strings_zone9.yaml"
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
    """11.2 п. 9, 12: no line of zone 9 names Felix, «the secretary», the grease, 23:30, Hald, a theft; «Гримм» only in
    the secretaire's documents, BOUD-03 and CASE-04; the numbers come from values."""
    for ident, lang, t in _zone9_fields():
        for rx in ZONE9_RULES[lang]:
            if re.search(rx, t, re.IGNORECASE | re.UNICODE):
                rep.err(f"zone 9 text {ident}.{lang}: «{rx}» (spec 11.2 п. 9)")
        if re.search(r"Гримм|Grimm", t) and not ident.startswith(GRIMM_OK):
            rep.err(f"zone 9 text {ident}.{lang}: «Гримм» outside the secretaire's documents (spec 11.2 п. 9)")
        if (ident.startswith("DLG-IDA9") or ident == "DLG-NIGHT2-001") and re.search(r"фрагмент|fragment|чертёж|blueprint", t, re.I):
            rep.err(f"zone 9 text {ident}.{lang}: a foreboding of the theft (spec 11.2 п. 9)")
        if ident.startswith("DLG-VERCONF") and re.search(r"номер|number|\d+/\d+", t, re.I):
            rep.err(f"zone 9 text {ident}.{lang}: Veronica knows the number (spec 6.4)")
        if re.search(r"\b(600|450|800|3000|3500|520|740)\b", t) and not ident.startswith(("UI-", "pz.case04.title")):
            rep.err(f"zone 9 text {ident}.{lang}: a sum written in the text — values (spec 11.2 п. 12)")
    st = d.get("strings") or {}
    need = {"doc.boud.list.row_a": ["{grimm_sum_a}"], "doc.boud.list.row_b": ["{grimm_sum_b}"],
            "doc.boud.list.row_c": ["{grimm_sum_c}"], "doc.boud.list.row_d": ["{veronica_sum}"],
            "card.cl_two_leaks": ["{felix_reg_no}"]}
    for k, pars in need.items():
        for lang in ("ru", "en"):
            t = str((st.get(k) or {}).get(lang) or "")
            for p in pars:
                if p not in t:
                    rep.err(f"string {k}.{lang}: {p} from values (spec 11.2 п. 12)")


def check_flow(d, rep) -> None:
    nodes = d.get("progression", {}).get("nodes", []) or []
    for n in nodes:
        if n.get("zone") != 9 or n.get("kind") != "puzzle":
            continue
        if n.get("screen") not in ZONE9_SCREENS + ("board",):
            rep.err(f"{n.get('id')}: zone-9 screen '{n.get('screen')}' is not built (Zone9PuzzleScreen)")
        if n.get("measure_gate") and n.get("id") != "PZ-BOUD-01":
            rep.err(f"{n.get('id')}: measure_gate — only BOUD-01 stage 2, decision 74.2")
        if "IT-BLUEPRINT-FRAG" in yaml.safe_dump(n.get("requires") or {}):
            rep.err(f"{n.get('id')}: needs IT-BLUEPRINT-FRAG — stolen in «Ночь 2» (spec 11.2 п. 1)")
        req = yaml.safe_dump(n.get("requires") or {})
        if "wave" in req:
            rep.err(f"{n.get('id')}: the wave required before CL-SIGNS-3 (spec 11.2 п. 10)")
    case04 = next((n for n in nodes if n.get("id") == "PZ-CASE-04"), {})
    if "PZ-ARCH-03" not in ((case04.get("requires") or {}).get("all_of") or []):
        rep.err("PZ-CASE-04: requires PZ-ARCH-03 (the rule of the fragment's theft, spec 11.2 п. 1)")
    s9 = d.get("slice9") or {}
    for vid in s9.get("viewpoints_new") or []:
        if vid not in d.get("viewpoints", {}):
            rep.err(f"slice_09 viewpoints_new: {vid} is not in viewpoints.yaml")
    call = set(((s9.get("night2_call") or {}).get("requires") or {}).get("all_of") or [])
    if call != {"PZ-CASE-04", "PZ-NURS-01", "PZ-NURS-02"}:
        rep.err(f"slice_09 night2_call: requires CASE-04, NURS-01, NURS-02 (spec 11.2 п. 1), now {sorted(call)}")
    # 11.2 п. 11: the night — no way from the house to the street, the archive, the boathouse, Ida's room
    outside = {v for v, e in d.get("viewpoints", {}).items() if not e.get("interior")} | {"VP-ARCH-1", "VP-SHED-1",
                                                                                          "VP-IDA-1"}
    night = lambda x: "EV-ZONE8-ENTER" in yaml.safe_dump(x)
    house, todo = set(), ["VP-GAL-1"]
    while todo:
        vid = todo.pop()
        if vid in house or vid in outside:
            continue
        house.add(vid)
        for ex in (d.get("viewpoints", {}).get(vid) or {}).get("exits") or []:
            if ex.get("to") in outside:
                if not night((ex.get("closed") or {}).get("when")):
                    rep.err(f"viewpoint {vid} → {ex.get('to')}: open at night in zone 9 (spec 11.2 п. 11)")
            elif not night((ex.get("closed") or {}).get("when")):
                todo.append(str(ex.get("to")))
    for v in ("VP-NURS-1", "VP-BOUD-1"):
        if v in d.get("viewpoints", {}) and v not in house:
            rep.err(f"{v}: not reached from the gallery (spec 4.3)")


def _req_ok(req: dict, done: set) -> bool:
    req = req or {}
    if not all(str(x) in done for x in req.get("all_of") or []):
        return False
    anys = req.get("any_of") or []
    if anys and not any(all(str(x) in done for x in (grp if isinstance(grp, list) else [grp])) for grp in anys):
        return False
    for key in ("clues", "items", "flags"):
        if not all(str(x) in done for x in req.get(key) or []):
            return False
    return True


# what a look in the world gives (the hotspots of 5.1, 5.2) once the room is open
LOOKS = [("GT-NURS", ["has_doc.DOC-NURS-FRIEZE", "CL-SIGNS-3", "has_doc.DOC-NURS-DRAWING", "seen.hs.HS-NURS-P29"])]


def graph_walk(d: dict, branch: str) -> list:
    """11.2 п. 1: the zone from its entry to EV-ZONE9-END by one branch of Ф-IV-1 — "safe" (SEC-02 solved in zone 8)
    or "archive" (ARCH-04 solved in zone 7, the safe left)."""
    nodes = d.get("progression", {}).get("nodes", []) or []
    # found by a look in zones 1–4, not a node's unlock: the gate recorder (CL-GATE-2310), the doctor's note (CONS-02)
    done = {"has_doc.DOC-CONS-NOTE-A", "SNAP-GAL-TARN", "CL-GATE-2310"}
    for n in nodes:
        nid = str(n.get("id"))
        if int(n.get("zone", 0) or 0) >= 9:
            continue
        if branch == "archive" and nid == "PZ-SEC-02":
            continue
        if branch == "safe" and nid == "PZ-ARCH-04":
            continue
        done.add(nid)
        done.update(str(u) for u in n.get("unlocks") or [])
    pool = [n for n in nodes if int(n.get("zone", 0) or 0) == 9]
    order: list = []
    progress = True
    while progress:
        progress = False
        if "IT-LANTERN" in done and "GT-NURS" not in done:      # the lantern at the nursery door (auto)
            done.add("GT-NURS")
            order.append("GT-NURS")
            progress = True
        for key, gives in LOOKS:
            if key in done and not all(g in done for g in gives):
                done.update(gives)
                progress = True
        for n in pool:
            nid = n["id"]
            if nid in done or not _req_ok(n.get("requires") or {}, done):
                continue
            done.add(nid)
            done.update(str(u) for u in n.get("unlocks") or [])
            done.update(f"has_doc.{u}" for u in n.get("unlocks") or [] if str(u).startswith("DOC-"))
            if nid.startswith("EV-"):
                done.add("ev." + nid)
            order.append(nid)
            progress = True
    return order


def check_graph(d, rep) -> None:
    mand = [n["id"] for n in d.get("progression", {}).get("nodes", []) or []
            if int(n.get("zone", 0) or 0) == 9 and n.get("mandatory")]
    for branch in ("safe", "archive"):
        order = graph_walk(d, branch)
        if "EV-ZONE9-END" not in order:
            rep.err(f"zone 9 graph ({branch}): stuck after {order} (spec 11.2 п. 1)")
        miss = [m for m in mand if m not in order]
        if miss:
            rep.err(f"zone 9 graph ({branch}): mandatory {miss} not reached")
        if "EV-NIGHT2-CALL" in order:
            call = order.index("EV-NIGHT2-CALL")
            for pz in ("PZ-CASE-04", "PZ-NURS-01", "PZ-NURS-02"):
                if pz not in order[:call]:
                    rep.err(f"zone 9 graph ({branch}): 23:00 before {pz} (spec 7.3)")


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE9_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE9_PUZZLES):
        rep.err("values/release.yaml: no zone 9 values (spec 10.2)")
    for note in check_values(d, rep):
        rep.warn(note + " (question to the level designer: the archive branch of BOUD-03 in this set)")
    check_texts(d, rep)
    check_flow(d, rep)
    check_graph(d, rep)
    s9 = d.get("slice9") or {}
    if check_line:
        for ln in (s9.get("enter") or {}).get("lines") or []:
            check_line(d, rep, ln, "slice_09.enter")
        for key in ("lantern", "confession"):
            sec = s9.get(key) or {}
            for ln in (sec.get("lines") or []) + (sec.get("then") or []) + [sec.get("after_line")]:
                if ln:
                    check_line(d, rep, ln, f"slice_09.{key}")
        door = s9.get("nursery_door") or {}
        for ln in (door.get("dark"), door.get("lit")):
            check_line(d, rep, ln, "slice_09.nursery_door")
        check_line(d, rep, (s9.get("night2_call") or {}).get("line"), "slice_09.night2_call")
        for x in s9.get("not_yet") or []:
            check_line(d, rep, x.get("line"), "slice_09.not_yet")
        check_line(d, rep, s9.get("not_yet_hard"), "slice_09.not_yet_hard")
        for vp, lns in (s9.get("first_enter") or {}).items():
            for ln in lns or []:
                check_line(d, rep, ln, f"slice_09.first_enter.{vp}")
        for pz, lns in (s9.get("solved_lines") or {}).items():
            for ln in lns or []:
                check_line(d, rep, ln, f"slice_09.solved_lines.{pz}")
        for fr in (s9.get("end") or {}).get("frames") or []:
            for ln in fr.get("lines") or []:
                check_line(d, rep, ln, "slice_09.end.frames")
    return {}


# ====================================================================== report

def report(data_dir: Path) -> int:
    test = yaml.safe_load((data_dir / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    signs = signs_table()
    for prof in ("test", "release"):
        vals = dict(test)
        vals.update(yaml.safe_load((data_dir / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
        sec02 = values(vals, "PZ-SEC-02", "easy")
        arch04 = values(vals, "PZ-ARCH-04", "easy")
        for f in year_faults(vals):
            rep.err(f"{w}: {f} (spec 11.2 п. 6a)")
        print(f"== {prof}  gate: {gate_faults(vals) or 'ok'}")
        for lvl in LEVELS:
            n1 = values(vals, "PZ-NURS-01", lvl)
            n3 = nurs03_solutions(values(vals, "PZ-NURS-03", lvl))
            b1 = values(vals, "PZ-BOUD-01", lvl)
            b3 = values(vals, "PZ-BOUD-03", lvl)
            c4 = values(vals, "PZ-CASE-04", lvl)
            print(f"  {lvl}: NURS-01 {nurs01_solutions(n1, nurs01_colours(n1, signs), signs)}; "
                  f"NURS-02 {values(vals, 'PZ-NURS-02', lvl).get('answer')}; "
                  f"NURS-03 {[(s['rails'], s['controls']) for s in n3]}; "
                  f"BOUD-01 drawers {boud01_drawers(b1)} pens {boud01_subsets(b1)} lock {b1.get('date_lock', {}).get('answer')}; "
                  f"BOUD-03 safe {len(boud03_solutions(b3, lvl, 'safe', sec02, arch04))} "
                  f"archive {len(boud03_solutions(b3, lvl, 'archive', sec02, arch04))}; "
                  f"CASE-04 safe {len(case04_solutions(c4, lvl, BOARD_OWNED | BRANCH_OWNED['safe']))} "
                  f"archive {len(case04_solutions(c4, lvl, BOARD_OWNED | BRANCH_OWNED['archive']))}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
