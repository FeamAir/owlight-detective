#!/usr/bin/env python3
"""Unit tests of the zone-5 solvers (tools/zone5_data.py, slice-05-spec v0.3 6.x / 6.12a / 11.2) on the spec's worked examples
and synthetic data, plus the uniqueness / derivability of every answer in values/test.yaml and release.yaml.

    python3 game/tools/test_zone5_solvers.py
"""
from __future__ import annotations

import itertools
import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone5_data as z5  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
SIGNS = z5._load_signs(DATA)


def _slice5() -> dict:
    return (yaml.safe_load((DATA / "slices" / "slice_05.yaml").read_text(encoding="utf-8")) or {})["slice"]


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


class SpecExamples(unittest.TestCase):
    def test_work03_spec_6_3(self):
        # Н: 5 · повтор · 2 · 6 · 3 · конец → 5 5 2 6 3 → Перо, Перо, Ключ, Маятник, Шестерня
        self.assertEqual(z5.work03_decode([5, 11, 2, 6, 3, 12]), ([5, 5, 2, 6, 3], []))
        self.assertEqual(z5.work03_signs({"strip": [5, 11, 2, 6, 3, 12]}, SIGNS),
                         ["feather", "feather", "key", "pendulum", "gear"])
        # С: 4 · 7 · повтор · 1 · 3 · повтор → Луна, Звезда, Звезда, Сова, Шестерня, Шестерня
        self.assertEqual(z5.work03_signs({"strip": [4, 7, 11, 1, 3, 11, 12]}, SIGNS),
                         ["moon", "star", "star", "owl", "gear", "gear"])

    def test_work03_faults(self):
        for strip, why in (([11, 2, 12], "повтор"), ([2, 8, 12], "8"), ([2, 10, 12], "10"), ([2, 3], "end"),
                           ([2, 12, 3, 12], "not last"), ([9, 12], "9")):
            self.assertTrue(z5.work03_decode(strip)[1], f"{strip}: {why}")

    def test_chap02_cells_and_order(self):
        v = {"mirror_grid": [4, 3], "line": ["s2", "s1"], "glint": {"s1": "moon", "s2": "owl"}, "stars_from": "P"}
        # the grid lies over the sky x 0.05…0.95, y 0.04…0.48 (6.8a п. 4): 4 × 3 cells of 0.225 × 0.147
        vals = {"P": {"all": {"star_pos": {"s1": [0.35, 0.25], "s2": [0.1, 0.1]}, "eye": [0.61, 0.31]}}}
        self.assertEqual(z5.chap02_cells(vals, v, "easy"), {"eye": (2, 1), "s1": (1, 1), "s2": (0, 0)})
        self.assertEqual(z5.chap02_slab_order(v), ["owl", "moon"])

    def test_chap04_space(self):
        self.assertEqual(z5.chap04_space({"figures": 6, "mark_options": "all16"}, SIGNS), 480)
        self.assertEqual(z5.chap04_space({"figures": 8, "mark_options": "all16"}, SIGNS), 896)
        self.assertEqual(z5.chap04_space({"figures": 4, "mark_options": ["a", "b", "c", "d"]}, SIGNS), 48)


    def test_maze02_spec_6_5(self):
        start = {"N": 4, "E": 6, "S": 0, "W": 2}
        chain = [["N", "E"], ["E", "S"], ["S", "W"]]
        # Н: Луна, Перо, Ключ, Звезда → цель С 3, В 4, Ю 1, З 6; С −1 → В −1 → Ю +2 → З +2 (one neighbour pulled)
        v = {"start": start, "links": chain, "pedestals": ["moon", "feather", "key", "star"]}
        self.assertEqual(z5.maze02_targets(v, SIGNS), {"N": 3, "E": 4, "S": 1, "W": 6})
        self.assertEqual(z5.maze02_solve(v, SIGNS), [{"N": 7, "E": 7, "S": 2, "W": 2}])
        # Л: no links — С −1, В −2, Ю +1, З +4
        self.assertEqual(z5.maze02_solve(dict(v, links=[]), SIGNS), [{"N": 7, "E": 6, "S": 1, "W": 4}])
        # С: Маятник, Сова, Шестерня, Звезда → С +1 → В +1 → Ю +1 → З +3
        v = {"start": start, "links": chain, "pedestals": ["pendulum", "owl", "gear", "star"]}
        self.assertEqual(z5.maze02_solve(v, SIGNS), [{"N": 1, "E": 1, "S": 1, "W": 3}])
        # a closed ring (W → N) breaks uniqueness: the check must see it
        v2 = dict(v, links=chain + [["W", "N"]])
        self.assertNotEqual(len(z5.maze02_solve(v2, SIGNS)), 1)

    def test_maze03_spec_6_12a(self):
        rings_n = {"inner": ["key", "star", "owl", "wave", "pendulum", "gear", "feather", "moon"],
                   "middle": ["gear", "moon", "wave", "feather", "owl", "star", "key", "pendulum"]}
        all8 = ["owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave"]
        # Н: 8 plugs, one placement; the Wave is left for NW
        v = {"plugs_to_place": all8, "shadow": "NW", "rings": rings_n}
        pl = z5.maze03_placements(v, SIGNS)
        self.assertEqual(len(pl), 1)
        self.assertEqual(pl[0][7], "wave")
        self.assertEqual(z5.maze03_code(v, pl[0]), ["moon", "pendulum", "wave"])
        self.assertEqual(z5.maze03_wave_by_exclusion(SIGNS), [7])
        # Л: four seated (key, moon, pendulum, wave — values plugs_seated, v0.4), four to place
        pl = z5.maze03_placements({"plugs_to_place": ["owl", "gear", "feather", "star"],
                                   "plugs_seated": ["key", "moon", "pendulum", "wave"]}, SIGNS)
        self.assertEqual(len(pl), 1)
        self.assertEqual(sorted(pl[0].values()), sorted(all8))
        # С: the two masters' marks have no side — never placed
        pl = z5.maze03_placements({"plugs_to_place": all8, "decoys": ["owl_circle", "pendulum_square"]}, SIGNS)
        self.assertEqual(len(pl), 1)
        self.assertNotIn("owl_circle", pl[0].values())
        # v0.4: nothing is seated unless listed — four plugs alone never fill the eight holes
        self.assertEqual(z5.maze03_placements({"plugs_to_place": ["owl", "gear", "feather", "star"]}, SIGNS), [])

    def test_maze03_checks_catch_bad_values(self):
        vals = _profile("test")
        d = {"slice5": _slice5()}
        bad = dict(vals)
        m = {k: dict(x) if isinstance(x, dict) else x for k, x in vals["PZ-MAZE-03"].items()}
        m["normal"] = dict(m["normal"], answer=["moon", "moon", "wave"])
        bad["PZ-MAZE-03"] = m
        rep = _Rep()
        z5.check_maze03(d, rep, "test", bad, SIGNS)
        self.assertTrue(any("under the shadow" in e for e in rep.errors), rep.errors)
        rep = _Rep()
        z5.check_maze03({"slice5": dict(d["slice5"], dial_shadow={"axis_deg": 290, "width_deg": 14})}, rep, "test",
                        vals, SIGNS)
        self.assertTrue(any("axis_deg" in e for e in rep.errors), rep.errors)
        rep = _Rep()
        z5.check_maze03({"slice5": dict(d["slice5"], dial_shadow={"axis_deg": 315, "width_deg": 30})}, rep, "test",
                        vals, SIGNS)
        self.assertTrue(any("width_deg" in e for e in rep.errors), rep.errors)

    def test_chap01_and_chap03_follow_their_sources(self):
        vals = _profile("test")
        self.assertEqual(z5.chap01_code(vals, "hard"), vals["PZ-MAZE-03"]["hard"]["answer"])
        bad = dict(vals)
        bad["PZ-CHAP-03"] = dict(vals["PZ-CHAP-03"], normal={"answer": ["owl", "key"], "check": "end"})
        rep = _Rep()
        z5.check_chap03({}, rep, "test", bad, SIGNS)
        self.assertTrue(any("glints along the line" in e for e in rep.errors))
        bad["PZ-MAZE-02"] = dict(vals["PZ-MAZE-02"], hard=dict(vals["PZ-MAZE-02"]["hard"],
                                                               pedestals=["wave", "owl", "gear", "star"]))
        rep = _Rep()
        z5.check_maze02({}, rep, "test", bad, SIGNS, vals)
        self.assertTrue(any("Wave" in e for e in rep.errors))

    def test_code_clash_v04(self):
        # 11.2 п. 11 v0.4: equal codes, a common run of three, a 3-sign code inside a longer sequence
        self.assertEqual(z5.code_clash(["a", "b", "c"], ["a", "b", "c"]), "equal")
        self.assertTrue(z5.code_clash(["key", "moon", "owl", "gear"], ["key", "moon", "owl", "wave"]))
        self.assertTrue(z5.code_clash(["moon", "owl", "wave"], ["key", "moon", "owl", "wave"]))
        self.assertEqual(z5.code_clash(["key", "moon", "gear", "owl"], ["key", "moon", "owl", "wave"]), "")

    def test_seated_and_start_checks(self):
        vals = _profile("test")
        bad = dict(vals)
        m = {k: dict(x) if isinstance(x, dict) else x for k, x in vals["PZ-MAZE-03"].items()}
        m["easy"] = dict(m["easy"], plugs_seated=["key", "moon", "pendulum", "owl"])     # owl twice, wave nowhere
        bad["PZ-MAZE-03"] = m
        rep = _Rep()
        z5.check_maze03({"slice5": _slice5()}, rep, "test", bad, SIGNS)
        self.assertTrue(any("no overlap" in e for e in rep.errors), rep.errors)
        bad = dict(vals)
        bad["PZ-CHAP-01"] = dict(vals["PZ-CHAP-01"], hard={"check": "end", "start": ["pendulum", "owl", "gear"]})
        rep = _Rep()
        z5.check_chap01({}, rep, "test", bad, SIGNS)
        self.assertTrue(any("starts on its answer" in e for e in rep.errors), rep.errors)

    def test_painting_stars_and_line(self):
        sky = {"s1": [0.72, 0.07], "s2": [0.20, 0.10]}
        self.assertTrue(any("moon" in f for f in z5.painting_star_faults(sky)))
        self.assertTrue(any("sky" in f for f in z5.painting_star_faults({"s1": [0.5, 0.7]})))
        self.assertTrue(any("closer" in f for f in z5.painting_star_faults({"s1": [0.8, 0.1], "s2": [0.82, 0.12]})))
        eye = [0.61, 0.31]
        stars = {"a": [0.9, 0.1], "b": [0.9, 0.4], "c": [0.4, 0.1], "d": [0.75, 0.25]}
        self.assertTrue(any("cross" in f for f in z5.chap02_line_faults(stars, eye, ["a", "b", "c"])))
        self.assertTrue(any("from d" in f for f in z5.chap02_line_faults(stars, eye, ["a"])))
        self.assertEqual(z5.chap02_line_faults(stars, eye, ["d", "a"]), [])

    def test_rings_hidden_texts(self):
        names = {("moon", "ru"): "Луна", ("pendulum", "ru"): "Маятник", ("wave", "ru"): "Волна",
                 ("moon", "en"): "Moon", ("pendulum", "en"): "Pendulum", ("wave", "en"): "Wave"}
        code = ["moon", "pendulum", "wave"]
        self.assertTrue(z5.hidden_ring_hits("Луну, маятник и волну — на кольца.", "ru", code, names))
        self.assertTrue(z5.hidden_ring_hits("На северо-западе под тенью — Луна.", "ru", code, names))
        self.assertTrue(z5.hidden_ring_hits("Moon in the north-west sector.", "en", code, names))
        self.assertEqual(z5.hidden_ring_hits("Где сова смотрит на север — там полдень.", "ru", code, names), "")
        self.assertEqual(z5.hidden_ring_hits("Три знака с часов.", "ru", code, names), "")

    def test_item_gate_only_two(self):
        vals = _profile("test")
        bad = dict(vals)
        bad["PZ-CHAP-01"] = dict(vals["PZ-CHAP-01"], all=dict(vals["PZ-CHAP-01"]["all"], item_gate=True))
        rep = _Rep()
        z5.check_item_gates({}, rep, "test", bad)
        self.assertTrue(any("PZ-CHAP-01" in e for e in rep.errors))


