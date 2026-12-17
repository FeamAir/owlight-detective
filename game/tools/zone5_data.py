#!/usr/bin/env python3
"""Zone 5 «Утро дня 2: мастерская, солнечные часы, часовня» (docs/levels/slice-05-spec.md v0.3): solvers, checks.

data_build.py calls check() — spec 11.2. The solvers are plain functions (tools/test_zone5_solvers.py calls them on the
values of both profiles):

  work01_code(vals, lvl)        → the door's four signs = PZ-LIB-02 payload (the through key, no copy — 11.2 п. 2)
  work03_decode(strip)          → (numbers, faults): Tarn's cipher on the printed strip — 1–7 a sign's number,
                                  11 «again» (the previous number once more), 12 «end»; no 8, 9, 10 (11.2 п. 3)
  work03_signs(v)               → the wheels' signs (numbers → signs by signs.yaml)
  chap02_cells(v, stars)        → the mirror cell of the eye and of every star (positions of LL-2 on the grid)
  chap02_slab_order(v)          → the slabs lit along the lead line, in order — the answer of CHAP-03 (11.2 п. 7–8)
  chap04_space(v)               → the search space of the three answers (figure, figure, mark)

  maze02_targets(v, signs)      → each statue's target side index (the side of its pedestal's sign, 0 N … 7 NW)
  maze02_solve(v, signs)        → all turn vectors (mod 8) that bring the statues from start to target through the
                                  links — must be exactly one (11.2 п. 4)
  maze03_placements(v, signs)   → 6.12a п. 1: plugs_seated in their holes, then every placement of plugs_to_place
                                  where each plug sits in the hole of its sign's side (the owl on the noon line = N);
                                  decoys have no side → rejected
  painting_* / chap02_line_*    → 6.8a п. 4, 7: the stars of LL-2 in the sky of the hall painting, the lead line from
                                  the owl's eye without self-crossing and clear of the stars off the line
  maze03_wave_by_exclusion(...) → 6.12a п. 2: the hole left when the 7 signs with a known side are placed
  maze03_code(v, outer)         → 6.12a п. 3: (inner[s], middle[s], outer[s]) under the shadow
  chap01_code(vals, lvl)        → the lock's code = PZ-MAZE-03.answer, order inner, middle, outer (6.12a п. 5)

  python3 game/tools/zone5_data.py --report      # solver results for both profiles
"""
from __future__ import annotations

import argparse
import fnmatch
import re
import sys
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
ZONE5_PUZZLES = ("PZ-WORK-01", "PZ-WORK-02", "PZ-WORK-03", "PZ-WORK-06", "PZ-MAZE-02", "PZ-MAZE-03", "PZ-CHAP-01",
                 "PZ-CHAP-02", "PZ-CHAP-03", "PZ-CHAP-04")
# one blockout screen class, a mode per puzzle (scripts/puzzles/zone5_puzzle_screen.gd)
ZONE5_SCREENS = ("sign_discs", "crank", "cipher_wheels", "vice", "guardians", "sundial", "chapel_rings", "chapel_mirror",
                 "chapel_slabs", "memorial")
ITEM_GATES = ("PZ-WORK-02", "PZ-WORK-06")       # 11.2 п. 14: only these two are «bring the item»
SIDES = ("N", "NE", "E", "SE", "S", "SW", "W", "NW")
STATUES = ("N", "E", "S", "W")
STRIP_AGAIN, STRIP_END = 11, 12
MARK_SHAPES = ("circle", "square")


def values(vals: dict, ident: str, lvl: str) -> dict:
    """As GameData.values: `all` + top-level keys + the level's dict (the profile without the ID → test)."""
    e = vals.get(ident) or {}
    out = dict(e.get("all") or {})
    for k, v in e.items():
        if k not in LEVELS and k != "all":
            out[k] = v
    if isinstance(e.get(lvl), dict):
        out.update(e[lvl])
    return out


def _vals(d: dict, prof: str, ident: str) -> dict:
    """The profile's values with the engine's fall-back: an ID missing in release is read from test."""
    vals = d["values"].get(prof) or {}
    return vals if ident in vals else (d["values"].get("test") or {})


def sign_table(d_or_signs) -> list[dict]:
    if isinstance(d_or_signs, dict):
        return list(d_or_signs.get("signs") or [])
    return list(d_or_signs or [])


def by_number(signs: list[dict]) -> dict[int, str]:
    return {int(s["number"]): str(s["id"]) for s in signs}


# ====================================================================== solvers

def work01_code(all_vals: dict, lvl: str) -> list[str]:
    """11.2 п. 2: the code is PZ-LIB-02.all.payload — named by `code_from` (no copy of its own)."""
    src = str(values(all_vals, "PZ-WORK-01", lvl).get("code_from", ""))
    pid, _, key = src.partition(".")
    return list(values(all_vals, pid, lvl).get(key) or [])


def work03_decode(strip: list) -> tuple[list[int], list[str]]:
    nums: list[int] = []
    faults: list[str] = []
    s = [int(x) for x in strip or []]
    if not s or s[-1] != STRIP_END:
        faults.append("the strip does not end with 12 («конец»)")
    for i, x in enumerate(s):
        if x == STRIP_END:
            if i != len(s) - 1:
                faults.append(f"12 («конец») at {i + 1}, not last")
            break
        if x == STRIP_AGAIN:
            if not nums:
                faults.append("11 («повтор») first")
            else:
                nums.append(nums[-1])
        elif 1 <= x <= 7:
            nums.append(x)
        else:
            faults.append(f"{x} on the strip (8, 9 have no sign until act IV; 10 is «0» — no sign)")
    return nums, faults


