"""Zone 2 «Дом, первый этаж, акт I» for tools/data_build.py: loading, merging and checks (slice-02-spec.md v1.0, 8–9).

Loading (extend_load):
  • slices/slice_02.yaml → d["slice2"]; its events join world/events.yaml (fields fill an event already declared there);
    its debug start points join the owner's start menu;
  • people/npcs.yaml anchors are kept in the content (a figure without its sprite is drawn at the anchor target).
Checks (check): spec 9 п. 2–19 as far as data allows, plus the zone graph (every order, both forks, fronts by room).
Pure Python, no Godot. Called by data_build.py; errors stop the build, warnings are printed.
"""
from __future__ import annotations

import itertools
import re
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
ZONE2_SCREENS = ("wiring", "ledger", "tiles", "box", "differences", "rings", "apply", "automaton", "mirror_lens",
                 "clockwork", "board")


def _load(data_dir: Path, rel: str):
    p = data_dir / rel
    if not p.exists():
        return None
    with p.open(encoding="utf-8") as fh:
        return yaml.safe_load(fh)


# ====================================================================== loading and merging

_DATA_DIR = [Path(__file__).resolve().parent.parent / "data"]


def extend_load(d: dict, rep, data_dir: Path) -> None:
    sl2 = _load(data_dir, "slices/slice_02.yaml") or {}
    d["slice2"] = sl2.get("slice", {})
    if sl2.get("house_reactions"):
        # v2.0 «Дом живёт» (texts 4.7). YAML 1.1 reads the bare key `on:` as the boolean True — put it back to "on",
        #   else the game sees no `on` and no reaction ever fires
        d["slice2"]["house_reactions"] = [
            {("on" if k is True else k): v for k, v in r.items()} for r in sl2["house_reactions"]]
    if sl2.get("life"):
        d["slice2"]["life"] = sl2["life"]                           # v2.1 «Живой дом» (texts 4.8; house_life.gd)
    for ev in sl2.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            for k, v in ev.items():
                if k == "kind" and have.get("kind") not in (None, v):
                    rep.warn(f"slice_02 event {ev['id']}: kind {v} replaces {have.get('kind')} of world/events.yaml")
                have[k] = v
    sps = d["slice"].setdefault("debug", {}).setdefault("start_points", [])
    known = {sp.get("id") for sp in sps}
    for sp in (d["slice2"].get("debug") or {}).get("start_points", []) or []:
        if sp.get("id") not in known:
            sps.append(sp)
    apply_cu_zones(d, data_dir)
    npc_doc = _load(data_dir, "people/npcs.yaml") or {}
    d["npc_anchors"] = {a["id"]: a for a in npc_doc.get("anchors", []) or []}


def house_vp(d: dict, vid: str) -> bool:
    loc = (d["viewpoints"].get(vid) or {}).get("location", "")
    return loc in (d.get("slice2") or {}).get("locations", [])


def apply_cu_zones(d: dict, data_dir: Path) -> None:
    """Child zones of the house close-ups take their place from the render (world/cu_zones.yaml, tools/cu_zones.py):
    centre and size of the part named by `zone` (default: the child's id). Parts under 48 dp are widened by the engine
    (CloseupScreen.child_circle: radius ≥ 48 units)."""
    cz = _load(data_dir, "world/cu_zones.yaml") or {}
    d["cu_zones"] = cz                    # the game puts puzzle zones on the rendered objects (STUDY-02 — the owl)
    for hs in d["hotspots"].values():
        act = hs.get("action") or {}
        zones = (cz.get(act.get("asset")) or {}).get("zones") or {}
        for ch in act.get("children", []) or []:
            z = zones.get(ch.get("zone", ch.get("id")))
            if z:
                ch["x"] = round(float(z["x"]) + float(z["w"]) * 0.5, 4)
                ch["y"] = round(float(z["y"]) + float(z["h"]) * 0.5, 4)
                ch["size"] = round(max(float(z["w"]), float(z["h"]) * 720.0 / 1600.0), 4)
                ch["from_render"] = True


def finish(d: dict) -> None:
    """Before writing the JSON: drop the build-only keys."""
    d.pop("_staging", None)


# ====================================================================== helpers

def _v(d: dict, profile: str, ident: str, lvl: str) -> dict:
    vals = d["values"].get(profile) or {}
    if ident not in vals:
        vals = d["values"]["test"]
    e = vals.get(ident) or {}
    out = dict(e.get("all") or {})
    for k, val in e.items():
        if k not in LEVELS and k != "all":
            out[k] = val
    if isinstance(e.get(lvl), dict):
        out.update(e[lvl])
    return out


def _hm(s: str) -> int:
    h, m = str(s).split(":")
    return int(h) * 60 + int(m)


def _sign_no(d: dict, sign: str) -> int:
    return int((d["signs"].get(sign) or {}).get("number", 0))


# ====================================================================== KIT-01 (spec 9 п. 6)

SIDES = ("N", "E", "S", "W")
DELTA = {"N": (-1, 0), "E": (0, 1), "S": (1, 0), "W": (0, -1)}
OPP = {"N": "S", "S": "N", "E": "W", "W": "E"}


def tile_sides(kind: str, rot: int) -> set:
    """S = «│» (N,S), C = «└» (N,E); rot — quarter turns clockwise."""
    base = ("N", "S") if kind == "S" else ("N", "E")
    return {SIDES[(SIDES.index(s) + rot) % 4] for s in base}


def parse_cell(key: str) -> tuple[int, int]:
    m = re.match(r"r(\d+)c(\d+)$", key)
    return int(m.group(1)), int(m.group(2))


def wiring_paths(v: dict) -> list[list]:
    """Every path of tiles from the battery to the bell (each tile on the path in a rotation that joins its entry and
    exit; fixed tiles only in their own rotation). [(cell, rot)] per path."""
    rows, cols = v["grid"]
    tiles = {parse_cell(k): (t[0], int(t[1])) for k, t in (v.get("tiles") or {}).items()}
    fixed = {parse_cell(k) for k in v.get("fixed", []) or []}
    src = (int(v["source"]["row"]), 1 if v["source"]["side"] == "W" else cols)
    src_side = v["source"]["side"]
    sink = (int(v["sink"]["row"]), cols if v["sink"]["side"] == "E" else 1)
    sink_side = v["sink"]["side"]
    out: list[list] = []

    def walk(cell, entry, seen, path):
        if cell not in tiles or cell in seen:
            return
        kind, rot0 = tiles[cell]
        rots = [rot0] if cell in fixed else range(4)
        for r in rots:
            s = tile_sides(kind, r)
            if entry not in s:
                continue
            ex = next(iter(s - {entry}))
            step = path + [(cell, r)]
            if cell == sink and ex == sink_side:
                out.append(step)
            dr, dc = DELTA[ex]
            nxt = (cell[0] + dr, cell[1] + dc)
            if 1 <= nxt[0] <= rows and 1 <= nxt[1] <= cols:
                walk(nxt, OPP[ex], seen | {cell}, step)

    walk(src, src_side, frozenset(), [])
    return out


def check_kit01(d: dict, rep) -> None:
    for prof in d["values"]:
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-KIT-01", lvl)
            if not v.get("grid"):
                continue
            w = f"values/{prof}.yaml PZ-KIT-01 {lvl}"
            paths = wiring_paths(v)
            cells = {tuple(c for c, _ in p) for p in paths}
            if len(cells) != 1:
                if prof == "test":
                    rep.err(f"{w}: solver finds {len(cells)} paths battery → bell (must be exactly one)")
                else:
                    rep.warn(f"{w}: solver finds {len(cells)} paths (release values — pick with the solver)")
                continue
            path = paths[0]
            sol = {parse_cell(k): int(r) for k, r in (v.get("solution") or {}).items()}
            if set(sol) != {c for c, _ in path}:
                rep.err(f"{w}: solution cells {sorted(sol)} ≠ the solver path {[c for c, _ in path]}")
            tiles = {parse_cell(k): t[0] for k, t in v["tiles"].items()}
            for c, r in path:
                if c in sol and tile_sides(tiles[c], sol[c]) != tile_sides(tiles[c], r):
                    rep.err(f"{w}: solution rotation of r{c[0]}c{c[1]} does not join the path")
            for k in v.get("fixed", []) or []:
                if k not in v["tiles"]:
                    rep.err(f"{w}: fixed {k} is not a tile")
            n = len(path)
            want = {"easy": 5, "normal": 9, "hard": 11}[lvl]
            if prof == "test" and n != want:
                rep.err(f"{w}: path of {n} tiles, spec 5.12: {want}")


# ====================================================================== KIT-02 (spec 9 п. 11)

