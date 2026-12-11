#!/usr/bin/env python3
"""Zone 3 «Вечер дня 1: библиотека, галерея, Юлиан» (docs/levels/slice-03-spec.md v0.3): loading, solvers, checks.

data_build.py calls extend_load() (slices/slice_03.yaml) and check() — spec 11.3 items 1–16. The solvers are plain
functions (the unit tests in tools/test_zone3_solvers.py call them on the values of both profiles):

  lib04_decode(card_back)            → "11.4.10"   (hours 1–9 = the digit, 10 = 0, 11 = repeat, 12 = end)
  lib02_solutions(spines, face)      → [(spine, top_cell)]  (the card's 5 slots; the dot = the owl)
  lib01_missing(v) / lib01_rows(v)   → the one number that is nowhere; its rows without a return mark
  gal01_solutions(v, lvl)            → every plaque assignment that the world allows (spec 6.4)
  lib03_order(volumes, ancestors)    → positions of the ancestors' volumes from the eldest
  bil01_subsets(rails, total)        → subsets of strings that make the score
  jul01_unroll(v)                    → the bars in the order played (repeats, voltas)
  bil02_rotations(ring, slots, balls)→ rotations that put two balls of the cloth in both sockets
  jul02_deducible(v)                 → hard: every smudged note has a visible mark of the same pitch

Generation (run once by hand, values are then fixed in values/*.yaml — spec 10.1 «генерация»):
  python3 game/tools/zone3_data.py --gen lib02 --seed 31 --profile test
  python3 game/tools/zone3_data.py --gen bil02 --seed 32 --profile test
  python3 game/tools/zone3_data.py --report        # solver results for both profiles (the report of step 2)
"""
from __future__ import annotations

import argparse
import itertools
import random
import sys
from pathlib import Path

import yaml

LEVELS = ("easy", "normal", "hard")
SIGNS = ("owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave")
ZONE3_SCREENS = ("lib_cipher", "lib_shelf", "stencil", "portraits", "volumes", "scoreboard", "safe_dial",
                 "violin_lock", "cue_rack", "metallophone")
ZONE3_PUZZLES = ("PZ-LIB-04", "PZ-LIB-01", "PZ-LIB-02", "PZ-GAL-01", "PZ-LIB-03", "PZ-BIL-01", "PZ-STUDY-04",
                 "PZ-JUL-01", "PZ-BIL-02", "PZ-JUL-02")
LL1 = ["key", "moon", "owl", "wave"]                       # IT-OWL.owl_base_signs (zone 1, test)
LL3_COLORS = ["red", "blue", "blue", "yellow", "green"]    # the hall clock melody (PZ-HALL-01.melody, colours)


def _load(data_dir: Path, rel: str):
    p = data_dir / rel
    if not p.exists():
        return None
    with p.open(encoding="utf-8") as fh:
        return yaml.safe_load(fh)


def values(vals: dict, ident: str, lvl: str) -> dict:
    """As GameData.values: `all` + top-level keys + the level's dict."""
    e = vals.get(ident) or {}
    out = dict(e.get("all") or {})
    for k, v in e.items():
        if k not in LEVELS and k != "all":
            out[k] = v
    if isinstance(e.get(lvl), dict):
        out.update(e[lvl])
    return out


# ====================================================================== solvers

def lib04_decode(card_back: list) -> str:
    """Tarn's one-hand dial cipher (spec 6.1): 1–9 the digit, 10 → 0, 11 → repeat the previous digit, 12 → end."""
    nums = []
    for grp in card_back:
        digits = ""
        ended = False
        for h in grp:
            if ended:
                raise ValueError("a symbol after the end mark")
            if 1 <= h <= 9:
                digits += str(h)
            elif h == 10:
                digits += "0"
            elif h == 11:
                if not digits:
                    raise ValueError("repeat with nothing before")
                digits += digits[-1]
            elif h == 12:
                ended = True
            else:
                raise ValueError(f"hour {h}")
        if not ended or not digits:
            raise ValueError("a group without the end mark")
        nums.append(int(digits))
    return ".".join(f"{n:02d}" if i == 2 else str(n) for i, n in enumerate(nums))


def label_parts(label: str) -> tuple[int, int, int]:
    a, b, c = label.split(".")
    return int(a), int(b), int(c)


def lib02_window_ok(cells: list, top: int, face: str) -> bool:
    """cells — the spine's 12 cells (index 0 = cell 1). The card covers cells top…top+4 (1-based top). Front: the dot is
    at the top slot; flipped: the slots go in reverse order and the dot is at the bottom."""
    win = cells[top - 1: top + 4]
    if len(win) != 5:
        return False
    if face == "back":
        win = list(reversed(win))
    return win[0] == "owl" and all(c in SIGNS and c != "owl" for c in win[1:])


def lib02_solutions(spines: list, face: str = "front") -> list[tuple[int, int]]:
    out = []
    for si, cells in enumerate(spines, start=1):
        for top in range(1, len(cells) - 3):
            if lib02_window_ok(cells, top, face):
                out.append((si, top))
    return out


