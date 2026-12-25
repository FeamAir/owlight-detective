#!/usr/bin/env python3
"""Unit tests of the zone-12 solvers (tools/zone12_data.py, slice-12-spec v0.2 6.1–6.8 / 10 / 11.2): the spec's worked
examples (10.3), the uniqueness of every answer in values/test.yaml and release.yaml (≥ 300 variants on normal / hard),
the panel simulator of MECH-03 and bad values the checks must catch.

    python3 game/tools/test_zone12_solvers.py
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
import zone12_data as z12  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
LEVELS = ("easy", "normal", "hard")
PROFILES = ("test", "release")


@functools.lru_cache(maxsize=None)
def _raw(prof: str) -> dict:
    return z10._vals(DATA, prof)


def _vals(prof: str) -> dict:
    return copy.deepcopy(_raw(prof))


def _v(prof: str, pid: str, lvl: str) -> dict:
    return z12.values(_vals(prof), pid, lvl)


class Quiet01(unittest.TestCase):
    def test_spec_examples(self):
        # 6.1: test base [key, moon, owl, wave] → door [key, wave, owl, moon]; release [moon, gear, wave, owl] →
        #   [moon, owl, wave, gear]
        self.assertEqual(z12.quiet01_answer(_vals("test")), ["key", "wave", "owl", "moon"])
        self.assertEqual(z12.quiet01_answer(_vals("release")), ["moon", "owl", "wave", "gear"])

    def test_values_and_unique(self):
        for prof in PROFILES:
            vals = _vals(prof)
            for lvl in LEVELS:
                self.assertEqual(z12.quiet01_faults(vals, lvl), [], f"{prof} {lvl}")
            # one setting of 8⁴ opens the door; the base as it is does not
            ans = z12.quiet01_answer(vals)
            hits = [c for c in itertools.product(z12.SIGNS, repeat=4) if list(c) == ans]
            self.assertEqual(len(hits), 1)
            self.assertGreaterEqual(len(z12.SIGNS) ** 4, 300)

    def test_bad_values(self):
        vals = _vals("test")
        vals["IT-OWL"]["all"]["owl_base_signs"] = ["key", "moon", "key", "wave"]
        self.assertTrue(z12.quiet01_faults(vals, "normal"))
        vals = _vals("test")
        vals["IT-OWL"]["all"]["owl_base_signs"] = ["key", "moon", "owl", "moon"]
        self.assertTrue(z12.quiet01_faults(vals, "normal"))


class Quiet02(unittest.TestCase):
    def test_spec_examples(self):
        # 10.3: test normal / hard decoded by the rules 6.3
        n = _v("test", "PZ-QUIET-02", "normal")
        d = z12.quiet02_decode(n["lines"])
        self.assertEqual(d["actions"], [["wave", "up"], ["moon", "right"], ["moon", "right"], ["star", "up"]])
        self.assertEqual(d["confirmed"], [4])
        a = z12.quiet02_decode(n["lines"], "a")
        self.assertEqual(a["actions"], [["wave", "up"], ["moon", "right"], ["moon", "right"]])     # trap (a)
        h = _v("test", "PZ-QUIET-02", "hard")
        c = z12.quiet02_decode(h["lines"], "c")
        self.assertEqual(c["actions"][1], ["gear", "right"])                                      # trap (c): gear
        self.assertEqual(z12.quiet02_decode(h["lines"])["actions"][1], ["pendulum", "right"])

    def test_values(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z12.quiet02_faults(_v(prof, "PZ-QUIET-02", lvl), lvl), [], f"{prof} {lvl}")

    def test_bad_values(self):
        v = _v("test", "PZ-QUIET-02", "normal")
        v["answer"] = v["answer"][:3]
        self.assertTrue(z12.quiet02_faults(v, "normal"))
        v = _v("test", "PZ-QUIET-02", "normal")
        v["erased"] = [0]                                  # an erased place on a counted line
        self.assertTrue(z12.quiet02_faults(v, "normal"))
        v = _v("test", "PZ-QUIET-02", "hard")
        v["lines"][2] = [7, 3]                             # no «11» after a crossed line — trap (c) gone
        v["answer"][1] = ["star", "right"]
        self.assertTrue(z12.quiet02_faults(v, "hard"))


class Mech01(unittest.TestCase):
    def test_spec_examples(self):
        self.assertEqual(z12.mech01_answer("cw", ["ccw", "ccw", "cw", "ccw"]), ["I", "D", "I", "I"])
        self.assertEqual(z12.mech01_wheel({"z1": 18, "d": 24}), 30)
        self.assertEqual(z12.mech01_wheel({"z1": 36, "d": 45}), 54)

    def test_values_and_space(self):
        for prof in PROFILES:
            vals = _vals(prof)
            for lvl in LEVELS:
                self.assertEqual(z12.mech01_faults(vals, lvl), [], f"{prof} {lvl}")
                v = z12.values(vals, "PZ-MECH-01", lvl)
                drive = z12.mech01_drive(vals, lvl)
                # every coupling setting × every wheel: exactly one passes
                ok = 0
                for c in itertools.product("DI", repeat=len(v["pawls"])):
                    for w in v["tray"]:
                        if list(c) == z12.mech01_answer(drive, v["pawls"]) and w == z12.mech01_wheel(v["gap"]):
                            ok += 1
                self.assertEqual(ok, 1)
                if lvl != "easy":
                    self.assertGreaterEqual(2 ** len(v["pawls"]) * len(v["tray"]), 300)

    def test_bad_values(self):
        vals = _vals("test")
        vals["PZ-MECH-01"]["hard"]["hidden"] = 3           # a covered ratchet in the middle cannot be worked out
        self.assertTrue(z12.mech01_faults(vals, "hard"))
        vals = _vals("test")
        vals["PZ-MECH-01"]["normal"]["tray"] = [18, 24, 42, 36, 42, 48]
        self.assertTrue(z12.mech01_faults(vals, "normal"))

    def test_tray_rule_v03(self):
        # 11.2 п. 4 (v0.3): exactly one wheel 2d − z₁ and d ≠ z₁; the traps d and z₁ may lie in the tray (6.4)
        vals = _vals("test")
        v = vals["PZ-MECH-01"]["normal"]                     # z₁ 24, d 33 → 42
        v["tray"] = [24, 33, 42, 18, 30, 36]                 # both traps in the tray: allowed
        self.assertEqual(z12.mech01_faults(vals, "normal"), [])
        v["tray"] = [24, 33, 18, 30, 36, 48]                 # no 2d − z₁
        self.assertTrue(z12.mech01_faults(vals, "normal"))
        vals = _vals("test")
        vals["PZ-MECH-01"]["normal"]["gap"] = {"z1": 30, "d": 30}   # d = z₁: the trap is the answer
        self.assertTrue(any("d = z₁" in f for f in z12.mech01_faults(vals, "normal")))


class Mech04(unittest.TestCase):
    def test_twelve_hours(self):
        vals = _vals("test")
        self.assertEqual(z12.mech04_answer(vals), (5, 20))
        vals["DOC-CLIP-001"]["all"]["found_at"] = "16:50"
        self.assertEqual(z12.mech04_answer(vals), (4, 50))
        self.assertEqual(z12.mech04_faults(_vals("test"), "normal", None), [])
        # test = release → an error (decision 85)
        self.assertTrue(z12.mech04_faults(_vals("test"), "normal", _vals("test")))


class Mech03(unittest.TestCase):
    def _p(self, prof, lvl):
        return z12.panel(_v(prof, "PZ-MECH-03", lvl)), \
            [(a, b) for a, b in _v(prof, "PZ-QUIET-02", lvl)["answer"]]

    def test_spec_examples(self):
        # 10.3 test easy: as it is, feather ↓ pushes owl; star first, then feather, key ✓
        p, steps = self._p("test", "easy")
        want = z12.panel_target(p, steps)
        self.assertNotEqual(z12.panel_run(p, ["feather", "key", "star"])[0], want)
        self.assertEqual(z12.panel_run(p, ["star", "feather", "key"])[0], want)
        # test hard: key ↓ first, then owl ↑, wave ↑, pendulum ×2
        p, steps = self._p("test", "hard")
        self.assertEqual(z12.panel_run(p, ["key", "owl", "wave", "pendulum", "pendulum"])[0], z12.panel_target(p, steps))
        self.assertEqual(z12.mech03_constraints(p, steps), 2)                     # v0.4 10.3: LCS p, p, owl
        self.assertEqual(z12.mech03_single_moves(p, steps), [])
        # the wheel's link under the casing pushes gear at each click until wave ↑ holds it (v0.4)
        st, pushed = z12.panel_move(p, z12.panel_start(p), "pendulum")
        self.assertEqual(pushed, [("gear", 1)])
        # release hard (v0.4): gear ↑, feather ↓, wave ×2, star ↓ — two fixes, no single move
        p, steps = self._p("release", "hard")
        self.assertEqual(z12.panel_run(p, ["gear", "feather", "wave", "wave", "star"])[0], z12.panel_target(p, steps))
        self.assertIn(("gear", "feather", "wave", "wave", "star"), z12.mech03_orders(p, steps))
        self.assertEqual(z12.mech03_constraints(p, steps), 2)
        self.assertEqual(z12.mech03_single_moves(p, steps), [])

    def test_fixes_by_level(self):
        # 11.2 п. 6 (v0.4): easy and normal — one fix, hard — two at least
        for prof in PROFILES:
            for lvl in LEVELS:
                p, steps = self._p(prof, lvl)
                n = z12.mech03_constraints(p, steps)
                self.assertTrue(n >= 2 if lvl == "hard" else n == 1, f"{prof} {lvl}: {n}")

    def test_values(self):
        for prof in PROFILES:
            vals = _vals(prof)
            for lvl in LEVELS:
                self.assertEqual(z12.mech03_faults(vals, lvl), [], f"{prof} {lvl}")

    def test_final_position_unique(self):
        # the panel checks the position: of every reachable position only the target passes (2⁵·4² / 2⁶·4²)
        for prof in PROFILES:
            for lvl in ("normal", "hard"):
                p, steps = self._p(prof, lvl)
                want = z12.panel_target(p, steps)
                space = 2 ** len(p["levers"]) * 4 ** len(p["wheels"])
                self.assertGreaterEqual(space, 300)
                lev = list(p["levers"])
                whe = list(p["wheels"])
                n = 0
                for lv in itertools.product((0, 1), repeat=len(lev)):
                    for wv in itertools.product(range(4), repeat=len(whe)):
                        st = dict(zip(lev, lv)) | dict(zip(whe, wv))
                        n += st == want
                self.assertEqual(n, 1)

    def test_ratchet_and_reset(self):
        p, _ = self._p("test", "normal")
        st = z12.panel_start(p)
        st, pushed = z12.panel_move(p, st, "wave")
        self.assertEqual(pushed, [("key", 1)])                 # moon not clicked: the linkage pushes key
        st2, _ = z12.panel_move(p, st, "wave")
        self.assertEqual(st2, st)                              # a ratchet: no second move
        st = z12.panel_start(p)
        st, _ = z12.panel_move(p, st, "moon")
        st, pushed = z12.panel_move(p, st, "wave")
        self.assertEqual(pushed, [])                           # the stop holds key


class Mech05(unittest.TestCase):
    def test_values(self):
        for prof in PROFILES:
            vals = _vals(prof)
            for lvl in LEVELS:
                self.assertEqual(z12.mech05_faults(vals, lvl), [], f"{prof} {lvl}")
                self.assertEqual(z12.mech05_answer(vals, lvl), _v(prof, "PZ-MECH-05", lvl)["answer"])

    def test_shift_and_bells(self):
        # 11.2 п. 7 (v0.3): bells[(k + shift) mod 5] = keys[k]; easy 0, normal / hard ≠ 0 and test ≠ release
        for prof, want in (("test", 2), ("release", 3)):
            for lvl in LEVELS:
                v = _v(prof, "PZ-MECH-05", lvl)
                self.assertEqual(v["shift"], 0 if lvl == "easy" else want, f"{prof} {lvl}")
                for k, c in enumerate(v["keys"]):
                    self.assertEqual(v["bells"][(k + v["shift"]) % 5], c)
        # spec 10.1 / 10.2 tables
        self.assertEqual(_v("test", "PZ-MECH-05", "hard")["bells"], ["white", "green", "yellow", "blue", "red"])
        self.assertEqual(_v("release", "PZ-MECH-05", "normal")["bells"], ["yellow", "green", "blue", "red", "white"])
        t, r = _vals("test"), _vals("release")
        for lvl in LEVELS:
            self.assertEqual(z12.mech05_faults(r, lvl, t), [], lvl)

    def test_bad_values(self):
        vals = _vals("test")
        vals["PZ-MECH-05"]["hard"]["unmarked"] = [2, 4]        # v0.3: no nameless bells
        self.assertTrue(z12.mech05_faults(vals, "hard"))
        vals = _vals("test")
        vals["PZ-MECH-05"]["normal"]["bells"] = list(vals["PZ-MECH-05"]["normal"]["keys"])   # under its own bell
        self.assertTrue(z12.mech05_faults(vals, "normal"))
        vals = _vals("test")
        vals["PZ-MECH-05"]["hard"]["wires"] = "visible"
        self.assertTrue(z12.mech05_faults(vals, "hard"))
        vals = _vals("test")
        vals["PZ-MECH-05"]["easy"]["shift"] = 1
        self.assertTrue(z12.mech05_faults(vals, "easy"))
        t, r = _vals("test"), _vals("release")
        r["PZ-MECH-05"]["normal"]["shift"] = 2              # the same shift as test
        self.assertTrue(any("same in test and release" in f for f in z12.mech05_faults(r, "normal", t)))


class Codes(unittest.TestCase):
    def test_no_coincidences(self):
        for prof in PROFILES:
            self.assertEqual(z12.codes_faults(_vals(prof)), [], prof)


if __name__ == "__main__":
    unittest.main(verbosity=1)
