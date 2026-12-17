#!/usr/bin/env python3
"""Zone 6 «День 2 после обеда: комната Иды, шкаф чертежей, признание» (docs/levels/slice-06-spec.md v0.3): solvers,
checks (spec 11.2). data_build.py calls extend_load() and check(); tools/test_zone6_solvers.py calls the solvers on the
values of both profiles.

  ida01_solutions(v, vals)      → every filling of the catalogue table the level's entries allow (columns: years,
                                  mechanisms, drawers — chips placed on the free rows, the spare chips of hard unused)
  ida01_extra(v, vals)          → the entries without which the solution stays the same (normal: exactly one; hard: none)
  sheets_whole(v)               → WORK-05 stage 3: every position of tracing B (rot · flip · cell) where all marks of the
                                  drawing are whole — must be only `target` (11.2 п. 4)
  ida03_matches(v)              → IDA-03: every (sheet, rot, flip, cell) where the fragment covers a sheet of Ida's to the
                                  mark — must be only (`correct`, `target`) (11.2 п. 5)
  case03_run(v, lvl, owned)     → CASE-03: the blanks of the level, the pool, one right chip per blank (11.2 п. 7)

  python3 game/tools/zone6_data.py --report     # solver results for both profiles
"""
from __future__ import annotations

import argparse
import fnmatch
import itertools
import sys
from pathlib import Path

import re
import yaml

LEVELS = ("easy", "normal", "hard")
ZONE6_PUZZLES = ("PZ-IDA-01", "PZ-IDA-02", "PZ-WORK-05", "PZ-IDA-03", "PZ-CASE-03")
# one blockout screen class, a mode per puzzle (scripts/puzzles/zone6_puzzle_screen.gd); CASE-03 is the board of
#   CASE-02 (Zone4PuzzleScreen, mode board — the screen name «board» is already known)
ZONE6_SCREENS = ("catalogue", "letters", "cabinet", "tracing")
AUTOMATA = ("gatekeeper", "musician", "bird", "scribe", "ropewalker")
MECHS = ("cam", "pin_cylinder", "escapement", "comb", "bellows")
RULES = ("card", "last", "bottom", "over", "after_years", "before_year", "same_row_left")
WHERE = ("desk", "tag", "notebook")
MAX_FACTS = 8
ROTS = (0, 90, 180, 270)
HALF_VEC = {"E": (1, 0), "S": (0, 1), "W": (-1, 0), "N": (0, -1)}
VEC_HALF = {v: k for k, v in HALF_VEC.items()}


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


# ====================================================================== IDA-01: the catalogue table (6.1, 11.2 п. 3)

def _bottom(v: dict) -> int:
    return int((v.get("grid") or [4, 6])[0])


def fact_holds(f: dict, v: dict, a: dict) -> bool:
    """One entry of the catalogue against a full table a = {row: {year, mech, drawer: (r, p)}}."""
    rule = f.get("rule")
    if rule == "card":
        r = a.get(f["row"])
        if r is None:
            return False
        ans = (v.get("answer") or {}).get(f["row"]) or {}
        for k in ("year", "mech", "drawer"):
            if k not in f:
                continue
            want = ans.get(k) if f[k] == "answer" else f[k]
            got = r[k]
            if k == "drawer":
                want = tuple(want)
            if got != want:
                return False
        return True
    if rule == "last":
        return all(a[f["row"]]["year"] > a[o]["year"] for o in a if o != f["row"])
    if rule == "bottom":
        return a[f["row"]]["drawer"][0] == _bottom(v)
    if rule == "over":
        up = a[f["upper"]]["drawer"]
        for o, r in a.items():
            if r["mech"] == f["lower_mech"]:
                return o != f["upper"] and r["drawer"] == (up[0] + 1, up[1])
        return False
    if rule == "after_years":
        return a[f["row"]]["year"] - a[f["base"]]["year"] == int(v[f["gap"]])
    if rule == "before_year":
        lim = int(v[f["year"]]) if isinstance(f["year"], str) else int(f["year"])
        return all(r["year"] < lim for r in a.values() if r["mech"] == f["mech"])
    if rule == "same_row_left":
        row = _bottom(v) if f.get("row") == "bottom" else None
        lft, rgt = a[f["left"]]["drawer"], a[f["right"]]["drawer"]
        return lft[0] == rgt[0] and (row is None or lft[0] == row) and lft[1] < rgt[1]
    return False


def _fact_cols(f: dict) -> set:
    """The columns an entry reads (for pruning)."""
    rule = f.get("rule")
    if rule == "card":
        return {k for k in ("year", "mech", "drawer") if k in f}
    return {"last": {"year"}, "bottom": {"drawer"}, "over": {"mech", "drawer"}, "after_years": {"year"},
            "before_year": {"year", "mech"}, "same_row_left": {"drawer"}}.get(rule, {"year", "mech", "drawer"})


