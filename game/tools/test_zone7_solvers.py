#!/usr/bin/env python3
"""Unit tests of the zone-7 solvers (tools/zone7_data.py, slice-07-spec v0.2 6.1–6.11 / 11.2): the spec's worked
examples, the uniqueness of every answer in values/test.yaml and release.yaml, and bad values the checks must catch.

    python3 game/tools/test_zone7_solvers.py
"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone7_data as z7  # noqa: E402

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


class Work04(unittest.TestCase):
    """6.1: from the drum along the sums each wheel is the only one."""

    def test_spec_example(self):
        v = z7.values(_profile("test"), "PZ-WORK-04", "normal")
        self.assertEqual(z7.work04_chain(v), [30, 15, 25, 11])            # 50−20, 45−30, 40−15, 36−25
        hard = z7.values(_profile("test"), "PZ-WORK-04", "hard")
        self.assertEqual(z7.work04_chain(hard), [30, 15, 25, 11, 18])     # + 29−11

    def test_unique_every_profile(self):
        for prof in ("test", "release"):
            for lvl in z7.LEVELS:
                v = z7.values(_profile(prof), "PZ-WORK-04", lvl)
                self.assertEqual(z7.work04_solutions(v), [tuple(v["answer"])], f"{prof} {lvl}")

    def test_break_point(self):
        v = z7.values(_profile("test"), "PZ-WORK-04", "easy")
        self.assertEqual(z7.work04_turns(v, [30, 25, 15]), 1)
        self.assertEqual(z7.work04_turns(v, [30, 15, 25]), -1)

    def test_spare_that_fits_is_caught(self):
        vals = copy.deepcopy(_profile("test"))
        vals["PZ-WORK-04"]["normal"]["tray"] = [30, 15, 25, 11, 30]
        rep = _Rep()
        z7.check_work04({}, rep, "test", vals)
        self.assertTrue(any("normal" in e for e in rep.errors), rep.errors)


class Pier02(unittest.TestCase):
    """6.2: the counterweight weighs as much as the pole; one set only."""

    def test_unique_every_profile(self):
        for prof in ("test", "release"):
            for lvl in z7.LEVELS:
                v = z7.values(_profile(prof), "PZ-PIER-02", lvl)
                self.assertEqual(z7.pier02_solutions(v), [tuple(sorted(v["answer"]))], f"{prof} {lvl}")

    def test_hard_needs_the_unmarked(self):
        v = z7.values(_profile("test"), "PZ-PIER-02", "hard")
        self.assertLess(sum(z7.pier02_marked(v)), v["pole"])               # 51 < 55

    def test_two_sets_caught(self):
        vals = copy.deepcopy(_profile("test"))
        vals["PZ-PIER-02"]["normal"]["weights"] = [6, 9, 11, 12, 13, 15]   # 15 = 6 + 9
        rep = _Rep()
        z7.check_pier02({}, rep, "test", vals)
        self.assertTrue(rep.errors)


class Arch03(unittest.TestCase):
    """6.7: by the register marks the sheets lie one way only."""

    def test_unique_every_profile(self):
        for prof in ("test", "release"):
            for lvl in z7.LEVELS:
                v = z7.values(_profile(prof), "PZ-ARCH-03", lvl)
                self.assertEqual(z7.arch03_matches(v), [z7._pos(v["target"])], f"{prof} {lvl}")

    def test_holes_alone_are_not_enough(self):
        # two holes fit turned 180° too — the owl on the owl decides (spec 6.11)
        v = z7.values(_profile("test"), "PZ-ARCH-03", "normal")
        self.assertEqual(len(z7.arch03_holes_only(v)), 2)

    def test_starts_are_wrong(self):
        for lvl in z7.LEVELS:
            v = z7.values(_profile("test"), "PZ-ARCH-03", lvl)
            s = z7._pos(v["start"])
            self.assertFalse(z7.arch03_fits(v, s[0], s[1], s[2]), lvl)


class Pier04(unittest.TestCase):
    def test_routes(self):
        for prof in ("test", "release"):
            for lvl in z7.LEVELS:
                v = z7.values(_profile(prof), "PZ-PIER-04", lvl)
                self.assertEqual(z7.pier04_faults(v), [], f"{prof} {lvl}")
                self.assertEqual(z7.pier04_waypoints(v)[-1], tuple(v["jetty"][-1]))


class Graph(unittest.TestCase):
    """11.2 п. 1: the zone from its entry to EV-ZONE7-END by each branch of Ф-IV-2."""

    def setUp(self):
        self.d = {"progression": yaml.safe_load((DATA / "progression.yaml").read_text(encoding="utf-8"))}

    def test_every_branch_ends(self):
        for branch in ("study", "hall"):
            order = z7.graph_walk(self.d, branch)
            self.assertIn("EV-ZONE7-END", order, branch)
            for need in ("PZ-WORK-04", "GT-P06", "PZ-PIER-02", "PZ-PIER-03", "PZ-ARCH-01", "PZ-ARCH-02",
                         "PZ-ARCH-03", "EV-FRAG-IDA"):
                self.assertIn(need, order, branch)
            self.assertLess(order.index("PZ-ARCH-03"), order.index("EV-FRAG-IDA"))
            self.assertLess(order.index("EV-FRAG-IDA"), order.index("EV-ZONE7-END"))

    def test_no_pole_no_archive(self):
        d = copy.deepcopy(self.d)
        for n in d["progression"]["nodes"]:
            if n["id"] == "PZ-PIER-02":
                n["requires"] = {"all_of": ["NEVER"]}
        rep = _Rep()
        z7.check_graph(d, rep)
        self.assertTrue(any("stuck" in e for e in rep.errors), rep.errors)


class Profiles(unittest.TestCase):
    def test_data_build_checks_pass(self):
        d = {"values": {"test": _profile("test"), "release": yaml.safe_load(
            (DATA / "values" / "release.yaml").read_text(encoding="utf-8"))}, "strings": {}}
        rep = _Rep()
        for prof, vals in z7._profiles(d):
            z7.check_work04(d, rep, prof, vals)
            z7.check_pier02(d, rep, prof, vals)
            z7.check_pier04(d, rep, prof, vals)
            z7.check_search(d, rep, prof, vals)
            z7.check_arch02(d, rep, prof, vals)
            z7.check_arch03(d, rep, prof, vals)
            z7.check_arch04(d, rep, prof, vals)
        self.assertEqual(rep.errors, [])


if __name__ == "__main__":
    unittest.main(verbosity=1)
