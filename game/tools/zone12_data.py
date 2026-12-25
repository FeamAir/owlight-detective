#!/usr/bin/env python3
"""Zone 12 «Башня: Тихая камера и механизм» (docs/levels/slice-12-spec.md v0.2, 6, 10, 11.2; brief 85): solvers and
data_build checks.

    python3 game/tools/zone12_data.py --report         # the solvers over values/test.yaml and release.yaml

The same rules in GDScript: scripts/core/zone12_puzzles.gd (Zone12Puzzles) — tests/test_zone12.gd compares both on
the values.
"""
from __future__ import annotations

import argparse
import copy
import itertools
import re
import sys
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402

LEVELS = ("easy", "normal", "hard")
GAME = Path(__file__).resolve().parent.parent
ZONE12_PUZZLES = ("PZ-QUIET-01", "PZ-QUIET-02", "PZ-MECH-01", "PZ-MECH-02", "PZ-MECH-03", "PZ-MECH-04", "PZ-MECH-05")
ZONE12_SCREENS = ("quiet_door", "quiet_wall", "mech_frame", "mech_lever", "mech_panel", "mech_clock", "mech_bells")
MIN_SPACE = 300
SIGNS = ("owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave")      # signs.yaml numbers 1–8
RIGHT = {12: "up", 6: "down", 3: "right", 9: "left"}                               # the right hand (6.3)
LEVER_DIRS = ("up", "down")
WHEEL_DIRS = ("right", "left")
COLOR_SHAPE = {"red": "circle", "yellow": "square", "green": "triangle", "blue": "diamond", "white": "hexagon"}
# 6.1–6.8: the spec's table of sizes by level
Q02_ACTIONS = {"easy": 3, "normal": 4, "hard": 5}
Q02_LINES = {"easy": 3, "normal": 6, "hard": 8}           # lines before the end
Q02_CROSSED = {"easy": 0, "normal": 2, "hard": 3}
M01_STAGES = {"easy": 4, "normal": 6, "hard": 7}
M01_TRAY = {"easy": 3, "normal": 6, "hard": 7}
M03_SIZE = {"easy": (3, 1, (1,)), "normal": (5, 2, (2,)), "hard": (6, 2, (3, 4))}   # levers, wheels, links (v0.4: С 3 + a decoy in test)
KEYS = 5

values = z10.values


def _sign_of(n: int) -> str | None:
    return SIGNS[n - 1] if 1 <= int(n) <= len(SIGNS) else None


# ================================================================ PZ-QUIET-01 «Дверь Тихой камеры» (6.1)

def quiet01_answer(vals: dict, lvl: str = "normal") -> list[str]:
    """The base of IT-OWL is read from below, clockwise from the notch: on the door (seen from above) it runs the
    other way — clockwise from the beak [s1, s4, s3, s2]."""
    s = [str(x) for x in values(vals, "IT-OWL", lvl).get("owl_base_signs") or []]
    return [s[0], s[3], s[2], s[1]] if len(s) == 4 else []


def quiet01_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    v = values(vals, "PZ-QUIET-01", lvl)
    base = [str(x) for x in values(vals, "IT-OWL", lvl).get("owl_base_signs") or []]
    if "answer" in v:
        out.append("answer is taken from IT-OWL.all.owl_base_signs — not duplicated (10.1)")
    if len(base) != 4 or len(set(base)) != 4 or not set(base) <= set(SIGNS):
        out.append(f"IT-OWL.owl_base_signs {base}: four different signs (LL-1)")
        return out
    if quiet01_answer(vals, lvl) == base:
        out.append("the door's order = the base as it is (the trap must differ)")
    if int(v.get("discs", 4)) != 4:
        out.append("four discs")
    want = {"easy": "top", "normal": "bottom", "hard": "inventory"}[lvl]
    if str(v.get("source_view", "")) != want:
        out.append(f"source_view {v.get('source_view')!r} ≠ {want!r} (6.1)")
    if lvl != "easy" and len(SIGNS) ** 4 < MIN_SPACE:
        out.append("space < 300")
    return out


# ================================================================ PZ-QUIET-02 «Записки на стене» (6.3)

def parse_line(ln) -> dict:
    a = list(ln) if isinstance(ln, (list, tuple)) else [ln]
    crossed = len(a) > 2 and str(a[2]).lower() == "x"
    return {"l": int(a[0]), "r": int(a[1]) if len(a) > 1 else None, "x": crossed}


