#!/usr/bin/env python3
"""Zone 11 «День 3, после обеда: ходы, лента ворот, рассадка, звонок Хальд» (docs/levels/slice-11-spec.md v0.2,
6, 10, 11.2; brief 80–82): solvers, the maze generator of PZ-PASS-02 / PZ-PASS-05, data_build checks.

    python3 game/tools/zone11_data.py --report         # the solvers over values/test.yaml and release.yaml
    python3 game/tools/zone11_data.py --gen-maze       # the maze plans of PASS-05 (seeds below) as values YAML

The same rules in GDScript: scripts/core/zone11_puzzles.gd (Zone11Puzzles) — the tests compare both on values.
"""
from __future__ import annotations

import copy
import argparse
import itertools
import random
import re
import sys
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402

LEVELS = ("easy", "normal", "hard")
GAME = Path(__file__).resolve().parent.parent
ZONE11_PUZZLES = ("PZ-PASS-01", "PZ-PASS-02", "PZ-PASS-03", "PZ-PASS-04", "PZ-PASS-05", "PZ-GATE-04", "PZ-DIN-02")
ZONE11_SCREENS = ("code_lock", "bell_wire", "periscope", "fork_marks", "maze_path", "gate_tape", "supper_grid")
MIN_SPACE = 300
FORKS = {"easy": 3, "normal": 6, "hard": 7}
# v0.4 (4.1, 6.4): into the maze through the south wall of the east node — the course at the entry is S
#   (PZ-PASS-02.all.entry_heading; the plan of PASS-05 carries it as `entry_heading` too, see maze_plan)
ENTRY = "S"
MIRRORS = {"easy": 3, "normal": 4, "hard": 5}

values = z10.values

# ---------------------------------------------------------------- compass (x — east, y — north)

COMPASS = ("N", "E", "S", "W")
VEC = {"N": (0, 1), "E": (1, 0), "S": (0, -1), "W": (-1, 0)}
TURN = {"L": -1, "S": 0, "R": 1}


def turn(h: str, t: str) -> str:
    return COMPASS[(COMPASS.index(h) + TURN[t]) % 4]


def turn_of(h: str, a: str) -> str | None:
    """The turn that takes course h onto the side of the world a (6.4): a = h → S, h + 90° → R, h − 90° → L."""
    d = (COMPASS.index(a) - COMPASS.index(h)) % 4
    return {0: "S", 1: "R", 3: "L"}.get(d)


# ================================================================ PZ-PASS-04 «Тайник» (6.1)

REG_RX = re.compile(r"(?<!\d)\d\d/\d\d(?!\d)")


def reg_digits(reg: str) -> list[int]:
    return [int(c) for c in str(reg) if c.isdigit()]


def pass04_answer(vals: dict, lvl: str) -> list[int]:
    return reg_digits(values(vals, "PZ-SEC-02", lvl).get("felix_reg_no", ""))


def pass04_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    reg = str(values(vals, "PZ-SEC-02", lvl).get("felix_reg_no", ""))
    if not REG_RX.fullmatch(reg):
        out.append(f"PZ-SEC-02.felix_reg_no {reg!r}: not «NN/NN» (6.1)")
    v = values(vals, "PZ-PASS-04", lvl)
    if "answer" in v:
        out.append("answer is taken from PZ-SEC-02.felix_reg_no — not duplicated (10.1)")
    if int(v.get("wheels", 4)) != 4 or len(pass04_answer(vals, lvl)) != 4:
        out.append("four wheels — four digits of the reg. number")
    if lvl != "easy" and 10 ** int(v.get("wheels", 4)) < MIN_SPACE:
        out.append("space < 300")
    return out


def reg_text_faults(fields, reg_values: set[str]) -> list[str]:
    """11.2 п. 2, 6: no card, document or snapshot text holds another «NN/NN» with the number bounds."""
    out = []
    for ident, lang, t in fields:
        for m in REG_RX.findall(re.sub(r"\{[a-z_]+\}", "", t)):
            if m not in reg_values:
                out.append(f"{ident}.{lang}: «{m}» — a second «NN/NN» beside the reg. number (spec 11.2 п. 6)")
    return out


# ================================================================ PZ-PASS-03 «Перископ» (6.3)

ANG = {0: (0, 1), 45: (1, 1), 90: (1, 0), 135: (1, -1), 180: (0, -1), 225: (-1, -1), 270: (-1, 0), 315: (-1, 1)}


def _unit(v: tuple) -> tuple[float, float]:
    n = (v[0] ** 2 + v[1] ** 2) ** 0.5
    return (v[0] / n, v[1] / n)


def mirror_reflect(d: str, ang: int) -> str | None:
    """A one-sided mirror with the silver normal `ang` (compass degrees): the beam d is reflected only by the silver
    (d · n < 0); edge-on (d · n = 0) it passes by; on the dark back it is lost. The new course or None."""
    dv = VEC[d]
    n = _unit(ANG[int(ang) % 360])
    dot = dv[0] * n[0] + dv[1] * n[1]
    if abs(dot) < 1e-9:
        return d
    if dot > 0:
        return None
    r = (dv[0] - 2 * dot * n[0], dv[1] - 2 * dot * n[1])
    for k, vv in VEC.items():
        if abs(r[0] - vv[0]) < 1e-6 and abs(r[1] - vv[1]) < 1e-6:
            return k
    return None                                            # never for 45° steps and axis courses


def mirror_answer(din: str, dout: str) -> int:
    """10.3: the normal = the normalised (out − in)."""
    a, b = VEC[din], VEC[dout]
    v = (b[0] - a[0], b[1] - a[1])
    for k, vv in ANG.items():
        if vv == v:
            return k
    raise ValueError(f"no mirror {din} → {dout}")


