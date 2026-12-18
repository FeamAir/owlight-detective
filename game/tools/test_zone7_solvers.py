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

    def test_tray_order_tells_nothing(self):
        """QA r1 Б-2: no wheel at its own axle's place, the answer not in the tray in order — every level, profile."""
        for prof in ("test", "release"):
            for lvl in z7.LEVELS:
                v = z7.values(_profile(prof), "PZ-WORK-04", lvl)
                self.assertEqual(z7.work04_tray_tells(v["tray"], v["answer"]), [], f"{prof} {lvl}")
        vals = copy.deepcopy(_profile("test"))
        vals["PZ-WORK-04"]["normal"]["tray"] = [30, 15, 25, 11, 18, 22]          # the answer first (r1)
        vals["PZ-WORK-04"]["hard"]["tray"] = [22, 30, 14, 15, 27, 25, 11, 18]    # spread out, in order
        rep = _Rep()
        z7.check_work04({}, rep, "test", vals)
        self.assertTrue(any("normal" in e and "gives the answer away" in e for e in rep.errors), rep.errors)
        self.assertTrue(any("hard" in e and "in the answer's order" in e for e in rep.errors), rep.errors)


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

    def test_start_shows_the_whole_fragment(self):
        """QA r1 Б-3: at the start every sign of the fragment is on the grid, none on a sign of the patent."""
        for prof in ("test", "release"):
            for lvl in z7.LEVELS:
                v = z7.values(_profile(prof), "PZ-ARCH-03", lvl)
                self.assertEqual(z7.arch03_start_unclear(v), [], f"{prof} {lvl}")
        v = dict(z7.values(_profile("test"), "PZ-ARCH-03", "normal"))
        v["start"] = {"rot": 180, "flip": False, "cell": [0, 6]}                       # r1: one cell frame in the corner
        self.assertTrue(any("off the grid" in e for e in z7.arch03_start_unclear(v)))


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


class Arch05(unittest.TestCase):
    """6.9 v0.3 «Дверь башни»: hard has one answer (the door — the only difference still on the late photo); the
    checks of 11.2 п. 11 catch broken values; the spots are the ones the photographs were drawn with."""

    def _levels(self, prof):
        vals = _profile(prof)
        return {lvl: z7.values(vals, "PZ-ARCH-05", lvl) for lvl in z7.LEVELS}

    def test_profiles_clean_and_one_answer(self):
        for prof in ("test", "release"):
            lv = self._levels(prof)
            self.assertEqual(z7.arch05_faults(lv), [], prof)
            self.assertEqual(z7.arch05_latest(lv["hard"]), ["door"], prof)

    def test_release_years_differ_from_test(self):
        t, r = self._levels("test")["hard"], self._levels("release")["hard"]
        self.assertNotEqual((t["photo_year"], t["photo_year_late"]), (r["photo_year"], r["photo_year_late"]))

    def test_spots_match_the_photographs(self):
        tp = z7.tower_photo_spots()
        spots = self._levels("test")["hard"]["spots"]
        self.assertEqual(list(spots), tp["ORDER"])
        for k, at in tp["SPOTS"].items():
            self.assertEqual([round(x, 3) for x in spots[k]["at"]], [round(x, 3) for x in at], k)

    def test_photographs_current(self):
        """The pictures in the tree are what tools/make_tower_photos.py draws now (crop, layers, the late print)."""
        import subprocess
        r = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "make_tower_photos.py"), "--check"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_bad_values_caught(self):
        lv = self._levels("test")
        bad = copy.deepcopy(lv)
        bad["hard"]["late_differences"] = ["door", "bench"]          # two things changed late — two answers
        self.assertTrue(any("late_differences" in f for f in z7.arch05_faults(bad)))
        bad = copy.deepcopy(lv)
        bad["hard"]["photo_year_late"] = bad["hard"]["photo_year"]
        self.assertTrue(any("photo_year" in f for f in z7.arch05_faults(bad)))
        bad = copy.deepcopy(lv)
        bad["hard"]["photo_year_late"] = 1931
        self.assertTrue(any("photo_year" in f for f in z7.arch05_faults(bad)))
        bad = copy.deepcopy(lv)
        bad["easy"]["differences"] = ["door", "terrace", "bench"]    # easy ⊄ normal
        self.assertTrue(any("easy ⊄ normal" in f for f in z7.arch05_faults(bad)))
        bad = copy.deepcopy(lv)
        bad["hard"]["spots"] = dict(bad["hard"]["spots"], bench={"at": [0.40, 0.72]})
        self.assertTrue(any("closer than two radii" in f for f in z7.arch05_faults(bad)))
        bad = copy.deepcopy(lv)                                        # QA z7 r1: the bench at the foot of the door
        bad["hard"]["spots"] = dict(bad["hard"]["spots"], bench={"at": [0.442, 0.790]})
        self.assertTrue(any("px apart" in f for f in z7.arch05_faults(bad)))
        bad = copy.deepcopy(lv)
        bad["normal"]["differences"] = ["terrace", "ivy", "bed", "shutters", "bench"]
        self.assertTrue(any("door" in f for f in z7.arch05_faults(bad)))


