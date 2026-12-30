#!/usr/bin/env python3
"""data_build.py, brief 99 (QA full-run r1 Б-1, К-1, К-2, С-4) — check_mandatory_sources: the real data passes; the
check catches a source of a mandatory puzzle that only an optional touch of an earlier zone gives (the hall painting,
the gate recorder, Tarn's cutting, the place cards), a puzzle's own hotspot from an earlier zone, a fork branch that
gives the puzzle no source (PASS-04 without the invoice), a bad auto_grant (another room, a touch that does not give
it, not a mandatory step, no line), a start point that hands over by hand what an auto-grant gives, and an «on screen»
source that something gives after all.
Run by game/tools/run_tests.sh:  python3 game/tools/test_data_build_sources.py"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import data_build as db  # noqa: E402


def _drop_grant(d: dict, node: str, give: str | None = None) -> None:
    n = d["nodes"][node]
    n["auto_grant"] = [ag for ag in n.get("auto_grant", []) if give is not None and give not in ag.get("give", [])]
    if not n["auto_grant"]:
        del n["auto_grant"]


class MandatorySourcesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        rep = db.Report()
        cls.d = db.load_all(rep)
        for z in range(2, 14):
            getattr(db, f"zone{z}_data").extend_load(cls.d, rep, db.DATA_DIR)

    def _errors(self, d) -> list:
        rep = db.Report()
        db.check_mandatory_sources(d, rep)
        return rep.errors

    def _has(self, errs: list, *parts: str) -> bool:
        return any(all(p in e for p in parts) for e in errs)

    def test_real_data_passes(self):
        self.assertEqual(self._errors(self.d), [])

    def test_hall_painting_is_caught(self):        # Б-1
        d = copy.deepcopy(self.d)
        _drop_grant(d, "PZ-HALL-01", "SNAP-HALL-PAINTING")
        errs = self._errors(d)
        for pz in ("PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04"):
            for lvl in ("easy", "normal", "hard"):
                self.assertTrue(self._has(errs, f"{pz} (zone 13, {lvl}) needs SNAP-HALL-PAINTING"), errs)

    def test_gate_recorder_is_caught(self):        # К-1
        d = copy.deepcopy(self.d)
        _drop_grant(d, "PZ-GATE-03")
        errs = self._errors(d)
        self.assertTrue(self._has(errs, "PZ-CASE-04 (zone 9", "needs CL-GATE-2310"), errs)
        self.assertTrue(self._has(errs, "PZ-BIL-03 (zone 10", "needs CL-GATE-2310"), errs)   # forced by GATE-04
        self.assertTrue(self._has(errs, "PZ-GATE-04 (zone 11", "needs SNAP-GATE-TAPE"), errs)  # its own hotspot, zone 1

    def test_cutting_is_caught(self):              # К-2
        d = copy.deepcopy(self.d)
        _drop_grant(d, "PZ-STUDY-03")
        self.assertTrue(self._has(self._errors(d), "PZ-MECH-04 (zone 12", "needs DOC-CLIP-001"))

    def test_own_hotspot_of_an_earlier_zone_is_caught(self):
        d = copy.deepcopy(self.d)                  # DIN-02 opens straight from the place cards in zone 11
        _drop_grant(d, "PZ-DIN-01")
        self.assertTrue(self._has(self._errors(d), "PZ-DIN-02 (zone 11", "needs SNAP-DIN-SEATING"))

    def test_fork_branch_without_a_source_is_caught(self):   # С-4
        d = copy.deepcopy(self.d)
        d["nodes"]["PZ-PASS-04"]["sources"] = ["CL-GRIMM-LETTERS"]
        self.assertTrue(self._has(self._errors(d), "PZ-PASS-04 (zone 11", "needs CL-GRIMM-LETTERS"))

    def test_bad_auto_grants_are_caught(self):
        d = copy.deepcopy(self.d)
        d["nodes"]["PZ-GATE-03"]["auto_grant"][0]["from"] = "HS-HALL-PAINTING"   # another room, another thing
        errs = self._errors(d)
        self.assertTrue(self._has(errs, "PZ-GATE-03: auto_grant[0]", "does not give CL-GATE-2310"), errs)
        self.assertTrue(self._has(errs, "PZ-GATE-03: auto_grant[0]", "in its own room"), errs)
        d = copy.deepcopy(self.d)
        d["nodes"]["PZ-KIT-02"]["auto_grant"] = [{"from": "HS-KIT-LEDGER", "give": ["DOC-MARTHA-LEDGER"],
                                                  "line": "DLG-GATE-005-AUTO"}]   # a bonus puzzle hands nothing over
        self.assertTrue(self._has(self._errors(d), "PZ-KIT-02: auto_grant[0]", "only a mandatory step"))
        d = copy.deepcopy(self.d)
        del d["nodes"]["PZ-DIN-01"]["auto_grant"][0]["line"]
        self.assertTrue(self._has(self._errors(d), "PZ-DIN-01: auto_grant[0]", "no line"))

    def test_start_point_by_hand_is_caught(self):
        d = copy.deepcopy(self.d)
        sp = next(s for s in d["slice"]["debug"]["start_points"] if s.get("id") == "z13_enter")
        sp["give"] = list(sp.get("give") or []) + ["SNAP-HALL-PAINTING"]
        self.assertTrue(self._has(self._errors(d), "start point z13_enter: gives SNAP-HALL-PAINTING by hand",
                                  "PZ-HALL-01"))

    def test_on_screen_source_that_is_given_is_caught(self):
        d = copy.deepcopy(self.d)
        d["progression"]["checks"]["sources_on_screen"]["SNAP-HALL-PAINTING"] = "wrong"
        self.assertTrue(self._has(self._errors(d), "sources_on_screen: SNAP-HALL-PAINTING is given by"))


if __name__ == "__main__":
    unittest.main()
