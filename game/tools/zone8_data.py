#!/usr/bin/env python3
"""Zone 8 «Вечер дня 2: „Полночь“, кабинет секретаря, музыкальный салон» (docs/levels/slice-08-spec.md v0.2): solvers,
checks (spec 11.2). data_build.py calls extend_load() and check(); tools/test_zone8_solvers.py calls the solvers on the
values of both profiles.

  study05_decode(v)        → the plate the poses of Midnight spell (left wing → number → sign, «11» — the sign again;
                             right wing → which way the teeth point) — must be `answer` (11.2 п. 2)
  sec01_readable(v, az, h) → which parts of the carbon read with the lamp there (A, note, B, C) — 11.2 п. 3
  sec02_code(v)            → Felix's dots in the order of his schedule's rows (11.2 п. 4)
  sec02_solutions(v)       → every ring code the sources allow (must be one)
  sec03_solutions(v, lvl)  → every filling of the telegram sheet whose chips each have their document (must be one)
  mus01_marks(v)           → the positions of the speed regulator equal to the mark on the box (must be one — 11.2 п. 6)
  tarn_cipher(year)        → the four dials of Tarn's cipher for a year (1–9, 0 → 10, a digit again → 11)
  mus03_answer(v)          → the phrases of the cut places of the roll, by Tarn's order (11.2 п. 8)

  python3 game/tools/zone8_data.py --report     # solver results for both profiles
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
ZONE8_PUZZLES = ("PZ-STUDY-05", "PZ-SEC-01", "PZ-SEC-02", "PZ-SEC-03", "PZ-MUS-01", "PZ-MUS-02", "PZ-MUS-03")
# one blockout screen class, a mode per puzzle (scripts/puzzles/zone8_puzzle_screen.gd); SEC-03 — the board of zone 4
ZONE8_SCREENS = ("midnight_card", "carbon", "safe_rings", "phonograph", "cylinder_year", "pianola")
GAME = Path(__file__).resolve().parent.parent
WEEK = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")
WING = {"up": 12, "right": 3, "down": 6, "left": 9}
NOTES = ("R", "Y", "G", "B", "W")
HALL_COLOURS = {"red": "R", "yellow": "Y", "green": "G", "blue": "B", "white": "W"}
TELEGRAM_DAY = 14                  # the date on the carbon — the plot (texts doc.sec.carbon.a «14 окт.»)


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


def _signs() -> list[str]:
    """Signs 1–7 of the workshop table (signs.yaml order); 8 (the wave) is not known before the nursery."""
    p = GAME / "data" / "world" / "signs.yaml"
    raw = yaml.safe_load(p.read_text(encoding="utf-8")) or {}
    return [str(s["id"]) for s in raw.get("signs") or []]


# ====================================================================== STUDY-05: Midnight reads the card (6.1)

def study05_decode(v: dict, signs: list[str]) -> list[list[str]] | None:
    """The plate the poses spell: [[sign, dir]…]; None when a pose breaks the rules of the cipher."""
    out: list[list[str]] = []
    poses = list(v.get("poses") or [])
    for i, p in enumerate(poses):
        n = int(p[0])
        if n == 12:
            return out if i == len(poses) - 1 and len(p) == 1 else None
        if len(p) != 2 or str(p[1]) not in WING:
            return None
        if n == 11:
            if not out:
                return None
            sign = out[-1][0]
        elif 1 <= n <= 7:
            sign = signs[n - 1]
        else:
            return None                    # 8 — the wave (unknown till the nursery), 9 — no sign, 10 → 0 — none
        out.append([sign, str(p[1])])
    return None                            # no closing pose


def study05_faults(v: dict, signs: list[str]) -> list[str]:
    out = []
    poses = list(v.get("poses") or [])
    nums = [int(p[0]) for p in poses]
    if any(n not in (1, 2, 3, 4, 5, 6, 7, 11, 12) for n in nums):
        out.append(f"pose numbers {nums} outside 1–7, 11, 12")
    if nums and nums[0] == 11:
        out.append("«11» (repeat) is the first pose")
    if 12 in nums[:-1] or (nums and nums[-1] != 12):
        out.append("«12» (end) must be the last pose only")
    if any(len(p) == 2 and str(p[1]) not in WING for p in poses):
        out.append("the right wing only at 12 / 3 / 6 / 9")
    dec = study05_decode(v, signs)
    ans = [list(map(str, a)) for a in v.get("answer") or []]
    if dec is None:
        out.append("the poses do not decode")
    elif dec != ans:
        out.append(f"answer {ans} ≠ the poses {dec}")
    if len(ans) != int(v.get("sockets", 0)):
        out.append(f"{len(ans)} inserts for {v.get('sockets')} sockets")
    tray = [str(t) for t in v.get("tray") or []]
    for s in {a[0] for a in ans}:
        if tray.count(s) < [a[0] for a in ans].count(s):
            out.append(f"the tray has {tray.count(s)} × {s}, the plate needs {[a[0] for a in ans].count(s)}")
    if "wave" in tray or any(a[0] == "wave" for a in ans):
        out.append("sign 8 (the wave) in zone 8")
    return out


# ====================================================================== SEC-01: the carbon (6.2)

def sec01_parts(v: dict) -> list[tuple[str, str, str]]:
    """(part, stroke direction, place on the sheet) of the level: A — the telegram, its note (with the text, or across
    the margin on hard), B — the old telegram across, C — the note about the bill (hard, diagonal)."""
    texts = [str(t) for t in v.get("texts") or []]
    out = [("A", "horizontal", "main")]
    out.append(("note", "vertical", "margin") if v.get("note_orient") == "across" else ("note", "horizontal", "main"))
    if "B" in texts:
        out.append(("B", "vertical", "main"))
    if "C" in texts:
        out.append(("C", "diagonal", "corner"))
    return out                              # B_faint (easy): too pale to read under any lamp


def sec01_readable(v: dict, az: str, h: str) -> set[str]:
    ra = v.get("read_at") or {}
    if h not in [str(x) for x in v.get("read_h") or []]:
        return set()
    return {p for p, d, _ in sec01_parts(v) if az in [str(x) for x in ra.get(d) or []]}


def sec01_faults(v: dict) -> list[str]:
    out = []
    lamp = v.get("lamp") or {}
    seen: set[str] = set()
    for az in lamp.get("az") or []:
        for h in lamp.get("h") or []:
            r = sec01_readable(v, str(az), str(h))
            seen |= r
            places = {}
            for p, _, place in sec01_parts(v):
                if p in r:
                    places.setdefault(place, []).append(p)
            if any(len(x) > 1 and "A" in x and "B" in x for x in places.values()):
                out.append(f"A and B read together at {az}/{h}")
    if "A" not in seen:
        out.append("text A reads under no lamp position")
    if "note" not in seen:
        out.append("the receipt note reads under no lamp position")
    if v.get("note_orient") == "across" and any({"A", "note"} <= sec01_readable(v, str(a), str(h))
                                                 for a in lamp.get("az") or [] for h in lamp.get("h") or []):
        out.append("hard: the note across must need a lamp position of its own")
    return out


# ====================================================================== SEC-02: Felix's safe (6.3)

def weekday(v: dict, day: int) -> str:
    m = v.get("month") or {}
    first = WEEK.index(str(m.get("first_weekday", "mon")))
    return WEEK[(first + day - 1) % 7]


def sec02_code(v: dict) -> list[int] | None:
    """Felix's violet dots read by the rows of his schedule (a row without a dot is skipped)."""
    by_day: dict[str, list[int]] = {}
    for d in v.get("felix_dots") or []:
        by_day.setdefault(weekday(v, int(d)), []).append(int(d))
    if any(len(x) > 1 for x in by_day.values()):
        return None
    code = [by_day[w][0] for w in v.get("schedule") or [] if w in by_day]
    return code if len(code) == len(v.get("felix_dots") or []) else None