def quiet02_decode(lines: list, trap: str = "") -> dict:
    """The rules 6.3: 1) a crossed line does not count; 2) [11, 11] right after a crossed line brings it back and is
    no action; 3) a left hand on 11 is the sign of the last counted line; 4) 12 ends. trap: "a" — every crossed line
    dropped; "b" — [11, 11] is an action of its own (the sign and the action of the last counted line), the crossed
    line stays out; "c" — the sign for «11» from the line just above it, crossed or not.
    {actions: [[sign, dir]…], confirmed: [i…], ignored: [i…], eleven_after_crossed: bool, ok, why}"""
    L = [parse_line(x) for x in lines]
    acts, conf, ign = [], [], []
    last = None                                   # the last counted line's sign (rule 3)
    prev_sign = None                              # the sign of the line above, crossed or not (trap c)
    eleven_after = False
    i = 0
    while i < len(L):
        ln = L[i]
        if ln["l"] == 12 and ln["r"] is None:
            return {"actions": acts, "confirmed": conf, "ignored": ign, "eleven_after_crossed": eleven_after,
                    "ok": True, "why": "", "end": i}
        if ln["x"]:
            nxt = L[i + 1] if i + 1 < len(L) else None
            confirmed = nxt is not None and nxt["l"] == 11 and nxt["r"] == 11 and not nxt["x"]
            sign = _sign_of(ln["l"]) if ln["l"] != 11 else (last if trap != "c" else prev_sign)
            if confirmed and trap not in ("a", "b"):
                if sign is None or ln["r"] not in RIGHT:
                    return {"ok": False, "why": f"line {i}: confirmed line unreadable", "actions": acts}
                acts.append([sign, RIGHT[ln["r"]]])
                last = sign
                conf.append(i)
                prev_sign = sign
                i += 2
                continue
            ign.append(i)
            if nxt is not None and nxt["l"] == 11 and not (nxt["r"] == 11):
                eleven_after = True
            prev_sign = sign if sign is not None else prev_sign
            i += 1
            continue
        if ln["l"] == 11 and ln["r"] == 11:
            if trap == "b" and last is not None and acts:
                acts.append(list(acts[-1]))
                i += 1
                continue
            if trap == "a":
                i += 1
                continue
            return {"ok": False, "why": f"line {i}: [11, 11] not right after a crossed line", "actions": acts}
        sign = (last if trap != "c" else prev_sign) if ln["l"] == 11 else _sign_of(ln["l"])
        if sign is None or ln["r"] not in RIGHT:
            return {"ok": False, "why": f"line {i}: {lines[i]} unreadable", "actions": acts}
        acts.append([sign, RIGHT[ln["r"]]])
        last = sign
        prev_sign = sign
        i += 1
    return {"ok": False, "why": "no end (12)", "actions": acts}


def quiet02_faults(v: dict, lvl: str) -> list[str]:
    out = []
    lines = v.get("lines") or []
    ans = [[str(a), str(b)] for a, b in (v.get("answer") or [])]
    d = quiet02_decode(lines)
    if not d["ok"]:
        return [f"lines do not decode: {d['why']}"]
    if d["actions"] != ans:
        out.append(f"decoded {d['actions']} ≠ answer {ans} (spec 11.2 п. 3)")
    if len(ans) != Q02_ACTIONS[lvl]:
        out.append(f"{len(ans)} actions, the spec has {Q02_ACTIONS[lvl]}")
    body = [parse_line(x) for x in lines][:d.get("end", 0)]
    if len(body) != Q02_LINES[lvl]:
        out.append(f"{len(body)} lines before the end, the spec has {Q02_LINES[lvl]} (6.3)")
    crossed = [i for i, b in enumerate(body) if b["x"]]
    if len(crossed) != Q02_CROSSED[lvl]:
        out.append(f"{len(crossed)} crossed lines, the spec has {Q02_CROSSED[lvl]}")
    if lvl != "easy" and len(d["confirmed"]) != 1:
        out.append(f"{len(d['confirmed'])} confirmed lines (one, 6.3)")
    for t in (("a", "b") if lvl != "easy" else ()) + (("c",) if lvl == "hard" else ()):   # easy: nothing crossed
        td = quiet02_decode(lines, t)
        if td.get("ok") and td["actions"] == ans:
            out.append(f"the trap ({t}) gives the answer too (spec 11.2 п. 3)")
    if lvl == "hard" and not d["eleven_after_crossed"]:
        out.append("no «11» right after an unconfirmed crossed line (trap c, 6.3)")
    for e in v.get("erased") or []:
        if int(e) not in d["ignored"]:
            out.append(f"erased line {e} is not an unconfirmed crossed line (6.3 [РЕШЕНИЕ ЛД])")
    if lvl != "easy" and (len(SIGNS) * 4) ** len(ans) < MIN_SPACE:
        out.append("space < 300")
    for s, a in ans:
        if s not in SIGNS or a not in RIGHT.values():
            out.append(f"answer step {[s, a]}: unknown sign / action")
    return out


# ================================================================ PZ-MECH-01 «Передача от котельной» (6.4)

def mech01_drive(vals: dict, lvl: str) -> str:
    return str((values(vals, "PZ-BOIL-01", lvl).get("tower") or {}).get("dir", ""))


def mech01_answer(drive: str, pawls: list) -> list[str]:
    """Coupling i is «через шестерню» (I) when the direction after stage i differs from the one before it."""
    out, prev = [], drive
    for p in pawls:
        out.append("I" if str(p) != prev else "D")
        prev = str(p)
    return out


def mech01_wheel(gap: dict) -> int:
    return 2 * int(gap.get("d", 0)) - int(gap.get("z1", 0))


