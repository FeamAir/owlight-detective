#!/usr/bin/env python3
"""Unit tests of tools/render_guard.py — the render scripts never overwrite painted art, and «stale» is by the hash
of each job's own sources (QA: build_apk.sh re-rendered the blockout over painted close-ups, layers, sprites).
Run by game/tools/run_tests.sh:  python3 game/tools/test_render_guard.py"""
from __future__ import annotations

import re
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import render_guard as rg  # noqa: E402

GAME = Path(__file__).resolve().parent.parent
TOOLS = GAME / "tools"


class Protect(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name) / "game"
        for rel, data in {"assets/cu/cu_a.jpg": b"painted", "assets/cu/photo_x.jpg": b"blockout",
                          "assets/layers/wall.png": b"hand", "art_src/painted/z/deep/m.png": b"mask",
                          "assets/cu/sub/cu_b.jpg": b"other"}.items():
            p = self.root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(data)
        self.rl = [(True, "assets/cu/*.jpg"), (False, "assets/cu/photo_*"), (True, "assets/layers/*"),
                   (True, "art_src/painted/**")]

    def tearDown(self):
        self.tmp.cleanup()

    def test_globs(self):
        got = rg.protected_files(self.root, self.rl)
        self.assertEqual(got, ["art_src/painted/z/deep/m.png", "assets/cu/cu_a.jpg", "assets/layers/wall.png"])

    def test_overwritten_and_deleted_files_come_back(self):
        bak = Path(self.tmp.name) / "bak"
        rg.save(bak, self.root, self.rl)
        (self.root / "assets/cu/cu_a.jpg").write_bytes(b"blockout render")
        (self.root / "assets/layers/wall.png").unlink()                     # rm -f assets/layers/*.png
        (self.root / "assets/cu/photo_x.jpg").write_bytes(b"new photo")     # not protected: stays new
        back = rg.restore(bak, self.root)
        self.assertEqual(sorted(back), ["assets/cu/cu_a.jpg", "assets/layers/wall.png"])
        self.assertEqual((self.root / "assets/cu/cu_a.jpg").read_bytes(), b"painted")
        self.assertEqual((self.root / "assets/layers/wall.png").read_bytes(), b"hand")
        self.assertEqual((self.root / "assets/cu/photo_x.jpg").read_bytes(), b"new photo")
        self.assertEqual(rg.restore(bak, self.root), [])                    # nothing to do the second time


class FrozenAndKeyed(unittest.TestCase):
    def test_frozen_set_and_keyed_yaml(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d) / "game"
            (root / "assets/layers").mkdir(parents=True)
            (root / "assets/cu").mkdir(parents=True)
            (root / "data").mkdir()
            (root / "assets/layers/a.png").write_bytes(b"a")
            (root / "assets/cu/cu_p.jpg").write_bytes(b"painted")
            zones = "# head\ncu_n:\n  zones: {x: 1}\ncu_p:\n  zones: {x: 2}\n"
            (root / "data/z.yaml").write_text(zones)
            man = Path(d) / "m.txt"
            man.write_text("frozen assets/layers/*\nassets/cu/*.jpg\nkeyed data/z.yaml assets/cu/{}.jpg\n")
            old_rules, old_man = rg.rules, rg.MANIFEST
            rg.MANIFEST = man
            rg.rules = lambda manifest=man: old_rules(manifest)
            try:
                bak = Path(d) / "bak"
                rg.save(bak, root, rg.rules(man), man)
                (root / "assets/layers/new.png").write_bytes(b"orphan")       # a render adds a layer
                (root / "data/z.yaml").write_text("# head\ncu_n:\n  zones: {x: 9}\ncu_p:\n  zones: {x: 7}\n")
                rg.restore(bak, root, man)
                self.assertFalse((root / "assets/layers/new.png").exists())
                import yaml
                z = yaml.safe_load((root / "data/z.yaml").read_text())
                self.assertEqual(z["cu_p"]["zones"]["x"], 2, "the painted close-up keeps its zones")
                self.assertEqual(z["cu_n"]["zones"]["x"], 9, "a blockout close-up takes the new ones")
                # only the protected entry moved: the file comes back byte for byte
                rg.save(bak, root, rg.rules(man), man)
                before = (root / "data/z.yaml").read_text()
                (root / "data/z.yaml").write_text(before.replace("x: 2", "x: 5"))
                rg.restore(bak, root, man)
                self.assertEqual((root / "data/z.yaml").read_text(), before)
            finally:
                rg.rules, rg.MANIFEST = old_rules, old_man