def sec02_solutions(v: dict) -> list[tuple]:
    """Every code a reading of the sources gives: the dots of one ink and shape (the memo: «мои точки» — violet dots),
    each by its weekday, in the schedule's order. Black dots and violet circles are other things (they fall on the
    weekdays of Felix's own dots on purpose: a mix-up shows as two days in one row)."""
    c = sec02_code(v)
    return [tuple(c)] if c is not None else []


def sec02_faults(v: dict, all_lvls: dict) -> list[str]:
    out = []
    dots = [int(x) for x in v.get("felix_dots") or []]
    days = [weekday(v, d) for d in dots]
    if len(set(days)) != len(days):
        out.append(f"Felix's dots {dots} share a weekday")
    sched = [str(x) for x in v.get("schedule") or []]
    if any(d not in sched for d in days):
        out.append(f"a weekday of the dots is not in the schedule {sched}")
    empty = [w for w in sched if w not in days]
    if int(v.get("rings", 0)) > 3 and len(empty) != 1:
        out.append(f"normal / hard: one schedule row without a dot (now {empty})")
    others = set(int(x) for x in (v.get("tarn_dots") or []) + (v.get("felix_circles") or []))
    if others & set(dots):
        out.append(f"black dots / violet circles {sorted(others & set(dots))} on Felix's days")
    code = sec02_code(v)
    if code is None or code != [int(x) for x in v.get("answer") or []]:
        out.append(f"answer {v.get('answer')} ≠ the dots in the schedule's order {code}")
    if len(dots) != int(v.get("rings", 0)):
        out.append(f"{len(dots)} dots for {v.get('rings')} rings")
    if int(v.get("rings_start", 0)) in dots:
        out.append(f"rings_start {v.get('rings_start')} is a ring of the answer")
    if TELEGRAM_DAY in dots:
        out.append(f"the telegram's day {TELEGRAM_DAY} is one of Felix's dots")
    dd = v.get("decoy_day")
    for lv in all_lvls.values():
        marks = set(int(x) for x in (lv.get("felix_dots") or []) + (lv.get("tarn_dots") or [])
                    + (lv.get("felix_circles") or []))
        if dd is not None and int(dd) in marks:
            out.append(f"decoy_day {dd} is a mark of the calendar")
            break
    return out


def reg_no_faults(test_no, rel_no, all_marks: set[int]) -> list[str]:
    out = []
    for prof, no in (("test", test_no), ("release", rel_no)):
        if no is None:
            continue
        s = str(no)
        if not re.fullmatch(r"\d+/\d+", s):
            out.append(f"{prof}: felix_reg_no «{s}» — digits and «/» only (decision 72)")
        elif int(s.split("/")[0]) in all_marks:
            out.append(f"{prof}: felix_reg_no «{s}» — its first part is a mark of the calendar")
    if test_no is not None and rel_no is not None and str(test_no) == str(rel_no):
        out.append("felix_reg_no: test = release")
    return out