class IdaGearcards(unittest.TestCase):
    """QA z7 r1 Б-1: the hard gear cards are seen on Ida's desk (a layer by script) and the tap is on them."""

    def test_layer_current_and_tap_on_it(self):
        import subprocess
        tool = Path(__file__).resolve().parent / "make_ida_gearcards.py"
        r = subprocess.run([sys.executable, str(tool), "--check"], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        hs = yaml.safe_load((DATA / "world" / "hotspots.yaml").read_text(encoding="utf-8"))["hotspots"]
        desk = next(h for h in hs if h["id"] == "HS-IDA-DESK")
        gc = next(c for c in desk["action"]["children"] if c["id"] == "gearcards")
        lay = yaml.safe_load((DATA / "world" / "patch_layers.yaml").read_text(encoding="utf-8"))["patches"]["ida_gearcards"]
        x, y, w, h = next(e["rect"] for e in lay["shown_in"] if e.get("closeup") == "cu_ida_desk")
        self.assertTrue(x <= gc["x"] <= x + w and y <= gc["y"] <= y + h, (gc, (x, y, w, h)))
        src = tool.read_text(encoding="utf-8")
        self.assertIn(f"TAP = ({gc['x']:.3f}, {gc['y']:.3f}", src)
        when = yaml.safe_load((DATA / "world" / "patches.yaml").read_text(encoding="utf-8"))["patches"]["ida_gearcards"]["when"]
        self.assertIn("difficulty.hard", str(when))


class Snapshots(unittest.TestCase):
    """QA z7 paint r1 С-6: the zone-7 snapshots show what they are about."""

    def _d(self):
        nb = yaml.safe_load((DATA / "world" / "notebook.yaml").read_text(encoding="utf-8"))
        test = yaml.safe_load((DATA / "values" / "test.yaml").read_text(encoding="utf-8"))
        rel = yaml.safe_load((DATA / "values" / "release.yaml").read_text(encoding="utf-8"))
        st = yaml.safe_load((DATA / "ui" / "strings_zone7.yaml").read_text(encoding="utf-8"))
        st = st.get("strings", st)
        return {"snapshots": {s["id"]: s for s in nb["snapshots"]}, "values": {"test": test, "release": rel},
                "strings": st}

    def test_clean(self):
        rep = _Rep()
        z7.check_snaps(self._d(), rep)
        self.assertEqual(rep.errors, [])

    def test_wrong_pictures_caught(self):
        d = self._d()
        d["snapshots"]["SNAP-ARCH-PATENT"]["asset"] = "cu_arch_skylight"            # the window, not the patent
        d["snapshots"]["SNAP-ARCH-TOWER-LATE"]["asset"] = "cu_arch_photos"         # the box with blank cards
        del d["snapshots"]["SNAP-ARCH-TOWER-OLD"]["asset_by_level"]["hard"]
        del d["snapshots"]["SNAP-WORK-DRIVE"]["asset_by_level"]                    # hard: the whole drawing
        rep = _Rep()
        z7.check_snaps(d, rep)
        self.assertEqual(len(rep.errors), 4, rep.errors)

    def test_torn_drawing_current(self):
        import subprocess
        r = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "make_drive_snap.py"), "--check"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        # the close-up on hard: the same torn part as a patch layer (rect = make_drive_snap RECT), only on hard
        lay = yaml.safe_load((DATA / "world" / "patch_layers.yaml").read_text(encoding="utf-8"))["patches"]["work_drive_torn"]
        e = next(e for e in lay["shown_in"] if e.get("closeup") == "cu_work_drive")
        self.assertEqual(e["px"], [752, 136])
        self.assertEqual([round(v * k) for v, k in zip(e["rect"], (1600, 720, 1600, 720))], [432, 388, 752, 136])
        when = yaml.safe_load((DATA / "world" / "patches.yaml").read_text(encoding="utf-8"))["patches"]["work_drive_torn"]["when"]
        self.assertEqual(when, "difficulty.hard")


