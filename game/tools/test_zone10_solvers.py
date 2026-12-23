#!/usr/bin/env python3
"""Unit tests of the zone-10 solvers (tools/zone10_data.py, slice-10-spec v0.3 6.1–6.11 / 11.2): the spec's worked
examples, the uniqueness of every answer in values/test.yaml and release.yaml (the gear panel and the bookcase door —
a space of at least 300), the BOIL-02 layout generator (decision 78 п. 7) and bad values the checks must catch.

    python3 game/tools/test_zone10_solvers.py
"""
from __future__ import annotations

import copy
import functools
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
LEVELS = ("easy", "normal", "hard")
PROFILES = ("test", "release")


@functools.lru_cache(maxsize=None)
def _profile_raw(prof: str) -> dict:
    return z10._vals(DATA, prof)


def _vals(prof: str) -> dict:
    return copy.deepcopy(_profile_raw(prof))


def _v(prof: str, pz: str, lvl: str) -> dict:
    return z10.values(_vals(prof), pz, lvl)


def _outlets(prof: str, lvl: str) -> dict:
    return _v(prof, "PZ-BOIL-03", lvl).get("outlets") or {}


class Cel04(unittest.TestCase):
    """6.2: the three cylinders; the classic 8 / 5 / 3 takes seven transfers."""

    def test_spec_example(self):
        v = {"caps": [8, 5, 3], "start": [8, 0, 0], "goal": [4, 4, 0]}
        self.assertEqual(len(z10.cel04_shortest(v)), 7)

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-CEL-04", lvl)
                self.assertEqual(z10.cel04_faults(v, lvl), [], f"{prof} {lvl}")
                self.assertEqual(len(z10.cel04_shortest(v)), int(v["shortest"]), f"{prof} {lvl}")

    def test_bad_values_caught(self):
        v = _v("test", "PZ-CEL-04", "normal")
        v["shortest"] = 5
        self.assertTrue(z10.cel04_faults(v, "normal"))
        v = _v("test", "PZ-CEL-04", "hard")
        v["goal"] = [5, 4, 1]
        self.assertTrue(z10.cel04_faults(v, "hard"))