def mech01_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    v = values(vals, "PZ-MECH-01", lvl)
    drive = mech01_drive(vals, lvl)
    pawls = [str(p) for p in v.get("pawls") or []]
    if drive not in ("cw", "ccw"):
        out.append(f"PZ-BOIL-01.{lvl}.tower.dir {drive!r} (cw / ccw)")
    if "drive" in v:
        out.append("drive is taken from PZ-BOIL-01.<lvl>.tower.dir — not duplicated (10.1)")
    if len(pawls) != M01_STAGES[lvl] or not set(pawls) <= {"cw", "ccw"}:
        out.append(f"pawls {pawls}: {M01_STAGES[lvl]} of cw / ccw")
    ans = [str(a) for a in v.get("answer") or []]
    if mech01_answer(drive, pawls) != ans:
        out.append(f"answer {ans} ≠ couplings from the drive and the pawls {mech01_answer(drive, pawls)} (11.2 п. 4)")
    main = str(v.get("main", ""))
    if pawls and main != pawls[-1]:
        out.append(f"main shaft arrow {main} ≠ the last stage {pawls[-1]}")
    hid = v.get("hidden")
    if lvl == "hard":
        if hid is None or int(hid) != len(pawls):
            out.append(f"hidden {hid}: the covered ratchet is the last one (10.3, 11.2 п. 4)")
        if bool(v.get("drive_arrow", True)):
            out.append("hard: no arrow on the shaft D (grease, 6.4)")
    elif hid is not None:
        out.append("a covered ratchet only on hard")
    gap = v.get("gap") or {}
    need = mech01_wheel(gap)
    tray = [int(t) for t in v.get("tray") or []]
    if tray.count(need) != 1:
        out.append(f"the tray {tray} holds {tray.count(need)} wheel(s) 2d − z₁ = {need} (one, 11.2 п. 4)")
    if int(gap.get("d", 0)) == int(gap.get("z1", 0)):
        out.append("d = z₁: the wheel z = d would fit (the trap must differ)")
    if len(tray) != M01_TRAY[lvl]:
        out.append(f"{len(tray)} wheels in the tray, the spec has {M01_TRAY[lvl]}")
    if lvl != "easy" and 2 ** len(pawls) * len(tray) < MIN_SPACE:
        out.append(f"space {2 ** len(pawls) * len(tray)} < 300")
    return out


# ================================================================ PZ-MECH-04 «Башенные часы» (6.6)

def mech04_answer(vals: dict, lvl: str = "normal") -> tuple[int, int]:
    """found_at of the cutting on a 12-hour face: (hour 1–12, minute)."""
    s = str(values(vals, "DOC-CLIP-001", lvl).get("found_at", ""))
    h, m = (int(x) for x in s.split(":"))
    h12 = h % 12
    return (12 if h12 == 0 else h12, m)


def mech04_faults(vals: dict, lvl: str, other: dict | None) -> list[str]:
    out = []
    v = values(vals, "PZ-MECH-04", lvl)
    if "answer" in v:
        out.append("answer is taken from DOC-CLIP-001.all.found_at — not duplicated (10.1)")
    try:
        h, m = mech04_answer(vals, lvl)
    except ValueError:
        return ["DOC-CLIP-001.all.found_at is not HH:MM"]
    fa = str(values(vals, "DOC-CLIP-001", lvl).get("found_at", ""))
    if int(fa.split(":")[0]) == h:
        out.append(f"found_at {fa}: the 12-hour trap needs an hour past noon (6.6)")
    if str(v.get("start", "12:00")) == f"{h}:{m:02d}":
        out.append("the start position is the answer")
    want = {"easy": "setting_numerals", "normal": "setting_marks", "hard": "back_mirrored"}[lvl]
    if str(v.get("dial", "")) != want:
        out.append(f"dial {v.get('dial')!r} ≠ {want!r} (6.6)")
    if other is not None and str(values(other, "DOC-CLIP-001", lvl).get("found_at", "")) == fa:
        out.append(f"found_at {fa} is the same in test and release (decision 85: release '16:50')")
    return out


# ================================================================ PZ-MECH-03 «Режим „замок“» (6.7)

def _pairs(a) -> list[tuple[str, str]]:
    return [(str(x[0]), str(x[1])) for x in a or []]


def panel(v: dict) -> dict:
    levers = dict(_pairs(v.get("levers")))
    wheels = dict(_pairs(v.get("wheels")))
    links = [{"by": tuple(str(x) for x in l["by"]), "moves": tuple(str(x) for x in l["moves"])} for l in v.get("links") or []]
    stops = [{"sign": str(s["sign"]), "when": dict(s["when"])} for s in v.get("stops") or []]
    return {"levers": levers, "wheels": wheels, "links": links, "stops": stops}


def panel_start(p: dict) -> dict:
    return {**{s: 0 for s in p["levers"]}, **{s: 0 for s in p["wheels"]}}


