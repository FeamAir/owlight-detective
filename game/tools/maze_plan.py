#!/usr/bin/env python3
"""The garden plan on the plaque by the maze gate (PZ-MAZE-01, slice-04-spec 6.5–6.7; QA zone 4 blockout r1 К3):
one drawing of the plan graph of values (test.yaml / release.yaml → PZ-MAZE-01.<level>.graph) for the plaque on the
close-up cu_gard_plan AND the puzzle screen — the single source of the layout.

  * forks — ivory discs on the grid positions of values (x right, y down = south; C — the centre at the top, G — the
    gate at the bottom, drawn as a gate symbol);
  * paths — curves (quadratic, one bend) whose bends are chosen so that paths do not cross outside the forks; if a
    graph cannot be drawn so with one bend per path, the rest crossings get a bridge (one path jumps the other);
  * at each end of a path, next to its fork, the workshop sign of that path (signs.yaml), drawn as a picture — the same
    shapes as scripts/ui/sign_draw.gd (class A: identical in RU/EN, never letters).

Writes
  game/assets/cu/plan/maze_plan_<profile>_<level>.png   transparent picture of the plan (PLAN_W × PLAN_H) — the engine
                                                         lays it on the plaque (cu_zones.yaml cu_gard_plan.plan_plaque)
  game/data/world/maze_plan.json                        GENERATED layout: per profile and level the forks (u, v in the
                                                         picture), the paths (bezier control point, sign spots), the
                                                         number of bridges — the puzzle screen draws from the same data
  --preview DIR                                          the plans laid on the rendered close-up (for QA / the owner)

Usage: python3 game/tools/maze_plan.py [--preview builds/zone4-blockout/maze-plan]
Libraries: numpy, Pillow, PyYAML.
"""
from __future__ import annotations

import argparse
import itertools
import json
import math
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw, ImageFilter

GAME = Path(__file__).resolve().parent.parent
OUT_DIR = GAME / "assets" / "cu" / "plan"
OUT_JSON = GAME / "data" / "world" / "maze_plan.json"
PLAN_W, PLAN_H = 1320, 900          # the plaque is 0.44 × 0.30 m (blockout_zone4.gd), same ratio
SS = 2                              # supersampling
INK = (58, 40, 26, 255)
PAPER = (226, 214, 180, 255)
FORK_FILL = (244, 236, 214, 255)
OFFSETS = (0.0, 0.32, -0.32, 0.6, -0.6, 0.9, -0.9)      # bend of a path, in grid units, perpendicular to it
SIGN_AT = 0.42                      # sign centre: this far (grid units) from the fork along its path
SIGN_R = 0.145                       # sign radius, grid units — on a roomy plan (easy, normal)
SIGN_R_MAX = 0.18                    # … up to this on a dense one (hard), so that a sign stays readable:
SIGN_MIN_PX = 33                     # radius in picture px wanted at least — on the puzzle screen (the picture fit
                                     # into ~936 × 476, ×0.53) ≥ 28 px across (QA zone 4: 22 px on hard before)


def sign_ratio(s: float) -> float:
    """Sign radius in grid units for a plan whose unit is s supersampled px."""
    return min(max(SIGN_R, SIGN_MIN_PX * SS / s), SIGN_R_MAX)
FORK_R = 0.11
PAD_CELLS = 0.3                     # room beyond the outer forks, grid units (the plaza and the gate fit in it)


# ---------------------------------------------------------------------------------------------------- geometry
def bez(p0, c, p1, n=48):
    t = np.linspace(0.0, 1.0, n)[:, None]
    return (1 - t) ** 2 * p0 + 2 * (1 - t) * t * c + t ** 2 * p1


def ctrl(p0, p1, off):
    m = (p0 + p1) / 2.0
    d = p1 - p0
    nrm = np.array([-d[1], d[0]]) / (np.linalg.norm(d) + 1e-9)
    return m + nrm * off * 1.0