def lib02_payload(spines: list, spine: int, top: int) -> list:
    return spines[spine - 1][top: top + 4]


def lib01_missing(v: dict) -> list:
    """Numbers absent from the shelf that are not explained by a stand-in or the open volume on the desk."""
    return [n for n in v.get("absent", []) if n not in (v.get("placeholders") or []) and n not in (v.get("on_desk") or [])]


def lib01_rows(v: dict, number: str) -> list:
    label = f"{v['section']}.{number}"
    return [e for e in v.get("loan_entries", []) if e["label"] == label and not e.get("returned")]


def gal01_solutions(v: dict, lvl: str, limit: int = 3) -> list[dict]:
    """Plaques → frames (spec 6.4): the canvas date within both lives, the age at the date in the band of the frame
    (young ≤ young_max, older ≥ older_min), the sex by the name, couples in the paired frames (the lid: «каждый — рядом
    с тем, с кем прожил жизнь» — the pair's two plaques share the date). in_place plaques are fixed; decoys are extra."""
    anc = v["ancestors"]
    bands = v["age_bands"]
    frames = v["frames"]
    plaques = dict(anc)
    for d in v.get("decoy_plaques") or []:
        plaques[d["id"]] = d
    fixed = {f: next(a for a, x in anc.items() if x["portrait"] == f) for f in v.get("in_place") or []}

    def fits(pid: str, f: str) -> bool:
        p = plaques[pid]
        fr = frames[f]
        date = fr["date"]
        if not p["born"] <= date <= p["died"] or p["sex"] != fr["sex"]:
            return False
        age = date - p["born"]
        return age <= bands["young_max"] if fr["band"] == "young" else age >= bands["older_min"]

    order = sorted(frames)
    out: list[dict] = []

    def walk(i: int, used: set, cur: dict) -> None:
        if len(out) >= limit:
            return
        if i == len(order):
            out.append(dict(cur))
            return
        f = order[i]
        cands = [fixed[f]] if f in fixed else [p for p in plaques if p not in used and p not in fixed.values()]
        for p in cands:
            if fits(p, f):
                cur[f] = p
                walk(i + 1, used | {p}, cur)
                del cur[f]

    walk(0, set(), {})
    return out


def lib03_order(volumes: list, ancestors: dict) -> list[int]:
    """1-based positions of the ancestors' volumes sorted by the year of birth (eldest first); decoys (D*) skipped."""
    real = [(ancestors[a]["born"], i + 1) for i, a in enumerate(volumes) if a in ancestors]
    return [pos for _, pos in sorted(real)]


def bil01_subsets(rails: list, total: int) -> list[tuple[int, ...]]:
    out = []
    for r in range(1, len(rails) + 1):
        for comb in itertools.combinations(range(len(rails)), r):
            if sum(rails[i] for i in comb) == total:
                out.append(comb)
    return out


def bil01_pocketed(v: dict) -> int:
    return 120 - sum(v["balls_on_cloth"])        # a ball in the jaws counts as pocketed (the rules plaque)


def jul01_unroll(v: dict) -> list[int]:
    """Bars in the order played: ‖: before repeat[0], :‖ after repeat[1] (spec 6.8); hard — volta 1 = the bar with :‖
    (played the first time only), volta 2 = the bar after it (played the second time)."""
    bars = list(range(1, v["bars"] + 1))
    a, b = v["repeat"]
    voltas = v.get("voltas") or {}
    if not voltas:
        return bars[:b] + list(range(a, b + 1)) + bars[b:]
    v1, v2 = int(voltas[1]), int(voltas[2])
    first = list(range(1, v1 + 1))                       # 1 … volta 1 (its :‖ sends back)
    second = [x for x in range(a, v1)] + [v2]            # repeat without volta 1, then volta 2
    return first + second + list(range(v2 + 1, v["bars"] + 1))


def jul01_code(v: dict, unroll: bool = True) -> str:
    order = jul01_unroll(v) if unroll else list(range(1, v["bars"] + 1))
    return "".join(str(x) if x < 10 else str(x % 10) for x in order if x in v["spades"])


def bil02_rotations(ring: list, slots: list, balls: set) -> list[int]:
    n = len(ring)
    return [r for r in range(n) if all(ring[(s + r) % n] in balls for s in slots)]


def jul02_deducible(v: dict) -> bool:
    phrase = v["phrase"]
    visible = {c for i, c in enumerate(phrase, start=1) if i not in (v.get("smudged") or [])}
    visible |= set(v.get("marks_elsewhere") or [])
    return all(phrase[i - 1] in visible for i in (v.get("smudged") or []))


def contains(seq: list, sub: list) -> bool:
    return any(seq[i: i + len(sub)] == sub for i in range(len(seq) - len(sub) + 1))


# ====================================================================== generation (run once, fixed in values)

