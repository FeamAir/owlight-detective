#!/usr/bin/env python3
"""Unit tests of the zone-4 solvers (tools/zone4_data.py, slice-04-spec 6.10 / 11.2) on the spec's own worked examples
and on synthetic data, plus the uniqueness of every answer in values/test.yaml and release.yaml.

    python3 game/tools/test_zone4_solvers.py
"""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone4_data as z4  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"


class SpecExamples(unittest.TestCase):
    def test_doc01_spec_6_10(self):
        # Н: 100 − (15 + 10 + 15 + 10) = 50; 50 − 30 = 20 → «на крепкий сон»
        v = {"received": 100, "vial_reading": 30, "drops_per_ml": 20,
             "entries": [{"drops": 15}, {"drops": 10}, {"drops": 15}, {"drops": 10}],
             "dose_table": {"child": 5, "calm": 10, "sleep_light": 15, "sleep_strong": 20, "pain": 30}}
        c = z4.doc01_count(v)
        self.assertEqual((c["expected"], c["shortfall"], c["rows"]), (50, 20, ["sleep_strong"]))
        # С: 0,5 мл × 20 = 10, the struck row is not counted; the typical mistakes lead to other rows
        hard = {"received": 100, "vial_reading": 30, "drops_per_ml": 20,
                "entries": [{"drops": 10}, {"ml": 0.5}, {"drops": 10}, {"drops": 15, "struck": True}, {"drops": 10},
                            {"drops": 10}],
                "dose_table": {"child": 5, "elderly": 10, "calm": 12, "sleep_light": 15, "sleep_strong": 20, "pain": 30}}
        self.assertEqual(z4.doc01_count(hard)["rows"], ["sleep_strong"])
        counted_struck = dict(hard, entries=[dict(e, struck=False) for e in hard["entries"]])
        self.assertEqual(z4.doc01_count(counted_struck)["rows"], ["child"])          # the trap → «ребёнку»

    def test_doc02_spec_6_4(self):
        base = {"recipe_sleep": {"ratio": [1, 3], "dose_g": 8}, "arms": [3, 1]}
        self.assertEqual(z4.doc02_splits(dict(base, weights=[1, 2, 4, 5, 7, 9])), [((2,), (1, 5))])
        self.assertEqual(z4.doc02_splits(dict(base, weights=[1, 2, 3, 4, 5, 7, 9])), [((2,), (1, 5))])
        self.assertEqual(z4.doc02_splits(dict(base, weights=[2, 4, 6])), [((2,), (6,))])
        self.assertEqual(z4.doc02_space(dict(base, weights=[1, 2, 4, 5, 7, 9])), 729)
        # two ways → not unique (the check must catch it)
        self.assertEqual(len(z4.doc02_splits(dict(base, weights=[1, 1, 2, 6]))), 2)

    def test_gal02(self):
        self.assertEqual(z4.gal02_matches({"cuckoo_weight": 500, "doctor_set": [20, 50, 100, 200, 500, 1000]}), [500])
        self.assertEqual(z4.gal02_matches({"cuckoo_weight": 500, "doctor_set": [500, 500]}), [500, 500])

    def test_cons03_spec_6_10(self):
        nrm = {"today": 15, "rules": {1: {"kind": "even"}, 2: {"kind": "odd"}, 3: {"kind": "days", "days": [1, 15]},
                                      4: {"kind": "days", "days": [10, 20, 30]}, 5: {"kind": "multiple", "k": 5},
                                      6: {"kind": "days", "days": [1]}, 7: {"kind": "odd"}, 8: {"kind": "even"},
                                      9: {"kind": "multiple", "k": 3}}}
        self.assertEqual(z4.cons03_due(nrm), [2, 3, 5, 7, 9])
        self.assertEqual(z4.cons03_answer(nrm), ["A", "B", "C", "2", "3", "5", "7", "9"])
        hard = dict(nrm, rules={**nrm["rules"], 4: {"kind": "every_other"}, 9: {"kind": "every_k", "k": 3}},
                    last_ticks={4: 13, 9: 14})
        self.assertEqual(z4.cons03_due(hard), [2, 3, 4, 5, 7])
        t = z4.cons03_ticks(hard)
        self.assertEqual(t[4][-3:], [9, 11, 13])                    # «4: …9, 11, 13»
        self.assertEqual(t[9][-3:], [8, 11, 14])                    # «9: …8, 11, 14»
        self.assertEqual(len(z4.cons03_solutions(hard)), 1)
        # a plant due today on a branch without the branch valve → never watered; an extra valve → a leak
        self.assertNotIn(("2", "3", "4", "5", "7", "8", "A", "B", "C"), z4.cons03_solutions(hard))

    def test_maze_tiny(self):
        # G —owl→ F1 —key→ C; G —key→ F2 —owl→ C (wrong order) → one reading
        g = {"nodes": {"G": [0, 1], "F1": [0, 0], "F2": [1, 1], "C": [1, 0]},
             "edges": [{"a": "G", "b": "F1", "sa": "owl", "sb": "star"}, {"a": "F1", "b": "C", "sa": "key"},
                       {"a": "G", "b": "F2", "sa": "key", "sb": "moon"}, {"a": "F2", "b": "C", "sa": "owl"},
                       {"a": "F1", "b": "F2", "sa": "gear", "sb": "pendulum"}]}
        v = {"graph": g, "sequence": ["owl", "key"]}
        self.assertEqual(z4.maze01_routes(v), [["G", "F1", "C"]])
        self.assertEqual(z4.maze01_simple_paths(v), 4)
        # hard: an inverted «key» at F1 is a dead end
        g2 = {"nodes": g["nodes"], "edges": [dict(e) for e in g["edges"]]}
        g2["edges"][1]["ia"] = True
        self.assertEqual(z4.maze01_routes({"graph": g2, "sequence": ["owl", "key"]}), [])

    def test_cons02_edges(self):
        self.assertTrue(z4.cons02_edges_unique({"edges": {"a": {"h": [[1, -2, 0, 2]], "v": []}, "b": {"h": [], "v": []}}}))
        # a symmetric edge fits either way round
        self.assertFalse(z4.cons02_edges_unique({"edges": {"a": {"h": [[1, 0, 0, 1]], "v": []}, "b": {}}}))
        # the same edge twice (or its mirror) — two pieces would fit one place
        self.assertFalse(z4.cons02_edges_unique({"edges": {"a": {"h": [[1, -2, 0, 2]], "v": [[2, 0, -2, 1]]}, "b": {}}}))


    def test_maze_plan_faults(self):
        # v0.4: a fork with one way on is a dead end seen on the plan; a fork off every route — too
        g = {"nodes": {"G": [0, 1], "F1": [0, 0], "F2": [1, 1], "C": [1, 0]},
             "edges": [{"a": "G", "b": "F1"}, {"a": "F1", "b": "C"}, {"a": "G", "b": "F2"}, {"a": "F2", "b": "C"},
                       {"a": "F1", "b": "F2"}]}
        self.assertEqual(z4.maze01_plan_faults(g), [])
        g2 = {"nodes": {**g["nodes"], "F3": [2, 1]},
              "edges": g["edges"] + [{"a": "F2", "b": "F3"}]}
        self.assertTrue(any("F3" in f for f in z4.maze01_plan_faults(g2)))

    def test_cons03_easy_v04(self):
        # v0.4 Л: only «even / odd» rules, the whole 12-valve scheme, today 15 → the odd plants
        v = {"today": 15, "rules": {i: {"kind": "odd" if i in (2, 5) else "even"} for i in range(1, 10)}}
        self.assertEqual(len(z4.cons03_valves(v)), 12)
        self.assertEqual(z4.cons03_due(v), [2, 5])
        self.assertEqual(z4.cons03_solutions(v), [("2", "5", "A", "B")])

    def test_case02_conditional_blank(self):
        v = {"chips": {"said": {"played_alone": {"from": "line.X"}, "uncle_early": {"from": "line.X"}},
                       "time": {"00:30": "always", "23:10": "always"}},
             "blanks": {"p1": {"jul_said": {"type": "said", "answer": ["played_alone"], "when": "line.X"},
                               "jul_time": {"type": "time", "answer": ["00:30"]}},
                        "p2": {"gone": {"type": "time", "answer": ["00:30"]}},
                        "verdict": {"type": "time", "answer": ["23:10"]}},
             "report": {"paragraphs": ["p1", "p2"]}}
        self.assertEqual(len(z4.case02_pool(v, "easy", True)), 4)
        self.assertEqual(len(z4.case02_pool(v, "easy", False)), 2)
        self.assertEqual([b[1] for b in z4.case02_blanks(v, "easy", False)], ["jul_time", "gone", "verdict"])
        self.assertEqual(z4.case02_run(v, "easy", True), [])            # time chips stand twice
        self.assertEqual(z4.case02_run(v, "easy", False), [])


