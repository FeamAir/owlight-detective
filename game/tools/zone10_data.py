#!/usr/bin/env python3
"""Zone 10 «Утро дня 3: погреб, котельная, вход в ходы» (docs/levels/slice-10-spec.md v0.3; brief 78, 79): solvers,
the BOIL-02 layout generator, checks (spec 11.2). data_build.py calls extend_load() and check();
tools/test_zone10_solvers.py calls the solvers on the values of both profiles.

  cel04_shortest(v)            → the shortest run of cocks from `start` to `goal` (BFS over the pressures)
  boil01_solutions(v)          → every filling of the sockets (+ the lever) that turns the tower shaft right (must be one)
  boil02_solutions(v, cap)     → every steam network the free sections allow (must be one)
  boil02_generate(seed, …)     → a grid with exactly one steam network (decision 78 п. 7; values hold the result)
  boil03_placements(v, t)      → where a tracing snaps on the scheme (must be one; the foreign one — none)
  study06_reachable(v)         → the target hooks reached from the start through the links (BFS)
  cel03_answer(scheme, turn)   → the cellar answer from the doll's-house sketch (mirrored order and turn)

  python3 game/tools/zone10_data.py --report          # solver results for both profiles
  python3 game/tools/zone10_data.py --gen-pipes        # BOIL-02 layouts from the seeds below (yaml for values)
"""
from __future__ import annotations

import argparse
import itertools
import random
import re
import sys
from collections import deque
from math import comb, perm
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
ZONE10_PUZZLES = ("PZ-CEL-01", "PZ-CEL-02", "PZ-CEL-03", "PZ-CEL-04", "PZ-CEL-05", "PZ-BOIL-01", "PZ-BOIL-02",
                  "PZ-BOIL-03", "PZ-BOIL-04", "PZ-BIL-03", "PZ-STUDY-06")
# one blockout screen class, a mode per puzzle (scripts/puzzles/zone10_puzzle_screen.gd)
ZONE10_SCREENS = ("flour", "night_search", "rack_handles", "gauges", "valve_key", "gear_panel", "steam_pipes",
                  "tracings", "burnt_plans", "julian_slots", "bookcase_hooks")
GAME = Path(__file__).resolve().parent.parent

# ---------------------------------------------------------------- spec tables (6.x, 10.1)
CEL02_TARGETS = {"easy": ["crumbs", "wax", "path"], "normal": ["crumbs", "wax", "path", "smear"],
                 "hard": ["crumbs", "wax", "path", "smear", "match"]}
BOIL02_SIZE = {"easy": 4, "normal": 5, "hard": 6}
BOIL02_FIXED = {"easy": 6, "normal": 6, "hard": 7}
BOIL02_HOUSE = {"easy": 1, "normal": 2, "hard": 3}
BOIL03_TRACINGS = {"easy": ["passages", "tower"], "normal": ["house", "passages", "tower"],
                   "hard": ["house", "passages", "tower", "foreign"]}
BOIL04_PIECES = {"easy": (6, 0), "normal": (8, 1), "hard": (10, 2)}
BOIL04_ROUTE = {"easy": 3, "normal": 6, "hard": 7}             # forks of the passages (v0.6, decision 80)
ROUTE_STEPS = ("L", "S", "R")                                  # left, straight on, right
STUDY06_SLOTS = {"easy": 3, "normal": 4, "hard": 4}
CEL03_N = {"easy": 3, "normal": 4, "hard": 5}
HOOKS = ("A", "B", "C")
MIN_SPACE = 300                                          # brief: «≥ 300 вариантов» on normal / hard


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


def hm(s: str) -> int:
    h, m = str(s).split(":")
    return int(h) * 60 + int(m)


# ====================================================================== CEL-04: the gauges (6.2)

COCKS = [(a, b) for a in range(3) for b in range(3) if a != b]      # A→B, A→C, B→A, B→C, C→A, C→B
NAMES = "ABC"


def cel04_pour(caps: list, st: tuple, a: int, b: int) -> tuple:
    """One cock a → b: the pressure goes until a is empty or b is full."""
    s = list(st)
    q = min(s[a], caps[b] - s[b])
    s[a] -= q
    s[b] += q
    return tuple(s)


def cel04_shortest(v: dict) -> list[str]:
    """The shortest run of cocks (e.g. ["A>B", "B>C", …]) from start to goal; [] — unreachable (or start = goal)."""
    caps = [int(x) for x in v.get("caps") or []]
    start = tuple(int(x) for x in v.get("start") or [])
    goal = tuple(int(x) for x in v.get("goal") or [])
    if len(caps) != 3 or len(start) != 3 or start == goal:
        return []
    prev = {start: None}
    dq = deque([start])
    while dq:
        s = dq.popleft()
        if s == goal:
            out = []
            while prev[s] is not None:
                s, mv = prev[s]
                out.append(mv)
            return out[::-1]
        for a, b in COCKS:
            t = cel04_pour(caps, s, a, b)
            if t != s and t not in prev:
                prev[t] = (s, f"{NAMES[a]}>{NAMES[b]}")
                dq.append(t)
    return []


def cel04_faults(v: dict, lvl: str) -> list[str]:
    out = []
    caps = [int(x) for x in v.get("caps") or []]
    start = [int(x) for x in v.get("start") or []]
    goal = [int(x) for x in v.get("goal") or []]
    if len(caps) != 3 or len(start) != 3 or len(goal) != 3:
        return [f"caps / start / goal: three bottles each (now {caps} / {start} / {goal})"]
    if start == goal:
        out.append("start = goal")
    if not (goal[0] == goal[1] and goal[2] == 0):
        out.append(f"goal {goal}: A = B and C = 0")
    if sum(start) != sum(goal):
        out.append(f"the pressure of start {sum(start)} ≠ goal {sum(goal)}")
    if any(s > c for s, c in zip(start + goal, caps + caps)):
        out.append("a pressure above its bottle's capacity")
    path = cel04_shortest(v)
    if not path:
        out.append("the goal is not reached from start")
        return out
    n = len(path)
    if v.get("shortest") is not None and int(v["shortest"]) != n:
        out.append(f"shortest {v['shortest']} ≠ the solver's {n} ({path})")
    lim = v.get("limit")
    if lvl == "easy":
        if lim is not None:
            out.append("easy: no safety limit")
    elif lim is None:
        out.append(f"{lvl}: the safety limit is missing")
    elif lvl == "hard" and int(lim) != n:
        out.append(f"hard: limit {lim} ≠ the shortest {n}")
    elif lvl == "normal" and not (n <= int(lim) <= n + 2):
        out.append(f"normal: limit {lim} not in [{n}, {n + 2}]")
    return out


# ====================================================================== BOIL-01: the gear panel (6.6)

SLOTS_UP = ("U1", "U2")
SLOTS_LOW = ("L1",)


def boil01_slots(v: dict) -> list[str]:
    br = v.get("bridges") or {}
    return (list(SLOTS_UP) if br.get("up") else []) + (list(SLOTS_LOW) if br.get("low") else [])


def _dir_after(d: str, meshes: int) -> str:
    return d if meshes % 2 == 0 else ("ccw" if d == "cw" else "cw")


def boil01_eval(v: dict, fill: dict, lever: str | None) -> str:
    """The panel run with `fill` {slot: teeth} and the lever: "ok" or the rule of the mistake (jam, wrong_dir,
    wrong, wrong_easy). The same order as Zone10Puzzles.boil01_check."""
    br = v.get("bridges") or {}
    e = v.get("engine") or {}
    o = v.get("tower") or {}
    et, ed = int(e.get("teeth", 0)), str(e.get("dir", "cw"))
    ot, od = int(o.get("teeth", 0)), str(o.get("dir", "cw"))
    up, low = [int(x) for x in br.get("up") or []], [int(x) for x in br.get("low") or []]
    easy = not up
    f = {k: int(x) for k, x in fill.items() if x is not None}
    up_full = bool(up) and all(s in f for s in SLOTS_UP)
    low_full = bool(low) and "L1" in f
    if up_full and low_full:
        return "jam"
    chain = "up" if up_full else ("low" if low_full else "")
    if not chain:
        return "wrong_easy" if easy else "wrong"
    if chain == "up":
        teeth = [et, f["U1"], f["U2"], ot]
        bridges, meshes = up, 3
        stray = [s for s in SLOTS_LOW if s in f]
    else:
        teeth = [et, f["L1"], ot]
        bridges, meshes = low, 2
        stray = [s for s in SLOTS_UP if s in f]
    if stray or any(teeth[i] + teeth[i + 1] != bridges[i] for i in range(len(bridges))):
        return "wrong_easy" if easy else "wrong"
    if _dir_after(ed, meshes) != od:
        return "wrong_dir"
    if not easy and str(lever) != "tower":
        return "wrong"
    return "ok"


