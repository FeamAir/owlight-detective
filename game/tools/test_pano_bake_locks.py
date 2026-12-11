#!/usr/bin/env python3
"""Unit tests of the anchor locks of tools/pano_bake.py (no Godot, a second).
An anchor with `locked: true` in pano_anchors.yaml was placed by an artist on a painted panorama: a re-render of the
blockout must keep its numbers (QA zone4-blockout-r1: a house render moved HS-STUDY-TERRACE).
Run by game/tools/run_tests.sh:  python3 game/tools/test_pano_bake_locks.py"""
from __future__ import annotations

import re
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pano_bake  # noqa: E402

WORLD = Path(__file__).resolve().parent.parent / "data" / "world"


def vp(**anchors) -> dict:
    return {"heading": 0.0, "anchors": {k: dict(v) for k, v in anchors.items()}}


class ApplyLocks(unittest.TestCase):
    def test_locked_anchor_keeps_numbers_and_flag(self):
        old = {"VP-A": vp(HS_X={"yaw": 142.4, "pitch": -5.0, "size_deg": 17.0, "locked": True})}
        new = {"VP-A": vp(HS_X={"yaw": 139.3, "pitch": -5.2, "size_deg": 14.9})}
        msgs = pano_bake.apply_locks(old, new)
        self.assertEqual(new["VP-A"]["anchors"]["HS_X"], {"yaw": 142.4, "pitch": -5.0, "size_deg": 17.0, "locked": True})
        self.assertTrue(any("HS_X locked" in m for m in msgs))

    def test_unlocked_anchor_follows_the_blockout(self):
        old = {"VP-A": vp(HS_X={"yaw": 10.0, "pitch": 0.0, "size_deg": 5.0})}
        new = {"VP-A": vp(HS_X={"yaw": 20.0, "pitch": 1.0, "size_deg": 6.0})}
        self.assertEqual(pano_bake.apply_locks(old, new), [])
        self.assertEqual(new["VP-A"]["anchors"]["HS_X"], {"yaw": 20.0, "pitch": 1.0, "size_deg": 6.0})

    def test_lock_is_per_anchor_and_per_viewpoint(self):
        old = {"VP-A": vp(HS_X={"yaw": 1.0, "pitch": 0.0, "size_deg": 5.0, "locked": True},
                          HS_Y={"yaw": 2.0, "pitch": 0.0, "size_deg": 5.0}),
               "VP-B": vp(HS_X={"yaw": 3.0, "pitch": 0.0, "size_deg": 5.0})}
        new = {"VP-A": vp(HS_X={"yaw": 9.0, "pitch": 9.0, "size_deg": 9.0}, HS_Y={"yaw": 9.0, "pitch": 9.0, "size_deg": 9.0}),
               "VP-B": vp(HS_X={"yaw": 9.0, "pitch": 9.0, "size_deg": 9.0})}
        pano_bake.apply_locks(old, new)
        self.assertEqual(new["VP-A"]["anchors"]["HS_X"]["yaw"], 1.0)
        self.assertEqual(new["VP-A"]["anchors"]["HS_Y"]["yaw"], 9.0)
        self.assertEqual(new["VP-B"]["anchors"]["HS_X"]["yaw"], 9.0)

    def test_locked_anchor_survives_when_the_blockout_drops_it(self):
        old = {"VP-A": vp(HS_X={"yaw": 1.0, "pitch": 2.0, "size_deg": 3.0, "locked": True})}
        new = {"VP-A": vp()}
        pano_bake.apply_locks(old, new)
        self.assertEqual(new["VP-A"]["anchors"]["HS_X"], {"yaw": 1.0, "pitch": 2.0, "size_deg": 3.0, "locked": True})

    def test_painted_viewpoint_notes_a_moved_unlocked_anchor(self):
        old = {"VP-P": vp(HS_X={"yaw": 10.0, "pitch": 0.0, "size_deg": 5.0}, HS_Y={"yaw": 50.0, "pitch": 0.0, "size_deg": 5.0})}
        new = {"VP-P": vp(HS_X={"yaw": 14.0, "pitch": 0.0, "size_deg": 5.0}, HS_Y={"yaw": 50.1, "pitch": 0.0, "size_deg": 5.0})}
        msgs = pano_bake.apply_locks(old, new, {"VP-P"})
        self.assertEqual(len(msgs), 1)
        self.assertIn("HS_X", msgs[0])
        self.assertEqual(new["VP-P"]["anchors"]["HS_X"]["yaw"], 14.0)   # a note only, the bake still moves it
        self.assertEqual(pano_bake.apply_locks(old, {"VP-P": vp(HS_X={"yaw": 14.0, "pitch": 0.0, "size_deg": 5.0})}), [])

    def test_yaw_wraps_around_360(self):
        old = {"VP-P": vp(HS_X={"yaw": 359.9, "pitch": 0.0, "size_deg": 5.0})}
        new = {"VP-P": vp(HS_X={"yaw": 0.1, "pitch": 0.0, "size_deg": 5.0})}
        self.assertEqual(pano_bake.apply_locks(old, new, {"VP-P"}), [])


class RealData(unittest.TestCase):
    """The locks in the repository: HS-STUDY-TERRACE on VP-STUDY-2 (artist's anchor, zone2-paint-log r10 p.5)."""

    def test_study_terrace_is_locked_and_matches_hotspots(self):
        pa = yaml.safe_load((WORLD / "pano_anchors.yaml").read_text(encoding="utf-8"))["viewpoints"]
        a = pa["VP-STUDY-2"]["anchors"]["HS-STUDY-TERRACE"]
        self.assertTrue(a.get("locked"))
        self.assertEqual((a["yaw"], a["pitch"], a["size_deg"]), (142.4, -5.0, 17.0))
        text = (WORLD / "hotspots.yaml").read_text(encoding="utf-8")
        m = re.search(r"- id: HS-STUDY-TERRACE\s*\n\s*vp: VP-STUDY-2\s*\n\s*pos: \{ yaw: ([-\d.]+), pitch: ([-\d.]+), size_deg: ([-\d.]+) \}", text)
        self.assertIsNotNone(m)
        self.assertEqual(tuple(float(x) for x in m.groups()), (142.4, -5.0, 17.0))

    def test_every_lock_carries_all_three_numbers(self):
        pa = yaml.safe_load((WORLD / "pano_anchors.yaml").read_text(encoding="utf-8"))["viewpoints"]
        for vid, e in pa.items():
            for aid, a in (e.get("anchors") or {}).items():
                if a.get("locked"):
                    for k in pano_bake.ANCHOR_KEYS:
                        self.assertIn(k, a, f"{vid} {aid}")


if __name__ == "__main__":
    unittest.main(verbosity=1)