def check_kit02(d: dict, rep) -> None:
    for prof in d["values"]:
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-KIT-02", lvl)
            if not v.get("rows"):
                continue
            w = f"values/{prof}.yaml PZ-KIT-02 {lvl}"
            prices = dict(v.get("prices") or {})
            fees = v.get("post_fees") or {}
            note = v.get("price_note")
            spent = sum(int(r[3]) for r in v["rows"])
            if v.get("totals_written"):
                tw = v["totals_written"]
                if int(tw["spent"]) != spent or int(tw["left"]) != int(v["weekly_cash"]) - spent:
                    rep.err(f"{w}: totals_written {tw} ≠ rows {spent} / {int(v['weekly_cash']) - spent}")
            else:
                purse = v.get("purse") or {}
                cash = int(purse.get("notes10", 0)) * 10 + int(purse.get("coins1", 0))
                if cash != int(v["weekly_cash"]) - spent:
                    rep.err(f"{w}: purse {cash} ≠ weekly_cash − rows = {int(v['weekly_cash']) - spent}")
            odd = []
            for r in v["rows"]:
                date, item, qty, total = r[0], r[1], int(r[2]), int(r[3])
                if item.startswith("post_"):
                    kind = item[5:]
                    unit = fees.get("letter" if kind == "letter_mark" else kind)
                else:
                    unit = prices.get(item)
                    if note and item == note["item"] and _day(date) >= _day(note["from"]):
                        unit = note["new"]
                if unit is None or unit * qty != total:
                    odd.append(item)
            ans = (v.get("answer") or {}).get("line") or []
            if odd != list(ans):
                rep.err(f"{w}: rows that differ from the tariff {odd} ≠ answer.line {ans}")
            env = int(v.get("envelope", 0))
            if env in set(prices.values()) | set(fees.values()):
                rep.err(f"{w}: envelope {env} equals a price or a fee")
            rec = v.get("post_318") or {}
            row = next((r for r in v["rows"] if r[1] in ans), None)
            if row and int(rec.get("declared", 0)) + int(rec.get("fee", 0)) != int(row[3]):
                rep.err(f"{w}: post_318 declared + fee ≠ the row {row[3]}")
            # spec v2.0 5.2: step 1 «Касса» — the number to type is what is left by the book
            till = ((v.get("answer") or {}).get("till") or {})
            till = till.get(lvl) if isinstance(till, dict) else till
            if till is not None and int(till) != int(v["weekly_cash"]) - spent:
                rep.err(f"{w}: answer.till {till} ≠ weekly_cash − rows = {int(v['weekly_cash']) - spent}")
            steps = v.get("steps") or []
            batch = (v.get("batch") or {}).get(lvl) or []
            want_steps = list(steps) + (["diff"] if lvl in ((v.get("diff_input") or {}).get("levels") or []) else [])
            if sorted(x for b in batch for x in b) != sorted(want_steps):
                rep.err(f"{w}: batch {batch} does not cover the steps {steps}")
            if lvl != "easy" and len(batch) >= len(steps):
                rep.err(f"{w}: normal / hard check the line and the receipt in one batch (no step-by-step answer)")


def _day(s: str) -> int:
    m = re.match(r"(\d+)", str(s))
    return int(m.group(1)) if m else 0


# ====================================================================== LIV-01 (spec 9 п. 3)

def rot_edges(e: list, r: int) -> list:
    """Edges [top, right, bottom, left] of a tile turned r quarter turns clockwise."""
    r %= 4
    return [e[(i - r) % 4] for i in range(4)]


def check_liv01(d: dict, rep) -> None:
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-LIV-01", lvl)
        w = f"values PZ-LIV-01 {lvl}"
        edges = v.get("edges") or {}
        layout = v.get("layout") or {}
        gaps = v.get("gaps") or []
        tiles = {s: edges[s] for s in gaps if s in edges}         # the tile of a socket has the socket's edges
        if v.get("shard"):
            tiles["_shard"] = v["shard"]["edges"]
        rots = range(4) if lvl == "hard" else [0]
        for t, te in tiles.items():
            fits = [(s, r) for s in gaps for r in rots if rot_edges(te, r) == edges[s]]
            if t == "_shard":
                if fits:
                    rep.err(f"{w}: the shard fits {fits} (must fit nowhere)")
            elif len(fits) != 1:
                rep.err(f"{w}: tile of {t} fits {fits} (must be exactly one socket, one rotation)")
        for sock, sign in layout.items():
            side = (d["signs"].get(sign) or {}).get("side")
            if side != sock:
                rep.err(f"{w}: {sign} in {sock}, signs.yaml side {side}")
            if sock not in gaps:
                rep.err(f"{w}: sign socket {sock} is not a gap")
        smooth = set(v.get("smooth") or [])
        if set(gaps) != set(layout) | smooth:
            rep.err(f"{w}: gaps {gaps} ≠ sign sockets + smooth {sorted(set(layout) | smooth)}")


# ====================================================================== LIV-02 (spec 9 п. 2, 4)

def box_code(d: dict, v: dict) -> str:
    return "".join(str(_sign_no(d, v["s2_signs"][a])) for a in v["s2_arrows"])


def box_wrong_codes(d: dict, v: dict) -> dict:
    """Codes a player may set by mistake (spec v2.0 5.4): the shift order of stage 1 (by the dots), the dots of the
    walls the arrows look at. The v1.0.1 «walk round the walls» rule is gone: a repeated digit rules it out."""
    signs = v["s2_signs"]
    n = len(v["s2_arrows"])
    order = sorted(v["s1_dots"], key=lambda k: v["s1_dots"][k])
    shift = "".join(str(_sign_no(d, signs[w])) for w in order if w in signs)
    return {"shift": shift[:n], "dots": "".join(str(v["s1_dots"].get(a, "")) for a in v["s2_arrows"])}


def parse_rc(cell: str) -> tuple[int, int]:
    m = re.match(r"r(\d+)c(\d+)$", str(cell))
    if not m:
        raise ValueError(cell)
    return int(m.group(1)), int(m.group(2))