def periscope_layout(v: dict) -> dict:
    """The niches on the plan: L, M1…Mk, T on the cells of the beam (segment lengths `seg`, default 1);
    windows — the in / out side of each niche plus `decoy_windows` ({"M2": "N"})."""
    beam = [str(x) for x in v.get("beam") or []]
    seg = [int(x) for x in v.get("seg") or [1] * len(beam)]
    names = ["L"] + [f"M{i}" for i in range(1, len(beam))] + ["T"]
    pos = {"L": (0, 0)}
    win = {n: set() for n in names}
    cur = (0, 0)
    corridor = []
    for i, d in enumerate(beam):
        for _ in range(seg[i] - 1 if i < len(seg) else 0):
            cur = (cur[0] + VEC[d][0], cur[1] + VEC[d][1])
            corridor.append(cur)
        cur = (cur[0] + VEC[d][0], cur[1] + VEC[d][1])
        pos[names[i + 1]] = cur
        win[names[i]].add(d)
        win[names[i + 1]].add(COMPASS[(COMPASS.index(d) + 2) % 4])
    for m, side in (v.get("decoy_windows") or {}).items():
        if m in win:
            win[m].add(str(side))
    return {"names": names, "pos": pos, "win": win, "corridor": corridor, "beam": beam}


def periscope_run(v: dict, angles: list[int]) -> dict:
    """The lantern's light from L along the windows: {ok, path: [niche…], lost: (niche, side) | None}."""
    lay = periscope_layout(v)
    at = {p: n for n, p in lay["pos"].items()}
    names, win = lay["names"], lay["win"]
    mirrors = {f"M{i + 1}": int(a) for i, a in enumerate(angles)}
    cur, d = "L", lay["beam"][0] if lay["beam"] else "N"
    path = ["L"]
    xs = [p[0] for p in lay["pos"].values()]
    ys = [p[1] for p in lay["pos"].values()]
    for _ in range(40):
        if d not in win[cur]:
            return {"ok": False, "path": path, "lost": (cur, d)}
        p = lay["pos"][cur]
        while True:
            p = (p[0] + VEC[d][0], p[1] + VEC[d][1])
            if p in at or not (min(xs) - 1 <= p[0] <= max(xs) + 1 and min(ys) - 1 <= p[1] <= max(ys) + 1):
                break
        nxt = at.get(p)
        back = COMPASS[(COMPASS.index(d) + 2) % 4]
        if nxt is None or back not in win[nxt]:
            return {"ok": False, "path": path, "lost": (cur, d)}
        path.append(nxt)
        if nxt == "T":
            return {"ok": True, "path": path, "lost": None}
        if nxt == "L":
            return {"ok": False, "path": path, "lost": (nxt, back)}
        nd = mirror_reflect(d, mirrors.get(nxt, 0))
        if nd is None:
            return {"ok": False, "path": path, "lost": (nxt, "")}
        cur, d = nxt, nd
    return {"ok": False, "path": path, "lost": (cur, d)}


def periscope_positions(v: dict) -> list[int]:
    return [45, 135, 225, 315] if int(v.get("positions", 8)) == 4 else sorted(ANG)


def periscope_solutions(v: dict) -> list[list[int]]:
    k = max(len(v.get("beam") or []) - 1, 0)
    return [list(c) for c in itertools.product(periscope_positions(v), repeat=k) if periscope_run(v, list(c))["ok"]]


def periscope_faults(v: dict, lvl: str) -> list[str]:
    out = []
    beam = [str(x) for x in v.get("beam") or []]
    if len(beam) - 1 != MIRRORS[lvl]:
        out.append(f"beam {beam}: {len(beam) - 1} mirrors (must be {MIRRORS[lvl]}, 6.3)")
        return out
    for a, b in zip(beam, beam[1:]):
        if turn_of(a, b) not in ("L", "R"):
            out.append(f"beam {a} → {b}: a mirror turns the light by 90°")
    if out:
        return out
    lay = periscope_layout(v)
    cells = list(lay["pos"].values())
    if len(set(cells)) != len(cells) or set(cells) & set(lay["corridor"]):
        out.append(f"beam {beam} seg {v.get('seg')}: niches overlap on the plan — set `seg` (6.3)")
        return out
    want = [mirror_answer(a, b) for a, b in zip(beam, beam[1:])]
    if [int(x) for x in v.get("answer") or []] != want:
        out.append(f"answer {v.get('answer')} ≠ normals of the beam {want} (10.3)")
    if int(v.get("positions", 8)) != (4 if lvl == "easy" else 8):
        out.append(f"positions {v.get('positions')} (easy 4, normal / hard 8)")
    dec = v.get("decoy_windows") or {}
    if lvl == "hard" and len(dec) != 2:
        out.append("hard: two niches with a spare window (6.3)")
    if lvl != "hard" and dec:
        out.append("decoy windows only on hard")
    occupied = set(cells)
    span = set(lay["corridor"])
    for m, side in dec.items():
        if m not in lay["pos"] or not m.startswith("M"):
            out.append(f"decoy_windows {m}: no such mirror niche")
            continue
        i = int(m[1:])
        if side in {COMPASS[(COMPASS.index(beam[i - 1]) + 2) % 4], beam[i]}:
            out.append(f"decoy_windows {m}: {side} is its in / out window (6.3)")
            continue
        p = lay["pos"][m]
        q = (p[0] + VEC[side][0], p[1] + VEC[side][1])
        if q in occupied:
            out.append(f"decoy_windows {m}: {side} looks at the niche {q} next to it (6.3, 11.2 п. 3)")
        elif q in span:
            out.append(f"decoy_windows {m}: {side} looks into the span {q} the light runs along — reads as a way (6.3)")
        else:
            for step in range(2, 12):
                q = (p[0] + VEC[side][0] * step, p[1] + VEC[side][1] * step)
                if q in occupied:
                    out.append(f"decoy_windows {m}: {side} looks at niche {q} — must face a blind wall (6.3)")
                    break
    # 11.2 п. 3: no window but the in and the out faces a neighbouring niche
    for n, sides in lay["win"].items():
        k = lay["names"].index(n)
        own = set()
        if k > 0:
            own.add(COMPASS[(COMPASS.index(beam[k - 1]) + 2) % 4])
        if k < len(beam):
            own.add(beam[k])
        for side in set(sides) - own:
            p = lay["pos"][n]
            q = (p[0] + VEC[side][0], p[1] + VEC[side][1])
            if q in occupied and side not in [str(x) for x in dec.values()]:
                out.append(f"{n}: the window {side} faces the niche {q} next to it (11.2 п. 3)")
    sols = periscope_solutions(v)
    if sols != [want]:
        out.append(f"{len(sols)} mirror settings reach T (must be 1: {want}) (11.2 п. 3)")
    space = len(periscope_positions(v)) ** MIRRORS[lvl]
    if lvl != "easy" and space < MIN_SPACE:
        out.append(f"space {space} < 300")
    return out