def _held(p: dict, st: dict, sign: str) -> bool:
    for s in p["stops"]:
        if s["sign"] != sign:
            continue
        w = s["when"]
        ws = str(w.get("sign"))
        if "clicks" in w and int(st.get(ws, 0)) >= int(w["clicks"]):
            return True
        if bool(w.get("moved", False)) and int(st.get(ws, 0)) >= 1 and ws in p["levers"]:
            return True
    return False


def panel_move(p: dict, st: dict, sign: str) -> tuple[dict, list]:
    """The player moves a lever (one way, once — a ratchet) or clicks a wheel (one way, up to 3). The linkage of a
    lever moved — or of a wheel, at each click (v0.4) — pushes its target into the link's direction unless a stop
    holds it (a lever pushed back to the start may be moved again by hand). → (new state, [(sign, pos) pushed])."""
    st = dict(st)
    pushed = []
    if sign in p["levers"]:
        if st[sign] >= 1:
            return st, pushed
        st[sign] = 1
        first = (sign, p["levers"][sign])
    elif sign in p["wheels"]:
        if st[sign] >= 3:
            return st, pushed
        st[sign] += 1
        first = (sign, p["wheels"][sign])
    else:
        return st, pushed
    queue = [first]
    seen = set()
    while queue:
        s, d = queue.pop(0)
        for ln in p["links"]:
            if ln["by"] != (s, d) or (s, d) in seen:
                continue
            t, td = ln["moves"]
            if t not in p["levers"] or _held(p, st, t):
                continue
            pos = 1 if td == p["levers"][t] else 0
            if st[t] != pos:
                st[t] = pos
                pushed.append((t, pos))
                if pos == 1:
                    queue.append((t, td))
        seen.add((s, d))
    return st, pushed


def panel_target(p: dict, steps: list) -> dict:
    t = panel_start(p)
    for s, a in steps:
        if s in p["levers"]:
            t[s] = 1
        elif s in p["wheels"]:
            t[s] += 1
    return t


def panel_run(p: dict, order: list) -> tuple[dict, int]:
    st = panel_start(p)
    n = 0
    for s in order:
        st, pushed = panel_move(p, st, s)
        n += len(pushed)
    return st, n


def mech03_orders(p: dict, steps: list) -> list[tuple]:
    want = panel_target(p, steps)
    seq = [s for s, _ in steps]
    return [o for o in sorted(set(itertools.permutations(seq))) if panel_run(p, list(o))[0] == want]


def _lcs(a: list, b: list) -> int:
    t = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            t[i + 1][j + 1] = t[i][j] + 1 if x == y else max(t[i][j + 1], t[i + 1][j])
    return t[-1][-1]


def mech03_constraints(p: dict, steps: list) -> int:
    """The ordering fixes («поправки», 11.2 п. 6, v0.4): the fewest steps to move — the list's length minus the
    longest common subsequence of the list and a right order, the best of the right orders."""
    seq = [s for s, _ in steps]
    orders = mech03_orders(p, steps)
    if not orders:
        return 0
    return len(seq) - max(_lcs(seq, list(o)) for o in orders)


def mech03_single_moves(p: dict, steps: list) -> list[list]:
    """The orders one step's move away from the list (a step taken out and put elsewhere, n·(n−1)) that set the panel."""
    seq = [s for s, _ in steps]
    want = panel_target(p, steps)
    out = []
    for i in range(len(seq)):
        rest = seq[:i] + seq[i + 1:]
        for j in range(len(seq)):
            o = rest[:j] + [seq[i]] + rest[j:]
            if o != seq and panel_run(p, o)[0] == want:
                out.append(o)
    return out