def work03_signs(v: dict, signs: list[dict]) -> list[str]:
    nums, _ = work03_decode(v.get("strip") or [])
    t = by_number(signs)
    return [t[n] for n in nums]


def chap02_stars(all_vals: dict, v: dict, lvl: str) -> tuple[dict, list]:
    src = values(all_vals, str(v.get("stars_from", "")), lvl)
    return dict(src.get("star_pos") or {}), list(src.get("eye") or [])


def chap02_cell(pos: list, grid: list) -> tuple[int, int]:
    """The mirror's grid lies over the sky of the composition (SKY, 6.8a п. 4) — where the stars and the eye are."""
    cols, rows = int(grid[0]), int(grid[1])
    x = (float(pos[0]) - SKY[0]) / (SKY[2] - SKY[0])
    y = (float(pos[1]) - SKY[1]) / (SKY[3] - SKY[1])
    return min(cols - 1, max(0, int(x * cols))), min(rows - 1, max(0, int(y * rows)))


def chap02_cells(all_vals: dict, v: dict, lvl: str) -> dict[str, tuple[int, int]]:
    stars, eye = chap02_stars(all_vals, v, lvl)
    grid = v.get("mirror_grid") or [1, 1]
    out = {"eye": chap02_cell(eye, grid)} if eye else {}
    for sid, pos in sorted(stars.items()):
        out[sid] = chap02_cell(pos, grid)
    return out


def chap02_slab_order(v: dict) -> list[str]:
    g = v.get("glint") or {}
    return [str(g.get(s)) for s in v.get("line") or []]


# 6.8a п. 4: where a star may stand on the hall painting (fractions of the canvas, y down)
SKY = (0.05, 0.04, 0.95, 0.48)
MOON_BOX = (0.12, 0.02, 0.32, 0.27)
OWL_BOX = (0.53, 0.22, 0.70, 0.50)
STAR_MIN_GAP = 0.08
LINE_CLEARANCE = 0.04


def _inside(p, box) -> bool:
    return box[0] <= p[0] <= box[2] and box[1] <= p[1] <= box[3]


def painting_star_faults(stars: dict) -> list[str]:
    out = []
    for sid, p in sorted(stars.items()):
        if not _inside(p, SKY):
            out.append(f"{sid} {p} is not in the sky {SKY}")
        if _inside(p, MOON_BOX):
            out.append(f"{sid} {p} is on the moon {MOON_BOX}")
        if _inside(p, OWL_BOX):
            out.append(f"{sid} {p} is on the owl {OWL_BOX}")
    ids = sorted(stars)
    for i, a in enumerate(ids):
        for b in ids[i + 1:]:
            if _dist(stars[a], stars[b]) < STAR_MIN_GAP:
                out.append(f"{a} and {b} closer than {STAR_MIN_GAP}")
    return out


def _dist(a, b) -> float:
    return ((float(a[0]) - float(b[0])) ** 2 + (float(a[1]) - float(b[1])) ** 2) ** 0.5


def _seg_dist(p, a, b) -> float:
    ax, ay, bx, by, px, py = float(a[0]), float(a[1]), float(b[0]), float(b[1]), float(p[0]), float(p[1])
    dx, dy = bx - ax, by - ay
    L = dx * dx + dy * dy
    t = 0.0 if L == 0 else max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / L))
    return _dist(p, (ax + t * dx, ay + t * dy))


def _cross(a, b, c, d) -> bool:
    """Segments ab and cd cross (proper crossing; touching ends do not count)."""
    def o(p, q, r):
        return (float(q[0]) - float(p[0])) * (float(r[1]) - float(p[1])) - \
               (float(q[1]) - float(p[1])) * (float(r[0]) - float(p[0]))
    return o(a, b, c) * o(a, b, d) < 0 and o(c, d, a) * o(c, d, b) < 0


def chap02_line_faults(stars: dict, eye: list, line: list) -> list[str]:
    """6.8a п. 7: the line eye → line[0] → … has no self-crossing and passes no nearer than 0.04 to a star off it."""
    pts = [eye] + [stars[s] for s in line if s in stars]
    segs = list(zip(pts, pts[1:]))
    out = []
    for i in range(len(segs)):
        for j in range(i + 2, len(segs)):
            if _cross(*segs[i], *segs[j]):
                out.append(f"segments {i + 1} and {j + 1} cross")
    for sid, p in sorted(stars.items()):
        if sid in line:
            continue
        near = min((_seg_dist(p, a, b) for a, b in segs), default=9)
        if near < LINE_CLEARANCE:
            out.append(f"the line passes {near:.3f} from {sid} (off the line; ≥ {LINE_CLEARANCE})")
    return out


def chap04_options(v: dict, signs: list[dict]) -> list[str]:
    mo = v.get("mark_options")
    if isinstance(mo, list):
        return [str(x) for x in mo]
    return [f"{s['id']}_{shape}" for s in signs for shape in MARK_SHAPES]


def chap04_space(v: dict, signs: list[dict]) -> int:
    n = int(v.get("figures", 0))
    return n * (n - 1) * len(chap04_options(v, signs))


def side_of(signs: list[dict]) -> dict[str, int]:
    return {str(s["id"]): SIDES.index(str(s["side"])) for s in signs if s.get("side") in SIDES}