# ================================================================ PZ-PASS-02 «Метки на развилках» (6.4)

def parse_mark(m) -> dict:
    """"N>E" — an arrow E seen on course N (the plan); "arcs" — the turn again; "ring" — straight on."""
    s = str(m)
    if ">" in s:
        h, a = s.split(">", 1)
        return {"kind": "arrow", "course": h.strip(), "arrow": a.strip()}
    return {"kind": s.strip()}


def pass02_route(marks: list, start: str = ENTRY) -> tuple[list[str], list[str]]:
    """The rule 6.4: the turns by the marks and the course on arriving at each fork."""
    h, last, route, courses = start, None, [], []
    for m in marks:
        pm = parse_mark(m)
        courses.append(h)
        if pm["kind"] == "arrow":
            t = turn_of(h, pm["arrow"])
        elif pm["kind"] == "arcs":
            t = last
        elif pm["kind"] == "ring":
            t = "S"
        else:
            t = None
        if t is None:
            return route, courses
        route.append(t)
        last = t
        h = turn(h, t)
    return route, courses


def pass02_trap_a(marks: list) -> list[str]:
    """Trap (а): the arrow read as «right = east, left = west, up = straight», whatever the course."""
    out, last = [], None
    for m in marks:
        pm = parse_mark(m)
        t = {"arrow": {"E": "R", "W": "L", "N": "S"}.get(pm.get("arrow", ""), "S"), "arcs": last, "ring": "S"}.get(
            pm["kind"], "S")
        out.append(t)
        last = t
    return out


def pass02_faults(v: dict, lvl: str) -> list[str]:
    out = []
    marks = list(v.get("marks") or [])
    if len(marks) != FORKS[lvl]:
        out.append(f"marks: {len(marks)} forks (must be {FORKS[lvl]}, 6.4)")
    eh = str(v.get("entry_heading", ""))
    if eh != ENTRY:
        out.append(f"entry_heading {eh!r}: the course into the maze is {ENTRY} (4.1, 6.4 v0.4)")
    route, courses = pass02_route(marks, eh or ENTRY)
    ans = [str(x) for x in v.get("answer") or []]
    if route != ans:
        out.append(f"answer {ans} ≠ the turns by the marks {route} (6.4)")
    for i, m in enumerate(marks):
        pm = parse_mark(m)
        if pm["kind"] == "arrow" and i < len(courses) and pm["course"] != courses[i]:
            out.append(f"F{i + 1} {m}: the course on the plan is {courses[i]} (6.4)")
        if pm["kind"] not in ("arrow", "arcs", "ring"):
            out.append(f"F{i + 1} {m}: unknown mark")
        if lvl == "easy" and pm["kind"] != "arrow":
            out.append(f"F{i + 1} {m}: easy has arrows only (6.4)")
        if i == 0 and pm["kind"] != "arrow":
            out.append("F1 must be an arrow (the sign of the north beside it)")
    end = v.get("end")
    if lvl == "easy" and end:
        out.append("easy: no legend symbols (the dash)")
    if lvl != "easy" and end != "dash":
        out.append("normal / hard: the dash «конец» at the valve (10.1)")
    if lvl != "easy" and pass02_trap_a(marks) == ans:
        out.append("trap (а) gives the same route (11.2 п. 4)")
    trap = pass02_trap_a(marks)
    if lvl != "easy" and not any(i < len(courses) and courses[i] in ("S", "W") and i < len(trap) and i < len(ans)
                                 and trap[i] != ans[i] for i in range(len(marks))):
        out.append("no fork approached going south or west where trap (а) turns otherwise (6.10 п. 2)")
    # v0.4 (10.3): trap (а) bites at F1 on every level, on hard at F7 as well
    for i in [0] + ([6] if lvl == "hard" else []):
        if i < len(trap) and i < len(ans) and trap[i] == ans[i]:
            out.append(f"F{i + 1}: trap (а) gives the right turn {ans[i]} — it must turn otherwise (10.3, v0.4)")
    for i, m in enumerate(marks):
        k = parse_mark(m)["kind"]
        if k == "arcs" and (i == 0 or i - 1 >= len(ans) or ans[i - 1] not in ("L", "R")):
            out.append(f"F{i + 1} arcs: the turn before is not left / right (6.10 п. 3)")
        if k == "ring" and i > 0 and parse_mark(marks[i - 1])["kind"] == "ring":
            out.append(f"F{i + 1} ring right after a ring (6.10 п. 3)")
    if lvl != "easy" and 3 ** FORKS[lvl] < MIN_SPACE:
        out.append("space < 300")
    return out


# ================================================================ PZ-PASS-05 «Путь к башне» (6.9): the maze plan

def maze_parse(rows: list[str]) -> dict:
    """rows top = north. '#' passage, 'E' the entry (from VP-PASS-2), 'F' a fork, 'V' the valve, 'H' the hidden fork
    behind the grate, 'P' П36 (the tower landing). Cells (x, y), y — north."""
    cells, marks = set(), {}
    hgt = len(rows)
    for r, line in enumerate(rows):
        for x, ch in enumerate(line):
            if ch != ".":
                p = (x, hgt - 1 - r)
                cells.add(p)
                if ch != "#":
                    marks.setdefault(ch, []).append(p)
    return {"cells": cells, "marks": marks}


