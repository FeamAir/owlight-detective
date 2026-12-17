#!/usr/bin/env python3
"""Unit tests of the zone-6 solvers (tools/zone6_data.py, slice-06-spec v0.3 6.1–6.7 / 11.2): the spec's worked
examples, the uniqueness of every answer in values/test.yaml and release.yaml, and bad values the checks must catch.

    python3 game/tools/test_zone6_solvers.py
"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone6_data as z6  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"


def _profile(prof: str) -> dict:
    test = yaml.safe_load((DATA / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    vals = dict(test)
    vals.update(yaml.safe_load((DATA / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
    return vals


class _Rep:
    def __init__(self):
        self.errors: list[str] = []

    def err(self, m):
        self.errors.append(m)

    def warn(self, m):
        pass


def _without(v: dict, fid: str) -> dict:
    out = dict(v)
    out["facts"] = [f for f in v["facts"] if f["id"] != fid]
    return out


class Ida01(unittest.TestCase):
    """6.1, 6.7: exactly one table; normal — one spare entry; hard — none; every hard entry is needed."""

    def test_spec_answer_test_values(self):
        vals = _profile("test")
        for lvl in z6.LEVELS:
            v = z6.values(vals, "PZ-IDA-01", lvl)
            sols = z6.ida01_solutions(v)
            self.assertEqual(len(sols), 1, lvl)
            self.assertEqual(sols[0]["bird"], {"year": 1901, "mech": "escapement", "drawer": (3, 5)}, lvl)
            self.assertEqual(z6.ida01_drawer(v), (3, 5))

    def test_normal_one_spare(self):
        for prof in ("test", "release"):
            v = z6.values(_profile(prof), "PZ-IDA-01", "normal")
            self.assertEqual(z6.ida01_extra(v), ["f.gatekeeper_bottom"], prof)
            # 6.7: without any other entry the table is no longer unique
            for f in v["facts"]:
                if f["id"] != "f.gatekeeper_bottom":
                    self.assertGreater(len(z6.ida01_solutions(_without(v, f["id"]), limit=3)), 1, f"{prof} {f['id']}")

    def test_hard_no_spare_three_places(self):
        for prof in ("test", "release"):
            v = z6.values(_profile(prof), "PZ-IDA-01", "hard")
            self.assertEqual(z6.ida01_extra(v), [], prof)
            for f in v["facts"]:
                self.assertGreater(len(z6.ida01_solutions(_without(v, f["id"]), limit=3)), 1, f"{prof} {f['id']}")
            self.assertGreaterEqual(len({f["where"] for f in v["facts"]}), 3)
            self.assertLessEqual(len(v["facts"]), z6.MAX_FACTS)
            sol = z6.ida01_solutions(v)[0]
            # the spare chips (one year, one drawer) are not in the solution
            self.assertEqual(len({x["year"] for x in sol.values()}), 5)
            self.assertNotIn(max(v["chips"]["years"]), {x["year"] for x in sol.values()})

    def test_easy_spare_is_bird_card(self):
        for prof in ("test", "release"):
            v = z6.values(_profile(prof), "PZ-IDA-01", "easy")
            self.assertEqual(z6.ida01_extra(v), ["f.bird_escapement"], prof)
            self.assertEqual(len(z6.ida01_solutions(v)), 1)

    def test_release_drawer_differs(self):
        self.assertNotEqual(z6.ida01_drawer(z6.values(_profile("release"), "PZ-IDA-01", "normal")), (3, 5))

    def test_lot_form(self):
        for n in (5, 6, 7, 9, 10, 11, 14, 19, 20, 25, 30, 111):
            self.assertTrue(z6.lot_form_ok(n), n)
        for n in (1, 2, 3, 4, 21, 22, 34, 101):
            self.assertFalse(z6.lot_form_ok(n), n)

    def test_check_catches_two_tables(self):
        vals = copy.deepcopy(_profile("test"))
        vals["PZ-IDA-01"]["normal"]["facts"] = [f for f in vals["PZ-IDA-01"]["normal"]["facts"]
                                                if f["id"] != "f.gatekeeper_last"]
        rep = _Rep()
        z6.check_ida01({"strings": {}}, rep, "test", vals)
        self.assertTrue(any("exactly one" in e for e in rep.errors), rep.errors)

    def test_check_catches_bad_gap_form(self):
        vals = copy.deepcopy(_profile("test"))
        vals["PZ-IDA-01"]["all"]["gap_scribe_bird"] = 3
        rep = _Rep()
        z6.check_ida01({"strings": {}}, rep, "test", vals)
        self.assertTrue(any("лет" in e for e in rep.errors), rep.errors)


class Tracings(unittest.TestCase):
    """11.2 п. 4–5: the marks whole / the fragment on the sheet only at the target."""

    def test_work05_only_target(self):
        for prof in ("test", "release"):
            for lvl in z6.LEVELS:
                v = z6.values(_profile(prof), "PZ-WORK-05", lvl)
                self.assertEqual(z6.sheets_whole(v["sheets"]), [(0, False, (3, 3))], f"{prof} {lvl}")

    def test_work05_hard_180_registers_but_marks_split(self):
        sh = z6.values(_profile("test"), "PZ-WORK-05", "hard")["sheets"]
        self.assertFalse(any(z6.sheets_whole_at(sh, 180, False, (x, y)) for x in range(7) for y in range(7)))

    def test_ida03_only_correct_at_target(self):
        for prof in ("test", "release"):
            for lvl in z6.LEVELS:
                v = z6.values(_profile(prof), "PZ-IDA-03", lvl)
                t = v["target"]
                self.assertEqual(z6.ida03_matches(v), [("grandfather", t["rot"], t["flip"], tuple(t["cell"]))],
                                 f"{prof} {lvl}")

    def test_transform(self):
        self.assertEqual(z6.transform((1, 0), 90, False), (0, 1))
        self.assertEqual(z6.transform((1, 0), 0, True), (-1, 0))
        self.assertEqual(z6.transform((1, -1), 270, False), (-1, -1))

    def test_check_catches_symmetric_drawing(self):
        vals = copy.deepcopy(_profile("test"))
        # a drawing with no halves at all is «whole» everywhere
        vals["PZ-WORK-05"]["all"]["sheets"]["a"] = []
        vals["PZ-WORK-05"]["all"]["sheets"]["b"] = []
        rep = _Rep()
        z6.check_work05({}, rep, "test", vals)
        self.assertTrue(any("only at target" in e for e in rep.errors), rep.errors)


class Case03(unittest.TestCase):
    """6.5, 11.2 п. 7: one right chip per blank (brooch_proof: either card of Ф-III-1), false chips of the same type."""

    def test_pool_sizes(self):
        vals = _profile("test")
        want = {"easy": (7, 10), "normal": (8, 16), "hard": (9, 19)}
        for lvl, (gaps, pool) in want.items():
            v = z6.values(vals, "PZ-CASE-03", lvl)
            run = z6.case03_run(v, lvl, lambda s: s == "CL-GRANDMA" or not s.startswith("CL-"))
            self.assertEqual((len(run["blanks"]), len(run["pool"])), (gaps, pool), lvl)
            self.assertEqual(run["faults"], [], lvl)

    def test_both_cards_right(self):
        v = z6.values(_profile("test"), "PZ-CASE-03", "normal")
        run = z6.case03_run(v, "normal", lambda s: True)
        self.assertEqual(sorted(run["right"]["brooch_proof"]), ["cl_grandma", "cl_weld_brooch"])

    def test_no_card_no_answer(self):
        v = z6.values(_profile("test"), "PZ-CASE-03", "hard")
        run = z6.case03_run(v, "hard", lambda s: not s.startswith("CL-"))
        self.assertTrue(any("brooch_proof" in f for f in run["faults"]))


class Graph(unittest.TestCase):
    """11.2 п. 1: the zone from its entry to EV-ZONE6-END by each branch of Ф-III-1."""

    def setUp(self):
        self.d = {"progression": yaml.safe_load((DATA / "progression.yaml").read_text(encoding="utf-8"))}

    def test_every_branch_ends(self):
        for branch in ("letters", "chapel6", "chapel5"):
            order = z6.graph_walk(self.d, branch)
            self.assertEqual(order[-1], "EV-ZONE6-END", f"{branch}: {order}")
            for need in ("EV-P25", "PZ-IDA-01", "PZ-WORK-05", "PZ-IDA-03", "PZ-CASE-03", "EV-IDA-CONF"):
                self.assertIn(need, order, branch)
            self.assertLess(order.index("PZ-WORK-05"), order.index("PZ-IDA-03"))
            self.assertLess(order.index("PZ-IDA-03"), order.index("PZ-CASE-03"))

    def test_no_branch_no_board(self):
        d = copy.deepcopy(self.d)
        for n in d["progression"]["nodes"]:
            if n["id"] in ("PZ-IDA-02", "PZ-CHAP-04"):
                n["requires"] = {"all_of": ["NEVER"]}
        order = z6.graph_walk(d, "letters")
        self.assertNotIn("PZ-CASE-03", order)
        rep = _Rep()
        z6.check_graph(d, rep)
        self.assertTrue(any("stuck" in e for e in rep.errors), rep.errors)


class Profiles(unittest.TestCase):
    def test_data_build_checks_pass(self):
        d = {"values": {"test": _profile("test"), "release": yaml.safe_load(
            (DATA / "values" / "release.yaml").read_text(encoding="utf-8"))}, "strings": {}}
        rep = _Rep()
        for prof, vals in z6._profiles(d):
            z6.check_ida01(d, rep, prof, vals)
            z6.check_ida02(d, rep, prof, vals)
            z6.check_work05(d, rep, prof, vals)
            z6.check_ida03(d, rep, prof, vals)
            z6.check_case03(d, rep, prof, vals)
        self.assertEqual(rep.errors, [])


if __name__ == "__main__":
    unittest.main(verbosity=1)
