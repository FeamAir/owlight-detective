#!/usr/bin/env python3
"""Unit tests of the zone-13 solvers (tools/zone13_data.py, slice-13-spec v0.3 6.1–6.7 / 10 / 11.2 / 18): the spec's
worked examples (10.3), one answer in values/test.yaml and release.yaml, the pin generator of OBS-04 and bad values
the checks must catch.

    python3 game/tools/test_zone13_solvers.py
"""
from __future__ import annotations

import copy
import functools
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402
import zone13_data as z13  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
LEVELS = ("easy", "normal", "hard")
PROFILES = ("test", "release")
SIGNS = z13._signs(DATA)


@functools.lru_cache(maxsize=None)
def _raw(prof: str) -> dict:
    return z10._vals(DATA, prof)


def _vals(prof: str) -> dict:
    return copy.deepcopy(_raw(prof))


class Obs02(unittest.TestCase):
    def test_the_painting_faces_east(self):
        # 18.1: the look on yaw 304 from VP-HALL-1 meets the west wall — the painting faces east (Шестерня)
        self.assertEqual(z13.painting_facing(None, DATA), "E")
        self.assertEqual(z13.wall_hit((0.0, -74.6), 304.0, (-4.5, 4.5, -81.5, -72.0)), "W")
        self.assertEqual(z13.wall_hit((0.0, -74.6), 0.0, (-4.5, 4.5, -81.5, -72.0)), "N")

    def test_values_clean_and_same_in_both(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z13.obs02_faults(_vals(prof), lvl, SIGNS, "E"), [], (prof, lvl))
            self.assertEqual(z13.obs02_answer(_vals("test"), "hard"), z13.obs02_answer(_vals("release"), "hard"))
        self.assertEqual(z13.obs02_answer(_vals("test"), "normal"), {"azimuth": "gear", "altitude": 2, "phase": "full"})
        self.assertEqual(z13.obs02_answer(_vals("test"), "easy"), {"azimuth": "gear"})

    def test_traps_caught(self):
        v = _vals("test")
        v["PZ-OBS-02"]["all"]["answer"]["azimuth"] = "star"          # where the painting hangs (W)
        self.assertTrue(any("hangs" in f for f in z13.obs02_faults(v, "normal", SIGNS, "E")))
        v = _vals("test")
        v["PZ-OBS-02"]["all"]["answer"]["altitude"] = 1.6            # the gap to the lower edge — not whole
        self.assertTrue(any("altitude" in f for f in z13.obs02_faults(v, "normal", SIGNS, "E")))
        v = _vals("test")
        v["PZ-OBS-02"]["normal"]["start"]["azimuth"] = "gear"        # starts solved
        self.assertTrue(any("start.azimuth" in f for f in z13.obs02_faults(v, "normal", SIGNS, "E")))