def rot_cell(cell: str, rotation: int, n: int) -> str:
    """A cell of the photo (rRcC, 1-based, n×n base) → the flower Clara presses when the photo shows the box turned
    `rotation`° (spec v2.0-H.3 п. 5: 180° → (n+1−r, n+1−c); 90° → (n+1−c, r); 270° → (c, n+1−r))."""
    r, c = parse_rc(cell)
    k = (rotation // 90) % 4
    for _ in range(k):
        r, c = n + 1 - c, r
    return f"r{r}c{c}"


def _cells_map(cells, f) -> list:
    return sorted(f(c) for c in cells)


def box_s3_decoys(v: dict) -> dict:
    """Wrong readings of the photo: without turning, turned the other way; the answer pair turned 180° and mirrored."""
    rot = int(v.get("s3_rotation", 0))
    n = int((v.get("s3_grid") or [3, 3])[0])
    photo = list((v.get("s3_photo") or {}).values())
    target = sorted(v.get("s3_target") or [])
    out = {}
    if rot % 360:
        out["unrotated"] = sorted(photo)
    if rot % 180:
        out["other_way"] = _cells_map(photo, lambda c: rot_cell(c, -rot % 360, n))
    out["rot180"] = _cells_map(target, lambda c: rot_cell(c, 180, n))
    out["mirror_lr"] = _cells_map(target, lambda c: "r%dc%d" % (parse_rc(c)[0], n + 1 - parse_rc(c)[1]))
    out["mirror_tb"] = _cells_map(target, lambda c: "r%dc%d" % (n + 1 - parse_rc(c)[0], parse_rc(c)[1]))
    return out


def check_liv02(d: dict, rep) -> None:
    """spec v2.0-H.3 п. 5."""
    for prof in d["values"]:
        base = [str(x) for x in (_v(d, prof, "IT-OWL", "normal").get("owl_base_signs") or [])]
        base_code = "".join(str(_sign_no(d, s)) for s in base[:2]) if base else ""
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-LIV-02", lvl)
            if not v.get("s2_signs"):
                continue
            w = f"values/{prof}.yaml PZ-LIV-02 {lvl}"
            code = str(v.get("code", ""))
            if box_code(d, v) != code:
                rep.err(f"{w}: code {code} ≠ arrows → walls → signs → numbers = {box_code(d, v)}")
            if base_code and code.startswith(base_code):
                rep.err(f"{w}: code {code} starts like the owl's base {base[:2]} = {base_code}")
            for name, wc in box_wrong_codes(d, v).items():
                if wc == code:
                    rep.err(f"{w}: code {code} equals the {name} reading")
            arrows = list(v["s2_arrows"])
            if lvl != "easy" and len(set(arrows)) == len(arrows):
                rep.err(f"{w}: no wall is looked at twice (normal / hard need a repeated digit)")
            for a in arrows:
                if a not in v["s2_signs"]:
                    rep.err(f"{w}: arrow to {a} — no sign under that wall")
            dirs = v.get("s1_dirs") or {}
            if sorted(dirs) != sorted(v.get("s1_dots") or {}):
                rep.err(f"{w}: s1_dirs walls {sorted(dirs)} ≠ s1_dots walls {sorted(v.get('s1_dots') or {})}")
            if lvl != "easy" and v.get("s1_check_at") not in ("end",):
                rep.err(f"{w}: s1_check_at must be end on normal / hard (no step-by-step answer)")
            words = (v.get("max_dots_words") or {}).get(lvl) or {}
            if not words.get("ru") or not words.get("en"):
                rep.err(f"{w}: max_dots_words.{lvl} ru/en missing")
            rot = int(v.get("s3_rotation", 0))
            grid = v.get("s3_grid") or [3, 3]
            n = int(grid[0])
            photo = v.get("s3_photo") or {}
            target = sorted(v.get("s3_target") or [])
            try:
                got = sorted(rot_cell(c, rot, n) for c in photo.values())
            except ValueError as e:
                rep.err(f"{w}: s3 cell {e} is not rRcC")
                continue
            if got != target:
                rep.err(f"{w}: s3_target {target} ≠ s3_photo turned by {rot}° = {got}")
            for c in target:
                r, cc = parse_rc(c)
                if not (1 <= r <= n and 1 <= cc <= int(grid[1])):
                    rep.err(f"{w}: s3_target {c} outside the {grid} base")
            if bool(v.get("s3_pair")) != (len(target) == 2):
                rep.err(f"{w}: s3_pair {v.get('s3_pair')} but {len(target)} target cells")
            if len(target) == 2:
                for name, alt in box_s3_decoys(v).items():
                    if alt == target:
                        rep.err(f"{w}: the stage 3 pair equals the {name} reading")


# ====================================================================== DIN-01 (spec 9 п. 5)

RING_ORDER = ("outer", "middle", "inner")


def rings_reachable(v: dict) -> bool:
    """With the pins, can the window show the target? (BFS over ring positions, one click at a time.)"""
    n = len(v["rings"]["outer"])
    target = tuple(int(t) % n for t in v["target"])
    start = (0, 0, 0)
    seen = {start}
    q = [start]
    while q:
        cur = q.pop()
        if cur == target:
            return True
        for i, ring in enumerate(RING_ORDER):
            for step in (1, -1):
                nxt = list(cur)
                nxt[i] = (nxt[i] + step) % n
                for ln in v.get("links") or []:
                    if ln["drive"] == ring:
                        j = RING_ORDER.index(ln["driven"])
                        nxt[j] = (nxt[j] + step * int(ln.get("dir", 1))) % n
                t = tuple(nxt)
                if t not in seen:
                    seen.add(t)
                    q.append(t)
    return False


def check_din01(d: dict, rep) -> None:
    for prof in d["values"]:
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-DIN-01", lvl)
            if not v.get("rings"):
                continue
            w = f"values/{prof}.yaml PZ-DIN-01 {lvl}"
            tarn = (v.get("tarn_cup") or {}).get(lvl) or []
            got = [v["rings"][r][int(t)] for r, t in zip(RING_ORDER, v["target"])]
            if got != tarn:
                rep.err(f"{w}: target shows {got} ≠ Tarn's cup {tarn}")
            for r, motif in zip(RING_ORDER, tarn):
                if v["rings"][r].count(motif) != 1:
                    rep.err(f"{w}: motif {motif} is {v['rings'][r].count(motif)}× on the {r} ring")
            for cup in v.get("cups") or []:
                if cup is not None and list(cup) == list(tarn):
                    rep.err(f"{w}: a cup on the shelf has Tarn's border")
            if [int(t) % len(v["rings"]["outer"]) for t in v["target"]] == [0, 0, 0]:
                rep.err(f"{w}: the start already shows the target")
            if not rings_reachable(v):
                rep.err(f"{w}: the target cannot be reached with the pins {v.get('links')}")


# ====================================================================== STUDY-02 (spec 9 п. 7)

def automaton_ok(order: tuple, v: dict) -> bool:
    seq = v["sequence"]
    for pos in v.get("visible", []) or []:
        if order[int(pos) - 1] != seq[int(pos) - 1]:
            return False
    for rule in v.get("rules", []) or []:
        if not _rule_ok(rule, order):
            return False
    return True


def _rule_ok(rule: str, order: tuple) -> bool:
    if "<" in rule:
        a, b = rule.split("<")
        return order.index(a) < order.index(b)
    a, n = rule.split("=")
    return order.index(a) == int(n) - 1


def check_study02(d: dict, rep) -> None:
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-STUDY-02", lvl)
        w = f"values PZ-STUDY-02 {lvl}"
        seq = tuple(v.get("sequence") or [])
        if not seq:
            rep.err(f"{w}: no sequence")
            continue
        ok = [p for p in itertools.permutations(seq) if automaton_ok(p, v)]
        if ok != [seq]:
            rep.err(f"{w}: {len(ok)} orders fit the sketch (must be exactly the answer)")
        if v.get("false_rule") and _rule_ok(v["false_rule"], seq):
            rep.err(f"{w}: false_rule {v['false_rule']} holds for the answer")
        want = {"easy": 4, "normal": 6, "hard": 7}[lvl]
        if len(seq) != want:
            rep.err(f"{w}: {len(seq)} steps, spec 5.8: {want}")


# ====================================================================== HALL-01 (spec 9 п. 8, 12)

def check_hall01(d: dict, rep) -> None:
    for prof in d["values"]:
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-HALL-01", lvl)
            if "bob_marks" not in v:
                continue
            w = f"values/{prof}.yaml PZ-HALL-01 {lvl}"
            if not 1 <= int(v["bob_target"]) <= int(v["bob_marks"]):
                rep.err(f"{w}: bob_target {v['bob_target']} outside 1…{v['bob_marks']}")
            if v.get("wheel_target") is not None and v["wheel_target"] not in v.get("wheels", []):
                rep.err(f"{w}: wheel_target not among the wheels")
            if (v.get("anchor_target") or {}).get("id") not in v.get("anchors", []):
                rep.err(f"{w}: anchor_target not among the anchors")
            if v.get("spring_target") is not None and v["spring_target"] not in v.get("springs", []):
                rep.err(f"{w}: spring_target not among the springs")
            stop = _hm(v["stopped_at"])
            nxt = (stop // 60 + 1) * 60
            if _hm(v["shown_after_start"]) != nxt % (12 * 60) and _hm(v["shown_after_start"]) != nxt:
                rep.err(f"{w}: shown_after_start {v['shown_after_start']} is not the next full hour after {v['stopped_at']}")
            for t in (v["stopped_at"], v["shown_after_start"]):
                if _hm(t) % 720 in {_hm(x) % 720 for x in ("05:20", "09:40")}:
                    rep.err(f"{w}: the hall clock shows a forbidden time {t}")
            if sorted(v.get("dial_windows", {}).keys()) != [10, 11, 12]:
                rep.err(f"{w}: dial_windows must be 10, 11, 12")
        # spec v2.0-H.3 п. 8
        top = (d["values"].get(prof) or {}).get("PZ-HALL-01") or {}
        slots = top.get("stage_slots") or {}
        lists = {"bob": None, "wheel": "wheels", "anchor": "anchors", "fork": "forks", "spring": "springs"}
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-HALL-01", lvl)
            w = f"values/{prof}.yaml PZ-HALL-01 {lvl}"
            for stage in v.get("stages") or []:
                if stage not in slots:
                    rep.err(f"{w}: stage {stage} has no stage_slots")
                    continue
                for sl in slots[stage]:
                    lst = lists.get(sl)
                    if not lst:
                        continue
                    tgt = v.get(f"{sl}_target")
                    tgt = tgt.get("id") if isinstance(tgt, dict) else tgt
                    if lvl == "easy" and not v.get(lst):
                        continue                 # easy: the slot is fixed (no choice)
                    if tgt not in (v.get(lst) or []):
                        rep.err(f"{w}: slot {sl} of stage {stage}: target {tgt} not among {lst}")
            if lvl == "hard":
                pas = top.get("passport") or {}
                need = {"bob_target": "bob_mark_from_bottom", "anchor_span": "anchor_span_teeth"}
                for sm in v.get("door_smudged") or []:
                    if need.get(sm, sm) not in pas:
                        rep.err(f"{w}: door_smudged {sm} has no line in passport")
                if pas.get("bob_mark_from_bottom") is not None and int(pas["bob_mark_from_bottom"]) != int(v["bob_target"]):
                    rep.err(f"{w}: passport bob mark {pas['bob_mark_from_bottom']} ≠ bob_target {v['bob_target']}")
        note_hard = ((_v(d, prof, "PZ-STUDY-02", "hard").get("note_back") or {}).get("hard")
                     if isinstance(_v(d, prof, "PZ-STUDY-02", "hard").get("note_back"), dict) else None)
        # v2.0.1: the hard «Голос» — the note's order with the passport's holes
        dial = ((top.get("passport") or {}).get("dial")) or top.get("winding") or {}
        ans = top.get("voice_answer_hard")
        if ans and dial:
            want = [f"wind_hole_{dial['strike_hole']}", f"wind_hole_{dial['going_hole']}", "release_strike_stop", "minute_to_12"]
            if list(ans) != want:
                rep.err(f"values/{prof}.yaml PZ-HALL-01: voice_answer_hard {ans} ≠ strike, going, stop, minute = {want}")


# ====================================================================== STUDY-03 (spec 9 п. 9)

DAY_WORDS = {17: ("семнадцат", "seventeenth")}


def check_study03(d: dict, rep) -> None:
    v = _v(d, "test", "PZ-STUDY-03", "hard")
    for key in (v.get("strings") or {}).values():
        s = d["strings"].get(key) or {}
        if not s.get("ru") or not s.get("en"):
            rep.err(f"PZ-STUDY-03: string {key} needs RU and EN")
    day = int(v.get("notary_day", 0))
    card = d["strings"].get("card.cl_notary_note") or {}
    main = d["strings"].get((v.get("strings") or {}).get("notary", "")) or {}
    for lang in ("ru", "en"):
        if str(day) not in str(card.get(lang, "")) and "{notary_day}" not in str(card.get(lang, "")):   # M-11: values/text_params.yaml
            rep.err(f"PZ-STUDY-03: card.cl_notary_note ({lang}) does not name day {day}")
        word = DAY_WORDS.get(day, ("", ""))[0 if lang == "ru" else 1]
        if word and word not in str(main.get(lang, "")).lower():
            rep.err(f"PZ-STUDY-03: doc.notary.main ({lang}) does not name day {day}")
    blot = v.get("blot")
    if blot:
        words = {"as_agreed": ("как условились", "as agreed")}.get(blot.get("over"))
        if not words or words[0] not in main.get("ru", "") or words[1] not in main.get("en", ""):
            rep.err(f"PZ-STUDY-03 hard: the blotted words {blot} are not in the key line")


# ====================================================================== CASE-01 (spec 9 п. 10)

CHIP_TYPES_CLUE = ("clue",)


def case_chips(d: dict, lvl: str) -> dict:
    """{type: {chip: source}} of the report on a level (values PZ-CASE-01.all.chips; type clue = the clue cards)."""
    a = _v(d, "test", "PZ-CASE-01", lvl)
    out: dict = {}
    for t, chips in (a.get("chips") or {}).items():
        for chip, src in chips.items():
            if isinstance(src, dict):
                if lvl not in (src.get("levels") or LEVELS):
                    continue
                src = src.get("from")
            out.setdefault(t, {})[str(chip)] = str(src)
    return out


def case_blanks(v: dict, lvl: str) -> list:
    """[(paragraph, sentence, blank)] of the report on a level; blank = {type, answer: [..]} (rain — both branches)."""
    rep_cfg = v.get("report") or {}
    blanks = v.get("blanks") or {}
    out = []
    for par in rep_cfg.get("paragraphs") or []:
        for snt in rep_cfg.get(f"{par}_sentences") or ([k for k in (blanks.get(par) or {})] if par == "p2" else []):
            b = (blanks.get(par) or {}).get(snt)
            if b is None:
                out.append((par, snt, None))
                continue
            if "type" not in b:                      # rain: one blank per branch
                for br, bb in b.items():
                    out.append((par, f"{snt}.{br}", bb))
                continue
            out.append((par, snt, b))
    if blanks.get("verdict"):
        out.append(("verdict", "verdict", blanks["verdict"]))
    return out


def _answers(b: dict, lvl: str) -> list:
    a = b.get("answer")
    if isinstance(a, dict):
        a = a.get(lvl) or []
    return [str(x) for x in (a or [])]


def check_case01(d: dict, rep) -> None:
    """spec v2.0-H.3 п. 7 (the two-stage board: versions → report)."""
    strings, lines = d["strings"], d["lines"]
    known = set(d["clues"]) | set(d.get("documents", {})) | set(d["nodes"])
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-CASE-01", lvl)
        w = f"values PZ-CASE-01 {lvl}"
        vdef = v.get("versions_def") or {}
        for who in v.get("versions") or []:
            ver = vdef.get(who)
            if not ver:
                rep.err(f"{w}: version {who} has no versions_def")
                continue
            wrong = ver.get("wrong")
            if wrong not in (ver.get("phrases") or []):
                rep.err(f"{w}: {who}: the wrong phrase {wrong} is not one of its phrases")
            for ph in ver.get("phrases") or []:
                if f"pz.case01.ver.{who.lower()}.{ph}" not in strings:
                    rep.err(f"{w}: string pz.case01.ver.{who.lower()}.{ph} missing")
            if ver.get("line") not in lines:
                rep.err(f"{w}: {who}: line {ver.get('line')} missing")
            if ver.get("topic") not in d["nodes"]:
                rep.err(f"{w}: {who}: topic {ver.get('topic')} is not a progression node")
            for c in ver.get("refute") or []:
                if c not in d["clues"]:
                    rep.err(f"{w}: {who}: refute {c} is not a clue card")
            for c in (ver.get("two_step") or {}).get("combine") or []:
                if c not in d["clues"]:
                    rep.err(f"{w}: {who}: two_step {c} is not a clue card")
            for ph, fact in (ver.get("true_trap") or {}).items():
                if ph == wrong:
                    rep.err(f"{w}: {who}: the true trap {ph} is the wrong phrase")
                if fact not in strings:
                    rep.err(f"{w}: {who}: the true trap fact {fact} has no string")
        chips = case_chips(d, lvl)
        by_par: dict = {}
        for par, snt, b in case_blanks(v, lvl):
            if b is None:
                rep.err(f"{w}: sentence {par}.{snt} has no blank")
                continue
            t = b.get("type")
            ans = _answers(b, lvl)
            if not ans:
                rep.err(f"{w}: blank {par}.{snt} has no answer")
            for a in ans:
                if t == "clue":
                    if a not in d["clues"]:
                        rep.err(f"{w}: blank {par}.{snt}: answer {a} is not a clue card")
                elif a not in (chips.get(t) or {}):
                    rep.err(f"{w}: blank {par}.{snt}: answer {a} is not a {t} chip on this level")
                else:
                    src = chips[t][a]
                    if src != "always" and src not in known:
                        rep.err(f"{w}: chip {t}.{a}: source {src} is not in the world")
            base = snt.split(".")[0]
            if f"pz.case01.s.{('rain_' + snt.split('.')[1]) if base == 'rain' else base}" not in strings:
                rep.err(f"{w}: string for sentence {par}.{snt} missing (pz.case01.s.*)")
            by_par.setdefault((par, t), []).append((snt, set(ans)))
        for (par, t), lst in by_par.items():
            if t == "clue":
                continue
            for i, (s1, a1) in enumerate(lst):
                for s2, a2 in lst[i + 1:]:
                    if a1 & a2:
                        rep.err(f"{w}: {par}: blanks {s1} and {s2} share the answer {sorted(a1 & a2)}")
        for t, cs in chips.items():
            for chip in cs:
                if t not in ("time",) and f"pz.case01.chip.{chip}" not in strings:
                    rep.err(f"{w}: string pz.case01.chip.{chip} missing")
        rb = v.get("rain_branch") or {}
        if not rb.get("tape_if_owned") or not rb.get("else"):
            rep.err(f"{w}: rain_branch must name both branches of F-I-3")
        if lvl != "easy" and v.get("check") not in ("per_paragraph", "whole_report"):
            rep.err(f"{w}: check {v.get('check')}")
    for k in ("pz.case01.object", "pz.case01.certify", "pz.case01.check", "pz.case01.stamp", "pz.case01.versions",
              "pz.case01.report", "pz.case01.not_asked", "nb.chapter1.title", "pz.confidence"):
        if k not in strings:
            rep.err(f"PZ-CASE-01: string {k} missing")
    for ln in ("FB-CASE01-T1", "FB-CASE01-T2", "FB-CASE01-T3", "FB-CASE01-T5", "FB-CASE01-T6", "FB-CASE01-P1",
               "FB-CASE01-P3", "FB-CASE01-N", "FB-CASE01-R", "FB-CONF-RESET", "FB-CONF-RESET-2", "LOGIC-CASE-01"):
        if ln not in lines:
            rep.err(f"PZ-CASE-01: line {ln} missing")


# ====================================================================== LIV-03 (spec v2.0 5.5, H.3 п. 9)

LIV03_COUNT = {"easy": 5, "normal": 8, "hard": 12}


def check_liv03(d: dict, rep) -> None:
    lay = ((d.get("layouts") or {}).get("PZ-LIV-03") or {}).get("diffs") or {}
    key = _v(d, "test", "PZ-LIV-03", "normal").get("key")
    missing = set()
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-LIV-03", lvl)
        w = f"values PZ-LIV-03 {lvl}"
        diffs = v.get("diffs") or []
        if len(diffs) != LIV03_COUNT[lvl]:
            rep.err(f"{w}: {len(diffs)} differences, spec says {LIV03_COUNT[lvl]}")
        if key not in diffs:
            rep.err(f"{w}: the main difference {key} is not among the diffs")
        for df in v.get("logical") or []:
            if df not in diffs:
                rep.err(f"{w}: logical {df} is not among the diffs")
        for df in diffs:
            if df not in lay:
                missing.add(df)
    if missing:
        # programmer A adds the new places with the readable workshop photo (spec 5.5 v2); until then the screen
        # skips them — reported, not a build stop while A's art is in progress
        rep.warn(f"PZ-LIV-03: differences without a place in puzzles/layouts.yaml (programmer A): {sorted(missing)}")


# ====================================================================== LIV-03 renders (owner notes v3 21)

def liv03_rects_and_check(d: dict, rep) -> None:
    """The tap zone of each difference = its own rectangle (from A's ID passes, art_src/ids/photo_workshop_*_id.png:
    the object's pixels in the original or the copy). The build checks the renders: inside every difference's
    rectangle the original and the copy differ visibly; outside all of them the two photos match. Result →
    d["liv03_rects"] {level: {diff: [x, y, w, h] in fractions}} and d["liv03_render_check"] (failures, for A)."""
    try:
        import numpy as np
        from PIL import Image
    except ImportError:
        rep.warn("LIV-03 render check skipped: numpy / PIL missing")
        return
    game = _DATA_DIR[0].parent
    ids_dir = game / "art_src" / "ids"
    orig_p = game / "assets" / "cu" / "photo_workshop_orig.jpg"
    if not (ids_dir / "photo_workshop_orig_id.json").exists() or not orig_p.exists():
        rep.warn("LIV-03 render check skipped: renders or ID passes missing")
        return
    import json as _json
    orig = np.asarray(Image.open(orig_p).convert("L"), dtype=np.float32)
    h, w = orig.shape
    id_o = np.asarray(Image.open(ids_dir / "photo_workshop_orig_id.png").convert("RGB"))
    out, fails = {}, []
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-LIV-03", lvl)
        same = set(v.get("pixels_same") or [])
        bad = sorted((same & set(v.get("diffs") or [])) - set(v.get("logical") or []))
        if lvl == "hard" and same - set(v.get("diffs") or []):
            bad += sorted(same - set(v.get("diffs") or []))
        if bad:
            rep.err(f"values PZ-LIV-03.{lvl}: pixels_same {bad} — only a logical difference may look the same")
        copy_p = game / "assets" / "cu" / f"photo_workshop_copy_{lvl}.jpg"
        meta_p = ids_dir / f"photo_workshop_copy_{lvl}_id.json"
        if not copy_p.exists() or not meta_p.exists():
            continue
        cols = _json.loads(meta_p.read_text())["ids"]
        id_c = np.asarray(Image.open(ids_dir / f"photo_workshop_copy_{lvl}_id.png").convert("RGB"))
        copy = np.asarray(Image.open(copy_p).convert("L"), dtype=np.float32)
        diff = np.abs(orig - copy)
        inside = np.zeros((h, w), dtype=bool)
        rects = {}
        for df in v.get("diffs") or []:
            c = cols.get(df)
            if c is None:
                fails.append(f"{lvl}: {df} has no colour in the ID pass")
                continue
            m = np.all(id_o == c, axis=-1) | np.all(id_c == c, axis=-1)
            ys, xs = np.nonzero(m)
            if xs.size == 0:
                fails.append(f"{lvl}: {df} is not in the ID passes")
                z = (((d.get("layouts") or {}).get("PZ-LIV-03") or {}).get("diffs") or {}).get(df)
                if z:                                   # the layouts.yaml circle as its box, until the ID pass has it
                    r, rh = float(z["r"]), float(z["r"]) * w / h
                    rects[df] = [round(float(z["x"]) - r, 4), round(float(z["y"]) - rh, 4), round(2 * r, 4), round(2 * rh, 4)]
                continue
            x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
            pad = 6
            x0, y0, x1, y1 = max(0, x0 - pad), max(0, y0 - pad), min(w, x1 + pad), min(h, y1 + pad)
            inside[y0:y1, x0:x1] = True
            rects[df] = [round(x0 / w, 4), round(y0 / h, 4), round((x1 - x0) / w, 4), round((y1 - y0) / h, 4)]
            score = float((diff[y0:y1, x0:x1] > 24).mean())
            if df in same:
                continue                                # «logical»: the same pixels by design (QA full-run r1 Н-6)
            if score < 0.04:
                fails.append(f"{lvl}: {df} — no visible change inside its zone ({score:.1%} of pixels differ)")
        outside = float((diff[~inside] > 40).mean()) if (~inside).any() else 0.0
        if outside > 0.002:
            fails.append(f"{lvl}: {outside:.2%} of the pixels outside the differences differ")
        out[lvl] = rects
    d["liv03_rects"] = out
    d["liv03_render_check"] = fails
    if fails:
        # A's renders (art pilot in progress): reported, the build goes on; the list goes to the director
        rep.warn("LIV-03 renders: " + "; ".join(fails))


# ====================================================================== times (spec 9 п. 12)

def check_times(d: dict, rep) -> None:
    for prof in d["values"]:
        bus = _v(d, prof, "SNAP-BUS-SCHEDULE", "normal")
        if not bus.get("to_gate"):
            continue
        w = f"values/{prof}.yaml SNAP-BUS-SCHEDULE"
        last = max(_hm(t) for t in bus["to_gate"])
        gate_night = _hm("23:10") if prof == "test" else _hm("23:25")
        if prof == "test" and last < _hm("23:20"):
            rep.err(f"{w}: the last bus to the gate {last // 60}:{last % 60:02d} is before 23:20")
        if last <= gate_night:
            rep.err(f"{w}: the last bus to the gate is not later than the gate mark")
        seen = _hm(bus["felix_seen"])
        rain = _hm(str(((_v(d, prof, "CL-RAIN", "normal") or {}).get("rain_start")) or "23:15")) \
            if prof == "test" else _hm("23:40")
        rain = _hm("23:15") if prof == "test" else rain
        if seen < last or seen <= rain:
            rep.err(f"{w}: felix_seen must be ≥ the last bus and after the rain start")
        eve = [_hm(t) for t in bus["to_town"] if 5 <= _hm(t) - _hm("19:45") <= 10]
        if not eve:
            rep.err(f"{w}: no evening bus to town 5–10 min after 19:45")
        target = str(_v(d, prof, "PZ-GATE-03", "normal").get("target_time", "09:40"))
        fair = str(_v(d, prof, "DOC-CLIP-001", "normal").get("found_at", "17:20"))
        forbidden = {_hm(target) % 720, _hm(fair) % 720, _hm("05:20") % 720}
        times = list(bus["to_town"]) + list(bus["to_gate"])
        times.append(_v(d, prof, "CL-BARREL", "normal").get("emptied", "20:00"))
        led = _v(d, prof, "DOC-MARTHA-LEDGER", "normal")
        times += [led.get("meter_time", "21:00"), led.get("barrel_time", "20:00")]
        for lvl in LEVELS:
            h = _v(d, prof, "PZ-HALL-01", lvl)
            times += [h.get("stopped_at", "00:00"), h.get("shown_after_start", "00:00")]
        for t in times:
            if _hm(t) % 720 in forbidden:
                rep.err(f"values/{prof}.yaml: time {t} equals a forbidden one (GATE-03 target, the fair, 05:20)")


# ====================================================================== world checks (spec 9 п. 14–19)

ROOM_WORDS = {"ru": ["холл", "коридор", "гостин", "столов", "кухн", "кабинет", "буфет", "камин", "щит", "полк",
                     "часы в холле", "напольн"],
              "en": ["hall", "corridor", "drawing room", "dining", "kitchen", "study", "dresser", "fireplace",
                     "bell board", "shelf"]}


def _all_actions(hs: dict):
    a = hs.get("action") or {}
    yield a
    for st in a.get("states", []) or []:
        yield st
    if isinstance(a.get("else"), dict):
        yield a["else"]
    for ch in a.get("children", []) or []:
        yield ch
        for st in ch.get("states", []) or []:
            yield st


def check_world(d: dict, rep, check_line, check_condition) -> None:
    for hid, hs in d["hotspots"].items():
        w = f"hotspot {hid}"
        if hs.get("badge") not in (None, "keyhole", "hand"):
            rep.err(f"{w}: badge must be keyhole / hand (spec 1.3)")
        check_condition(d, rep, hs.get("badge_until"), w)
        for a in _all_actions(hs):
            for k in ("line", "line_once"):
                check_line(d, rep, a.get(k), w)
            for ln in a.get("lines", []) or []:
                check_line(d, rep, ln, w)
            for ln in (a.get("line_by_level") or {}).values():
                check_line(d, rep, ln, w)
            for lw in a.get("lines_when", []) or []:
                check_line(d, rep, lw.get("line"), w)
                check_condition(d, rep, lw.get("when"), w)
            if a.get("when") is not None and "when" in a and a is not hs.get("action"):
                check_condition(d, rep, a.get("when"), w)
            pz = a.get("open_puzzle") or (a.get("puzzle") if a.get("kind") == "puzzle" else None)
            if pz and pz not in d["nodes"]:
                rep.err(f"{w}: unknown puzzle {pz}")
            for it in [a.get("item"), a.get("take")]:
                if it and it not in d["items"]:
                    rep.err(f"{w}: unknown item {it}")
            if a.get("kind") == "door_dialog" and a.get("dialog") not in (d.get("npcs") or {}).get("dialogs", {}):
                rep.err(f"{w}: unknown dialog {a.get('dialog')}")
            if a.get("document") and a["document"] not in d["documents"]:
                rep.err(f"{w}: unknown document {a['document']}")
            for ch in a.get("children", []) or []:
                if ch.get("children"):
                    rep.err(f"{w}: child {ch.get('id')} has children — nesting deeper than 2 (spec 9 п. 16)")
                for k in ("x", "y", "size"):
                    if not isinstance(ch.get(k), (int, float)) or not 0 < float(ch[k]) < 1:
                        rep.err(f"{w}: child {ch.get('id')}: {k} must be a share of the frame (0…1)")
                check_line(d, rep, ch.get("line"), w)
                if ch.get("on_first"):
                    eff = ch["on_first"]
                    check_line(d, rep, eff.get("line"), w)
                    for ln in eff.get("lines", []) or []:
                        check_line(d, rep, ln, w)
                    for g in eff.get("give", []) or []:
                        if g not in d["clues"] and g not in d["documents"] and g not in d["items"]:
                            rep.err(f"{w}: child {ch.get('id')} gives unknown {g}")
        # doors: 3 phrases (spec 9 п. 15)
        for a in _all_actions(hs):
            if a.get("kind") == "locked" and _zone2_hs(d, hid):
                n = (1 if a.get("line") else 0) + len(a.get("lines", []) or [])
                if n != 3:
                    rep.err(f"{w}: locked door has {n} phrases (spec 1.3: 3)")
    # the close-up button of a house puzzle names it (cu.open.<PZ>) — never zone 1's «Сравнить документы»
    for hid, hs in d["hotspots"].items():
        if not _zone2_hs(d, hid):
            continue
        for a in _all_actions(hs):
            pz = a.get("open_puzzle")
            if pz and f"cu.open.{pz}" not in d["strings"]:
                rep.err(f"hotspot {hid}: close-up button for {pz} needs the string cu.open.{pz}")
    for b in (d.get("slice2") or {}).get("boundary_exits", []) or []:
        lines = b.get("lines", []) or []
        if len(lines) != 3:
            rep.err(f"slice_02 boundary_exits {b.get('hotspot')}: {len(lines)} phrases (3)")
        for ln in lines:
            check_line(d, rep, ln, "slice_02 boundary_exits")
    # text_hard: no rooms and source objects (spec 9 п. 18)
    for gid, g in d["goals"].items():
        key = g.get("text_hard")
        if key and key in d["strings"]:
            for lang in ("ru", "en"):
                txt = str(d["strings"][key].get(lang, "")).lower()
                for word in ROOM_WORDS[lang]:
                    if word in txt:
                        rep.err(f"goal {gid}: text_hard ({lang}) names a place or source object «{word}»")
    # topics (spec 9 п. 14)
    n = d["nodes"].get("MARTHA.cups") or {}
    if not n.get("mirror"):
        rep.err("MARTHA.cups: the mandatory topic needs mirror copies in the world")
    if not (d["nodes"].get("VERONICA.notstroll") or {}).get("stays_until_heard"):
        rep.err("VERONICA.notstroll: must be stays_until_heard")
    topics = d.get("_topic_ids", set())
    for nid, node in d["nodes"].items():
        req = node.get("requires") or {}
        for coll in ("all_of", "clues", "items"):
            for dep in req.get(coll, []) or []:
                if dep in topics:
                    rep.err(f"node {nid}: requires topic {dep} (talks are never gates)")
    # the «Рядом» sources: check_v2 (v2.0-H.3 п. 3; values sources / node sources)
    # PIER-01 revision (spec 9 п. 19)
    pier = d["nodes"].get("PZ-PIER-01") or {}
    for c in ("CL-COAT-DRY", "CL-HAT"):
        if c not in d["clues"] or c not in (pier.get("unlocks") or []):
            rep.err(f"{c}: must exist and be given by PZ-PIER-01 (CASE-01 takes it)")
    hat = (d["strings"].get("card.cl_hat") or {}).get("ru", "")
    if hat != "Шляпа лежит на пальто, тоже сухая":
        rep.err(f"card.cl_hat «{hat}» ≠ the bible 6.8 text")


def _zone2_hs(d: dict, hid: str) -> bool:
    vp = (d["hotspots"].get(hid) or {}).get("vp")
    return house_vp(d, vp) if vp else False


# ====================================================================== zone graph (spec 2.2, 9 п. 13)

def _gains_of_effects(eff: dict | None, lvl: str) -> tuple[set, set]:
    items, other = set(), set()
    if not eff:
        return items, other
    for g in eff.get("give", []) or []:
        (items if g.startswith("IT-") else other).add(g)
    for f in eff.get("set", []) or []:
        other.add(f)
    snap = eff.get("autosnap")
    if isinstance(snap, dict):
        s = snap.get("all", snap.get(lvl))
        if s:
            other.add(s)
    return items, other


def world_gains(d: dict, lvl: str) -> dict:
    """{vp: (items, other)} — what looking around a viewpoint gives without a puzzle (pickups, cards, documents, flags)."""
    out: dict = {}
    for hid, hs in d["hotspots"].items():
        vp = hs.get("vp")
        if vp is None or not house_vp(d, vp) and hid != "HS-ALLEY-BARREL":
            continue
        items, other = _gains_of_effects(hs.get("on_first"), lvl)
        for a in _all_actions(hs):
            i2, o2 = _gains_of_effects(a.get("on_first") if a is not hs.get("action") else None, lvl)
            items |= i2
            other |= o2
            if a.get("kind") == "take" and a.get("item"):
                items.add(a["item"])
            if a.get("take"):
                if not a.get("only_if") or a["only_if"] != "difficulty.hard" or lvl == "hard":
                    items.add(a["take"])
            if a.get("kind") == "document" and a.get("doc"):
                other.add(a["doc"])
            snap = a.get("autosnap")
            if isinstance(snap, dict) and snap.get("all", snap.get(lvl)):
                other.add(snap.get("all", snap.get(lvl)))
        if hid == "HS-ALLEY-BARREL":
            other.add("seen.alley_barrel")
        e = out.setdefault(vp, (set(), set()))
        e[0].update(items)
        e[1].update(other)
    return out


def _req_ok(req: dict, have: set, lvl: str = "normal") -> bool:
    for k in ("all_of", "items", "clues", "flags", "docs"):
        for dep in req.get(k, []) or []:
            if dep not in have:
                return False
    for dep in (req.get("docs_by_level") or {}).get(lvl, []) or []:
        if dep not in have:
            return False
    alts = req.get("any_of")
    if alts and not any(all(x in have for x in alt) for alt in alts):
        return False
    return True


# spec v2.0-H.3 п. 1: what must always come before what (the tree)
TREE_ORDER = {"PZ-HALL-01": ["PZ-STUDY-02", "PZ-LIV-02", "PZ-DIN-01"], "PZ-STUDY-03": ["PZ-STUDY-02"],
              "PZ-CASE-01": ["PZ-KIT-01", "PZ-STUDY-03", "PZ-STUDY-01"], "PZ-KIT-02": ["PZ-KIT-01"]}


def check_graph2(d: dict, rep) -> dict:
    """Every order of solving zones 1 and 2 (a state = the set of solved puzzles; looking around is free and taken
    at once): no dead ends, the zone end reachable, fronts by room ≤ max (spec 2.2)."""
    nodes = d["nodes"]
    # STUDY-01 — an action (v2.0); zone 3 nodes have their own graph (tools/zone3_data.py check_graph3)
    puzzles = [n for n, v in nodes.items() if v.get("kind") in ("puzzle", "action") and v.get("zone", 1) in (1, 2)]
    mandatory = {p for p in puzzles if nodes[p].get("mandatory")}
    zone2 = {p for p in puzzles if nodes[p].get("zone") == 2}
    fronts_max = int(((d.get("slice2") or {}).get("fronts") or {}).get("max", 4))
    gate_vps = {"VP-STUDY-1", "VP-STUDY-2"}
    result = {"states": 0, "max_front": 0}
    start_items = set(d["events"]["EV-INTRO"].get("give_at_start", []))
    for sl in d["events"]["EV-INTRO"].get("slides", []) or []:
        start_items.update(sl.get("give", []) or [])
    consumed_by = {}
    for iid, it in d["items"].items():
        for c in it.get("consumed_by", []) or []:
            consumed_by.setdefault(c, set()).add(iid)
    for lvl in LEVELS:
        gains = world_gains(d, lvl)

        def world(solved: frozenset):
            have = set(start_items) | set(solved)
            used = set()
            for p in solved:
                for u in nodes[p].get("unlocks", []) or []:
                    have.add(u)
                for u in (nodes[p].get("unlocks_by_level") or {}).get(lvl, []) or []:
                    have.add(u)
                used |= consumed_by.get(p, set())
            if "PZ-CASE-01" in solved:
                have.add("ev.EV-P21")       # Veronica's talk is free once the report is certified
            if "PZ-GATE-01" in solved:
                have.add("GT-P03")
            entered = "IT-STUDY-KEY" in have
            if entered:
                have.add("ev.EV-ZONE2-ENTER")
                have.add("GT-P18")          # the key opens the study at once (P18 consumes it)
                used.add("IT-STUDY-KEY")
                for vp, (its, oth) in gains.items():
                    if vp in gate_vps and "GT-P18" not in have:
                        continue
                    have |= its
                    have |= oth
            have |= gains.get("VP-ALLEY-1", (set(), set()))[1] & {"seen.alley_barrel"}
            if "seen.alley_barrel" in have and "DOC-MARTHA-LEDGER" in have:
                have.add("CL-BARREL")
            have -= used
            if "CL-SIGNS-1" not in have and lvl == "easy":
                pass                         # easy: the sign table is full from the start (bible 9.1), card from LIV-01
            return have, entered

        def ready(p: str, have: set) -> bool:
            req = dict(nodes[p].get("requires") or {})
            if nodes[p].get("zone") != 2:
                req.pop("docs", None)       # zone-1 snapshots and notes: the zone-1 graph checks them
            return p not in have and _req_ok(req, have, lvl)

        start = frozenset()
        seen = {start}
        stack = [start]
        dead = []
        ends_ok = True
        while stack:
            st = stack.pop()
            have, entered = world(st)
            front = [p for p in puzzles if p not in st and ready(p, have)]
            if entered:
                rooms = set()
                for p in front:
                    n = nodes[p]
                    if p not in zone2 or not n.get("mandatory") or n.get("location") == "NOTEBOOK":
                        continue
                    closed = n.get("closed_by") or {}
                    if closed and all(c in have for c in closed.get("clues", [])):
                        continue
                    loc = n.get("location")
                    if p == "PZ-STUDY-01" and "GT-P18" not in have:
                        loc = (n.get("alt_locations") or [loc])[0]
                    rooms.add(loc)
                if "GT-P18" not in have:
                    rooms.add("LOC-CORR")
                result["max_front"] = max(result["max_front"], len(rooms))
                if len(rooms) > fronts_max:
                    rep.err(f"zone 2 graph ({lvl}): {len(rooms)} fronts {sorted(rooms)} after {sorted(st)} (max {fronts_max})")
            if not front and (mandatory - set(st)):
                dead.append(sorted(st))
            for child, parents in TREE_ORDER.items():
                if child in st and not all(x in st for x in parents):
                    rep.err(f"zone 2 tree ({lvl}): {child} solved before {parents} in {sorted(st)}")
                    TREE_ORDER[child] = []
            if not front:
                end = _req_ok((d["nodes"].get("END2") or {}).get("requires") or {}, have, lvl)
                ends_ok = ends_ok and end
            for p in front:
                nxt = st | {p}
                if nxt not in seen:
                    seen.add(nxt)
                    stack.append(nxt)
        result["states"] += len(seen)
        if dead:
            rep.err(f"zone 2 graph ({lvl}): dead ends after {dead[:2]}")
        if not ends_ok:
            rep.err(f"zone 2 graph ({lvl}): an order ends without both branches done (END2)")
        full = [s for s in seen if mandatory <= set(s)]
        if not full:
            rep.err(f"zone 2 graph ({lvl}): the mandatory puzzles cannot all be solved")
        # both branches of F-I-3: CASE-01 by the barrel without GATE-02
        if not any("PZ-CASE-01" in s and "PZ-GATE-02" not in s for s in seen):
            rep.err(f"zone 2 graph ({lvl}): CASE-01 is not reachable by the barrel branch")
    return result


# ====================================================================== v2.0-H.3 п. 2, 3, 4, 10, 11

REMOVED_IDS = ("DLG-STUDY-031", "DLG-CASE-010", "DLG-KIT-110", "DLG-ALLEY-003B", "DLG-KIT-032", "LOGIC-CASE-01-B",
               "q.barrel.line2", "goal.s05.where_nocup", "DLG-STUDY-003-E", "DLG-STUDY-003", "HINT-NAV-KIT02-M",
               "REACT-STUDY01-1", "REACT-STUDY01-2", "REACT-STUDY01-3", "LOGIC-STUDY-01", "DLG-LIV-012")


def _walk_strings(x):
    if isinstance(x, dict):
        for k, v in x.items():
            yield str(k)
            yield from _walk_strings(v)
    elif isinstance(x, list):
        for v in x:
            yield from _walk_strings(v)
    elif isinstance(x, str):
        yield x


def check_v2(d: dict, rep, data_dir: Path) -> None:
    # п. 2: no «just in case of another order» lines in nodes, events, hotspots, goals, dialogs
    where = {"nodes": d["nodes"], "events": d["events"], "hotspots": d["hotspots"],
             "goals": d.get("goals") or {}, "questions": d.get("questions") or {}, "clues": d["clues"],
             "npcs": d.get("npcs") or {}}
    for name, block in where.items():
        found = sorted(set(x for x in _walk_strings(block) if x in REMOVED_IDS))
        if found:
            rep.err(f"v2.0 tree: removed order lines still used in {name}: {found}")
    # п. 3: sources exist and are found in the world (never given on entering a viewpoint)
    snaps = d.get("snapshots") or {}
    known = set(d["clues"]) | set(d.get("documents", {})) | set(snaps)
    vp_auto = set()
    for vid, vp in (d.get("viewpoints") or {}).items():
        for x in _walk_strings((vp or {}).get("on_enter") or {}):
            if str(x).startswith("SNAP-"):
                vp_auto.add(x)
    for nid, n in d["nodes"].items():
        for src in n.get("sources") or []:
            if src not in known:
                rep.err(f"node {nid}: source {src} is not a snapshot, document or clue")
            if src in vp_auto:
                rep.err(f"node {nid}: source {src} is given on entering a viewpoint (only by touch)")
    # п. 4: anti brute force — no count on normal / hard, no keep_right, no per-step check
    for nid, n in d["nodes"].items():
        fm = n.get("feedback_mode") or {}
        for lvl in ("normal", "hard"):
            if fm.get(lvl) == "count":
                rep.err(f"node {nid}: feedback_mode.{lvl} count (no «N of M» on normal / hard)")
            ca = (n.get("check_at") or {}).get(lvl)
            if isinstance(ca, str) and ca.startswith("each"):
                rep.err(f"node {nid}: check_at.{lvl} {ca} (a step-by-step answer on normal / hard)")
    for prof in d["values"]:
        for lvl in ("normal", "hard"):
            v = _v(d, prof, "PZ-PIER-01", lvl)
            if (v.get("deduce") or {}).get("keep_right"):
                rep.err(f"values/{prof}.yaml PZ-PIER-01 {lvl}: keep_right true")
    conf = (((d["values"].get("test") or {}).get("GAME-RULES") or {}).get("all") or {}).get("confidence") or {}
    for nid, n in d["nodes"].items():
        if "confidence" in (n.get("feedback_mode") or {}).values():
            for lvl, mode in (n.get("feedback_mode") or {}).items():
                if mode == "confidence" and not conf.get(lvl):
                    rep.err(f"node {nid}: confidence on {lvl}, but GAME-RULES.confidence.{lvl} is empty")
    # п. 10: rewards are shown and taken; picked items vanish; every item has its own icon
    for nid, n in d["nodes"].items():
        if n.get("zone") != 2 or n.get("kind") not in ("puzzle", "action"):
            continue
        gives_items = [u for u in (n.get("unlocks") or []) if str(u).startswith("IT-")]
        rw = n.get("reward") or {}
        if gives_items and not (rw.get("reveal") and rw.get("take") == "manual"):
            rep.err(f"node {nid}: gives {gives_items} without reward.reveal + take: manual (spec v2.0-C.1)")
    # icons and item layers: data_build.check_item_icons_and_layers (programmer A, designer 3.3)
    # «Дом живёт»: the lines and subtitles of the house reactions exist
    for r in (d.get("slice2") or {}).get("house_reactions", []) or []:
        if r.get("on") not in ("enter", "talk", "solved", "tap"):
            rep.err(f"house_reactions {r.get('id')}: on must be enter / talk / solved / tap, got {r.get('on')!r}")
        for ln in r.get("lines", []) or []:
            if ln not in d["lines"]:
                rep.err(f"house_reactions {r.get('id')}: line {ln} missing")
        if r.get("toast") and r["toast"] not in d["strings"]:
            rep.err(f"house_reactions {r.get('id')}: string {r['toast']} missing")
    # v2.1 «Живой дом» (slice_02.yaml life, engine scripts/core/house_life.gd): lines, viewpoints, intervals; the
    #   touch zones of the details come with the new panoramas — until then one warning, not an error
    life = (d.get("slice2") or {}).get("life") or {}
    pending = []
    for det in life.get("details", []) or []:
        w = f"life.details {det.get('hotspot')}"
        if det.get("line") not in d["lines"]:
            rep.err(f"{w}: line {det.get('line')} missing")
        if det.get("vp") not in d["viewpoints"]:
            rep.err(f"{w}: viewpoint {det.get('vp')} unknown")
        hs = d["hotspots"].get(det.get("hotspot"))
        if hs is None:
            pending.append(str(det.get("hotspot")))
        elif hs.get("vp") != det.get("vp"):
            rep.err(f"{w}: the zone is in {hs.get('vp')}, the life entry says {det.get('vp')}")
    if pending:
        rep.warn(f"life.details: {len(pending)} touch zones not in hotspots.yaml yet (come with the new panoramas): "
                 + ", ".join(pending))
    for i, a in enumerate(life.get("ambient", []) or []):
        w = f"life.ambient[{i}] {a.get('vp')}/{a.get('npc')}"
        if a.get("vp") not in d["viewpoints"]:
            rep.err(f"{w}: viewpoint unknown")
        if not a.get("lines"):
            rep.err(f"{w}: no lines")
        for ln in a.get("lines", []) or []:
            if ln not in d["lines"]:
                rep.err(f"{w}: line {ln} missing")
        e = a.get("every_s")
        if not (isinstance(e, list) and len(e) == 2 and 0 < e[0] <= e[1]) and not (isinstance(e, (int, float)) and e > 0):
            rep.err(f"{w}: every_s must be [min, max] seconds, min ≤ max (got {e})")
    # п. 11: STUDY-01 is an action, not counted
    counted = ((d.get("slice2") or {}).get("end") or {}).get("puzzles_counted") or []
    for p in counted:
        if (d["nodes"].get(p) or {}).get("kind") != "puzzle":
            rep.err(f"slice_02 end.puzzles_counted: {p} is not a puzzle")
    if len(counted) != 10:
        rep.err(f"slice_02 end.puzzles_counted: {len(counted)} puzzles, spec v2.0-B.3 says 10")


# ====================================================================== «Опора» (v2.0-H.3 п. 6, writer 6.1)

def _tok(x: str) -> str:
    """A requirement as a support token: PZ → solved., CL/INF → has_clue., DOC/SNAP → has_doc., IT → has., GT → gate."""
    x = str(x)
    for pre, t in (("PZ-", "solved."), ("CL-", "has_clue."), ("INF-", "has_clue."), ("DOC-", "has_doc."),
                   ("SNAP-", "has_doc."), ("IT-", "has."), ("GT-", "gate.")):
        if x.startswith(pre):
            return t + x
    return x


def _cond_tokens(c) -> set:
    """Flags a show condition guarantees (all / lists / strings / {flag}; negations and any_of guarantee nothing)."""
    out = set()
    if c is None:
        return out
    if isinstance(c, str):
        out.add(c)
    elif isinstance(c, list):
        for x in c:
            out |= _cond_tokens(x)
    elif isinstance(c, dict):
        if "flag" in c:
            out.add(str(c["flag"]))
        if "all" in c:
            out |= _cond_tokens(c["all"])
        if "heard" in c:
            out.add("heard." + str(c["heard"]))
    return out


def _closure(d: dict, toks: set) -> set:
    """What the tree guarantees besides: a solved puzzle → its requirements (solved) and its unlocks (known); an event
    → its requires; taken.IT → has.IT once; a document of a puzzle → that puzzle."""
    nodes, events = d["nodes"], d["events"]
    out = set(toks)
    changed = True
    while changed:
        changed = False
        for t in list(out):
            add = set()
            if t.startswith("solved."):
                n = nodes.get(t[7:]) or {}
                req = n.get("requires") or {}
                for k in ("all_of", "items", "clues", "docs"):
                    add |= {_tok(x) for x in req.get(k, []) or []}
                add |= {_tok(x) for x in n.get("unlocks", []) or []}
            elif t.startswith("ev."):
                ev = events.get(t[3:]) or nodes.get(t[3:]) or {}
                req = ev.get("requires") or {}
                for k in ("all_of", "items", "clues", "flags"):
                    add |= {_tok(x) for x in req.get(k, []) or []}
                if t == "ev.EV-P21":
                    add.add("ev.EV-P21-READY")
            elif t.startswith("taken."):
                add.add("has." + t[6:])
            new = add - out
            if new:
                out |= new
                changed = True
    return out


def line_places(d: dict) -> dict:
    """{line: [guaranteed tokens of each place it is shown]} over hotspot states, topics, house reactions, the end."""
    places: dict = {}

    def put(ln, cond):
        if ln:
            places.setdefault(str(ln), []).append(_cond_tokens(cond))
    for hid, hs in d["hotspots"].items():
        for a in _all_actions(hs):
            for stt in a.get("states", []) or []:
                put(stt.get("line"), stt.get("when"))
                for ln in stt.get("lines", []) or []:
                    put(ln, stt.get("when"))
    for dl in ((d.get("npcs") or {}).get("dialogs") or {}).values():
        for t in dl.get("topics", []) or []:
            for ln in t.get("lines", []) or []:
                put(ln, t.get("when"))
    s2 = d.get("slice2") or {}
    for r in s2.get("house_reactions", []) or []:
        for ln in r.get("lines", []) or []:
            put(ln, [r.get("when")] + ([f"solved.{r['pz']}"] if r.get("pz") else []))
    life = s2.get("life") or {}
    for det in life.get("details", []) or []:
        put(det.get("line"), det.get("when"))
    for amb in life.get("ambient", []) or []:
        for ln in amb.get("lines", []) or []:
            put(ln, amb.get("when"))
    end = s2.get("end") or {}
    for e in end.get("early_lines", []) or []:
        trig = next((t for t in end.get("trigger_any", []) if t.get("tap") == e.get("tap")), {})
        cond = [f"has.{i}" for i in trig.get("items", []) or []] + ([trig["flag"]] if trig.get("flag") else [])
        put(e.get("line"), cond)
    cl = (d["clues"].get("CL-BARREL") or {})
    if cl.get("line"):
        put(cl["line"], (cl.get("give_when") or {}).get("all", []))
    return places


def check_support(d: dict, rep) -> None:
    sup = (_load(_DATA_DIR[0], "world/line_support.yaml") or {}).get("support") or {}
    places = line_places(d)
    checked = 0
    for ln, need in sup.items():
        if ln not in d["lines"]:
            rep.err(f"line_support: {ln} is not a line")
            continue
        for g in places.get(ln, []):
            have = _closure(d, {_tok(x) if "." not in x else x for x in g})
            have = {x.replace("has_clue.", "has_clue.") for x in have}
            missing = [n for n in need if n not in have and _tok(n) not in have]
            checked += 1
            if missing:
                rep.err(f"«Опора»: {ln} can sound without {missing} (shown when {sorted(g)})")
    if not sup:
        rep.warn("«Опора»: world/line_support.yaml is empty")


# ====================================================================== entry

def check(d: dict, rep, check_line, check_condition) -> dict:
    check_kit01(d, rep)
    check_kit02(d, rep)
    check_liv01(d, rep)
    check_liv02(d, rep)
    check_din01(d, rep)
    check_study02(d, rep)
    check_hall01(d, rep)
    check_study03(d, rep)
    check_case01(d, rep)
    check_liv03(d, rep)
    liv03_rects_and_check(d, rep)
    check_times(d, rep)
    check_world(d, rep, check_line, check_condition)
    check_v2(d, rep, _DATA_DIR[0])
    check_support(d, rep)
    for n, node in d["nodes"].items():
        for k in ("logic_line_by_level",):
            for ln in (node.get(k) or {}).values():
                check_line(d, rep, ln, f"node {n}")
        for st in node.get("stages", []) or []:
            check_line(d, rep, st.get("logic_line"), f"node {n} stage")
            for ln in (st.get("logic_line_by_level") or {}).values():
                check_line(d, rep, ln, f"node {n} stage")
        for r in node.get("feedback_rules", []) or []:
            check_line(d, rep, r.get("hard"), f"node {n}")
        for ln in ((node.get("nav") or {}).get("missing_by_item") or {}).values():
            check_line(d, rep, ln, f"node {n}")
        check_line(d, rep, (node.get("nav") or {}).get("missing_rain"), f"node {n}")
        fl = (node.get("on_solved_flow") or {}).get("thought") or {}
        check_line(d, rep, fl.get("line"), f"node {n} thought")
    return check_graph2(d, rep)
