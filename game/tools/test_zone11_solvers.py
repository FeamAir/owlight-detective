#!/usr/bin/env python3
"""Unit tests of the zone-11 solvers (tools/zone11_data.py, slice-11-spec v0.2 6.1–6.9 / 10 / 11.2): the spec's worked
examples, the uniqueness of every answer in values/test.yaml and release.yaml (≥ 300 variants on normal / hard), the
maze generator of PASS-05 and bad values the checks must catch.

    python3 game/tools/test_zone11_solvers.py
"""
from __future__ import annotations

import copy
import functools
import itertools
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402
import zone11_data as z11  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
LEVELS = ("easy", "normal", "hard")
PROFILES = ("test", "release")


@functools.lru_cache(maxsize=None)
def _raw(prof: str) -> dict:
    return z10._vals(DATA, prof)


def _vals(prof: str) -> dict:
    return copy.deepcopy(_raw(prof))


def _v(prof: str, pid: str, lvl: str) -> dict:
    return z11.values(_vals(prof), pid, lvl)


class Pass04(unittest.TestCase):
    def test_reg_number(self):
        self.assertEqual(z11.pass04_answer(_vals("test"), "normal"), [4, 3, 2, 7])
        self.assertEqual(z11.pass04_answer(_vals("release"), "hard"), [5, 8, 3, 4])
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z11.pass04_faults(_vals(prof), lvl), [], f"{prof} {lvl}")

    def test_number_bounds(self):
        # «1927/062» holds «27/06» inside — not caught with the bounds (6.1); «14/10» alone is
        self.assertEqual(z11.reg_text_faults([("doc.x", "ru", "счёт 1927/062")], {"43/27"}), [])
        self.assertTrue(z11.reg_text_faults([("doc.x", "ru", "письмо 14/10")], {"43/27"}))
        self.assertEqual(z11.reg_text_faults([("doc.x", "ru", "номер 43/27")], {"43/27"}), [])