class ForbiddenWords(unittest.TestCase):
    """texts 13: the list catches the surname, the initials and kinship next to Ida — field by field; it lets through
    Oscar Veld alone, «Иду» the verb without kinship, Veronica's «В.» (13.3)."""
    FW = (yaml.safe_load((DATA / "world" / "forbidden_words.yaml").read_text(encoding="utf-8")) or {})["forbidden"]

    def hits(self, text, lang="ru", ident="X"):
        return z5.forbidden_hits(self.FW, ident, lang, text)

    def test_caught(self):
        for t in ("Это Ида Вельд.", "Письмо Иде Вельд", "барышня Вельд", "Ида В. из каталога", "И. В. — подпись",
                  "его внучка", "Ида Оскаровна", "Ида — внук?", "У Иды был дед-часовщик", "каталог Вельда"):
            self.assertTrue(self.hits(t), t)
        for t in ("Ida Veld", "Miss Veld", "Ida V.", "signed I. V.", "his granddaughter", "Ida's grandfather",
                  "Veld's catalogue"):
            self.assertTrue(self.hits(t, "en"), t)

    def test_let_through(self):
        for t in ("Оскар Вельд, мастер.", "Иду. День вышел длиннее.", "В. — Вероника", "А. Т.", "С. К.",
                  "Тот же знак — на печатке из ниши. И на той броши у часовни?"):
            self.assertEqual(self.hits(t), [], t)
        for t in ("Oscar Veld, master.", "Ida's brooch — the same sign as on the seal?", "A. T."):
            self.assertEqual(self.hits(t, "en"), [], t)

    def test_field_by_field_and_allow(self):
        # «Иды» in .thought and «Вельд» in .seen are two fields — no hit (13.4)
        self.assertEqual(self.hits("И на броши Иды?") + self.hits("На лацкане у Вельда — маятник."), [])
        fw = dict(self.FW, allow=["DLG-IDA-CONFESS"])
        self.assertEqual(z5.forbidden_hits(fw, "DLG-IDA-CONFESS", "ru", "Я — Ида Вельд."), [])

    def test_check_reports_a_line(self):
        rep = _Rep()
        z5.check_forbidden({"forbidden_words": self.FW, "lines": {"DLG-X": {"text_ru": "Ида Вельд", "text_en": "-"}},
                            "strings": {"k": {"ru": "-", "en": "Ida's grandpa"}}}, rep)
        self.assertEqual(len(rep.errors), 2, rep.errors)


