#!/usr/bin/env python3
"""Unit tests of the zone-8 solvers (tools/zone8_data.py, slice-08-spec v0.2 6.1–6.7 / 11.2): the spec's worked
examples, the uniqueness of every answer in values/test.yaml and release.yaml, and bad values the checks must catch.

    python3 game/tools/test_zone8_solvers.py
"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone8_data as z8  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
LEVELS = ("easy", "normal", "hard")


def _profile(prof: str) -> dict:
    test = yaml.safe_load((DATA / "values" / "test.yaml").read_text(encoding="utf-8")) or {}
    vals = dict(test)
    vals.update(yaml.safe_load((DATA / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {})
    return vals


def _v(prof: str, pz: str, lvl: str) -> dict:
    return z8.values(_profile(prof), pz, lvl)


class Study05(unittest.TestCase):
    """6.1: left wing → number → sign (11 — the sign again), right wing → teeth."""

    def test_spec_examples(self):
        signs = z8._signs()
        self.assertEqual(z8.study05_decode(_v("test", "PZ-STUDY-05", "easy"), signs),
                         [["gear", "up"], ["pendulum", "left"], ["owl", "down"]])
        self.assertEqual(z8.study05_decode(_v("test", "PZ-STUDY-05", "normal"), signs),
                         [["key", "right"], ["feather", "up"], ["feather", "down"], ["owl", "left"]])

    def test_every_profile_clean(self):
        signs = z8._signs()
        for prof in ("test", "release"):
            for lvl in LEVELS:
                self.assertEqual(z8.study05_faults(_v(prof, "PZ-STUDY-05", lvl), signs), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        signs = z8._signs()
        v = copy.deepcopy(_v("test", "PZ-STUDY-05", "normal"))
        v["poses"] = [[11, "up"]] + v["poses"][1:]
        self.assertTrue(z8.study05_faults(v, signs))                          # «повтор» first
        v = copy.deepcopy(_v("test", "PZ-STUDY-05", "normal"))
        v["poses"][0] = [8, "up"]
        self.assertTrue(z8.study05_faults(v, signs))                          # 8 — the wave
        v = copy.deepcopy(_v("test", "PZ-STUDY-05", "hard"))
        v["tray"] = [t for t in v["tray"] if t != "owl"] + ["owl"]           # one owl for two sockets
        self.assertTrue(z8.study05_faults(v, signs))


class Sec01(unittest.TestCase):
    """6.2: a stroke reads with the lamp low and from the side to it; on hard the note across needs its own lamp."""

    def test_readings(self):
        e = _v("test", "PZ-SEC-01", "easy")
        self.assertEqual(z8.sec01_readable(e, "E", "low"), {"A", "note"})
        self.assertEqual(z8.sec01_readable(e, "E", "high"), set())
        self.assertEqual(z8.sec01_readable(e, "N", "low"), set())             # B_faint reads never
        h = _v("test", "PZ-SEC-01", "hard")
        self.assertEqual(z8.sec01_readable(h, "W", "low"), {"A"})
        self.assertEqual(z8.sec01_readable(h, "S", "low"), {"note", "B"})
        self.assertEqual(z8.sec01_readable(h, "SE", "low"), {"C"})

    def test_every_profile_clean(self):
        for prof in ("test", "release"):
            for lvl in LEVELS:
                self.assertEqual(z8.sec01_faults(_v(prof, "PZ-SEC-01", lvl)), [], f"{prof} {lvl}")

    def test_no_lamp_reads_the_note(self):
        v = copy.deepcopy(_v("test", "PZ-SEC-01", "hard"))
        v["read_at"]["vertical"] = ["NE"]                                    # the note across reads only from NE…
        v["lamp"]["az"] = ["N", "E", "S", "W"]                               # …and the lamp never stands there
        self.assertTrue(any("note" in f for f in z8.sec01_faults(v)))


class Sec02(unittest.TestCase):
    """6.3: Felix's violet dots, each by its weekday, in the order of his schedule."""

    def test_spec_examples(self):
        self.assertEqual(z8.weekday(_v("test", "PZ-SEC-02", "easy"), 1), "thu")
        self.assertEqual(z8.sec02_code(_v("test", "PZ-SEC-02", "easy")), [2, 5, 21])
        self.assertEqual(z8.sec02_code(_v("test", "PZ-SEC-02", "normal")), [7, 12, 23, 20])
        self.assertEqual(z8.sec02_code(_v("test", "PZ-SEC-02", "hard")), [1, 10, 6, 26, 16])

    def test_unique_every_profile(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            lv = {lvl: z8.values(vals, "PZ-SEC-02", lvl) for lvl in LEVELS}
            for lvl in LEVELS:
                self.assertEqual(len(z8.sec02_solutions(lv[lvl])), 1, f"{prof} {lvl}")
                self.assertEqual(z8.sec02_faults(lv[lvl], lv), [], f"{prof} {lvl}")

    def test_bad_values_caught(self):
        vals = _profile("test")
        lv = {lvl: z8.values(vals, "PZ-SEC-02", lvl) for lvl in LEVELS}
        v = copy.deepcopy(lv["normal"])
        v["felix_dots"] = [7, 14, 20, 23]                                    # 14 — the telegram's day
        self.assertTrue(z8.sec02_faults(v, lv))
        v = copy.deepcopy(lv["normal"])
        v["felix_dots"] = [7, 12, 19, 23]                                    # 12 and 19 — both Mondays
        self.assertTrue(z8.sec02_faults(v, lv))
        self.assertTrue(z8.reg_no_faults("43/27", "43/27", set()))           # test = release
        self.assertTrue(z8.reg_no_faults("№43-27", None, set()))             # digits and «/» only


class Sec03(unittest.TestCase):
    """6.4: one chip per phrase backed by a document; the verdict — the only one all allow."""

    def test_unique_every_profile(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in LEVELS:
                v = z8.values(vals, "PZ-SEC-03", lvl)
                s1 = z8.values(vals, "PZ-SEC-01", lvl)
                led = z8.values(vals, "DOC-MARTHA-LEDGER", lvl)
                sols = z8.sec03_solutions(v, lvl, s1, led)
                self.assertEqual(len(sols), 1, f"{prof} {lvl}")
                self.assertEqual(sols[0]["verdict"], "v_here")
                self.assertEqual(z8.sec03_faults(v, lvl, s1, led), [], f"{prof} {lvl}")

    def test_meter_moved_once(self):
        vals = _profile("test")
        v = copy.deepcopy(z8.values(vals, "PZ-SEC-03", "normal"))
        led = z8.values(vals, "DOC-MARTHA-LEDGER", "normal")
        v["meter_now"] = "%04d" % (int(led["meter"]) + 2)
        self.assertTrue(z8.sec03_faults(v, "normal", z8.values(vals, "PZ-SEC-01", "normal"), led))


class Mus(unittest.TestCase):
    """6.5–6.7: the speed mark, Tarn's cipher of a year, the song by Tarn's order."""

    def test_cipher(self):
        self.assertEqual(z8.tarn_cipher(1893), [1, 8, 9, 3])
        self.assertEqual(z8.tarn_cipher(1901), [1, 9, 10, 1])
        self.assertEqual(z8.tarn_cipher(1977), [1, 9, 7, 11])
        self.assertEqual(z8.tarn_read([1, 9, 10, 1]), 1901)

    def test_every_profile_clean(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in LEVELS:
                self.assertEqual(z8.mus01_faults(z8.values(vals, "PZ-MUS-01", lvl)), [], f"{prof} {lvl}")
                self.assertEqual(len(z8.mus01_marks(z8.values(vals, "PZ-MUS-01", lvl))), 1)
                self.assertEqual(z8.mus02_faults(z8.values(vals, "PZ-MUS-02", lvl)), [], f"{prof} {lvl}")
                self.assertEqual(z8.mus03_faults(z8.values(vals, "PZ-MUS-03", lvl), z8.hall_melody(vals, lvl)), [],
                                 f"{prof} {lvl}")

    def test_hard_rps(self):
        self.assertEqual(z8.mus01_marks(_v("test", "PZ-MUS-01", "hard")), [2])

    def test_song_examples(self):
        self.assertEqual(z8.mus03_answer(_v("test", "PZ-MUS-03", "easy")), [["Y", "G", "W"], ["W", "Y", "R"]])
        self.assertEqual(z8.mus03_answer(_v("test", "PZ-MUS-03", "hard")),
                         [["Y", "G", "W", "B"], ["B", "R", "Y", "W"], ["W", "Y", "R", "G"]])

    def test_bad_values_caught(self):
        vals = _profile("test")
        v = copy.deepcopy(z8.values(vals, "PZ-MUS-03", "normal"))
        v["boxes"]["owl"] = ["B", "Y", "G"]                                  # a piece of the hall clock's tune
        self.assertTrue(z8.mus03_faults(v, z8.hall_melody(vals, "normal")))
        v = copy.deepcopy(z8.values(vals, "PZ-MUS-02", "normal"))
        v["drum_years"] = v["drum_years"] + [v["veronica_year"]]             # two cylinders of the year
        self.assertTrue(z8.mus02_faults(v))


class Evening(unittest.TestCase):
    """4.5 / spec 9 4.4 / spec 10 4.4: the eve_* layers are on in zones 8 and 9, off before zone 8 and in zone 10."""

    def test_eve_layers_on_in_zones_8_and_9(self):
        patches = (yaml.safe_load((DATA / "world" / "patches.yaml").read_text(encoding="utf-8")) or {}).get("patches") or {}
        s8 = yaml.safe_load((DATA / "slices" / "slice_08.yaml").read_text(encoding="utf-8")) or {}
        s8 = s8.get("slice", s8)
        ids = [l.get("id") for l in s8.get("layers") or []]
        self.assertEqual(len([i for i in ids if str(i).startswith("eve_")]), 10)
        self.assertEqual(z8.evening_faults(patches, ids), [])

    def test_wrong_conditions_caught(self):
        ids = ["eve_gal_1"]
        self.assertTrue(z8.evening_faults({}, ids))                                                  # no entry
        end8 = {"eve_gal_1": {"when": {"all": ["ev.EV-ZONE8-ENTER", {"not": "ev.EV-ZONE8-END"}]}}}
        self.assertIn("patches eve_gal_1: off in zone 9 (spec 8 4.5, spec 9 4.4, spec 10 4.4)",
                      z8.evening_faults(end8, ids))                                                  # gone in zone 9
        self.assertTrue(z8.evening_faults({"eve_gal_1": {"when": "ev.EV-ZONE8-ENTER"}}, ids))        # on in zone 10

    def test_corridor_window_evening_line(self):
        """slice-08-texts 2: DLG-CORR-002-EVE at HS-CORR-WINDOW on the eve_* layers' condition (the curtain drawn)."""
        patches = (yaml.safe_load((DATA / "world" / "patches.yaml").read_text(encoding="utf-8")) or {}).get("patches") or {}
        hs = {h["id"]: h for h in yaml.safe_load((DATA / "world" / "hotspots.yaml").read_text(encoding="utf-8"))["hotspots"]}
        self.assertEqual(z8.evening_line_faults(hs, patches), [])
        bad = copy.deepcopy(hs)
        bad["HS-CORR-WINDOW"]["action"]["states"][0]["when"] = "ev.EV-ZONE8-ENTER"                  # still on in zone 10
        self.assertTrue(z8.evening_line_faults(bad, patches))
        bad["HS-CORR-WINDOW"]["action"].pop("states")
        self.assertTrue(z8.evening_line_faults(bad, patches))


class _Rep:
    def __init__(self):
        self.errors: list[str] = []

    def err(self, m):
        self.errors.append(m)

    def warn(self, m):
        pass


class Graph(unittest.TestCase):
    """11.2 п. 1: the zone from its entry to EV-ZONE8-END by each branch of Ф-IV-1 (the safe / ARCH-04 of zone 7)."""

    def setUp(self):
        self.d = {"progression": yaml.safe_load((DATA / "progression.yaml").read_text(encoding="utf-8")),
                  "slice8": (yaml.safe_load((DATA / "slices" / "slice_08.yaml").read_text(encoding="utf-8")) or {})["slice"]}

    def test_every_branch_ends(self):
        for branch in ("safe", "archive"):
            order = z8.graph_walk(self.d, branch)
            self.assertIn("EV-ZONE8-END", order, branch)
            for need in ("PZ-STUDY-05", "GT-P26", "PZ-SEC-01", "PZ-SEC-03", "PZ-MUS-01", "PZ-MUS-02", "PZ-MUS-03",
                         "GT-P28"):
                self.assertIn(need, order, branch)
            self.assertEqual("PZ-SEC-02" in order, branch == "safe", branch)
            self.assertLess(order.index("GT-P28"), order.index("EV-ZONE8-END"))

    def test_no_plate_no_secretary(self):
        d = copy.deepcopy(self.d)
        for n in d["progression"]["nodes"]:
            if n["id"] == "PZ-STUDY-05":
                n["requires"] = {"all_of": ["NEVER"]}
        rep = _Rep()
        z8.check_graph(d, rep)
        self.assertTrue(any("stuck" in e for e in rep.errors), rep.errors)


if __name__ == "__main__":
    unittest.main(verbosity=1)
