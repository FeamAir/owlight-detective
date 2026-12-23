#!/usr/bin/env python3
"""data_build.py, the numbers of the notebook cards from values (M-11, QA zone 10 r1; notebook.yaml card_params): the
check passes on the real data and catches a values number written into a card, a card's own params shadowing the
values, a values time written into a card field, a card_params path that does not resolve.
Run by game/tools/run_tests.sh:  python3 game/tools/test_data_build_cards.py"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import data_build as db  # noqa: E402


class CardNumbersTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.d = db.load_all(db.Report())

    def _errors(self, d):
        rep = db.Report()
        db.check_card_numbers(d, rep)
        return rep.errors

    def test_real_data_passes(self):
        self.assertEqual(self._errors(self.d), [])

    def test_literal_gate_night_is_caught(self):
        d = copy.deepcopy(self.d)
        d["strings"]["card.cl_gate_2310"]["ru"] = "Ночью ворота открывали в 23:10"
        errs = self._errors(d)
        self.assertTrue(any("card.cl_gate_2310 (ru)" in e and "{gate_night}" in e for e in errs), errs)

    def test_release_number_is_caught_too(self):
        d = copy.deepcopy(self.d)
        d["strings"]["card.cl_gate_2310"]["en"] = "The gate opened at 23:25 that night"   # the release gate night
        errs = self._errors(d)
        self.assertTrue(any("card.cl_gate_2310 (en)" in e for e in errs), errs)

    def test_own_params_shadowing_values_are_caught(self):
        d = copy.deepcopy(self.d)
        d["clues"]["CL-RAIN"]["params"] = {"rain_start": "23:15", "rain_end": "02:00"}
        errs = self._errors(d)
        self.assertTrue(any("CL-RAIN: params.rain_start shadows" in e for e in errs), errs)

    def test_values_time_in_a_card_field_is_caught(self):
        d = copy.deepcopy(self.d)
        d["strings"]["nb.clue.cl_bell.seen"] = {"ru": "Окно открыли в 21:00.", "en": "The window opened at 21:00."}
        errs = self._errors(d)
        self.assertTrue(any("nb.clue.cl_bell.seen (ru)" in e for e in errs), errs)

    def test_bad_path_is_caught(self):
        d = copy.deepcopy(self.d)
        d["card_params"] = dict(d["card_params"], nowhere="values.PZ-GATE-02.no_such_key")
        errs = self._errors(d)
        self.assertTrue(any("card_params.nowhere" in e for e in errs), errs)


if __name__ == "__main__":
    unittest.main()
