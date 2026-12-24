#!/usr/bin/env python3
"""PASS-05 «Путь к башне» (slice-11-spec v0.4, 6.10; вход курсом S): one sheet of the six maze plans (values/test.yaml and
release.yaml × three levels) for the level designer's approval (pp. 7–9 by eye). Each plan: the forks F1…Fn with the
course of arrival (a small arrow) and the mark of PASS-02; the true path (gold); on normal / hard the path of trap
(а) «стрелка — абсолютное направление, дуги / кольцо — как есть» (red, dashed); V the valve, H the hidden fork with
both branches (the true one to П36 — gold), P — П36; the crumbs (CL-CRUMBS). The caption: seed, grid, turns, path
length, the longest dead end.

    python3 game/tools/pass_maze_sheet.py --out /abs/builds/zone11-blockout/pass_maze_layouts.png
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone10_data as z10  # noqa: E402
import zone11_data as z11  # noqa: E402

DATA = Path(__file__).resolve().parent.parent / "data"
CELL = 52
PAD = 40
CAP = 150
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
BG = (34, 32, 30)
WALL = (22, 20, 19)
BRICK = (128, 82, 60)
GOLD = (240, 200, 90)
RED = (210, 60, 40)
INK = (230, 224, 210)
CRUMB = (220, 180, 120)
LEVELS = ("easy", "normal", "hard")


def _font(size: int, bold: bool = False):
    try:
        return ImageFont.truetype(FONT_B if bold else FONT, size)
    except OSError:
        return ImageFont.load_default()


def _turns(path: list) -> int:
    n = 0
    for i in range(2, len(path)):
        a = (path[i - 1][0] - path[i - 2][0], path[i - 1][1] - path[i - 2][1])
        b = (path[i][0] - path[i - 1][0], path[i][1] - path[i - 1][1])
        if a != b:
            n += 1
    return n


def _longest_dead_end(cells: set, kinds: dict) -> int:
    best = 0
    for p in cells:
        nb = [q for q in cells if z11._adj(p, q)]
        if len(nb) != 1 or kinds.get(p) in ("E", "P"):
            continue
        prev, cur, n = p, nb[0], 1
        while True:
            nx = [q for q in cells if z11._adj(cur, q) and q != prev]
            if len(nx) != 1 or kinds.get(cur) in ("F", "H", "V", "E", "P"):
                break
            prev, cur, n = cur, nx[0], n + 1
        best = max(best, n)
    return best


def _plan(prof: str, lvl: str) -> Image.Image:
    vals = z10._vals(DATA, prof)
    v = z11.maze_plan(vals, lvl)
    p2 = z11.values(vals, "PZ-PASS-02", lvl)
    hidden = str(z11.values(vals, "PZ-PASS-03", lvl).get("hidden_turn", "R"))
    rows = list(v.get("rows") or [])
    route = [str(x) for x in p2.get("answer") or []]
    marks = list(p2.get("marks") or [])
    mz = z11.maze_parse(rows)
    cells = mz["cells"]
    kinds = {p: ch for ch, ps in mz["marks"].items() for p in ps}
    w = max(len(r) for r in rows)
    h = len(rows)
    W = max(w * CELL + PAD * 2, 600)
    H = h * CELL + PAD * 2 + CAP
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    ox = (W - w * CELL) // 2

    def at(p) -> tuple[int, int]:
        return ox + p[0] * CELL + CELL // 2, PAD + (h - 1 - p[1]) * CELL + CELL // 2

    d.rectangle([ox, PAD, ox + w * CELL, PAD + h * CELL], fill=WALL)
    for p in cells:
        x, y = at(p)
        d.rectangle([x - CELL * 0.4, y - CELL * 0.4, x + CELL * 0.4, y + CELL * 0.4], fill=BRICK)
        for q in cells:
            if z11._adj(p, q) and q > p:
                d.line([at(p), at(q)], fill=BRICK, width=int(CELL * 0.5))
    # the trap (а) on normal / hard: red dashed
    if lvl != "easy":
        trap = z11.maze_walk(v, z11.pass02_trap_a(marks), None)["path"]
        for i in range(1, len(trap)):
            a, b = at(trap[i - 1]), at(trap[i])
            if i % 2:
                d.line([(a[0] + 6, a[1] + 6), (b[0] + 6, b[1] + 6)], fill=RED, width=5)
    # the true path to П36 (gold)
    true = z11.maze_walk(v, route, hidden)
    path = true["path"]
    for i in range(1, len(path)):
        d.line([at(path[i - 1]), at(path[i])], fill=GOLD, width=6)
    f = _font(15, True)
    fs = _font(13)
    forks = z11.maze_forks(v, route)
    _, courses = z11.pass02_route(marks)
    for i, p in enumerate(forks):
        x, y = at(p)
        d.ellipse([x - 13, y - 13, x + 13, y + 13], outline=INK, width=2)
        d.text((x - 12, y - CELL * 0.5 - 2), f"F{i + 1}", font=f, fill=INK)
        if i < len(courses):                          # the course of arrival
            vx, vy = z11.VEC[courses[i]]
            d.line([(x - vx * 20, y + vy * 20), (x - vx * 6, y + vy * 6)], fill=INK, width=3)
        if i < len(marks):
            d.text((x + 6, y + 8), str(marks[i]), font=fs, fill=GOLD)
    for i, c in enumerate(v.get("crumbs_at") or []):
        k = int(str(c)[1:]) - 1
        if k < len(forks):
            x, y = at(forks[k])
            for j in range(4):
                d.ellipse([x - 20 + j * 7, y + 14, x - 16 + j * 7, y + 18], fill=CRUMB)
    for ch, col in (("E", INK), ("V", RED), ("H", GOLD), ("P", GOLD)):
        for p in mz["marks"].get(ch, []):
            x, y = at(p)
            d.text((x - 6, y - 10), {"E": "E", "V": "V", "H": "H", "P": "П36"}[ch], font=_font(17, True), fill=col)
    # the caption
    size = max(w, h)
    dead = _longest_dead_end(cells, kinds)
    faults = z11.plan_faults(v, route, hidden)
    lim = z11.MAZE_MAX[lvl]
    y0 = PAD + h * CELL + 14
    d.text((PAD, y0), f"{prof} · {lvl}", font=_font(20, True), fill=INK)
    d.text((PAD, y0 + 28), f"seed {v.get('seed')} · сетка {w}×{h} (норма ≤ {lim}×{lim}"
           f"{'' if size <= lim else ' — БОЛЬШЕ, п. 7 на решение ЛД'})", font=fs, fill=INK if size <= lim else RED)
    d.text((PAD, y0 + 48), f"поворотов на пути {_turns(path)} · длина пути {len(path) - 1} · самый длинный тупик {dead}",
           font=fs, fill=INK)
    d.text((PAD, y0 + 68), "маршрут " + " ".join(route) + f" · H → {hidden}", font=fs, fill=INK)
    d.text((PAD, y0 + 88), "6.10 пп. 1, 4–6: " + ("ок" if not faults else "; ".join(faults)), font=fs,
           fill=INK if not faults else RED)
    if lvl != "easy":
        d.text((PAD, y0 + 108), "красный пунктир — ловушка (а)", font=fs, fill=RED)
    return img


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    tiles = {(p, l): _plan(p, l) for p in ("test", "release") for l in LEVELS}
    cw = max(t.width for t in tiles.values())
    ch = max(t.height for t in tiles.values())
    sheet = Image.new("RGB", (cw * 3, ch * 2 + 60), BG)
    ImageDraw.Draw(sheet).text((20, 16), "PASS-05 «Путь к башне» — планы лабиринта (slice-11-spec v0.4, 6.10; вход курсом S)",
                               font=_font(24, True), fill=INK)
    for r, p in enumerate(("test", "release")):
        for c, l in enumerate(LEVELS):
            t = tiles[(p, l)]
            sheet.paste(t, (c * cw + (cw - t.width) // 2, 60 + r * ch))
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"wrote {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
