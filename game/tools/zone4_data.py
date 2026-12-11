#!/usr/bin/env python3
"""Zone 4 «Вечер дня 1: доктор, оранжерея, сад» (docs/levels/slice-04-spec.md v0.3): loading, solvers, checks.

data_build.py calls extend_load() (slices/slice_04.yaml) and check() — spec 11.2 items 1–12. The solvers are plain
functions (tools/test_zone4_solvers.py calls them on the values of both profiles):

  doc01_count(v)                    → {expected, shortfall, rows}   (received − Σ given (ml × drops_per_ml, struck not
                                       counted) − vial_reading; the dose rows equal to the shortfall)
  doc02_splits(v)                   → every left / right split of the weights: left·arms[0] = right·arms[1],
                                       left + right = dose_g (3 states per weight: left, right, box)
  gal02_matches(v)                  → the doctor's weights equal to the cuckoo weight
  cons03_due(v)                     → the plants watered today (rules, last ticks; easy — the dots)
  cons03_answer(v) / cons03_solutions(v)  → the valves to open / every valve set without a leak that waters today's
  cons03_ticks(v)                   → the chart's ticks up to the 14th (they must agree with the rules)
  maze01_routes(v, lvl)             → every simple route gate → centre whose branch signs read the sequence
  maze01_simple_paths(v)            → the number of simple routes gate → centre (the search space)
  cons02_edges_unique(v)            → the torn edges match only their own neighbour (rotations, flips)

Generation (run once by hand, the values are then fixed in values/*.yaml — spec 10.1 «генерация»):
  python3 game/tools/zone4_data.py --gen maze --seed 41 --profile test
  python3 game/tools/zone4_data.py --gen cons02 --seed 42
  python3 game/tools/zone4_data.py --report      # solver results for both profiles
"""
from __future__ import annotations

import argparse
import itertools
import json
import random
import sys
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
SIGNS = ("owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave")      # numbers 1–8 (zone 3 CL-SIGNS-*)
ZONE4_SCREENS = ("door_oil", "torn_notes", "dose_journal", "balance_lock", "cuckoo", "valves", "maze_plan", "board",
                 "scales")
ZONE4_PUZZLES = ("PZ-CONS-01", "PZ-CONS-02", "PZ-DOC-01", "PZ-DOC-02", "PZ-GAL-02", "PZ-CONS-03", "PZ-MAZE-01",
                 "PZ-CASE-02")
# the night chronicle times (spec 8.2 «Хроника ночи», zones 1–3 notebook.yaml chronicle): the cuckoo hands must not
#   stand on any of them (spec 11.2 п. 5)
CHRONICLE_EXTRA = ("22:00", "22:15", "23:00")


def _load(data_dir: Path, rel: str):
    p = data_dir / rel
    if not p.exists():
        return None
    with p.open(encoding="utf-8") as fh:
        return yaml.safe_load(fh)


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


# ====================================================================== solvers

def doc01_given(v: dict) -> float:
    """Drops given by the journal: struck rows are not counted, ml rows × drops_per_ml (spec 6.3)."""
    per_ml = float(v.get("drops_per_ml", 20))
    total = 0.0
    for e in v.get("entries", []) or []:
        if e.get("struck"):
            continue
        if e.get("ml") is not None:
            total += float(e["ml"]) * per_ml
        else:
            total += float(e.get("drops", 0))
    return total


def doc01_count(v: dict) -> dict:
    expected = float(v["received"]) - doc01_given(v)
    shortfall = expected - float(v["vial_reading"])
    rows = [k for k, x in (v.get("dose_table") or {}).items() if float(x) == shortfall]
    return {"expected": expected, "shortfall": shortfall, "rows": rows}


def doc02_splits(v: dict) -> list[tuple[tuple, tuple]]:
    """Every way to put the weights on the pans (each: left, right or the box) so that the beam is level and the pans
    hold the dose: left·arms[0] = right·arms[1] (the long arm carries the light side), left + right = dose_g."""
    ws = list(v["weights"])
    arms = v.get("arms", [3, 1])
    dose = v["recipe_sleep"]["dose_g"]
    out = []
    for states in itertools.product((0, 1, 2), repeat=len(ws)):
        left = tuple(w for w, s in zip(ws, states) if s == 1)
        right = tuple(w for w, s in zip(ws, states) if s == 2)
        sl, sr = sum(left), sum(right)
        if sl and sr and sl * arms[0] == sr * arms[1] and sl + sr == dose:
            out.append((tuple(sorted(left)), tuple(sorted(right))))
    return sorted(set(out))


def doc02_space(v: dict) -> int:
    return 3 ** len(v["weights"])


def gal02_matches(v: dict) -> list:
    return [w for w in v.get("doctor_set", []) if w == v.get("cuckoo_weight")]


def _rule_due(rule: dict, day: int, last_tick: int | None) -> bool:
    kind = rule.get("kind")
    if kind == "even":
        return day % 2 == 0
    if kind == "odd":
        return day % 2 == 1
    if kind == "days":
        return day in (rule.get("days") or [])
    if kind == "multiple":
        return day % int(rule["k"]) == 0
    if kind == "every_other":
        return last_tick is not None and (day - last_tick) % 2 == 0 and day > last_tick
    if kind == "every_k":
        return last_tick is not None and (day - last_tick) % int(rule["k"]) == 0 and day > last_tick
    raise ValueError(f"rule {rule}")


def cons03_ticks(v: dict) -> dict:
    """The chart's ticks up to the day before today: date rules tick their days; «every k days from the last tick»
    ticks back from the last tick."""
    today = int(v.get("today", 15))
    last = {int(k): int(x) for k, x in (v.get("last_ticks") or {}).items()}
    out = {}
    for p, rule in (v.get("rules") or {}).items():
        p = int(p)
        kind = rule.get("kind")
        if kind in ("every_other", "every_k"):
            k = 2 if kind == "every_other" else int(rule["k"])
            lt = last.get(p)
            out[p] = sorted(d for d in range(1, today) if lt is not None and d <= lt and (lt - d) % k == 0)
        else:
            out[p] = [d for d in range(1, today) if _rule_due(rule, d, None)]
    return out


def cons03_due(v: dict) -> list[int]:
    if v.get("dots"):                         # easy: the 15th column is already dotted
        return sorted(int(x) for x in v["dots"])
    today = int(v.get("today", 15))
    last = {int(k): int(x) for k, x in (v.get("last_ticks") or {}).items()}
    return sorted(int(p) for p, r in (v.get("rules") or {}).items() if _rule_due(r, today, last.get(int(p))))


def cons03_answer(v: dict) -> list[str]:
    due = cons03_due(v)
    branches = v.get("branches") or {"A": [1, 2, 3], "B": [4, 5, 6], "C": [7, 8, 9]}
    open_b = [b for b, ps in branches.items() if any(p in due for p in ps)]
    return sorted(open_b) + [str(p) for p in due]