def _nb(cells: set, p: tuple) -> list[str]:
    return [k for k, vv in VEC.items() if (p[0] + vv[0], p[1] + vv[1]) in cells]


def maze_walk(v: dict, turns: list[str], hidden: str | None = None) -> dict:
    """Clara walks from E (course N) taking `turns` at the forks in order, then `hidden` (L / R) at H.
    {end: "P" | "V" | "dead" | "H" | "more", at: cell, forks: [cell…], path: [cell…]}."""
    mz = maze_parse(list(v.get("rows") or []))
    cells, mk = mz["cells"], mz["marks"]
    kind = {}
    for ch, ps in mk.items():
        for p in ps:
            kind[p] = ch
    p = mk.get("E", [(0, 0)])[0]
    h = str(v.get("entry_heading") or ENTRY)
    path, forks, ti = [p], [], 0
    for _ in range(400):
        q = (p[0] + VEC[h][0], p[1] + VEC[h][1])
        if q not in cells:
            return {"end": "dead", "at": p, "forks": forks, "path": path}
        p = q
        path.append(p)
        k = kind.get(p, "#")
        nbs = _nb(cells, p)
        back = COMPASS[(COMPASS.index(h) + 2) % 4]
        outs = [x for x in nbs if x != back]
        if k == "P":
            return {"end": "P", "at": p, "forks": forks, "path": path}
        if k == "H":
            if hidden is None:
                return {"end": "H", "at": p, "forks": forks, "path": path}
            h = turn(h, hidden)
            if h not in outs:
                return {"end": "dead", "at": p, "forks": forks, "path": path}
            continue
        if len(outs) >= 2:
            forks.append(p)
            if ti >= len(turns):
                return {"end": "more", "at": p, "forks": forks, "path": path}
            h = turn(h, turns[ti])
            ti += 1
            if h not in outs:
                return {"end": "dead", "at": p, "forks": forks, "path": path}
            continue
        if not outs:
            return {"end": "V" if k == "V" and hidden is None else "dead", "at": p, "forks": forks, "path": path}
        if k == "V" and hidden is None and ti == len(turns):
            return {"end": "V", "at": p, "forks": forks, "path": path}
        h = outs[0]
    return {"end": "dead", "at": p, "forks": forks, "path": path}


def maze_plan(vals: dict, lvl: str) -> dict:
    """PZ-PASS-05.<lvl> with the course at the entry (PZ-PASS-02 entry_heading) — what the walker needs."""
    v = dict(values(vals, "PZ-PASS-05", lvl))
    v["entry_heading"] = str(values(vals, "PZ-PASS-02", lvl).get("entry_heading") or ENTRY)
    return v


def maze_forks(v: dict, route: list[str]) -> list[tuple]:
    return maze_walk(v, route)["forks"]


def _adj(p, q) -> bool:
    return abs(p[0] - q[0]) + abs(p[1] - q[1]) == 1


def plan_faults(v: dict, route: list[str], hidden: str) -> list[str]:
    """The shape of the plan (6.10): п. 1 — three ways at each fork of the route, no loops; п. 4 — a dead end
    shorter than the way to V, an empty cell between a dead end and V, H, П36; п. 5 — passages never touch without
    a fork (a tree on the grid); п. 6 — at H one way to П36, the other a stub of 1–2 cells."""
    out = []
    mz = maze_parse(list(v.get("rows") or []))
    cells, mk = mz["cells"], mz["marks"]
    if any(len(mk.get(ch, [])) != 1 for ch in "EVHP"):
        return ["plan: one each of E, V, H, P"]
    edges = sum(1 for p in cells for q in cells if p < q and _adj(p, q))
    seen, todo = set(), [mk["E"][0]]
    while todo:
        p = todo.pop()
        if p in seen:
            continue
        seen.add(p)
        todo += [q for q in ((p[0] + a, p[1] + b) for a, b in VEC.values()) if q in cells]
    if seen != cells:
        out.append(f"{len(cells - seen)} cells cut off from the entry (6.10 п. 5)")
    if edges != len(cells) - 1:
        out.append(f"passages touch without a fork or close a loop ({edges} links for {len(cells)} cells, 6.10 пп. 1, 5)")
        return out
    w = maze_walk(v, route, hidden)
    if w["end"] != "P":
        return out + [f"the route with {hidden} at H ends {w['end']} (6.9)"]
    # 6.10 п. 2 (v0.4): from the entry to F1 the passage runs straight on the entry course
    if w["forks"]:
        e0, f1 = mk["E"][0], w["forks"][0]
        dv = VEC[str(v.get("entry_heading") or ENTRY)]
        k = abs(f1[0] - e0[0]) + abs(f1[1] - e0[1])
        if (e0[0] + dv[0] * k, e0[1] + dv[1] * k) != f1:
            out.append(f"the way from the entry to F1 {f1} is not straight on the course (6.10 п. 2)")
    way = set(w["path"])
    to_valve = w["path"].index(mk["V"][0])
    for f in w["forks"]:
        n = sum(1 for q in cells if _adj(f, q))
        if n != 4:
            out.append(f"fork {f}: {n - 1} ways on (must be 3: left / straight / right, 6.10 п. 1)")
    h = mk["H"][0]
    # the dead ends: the branches off the route (their cells, the cell of the route they leave from)
    rest = cells - way
    branches = []
    seen = set()
    for c in sorted(rest):
        if c in seen:
            continue
        comp, todo = set(), [c]
        while todo:
            p = todo.pop()
            if p in comp:
                continue
            comp.add(p)
            todo += [q for q in rest if _adj(p, q)]
        seen |= comp
        root = [q for q in way if any(_adj(q, x) for x in comp)]
        branches.append((comp, root[0] if root else None))
    for comp, root in branches:
        if len(comp) >= to_valve:
            out.append(f"a dead end of {len(comp)} cells at {root} — not shorter than the way to V (6.10 п. 4)")
        if root == h:
            if not 1 <= len(comp) <= 2:
                out.append(f"the other way at H: {len(comp)} cells (a stub of 1–2, 6.10 п. 6)")
            continue
        for key in "VHP":
            t = mk[key][0]
            if any(max(abs(x[0] - t[0]), abs(x[1] - t[1])) <= 1 for x in comp):
                out.append(f"a dead end at {root} comes next to {key} {t} — no empty cell between (6.10 п. 4)")
    hs = [b for b in branches if b[1] == h]
    if len(hs) != 1:
        out.append(f"H: {len(hs)} stubs besides the way to П36 (must be 1, 6.10 п. 6)")
    return out