class Pass03(unittest.TestCase):
    def test_spec_example(self):
        # 10.3: test N — M1 N → E: SE 135°; M2 E → S: SW 225°; M3 S → E: NE 45°; M4 E → N: NW 315°
        self.assertEqual([z11.mirror_answer(a, b) for a, b in (("N", "E"), ("E", "S"), ("S", "E"), ("E", "N"))],
                         [135, 225, 45, 315])
        self.assertEqual(z11.mirror_reflect("E", 315), "N")
        self.assertIsNone(z11.mirror_reflect("E", 135))            # the dark back
        self.assertEqual(z11.mirror_reflect("E", 0), "E")          # edge-on: passes by

    def test_unique(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-PASS-03", lvl)
                self.assertEqual(z11.periscope_faults(v, lvl), [], f"{prof} {lvl}")
                self.assertEqual(z11.periscope_solutions(v), [[int(x) for x in v["answer"]]])
                if lvl != "easy":
                    self.assertGreaterEqual(8 ** (len(v["beam"]) - 1), 300)

    def test_bad_caught(self):
        v = _v("test", "PZ-PASS-03", "hard")
        v["decoy_windows"] = {"M2": "N", "M4": "S"}                 # spec v0.2: M2: N is the in-window
        self.assertTrue(z11.periscope_faults(v, "hard"))
        v["decoy_windows"] = {"M2": "S", "M4": "S"}                 # spec v0.3: M2: S looks into the span (1; −2)
        self.assertTrue(z11.periscope_faults(v, "hard"))
        v = _v("test", "PZ-PASS-03", "hard")
        v.pop("seg")                                                # unit spans: M5 → T lands on M2
        self.assertTrue(z11.periscope_faults(v, "hard"))
        v = _v("test", "PZ-PASS-03", "normal")
        v["answer"] = [135, 225, 45, 135]
        self.assertTrue(z11.periscope_faults(v, "normal"))


class Pass02(unittest.TestCase):
    def test_spec_example(self):
        # 6.4 v0.4: test N — F1 S, W → R (trap (а) gives L); arcs → R; ring → S; F4 N, W → L; arcs → L; ring → S
        m = ["S>W", "arcs", "ring", "N>W", "arcs", "ring"]
        self.assertEqual(z11.pass02_route(m)[0], ["R", "R", "S", "L", "L", "S"])
        self.assertEqual(z11.pass02_route(m)[1][0], "S", "the course into the maze is south")
        self.assertEqual(z11.pass02_trap_a(m)[0], "L")
        # the plans of v0.3 (course N) turned 180°: the same turns
        self.assertEqual(z11.pass02_route(["N>E", "arcs", "ring", "S>E", "arcs", "ring"], "N")[0],
                         z11.pass02_route(m)[0])

    def test_v04_entry_south_and_trap_at_f1(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-PASS-02", lvl)
                self.assertEqual(v.get("entry_heading"), "S", f"{prof} {lvl}")
                trap = z11.pass02_trap_a(v["marks"])
                self.assertNotEqual(trap[0], v["answer"][0], f"{prof} {lvl}: trap (а) at F1")
                if lvl == "hard":
                    self.assertNotEqual(trap[6], v["answer"][6], f"{prof} {lvl}: trap (а) at F7")
        bad = _v("test", "PZ-PASS-02", "normal")
        bad["entry_heading"] = "N"
        self.assertTrue(any("entry_heading" in f for f in z11.pass02_faults(bad, "normal")))

    def test_values(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-PASS-02", lvl)
                self.assertEqual(z11.pass02_faults(v, lvl), [], f"{prof} {lvl}")
                self.assertEqual(len(v["answer"]), z11.FORKS[lvl])
                # the canon of the burnt plans (6.4): BOIL-04.<lvl>.route = PASS-02.<lvl>.answer
                self.assertEqual(_v(prof, "PZ-BOIL-04", lvl)["route"], v["answer"], f"{prof} {lvl}")

    def test_bad_caught(self):
        v = _v("test", "PZ-PASS-02", "normal")
        v["answer"] = ["R", "R", "S", "R", "R", "S"]                # the trap (а) route
        self.assertTrue(z11.pass02_faults(v, "normal"))
        v = _v("test", "PZ-PASS-02", "easy")
        v["marks"] = ["S>W", "arcs", "N>W"]                         # easy: arrows only
        self.assertTrue(z11.pass02_faults(v, "easy"))


class Pass05(unittest.TestCase):
    def test_plans(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-PASS-05", lvl)
                route = _v(prof, "PZ-PASS-02", lvl)["answer"]
                hidden = _v(prof, "PZ-PASS-03", lvl)["hidden_turn"]
                self.assertEqual(z11.maze_faults(v, lvl, route, hidden), [], f"{prof} {lvl}")
                ways = [t for t in itertools.product("LSR", repeat=len(route))
                        if z11.maze_walk(v, list(t))["end"] == "V"]
                self.assertEqual(ways, [tuple(route)])
                self.assertEqual(z11.maze_walk(v, route, hidden)["end"], "P")
                other = "L" if hidden == "R" else "R"
                self.assertEqual(z11.maze_walk(v, route, other)["end"], "dead")

    def test_generator_repeats(self):
        v = _v("test", "PZ-PASS-05", "normal")
        a = z11.maze_generate(v["seed"], ["R", "R", "S", "L", "L", "S"], "R", "normal")
        b = z11.maze_generate(v["seed"], ["R", "R", "S", "L", "L", "S"], "R", "normal")
        self.assertEqual(a, b)
        self.assertEqual(a["rows"], v["rows"])
        self.assertLessEqual(a["size"], z11.MAZE_MAX["normal"])

    def test_plan_criteria(self):
        # 6.10: every approved plan passes pp. 1, 4–6; a seed that gives other rows is caught
        for prof in ("test", "release"):
            for lvl in ("easy", "normal", "hard"):
                v = _v(prof, "PZ-PASS-05", lvl)
                route = _v(prof, "PZ-PASS-02", lvl)["answer"]
                hidden = _v(prof, "PZ-PASS-03", lvl)["hidden_turn"]
                self.assertEqual(z11.plan_faults(v, route, hidden), [], (prof, lvl))
        v = _v("test", "PZ-PASS-05", "easy")
        v["seed"] = v["seed"] + 1
        self.assertTrue(any("seed" in f for f in z11.maze_faults(v, "easy", ["R", "R", "L"], "R")))

    def test_bad_caught(self):
        v = _v("test", "PZ-PASS-05", "normal")
        self.assertTrue(z11.maze_faults(v, "normal", ["R", "R", "S", "R", "R", "S"], "R"))
        self.assertTrue(z11.maze_faults(v, "normal", ["R", "R", "S", "L", "L", "S"], "L"))
        v["crumbs_at"] = ["F1", "F2"]
        self.assertTrue(z11.maze_faults(v, "normal", ["R", "R", "S", "L", "L", "S"], "R"))


class Gate04Din02(unittest.TestCase):
    def test_gate04(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z11.gate04_faults(_vals(prof), lvl), [], f"{prof} {lvl}")
        self.assertEqual(z11.gate04_slots(_vals("test"), "normal")["s1"], "19:50")
        self.assertEqual(z11.gate04_slots(_vals("release"), "normal")["s2"], "23:45")

    def test_din02(self):
        t = _v("test", "PZ-DIN-02", "normal")
        r = _v("release", "PZ-DIN-02", "normal")
        self.assertEqual(z11.din02_faults(t), [])
        self.assertEqual(z11.din02_faults(r, t), [])
        self.assertEqual(z11.din02_answer(t), ["FELIX"])
        bad = copy.deepcopy(t)
        bad["seats"] = {"N": ["TARN", "VERONICA", "IDA"], "S": ["JULIAN", "CORD", "FELIX"]}   # Ida would see the door
        self.assertTrue(z11.din02_faults(bad))
        self.assertTrue(z11.din02_faults(t, t))                     # test = release


class Codes(unittest.TestCase):
    def test_no_coincidences(self):
        for prof in PROFILES:
            self.assertEqual(z11.codes_faults(_vals(prof)), [], prof)


if __name__ == "__main__":
    unittest.main(verbosity=1)