def boil01_fillings(v: dict):
    """Every filling: each tray wheel at most once, a socket may stay empty; × the lever on normal / hard."""
    slots = boil01_slots(v)
    tray = [int(x) for x in v.get("tray") or []]
    levers = [None] if not (v.get("bridges") or {}).get("up") else ["tower", "house"]
    for k in range(len(slots) + 1):
        for chosen in itertools.combinations(slots, k):
            for wheels in itertools.permutations(tray, k):
                for lv in levers:
                    yield dict(zip(chosen, wheels)), lv


def boil01_solutions(v: dict) -> list[dict]:
    return [{"fill": f, "lever": lv} for f, lv in boil01_fillings(v) if boil01_eval(v, f, lv) == "ok"]


def boil01_space(v: dict) -> int:
    n = len(v.get("tray") or [])
    s = len(boil01_slots(v))
    k_sum = sum(comb(s, k) * perm(n, k) for k in range(s + 1))
    return k_sum * (2 if (v.get("bridges") or {}).get("up") else 1)


def boil01_faults(v: dict, lvl: str) -> list[str]:
    out = []
    tray = [int(x) for x in v.get("tray") or []]
    if len(set(tray)) != len(tray):
        out.append(f"tray {tray}: every wheel once")
    sols = boil01_solutions(v)
    ans = {str(k): int(x) for k, x in (v.get("answer") or {}).items() if k != "lever"}
    lever = (v.get("answer") or {}).get("lever")
    want = [{"fill": ans, "lever": str(lever) if lever else None}]
    if sols != want:
        out.append(f"{len(sols)} fillings turn the tower right {sols[:3]} (must be one: {want[0]})")
    if lvl != "easy":
        # the trap chain: built from the tray, it turns the tower backwards (6.6 п. 4)
        br = v.get("bridges") or {}
        et = int((v.get("engine") or {}).get("teeth", 0))
        other = "low" if "U1" in ans else "up"
        trap: dict = {}
        if other == "low":
            trap = {"L1": int(br["low"][0]) - et}
        else:
            u1 = int(br["up"][0]) - et
            trap = {"U1": u1, "U2": int(br["up"][1]) - u1}
        if not all(x in tray for x in trap.values()):
            out.append(f"the trap chain {trap} is not in the tray")
        elif boil01_eval(v, trap, "tower") != "wrong_dir":
            out.append(f"the trap chain {trap}: {boil01_eval(v, trap, 'tower')} (must turn the tower backwards)")
        if boil01_space(v) < MIN_SPACE:
            out.append(f"space {boil01_space(v)} < {MIN_SPACE}")
    # a spare wheel fits no bridge at its place (by E, in the middle, by O)
    br = v.get("bridges") or {}
    et = int((v.get("engine") or {}).get("teeth", 0))
    ot = int((v.get("tower") or {}).get("teeth", 0))
    used = set(ans.values())
    if lvl != "easy":
        u1 = int(br["up"][0]) - et
        used |= {u1, int(br["up"][1]) - u1, int(br["low"][0]) - et}
    for w in tray:
        if w in used:
            continue
        near_e = [b for b in (br.get("up") or [])[:1] + (br.get("low") or [])[:1] if et + w == int(b)]
        near_o = [b for b in (br.get("up") or [])[-1:] + (br.get("low") or [])[-1:] if w + ot == int(b)]
        if near_e or near_o:
            out.append(f"spare wheel {w} fits a bridge {near_e + near_o}")
    return out


# ====================================================================== BOIL-02: the steam pipes (6.5)

N, E, S, W = 1, 2, 4, 8
DIRS = {N: (0, -1), E: (1, 0), S: (0, 1), W: (-1, 0)}
OPP = {N: S, S: N, E: W, W: E}
SIDE = {"N": N, "E": E, "S": S, "W": W}
BASE = {"I": N | S, "L": N | E, "T": N | E | S}


def rot_mask(m: int, r: int) -> int:
    for _ in range(r % 4):
        m = ((m << 1) | (m >> 3)) & 15
    return m


def masks_of(kind: str) -> list[tuple[int, int]]:
    """(rotation, mask) of a section, one per distinct shape (I has two)."""
    seen, out = set(), []
    for r in range(4):
        m = rot_mask(BASE[kind], r)
        if m not in seen:
            seen.add(m)
            out.append((r, m))
    return out


def parse_grid(v: dict) -> list[list[dict]]:
    """rows: ["L1 I0* T2 …", …] → [[{kind, rot, fixed}]]."""
    grid = []
    for row in v.get("rows") or []:
        cells = []
        for tok in str(row).split():
            cells.append({"kind": tok[0], "rot": int(tok[1]), "fixed": tok.endswith("*")})
        grid.append(cells)
    return grid


def _ports(v: dict) -> dict[tuple[int, int, int], int]:
    out = {}
    for num, p in (v.get("ports") or {}).items():
        out[(int(p[0]), int(p[1]), SIDE[str(p[2])])] = int(num)
    return out


def boil02_flow(v: dict, outlets: dict, rots: dict | None = None) -> dict:
    """Steam from the inlet with the sections turned as `rots` {(x, y): r} (the rest as in rows): {steam: cells,
    reached: outlet numbers, house: house outlets hit, leaks: open ends, ok}."""
    grid = parse_grid(v)
    n = len(grid)
    ports = _ports(v)
    inlet = int(v.get("inlet", 0))
    want = {int(outlets.get("valve", 0)), int(outlets.get("tower", 0))}
    house = {int(x) for x in outlets.get("house") or []}
    rots = rots or {}

    def mask(x, y):
        c = grid[y][x]
        return rot_mask(BASE[c["kind"]], rots.get((x, y), c["rot"]))

    out = {"steam": [], "reached": set(), "house": set(), "leaks": 0, "ok": False}
    if not mask(0, inlet) & W:
        return out
    seen = {(0, inlet)}
    dq = deque([(0, inlet)])
    while dq:
        x, y = dq.popleft()
        m = mask(x, y)
        for d, (dx, dy) in DIRS.items():
            if not m & d:
                continue
            if (x, y, d) == (0, inlet, W):
                continue
            nx, ny = x + dx, y + dy
            if 0 <= nx < n and 0 <= ny < n:
                if mask(nx, ny) & OPP[d]:
                    if (nx, ny) not in seen:
                        seen.add((nx, ny))
                        dq.append((nx, ny))
                else:
                    out["leaks"] += 1
            else:
                num = ports.get((x, y, d))
                if num in want:
                    out["reached"].add(num)
                elif num in house:
                    out["house"].add(num)
                else:
                    out["leaks"] += 1
    out["steam"] = sorted(seen)
    out["ok"] = out["reached"] == want and not out["house"] and out["leaks"] == 0
    return out


def boil02_solutions(v: dict, outlets: dict, cap: int = 50) -> list[dict]:
    """Every steam network (the steam cells and their shapes) that meets 6.5 п. 1–3; sections without steam do not
    count — they may lie any way (6.5 п. 4)."""
    grid = parse_grid(v)
    n = len(grid)
    ports = _ports(v)
    inlet = int(v.get("inlet", 0))
    want = {int(outlets.get("valve", 0)), int(outlets.get("tower", 0))}

    def options(x, y):
        c = grid[y][x]
        if c["fixed"]:
            return [(c["rot"], rot_mask(BASE[c["kind"]], c["rot"]))]
        return masks_of(c["kind"])

    sols: list[dict] = []

    def run(assigned: dict, pending: list, reached: frozenset):
        if len(sols) >= cap:
            return
        if not pending:
            if reached == want:
                sols.append({f"{x},{y}": r for (x, y), (r, _) in sorted(assigned.items())})
            return
        (x, y, d), rest = pending[0], pending[1:]
        dx, dy = DIRS[d]
        nx, ny = x + dx, y + dy
        if not (0 <= nx < n and 0 <= ny < n):
            num = ports.get((x, y, d))
            if num in want:
                run(assigned, rest, reached | {num})
            return                                     # a house outlet or a wall: steam out — not a solution
        if (nx, ny) in assigned:
            if assigned[(nx, ny)][1] & OPP[d]:
                run(assigned, rest, reached)
            return
        for r, m in options(nx, ny):
            if not m & OPP[d]:
                continue
            a2 = dict(assigned)
            a2[(nx, ny)] = (r, m)
            more = [(nx, ny, d2) for d2 in DIRS if m & d2 and d2 != OPP[d]]
            run(a2, rest + more, reached)

    for r, m in options(0, inlet):
        if m & W:
            run({(0, inlet): (r, m)}, [(0, inlet, d) for d in DIRS if m & d and d != W], frozenset())
    return sols