class KeyedList(unittest.TestCase):
    def test_frozen_exception_and_keyed_list(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d) / "game"
            (root / "assets/people").mkdir(parents=True)
            (root / "data").mkdir()
            (root / "assets/people/p@A.png").write_bytes(b"painted")
            sprites = "# head\nsprites:\n- id: p\n  image: p@A\n  yaw: 1\n"
            (root / "data/s.yaml").write_text(sprites)
            man = Path(d) / "m.txt"
            man.write_text("frozen assets/people/*\nkeyed data/s.yaml assets/people/{}.png sprites.image\n"
                           "!assets/people/n@B.png*\n")
            old_rules, old_man = rg.rules, rg.MANIFEST
            rg.MANIFEST = man
            rg.rules = lambda manifest=man: old_rules(manifest)
            try:
                bak = Path(d) / "bak"
                rg.save(bak, root, rg.rules(man), man)
                (root / "assets/people/p@A.png").write_bytes(b"blockout")     # the render: the painted one over
                (root / "assets/people/n@B.png").write_bytes(b"new")          # a taken-out figure: may be added
                (root / "assets/people/x@C.png").write_bytes(b"orphan")       # any other: removed
                (root / "data/s.yaml").write_text("# head\nsprites:\n- id: p\n  image: p@A\n  yaw: 9\n"
                                                  "- id: n\n  image: n@B\n  yaw: 5\n- id: x\n  image: x@C\n  yaw: 3\n")
                rg.restore(bak, root, man)
                self.assertEqual((root / "assets/people/p@A.png").read_bytes(), b"painted")
                self.assertTrue((root / "assets/people/n@B.png").exists())
                self.assertFalse((root / "assets/people/x@C.png").exists())
                import yaml
                s = {e["image"]: e["yaw"] for e in yaml.safe_load((root / "data/s.yaml").read_text())["sprites"]}
                self.assertEqual(s["p@A"], 1, "the painted sprite keeps its place")
                self.assertEqual(s["n@B"], 5, "the new figure takes the render's")
                self.assertNotIn("x@C", s, "a sprite the frozen set removes has no entry either")
                # only the protected entry moved: the file comes back byte for byte
                rg.save(bak, root, rg.rules(man), man)
                before = (root / "data/s.yaml").read_text()
                (root / "data/s.yaml").write_text(before.replace("yaw: 1", "yaw: 4"))
                rg.restore(bak, root, man)
                self.assertEqual((root / "data/s.yaml").read_text(), before)
            finally:
                rg.rules, rg.MANIFEST = old_rules, old_man


class Stamps(unittest.TestCase):
    def test_stale_by_content_not_mtime(self):
        with tempfile.TemporaryDirectory() as d:
            src = Path(d) / "a.gd"
            st = Path(d) / "stamps.json"
            src.write_text("x = 1")
            self.assertTrue(rg.is_stale("job", [str(src)], st))             # no stamp yet
            rg.stamp("job", [str(src)], st)
            self.assertFalse(rg.is_stale("job", [str(src)], st))
            src.write_text("x = 1")                                          # touched, same content: still current
            self.assertFalse(rg.is_stale("job", [str(src)], st))
            src.write_text("x = 2")
            self.assertTrue(rg.is_stale("job", [str(src)], st))
            self.assertTrue(rg.is_stale("other", [str(src)], st))


