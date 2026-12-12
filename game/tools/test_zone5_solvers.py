#!/usr/bin/env python3
"""Unit tests of the zone-5 solvers (tools/zone5_data.py, slice-05-spec v0.2 6.x / 11.2) on the spec's worked examples
and synthetic data, plus the uniqueness / derivability of every answer in values/test.yaml and release.yaml.

MAZE-02, MAZE-03 (+ the 6-step solver 6.12a and CHAP-01), CHAP-03, WORK-06 wait for spec v0.3 (coordinator, 12.12).

    python3 game/tools/test_zone5_solvers.py
"""
from __future__ import annotations

import itertools
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone5_data as z5  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
SIGNS = z5._load_signs(DATA)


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


class SpecExamples(unittest.TestCase):
    def test_work03_spec_6_3(self):
        # Н: 5 · повтор · 2 · 6 · 3 · конец → 5 5 2 6 3 → Перо, Перо, Ключ, Маятник, Шестерня
        self.assertEqual(z5.work03_decode([5, 11, 2, 6, 3, 12]), ([5, 5, 2, 6, 3], []))
        self.assertEqual(z5.work03_signs({"strip": [5, 11, 2, 6, 3, 12]}, SIGNS),
                         ["feather", "feather", "key", "pendulum", "gear"])
        # С: 4 · 7 · повтор · 1 · 3 · повтор → Луна, Звезда, Звезда, Сова, Шестерня, Шестерня
        self.assertEqual(z5.work03_signs({"strip": [4, 7, 11, 1, 3, 11, 12]}, SIGNS),
                         ["moon", "star", "star", "owl", "gear", "gear"])

    def test_work03_faults(self):
        for strip, why in (([11, 2, 12], "повтор"), ([2, 8, 12], "8"), ([2, 10, 12], "10"), ([2, 3], "end"),
                           ([2, 12, 3, 12], "not last"), ([9, 12], "9")):
            self.assertTrue(z5.work03_decode(strip)[1], f"{strip}: {why}")

    def test_chap02_cells_and_order(self):
        v = {"mirror_grid": [4, 3], "line": ["s2", "s1"], "glint": {"s1": "moon", "s2": "owl"}, "stars_from": "P"}
        vals = {"P": {"all": {"star_pos": {"s1": [0.35, 0.5], "s2": [0.1, 0.15]}, "eye": [0.1, 0.85]}}}
        self.assertEqual(z5.chap02_cells(vals, v, "easy"), {"eye": (0, 2), "s1": (1, 1), "s2": (0, 0)})
        self.assertEqual(z5.chap02_slab_order(v), ["owl", "moon"])

    def test_chap04_space(self):
        self.assertEqual(z5.chap04_space({"figures": 6, "mark_options": "all16"}, SIGNS), 480)
        self.assertEqual(z5.chap04_space({"figures": 8, "mark_options": "all16"}, SIGNS), 896)
        self.assertEqual(z5.chap04_space({"figures": 4, "mark_options": ["a", "b", "c", "d"]}, SIGNS), 48)


class ValuesUnique(unittest.TestCase):
    """Both profiles, every level: the answers are unique and follow from what the world shows."""

    def test_work03_strip_reads_one_code(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in z5.LEVELS:
                v = z5.values(vals, "PZ-WORK-03", lvl)
                nums, faults = z5.work03_decode(v["strip"])
                self.assertEqual(faults, [], f"{prof} {lvl}")
                self.assertEqual(z5.work03_signs(v, SIGNS), v["answer"], f"{prof} {lvl}")
                self.assertEqual(len(nums), v["wheels"])
                # unique: the wheels' 8^n states hold exactly one that equals the decoded strip
                self.assertEqual(sum(1 for c in itertools.product([s["id"] for s in SIGNS], repeat=v["wheels"])
                                     if list(c) == v["answer"]), 1)

    def test_chap02_one_cell_per_target_and_slab_order(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in z5.LEVELS:
                v = z5.values(vals, "PZ-CHAP-02", lvl)
                cells = z5.chap02_cells(vals, v, lvl)
                self.assertEqual(len(cells), 8, f"{prof} {lvl}: eye + 7 stars")
                self.assertEqual(len(set(cells.values())), 8, f"{prof} {lvl}: every target its own mirror position")
                order = z5.chap02_slab_order(v)
                self.assertEqual(len(set(order)), len(order), f"{prof} {lvl}: the slabs of the line all differ")

    def test_data_build_checks_pass(self):
        d = {"values": {"test": _profile("test"), "release": yaml.safe_load(
            (DATA / "values" / "release.yaml").read_text(encoding="utf-8"))}, "signs": {s["id"]: s for s in SIGNS}}
        rep = _Rep()
        z5.check(d, rep)
        self.assertEqual(rep.errors, [])

    def test_checks_catch_bad_values(self):
        vals = _profile("test")
        bad = dict(vals)
        bad["PZ-WORK-03"] = {"easy": {"strip": [11, 3, 12], "wheels": 2, "answer": ["gear", "gear"],
                                      "dial_face": "numerals_all"}}
        rep = _Rep()
        z5.check_work03({}, rep, "test", bad, SIGNS)
        self.assertTrue(any("повтор" in e for e in rep.errors))
        bad["PZ-CHAP-02"] = {"all": dict(vals["PZ-CHAP-02"]["all"], glint={"s1": "owl", "s2": "owl"})}
        rep = _Rep()
        z5.check_chap02({"values": {"test": vals}}, rep, "test", bad, SIGNS)
        self.assertTrue(any("glint" in e for e in rep.errors))


if __name__ == "__main__":
    unittest.main(verbosity=1)
