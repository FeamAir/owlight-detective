#!/usr/bin/env python3
"""data_build.py, QA full-run r1 follow-ups: a placement's own figure in the people-sprite check (NpcLogic.figure_of),
`slice.reactions_until` must be one known flag (Н-8), and the LIV-03 render check skips the «logical» differences that
look the same by design (values PZ-LIV-03.all.pixels_same, Н-6).
Run by game/tools/run_tests.sh:  python3 game/tools/test_data_build_r1.py"""
from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import data_build as db  # noqa: E402
import zone2_data  # noqa: E402


class R1FollowUpsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        rep = db.Report()
        cls.d = db.load_all(rep)
        for z in range(2, 14):
            getattr(db, f"zone{z}_data").extend_load(cls.d, rep, db.DATA_DIR)
        cls.d["map"] = db.check_pano_anchors(cls.d, db.Report())

    def _people_errors(self, d) -> list:
        rep = db.Report()
        db.check_npcs(d, rep)
        return rep.errors

    def test_real_data_passes(self):
        self.assertEqual([e for e in self._people_errors(self.d) if "sprite of" in e], [])

    def test_placement_figure_is_used(self):
        # a placement whose missing sprite is an error (not a zone whose figures still wait for the render)
        sprites = self.d.get("people_sprites") or []
        cands = []
        for nid, n in self.d["npcs"]["npcs"].items():
            for i, pl in enumerate(n.get("placements", []) or []):
                fig = pl.get("figure", n.get("figure"))
                if not pl.get("gone") and any(sp.get("anchor") == pl.get("anchor") and sp.get("figure") == fig
                                              for sp in sprites):
                    cands.append((nid, i, fig))
        hit = None
        for nid, i, fig in cands:
            d = copy.deepcopy(self.d)
            pl = d["npcs"]["npcs"][nid]["placements"][i]
            pl["figure"] = "fig_nobody"
            pw = f"npcs.yaml npc {nid} placement {pl.get('id')}"
            if any(e.startswith(pw) and "no sprite of fig_nobody" in e for e in self._people_errors(d)):
                hit = (nid, i, fig, pw)
                break
        self.assertIsNotNone(hit, "the placement's own figure is checked against the sprites")
        nid, i, fig, pw = hit
        d = copy.deepcopy(self.d)                   # the npc wears another figure, the placement its own: no error
        d["npcs"]["npcs"][nid]["figure"] = "fig_nobody"
        d["npcs"]["npcs"][nid]["placements"][i]["figure"] = fig
        self.assertFalse(any(e.startswith(pw) for e in self._people_errors(d)))

    def test_reactions_until(self):
        rep = db.Report()
        db.check_reactions_until(self.d, rep)
        self.assertEqual(rep.errors, [])
        self.assertTrue(self.d["slice2"].get("reactions_until"), "slice_02 has it")
        for bad, part in (("ev.EV-NO-SUCH", "unknown event"), ("seen.HS-HALL-CLOCK", "the end of a zone is"),
                          (["ev.EV-ZONE2-END"], "must be one flag"), ("EV-ZONE2-END", "malformed flag")):
            d = copy.deepcopy(self.d)
            d["slice2"]["reactions_until"] = bad
            rep = db.Report()
            db.check_reactions_until(d, rep)
            self.assertTrue(any(part in e for e in rep.errors), (bad, rep.errors))

    def test_liv03_pixels_same(self):
        rep = db.Report()
        zone2_data.liv03_rects_and_check(self.d, rep)
        fails = self.d.get("liv03_render_check") or []
        if not self.d.get("liv03_rects"):
            self.skipTest("LIV-03 renders or numpy/PIL missing")   # pragma: no cover
        for df in ("two_mugs_one_man", "two_aprons_one_man"):
            self.assertFalse(any(df in f for f in fails), fails)
        self.assertEqual(rep.errors, [])
        d = copy.deepcopy(self.d)                   # only a logical difference may be marked the same
        d["values"]["test"]["PZ-LIV-03"]["all"]["pixels_same"] = ["two_mugs_one_man", "wall_clock"]
        rep = db.Report()
        zone2_data.liv03_rects_and_check(d, rep)
        self.assertTrue(any("pixels_same ['wall_clock']" in e for e in rep.errors), rep.errors)


if __name__ == "__main__":
    unittest.main()