def cons03_valves(v: dict) -> list[str]:
    branches = v.get("branches") or {"A": [1, 2, 3], "B": [4, 5, 6], "C": [7, 8, 9]}
    plants = v.get("valve_plants") or [p for ps in branches.values() for p in ps]
    return sorted(branches) + [str(p) for p in plants]


def cons03_solutions(v: dict) -> list[tuple]:
    """Every valve set the pump accepts: water reaches every plant due today and no valve is open that does not lie on
    a path to a due plant («Лишний вентиль — течь»)."""
    due = set(cons03_due(v))
    branches = v.get("branches") or {"A": [1, 2, 3], "B": [4, 5, 6], "C": [7, 8, 9]}
    valves = cons03_valves(v)
    out = []
    for states in itertools.product((False, True), repeat=len(valves)):
        on = {x for x, s in zip(valves, states) if s}
        watered = {p for b, ps in branches.items() if b in on for p in ps if str(p) in on}
        if watered != due:
            continue
        useful = {b for b, ps in branches.items() if any(p in due for p in ps)} | {str(p) for p in due}
        if on - useful:
            continue
        out.append(tuple(sorted(on)))
    return out


# ---------------------------------------------------------------------- MAZE-01

def _maze_adj(g: dict) -> dict:
    adj: dict = {}
    for e in g["edges"]:
        a, b = e["a"], e["b"]
        adj.setdefault(a, []).append((b, e.get("sa"), bool(e.get("ia")), e))
        adj.setdefault(b, []).append((a, e.get("sb"), bool(e.get("ib")), e))
    return adj


def maze01_routes(v: dict, limit: int = 10) -> list[list[str]]:
    """Routes gate → centre (simple) whose branch signs (the post at the start of every branch taken) read `sequence`
    in order; an inverted sign is a dead end by the hard legend (it never counts)."""
    g = v["graph"]
    seq = list(v["sequence"])
    adj = _maze_adj(g)
    out: list[list[str]] = []

    def go(node, k, path):
        if len(out) >= limit:
            return
        for nxt, sign, inv, _e in adj.get(node, []):
            if nxt in path or sign != seq[k] or inv:
                continue
            if nxt == "C":
                if k == len(seq) - 1:
                    out.append(path + [nxt])
                continue
            if k + 1 < len(seq):
                go(nxt, k + 1, path + [nxt])

    go("G", 0, ["G"])
    return out


def maze01_simple_paths(v: dict, cap: int = 100000) -> int:
    adj = _maze_adj(v["graph"])
    n = 0

    def go(node, seen):
        nonlocal n
        if n >= cap:
            return
        for nxt, _s, _i, _e in adj.get(node, []):
            if nxt in seen:
                continue
            if nxt == "C":
                n += 1
                continue
            go(nxt, seen | {nxt})

    go("G", {"G"})
    return n


def maze01_plan_faults(g: dict, cap: int = 20000) -> list[str]:
    """spec 6.7 / 11.2 п. 7 (v0.4): no dead ends on the plan — every fork has ≥ 2 ways on (degree ≥ 3), the gate ≥ 2,
    and every fork lies on some simple route gate → centre (no line that only runs into a hedge)."""
    adj = _maze_adj(g)
    faults = []
    for n in g["nodes"]:
        deg = len(adj.get(n, []))
        if n == "G" and deg < 2:
            faults.append(f"gate has {deg} way(s)")
        elif n not in ("G", "C") and deg < 3:
            faults.append(f"fork {n} has {deg - 1} way(s) on")
    seen_on: set = set()
    count = 0

    def go(node, path):
        nonlocal count
        if count >= cap:
            return
        for nxt, _s, _i, _e in adj.get(node, []):
            if nxt in path:
                continue
            if nxt == "C":
                count += 1
                seen_on.update(path)
                continue
            go(nxt, path + [nxt])

    go("G", ["G"])
    for n in g["nodes"]:
        if n not in ("C",) and n not in seen_on:
            faults.append(f"{n} is on no route to the centre")
    return faults


def maze01_route_signs(v: dict, route: list[str]) -> list[str]:
    adj = _maze_adj(v["graph"])
    out = []
    for a, b in zip(route, route[1:]):
        s = next((sg for nxt, sg, _i, _e in adj.get(a, []) if nxt == b), None)
        out.append(s)
    return out