BOIL02_MIN_TURNS = 4                                       # LD, spec 14.3 B5 (release Н 20501 rejected)


def boil02_look(v: dict, outlets: dict) -> dict:
    """What the level designer looks at in a layout (spec 6.5 criteria, 14.3 B5): the answer's steam path —
    `turns` (path cells where the steam changes direction), `near_house` (a path cell at the house outlet's cell or
    next to it, not counting the valve's / tower's own end cell — else condition 2 decides nothing), `vt_apart`
    (the valve and tower outlets not on neighbouring cells, e.g. not 1 and 4 side by side on top)."""
    grid = parse_grid(v)
    n = len(grid)
    inlet = int(v.get("inlet", 0))
    ans = {tuple(int(t) for t in k.split(",")): int(r) for k, r in (v.get("answer") or {}).items()}
    steam = set(boil02_flow(v, outlets, ans)["steam"])

    def mask(x, y):
        c = grid[y][x]
        return rot_mask(BASE[c["kind"]], ans.get((x, y), c["rot"]))

    turns = 0
    for (x, y) in steam:
        m = mask(x, y)
        used = []
        for d, (dx, dy) in DIRS.items():
            nx, ny = x + dx, y + dy
            if m & d and ((nx, ny) in steam or (x, y, d) == (0, inlet, W) or not (0 <= nx < n and 0 <= ny < n)):
                used.append(d)
        if any((a | b) in (N | E, E | S, S | W, W | N) for a in used for b in used):
            turns += 1
    cell = {int(k): (int(p[0]), int(p[1])) for k, p in (v.get("ports") or {}).items()}
    ends = {cell.get(int(outlets.get("valve", 0))), cell.get(int(outlets.get("tower", 0)))}
    near = False
    for h in outlets.get("house") or []:
        hc = cell.get(int(h))
        if hc is None:
            continue
        near = near or any(abs(hc[0] - x) + abs(hc[1] - y) <= 1 and (x, y) not in ends for (x, y) in steam)
    pv, pt = cell.get(int(outlets.get("valve", 0)), (0, 0)), cell.get(int(outlets.get("tower", 0)), (0, 0))
    return {"turns": turns, "near_house": near, "vt_apart": abs(pv[0] - pt[0]) + abs(pv[1] - pt[1]) >= 2}


def boil02_look_faults(v: dict, outlets: dict) -> list[str]:
    lk = boil02_look(v, outlets)
    out = []
    if lk["turns"] < BOIL02_MIN_TURNS:
        out.append(f"the steam path turns {lk['turns']} times (must be ≥ {BOIL02_MIN_TURNS}, 14.3 B5)")
    if not lk["near_house"]:
        out.append("the steam path passes by no house outlet — condition 2 decides nothing (6.5 criterion 2)")
    if not lk["vt_apart"]:
        out.append("the valve and tower outlets stand side by side (14.3 B5)")
    return out


def boil02_pick(seed: int, lvl: str, outlets: dict, span: int = 2000) -> dict:
    """The first seed from `seed` on whose layout has one steam network and passes boil02_look_faults."""
    for s in range(seed, seed + span):
        g = boil02_generate(s, lvl, outlets)
        if not boil02_look_faults(g, outlets) and len(boil02_solutions(g, outlets, cap=2)) == 1:
            return g
    raise ValueError(f"no layout in seeds {seed}…{seed + span - 1}")


def boil02_faults(v: dict, lvl: str, outlets: dict) -> list[str]:
    out = list(boil02_look_faults(v, outlets)) if v.get("answer") else []
    grid = parse_grid(v)
    n = BOIL02_SIZE[lvl]
    if len(grid) != n or any(len(r) != n for r in grid):
        out.append(f"grid {len(grid)} rows: must be {n} × {n}")
        return out
    fixed = sum(c["fixed"] for r in grid for c in r)
    if fixed != BOIL02_FIXED[lvl]:
        out.append(f"{fixed} fixed sections (must be {BOIL02_FIXED[lvl]})")
    nums = {int(k) for k in (v.get("ports") or {})}
    want = {int(outlets.get("valve", 0)), int(outlets.get("tower", 0))} | {int(x) for x in outlets.get("house") or []}
    if nums != want:
        out.append(f"outlet numbers {sorted(nums)} ≠ BOIL-03.outlets {sorted(want)}")
    if len(outlets.get("house") or []) != BOIL02_HOUSE[lvl]:
        out.append(f"{len(outlets.get('house') or [])} house outlets (must be {BOIL02_HOUSE[lvl]})")
    for k, p in (v.get("ports") or {}).items():
        x, y, s = int(p[0]), int(p[1]), str(p[2])
        edge = {"N": y == 0, "E": x == n - 1, "S": y == n - 1}.get(s, False)
        if not edge:
            out.append(f"outlet {k} {p}: not on the top / right / bottom edge (the inlet is on the left)")
    if any(c["kind"] not in BASE for r in grid for c in r):
        out.append("a section other than I / L / T (no crosses, 6.5)")
    sols = boil02_solutions(v, outlets, cap=3)
    if len(sols) != 1:
        out.append(f"{len(sols)} steam networks (must be one)")
    else:
        ans = {str(k): int(x) for k, x in (v.get("answer") or {}).items()}
        got = boil02_flow(v, outlets, {tuple(int(t) for t in k.split(",")): r for k, r in ans.items()})
        if not got["ok"]:
            out.append(f"answer does not run the steam: {got}")
        elif {f"{x},{y}" for x, y in got["steam"]} != set(sols[0]):
            out.append("answer ≠ the solver's network")
        if boil02_flow(v, outlets)["ok"]:
            out.append("solved at the start")
    free = sum(not c["fixed"] for r in grid for c in r)
    if 4 ** free < MIN_SPACE:
        out.append(f"space 4^{free} < {MIN_SPACE}")
    return out


