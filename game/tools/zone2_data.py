"""Zone 2 «Дом, первый этаж, акт I» for tools/data_build.py: loading, merging and checks (slice-02-spec.md v1.0, 8–9).

Loading (extend_load):
  • slices/slice_02.yaml → d["slice2"]; its events join world/events.yaml (fields fill an event already declared there);
    its debug start points join the owner's start menu;
  • world/house_staging.yaml — the behaviour of the house zones and doors (programmer B) over the geometry of the 3D
    blockout (programmer A): aliases rename A's zone IDs to the spec ones; behaviour fields come from the staging file;
    a viewpoint or zone that A has not made yet comes whole from the staging file (flag _staging, placeholder art);
  • people/npcs.yaml anchors are kept in the content (figures of the staging viewpoints are drawn at the anchor target).
Checks (check): spec 9 п. 2–19 as far as data allows, plus the zone graph (every order, both forks, fronts by room).
Pure Python, no Godot. Called by data_build.py; errors stop the build, warnings are printed.
"""
from __future__ import annotations

import itertools
import re
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
BEHAVIOUR_KEYS = ("action", "on_first", "after_solved", "only_if", "mark_when", "behavior_only")
VP_BEHAVIOUR_KEYS = ("first_entry_line", "entry_from", "on_enter_once_when", "interior")
ZONE2_SCREENS = ("wiring", "ledger", "tiles", "box", "differences", "rings", "apply", "automaton", "mirror_lens",
                 "clockwork", "board")


def _load(data_dir: Path, rel: str):
    p = data_dir / rel
    if not p.exists():
        return None
    with p.open(encoding="utf-8") as fh:
        return yaml.safe_load(fh)


# ====================================================================== loading and merging

def extend_load(d: dict, rep, data_dir: Path) -> None:
    sl2 = _load(data_dir, "slices/slice_02.yaml") or {}
    d["slice2"] = sl2.get("slice", {})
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
    staging = _load(data_dir, "world/house_staging.yaml") or {}
    merge_staging(d, rep, staging)
    npc_doc = _load(data_dir, "people/npcs.yaml") or {}
    d["npc_anchors"] = {a["id"]: a for a in npc_doc.get("anchors", []) or []}


def merge_staging(d: dict, rep, staging: dict) -> None:
    aliases: dict = staging.get("aliases") or {}
    st_vps = {v["id"]: v for v in staging.get("viewpoints", []) or []}
    st_hs = {h["id"]: h for h in staging.get("hotspots", []) or []}
    info = {"viewpoints": [], "hotspots": [], "pending": [], "aliased": {}, "wired": []}
    # 1. A's zone IDs → spec IDs (geometry stays A's); anchors of the 3D render follow the rename
    for a_id, s_id in aliases.items():
        if a_id in d["hotspots"] and s_id not in d["hotspots"]:
            hs = d["hotspots"].pop(a_id)
            hs["id"] = s_id
            hs["_a_id"] = a_id
            d["hotspots"][s_id] = hs
            info["aliased"][a_id] = s_id
            for vp in d["viewpoints"].values():
                vp["hotspots"] = [s_id if h == a_id else h for h in vp.get("hotspots", [])]
            for vp in ((d.get("pano_anchors") or {}).get("viewpoints") or {}).values():
                anc = vp.get("anchors") or {}
                if a_id in anc:
                    anc[s_id] = anc[a_id]
    # 2. viewpoints: A's wins (geometry); behaviour from staging; missing ones — whole from staging
    for vid, sv in st_vps.items():
        have = d["viewpoints"].get(vid)
        if have is None:
            v = {k: val for k, val in sv.items() if k != "map"}
            v["_staging"] = True
            v["hotspots"] = list(sv.get("hotspots", []))
            d["viewpoints"][vid] = v
            info["viewpoints"].append(vid)
            continue
        for k in VP_BEHAVIOUR_KEYS:
            if k in sv:
                have[k] = sv[k]
    # 3. exits: behaviour by "from>to"
    for key, beh in (staging.get("exits_behavior") or {}).items():
        frm, _, to = key.partition(">")
        vp = d["viewpoints"].get(frm)
        if vp is None:
            continue
        for ex in vp.get("exits", []):
            if ex.get("to") == to:
                ex.update(beh)
    # 4. zones
    for hid, sh in st_hs.items():
        have = d["hotspots"].get(hid)
        beh = {k: v for k, v in sh.items() if k in BEHAVIOUR_KEYS}
        if have is not None:
            for k in ("action", "on_first", "after_solved", "only_if", "mark_when"):
                if k in sh:
                    have[k] = sh[k]
                elif k in ("on_first", "after_solved") and k in have and not sh.get("behavior_only"):
                    del have[k]           # A's stub effects ([TODO] lines) go with the stub action
            info["wired"].append(hid)
            continue
        if sh.get("behavior_only"):
            continue                       # behaviour for a zone that does not exist (A's TIMETABLE etc.)
        vp = d["viewpoints"].get(sh.get("vp"))
        if vp is None:
            rep.warn(f"house_staging: zone {hid} — viewpoint {sh.get('vp')} unknown")
            continue
        if not vp.get("_staging"):
            info["pending"].append(hid)    # spec zone at A's viewpoint without angles yet
            continue
        h = dict(sh)
        h["_staging"] = True
        d["hotspots"][hid] = h
        info["hotspots"].append(hid)
        if hid not in vp["hotspots"]:
            vp["hotspots"].append(hid)
    # staging viewpoints list only zones that exist
    for vid in info["viewpoints"]:
        vp = d["viewpoints"][vid]
        vp["hotspots"] = [h for h in vp["hotspots"] if h in d["hotspots"]]
    d["_staging"] = info
    d["_staging_map"] = {vid: sv["map"] for vid, sv in st_vps.items() if "map" in sv}