def gen_maze(seed: int, cols: int, rows: int, forks: int, seq: list, inverted: int = 0, min_paths: int = 0,
             max_paths: int | None = None, tries: int = 4000, diag: float = 0.0, orth: float = 0.85,
             centre_links: tuple = (1, 2)) -> dict:
    """A plan of hedge forks on a grid (G — the gate, the bottom middle; C — the centre above the top row): a
    self-avoiding route G → … → C of len(seq) branches carries the sequence; every other branch gets a sign of 1–7
    (no Wave) that differs from the other branches of its fork; on hard `inverted` forks of the route get a second
    branch with the right sign upside down. Kept only if the route is the one reading of the sequence and the number
    of simple routes is ≥ min_paths."""
    rnd = random.Random(seed)
    use = [s for s in SIGNS if s != "wave"]
    for _t in range(tries):
        cells = [(x, y) for y in range(rows) for x in range(cols)]
        gx = cols // 2
        gate = (gx, rows - 1)
        drop = rnd.sample([c for c in cells if c != gate and c[1] != 0], len(cells) - forks) if len(cells) > forks else []
        cells = [c for c in cells if c not in drop]
        names = {c: ("G" if c == gate else f"F{i}") for i, c in enumerate(cells)}
        # the route: a self-avoiding walk of len(seq) − 1 cells after G, ending in the top row
        need = len(seq) - 1

        def walk(path):
            if len(path) == need + 1:
                return path if path[-1][1] == 0 else None
            x, y = path[-1]
            nb = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            rnd.shuffle(nb)
            for c in nb:
                if c in cells and c not in path:
                    r = walk(path + [c])
                    if r:
                        return r
            return None

        route = walk([gate])
        if not route:
            continue
        edges = []
        have = set()

        def add(a, b, sa=None, sb=None):
            k = tuple(sorted((a, b)))
            if k in have:
                return
            have.add(k)
            edges.append({"a": a, "b": b, "sa": sa, "sb": sb})

        for i in range(len(route) - 1):
            add(names[route[i]], names[route[i + 1]])
        add(names[route[-1]], "C")
        # the rest of the grid: most neighbour links; the centre opens to 1–2 more top cells
        for c in cells:
            x, y = c
            # orthogonal links and one diagonal per cell (all the same way — the plan stays without crossings)
            for d, pr in (((1, 0), orth), ((0, 1), orth), ((1, 1), diag)):
                n2 = (x + d[0], y + d[1])
                if n2 in cells and rnd.random() < pr:
                    add(names[c], names[n2])
        tops = [c for c in cells if c[1] == 0 and c != route[-1]]
        for c in rnd.sample(tops, min(len(tops), rnd.choice(centre_links))):
            add(names[c], "C")
        # signs: the route first, then every other branch end, unique per fork
        used: dict = {}
        for i in range(len(route)):
            a = names[route[i]]
            b = names[route[i + 1]] if i + 1 < len(route) else "C"
            e = next(e for e in edges if {e["a"], e["b"]} == {a, b})
            if e["a"] == a:
                e["sa"] = seq[i]
            else:
                e["sb"] = seq[i]
            used.setdefault(a, set()).add(seq[i])
        for e in edges:
            for end, sk in (("a", "sa"), ("b", "sb")):
                node = e[end]
                if node == "C" or e[sk] is not None:
                    continue
                free = [s for s in use if s not in used.get(node, set())]
                if not free:
                    break
                s = rnd.choice(free)
                e[sk] = s
                used.setdefault(node, set()).add(s)
        if any((e["a"] != "C" and e["sa"] is None) or (e["b"] != "C" and e["sb"] is None) for e in edges):
            continue
        # hard: a second branch with the right sign, upside down, at `inverted` forks of the route
        ok = True
        inv_left = inverted
        if inverted:
            for i in rnd.sample(range(1, len(route) - 1), len(route) - 2):
                if inv_left == 0:
                    break
                a = names[route[i]]
                for e in edges:
                    if a not in (e["a"], e["b"]) or "C" in (e["a"], e["b"]):
                        continue
                    sk, ik = ("sa", "ia") if e["a"] == a else ("sb", "ib")
                    if e[sk] == seq[i] or e.get(ik):
                        continue
                    other = e["b"] if e["a"] == a else e["a"]
                    if other in (names[route[i + 1]], names[route[i - 1]]):
                        continue
                    e[sk] = seq[i]
                    e[ik] = True
                    inv_left -= 1
                    break
            ok = inv_left == 0
        if not ok:
            continue
        pos = {names[c]: [c[0], c[1] + 1] for c in cells}
        pos["C"] = [gx, 0]
        g = {"nodes": pos, "edges": [{k: x for k, x in e.items() if x is not None and x is not False} for e in edges]}
        v = {"graph": g, "sequence": seq}
        routes = maze01_routes(v)
        if len(routes) != 1:
            continue
        # the easy check goes fork by fork: a wrong turn is shown at once — the route must not reach a fork where the
        # next sign is missing because of the walk so far (always true for a unique route)
        if maze01_plan_faults(g):
            continue
        np_ = maze01_simple_paths(v)
        if np_ < min_paths or (max_paths is not None and np_ > max_paths):
            continue
        return g
    raise RuntimeError("no maze found — loosen the constraints")


def _cross(p1, p2, p3, p4) -> bool:
    """Two plan segments cross (sharing an end is not a crossing)."""
    if len({tuple(p1), tuple(p2), tuple(p3), tuple(p4)}) < 4:
        return False

    def o(a, b, c):
        v = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        return (v > 1e-9) - (v < -1e-9)

    return o(p1, p2, p3) != o(p1, p2, p4) and o(p3, p4, p1) != o(p3, p4, p2)


def gen_maze_small(seed: int, seq: list, min_paths: int = 6, max_paths: int = 12, tries: int = 200000) -> dict:
    """Easy plan (spec 6.7 v0.4): the gate, 5 forks in two rows of three (the middle of the bottom row is the gate),
    the centre above; hedges between neighbours (straight or diagonal) without crossings; every fork has ≥ 2 ways
    on, no hedge runs into nothing, 6…12 simple routes, the sign route is the only one."""
    rnd = random.Random(seed)
    use = [s for s in SIGNS if s != "wave"]
    pos = {"F0": [0, 1], "F1": [1, 1], "F2": [2, 1], "F3": [0, 2], "G": [1, 2], "F4": [2, 2], "C": [1, 0]}
    names = [n for n in pos if n != "C"]
    cand = []
    for a, b in itertools.combinations(list(pos), 2):
        if {a, b} == {"G", "C"}:
            continue
        dx, dy = abs(pos[a][0] - pos[b][0]), abs(pos[a][1] - pos[b][1])
        if max(dx, dy) == 1 or (("C" in (a, b)) and dy == 1):
            cand.append((a, b))
    for _t in range(tries):
        es = [c for c in cand if rnd.random() < 0.55]
        if any(_cross(pos[a], pos[b], pos[c], pos[d]) for (a, b), (c, d) in itertools.combinations(es, 2)):
            continue
        g0 = {"nodes": pos, "edges": [{"a": a, "b": b} for a, b in es]}
        if maze01_plan_faults(g0):
            continue
        n = maze01_simple_paths({"graph": g0})
        if not (min_paths <= n <= max_paths):
            continue
        # the sign route: a simple path G → C of exactly len(seq) branches
        adj = {x: [] for x in pos}
        for a, b in es:
            adj[a].append(b)
            adj[b].append(a)
        routes = []

        def walk(path):
            if len(path) == len(seq):
                if "C" in adj[path[-1]]:
                    routes.append(path + ["C"])
                return
            for nx in adj[path[-1]]:
                if nx not in path and nx != "C":
                    walk(path + [nx])

        walk(["G"])
        if not routes:
            continue
        route = rnd.choice(routes)
        edges = [{"a": a, "b": b, "sa": None, "sb": None} for a, b in es]
        used: dict = {}
        for i in range(len(route) - 1):
            a, b = route[i], route[i + 1]
            e = next(e for e in edges if {e["a"], e["b"]} == {a, b})
            e["sa" if e["a"] == a else "sb"] = seq[i]
            used.setdefault(a, set()).add(seq[i])
        bad = False
        for e in edges:
            for end, sk in (("a", "sa"), ("b", "sb")):
                node = e[end]
                if node == "C" or e[sk] is not None:
                    continue
                free = [x for x in use if x not in used.get(node, set())]
                if not free:
                    bad = True
                    break
                x = rnd.choice(free)
                e[sk] = x
                used.setdefault(node, set()).add(x)
        if bad:
            continue
        g = {"nodes": pos, "edges": [{k: x for k, x in e.items() if x is not None} for e in edges]}
        if len(maze01_routes({"graph": g, "sequence": seq})) != 1:
            continue
        return g
    raise RuntimeError("no easy maze found")


# ---------------------------------------------------------------------- CONS-02

def _variants(p: list) -> list[tuple]:
    """The same torn edge seen from the other piece (reversed and negated) — a matching pair; rotations / flips of
    a piece reverse it or negate it."""
    t = tuple(p)
    return [t, tuple(reversed(t)), tuple(-x for x in t), tuple(-x for x in reversed(t))]