def ida01_solutions(v: dict, facts: list | None = None, limit: int = 50) -> list[dict]:
    """Every table the entries allow. Preset rows (easy) are fixed to the answer; the chips of every column go to the
    free rows one each (the spare ones of hard stay in the tray)."""
    facts = list(v.get("facts") or []) if facts is None else facts
    rows = list(v.get("rows") or [])
    preset = set(v.get("preset") or [])
    free = [r for r in rows if r not in preset]
    ans = v.get("answer") or {}
    chips = v.get("chips") or {}
    years = [int(y) for y in chips.get("years") or []]
    mechs = list(chips.get("mech") or [])
    drawers = [tuple(d) for d in chips.get("drawers") or []]
    base = {r: {"year": int(ans[r]["year"]), "mech": ans[r]["mech"], "drawer": tuple(ans[r]["drawer"])} for r in preset}
    ym = [f for f in facts if _fact_cols(f) <= {"year", "mech"}]
    rest = [f for f in facts if f not in ym]
    out: list[dict] = []
    for yp in itertools.permutations(years, len(free)):
        for mp in itertools.permutations(mechs, len(free)):
            a = {r: dict(base[r]) for r in base}
            for i, r in enumerate(free):
                a[r] = {"year": yp[i], "mech": mp[i], "drawer": None}
            if not all(fact_holds(f, v, a) for f in ym):
                continue
            for dp in itertools.permutations(drawers, len(free)):
                for i, r in enumerate(free):
                    a[r]["drawer"] = dp[i]
                if all(fact_holds(f, v, a) for f in rest):
                    out.append({r: dict(x) for r, x in a.items()})
                    if len(out) >= limit:
                        return out
    return out


def answer_table(v: dict) -> dict:
    return {r: {"year": int(x["year"]), "mech": x["mech"], "drawer": tuple(x["drawer"])}
            for r, x in (v.get("answer") or {}).items()}


def preset_card(v: dict, f: dict) -> bool:
    """Easy: a card of a row filled in beforehand — the source of what the table already shows, not an entry to use."""
    return f.get("rule") == "card" and f.get("row") in set(v.get("preset") or [])


def ida01_extra(v: dict) -> list[str]:
    """Entries whose removal leaves exactly the same single solution (the cards of preset rows are not counted)."""
    facts = list(v.get("facts") or [])
    out = []
    for f in facts:
        if preset_card(v, f):
            continue
        sols = ida01_solutions(v, [g for g in facts if g is not f], limit=2)
        if len(sols) == 1:
            out.append(f["id"])
    return out


def ida01_drawer(v: dict) -> tuple:
    """The drawer of the 1901 sheet: the drawer of the row built in story.bird_year."""
    st = v.get("story") or {}
    for r, x in answer_table(v).items():
        if x["year"] == int(st.get("bird_year", 1901)):
            return x["drawer"]
    return ()


def ida01_space(v: dict) -> int:
    chips = v.get("chips") or {}
    n = len([r for r in v.get("rows") or [] if r not in set(v.get("preset") or [])])
    out = 1
    for col in ("years", "mech", "drawers"):
        k = len(chips.get(col) or [])
        out *= len(list(itertools.permutations(range(k), n))) if k >= n else 0
    return out


def lot_form_ok(n: int) -> bool:
    """RU «через {n} лет» (11.2 п. 9 v0.2): n % 100 in 11…19, or n % 10 in {0, 5…9}."""
    return 11 <= n % 100 <= 19 or n % 10 == 0 or 5 <= n % 10 <= 9


# ====================================================================== tracings: WORK-05 stage 3, IDA-03

