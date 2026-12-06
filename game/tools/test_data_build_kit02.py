#!/usr/bin/env python3
"""data_build.py, PZ-KIT-02 documents from values (slice-02-texts 13.4 v2.1): the check passes on the real data and
catches a hard-coded number that is not the test value, a row with no line, an unfilled parameter.
Run by game/tools/run_tests.sh:  python3 game/tools/test_data_build_kit02.py"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import data_build as db  # noqa: E402


def _data():
    rep = db.Report()
    d = db.load_all(rep)
    return d


class Kit02DocsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.d = _data()

    def _errors(self, d):
        rep = db.Report()
        db.check_kit02_documents(d, rep)
        return rep.errors

    def test_real_data_passes(self):
        self.assertEqual(self._errors(self.d), [])

    def test_hardcoded_number_is_caught(self):
        d = copy.deepcopy(self.d)
        s = d["strings"]["doc.ledger.easy"]
        s["ru"] = s["ru"].replace("Чай, 1 пачка — 12", "Чай, 1 пачка — 13")
        errs = self._errors(d)
        self.assertTrue(any("test/easy doc.ledger.easy (ru)" in e for e in errs), errs)

    def test_row_without_line_is_caught(self):
        d = copy.deepcopy(self.d)
        rows = d["values"]["release"]["PZ-KIT-02"]["normal"]["rows"]
        rows.append(["14 Oct", "candles", 1, 9])
        errs = self._errors(d)
        self.assertTrue(any("release/normal" in e and "no line" in e for e in errs), errs)

    def test_unknown_parameter_is_caught(self):
        d = copy.deepcopy(self.d)
        d["strings"]["doc.ledger.prev"]["en"] += " {mark_total}"
        errs = self._errors(d)
        self.assertTrue(any("unfilled" in e and "doc.ledger.prev (en)" in e for e in errs), errs)


if __name__ == "__main__":
    unittest.main()
