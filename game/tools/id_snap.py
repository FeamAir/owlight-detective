#!/usr/bin/env python3
"""Snap an ID pass to its legend: the renderer's colour round trip (sRGB → linear → sRGB) can shift a flat ID colour
by one step, so a pixel within 9 (sum of |dR|+|dG|+|dB|, the tolerance of tools/cu_zones.py) of a legend colour gets
that exact colour. Exact-match readers (tools/zone2_data.py, the LIV-03 render check) then see every object.
Called by tools/render_closeups.sh on each fresh <asset>_id.png.

Usage: python3 game/tools/id_snap.py ASSET_id.png [...]      (the legend is ASSET_id.json next to it)
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image


def snap(png: Path) -> int:
    legend = json.loads(png.with_suffix(".json").read_text())["ids"]
    img = np.asarray(Image.open(png).convert("RGB")).astype(np.int16)
    out = img.copy()
    best = np.full(img.shape[:2], 10, dtype=np.int16)
    for col in legend.values():
        c = np.array(col, dtype=np.int16)
        d = np.abs(img - c).sum(axis=2)
        m = d < best
        out[m] = c
        best[m] = d[m]
    n = int(((out != img).any(axis=2)).sum())
    if n:
        Image.fromarray(out.astype(np.uint8)).save(png)
    return n


if __name__ == "__main__":
    for a in sys.argv[1:]:
        p = Path(a)
        if p.with_suffix(".json").exists():
            snap(p)