def maze02_targets(v: dict, signs: list[dict]) -> dict[str, int]:
    sd = side_of(signs)
    return {st: sd.get(str(sg), -1) for st, sg in zip(STATUES, v.get("pedestals") or [])}


def maze02_apply(v: dict, turns: dict[str, int]) -> dict[str, int]:
    """A turn of a statue turns it and its neighbour along the links by the same step — the neighbour only, the pull
    does not run on (spec 6.5: В 6 + (−1) + (−1) = 4)."""
    nxt = {a: b for a, b in (v.get("links") or [])}
    pos = {st: int((v.get("start") or {}).get(st, 0)) for st in STATUES}
    for st in STATUES:
        k = turns.get(st, 0)
        pos[st] = (pos[st] + k) % 8
        if nxt.get(st):
            pos[nxt[st]] = (pos[nxt[st]] + k) % 8
    return pos


def maze02_solve(v: dict, signs: list[dict]) -> list[dict[str, int]]:
    tgt = maze02_targets(v, signs)
    out = []
    for n in range(8 ** 4):
        turns = {st: (n // 8 ** i) % 8 for i, st in enumerate(STATUES)}
        if maze02_apply(v, turns) == tgt:
            out.append(turns)
    return out


def maze03_placements(v: dict, signs: list[dict]) -> list[dict[int, str]]:
    """6.12a п. 1 — backtracking over the holes: a plug goes only where its side is (a decoy has none → nowhere)."""
    sd = side_of(signs)
    plugs = list(v.get("plugs_to_place") or []) + list(v.get("decoys") or [])
    seated = {sd[x]: x for x in v.get("plugs_seated") or [] if x in sd}   # v0.4: an explicit list (easy)
    need = 8 - len(seated)
    found: list[dict[int, str]] = []

    def place(i: int, board: dict[int, str], used: int) -> None:
        if used == need:
            found.append(dict(board))
            return
        if i == len(plugs):
            return
        x = plugs[i]
        if x in sd and sd[x] not in board:                       # the only hole a plug may go to
            board[sd[x]] = x
            place(i + 1, board, used + 1)
            del board[sd[x]]
        if len(plugs) - i - 1 >= need - used:                    # leave this plug (decoy) in the drawer
            place(i + 1, board, used)

    place(0, dict(seated), 0)
    return found


def maze03_wave_by_exclusion(signs: list[dict]) -> list[int]:
    """6.12a п. 2: the seven signs with a side known in zone 5 (not the Wave) fill seven holes; what holes are left."""
    sd = side_of(signs)
    return [h for h in range(8) if h not in {sd[x] for x in sd if x != "wave"}]


def maze03_code(v: dict, outer: dict[int, str]) -> list[str]:
    s = SIDES.index(str(v.get("shadow")))
    r = v.get("rings") or {}
    return [str((r.get("inner") or [None] * 8)[s]), str((r.get("middle") or [None] * 8)[s]), str(outer.get(s))]


def chap01_code(all_vals: dict, lvl: str) -> list[str]:
    src = str(values(all_vals, "PZ-CHAP-01", lvl).get("code_from", ""))
    pid, _, key = src.partition(".")
    return list(values(all_vals, pid, lvl).get(key) or [])


# ====================================================================== data_build: checks (spec 11.2)

def _sign_seqs(vals: dict, signs: set) -> dict[str, list[str]]:
    """Every sign sequence of length ≥ 3 in the values (codes, payloads, LL-1) — for 11.2 п. 11."""
    out: dict[str, list[str]] = {}
    for pid, e in vals.items():
        if not isinstance(e, dict):
            continue
        for lvl in LEVELS:
            for k, x in values(vals, pid, lvl).items():
                if isinstance(x, list) and len(x) >= 3 and all(isinstance(y, str) and y in signs for y in x):
                    out[f"{pid}.{lvl}.{k}"] = list(x)
    return out


def _contains(seq: list, sub: list) -> bool:
    return any(seq[i:i + len(sub)] == sub for i in range(len(seq) - len(sub) + 1))


def _triples(seq: list) -> set:
    return {tuple(seq[i:i + 3]) for i in range(len(seq) - 2)}


def code_clash(code: list, other: list) -> str:
    """11.2 п. 11 (v0.4): codes of one length are not equal; no common run of three (for a 3-sign code — the whole
    code inside the other sequence)."""
    if len(code) == len(other) and list(code) == list(other):
        return "equal"
    common = _triples(code) & _triples(other)
    return f"common run {list(sorted(common)[0])}" if common else ""


def check_codes(d, rep, prof, vals, signs: list[dict]) -> None:
    """11.2 п. 11 (v0.4): the sign codes of zone 5 (WORK-03, CHAP-01 = MAZE-03 code, CHAP-03, MAZE-02 pedestals)
    against every sign sequence of zones 1–4 in the values (codes, payloads, the fountain, pillars, LL-1 …)."""
    ids = {str(s["id"]) for s in signs}
    seqs = _sign_seqs(vals, ids)
    mine = {k: s for k, s in seqs.items() if k.split(".")[0] in ZONE5_PUZZLES and k.endswith((".answer", ".pedestals"))}
    for k, s in mine.items():
        for k2, s2 in seqs.items():
            if k2.split(".")[0] in ZONE5_PUZZLES:
                continue
            why = code_clash(s, s2)
            if why:
                rep.err(f"values/{prof}.yaml: {k} {s} vs {k2} {s2}: {why} (spec 11.2 п. 11)")


def check_work01(d, rep, prof, vals, signs) -> None:
    ids = {str(s["id"]) for s in signs}
    for lvl in LEVELS:
        v = values(vals, "PZ-WORK-01", lvl)
        if "code" in v or "answer" in v:
            rep.err(f"values/{prof}.yaml PZ-WORK-01.{lvl}: keeps a code of its own — it is PZ-LIB-02.payload (11.2 п. 2)")
        c = work01_code(vals, lvl)
        if len(c) != 4 or any(x not in ids for x in c):
            rep.err(f"values/{prof}.yaml PZ-WORK-01.{lvl}: code_from → {c} (4 signs of signs.yaml)")
        if v.get("check") not in ("each", "end"):
            rep.err(f"values/{prof}.yaml PZ-WORK-01.{lvl}.check: each | end")


def check_work03(d, rep, prof, vals, signs) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-WORK-03", lvl)
        w = f"values/{prof}.yaml PZ-WORK-03.{lvl}"
        nums, faults = work03_decode(v.get("strip") or [])
        for f in faults:
            rep.err(f"{w}.strip: {f} (11.2 п. 3)")
        if len(nums) != int(v.get("wheels", 0)):
            rep.err(f"{w}: the strip reads {len(nums)} numbers, wheels {v.get('wheels')}")
        got = work03_signs(v, signs) if not faults else []
        if not faults and got != list(v.get("answer") or []):
            rep.err(f"{w}.answer {v.get('answer')} ≠ the strip read by Tarn's cipher {got}")
        if lvl != "easy" and 8 ** int(v.get("wheels", 0)) < 300:
            rep.err(f"{w}: space 8^{v.get('wheels')} < 300")
        if v.get("dial_face") not in ("numerals_all", "marks_quarters", "ticks_only"):
            rep.err(f"{w}.dial_face: numerals_all | marks_quarters | ticks_only")
        if "wave" in (v.get("answer") or []):
            rep.err(f"{w}: Wave on the strip — its number is not known in zone 5 (11.2 п. 13)")


def check_chap02(d, rep, prof, vals, signs) -> None:
    ids = {str(s["id"]) for s in signs}
    for lvl in LEVELS:
        v = values(vals, "PZ-CHAP-02", lvl)
        w = f"values/{prof}.yaml PZ-CHAP-02.{lvl}"
        src = str(v.get("stars_from", ""))
        if src not in vals and src not in (d["values"].get("test") or {}):
            rep.err(f"{w}.stars_from: {src} — the star positions are LL-2's own keys (11.2 п. 7)")
            continue
        stars, eye = chap02_stars(vals if src in vals else d["values"]["test"], v, lvl)
        if len(stars) != 7 or len(eye) != 2:
            rep.err(f"{w}: {src} gives {len(stars)} star positions and eye {eye} (7 stars + the owl's eye)")
            continue
        cells = chap02_cells(vals if src in vals else d["values"]["test"], v, lvl)
        if len(set(cells.values())) != len(cells):
            rep.err(f"{w}: two targets share a mirror cell on the grid {v.get('mirror_grid')}: {cells} (11.2 п. 7)")
        line = list(v.get("line") or [])
        if len(set(line)) != len(line) or any(s not in stars for s in line):
            rep.err(f"{w}.line {line}: stars of the window, no repeats")
        for f in painting_star_faults(stars):
            rep.err(f"values/{prof}.yaml {src}.star_pos: {f} (6.8a п. 4)")
        for f in chap02_line_faults(stars, eye, line):
            rep.err(f"{w}.line {line}: {f} (6.8a п. 7)")
        want = {"easy": 4, "normal": 5, "hard": 7}[lvl]
        if len(line) != want:
            rep.err(f"{w}.line: {len(line)} stars, spec 6.8 — {want}")
        g = v.get("glint") or {}
        slabs = list(v.get("slabs") or [])
        if sorted(slabs) != sorted(ids):
            rep.err(f"{w}.slabs: the 8 signs once each")
        if set(g) != set(stars) or len(set(g.values())) != len(g) or not set(g.values()) <= set(slabs):
            rep.err(f"{w}.glint: every star → its own slab (an injection into slabs, 11.2 п. 7)")


def check_chap04(d, rep, prof, vals, signs) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-CHAP-04", lvl)
        w = f"values/{prof}.yaml PZ-CHAP-04.{lvl}"
        n = int(v.get("figures", 0))
        figs = {f"f{i}" for i in range(1, n + 1)}
        t, wl = v.get("tarn"), v.get("weld")
        if t not in figs or wl not in figs or t == wl:
            rep.err(f"{w}: tarn {t} and weld {wl} — two different figures of f1…f{n} (11.2 п. 9)")
        dec = list(v.get("pencil_decoys") or [])
        if any(x not in figs or x in (t, wl) for x in dec):
            rep.err(f"{w}.pencil_decoys {dec}: other figures than Tarn and Weld")
        opts = chap04_options(v, signs)
        if v.get("answer_mark") != "pendulum_square" or opts.count("pendulum_square") != 1:
            rep.err(f"{w}: answer_mark pendulum_square, once among the options {opts}")
        if lvl != "easy" and chap04_space(v, signs) < 300:
            rep.err(f"{w}: space {chap04_space(v, signs)} < 300 (11.2 п. 9)")


def check_maze02(d, rep, prof, vals, signs, test_vals) -> None:
    ts = values(test_vals, "PZ-MAZE-02", "normal").get("start")
    for lvl in LEVELS:
        v = values(vals, "PZ-MAZE-02", lvl)
        w = f"values/{prof}.yaml PZ-MAZE-02.{lvl}"
        ped = list(v.get("pedestals") or [])
        if len(ped) != 4 or len(set(ped)) != 4 or any(x not in side_of(signs) for x in ped):
            rep.err(f"{w}.pedestals {ped}: 4 different signs of signs.yaml (N, E, S, W)")
            continue
        if "wave" in ped:
            rep.err(f"{w}.pedestals: the Wave — its side is not known until act IV (11.2 п. 4, 13)")
        if v.get("start") != ts:
            rep.err(f"{w}.start {v.get('start')} ≠ test {ts} — the start is the painted panorama (11.2 п. 4)")
        tgt = maze02_targets(v, signs)
        st = {k: int(x) for k, x in (v.get("start") or {}).items()}
        if sum(1 for k in STATUES if tgt[k] != st.get(k)) < 3:
            rep.err(f"{w}: target {tgt} differs from the start {st} at fewer than 3 statues (11.2 п. 4)")
        links = [tuple(x) for x in v.get("links") or []]
        heads = [a for a, _ in links]
        if len(set(heads)) != len(heads) or any(b in heads[:i + 1] for i, (_, b) in enumerate(links)) \
                or ("W", "N") in links:
            rep.err(f"{w}.links {links}: a chain without a cycle (N → E → S → W, 11.2 п. 4)")
        if lvl != "easy" and links != [("N", "E"), ("E", "S"), ("S", "W")]:
            rep.err(f"{w}.links: Н, С — the chain N → E → S → W (spec 6.5)")
        sol = maze02_solve(v, signs)
        if len(sol) != 1:
            rep.err(f"{w}: {len(sol)} turn sets bring the statues to their sides — must be exactly 1 (mod 8)")


def check_maze03(d, rep, prof, vals, signs) -> None:
    ids = [str(s["id"]) for s in signs]
    sl = d.get("slice5") or {}
    sh = sl.get("dial_shadow") or {}
    left = maze03_wave_by_exclusion(signs)
    if left != [SIDES.index("NW")] or side_of(signs).get("wave") != left[0]:
        rep.err(f"signs.yaml: the hole left after the 7 known sides is {left}, not the Wave's side (6.12a п. 2)")
    for lvl in LEVELS:
        v = values(vals, "PZ-MAZE-03", lvl)
        w = f"values/{prof}.yaml PZ-MAZE-03.{lvl}"
        if v.get("shadow") != "NW":
            rep.err(f"{w}.shadow {v.get('shadow')}: NW in test and release (11.2 п. 5)")
            continue
        dec = list(v.get("decoys") or [])
        if any(x in ids for x in dec):
            rep.err(f"{w}.decoys {dec}: masters' marks, not signs (6.6)")
        if (lvl == "hard") != bool(dec):
            rep.err(f"{w}.decoys: only on С (6.6)")
        want = {"easy": 4, "normal": 8, "hard": 8}[lvl]
        if len(v.get("plugs_to_place") or []) != want:
            rep.err(f"{w}.plugs_to_place: {len(v.get('plugs_to_place') or [])} plugs, spec 6.6 — {want}")
        seat, put = list(v.get("plugs_seated") or []), list(v.get("plugs_to_place") or [])
        if set(seat) & set(put) or sorted(seat + put) != sorted(ids):
            rep.err(f"{w}: plugs_seated {seat} ∪ plugs_to_place {put} — the 8 signs, no overlap (6.12a п. 1, v0.4)")
        if lvl == "easy" and "wave" in put:
            rep.err(f"{w}: the Wave sits already on Л (6.12a п. 1)")
        pl = maze03_placements(v, signs)
        if len(pl) != 1:
            rep.err(f"{w}: {len(pl)} placements of the plugs — must be exactly 1 (6.12a п. 1)")
            continue
        outer = pl[0]
        if sorted(outer.values()) != sorted(ids):
            rep.err(f"{w}: the outer ring {outer} — the 8 signs once each")
        r = v.get("rings") or {}
        for ring in ("inner", "middle"):
            if sorted(r.get(ring) or []) != sorted(ids):
                rep.err(f"{w}.rings.{ring}: a permutation of the 8 signs (6.12a п. 3)")
        code = maze03_code(v, outer)
        if code != list(v.get("answer") or []):
            rep.err(f"{w}.answer {v.get('answer')} ≠ the signs under the shadow {code} (6.12a п. 3)")
        if len(set(code)) != 3 or "wave" in code[:2] or code[2] in code[:2]:
            rep.err(f"{w}: the code {code} — the inner rings under the shadow hold no Wave and not the outer sign "
                    f"(6.12a п. 6)")
        if lvl != "easy" and len(v.get("plugs_to_place") or []) < 6:
            rep.err(f"{w}: stage 2 space < 300 (11.2 п. 5)")
    if not sh:
        rep.err("slices/slice_05.yaml dial_shadow: the shadow layer's axis and width are not marked (11.2 п. 5)")
    else:
        v = values(vals, "PZ-MAZE-03", "normal")
        mid = SIDES.index(str(v.get("shadow", "NW"))) * 45
        if abs(((float(sh.get("axis_deg", -999)) - mid + 180) % 360) - 180) > float(v.get("shadow_axis_tol_deg", 10)):
            rep.err(f"slice_05 dial_shadow.axis_deg {sh.get('axis_deg')}: off the middle of sector "
                    f"{v.get('shadow')} ({mid}°) by more than {v.get('shadow_axis_tol_deg')}° (6.12a п. 3)")
        if float(sh.get("width_deg", 999)) >= float(v.get("shadow_max_width_deg", 20)):
            rep.err(f"slice_05 dial_shadow.width_deg {sh.get('width_deg')} ≥ {v.get('shadow_max_width_deg')}° "
                    f"(the shadow would touch the next sector, 6.12a п. 3)")
    # 6.12a п. 4: the rings are read only by MAZE-03 (screen) and CHAP-01 (via the answer) — no other key points there
    for pid, e in vals.items():
        if pid in ("PZ-MAZE-03", "PZ-CHAP-01") or not isinstance(e, dict):
            continue
        if "PZ-MAZE-03" in repr(e):
            rep.err(f"values/{prof}.yaml {pid}: refers to PZ-MAZE-03 — the rings stay hidden before stage 2 (6.12a п. 4)")


# 6.12a п. 4 (v0.4): the texts that must not give away the rings — lines / string keys by pattern
HIDDEN_TEXT_IDS = (r"DLG-MAZE-1\d*", r"DLG-CHAP-0\d*", r"HINT-NAV-MAZE03-.*", r"HINT-NAV-CHAP01-.*", r"FB-MAZE03-.*",
                   r"FB-CHAP01-.*", r"LOGIC-MAZE-03", r"LOGIC-CHAP-01", r"doc\.maze\..*", r"doc\.work\..*",
                   r"doc\.chap\..*", r"doc\.path004.*", r"card\.cl_chapel_code.*", r"nb\.clue\.cl_chapel_code\..*",
                   r"card\.cl_signs.*", r"nb\.clue\.cl_signs.*", r"goal\.g17", r"q\.gnomon", r"q\.chapel",
                   r"snap\.(maze|work|chap)_.*", r"snap\.painting.*")
NW_WORDS = {"ru": r"северо-?запад\w*|\bСЗ\b", "en": r"north-?west\w*|\bNW\b"}


def _name_re(name: str) -> str:
    """A sign's name in any case form: «Луна» → «Лун» + up to 3 letters, «Ключ» → «Ключ» + up to 3."""
    stem = name[:-1] if len(name) > 3 and name[-1].lower() in "аяоеыиуюь" else name
    return r"\b" + re.escape(stem) + r"\w{0,3}\b"


def hidden_ring_hits(text: str, lang: str, code: list[str], names: dict) -> str:
    """«Contains» (6.12a п. 4): the whole code, or a sign of the inner / middle ring next to the NW sector."""
    fl = re.IGNORECASE | re.UNICODE
    has = [bool(re.search(_name_re(names.get((c, lang), c)), text, fl)) for c in code]
    if all(has):
        return f"names the whole code {code}"
    if re.search(NW_WORDS[lang], text, fl) and (has[0] or has[1]):
        return f"ties a ring sign of {code[:2]} to the NW sector"
    return ""


def check_rings_hidden(d, rep, prof, vals, signs) -> None:
    st = d.get("strings") or {}
    names = {(str(s["id"]), lang): str((st.get(f"sign.{s['id']}") or {}).get(lang) or s["id"])
             for s in signs for lang in ("ru", "en")}
    pats = [re.compile(x + "$") for x in HIDDEN_TEXT_IDS]
    texts = [(k, lang, str(ln.get(f"text_{lang}") or "")) for k, ln in (d.get("lines") or {}).items()
             for lang in ("ru", "en") if any(pt.match(k) for pt in pats)]
    texts += [(k, lang, str(v.get(lang) or "")) for k, v in st.items() if isinstance(v, dict)
              for lang in ("ru", "en") if any(pt.match(k) for pt in pats)]
    for lvl in LEVELS:
        code = chap01_code(vals, lvl)
        if len(code) != 3:
            continue
        for k, lang, t in texts:
            why = hidden_ring_hits(t, lang, code, names)
            if why:
                rep.err(f"{k}.{lang} ({prof} {lvl}): {why} — the rings stay hidden before MAZE-03 stage 2 (6.12a п. 4)")


def check_chap01(d, rep, prof, vals, signs) -> None:
    ids = {str(s["id"]) for s in signs}
    seqs = _sign_seqs(vals, ids)
    for lvl in LEVELS:
        v = values(vals, "PZ-CHAP-01", lvl)
        w = f"values/{prof}.yaml PZ-CHAP-01.{lvl}"
        if "answer" in v or "code" in v:
            rep.err(f"{w}: keeps a code of its own — it is PZ-MAZE-03.answer (11.2 п. 6)")
        if int(v.get("rings", 0)) != 3 or list(v.get("order") or []) != ["inner", "middle", "outer"]:
            rep.err(f"{w}: rings 3, order [inner, middle, outer] (11.2 п. 6)")
        code = chap01_code(vals, lvl)
        if len(code) != 3 or any(x not in ids for x in code):
            rep.err(f"{w}.code_from → {code}: 3 signs")
        if v.get("check") not in ("each", "end") or (lvl == "easy") != (v.get("check") == "each"):
            rep.err(f"{w}.check: Л each, Н/С end (6.7)")
        for k2, s2 in seqs.items():
            if k2.split(".")[0] in ZONE5_PUZZLES:
                continue
            why = code_clash(code, s2)
            if why:
                rep.err(f"{w}: the code {code} vs {k2} {s2}: {why} (6.12a п. 5, 11.2 п. 11)")
        st = list(v.get("start") or [])
        if len(st) != 3 or any(x not in ids for x in st):
            rep.err(f"{w}.start {st}: the sign under the line of each ring at first sight, 3 signs (v0.4)")
        elif any(a == b for a, b in zip(st, code)):
            rep.err(f"{w}.start {st}: a ring starts on its answer {code} — the code would be read off the door "
                    f"(6.12a п. 4)")


def check_chap03(d, rep, prof, vals, signs) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-CHAP-03", lvl)
        w = f"values/{prof}.yaml PZ-CHAP-03.{lvl}"
        want = chap02_slab_order(values(vals, "PZ-CHAP-02", lvl))
        if list(v.get("answer") or []) != want:
            rep.err(f"{w}.answer {v.get('answer')} ≠ the glints along the line {want} (11.2 п. 8)")
        n = len(want)
        space = 1
        for i in range(n):
            space *= 8 - i
        if lvl != "easy" and space < 300:
            rep.err(f"{w}: space {space} < 300 (11.2 п. 8)")
        if (lvl == "easy") != (v.get("check") == "each"):
            rep.err(f"{w}.check: Л each, Н/С end (6.9)")


def check_item_gates(d, rep, prof, vals) -> None:
    for pid in ZONE5_PUZZLES:
        for lvl in LEVELS:
            v = values(vals, pid, lvl)
            if bool(v.get("item_gate")) != (pid in ITEM_GATES):
                rep.err(f"values/{prof}.yaml {pid}.{lvl}.item_gate: only {', '.join(ITEM_GATES)} (11.2 п. 14)")
            if pid in ITEM_GATES and not str(v.get("item", "")).startswith("IT-"):
                rep.err(f"values/{prof}.yaml {pid}.{lvl}.item: the item that opens it")


# ------------------------------------------------------------ 11.2 п. 10, v0.3: Ida's surname and kinship (C5)

def forbidden_hits(fw: dict, ident: str, lang: str, text: str) -> list[str]:
    """The rules of world/forbidden_words.yaml (texts 13) one field breaks — every field on its own (13.4)."""
    # the allow list takes shell patterns (zone 6: «pz.case03.*», «DLG-IDAC-*» — slice-06-texts.md 14.3)
    if not text or any(fnmatch.fnmatchcase(ident, a) for a in (fw.get("allow") or [])):
        return []
    fl = re.IGNORECASE | re.UNICODE
    out = [f"«{r}»" for r in ((fw.get("any") or {}).get(lang) or []) if re.search(r, text, fl)]
    # rules of some fields only (zone 6, texts 14.2 п. 2: the letters and Ida's draft)
    for k in fw.get("keys") or []:
        if any(fnmatch.fnmatchcase(ident, pat) for pat in k.get("keys") or []):
            out += [f"«{r}»" for r in ((k.get("any") or {}).get(lang) or []) if re.search(r, text, fl)]
    for t in fw.get("together") or []:
        if t.get("lang") == lang and re.search(t["a"], text, fl) and re.search(t["b"], text, fl):
            out.append(f"«{t['a']}» + «{t['b']}»")
    return out


def check_forbidden(d, rep) -> None:
    fw = d.get("forbidden_words") or {}
    if not fw:
        rep.err("world/forbidden_words.yaml: no list (slice-05-spec 11.2 п. 10, texts 13)")
        return
    for lid, ln in (d.get("lines") or {}).items():
        for lang in ("ru", "en"):
            h = forbidden_hits(fw, lid, lang, str(ln.get(f"text_{lang}") or ""))
            if h:
                rep.err(f"line {lid} text_{lang}: {', '.join(h)} — Ida's surname / kinship before her confession "
                        f"(texts 13)")
    for k, v in (d.get("strings") or {}).items():
        if not isinstance(v, dict):
            continue
        for lang in ("ru", "en"):
            h = forbidden_hits(fw, k, lang, str(v.get(lang) or ""))
            if h:
                rep.err(f"string {k}.{lang}: {', '.join(h)} — Ida's surname / kinship before her confession "
                        f"(texts 13)")


def check_rule_texts(d, rep) -> None:
    """11.2 п. 15 (v0.3), the strings' part: the two rule inscriptions exist in RU and EN; MAZE-03 has no «read»
    keys (the dial is read from the shadow, not from a text)."""
    st = d.get("strings") or {}
    for k in ("doc.maze.guards", "doc.chap.altar"):
        v = st.get(k) or {}
        if not (v.get("ru") and v.get("en")):
            rep.err(f"strings: {k} RU/EN — the rule inscription of its screen (11.2 п. 15)")
    for k in st:
        if k.startswith("doc.maze.engraving.read."):
            rep.err(f"strings: {k} — MAZE-03 has no «read» keys (11.2 п. 15)")


def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE5_PUZZLES):
            continue
        # the engine's fall-back: an ID missing in the profile is read from test
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_05.yaml → d["slice5"] (11.1). Its events and world join when the blockout (A) lands."""
    p = data_dir / "slices" / "slice_05.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice5"] = raw.get("slice") or {}
    # its events and debug start points join the common lists (as zone 4, zone4_data.extend_load)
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
        for sp in (d["slice5"].get("debug") or {}).get(key, []) or []:
            if sp.get("id") not in known:
                lst.append(sp)
    fw = data_dir / "world" / "forbidden_words.yaml"
    d["forbidden_words"] = ((yaml.safe_load(fw.read_text(encoding="utf-8")) or {}).get("forbidden") or {}) \
        if fw.exists() else {}


def check(d: dict, rep, check_line=None) -> dict:
    sg = d.get("signs") or {}
    signs = list(sg.values()) if isinstance(sg, dict) else sign_table(sg)
    if not signs:
        return {}
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE5_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE5_PUZZLES):
        rep.err("values/release.yaml: no zone 5 values (spec 10.2)")
    for prof, vals in _profiles(d):
        check_work01(d, rep, prof, vals, signs)
        check_work03(d, rep, prof, vals, signs)
        check_maze02(d, rep, prof, vals, signs, test_vals)
        check_maze03(d, rep, prof, vals, signs)
        check_chap01(d, rep, prof, vals, signs)
        check_rings_hidden(d, rep, prof, vals, signs)
        check_chap02(d, rep, prof, vals, signs)
        check_chap03(d, rep, prof, vals, signs)
        check_chap04(d, rep, prof, vals, signs)
        check_item_gates(d, rep, prof, vals)
        check_codes(d, rep, prof, vals, signs)
    check_forbidden(d, rep)
    check_rule_texts(d, rep)
    check_flow(d, rep)
    return {}


def check_flow(d: dict, rep) -> None:
    """The engine side of zone 5: every puzzle node names a built screen (Zone5PuzzleScreen), the «Сад» sheet's overlays
    and the morning frame exist, the Ida scene and the end name real events."""
    assets = Path(__file__).resolve().parents[1] / "assets"
    for n in d.get("progression", {}).get("nodes", []) or []:
        if n.get("zone") == 5 and n.get("kind") == "puzzle" and n.get("screen") not in ZONE5_SCREENS:
            rep.err(f"{n.get('id')}: zone-5 screen '{n.get('screen')}' is not built (Zone5PuzzleScreen: {', '.join(ZONE5_SCREENS)})")
    s5 = d.get("slice5") or {}
    for ov in s5.get("map_overlays", []) or []:
        img = str(ov.get("image", ""))
        if not any((assets / "map" / f"{img}.{ext}").exists() for ext in ("png", "webp", "jpg")):
            rep.err(f"slice_05 map_overlays: assets/map/{img} is missing")
    frame = str(((s5.get("enter") or {}).get("scene") or {}).get("frame", ""))
    if frame and not any((assets / k / f"{frame}.{ext}").exists() or (assets / "placeholder" / k / f"{frame}.png").exists()
                         for k in ("cu", "intro", "scenes") for ext in ("png", "jpg", "webp")):
        rep.warn(f"slice_05 enter: the morning frame '{frame}' has no picture yet (the scene plays over a dark screen)")
    lunch = (s5.get("end") or {}).get("lunch") or {}
    lf = str(lunch.get("frame", ""))
    if lf and not any((assets / "cu" / f"{lf}.{ext}").exists() for ext in ("png", "jpg", "webp")):
        rep.warn(f"slice_05 end.lunch: the lunch frame '{lf}' has no picture yet (the frame plays over a dark screen)")
    if not d.get("events"):
        return                       # a partial load (tools/test_zone5_solvers.py): no world to check against
    for key in ("ida_scene", "end"):
        ev = str((s5.get(key) or {}).get("event", ""))
        if ev and ev not in d.get("events", {}) and not any(n.get("id") == ev for n in d.get("progression", {}).get("nodes", []) or []):
            rep.err(f"slice_05 {key}: event {ev} is unknown")


# ====================================================================== report

def _load_signs(data_dir: Path) -> list[dict]:
    return sign_table(yaml.safe_load((data_dir / "world" / "signs.yaml").read_text(encoding="utf-8")))


def report(data_dir: Path) -> int:
    signs = _load_signs(data_dir)
    test = yaml.safe_load((data_dir / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    for prof in ("test", "release"):
        vals = dict(test)
        vals.update(yaml.safe_load((data_dir / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
        print(f"== {prof}")
        for lvl in LEVELS:
            w3 = values(vals, "PZ-WORK-03", lvl)
            c2 = values(vals, "PZ-CHAP-02", lvl)
            c4 = values(vals, "PZ-CHAP-04", lvl)
            m2 = values(vals, "PZ-MAZE-02", lvl)
            m3 = values(vals, "PZ-MAZE-03", lvl)
            pl = maze03_placements(m3, signs)
            print(f"  {lvl}: WORK-01 {work01_code(vals, lvl)}; WORK-03 {work03_decode(w3.get('strip'))[0]} → "
                  f"{work03_signs(w3, signs)}; CHAP-02 cells {chap02_cells(vals, c2, lvl)} → slabs along the line "
                  f"{chap02_slab_order(c2)}; CHAP-04 space {chap04_space(c4, signs)}")
            print(f"    MAZE-02 targets {maze02_targets(m2, signs)} turns {maze02_solve(m2, signs)}; MAZE-03 "
                  f"placements {len(pl)}, code {maze03_code(m3, pl[0]) if len(pl) == 1 else '—'}; "
                  f"CHAP-01 {chap01_code(vals, lvl)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    data_dir = Path(__file__).resolve().parent.parent / "data"
    return report(data_dir) if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