def mech03_faults(vals: dict, lvl: str) -> list[str]:
    out = []
    v = values(vals, "PZ-MECH-03", lvl)
    p = panel(v)
    steps = [(str(a), str(b)) for a, b in values(vals, "PZ-QUIET-02", lvl).get("answer") or []]
    if "target" in v:
        out.append("target is PZ-QUIET-02.<lvl>.answer — not duplicated (10.1)")
    nl, nw, nk = M03_SIZE[lvl]
    if (len(p["levers"]), len(p["wheels"])) != (nl, nw) or len(p["links"]) not in nk:
        out.append(f"{len(p['levers'])} levers / {len(p['wheels'])} wheels / {len(p['links'])} links, the spec has "
                   f"{nl} / {nw} / {nk} (6.7)")
    for s, d in p["levers"].items():
        if d not in LEVER_DIRS:
            out.append(f"lever {s}: {d} (up / down)")
    for s, d in p["wheels"].items():
        if d not in WHEEL_DIRS:
            out.append(f"wheel {s}: {d} (right / left)")
    if set(p["levers"]) & set(p["wheels"]):
        out.append("a sign on a lever and a wheel both")
    for s, a in steps:
        if a in LEVER_DIRS and p["levers"].get(s) != a:
            out.append(f"step [{s}, {a}]: no lever {s} going {a} (10.3)")
        if a in WHEEL_DIRS and p["wheels"].get(s) != a:
            out.append(f"step [{s}, {a}]: no wheel {s} turning {a} (10.3)")
    for ln in p["links"]:
        own = {**p["levers"], **p["wheels"]}
        if own.get(ln["by"][0]) != ln["by"][1]:
            out.append(f"link {ln['by']}: not a lever's or a wheel's own move")
        if ln["moves"][0] not in p["levers"]:
            out.append(f"link → {ln['moves']}: not a lever")
    if out:
        return out
    seq = [s for s, _ in steps]
    want = panel_target(p, steps)
    if panel_run(p, seq)[0] == want:
        out.append("the list as it is sets the panel (it must break, 6.7)")
    orders = mech03_orders(p, steps)
    if not orders:
        out.append("no order of the list sets the panel (11.2 п. 6)")
    fixes = mech03_constraints(p, steps)
    if lvl == "hard" and fixes < 2:
        out.append(f"{fixes} ordering fix(es) on hard (≥ 2, 11.2 п. 6, v0.4)")
    if lvl != "hard" and orders and fixes != 1:
        out.append(f"{fixes} ordering fixes on {lvl} (1, 11.2 п. 6, v0.4)")
    if lvl == "hard" and mech03_single_moves(p, steps):
        out.append(f"one step's move sets the panel: {mech03_single_moves(p, steps)[0]} (11.2 п. 6, v0.4)")
    space = 2 ** len(p["levers"]) * 4 ** len(p["wheels"])
    if lvl != "easy" and space < MIN_SPACE:
        out.append(f"space {space} < 300")
    cased = [int(i) for i in v.get("cased") or []]
    if lvl == "hard":
        # v0.4 (6.7): the casing hides exactly the wheel's link; its plate tells it in signs
        wl = [k for k, ln in enumerate(p["links"]) if ln["by"][0] in p["wheels"]]
        if len(wl) != 1 or cased != wl:
            out.append(f"cased {cased}: exactly the one link from a wheel {wl} (6.7, v0.4)")
    elif cased:
        out.append("a casing only on hard")
    return out


# ================================================================ PZ-MECH-05 «Колокола» (6.8)

def melody_colors(vals: dict, lvl: str = "normal") -> list[str]:
    return [str(n[0]) for n in values(vals, "PZ-HALL-01", lvl).get("melody") or []]


def mech05_answer(vals: dict, lvl: str) -> list[int]:
    keys = [str(k) for k in values(vals, "PZ-MECH-05", lvl).get("keys") or []]
    return [keys.index(c) + 1 if c in keys else 0 for c in melody_colors(vals, lvl)]


def bells_ring(keys: list, shift: int) -> list:
    """The bells round the belfry, from the bell over the stair (position 0) clockwise seen from below (6.8, v0.3):
    handle k rings bell (k + shift) mod 5 — bells[(k + shift) mod 5] = keys[k]."""
    n = len(keys)
    out = [""] * n
    for k in range(n):
        out[(k + shift) % n] = keys[k]
    return out


# 6.8 / 10.1 (v0.3): the handles' marks and the wires by level
M05_LOOK = {"easy": ("shape", "visible"), "normal": ("none", "visible"), "hard": ("none", "boxed")}


def mech05_faults(vals: dict, lvl: str, other: dict | None = None) -> list[str]:
    """11.2 п. 7 (v0.3). `other` — the other profile's values (release vs test): the shift differs on Н and С."""
    out = []
    v = values(vals, "PZ-MECH-05", lvl)
    keys = [str(k) for k in v.get("keys") or []]
    mel = melody_colors(vals, lvl)
    if len(keys) != KEYS or len(set(keys)) != KEYS or not set(keys) <= set(COLOR_SHAPE):
        out.append(f"keys {keys}: five different bell colours (9.3)")
        return out
    for c in set(mel):
        if keys.count(c) != 1:
            out.append(f"melody colour {c}: on {keys.count(c)} bells (one, 11.2 п. 7)")
    ans = [int(a) for a in v.get("answer") or []]
    if ans != mech05_answer(vals, lvl):
        out.append(f"answer {ans} ≠ handles for the melody {mech05_answer(vals, lvl)} (11.2 п. 7)")
    for old in ("handles", "unmarked"):
        if old in v:
            out.append(f"{old}: gone in v0.3 (handle_marks / wires; no unmarked bells, C4 closed)")
    shift = v.get("shift")
    if not isinstance(shift, int) or not 0 <= shift < KEYS:
        out.append(f"shift {shift!r}: 0…4 (10.1)")
        return out
    if lvl == "easy" and shift != 0:
        out.append(f"shift {shift}: easy has each handle under its own bell (0)")
    if lvl != "easy" and shift == 0:
        out.append("shift 0: on normal and hard the handle is not under its bell")
    bells = [str(c) for c in v.get("bells") or []]
    if bells != bells_ring(keys, shift):
        out.append(f"bells {bells} ≠ keys turned by the shift {bells_ring(keys, shift)} (bells[(k + shift) mod 5] = keys[k])")
    marks, wires = M05_LOOK[lvl]
    if str(v.get("handle_marks", "")) != marks or str(v.get("wires", "")) != wires:
        out.append(f"handle_marks / wires {v.get('handle_marks')!r} / {v.get('wires')!r} ≠ {marks!r} / {wires!r} (6.8)")
    if bool(v.get("wiring_plate", False)) != (lvl == "hard"):
        out.append("the wiring plate on the casing — on hard only, and there always (6.8)")
    if lvl != "easy":
        # the trap: the bell hanging over a handle's place is not the one its wire rings
        pos_trap = [bells.index(c) + 1 if c in bells else 0 for c in mel]
        if pos_trap == ans:
            out.append("going by the bell over the handle gives the answer (the trap must differ)")
        if other is not None:
            os_ = values(other, "PZ-MECH-05", lvl).get("shift")
            if os_ == shift:
                out.append(f"shift {shift} is the same in test and release (10.1 / 10.2: test 2, release 3)")
    if lvl == "hard":
        # the plate is one reading: a single «лестница» mark, five points, a line from each to one handle — the mark
        #   is the only thing that fixes the turn; with five different bells only one turn matches the ring
        turns = [t for t in range(KEYS) if bells_ring(keys, (shift + t) % KEYS) == bells]
        if turns != [0]:
            out.append(f"the wiring plate reads {len(turns)} ways")
    for n in values(vals, "PZ-HALL-01", lvl).get("melody") or []:
        if COLOR_SHAPE.get(str(n[0])) != str(n[1]):
            out.append(f"melody note {n}: colour and shape disagree (9.3)")
    if lvl != "easy" and KEYS ** len(mel) < MIN_SPACE:
        out.append("space < 300")
    return out