# ====================================================================== SEC-03: the telegram at 22:40 (6.4)

def _hm(t: str) -> int:
    h, m = str(t).split(":")
    return int(h) * 60 + int(m)


def sec03_pool(v: dict, lvl: str) -> dict[str, str]:
    out = {}
    for typ, chips in (v.get("chips") or {}).items():
        for cid, c in (chips or {}).items():
            if isinstance(c, dict) and c.get("levels") and lvl not in c["levels"]:
                continue
            out[str(cid)] = str(typ)
    return out


def sec03_blanks(v: dict) -> list[tuple[str, str, dict]]:
    """[(paragraph, blank, blank)] shown on the level (as Zone4Puzzles.case02_blanks)."""
    blanks = v.get("blanks") or {}
    rep = v.get("report") or {}
    out = []
    for para in list(rep.get("paragraphs") or []):
        pb = blanks.get(para) or {}
        for s in rep.get(f"{para}_sentences") or list(pb):
            out.append((str(para), str(s), pb.get(s) or {}))
    if "verdict" in blanks:
        out.append(("verdict", "verdict", blanks["verdict"]))
    return out


def sec03_truth(v: dict, sec01: dict, ledger: dict) -> dict[str, str]:
    """What the documents say for each kind of blank: the directory (ТФ — by telephone), the copy's time, the number
    on the copy = the number on this telephone, the meter moved by (meter_now − ledger meter), the counter's hours,
    and the only conclusion all of them allow."""
    moved = int(v.get("meter_now", 0)) - int(ledger.get("meter", 0))
    return {"mark": "phone", "time": f"t@{sec01.get('telegram_time')}", "line": "works_line",
            "count": {0: "never", 1: "once", 2: "twice"}.get(moved, "?"),
            "close": f"w@{(v.get('window') or {}).get('close')}", "verdict": "v_here"}


def sec03_solutions(v: dict, lvl: str, sec01: dict, ledger: dict) -> list[dict]:
    pool = sec03_pool(v, lvl)
    truth = sec03_truth(v, sec01, ledger)
    rows = sec03_blanks(v)
    choices = []
    for _, bid, b in rows:
        typ = str(b.get("type", ""))
        choices.append([c for c, t in pool.items() if t == typ and c == truth.get(typ)])
    return [dict(zip([r[1] for r in rows], combo)) for combo in itertools.product(*choices)]


def sec03_faults(v: dict, lvl: str, sec01: dict, ledger: dict) -> list[str]:
    out = []
    pool = sec03_pool(v, lvl)
    win = v.get("window") or {}
    if _hm(sec01.get("telegram_time", "0:0")) <= _hm(win.get("close", "0:0")):
        out.append(f"telegram_time {sec01.get('telegram_time')} is not after the counter closed ({win.get('close')})")
    if int(v.get("meter_now", 0)) != int(ledger.get("meter", 0)) + 1:
        out.append(f"meter_now {v.get('meter_now')} ≠ Martha's {ledger.get('meter')} + 1")
    if f"t@{sec01.get('decoy_time')}" not in pool:
        out.append(f"the decoy time {sec01.get('decoy_time')} (text B) is not a chip")
    sols = sec03_solutions(v, lvl, sec01, ledger)
    if len(sols) != 1:
        out.append(f"{len(sols)} fillings with a document for every chip (must be one)")
    for _, bid, b in sec03_blanks(v):
        ans = [str(a) for a in b.get("answer") or []]
        if len(ans) != 1 or ans[0] not in pool:
            out.append(f"blank {bid}: one right chip on the board (now {ans})")
        elif sols and sols[0].get(bid) != ans[0]:
            out.append(f"blank {bid}: answer {ans[0]} ≠ what the documents say {sols[0].get(bid)}")
    want = {"easy": 3, "normal": 5, "hard": 6}[lvl]
    if len(sec03_blanks(v)) != want:
        out.append(f"{len(sec03_blanks(v))} phrases (spec 6.4: {want})")
    return out


# ====================================================================== MUS-01, MUS-02: the phonograph (6.5, 6.6)

def mus01_marks(v: dict) -> list:
    mark = float(v.get("box_mark_rpm", 0))
    want = mark / 60.0 if v.get("unit") == "rps" else mark
    return [x for x in v.get("scale") or [] if abs(float(x) - want) < 1e-9]


def tarn_cipher(year: int) -> list[int]:
    out, prev = [], None
    for ch in str(int(year)):
        d = int(ch)
        out.append(11 if d == prev else (10 if d == 0 else d))
        prev = d
    return out


def tarn_read(dials: list) -> int:
    s, prev = "", None
    for x in dials:
        x = int(x)
        d = prev if x == 11 else (0 if x == 10 else x)
        s += str(d)
        prev = d
    return int(s)


def mus01_faults(v: dict) -> list[str]:
    out = []
    m = mus01_marks(v)
    if len(m) != 1:
        out.append(f"the mark is on the scale {len(m)} times (must be once)")
    elif float(m[0]) != float(v.get("answer", -1)):
        out.append(f"answer {v.get('answer')} ≠ the scale's mark {m[0]}")
    fc = v.get("first_cylinder") or {}
    if tarn_read(fc.get("label") or [0]) != int(fc.get("year", -1)):
        out.append(f"first_cylinder.label {fc.get('label')} does not read {fc.get('year')}")
    return out