class Boil01(unittest.TestCase):
    """6.6: one filling (and the lever) turns the tower right; the space ≥ 300 on normal / hard; the trap chain turns
    it backwards."""

    def test_every_profile_unique(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-01", lvl)
                self.assertEqual(z10.boil01_faults(v, lvl), [], f"{prof} {lvl}")
                self.assertEqual(len(z10.boil01_solutions(v)), 1, f"{prof} {lvl}")
                if lvl != "easy":
                    self.assertGreaterEqual(z10.boil01_space(v), 300, f"{prof} {lvl}")

    def test_spec_rule(self):
        # E 24 cw, bridge 42: a wheel of 18 meshes (24 + 18 = 42); one mesh more — the direction flips
        v = _v("test", "PZ-BOIL-01", "easy")
        self.assertEqual(z10.boil01_eval(v, {"L1": 18}, None), "ok")
        self.assertNotEqual(z10.boil01_eval(v, {"L1": 12}, None), "ok")

    def test_bad_values_caught(self):
        v = _v("test", "PZ-BOIL-01", "normal")
        v["tray"] = [w for w in v["tray"] if w != 30]      # the answer wheel gone: no way through
        self.assertTrue(z10.boil01_faults(v, "normal"))
        v = _v("test", "PZ-BOIL-01", "hard")
        v["answer"] = {"U1": 12, "U2": 36, "lever": "tower"}
        self.assertTrue(z10.boil01_faults(v, "hard"))


class Boil02(unittest.TestCase):
    """6.5: exactly one steam network on every layout; the generator reproduces the values from their seeds."""

    def test_every_profile_one_network(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-02", lvl)
                o = _outlets(prof, lvl)
                self.assertEqual(z10.boil02_faults(v, lvl, o), [], f"{prof} {lvl}")
                self.assertEqual(len(z10.boil02_solutions(v, o, cap=5)), 1, f"{prof} {lvl}")

    def test_generator_reproduces_values(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-02", lvl)
                g = z10.boil02_generate(z10.SEEDS[(prof, lvl)], lvl, _outlets(prof, lvl))
                self.assertEqual([str(r) for r in v["rows"]], g["rows"], f"{prof} {lvl}")
                self.assertEqual(int(v["inlet"]), g["inlet"], f"{prof} {lvl}")
                self.assertEqual(len(z10.boil02_solutions(g, _outlets(prof, lvl), cap=3)), 1, f"{prof} {lvl}")

    def test_generator_other_seeds_unique(self):
        for lvl in LEVELS:
            for seed in (1, 2, 3):
                o = _outlets("test", lvl)
                g = z10.boil02_generate(seed, lvl, o)
                self.assertEqual(len(z10.boil02_solutions(g, o, cap=3)), 1, f"{lvl} seed {seed}")
                g = z10.boil02_pick(seed, lvl, o)
                self.assertEqual(z10.boil02_faults(g, lvl, o), [], f"{lvl} picked from seed {seed}: {g['seed']}")

    def test_designer_criteria(self):
        # 14.3 B5: ≥ 4 turns, by a house outlet, the valve and tower not side by side — the rejected release Н 20501
        o = _outlets("release", "normal")
        old = z10.boil02_generate(20501, "normal", o)
        faults = z10.boil02_look_faults(old, o)
        self.assertEqual(len(faults), 3, faults)
        self.assertEqual(z10.SEEDS[("release", "normal")], 20503)
        for prof in PROFILES:
            for lvl in LEVELS:
                lk = z10.boil02_look(_v(prof, "PZ-BOIL-02", lvl), _outlets(prof, lvl))
                self.assertTrue(lk["turns"] >= 4 and lk["near_house"] and lk["vt_apart"], f"{prof} {lvl}: {lk}")

    def test_straight_section_symmetry(self):
        # 6.5 п. 6 (v0.4): a straight section at 0 = 2 and 1 = 3 — one position for the solver, both run the steam
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-02", lvl)
                o = _outlets(prof, lvl)
                grid = z10.parse_grid(v)
                self.assertEqual(len(z10.masks_of("I")), 2)
                ans = {tuple(int(t) for t in k.split(",")): int(r) for k, r in v["answer"].items()}
                flipped = {k: (r + 2) % 4 if grid[k[1]][k[0]]["kind"] == "I" else r for k, r in ans.items()}
                self.assertTrue(any(grid[k[1]][k[0]]["kind"] == "I" for k in ans) or lvl == "easy", f"{prof} {lvl}")
                self.assertTrue(z10.boil02_flow(v, o, flipped)["ok"], f"{prof} {lvl}: the straight ones turned by 180°")

    def test_bad_values_caught(self):
        v = _v("test", "PZ-BOIL-02", "normal")
        rows = [r.replace("*", "") for r in v["rows"]]       # nothing fixed: more than one network or too few fixed
        v["rows"] = rows
        self.assertTrue(z10.boil02_faults(v, "normal", _outlets("test", "normal")))
        v = _v("test", "PZ-BOIL-02", "easy")
        v["answer"] = {k: (r + 1) % 4 for k, r in v["answer"].items()}
        self.assertTrue(z10.boil02_faults(v, "easy", _outlets("test", "easy")))


class Boil03(unittest.TestCase):
    """6.4: every tracing snaps in one place only (upright); the foreign one nowhere."""

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-03", lvl)
                self.assertEqual(z10.boil03_faults(v, lvl), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        v = _v("test", "PZ-BOIL-03", "normal")
        v["crosses"]["tower"]["at"] = [[2, 5], [7, 5]]       # the same pair as the house one
        self.assertTrue(z10.boil03_faults(v, "normal"))
        v = _v("test", "PZ-BOIL-03", "hard")
        v["crosses"]["foreign"]["d"] = [3, 1]                 # fits the passages' pair
        self.assertTrue(z10.boil03_faults(v, "hard"))


class Boil03Turns(unittest.TestCase):
    """11.2 п. 6 (v0.4): the double first cross — every own tracing lies only on its own pair at 0°, on every level."""

    def test_only_upright(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-03", lvl)
                for t in z10.BOIL03_TRACINGS[lvl]:
                    fits = z10.boil03_fits(v, lvl, t)
                    want = [] if t == "foreign" else [(0, t, t)]
                    self.assertEqual([(f[1], f[2], f[3]) for f in fits], want, f"{prof} {lvl} {t}")

    def test_bad_pairs_caught(self):
        v = _v("test", "PZ-BOIL-03", "normal")
        v["crosses"]["tower"]["at"] = [[2, 6], [7, 6]]          # the house's vector: the tower lies on the house pair too
        self.assertTrue(z10.boil03_faults(v, "normal"))
        v = _v("test", "PZ-BOIL-03", "easy")
        v["crosses"]["tower"]["at"] = [[5, 2], [2, 1]]          # the passages' pair turned 180°: lies on it upside down
        self.assertTrue(z10.boil03_faults(v, "easy"))


class Study06(unittest.TestCase):
    """6.11: the target is reached through the links; the space (2 · slots)³ ≥ 300 on normal / hard."""

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-STUDY-06", lvl)
                self.assertEqual(z10.study06_faults(v, lvl), [], f"{prof} {lvl}")
                self.assertGreater(z10.study06_reachable(v), 0, f"{prof} {lvl}")
                if lvl != "easy":
                    self.assertGreaterEqual((2 * int(v["slots"])) ** 3, 300, f"{prof} {lvl}")

    def test_links_move_together(self):
        v = {"slots": 4, "links": [["B", "C"]]}
        self.assertEqual(z10.study06_move(v, [1, 2, 2], ["R", "R", "L"], 1, 1), [1, 3, 3])
        self.assertIsNone(z10.study06_move(v, [1, 4, 2], ["R", "R", "L"], 1, 1))

    def test_bad_values_caught(self):
        v = _v("test", "PZ-STUDY-06", "normal")
        v["decoys"] = [{"A": 4}]                             # a decoy in the target socket
        self.assertTrue(z10.study06_faults(v, "normal"))
        v = _v("test", "PZ-STUDY-06", "hard")
        v["links"] = [["A", "B"], ["B", "C"], ["C", "A"]]    # all together: the target cannot be reached
        self.assertTrue(z10.study06_faults(v, "hard"))


class Cel03(unittest.TestCase):
    """6.9: the cellar rack is the doll's-house sketch mirrored (and the turns reversed)."""

    def test_spec_example(self):
        ans, at = z10.cel03_answer([3, 1, 2], None)
        self.assertEqual(ans, [2, 1, 3])
        self.assertEqual(at, [])

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z10.cel03_faults(_v(prof, "PZ-CEL-03", lvl), lvl), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        v = _v("test", "PZ-CEL-03", "normal")
        v["answer_turn"] = list(v["scheme_turn"])            # not reversed
        self.assertTrue(z10.cel03_faults(v, "normal"))


class Boil04Route(unittest.TestCase):
    """6.7 v0.6 (decision 80): the route per level — 3 / 6 / 7 forks of L / S / R, not more than two arrows a scrap."""

    def test_spec_values(self):
        want = {"test": {"easy": "RRL", "normal": "RRSLLS", "hard": "RRSLLSL"},
                "release": {"easy": "LLR", "normal": "LLSRRS", "hard": "LLSRRSR"}}
        for prof in PROFILES:
            self.assertNotIn("route", _vals(prof)["PZ-BOIL-04"].get("all") or {}, prof)
            for lvl in LEVELS:
                v = _v(prof, "PZ-BOIL-04", lvl)
                self.assertEqual("".join(v["route"]), want[prof][lvl], f"{prof} {lvl}")
                arrows = z10.boil04_arrows(v, lvl)
                self.assertEqual(len(arrows), len(v["route"]))
                self.assertLessEqual(max(arrows.count(k) for k in set(arrows)), 2, f"{prof} {lvl}: {arrows}")

    def test_bad_values_caught(self):
        lib = _v("test", "PZ-LIB-01", "normal")
        raw = copy.deepcopy(_vals("test")["PZ-BOIL-04"])
        v = _v("test", "PZ-BOIL-04", "normal")
        v["route"] = ["R", "R", "L"]
        self.assertTrue(z10.boil04_faults(v, "normal", lib))                         # 3 forks on normal
        v = _v("test", "PZ-BOIL-04", "normal")
        v["route"] = ["R", "R", "X", "L", "L", "S"]
        self.assertTrue(z10.boil04_faults(v, "normal", lib))                         # not L / S / R
        raw["all"] = {"route": ["R", "L", "R"]}
        self.assertTrue(z10.boil04_faults(_v("test", "PZ-BOIL-04", "normal"), "normal", lib, raw))
        self.assertTrue(z10.boil04_faults(_v("test", "PZ-BOIL-04", "normal"), "normal", lib, None,
                                          {"answer": ["L", "L", "S", "R", "R", "S"]}))  # ≠ PASS-02 of zone 11
        v = _v("test", "PZ-BOIL-04", "easy")
        v["pieces"] = 2                                                               # one column: three on a scrap
        v["route"] = ["L", "S", "L"]
        self.assertTrue(any("more than two" in f for f in z10.boil04_faults(v, "easy", lib)))


class Rest(unittest.TestCase):
    """11.2: CEL-02 targets, BIL-03 slots, BOIL-04 scraps, Felix's time, the codes of the earlier zones."""

    def test_every_profile_clean(self):
        strings = {}
        for f in ("strings_zone10.yaml",):
            raw = yaml.safe_load((DATA / "ui" / f).read_text(encoding="utf-8")) or {}
            strings.update(raw.get("strings", raw))
        for prof in PROFILES:
            vals = _vals(prof)
            self.assertEqual(z10.felix_faults(vals), [], prof)
            # decision 73: coincidences with LIB-03 are a data_build warning (open question for the designer), not
            # an error — here only that nothing equals an earlier answer outright
            self.assertEqual([f for f in z10.codes_faults(vals) if " shares " not in f], [], prof)
            for lvl in LEVELS:
                self.assertEqual(z10.cel02_faults(_v(prof, "PZ-CEL-02", lvl), lvl), [], f"{prof} {lvl}")
                self.assertEqual(z10.bil03_faults(_v(prof, "PZ-BIL-03", lvl), strings), [], f"{prof} {lvl}")
                self.assertEqual(z10.boil04_faults(_v(prof, "PZ-BOIL-04", lvl), lvl, _v(prof, "PZ-LIB-01", lvl),
                                                   _vals(prof)["PZ-BOIL-04"]), [],
                                 f"{prof} {lvl}")

    def test_bad_values_caught(self):
        v = _v("test", "PZ-CEL-02", "hard")
        v["spots"]["match"]["near"] = "R2"
        self.assertTrue(z10.cel02_faults(v, "hard"))
        v = _v("test", "PZ-BIL-03", "normal")
        v["slots"] = {"s1": "CL-TELEGRAM-PHONE", "s2": "CL-GATE-2310"}
        self.assertTrue(z10.bil03_faults(v, {}))
        vals = _vals("test")
        vals["SNAP-BUS-SCHEDULE"]["all"]["felix_seen"] = "21:00"
        self.assertTrue(z10.felix_faults(vals))
        vals = _vals("test")
        vals["PZ-CEL-03"]["easy"]["answer"] = list(vals["PZ-LIB-03"]["easy"]["answer"])
        self.assertTrue([f for f in z10.codes_faults(vals) if "PZ-CEL-03.easy" in f])


if __name__ == "__main__":
    unittest.main(verbosity=1)
