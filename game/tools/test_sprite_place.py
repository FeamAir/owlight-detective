#!/usr/bin/env python3
"""sprite_match.sprite_place on a fresh clone (30.12): the bases in art_src/painted/masks/sprite_base.json are keyed by
the raw render's content, not its mtime — so re-dated files (a new checkout, a restarted container) must leave
data/world/people_sprites.yaml byte-identical, and a second run too (the place offsets are applied once)."""
import os
import shutil
import sys
import tempfile
import time
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
GAME = TOOLS.parent
sys.path.insert(0, str(TOOLS))
import sprite_match as sm  # noqa: E402


class SpritePlaceIdempotent(unittest.TestCase):
    def test_fresh_clone_keeps_people_sprites(self):
        with tempfile.TemporaryDirectory() as d:
            g = Path(d) / "game"
            (g / "data" / "world").mkdir(parents=True)
            shutil.copy(GAME / "data/world/people_sprites.yaml", g / "data/world/people_sprites.yaml")
            pa = g / "art_src" / "painted"
            (pa / "masks").mkdir(parents=True)
            for f in (GAME / "art_src/painted").glob("*_sprite_place.json"):
                shutil.copy(f, pa / f.name)
            for f in (GAME / "art_src/painted/masks").glob("*.raw.png"):
                shutil.copy(f, pa / "masks" / f.name)
            shutil.copy(GAME / "art_src/painted/masks/sprite_base.json", pa / "masks/sprite_base.json")
            later = time.time() + 86400 * 3                       # every file re-dated, as on a new checkout
            for f in g.rglob("*"):
                if f.is_file():
                    os.utime(f, (later, later))
            before = (g / "data/world/people_sprites.yaml").read_bytes()
            old = sm.GAME, sm.PAINTED
            sm.GAME, sm.PAINTED = g, pa
            try:
                sm.sprite_place()
                self.assertEqual((g / "data/world/people_sprites.yaml").read_bytes(), before, "first run moved sprites")
                sm.sprite_place()
                self.assertEqual((g / "data/world/people_sprites.yaml").read_bytes(), before, "second run moved sprites")
            finally:
                sm.GAME, sm.PAINTED = old


if __name__ == "__main__":
    unittest.main(verbosity=1)