# ================================================================ decision 73: coincidences inside a set (11.2 п. 9)

def _sign_seqs(vals: dict) -> dict:
    """Lists of signs (and of [sign, action] pairs) under the answer* / target / code / payload keys of zones 1–11."""
    out = {}
    for pid, e in vals.items():
        if not str(pid).startswith("PZ-") or pid in ZONE12_PUZZLES:
            continue
        subs = [("all", e.get("all"))] + [(k, x) for k, x in (e or {}).items() if k in LEVELS]
        for lvl, sub in subs:
            if not isinstance(sub, dict):
                continue
            for k, x in sub.items():
                if not (str(k).startswith("answer") or k in ("target", "code", "payload")) or not isinstance(x, list):
                    continue
                if len(x) >= 3 and all(str(i) in SIGNS for i in x):
                    out[f"{pid}.{lvl}.{k}"] = [str(i) for i in x]
                elif len(x) >= 3 and all(isinstance(i, list) and len(i) == 2 and str(i[0]) in SIGNS for i in x):
                    out[f"{pid}.{lvl}.{k}"] = [f"{i[0]}/{i[1]}" for i in x]
    return out


def codes_faults(vals: dict) -> list[str]:
    out = []
    ints = {k: s for k, s in z10._int_seqs(vals).items() if not k.startswith(ZONE12_PUZZLES)}
    signs = _sign_seqs(vals)
    for lvl in LEVELS:
        a5 = [int(x) for x in values(vals, "PZ-MECH-05", lvl).get("answer") or []]
        for k2, s2 in ints.items():
            if a5 == s2:
                out.append(f"PZ-MECH-05.{lvl} {a5} = {k2}")
            elif (run := z10._shares_run(a5, s2)) is not None:
                out.append(f"PZ-MECH-05.{lvl} {a5} shares {run} with {k2} {s2}")
        q2 = [f"{s}/{a}" for s, a in values(vals, "PZ-QUIET-02", lvl).get("answer") or []]
        for k2, s2 in signs.items():
            if "/" in (s2[0] if s2 else "") and (run := z10._shares_run(q2, s2)) is not None:
                out.append(f"PZ-QUIET-02.{lvl} shares {run} with {k2}")
    return out