def maze_faults(v: dict, lvl: str, route: list[str], hidden: str) -> list[str]:
    out = []
    rows = list(v.get("rows") or [])
    if not rows:
        return ["rows missing — tools/zone11_data.py --gen-maze (6.9)"]
    mz = maze_parse(rows)
    for ch in "EVHP":
        if len(mz["marks"].get(ch, [])) != 1:
            out.append(f"plan: {len(mz['marks'].get(ch, []))} × '{ch}' (must be 1)")
    if out:
        return out
    n = FORKS[lvl]
    reach = [t for t in itertools.product("LSR", repeat=n) if maze_walk(v, list(t))["end"] == "V"]
    if reach != [tuple(route)]:
        out.append(f"{len(reach)} turn lists reach the valve (must be 1: {route}) (11.2 п. 4)")
    w = maze_walk(v, route)
    if len(w["forks"]) != n:
        out.append(f"the route passes {len(w['forks'])} forks (must be {n})")
    # every wrong turn — a dead end (or back), never another fork
    for i in range(n):
        for t in "LSR":
            if t == route[i]:
                continue
            ww = maze_walk(v, route[:i] + [t] + route[i + 1:])
            if ww["end"] != "dead" or len(ww["forks"]) != i + 1:
                out.append(f"F{i + 1} {t}: does not end in a dead end ({ww['end']}, {len(ww['forks'])} forks)")
    ends = {t: maze_walk(v, route, t)["end"] for t in "LR"}
    if ends.get(hidden) != "P" or [t for t, e in ends.items() if e == "P"] != [hidden]:
        out.append(f"the hidden fork: {ends} (only {hidden} → П36, 6.9)")
    crumbs = [str(x) for x in v.get("crumbs_at") or []]
    want = {"easy": ["F1", "F2"], "normal": ["F1"], "hard": []}[lvl]
    if crumbs != want:
        out.append(f"crumbs_at {crumbs} (must be {want}, 10.1)")
    out += plan_faults(v, route, hidden)
    # 6.10: the approved seed is the canon — the plan is what the generator gives for it
    if v.get("seed") is None:
        out.append("seed missing — the approved seed of the plan (PZ-PASS-05.<lvl>.seed, 6.10)")
    else:
        try:
            g = maze_generate(int(v["seed"]), route, hidden, lvl,
                              from_size=max(len(rows), max(len(r) for r in rows)),
                              heading=str(v.get("entry_heading") or ENTRY))["rows"]
        except RuntimeError:
            g = None
        if g != rows:
            out.append(f"rows ≠ the plan of seed {v['seed']} (6.10) — tools/zone11_data.py --gen-maze")
    space = 3 ** n * 2
    if lvl != "easy" and space < MIN_SPACE:
        out.append("space < 300")
    return out


# 6.10 п. 7: the plan reads whole on a 6" phone screen — the grid no bigger than this (LD's sheet)
MAZE_MAX = {"easy": 7, "normal": 9, "hard": 10}


def maze_generate(seed: int, route: list[str], hidden: str, lvl: str | None = None, tries: int = 400,
                  from_size: int = 0, heading: str = ENTRY) -> dict:
    """A plan for the route (6.9, 6.10): corridors of 2–3 cells, a fork per turn with three ways (the two wrong —
    dead stubs of 1–2 cells), then the valve, the hidden fork H (the way to П36 and a stub), П36. A tree on the grid:
    no passage touches another without a fork (6.10 п. 5); the grid fits MAZE_MAX of the level (6.10 п. 7). A
    backtracking search with a seeded order — the same seed gives the same plan."""
    lim = MAZE_MAX.get(lvl or {3: "easy", 6: "normal"}.get(len(route), "hard"), 10)
    for size in (lim, lim + 1):            # one cell over only when the level's grid has no plan for the seed
        if size < from_size:
            continue                       # the check of values: the rng is seeded per size, the result is the same
        rng = random.Random(seed)
        for attempt in range(tries):
            got = _maze_search(rng, route, hidden, size, corr=(2, 3, 4, 5), heading=heading)
            if got is not None:
                rows = _maze_rows(got)
                if not plan_faults({"rows": rows, "entry_heading": heading}, route, hidden):
                    return {"seed": seed, "attempt": attempt, "rows": rows, "size": size}
    raise RuntimeError(f"no maze for seed {seed}")


