#!/usr/bin/env python3
"""Unit tests of the zone-3 solvers (tools/zone3_data.py, slice-03-spec 11.3) on the spec's own worked examples and on
synthetic data, plus the uniqueness of every answer in values/test.yaml and release.yaml.

    python3 game/tools/test_zone3_solvers.py
"""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone3_data as z3  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"


class SpecExamples(unittest.TestCase):
    def test_lib04_cipher(self):
        self.assertEqual(z3.lib04_decode([[1, 11, 12], [4, 12], [1, 10, 12]]), "11.4.10")     # spec 6.1 (Н)
        self.assertEqual(z3.lib04_decode([[1, 1, 12], [4, 12], [1, 10, 12]]), "11.4.10")      # Л, no repeat
        with self.assertRaises(ValueError):
            z3.lib04_decode([[11, 12]])                                                       # repeat with nothing
        with self.assertRaises(ValueError):
            z3.lib04_decode([[1, 2]])                                                         # no end mark

    def test_lib02_window(self):
        cells = ["rosette", "rosette", "owl", "moon", "gear", "star", "key", "rosette", "rosette", "owl", "moon", "rosette"]
        self.assertEqual(z3.lib02_solutions([cells]), [(1, 3)])
        self.assertEqual(z3.lib02_payload([cells], 1, 3), ["moon", "gear", "star", "key"])
        flipped = list(reversed(cells))
        self.assertEqual(z3.lib02_solutions([flipped], "back"), [(1, 6)])                      # the turned-over trap

    def test_bil01(self):
        v = {"balls_on_cloth": [1, 4, 6, 9, 13, 15]}                                          # spec 6.6 (Н)
        self.assertEqual(z3.bil01_pocketed(v), 72)
        rails = [38, 27, 16, 53, 45, 9]
        self.assertEqual(z3.bil01_subsets(rails, 72), [(1, 4)])                               # 27 + 45 only
        self.assertEqual(z3.bil01_subsets([31, 27, 8, 42, 41, 57], 62), [])                   # С: the trap gives nothing

    def test_jul01_unroll(self):
        self.assertEqual(z3.jul01_unroll({"bars": 8, "repeat": [3, 5]}), [1, 2, 3, 4, 5, 3, 4, 5, 6, 7, 8])
        self.assertEqual(z3.jul01_code({"bars": 8, "repeat": [3, 5], "spades": [2, 4, 7]}), "2447")
        self.assertEqual(z3.jul01_code({"bars": 8, "repeat": [3, 5], "spades": [2, 4, 7]}, unroll=False), "247")
        hard = {"bars": 10, "repeat": [3, 6], "voltas": {1: 6, 2: 7}, "spades": [4, 6, 7, 9]}
        self.assertEqual(z3.jul01_unroll(hard), [1, 2, 3, 4, 5, 6, 3, 4, 5, 7, 8, 9, 10])
        self.assertEqual(z3.jul01_code(hard), "46479")

    def test_bil02_and_jul02(self):
        ring = list(range(1, 16))
        self.assertEqual(z3.bil02_rotations(ring, [0, 7], {3, 10}), [2])
        self.assertTrue(z3.jul02_deducible({"phrase": ["y", "g", "g", "w"], "smudged": [3]}))
        self.assertFalse(z3.jul02_deducible({"phrase": ["y", "g", "b", "w"], "smudged": [3]}))
        self.assertTrue(z3.jul02_deducible({"phrase": ["y", "g", "b", "w"], "smudged": [3], "marks_elsewhere": ["b"]}))

    def test_lib03_order(self):
        anc = {"AN1": {"born": 1725}, "AN3": {"born": 1758}, "AN5": {"born": 1790}, "AN7": {"born": 1824}}
        self.assertEqual(z3.lib03_order(["AN5", "AN1", "AN7", "AN3"], anc), [2, 4, 1, 3])       # spec 6.5 Л
        self.assertEqual(z3.lib03_order(["D1", "AN3", "AN1"], anc), [3, 2])                    # decoys left


class ValuesAreUnique(unittest.TestCase):
    """Every puzzle of zone 3 has exactly one answer in both profiles (the same checks as data_build 11.3)."""

    @classmethod
    def setUpClass(cls):
        import yaml
        cls.profiles = {p: yaml.safe_load((DATA / "values" / f"{p}.yaml").read_text(encoding="utf-8")) for p in ("test", "release")}

    def test_each_profile(self):
        for prof, vals in self.profiles.items():
            for lvl in z3.LEVELS:
                with self.subTest(prof=prof, lvl=lvl):
                    l4 = z3.values(vals, "PZ-LIB-04", lvl)
                    self.assertEqual(z3.lib04_decode(l4["card_back"]), l4["answer"])
                    l2 = z3.values(vals, "PZ-LIB-02", lvl)
                    ans = l2["answer"]
                    self.assertEqual(z3.lib02_solutions(l2["spines"]), [(ans["spine"], ans["cell"])])
                    l1 = z3.values(vals, "PZ-LIB-01", lvl)
                    self.assertEqual(z3.lib01_missing(l1), [l1["answer"]["number"]])
                    self.assertEqual([e["id"] for e in z3.lib01_rows(l1, l1["answer"]["number"])], [l1["answer"]["entry"]])
                    g = z3.values(vals, "PZ-GAL-01", lvl)
                    self.assertEqual(len(z3.gal01_solutions(g, lvl)), 1)
                    b1 = z3.values(vals, "PZ-BIL-01", lvl)
                    self.assertEqual(len(z3.bil01_subsets(b1["rails"], z3.bil01_pocketed(b1))), 1)
                    j1 = z3.values(vals, "PZ-JUL-01", lvl)
                    self.assertEqual(z3.jul01_code(j1), str(j1["code"]))
                    b2 = z3.values(vals, "PZ-BIL-02", lvl)
                    for ring, want in zip(b2["rings"], b2["answer"]):
                        self.assertEqual(len(z3.bil02_rotations(ring, b2["slots"], set(want))), 1)
                    self.assertTrue(z3.jul02_deducible(z3.values(vals, "PZ-JUL-02", lvl)))


if __name__ == "__main__":
    unittest.main(verbosity=1)