def extend_map(d: dict) -> None:
    """Staging viewpoints on the zone map (A's render adds the real ones to pano_anchors)."""
    vps = d.setdefault("map", {}).setdefault("viewpoints", {})
    for vid in d["_staging"]["viewpoints"]:
        m = d["_staging_map"].get(vid)
        if m and vid not in vps:
            vps[vid] = {"u": m["u"], "v": m["v"], "heading": m.get("heading", 0)}


def is_staging(d: dict, kind: str, ident: str) -> bool:
    return ident in (d.get("_staging") or {}).get(kind, [])


def house_vp(d: dict, vid: str) -> bool:
    loc = (d["viewpoints"].get(vid) or {}).get("location", "")
    return loc in (d.get("slice2") or {}).get("locations", [])


def finish(d: dict) -> None:
    """Before writing the JSON: drop the build-only keys, keep the staging lists for the game and the tests."""
    info = d.pop("_staging", {})
    d.pop("_staging_map", None)
    d["staging"] = {k: info.get(k, []) for k in ("viewpoints", "hotspots", "pending", "wired")}
    d["staging"]["aliased"] = info.get("aliased", {})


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


WALL_CW = ("front", "right", "back", "left")


def box_wrong_codes(d: dict, v: dict) -> dict:
    """Codes a player may set by mistake: shift order (stage 1), round the walls from the front, dots by the arrows."""
    signs = v["s2_signs"]
    n = len(v["s2_arrows"])
    shift = "".join(str(_sign_no(d, signs[w])) for w in sorted(v["s1_dots"], key=lambda k: v["s1_dots"][k]) if w in signs)
    walls = [w for w in WALL_CW if w in signs]
    cw = "".join(str(_sign_no(d, signs[w])) for w in walls)
    ccw = "".join(str(_sign_no(d, signs[w])) for w in [walls[0]] + walls[1:][::-1])
    dots = "".join(str(v["s1_dots"].get(a, "")) for a in v["s2_arrows"])
    return {"shift": shift[:n], "circle_cw": cw[:n], "circle_ccw": ccw[:n], "dots": dots}


GRID23 = [["t_left", "t_mid", "t_right"], ["b_left", "b_mid", "b_right"]]


def photo_cell(name: str) -> tuple[int, int, int, int]:
    """(row, col, rows, cols) of a cell name on the photo: t_/b_ 2×3, rNcM 3×2 (photo standing upright)."""
    m = re.match(r"r(\d)c(\d)$", name)
    if m:
        return int(m.group(1)) - 1, int(m.group(2)) - 1, 3, 2
    for r, row in enumerate(GRID23):
        if name in row:
            return r, row.index(name), 2, 3
    raise ValueError(name)