def boil02_generate(seed: int, lvl: str, outlets: dict, tries: int = 4000) -> dict:
    """A grid of the level with exactly one steam network (6.5, decision 78 п. 7): a random tree inlet → valve and
    → tower, random sections around it, fixed sections, the start turned. Deterministic by `seed`."""
    n = BOIL02_SIZE[lvl]
    nfix = BOIL02_FIXED[lvl]
    valve, tower = int(outlets["valve"]), int(outlets["tower"])
    house = [int(x) for x in outlets.get("house") or []]
    rng = random.Random(seed)
    edges = [(x, 0, "N") for x in range(n)] + [(n - 1, y, "E") for y in range(n)] + [(x, n - 1, "S") for x in range(n)]
    for attempt in range(tries):
        inlet = rng.randrange(n)
        slots = rng.sample(edges, 2 + len(house))
        cells = [(s[0], s[1]) for s in slots]
        if len(set(cells)) != len(cells) or (0, inlet) in cells:
            continue
        ports = {valve: slots[0], tower: slots[1]}
        for h, s in zip(house, slots[2:]):
            ports[h] = s
        tree = _random_tree(rng, n, (0, inlet), (slots[0][0], slots[0][1]), (slots[1][0], slots[1][1]))
        if tree is None:
            continue
        masks: dict = {}
        for (a, b) in tree["edges"]:
            for c, o in ((a, b), (b, a)):
                d = next(k for k, (dx, dy) in DIRS.items() if (c[0] + dx, c[1] + dy) == o)
                masks[c] = masks.get(c, 0) | d
        masks[(0, inlet)] = masks.get((0, inlet), 0) | W
        masks[(slots[0][0], slots[0][1])] |= SIDE[slots[0][2]]
        masks[(slots[1][0], slots[1][1])] |= SIDE[slots[1][2]]
        sol: dict = {}
        bad = False
        for c, m in masks.items():
            kind = {2: None, 3: "T"}.get(bin(m).count("1"))
            if bin(m).count("1") == 2:
                kind = "I" if m in (N | S, E | W) else "L"
            if kind is None:
                bad = True
                break
            r = next(r for r, mm in masks_of(kind) if mm == m)
            sol[c] = (kind, r)
        if bad:
            continue
        grid = {}
        for y in range(n):
            for x in range(n):
                if (x, y) in sol:
                    grid[(x, y)] = [sol[(x, y)][0], sol[(x, y)][1], False]
                else:
                    grid[(x, y)] = [rng.choice("TTLLI"), rng.randrange(4), False]
        path_cells = list(sol)
        rest = [c for c in grid if c not in sol]
        k_on = min(len(path_cells) - 1, nfix // 2)
        fix = rng.sample(path_cells, k_on) + rng.sample(rest, nfix - k_on)
        for c in fix:
            grid[c][2] = True
        # the start: every free steam section turned off its shape
        for c in path_cells:
            if not grid[c][2]:
                kind, r = grid[c][0], grid[c][1]
                opts = [rr for rr, mm in masks_of(kind) if mm != rot_mask(BASE[kind], r)]
                grid[c][1] = rng.choice(opts) if kind != "I" else (r + 1) % 4
        rows = [" ".join(f"{grid[(x, y)][0]}{grid[(x, y)][1]}{'*' if grid[(x, y)][2] else ''}" for x in range(n))
                for y in range(n)]
        v = {"rows": rows, "inlet": inlet,
             "ports": {str(k): [p[0], p[1], p[2]] for k, p in sorted(ports.items())}}
        sols = boil02_solutions(v, outlets, cap=2)
        if len(sols) != 1:
            continue
        v["answer"] = {f"{x},{y}": r for (x, y), (_, r) in sorted(sol.items(), key=lambda t: (t[0][1], t[0][0]))}
        if not boil02_flow(v, outlets, {c: r for c, (_, r) in sol.items()})["ok"] or boil02_flow(v, outlets)["ok"]:
            continue
        v["seed"] = seed
        v["attempt"] = attempt
        return v
    raise RuntimeError(f"BOIL-02 {lvl}: no unique layout from seed {seed} in {tries} tries")


def _random_tree(rng, n, start, goal_a, goal_b):
    """A random self-avoiding path start → goal_a, then a branch from a middle cell of it → goal_b."""
    def walk(src, dst, blocked):
        for _ in range(60):
            path = [src]
            seen = set(blocked) | {src}
            ok = True
            while path[-1] != dst:
                x, y = path[-1]
                nb = [(x + dx, y + dy) for dx, dy in DIRS.values()
                      if 0 <= x + dx < n and 0 <= y + dy < n and (x + dx, y + dy) not in seen]
                if not nb:
                    ok = False
                    break
                # wander, but lean towards the goal
                nb.sort(key=lambda c: abs(c[0] - dst[0]) + abs(c[1] - dst[1]) + rng.random() * 2.5)
                c = nb[0] if rng.random() < 0.7 else rng.choice(nb)
                path.append(c)
                seen.add(c)
                if len(path) > n * n:
                    ok = False
                    break
            if ok:
                return path
        return None

    p1 = walk(start, goal_a, set())
    if p1 is None or goal_b in p1:
        return None
    mids = p1[1:-1]
    rng.shuffle(mids)
    for m in mids:
        p2 = walk(m, goal_b, set(p1) - {m})
        if p2 is None:
            continue
        edges = list(zip(p1, p1[1:])) + list(zip(p2, p2[1:]))
        return {"edges": edges}
    return None


# ====================================================================== BOIL-03: Tarn's tracings (6.4)

def _rot_vec(d: tuple, r: int) -> tuple:
    x, y = d
    for _ in range((r // 90) % 4):
        x, y = -y, x
    return (x, y)


def boil03_placements(v: dict, lvl: str, tracing: str) -> list[tuple]:
    """Where `tracing` snaps: its first cross on a scheme cross of the first kind, the second on one of the second
    kind (on hard — of the tracing's shape too). Rotation 0 only on easy; 0 / 90 / 180 / 270 on normal / hard."""
    cr = v.get("crosses") or {}
    me = cr.get(tracing) or {}
    d = tuple(int(x) for x in me.get("d") or (
        (int(me["at"][1][0]) - int(me["at"][0][0]), int(me["at"][1][1]) - int(me["at"][0][1])) if me.get("at") else (0, 0)))
    shapes = lvl == "hard"
    firsts, seconds = [], []
    for name, c in cr.items():
        if not c.get("at"):
            continue
        if name not in BOIL03_TRACINGS[lvl] and name != "house":
            continue
        sh = str(c.get("shape", ""))
        firsts.append((tuple(int(x) for x in c["at"][0]), sh, name))
        seconds.append((tuple(int(x) for x in c["at"][1]), sh, name))
    rots = [0] if lvl == "easy" else [0, 90, 180, 270]
    out = []
    for p, sh1, n1 in firsts:
        for q, sh2, n2 in seconds:
            for r in rots:
                if (q[0] - p[0], q[1] - p[1]) != _rot_vec(d, r):
                    continue
                if shapes and not (sh1 == sh2 == str(me.get("shape", ""))):
                    continue
                out.append((p, r, n1, n2))
    return out


def boil03_fits(v: dict, lvl: str, tracing: str) -> list[tuple]:
    """11.2 п. 6 (v0.4): where `tracing` would lie at any of the four turns — the double first cross on a double
    (first) cross of the scheme, the single on a single; on hard the shapes too. The double cross is drawn on the
    tracing and on the scheme on every level, so the turns are checked on easy too (only the engine forbids them)."""
    cr = v.get("crosses") or {}
    me = cr.get(tracing) or {}
    d = tuple(int(x) for x in me.get("d") or (
        (int(me["at"][1][0]) - int(me["at"][0][0]), int(me["at"][1][1]) - int(me["at"][0][1])) if me.get("at") else (0, 0)))
    out = []
    pairs = [(n, c) for n, c in cr.items() if c.get("at") and (n in BOIL03_TRACINGS[lvl] or n == "house")]
    for n1, c1 in pairs:
        p = tuple(int(x) for x in c1["at"][0])
        for n2, c2 in pairs:
            q = tuple(int(x) for x in c2["at"][1])
            for r in (0, 90, 180, 270):
                if (q[0] - p[0], q[1] - p[1]) != _rot_vec(d, r):
                    continue
                if lvl == "hard" and not (str(c1.get("shape")) == str(c2.get("shape")) == str(me.get("shape"))):
                    continue
                out.append((p, r, n1, n2))
    return out


def boil03_faults(v: dict, lvl: str) -> list[str]:
    out = []
    for t in BOIL03_TRACINGS[lvl]:
        fits = boil03_fits(v, lvl, t)
        if t == "foreign":
            if fits:
                out.append(f"11.2 п. 6: the foreign tracing lies on {fits} at some turn")
        elif [(f[1], f[2], f[3]) for f in fits] != [(0, t, t)]:
            out.append(f"11.2 п. 6: tracing {t} lies {fits} (must be its own pair at 0° only, double on double)")
    o = v.get("outlets") or {}
    valve, tower = int(o.get("valve", 0)), int(o.get("tower", 0))
    house = [int(x) for x in o.get("house") or []]
    if valve == tower or valve in house or tower in house:
        out.append(f"outlets {o}: valve ≠ tower, neither among the house ones")
    if not all(1 <= x <= 6 for x in [valve, tower] + house):
        out.append(f"outlets {o}: numbers 1–6")
    if len(house) != BOIL02_HOUSE[lvl]:
        out.append(f"{len(house)} house outlets (must be {BOIL02_HOUSE[lvl]}, 6.5)")
    tr = [str(t) for t in v.get("tracings") or []]
    if tr != BOIL03_TRACINGS[lvl]:
        out.append(f"tracings {tr} ≠ {BOIL03_TRACINGS[lvl]}")
    sr = v.get("start_rot")
    if lvl == "easy":
        if sr:
            out.append("easy: no rotation")
    elif not sr or len(sr) != len(tr):
        out.append(f"start_rot {sr}: one per tracing")
    for t in tr:
        pl = boil03_placements(v, lvl, t)
        if t == "foreign":
            if pl:
                out.append(f"the foreign tracing snaps {pl}")
        else:
            if len(pl) != 1:
                out.append(f"tracing {t}: {len(pl)} placements {pl} (must be one)")
            elif pl[0][1] != 0 or pl[0][2] != t or pl[0][3] != t:
                out.append(f"tracing {t} snaps elsewhere {pl[0]}")
    if lvl == "hard":
        shapes = [str((v.get("crosses") or {}).get(t, {}).get("shape", "")) for t in tr if t != "foreign"]
        if len(set(shapes)) != len(shapes):
            out.append(f"hard: the crosses' shapes {shapes} differ from tracing to tracing")
    return out


# ====================================================================== STUDY-06: the bookcase door (6.11)

def study06_move(v: dict, pos: list, side: list, hook: int, step: int) -> list | None:
    """A drag of `hook` by one socket: the hooks its links pull move too; nothing moves if one would leave the slot."""
    slots = int(v.get("slots", 3))
    links = [[HOOKS.index(str(a)), HOOKS.index(str(b))] for a, b in v.get("links") or []]
    moving = {hook}
    grow = True
    while grow:
        grow = False
        for a, b in links:
            if a in moving and b not in moving:
                moving.add(b)
                grow = True
    p = list(pos)
    for h in moving:
        p[h] += step
        if not (1 <= p[h] <= slots):
            return None
    return p


def study06_reachable(v: dict) -> int:
    """The fewest moves (drags and flips) from start to target; -1 — never."""
    start = (tuple(int(x) for x in v.get("start") or []),
             tuple(str(x) for x in v.get("start_side") or ["-"] * 3))
    goal = (tuple(int(x) for x in v.get("target") or []),
            tuple(str(x) for x in v.get("target_side") or ["-"] * 3))
    seen = {start: 0}
    dq = deque([start])
    while dq:
        s = dq.popleft()
        if s == goal:
            return seen[s]
        pos, side = s
        nxt = []
        for h in range(3):
            for st in (-1, 1):
                p = study06_move(v, list(pos), list(side), h, st)
                if p is not None:
                    nxt.append((tuple(p), side))
            if side[h] in ("L", "R"):
                sd = list(side)
                sd[h] = "R" if sd[h] == "L" else "L"
                nxt.append((pos, tuple(sd)))
        for t in nxt:
            if t not in seen:
                seen[t] = seen[s] + 1
                dq.append(t)
    return -1


def study06_faults(v: dict, lvl: str) -> list[str]:
    out = []
    slots = int(v.get("slots", 0))
    if slots != STUDY06_SLOTS[lvl]:
        out.append(f"slots {slots} (must be {STUDY06_SLOTS[lvl]})")
    st = [int(x) for x in v.get("start") or []]
    tg = [int(x) for x in v.get("target") or []]
    if len(st) != 3 or len(tg) != 3:
        return out + ["start / target: three hooks"]
    for i, (a, b) in enumerate(zip(st, tg)):
        if a == b:
            out.append(f"hook {HOOKS[i]}: start = target")
        if not (1 <= a <= slots and 1 <= b <= slots):
            out.append(f"hook {HOOKS[i]}: a socket outside 1…{slots}")
    sides = v.get("start_side"), v.get("target_side")
    if lvl == "easy":
        if any(sides):
            out.append("easy: no sides")
    else:
        if not all(sides) or any(len(s) != 3 or any(x not in ("L", "R") for x in s) for s in sides):
            out.append(f"start_side / target_side {sides}: three L / R")
        if (2 * slots) ** 3 < MIN_SPACE:
            out.append(f"space (2 · {slots})³ < {MIN_SPACE}")
    for dec in v.get("decoys") or []:
        for h, s in dict(dec).items():
            i = HOOKS.index(str(h))
            if int(s) == tg[i]:
                out.append(f"decoy {h}:{s} in the target socket")
            if not (1 <= int(s) <= slots):
                out.append(f"decoy {h}:{s} outside the slot")
    if study06_reachable(v) < 0:
        out.append("the target is not reached from the start through the links")
    return out


# ====================================================================== CEL-03: the rack handles (6.9)

def cel03_answer(scheme: list, turn: list | None) -> tuple[list, list]:
    n = len(scheme)
    pos = [scheme.index(k) + 1 for k in range(1, n + 1)]          # where number k is on the sketch (1-based)
    ans = [n + 1 - i for i in pos]
    rev = {"cw": "ccw", "ccw": "cw"}
    at = [rev[str(turn[i - 1])] for i in pos] if turn else []
    return ans, at


def cel03_faults(v: dict, lvl: str) -> list[str]:
    out = []
    s = [int(x) for x in v.get("scheme") or []]
    n = CEL03_N[lvl]
    if sorted(s) != list(range(1, n + 1)):
        return [f"scheme {s}: a permutation of 1…{n}"]
    turn = v.get("scheme_turn")
    if lvl == "easy" and turn:
        out.append("easy: no turns")
    if lvl != "easy" and (not turn or len(turn) != n):
        out.append(f"scheme_turn {turn}: one per bottle")
    ans, at = cel03_answer(s, turn if lvl != "easy" else None)
    if [int(x) for x in v.get("answer") or []] != ans:
        out.append(f"answer {v.get('answer')} ≠ the mirrored sketch {ans}")
    if lvl != "easy" and [str(x) for x in v.get("answer_turn") or []] != at:
        out.append(f"answer_turn {v.get('answer_turn')} ≠ {at}")
    plain = [s.index(k) + 1 for k in range(1, n + 1)]
    for name, trap in (("not mirrored", plain), ("numbers as places", s), ("N + 1 − scheme", [n + 1 - x for x in s])):
        if trap == ans:
            out.append(f"the trap «{name}» {trap} gives the answer")
    if lvl != "easy" and (math_space := perm(n, n) * 2 ** n) < MIN_SPACE:
        out.append(f"space {math_space} < {MIN_SPACE}")
    return out


# ====================================================================== the rest of 11.2

def cel02_faults(v: dict, lvl: str) -> list[str]:
    out = []
    t = [str(x) for x in v.get("targets") or []]
    if t != CEL02_TARGETS[lvl]:
        out.append(f"targets {t} ≠ {CEL02_TARGETS[lvl]}")
    spots = v.get("spots") or {}
    for x in t:
        if x not in spots:
            out.append(f"target {x}: no place on the close-up")
    m = spots.get("match") or {}
    if str(m.get("near", "")) == str(v.get("door_rack", "R2")) or str(m.get("near", "")) == "R2":
        out.append("the match lies at R2 — the traces would give the door away")
    if lvl != "easy" and not v.get("guess"):
        out.append("normal / hard: the pause for empty taps (decision 70a)")
    return out


def bil03_faults(v: dict, strings: dict) -> list[str]:
    out = []
    sl = v.get("slots") or {}
    if str(sl.get("s1")) != "CL-PHONE-NIGHT" or str(sl.get("s2")) != "CL-GATE-2310":
        out.append(f"slots {sl}: s1 — CL-PHONE-NIGHT, s2 — CL-GATE-2310 (6.10)")
    for bad in ("CL-TELEGRAM-PHONE", "CL-WATERGATE"):
        if bad in sl.values():
            out.append(f"{bad} fits a slot")
    keys = {"pz.bil03.s1": {"ru": r"служебн\w* лини", "en": r"works line"},
            "pz.bil03.s2": {"ru": r"ворот", "en": r"\bgate"}}
    for k, rx in keys.items():
        for lang, r in rx.items():
            t = str((strings.get(k) or {}).get(lang) or "")
            if not re.search(r, t, re.I):
                out.append(f"string {k}.{lang}: the key word «{r}» is gone — the slot is no longer unique (6.10)")
            if "{gap}" not in t:
                out.append(f"string {k}.{lang}: no {{gap}}")
    return out


def boil04_arrows(v: dict, lvl: str) -> list[int]:
    """The scrap each pencil arrow of the route lies on (6.7 v0.6, 14.3 E5): the sheet is the own scraps in two rows,
    the forks spread evenly along the trunk on the seam of the rows; L and S on the top scrap of the column, R on
    the bottom one. The same as Zone10Snaps.plans_arrows."""
    n = int(v.get("pieces", 6))
    cols = max(n // 2, 1)
    steps = [str(x) for x in v.get("route") or []]
    out = []
    for i, st in enumerate(steps):
        c = min(i * cols // max(len(steps), 1), cols - 1)
        out.append(c if st in ("L", "S") else cols + c)
    return out


def boil04_faults(v: dict, lvl: str, lib01: dict, raw: dict | None = None, pass02: dict | None = None) -> list[str]:
    out = []
    if raw is not None:
        if "route" in (raw.get("all") or {}):
            out.append("all.route: the route is per level (v0.6, decision 80)")
        if "route" not in (raw.get(lvl) or {}):
            out.append(f"{lvl}.route missing (v0.6)")
    route = [str(x) for x in v.get("route") or []]
    if len(route) != BOIL04_ROUTE[lvl]:
        out.append(f"route {route}: {len(route)} forks (must be {BOIL04_ROUTE[lvl]}, 6.7 v0.6)")
    if any(x not in ROUTE_STEPS for x in route):
        out.append(f"route {route}: only L / S / R")
    arrows = boil04_arrows(v, lvl)
    if arrows and max(arrows.count(k) for k in set(arrows)) > 2:
        out.append(f"route arrows on the scraps {arrows}: more than two on one scrap (14.3 E5)")
    if pass02 is not None and pass02.get("answer") is not None and [str(x) for x in pass02["answer"]] != route:
        out.append(f"route {route} ≠ PZ-PASS-02.{lvl}.answer {pass02['answer']} (14.3 E6)")
    p, f = BOIL04_PIECES[lvl]
    if int(v.get("pieces", 0)) != p or int(v.get("foreign", 0)) != f:
        out.append(f"pieces / foreign {v.get('pieces')} / {v.get('foreign')} (must be {p} / {f})")
    if lvl != "easy" and len(v.get("start_rot") or []) != p + f:
        out.append(f"start_rot: {len(v.get('start_rot') or [])} (must be {p + f})")
    if not lib01.get("section") or not (lib01.get("answer") or {}).get("number"):
        out.append("the stamp: PZ-LIB-01.section + answer.number missing in this set")
    if "stamp" in v:
        out.append("stamp is taken from PZ-LIB-01 — not duplicated here")
    return out


def stamp(lib01: dict) -> str:
    return f"{lib01.get('section', '')}.{(lib01.get('answer') or {}).get('number', '')}"


def felix_faults(vals: dict) -> list[str]:
    """11.2 п. 14 (10.4): the last bus before Julian saw Felix, the gate marks, the rain."""
    out = []
    bus = values(vals, "SNAP-BUS-SCHEDULE", "easy")
    tape = values(vals, "SNAP-GATE-TAPE", "easy")
    rain = values(vals, "PZ-GATE-02", "easy")
    seen = bus.get("felix_seen")
    to_gate = bus.get("to_gate") or []
    to_town = bus.get("to_town") or []
    marks = [str(m) for m in tape.get("marks_14") or []]
    if not seen or not to_gate or not to_town or len(marks) < 2:
        return [f"felix_seen {seen} / to_gate {to_gate} / to_town {to_town} / marks_14 {marks} missing"]
    last, fs = hm(to_gate[-1]), hm(seen)
    if not (last < fs and fs - last <= 10):
        out.append(f"last bus to the gate {to_gate[-1]} must be < felix_seen {seen} by ≤ 10 min")
    if last < hm("23:20"):
        out.append(f"last bus to the gate {to_gate[-1]} < 23:20 (zone 2)")
    if not hm(marks[1]) < last:
        out.append(f"gate_night {marks[1]} not before the last bus {to_gate[-1]}")
    for m in marks:
        t = hm(m)
        if hm("19:45") <= t <= hm(to_town[-1]) + 10:
            out.append(f"gate mark {m} in the window 19:45 … {to_town[-1]} + 10 min")
        if last <= t <= fs:
            out.append(f"gate mark {m} between the last bus {to_gate[-1]} and {seen}")
    if rain.get("rain_start") and hm(rain["rain_start"]) > fs:
        out.append(f"rain_start {rain['rain_start']} after felix_seen {seen} — he would come in dry")
    return out


def lunch_faults(d: dict) -> list[str]:
    out = []
    t = values(d["values"].get("test") or {}, "EV-Z10-LUNCH", "easy").get("clock")
    r = values(d["values"].get("release") or {}, "EV-Z10-LUNCH", "easy").get("clock", t)
    if not t:
        out.append("EV-Z10-LUNCH.all.clock missing")
    elif t != r:
        out.append(f"EV-Z10-LUNCH.clock test {t} ≠ release {r} (one plot hour)")
    tp = (d.get("slice10") or {}).get("text_params") or {}
    if tp.get("lunch_time") != "EV-Z10-LUNCH.all.clock":
        out.append(f"text_params.lunch_time {tp.get('lunch_time')} ≠ EV-Z10-LUNCH.all.clock")
    if tp.get("felix_back_time") != "SNAP-BUS-SCHEDULE.all.felix_seen":
        out.append(f"text_params.felix_back_time {tp.get('felix_back_time')} ≠ SNAP-BUS-SCHEDULE.all.felix_seen")
    return out


# ---------------------------------------------------------------- answers of the earlier zones (decision 73)

def _int_seqs(vals: dict) -> dict[str, list[int]]:
    """Every list of whole numbers under an `answer*` / `target` key of the puzzles before zone 10."""
    out = {}
    for pid, e in vals.items():
        if not str(pid).startswith("PZ-") or pid in ZONE10_PUZZLES:
            continue
        for lvl, sub in (e or {}).items():
            if not isinstance(sub, dict):
                continue
            for k, x in sub.items():
                if not (str(k).startswith("answer") or k == "target"):
                    continue
                if isinstance(x, list) and len(x) >= 3 and all(isinstance(i, int) and not isinstance(i, bool) for i in x):
                    out[f"{pid}.{lvl}.{k}"] = list(x)
    return out


def _shares_run(a: list, b: list, k: int = 3) -> list | None:
    for i in range(len(a) - k + 1):
        run = a[i:i + k]
        if any(b[j:j + k] == run for j in range(len(b) - k + 1)):
            return run
    return None


def codes_faults(vals: dict) -> list[str]:
    """11.2 п. 11: the CEL-03 answers, the STUDY-06 targets are not answers of zones 1–9 and share no run of 3."""
    out = []
    seqs = _int_seqs(vals)
    for pid, key in (("PZ-CEL-03", "answer"), ("PZ-STUDY-06", "target")):
        for lvl in LEVELS:
            a = [int(x) for x in values(vals, pid, lvl).get(key) or []]
            for k2, s2 in seqs.items():
                if k2.startswith("PZ-CEL-03"):
                    continue
                if a == s2:
                    out.append(f"{pid}.{lvl}.{key} {a} = {k2}")
                elif (run := _shares_run(a, s2)) is not None:
                    out.append(f"{pid}.{lvl}.{key} {a} shares {run} with {k2} {s2}")
    return out


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_10.yaml → d["slice10"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_10.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice10"] = raw.get("slice") or {}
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
        for sp in (d["slice10"].get("debug") or {}).get(key, []) or []:
            if sp.get("id") not in known:
                lst.append(sp)


def zone10_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice10") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zones 7–9): a new zone-10 viewpoint whose blockout panorama (programmer 2) is not rendered yet."""
    if not zone10_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice10") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def item_awaiting_render(d: dict, iid: str) -> bool:
    return iid in ((d.get("slice10") or {}).get("items_new") or []) and blockout_pending(d)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    s = d.get("slice10") or {}
    names = set(s.get("assets_new") or []) | set(s.get("anchors_new") or []) | set(s.get("sprites_new") or [])
    return asset in names and blockout_pending(d)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    return (zone10_vp(d, vid) or zone10_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    ids = {str(l.get("id")) for l in (d.get("slice10") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


def hotspot_awaiting_render(d: dict, hs: dict) -> bool:
    """A zone-10 hotspot on an old viewpoint whose close-up / layer comes with the blockout (HS-KIT-PANTRY flour)."""
    return blockout_pending(d) and (zone10_vp(d, str(hs.get("vp", "")))
                                    or str(hs.get("id", "")) in ((d.get("slice10") or {}).get("hotspots_old") or []))


# ====================================================================== data_build: checks (spec 11.2)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE10_PUZZLES if k != "PZ-CEL-03"):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def check_values(d, rep) -> None:
    strings = d.get("strings") or {}
    for prof, vals in _profiles(d):
        w = f"values/{prof}.yaml"
        for f in felix_faults(vals):
            rep.err(f"{w}: {f} (spec 11.2 п. 14)")
        for f in codes_faults(vals):
            # spec 10.3 says «not found» — the solver finds it: the values are the level designer's (question, report)
            rep.warn(f"{w}: {f} (spec 11.2 п. 11, decision 73 — question to the level designer)")
        for f in bil03_faults(values(vals, "PZ-BIL-03", "easy"), strings):
            rep.err(f"{w} PZ-BIL-03: {f} (spec 11.2 п. 9)")
        lib01 = values(vals, "PZ-LIB-01", "easy")
        for lvl in LEVELS:
            for f in cel02_faults(values(vals, "PZ-CEL-02", lvl), lvl):
                rep.err(f"{w} PZ-CEL-02.{lvl}: {f} (spec 11.2 п. 2)")
            for f in cel04_faults(values(vals, "PZ-CEL-04", lvl), lvl):
                rep.err(f"{w} PZ-CEL-04.{lvl}: {f} (spec 11.2 п. 3)")
            for f in boil01_faults(values(vals, "PZ-BOIL-01", lvl), lvl):
                rep.err(f"{w} PZ-BOIL-01.{lvl}: {f} (spec 11.2 п. 4)")
            b3 = values(vals, "PZ-BOIL-03", lvl)
            for f in boil02_faults(values(vals, "PZ-BOIL-02", lvl), lvl, b3.get("outlets") or {}):
                rep.err(f"{w} PZ-BOIL-02.{lvl}: {f} (spec 11.2 п. 5)")
            for f in boil03_faults(b3, lvl):
                rep.err(f"{w} PZ-BOIL-03.{lvl}: {f} (spec 11.2 п. 6)")
            for f in study06_faults(values(vals, "PZ-STUDY-06", lvl), lvl):
                rep.err(f"{w} PZ-STUDY-06.{lvl}: {f} (spec 11.2 п. 7)")
            for f in cel03_faults(values(vals, "PZ-CEL-03", lvl), lvl):
                rep.err(f"{w} PZ-CEL-03.{lvl}: {f} (spec 11.2 п. 8)")
            p02 = values(vals, "PZ-PASS-02", lvl) if "PZ-PASS-02" in vals else None
            for f in boil04_faults(values(vals, "PZ-BOIL-04", lvl), lvl, lib01, vals.get("PZ-BOIL-04") or {}, p02):
                rep.err(f"{w} PZ-BOIL-04.{lvl}: {f} (spec 11.2 п. 10)")


ZONE10_RULES = {"ru": [r"Хальд\w*", r"инспектор\w*", r"полици\w*", r"Гримм\w*", r"будьте\s+осторожн\w*",
                       r"случит\w*", r"не\s+ходите", r"виноват\w*", r"преступник\w*", r"Элиз\w*"],
                "en": [r"\bHald\b", r"\binspector\b", r"\bpolice\b", r"\bGrimm\b", r"be\s+careful", r"will\s+happen",
                       r"don'?t\s+go", r"\bguilty\b", r"\bcriminal\b", r"\bEliz\w*"]}
# «Феликс» only where it is a fact (texts 0, 14): Martha's and Julian's lines, the 23:30 card, the person's fact
FELIX_OK = ("DLG-MARTHA-Z10", "DLG-JUL10", "card.cl_felix_2330", "fact.felix.back")
DIGITS_OK = ("doc.kitchen.laundry", "nb.casepage.zone10", "nb.casepage.zone10.hard", "UI-END10-", "slice.10.title")


def _zone10_fields() -> list[tuple[str, str, str]]:
    out = []
    lp = GAME / "data" / "lines" / "lines_zone10.yaml"
    sp = GAME / "data" / "ui" / "strings_zone10.yaml"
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
    """Texts 14 (the forbidden words), 11.2 п. 12, 14, 15: numbers only by substitution — no hour in figures."""
    for ident, lang, t in _zone10_fields():
        for rx in ZONE10_RULES[lang]:
            if re.search(rx, t, re.IGNORECASE | re.UNICODE):
                rep.err(f"zone 10 text {ident}.{lang}: «{rx}» (slice-10-texts 14)")
        if re.search(r"Феликс|Felix", t) and not ident.startswith(FELIX_OK):
            rep.err(f"zone 10 text {ident}.{lang}: Felix named outside the facts (slice-10-texts 0, 14)")
        if re.search(r"\d{1,2}[:.]\d{2}", t):
            rep.err(f"zone 10 text {ident}.{lang}: an hour in figures — {{felix_back_time}} / {{lunch_time}} "
                    f"(spec 11.2 п. 14, 15)")
        if re.search(r"\d", re.sub(r"\{[a-z_]+\}", "", t)) and not ident.startswith(DIGITS_OK):
            rep.err(f"zone 10 text {ident}.{lang}: a number in the text — values (spec 11.2 п. 12)")
    st = d.get("strings") or {}
    lines = d.get("lines") or {}
    need = {"DLG-JUL10-023": "{felix_back_time}", "DLG-MARTHA-Z10-010": "{lunch_time}"}
    for lid, par in need.items():
        e = lines.get(lid) or {}
        for lang in ("ru", "en"):
            t = str(e.get(f"template_{lang}") or e.get(f"text_{lang}") or "")
            if par not in t:
                rep.err(f"line {lid}.{lang}: {par} (spec 11.2 п. 14, 15)")
    for k in ("card.cl_felix_2330", "fact.felix.back"):
        for lang in ("ru", "en"):
            if "{felix_back_time}" not in str((st.get(k) or {}).get(lang) or ""):
                rep.err(f"string {k}.{lang}: {{felix_back_time}} (spec 10.4)")
    for k in ("card.cl_steam_route",):
        for lang in ("ru", "en"):
            t = str((st.get(k) or {}).get(lang) or "")
            for p in ("{route_valve}", "{route_tower}"):
                if p not in t:
                    rep.err(f"string {k}.{lang}: {p} from values (spec 8.1)")


def _cond(c, flags: set) -> bool:
    """A small evaluator of the world's conditions (GameState.cond_ok) for the day check (11.2 п. 13)."""
    if c is None:
        return True
    if isinstance(c, str):
        return c in flags
    if isinstance(c, list):
        return all(_cond(x, flags) for x in c)
    if isinstance(c, dict):
        if "flag" in c:
            return str(c["flag"]) in flags
        if "not_flag" in c:
            return str(c["not_flag"]) not in flags
        if "not" in c:
            return not _cond(c["not"], flags)
        if "all" in c:
            return all(_cond(x, flags) for x in c["all"])
        if "any" in c:
            return any(_cond(x, flags) for x in c["any"])
    return False


DAY3 = {"ev.EV-ZONE8-ENTER", "ev.EV-ZONE8-END", "ev.EV-ZONE9-ENTER", "ev.EV-LANTERN", "ev.EV-VER-CONF",
        "ev.EV-NIGHT2-CALL", "ev.EV-NIGHT2", "ev.EV-ZONE9-END", "ev.EV-ZONE10-ENTER", "gate.GT-P25", "gate.GT-P30",
        "gate.GT-P19", "gate.GT-P26", "gate.GT-P28"}


def check_day(d, rep) -> None:
    """11.2 п. 13: no eve_* layer, no 23:00 clock, the shutters open, the street, the attic and the shed open."""
    for pid, p in (d.get("patches") or {}).items():
        if (str(pid).startswith("eve_") or pid in ("clock_22", "clock_23", "terrace_shutters")) \
                and _cond(p.get("when"), DAY3):
            rep.err(f"patch {pid}: on in the morning of zone 10 (spec 11.2 п. 13, 4.4)")
    day_open = {("VP-HALL-1", "VP-ALLEY-1"), ("VP-GAL-1", "VP-ARCH-1")}
    for vid, vp in (d.get("viewpoints") or {}).items():
        for ex in vp.get("exits") or []:
            key = (vid, str(ex.get("to")))
            cl = (ex.get("closed") or {}).get("when")
            if key in day_open and cl is not None and _cond(cl, DAY3):
                rep.err(f"viewpoint {vid} → {ex.get('to')}: closed in the morning of zone 10 (spec 4.3, 11.2 п. 13)")
    hs = (d.get("hotspots") or {}).get("HS-STUDY-TERRACE") or {}
    for s in (hs.get("action") or {}).get("states") or []:
        if s.get("line") == "DLG-STUDY-Z8-TERRACE" and _cond(s.get("when"), DAY3):
            rep.err("HS-STUDY-TERRACE: the shutters closed in the morning of zone 10 (spec 4.4)")


P_HINTS = {"PZ-CEL-02": ["HINT-NAV-CEL02-P1"], "PZ-CEL-04": ["HINT-NAV-CEL04-P1"], "PZ-BOIL-03": ["HINT-NAV-BOIL03-P1"],
           "PZ-BOIL-02": ["HINT-NAV-BOIL02-P1"], "PZ-BOIL-01": ["HINT-NAV-BOIL01-P1"], "PZ-CEL-01": ["HINT-NAV-CEL01-P1"],
           "PZ-BIL-03": ["HINT-NAV-BIL03-P1"], "PZ-STUDY-06": ["HINT-NAV-STUDY06-P1"], "PZ-CEL-03": [],
           "PZ-CEL-05": [], "PZ-BOIL-04": []}
GOALS = ("G-42", "G-43", "G-44", "G-45", "G-46")


def check_flow(d, rep) -> None:
    nodes = {n["id"]: n for n in d.get("progression", {}).get("nodes", []) or []}
    for nid, n in nodes.items():
        if n.get("zone") != 10:
            continue
        if n.get("kind") == "puzzle" and n.get("screen") not in ZONE10_SCREENS:
            rep.err(f"{nid}: zone-10 screen '{n.get('screen')}' is not built (Zone10PuzzleScreen)")
        if "IT-BLUEPRINT-FRAG" in yaml.safe_dump(n.get("requires") or {}):
            rep.err(f"{nid}: needs IT-BLUEPRINT-FRAG — stolen in «Ночь 2» (spec 11.2 п. 1)")
    for pz, want in P_HINTS.items():
        got = list(((nodes.get(pz) or {}).get("nav") or {}).get("precise") or [])
        if got != want:
            rep.err(f"{pz}: precise hints {got} ≠ spec 8.3 {want} (spec 11.2 п. 17)")
        for h in got:
            if h not in (d.get("lines") or {}):
                rep.err(f"{pz}: hint {h} not in the texts (spec 11.2 p. 17)")
    goals = d.get("goals") or {}
    for gid in GOALS:
        g = goals.get(gid)
        if g is None:
            rep.err(f"goal {gid} missing (spec 11.1, 11.2 п. 16)")
            continue
        key = str(g.get("text", ""))
        if key not in (d.get("strings") or {}):
            rep.err(f"goal {gid}: text {key} missing (spec 11.2 п. 16)")
        hint = f"HINT-NAV-{gid.replace('-', '')}-A1"
        if hint not in (d.get("lines") or {}):
            # texts v0.1 have HINT-NAV-G42/G45/G46-A1 only; G-43 / G-44 lead by the hints of CEL-04 / BOIL-03
            rep.warn(f"goal {gid}: {hint} not in slice-10-texts (spec 11.2 п. 16 — question to the writer)")
    s10 = d.get("slice10") or {}
    for vid in s10.get("viewpoints_new") or []:
        if vid not in d.get("viewpoints", {}):
            rep.err(f"slice_10 viewpoints_new: {vid} is not in viewpoints.yaml")
    lunch = nodes.get("EV-Z10-LUNCH") or {}
    req = lunch.get("requires") or {}
    if set(req.get("all_of") or []) != {"PZ-BOIL-01", "PZ-CEL-02"} or \
            sorted(map(str, itertools.chain.from_iterable(req.get("any_of") or []))) != ["GT-P32", "GT-P33"]:
        rep.err(f"EV-Z10-LUNCH: requires BOIL-01, CEL-02 and GT-P33 / GT-P32 (spec 11.2 п. 1), now {req}")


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


BRANCH_SKIP = {"cellar": {"PZ-BIL-03", "PZ-STUDY-06"}, "study": {"PZ-CEL-01", "PZ-CEL-03"}}


def graph_walk(d: dict, branch: str) -> list:
    """11.2 п. 1: the zone from its entry to EV-ZONE10-END by one branch of Ф-V-1 — "cellar" (CEL-01, CEL-03) or
    "study" (BIL-03, STUDY-06); BOIL-04 (Ф-V-2) is left."""
    nodes = d.get("progression", {}).get("nodes", []) or []
    done = {"CL-GATE-2310", "SNAP-DOLL-CELLAR"}
    for n in nodes:
        if int(n.get("zone", 0) or 0) >= 10:
            continue
        done.add(str(n.get("id")))
        done.update(str(u) for u in n.get("unlocks") or [])
    pool = [n for n in nodes if int(n.get("zone", 0) or 0) == 10 and n["id"] not in BRANCH_SKIP[branch]
            and n["id"] != "PZ-BOIL-04"]
    order: list = []
    progress = True
    while progress:
        progress = False
        if "IT-CELLAR-KEY" in done and "GT-P24" not in done:       # the cellar key at the door (auto)
            done |= {"GT-P24", "IT-FLOUR"}                          # the pantry is open since the morning scene
            order.append("GT-P24")
            progress = True
        for n in pool:
            nid = n["id"]
            if nid in done or not _req_ok(n.get("requires") or {}, done):
                continue
            done.add(nid)
            done.update(str(u) for u in n.get("unlocks") or [])
            order.append(nid)
            progress = True
    return order


def check_graph(d, rep) -> None:
    mand = [n["id"] for n in d.get("progression", {}).get("nodes", []) or []
            if int(n.get("zone", 0) or 0) == 10 and n.get("mandatory") is True]
    goals = d.get("goals") or {}
    for branch in ("cellar", "study"):
        order = graph_walk(d, branch)
        if "EV-ZONE10-END" not in order:
            rep.err(f"zone 10 graph ({branch}): stuck after {order} (spec 11.2 п. 1)")
            continue
        miss = [m for m in mand if m not in order]
        if miss:
            rep.err(f"zone 10 graph ({branch}): mandatory {miss} not reached")
        lunch = order.index("EV-Z10-LUNCH") if "EV-Z10-LUNCH" in order else -1
        for pz in ("PZ-BOIL-01", "PZ-CEL-02"):
            if pz not in order[:lunch]:
                rep.err(f"zone 10 graph ({branch}): lunch before {pz} (spec 7.3)")
        done = set(order) | {"EV-ZONE10-ENTER"}
        for n in d.get("progression", {}).get("nodes", []) or []:
            if n.get("id") in done:
                done.update(str(u) for u in n.get("unlocks") or [])
        for gid in GOALS:
            g = goals.get(gid) or {}
            alts = [g.get("closes_on", "")] + list(g.get("closes_on_any") or [])     # G-45: П33 or П32
            groups = [re.findall(r"[A-Z]{2}-[A-Z0-9-]+", str(c)) for c in alts]
            groups = [ids for ids in groups if ids]
            if groups and not any(all(i in done for i in ids) for ids in groups):
                rep.err(f"goal {gid}: not closed in the {branch} branch ({alts}) (spec 11.2 п. 16)")


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE10_PUZZLES if k != "PZ-CEL-03"):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {})
                                            for k in ZONE10_PUZZLES if k != "PZ-CEL-03"):
        rep.err("values/release.yaml: no zone 10 values (spec 10.2)")
    check_values(d, rep)
    for f in lunch_faults(d):
        rep.err(f"{f} (spec 11.2 п. 15)")
    check_texts(d, rep)
    check_day(d, rep)
    check_flow(d, rep)
    check_graph(d, rep)
    s10 = d.get("slice10") or {}
    if check_line:
        en = s10.get("enter") or {}
        for ln in (en.get("lines") or []):
            check_line(d, rep, ln, "slice_10.enter")
        for key in ("morning", "lunch", "end"):
            sec = s10.get(key) or {}
            for ln in (sec.get("lines") or []) + (sec.get("then") or []):
                check_line(d, rep, ln, f"slice_10.{key}")
        for x in s10.get("threshold") or []:
            check_line(d, rep, x.get("line"), "slice_10.threshold")
        for vp, lns in (s10.get("first_enter") or {}).items():
            for ln in lns or []:
                check_line(d, rep, ln, f"slice_10.first_enter.{vp}")
        for pz, lns in (s10.get("solved_lines") or {}).items():
            for ln in lns or []:
                check_line(d, rep, ln, f"slice_10.solved_lines.{pz}")
    return {}


# ====================================================================== report / generator

SEEDS = {("test", "easy"): 10401, ("test", "normal"): 10501, ("test", "hard"): 10601,
         ("release", "easy"): 20401, ("release", "normal"): 20503, ("release", "hard"): 20601}


def _vals(data_dir: Path, prof: str) -> dict:
    test = yaml.safe_load((data_dir / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    vals = dict(test)
    if prof == "release":
        vals.update(yaml.safe_load((data_dir / "values" / "release.yaml").read_text(encoding="utf-8")) or {})
    return vals


def gen_pipes(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = _vals(data_dir, prof)
        print(f"# {prof}")
        for lvl in LEVELS:
            o = values(vals, "PZ-BOIL-03", lvl).get("outlets") or {}
            v = boil02_generate(SEEDS[(prof, lvl)], lvl, o)
            print(f"  {lvl}:   # seed {v['seed']} (try {v['attempt']})")
            print(f"    inlet: {v['inlet']}")
            print(f"    ports: {{ {', '.join(f'{k!r}: [{p[0]}, {p[1]}, {p[2]}]' for k, p in v['ports'].items())} }}")
            print("    rows:")
            for r in v["rows"]:
                print(f"      - \"{r}\"")
            print(f"    answer: {{ {', '.join(f'{k!r}: {r}' for k, r in v['answer'].items())} }}")
    return 0


def report(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = _vals(data_dir, prof)
        print(f"== {prof}  felix_back_time: {felix_faults(vals) or 'ok'}; codes: {codes_faults(vals) or 'ok'}")
        for lvl in LEVELS:
            c4 = values(vals, "PZ-CEL-04", lvl)
            b1 = values(vals, "PZ-BOIL-01", lvl)
            b3 = values(vals, "PZ-BOIL-03", lvl)
            b2 = values(vals, "PZ-BOIL-02", lvl)
            s6 = values(vals, "PZ-STUDY-06", lvl)
            c3 = values(vals, "PZ-CEL-03", lvl)
            print(f"  {lvl}: CEL-04 {len(cel04_shortest(c4))} {cel04_shortest(c4)} limit {c4.get('limit')}; "
                  f"BOIL-01 {boil01_solutions(b1)} space {boil01_space(b1)}; "
                  f"BOIL-02 {len(boil02_solutions(b2, b3.get('outlets') or {}, 5))} network(s); "
                  f"BOIL-03 {[(t, len(boil03_placements(b3, lvl, t))) for t in b3.get('tracings') or []]}; "
                  f"STUDY-06 {study06_reachable(s6)} moves; CEL-03 {cel03_answer([int(x) for x in c3.get('scheme') or []], c3.get('scheme_turn') if lvl != 'easy' else None)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--gen-pipes", action="store_true")
    args = ap.parse_args()
    if args.gen_pipes:
        return gen_pipes(GAME / "data")
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
