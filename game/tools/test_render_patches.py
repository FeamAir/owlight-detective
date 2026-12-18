#!/usr/bin/env python3
"""tools/render_patches.sh keeps painted patch layers and the .import files of the layers (QA, the artist: a run at
81a5d29 overwrote the painted din_after_supper@VP-DIN-1 and replaced every assets/patches/*.png.import by a bare one,
without Godot's uid). The real script runs on a temporary game tree with a stand-in for Godot that writes the
blockout renders (A / B / M) of three layers; no Godot, no lock.
Run by game/tools/run_tests.sh:  python3 game/tools/test_render_patches.py"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
import textwrap
import unittest
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent

FAKE_GODOT = textwrap.dedent('''\
    #!/usr/bin/env python3
    """Stand-in for Godot: the blockout renders of art_src/render_patches.gd into --out."""
    import json, sys
    from pathlib import Path
    import numpy as np
    from PIL import Image
    out = Path(next(a[6:] for a in sys.argv if a.startswith("--out=")))
    pats = []
    for patch, x in (("paint", 20), ("plain", 50), ("newone", 10)):
        img = f"{patch}@cu_x"
        A = np.zeros((80, 100, 3), np.uint8)
        B = A.copy()
        B[30:50, x:x + 20] = 255
        Image.fromarray(A).save(out / f"{img}.A.png")
        Image.fromarray(B).save(out / f"{img}.B.png")
        Image.fromarray(np.zeros((80, 100), np.uint8), "L").save(out / f"{img}.M.png")
        pats.append({"patch": patch, "image": img, "kind": "cu", "target": "cu_x"})
    (out / "patches.json").write_text(json.dumps({"patches": pats}))
    print("rendered", len(pats))
''')

UID_IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\nuid="uid://{}"\npath="res://.godot/imported/x.ctex"\n'


class RenderPatches(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        t = Path(self.tmp.name)
        self.g = g = t / "game"
        for rel in ("tools/render_patches.sh", "tools/render_guard.sh", "tools/render_guard.py"):
            (g / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(GAME / rel, g / rel)
        (g / "data/world").mkdir(parents=True)
        (g / "data/world/viewpoints.yaml").write_text("viewpoints: []\n")
        pp = g / "art_src/painted/patches"
        pp.mkdir(parents=True)
        (g / "art_src/painted/protected.txt").write_text("art_src/painted/**\nassets/patches/hand_at_cu_x.png*\n")
        # the painted layer: its own frame (30×24, not the blockout's), its own bytes (not what PIL would re-encode)
        pim = np.zeros((24, 30, 4), np.uint8)
        pim[..., 0] = 200
        pim[..., 3] = 255
        Image.fromarray(pim, "RGBA").save(pp / "paint_at_cu_x.png", compress_level=1)
        self.painted = (pp / "paint_at_cu_x.png").read_bytes()
        a = g / "assets/patches"
        a.mkdir(parents=True)
        (a / "paint_at_cu_x.png").write_bytes(b"a blockout render over the painting")      # what the old script did
        for name in ("paint", "plain", "stale", "hand"):
            (a / f"{name}_at_cu_x.png.import").write_text(UID_IMPORT.format(name))
        (a / "plain_at_cu_x.png").write_bytes(b"old render")
        (a / "stale_at_cu_x.png").write_bytes(b"no such patch any more")
        (a / "hand_at_cu_x.png").write_bytes(b"hand-made, protected.txt")
        self.paint_entry = {"closeup": "cu_x", "image": "paint_at_cu_x", "px": [30, 24], "rect": [0.1, 0.2, 0.3, 0.3]}
        (g / "data/world/patch_layers.yaml").write_text(yaml.safe_dump({"patches": {"paint": {"shown_in": [self.paint_entry]}}}))
        bin_ = t / "bin"
        bin_.mkdir()
        (bin_ / "godot").write_text(FAKE_GODOT)
        (bin_ / "godot").chmod(0o755)
        env = {**os.environ, "OWLIGHT_LOCK_HELD": "1", "GODOT": str(bin_ / "godot"), "DISPLAY": ":0"}
        self.run_ = subprocess.run(["bash", str(g / "tools/render_patches.sh")], env=env, capture_output=True, text=True,
                                   timeout=300)

    def tearDown(self):
        self.tmp.cleanup()

    def test_ran(self):
        self.assertEqual(self.run_.returncode, 0, self.run_.stdout + self.run_.stderr)

    def test_painted_layer_is_kept_byte_for_byte_with_its_frame(self):
        a = self.g / "assets/patches"
        self.assertEqual((a / "paint_at_cu_x.png").read_bytes(), self.painted, "the painted layer, not a render")
        layers = yaml.safe_load((self.g / "data/world/patch_layers.yaml").read_text())["patches"]
        self.assertEqual(layers["paint"]["shown_in"], [self.paint_entry], "the frame it was painted in")
        self.assertEqual(layers["plain"]["shown_in"][0]["image"], "plain_at_cu_x", "a blockout layer takes the new render")
        self.assertNotEqual((a / "plain_at_cu_x.png").read_bytes(), b"old render")

    def test_import_files_are_kept(self):
        a = self.g / "assets/patches"
        for name in ("paint", "plain"):
            self.assertIn(f'uid="uid://{name}"', (a / f"{name}_at_cu_x.png.import").read_text(), name)
        self.assertTrue((a / "newone_at_cu_x.png.import").exists(), "a new layer gets an .import")
        self.assertFalse((a / "stale_at_cu_x.png").exists() or (a / "stale_at_cu_x.png.import").exists(),
                         "a layer that is gone goes with its .import")

    def test_protected_txt_is_respected(self):
        a = self.g / "assets/patches"
        self.assertEqual((a / "hand_at_cu_x.png").read_bytes(), b"hand-made, protected.txt")
        self.assertIn('uid="uid://hand"', (a / "hand_at_cu_x.png.import").read_text())

    def test_the_real_painted_layers_have_an_entry(self):
        """Every painted layer of the repository is in patch_layers.yaml with the size it was painted in."""
        layers = yaml.safe_load((GAME / "data/world/patch_layers.yaml").read_text(encoding="utf-8"))["patches"]
        px = {e["image"]: e["px"] for pl in layers.values() for e in pl["shown_in"]}
        for p in sorted((GAME / "art_src/painted/patches").glob("*.png")):
            self.assertIn(p.stem, px, p.name)
            with Image.open(p) as im:
                self.assertEqual(list(im.size), px[p.stem], p.name)


if __name__ == "__main__":
    unittest.main(verbosity=1)
