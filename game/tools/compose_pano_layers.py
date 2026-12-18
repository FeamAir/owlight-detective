#!/usr/bin/env python3
"""Panoramas composed from a painted panorama and an artist's full-sphere layer (art_src/painted/pano_layers.yaml).

A layer that covers the whole sphere (e.g. the daytime orangery glass of VP-CONS-1: alpha in both halves of the yaw
and up to the zenith) cannot be a patch frame (render_patches.sh frames are perspective crops), so the later state of
the point is its own panorama — viewpoints.yaml `panorama_day` (zone 5 day twins) names it. This writes it:

    assets/pano/<name>.jpg = assets/pano/<base>.jpg  +  art_src/painted/<layer>.png (alpha over, in order)

  python3 game/tools/compose_pano_layers.py            write every panorama of pano_layers.yaml
  python3 game/tools/compose_pano_layers.py --check    exit 1 if a written panorama differs from its sources
                                                        (tools/test_render_guard.py runs this)
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
SPEC = GAME / "art_src" / "painted" / "pano_layers.yaml"
PANO = GAME / "assets" / "pano"
QUALITY = 92
TOLERANCE = 2.0          # mean |Δ| per channel (JPEG round trip of the same pixels stays far below)


def spec() -> dict:
    return (yaml.safe_load(SPEC.read_text(encoding="utf-8")) or {}).get("panoramas", {}) if SPEC.exists() else {}


def compose(entry: dict) -> Image.Image:
    img = Image.open(PANO / f"{entry['base']}.jpg").convert("RGBA")
    for layer in entry.get("layers", []):
        lay = Image.open(GAME / "art_src" / "painted" / layer).convert("RGBA")
        if lay.size != img.size:
            lay = lay.resize(img.size, Image.LANCZOS)
        img.alpha_composite(lay)
    return img.convert("RGB")


def main(argv: list[str]) -> int:
    check = "--check" in argv
    bad = 0
    for name, entry in spec().items():
        dst = PANO / f"{name}.jpg"
        img = compose(entry)
        if check:
            if not dst.exists():
                print(f"{dst.relative_to(GAME)}: missing (python3 game/tools/compose_pano_layers.py)")
                bad += 1
                continue
            cur = np.asarray(Image.open(dst).convert("RGB"), dtype=np.float32)
            new = np.asarray(img, dtype=np.float32)
            diff = float(np.abs(cur - new).mean()) if cur.shape == new.shape else 999.0
            if diff > TOLERANCE:
                print(f"{dst.relative_to(GAME)}: differs from {entry['base']} + {entry.get('layers')} (mean Δ {diff:.1f}) — rerun the script")
                bad += 1
            continue
        img.save(dst, quality=QUALITY)
        imp = dst.with_name(dst.name + ".import")
        if not imp.exists():
            src = (PANO / f"{entry['base']}.jpg.import").read_text(encoding="utf-8")
            imp.write_text("[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n" + src[src.index("[params]"):], encoding="utf-8")
        print(f"{dst.relative_to(GAME)} = {entry['base']} + {', '.join(entry.get('layers', []))}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