def transform(at, rot: int, flip: bool) -> tuple[int, int]:
    """A point of a moving sheet (relative to its cell) under flip (mirror in x) then rotation clockwise (y down)."""
    x, y = int(at[0]), int(at[1])
    if flip:
        x = -x
    for _ in range((int(rot) // 90) % 4):
        x, y = -y, x
    return x, y


def positions(grid) -> list[tuple[int, bool, tuple[int, int]]]:
    gx, gy = int(grid[0]), int(grid[1])
    return [(r, f, (x, y)) for r in ROTS for f in (False, True) for x in range(gx) for y in range(gy)]


def sheets_whole_at(sh: dict, rot: int, flip: bool, cell) -> bool:
    """WORK-05 stage 3: all halves of A meet the opposite halves of B, same mark, same cell."""
    a = {(tuple(p["at"]), p["mark"]): p["half"] for p in sh.get("a") or []}
    got = {}
    for p in sh.get("b") or []:
        x, y = transform(p["at"], rot, flip)
        hv = transform(HALF_VEC[p["half"]], rot, flip)
        got[((x + cell[0], y + cell[1]), p["mark"])] = VEC_HALF[hv]
    if set(got) != set(a):
        return False
    return all(HALF_VEC[a[k]] == tuple(-c for c in HALF_VEC[got[k]]) for k in a)


def sheets_whole(sh: dict) -> list:
    return [(r, f, c) for r, f, c in positions(sh.get("grid") or [7, 7]) if sheets_whole_at(sh, r, f, c)]


def ida03_cover(v: dict, sheet: str, rot: int, flip: bool, cell) -> bool:
    """IDA-03: every line of Ida's sheet lies under the same line of the fragment, and the sheet has the mark."""
    marks = v.get("sheets_markup") or {}
    want = {(tuple(p["at"]), p["f"]) for p in marks.get(sheet) or []}
    if not any(f == "pendulum_square" for _, f in want):
        return False
    have = set()
    for p in v.get("fragment") or []:
        x, y = transform(p["at"], rot, flip)
        have.add(((x + cell[0], y + cell[1]), p["f"]))
    return want <= have


def ida03_matches(v: dict) -> list:
    out = []
    for s in v.get("sheets") or []:
        for r, f, c in positions(v.get("grid") or [7, 7]):
            if ida03_cover(v, s, r, f, c):
                out.append((s, r, f, c))
    return out


def _pos(d: dict) -> tuple:
    return int(d.get("rot", 0)) % 360, bool(d.get("flip", False)), tuple(int(x) for x in d.get("cell", [0, 0]))


# ====================================================================== CASE-03: the board (6.5)

def chip_src(c) -> str:
    return str(c.get("from", "always")) if isinstance(c, dict) else str(c)


def case03_pool(v: dict, lvl: str, owned) -> dict:
    out = {}
    for typ, chips in (v.get("chips") or {}).items():
        for cid, c in chips.items():
            if isinstance(c, dict) and "levels" in c and lvl not in c["levels"]:
                continue
            src = chip_src(c)
            if src != "always" and not owned(src):
                continue
            out[cid] = typ
    return out


def case03_blanks(v: dict, lvl: str) -> list:
    rep = v.get("report") or {}
    blanks = v.get("blanks") or {}
    out = []
    for para in rep.get("paragraphs") or []:
        for s in rep.get(f"{para}_sentences") or list((blanks.get(para) or {}).keys()):
            out.append((para, s, (blanks.get(para) or {}).get(s) or {}))
    return out


def case03_run(v: dict, lvl: str, owned) -> dict:
    """{blanks, pool, right: {blank: [chips]}, faults, space}."""
    pool = case03_pool(v, lvl, owned)
    blanks = case03_blanks(v, lvl)
    faults, right, space = [], {}, 1
    for para, bid, b in blanks:
        typ = b.get("type")
        ok = [c for c in b.get("answer") or [] if c in pool]
        right[bid] = ok
        same = [c for c, t in pool.items() if t == typ]
        space *= max(1, len(same))
        if not ok:
            faults.append(f"{bid}: no right chip in the pool")
        elif len(ok) > 1 and not b.get("any_of"):
            faults.append(f"{bid}: {len(ok)} right chips")
        if len(same) <= len(ok):
            faults.append(f"{bid}: no false chip of type {typ}")
    return {"blanks": blanks, "pool": pool, "right": right, "faults": faults, "space": space}


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    """slices/slice_06.yaml → d["slice6"] (11.1); its events and debug start points join the common lists."""
    p = data_dir / "slices" / "slice_06.yaml"
    raw = (yaml.safe_load(p.read_text(encoding="utf-8")) or {}) if p.exists() else {}
    d["slice6"] = raw.get("slice") or {}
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
        for sp in (d["slice6"].get("debug") or {}).get(key, []) or []:
            if sp.get("id") not in known:
                lst.append(sp)
    drawer_overlays(d, rep)


def _drawer_cells(v) -> tuple[int, int] | None:
    if isinstance(v, (list, tuple)) and len(v) == 2:
        try:
            return int(v[0]), int(v[1])
        except (TypeError, ValueError):
            return None
    return None


def drawer_overlays(d: dict, rep) -> None:
    """Overlay `kind: drawer` (zone 6, layer cabinet_drawer_open, spec 5.5): a drawer of a cabinet pulled out — the
    one of values `cell_from` ([row from top, col from left]). Its place is the blockout anchor `anchors` (with {r},
    {c}) of pano_anchors.yaml; the game gets every cell's angles (`cells`: "r3c5" → yaw / pitch / size_deg), because
    the values profile and the level are chosen at run time. Every value of every profile and level needs its anchor."""
    pa = (d.get("pano_anchors") or {}).get("viewpoints") or {}
    for vid, vp in d["viewpoints"].items():
        for ov in vp.get("overlays", []) or []:
            if ov.get("kind") != "drawer":
                continue
            w = f"viewpoint {vid} overlay {ov.get('id')}"
            anchors = (pa.get(vid) or {}).get("anchors") or {}
            pat = str(ov.get("anchors", ""))
            if "{r}" not in pat or "{c}" not in pat:
                rep.err(f"{w}: drawer needs anchors: <name with {{r}} and {{c}}>")
                continue
            cells = {}
            for name, a in anchors.items():
                m = re.fullmatch(re.escape(pat).replace(r"\{r\}", r"(\d+)").replace(r"\{c\}", r"(\d+)"), name)
                if m:
                    cells[f"r{int(m.group(1))}c{int(m.group(2))}"] = {k: a[k] for k in ("yaw", "pitch", "size_deg")}
            ov["cells"] = cells
            pz, _, key = str(ov.get("cell_from", "")).partition(".")
            for prof, pv in (d.get("values") or {}).items():
                entry = (pv or {}).get(pz) or {}
                for lv in ("easy", "normal", "hard"):
                    v = dict(entry.get("all") or {})
                    v.update(entry.get(lv) or {})
                    rc = _drawer_cells(v.get(key))
                    if rc is None:
                        rep.err(f"{w}: values {prof} {ov.get('cell_from')} ({lv}) is not [row, col]")
                    elif f"r{rc[0]}c{rc[1]}" not in cells:
                        rep.err(f"{w}: values {prof} {ov.get('cell_from')} ({lv}) = {list(rc)} — no anchor "
                                f"{pat.replace('{r}', str(rc[0])).replace('{c}', str(rc[1]))} in pano_anchors.yaml")


def zone6_vp(d: dict, vid: str) -> bool:
    loc = (d["viewpoints"].get(vid) or {}).get("location", "")
    return loc in (d.get("slice6") or {}).get("locations", [])


def awaiting_render(d: dict, vid: str) -> bool:
    """Staged check (as zone 4): a zone-6 viewpoint whose blockout panorama (programmer 2, blockout_zone6.gd) is not
    rendered yet — its close-ups wait for that render, a missing picture is a warning. Turns back into an error by
    itself once assets/pano/<panorama> exists."""
    if not zone6_vp(d, vid):
        return False
    pano = str((d["viewpoints"].get(vid) or {}).get("panorama", ""))
    root = Path(__file__).resolve().parent.parent / "assets" / "pano"
    return not any((root / f"{pano}.{e}").exists() for e in ("jpg", "png", "webp"))


def _vps6(d: dict) -> list[str]:
    return [v for v in d["viewpoints"] if zone6_vp(d, v)]


def blockout_pending(d: dict) -> bool:
    vps = _vps6(d)
    return bool(vps) and all(awaiting_render(d, v) for v in vps)


def item_awaiting_render(d: dict, iid: str) -> bool:
    """A zone-6 item (slice_06.yaml items_new) while the zone-6 blockout is not rendered: its bag icon comes from the
    same blockout (IconModels, tools/render_icons.sh)."""
    return iid in ((d.get("slice6") or {}).get("items_new") or []) and blockout_pending(d)


# ====================================================================== data_build: checks (spec 11.2)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE6_PUZZLES):
            continue
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


def check_ida01(d, rep, prof, vals) -> None:
    """11.2 п. 3, п. 9."""
    for lvl in LEVELS:
        v = values(vals, "PZ-IDA-01", lvl)
        w = f"values/{prof}.yaml PZ-IDA-01.{lvl}"
        facts = list(v.get("facts") or [])
        rows = list(v.get("rows") or [])
        if not rows or not facts:
            rep.err(f"{w}: rows and facts (6.1)")
            continue
        if len(facts) > MAX_FACTS:
            rep.err(f"{w}: {len(facts)} entries — no more than {MAX_FACTS} on a screen (6.1)")
        for f in facts:
            if f.get("rule") not in RULES:
                rep.err(f"{w}: entry {f.get('id')} rule '{f.get('rule')}' unknown ({', '.join(RULES)})")
            if f.get("where") not in WHERE:
                rep.err(f"{w}: entry {f.get('id')} where '{f.get('where')}' — {', '.join(WHERE)}")
            if f.get("id") not in (d.get("strings") or {}) and d.get("strings"):
                rep.err(f"{w}: entry {f.get('id')} has no text (slice-06-texts 7.1)")
        ans = answer_table(v)
        if set(ans) != set(rows):
            rep.err(f"{w}: answer must name every row {rows}")
            continue
        sols = ida01_solutions(v)
        if len(sols) != 1:
            rep.err(f"{w}: the entries allow {len(sols)} tables — exactly one (11.2 п. 3)")
        elif sols[0] != ans:
            rep.err(f"{w}: the only table the entries allow is not `answer` ({sols[0]})")
        story = v.get("story") or {}
        bird = ans.get("bird") or {}
        if bird.get("year") != int(story.get("bird_year", 1901)) or bird.get("mech") != story.get("bird_mech"):
            rep.err(f"{w}: the Goldfinch is the 1901 automaton with the anchor escapement — story (10.2)")
        if tuple(v.get("answer_drawer") or ()) != ida01_drawer(v):
            rep.err(f"{w}: answer_drawer {v.get('answer_drawer')} is not the drawer of the {story.get('bird_year')} row "
                    f"{ida01_drawer(v)}")
        extra = ida01_extra(v) if len(sols) == 1 else []
        marked = [f["id"] for f in facts if f.get("extra")]
        if lvl == "normal" and len(extra) != 1:
            rep.err(f"{w}: normal — exactly one spare entry (min + 1), got {extra or 'none'} (11.2 п. 3)")
        if lvl == "hard" and extra:
            rep.err(f"{w}: hard — no spare entries, spare: {extra} (11.2 п. 3)")
        if len(sols) == 1 and sorted(extra) != sorted(marked):
            rep.err(f"{w}: the spare entries are {extra or 'none'}, marked extra: {marked or 'none'}")
        if lvl == "hard":
            places = {f.get("where") for f in facts}
            if len(places) < 3:
                rep.err(f"{w}: hard — the entries lie in at least 3 places, got {sorted(places)} (11.2 п. 3)")
            if len(sols) == 1:
                used_y = {x["year"] for x in sols[0].values()}
                used_d = {x["drawer"] for x in sols[0].values()}
                spare = [y for y in (v.get("chips") or {}).get("years", []) if int(y) not in used_y] + \
                        [d_ for d_ in (v.get("chips") or {}).get("drawers", []) if tuple(d_) not in used_d]
                if len(spare) != 2:
                    rep.err(f"{w}: hard — one spare year chip and one spare drawer chip, got {spare}")
        grid = v.get("grid") or [4, 6]
        for col in ((v.get("chips") or {}).get("drawers") or []):
            if not (1 <= int(col[0]) <= int(grid[0]) and 1 <= int(col[1]) <= int(grid[1])):
                rep.err(f"{w}: drawer {col} is off the {grid[0]} × {grid[1]} cabinet")
        if lvl != "easy" and ida01_space(v) < 300:
            rep.err(f"{w}: space {ida01_space(v)} < 300 (6.6)")
        for k in ("gap_scribe_bird", "gap_gate_musician"):
            if k in v and not lot_form_ok(int(v[k])):
                rep.err(f"{w}: {k} = {v[k]} — RU «через {{gap}} лет» needs a «лет» number (11.2 п. 9)")
    for lvl in LEVELS:
        if values(vals, "PZ-IDA-01", lvl).get("check") != {"easy": "row", "normal": "count_rows", "hard": "wrong_only"}[lvl]:
            rep.err(f"values/{prof}.yaml PZ-IDA-01.{lvl}.check (10.1)")


def check_ida02(d, rep, prof, vals) -> None:
    """11.2 п. 6."""
    want = {"easy": (6, 0, False), "normal": (8, 1, True), "hard": (10, 2, True)}
    for lvl in LEVELS:
        v = values(vals, "PZ-IDA-02", lvl)
        w = f"values/{prof}.yaml PZ-IDA-02.{lvl}"
        n, dec, rot = want[lvl]
        if int(v.get("pieces", 0)) != n or int(v.get("decoys", -1)) != dec or bool(v.get("rotation")) != rot:
            rep.err(f"{w}: pieces {n}, decoys {dec}, rotation {rot} (6.2)")
        where = v.get("where") or {}
        if sum(int(x) for x in where.values()) != int(v.get("pieces", 0)):
            rep.err(f"{w}: where {where} must sum to the pieces")
        sew = list(v.get("sewing") or [])
        if len(sew) != int(where.get("sewing", 0)) or len(set(sew)) != len(sew):
            rep.err(f"{w}: sewing {sew} — {where.get('sewing', 0)} distinct pieces (6.2)")
        half = int(v.get("pieces", 0)) // 2
        names = {f"{p}{i}" for p in "ab" for i in range(half)}
        for s in sew:
            if s not in names:
                rep.err(f"{w}: sewing piece {s} is not a letter piece ({sorted(names)})")


def check_work05(d, rep, prof, vals) -> None:
    """11.2 п. 4."""
    rings = {"easy": 4, "normal": 5, "hard": 6}
    for lvl in LEVELS:
        v = values(vals, "PZ-WORK-05", lvl)
        w = f"values/{prof}.yaml PZ-WORK-05.{lvl}"
        dsrc = str(v.get("drawer_from", "")).split(".")
        csrc = str(v.get("code_from", "")).split(".")
        if dsrc != ["PZ-IDA-01", "answer_drawer"] or csrc != ["PZ-WORK-03", "answer"]:
            rep.err(f"{w}: drawer_from PZ-IDA-01.answer_drawer, code_from PZ-WORK-03.answer (through keys, 10.1)")
            continue
        code = list(values(vals, "PZ-WORK-03", lvl).get("answer") or [])
        drawer = values(vals, "PZ-IDA-01", lvl).get("answer_drawer") or []
        if int(v.get("rings", 0)) != rings[lvl] or len(code) != rings[lvl]:
            rep.err(f"{w}: rings {v.get('rings')} / code {len(code)} — {rings[lvl]} (6.3)")
        start = list(v.get("rings_start") or [])
        if len(start) != len(code) or any(str(a) == str(b) for a, b in zip(start, code)):
            rep.err(f"{w}: rings_start {start} must differ from the code {code} on every ring (10.1)")
        if len(drawer) != 2:
            rep.err(f"{w}: no drawer from IDA-01")
        if lvl != "easy" and 24 * 8 ** len(code) < 300:
            rep.err(f"{w}: stages 1–2 space < 300")
        sh = dict(v.get("sheets") or {})
        whole = sheets_whole(sh)
        tgt = _pos(sh.get("target") or {})
        if whole != [tgt]:
            rep.err(f"{w}: both marks are whole at {whole} — only at target {tgt} (11.2 п. 4, 8 · 49 positions)")
        st = _pos(v.get("sheets_start") or {})
        if st == tgt:
            rep.err(f"{w}: sheets_start is the target")
        if lvl == "easy" and (st[0], st[1]) != (tgt[0], tgt[1]):
            rep.err(f"{w}: easy — tracing B starts turned right (6.3)")
        if lvl != "easy" and len(positions(sh.get("grid") or [7, 7])) < 300:
            rep.err(f"{w}: stage 3 space < 300")
        if bool(v.get("sheets_register_symmetric")) != (lvl == "hard"):
            rep.err(f"{w}: sheets_register_symmetric — hard only (6.3)")
        if str(v.get("sheets_check")) != ("snap_auto" if lvl == "easy" else "button"):
            rep.err(f"{w}: sheets_check — easy snap_auto, normal / hard button (6.3)")


def check_ida03(d, rep, prof, vals) -> None:
    """11.2 п. 5."""
    nsheets = {"easy": 1, "normal": 2, "hard": 3}
    for lvl in LEVELS:
        v = values(vals, "PZ-IDA-03", lvl)
        w = f"values/{prof}.yaml PZ-IDA-03.{lvl}"
        sheets = list(v.get("sheets") or [])
        if len(sheets) != nsheets[lvl] or v.get("correct") not in sheets:
            rep.err(f"{w}: {nsheets[lvl]} sheets with `{v.get('correct')}` (6.4)")
        if lvl == "hard" and "wheel_decoy" not in sheets:
            rep.err(f"{w}: hard — the sheet wheel_decoy (6.4)")
        m = ida03_matches(v)
        tgt = _pos(v.get("target") or {})
        if m != [(v.get("correct"),) + tgt]:
            rep.err(f"{w}: the fragment covers a sheet to the mark at {m} — only `{v.get('correct')}` at {tgt} (11.2 п. 5)")
        if "wheel_decoy" in sheets:
            big = [p for p in (v.get("sheets_markup") or {}).get("wheel_decoy") or [] if p["f"] == "wheel_big"]
            frag_big = [p for p in v.get("fragment") or [] if p["f"] == "wheel_big"]
            hits = [1 for r, f, c in positions(v.get("grid") or [7, 7]) for b in big for fb in frag_big
                    if tuple(x + y for x, y in zip(transform(fb["at"], r, f), c)) == tuple(b["at"])]
            if not hits:
                rep.err(f"{w}: wheel_decoy — its big wheel must meet the fragment's somewhere (the false match, 6.4)")
        st = _pos(v.get("start") or {})
        if lvl == "easy" and (st[0], st[1]) != (tgt[0], tgt[1]):
            rep.err(f"{w}: easy — the fragment starts turned right, next to the target (6.4)")
        if lvl != "easy" and len(sheets) * len(positions(v.get("grid") or [7, 7])) < 300:
            rep.err(f"{w}: space < 300")


def check_case03(d, rep, prof, vals) -> None:
    """11.2 п. 7: both branches of Ф-III-1 (letters, the chapel photograph, both)."""
    owns = {"letters": {"CL-GRANDMA"}, "chapel": {"CL-WELD-BROOCH"}, "both": {"CL-GRANDMA", "CL-WELD-BROOCH"}}
    gaps = {"easy": 7, "normal": 8, "hard": 9}
    for lvl in LEVELS:
        v = values(vals, "PZ-CASE-03", lvl)
        w = f"values/{prof}.yaml PZ-CASE-03.{lvl}"
        for branch, have in owns.items():
            run = case03_run(v, lvl, lambda s, h=have: s in h or not s.startswith("CL-"))
            for fl in run["faults"]:
                rep.err(f"{w} ({branch}): {fl} (11.2 п. 7)")
            if len(run["blanks"]) != gaps[lvl]:
                rep.err(f"{w}: {len(run['blanks'])} blanks — {gaps[lvl]} (6.5)")
            if lvl != "easy" and run["space"] < 300:
                rep.err(f"{w} ({branch}): space {run['space']} < 300 (6.6)")
            ev = [c for c, t in run["pool"].items() if t == "evidence"]
            for cid in ("cl_grandma", "cl_weld_brooch"):
                src = chip_src(((v.get("chips") or {}).get("evidence") or {}).get(cid))
                if (cid in ev) != (src in have):
                    rep.err(f"{w} ({branch}): {cid} in the pool only when the card is owned (11.2 п. 7)")
        if sorted(v.get("brooch_proof_any_of") or []) != ["CL-GRANDMA", "CL-WELD-BROOCH"]:
            rep.err(f"{w}: brooch_proof_any_of [CL-GRANDMA, CL-WELD-BROOCH] (10.1)")
        for t in v.get("multi_use") or []:
            if t != "mark":
                rep.err(f"{w}: multi_use — the marks only (6.5)")


def check_texts(d, rep) -> None:
    """11.2 п. 9: every {param} of the catalogue entries is a key of values PZ-IDA-01 (or the drawer / year of the
    answer); no bare digits in the entries (the numbers come from values)."""
    import re
    st = d.get("strings") or {}
    known = {"gap_scribe_bird", "gap_gate_musician", "bellows_before", "drawer_icon", "year"}
    for k, v in st.items():
        if not k.startswith("f.") or not isinstance(v, dict):
            continue
        for lang in ("ru", "en"):
            t = str(v.get(lang) or "")
            for p in re.findall(r"\{([a-z_]+)\}", t):
                if p not in known:
                    rep.err(f"string {k}.{lang}: {{{p}}} is not a value of PZ-IDA-01 (11.2 п. 9)")
            if re.search(r"\d", t):
                rep.err(f"string {k}.{lang}: a bare number — numbers come from values (11.2 п. 9)")


def check_flow(d, rep) -> None:
    """The engine side: every zone-6 puzzle names a built screen; the slice names real events and viewpoints."""
    for n in d.get("progression", {}).get("nodes", []) or []:
        if n.get("zone") != 6 or n.get("kind") != "puzzle":
            continue
        scr = n.get("screen")
        if scr not in ZONE6_SCREENS and not (scr == "board" and n.get("id") == "PZ-CASE-03"):
            rep.err(f"{n.get('id')}: zone-6 screen '{scr}' is not built (Zone6PuzzleScreen: {', '.join(ZONE6_SCREENS)})")
    s6 = d.get("slice6") or {}
    if not d.get("events"):
        return
    for key in ("confession", "end"):
        ev = str((s6.get(key) or {}).get("event", ""))
        if ev and ev not in d.get("events", {}) and not any(n.get("id") == ev for n in d.get("progression", {}).get("nodes", []) or []):
            rep.err(f"slice_06 {key}: event {ev} is unknown")
    for vid in s6.get("viewpoints_new") or []:
        if vid not in d.get("viewpoints", {}):
            rep.err(f"slice_06 viewpoints_new: {vid} is not in viewpoints.yaml")
    # 11.2 п. 11: no puzzle needs a topic of the talks
    for n in d.get("progression", {}).get("nodes", []) or []:
        if n.get("zone") == 6 and n.get("kind") == "puzzle":
            req = n.get("requires") or {}
            flat = yaml.safe_dump(req)
            if "IDAL." in flat or "MARTHA." in flat or "heard" in flat:
                rep.err(f"{n['id']}: needs a topic of a talk (11.2 п. 11)")
    # 11.2 п. 12: the fragment is not used up in zone 6; its copy comes with it
    frag = (d.get("items") or {}).get("IT-BLUEPRINT-FRAG") or {}
    if frag.get("consumed_by"):
        rep.err("IT-BLUEPRINT-FRAG: not used up in zone 6 (11.2 п. 12)")
    w5 = next((n for n in d.get("progression", {}).get("nodes", []) or [] if n.get("id") == "PZ-WORK-05"), {})
    if w5 and not {"IT-BLUEPRINT-FRAG", "SNAP-BLUEPRINT"} <= set(w5.get("unlocks") or []):
        rep.err("PZ-WORK-05: unlocks IT-BLUEPRINT-FRAG with its copy SNAP-BLUEPRINT (11.2 п. 12)")


def _req_ok(req: dict, done: set) -> bool:
    req = req or {}
    if not all(str(x) in done for x in req.get("all_of") or []):
        return False
    anys = req.get("any_of") or []
    if anys and not any(all(str(x) in done for x in grp) for grp in anys):
        return False
    for key in ("clues", "items"):
        if not all(str(x) in done for x in req.get(key) or []):
            return False
    return all(str(f) in done for f in req.get("flags") or [])


def graph_walk(d: dict, branch: str) -> list:
    """11.2 п. 1: the zone from its entry to EV-ZONE6-END by one branch of Ф-III-1 — "letters" (IDA-02), "chapel6"
    (CHAP-04 now, in zone 6), "chapel5" (CHAP-04 already solved in zone 5). Returns the order of the solved nodes,
    the last one EV-ZONE6-END, or the stuck order without it."""
    nodes = [n for n in d.get("progression", {}).get("nodes", []) or []]
    done = {"ev.EV-ZONE6-ENTER", "CL-CABINET-CIPHER"}
    for n in nodes:
        if int(n.get("zone", 0) or 0) < 6 and n.get("id") != "PZ-CHAP-04":
            done.add(n["id"])
            done.update(str(u) for u in n.get("unlocks") or [])
    skip = {"letters": {"PZ-CHAP-04"}, "chapel6": {"PZ-IDA-02"}, "chapel5": {"PZ-IDA-02"}}[branch]
    if branch == "chapel5":
        done.update(["PZ-CHAP-04", "CL-WELD-BROOCH"])
    pool = [n for n in nodes if int(n.get("zone", 0) or 0) == 6 or n.get("id") == "PZ-CHAP-04"]
    order: list = []
    progress = True
    while progress:
        progress = False
        for n in pool:
            nid = n["id"]
            if nid in done or nid in skip or not _req_ok(n.get("requires") or {}, done):
                continue
            done.add(nid)
            done.update(str(u) for u in n.get("unlocks") or [])
            if nid.startswith("EV-"):
                done.add("ev." + nid)
            if nid == "EV-P25":
                done.add("GT-P25")
            order.append(nid)
            progress = True
    return order


def check_graph(d, rep) -> None:
    mand = [n["id"] for n in d.get("progression", {}).get("nodes", []) or []
            if int(n.get("zone", 0) or 0) == 6 and n.get("mandatory")]
    for branch in ("letters", "chapel6", "chapel5"):
        order = graph_walk(d, branch)
        if not order or order[-1] != "EV-ZONE6-END":
            rep.err(f"zone 6 graph ({branch}): stuck after {order} (11.2 п. 1)")
        miss = [m for m in mand if m not in order]
        if miss:
            rep.err(f"zone 6 graph ({branch}): mandatory {miss} not reached")


def check(d: dict, rep, check_line=None) -> dict:
    test_vals = d["values"].get("test") or {}
    if not any(k in test_vals for k in ZONE6_PUZZLES):
        return {}
    if "release" in d["values"] and not any(k in (d["values"].get("release") or {}) for k in ZONE6_PUZZLES):
        rep.err("values/release.yaml: no zone 6 values (spec 10.2)")
    for prof, vals in _profiles(d):
        check_ida01(d, rep, prof, vals)
        check_ida02(d, rep, prof, vals)
        check_work05(d, rep, prof, vals)
        check_ida03(d, rep, prof, vals)
        check_case03(d, rep, prof, vals)
    check_texts(d, rep)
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
            v1 = values(vals, "PZ-IDA-01", lvl)
            sols = ida01_solutions(v1)
            w5 = values(vals, "PZ-WORK-05", lvl)
            i3 = values(vals, "PZ-IDA-03", lvl)
            print(f"  {lvl}: IDA-01 solutions {len(sols)}, spare entries {ida01_extra(v1)}, drawer {ida01_drawer(v1)}, "
                  f"space {ida01_space(v1)}; WORK-05 code {values(vals, 'PZ-WORK-03', lvl).get('answer')}, "
                  f"marks whole at {sheets_whole(dict(w5.get('sheets') or {}))}; IDA-03 matches {ida03_matches(i3)}")
            v3 = values(vals, "PZ-CASE-03", lvl)
            for branch, have in (("letters", {"CL-GRANDMA"}), ("chapel", {"CL-WELD-BROOCH"})):
                run = case03_run(v3, lvl, lambda s, h=have: s in h or not s.startswith("CL-"))
                print(f"    CASE-03 ({branch}): {len(run['blanks'])} blanks, pool {len(run['pool'])}, space {run['space']}, "
                      f"faults {run['faults'] or 'none'}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    data_dir = Path(__file__).resolve().parent.parent / "data"
    return report(data_dir) if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