def gen_lib02(seed: int, decoys: dict, hard_traps: int = 2, spine: int = 14, cell: int = 3,
              payload: tuple = ("moon", "gear", "star", "key")) -> dict:
    """22 spines × 12 cells; the answer — spine 14, cells 3–7 (owl + payload) by default; owl decoys per level."""
    out = {}
    plain = [s for s in SIGNS if s != "owl"]
    for lvl in LEVELS:
        rng = random.Random(seed * 10 + LEVELS.index(lvl))
        while True:
            spines = [[rng.choice(plain) if rng.random() < 0.55 else "rosette" for _ in range(12)] for _ in range(22)]
            spines[spine - 1][cell - 1:cell + 4] = ["owl", *payload]
            spots = [(s, c) for s in range(22) for c in range(12) if s != spine - 1]
            rng.shuffle(spots)
            placed = 0
            traps = 0
            for s, c in spots:
                if placed >= decoys[lvl]:
                    break
                cells = spines[s]
                if any(x == "owl" for x in cells[max(0, c - 5): c + 6]):
                    continue
                cells[c] = "owl"
                # the four below must not all be signs (else a second answer)
                below = list(range(c + 1, min(12, c + 5)))
                if len(below) == 4:
                    cells[rng.choice(below)] = "rosette"
                above = list(range(c - 4, c))
                if lvl == "hard" and traps < hard_traps and c >= 4:
                    for k in above:
                        cells[k] = rng.choice(plain)
                    traps += 1
                elif len(above) == 4 and all(k >= 0 for k in above):
                    cells[rng.choice(above)] = "rosette"
                placed += 1
            if lib02_solutions(spines) == [(spine, cell)] and len(lib02_solutions(spines, "back")) == (traps if lvl == "hard" else 0) \
                    and (lvl != "hard" or traps == hard_traps) and placed == decoys[lvl]:
                out[lvl] = spines
                break
    return out


def gen_bil02(seed: int, answers: dict) -> dict:
    out = {}
    for lvl, pairs in answers.items():
        rng = random.Random(seed * 10 + LEVELS.index(lvl))
        balls = {b for p in pairs for b in p}
        rings = []
        for pair in pairs:
            while True:
                ring = list(range(1, 16))
                rng.shuffle(ring)
                rots = bil02_rotations(ring, [0, 7], balls)
                if len(rots) == 1 and {ring[rots[0]], ring[(7 + rots[0]) % 15]} == set(pair) and rots[0] != 0:
                    rings.append(ring)
                    break
        out[lvl] = rings
    return out


# ====================================================================== data_build: loading

def extend_load(d: dict, rep, data_dir: Path) -> None:
    sl3 = _load(data_dir, "slices/slice_03.yaml") or {}
    d["slice3"] = sl3.get("slice", {})
    if sl3.get("house_reactions"):
        d["slice3"]["house_reactions"] = sl3["house_reactions"]     # Zone2.reactions reads slice2 + slice3
    for ev in sl3.get("events", []) or []:
        have = d["events"].get(ev["id"])
        if have is None:
            d["events"][ev["id"]] = dict(ev)
        else:
            have.update(ev)
    sps = d["slice"].setdefault("debug", {}).setdefault("start_points", [])
    known = {sp.get("id") for sp in sps}
    for sp in (d["slice3"].get("debug") or {}).get("start_points", []) or []:
        if sp.get("id") not in known:
            sps.append(sp)
    tst = d["slice"]["debug"].setdefault("test_starts", d["slice"]["debug"].get("test_starts") or [])
    known = {sp.get("id") for sp in tst}
    for sp in (d["slice3"].get("debug") or {}).get("test_starts", []) or []:
        if sp.get("id") not in known:
            tst.append(sp)


def zone3_vp(d: dict, vid: str) -> bool:
    loc = (d["viewpoints"].get(vid) or {}).get("location", "")
    return loc in (d.get("slice3") or {}).get("locations", [])


# ====================================================================== data_build: checks (spec 11.3)

def _profiles(d: dict):
    for prof in ("test", "release"):
        vals = d["values"].get(prof) or {}
        if prof == "release" and not any(k in vals for k in ZONE3_PUZZLES):
            continue
        yield prof, vals


def check_lib04(d, rep, prof, vals) -> None:
    sec = values(vals, "PZ-LIB-01", "normal").get("section")
    for lvl in LEVELS:
        v = values(vals, "PZ-LIB-04", lvl)
        w = f"values/{prof}.yaml PZ-LIB-04.{lvl}"
        lib = v.get("library") or {}
        try:
            got = lib04_decode(v["card_back"])
        except (KeyError, ValueError) as exc:
            rep.err(f"{w}: card_back does not decode ({exc})")
            continue
        if got != v.get("answer"):
            rep.err(f"{w}: card_back decodes to {got}, answer {v.get('answer')} (spec 11.3 п. 2)")
        c, s, b = label_parts(str(v.get("answer")))
        if not (1 <= c <= lib.get("cabinets", 0) and 1 <= s <= lib.get("shelves", 0) and 1 <= b <= lib.get("books_per_shelf", 0)):
            rep.err(f"{w}: label {v.get('answer')} is not in the library {lib}")
        if c != 11:
            rep.err(f"{w}: the lever book is always in cabinet 11 (one patch lib_cab11_open, spec 10.2)")
        if v.get("target_label_faded") and not (1 < b < lib.get("books_per_shelf", 0)):
            rep.err(f"{w}: faded label {v.get('answer')} — both neighbours must be readable")
        if sec and str(v.get("answer")).startswith(str(sec) + "."):
            rep.err(f"{w}: the lever book is in the LIB-01 section {sec}")
        if lvl != "easy" and 11 not in (v["card_back"][0] if v.get("card_back") else []):
            rep.err(f"{w}: the first group must teach «repeat» (11) on normal/hard (spec 10.2)")
        if prof == "release":
            t = values(d["values"]["test"], "PZ-LIB-04", lvl)
            if s == label_parts(str(t["answer"]))[1] or b == label_parts(str(t["answer"]))[2]:
                rep.err(f"{w}: release shelf/book must differ from test (spec 10.2)")