class Obs03(unittest.TestCase):
    def test_spec_rings(self):
        # 10.3 (v0.6, heights of the painting, x × 1.411): inner s2; middle s1, s3, s6, s7; outer s4, s5 (test)
        self.assertEqual(z13.obs03_rings(_vals("test")), [["s2"], ["s1", "s3", "s6", "s7"], ["s4", "s5"]])
        for prof, table in (("test", {"s1": 0.286, "s2": 0.217, "s3": 0.310, "s4": 0.695, "s5": 0.426, "s6": 0.298,
                                      "s7": 0.305}),
                            ("release", {"s1": 0.239, "s2": 0.273, "s3": 0.700, "s4": 0.424, "s5": 0.298, "s6": 0.388,
                                         "s7": 0.364})):
            pol = z13.star_polar(_vals(prof))
            for s, r in table.items():
                self.assertAlmostEqual(pol[s][0], r, delta=0.0015, msg=(prof, s))

    def test_one_turn_per_ring_and_the_mirror(self):
        for prof in PROFILES:
            v = _vals(prof)
            for lvl in LEVELS:
                self.assertEqual(z13.obs03_faults(v, lvl), [], (prof, lvl))
                for i in range(3):
                    self.assertEqual([k for k in range(8) if z13.ring_fits(v, lvl, i, k, True)], [0], (prof, lvl, i))
                # without the second mirror the three rings never fit together: one whole answer
                self.assertFalse(all(any(z13.ring_fits(v, lvl, i, k, False) for k in range(8)) for i in range(3)))

    def test_answer(self):
        self.assertEqual(z13.obs03_answer(_vals("test"), "normal"), {"turns": [5, 2, 7], "mirror": True})
        self.assertEqual(z13.obs03_answer(_vals("test"), "hard")["filter"], "grey")

    def test_bad_values_caught(self):
        v = _vals("test")
        v["PZ-OBS-03"]["hard"]["filter"] = "blue"                    # the moon's colour (the trap)
        self.assertTrue(any("filter" in f for f in z13.obs03_faults(v, "hard")))
        v = _vals("test")
        v["PZ-OBS-03"]["normal"]["start_rot"] = [0, 6, 1]            # a ring already in place
        self.assertTrue(any("starts in its place" in f for f in z13.obs03_faults(v, "normal")))
        v = _vals("test")
        v["PZ-OBS-03"]["all"]["ring_margin"] = 0.04                  # out of reach on test: s2…s1 is 0.069 (v0.6)
        self.assertTrue(any("s2" in f for f in z13.obs03_faults(v, "normal")))
        v = _vals("test")
        v["PZ-OBS-03"]["all"]["ring_margin"] = 0.02                  # v0.4 п. 1: not below 0.025
        self.assertTrue(any("ring_margin" in f for f in z13.obs03_faults(v, "normal")))
        v = _vals("test")
        v["PZ-OBS-03"]["all"]["ring_bounds"] = [0.20, 0.30]          # not midway between the neighbours
        self.assertTrue(any("midway" in f for f in z13.obs03_faults(v, "normal")))
        v = _vals("release")
        v["PZ-OBS-03"]["all"]["ring_bounds"] = [0.256, 0.562]        # midway s1|s2, but each only 0.017 from the edge
        self.assertTrue(any("s1" in f for f in z13.obs03_faults(v, "normal")))
        v = _vals("release")
        v["PZ-OBS-03"]["all"]["ring_bounds"] = [0.227, 0.414]        # v0.5, cancelled: not midway in heights (v0.6)
        self.assertTrue(z13.obs03_faults(v, "normal"))

    def test_margin_on_both_sets(self):
        for prof in PROFILES:
            v = _vals(prof)
            self.assertGreaterEqual(float(v["PZ-OBS-03"]["all"]["ring_margin"]), 0.025)
            for lvl in LEVELS:
                self.assertEqual(z13.obs03_faults(v, lvl), [], (prof, lvl))

    def test_rings_v06(self):
        # spec v0.6: distances in heights of the painting (x × 1.411); the rings and bounds of 10.3
        exp = {"test": ([0.251, 0.368], [["s2"], ["s1", "s3", "s6", "s7"], ["s4", "s5"]]),
               "release": ([0.331, 0.562], [["s1", "s2", "s5"], ["s4", "s6", "s7"], ["s3"]])}
        for prof, (b, rings) in exp.items():
            v = _vals(prof)
            self.assertEqual(v["PZ-OBS-03"]["all"]["ring_bounds"], b)
            for lvl in LEVELS:
                self.assertEqual(z13.obs03_rings(v, lvl), rings, (prof, lvl))

    def test_a_ring_of_three_needs_the_mirror(self):
        # v0.6 п. 4: without the second mirror a ring of three stars or more never fits, at any turn
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _vals(prof)
                rings = z13.obs03_rings(v, lvl)
                self.assertTrue(any(len(rings[i]) >= 3 and not any(z13.ring_fits(v, lvl, i, k, False) for k in range(8))
                                    for i in range(3)), (prof, lvl))
        # rings that are their own mirror images are caught
        v = _vals("release")
        sp = v["SNAP-HALL-PAINTING"]["all"]["star_pos"] if "all" in v["SNAP-HALL-PAINTING"] else None
        if sp:
            ex, _ = v["SNAP-HALL-PAINTING"]["all"]["eye"]
            for s in sp:
                sp[s] = [round(ex, 4), sp[s][1]]                     # all on the vertical through the eye: symmetric
            self.assertTrue(any("guessable" in f for f in z13.obs03_faults(v, "normal")))

    def test_no_mirror_breaks_a_ring(self):
        for prof in PROFILES:
            for lvl in ("normal", "hard"):
                v = _vals(prof)
                self.assertFalse(all(any(z13.ring_fits(v, lvl, i, k, False) for k in range(8)) for i in range(3)), (prof, lvl))