def seg_cross(a, b, c, d):
    def orient(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
    return (o1 * o2 < 0) and (o3 * o4 < 0)


def crossings(pa, pb, trim=40.0):
    """Crossings of two polylines away from their ends (shared forks are not crossings)."""
    def inner(p):
        L = np.cumsum(np.r_[0, np.linalg.norm(np.diff(p, axis=0), axis=1)])
        keep = (L > trim) & (L < L[-1] - trim)
        return p[keep]
    a, b = inner(pa), inner(pb)
    pts = []
    for i in range(len(a) - 1):
        for j in range(len(b) - 1):
            if seg_cross(a[i], a[i + 1], b[j], b[j + 1]):
                pts.append(((a[i] + a[i + 1]) / 2, i, j))
    return pts


def near_fork(p, nodes, a, b, r=0.2):
    """How many polyline points pass closer than r to a fork that is not one of its ends."""
    bad = 0
    for k, q in nodes.items():
        if k in (a, b):
            continue
        bad += int((np.linalg.norm(p - q, axis=1) < r).sum())
    return bad


def to_px(graph: dict) -> tuple[dict, float]:
    """Grid → picture pixels (x and y scaled apart, so a tall plan still fills the landscape plate); unit = the
    smaller cell side (bends, sign spots and radii are in this unit)."""
    g = {k: np.array(v, dtype=float) for k, v in graph["nodes"].items()}
    xs = [p[0] for p in g.values()]
    ys = [p[1] for p in g.values()]
    W, H = PLAN_W * SS, PLAN_H * SS
    mx, my = 0.06 * W, 0.055 * H
    cw = (W - 2 * mx) / (max(xs) - min(xs) + 2 * PAD_CELLS)
    ch = (H - 2 * my) / (max(ys) - min(ys) + 2 * PAD_CELLS)
    nodes = {k: np.array([mx + (p[0] - min(xs) + PAD_CELLS) * cw, my + (p[1] - min(ys) + PAD_CELLS) * ch]) for k, p in g.items()}
    return nodes, min(cw, ch)


def layout(graph: dict) -> dict:
    nodes, unit = to_px(graph)
    edges = graph["edges"]
    # candidate curves per path
    cands = []
    for e in edges:
        p0, p1 = nodes[e["a"]], nodes[e["b"]]
        opts = []
        for off in OFFSETS:
            c = ctrl(p0, p1, off * unit)
            poly = bez(p0, c, p1)
            pen = near_fork(poly, nodes, e["a"], e["b"], 0.2 * unit) * 10 + abs(off) * 0.5
            opts.append((pen, off, c, poly))
        opts.sort(key=lambda o: o[0])
        cands.append(opts)
    # greedy + local improvement: minimise crossings (×100) + penalties
    choice = [0] * len(edges)

    def cost_of(i, k, choice):
        pen, _, _, poly = cands[i][k]
        x = 0
        for j in range(len(edges)):
            if j == i:
                continue
            x += len(crossings(poly, cands[j][choice[j]][3]))
        return x * 100 + pen

    for _ in range(6):
        changed = False
        for i in range(len(edges)):
            best = min(range(len(cands[i])), key=lambda k: cost_of(i, k, choice))
            if best != choice[i]:
                choice[i] = best
                changed = True
        if not changed:
            break
    # also avoid sign spots colliding: not optimised here, checked below
    out_edges = []
    bridges = []
    for i, e in enumerate(edges):
        _, off, c, poly = cands[i][choice[i]]
        out_edges.append({"a": e["a"], "b": e["b"], "sa": e.get("sa"), "sb": e.get("sb"), "off": off, "c": c, "poly": poly})
    for i, j in itertools.combinations(range(len(out_edges)), 2):
        for pt, ii, jj in crossings(out_edges[i]["poly"], out_edges[j]["poly"]):
            bridges.append({"over": j, "under": i, "at": pt})
    return {"nodes": nodes, "edges": out_edges, "bridges": bridges, "unit": unit}


def along(poly, dist):
    """Point and tangent at arc length `dist` from the start of the polyline."""
    seg = np.diff(poly, axis=0)
    L = np.linalg.norm(seg, axis=1)
    acc = 0.0
    for k, l in enumerate(L):
        if acc + l >= dist:
            t = (dist - acc) / max(l, 1e-9)
            return poly[k] + seg[k] * t, seg[k] / max(l, 1e-9)
        acc += l
    return poly[-1], seg[-1] / max(L[-1], 1e-9)


# ---------------------------------------------------------------------------------------------------- drawing
def glyph(d: ImageDraw.ImageDraw, sign: str, c, r, ink, cut):
    cx, cy = c
    w = max(2.0, r * 0.12)

    def P(x, y):
        return (cx + x * r, cy + y * r)

    if sign == "moon":
        d.ellipse([cx - r * 0.62, cy - r * 0.62, cx + r * 0.62, cy + r * 0.62], fill=ink)
        ox, oy = cx + r * 0.3, cy - r * 0.12
        d.ellipse([ox - r * 0.52, oy - r * 0.52, ox + r * 0.52, oy + r * 0.52], fill=cut)
    elif sign == "owl":
        d.ellipse([cx - r * 0.48, cy + r * 0.08 - r * 0.64, cx + r * 0.48, cy + r * 0.08 + r * 0.64], fill=ink)
        for s in (-1, 1):
            d.polygon([P(s * 0.12, -0.45), P(s * 0.42, -0.78), P(s * 0.44, -0.3)], fill=ink)
            ex, ey = P(s * 0.2, -0.12)
            d.ellipse([ex - r * 0.15, ey - r * 0.15, ex + r * 0.15, ey + r * 0.15], fill=cut)
        d.polygon([P(-0.08, 0.12), P(0.08, 0.12), P(0, 0.3)], fill=cut)
    elif sign == "gear":
        pts = []
        for i in range(16):
            a = math.tau * i / 16
            rr = r * (0.68 if i % 2 == 0 else 0.5)
            pts += [(cx + math.cos(a - 0.15) * rr, cy + math.sin(a - 0.15) * rr), (cx + math.cos(a + 0.15) * rr, cy + math.sin(a + 0.15) * rr)]
        d.polygon(pts, fill=ink)
        d.ellipse([cx - r * 0.2, cy - r * 0.2, cx + r * 0.2, cy + r * 0.2], fill=cut)
    elif sign == "key":
        lw = int(round(w * 1.4))
        kx = cx - r * 0.35
        d.ellipse([kx - r * 0.25, cy - r * 0.25, kx + r * 0.25, cy + r * 0.25], outline=ink, width=lw)
        d.line([P(-0.1, 0), P(0.65, 0)], fill=ink, width=lw)
        d.line([P(0.45, 0), P(0.45, 0.3)], fill=ink, width=lw)
        d.line([P(0.62, 0), P(0.62, 0.25)], fill=ink, width=lw)
    elif sign == "wave":
        for k in range(2):
            pts = []
            for i in range(17):
                x = -0.65 + 1.3 * i / 16.0
                pts.append(P(x, math.sin(x * 9.0) * 0.14 + (k * 0.35 - 0.17)))
            d.line(pts, fill=ink, width=int(round(w * 1.3)), joint="curve")
    elif sign == "feather":
        d.line([P(-0.5, 0.5), P(0.5, -0.5)], fill=ink, width=int(round(w)))
        d.polygon([P(0.5, -0.5), P(-0.05, -0.25), P(-0.3, 0.3), P(0.25, 0.05)], fill=ink)
    elif sign == "pendulum":
        d.line([P(0, -0.6), P(0, 0.25)], fill=ink, width=int(round(w)))
        bx, by = P(0, 0.4)
        d.ellipse([bx - r * 0.2, by - r * 0.2, bx + r * 0.2, by + r * 0.2], fill=ink)
    elif sign == "star":
        pts = []
        for i in range(10):
            a = -math.pi / 2 + math.tau * i / 10
            rr = r * (0.65 if i % 2 == 0 else 0.28)
            pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
        d.polygon(pts, fill=ink)
    else:
        d.ellipse([cx - r * 0.5, cy - r * 0.5, cx + r * 0.5, cy + r * 0.5], outline=ink, width=int(round(w)))


def draw_plan(lay: dict) -> tuple[Image.Image, dict]:
    nodes = lay["nodes"]
    W, H = PLAN_W * SS, PLAN_H * SS
    s = lay["unit"]

    def T(p):
        return (float(p[0]), float(p[1]))

    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # engraved plate: paper ground, double border
    d.rounded_rectangle([W * 0.012, H * 0.016, W * 0.988, H * 0.984], radius=int(W * 0.02), fill=PAPER, outline=INK, width=int(6 * SS))
    d.rounded_rectangle([W * 0.03, H * 0.042, W * 0.97, H * 0.958], radius=int(W * 0.014), outline=INK, width=int(2 * SS))
    lw = int(max(5, s * 0.03))
    gap = lw * 3.2
    # paths (under), then bridges: the upper path is redrawn over a paper gap
    for e in lay["edges"]:
        d.line([T(p) for p in e["poly"]], fill=INK, width=lw, joint="curve")
    for br in lay["bridges"]:
        e = lay["edges"][br["over"]]
        poly = e["poly"]
        k = int(np.argmin(np.linalg.norm(poly - br["at"], axis=1)))
        seg = [T(p) for p in poly[max(0, k - 4): k + 5]]
        d.line(seg, fill=PAPER, width=int(gap), joint="curve")
        d.line(seg, fill=INK, width=lw, joint="curve")
    # forks
    # sign distance from its fork: far enough that the signs of two paths leaving the fork at a small angle do not
    # touch (chord ≥ 2 r + gap), never past 0.45 of the path (the sign of the other end)
    sr = sign_ratio(s)
    r_s0 = sr * s
    ends = {}                                        # fork → [(edge index, key, direction angle)]
    for i, e in enumerate(lay["edges"]):
        for sign_key, poly, fork in (("sa", e["poly"], e["a"]), ("sb", e["poly"][::-1], e["b"])):
            dv = poly[6] - poly[0]
            ends.setdefault(fork, []).append((i, sign_key, math.atan2(dv[1], dv[0])))
    dist = {}
    for fork, lst in ends.items():
        for i, key, ang in lst:
            need = (FORK_R * (1.8 if fork in ("G", "C") else 1.0) + sr) * s * 1.1   # the gate and the plaza are wider
            for j, key2, ang2 in lst:
                if (j, key2) == (i, key):
                    continue
                dth = abs((ang - ang2 + math.pi) % math.tau - math.pi)
                if dth < 1e-3:
                    continue
                need = max(need, (2 * r_s0 + 6 * SS) / (2 * math.sin(min(dth, math.pi) / 2)))
            dist[(i, key)] = need
    for i, e in enumerate(lay["edges"]):            # the two signs of one short path must not meet in its middle
        L = float(np.linalg.norm(np.diff(e["poly"], axis=0), axis=1).sum())
        da, db = dist[(i, "sa")], dist[(i, "sb")]
        room = L - 2 * r_s0 - 4 * SS
        if da + db > room:
            big, small = ("sa", "sb") if da >= db else ("sb", "sa")
            dist[(i, big)] = max(room - dist[(i, small)], room * 0.5)
            dist[(i, small)] = min(dist[(i, small)], room - dist[(i, big)])
    meta_edges = []
    for i, e in enumerate(lay["edges"]):
        L = float(np.linalg.norm(np.diff(e["poly"], axis=0), axis=1).sum())
        spots = {}
        for sign_key, poly in (("sa", e["poly"]), ("sb", e["poly"][::-1])):
            if not e.get(sign_key):
                continue
            p, _ = along(poly, dist[(i, sign_key)])
            spots[sign_key] = p
        meta_edges.append({"a": e["a"], "b": e["b"], "off": e["off"], "ctrl": e["c"], "spots": spots})
    r_f = FORK_R * s
    for k, p in nodes.items():
        x, y = T(p)
        if k == "G":                     # the gate: two posts and the bars, open at the top (into the maze)
            gw, gh = r_f * 2.4, r_f * 1.9
            d.rectangle([x - gw / 2, y - gh / 2, x + gw / 2, y + gh / 2], fill=FORK_FILL, outline=INK, width=lw)
            for i in range(5):
                bx = x - gw / 2 + gw * (i + 0.5) / 5
                d.line([(bx, y - gh / 2), (bx, y + gh / 2)], fill=INK, width=max(2, lw // 2))
            for sx in (-1, 1):
                d.rectangle([x + sx * gw / 2 - lw, y - gh / 2 - lw * 1.5, x + sx * gw / 2 + lw, y + gh / 2 + lw], fill=INK)
        elif k == "C":                   # the centre: the plaza with the sundial
            rc = r_f * 1.6
            d.ellipse([x - rc, y - rc, x + rc, y + rc], fill=FORK_FILL, outline=INK, width=lw)
            d.ellipse([x - rc * 0.35, y - rc * 0.35, x + rc * 0.35, y + rc * 0.35], fill=INK)
            for i in range(8):
                a = math.tau * i / 8
                d.line([(x + math.cos(a) * rc * 0.55, y + math.sin(a) * rc * 0.55), (x + math.cos(a) * rc * 0.85, y + math.sin(a) * rc * 0.85)], fill=INK, width=max(2, lw // 2))
        else:
            d.ellipse([x - r_f, y - r_f, x + r_f, y + r_f], fill=FORK_FILL, outline=INK, width=lw)
    # signs next to their forks: a paper disc so the path line does not run through the picture
    r_s = sr * s
    for me in meta_edges:
        for key, p in me["spots"].items():
            e = next(x for x in lay["edges"] if x["a"] == me["a"] and x["b"] == me["b"])
            x, y = T(p)
            d.ellipse([x - r_s, y - r_s, x + r_s, y + r_s], fill=FORK_FILL, outline=INK, width=max(2, lw // 2))
            glyph(d, e[key], (x, y), r_s * 0.92, INK, FORK_FILL)
    im = im.resize((PLAN_W, PLAN_H), Image.LANCZOS)
    uv = lambda p: [round(T(p)[0] / W, 4), round(T(p)[1] / H, 4)]   # noqa: E731
    meta = {
        "size_px": [PLAN_W, PLAN_H],
        "forks": {k: uv(p) for k, p in nodes.items()},
        "paths": [{"a": me["a"], "b": me["b"], "ctrl": uv(me["ctrl"]),
                   "sign_a": uv(me["spots"]["sa"]) if "sa" in me["spots"] else None,
                   "sign_b": uv(me["spots"]["sb"]) if "sb" in me["spots"] else None} for me in meta_edges],
        "fork_r": round(r_f / W, 4), "sign_r": round(r_s / W, 4),
        "bridges": [{"over": [lay["edges"][b["over"]]["a"], lay["edges"][b["over"]]["b"]],
                     "under": [lay["edges"][b["under"]]["a"], lay["edges"][b["under"]]["b"]], "at": uv(b["at"])} for b in lay["bridges"]],
    }
    return im, meta


def sign_overlaps(meta: dict) -> int:
    pts = []
    for p in meta["paths"]:
        for k in ("sign_a", "sign_b"):
            if p[k]:
                pts.append(np.array([p[k][0] * PLAN_W, p[k][1] * PLAN_H]))
    r = meta["sign_r"] * PLAN_W
    n = 0
    for a, b in itertools.combinations(pts, 2):
        if np.linalg.norm(a - b) < 2 * r:
            n += 1
    return n


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", default="")
    a = ap.parse_args()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    doc = {"generated_by": "game/tools/maze_plan.py from values PZ-MAZE-01.<level>.graph — do not edit", "plans": {}}
    previews = []
    for prof in ("test", "release"):
        vals = yaml.safe_load((GAME / "data" / "values" / f"{prof}.yaml").read_text(encoding="utf-8")) or {}
        pz = vals.get("PZ-MAZE-01")
        if not pz:
            continue
        for lvl in ("easy", "normal", "hard"):
            g = (pz.get(lvl) or {}).get("graph")
            if not g:
                continue
            lay = layout(g)
            im, meta = draw_plan(lay)
            name = f"maze_plan_{prof}_{lvl}"
            dst = OUT_DIR / f"{name}.png"
            im.save(dst, optimize=True)
            imp = dst.with_suffix(".png.import")
            if not imp.exists():
                imp.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n')
            meta["image"] = f"cu/plan/{name}"
            doc["plans"].setdefault(prof, {})[lvl] = meta
            ov = sign_overlaps(meta)
            print(f"{name}: {len(meta['forks'])} forks, {len(meta['paths'])} paths, {len(meta['bridges'])} bridge(s), {ov} sign overlap(s)")
            previews.append((name, im))
    OUT_JSON.write_text(json.dumps(doc, ensure_ascii=False, indent=1), encoding="utf-8")
    if a.preview:
        pv = Path(a.preview)
        pv.mkdir(parents=True, exist_ok=True)
        cu = GAME / "assets" / "cu" / "cu_gard_plan.jpg"
        zones = yaml.safe_load((GAME / "data" / "world" / "cu_zones.yaml").read_text(encoding="utf-8"))
        z = zones["cu_gard_plan"]["zones"]["plan_plaque"]
        for name, im in previews:
            im.save(pv / f"{name}.png")
            if cu.exists():
                base = Image.open(cu).convert("RGBA")
                bw, bh = base.size
                inset = 0.06
                x0, y0 = int((z["x"] + z["w"] * inset) * bw), int((z["y"] + z["h"] * inset) * bh)
                w, h = int(z["w"] * (1 - 2 * inset) * bw), int(z["h"] * (1 - 2 * inset) * bh)
                base.alpha_composite(im.resize((w, h), Image.LANCZOS), (x0, y0))
                base.convert("RGB").save(pv / f"{name}_on_cu_gard_plan.jpg", quality=90)
        print(f"previews → {pv}")
    print(f"wrote {OUT_JSON.relative_to(GAME)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