def cons02_edges(v: dict) -> list[tuple]:
    out = []
    for note in ("a", "b"):
        for kind in ("h", "v"):
            for p in (v.get("edges") or {}).get(note, {}).get(kind, []) or []:
                out.append(tuple(p))
    return out


def cons02_edges_unique(v: dict) -> bool:
    """Every internal torn edge is unique up to the ways it can be seen (rotation, flip) and is not symmetric — so a
    piece fits only its own neighbour: the layout is unique."""
    seen = set()
    for p in cons02_edges(v):
        vs = _variants(p)
        if len(set(vs)) < 4:
            return False
        if any(x in seen for x in vs):
            return False
        seen.update(vs)
    return True


def cons02_grid(n: int) -> tuple[int, int]:
    return {4: (2, 2), 6: (3, 2), 8: (4, 2)}.get(n, (n // 2, 2))


def gen_cons02(seed: int, pieces: int, length: int = 6) -> dict:
    rnd = random.Random(seed)
    for _t in range(10000):
        out = {}
        for note in ("a", "b"):
            rows, cols = cons02_grid(pieces)
            out[note] = {"h": [[rnd.randint(-2, 2) for _ in range(length)] for _ in range((rows - 1) * cols)],
                         "v": [[rnd.randint(-2, 2) for _ in range(length)] for _ in range(rows * (cols - 1))]}
        if cons02_edges_unique({"edges": out}):
            return out
    raise RuntimeError("no torn edges found")


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    sl4 = _load(data_dir, "slices/slice_04.yaml") or {}
    d["slice4"] = sl4.get("slice", {})
    # the plan of the maze, one drawing for the plate of cu_gard_plan and the puzzle screen (tools/maze_plan.py)
    mp = data_dir / "world" / "maze_plan.json"
    d["maze_plan"] = json.loads(mp.read_text(encoding="utf-8")) if mp.exists() else {}
    if sl4.get("house_reactions"):
        d["slice4"]["house_reactions"] = sl4["house_reactions"]
    for ev in sl4.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            have.update(ev)
    sps = d["slice"].setdefault("debug", {}).setdefault("start_points", [])
    known = {sp.get("id") for sp in sps}
    for sp in (d["slice4"].get("debug") or {}).get("start_points", []) or []:
        if sp.get("id") not in known:
            sps.append(sp)
    tst = d["slice"]["debug"].setdefault("test_starts", d["slice"]["debug"].get("test_starts") or [])
    known = {sp.get("id") for sp in tst}
    for sp in (d["slice4"].get("debug") or {}).get("test_starts", []) or []:
        if sp.get("id") not in known:
            tst.append(sp)


def zone4_vp(d: dict, vid: str) -> bool:
    loc = (d["viewpoints"].get(vid) or {}).get("location", "")
    return loc in (d.get("slice4") or {}).get("locations", [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (coordinator, zone 4 split): a zone-4 viewpoint whose blockout panorama is not rendered yet — its
    close-ups and item cards are cut from / rendered with that blockout, so until then a missing picture is a warning.
    Turns back into an error by itself as soon as the panorama exists (assets/pano/<panorama>.jpg)."""
    if not zone4_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = Path(__file__).resolve().parent.parent / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def item_awaiting_render(d: dict, iid: str) -> bool:
    """A zone-4 item (every node that consumes it is a zone-4 node) while no zone-4 panorama is rendered: its bag icon
    comes from the same blockout (IconModels, tools/render_icons.sh)."""
    it = d["items"].get(iid) or {}
    used = list(it.get("consumed_by") or [])
    if not used or any(int((d["nodes"].get(n) or {}).get("zone", 0) or 0) != 4 for n in used):
        return False
    vps = [v for v in d["viewpoints"] if zone4_vp(d, v)]
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


# ====================================================================== data_build: checks (spec 11.2)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE4_PUZZLES):
            continue
        yield prof, vals


def check_doc01(d, rep, prof, vals) -> None:
    """11.2 п. 3."""
    for lvl in LEVELS:
        v = values(vals, "PZ-DOC-01", lvl)
        w = f"values/{prof}.yaml PZ-DOC-01.{lvl}"
        if not v.get("entries"):
            rep.err(f"{w}: no journal entries")
            continue
        c = doc01_count(v)
        ans = v.get("answer") or {}
        if c["rows"] != [ans.get("dose")]:
            rep.err(f"{w}: the dose rows equal to the shortfall {c['shortfall']:g} are {c['rows']} — must be exactly "
                    f"[{ans.get('dose')}] (spec 11.2 п. 3)")
        if ans.get("dose") != "sleep_strong":
            rep.err(f"{w}: the answer dose is {ans.get('dose')} — must be sleep_strong")
        if float(ans.get("shortfall", -1)) != c["shortfall"]:
            rep.err(f"{w}: answer.shortfall {ans.get('shortfall')} ≠ the count {c['shortfall']:g}")
        if float(v.get("expected", -1)) != c["expected"]:
            rep.err(f"{w}: expected {v.get('expected')} ≠ received − given {c['expected']:g} (the tag of DOC-02)")
        v2 = values(vals, "PZ-DOC-02", lvl)
        if lvl in ("normal", "hard") and len(v["dose_table"]) * 100 < 300:
            rep.err(f"{w}: search space {len(v['dose_table']) * 100} < 300")
        tbl = list(v["dose_table"].values())
        if len(set(tbl)) != len(tbl):
            rep.err(f"{w}: equal rows in the dose table (spec 6.3: all numbers differ)")
        if v2 and v2.get("vial_reading") is not None and v2.get("vial_reading") != v.get("vial_reading"):
            rep.err(f"{w}: vial_reading differs from DOC-02 — the vial is one (spec 11.2 п. 3)")
        if lvl == "easy" and v.get("left_column"):
            left = float(v["received"])
            for i, e in enumerate(v["entries"]):
                left -= float(e.get("drops", 0))
                if float(v["left_column"][i]) != left:
                    rep.err(f"{w}: the «Остаток» column row {i + 1} is {v['left_column'][i]}, the count {left:g}")


def check_doc02(d, rep, prof, vals) -> None:
    """11.2 п. 4."""
    for lvl in LEVELS:
        v = values(vals, "PZ-DOC-02", lvl)
        w = f"values/{prof}.yaml PZ-DOC-02.{lvl}"
        if not v.get("weights"):
            rep.err(f"{w}: no weights")
            continue
        sols = doc02_splits(v)
        ans = v.get("answer") or {}
        want = (tuple(sorted(ans.get("left", []))), tuple(sorted(ans.get("right", []))))
        if sols != [want]:
            rep.err(f"{w}: the splits are {sols} — must be exactly {want} (spec 11.2 п. 4)")
        if lvl in ("normal", "hard") and doc02_space(v) < 300:
            rep.err(f"{w}: search space {doc02_space(v)} < 300")
        d1 = values(vals, "PZ-DOC-01", lvl)
        if d1 and (v.get("expected") != d1.get("expected") or v.get("vial_reading") != d1.get("vial_reading")):
            rep.err(f"{w}: expected / vial_reading differ from DOC-01 — one vial (spec 10.2)")


def check_gal02(d, rep, prof, vals, test_vals) -> None:
    """11.2 п. 5."""
    for lvl in LEVELS:
        v = values(vals, "PZ-GAL-02", lvl)
        w = f"values/{prof}.yaml PZ-GAL-02.{lvl}"
        if len(gal02_matches(v)) != 1:
            rep.err(f"{w}: the cuckoo weight {v.get('cuckoo_weight')} is in the doctor's set "
                    f"{len(gal02_matches(v))} times — must be once (spec 11.2 п. 5)")
        if not v.get("item_gate"):
            rep.err(f"{w}: item_gate must be true (an item puzzle, spec 6.9)")
        t = values(test_vals, "PZ-GAL-02", lvl)
        if prof == "release":
            if v.get("cuckoo_weight") != t.get("cuckoo_weight"):
                rep.err(f"{w}: cuckoo_weight differs from test — its size is painted (spec 10.2)")
            if v.get("doctor_set") == t.get("doctor_set"):
                rep.err(f"{w}: the doctor's set is the test one (spec 10.2)")
        stopped = str(v.get("stopped_at", ""))
        chron = {c.get("at") for c in (d.get("notebook") or {}).get("chronicle", []) or []} | set(CHRONICLE_EXTRA)
        if stopped in chron:
            rep.err(f"{w}: stopped_at {stopped} is a time of the night chronicle (spec 11.2 п. 5)")
    v = values(vals, "PZ-CONS-01", "normal")
    if not v.get("item_gate"):
        rep.err(f"values/{prof}.yaml PZ-CONS-01: item_gate must be true (spec 6.9)")


def check_cons03(d, rep, prof, vals) -> None:
    """11.2 п. 6 and the chart's ticks (6.10)."""
    for lvl in LEVELS:
        v = values(vals, "PZ-CONS-03", lvl)
        w = f"values/{prof}.yaml PZ-CONS-03.{lvl}"
        if not v.get("rules"):
            rep.err(f"{w}: no rules")
            continue
        if int(v.get("today", 0)) != 15:
            rep.err(f"{w}: today {v.get('today')} — the story says the 15th")
        due = cons03_due(v)
        if v.get("dots"):
            by_rules = sorted(int(p) for p, r in v["rules"].items() if _rule_due(r, 15, None))
            if by_rules != due:
                rep.err(f"{w}: the dots {due} disagree with the rules {by_rules}")
        sols = cons03_solutions(v)
        ans = sorted(str(x) for x in v.get("answer", []))
        if sols != [tuple(ans)]:
            rep.err(f"{w}: the valve sets accepted are {sols} — must be exactly {ans} (spec 11.2 п. 6)")
        if lvl in ("normal", "hard") and 2 ** len(cons03_valves(v)) < 300:
            rep.err(f"{w}: search space {2 ** len(cons03_valves(v))} < 300")
        ticks = cons03_ticks(v)
        for p, lt in (v.get("last_ticks") or {}).items():
            if not ticks.get(int(p)) or ticks[int(p)][-1] != int(lt):
                rep.err(f"{w}: plant {p}: the last tick by the rule is {ticks.get(int(p))}, values say {lt}")
    t_due = {lvl: cons03_due(values(vals, "PZ-CONS-03", lvl)) for lvl in LEVELS}
    return t_due


def check_maze01(d, rep, prof, vals) -> None:
    """11.2 п. 7."""
    for lvl in LEVELS:
        v = values(vals, "PZ-MAZE-01", lvl)
        w = f"values/{prof}.yaml PZ-MAZE-01.{lvl}"
        if not v.get("graph"):
            rep.err(f"{w}: no graph")
            continue
        routes = maze01_routes(v)
        if len(routes) != 1:
            rep.err(f"{w}: {len(routes)} routes read the sequence — must be one (spec 11.2 п. 7)")
        if v.get("answer") and routes and routes[0] != list(v["answer"]):
            rep.err(f"{w}: answer {v['answer']} ≠ the solver's route {routes[0]}")
        seq = list(v.get("sequence", []))
        if seq != list(SIGNS[:len(seq)]):
            rep.err(f"{w}: the sequence {seq} is not the signs in the order of their numbers")
        for e in v["graph"]["edges"]:
            if "wave" in (e.get("sa"), e.get("sb")):
                rep.err(f"{w}: the Wave sign is in the garden (spec 6.7: only in the nursery, act IV)")
        forks = len([n for n in v["graph"]["nodes"] if n != "C"])
        want = {"easy": 6, "normal": 11, "hard": 14}[lvl]
        if forks != want:
            rep.err(f"{w}: {forks} forks on the plan, spec 6.7 says {want}")
        n = maze01_simple_paths(v)
        need, most = {"easy": (6, 12), "normal": (300, None), "hard": (1000, None)}[lvl]
        if n < need or (most is not None and n > most):
            rep.err(f"{w}: {n} simple routes, spec 6.7 v0.4 wants {need}…{most or '∞'}")
        for f in maze01_plan_faults(v["graph"]):
            rep.err(f"{w}: {f} — a dead end visible on the plan (spec 6.7 v0.4)")
        inv = sum(1 for e in v["graph"]["edges"] if e.get("ia") or e.get("ib"))
        if lvl == "hard" and inv != int(v.get("inverted_dead_ends", 2)):
            rep.err(f"{w}: {inv} inverted signs, values say {v.get('inverted_dead_ends')}")
        if lvl != "hard" and inv:
            rep.err(f"{w}: inverted signs on {lvl} (only hard)")
        # the legend (QA К1, texts v1.2 doc.maze.legend.*): rows «{n} — {sign}» only on easy, the first signs of the way;
        # normal / hard — no rows, the numbers come from the «Знаки» page (CL-SIGNS-1/2, check_graph4)
        rows = v.get("legend_rows")
        if not isinstance(rows, list):
            rep.err(f"{w}: no legend_rows (a list; [] — no rows)")
        elif lvl == "easy" and (not rows or rows != seq[:len(rows)]):
            rep.err(f"{w}: legend_rows {rows} must be the first signs of the sequence {seq}")
        elif lvl != "easy" and rows:
            rep.err(f"{w}: legend_rows {rows} — on {lvl} the legend has no rows (director, QA К1)")


def check_maze_plan(d, rep, prof, vals) -> None:
    """The drawn plan (tools/maze_plan.py → world/maze_plan.json, assets/cu/plan/*.png) is the plan of values: the same
    forks and paths, its picture exists (QA zone 4 r1 К3 — the plate and the puzzle screen show one drawing)."""
    plans = ((d.get("maze_plan") or {}).get("plans") or {}).get(prof) or {}
    for lvl in LEVELS:
        w = f"world/maze_plan.json {prof}.{lvl}"
        g = values(vals, "PZ-MAZE-01", lvl).get("graph") or {}
        p = plans.get(lvl)
        if not p:
            rep.err(f"{w}: no drawn plan — python3 game/tools/maze_plan.py")
            continue
        if set(p.get("forks", {})) != set(g.get("nodes", {})):
            rep.err(f"{w}: the forks differ from values — python3 game/tools/maze_plan.py")
        drawn = {frozenset((x["a"], x["b"])) for x in p.get("paths", [])}
        if drawn != {frozenset((e["a"], e["b"])) for e in g.get("edges", [])}:
            rep.err(f"{w}: the paths differ from values — python3 game/tools/maze_plan.py")
        img = Path(__file__).resolve().parent.parent / "assets" / (str(p.get("image", "")) + ".png")
        if not img.exists():
            rep.err(f"{w}: picture {img.name} missing")


def check_cons02(d, rep, prof, vals) -> None:
    """11.2 п. 2."""
    for lvl in LEVELS:
        v = values(vals, "PZ-CONS-02", lvl)
        w = f"values/{prof}.yaml PZ-CONS-02.{lvl}"
        if not v.get("edges"):
            rep.err(f"{w}: no torn edges")
            continue
        if not cons02_edges_unique(v):
            rep.err(f"{w}: two torn edges match (or one is symmetric) — the layout is not unique (spec 11.2 п. 2)")
        rows, cols = cons02_grid(int(v["pieces_a"]))
        for note in ("a", "b"):
            e = v["edges"].get(note, {})
            if len(e.get("h", [])) != (rows - 1) * cols or len(e.get("v", [])) != rows * (cols - 1):
                rep.err(f"{w}: note {note}: the edges do not fit {rows}×{cols} pieces")
        if int(v.get("decoys", 0)) and lvl != "hard":
            rep.err(f"{w}: decoys on {lvl} (only hard)")


CASE02_POOL = {"easy": 19, "normal": 33, "hard": 41}      # spec 6.8 v0.4, the conversation heard
CASE02_POOL_NOT_HEARD = {"easy": 18, "normal": 31, "hard": 39}   # spec 6.8 v0.5: easy loses one chip, N / H two
CASE02_BLANKS = {"easy": 13, "normal": 17, "hard": 18}


def case02_chip_src(c) -> str:
    return c.get("from", "always") if isinstance(c, dict) else str(c)


def case02_pool(v: dict, lvl: str, heard: bool) -> dict:
    """{chip: type} the board gives on a level; a chip whose source is a line is given only if the line was heard
    (v0.4: played_alone / uncle_early ← DLG-JULT-021)."""
    out = {}
    for typ, chips in (v.get("chips") or {}).items():
        for cid, c in (chips or {}).items():
            levels = c.get("levels") if isinstance(c, dict) else None
            if levels and lvl not in levels:
                continue
            if case02_chip_src(c).startswith("line.") and not heard:
                continue
            out[str(cid)] = typ
    return out


def case02_blanks(v: dict, lvl: str, heard: bool) -> list:
    """[(paragraph, blank id, blank)] shown on a level; a blank with `when: line.X` is hidden if X was not heard."""
    blanks = v.get("blanks") or {}
    rep_ = v.get("report") or {}
    out = []
    for para in list(rep_.get("paragraphs", [])) + ["verdict"]:
        if para == "verdict":
            items = [("verdict", blanks.get("verdict") or {})]
        else:
            pb = blanks.get(para) or {}
            items = [(s, pb.get(s) or {}) for s in (rep_.get(para + "_sentences") or list(pb.keys()))]
        for sid, b in items:
            if str(b.get("when", "")).startswith("line.") and not heard:
                continue
            out.append((para, sid, b))
    return out


def case02_answer(b: dict, lvl: str) -> list:
    ans = b.get("answer")
    if isinstance(ans, dict):
        ans = ans.get(lvl, [])
    return [str(a) for a in (ans or [])]


def case02_run(v: dict, lvl: str, heard: bool) -> list:
    """Plays the board: places the right chip in every blank from the pool the player holds; returns problems."""
    pool = case02_pool(v, lvl, heard)
    used, errs = {}, []
    for para, sid, b in case02_blanks(v, lvl, heard):
        ans = case02_answer(b, lvl)
        typ = b.get("type", "")
        if len(ans) != 1 or ans[0] not in pool or pool[ans[0]] != typ:
            errs.append(f"{para}.{sid}: right chips {ans} — one, given on the level, of type {typ}")
            continue
        if typ != "time" and ans[0] in used:
            errs.append(f"{para}.{sid}: chip {ans[0]} already stands in {used[ans[0]]} (one chip — one place, "
                        f"except time)")
        used.setdefault(ans[0], f"{para}.{sid}")
        if len([c for c, t in pool.items() if t == typ]) < 1:
            errs.append(f"{para}.{sid}: empty pool of type {typ}")
    return errs


def check_case02(d, rep, prof, vals) -> None:
    """11.2 п. 8 (v0.4): every blank has exactly one right chip of its type in the level's pool; chips come from
    things found before the board (or are always there); pools 19 / 33 / 41; the conditional blank jul_said and its
    chips exist only if DLG-JULT-021 was heard; the board is played in both variants on every level."""
    for lvl in LEVELS:
        v = values(vals, "PZ-CASE-02", lvl)
        for heard in (True, False):
            tag = "heard" if heard else "not heard"
            for e in case02_run(v, lvl, heard):
                rep.err(f"values/{prof}.yaml PZ-CASE-02.{lvl} ({tag} JULT-021) {e}")
        n_pool = len(case02_pool(v, lvl, True))
        n_bl = len(case02_blanks(v, lvl, True))
        if n_pool != CASE02_POOL[lvl] or n_bl != CASE02_BLANKS[lvl]:
            rep.err(f"values/{prof}.yaml PZ-CASE-02.{lvl}: pool {n_pool} / blanks {n_bl}, spec 6.8 — "
                    f"{CASE02_POOL[lvl]} / {CASE02_BLANKS[lvl]}")
        n_pool0 = len(case02_pool(v, lvl, False))
        if n_pool0 != CASE02_POOL_NOT_HEARD[lvl]:
            rep.err(f"values/{prof}.yaml PZ-CASE-02.{lvl}: pool without JULT-021 {n_pool0}, spec 6.8 v0.5 — "
                    f"{CASE02_POOL_NOT_HEARD[lvl]}")
        if len(case02_blanks(v, lvl, False)) != n_bl - 1:
            rep.err(f"values/{prof}.yaml PZ-CASE-02.{lvl}: without JULT-021 exactly one blank (jul_said) is hidden")
    sources = {}
    for lvl in LEVELS:
        for typ, chips in (values(vals, "PZ-CASE-02", lvl).get("chips") or {}).items():
            for cid, c in (chips or {}).items():
                sources[str(cid)] = case02_chip_src(c)
    for cid, src in sources.items():
        if src != "always" and not src.startswith(("CL-", "DOC-", "line.", "PZ-")):
            rep.err(f"values/{prof}.yaml PZ-CASE-02 chip {cid}: source {src}")
        if src.startswith("CL-") and d.get("slice4") and src not in d["clues"]:
            rep.err(f"values/{prof}.yaml PZ-CASE-02 chip {cid}: clue {src} does not exist")
        if src.startswith("line.") and d.get("lines") is not None and src[5:] not in d["lines"]:
            rep.err(f"values/{prof}.yaml PZ-CASE-02 chip {cid}: line {src[5:]} does not exist")


def check_v_initial(d, rep) -> None:
    """11.2 п. 12: among the people of the notebook exactly one name starts with «В» in RU and with "V" in EN —
    Veronica (the support of «В.» on the board)."""
    people = list((d.get("people") or {}).values())
    ru, en = [], []
    for p in people:
        sp = str(p.get("name_key", ""))
        s = d["strings"].get(sp) or {}
        name_ru = str(s.get("ru", "") or "")
        name_en = str(s.get("en", "") or "")
        if p.get("id") == "CLARA":
            continue
        if name_ru.startswith("В"):
            ru.append(p.get("id"))
        if name_en.startswith("V"):
            en.append(p.get("id"))
    if ru != ["VERONICA"] or en != ["VERONICA"]:
        rep.err(f"«Люди»: names on «В» {ru}, on «V» {en} — must be only Veronica (spec 11.2 п. 12)")


def check_people(d, rep) -> None:
    """11.2 п. 10."""
    for sp in (d.get("people_sprites") or []):
        if (zone4_vp(d, sp.get("vp", "")) or sp.get("id") in ("cord_liv", "martha_hall")) \
                and float(sp.get("dist", 9)) < 2.5:
            rep.err(f"people_sprites {sp['id']} at {sp['vp']}: {sp['dist']} m < 2.5 (spec 11.2 п. 10)")


def zone4_codes(vals: dict) -> dict:
    out = {}
    for lvl in LEVELS:
        out[f"PZ-DOC-01.{lvl}"] = str((values(vals, "PZ-DOC-01", lvl).get("answer") or {}).get("shortfall"))
        a = values(vals, "PZ-DOC-02", lvl).get("answer") or {}
        out[f"PZ-DOC-02.{lvl}"] = "-".join(str(x) for x in list(a.get("left", [])) + list(a.get("right", [])))
    return out


def check_codes(d, rep, prof, vals) -> None:
    """11.2 п. 11: the numbers of the zone are not the codes of zones 1–3."""
    others = {}
    for pid, e in vals.items():
        if pid in ZONE4_PUZZLES or not isinstance(e, dict):
            continue
        for lvl in LEVELS:
            c = values(vals, pid, lvl).get("code")
            if c is not None:
                others[f"{pid}.{lvl}"] = "-".join(str(x) for x in c) if isinstance(c, list) else str(c)
    for k, c in zone4_codes(vals).items():
        for k2, c2 in others.items():
            if c == c2:
                rep.err(f"values/{prof}.yaml: {k} ({c}) equals the code of {k2} (spec 11.2 п. 11)")


def check_lines(d, rep) -> None:
    """11.2 п. 9: no line of the zone names Felix, the passages, the grease, 23:30."""
    for lid, ln in d["lines"].items():
        if not any(lid.startswith(p) for p in ("DLG-CORD-", "DLG-P23-", "DLG-DOCR-", "DLG-CONS-", "DLG-GARD-",
                                               "DLG-MAZE-", "DLG-NIGHT1-", "DLG-SUPPER-", "DLG-CUCKOO-02",
                                               "REACT-CONS", "REACT-DOC", "REACT-GAL02", "REACT-MAZE", "REACT-CASE02",
                                               "LOGIC-CONS", "LOGIC-DOC", "LOGIC-GAL-02", "LOGIC-MAZE", "LOGIC-CASE-02")):
            continue
        if lid.startswith("DLG-SUPPER-"):
            continue                          # Felix speaks at supper (his own lines; not about him)
        t = (ln.get("text_ru") or "") + " " + (ln.get("text_en") or "")
        for bad in ("Феликс", "ход", "смазк", "23:30", "Felix", "passage", "grease", "11:30"):
            if bad in t and not (bad == "ход" and ("ходит" in t or "Ход," in t or "уход" in t or "заход" in t
                                                     or "проход" in t or "выход" in t or "подход" in t
                                                     or "ход " in t)):
                rep.err(f"{lid}: mentions «{bad}» (spec 11.2 п. 9)")


# What zones 1–3 leave at the start of zone 4 (the graph below starts from it).
START4 = ("ev.EV-ZONE4-ENTER", "ev.EV-SUPPER", "ev.EV-AFTER-SUPPER", "IT-SEDIMENT-JAR", "IT-POKER",
          "IT-OIL-CAN", "gate.GT-P08", "GT-P08", "CL-SIGNS-1", "CL-SIGNS-2", "PZ-LIB-01", "PZ-JUL-01",
          "EV-JCONF", "ev.EV-JCONF", "solved.PZ-LIB-01", "solved.PZ-JUL-01")


def check_start_clues4(d, rep) -> None:
    """The clues the zone 4 graph takes as given (START4 — the «Знаки» page CL-SIGNS-1/2 for MAZE-01, QA К1) are sure by
    the end of zone 3: a mandatory node of zones 1–3 unlocks the clue or needs it (the graphs of those zones prove
    the mandatory nodes reachable)."""
    for c in (x for x in START4 if x.startswith("CL-")):
        sure = False
        for n in d["nodes"].values():
            if n.get("mandatory") is not True or int(n.get("zone", 0) or 0) >= 4:
                continue
            r = n.get("requires") or {}
            if c in (n.get("unlocks") or []) or c in (r.get("clues") or []):
                sure = True
                break
        if not sure:
            rep.err(f"zone 4 graph: {c} is taken as given at the start, but no mandatory node of zones 1–3 unlocks "
                    f"or needs it")


def check_graph4(d, rep) -> dict:
    """11.2 п. 1: the tree of zone 4 by the orders «GAL-02 + DOC-01», «CONS-03 + DOC-02», «mixed» × 3 levels; the
    end (EV-NIGHT1) is reached in every order; each branch of a fork alone is enough."""
    nodes = {k: v for k, v in d["nodes"].items() if v.get("zone") == 4}
    order_sets = {
        "gal02_doc01": ["EV-P23", "PZ-DOC-01", "PZ-GAL-02", "PZ-CONS-01", "PZ-CONS-02", "PZ-MAZE-01", "PZ-CASE-02"],
        "cons03_doc02": ["PZ-CONS-01", "PZ-CONS-02", "PZ-CONS-03", "PZ-MAZE-01", "EV-P23", "PZ-DOC-02", "PZ-CASE-02"],
        "mixed": ["PZ-CONS-01", "EV-P23", "PZ-CONS-03", "PZ-DOC-02", "PZ-CONS-02", "PZ-CASE-02", "PZ-MAZE-01"],
    }
    states = 0
    for lvl in LEVELS:
        for name, prefer in order_sets.items():
            have = set(START4)
            done: list[str] = []
            for _step in range(30):
                states += 1
                ready = [n for n in prefer if n not in done and n in nodes and _req4(nodes[n], have)]
                if not ready:
                    break
                n = ready[0]
                done.append(n)
                have.add(n)
                have.add("ev." + n if n.startswith("EV-") else "solved." + n)
                for u in nodes[n].get("unlocks", []) or []:
                    have.add(u)
                    if u.startswith("GT-"):
                        have.add("gate." + u)
                if "GT-P23" in have:
                    have.add("IT-DOC-WEIGHT")
            left = [n for n in prefer if n not in done]
            if left:
                rep.err(f"zone 4 graph, {lvl}, order {name}: stuck before {left}")
            end = (d.get("slice4") or {}).get("end", {}).get("requires", {}) or {}
            if not all(x in have for x in end.get("all_of", []) or []):
                rep.err(f"zone 4 graph, {lvl}, order {name}: the end never comes")
    return {"states": states}


def _req4(node: dict, have: set) -> bool:
    r = node.get("requires") or {}
    for x in r.get("all_of", []) or []:
        if x not in have and "solved." + x not in have and "ev." + x not in have and "gate." + x not in have:
            return False
    any_of = r.get("any_of") or []
    if any_of:
        if not any(all((y in have or "solved." + y in have or "ev." + y in have) for y in grp) for grp in any_of):
            return False
    for x in (r.get("items", []) or []) + (r.get("clues", []) or []) + (r.get("flags", []) or []):
        if x not in have:
            return False
    return True


def check(d: dict, rep, check_line=None) -> dict:
    out: dict = {"cons03": {}}
    test_vals = d["values"].get("test") or {}
    for prof, vals in _profiles(d):
        check_doc01(d, rep, prof, vals)
        check_doc02(d, rep, prof, vals)
        check_gal02(d, rep, prof, vals, test_vals)
        out["cons03"][prof] = check_cons03(d, rep, prof, vals)
        check_maze01(d, rep, prof, vals)
        check_maze_plan(d, rep, prof, vals)
        check_cons02(d, rep, prof, vals)
        check_case02(d, rep, prof, vals)
        check_codes(d, rep, prof, vals)
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE4_PUZZLES):
        rep.err("values/release.yaml: no zone 4 values (spec 10.2)")
    check_lines(d, rep)
    check_v_initial(d, rep)
    if not d.get("slice4"):
        # staged: the world of zone 4 (slices/slice_04.yaml, nodes, notebook) is not in yet — the puzzle values, the
        # lines and the people are checked; the graph and the sources of the board chips wait for slice_04
        print("zone 4: slices/slice_04.yaml not in yet — graph checks wait for the world data")
        out["states"] = 0
        return out
    check_people(d, rep)
    for n, node in d["nodes"].items():
        if node.get("zone") == 4 and node.get("kind") in ("puzzle", "action") and node.get("screen") not in ZONE4_SCREENS:
            rep.err(f"node {n}: screen {node.get('screen')} is not a zone 4 screen {ZONE4_SCREENS}")
    check_start_clues4(d, rep)
    out.update(check_graph4(d, rep))
    return out


# ====================================================================== report (solver results)

def report(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = _load(data_dir, f"values/{prof}.yaml") or {}
        if not any(k in vals for k in ZONE4_PUZZLES):
            print(f"{prof}: no zone 4 values")
            continue
        print(f"== {prof}")
        for lvl in LEVELS:
            c = doc01_count(values(vals, "PZ-DOC-01", lvl))
            v2 = values(vals, "PZ-DOC-02", lvl)
            vg = values(vals, "PZ-GAL-02", lvl)
            vc = values(vals, "PZ-CONS-03", lvl)
            vm = values(vals, "PZ-MAZE-01", lvl)
            v02 = values(vals, "PZ-CONS-02", lvl)
            print(f"  {lvl}: DOC-01 expected {c['expected']:g}, shortfall {c['shortfall']:g} → rows {c['rows']}; "
                  f"DOC-02 splits {doc02_splits(v2)} of {doc02_space(v2)}; GAL-02 matches {gal02_matches(vg)}; "
                  f"CONS-03 due {cons03_due(vc)} → {len(cons03_solutions(vc))} valve set(s) {cons03_solutions(vc)} of "
                  f"{2 ** len(cons03_valves(vc))}; MAZE-01 {len(maze01_routes(vm))} route(s) {maze01_routes(vm)} of "
                  f"{maze01_simple_paths(vm)} simple; CONS-02 edges unique {cons02_edges_unique(v02)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--gen", choices=("maze", "cons02"))
    ap.add_argument("--seed", type=int, default=41)
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    data_dir = Path(__file__).resolve().parent.parent / "data"
    if args.report:
        return report(data_dir)
    if args.gen == "maze":
        seq7 = list(SIGNS[:7])
        out = {
            "easy": gen_maze_small(args.seed, list(SIGNS[:4])),
            "normal": gen_maze(args.seed + 1, 4, 3, 11, seq7, min_paths=300, diag=1.0, orth=1.0, centre_links=(2, 3), tries=20000),
            "hard": gen_maze(args.seed + 2, 4, 4, 14, seq7, inverted=2, min_paths=1000, diag=0.9, orth=0.95, tries=20000),
        }
        for lvl, g in out.items():
            v = {"graph": g, "sequence": list(SIGNS[:4]) if lvl == "easy" else seq7}
            print(f"# {lvl}: route {maze01_routes(v)} simple paths {maze01_simple_paths(v)}")
        print(yaml.safe_dump(out, default_flow_style=None, width=200, sort_keys=False))
    elif args.gen == "cons02":
        out = {lvl: gen_cons02(args.seed + i, n) for i, (lvl, n) in enumerate((("easy", 4), ("normal", 6), ("hard", 8)))}
        print(yaml.safe_dump(out, default_flow_style=None, width=200))
    return 0


if __name__ == "__main__":
    sys.exit(main())