def check_lib02(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-LIB-02", lvl)
        w = f"values/{prof}.yaml PZ-LIB-02.{lvl}"
        spines = v.get("spines") or []
        if len(spines) != 22 or any(len(s) != 12 for s in spines):
            rep.err(f"{w}: spines must be 22 × 12 cells")
            continue
        bad = {c for s in spines for c in s if c not in SIGNS and c != "rosette"}
        if bad:
            rep.err(f"{w}: unknown cells {sorted(bad)}")
        front = lib02_solutions(spines, "front")
        ans = v.get("answer") or {}
        if front != [(ans.get("spine"), ans.get("cell"))] or ans.get("face") != "front":
            rep.err(f"{w}: front positions {front}, answer {ans} — exactly one (spec 11.3 п. 3)")
            continue
        back = lib02_solutions(spines, "back")
        if lvl != "hard" and back:
            rep.err(f"{w}: flipped card fits {back} — no flip traps below hard")
        if lvl == "hard" and len(back) != 2:
            rep.warn(f"{w}: hard has {len(back)} flip traps (spec 6.3: 2)")
        owls = sum(c == "owl" for s in spines for c in s)
        if owls - 1 != v.get("owl_decoys"):
            rep.err(f"{w}: {owls - 1} decoy owls, owl_decoys {v.get('owl_decoys')}")
        payload = lib02_payload(spines, ans["spine"], ans["cell"])
        if payload != v.get("payload"):
            rep.err(f"{w}: the four signs under the owl {payload} != payload {v.get('payload')}")
        ll1 = values(vals, "IT-OWL", lvl).get("owl_base_signs") or values(d["values"]["test"], "IT-OWL", lvl).get("owl_base_signs") or LL1
        if len(payload) != 4 or payload == ll1 or payload[:2] == ll1[:2]:
            rep.err(f"{w}: payload must be 4 signs, ≠ LL-1 and not start as LL-1")
        if lvl != "easy" and 22 * 8 * 2 < 300:
            rep.err(f"{w}: search space < 300")


def check_lib01(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-LIB-01", lvl)
        w = f"values/{prof}.yaml PZ-LIB-01.{lvl}"
        miss = lib01_missing(v)
        ans = v.get("answer") or {}
        if miss != [ans.get("number")]:
            rep.err(f"{w}: absent − placeholders − on_desk = {miss}, answer {ans.get('number')} (spec 11.3 п. 4)")
            continue
        rows = lib01_rows(v, ans["number"])
        if len(rows) != 1 or rows[0].get("id") != ans.get("entry"):
            rep.err(f"{w}: rows of {ans['number']} without a return mark: {[r.get('id') for r in rows]}, answer {ans.get('entry')}")
        n_rows = len(v.get("loan_entries") or [])
        if n_rows != v.get("rows"):
            rep.err(f"{w}: {n_rows} loan rows, rows {v.get('rows')}")
        ids = [e.get("id") for e in v.get("loan_entries") or []]
        if len(ids) != len(set(ids)):
            rep.err(f"{w}: loan entry ids repeat")
        for e in v.get("loan_entries") or []:
            for k in ("title_key",):
                if e.get(k) not in d["strings"]:
                    rep.err(f"{w}: {e.get('id')} {k} {e.get(k)} is not a string")
            if f"who.{e.get('who')}" not in d["strings"]:
                rep.err(f"{w}: {e.get('id')} who.{e.get('who')} is not a string")
        for lang in ("ru", "en"):
            seen = {}
            for k, s in d["strings"].items():
                if k.startswith("who."):
                    t = s.get(lang)
                    if t in seen:
                        rep.err(f"who.* initials repeat in {lang}: {seen[t]} / {k}")
                    seen[t] = k
        if lvl != "easy" and 100 * n_rows < 300:
            rep.err(f"{w}: search space {100 * n_rows} < 300")


def check_gal01(d, rep, prof, vals) -> dict:
    res = {}
    for lvl in LEVELS:
        v = values(vals, "PZ-GAL-01", lvl)
        w = f"values/{prof}.yaml PZ-GAL-01.{lvl}"
        anc = v.get("ancestors") or {}
        borns = [a["born"] for a in anc.values()]
        if len(set(borns)) != len(borns):
            rep.err(f"{w}: years of birth must all differ")
        bands = v["age_bands"]
        for aid, a in anc.items():
            fr = v["frames"][a["portrait"]]
            age = fr["date"] - a["born"]
            if bands["young_max"] < age < bands["older_min"]:
                rep.err(f"{w}: {aid} is {age} on the canvas — between the bands")
        for dcy in v.get("decoy_plaques") or []:
            if dcy["born"] <= max(f["date"] for f in v["frames"].values()):
                rep.err(f"{w}: decoy {dcy['id']} born before the last canvas")
        sols = gal01_solutions(v, lvl)
        want = {a["portrait"]: aid for aid, a in anc.items()}
        res[lvl] = len(sols)
        if len(sols) != 1 or sols[0] != want:
            rep.err(f"{w}: {len(sols)} assignments of the plaques (spec 11.3 п. 5: exactly one) {sols[:2]}")
    return res


def check_lib03(d, rep, prof, vals) -> None:
    anc = values(vals, "PZ-GAL-01", "normal").get("ancestors") or {}
    for lvl in LEVELS:
        v = values(vals, "PZ-LIB-03", lvl)
        w = f"values/{prof}.yaml PZ-LIB-03.{lvl}"
        vol = v.get("volumes") or []
        if lib03_order(vol, anc) != v.get("answer"):
            rep.err(f"{w}: answer {v.get('answer')} != order of birth {lib03_order(vol, anc)} (spec 11.3 п. 6)")
        for x in vol:
            if x not in anc and not str(x).startswith("D"):
                rep.err(f"{w}: volume {x} is neither an ancestor nor a decoy D*")
            if str(x).startswith("D") and x in anc:
                rep.err(f"{w}: decoy {x} is in ancestors")
        n = sum(1 for x in vol if x in anc)
        if lvl != "easy" and n < 6:
            rep.err(f"{w}: {n} volumes — search space < 300")
        wall = [a for a, _ in sorted(anc.items(), key=lambda kv: kv[1]["portrait"])]
        born = [a for a, _ in sorted(anc.items(), key=lambda kv: kv[1]["born"])]
        if wall == born:
            rep.err(f"{w}: the order of birth equals the order on the wall (spec 6.5)")


def check_bil01(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-BIL-01", lvl)
        w = f"values/{prof}.yaml PZ-BIL-01.{lvl}"
        rails = v["rails"]
        poc = bil01_pocketed(v)
        if poc != v.get("pocketed"):
            rep.err(f"{w}: 120 − balls on the cloth = {poc}, pocketed {v.get('pocketed')}")
        subs = bil01_subsets(rails, poc)
        game = [rails.index(x) for x in v.get("game_rails", [])]
        if subs != [tuple(sorted(game))] or len(game) != 2:
            rep.err(f"{w}: subsets of strings with {poc}: {subs} (spec 11.3 п. 7: exactly one, of two)")
        if v.get("ball_in_jaw") is not None:
            trap = 120 - sum(v["balls_on_cloth"]) - int(v["ball_in_jaw"])
            if bil01_subsets(rails, trap):
                rep.err(f"{w}: the trap {trap} (ball in the jaws counted as left) makes a subset")
        code = [r for i, r in enumerate(rails) if i not in game]
        if code != v.get("code"):
            rep.err(f"{w}: the other strings top to bottom {code} != code {v.get('code')}")
        arrows = values(vals, "PZ-STUDY-04", lvl).get("arrows") or []
        if len(code) != len(arrows):
            rep.err(f"{w}: {len(code)} numbers, {len(arrows)} arrows on the safe")
        if any(not 0 <= x <= 99 for x in rails):
            rep.err(f"{w}: numbers must be ≤ 99")


def check_study04(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = (vals.get("PZ-STUDY-04") or {}).get(lvl) or {}
        if "code" in v or "code" in ((vals.get("PZ-STUDY-04") or {}).get("all") or {}):
            rep.err(f"values/{prof}.yaml PZ-STUDY-04.{lvl}: the code comes from PZ-BIL-01 (one source, spec 11.3 п. 8)")


def check_jul01(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-JUL-01", lvl)
        w = f"values/{prof}.yaml PZ-JUL-01.{lvl}"
        code = jul01_code(v)
        if code != str(v.get("code")):
            rep.err(f"{w}: the bars with ♠ in the order played give {code}, code {v.get('code')} (spec 11.3 п. 9)")
        if len(code) != v.get("wheels"):
            rep.err(f"{w}: {len(code)} digits, {v.get('wheels')} wheels")
        if len(jul01_code(v, unroll=False)) == v.get("wheels"):
            rep.err(f"{w}: without the repeat the length already equals the wheels")
        if set(v.get("teacher_circles") or []) & set(v["spades"]):
            rep.err(f"{w}: teacher's circles on bars with ♠")


def check_bil02(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-BIL-02", lvl)
        w = f"values/{prof}.yaml PZ-BIL-02.{lvl}"
        balls = set(values(vals, "PZ-BIL-01", lvl)["balls_on_cloth"])
        got = []
        for k, ring in enumerate(v.get("rings") or []):
            if sorted(ring) != list(range(1, 16)):
                rep.err(f"{w}: ring {k} is not 1…15")
                continue
            rots = bil02_rotations(ring, v["slots"], balls)
            if len(rots) != 1:
                rep.err(f"{w}: ring {k} — {len(rots)} rotations put balls in both sockets (spec 11.3 п. 10)")
                continue
            pair = {ring[(s + rots[0]) % 15] for s in v["slots"]}
            got.append(pair)
            if pair != set(v["answer"][k]):
                rep.err(f"{w}: ring {k} opens on {sorted(pair)}, answer {v['answer'][k]}")
        if got and (set().union(*got) != balls or sum(len(p) for p in got) != len(balls)):
            rep.err(f"{w}: the rings' pairs {got} are not the balls of the cloth {sorted(balls)}")


def check_jul02(d, rep, prof, vals) -> None:
    for lvl in LEVELS:
        v = values(vals, "PZ-JUL-02", lvl)
        w = f"values/{prof}.yaml PZ-JUL-02.{lvl}"
        ph = v.get("phrase") or []
        mel = values(vals, "PZ-HALL-01", lvl).get("melody") or values(d["values"]["test"], "PZ-HALL-01", lvl).get("melody")
        ll3 = [m[0] if isinstance(m, list) else m for m in mel] if mel else LL3_COLORS
        if ph == ll3 or contains(ph, ll3):
            rep.err(f"{w}: the phrase is (or contains) the hall melody LL-3")
        if not jul02_deducible(v):
            rep.err(f"{w}: a smudged note has no visible mark of its pitch (spec 11.3 п. 11)")


def zone3_codes(vals: dict) -> dict:
    out = {}
    for lvl in LEVELS:
        out[f"PZ-STUDY-04.{lvl}"] = "-".join(str(x) for x in values(vals, "PZ-BIL-01", lvl).get("code", []))
        out[f"PZ-JUL-01.{lvl}"] = str(values(vals, "PZ-JUL-01", lvl).get("code"))
        out[f"PZ-BIL-02.{lvl}"] = "-".join(str(x) for p in values(vals, "PZ-BIL-02", lvl).get("answer", []) for x in p)
        out[f"PZ-LIB-04.{lvl}"] = str(values(vals, "PZ-LIB-04", lvl).get("answer"))
    return out


def check_codes(d, rep, prof, vals) -> None:
    mine = zone3_codes(vals)
    others = {}
    for pid, e in vals.items():
        if pid in ZONE3_PUZZLES or not isinstance(e, dict):
            continue
        for lvl in LEVELS:
            c = values(vals, pid, lvl).get("code")
            if c is not None:
                others[f"{pid}.{lvl}"] = "-".join(str(x) for x in c) if isinstance(c, list) else str(c)
    for k, c in mine.items():
        for k2, c2 in others.items():
            if c == c2:
                rep.err(f"values/{prof}.yaml: code of {k} equals {k2} (spec 11.3 п. 12)")
    seen = {}
    for k, c in mine.items():
        pz = k.split(".")[0]
        if c in seen and seen[c] != pz:
            rep.err(f"values/{prof}.yaml: code of {k} equals {seen[c]}")
        seen.setdefault(c, pz)


def check_people(d, rep) -> None:
    for sp in (d.get("people_sprites") or []):
        if zone3_vp(d, sp.get("vp", "")) and float(sp.get("dist", 9)) < 2.5:
            rep.err(f"people_sprites {sp['id']} at {sp['vp']}: {sp['dist']} m < 2.5 (spec 11.3 п. 13)")
    vps = {}
    for vid, vp in d["viewpoints"].items():
        if zone3_vp(d, vid):
            vps.setdefault(vp["location"], []).append(vid)
    for loc, ids in vps.items():
        if len(ids) > 1:
            rep.err(f"{loc}: {len(ids)} viewpoints — one per room in zone 3 (spec 11.3 п. 14)")


def check_lines(d, rep, check_line) -> None:
    for key in ("DLG-JCONF-",):
        for lid, ln in d["lines"].items():
            if lid.startswith(key):
                t = (ln.get("text_ru") or "") + " " + (ln.get("text_en") or "")
                for bad in ("шкаф", "смазк", "23:30", "bookcase", "grease", "11:30"):
                    if bad in t:
                        rep.err(f"{lid}: mentions «{bad}» (spec 11.3 п. 16)")
    sup = d.get("line_support") or {}
    for lid, need in (("DLG-LIB-019", "has_doc.DOC-PATH-002"), ("DLG-JULR-008", "has_doc.DOC-JUL-DEBTS")):
        where = [w for w in _line_uses(d, lid)]
        if not where:
            rep.err(f"{lid}: not used anywhere in the data")
        for w, cond in where:
            if need not in str(cond):
                rep.err(f"{lid} at {w}: must be said only after {need} (spec 11.3 п. 16), condition {cond}")


def _line_uses(d, lid):
    out = []
    for did, doc in d["documents"].items():
        if doc.get("after_read_line") == lid:
            out.append((f"document {did}", f"has_doc.{did}"))
    return out


def check_graph3(d, rep) -> dict:
    """Spec 11.3 п. 1: the tree of zone 3 by orders «path first», «Julian first», «mixed» × 3 levels. A node can be
    done when its requires hold; nothing locks for good; the end (EV-ZONE3-END) is reached in every order."""
    nodes = {k: v for k, v in d["nodes"].items() if v.get("zone") == 3}
    order_sets = {
        "path_first": ["PZ-LIB-04", "PZ-LIB-01", "PZ-GAL-01", "PZ-LIB-02", "PZ-LIB-03", "PZ-BIL-01", "PZ-STUDY-04",
                       "EV-P22", "PZ-JUL-01", "EV-JCONF", "PZ-BIL-02", "PZ-JUL-02"],
        "julian_first": ["PZ-BIL-01", "PZ-STUDY-04", "EV-P22", "PZ-JUL-01", "EV-JCONF", "PZ-JUL-02", "PZ-BIL-02",
                         "PZ-GAL-01", "PZ-LIB-04", "PZ-LIB-02", "PZ-LIB-03", "PZ-LIB-01"],
        "mixed": ["PZ-GAL-01", "PZ-BIL-01", "PZ-LIB-04", "PZ-STUDY-04", "PZ-LIB-01", "EV-P22", "PZ-LIB-02",
                  "PZ-JUL-01", "PZ-LIB-03", "EV-JCONF", "PZ-BIL-02", "PZ-JUL-02"],
    }
    # doors that open with an item (viewpoints.yaml exit on_locked.door: Julian's door — IT-JUL-KEY → GT-P22)
    doors = []
    for vid, vp in d["viewpoints"].items():
        if not zone3_vp(d, vid):
            continue
        for ex in vp.get("exits", []) or []:
            door = (ex.get("on_locked") or {}).get("door") or {}
            if door.get("item") and door.get("gate"):
                doors.append((door["item"], door["gate"]))
    states = 0
    max_front = 0
    for lvl in LEVELS:
        for name, prefer in order_sets.items():
            have = {"gate.GT-P20", "gate.GT-P21", "gate.GT-P16", "ev.EV-ZONE3-ENTER", "ev.EV-EVENING-1",
                    "IT-CLOCK-CARD", "CL-HALL-DIAL", "PZ-HALL-01", "ev.EV-P21"}
            done: list[str] = []
            for step in range(40):
                ready = [n for n in prefer if n not in done and _req3(nodes.get(n, {}), have)]
                rooms = {nodes[n].get("location") for n in ready if nodes.get(n, {}).get("mandatory")}
                max_front = max(max_front, len(rooms))
                states += 1
                if not ready:
                    break
                n = ready[0]
                done.append(n)
                have.add(n)
                have.add("ev." + n if n.startswith("EV-") else "solved." + n)
                for u in nodes[n].get("unlocks", []) or []:
                    have.add(u)
                for g in (nodes[n].get("gives") or []):
                    have.add(g)
                for item, gate in doors:
                    if item in have:
                        have.add("gate." + gate)
                        have.add(gate)
                bell = nodes.get("EV-SUPPER-BELL", {})
                if "ev.EV-SUPPER-BELL" not in have and _req3(bell, have):
                    have.add("ev.EV-SUPPER-BELL")
            left = [n for n in prefer if n not in done]
            if left:
                rep.err(f"zone 3 graph, {lvl}, order {name}: stuck before {left}")
            if "ev.EV-SUPPER-BELL" not in have:
                rep.err(f"zone 3 graph, {lvl}, order {name}: the supper bell never rings")
            if "PZ-LIB-03" in done and done.index("PZ-LIB-03") < max(done.index("PZ-LIB-02"), done.index("PZ-GAL-01")):
                rep.err(f"zone 3 graph: LIB-03 before LIB-02 and GAL-01 ({name}, {lvl})")
    # the bell must wait for all three branches
    bell = nodes.get("EV-SUPPER-BELL", {})
    for missing in ("PZ-LIB-03", "PZ-LIB-01", "EV-JCONF"):
        have = {"solved.PZ-LIB-03", "solved.PZ-LIB-01", "ev.EV-JCONF", "PZ-LIB-03", "PZ-LIB-01", "EV-JCONF"}
        have -= {missing, "solved." + missing, "ev." + missing}
        if _req3(bell, have):
            rep.err(f"EV-SUPPER-BELL rings without {missing} (spec 11.3 п. 1)")
    return {"states": states, "max_front": max_front}


def _req3(node: dict, have: set) -> bool:
    r = node.get("requires") or {}
    for x in r.get("all_of", []) or []:
        if x not in have and "solved." + x not in have and "ev." + x not in have and "gate." + x not in have:
            return False
    for x in r.get("items", []) or []:
        if x not in have:
            return False
    for x in (r.get("knows", []) or []) + (r.get("clues", []) or []):
        if x not in have:
            return False
    for x in r.get("flags", []) or []:
        if x not in have:
            return False
    return True


def check_value_layers(d, rep) -> None:
    need = ("spine_labels", "estate_titles", "chronicle_signs", "volume_silhouettes", "plaques", "canvas_dates",
            "bar_inscription", "board_beads", "balls", "rack_numbers", "score_marks", "metal_marks", "safe_arrows",
            "hall_clock_hands")
    have = set((d.get("slice3") or {}).get("value_layers", {}) or {})
    for k in need:
        if k not in have:
            rep.warn(f"zone 3: no value layer «{k}» (spec 11.3 п. 15, 10.2)")


def check(d: dict, rep, check_line) -> dict:
    out = {"gal01": {}}
    for prof, vals in _profiles(d):
        check_lib04(d, rep, prof, vals)
        check_lib02(d, rep, prof, vals)
        check_lib01(d, rep, prof, vals)
        out["gal01"][prof] = check_gal01(d, rep, prof, vals)
        check_lib03(d, rep, prof, vals)
        check_bil01(d, rep, prof, vals)
        check_study04(d, rep, prof, vals)
        check_jul01(d, rep, prof, vals)
        check_bil02(d, rep, prof, vals)
        check_jul02(d, rep, prof, vals)
        check_codes(d, rep, prof, vals)
    check_people(d, rep)
    check_lines(d, rep, check_line)
    check_value_layers(d, rep)
    for n, node in d["nodes"].items():
        if node.get("zone") == 3 and node.get("kind") == "puzzle" and node.get("screen") not in ZONE3_SCREENS:
            rep.err(f"node {n}: screen {node.get('screen')} is not a zone 3 screen {ZONE3_SCREENS}")
    out.update(check_graph3(d, rep))
    return out


# ====================================================================== report (step 2: solver results)

def report(data_dir: Path) -> int:
    for prof in ("test", "release"):
        vals = _load(data_dir, f"values/{prof}.yaml") or {}
        if not any(k in vals for k in ZONE3_PUZZLES):
            print(f"{prof}: no zone 3 values")
            continue
        print(f"== {prof}")
        for lvl in LEVELS:
            v4 = values(vals, "PZ-LIB-04", lvl)
            v2 = values(vals, "PZ-LIB-02", lvl)
            v1 = values(vals, "PZ-LIB-01", lvl)
            vg = values(vals, "PZ-GAL-01", lvl)
            v3 = values(vals, "PZ-LIB-03", lvl)
            vb = values(vals, "PZ-BIL-01", lvl)
            vj = values(vals, "PZ-JUL-01", lvl)
            vr = values(vals, "PZ-BIL-02", lvl)
            vm = values(vals, "PZ-JUL-02", lvl)
            balls = set(vb["balls_on_cloth"])
            print(f"  {lvl}: LIB-04 {lib04_decode(v4['card_back'])}; LIB-02 front {lib02_solutions(v2['spines'])} "
                  f"back {lib02_solutions(v2['spines'], 'back')}; LIB-01 missing {lib01_missing(v1)} rows "
                  f"{[r['id'] for r in lib01_rows(v1, lib01_missing(v1)[0])]}; GAL-01 {len(gal01_solutions(vg, lvl, 5))} "
                  f"solution(s); LIB-03 {lib03_order(v3['volumes'], vg['ancestors'])}; BIL-01 pocketed {bil01_pocketed(vb)} "
                  f"subsets {bil01_subsets(vb['rails'], bil01_pocketed(vb))}; JUL-01 {jul01_code(vj)} "
                  f"(no repeat {jul01_code(vj, False)}); BIL-02 rotations "
                  f"{[bil02_rotations(r, vr['slots'], balls) for r in vr['rings']]}; JUL-02 deducible {jul02_deducible(vm)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--gen", choices=("lib02", "bil02"))
    ap.add_argument("--seed", type=int, default=31)
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--release", action="store_true", help="the release answer (spine 9, cells 6–10)")
    args = ap.parse_args()
    data_dir = Path(__file__).resolve().parent.parent / "data"
    if args.report:
        return report(data_dir)
    if args.gen == "lib02":
        if args.release:
            sp = gen_lib02(args.seed, {"easy": 2, "normal": 5, "hard": 8}, spine=9, cell=6,
                           payload=("gear", "wave", "moon", "feather"))
        else:
            sp = gen_lib02(args.seed, {"easy": 2, "normal": 5, "hard": 8})
        print(yaml.safe_dump(sp, default_flow_style=None, width=400))
    elif args.gen == "bil02":
        print(yaml.safe_dump(gen_bil02(args.seed, {
            "easy": [[3, 14], [7, 11], [10, 15]], "normal": [[15, 1], [9, 4], [13, 6]], "hard": [[2, 14], [11, 5], [8, 12]]}),
            default_flow_style=None, width=400))
    return 0


if __name__ == "__main__":
    sys.exit(main())