class Obs04(unittest.TestCase):
    def test_layout_is_the_generator(self):
        for prof in PROFILES:
            for lvl in LEVELS:
                v = _vals(prof)
                self.assertEqual(z13.obs04_faults(v, lvl), [], (prof, lvl))
                self.assertEqual(len(z13.obs04_answer(v, lvl)), 7)

    def test_mirrored_on_normal_and_hard(self):
        v = _vals("test")
        for lvl, mir in (("easy", False), ("normal", True)):
            pins = {p["id"]: p for p in z13.values(v, "PZ-OBS-04", lvl)["layout"]}
            sp = z13.values(v, "SNAP-HALL-PAINTING", lvl)["star_pos"]
            for pid in z13.obs04_answer(v, lvl):
                s = pins[pid]["is"]
                x = (1 - sp[s][0]) if mir else sp[s][0]
                k = z13.globe_scale(v, lvl)
                self.assertAlmostEqual(pins[pid]["at"][0], round(0.5 + k * (x - 0.5), 3), places=3)
                # QA r2 К-r2-1: the figure keeps the painted proportions (its height k / PAINT_ASPECT)
                self.assertAlmostEqual(pins[pid]["at"][1], round(0.5 + k * (sp[s][1] - 0.5) / z13.PAINT_ASPECT, 3), places=3)

    def test_stars_clear_of_the_moon(self):
        # QA r2 К-r2-1: on the painting as painted (the canvas 1.411 : 1, the moon at the upper left) every star is
        # clear of the moon; the canvas proportion is the close-up's (value_layers.gd HALL_CANVAS)
        import re
        gd = (Path(__file__).resolve().parents[1] / "scripts" / "ui" / "value_layers.gd").read_text(encoding="utf-8")
        m = re.search(r"HALL_CANVAS := Rect2\(([\d.]+), ([\d.]+), ([\d.]+), ([\d.]+)\)", gd)
        self.assertAlmostEqual(float(m.group(3)) * 1600 / (float(m.group(4)) * 720), z13.PAINT_ASPECT, places=2)
        pz = (Path(__file__).resolve().parents[1] / "scripts" / "core" / "zone13_puzzles.gd").read_text(encoding="utf-8")
        self.assertIn(f"const PAINT_ASPECT := {z13.PAINT_ASPECT}", pz)
        self.assertIn(f"const PAINT_MOON := Vector2({z13.PAINT_MOON[0]}, {z13.PAINT_MOON[1]})", pz)
        self.assertIn(f"const PAINT_MOON_R := {z13.PAINT_MOON_R:.2f}", pz)
        for prof in PROFILES:
            v = _vals(prof)
            for lvl in ("easy", "normal", "hard"):
                self.assertEqual(z13.painting_faults(v, lvl), [], (prof, lvl))
        v = _vals("test")
        v["SNAP-HALL-PAINTING"]["all"]["star_pos"]["s4"] = [0.2, 0.17]            # inside the moon
        self.assertTrue(z13.painting_faults(v, "normal"))

    def test_pins_apart(self):
        # QA zone 13 r1 С-2: no two pins closer than O04_GAP (≈ 28 px) — the heads and their signs stay apart
        import itertools, math
        for prof in PROFILES:
            v = _vals(prof)
            for lvl in ("easy", "normal", "hard"):
                pins = z13.values(v, "PZ-OBS-04", lvl)["layout"]
                gap = min(math.dist(a["at"], b["at"]) for a, b in itertools.combinations(pins, 2))
                self.assertGreaterEqual(gap, z13.O04_GAP, (prof, lvl))

    def test_hard_copy_and_signs(self):
        # v0.4 п. 2: 18 = 7 true + 5 of the copy's own + 4 table dots + 2 random; overlap 2; the copy's own signs ≠ glints
        for prof in PROFILES:
            v = _vals(prof)
            pins = z13.values(v, "PZ-OBS-04", "hard")["layout"]
            straight = {s: z13.globe_at(p, False, z13.globe_scale(v, "hard")) for s, p in z13.values(v, "SNAP-HALL-PAINTING", "hard")["star_pos"].items()}
            copy_ids = z13.pattern_sets(pins, straight)
            self.assertEqual(len(copy_ids), 1)
            true_ids = set(z13.obs04_answer(v, "hard"))
            self.assertEqual(len(copy_ids[0] & true_ids), 2)
            kinds = [str(p["is"]) for p in pins]
            self.assertEqual((len(pins), kinds.count("extra"), kinds.count("noise"),
                              sum(1 for k in kinds if k.startswith("copy:"))), (18, 4, 2, 5), prof)
            glint = z13.values(v, "PZ-CHAP-02", "hard")["glint"]
            by = {p["id"]: p for p in pins}
            own = {t: pid for t, pid in z13.copy_stars(pins, straight).items() if pid not in true_ids}
            self.assertEqual(len(own), 5)
            self.assertTrue(all(by[pid]["sign"] != glint[t] for t, pid in own.items()), prof)
        v = _vals("test")
        pins = z13.values(v, "PZ-OBS-04", "hard")["layout"]
        cp = next(p for p in pins if str(p["is"]).startswith("copy:"))
        cp["sign"] = z13.values(v, "PZ-CHAP-02", "hard")["glint"][cp["is"][5:]]
        self.assertTrue(any("glint" in f or "seed" in f for f in z13.obs04_faults(v, "hard")))

    def test_tampered_layout_caught(self):
        v = _vals("test")
        v["PZ-OBS-04"]["normal"]["layout"][0]["at"] = [0.5, 0.5]
        self.assertTrue(any("seed" in f for f in z13.obs04_faults(v, "normal")))