def mus02_faults(v: dict) -> list[str]:
    out = []
    y = int(v.get("veronica_year", 0))
    drum = [int(x) for x in v.get("drum_years") or []]
    if drum.count(y) != 1:
        out.append(f"veronica_year {y} in the drum {drum.count(y)} times (must be once)")
    if 1901 not in drum:
        out.append("the 1901 cylinder (MUS-01) is not in the drum")
    if [int(x) for x in v.get("answer") or []] != tarn_cipher(y):
        out.append(f"answer {v.get('answer')} ≠ Tarn's cipher of {y} {tarn_cipher(y)}")
    if len(set(tuple(tarn_cipher(d)) for d in drum)) != len(drum):
        out.append("two cylinders of the drum have the same label")
    for i, (a, b) in enumerate(zip(v.get("rings_start") or [], v.get("answer") or [])):
        if int(a) == int(b):
            out.append(f"ring {i + 1} starts on its answer {b}")
    return out


# ====================================================================== MUS-03: the pianola (6.7)

def mus03_song(v: dict) -> list[list[str]]:
    boxes = v.get("boxes") or {}
    return [list(boxes.get(b) or []) for b in v.get("order") or []]


def mus03_answer(v: dict) -> list[list[str]]:
    present = {int(x) for x in v.get("roll_present") or []}
    return [ph for i, ph in enumerate(mus03_song(v), 1) if i not in present]


def hall_melody(vals: dict, lvl: str) -> list[str]:
    m = values(vals, "PZ-HALL-01", lvl).get("melody") or []
    return [HALL_COLOURS.get(str(x[0]), "?") for x in m]