def _maze_search(rng, route, hidden, lim, budget: int = 20000, corr=(2, 3), heading: str = ENTRY):
    """The search is the same under a turn of the grid (the rng draws no directions), so a seed gives the plan of
    the course N turned to `heading` (v0.4: the plans of v0.3 turned 180°)."""
    CORR = list(corr)
    cells = {(0, 0): "E"}
    steps = [0]

    def fits(q):
        xs = [c[0] for c in cells] + [q[0]]
        ys = [c[1] for c in cells] + [q[1]]
        return max(xs) - min(xs) < lim and max(ys) - min(ys) < lim

    def free(q, frm):
        if q in cells or not fits(q):
            return False
        return all((q[0] + vv[0], q[1] + vv[1]) == frm or (q[0] + vv[0], q[1] + vv[1]) not in cells
                   for vv in VEC.values())

    def run(p, d, n):
        """n cells from p in d; [] when blocked (cells undone by the caller)."""
        out = []
        for _ in range(n):
            q = (p[0] + VEC[d][0], p[1] + VEC[d][1])
            if not free(q, p):
                for c in out:
                    del cells[c]
                return None
            cells[q] = "#"
            out.append(q)
            p = q
        return out

    def undo(cs):
        for c in cs:
            cells.pop(c, None)

    def go(i, p, h):
        steps[0] += 1
        if steps[0] > budget:
            return False
        if i == len(route):
            return tail(p, h)
        for n in rng.sample(CORR, len(CORR)):
            a = run(p, h, n)
            if a is None:
                continue
            f = a[-1]
            cells[f] = "F"
            good = turn(h, route[i])
            stubs, ok = [], True
            for w in "LSR":
                d = turn(h, w)
                if d == good:
                    continue
                s = None
                for sl in rng.sample([1, 2], 2):
                    s = run(f, d, sl)
                    if s is not None:
                        break
                if s is None:
                    ok = False
                    break
                stubs += s
            if ok and go(i + 1, f, good):
                return True
            undo(stubs)
            undo(a)
        return False

    def tail(p, h):
        for n in rng.sample([2, 3], 2):
            a = run(p, h, n)
            if a is None:
                continue
            cells[a[-1]] = "V"
            for vh in rng.sample([1, 2], 2):
                b = run(a[-1], h, vh)
                if b is not None:
                    break
            if b is not None:
                cells[b[-1]] = "H"
                other = "L" if hidden == "R" else "R"
                for pl in rng.sample([2, 3], 2):
                    c = run(b[-1], turn(h, hidden), pl)
                    if c is None:
                        continue
                    cells[c[-1]] = "P"
                    for sl in rng.sample([1, 2], 2):
                        e = run(b[-1], turn(h, other), sl)
                        if e is not None:
                            return True
                    undo(c)
                undo(b)
            undo(a)
        return False

    return dict(cells) if go(0, (0, 0), heading) else None


def _maze_rows(cells: dict) -> list[str]:
    xs = [p[0] for p in cells]
    ys = [p[1] for p in cells]
    rows = []
    for y in range(max(ys), min(ys) - 1, -1):
        rows.append("".join(cells.get((x, y), ".") for x in range(min(xs), max(xs) + 1)))
    return rows


# ================================================================ PZ-GATE-04 «Лента ворот, ещё раз» (6.6)

def gate04_chips(vals: dict, lvl: str) -> list[str]:
    bus = values(vals, "SNAP-BUS-SCHEDULE", lvl)
    tape = values(vals, "SNAP-GATE-TAPE", lvl)
    chips = [str(x) for x in (bus.get("to_town") or []) + (bus.get("to_gate") or [])
             + (tape.get("marks_14") or []) + (tape.get("marks_15") or [])]
    return chips


def gate04_slots(vals: dict, lvl: str) -> dict:
    bus = values(vals, "SNAP-BUS-SCHEDULE", lvl)
    return {"s1": str((bus.get("to_town") or [""])[-1]), "s2": str((bus.get("to_gate") or [""])[-1]),
            "s3": "CL-WATERGATE", "concl": "A"}


def gate04_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    chips = gate04_chips(vals, lvl)
    if len(chips) != 9 or len(set(chips)) != 9:
        out.append(f"time chips {chips}: must be 9 different (6.6)")
    bus = values(vals, "SNAP-BUS-SCHEDULE", lvl)
    tape = values(vals, "SNAP-GATE-TAPE", lvl)
    seen = str(bus.get("felix_seen", ""))
    if seen in chips:
        out.append(f"felix_seen {seen} among the chips — a testimony, not the timetable (11.2 п. 5)")
    m14 = [z10.hm(x) for x in tape.get("marks_14") or []]
    if not m14 or m14[0] >= z10.hm("19:00"):
        out.append("gate_evening must be before the supper at 19:00 (conclusion D, 11.2 п. 5)")
    v = values(vals, "PZ-GATE-04", lvl)
    if v.get("answer") or v.get("slots"):
        out.append("the slots come from SNAP-BUS-SCHEDULE / SNAP-GATE-TAPE — no new numbers (10.1)")
    return out


# ================================================================ PZ-DIN-02 «Ужин четырнадцатого» (6.7)

GUESTS = ("TARN", "VERONICA", "JULIAN", "IDA", "CORD", "FELIX")
SEATS = ("N1", "N2", "N3", "S1", "S2", "S3")


def din02_seats(v: dict) -> dict:
    s = v.get("seats") or {}
    out = {}
    for row in ("N", "S"):
        for i, g in enumerate(s.get(row) or []):
            out[f"{row}{i + 1}"] = str(g)
    return out


def din02_witnesses(seats: dict, left: set) -> list[str]:
    """Who saw the billiard-room door at a quarter to eight: the north row faces it; those still at the table."""
    return [g for k, g in seats.items() if k.startswith("N") and g not in left]


def din02_answer(v: dict) -> list[str]:
    """Step 3: who of those who left could reach the door unseen — left, not seen by a witness at the table and not
    with the others in the study (the witnesses of each other: Tarn, Veronica, Julian)."""
    seats = din02_seats(v)
    left = {str(x) for x in v.get("left_1945") or []}
    if din02_witnesses(seats, left):
        return []
    study = {str(x) for x in v.get("in_study") or []}
    return [g for g in GUESTS if g in left and g not in study]


def din02_faults(v: dict, other: dict | None = None) -> list[str]:
    out = []
    s = v.get("seats") or {}
    if set(s.get("N") or []) != {"TARN", "VERONICA", "JULIAN"} or set(s.get("S") or []) != {"IDA", "CORD", "FELIX"}:
        out.append(f"seats {s}: the north row — Tarn, Veronica, Julian; the south — Ida, the doctor, Felix (11.2 п. 7)")
    ans = str(v.get("answer", ""))
    if ans not in [str(x) for x in v.get("left_1945") or []]:
        out.append(f"answer {ans} not among left_1945")
    if din02_answer(v) != [ans]:
        out.append(f"who could pass unseen: {din02_answer(v)} (must be [{ans}], 6.7)")
    if other is not None and din02_seats(other) == din02_seats(v):
        out.append("the seating of test = release (11.2 п. 7)")
    space = 720 * 64 * 6
    if space < MIN_SPACE:
        out.append("space < 300")
    return out