class Obs05(unittest.TestCase):
    def test_spec_codes(self):
        # 10.3: test 377502 (traps 357022, 205573); release 884061 (traps 800614, 160448)
        t, r = _vals("test"), _vals("release")
        self.assertEqual(z13.obs05_answer(t, "normal", SIGNS), [3, 7, 7, 5, 0, 2])
        self.assertEqual(z13.obs05_answer(r, "normal", SIGNS), [8, 8, 4, 0, 6, 1])
        tt = z13.obs05_traps(t, "normal", SIGNS)
        self.assertEqual(tt["by_number"], [3, 5, 7, 0, 2, 2])
        self.assertEqual(tt["against_sun"], [2, 0, 5, 5, 7, 3])
        tr = z13.obs05_traps(r, "normal", SIGNS)
        self.assertEqual(tr["by_number"], [8, 0, 0, 6, 1, 4])
        self.assertEqual(tr["against_sun"], [1, 6, 0, 4, 4, 8])

    def test_placement(self):
        pl = z13.obs05_placement(_vals("test"), "normal", SIGNS)
        self.assertEqual(pl, {"N": "IT-SIGNET", "NE": "IT-FEATHER-1", "E": "IT-FEATHER-3", "SE": "IT-FEATHER-6",
                              "S": "IT-FEATHER-2", "SW": "IT-WELD-SEAL", "W": "IT-FEATHER-4", "NW": "IT-FEATHER-5"})

    def test_cipher(self):
        self.assertEqual(z13.cipher([3, 7, 11, 5, 10, 2]), [3, 7, 7, 5, 0, 2])
        self.assertIsNone(z13.cipher([11, 3]))                       # a repeat of nothing
        self.assertIsNone(z13.cipher([12]))

    def test_values_clean(self):
        for lvl in LEVELS:
            self.assertEqual(z13.obs05_faults(_vals("test"), lvl, SIGNS), [], lvl)
            self.assertEqual(z13.obs05_faults(_vals("release"), lvl, SIGNS, _vals("test")), [], lvl)

    def test_same_code_in_both_caught(self):
        t, r = _vals("test"), _vals("release")
        for f in z13.FEATHERS:
            r[f] = copy.deepcopy(t[f])
        self.assertTrue(any("same in test and release" in f for f in z13.obs05_faults(r, "normal", SIGNS, t)))