class Repository(unittest.TestCase):
    """The real manifest and scripts."""

    def test_known_painted_files_are_protected(self):
        for rel in ("assets/cu/cu_cons_bench.jpg", "assets/cu/cu_maze_dial.jpg", "assets/cu/scene_supper.jpg",
                    "assets/cu/night1_hall.jpg", "assets/cu/cu_liv_orangery.jpg", "assets/layers/gate_wallclock_body.png",
                    "assets/layers/gate_wallclock_pendulum.png", "assets/map/map_grounds.jpg", "assets/pano/pan_hall_n1_day.jpg",
                    "assets/pano_fx/pan_gate_n1_day_fx.png", "data/world/item_layers.yaml", "assets/people/car_gate@VP-GATE-1.png",
                    "data/world/pano_fx.yaml", "art_src/painted/cu/cu_lib_desk.jpg"):
            self.assertTrue(rg.is_protected(rel), rel)
            self.assertTrue((GAME / rel).exists(), f"{rel} is in the tree")
        self.assertFalse(rg.is_protected("assets/cu/photo_workshop_orig.jpg"))
        # people_sprites.yaml follows its sprites (keyed list); the zone 6 blockout figures were taken out of the set
        # until painted — since characters round 3 (29.12, docs/art/characters-log.md) every figure is painted, kept
        self.assertIn(("data/world/people_sprites.yaml", "assets/people/{}.png", "sprites.image"), rg.keyed())
        self.assertTrue(rg.is_protected("assets/people/martha_gal@VP-GAL-1.png"))

    def test_composed_panoramas_are_current(self):
        """art_src/painted/pano_layers.yaml (zone 5+ day orangery): the panorama = painted base + artist layer."""
        import subprocess
        r = subprocess.run([sys.executable, str(GAME / "tools" / "compose_pano_layers.py"), "--check"], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_every_rule_matches_something(self):
        rl = rg.rules()
        self.assertTrue(rl, "art_src/painted/protected.txt")
        files = set()
        for inc, pat in rl:
            if not inc:
                continue
            top = GAME / pat.split("/", 1)[0]
            hit = any(rg._match(p.relative_to(GAME).as_posix(), pat) for p in top.rglob("*") if p.is_file())
            self.assertTrue(hit, f"protected.txt: {pat} matches no file (a typo?)")

    def test_render_scripts_use_the_guard(self):
        for name in ("panos", "fx_masks", "closeups", "people", "layers", "icons"):
            t = (TOOLS / f"render_{name}.sh").read_text(encoding="utf-8")
            self.assertIn("render_guard.sh", t, name)
            self.assertIn("guard_begin", t, name)
            self.assertIn("guard_stale", t, name)
            self.assertIsNone(re.search(r"stat -c %Y", t), f"render_{name}.sh: staleness by mtime is gone")
            self.assertIn("--if-stale", (TOOLS / "build_apk.sh").read_text(encoding="utf-8"))



class UnpaintedExclusions(unittest.TestCase):
    """protected.txt takes some blockout outputs back out (`!`): photo_* (made from the blockout) and the zone 5
    and 6 blockout files not painted yet. None of them may be a painted file: each names ONE asset, built by the
    blockout (art_src/blockout_zone5.gd, blockout_zone6.gd), and has no painted source in art_src/painted/ or
    art_src/painted/cu/."""

    def test_no_painted_file_is_taken_out(self):
        rl = rg.rules()
        z5 = "".join((GAME / "art_src" / f).read_text(encoding="utf-8") for f in ("blockout_zone5.gd", "blockout_zone6.gd",
                                                                                      "blockout_zone7.gd", "blockout_zone8.gd",
                                                                                      "blockout_zone9.gd", "blockout_zone10.gd",
                                                                                      "blockout_zone11.gd",
                                                                                      "blockout_zone12.gd",
                                                                                      "blockout_zone13.gd"))
        painted = {p.stem for p in (GAME / "art_src" / "painted").glob("*.jpg")}
        painted |= {p.stem for p in (GAME / "art_src" / "painted" / "cu").glob("*.jpg")}
        n = 0
        for inc, pat in rl:
            if inc or pat == "assets/cu/photo_*":
                continue
            f = re.fullmatch(r"assets/people/([a-z0-9_]+)@(VP-[A-Z0-9-]+)\.png\*", pat)
            if f:                                  # zone 6 blockout figure: its sprite id is a blockout_zone6.gd figure
                self.assertIn(f'_figure("{f.group(1)}"', z5, f"!{pat}: not a zone 6/7 blockout figure")
                self.assertFalse(rg.is_protected(f"assets/people/{f.group(1)}@{f.group(2)}.png", rl), pat)
                n += 1
                continue
            m = re.fullmatch(r"assets/(pano|cu)/([a-z0-9_]+)\.jpg\*", pat)
            self.assertIsNotNone(m, f"protected.txt !{pat}: one asset per line (assets/pano|cu/<name>.jpg*, "
                                    f"assets/people/<sprite>@<VP>.png*)")
            name = m.group(2)
            self.assertIn(f'"{name}"', z5, f"!{pat}: not a zone 5–7 blockout output (art_src/blockout_zone5–7.gd)")
            self.assertNotIn(name, painted, f"!{pat}: painted (art_src/painted) — take the line out of protected.txt")
            jpg = GAME / "assets" / m.group(1) / f"{name}.jpg"
            if jpg.exists():
                self.assertFalse(rg.is_protected(f"assets/{m.group(1)}/{name}.jpg", rl), pat)
            n += 1
        self.assertGreater(n, 0)
        # the painted zone 4 dusk / night pictures of the same places stay protected
        for rel in ("assets/pano/pan_gard_n1_dusk.jpg", "assets/cu/cu_maze_dial.jpg", "assets/cu/scene_supper.jpg"):
            if (GAME / rel).exists():
                self.assertTrue(rg.is_protected(rel, rl), rel)


if __name__ == "__main__":
    unittest.main(verbosity=1)