# ================================================================ data_build: loading, checks (spec 11.2)

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_11.yaml → d["slice11"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_11.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice11"] = raw.get("slice") or {}
    for ev in raw.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            have.update(ev)
    dbg = d["slice"].setdefault("debug", {})
    own = {}                                  # this file's start points by id (test_starts take them as base)
    for key in ("start_points", "test_starts"):
        lst = dbg.setdefault(key, dbg.get(key) or [])
        known = {sp.get("id") for sp in lst}
        for sp in (d["slice11"].get("debug") or {}).get(key, []) or []:
            sp = _start_from_base(sp, own, dbg, rep)
            own.setdefault(sp.get("id"), sp)
            if key == "test_starts" or sp.get("id") not in known:
                lst.append(sp)
        if key == "test_starts":
            d["slice11"].setdefault("debug", {})["test_starts"] = [s for s in lst if s.get("id") in own]


def _start_from_base(sp: dict, own: dict, dbg: dict, rep) -> dict:
    """A start point `base: <id>` (this file's or an earlier zone's start point) with `add: {list: [...]}` appended to
    the base's lists; the other keys override. Without base — as written."""
    if "base" not in sp:
        return sp
    base = own.get(sp["base"]) or next((b for b in dbg.get("start_points") or [] if b.get("id") == sp["base"]), None)
    if base is None:
        rep.err(f"slice_11.yaml debug start {sp.get('id')}: base {sp['base']} unknown")
        return sp
    out = copy.deepcopy(base)
    for k, v in (sp.get("add") or {}).items():
        out[k] = list(out.get(k) or []) + [x for x in v if x not in (out.get(k) or [])]
    for k, v in sp.items():
        if k not in ("base", "add"):
            out[k] = v
    return out


def zone11_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice11") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zones 7–10): a new zone-11 viewpoint whose blockout panorama (programmer 2) is not rendered."""
    if not zone11_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice11") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    s = d.get("slice11") or {}
    return asset in set(s.get("assets_new") or []) and blockout_pending(d)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    return (zone11_vp(d, vid) or zone11_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    ids = {str(l.get("id")) for l in (d.get("slice11") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE11_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def codes_faults(vals: dict) -> list[str]:
    """11.2 п. 9 (decision 73): the PASS-04 code, the PASS-03 normals, the PASS-02 routes (as numbers L −1, S 0, R 1
    against the turn lists) and the DIN-02 seating share no answer and no run of 3 with zones 1–10."""
    out = []
    seqs = {k: s for k, s in z10._int_seqs(vals).items() if not k.startswith(ZONE11_PUZZLES)}
    for pid, key in (("PZ-STUDY-06", "target"), ("PZ-CEL-03", "answer")):
        for lvl in LEVELS:
            a = values(vals, pid, lvl).get(key)
            if isinstance(a, list) and len(a) >= 3:
                seqs[f"{pid}.{lvl}.{key}"] = [int(x) for x in a]
    for lvl in LEVELS:
        mine = {"PZ-PASS-04": pass04_answer(vals, lvl),
                "PZ-PASS-03": [int(x) for x in values(vals, "PZ-PASS-03", lvl).get("answer") or []]}
        for pid, a in mine.items():
            for k2, s2 in seqs.items():
                if a == s2:
                    out.append(f"{pid}.{lvl} {a} = {k2}")
                elif (run := z10._shares_run(a, s2)) is not None:
                    out.append(f"{pid}.{lvl} {a} shares {run} with {k2} {s2}")
    # the turn lists of zones 1–10 (L / R / S lists under answer*, arrows, route) against the PASS-02 routes
    turns = {}
    for pid, e in vals.items():
        if not str(pid).startswith("PZ-") or pid in ("PZ-PASS-02", "PZ-PASS-05", "PZ-BOIL-04"):
            continue
        for lvl, sub in (e or {}).items():
            if not isinstance(sub, dict):
                continue
            for k, x in sub.items():
                if (str(k).startswith("answer") or k in ("arrows", "route")) and isinstance(x, list) and len(x) >= 3 \
                        and all(str(i) in ("L", "S", "R") for i in x):
                    turns[f"{pid}.{lvl}.{k}"] = [str(i) for i in x]
    for lvl in LEVELS:
        a = [str(x) for x in values(vals, "PZ-PASS-02", lvl).get("answer") or []]
        for k2, s2 in turns.items():
            if (run := z10._shares_run(a, s2)) is not None:
                out.append(f"PZ-PASS-02.{lvl} {a} shares {run} with {k2} {s2}")
    return out


def check_values(d, rep) -> None:
    profs = dict(_profiles(d))
    for prof, vals in profs.items():
        w = f"values/{prof}.yaml"
        for lvl in LEVELS:
            for f in pass04_faults(vals, lvl):
                rep.err(f"{w} PZ-PASS-04.{lvl}: {f} (spec 11.2 п. 2)")
            for f in periscope_faults(values(vals, "PZ-PASS-03", lvl), lvl):
                rep.err(f"{w} PZ-PASS-03.{lvl}: {f} (spec 11.2 п. 3)")
            p2 = values(vals, "PZ-PASS-02", lvl)
            for f in pass02_faults(p2, lvl):
                rep.err(f"{w} PZ-PASS-02.{lvl}: {f} (spec 11.2 п. 4)")
            route = [str(x) for x in p2.get("answer") or []]
            hidden = str(values(vals, "PZ-PASS-03", lvl).get("hidden_turn", ""))
            if hidden not in ("L", "R"):
                rep.err(f"{w} PZ-PASS-03.{lvl}: hidden_turn {hidden!r} (L / R, 10.1)")
            for f in maze_faults(maze_plan(vals, lvl), lvl, route, hidden):
                rep.err(f"{w} PZ-PASS-05.{lvl}: {f} (spec 11.2 п. 4)")
            b4 = [str(x) for x in values(vals, "PZ-BOIL-04", lvl).get("route") or []]
            if b4 != route:
                rep.err(f"{w} PZ-BOIL-04.{lvl}.route {b4} ≠ PZ-PASS-02.{lvl}.answer {route} (spec 6.4, 11.2 п. 4)")
            for f in gate04_faults(vals, lvl):
                rep.err(f"{w} PZ-GATE-04.{lvl}: {f} (spec 11.2 п. 5)")
        other = values(profs["test"], "PZ-DIN-02", "normal") if prof == "release" and "test" in profs else None
        for f in din02_faults(values(vals, "PZ-DIN-02", "normal"), other):
            rep.err(f"{w} PZ-DIN-02: {f} (spec 11.2 п. 7)")
        for f in codes_faults(vals):
            rep.err(f"{w}: {f} (spec 11.2 п. 9, decision 73)")


ZONE11_RULES = {"ru": [r"Тарн\s+жив", r"\bон\s+там\b", r"виноват\w*", r"преступник\w*", r"убий\w*"],
                "en": [r"Tarn\s+is\s+alive", r"\bhe'?s\s+(down\s+)?there\b", r"\bguilty\b", r"\bculprit\b", r"\bmurder"]}


def _zone11_fields() -> list[tuple[str, str, str]]:
    out = []
    lp = GAME / "data" / "lines" / "lines_zone11.yaml"
    sp = GAME / "data" / "ui" / "strings_zone11.yaml"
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


def _all_fields(d) -> list[tuple[str, str, str]]:
    out = []
    for k, e in (d.get("strings") or {}).items():
        if isinstance(e, dict):
            for lang in ("ru", "en"):
                out.append((k, lang, str(e.get(lang) or "")))
    for k, e in (d.get("lines") or {}).items():
        for lang in ("ru", "en"):
            out.append((k, lang, str(e.get(f"template_{lang}") or e.get(f"text_{lang}") or "")))
    return out


TIME_OK = ()


def check_texts(d, rep) -> None:
    """Texts 14 (the forbidden words); 11.2 п. 8 — the hours only by substitution; 11.2 п. 2, 6 — one «NN/NN»."""
    for ident, lang, t in _zone11_fields():
        for rx in ZONE11_RULES[lang]:
            if re.search(rx, t, re.IGNORECASE | re.UNICODE):
                rep.err(f"zone 11 text {ident}.{lang}: «{rx}» (slice-11-texts 14)")
        if re.search(r"\d{1,2}[:.]\d{2}", re.sub(r"\{[a-z_]+\}", "", t)) and not ident.startswith(TIME_OK):
            rep.err(f"zone 11 text {ident}.{lang}: an hour in figures — a substitution from values (spec 11.2 п. 8)")
    regs = set()
    for prof, vals in _profiles(d):
        for lvl in LEVELS:
            regs.add(str(values(vals, "PZ-SEC-02", lvl).get("felix_reg_no", "")))
    for f in reg_text_faults(_all_fields(d), regs):
        rep.err(f)


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE11_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE11_PUZZLES):
        rep.err("values/release.yaml: no zone 11 values (spec 10.2)")
    check_values(d, rep)
    check_texts(d, rep)
    if check_line:
        s11 = d.get("slice11") or {}
        for ev in s11.get("events") or []:
            for ln in ev.get("lines") or []:
                check_line(d, rep, ln, f"slice_11.events.{ev.get('id')}")
    return {}


# ====================================================================== report / generator

SEEDS = {("test", "easy"): 11101, ("test", "normal"): 11201, ("test", "hard"): 11301,
         ("release", "easy"): 21101, ("release", "normal"): 21201, ("release", "hard"): 21301}


def gen_maze(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = z10._vals(data_dir, prof)
        print(f"# {prof}")
        for lvl in LEVELS:
            route = [str(x) for x in values(vals, "PZ-PASS-02", lvl).get("answer") or []]
            hidden = str(values(vals, "PZ-PASS-03", lvl).get("hidden_turn", "R"))
            g = maze_generate(SEEDS[(prof, lvl)], route, hidden, lvl,
                              heading=str(values(vals, "PZ-PASS-02", lvl).get("entry_heading") or ENTRY))
            print(f"  {lvl}:   # try {g['attempt']}, {len(g['rows'][0])} × {len(g['rows'])}")
            print(f"    seed: {g['seed']}")
            print("    rows:")
            for r in g["rows"]:
                print(f"      - \"{r}\"")
    return 0


def report(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = z10._vals(data_dir, prof)
        print(f"== {prof}  codes: {codes_faults(vals) or 'ok'}")
        for lvl in LEVELS:
            p3 = values(vals, "PZ-PASS-03", lvl)
            p2 = values(vals, "PZ-PASS-02", lvl)
            route = [str(x) for x in p2.get("answer") or []]
            p5 = maze_plan(vals, lvl)
            hidden = str(p3.get("hidden_turn", ""))
            reach = [t for t in itertools.product("LSR", repeat=FORKS[lvl]) if maze_walk(p5, list(t))["end"] == "V"]
            print(f"  {lvl}: PASS-04 {pass04_answer(vals, lvl)}; PASS-03 {periscope_solutions(p3)} "
                  f"of {len(periscope_positions(p3)) ** MIRRORS[lvl]}; PASS-02 {pass02_route(p2.get('marks') or [])[0]} "
                  f"(trap {pass02_trap_a(p2.get('marks') or [])}); PASS-05 {len(reach)} way(s) {reach} + {hidden} → "
                  f"{maze_walk(p5, route, hidden)['end']}; GATE-04 {gate04_slots(vals, lvl)}; "
                  f"DIN-02 {din02_answer(values(vals, 'PZ-DIN-02', lvl))}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--gen-maze", action="store_true")
    args = ap.parse_args()
    if args.gen_maze:
        return gen_maze(GAME / "data")
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