class FelixRegNo(unittest.TestCase):
    """Decision 71 п. 6: the stamp on the ARCH-04 folder invoice — one key PZ-SEC-02.all.felix_reg_no (= SEC-02, PASS-04)."""

    def _vals(self, prof):
        return yaml.safe_load((DATA / "values" / f"{prof}.yaml").read_text(encoding="utf-8"))

    def _errs(self, vals):
        rep = _Rep()
        z7.check_arch04({}, rep, "test", vals)
        return rep.errors

    def test_clean_and_different_profiles(self):
        t, r = self._vals("test"), self._vals("release")
        self.assertEqual(self._errs(t), [])
        self.assertEqual(self._errs(r), [])
        a, b = t["PZ-SEC-02"]["all"]["felix_reg_no"], r["PZ-SEC-02"]["all"]["felix_reg_no"]
        self.assertTrue(a and b and a != b)
        st = yaml.safe_load((DATA / "ui" / "strings_zone7.yaml").read_text(encoding="utf-8"))
        st = st.get("strings", st)
        for lang in ("ru", "en"):
            self.assertIn("{felix_reg_no}", st["doc.arch.invoice_stamp"][lang])

    def test_bad_numbers_caught(self):
        v = self._vals("test")
        del v["PZ-SEC-02"]
        self.assertEqual(len(self._errs(v)), 1)                                     # missing
        v = self._vals("test")
        v["PZ-SEC-02"]["all"]["felix_reg_no"] = "Р-17/27"                            # a Cyrillic letter in EN
        self.assertEqual(len(self._errs(v)), 1)
        v = self._vals("test")
        v["PZ-SEC-02"]["hard"] = {"felix_reg_no": "99/99"}                           # another number on hard
        self.assertEqual(len(self._errs(v)), 1)
        v = self._vals("test")
        v["PZ-SEC-02"]["normal"] = {"tarn_dots": [9, int(v["PZ-SEC-02"]["all"]["felix_reg_no"].split("/")[0])]}
        self.assertEqual(len(self._errs(v)), 1)                                     # the first part a calendar mark
        v = self._vals("test")
        v["PZ-ARCH-04"]["all"]["differ"] = ["sum", "signature", "stamp"]             # the stamp made a field
        v["PZ-ARCH-04"]["all"]["fields"] = v["PZ-ARCH-04"]["all"]["fields"] + ["stamp"]
        self.assertGreaterEqual(len(self._errs(v)), 3)                               # per level

    def test_answer_unchanged(self):
        for prof in ("test", "release"):
            v = self._vals(prof)["PZ-ARCH-04"]["all"]
            self.assertEqual(v["differ"], ["sum", "signature"])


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