class Case05(unittest.TestCase):
    def _clues(self):
        import yaml
        nb = yaml.safe_load((DATA / "world" / "notebook.yaml").read_text(encoding="utf-8"))
        return {c["id"]: c for c in nb["clues"]}

    def _nodes(self):
        import yaml
        pr = yaml.safe_load((DATA / "progression.yaml").read_text(encoding="utf-8"))
        return {n["id"]: n for n in pr["nodes"]}

    def test_one_card_per_claim(self):
        clues, nodes = self._clues(), self._nodes()
        for prof in PROFILES:
            for lvl in LEVELS:
                self.assertEqual(z13.case05_faults(_vals(prof), lvl, clues, nodes, {"PZ-BIL-03"}), [], (prof, lvl))

    def test_slots_by_level(self):
        for lvl, n in (("easy", 3), ("normal", 6), ("hard", 8)):
            self.assertEqual(len(z13.case05_answer(_vals("test"), lvl)["cards"]), n)
        self.assertEqual(z13.case05_answer(_vals("test"), "hard")["cards"][8], "CL-BELL-WIRE")

    def test_pool(self):
        self.assertTrue(z13.in_pool("CL-FELIX-STAYED"))
        for c in ("CL-CASE04", "DOC-WILL", "fact.hald.call", "SNAP-HALL-PAINTING"):
            self.assertFalse(z13.in_pool(c))

    def test_a_second_card_with_the_tag_caught(self):
        clues = self._clues()
        clues["CL-WIRE-TUG"] = dict(clues["CL-WIRE-TUG"], claim="bell_rigged")
        self.assertTrue(any("bell_rigged" in f for f in z13.case05_faults(_vals("test"), "hard", clues)))

    def test_bonus_card_as_answer_caught(self):
        clues, nodes = self._clues(), self._nodes()
        v = _vals("test")
        v["PZ-CASE-05"]["all"]["slot_defs"][8]["card"] = "CL-WIRE-TUG"      # a bonus of PASS-01
        clues["CL-WIRE-TUG"] = dict(clues["CL-WIRE-TUG"], claim="bell_rigged")
        clues["CL-BELL-WIRE"] = {k: x for k, x in clues["CL-BELL-WIRE"].items() if k != "claim"}
        self.assertTrue(any("mandatory" in f for f in z13.case05_faults(v, "hard", clues, nodes)))

    def test_mistakes_counted_everywhere(self):
        v = _vals("test")
        v["PZ-CASE-05"]["all"]["count_mistakes"] = False
        self.assertTrue(any("decision 88" in f for f in z13.case05_faults(v, "easy")))


class Study07(unittest.TestCase):
    def test_answer(self):
        a = z13.study07_answer(_vals("test"), "normal")
        self.assertEqual(a["sign"], "key")
        self.assertEqual(a["dial"], [1, 5, 12])
        self.assertEqual(len(a["melody"]), 5)
        self.assertEqual(z13.study07_faults(_vals("release"), "hard"), [])


class Texts(unittest.TestCase):
    def test_rules(self):
        f = z13.text_faults([("DLG-OBS-022", "ru", "Феликс смотрит"), ("DLG-EPI-003", "ru", "Феликс Ром"),
                             ("doc.will", "en", "no leaks"), ("DLG-OBS-010", "en", "the shore"),
                             ("UI-END13-03", "ru", "оценка 5"), ("DLG-OBS-011", "ru", "в 22:40"),
                             ("pz.case05.s5", "ru", "В {telegram_time} телеграмму")])
        self.assertEqual(len(f), 5, f)
        self.assertFalse(any("DLG-EPI-003" in x or "pz.case05.s5" in x for x in f))

    def test_zone_texts_clean(self):
        self.assertEqual(z13.text_faults(z13._zone13_fields()), [])


class Codes(unittest.TestCase):
    def test_no_code_of_zones_1_12(self):
        for prof in PROFILES:
            self.assertEqual(z13.codes_faults(_vals(prof), SIGNS), [], prof)


if __name__ == "__main__":
    unittest.main(verbosity=1)