class ValuesUnique(unittest.TestCase):
    def _vals(self):
        import yaml
        for prof in ("test", "release"):
            yield prof, yaml.safe_load((DATA / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {}

    def test_every_answer_is_the_only_one(self):
        for prof, vals in self._vals():
            for lvl in z4.LEVELS:
                with self.subTest(prof=prof, lvl=lvl):
                    d1 = z4.values(vals, "PZ-DOC-01", lvl)
                    c = z4.doc01_count(d1)
                    self.assertEqual(c["rows"], ["sleep_strong"])
                    self.assertEqual(c["shortfall"], d1["answer"]["shortfall"])
                    d2 = z4.values(vals, "PZ-DOC-02", lvl)
                    self.assertEqual(z4.doc02_splits(d2), [(tuple(d2["answer"]["left"]), tuple(sorted(d2["answer"]["right"])))])
                    self.assertEqual(d2["expected"] - d2["vial_reading"], c["shortfall"])      # one vial, one clue 3
                    self.assertEqual(len(z4.gal02_matches(z4.values(vals, "PZ-GAL-02", lvl))), 1)
                    c3 = z4.values(vals, "PZ-CONS-03", lvl)
                    self.assertEqual(z4.cons03_solutions(c3), [tuple(sorted(c3["answer"]))])
                    m = z4.values(vals, "PZ-MAZE-01", lvl)
                    self.assertEqual(z4.maze01_routes(m), [m["answer"]])
                    if lvl != "easy":
                        self.assertGreaterEqual(z4.maze01_simple_paths(m), 300 if lvl == "normal" else 1000)
                        self.assertGreaterEqual(z4.doc02_space(d2), 300)
                    self.assertTrue(z4.cons02_edges_unique(z4.values(vals, "PZ-CONS-02", lvl)))
                    self.assertEqual(z4.maze01_plan_faults(m["graph"]), [])
                    if lvl == "easy":
                        self.assertTrue(6 <= z4.maze01_simple_paths(m) <= 12)
                        self.assertTrue(all(r.get("kind") in ("even", "odd") for r in c3["rules"].values()))
                        self.assertEqual(len(z4.cons03_valves(c3)), 12)
                    v2 = z4.values(vals, "PZ-CASE-02", lvl)
                    for heard in (True, False):
                        self.assertEqual(z4.case02_run(v2, lvl, heard), [])
                    self.assertEqual(len(z4.case02_pool(v2, lvl, True)), z4.CASE02_POOL[lvl])
                    self.assertEqual(len(z4.case02_pool(v2, lvl, False)), z4.CASE02_POOL_NOT_HEARD[lvl])
                    self.assertEqual(len(z4.case02_blanks(v2, lvl, True)), z4.CASE02_BLANKS[lvl])
                    self.assertEqual(len(z4.case02_blanks(v2, lvl, False)), z4.CASE02_BLANKS[lvl] - 1)

    def test_release_differs(self):
        vals = dict(self._vals())
        t, r = vals["test"], vals["release"]
        for lvl in z4.LEVELS:
            for pz in ("PZ-DOC-01", "PZ-DOC-02", "PZ-CONS-03", "PZ-MAZE-01", "PZ-CONS-02"):
                self.assertNotEqual(z4.values(t, pz, lvl), z4.values(r, pz, lvl), f"{pz}.{lvl}")
            self.assertEqual(z4.values(t, "PZ-GAL-02", lvl)["cuckoo_weight"], z4.values(r, "PZ-GAL-02", lvl)["cuckoo_weight"])
            self.assertNotEqual(z4.values(t, "PZ-GAL-02", lvl)["doctor_set"], z4.values(r, "PZ-GAL-02", lvl)["doctor_set"])


class Checks(unittest.TestCase):
    """QA zone 4 r1 К1: the start clues of the zone 4 graph and the legend rows are checked by data_build."""

    class Rep:
        def __init__(self):
            self.errors = []

        def err(self, m):
            self.errors.append(m)

        def warn(self, m):
            pass

    def test_start_clues_must_be_sure(self):
        sure = {"PZ-LIV-02": {"zone": 2, "mandatory": True, "requires": {"clues": ["CL-SIGNS-1"]}},
                "PZ-GAL-01": {"zone": 3, "mandatory": True, "unlocks": ["CL-SIGNS-2"]}}
        r = self.Rep()
        z4.check_start_clues4({"nodes": sure}, r)
        self.assertEqual(r.errors, [])
        r = self.Rep()
        z4.check_start_clues4({"nodes": {"PZ-GAL-01": dict(sure["PZ-GAL-01"], mandatory="any_of:F-X")}}, r)
        self.assertEqual(len(r.errors), 2)          # CL-SIGNS-1 nowhere, CL-SIGNS-2 only from a branch

    def test_legend_rows(self):
        import yaml
        vals = yaml.safe_load((DATA / "values" / "test.yaml").read_text(encoding="utf-8"))
        for lvl, rows, bad in (("easy", ["key"], True), ("easy", ["owl", "key", "gear"], False),
                               ("normal", ["owl"], True), ("normal", [], False)):
            v = {k: (dict(x) if isinstance(x, dict) else x) for k, x in vals["PZ-MAZE-01"].items()}
            v[lvl] = dict(v[lvl], legend_rows=rows)
            r = self.Rep()
            z4.check_maze01({}, r, "test", dict(vals, **{"PZ-MAZE-01": v}))
            self.assertEqual(any("legend_rows" in e for e in r.errors), bad, (lvl, rows, r.errors))


if __name__ == "__main__":
    unittest.main(verbosity=1)
