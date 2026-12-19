#!/usr/bin/env python3
"""BOIL-02 «Паропроводы» (slice-10-spec 6.5): one sheet of every layout of values/test.yaml and release.yaml × three
levels, for the level designer's approval (spec 14.3 B5) — on the left as the player finds it (no steam), on the
right the answer with the steam. Outlets: green — the valve («☰») and the tower («♜»), red — the house ones; the
inlet from the boiler — the red bar on the left; rivets — a fixed section.

    python3 game/tools/boil02_sheet.py --out /abs/boil02_layouts.png
    python3 game/tools/boil02_sheet.py --out /abs/one.png --only release,normal
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
CELL = 64
PAD = 56
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
BG = (34, 32, 30)
FREE = (82, 76, 70)
FIXED = (62, 58, 54)
COPPER = (184, 107, 56)
STEAM = (235, 230, 216)
RED = (190, 50, 30)
GREEN = (80, 170, 90)
INK = (230, 224, 210)


def _font(size: int, bold: bool = False):
    try:
        return ImageFont.truetype(FONT_B if bold else FONT, size)
    except OSError:
        return ImageFont.load_default()


def panel(v: dict, outlets: dict, rots: dict | None, title: str) -> Image.Image:
    grid = z10.parse_grid(v)
    n = len(grid)
    w = h = n * CELL + 2 * PAD
    w = max(w, 420)
    im = Image.new("RGB", (w, h + 44), BG)
    dr = ImageDraw.Draw(im)
    for i, part in enumerate(title.split("\n")):
        dr.text((12, 4 + i * 20), part, fill=INK, font=_font(16, True))
    oy = 44
    flow = z10.boil02_flow(v, outlets, rots) if rots is not None else {"steam": []}
    steam = set(flow["steam"]) if rots is not None else set()
    rots = rots or {}
    for y in range(n):
        for x in range(n):
            c = grid[y][x]
            x0, y0 = PAD + x * CELL, oy + PAD + y * CELL
            dr.rectangle([x0 + 2, y0 + 2, x0 + CELL - 2, y0 + CELL - 2], fill=FIXED if c["fixed"] else FREE)
            m = z10.rot_mask(z10.BASE[c["kind"]], rots.get((x, y), c["rot"]))
            col = STEAM if (x, y) in steam else COPPER
            cx, cy = x0 + CELL // 2, y0 + CELL // 2
            for d, (dx, dy) in z10.DIRS.items():
                if m & d:
                    dr.line([cx, cy, cx + dx * CELL // 2, cy + dy * CELL // 2], fill=col, width=12)
            dr.ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=col)
            if c["fixed"]:
                for ex, ey in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
                    rx, ry = cx + ex * CELL * 0.34, cy + ey * CELL * 0.34
                    dr.ellipse([rx - 4, ry - 4, rx + 4, ry + 4], fill=(150, 150, 160))
    inlet = int(v.get("inlet", 0))
    iy = oy + PAD + inlet * CELL
    dr.rectangle([PAD - 40, iy + CELL * 0.3, PAD, iy + CELL * 0.7], fill=RED)
    want = {int(outlets.get("valve", 0)): "☰", int(outlets.get("tower", 0)): "♜"}
    f = _font(20, True)
    for num, p in (v.get("ports") or {}).items():
        x, y, side = int(p[0]), int(p[1]), str(p[2])
        dx, dy = z10.DIRS[z10.SIDE[side]]
        cx = PAD + x * CELL + CELL // 2 + dx * int(CELL * 0.85)
        cy = oy + PAD + y * CELL + CELL // 2 + dy * int(CELL * 0.85)
        good = int(num) in want
        dr.ellipse([cx - 17, cy - 17, cx + 17, cy + 17], fill=GREEN if good else RED)
        dr.text((cx - 7, cy - 12), str(num), fill=(20, 20, 20), font=f)
        if good:
            dr.text((cx + 19, cy - 12), want[int(num)], fill=GREEN, font=_font(20))
    return im


def sheet(out: Path, only: tuple | None = None) -> None:
    rows = []
    for prof in ("test", "release"):
        vals = z10._vals(DATA, prof)
        for lvl in z10.LEVELS:
            if only and (prof, lvl) != only:
                continue
            v = z10.values(vals, "PZ-BOIL-02", lvl)
            o = z10.values(vals, "PZ-BOIL-03", lvl).get("outlets") or {}
            ans = {tuple(int(t) for t in k.split(",")): int(r) for k, r in (v.get("answer") or {}).items()}
            sols = len(z10.boil02_solutions(v, o, cap=5))
            seed = z10.SEEDS.get((prof, lvl), "")
            house = ", ".join(str(x) for x in o.get("house") or [])
            a = panel(v, o, None, f"{prof} · {lvl} · seed {seed}\nстарт (без пара)")
            lk = z10.boil02_look(v, o)
            b = panel(v, o, ans, f"ответ: пар → {o.get('valve')} и {o.get('tower')}; дом {house}\n"
                      f"сетей: {sols}; поворотов: {lk['turns']}; у дома: {'да' if lk['near_house'] else 'нет'}")
            rows.append((a, b))
    w = max(a.width + b.width for a, b in rows) + 40
    h = sum(max(a.height, b.height) + 4 for a, b in rows) + 64
    im = Image.new("RGB", (w, h), (20, 19, 18))
    dr = ImageDraw.Draw(im)
    dr.text((20, 8), "BOIL-02 «Паропроводы» — раскладки test / release × Л/Н/С (slice-10-spec 6.5, 14.3 B5)",
            fill=INK, font=_font(16, True))
    dr.text((20, 30), "Зелёные — вентиль ☰ и башня ♜, красные — отводы дома; заклёпки — закреплённая секция.",
            fill=INK, font=_font(15))
    y = 60
    for a, b in rows:
        im.paste(a, (10, y))
        im.paste(b, (10 + a.width + 20, y))
        y += max(a.height, b.height) + 4
    im.save(out)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", default="", help="one layout, e.g. release,normal")
    a = ap.parse_args()
    sheet(Path(a.out), tuple(a.only.split(",")) if a.only else None)
    return 0


if __name__ == "__main__":
    sys.exit(main())