class ValuesUnique(unittest.TestCase):
    """Both profiles, every level: the answers are unique and follow from what the world shows."""

    def test_work03_strip_reads_one_code(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in z5.LEVELS:
                v = z5.values(vals, "PZ-WORK-03", lvl)
                nums, faults = z5.work03_decode(v["strip"])
                self.assertEqual(faults, [], f"{prof} {lvl}")
                self.assertEqual(z5.work03_signs(v, SIGNS), v["answer"], f"{prof} {lvl}")
                self.assertEqual(len(nums), v["wheels"])
                # unique: the wheels' 8^n states hold exactly one that equals the decoded strip
                self.assertEqual(sum(1 for c in itertools.product([s["id"] for s in SIGNS], repeat=v["wheels"])
                                     if list(c) == v["answer"]), 1)

    def test_chap02_one_cell_per_target_and_slab_order(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in z5.LEVELS:
                v = z5.values(vals, "PZ-CHAP-02", lvl)
                cells = z5.chap02_cells(vals, v, lvl)
                self.assertEqual(len(cells), 8, f"{prof} {lvl}: eye + 7 stars")
                self.assertEqual(len(set(cells.values())), 8, f"{prof} {lvl}: every target its own mirror position")
                order = z5.chap02_slab_order(v)
                self.assertEqual(len(set(order)), len(order), f"{prof} {lvl}: the slabs of the line all differ")

    def test_maze_and_chapel_unique(self):
        for prof in ("test", "release"):
            vals = _profile(prof)
            for lvl in z5.LEVELS:
                m2 = z5.values(vals, "PZ-MAZE-02", lvl)
                self.assertEqual(len(z5.maze02_solve(m2, SIGNS)), 1, f"{prof} {lvl} MAZE-02")
                m3 = z5.values(vals, "PZ-MAZE-03", lvl)
                pl = z5.maze03_placements(m3, SIGNS)
                self.assertEqual(len(pl), 1, f"{prof} {lvl} MAZE-03 placements")
                code = z5.maze03_code(m3, pl[0])
                self.assertEqual(code, m3["answer"], f"{prof} {lvl}")
                self.assertEqual(z5.chap01_code(vals, lvl), code, f"{prof} {lvl} CHAP-01")
                c2 = z5.values(vals, "PZ-CHAP-02", lvl)
                self.assertEqual(z5.values(vals, "PZ-CHAP-03", lvl)["answer"], z5.chap02_slab_order(c2))

    def test_data_build_checks_pass(self):
        d = {"slice5": _slice5(), "forbidden_words": ForbiddenWords.FW,
             "strings": {k: {"ru": "x", "en": "x"} for k in ("doc.maze.guards", "doc.chap.altar")}, "values": {"test": _profile("test"), "release": yaml.safe_load(
            (DATA / "values" / "release.yaml").read_text(encoding="utf-8"))}, "signs": {s["id"]: s for s in SIGNS}}
        rep = _Rep()
        z5.check(d, rep)
        self.assertEqual(rep.errors, [])

    def test_checks_catch_bad_values(self):
        vals = _profile("test")
        bad = dict(vals)
        bad["PZ-WORK-03"] = {"easy": {"strip": [11, 3, 12], "wheels": 2, "answer": ["gear", "gear"],
                                      "dial_face": "numerals_all"}}
        rep = _Rep()
        z5.check_work03({}, rep, "test", bad, SIGNS)
        self.assertTrue(any("повтор" in e for e in rep.errors))
        bad["PZ-CHAP-02"] = {"all": dict(vals["PZ-CHAP-02"]["all"], glint={"s1": "owl", "s2": "owl"})}
        rep = _Rep()
        z5.check_chap02({"values": {"test": vals}}, rep, "test", bad, SIGNS)
        self.assertTrue(any("glint" in e for e in rep.errors))


if __name__ == "__main__":
    unittest.main(verbosity=1)
