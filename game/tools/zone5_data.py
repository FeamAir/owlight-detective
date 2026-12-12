#!/usr/bin/env python3
"""Zone 5 «Утро дня 2: мастерская, солнечные часы, часовня» (docs/levels/slice-05-spec.md v0.2): solvers, checks.

data_build.py calls check() — spec 11.2. The solvers are plain functions (tools/test_zone5_solvers.py calls them on the
values of both profiles):

  work01_code(vals, lvl)        → the door's four signs = PZ-LIB-02 payload (the through key, no copy — 11.2 п. 2)
  work03_decode(strip)          → (numbers, faults): Tarn's cipher on the printed strip — 1–7 a sign's number,
                                  11 «again» (the previous number once more), 12 «end»; no 8, 9, 10 (11.2 п. 3)
  work03_signs(v)               → the wheels' signs (numbers → signs by signs.yaml)
  chap02_cells(v, stars)        → the mirror cell of the eye and of every star (positions of LL-2 on the grid)
  chap02_slab_order(v)          → the slabs lit along the lead line, in order — the answer of CHAP-03 (11.2 п. 7–8)
  chap04_space(v)               → the search space of the three answers (figure, figure, mark)

Waiting for spec v0.3 (coordinator, 12.12 — the rule must be seen in the world): MAZE-02, MAZE-03 (and the 6-step
solver 6.12a with CHAP-01), CHAP-03, WORK-06. Their checks join when their values do.

  python3 game/tools/zone5_data.py --report      # solver results for both profiles
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
ZONE5_PUZZLES = ("PZ-WORK-01", "PZ-WORK-02", "PZ-WORK-03", "PZ-CHAP-02", "PZ-CHAP-04")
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
    cols, rows = int(grid[0]), int(grid[1])
    return min(cols - 1, int(float(pos[0]) * cols)), min(rows - 1, int(float(pos[1]) * rows))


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


def chap04_options(v: dict, signs: list[dict]) -> list[str]:
    mo = v.get("mark_options")
    if isinstance(mo, list):
        return [str(x) for x in mo]
    return [f"{s['id']}_{shape}" for s in signs for shape in MARK_SHAPES]


def chap04_space(v: dict, signs: list[dict]) -> int:
    n = int(v.get("figures", 0))
    return n * (n - 1) * len(chap04_options(v, signs))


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


def check_codes(d, rep, prof, vals, signs: list[dict]) -> None:
    """11.2 п. 11: the sign codes of zone 5 never run as a sequence inside the codes of zones 1–4 (nor they in it)."""
    ids = {str(s["id"]) for s in signs}
    seqs = _sign_seqs(vals, ids)
    mine = {k: s for k, s in seqs.items() if k.split(".")[0] in ZONE5_PUZZLES and k.endswith(".answer")}
    for k, s in mine.items():
        for k2, s2 in seqs.items():
            if k2.split(".")[0] in ZONE5_PUZZLES or len(s2) > 8:
                continue
            if _contains(s2, s) or _contains(s, s2):
                rep.err(f"values/{prof}.yaml: {k} {s} runs inside {k2} {s2} as a sequence (spec 11.2 п. 11)")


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


def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE5_PUZZLES):
            continue
        # the engine's fall-back: an ID missing in the profile is read from test
        merged = dict(d["values"].get("test") or {})
        merged.update(vals)
        yield prof, merged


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
        check_chap02(d, rep, prof, vals, signs)
        check_chap04(d, rep, prof, vals, signs)
        check_codes(d, rep, prof, vals, signs)
    return {}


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
            print(f"  {lvl}: WORK-01 {work01_code(vals, lvl)}; WORK-03 {work03_decode(w3.get('strip'))[0]} → "
                  f"{work03_signs(w3, signs)}; CHAP-02 cells {chap02_cells(vals, c2, lvl)} → slabs along the line "
                  f"{chap02_slab_order(c2)}; CHAP-04 space {chap04_space(c4, signs)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    data_dir = Path(__file__).resolve().parent.parent / "data"
    return report(data_dir) if args.report else 0


if __name__ == "__main__":
    sys.exit(main())
