#!/usr/bin/env python3
"""Unit tests of the zone-9 solvers (tools/zone9_data.py, slice-09-spec v0.2 6.1–6.7 / 11.2): the spec's worked
examples, the uniqueness of every answer in values/test.yaml and release.yaml, and bad values the checks must catch.

    python3 game/tools/test_zone9_solvers.py
"""
from __future__ import annotations

import copy
import functools
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone9_data as z9  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
LEVELS = ("easy", "normal", "hard")
PROFILES = ("test", "release")


def _profile(prof: str) -> dict:
    return copy.deepcopy(_profile_raw(prof))


@functools.lru_cache(maxsize=None)
def _profile_raw(prof: str) -> dict:
    test = yaml.safe_load((DATA / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    vals = dict(test)
    vals.update(yaml.safe_load((DATA / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
    return vals


def _v(prof: str, pz: str, lvl: str) -> dict:
    return z9.values(_profile(prof), pz, lvl)


class Nurs01(unittest.TestCase):
    """6.1: each carriage's colour → the sign of that colour on the rose → on top of its cube."""

    def test_spec_examples(self):
        signs = z9.signs_table()
        v = _v("test", "PZ-NURS-01", "easy")
        cols = z9.nurs01_colours(v, signs)
        # yellow · light blue · red (spec 6.1 table)
        self.assertEqual(cols, [signs["key"]["color"], signs["wave"]["color"], signs["pendulum"]["color"]])
        self.assertEqual(z9.nurs01_solutions(v, cols, signs), [["key", "wave", "pendulum"]])

    def test_every_profile_clean(self):
        signs = z9.signs_table()
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z9.nurs01_faults(_v(prof, "PZ-NURS-01", lvl), signs), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        signs = z9.signs_table()
        v = copy.deepcopy(_v("test", "PZ-NURS-01", "normal"))
        v["cubes"][0] = ["moon", "star", "wave", "feather"]                 # blue and light blue on one cube
        self.assertTrue(z9.nurs01_faults(v, signs))
        v = copy.deepcopy(_v("test", "PZ-NURS-01", "normal"))
        v["cubes"][1] = ["wave", "owl", "pendulum", "star"]                 # the answer on top at the start
        self.assertTrue(z9.nurs01_faults(v, signs))
        v = copy.deepcopy(_v("test", "PZ-NURS-01", "easy"))
        v["answer"] = ["key", "owl", "pendulum"]
        v["cubes"][1] = ["feather", "owl", "gear", "key"]                   # no wave, and owl + gear together
        self.assertTrue(z9.nurs01_faults(v, signs))
        v = copy.deepcopy(_v("test", "PZ-NURS-01", "hard"))
        v["links"] = [[1, 3]]                                               # not neighbours
        self.assertTrue(z9.nurs01_faults(v, signs))


class Nurs02(unittest.TestCase):
    """6.2: the house stands back to Clara — east and west swap on the plan, north and south stay."""

    def test_mirror(self):
        self.assertEqual(z9.nurs02_mirror("liv", "W"), ("liv", "E"))
        self.assertEqual(z9.nurs02_mirror("cellar", "E"), ("cellar", "W"))
        self.assertEqual(z9.nurs02_mirror("bil", "S"), ("bil", "S"))

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                f = z9.nurs02_faults(_v(prof, "PZ-NURS-02", lvl), _v(prof, "PZ-CEL-03", lvl))
                self.assertEqual(f, [], f"{prof} {lvl}")

    def test_answers_same_in_both_sets(self):
        for lvl in LEVELS:
            self.assertEqual(_v("test", "PZ-NURS-02", lvl).get("answer"), _v("release", "PZ-NURS-02", lvl).get("answer"))

    def test_bad_values_caught(self):
        v = copy.deepcopy(_v("test", "PZ-NURS-02", "normal"))
        v["decoy_cupboards"] = [["liv", "E"]]                               # a cupboard on the peephole
        self.assertTrue(z9.nurs02_faults(v, {"scheme": [1]}))
        v = copy.deepcopy(_v("test", "PZ-NURS-02", "hard"))
        v["answer"] = [["bil", "S"], ["liv", "W"], ["cellar", "W"]]        # the wall «as seen»
        self.assertTrue(z9.nurs02_faults(v, {"scheme": [1]}))
        self.assertTrue(z9.nurs02_faults(_v("test", "PZ-NURS-02", "easy"), {}))   # no cellar scheme


class Nurs03(unittest.TestCase):
    """6.3: one rail kind per gap, every switch on the way, one way to the tunnel."""

    def test_spec_examples(self):
        sols = z9.nurs03_solutions(_v("test", "PZ-NURS-03", "normal"))
        self.assertEqual(len(sols), 1)
        self.assertEqual(sols[0]["rails"], ["s1", "c2", "s2", "x"])
        self.assertEqual(sols[0]["controls"], {"S1": "right"})
        sols = z9.nurs03_solutions(_v("test", "PZ-NURS-03", "hard"))
        self.assertEqual(len(sols), 1)
        self.assertEqual(sols[0]["controls"], {"A": "right", "S3": "left"})

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z9.nurs03_faults(_v(prof, "PZ-NURS-03", lvl)), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        v = copy.deepcopy(_v("test", "PZ-NURS-03", "normal"))
        v["box"] = [b for b in v["box"] if b != "x"]                        # the crossing missing
        self.assertTrue(z9.nurs03_faults(v))
        v = copy.deepcopy(_v("test", "PZ-NURS-03", "normal"))
        v["layout"]["S1"] = {"left": "G2", "right": "G2"}                   # both ways lead on — two answers
        self.assertTrue(z9.nurs03_faults(v))
        v = copy.deepcopy(_v("test", "PZ-NURS-03", "hard"))
        v["switches"] = {"A": "left", "S3": "left"}
        self.assertTrue(z9.nurs03_faults(v))
        v = copy.deepcopy(_v("test", "PZ-NURS-03", "easy"))
        v["gaps"] = ["s1", "r"]                                             # the hump stands nowhere
        self.assertTrue(z9.nurs03_faults(v))


class Boud01(unittest.TestCase):
    """6.4: drawers by petals 1…N; one subset of pens = the counterweight; the lock = the doctor's note."""

    def test_spec_examples(self):
        self.assertEqual(z9.boud01_drawers(_v("test", "PZ-BOUD-01", "easy")), [3, 1, 4, 2])
        self.assertEqual(z9.boud01_drawers(_v("test", "PZ-BOUD-01", "hard")), [2, 7, 4, 1, 6, 3, 5])
        self.assertEqual(z9.boud01_subsets(_v("test", "PZ-BOUD-01", "normal")), [[8, 19, 30]])
        self.assertEqual(z9.boud01_subsets(_v("test", "PZ-BOUD-01", "hard")), [[13, 24, 35]])

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                f = z9.boud01_faults(_v(prof, "PZ-BOUD-01", lvl), _v(prof, "PZ-PIER-02", lvl))
                self.assertEqual(f, [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        pier = _v("test", "PZ-PIER-02", "normal")
        v = copy.deepcopy(_v("test", "PZ-BOUD-01", "normal"))
        v["counterweight"] = 62                                             # 8+24+30 and 13+19+30: two subsets
        self.assertTrue(z9.boud01_faults(v, pier))
        v = copy.deepcopy(_v("test", "PZ-BOUD-01", "easy"))
        v["date_lock"] = {"answer": [14, 10], "start": [14, 1]}             # the day wheel starts on the answer
        self.assertTrue(z9.boud01_faults(v, pier))
        v = copy.deepcopy(_v("test", "PZ-BOUD-01", "hard"))
        v["case_label"] = 30
        self.assertTrue(z9.boud01_faults(v, pier))
        v = copy.deepcopy(_v("test", "PZ-BOUD-01", "easy"))
        v["measure_gate"] = False
        self.assertTrue(z9.boud01_faults(v, pier))


class Boud02(unittest.TestCase):
    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z9.boud02_faults(_v(prof, "PZ-BOUD-02", lvl)), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        v = copy.deepcopy(_v("test", "PZ-BOUD-02", "normal"))
        v["poses"][1] = list(v["poses"][0])                                 # neighbours the same
        self.assertTrue(z9.boud02_faults(v))
        v = copy.deepcopy(_v("test", "PZ-BOUD-02", "hard"))
        v["crossed"] = {"after": 2, "pose": list(v["poses"][1])}            # the crossed one = its neighbour
        self.assertTrue(z9.boud02_faults(v))


class Boud03(unittest.TestCase):
    """6.6: the grid is solved by either branch of Ф-IV-1 (the safe's letters or the archive's invoice)."""

    def test_both_branches_test_set(self):
        vals = _profile("test")
        sec02, arch04 = z9.values(vals, "PZ-SEC-02", "easy"), z9.values(vals, "PZ-ARCH-04", "easy")
        for lvl in LEVELS:
            v = z9.values(vals, "PZ-BOUD-03", lvl)
            ans = {r: [int(a[0]), str(a[1])] for r, a in v["answer"].items()}
            for branch in ("safe", "archive"):
                self.assertEqual(z9.boud03_solutions(v, lvl, branch, sec02, arch04), [ans], f"{branch} {lvl}")

    def test_release_safe_branch(self):
        vals = _profile("release")
        sec02, arch04 = z9.values(vals, "PZ-SEC-02", "easy"), z9.values(vals, "PZ-ARCH-04", "easy")
        for lvl in LEVELS:
            v = z9.values(vals, "PZ-BOUD-03", lvl)
            ans = {r: [int(a[0]), str(a[1])] for r, a in v["answer"].items()}
            self.assertEqual(z9.boud03_solutions(v, lvl, "safe", sec02, arch04), [ans], lvl)

    def test_release_archive_branch_follows_the_invoice_year(self):
        """Spec 10.2 / 11.2 п. 6a (v0.2): the invoice of ARCH-04 is from 1927 in both sets — the archive branch reads
        the first year from it and has exactly one grid on every level; a wrong year is an error of data_build."""
        for prof in ("test", "release"):
            vals = _profile(prof)
            sec02, arch04 = z9.values(vals, "PZ-SEC-02", "easy"), z9.values(vals, "PZ-ARCH-04", "easy")
            self.assertEqual(z9._invoice_year(arch04), 1927, prof)
            self.assertEqual(z9.year_faults(vals), [], prof)
            for lvl in ("easy", "normal", "hard"):
                v = z9.values(vals, "PZ-BOUD-03", lvl)
                sols = z9.boud03_solutions(v, lvl, "archive", sec02, arch04)
                self.assertEqual(len(sols), 1, f"{prof} {lvl}: {sols}")
        bad = copy.deepcopy(_profile("release"))
        bad["PZ-ARCH-04"]["all"]["invoice_no"] = "1928/062"
        self.assertTrue(any("invoice_no" in f for f in z9.year_faults(bad)))

    def test_bad_values_caught(self):
        vals = _profile("test")
        sec02, arch04 = z9.values(vals, "PZ-SEC-02", "easy"), z9.values(vals, "PZ-ARCH-04", "easy")
        v = copy.deepcopy(z9.values(vals, "PZ-BOUD-03", "hard"))
        v["answer"]["C"] = [1930, "reg"]                                    # the decoy year as an answer
        self.assertTrue(z9.boud03_faults(v, "hard", sec02, arch04))
        v = copy.deepcopy(z9.values(vals, "PZ-BOUD-03", "normal"))
        v["veronica_sum"] = sec02["grimm_sum_b"]                            # two rows with one sum
        self.assertTrue(z9.boud03_faults(v, "normal", sec02, arch04))
        self.assertTrue(z9.boud03_faults(z9.values(vals, "PZ-BOUD-03", "normal"), "normal", sec02,
                                         dict(arch04, sum_true=1000)))       # the shortfall ≠ grimm_sum_a


class Case04(unittest.TestCase):
    """6.7: one right chip per blank with the cards owned (leak — whichever card of Ф-IV-1); 11.2 п. 8a — the gate."""

    def test_every_profile_clean(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _v(prof, "PZ-CASE-04", lvl)
                for branch, own in z9.BRANCH_OWNED.items():
                    self.assertEqual(z9.case04_faults(v, lvl, z9.BOARD_OWNED | own), [], f"{prof} {lvl} {branch}")

    def test_leak_by_branch(self):
        v = _v("test", "PZ-CASE-04", "normal")
        s = z9.case04_solutions(v, "normal", z9.BOARD_OWNED | {"CL-ALTERED-INVOICE"})
        self.assertEqual([x["leak"] for x in s], ["cl_altered_invoice"])
        s = z9.case04_solutions(v, "normal", z9.BOARD_OWNED | {"CL-GRIMM-LETTERS"})
        self.assertEqual([x["leak"] for x in s], ["cl_grimm_letters"])

    def test_easy_has_no_gate_paragraph(self):
        v = _v("test", "PZ-CASE-04", "easy")
        self.assertNotIn("p2", v["report"]["paragraphs"])
        self.assertEqual(v["report"]["fixed"]["p4"], ["pz.case04.s.gate_easy"])

    def test_gate_marks(self):
        for prof in PROFILES:
            self.assertEqual(z9.gate_faults(_profile(prof)), [], prof)
        bad = copy.deepcopy(_profile("test"))
        bad["PZ-SEC-01"]["all"]["telegram_time"] = "23:20"                 # the call after the night mark
        self.assertTrue(z9.gate_faults(bad))
        bad = copy.deepcopy(_profile("test"))
        bad["SNAP-GATE-TAPE"]["all"]["marks_14"] = ["17:30", "23:10", "21:00"]   # another mark before the call
        self.assertTrue(z9.gate_faults(bad))

    def test_bad_values_caught(self):
        v = copy.deepcopy(_v("test", "PZ-CASE-04", "normal"))
        v["blanks"]["p1"]["call_from"]["answer"] = ["from_town"]
        self.assertTrue(z9.case04_faults(v, "normal", z9.BOARD_OWNED | {"CL-GRIMM-LETTERS"}))
        v = copy.deepcopy(_v("test", "PZ-CASE-04", "normal"))
        v["chips"]["evidence"]["cl_gate_2310"] = {"from": "CL-GATE-2310", "levels": ["hard"]}   # the right chip absent
        self.assertTrue(z9.case04_faults(v, "normal", z9.BOARD_OWNED | {"CL-GRIMM-LETTERS"}))


if __name__ == "__main__":
    unittest.main(verbosity=1)