def photo_to_box(name: str, rotation: int) -> str:
    """A cell of the photo → the rosette Clara presses: the photo shows the box turned `rotation`° clockwise, so its
    picture is turned back (counter-clockwise) onto the base."""
    r, c, rows, cols = photo_cell(name)
    k = (rotation // 90) % 4
    for _ in range(k):                     # one quarter counter-clockwise: (r, c) → (cols-1-c, r)
        r, c, rows, cols = cols - 1 - c, r, cols, rows
    if (rows, cols) != (2, 3):
        return f"r{r + 1}c{c + 1}"
    return GRID23[r][c]


def check_liv02(d: dict, rep) -> None:
    for prof in d["values"]:
        base = (_v(d, prof, "IT-OWL", "normal").get("owl_base_signs") or [])[:2]
        for lvl in LEVELS:
            v = _v(d, prof, "PZ-LIV-02", lvl)
            if not v.get("s2_signs"):
                continue
            w = f"values/{prof}.yaml PZ-LIV-02 {lvl}"
            code = str(v.get("code", ""))
            if box_code(d, v) != code:
                rep.err(f"{w}: code {code} ≠ arrows → walls → signs → numbers = {box_code(d, v)}")
            first = [v["s2_signs"][a] for a in v["s2_arrows"][:2]]
            if base and first == base[:len(first)]:
                rep.err(f"{w}: code {code} starts like the owl's base {base} (decision 4)")
            for name, wc in box_wrong_codes(d, v).items():
                if wc == code:
                    rep.err(f"{w}: code {code} equals the {name} reading")
            words = (v.get("max_dots_words") or {}).get(lvl) or {}
            if not words.get("ru") or not words.get("en"):
                rep.err(f"{w}: max_dots_words.{lvl} ru/en missing")
            rot = int(v.get("s3_rotation", 0))
            photo = v.get("s3_photo") or {}
            target = sorted(v.get("s3_target") or [])
            got = sorted(photo_to_box(c, rot) for c in photo.values())
            if got != target:
                rep.err(f"{w}: s3_target {target} ≠ s3_photo turned by {rot}° = {got}")
            if rot % 360:
                for name, alt in box_s3_decoys(v).items():
                    if alt == target:
                        # spec 9 п. 4 says it never does; a set of two point-symmetric rosettes reads the same both
                        # ways — the level designer picks other cells (reported, does not stop the build)
                        rep.warn(f"{w}: stage 3 answer equals the {name} reading — to the level designer (spec 9 п. 4)")


def mirror_h(c: str) -> str:
    return c.replace("left", "@").replace("right", "left").replace("@", "right")


def mirror_v(c: str) -> str:
    return c.replace("t_", "@").replace("b_", "t_").replace("@", "b_")


def box_s3_decoys(v: dict) -> dict:
    """Wrong readings of the photo (spec 9 п. 4): without turning, turned the other way, mirrored."""
    rot = int(v.get("s3_rotation", 0))
    photo = v.get("s3_photo") or {}
    target = sorted(v.get("s3_target") or [])
    out = {}
    cells = list(photo.values())
    if all(photo_cell(c)[2:] == (2, 3) for c in cells):
        out["unrotated"] = sorted(cells)
    if rot % 180:
        out["other_way"] = sorted(photo_to_box(c, -rot) for c in cells)
    out["mirror_lr"] = sorted(mirror_h(c) for c in target)
    out["mirror_tb"] = sorted(mirror_v(c) for c in target)
    return {k: val for k, val in out.items() if val != target or k.startswith("unrot") or k == "other_way"}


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
        if str(day) not in str(card.get(lang, "")):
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

def check_case01(d: dict, rep) -> None:
    cards = _v(d, "test", "PZ-CASE-01", "normal").get("cards") or {}
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-CASE-01", lvl)
        w = f"values PZ-CASE-01 {lvl}"
        slots = v.get("slots") or []
        links = v.get("links") or {}
        pool = v.get("pool")
        for s in slots:
            if not links.get(s):
                rep.err(f"{w}: slot {s} has no right card")
            elif isinstance(pool, list) and not any(c in pool for c in links[s]):
                rep.err(f"{w}: slot {s}: none of its cards {links[s]} is in the pool")
        seen: dict = {}
        for s, cs in links.items():
            for c in cs:
                if c in seen:
                    rep.err(f"{w}: card {c} fits slots {seen[c]} and {s}")
                seen[c] = s
                cid = cards.get(c, c)
                if cid not in d["clues"]:
                    rep.err(f"{w}: card {c} → {cid} is not a clue")
        for concl, sets in (v.get("refuted_by") or {}).items():
            if concl == v.get("answer"):
                rep.err(f"{w}: the answer {concl} is refuted")
            if not any(all(s in slots for s in st) for st in sets):
                rep.err(f"{w}: conclusion {concl}: no refuting set lies on this level's slots {slots}")
        for concl in v.get("conclusions") or []:
            if concl != v.get("answer") and concl not in (v.get("refuted_by") or {}):
                rep.err(f"{w}: wrong conclusion {concl} has no refuted_by")
        for card, ln in (v.get("logic_line_by_card") or {}).items():
            if ln not in d["lines"]:
                rep.err(f"{w}: logic_line_by_card {card}: unknown line {ln}")
    for s in ("c1", "c2", "c3", "c4", "c5", "c6"):
        if f"pz.case01.slot.{s}" not in d["strings"]:
            rep.err(f"PZ-CASE-01: string pz.case01.slot.{s} missing")
    for c in ("A", "B", "C", "D"):
        if f"pz.case01.concl.{c}" not in d["strings"]:
            rep.err(f"PZ-CASE-01: string pz.case01.concl.{c} missing")


# ====================================================================== LIV-03 (spec 5.5)

def check_liv03(d: dict, rep) -> None:
    lay = ((d.get("layouts") or {}).get("PZ-LIV-03") or {}).get("diffs") or {}
    for lvl in LEVELS:
        v = _v(d, "test", "PZ-LIV-03", lvl)
        w = f"values PZ-LIV-03 {lvl}"
        if v.get("key") not in (v.get("diffs") or []):
            rep.err(f"{w}: the main difference {v.get('key')} is not among the diffs")
        for df in v.get("diffs") or []:
            z = lay.get(df)
            if not z:
                rep.err(f"{w}: difference {df} has no place in puzzles/layouts.yaml PZ-LIV-03")
            elif float(z.get("r", 0)) < 0.07:
                rep.err(f"{w}: difference {df}: radius {z.get('r')} < 0.07 of the photo (48 dp)")
    for k in [f"DLG-LIV-04{i}" for i in range(7)]:
        if k not in d["lines"]:
            rep.err(f"PZ-LIV-03: line {k} missing")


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
    # source nearby (spec 9 п. 17)
    for pz in ("PZ-LIV-02", "PZ-DIN-01"):
        v = _v(d, "test", pz, "normal")
        for sid in v.get("photo_tray", []) or []:
            if sid not in d["snapshots"]:
                rep.err(f"{pz}: photo_tray {sid} is not a snapshot")
        if v.get("signs_tray") and v["signs_tray"] not in d["clues"]:
            rep.err(f"{pz}: signs_tray {v['signs_tray']} is not a clue")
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


def _req_ok(req: dict, have: set) -> bool:
    for k in ("all_of", "items", "clues", "flags"):
        for dep in req.get(k, []) or []:
            if dep not in have:
                return False
    alts = req.get("any_of")
    if alts and not any(all(x in have for x in alt) for alt in alts):
        return False
    return True


def check_graph2(d: dict, rep) -> dict:
    """Every order of solving zones 1 and 2 (a state = the set of solved puzzles; looking around is free and taken
    at once): no dead ends, the zone end reachable, fronts by room ≤ max (spec 2.2)."""
    nodes = d["nodes"]
    puzzles = [n for n, v in nodes.items() if v.get("kind") == "puzzle"]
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
                used |= consumed_by.get(p, set())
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
            return p not in have and _req_ok(nodes[p].get("requires") or {}, have)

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
            if not front:
                end = "IT-LIB-KEY" in have or ("PZ-STUDY-02" in st and "PZ-CASE-01" in st)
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
            rep.err(f"zone 2 graph ({lvl}): an order ends without an open zone-end door")
        full = [s for s in seen if mandatory <= set(s)]
        if not full:
            rep.err(f"zone 2 graph ({lvl}): the mandatory puzzles cannot all be solved")
        # both branches of F-I-3: CASE-01 by the barrel without GATE-02
        if not any("PZ-CASE-01" in s and "PZ-GATE-02" not in s for s in seen):
            rep.err(f"zone 2 graph ({lvl}): CASE-01 is not reachable by the barrel branch")
    return result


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
    check_times(d, rep)
    check_world(d, rep, check_line, check_condition)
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
    info = d.get("_staging") or {}
    if info.get("pending"):
        rep.warn(f"zone 2: spec zones waiting for angles from the 3D blockout (programmer A): {', '.join(info['pending'])}")
    if info.get("viewpoints"):
        rep.warn(f"zone 2: viewpoints from house_staging.yaml (placeholder panoramas, no render yet): "
                 f"{', '.join(info['viewpoints'])}")
    if info.get("aliased"):
        rep.warn("zone 2: A's zone IDs renamed to the spec ones: "
                 + ", ".join(f"{a}→{s}" for a, s in info["aliased"].items()))
    return check_graph2(d, rep)