def mus03_faults(v: dict, melody: list[str]) -> list[str]:
    out = []
    boxes = {k: x for k, x in (v.get("boxes") or {}).items() if isinstance(x, list)}
    phrases = [tuple(x) for x in boxes.values()]
    if len(set(phrases)) != len(phrases):
        out.append("two boxes play the same phrase")
    for k, x in boxes.items():
        if any(n not in NOTES for n in x):
            out.append(f"box {k}: notes outside {NOTES}")
        if zone5_data._contains(melody, list(x)):
            out.append(f"box {k} {x} is a piece of the hall clock's tune {melody} (LL-3)")
    order = [str(b) for b in v.get("order") or []]
    if any(b not in boxes for b in order) or "house" in order or "drummer" in order:
        out.append(f"order {order}: boxes of the cabinet, without the house and the drummer")
    if len(set(order)) != len(order):
        out.append("a box twice in the order")
    ans = [list(map(str, a)) for a in v.get("answer") or []]
    if ans != mus03_answer(v):
        out.append(f"answer {ans} ≠ the order's phrases at the cut places {mus03_answer(v)}")
    if "house" not in (v.get("boxes") or {}):
        out.append("no house box (LL-3)")
    return out


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_08.yaml → d["slice8"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_08.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice8"] = raw.get("slice") or {}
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
        for sp in (d["slice8"].get("debug") or {}).get(key, []) or []:
            if sp.get("id") not in known:
                lst.append(sp)


def zone8_vp(d: dict, vid: str) -> bool:
    return vid in ((d.get("slice8") or {}).get("viewpoints_new") or [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zone 7): a new zone-8 viewpoint whose blockout panorama (programmer 2) is not rendered yet —
    its close-ups and anchors wait for that render; a missing picture is a warning. Turns back into an error by itself
    once assets/pano/<panorama> exists."""
    if not zone8_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = GAME / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def blockout_pending(d: dict) -> bool:
    vps = list((d.get("slice8") or {}).get("viewpoints_new") or [])
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def item_awaiting_render(d: dict, iid: str) -> bool:
    return iid in ((d.get("slice8") or {}).get("items_new") or []) and blockout_pending(d)


def asset_awaiting_render(d: dict, asset: str) -> bool:
    s8 = d.get("slice8") or {}
    names = set(s8.get("assets_new") or []) | set(s8.get("anchors_new") or []) | set(s8.get("sprites_new") or [])
    return asset in names and blockout_pending(d)


def exit_awaiting_render(d: dict, vid: str, to: str) -> bool:
    """A transition into or out of a new zone-8 viewpoint (STUDY-1 ↔ SEC-1, LIV-1 ↔ MUS-1) before the render."""
    return (zone8_vp(d, vid) or zone8_vp(d, to)) and blockout_pending(d)


def patch_awaiting_render(d: dict, pid: str) -> bool:
    """A zone-8 patch layer (slice_08.yaml layers) before the blockout and the evening layers are rendered."""
    ids = {str(l.get("id")) for l in (d.get("slice8") or {}).get("layers") or []}
    return pid in ids and blockout_pending(d)


# ====================================================================== data_build: checks (spec 11.2)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE8_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def _reg_no(vals: dict) -> object:
    """felix_reg_no — one key for the letters, the invoice stamp (ARCH-04) and PASS-04: wherever programmer 2 put it."""
    for pid in ("PZ-SEC-02", "PZ-ARCH-04", "PZ-PASS-04"):
        for lvl in LEVELS:
            x = values(vals, pid, lvl).get("felix_reg_no")
            if x is not None:
                return x
    return None


def check_values(d, rep) -> None:
    signs = _signs()
    reg = {}
    marks: set[int] = set()
    for prof, vals in _profiles(d):
        w = f"values/{prof}.yaml"
        sec02_lv = {lvl: values(vals, "PZ-SEC-02", lvl) for lvl in LEVELS}
        for lvl in LEVELS:
            for f in study05_faults(values(vals, "PZ-STUDY-05", lvl), signs):
                rep.err(f"{w} PZ-STUDY-05.{lvl}: {f} (spec 11.2 п. 2)")
            s1 = values(vals, "PZ-SEC-01", lvl)
            for f in sec01_faults(s1):
                rep.err(f"{w} PZ-SEC-01.{lvl}: {f} (spec 11.2 п. 3)")
            for f in sec02_faults(sec02_lv[lvl], sec02_lv):
                rep.err(f"{w} PZ-SEC-02.{lvl}: {f} (spec 11.2 п. 4)")
            for f in sec03_faults(values(vals, "PZ-SEC-03", lvl), lvl, s1, values(vals, "DOC-MARTHA-LEDGER", lvl)):
                rep.err(f"{w} PZ-SEC-03.{lvl}: {f} (spec 11.2 п. 5)")
            for f in mus01_faults(values(vals, "PZ-MUS-01", lvl)):
                rep.err(f"{w} PZ-MUS-01.{lvl}: {f} (spec 11.2 п. 6)")
            for f in mus02_faults(values(vals, "PZ-MUS-02", lvl)):
                rep.err(f"{w} PZ-MUS-02.{lvl}: {f} (spec 11.2 п. 7)")
            for f in mus03_faults(values(vals, "PZ-MUS-03", lvl), hall_melody(vals, lvl)):
                rep.err(f"{w} PZ-MUS-03.{lvl}: {f} (spec 11.2 п. 8)")
            for x in sec02_lv[lvl].get("felix_dots") or []:
                marks.add(int(x))
            for x in (sec02_lv[lvl].get("tarn_dots") or []) + (sec02_lv[lvl].get("felix_circles") or []):
                marks.add(int(x))
        check_codes(rep, prof, vals, signs)
        reg[prof] = _reg_no(vals)
    for f in reg_no_faults(reg.get("test"), reg.get("release"), marks):
        rep.err(f"values: {f} (spec 11.2 п. 4)")
    if reg.get("test") is None:
        rep.warn("values: felix_reg_no not yet in values — programmer 2 puts it with the ARCH-04 stamp (decision 72); "
                 "the letters and CL-GRIMM-LETTERS show {felix_reg_no} until then")
    # 11.2 п. 10: the wave (sign 8) is in no value of the zone
    for prof, vals in _profiles(d):
        for pid in ZONE8_PUZZLES:
            if "wave" in yaml.safe_dump(vals.get(pid) or {}):
                rep.err(f"values/{prof}.yaml {pid}: sign 8 (the wave) in zone 8 (spec 11.2 п. 10)")


def check_codes(rep, prof, vals, signs: list[str]) -> None:
    """11.2 п. 2, 4: the plate's signs and the safe's code are not the sequences / codes of zones 1–7."""
    seqs = zone5_data._sign_seqs(vals, set(signs))
    for lvl in LEVELS:
        plate = [str(a[0]) for a in values(vals, "PZ-STUDY-05", lvl).get("answer") or []]
        for k2, s2 in seqs.items():
            if k2.split(".")[0] in ZONE8_PUZZLES:
                continue
            why = zone5_data.code_clash(plate, s2)
            if why:
                rep.err(f"values/{prof}.yaml PZ-STUDY-05.{lvl} {plate} vs {k2} {s2}: {why} (spec 11.2 п. 2)")
        code = [int(x) for x in values(vals, "PZ-SEC-02", lvl).get("answer") or []]
        for pid, e in vals.items():
            if pid in ZONE8_PUZZLES or not isinstance(e, dict):
                continue
            for lv2 in LEVELS:
                for k, x in values(vals, pid, lv2).items():
                    if isinstance(x, list) and len(x) == len(code) and all(isinstance(y, int) for y in x) and x == code:
                        rep.err(f"values/{prof}.yaml PZ-SEC-02.{lvl} {code} = {pid}.{lv2}.{k} (spec 11.2 п. 4)")


ZONE8_RULES = {"ru": [r"\bход(ы|ом|ах|ами)?\b", r"смазк\w*", r"втор\w+ ключ\w*", r"23:30", r"Хальд\w*",
                      r"винова\w*", r"украл\w*", r"вор\b"],
               "en": [r"\bpassages?\b", r"\bgrease\b", r"second key", r"23:30", r"\bHald\b", r"guilty", r"\bstole\b",
                      r"\bthief\b"]}
GRIMM_OK = ("doc.sec.grimm.", "card.cl_grimm_letters")


def _zone8_fields() -> list[tuple[str, str, str]]:
    out = []
    lp = GAME / "data" / "lines" / "lines_zone8.yaml"
    sp = GAME / "data" / "ui" / "strings_zone8.yaml"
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
    """11.2 п. 9: no line of zone 8 names Felix guilty, the passages, the grease, the second key, 23:30, Hald; «Гримм»
    only in the letters and CL-GRIMM-LETTERS; the 1893 cylinder says nothing of 1931 or of the nursery as the key's place;
    the numbers of the puzzles come from values."""
    for ident, lang, t in _zone8_fields():
        for rx in ZONE8_RULES[lang]:
            if re.search(rx, t, re.IGNORECASE | re.UNICODE):
                rep.err(f"zone 8 text {ident}.{lang}: «{rx}» (spec 11.2 п. 9)")
        if re.search(r"Гримм|Grimm", t) and not ident.startswith(GRIMM_OK):
            rep.err(f"zone 8 text {ident}.{lang}: «Гримм» outside the letters (spec 11.2 п. 9)")
        if ident.startswith("DLG-TARN-1893") and re.search(r"1931|детск|nursery|ключ|\bkey\b", t, re.I | re.U):
            rep.err(f"zone 8 text {ident}.{lang}: the 1893 cylinder names 1931 / the nursery / the key (spec 11.2 п. 9)")
    st = d.get("strings") or {}
    need = {"doc.sec.carbon.a_note": ["{telegram_time}", "{line_no}"], "doc.sec.carbon.b": ["{decoy_day}"],
            "doc.sec.carbon.b_note": ["{decoy_time}"], "card.cl_telegram_copy": ["{telegram_time}", "{line_no}"],
            "q.sec_call": ["{telegram_time}"], "plate.sec.phone": ["{line_no}"],
            "doc.lib.handbook.hours.window": ["{window_open}", "{window_close}"], "card.cl_song_order": ["{song_order}"],
            "doc.sec.grimm.1": ["{felix_reg_no}", "{grimm_sum_a}"], "doc.sec.grimm.2": ["{felix_reg_no}", "{grimm_sum_b}"],
            "doc.sec.grimm.3": ["{felix_reg_no}", "{grimm_sum_c}"], "card.cl_grimm_letters": ["{felix_reg_no}"]}
    for k, pars in need.items():
        for lang in ("ru", "en"):
            t = str((st.get(k) or {}).get(lang) or "")
            for p in pars:
                if p not in t:
                    rep.err(f"string {k}.{lang}: {p} from values (spec 11.2 п. 5)")
    lines = d.get("lines") or {}
    for lid, pars in (("DLG-SEC-030", ["{line_no}", "{meter_now}"]), ("DLG-TARN-1893-003", ["{song_order}"]),
                      ("LOGIC-MUS-01-H", ["{box_mark_rpm}", "{answer_rps}"])):
        ln = lines.get(lid) or {}
        for lang in ("ru", "en"):
            t = str(ln.get(f"template_{lang}") or "")
            for p in pars:
                if t and p not in t:
                    rep.err(f"line {lid}.{lang}: {p} from values (spec 11.2 п. 5)")


def check_flow(d, rep) -> None:
    nodes = d.get("progression", {}).get("nodes", []) or []
    for n in nodes:
        if n.get("zone") != 8 or n.get("kind") != "puzzle":
            continue
        if n.get("screen") not in ZONE8_SCREENS + ("board",):
            rep.err(f"{n.get('id')}: zone-8 screen '{n.get('screen')}' is not built (Zone8PuzzleScreen)")
        if n.get("item_gate") and n.get("id") != "PZ-MUS-01":
            rep.err(f"{n.get('id')}: item_gate — only П26, П28 and the crank of MUS-01 (spec 11.2 п. 12)")
        if n.get("measure_gate") and n.get("id") != "PZ-MUS-01":
            rep.err(f"{n.get('id')}: measure_gate — only MUS-01, decision 71.4 (spec 11.2 п. 12)")
    s8 = d.get("slice8") or {}
    for vid in s8.get("viewpoints_new") or []:
        if vid not in d.get("viewpoints", {}):
            rep.err(f"slice_08 viewpoints_new: {vid} is not in viewpoints.yaml")
    f4 = [f for f in s8.get("forks") or [] if f.get("id") == "F-IV-1"]
    if not f4 or f4[0].get("closes_in") != "SLICE-08":
        rep.err("slice_08 forks: F-IV-1 closes_in SLICE-08 (decision 71.5)")
    s7 = [f for f in ((d.get("slice7") or {}).get("forks") or []) if f.get("id") == "F-IV-1"]
    if s7 and s7[0].get("closes_in") != "SLICE-08":
        rep.err("slice_07 forks: F-IV-1 closes_in SLICE-08 (decision 71.5)")
    # 11.2 п. 11: the night — from the house (what the evening reaches from the dining room) no way out to the street,
    #   the archive, the boathouse: every such exit is closed for the night, every such door says why first
    outside = {v for v, e in d.get("viewpoints", {}).items() if not e.get("interior")} | {"VP-ARCH-1", "VP-SHED-1"}
    night = lambda x: "EV-ZONE8-ENTER" in yaml.safe_dump(x)
    house, todo = set(), ["VP-DIN-1"]
    while todo:
        vid = todo.pop()
        if vid in house or vid in outside:
            continue
        house.add(vid)
        for ex in (d.get("viewpoints", {}).get(vid) or {}).get("exits") or []:
            if ex.get("to") in outside:
                if not night((ex.get("closed") or {}).get("when")):
                    rep.err(f"viewpoint {vid} → {ex.get('to')}: open at night in zone 8 (spec 11.2 п. 11: closed)")
            elif not night((ex.get("closed") or {}).get("when")):
                todo.append(str(ex.get("to")))
    for hid, hs in d.get("hotspots", {}).items():
        if hs.get("vp") not in house:
            continue
        act = hs.get("action") or {}
        if any(s.get("kind") == "move" and s.get("to") in outside for s in act.get("states") or []):
            first = (act.get("states") or [{}])[0]
            if not night(first.get("when")) or first.get("kind") == "move":
                rep.err(f"hotspot {hid}: a door outside without a night line first (spec 11.2 п. 11)")
    for nc in s8.get("night_closed") or []:
        if "line" in nc and nc["line"] not in (d.get("lines") or {}):
            rep.err(f"slice_08 night_closed: unknown line {nc['line']}")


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


# what a look in the world gives (the hotspots of 5.1, 5.2; the lectern after SEC-01; the portrait in the gallery)
LOOKS = [("GT-P26", ["has_doc.DOC-SEC-CALENDAR", "has_doc.DOC-SEC-DIARY", "has_doc.DOC-SEC-SCHEDULE",
                     "seen.hs.HS-SEC-PHONE"]),
         ("PZ-SEC-01", ["has_doc.DOC-LIB-HANDBOOK"]),
         ("GT-P17", ["has_doc.DOC-MUS-PLATE", "seen.hs.HS-MUS-BOXES", "CL-BOX-CLOCK"])]


def graph_walk(d: dict, branch: str) -> list:
    """11.2 п. 1: the zone from its entry to EV-ZONE8-END by one branch of Ф-IV-1 — "safe" (ARCH-04 not solved: SEC-02
    closes it) or "archive" (ARCH-04 solved in zone 7: SEC-02 is a bonus and not walked)."""
    nodes = d.get("progression", {}).get("nodes", []) or []
    done = {"has_doc.DOC-MARTHA-LEDGER", "SNAP-GAL-TARN"}
    for n in nodes:
        if int(n.get("zone", 0) or 0) < 8 and (branch == "archive" or n.get("id") != "PZ-ARCH-04"):
            done.add(n["id"])
            done.update(str(u) for u in n.get("unlocks") or [])
    done.update({"IT-PUNCH-CARD", "IT-PHONO-CRANK", "CL-HALL-DIAL", "CL-SIGNS-1", "CL-SIGNS-2"})
    pool = [n for n in nodes if int(n.get("zone", 0) or 0) == 8 and not (branch == "archive" and n["id"] == "PZ-SEC-02")]
    order: list = []
    progress = True
    while progress:
        progress = False
        if "IT-KEY-PLATE" in done and "GT-P26" not in done:
            done.add("GT-P26")
            order.append("GT-P26")
            progress = True
        if "IT-NURSERY-KEY" in done and "GT-P28" not in done:
            done.add("GT-P28")
            order.append("GT-P28")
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
            if int(n.get("zone", 0) or 0) == 8 and n.get("mandatory")]
    for branch in ("safe", "archive"):
        order = graph_walk(d, branch)
        if "EV-ZONE8-END" not in order:
            rep.err(f"zone 8 graph ({branch}): stuck after {order} (spec 11.2 п. 1)")
        miss = [m for m in mand if m not in order]
        if miss:
            rep.err(f"zone 8 graph ({branch}): mandatory {miss} not reached")
        if branch == "safe" and "PZ-SEC-02" not in order:
            rep.err("zone 8 graph (safe): Ф-IV-1 not closed by SEC-02")
    end = (d.get("slice8") or {}).get("end") or {}
    if "PZ-SEC-02" in ((end.get("requires") or {}).get("all_of") or []):
        rep.err("slice_08 end: SEC-02 is in all_of — with ARCH-04 solved it is a bonus (spec 11.2 п. 1)")


# The evening of the house (spec 8 4.5, 5.3; spec 9 2.1, 4.4; spec 10 4.4, 11.2 п. 13): the eve_* curtains and halos
#   are on from the entry of zone 8, through the whole of zone 9 (the same evening, then night — no walking after 23:00)
#   and off from the morning of zone 10.  States: the flags set at each point of the story.
EVE_BEFORE = {"ev.EV-ZONE7-ENTER", "gate.GT-P25"}
EVE_ZONE8 = EVE_BEFORE | {"ev.EV-ZONE8-ENTER", "gate.GT-P26", "gate.GT-P28"}
EVE_ZONE9 = EVE_ZONE8 | {"ev.EV-ZONE8-END", "ev.EV-ZONE9-ENTER", "ev.EV-LANTERN", "ev.EV-VER-CONF", "ev.EV-NIGHT2-CALL",
                         "ev.EV-NIGHT2", "ev.EV-ZONE9-END"}
EVE_ZONE10 = EVE_ZONE9 | {"ev.EV-ZONE10-ENTER"}


def evening_faults(patches: dict, layer_ids) -> list[str]:
    """Each eve_* layer of slice_08 has its world/patches.yaml condition, on in zones 8–9 and off before and after."""
    from zone10_data import _cond
    out = []
    for lid in sorted(str(x) for x in layer_ids if str(x).startswith("eve_")):
        p = patches.get(lid)
        if p is None:
            out.append(f"patches {lid}: no entry in world/patches.yaml — the evening layer is never shown (4.5)")
            continue
        w = p.get("when")
        for name, flags, want in (("before zone 8", EVE_BEFORE, False), ("in zone 8", EVE_ZONE8, True),
                                  ("in zone 9", EVE_ZONE9, True), ("in zone 10", EVE_ZONE10, False)):
            if _cond(w, flags) != want:
                out.append(f"patches {lid}: {'off' if want else 'on'} {name} (spec 8 4.5, spec 9 4.4, spec 10 4.4)")
    return out


# evening lines that go with the drawn curtains: hotspot → the line of its evening state (slice-08-texts 2)
EVE_LINES = {"HS-CORR-WINDOW": "DLG-CORR-002-EVE"}


def evening_line_faults(hotspots: dict, patches: dict) -> list[str]:
    """Each evening line is shown on exactly the eve_* layers' condition: on in zones 8–9, off before and after."""
    from zone10_data import _cond
    out = []
    eve = [p.get("when") for k, p in patches.items() if str(k).startswith("eve_")]
    for hid, line in EVE_LINES.items():
        sts = [s for s in ((hotspots.get(hid) or {}).get("action") or {}).get("states") or [] if s.get("line") == line]
        if len(sts) != 1:
            out.append(f"hotspots {hid}: {len(sts)} states with {line} (must be 1, slice-08-texts 2)")
            continue
        w = sts[0].get("when")
        if eve and w != eve[0]:
            out.append(f"hotspots {hid} {line}: when {w} ≠ the eve_* layers' {eve[0]} (world/patches.yaml)")
        for name, flags, want in (("before zone 8", EVE_BEFORE, False), ("in zone 8", EVE_ZONE8, True),
                                  ("in zone 9", EVE_ZONE9, True), ("in zone 10", EVE_ZONE10, False)):
            if _cond(w, flags) != want:
                out.append(f"hotspots {hid} {line}: {'off' if want else 'on'} {name} (the curtain, 4.5)")
    return out


def check_evening(d, rep) -> None:
    ids = [l.get("id") for l in (d.get("slice8") or {}).get("layers") or []]
    for f in evening_faults(d.get("patches") or {}, ids):
        rep.err(f)
    for f in evening_line_faults(d.get("hotspots") or {}, d.get("patches") or {}):
        rep.err(f)


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE8_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE8_PUZZLES):
        rep.err("values/release.yaml: no zone 8 values (spec 10.2)")
    check_values(d, rep)
    check_texts(d, rep)
    check_flow(d, rep)
    check_graph(d, rep)
    check_evening(d, rep)
    s8 = d.get("slice8") or {}
    if check_line:
        for ln in (s8.get("enter") or {}).get("lines") or []:
            check_line(d, rep, ln, "slice_08.enter")
        for ln in ((s8.get("enter") or {}).get("scene") or {}).get("lines") or []:
            check_line(d, rep, ln, "slice_08.enter.scene")
        end = s8.get("end") or {}
        for ln in (end.get("lines") or []) + [x.get("line") for x in end.get("not_yet") or []] + [end.get("not_yet_hard")]:
            check_line(d, rep, ln, "slice_08.end")
        check_line(d, rep, (s8.get("doctor_heard") or {}).get("line"), "slice_08.doctor_heard")
        for vp, ln in (s8.get("first_enter") or {}).items():
            check_line(d, rep, ln, f"slice_08.first_enter.{vp}")
        for pz, lns in (s8.get("solved_lines") or {}).items():
            for ln in lns or []:
                check_line(d, rep, ln, f"slice_08.solved_lines.{pz}")
        for pz, vc in (s8.get("voices") or {}).items():
            for ln in (vc.get("lines") or []) + [x for v in (vc.get("after_by_level") or {}).values() for x in v or []]:
                check_line(d, rep, ln, f"slice_08.voices.{pz}")
    return {}


# ====================================================================== report

def report(data_dir: Path) -> int:
    test = yaml.safe_load((data_dir / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    signs = _signs()
    for prof in ("test", "release"):
        vals = dict(test)
        vals.update(yaml.safe_load((data_dir / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
        print(f"== {prof}")
        for lvl in LEVELS:
            s1 = values(vals, "PZ-SEC-01", lvl)
            lamp = s1.get("lamp") or {}
            reads = {f"{a}/{h}": sorted(sec01_readable(s1, str(a), str(h)))
                     for a in lamp.get("az") or [] for h in lamp.get("h") or [] if sec01_readable(s1, str(a), str(h))}
            s3 = values(vals, "PZ-SEC-03", lvl)
            print(f"  {lvl}: STUDY-05 {study05_decode(values(vals, 'PZ-STUDY-05', lvl), signs)}; SEC-01 reads {reads}; "
                  f"SEC-02 codes {sec02_solutions(values(vals, 'PZ-SEC-02', lvl))}; "
                  f"SEC-03 fillings {len(sec03_solutions(s3, lvl, s1, values(vals, 'DOC-MARTHA-LEDGER', lvl)))}; "
                  f"MUS-01 marks {mus01_marks(values(vals, 'PZ-MUS-01', lvl))}; "
                  f"MUS-02 {tarn_cipher(int(values(vals, 'PZ-MUS-02', lvl).get('veronica_year', 0)))}; "
                  f"MUS-03 {mus03_answer(values(vals, 'PZ-MUS-03', lvl))}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    return report(GAME / "data") if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