# ================================================================ data_build: loading, checks (spec 11.2)

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_12.yaml → d["slice12"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_12.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice12"] = raw.get("slice") or {}
    for ev in raw.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            have.update(ev)
    dbg = d["slice"].setdefault("debug", {})
    own = {}
    for key in ("start_points", "test_starts"):
        lst = dbg.setdefault(key, dbg.get(key) or [])
        known = {sp.get("id") for sp in lst}
        for sp in (d["slice12"].get("debug") or {}).get(key, []) or []:
            sp = _start_from_base(sp, own, dbg, rep)
            own.setdefault(sp.get("id"), sp)
            if key == "test_starts" or sp.get("id") not in known:
                lst.append(sp)
        if key == "test_starts":
            d["slice12"].setdefault("debug", {})["test_starts"] = [s for s in lst if s.get("id") in own]


def _start_from_base(sp: dict, own: dict, dbg: dict, rep) -> dict:
    if "base" not in sp:
        return sp
    base = own.get(sp["base"]) or next((b for b in dbg.get("start_points") or [] if b.get("id") == sp["base"]), None)
    if base is None:
        rep.err(f"slice_12.yaml debug start {sp.get('id')}: base {sp['base']} unknown")
        return sp
    out = copy.deepcopy(base)
    for k, v in (sp.get("add") or {}).items():
        out[k] = list(out.get(k) or []) + [x for x in v if x not in (out.get(k) or [])]
    for k, v in sp.items():
        if k not in ("base", "add"):
            out[k] = v
    return out


def zone12_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice12") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zones 7–11): a new zone-12 viewpoint whose blockout panorama is not rendered yet."""
    if not zone12_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice12") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    s = d.get("slice12") or {}
    return asset in set(s.get("assets_new") or []) and blockout_pending(d)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    return (zone12_vp(d, vid) or zone12_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    ids = {str(l.get("id")) for l in (d.get("slice12") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE12_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def check_values(d, rep) -> None:
    profs = dict(_profiles(d))
    for prof, vals in profs.items():
        w = f"values/{prof}.yaml"
        other = profs.get("release" if prof == "test" else "test")
        for lvl in LEVELS:
            for f in quiet01_faults(vals, lvl):
                rep.err(f"{w} PZ-QUIET-01.{lvl}: {f} (spec 11.2 п. 2)")
            for f in quiet02_faults(values(vals, "PZ-QUIET-02", lvl), lvl):
                rep.err(f"{w} PZ-QUIET-02.{lvl}: {f} (spec 11.2 п. 3)")
            for f in mech01_faults(vals, lvl):
                rep.err(f"{w} PZ-MECH-01.{lvl}: {f} (spec 11.2 п. 4)")
            for f in mech04_faults(vals, lvl, other if prof == "release" else None):
                rep.err(f"{w} PZ-MECH-04.{lvl}: {f} (spec 11.2 п. 5)")
            for f in mech03_faults(vals, lvl):
                rep.err(f"{w} PZ-MECH-03.{lvl}: {f} (spec 11.2 п. 6)")
            for f in mech05_faults(vals, lvl, other if prof == "release" else None):
                rep.err(f"{w} PZ-MECH-05.{lvl}: {f} (spec 11.2 п. 7)")
        for f in codes_faults(vals):
            rep.err(f"{w}: {f} (spec 11.2 п. 9, decision 73)")


ZONE12_RULES = {"ru": [r"Феликс\w*", r"виновен\w*", r"виноват\w*", r"похит\w*", r"преступник\w*",
                       r"будь\w*\s+осторожн\w*", r"он\s+придёт", r"не\s+спрятаться", r"Гримм\w*", r"Элиз\w*"],
                "en": [r"Felix\w*", r"\bguilty\b", r"kidnap\w*", r"\bculprit\b", r"be\s+careful", r"he'll\s+come",
                       r"nowhere\s+to\s+hide", r"Grimm\w*", r"\bEliza\b"]}
# texts 14: ключи, не идущие в игру как реплики/строки зоны (spec 17.2 п. 1, 3) — их тексты не проверяются
NOT_IN_GAME = ("DLG-Z12-OPEN-H", "q.tarn.closed")


def _zone12_fields() -> list[tuple[str, str, str]]:
    out = []
    lp = GAME / "data" / "lines" / "lines_zone12.yaml"
    sp = GAME / "data" / "ui" / "strings_zone12.yaml"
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


def check_texts(d, rep) -> None:
    """Texts 14 (the forbidden words; the hours only by substitution); 11.2 п. 8 — the cutting's time is {found_at}
    in zone 2 too; the «lock» list is {lock_steps}."""
    for ident, lang, t in _zone12_fields():
        if ident in NOT_IN_GAME:
            continue
        for rx in ZONE12_RULES[lang]:
            if re.search(rx, t, re.IGNORECASE | re.UNICODE):
                rep.err(f"zone 12 text {ident}.{lang}: «{rx}» (slice-12-texts 14)")
        if re.search(r"\d{1,2}:\d{2}", re.sub(r"\{[a-z_]+\}", "", t)):
            rep.err(f"zone 12 text {ident}.{lang}: an hour in figures — a substitution from values (texts 14 п. 4)")
    clip = (d.get("strings") or {}).get("doc.clip001") or {}
    for lang in ("ru", "en"):
        t = str(clip.get(lang) or "")
        if re.search(r"\d{1,2}:\d{2}", t) or "{found_at}" not in t:
            rep.warn(f"doc.clip001.{lang}: the time of the cutting is not {{found_at}} — MECH-04 unsolvable in release "
                     f"until DOC-CLIP-001 is fixed (spec 6.6, 11.2 п. 8; decision 85 — programmer 3)")
    lm = (d.get("strings") or {}).get("card.cl_lock_mode") or {}
    for lang in ("ru", "en"):
        if "{lock_steps}" not in str(lm.get(lang) or ""):
            rep.err(f"card.cl_lock_mode.{lang}: the list is {{lock_steps}} (spec 8.1, 11.2 п. 8)")


def check_graph(d, rep) -> None:
    """11.2 п. 1: the tree 3.2 from the zone's nodes (progression zone: 12): MECH-01 / MECH-02 open before QUIET-01,
    the end needs GT-P39; every node reachable by solving in some order."""
    nodes = {n["id"]: n for n in d.get("nodes_list", []) if int(n.get("zone", 0) or 0) == 12} \
        if d.get("nodes_list") else {k: n for k, n in (d.get("nodes") or {}).items() if int(n.get("zone", 0) or 0) == 12}
    if not nodes:
        return
    gates = {g["id"]: g for g in d.get("gates_list", [])} if d.get("gates_list") else (d.get("gates") or {})
    by_of = {}
    for n in nodes.values():
        for u in n.get("unlocks") or []:
            by_of[str(u)] = n["id"]
    for gid, g in gates.items():
        if str(g.get("by", "")) in nodes:
            by_of.setdefault(gid, str(g["by"]))

    def met(n, have):
        r = n.get("requires") or {}
        for x in r.get("all_of") or []:
            if str(x) in by_of.values() or str(x) in by_of or str(x) in nodes:
                if str(x) not in have:
                    return False
        for x in r.get("clues") or []:
            if str(x) in by_of and str(x) not in have:
                return False
        return True

    start = {"GT-P38"}
    have = set(start)
    order = []
    changed = True
    while changed:
        changed = False
        for nid, n in nodes.items():
            if nid in have or not met(n, have):
                continue
            have.add(nid)
            for u in n.get("unlocks") or []:
                have.add(str(u))
            for gid, g in gates.items():
                if str(g.get("by", "")) == nid:
                    have.add(gid)
            order.append(nid)
            changed = True
    for nid in nodes:
        if nid not in have:
            rep.err(f"zone 12 graph: {nid} not reachable (spec 11.2 п. 1)")
    if "GT-P39" not in have:
        rep.err("zone 12 graph: GT-P39 not reachable (spec 11.2 п. 1)")
    early = {"EV-ZONE12-ENTER", "GT-P38"}
    for nid in ("PZ-MECH-01", "PZ-MECH-02"):
        if nid in nodes and not met(nodes[nid], early | {"IT-HOOK-POLE"}):
            rep.err(f"zone 12 graph: {nid} needs more than the entry — open before QUIET-01 (spec 3.2, 11.2 п. 1)")
    end = (d.get("slice12") or {}).get("end") or {}
    if "GT-P39" not in ((end.get("requires") or {}).get("all_of") or []):
        rep.err("slice_12.yaml end: requires GT-P39 (spec 11.2 п. 1)")


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE12_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE12_PUZZLES):
        rep.err("values/release.yaml: no zone 12 values (spec 10.2)")
    check_values(d, rep)
    check_texts(d, rep)
    check_graph(d, rep)
    # QA zone12-blockout-r1 С-4: the window «Всё ли собрано?» names the bonus puzzles of zones 1–12 by pz.title.*
    nl = d.get("nodes_list") or list((d.get("nodes") or {}).values())
    strings = d.get("strings") or {}
    for n in nl:
        if n.get("kind") == "puzzle" and n.get("mandatory") is False and int(n.get("zone", 1) or 1) <= 12 \
                and f"pz.title.{n['id']}" not in strings:
            rep.warn(f"pz.title.{n['id']}: no title — the window «Всё ли собрано?» names it by its room (the writer)")
    if check_line:
        s12 = d.get("slice12") or {}
        for ev in s12.get("events") or []:
            for ln in ev.get("lines") or []:
                check_line(d, rep, ln, f"slice_12.events.{ev.get('id')}")
            for k in ("gives_on",):
                for ln in (ev.get(k) or {}):
                    check_line(d, rep, ln, f"slice_12.events.{ev.get('id')}.{k}")
        for pz, rules in (s12.get("blocked_lines") or {}).items():
            for r in rules:
                check_line(d, rep, r.get("line"), f"slice_12.blocked_lines.{pz}")
    return {}


# ====================================================================== report

def report(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = z10._vals(data_dir, prof)
        print(f"== {prof}  codes: {codes_faults(vals) or 'ok'}")
        for lvl in LEVELS:
            q2 = values(vals, "PZ-QUIET-02", lvl)
            m1 = values(vals, "PZ-MECH-01", lvl)
            p = panel(values(vals, "PZ-MECH-03", lvl))
            steps = [(str(a), str(b)) for a, b in q2.get("answer") or []]
            orders = mech03_orders(p, steps)
            print(f"  {lvl}: QUIET-01 {quiet01_answer(vals, lvl)}; QUIET-02 {quiet02_decode(q2.get('lines') or [])['actions']}; "
                  f"MECH-01 {mech01_answer(mech01_drive(vals, lvl), m1.get('pawls') or [])} wheel {mech01_wheel(m1.get('gap') or {})}; "
                  f"MECH-04 {mech04_answer(vals, lvl)}; MECH-03 {len(orders)} order(s), e.g. {orders[:1]}, "
                  f"fixes {mech03_constraints(p, steps)}; MECH-05 {mech05_answer(vals, lvl)}")
            for f in (quiet01_faults(vals, lvl) + quiet02_faults(q2, lvl) + mech01_faults(vals, lvl)
                      + mech03_faults(vals, lvl) + mech05_faults(vals, lvl)):
                print(f"     ! {f}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
