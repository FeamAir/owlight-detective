#!/usr/bin/env python3
"""Convert game/data/**/*.yaml into game/content/game_data.json and validate it.

Usage:
    python3 game/tools/data_build.py            # build + validate, exit 1 on errors
    python3 game/tools/data_build.py --check    # validate only, do not write JSON

Authoring format: docs/levels/slice-01-spec.md, section 8.
Godot has no YAML parser, so the game reads the JSON produced here.
"""
from __future__ import annotations

import argparse
import itertools
import json
import math
import re
import sys
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zone2_data  # noqa: E402  zone 2 (slice-02-spec 8–9): loading, checks
import zone3_data  # noqa: E402  zone 3 (slice-03-spec 11): loading, solvers, checks
import zone4_data  # noqa: E402  zone 4 (slice-04-spec 11): loading, solvers, checks
import zone5_data  # noqa: E402  zone 5 (slice-05-spec 11.2): solvers, checks
import zone6_data  # noqa: E402  zone 6 (slice-06-spec 11.2): solvers, checks
import zone7_data  # noqa: E402  zone 7 (slice-07-spec 11.2): solvers, checks
import zone8_data  # noqa: E402  zone 8 (slice-08-spec 11.2): solvers, checks
import zone9_data  # noqa: E402  zone 9 (slice-09-spec 11.2): solvers, checks
import zone10_data  # noqa: E402  zone 10 (slice-10-spec 11.2): solvers, checks
import zone11_data  # noqa: E402  zone 11 (slice-11-spec 11.2): solvers, the maze generator, checks
import zone12_data  # noqa: E402  zone 12 (slice-12-spec 11.2): solvers, the panel simulator, checks
import zone13_data  # noqa: E402  zone 13 (slice-13-spec 11.2): the finale — solvers, the pin generator, checks

GAME_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = GAME_DIR / "data"
OUT_FILE = GAME_DIR / "content" / "game_data.json"
LEVELS = ("easy", "normal", "hard")
SCREENS = ("code_lock", "clock_lock", "deduce", "tracks", "compare",
           # zone 2 (slice-02-spec 11.4, programmer B): tools/zone2_data.py ZONE2_SCREENS
           "wiring", "ledger", "tiles", "box", "differences", "rings", "apply", "automaton", "mirror_lens", "clockwork",
           "board",
           # zone 3 (slice-03-spec 6, 11.2): tools/zone3_data.py ZONE3_SCREENS
           *zone3_data.ZONE3_SCREENS,
           # zone 4 (slice-04-spec 6, 11.2): tools/zone4_data.py ZONE4_SCREENS
           *zone4_data.ZONE4_SCREENS,
           # zone 5 (slice-05-spec 6, 11.2): tools/zone5_data.py ZONE5_SCREENS
           *zone5_data.ZONE5_SCREENS,
           # zone 6 (slice-06-spec 6, 11.2): tools/zone6_data.py ZONE6_SCREENS (CASE-03 — the board of CASE-02)
           *zone6_data.ZONE6_SCREENS,
           # zone 7 (slice-07-spec 6, 11.2): tools/zone7_data.py ZONE7_SCREENS
           *zone7_data.ZONE7_SCREENS,
           # zone 8 (slice-08-spec 6, 11.2): tools/zone8_data.py ZONE8_SCREENS (SEC-03 — the board of zone 4)
           *zone8_data.ZONE8_SCREENS,
           # zone 9 (slice-09-spec 6, 11.2): tools/zone9_data.py ZONE9_SCREENS (CASE-04 — the board of zone 4)
           *zone9_data.ZONE9_SCREENS,
           # zone 10 (slice-10-spec 6, 11.2): tools/zone10_data.py ZONE10_SCREENS (CEL-05 — automatic, at the door)
           *zone10_data.ZONE10_SCREENS,
           # zone 11 (slice-11-spec 6, 11.2): tools/zone11_data.py ZONE11_SCREENS
           *zone11_data.ZONE11_SCREENS,
           # zone 12 (slice-12-spec 6, 11.2): tools/zone12_data.py ZONE12_SCREENS
           *zone12_data.ZONE12_SCREENS,
           # zone 13 (slice-13-spec 6, 11.2): tools/zone13_data.py ZONE13_SCREENS
           *zone13_data.ZONE13_SCREENS)
SPEC_FILE = GAME_DIR.parent / "docs" / "levels" / "slice-01-spec.md"


class Report:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.warnings: list[str] = []

    def err(self, msg: str) -> None:
        self.errors.append(msg)

    def warn(self, msg: str) -> None:
        self.warnings.append(msg)


def load_yaml(rel: str):
    path = DATA_DIR / rel
    with path.open(encoding="utf-8") as fh:
        return yaml.safe_load(fh)


def by_id(items: list[dict], key: str, where: str, rep: Report) -> dict:
    out: dict = {}
    for it in items or []:
        ident = it.get(key)
        if ident is None:
            rep.err(f"{where}: entry without '{key}': {it}")
            continue
        if ident in out:
            rep.err(f"{where}: duplicate id {ident}")
        out[ident] = it
    return out


def merged_strings(rep: Report) -> dict:
    """ui/strings.yaml + ui/strings_*.yaml. A key defined in two real files is an error; a stub (*_stub.yaml) never
    overrides a real key (warning — the stub line can be deleted)."""
    out = dict(load_yaml("ui/strings.yaml")["strings"])
    files = sorted((DATA_DIR / "ui").glob("strings_*.yaml"), key=lambda f: (f.name.endswith("_stub.yaml"), f.name))
    for f in files:
        stub = f.name.endswith("_stub.yaml")
        for k, v in ((load_yaml(f"ui/{f.name}") or {}).get("strings") or {}).items():
            if k in out:
                if stub:
                    rep.warn(f"ui/{f.name}: stub string {k} is defined for real — delete the stub")
                    continue
                rep.err(f"ui/{f.name}: string {k} already defined")
            out[k] = v
    return out


def merged_lines(rep: Report) -> list:
    """All lines/*.yaml: lines_ru_en.yaml, zone files, then stubs (*_stub.yaml) — a stub never overrides a real line."""
    files = sorted((DATA_DIR / "lines").glob("*.yaml"), key=lambda f: (f.name.endswith("_stub.yaml"), f.name))
    out, seen = [], set()
    for f in files:
        stub = f.name.endswith("_stub.yaml")
        for ln in (load_yaml(f"lines/{f.name}") or {}).get("lines", []) or []:
            if stub and ln.get("line_id") in seen:
                rep.warn(f"lines/{f.name}: stub line {ln.get('line_id')} is defined for real — delete the stub")
                continue
            seen.add(ln.get("line_id"))
            out.append(ln)
    return out


def load_all(rep: Report) -> dict:
    slice_ = load_yaml("slices/slice_01.yaml")["slice"]
    nb = load_yaml("world/notebook.yaml")
    values_test = load_yaml("values/test.yaml") or {}
    values_release = load_yaml("values/release.yaml") or {}
    data = {
        "meta": {"format": 1, "source": "game/data (YAML)", "generator": "game/tools/data_build.py"},
        "slice": slice_,
        "locations": by_id(load_yaml("world/locations.yaml")["locations"], "id", "locations", rep),
        "viewpoints": by_id(load_yaml("world/viewpoints.yaml")["viewpoints"], "id", "viewpoints", rep),
        "hotspots": by_id(load_yaml("world/hotspots.yaml")["hotspots"], "id", "hotspots", rep),
        "items": by_id(load_yaml("world/items.yaml")["items"], "id", "items", rep),
        "clues": by_id(nb.get("clues"), "id", "clues", rep),
        "documents": by_id(nb.get("documents"), "id", "documents", rep),
        "snapshots": by_id(nb.get("snapshots"), "id", "snapshots", rep),
        "codes": by_id(nb.get("codes"), "id", "codes", rep),
        "questions": by_id(nb.get("questions"), "id", "questions", rep),
        "goals": by_id(nb.get("goals"), "id", "goals", rep),
        "people": by_id(nb.get("people"), "id", "people", rep),
        # v2.0 «дневник дела» (designer 6): the night chronicle, the case questions, when «Что доказывает» appears
        # M-11: numbers of the texts from values (values/text_params.yaml; check_card_numbers, check_text_numbers)
        "text_params": (load_yaml("values/text_params.yaml") or {}).get("text_params") or {},
        "diary": {"chronicle": nb.get("chronicle") or {}, "case_questions": nb.get("case_questions") or [],
                  "clue_proves_after": nb.get("clue_proves_after") or {}, "margin_notes": nb.get("margin_notes") or [],
                  "casepage": nb.get("casepage") or []},
        "gates": by_id(load_yaml("world/gates.yaml")["gates"], "id", "gates", rep),
        "events": by_id(load_yaml("world/events.yaml")["events"], "id", "events", rep),
        "signs": by_id(load_yaml("world/signs.yaml")["signs"], "id", "signs", rep),
        "progression": load_yaml("progression.yaml"),
        # all lines/*.yaml (lines_ru_en.yaml + stubs such as lines_zone2_stub.yaml); duplicate IDs are errors
        "lines": by_id(merged_lines(rep), "line_id", "lines", rep),
        "speakers": by_id(load_yaml("people/speakers.yaml")["speakers"], "id", "speakers", rep),
        "strings": merged_strings(rep),
        "values": {"test": values_test, "release": values_release},
        "difficulty_profile": load_yaml("difficulty_profile.yaml"),
        "layouts": load_yaml("puzzles/layouts.yaml") or {},
    }
    anchors_path = DATA_DIR / "world" / "pano_anchors.yaml"
    data["pano_anchors"] = load_yaml("world/pano_anchors.yaml") if anchors_path.exists() else {}
    data["nodes"] = by_id(data["progression"]["nodes"], "id", "progression.nodes", rep)
    data["audio"] = load_yaml("audio/sound_map.yaml") if (DATA_DIR / "audio" / "sound_map.yaml").exists() else {}
    data["ambient_fx_src"] = load_yaml("world/ambient_fx.yaml") if (DATA_DIR / "world" / "ambient_fx.yaml").exists() else {}
    data["pano_fx"] = load_yaml("world/pano_fx.yaml") if (DATA_DIR / "world" / "pano_fx.yaml").exists() else {}
    ps = DATA_DIR / "world" / "people_sprites.yaml"
    data["people_sprites"] = (load_yaml("world/people_sprites.yaml") or {}).get("sprites", []) if ps.exists() else []
    # rework 30.11 (designer 2.3): layers of the things the player takes (tools/render_layers.sh) — the game reads them
    il = DATA_DIR / "world" / "item_layers.yaml"
    data["item_layers"] = (load_yaml("world/item_layers.yaml") or {}).get("items", {}) if il.exists() else {}
    # zone 3 (slice-03 5.5): patch layers of painted viewpoints — when (patches.yaml), where (patch_layers.yaml, generated)
    pz = DATA_DIR / "world" / "patches.yaml"
    data["patches"] = (load_yaml("world/patches.yaml") or {}).get("patches", {}) if pz.exists() else {}
    pl = DATA_DIR / "world" / "patch_layers.yaml"
    data["patch_layers"] = (load_yaml("world/patch_layers.yaml") or {}).get("patches", {}) if pl.exists() else {}
    # owner 10.12: item cards — a thing tapped without a close-up of its own shows large in a frame (tools/cut_cards.py)
    ic = DATA_DIR / "world" / "item_cards.yaml"
    data["item_cards_src"] = (load_yaml("world/item_cards.yaml") or {}) if ic.exists() else {}
    npcs = DATA_DIR / "people" / "npcs.yaml"
    npc_doc = (load_yaml("people/npcs.yaml") or {}) if npcs.exists() else {}
    data["npc_anchors_src"] = npc_doc.get("anchors", []) or []
    # v1.4: people in the world (placements, dialogs, topics) — the game reads it as d["npcs"] (scripts/core/npc_logic.gd)
    data["npcs"] = {"npcs": by_id(npc_doc.get("npcs", []) or [], "id", "npcs.npcs", rep),
                    "dialogs": by_id(npc_doc.get("dialogs", []) or [], "id", "npcs.dialogs", rep)}
    data["_topic_ids"] = {t.get("id") for dl in data["npcs"]["dialogs"].values() for t in (dl.get("topics") or [])}
    return data


# ---------------------------------------------------------------- reference checks

def check_line(d: dict, rep: Report, line_id, where: str) -> None:
    if line_id is None:
        return
    if line_id not in d["lines"]:
        rep.err(f"{where}: unknown line {line_id}")


def check_string(d: dict, rep: Report, key, where: str) -> None:
    if key is None:
        return
    if key not in d["strings"]:
        rep.err(f"{where}: unknown UI string key '{key}'")


_CARD_NUM_RE = re.compile(r"\d{1,2}:\d{2}|\d+")
_CARD_TIME_RE = re.compile(r"^\d{1,2}:\d{2}$")
_TIME_IN_RE = re.compile(r"(?<![\d:])\d{1,2}:\d{2}(?![\d:])")


def _values_entry(vals: dict, ident: str, lvl: str) -> dict:
    """As GameData.values: `all` + top-level keys + the level's dict."""
    e = vals.get(ident) or {}
    out = dict(e.get("all") or {}) if isinstance(e.get("all"), dict) else {}
    for k, v in e.items():
        if k not in ("easy", "normal", "hard", "all"):
            out[k] = v
    if isinstance(e.get(lvl), dict):
        out.update(e[lvl])
    return out


def _values_at(vals: dict, path: str, lvl: str):
    """As GameData.values_at: «ID.key.key…» for a level; {level} — the level; a list item by index or by its id."""
    parts = path.replace("{level}", lvl).split(".")
    cur = _values_entry(vals, parts[0], lvl)
    for p in parts[1:]:
        if isinstance(cur, dict):
            cur = cur.get(p)
        elif isinstance(cur, list) and p.isdigit() and int(p) < len(cur):
            cur = cur[int(p)]
        elif isinstance(cur, list):
            cur = next((x for x in cur if isinstance(x, dict) and str(x.get("id")) == p), None)
        else:
            return None
        if cur is None:
            return None
    return cur


def _values_leaves(x, path: list, out: list) -> None:
    if isinstance(x, dict):
        for k, v in x.items():
            _values_leaves(v, path + [str(k)], out)
    elif isinstance(x, list):
        for i, v in enumerate(x):
            _values_leaves(v, path + [str(i)], out)
    else:
        out.append((".".join(path), x))


def _num_str(x) -> str:
    return str(int(x)) if isinstance(x, float) and x == int(x) else str(x)


def _profiles(d: dict) -> dict:
    """values profile → entries as the game sees them (release falls back to test per ID)."""
    return {"test": d["values"]["test"] or {}, "release": {**(d["values"]["test"] or {}), **(d["values"]["release"] or {})}}


def fmt_duration(d: dict, minutes: int, lang: str) -> str:
    """As TicketView.fmt_duration: «2 ч 45 мин», «2 ч», «6 мин» (ticket.fmt.duration*)."""
    h, m = divmod(int(minutes), 60)
    key = "ticket.fmt.duration_h" if m == 0 else "ticket.fmt.duration_m" if h == 0 else "ticket.fmt.duration"
    return _fill(str((d["strings"].get(key) or {}).get(lang, "")), {"h": h, "m": m})


def text_param_value(d: dict, spec, vals: dict, lvl: str, lang: str = "ru"):
    """One values/text_params.yaml entry for a profile, level and language (None — not on this level).
    spec: "values.<ID>.<key>…" or {from: …, else: [other paths], fmt: time | duration}."""
    if not isinstance(spec, dict):
        spec = {"from": spec}
    v = None
    for path in [spec.get("from")] + list(spec.get("else") or []):
        v = _values_at(vals, str(path)[len("values."):], lvl) if str(path).startswith("values.") else None
        if v is not None:
            break
    if v is None:
        return None
    fmt = spec.get("fmt")
    if fmt == "time":
        m = _TIME_IN_RE.findall(str(v))
        return m[-1] if m else None
    if fmt == "duration":
        return fmt_duration(d, int(v), lang)
    if isinstance(v, list):
        return ", ".join(_num_str(x) for x in v)
    return _num_str(v)


def text_params_py(d: dict, prof: str, lvl: str, lang: str) -> dict:
    """{name: text} of values/text_params.yaml for a profile, level, language (as GameData)."""
    vals = _profiles(d)[prof]
    out = {}
    for name, spec in (d.get("text_params") or {}).items():
        v = text_param_value(d, spec, vals, lvl, lang)
        if v is not None:
            out[name] = v
    return out


def card_text_keys(d: dict) -> dict:
    """UI string key → where, for the texts of the notebook cards (clues, snapshots, codes, the nb.clue.* fields)."""
    out: dict[str, str] = {}
    for coll in ("clues", "snapshots", "codes"):
        for cid, c in (d.get(coll) or {}).items():
            for f, v in (c or {}).items():
                if isinstance(v, str) and v in d["strings"] and f not in ("id", "source", "line"):
                    out.setdefault(v, f"{coll} {cid}.{f}")
            for tw in (c or {}).get("text_when") or []:      # zone 3: the text changes with the state
                k = str((tw or {}).get("text", "")) if isinstance(tw, dict) else ""
                if k in d["strings"]:
                    out.setdefault(k, f"{coll} {cid}.text_when")
    for k in d["strings"]:
        if str(k).startswith("nb.clue."):
            out.setdefault(k, "card field")
    return out


def check_text_params(d: dict, rep: Report) -> dict:
    """values/text_params.yaml: every entry resolves on at least one level of test and of release. → literal → names
    (the numbers the entries give, ≥ 2 characters, any profile / level)."""
    literals: dict[str, set] = {}
    for name, spec in (d.get("text_params") or {}).items():
        src = spec.get("from") if isinstance(spec, dict) else spec
        if not str(src).startswith("values."):
            rep.err(f"values/text_params.yaml {name}: {src!r} is not values.<ID>.<key>")
            continue
        if isinstance(spec, dict) and spec.get("fmt") not in (None, "time", "duration"):
            rep.err(f"values/text_params.yaml {name}: fmt {spec.get('fmt')!r} (time / duration)")
        # decision 85: release falls back to test per ID, so an ID with no release entry gives the release player the
        #   test number and check_text_numbers sees no difference (doc.clip001 «17:20»). An ID of a substitution must
        #   have its own release entry, or say `same_in_release: true` (a story constant, the same in both).
        if not (isinstance(spec, dict) and spec.get("same_in_release")):
            for path in [src] + (list(spec.get("else") or []) if isinstance(spec, dict) else []):
                ident = str(path).split(".")[1] if str(path).count(".") >= 2 else ""
                if ident and ident in (d["values"]["test"] or {}) and ident not in (d["values"]["release"] or {}):
                    rep.err(f"values/text_params.yaml {name}: {ident} has no entry in values/release.yaml — the "
                            f"release would show the test number; add it (or same_in_release: true for a story constant)")
        for prof, vals in _profiles(d).items():
            got = [text_param_value(d, spec, vals, lvl) for lvl in LEVELS]
            if all(g is None for g in got):
                rep.err(f"values/text_params.yaml {name}: {src} not found on any level ({prof})")
            for g in got:
                if g is None or (isinstance(spec, dict) and spec.get("decoy")):   # decoy: small numbers of a prop
                    continue
                parts = g.split(", ") if not (isinstance(spec, dict) and spec.get("fmt") == "duration") else []
                for x in parts:
                    if len(x) >= 2:
                        literals.setdefault(x, set()).add(name)
    return literals


def check_release_levels(d: dict, rep: Report) -> None:
    """An entry in both values files has the same level rows (easy / normal / hard) in each: release replaces the test
    entry whole (no fallback per level), so a level missing in release silently gives that level `all` only — PZ-DIN-02
    lost its screen modes in release that way (QA zone 11 r1)."""
    t, r = d["values"]["test"] or {}, d["values"]["release"] or {}
    for ident in sorted(set(t) & set(r)):
        if not (isinstance(t[ident], dict) and isinstance(r[ident], dict)):
            continue
        lt = {k for k in ("easy", "normal", "hard") if k in t[ident]}
        lr = {k for k in ("easy", "normal", "hard") if k in r[ident]}
        if lt != lr:
            rep.err(f"values: {ident} has level rows {sorted(lt) or '—'} in test.yaml but {sorted(lr) or '—'} in "
                    f"release.yaml — release replaces the whole entry, so the levels must be the same")


def check_card_numbers(d: dict, rep: Report) -> None:
    """M-11 (QA zone 10 r1; CLAUDE.md «texts with numbers take them from values»). The numbers of the notebook cards
    come from the values profile: values/text_params.yaml {name: values.<ID>.<key>…} → {name} in the text.
    1) every text_params entry resolves in test and release;
    2) a card text has no literal of a text_params number (any profile, any level) — write {name};
    3) a card has no params: of its own named as a text_params entry (it would shadow the values);
    4) a time HH:MM of a named values key (not an answer list) is not written into a card text literally."""
    defs = d.get("text_params") or {}
    literals = check_text_params(d, rep)
    times: dict[str, set] = {}
    for prof, vals in _profiles(d).items():
        for ident, e in vals.items():
            leaves: list = []
            _values_leaves(e, [str(ident)], leaves)
            for p, x in leaves:
                last = p.rsplit(".", 1)[-1]
                if isinstance(x, str) and _CARD_TIME_RE.match(x) and not last.isdigit() and ".answer" not in p:
                    times.setdefault(x, set()).add(p)
    for key, where in sorted(card_text_keys(d).items()):
        s = d["strings"].get(key) or {}
        for lang in ("ru", "en"):
            text = re.sub(r"\{[^}]*\}", " ", str(s.get(lang, "")))
            for tok in set(_CARD_NUM_RE.findall(text)):
                if tok in literals:
                    rep.err(f"{where}: {key} ({lang}) writes {tok} — a values number, use "
                            + " / ".join("{%s}" % n for n in sorted(literals[tok])) + " (values/text_params.yaml)")
                elif tok in times:
                    rep.err(f"{where}: {key} ({lang}) writes {tok} — a values time ({', '.join(sorted(times[tok])[:3])}); "
                            "add it to values/text_params.yaml and use {name}")
    for coll in ("clues", "snapshots", "codes"):
        for cid, c in (d.get(coll) or {}).items():
            for k in ((c or {}).get("params") or {}):
                if k in defs:
                    rep.err(f"{coll} {cid}: params.{k} shadows text_params.{k} (values) — remove it")


def check_text_numbers(d: dict, rep: Report) -> None:
    """M-11, lines and UI strings (release.yaml header): a time HH:MM written into a line or a UI string that is a
    values time which is not the same in test and release (the same values path) — the release player would read the
    test time. Write {name} (values/text_params.yaml, or the zone's text params). Explicit template params of a line
    ({departure}…) are not literals; a line with templates is checked in its templates and its text."""
    t, r = _profiles(d)["test"], _profiles(d)["release"]

    def leaves(vals):
        out = {}
        for ident, e in vals.items():
            lst: list = []
            _values_leaves(e, [str(ident)], lst)
            out.update(lst)
        return out
    lt, lr = leaves(t), leaves(r)
    var: dict[str, set] = {}
    for p in set(lt) | set(lr):
        a, b = str(lt.get(p, "")), str(lr.get(p, ""))
        if a != b:
            for tok in _TIME_IN_RE.findall(a) + _TIME_IN_RE.findall(b):
                var.setdefault(tok, set()).add(p)

    def scan(where: str, text) -> None:
        plain = re.sub(r"\{[^}]*\}", " ", str(text or ""))
        for tok in sorted(set(_TIME_IN_RE.findall(plain))):
            if tok in var:
                rep.err(f"{where} writes {tok} — a values time that differs in test / release "
                        f"({', '.join(sorted(var[tok])[:2])}); use a {{name}} (values/text_params.yaml)")
    for key, s in d["strings"].items():
        for lang in ("ru", "en"):
            scan(f"string {key} ({lang})", (s or {}).get(lang))
    for lid, ln in d["lines"].items():
        for f in ("text_ru", "text_en", "template_ru", "template_en"):
            scan(f"line {lid}.{f}", ln.get(f))


def check_margin_notes(d: dict, rep: Report) -> None:
    """«Поля Клары» (notebook.yaml margin_notes) and «Страница дела» (notebook.yaml casepage): every entry has a known
    text of its own prefix and a condition; every nb.margin.* / nb.casepage.* key of the strings is wired exactly once
    (a written line nobody can see is a lost line)."""
    for coll, prefix in (("margin_notes", "nb.margin."), ("casepage", "nb.casepage.")):
        seen: dict[str, int] = {}
        for i, n in enumerate((d.get("diary") or {}).get(coll) or []):
            w = f"notebook {coll}[{i}]"
            key = str((n or {}).get("text", ""))
            if not key.startswith(prefix):
                rep.err(f"{w}: text {key!r} is not an {prefix}* key")
            check_string(d, rep, key, w)
            for lang in ("ru", "en"):
                if key in d["strings"] and not str((d["strings"][key] or {}).get(lang, "")).strip():
                    rep.err(f"{w}: {key} has no {lang} text")
            if "when" not in (n or {}):
                rep.err(f"{w}: {key} has no when — the entry would be there from the start")
            unknown = set(n or {}) - {"text", "when", "service"}
            if unknown:
                rep.err(f"{w}: unknown keys {sorted(unknown)}")
            check_condition(d, rep, (n or {}).get("when"), w)
            seen[key] = seen.get(key, 0) + 1
        for key, c in seen.items():
            if c > 1:
                rep.err(f"notebook {coll}: {key} is wired {c} times")
        for key in d["strings"]:
            if str(key).startswith(prefix) and key not in seen:
                rep.err(f"notebook {coll}: {key} (ui strings) is not wired — add it with its when")


def known_entity(d: dict, ident: str) -> bool:
    for coll in ("items", "clues", "documents", "snapshots", "gates", "questions", "goals", "codes"):
        if ident in d[coll]:
            return True
    return ident in d["nodes"]


def check_condition_flag(d: dict, rep: Report, flag: str, where: str) -> None:
    """Flags: seen.<x>, solved.<PZ>, has.<IT>, ev.<EV>, vp.<VP>, line.<DLG>, difficulty.<lvl>."""
    if not isinstance(flag, str) or "." not in flag:
        rep.err(f"{where}: malformed flag '{flag}'")
        return
    kind, ident = flag.split(".", 1)
    if kind == "solved" and ident not in d["nodes"]:
        rep.err(f"{where}: solved.{ident} — unknown puzzle")
    elif kind == "has" and ident not in d["items"]:
        rep.err(f"{where}: has.{ident} — unknown item")
    elif kind == "vp" and ident not in d["viewpoints"]:
        rep.err(f"{where}: vp.{ident} — unknown viewpoint")
    elif kind == "line" and ident not in d["lines"]:
        rep.err(f"{where}: line.{ident} — unknown line")
    elif kind == "ev" and ident not in d["events"]:
        rep.err(f"{where}: ev.{ident} — unknown event")
    elif kind == "difficulty" and ident not in LEVELS:
        rep.err(f"{where}: difficulty.{ident} — unknown level")
    elif kind == "heard" and ident not in d.get("_topic_ids", set()):
        rep.err(f"{where}: heard.{ident} — unknown topic")
    elif kind == "met" and ident not in (d.get("npcs") or {}).get("dialogs", {}):
        rep.err(f"{where}: met.{ident} — unknown dialog")
    elif kind == "has_clue" and ident not in d["clues"]:
        rep.err(f"{where}: has_clue.{ident} — unknown clue")
    elif kind == "has_doc" and ident not in d["documents"]:
        rep.err(f"{where}: has_doc.{ident} — unknown document")
    elif kind in ("ready", "taken") and ident not in d["nodes"] and ident not in d["items"]:
        rep.err(f"{where}: {kind}.{ident} — unknown puzzle / item")
    # zone 2: has_clue.<CL>, has_doc.<DOC>, ready.<PZ> (requirements met, not solved), taken.<IT>, tried.<x>
    elif kind not in ("seen", "solved", "has", "vp", "line", "ev", "difficulty", "heard", "met", "gate", "tut",
                      "has_clue", "has_doc", "ready", "taken", "tried"):
        rep.err(f"{where}: unknown flag kind '{kind}'")


def check_reactions_until(d: dict, rep: Report) -> None:
    """QA full-run r1 Н-8: `slice.reactions_until` (slice_02/03/04.yaml) ends a zone's house reactions — Zone2.reactions
    reads it as one flag (st.has), so it must be a single known flag; a typo would keep the reactions on forever."""
    for key in ("slice2", "slice3", "slice4"):
        sl = d.get(key) or {}
        if "reactions_until" not in sl:
            continue
        cond = sl["reactions_until"]
        where = f"{key} reactions_until"
        if not isinstance(cond, str):
            rep.err(f"{where}: must be one flag (Zone2.reactions reads it with st.has), got {cond!r}")
            continue
        n = len(rep.errors)
        check_condition_flag(d, rep, cond, where)
        if len(rep.errors) == n and cond.split(".", 1)[0] not in ("ev", "solved", "line", "vp"):
            rep.err(f"{where}: {cond} — the end of a zone is an event, a solved step, a line or a place")


def check_condition(d: dict, rep: Report, cond, where: str) -> None:
    if cond is None:
        return
    if isinstance(cond, str):
        check_condition_flag(d, rep, cond, where)
    elif isinstance(cond, list):
        for c in cond:
            check_condition(d, rep, c, where)
    elif isinstance(cond, dict):
        for key in ("flag", "not_flag"):
            if key in cond:
                check_condition_flag(d, rep, cond[key], where)
        # v1.4 (npcs.yaml): heard: <TOPIC>, met: <DIALOG>, not / all / any
        if "heard" in cond:
            check_condition_flag(d, rep, f"heard.{cond['heard']}", where)
        if "met" in cond:
            check_condition_flag(d, rep, f"met.{cond['met']}", where)
        if "not" in cond:
            check_condition(d, rep, cond["not"], where)
        for key in ("all", "any"):
            if key in cond:
                if not isinstance(cond[key], list):
                    rep.err(f"{where}: {key} must be a list")
                else:
                    for c in cond[key]:
                        check_condition(d, rep, c, where)
        unknown = set(cond) - {"flag", "not_flag", "heard", "met", "not", "all", "any", "ui", "levels", "line"}
        if unknown:
            rep.err(f"{where}: unknown condition keys {sorted(unknown)}")


def check_effects(d: dict, rep: Report, eff: dict | None, where: str) -> None:
    if not eff:
        return
    check_line(d, rep, eff.get("line"), where)
    check_line(d, rep, eff.get("line_once"), where)
    for ln in eff.get("lines", []) or []:
        check_line(d, rep, ln, where)
    for g in eff.get("give", []) or []:
        if not known_entity(d, g):
            rep.err(f"{where}: give unknown entity {g}")
    for i, si in enumerate(eff.get("set_if", []) or []):
        if not isinstance(si, dict) or "when" not in si or not si.get("set"):
            rep.err(f"{where}: set_if[{i}] needs when and set")
            continue
        check_condition(d, rep, si["when"], f"{where} set_if[{i}]")
    q = eff.get("question")
    if q is not None:
        qid = q["id"] if isinstance(q, dict) else q
        if qid not in d["questions"]:
            rep.err(f"{where}: unknown question {qid}")
    snap = eff.get("autosnap")
    if isinstance(snap, dict):
        for lvl, sid in snap.items():
            if not isinstance(sid, str) or sid not in d["snapshots"]:
                rep.err(f"{where}: autosnap.{lvl} must be a snapshot ID, got {sid!r}")
    code = eff.get("autocode")
    if isinstance(code, dict):
        for lvl, cid in code.items():
            if cid not in d["codes"]:
                rep.err(f"{where}: unknown code {cid}")
    if "open_puzzle" in eff and eff["open_puzzle"] not in d["nodes"]:
        rep.err(f"{where}: unknown puzzle {eff['open_puzzle']}")
    if "puzzle" in eff and eff["puzzle"] not in d["nodes"]:
        rep.err(f"{where}: unknown puzzle {eff['puzzle']}")
    if "doc" in eff and eff["doc"] not in d["documents"]:
        rep.err(f"{where}: unknown document {eff['doc']}")
    tut = eff.get("tutorial_if")
    if tut:
        check_string(d, rep, tut.get("ui"), where)
        check_condition(d, rep, tut, where)


def check_references(d: dict, rep: Report) -> None:
    for vid, vp in d["viewpoints"].items():
        w = f"viewpoint {vid}"
        if vp.get("location") not in d["locations"]:
            rep.err(f"{w}: unknown location {vp.get('location')}")
        check_line(d, rep, vp.get("first_entry_line"), w)
        check_string(d, rep, f"vp.{vid}", w)
        for ex in vp.get("exits", []):
            if ex["to"] not in d["viewpoints"]:
                rep.err(f"{w}: exit to unknown viewpoint {ex['to']}")
            if "gate" in ex and ex["gate"] not in d["gates"]:
                rep.err(f"{w}: exit gate unknown {ex['gate']}")
            check_line(d, rep, ex.get("first_use_line"), w)
            emk = ex.get("mark")
            if emk is not None and (not isinstance(emk, dict) or set(emk) - {"dyaw", "dpitch"} or
                                    not all(isinstance(v, (int, float)) for v in emk.values())):
                rep.err(f"{w}: exit to {ex['to']}: mark must be {{dyaw, dpitch}} in degrees, got {emk!r}")
            if ex.get("on_locked", {}).get("open_puzzle") not in (None, *d["nodes"].keys()):
                rep.err(f"{w}: on_locked puzzle unknown")
        for hs in vp.get("hotspots", []):
            if hs not in d["hotspots"]:
                rep.err(f"{w}: unknown hotspot {hs}")
            elif d["hotspots"][hs].get("vp") != vid:
                rep.err(f"{w}: hotspot {hs} belongs to {d['hotspots'][hs].get('vp')}")
        eo = vp.get("on_enter_once_when")
        if eo:
            check_condition(d, rep, eo, w)
            check_line(d, rep, eo.get("line"), w)
        for ov in vp.get("overlays", []) or []:
            if "only_if" in ov:
                check_condition(d, rep, ov["only_if"], f"{w} overlay {ov['id']}")
            if ov.get("kind") not in ("sign", "wallclock", "drawer"):
                rep.err(f"{w}: overlay {ov['id']} unknown kind {ov.get('kind')}")
            if ov.get("kind") == "wallclock":
                # the hands show a time of the values (never drawn from code): every profile, every level it is shown on
                tf = str(ov.get("time_from", ""))
                pz, *keys = tf.split(".")
                levels = [ov["only_if"].split(".", 1)[1]] if str(ov.get("only_if", "")).startswith("difficulty.") else \
                    ["easy", "normal", "hard"]
                if not keys:
                    rep.err(f"{w}: overlay {ov['id']}: wallclock needs time_from: <PZ-ID>.<key>[.<key>…]")
                for prof, pv in ([] if not keys else d["values"].items()):
                    entry = pv.get(pz) if isinstance(pv, dict) and pz in pv else d["values"]["test"].get(pz)
                    for lv in levels:
                        v = dict((entry or {}).get("all", {}) or {})
                        v.update({k: x for k, x in (entry or {}).items() if k not in ("all", "easy", "normal", "hard")})
                        v.update((entry or {}).get(lv, {}) or {})
                        for k in keys:
                            v = v.get(k) if isinstance(v, dict) else None
                        if not (isinstance(v, str) and re.fullmatch(r"\d{1,2}:\d{2}", v)):
                            rep.err(f"{w}: overlay {ov['id']}: {tf} for {prof}/{lv} is {v!r}, not HH:MM")
            sign = ov.get("sign")
            if sign:
                pz, _, key = sign["from"].partition(".")
                if pz not in d["values"]["test"]:
                    rep.err(f"{w}: overlay {ov['id']} reads unknown values '{pz}'")
    for hid, hs in d["hotspots"].items():
        w = f"hotspot {hid}"
        if hs.get("vp") not in d["viewpoints"]:
            rep.err(f"{w}: unknown vp {hs.get('vp')}")
        elif hid not in d["viewpoints"][hs["vp"]].get("hotspots", []):
            rep.err(f"{w}: not listed in viewpoint {hs['vp']}")
        pos = hs.get("pos", {})
        for k in ("yaw", "pitch", "size_deg"):
            if not isinstance(pos.get(k), (int, float)):
                rep.err(f"{w}: pos.{k} missing")
        hit = hs.get("hit")
        if hit is not None:
            if not isinstance(hit, dict) or not hit or set(hit) - {"left", "right", "up", "down"} or \
                    not all(isinstance(v, (int, float)) and v > 0 for v in hit.values()):
                rep.err(f"{w}: hit must be {{left, right, up, down}} with positive degrees, got {hit!r}")
        mark = hs.get("mark")
        if mark is not None:
            if not isinstance(mark, dict) or not all(isinstance(mark.get(k, 0), (int, float)) for k in ("dyaw", "dpitch")):
                rep.err(f"{w}: mark needs numeric dyaw/dpitch, got {mark!r}")
            else:
                check_string(d, rep, mark.get("label_key"), f"{w} mark")
                if mark.get("icon", "door") not in ("door", "outdoor"):
                    rep.err(f"{w}: mark icon must be door/outdoor")
        act = hs.get("action", {})
        check_effects(d, rep, act, w)
        if act.get("lines") and act.get("kind") not in ("line", "locked"):
            rep.err(f"{w}: action.lines (variants for repeated taps) works with kind line/locked only")
        for st in act.get("states", []) or []:
            check_condition(d, rep, st.get("when"), w)
            check_effects(d, rep, st, w)
        check_effects(d, rep, hs.get("on_first"), w)
        if "only_if" in hs:
            check_condition(d, rep, hs["only_if"], w)
        if act.get("kind") == "locked":
            check_line(d, rep, act.get("line"), w)
            if act.get("gate") not in d["gates"]:
                rep.err(f"{w}: unknown gate {act.get('gate')}")
    boundary = {b["hotspot"]: b for b in d["slice"].get("boundary_exits", [])}
    for hid, b in boundary.items():
        if hid not in d["hotspots"]:
            rep.err(f"slice.boundary_exits: unknown hotspot {hid}")
        check_line(d, rep, b.get("line"), "slice.boundary_exits")
        for ln in b.get("lines", []) or []:
            check_line(d, rep, ln, "slice.boundary_exits")
        if b.get("question") is not None and b["question"] not in d["questions"]:
            rep.err(f"slice.boundary_exits {hid}: unknown question {b['question']}")
    # zone 2 (slice-02-spec 8.1): zone 1 hands over to the house through slice.handoff (the old slice.end is gone)
    end = d["slice"].get("handoff") or d["slice"].get("end") or {}
    check_line(d, rep, end.get("line_on_enter"), "slice.handoff")
    check_line(d, rep, (end.get("confirm_if_unsolved") or {}).get("line"), "slice.end")
    ho = d["slice"].get("handoff")
    if ho is not None:
        if ho.get("event") not in d["events"]:
            rep.err(f"slice.handoff: unknown event {ho.get('event')}")
        if (ho.get("after") or {}).get("to") not in d["viewpoints"]:
            rep.err(f"slice.handoff.after: unknown viewpoint {(ho.get('after') or {}).get('to')}")
        if (ho.get("trigger") or {}).get("tap") not in d["hotspots"]:
            rep.err("slice.handoff.trigger: unknown hotspot")
    for sp in d["slice"].get("debug", {}).get("start_points", []):
        check_string(d, rep, sp.get("label_key"), "slice.debug.start_points")
        if sp["vp"] not in d["viewpoints"]:
            rep.err(f"slice.debug.start_points: unknown vp {sp['vp']}")
        for pz in sp.get("solved", []):
            if pz not in d["nodes"]:
                rep.err(f"slice.debug.start_points: unknown puzzle {pz}")
    for iid, it in d["items"].items():
        check_string(d, rep, it.get("name_key"), f"item {iid}")
        check_string(d, rep, it.get("desc_key"), f"item {iid}")
        for lvl, key in (it.get("desc_key_by_level") or {}).items():
            if lvl not in LEVELS:
                rep.err(f"item {iid}: desc_key_by_level {lvl!r} is not a level")
            check_string(d, rep, key, f"item {iid} ({lvl})")
    # decision 88 (spec 13 19.4): on hard F6's sign is smeared — nothing about F6 names the moon (it gives SE in
    #   OBS-05): the description, the card CL-PATH-F6, the case page of zone 10; the icon has a hard variant
    f6 = d["items"].get("IT-FEATHER-6") or {}
    c6 = d["clues"].get("CL-PATH-F6") or {}
    hard6 = {"item IT-FEATHER-6 description": (f6.get("desc_key_by_level") or {}).get("hard") or f6.get("desc_key"),
             "card CL-PATH-F6": (c6.get("text_by_level_keys") or {}).get("hard") or c6.get("text"),
             "case page of zone 10": "nb.casepage.zone10.hard" if "nb.casepage.zone10.hard" in d["strings"]
             else "nb.casepage.zone10"}
    for what, k6 in hard6.items():
        for lang in ("ru", "en"):
            t6 = str((d["strings"].get(k6) or {}).get(lang, ""))
            if re.search(r"лун|moon", t6, re.I):
                rep.err(f"{what} on hard: {k6} ({lang}) names the moon — it gives F6's side SE away (decision 88)")
    ic6 = ((f6.get("inspect") or {}).get("asset_by_level") or {}).get("hard")
    if f6 and not ic6:
        rep.err("item IT-FEATHER-6: no hard icon (inspect.asset_by_level.hard) — the moon is cut in it (decision 88)")
    elif f6 and not (GAME_DIR / "assets" / "items" / f"{ic6}.png").exists():
        rep.warn(f"item IT-FEATHER-6: {ic6}.png not drawn yet (artist 2) — the game darkens item_feather6 meanwhile")
    for coll, key in (("clues", "text"), ("questions", "text"), ("goals", "text"),
                      ("documents", "title"), ("snapshots", "title"), ("codes", "title"), ("people", "name_key")):
        for ident, ent in d[coll].items():
            check_string(d, rep, ent.get(key), f"{coll} {ident}")
    for ident, doc in d["documents"].items():
        if "text_by_level" in doc:
            for lvl in LEVELS:
                check_string(d, rep, f"{doc['text_by_level']}.{lvl}", f"document {ident}")
        check_line(d, rep, doc.get("line"), f"document {ident}")
        # QA zone 8 paint r1 С-6: the painted close-up behind the paper / above the text must be there
        pics = [doc.get("backdrop")] + list((doc.get("picture_by_level") or {}).values())
        for lvl in (doc.get("picture_by_level") or {}):
            if lvl not in LEVELS:
                rep.err(f"document {ident}: picture_by_level {lvl!r} is not a level")
        for pic in pics:
            if pic is not None and not (GAME_DIR / "assets" / "cu" / f"{pic}.jpg").exists():
                rep.err(f"document {ident}: close-up {pic} not in assets/cu")
    for gid, g in d["goals"].items():
        check_condition_flag(d, rep, g["opens_on"], f"goal {gid}")
        check_condition_flag(d, rep, g["closes_on"], f"goal {gid}")
        for f in g.get("closes_on_any", []) or []:
            check_condition_flag(d, rep, f, f"goal {gid} closes_on_any")
        for f in g.get("opens_on_any", []) or []:
            check_condition_flag(d, rep, f, f"goal {gid} opens_on_any")
        check_string(d, rep, g.get("text_hard"), f"goal {gid}")
    # QA full-run r1 Н-2 / r2 Н-14: every notebook question is answered somewhere (closes_on / closes_on_any), its
    #   flags known; one that stays open to the end says why (stays_open: <reason>)
    for qid, q in d["questions"].items():
        closes = ([q["closes_on"]] if q.get("closes_on") else []) + list(q.get("closes_on_any") or [])
        for f in closes:
            check_condition_flag(d, rep, f, f"question {qid} closes_on")
        if not closes and not q.get("stays_open"):
            rep.err(f"question {qid}: never closes — give closes_on (where the game answers it) or stays_open: <why>")
    for pid, p in d["people"].items():
        for ln in p.get("facts", []):
            check_line(d, rep, ln, f"people {pid}")
    for eid, ev in d["events"].items():
        w = f"event {eid}"
        for fr in (ev.get("frames", []) or []) + (ev.get("slides", []) or []):
            for ln in fr.get("lines", []) or []:
                check_line(d, rep, ln, w)
            for g in fr.get("give", []) or []:
                if g not in d["items"]:
                    rep.err(f"{w}: unknown item {g}")
            for k in fr.get("titles", []) or []:
                check_string(d, rep, k, f"{w} slide {fr.get('id')}")
            check_string(d, rep, fr.get("badge"), f"{w} slide {fr.get('id')}")
            if fr.get("give_doc") is not None and fr["give_doc"] not in d["documents"]:
                rep.err(f"{w}: slide {fr.get('id')}: unknown document {fr['give_doc']}")
            if fr.get("autosnap") is not None and fr["autosnap"] not in d["snapshots"]:
                rep.err(f"{w}: slide {fr.get('id')}: unknown snapshot {fr['autosnap']}")
            vista = fr.get("vista")
            if vista is not None and vista.get("vp") not in d["viewpoints"]:
                rep.err(f"{w}: slide {fr.get('id')}: vista of unknown viewpoint {vista.get('vp')}")
        if ev.get("kind") == "slideshow":
            total = sum(float(sl.get("seconds", 0)) for sl in ev.get("slides", []) or [])
            if not 20.0 <= total <= 40.0:
                rep.err(f"{w}: slideshow lasts {total:.1f} s (decision 1: ~30 s)")
            for sl in ev.get("slides", []) or []:
                if float(sl.get("min_seconds", 0)) > float(sl.get("seconds", 0)):
                    rep.err(f"{w}: slide {sl.get('id')}: min_seconds > seconds")
                if sl.get("text_at", "bottom") not in ("bottom", "left", "top", "right", "bottom_left"):
                    rep.err(f"{w}: slide {sl.get('id')}: text_at must be bottom / left / top / right / bottom_left")
            if not 0.6 <= float(ev.get("text_fade_s", 0.7)) <= 0.8:
                rep.err(f"{w}: text_fade_s must be 0.6–0.8 s (owner notes art-v3 п. 5)")
            check_string(d, rep, ev.get("skip_key"), w)
        for ln in ev.get("lines", []) or []:
            check_line(d, rep, ln, w)
        for st in ev.get("steps", []) or []:
            check_string(d, rep, st, w)
        for g in ev.get("give_at_start", []) or []:
            if g not in d["items"]:
                rep.err(f"{w}: unknown item {g}")
        if ev.get("next") and ev["next"] not in d["events"]:
            rep.err(f"{w}: unknown next event {ev['next']}")
    for nid, n in d["nodes"].items():
        w = f"node {nid}"
        check_line(d, rep, n.get("logic_line"), w)
        check_line(d, rep, n.get("on_solved_line"), w)
        # brief 97 п. 3: the opened container's close-up shown for a moment before the reward
        sc = ((n.get("reward") or {}) if isinstance(n.get("reward"), dict) else {}).get("show_closeup")
        if sc is not None:
            if not isinstance(sc, dict) or not (GAME_DIR / "assets" / "cu" / f"{sc.get('asset')}.jpg").exists():
                rep.err(f"{w}: reward.show_closeup: no close-up assets/cu/{(sc or {}).get('asset')}.jpg")
            elif not 1.0 <= float(sc.get("seconds", 1.5)) <= 2.0:
                rep.err(f"{w}: reward.show_closeup.seconds must be 1–2 s (brief 97 п. 3)")
        for ln in (n.get("on_solved_line_by_level") or {}).values():
            check_line(d, rep, ln, w)
        nav = n.get("nav", {})
        for k in ("area", "precise"):
            for ln in nav.get(k, []):
                check_line(d, rep, ln, w)
        for k in ("ready", "missing"):
            check_line(d, rep, nav.get(k), w)
        fb = n.get("feedback", {})
        for lvl in ("easy", "normal"):
            for ln in fb.get(lvl, []) or []:
                check_line(d, rep, ln, w)
        for rule in n.get("feedback_rules", []) or []:
            for lvl in ("easy", "normal"):
                check_line(d, rep, rule.get(lvl), w)
        for u in n.get("unlocks", []):
            if not known_entity(d, u):
                rep.err(f"{w}: unlocks unknown {u}")
        if n.get("hotspot") and n["hotspot"] not in d["hotspots"]:
            rep.err(f"{w}: unknown hotspot {n['hotspot']}")
        if n.get("kind") == "puzzle" and n.get("location") not in d["locations"] and n.get("location") != "NOTEBOOK":
            rep.err(f"{w}: unknown location {n.get('location')}")
        if n.get("screen") not in (None, *SCREENS):
            rep.err(f"{w}: unknown screen {n.get('screen')}")
        if n.get("on_solved_snap") and n["on_solved_snap"] not in d["snapshots"]:
            rep.err(f"{w}: unknown snapshot {n['on_solved_snap']}")
    for sid, sp in d["speakers"].items():
        check_string(d, rep, sp.get("name_key"), f"speaker {sid}")
    for lid, ln in d["lines"].items():
        if ln.get("speaker_id") not in d["speakers"]:
            rep.err(f"line {lid}: unknown speaker {ln.get('speaker_id')}")
        for f in ("text_ru", "text_en", "audio_ru", "audio_en"):
            if f not in ln:
                rep.err(f"line {lid}: missing field {f} (решение №11: у каждой реплики ID, RU/EN, аудио)")
        if ln.get("text_ru") is None:
            rep.warn(f"line {lid}: text_ru is empty (status {ln.get('status')}) — будет [TEXT NEEDED]")
        elif ln.get("text_en") is None:
            pass  # counted in summary
    for sign in d["signs"]:
        check_string(d, rep, f"sign.{sign}", "signs")


# ---------------------------------------------------------------- values

ANCHOR_TOL = 0.5   # degrees


def exit_mark_yp(e: dict) -> tuple:
    """Where an exit's mark is drawn and tapped: the exit's own angles (from the 3D scene) plus an optional
    mark {dyaw, dpitch} — owner notes art-v3 №14: the painted view moves things, a mark must lie on the ground, not on
    an object, while the exit direction stays the blockout's."""
    mk = e.get("mark") or {}
    return ((float(e.get("yaw", 0)) + float(mk.get("dyaw", 0))) % 360.0, float(e.get("pitch", -22.0)) + float(mk.get("dpitch", 0)))


def check_pano_anchors(d: dict, rep: Report) -> dict:
    """Viewpoints rendered from the 3D blockout: every hotspot, overlay and transition mark must have an anchor in
    world/pano_anchors.yaml and the YAML angles must match it (render_panos.sh rewrites them). Returns the map block
    for the game (map image, viewpoint positions on it, headings)."""
    pa = d.get("pano_anchors") or {}
    vps = pa.get("viewpoints") or {}
    out_map = {"image": (pa.get("map") or {}).get("image"), "size_px": (pa.get("map") or {}).get("size_px"), "viewpoints": {}}

    def near(a: float, b: float) -> bool:
        return abs((float(a) - float(b) + 180.0) % 360.0 - 180.0) <= ANCHOR_TOL

    def cmp(where: str, have: dict, anc: dict | None, keys=("yaw", "pitch", "size_deg")) -> None:
        if anc is None:
            rep.err(f"{where}: no anchor in pano_anchors.yaml (add a marker to art_src/blockout.gd and re-render)")
            return
        for k in keys:
            if k in have and not near(have[k], anc[k]):
                rep.err(f"{where}: {k} {have[k]} differs from the 3D scene {anc[k]} (run game/tools/render_panos.sh)")

    for vid, vp in d["viewpoints"].items():
        e = vps.get(vid)
        if e is None:
            continue
        out_map["viewpoints"][vid] = {"u": e["map"]["u"], "v": e["map"]["v"], "heading": e["heading"]}
        anc = e.get("anchors") or {}
        for ex in vp.get("exits", []):
            if anc.get(f"exit:{vid}>{ex['to']}") is None and (zone7_data.exit_awaiting_render(d, vid, ex["to"])
                                                              or zone8_data.exit_awaiting_render(d, vid, ex["to"])
                                                              or zone9_data.exit_awaiting_render(d, vid, ex["to"])
                                                              or zone10_data.exit_awaiting_render(d, vid, ex["to"])
                                                              or zone11_data.exit_awaiting_render(d, vid, ex["to"])
                                                              or zone12_data.exit_awaiting_render(d, vid, ex["to"])
                                                              or zone13_data.exit_awaiting_render(d, vid, ex["to"])):
                rep.warn(f"viewpoint {vid} exit → {ex['to']}: no anchor yet — zone 7–10, waiting for the blockout render")
                check_string(d, rep, ex.get("label_key"), f"viewpoint {vid} exit → {ex['to']}")
                continue
            cmp(f"viewpoint {vid} exit → {ex['to']}", ex, anc.get(f"exit:{vid}>{ex['to']}"), ("yaw", "pitch"))
            check_string(d, rep, ex.get("label_key"), f"viewpoint {vid} exit → {ex['to']}")
        for ov in vp.get("overlays", []) or []:
            if ov.get("kind") == "drawer":
                continue                   # zone 6: its cells are anchors of their own (zone6_data.drawer_overlays)
            cmp(f"viewpoint {vid} overlay {ov['id']}", ov, anc.get(ov["id"]))
        for hid in vp.get("hotspots", []):
            hs = d["hotspots"].get(hid)
            if hs:
                # a twin of the same thing on another viewpoint names the scene's anchor (anchor: HS-STUDY-TERRACE)
                cmp(f"hotspot {hid}", hs.get("pos", {}), anc.get(hs.get("anchor") or hid))
    for hid, hs in d["hotspots"].items():
        for vf in hs.get("visible_from", []) or []:
            if vf.get("vp") in vps:
                cmp(f"hotspot {hid} visible_from {vf['vp']}", vf, vps[vf["vp"]].get("anchors", {}).get(hid), ("yaw", "pitch"))
    if vps and not out_map["image"]:
        rep.err("pano_anchors.yaml: map.image missing")
    # zone 2: the pencil floor plan of the house (tools/pano_bake.py → floorplan_f1.json) as map page f1;
    #   zone 3 (slice-03-spec 4.1): the second floor (floorplan_f2.json) as page f2;
    #   zone 4 (slice-04-spec 4.5): the «Сад» sheet behind the house (floorplan_garden.json) as page garden
    for page in ("f1", "f2", "f3", "garden", "basement"):   # zone 7: the attic as page f3; zone 10: the basement
        fp_path = DATA_DIR / "world" / f"floorplan_{page}.json"
        if not fp_path.exists():
            continue
        fp = json.loads(fp_path.read_text(encoding="utf-8"))
        out_map.setdefault("pages", {})[page] = fp
        if not (GAME_DIR / "assets" / "map" / f"{fp.get('image')}.png").exists():
            rep.err(f"floorplan_{page}.json: image {fp.get('image')} missing (tools/render_panos.sh)")
        for vid, vp in d["viewpoints"].items():
            loc = d["locations"].get(vp.get("location"), {})
            if (loc.get("map") or {}).get("page") == page and vid not in fp.get("viewpoints", {}):
                if zone6_data.awaiting_render(d, vid):     # zone 6: Ida's room comes with programmer 2's render
                    rep.warn(f"viewpoint {vid}: not on the floor plan {page} yet — zone 6, waiting for the blockout render")
                    continue
                if zone7_data.awaiting_render(d, vid):     # zone 7: the boathouse, the archive (blockout_zone7.gd)
                    rep.warn(f"viewpoint {vid}: not on the floor plan {page} yet — zone 7, waiting for the blockout render")
                    continue
                if zone8_data.awaiting_render(d, vid):     # zone 8: the secretary's office, the music room
                    rep.warn(f"viewpoint {vid}: not on the floor plan {page} yet — zone 8, waiting for the blockout render")
                    continue
                if zone9_data.awaiting_render(d, vid):     # zone 9: the nursery, the boudoir
                    rep.warn(f"viewpoint {vid}: not on the floor plan {page} yet — zone 9, waiting for the blockout render")
                    continue
                if zone10_data.awaiting_render(d, vid):    # zone 10: the cellar, the boiler room
                    rep.warn(f"viewpoint {vid}: not on the floor plan {page} yet — zone 10, waiting for the blockout render")
                    continue
                if zone11_data.awaiting_render(d, vid):    # zone 11: the two nodes of the passages
                    rep.warn(f"viewpoint {vid}: not on the floor plan {page} yet — zone 11, waiting for the blockout render")
                    continue
                rep.err(f"viewpoint {vid}: on map page {page} but not on the floor plan (re-render the house)")
        for r in fp.get("rooms", []):
            check_string(d, rep, r.get("name_key"), f"floorplan room {r.get('id')}")
        for ov in fp.get("overlays", []):           # zone 6: a closed room opened on the sheet (map_view.gd)
            if not (GAME_DIR / "assets" / "map" / f"{ov.get('image')}.png").exists():
                rep.err(f"floorplan_{page}.json: overlay {ov.get('image')} missing (tools/render_panos.sh)")
            check_condition(d, rep, ov.get("when"), f"floorplan_{page}.json overlay {ov.get('image')}")
    return out_map


def check_gate01_values(d: dict, rep: Report) -> None:
    """Constraints from test-set-01 PZ-GATE-01 'Ограничения для подбора'."""
    for profile, vals in d["values"].items():
        pz = (vals or {}).get("PZ-GATE-01")
        if not pz:
            if profile == "test":
                rep.err("values/test.yaml: PZ-GATE-01 missing")
            continue
        fountain = pz.get("fountain_order", [])
        for lvl in LEVELS:
            v = pz.get(lvl)
            w = f"values/{profile}.yaml PZ-GATE-01.{lvl}"
            if not v:
                rep.err(f"{w}: missing")
                continue
            levels = v["levels"]
            pillars = v["pillars"]
            code = str(v["code"])
            if sorted(levels.values()) != sorted(set(levels.values())):
                rep.err(f"{w}: water levels must all differ")
            if any(not 1 <= lv <= 9 for lv in levels.values()):
                rep.err(f"{w}: water levels must be 1..9")
            for s in pillars:
                if s not in levels:
                    rep.err(f"{w}: pillar sign '{s}' has no bowl")
            expected = "".join(str(levels[s]) for s in pillars if s in levels)
            if expected != code:
                rep.err(f"{w}: code {code} != levels in pillar order {expected}")
            numbers = "".join(str(d["signs"][s]["number"]) for s in pillars)
            if numbers == code:
                rep.err(f"{w}: code equals sign numbers in pillar order")
            fountain_code = "".join(str(levels[s]) for s in fountain if s in levels)[: len(code)]
            if fountain_code == code:
                rep.err(f"{w}: code equals fountain clockwise order")
            for s, lv in levels.items():
                if d["signs"][s]["number"] == lv:
                    rep.err(f"{w}: level of {s} equals its sign number")
            for s in pillars:
                if s not in d["signs"]:
                    rep.err(f"{w}: unknown sign {s}")


def _merged(per: dict, lvl: str) -> dict:
    """values(id, level) as in GameData.values: 'all' + non-level keys + the level block."""
    out: dict = {}
    out.update(per.get("all") or {})
    for k, val in per.items():
        if k not in LEVELS and k != "all":
            out[k] = val
    out.update(per.get(lvl) or {})
    return out


# ------------------------------------------------------------------ PZ-KIT-02 documents from values (13.4 v2.1)
# Mirror of scripts/core/ledger_text.gd: Martha's book page, the earlier weeks, the shop prices, the postal fees and
# the receipts are put together from values (the strings give the words and the line format). The check: on the
# test profile the assembly gives back the strings themselves (every number in the documents IS a values number, in
# the place the engine puts it), and on both profiles every number has its place (as many row lines as rows, …).

_SUM_RE = re.compile(r"— (\d+)")
_QTY_RE = re.compile(r"^([^,—]*, )(\d+)( )")
_KIT02_RECEIPTS = {"shop_12oct": "doc.receipt.shop", "post_318": "doc.receipt.post", "tarn_note": "doc.receipt.note",
                   "shop_old_kerosene": "doc.receipt.old"}


def kit02_params(v: dict) -> dict:
    p318 = v.get("post_318") or {}
    fees = v.get("post_fees") or {}
    env = int(p318.get("declared", v.get("envelope", 0)) or 0)
    return {"mark_sum": str(int(v.get("envelope", env) or 0) + int(fees.get("letter", 0) or 0)), "envelope": str(env),
            "post_fee": str(int(p318.get("fee", fees.get("letter", 0)) or 0))}


def _fill(text: str, params: dict) -> str:
    for k, val in params.items():
        text = text.replace("{%s}" % k, str(val))
    return text


def _sub_sums(line: str, nums: list) -> str:
    it = iter(nums)

    def rep(m):
        try:
            return "— %d" % int(next(it))
        except StopIteration:
            return m.group(0)
    return _SUM_RE.sub(rep, line)


def kit02_docs(strings: dict, lang: str, v: dict, lvl: str, extra: dict | None = None) -> dict:
    """key → (assembled text, raw text with params filled, problems) for the KIT-02 documents of one level.
    extra — the values text params of the level (values/text_params.yaml: {barrel_time}, {ledger_meter}…)."""
    prm = dict(extra or {})
    prm.update(kit02_params(v))
    out = {}

    def raw(key):
        return _fill(str((strings.get(key) or {}).get(lang) or ""), prm)
    # book page
    key = f"doc.ledger.{lvl}"
    lines = raw(key).split("\n")
    rows = v.get("rows") or []
    tw = v.get("totals_written")
    ri, header, probs, res = 0, False, [], []
    for ln in lines:
        n = len(_SUM_RE.findall(ln))
        if n and not header:
            ln, header = _sub_sums(ln, [v.get("weekly_cash", 0)]), True
        elif n >= 2:
            if isinstance(tw, dict):
                ln = _sub_sums(ln, [tw.get("spent", 0), tw.get("left", 0)])
            else:
                probs.append("a totals line, but values totals_written is not set")
        elif n == 1:
            if ri < len(rows):
                ln = _sub_sums(ln, [rows[ri][3]])
                m = _QTY_RE.match(ln)
                if m:
                    ln = m.group(1) + str(int(rows[ri][2])) + m.group(3) + ln[m.end():]
                ri += 1
            else:
                probs.append(f"more row lines than values rows ({len(rows)})")
        res.append(ln)
    if not header:
        probs.append("no line with the week's cash")
    if ri < len(rows):
        probs.append(f"{len(rows) - ri} values rows have no line on the page")
    if isinstance(tw, dict) and not any(len(_SUM_RE.findall(x)) >= 2 for x in lines):
        probs.append("values totals_written is set, the page has no totals line")
    out[key] = ("\n".join(res), raw(key), probs)
    out["doc.ledger.prev"] = (raw("doc.ledger.prev"), raw("doc.ledger.prev"), [])
    # shop prices
    pl = raw("doc.pricelist").split("\n")
    prices = list((v.get("prices") or {}).values())
    probs = []
    res = []
    for i, ln in enumerate(pl):
        if i < len(prices):
            res.append(_sub_sums(ln, [prices[i]]))
        elif v.get("price_note"):
            res.append(_sub_sums(ln, [v["price_note"].get("new", 0)]))
        # no price_note on this level: the pencilled line is not shown (as on the KIT-02 screen)
    if len(pl) < len(prices):
        probs.append(f"{len(prices) - len(pl)} values prices have no line")
    keep = len(prices) + (1 if v.get("price_note") else 0)
    out["doc.pricelist"] = ("\n".join(res), "\n".join(pl[:keep]), probs)
    fees = list((v.get("post_fees") or {}).values())
    pt = raw("doc.postal")
    out["doc.postal"] = (_sub_sums(pt, fees), pt,
                         [] if len(_SUM_RE.findall(pt)) == len(fees) else [f"{len(_SUM_RE.findall(pt))} fees in the "
                                                                          f"text, {len(fees)} in values"])
    for rid in v.get("receipts") or []:
        k = _KIT02_RECEIPTS.get(rid, "doc.receipt.note")
        t = raw(k)
        probs = []
        if rid == "shop_12oct":
            sums = [int(r[3]) for r in rows if str(r[0]) == "12 Oct"]
            a = _sub_sums(t, sums)
            m = re.search(r"(\d+)\s*$", a)
            if m and sums and a[max(0, m.start() - 2):m.start()] != "— ":
                a = a[:m.start()] + str(sum(sums))
            if len(_SUM_RE.findall(t)) != len(sums):
                probs.append(f"{len(_SUM_RE.findall(t))} sums in the receipt, {len(sums)} rows of 12 Oct in values")
        elif rid == "shop_old_kerosene":
            qty = next((int(r[2]) for r in rows if str(r[1]) == "kerosene"), 0)
            a = _sub_sums(t, [qty * int((v.get("prices") or {}).get("kerosene", 0))])
        else:
            a = t
        out[k] = (a, t, probs)
    return out


def check_kit02_documents(d: dict, rep: Report) -> None:
    strings = d["strings"]
    for prof in ("test", "release"):
        per = (d["values"].get(prof) or {}).get("PZ-KIT-02") or (d["values"]["test"] or {}).get("PZ-KIT-02")
        if not per:
            continue
        for lvl in LEVELS:
            v = _merged(per, lvl)
            for lang in ("ru", "en"):
                for key, (built, raw_t, probs) in kit02_docs(strings, lang, v, lvl, text_params_py(d, prof, lvl, lang)).items():
                    w = f"PZ-KIT-02 {prof}/{lvl} {key} ({lang})"
                    for pr in probs:
                        rep.err(f"{w}: {pr} — the document is put together from values (scripts/core/ledger_text.gd)")
                    if "{" in built:
                        rep.err(f"{w}: a parameter is left unfilled: {built[built.index('{'):][:20]}")
                    if prof == "test" and built != raw_t:
                        a, b = raw_t.split("\n"), built.split("\n")
                        diff = next((f"«{x}» ≠ values «{y}»" for x, y in zip(a, b) if x != y), "")
                        rep.err(f"{w}: the text's numbers are not the test values: {diff} (the game shows the values "
                                f"numbers — fix the string in slice-02-texts or values/test.yaml)")
            # the page adds up: written totals = the rows; the till answer = the cash − the rows (release too)
            spent = sum(int(r[3]) for r in v.get("rows") or [])
            tw = v.get("totals_written")
            if isinstance(tw, dict) and (int(tw.get("spent", 0)) != spent
                                         or int(tw.get("left", 0)) != int(v.get("weekly_cash", 0)) - spent):
                rep.err(f"PZ-KIT-02 {prof}/{lvl}: totals_written {tw} ≠ rows {spent} / left "
                        f"{int(v.get('weekly_cash', 0)) - spent}")
            mark = [r for r in v.get("rows") or [] if r[1] == "post_letter_mark"]
            if mark and int(mark[0][3]) != int(kit02_params(v)["mark_sum"]):
                rep.err(f"PZ-KIT-02 {prof}/{lvl}: the marked letter row {mark[0][3]} ≠ envelope + letter fee "
                        f"{kit02_params(v)['mark_sum']} ({{mark_sum}} of the earlier pages)")


def _hm(s: str) -> int:
    h, m = str(s).split(":")
    return int(h) * 60 + int(m)


def check_puzzle_values(d: dict, rep: Report) -> None:
    """GATE-03, PIER-01 (check_deduce), ALLEY-01, GATE-02: answers derivable from the values, texts and zones."""
    vals = d["values"]["test"] or {}
    feedback_rules = {nid: {r.get("when") for r in (n.get("feedback_rules") or [])} for nid, n in d["nodes"].items()}
    # --- GATE-03: departure + journey = target on every level; logic words; canon text on normal
    per = vals.get("PZ-GATE-03") or {}
    for lvl in LEVELS:
        v = _merged(per, lvl)
        w = f"values/test.yaml PZ-GATE-03.{lvl}"
        dur = sum(v["legs_min"]) if "legs_min" in v else int(v.get("duration_min", 0))
        if (_hm(v["departure"]) + dur) % 720 != _hm(v["target_time"]) % 720:
            rep.err(f"{w}: departure + journey != target_time")
        if 60 % int(v.get("snap_minutes", 1)) or _hm(v["target_time"]) % int(v.get("snap_minutes", 1)):
            rep.err(f"{w}: target_time not reachable with snap_minutes")
        for lang in ("ru", "en"):
            words = (v.get("logic_words") or {}).get(lang) or {}
            if set(words) != {"departure", "duration", "arrival"}:
                rep.err(f"{w}: logic_words.{lang} needs departure, duration, arrival")
    ln = d["lines"].get("LOGIC-GATE-03", {})
    nv = _merged(per, "normal")
    for lang in ("ru", "en"):
        tpl = ln.get(f"template_{lang}")
        if tpl:
            filled = tpl
            for k, val in ((nv.get("logic_words") or {}).get(lang) or {}).items():
                filled = filled.replace("{%s}" % k, val)
            if filled != ln.get(f"text_{lang}"):
                rep.err(f"LOGIC-GATE-03: template_{lang} with normal values differs from the canon text")
    check_deduce(d, rep, vals, feedback_rules)
    # --- ALLEY-01: two fresh human chains in different directions; answer matches chain dirs
    per = vals.get("PZ-ALLEY-01") or {}
    for lvl in LEVELS:
        v = _merged(per, lvl)
        w = f"values/test.yaml PZ-ALLEY-01.{lvl}"
        chains = {c["id"]: c for c in v.get("chains", [])}
        ans = v.get("answer") or {}
        if set(ans.get("fresh", [])) != set(chains):
            rep.err(f"{w}: answer.fresh must be exactly the chains")
        if len({c.get("dir") for c in chains.values()}) != 2:
            rep.err(f"{w}: the two chains must go in different directions")
        for cid, c in chains.items():
            if (ans.get("dir") or {}).get(cid) != c.get("dir"):
                rep.err(f"{w}: answer.dir.{cid} != chain dir")
    # --- GATE-02: answer ids exist; fragment texts are verbatim lines of the level's documents
    per = vals.get("PZ-GATE-02") or {}
    for lvl in LEVELS:
        v = _merged(per, lvl)
        w = f"values/test.yaml PZ-GATE-02.{lvl}"
        segs = {s["id"] for s in (v.get("tape") or {}).get("segments", [])}
        ans = v.get("answer") or {}
        for r in ans.get("rain", []):
            if r not in segs:
                rep.err(f"{w}: answer.rain {r} is not a tape segment")
        for it in ans.get("items_any", []):
            if it not in v.get("notes", []):
                rep.err(f"{w}: answer.items_any {it} is not in notes")
        concls = [str(c)[0] for c in v.get("conclusions", [])]
        if str(ans.get("conclusion", ""))[:1] not in concls:
            rep.err(f"{w}: answer.conclusion not among conclusions")
        ckeys = v.get("conclusion_keys") or {}
        for c in v.get("conclusions", []):
            key = ckeys.get(c, f"pz.gate02.concl.{str(c)[0]}")
            if c not in ckeys and len(str(c)) > 1:
                rep.err(f"{w}: conclusion {c} has no conclusion_keys entry")
            check_string(d, rep, key, w)
        check_gate02_v14(d, rep, v, w, lvl)
        for doc_key, ids in (("doc.pier_notes", v.get("notes", [])),
                             ("doc.weather_log", v.get("journal", []) if v.get("journal_in_pool", True) else [])):
            doc = d["strings"].get(f"{doc_key}.{lvl}") or {}
            for fid in ids:
                fs = d["strings"].get(f"frag.{fid}")
                if not fs:
                    rep.err(f"{w}: no UI string frag.{fid}")
                    continue
                for lang in ("ru", "en"):
                    if fs.get(lang) not in (doc.get(lang) or ""):
                        rep.err(f"{w}: frag.{fid}.{lang} is not a verbatim part of {doc_key}.{lvl}")


def _tape_h(s: str) -> float:
    """'14 Oct 23:15' → hours since 10 Oct 00:00 (as CompareLogic.tape_hour)."""
    day, _, hm = str(s).split(" ")
    h, m = hm.split(":")
    return (int(day) - 10) * 24 + int(h) + int(m) / 60


def check_gate02_v14(d: dict, rep: Report, v: dict, w: str, lvl: str) -> None:
    """Spec 14.8 п. 5: the night of the gate before the rain, Tarn's ticks only on copied evenings, the sample, no
    false rain ending with the night one, no «B» on easy, the sheet strings."""
    rs, re_, gn = v.get("rain_start"), v.get("rain_end"), v.get("gate_night")
    if gn and rs and _hm(gn) >= _hm(rs):
        rep.err(f"{w}: gate_night {gn} must be before rain_start {rs}")
    tape = v.get("tape") or {}
    segs = {s["id"]: s for s in tape.get("segments", [])}
    for cm in tape.get("copy_marks", []) or []:
        if _tape_h(cm) > _tape_h("14 Oct 18:00"):
            rep.err(f"{w}: copy_mark {cm} after 14 Oct 18:00 (the night is not in the log)")
    smp = v.get("sample") or {}
    if smp:
        s = segs.get(smp.get("tape"))
        if not s or s.get("selectable", True):
            rep.err(f"{w}: sample.tape must be a segment of the level with selectable: false")
        if smp.get("journal") not in (v.get("journal") or []):
            rep.err(f"{w}: sample.journal must be a line of the level's log")
        if v.get("journal_in_pool", True):
            rep.err(f"{w}: with a sample the log must not be in the pool (journal_in_pool: false)")
    night = set((v.get("answer") or {}).get("rain", []))
    for sid, s in segs.items():
        if s.get("kind") == "rain" and "to" in s and not sid.startswith("night") and sid not in night and re_:
            if str(s["to"]).split(" ")[-1] == re_:
                rep.err(f"{w}: false rain {sid} ends at rain_end {re_}")
    if lvl == "easy" and any(str(c).startswith("B") for c in v.get("conclusions", [])):
        rep.err(f"{w}: no «B» conclusion on easy (spec 5.4 v1.4)")
    if v.get("sheet"):
        for key in ("pz.gate02.sheet.title", "pz.gate02.sheet.station", "pz.gate02.month"):
            check_string(d, rep, key, w)
    if smp:
        check_string(d, rep, "pz.gate02.sample", w)


BAD_TIMES = {"09:35", "09:50", "08:40", "10:40"}


def _as_time(s: str) -> str | None:
    """How a number on the ticket can be misread as a time: «4.50» → 04:50, «0915» → 09:15, «06:55» as is."""
    t = str(s).strip()
    import re as _re
    m = _re.fullmatch(r"(\d{1,2})[:.](\d{2})", t)
    if m:
        return f"{int(m.group(1)):02d}:{m.group(2)}"
    if _re.fullmatch(r"\d{4}", t):
        return f"{t[:2]}:{t[2:]}"
    return None


def check_ticket(d: dict, rep: Report) -> None:
    """Spec 14.8 п. 6: no «arrival» field; no number on the ticket reads as the answer or a usual addition slip;
    `from` points at a value of the level; labels and values are strings."""
    per = (d["values"]["test"] or {}).get("PZ-GATE-03") or {}
    tick = per.get("ticket") or {}
    for lvl in LEVELS:
        v = _merged(per, lvl)
        w = f"values/test.yaml PZ-GATE-03.ticket.{lvl}"
        t = tick.get(lvl)
        if not t:
            rep.err(f"{w}: missing (the ticket is drawn from it)")
            continue
        check_string(d, rep, t.get("route"), w)
        if t.get("class"):
            check_string(d, rep, t["class"], w)
        target = str(v.get("target_time", ""))
        for f in t.get("fields", []):
            fw = f"{w} field {f.get('id')}"
            if f.get("id") == "arrival":
                rep.err(f"{fw}: «arrival» is forbidden on every level (the answer is computed)")
            check_string(d, rep, f.get("label"), fw)
            if "value" in f:
                check_string(d, rep, f["value"], fw)
            shown = []
            if "raw" in f:
                shown.append(str(f["raw"]))
            if "from" in f:
                if f["from"] not in v:
                    rep.err(f"{fw}: from {f['from']} is not a value of the level")
                else:
                    val = v[f["from"]]
                    shown += [str(x) for x in val] if isinstance(val, list) else [str(val)]
                for k in f.get("legs_labels", []) or []:
                    check_string(d, rep, k, fw)
            for x in shown:
                tt = _as_time(x)
                if tt and (tt == target or tt in BAD_TIMES):
                    rep.err(f"{fw}: «{x}» reads as {tt} — the answer or a usual slip (spec 5.5 п. 8)")
        for k in ("ticket.railway", "ticket.header", "ticket.fmt.duration", "ticket.fmt.duration_h", "ticket.fmt.duration_m"):
            check_string(d, rep, k, w)


ICON_PX = 256


def check_item_icons_and_layers(d: dict, rep: Report) -> None:
    """Rework 30.11 (owner note 8, designer 3.3): every item of the bag has its own icon — assets/items/<inspect asset>.png,
    256×256 with transparency (tools/render_icons.sh); the placeholder (assets/placeholder/items) is a build error.
    Item layers (item_layers.yaml, tools/render_layers.sh): every image exists, every place names a known item,
    document or decoy, every target is a known viewpoint or a close-up with its picture."""
    from PIL import Image
    for iid, it in d["items"].items():
        asset = (it.get("inspect") or {}).get("asset")
        p = GAME_DIR / "assets" / "items" / f"{asset}.png"
        if (not asset or not p.exists()) and zone4_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 4, waiting for the blockout render")
            continue
        if (not asset or not p.exists()) and zone6_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 6, waiting for the blockout render")
            continue
        if (not asset or not p.exists()) and zone7_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 7, waiting for the blockout render")
            continue
        if (not asset or not p.exists()) and zone8_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 8, waiting for the blockout render")
            continue
        if (not asset or not p.exists()) and zone9_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 9, waiting for the blockout render")
            continue
        if (not asset or not p.exists()) and zone10_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 10, waiting for the blockout render")
            continue
        if (not asset or not p.exists()) and zone13_data.item_awaiting_render(d, iid):
            rep.warn(f"item {iid}: no icon yet (assets/items/{asset}.png) — zone 13, waiting for the blockout render")
            continue
        if not asset or not p.exists():
            rep.err(f"item {iid}: no icon of its own (assets/items/{asset}.png — tools/render_icons.sh); the placeholder is not allowed")
            continue
        with Image.open(p) as im:
            if im.size != (ICON_PX, ICON_PX) or im.mode != "RGBA":
                rep.err(f"item {iid}: icon {p.name} must be {ICON_PX}×{ICON_PX} RGBA, got {im.size} {im.mode}")
    for iid, ent in (d.get("item_layers") or {}).items():
        known = iid in d["items"] or iid in d["documents"] or iid in d["snapshots"] or iid.startswith("DECOY-") or iid.startswith("MARK-")
        if not known:
            rep.warn(f"item_layers: {iid} is not an item, document or snapshot yet (layer kept for the screens)")
        for sh in ent.get("shown_in", []):
            if not (GAME_DIR / "assets" / "layers" / f"{sh.get('image')}.png").exists():
                rep.err(f"item_layers {iid}: image {sh.get('image')} missing (tools/render_layers.sh)")
            if "vp" in sh and sh["vp"] not in d["viewpoints"]:
                rep.err(f"item_layers {iid}: unknown viewpoint {sh['vp']}")
            if "closeup" in sh and not (GAME_DIR / "assets" / "cu" / f"{sh['closeup']}.jpg").exists():
                rep.err(f"item_layers {iid}: close-up {sh['closeup']} has no picture (tools/render_closeups.sh)")


def check_patch_layers(d: dict, rep: Report) -> None:
    """Patch layers of painted viewpoints (slice-03 5.5; world/patches.yaml — when, world/patch_layers.yaml — where,
    tools/render_patches.sh): every patch has a condition and at least one layer, every layer a patch with a
    condition, an image, a known viewpoint or a close-up with its picture; the hall clock shows the time of values."""
    patches, layers = d.get("patches") or {}, d.get("patch_layers") or {}
    gates = {g.get("id") for g in (d.get("gates") or {}).values()} if isinstance(d.get("gates"), dict) else set()
    for pid, p in patches.items():
        w = f"patches {pid}"
        if "when" not in p:
            rep.err(f"{w}: no when — the layer would always be drawn")
        check_condition(d, rep, p.get("when"), w)
        for f in _flags_of(p.get("when")):
            if f.startswith("gate.") and gates and f[5:] not in gates:
                rep.err(f"{w}: {f} — unknown gate")
        if not (layers.get(pid) or {}).get("shown_in"):
            if zone7_data.patch_awaiting_render(d, pid):
                rep.warn(f"{w}: no layer yet — zone 7, waiting for the blockout render (blockout_zone7.gd)")
            elif zone8_data.patch_awaiting_render(d, pid):
                rep.warn(f"{w}: no layer yet — zone 8, waiting for the blockout render (programmer 2)")
            elif zone9_data.patch_awaiting_render(d, pid):
                rep.warn(f"{w}: no layer yet — zone 9, waiting for the blockout render (programmer 2)")
            elif zone10_data.patch_awaiting_render(d, pid):
                rep.warn(f"{w}: no layer yet — zone 10, waiting for the blockout render (programmer 2)")
            elif zone11_data.patch_awaiting_render(d, pid):
                rep.warn(f"{w}: no layer yet — zone 11, waiting for the blockout render (programmer 2)")
            else:
                rep.err(f"{w}: no layer rendered (tools/render_patches.sh; blockout patch_begin)")
        for o in p.get("over") or []:          # QA zone 10 r2 Н-3: drawn over these (a near thing on a far one)
            if o not in patches or o == pid:
                rep.err(f"{w}: over {o!r} — not another patch of world/patches.yaml")
        ck = p.get("clock")
        if ck:
            ident, _, key = str(ck.get("values", "")).partition(".")
            for kind in ("test", "release"):
                v = ((d["values"][kind].get(ident) or {}).get("all") or {}).get(key)
                if str(v) != str(ck.get("shows")):
                    rep.err(f"{w}: the hands show {ck.get('shows')}, values {kind} {ck.get('values')} = {v} "
                            f"(re-render the patch: art_src/blockout_house.gd, tools/render_patches.sh)")
    for pid, ent in layers.items():
        w = f"patch_layers {pid}"
        if pid not in patches:
            rep.err(f"{w}: no entry in world/patches.yaml (when is it shown?)")
        for sh in ent.get("shown_in", []):
            if not (GAME_DIR / "assets" / "patches" / f"{sh.get('image')}.png").exists():
                rep.err(f"{w}: image {sh.get('image')} missing (tools/render_patches.sh)")
            if "vp" in sh and sh["vp"] not in d["viewpoints"]:
                rep.err(f"{w}: unknown viewpoint {sh['vp']}")
            # QA zone 4: a panorama layer is placed through the camera it was rendered with (PanoMath.cam_frame)
            if "vp" in sh and not all(k in (sh.get("cam") or {}) for k in ("yaw", "pitch", "tx", "ty", "rect")):
                rep.err(f"{w} @ {sh['vp']}: no cam (yaw, pitch, tx, ty, rect) — re-run tools/render_patches.sh")
            if "closeup" in sh and not (GAME_DIR / "assets" / "cu" / f"{sh['closeup']}.jpg").exists():
                rep.err(f"{w}: close-up {sh['closeup']} has no picture (tools/render_closeups.sh)")


def _flags_of(cond) -> list:
    if isinstance(cond, str):
        return [cond]
    if isinstance(cond, list):
        return [f for c in cond for f in _flags_of(c)]
    if isinstance(cond, dict):
        out = [cond[k] for k in ("flag", "not_flag") if k in cond]
        out += _flags_of(cond.get("not"))
        for k in ("all", "any"):
            out += _flags_of(cond.get(k) or [])
        return out
    return []


# kinds of tap that never get an item card: they have a screen of their own, lead somewhere or go into the bag
CARD_NEVER = {"closeup", "puzzle", "document", "take", "locked", "door", "door_dialog", "slice_boundary", "zone_end"}


def check_item_cards(d: dict, rep: Report) -> dict:
    """Owner 10.12 (world/item_cards.yaml, tools/cut_cards.py): every tap of a card kind that is not skipped shows its
    thing large — a picture cut from the panorama (assets/cu/auto/card_<HS>.jpg), its own picture (action.asset /
    cards.<HS>.asset under assets/cu/) or, for a thing the engine draws (live: true), the panorama itself seen close.
    No picture → error; the panorama repainted or the zone moved since the cut → warning (run cut_cards.py).
    Returns the map for the game: {hotspot: {asset, live, view: {yaw, pitch, tan_w, tan_h}}}."""
    import cut_cards as cc
    cfg = d.get("item_cards_src") or {}
    out: dict = {}
    if not cfg:
        return out
    kinds = cfg.get("kinds") or []
    for k in kinds:
        if k in CARD_NEVER:
            rep.err(f"item_cards: kind {k} has its own screen, a door or the bag — no card for it")
    m = cfg.get("margin", 0.18)
    if not isinstance(m, (int, float)) or not 0.05 <= float(m) <= 0.5:
        rep.err(f"item_cards: margin {m!r} (0.05…0.5 of the zone)")
    for sect in ("skip", "cards"):
        for hid, ent in (cfg.get(sect) or {}).items():
            hs = d["hotspots"].get(hid)
            if hs is None:
                rep.err(f"item_cards.{sect}: unknown hotspot {hid}")
            elif (hs.get("action") or {}).get("kind") not in kinds:
                rep.err(f"item_cards.{sect}: {hid} is a {(hs.get('action') or {}).get('kind')} tap, not a card kind {kinds}")
            if sect == "skip" and not str(ent or "").strip():
                rep.err(f"item_cards.skip: {hid} — say why it gets no card")
            if sect == "cards" and not isinstance(ent, dict):
                rep.err(f"item_cards.cards: {hid} must be a map {{margin, asset, live}}")
    man_p = GAME_DIR / "assets" / "cu" / "auto" / "cards.json"
    man = json.loads(man_p.read_text(encoding="utf-8")) if man_p.exists() else {}
    for hid, t in sorted(cc.card_targets(d["hotspots"], cfg).items()):
        hs = d["hotspots"][hid]
        spec = cc.cut_spec(hs, cc.card_margin(hid, cfg))
        view = {k: spec[k] for k in ("yaw", "pitch", "tan_w", "tan_h")}
        if t.get("live"):
            out[hid] = {"asset": "", "live": True, "view": view}
            continue
        if not any((GAME_DIR / "assets" / "cu" / f"{t['asset']}.{e}").exists() for e in ("jpg", "png", "webp")) \
                and zone4_data.awaiting_render(d, hs.get("vp", "")):
            rep.warn(f"item card {hid}: no picture yet — zone 4, waiting for the blockout render")
            continue
        if not any((GAME_DIR / "assets" / "cu" / f"{t['asset']}.{e}").exists() for e in ("jpg", "png", "webp")) \
                and (zone7_data.awaiting_render(d, hs.get("vp", "")) or zone8_data.awaiting_render(d, hs.get("vp", ""))
                     or zone9_data.awaiting_render(d, hs.get("vp", ""))
                     or zone10_data.hotspot_awaiting_render(d, hs)):
            rep.warn(f"item card {hid}: no picture yet — zone 7–10, waiting for the blockout render")
            continue
        if not any((GAME_DIR / "assets" / "cu" / f"{t['asset']}.{e}").exists() for e in ("jpg", "png", "webp")):
            rep.err(f"item card {hid}: no picture assets/cu/{t['asset']}.jpg (python3 game/tools/cut_cards.py)")
            continue
        if t["cut"]:
            why = cc.stale(hid, hs, d["viewpoints"], cfg, man)
            if why:
                rep.warn(f"item card {hid}: {why} — python3 game/tools/cut_cards.py --stale")
        out[hid] = {"asset": t["asset"], "live": False, "view": view}
    return out


def check_closeups_and_people(d: dict, rep: Report) -> None:
    """Spec 14.9 п. 9 / designer.md п. 0.4: every close-up has its rendered picture (no empty screens); the figure
    anchors of npcs.yaml are rendered (pano_anchors) and have sprites; entry_override / entry_from are valid."""
    for hid, hs in d["hotspots"].items():
        act = hs.get("action") or {}
        if act.get("kind") == "closeup":
            a = act.get("asset")
            if not a or not any((GAME_DIR / "assets" / "cu" / f"{a}.{e}").exists() for e in ("jpg", "png")):
                msg = f"hotspot {hid}: close-up {a} has no rendered picture in assets/cu (tools/render_closeups.sh)"
                # zone 2: the house close-ups are rendered by programmer A — until then a placeholder (warning)
                if zone2_data.house_vp(d, hs.get("vp", "")):
                    rep.warn(msg + " — house, waiting for the render; placeholder used")
                elif zone4_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 4, waiting for the blockout render")
                elif zone6_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 6, waiting for the blockout render (programmer 2, blockout_zone6.gd)")
                elif zone7_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 7, waiting for the blockout render (programmer 2, blockout_zone7.gd)")
                elif zone8_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 8, waiting for the blockout render (programmer 2)")
                elif zone9_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 9, waiting for the blockout render (programmer 2)")
                elif zone10_data.hotspot_awaiting_render(d, hs):
                    rep.warn(msg + " — zone 10, waiting for the blockout render (programmer 2)")
                elif zone11_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 11, waiting for the blockout render (programmer 2)")
                elif zone13_data.awaiting_render(d, hs.get("vp", "")):
                    rep.warn(msg + " — zone 13, waiting for the blockout of the tower top (after zone 12)")
                else:
                    rep.err(msg)
    pa = (d.get("pano_anchors") or {}).get("viewpoints") or {}
    sprites = d.get("people_sprites") or []
    for an in d.get("npc_anchors_src") or []:
        vp = an.get("vp")
        house = zone2_data.house_vp(d, vp)          # zone 2: figures of the house wait for A's render (warning)
        house = house or zone7_data.asset_awaiting_render(d, an.get("id"))   # zone 7: programmer 2's figures
        house = house or zone8_data.asset_awaiting_render(d, an.get("id"))   # zone 8
        house = house or zone9_data.asset_awaiting_render(d, an.get("id"))   # zone 9
        house = house or zone10_data.asset_awaiting_render(d, an.get("id"))  # zone 10
        if an.get("id") not in ((pa.get(vp) or {}).get("anchors") or {}):
            (rep.warn if house else rep.err)(f"npcs.yaml anchor {an.get('id')}: no marker in the 3D blockout for {vp} (pano_anchors.yaml)")
        if not any(s.get("anchor") == an.get("id") and s.get("vp") == vp for s in sprites):
            (rep.warn if house else rep.err)(f"npcs.yaml anchor {an.get('id')}: no figure sprite for {vp} (tools/render_people.sh)")
    for s in sprites:
        if not (GAME_DIR / "assets" / "people" / f"{s['image']}.png").exists():
            rep.err(f"people_sprites: image {s['image']} missing")
    for vid, vp in d["viewpoints"].items():
        for ov in vp.get("entry_override", []) or []:
            if ov.get("from") not in d["viewpoints"]:
                rep.err(f"viewpoint {vid} entry_override: unknown from {ov.get('from')}")
            check_condition(d, rep, ov.get("once_when"), f"viewpoint {vid} entry_override")
            check_line(d, rep, ov.get("line"), f"viewpoint {vid} entry_override")
        for k in (vp.get("entry_from") or {}):
            if k not in d["viewpoints"]:
                rep.err(f"viewpoint {vid} entry_from: unknown viewpoint {k}")


def check_npcs(d: dict, rep: Report) -> None:
    """Spec 14.8 п. 1, 3: people/npcs.yaml — speakers, lines, labels, conditions, anchors, sprites; topics are unique and
    every topic with a consequence (goal, question, fair play) has a progression node kind: topic with a mirror in the
    world (or the person stays until it is heard); no puzzle requires a topic (talks are never gates)."""
    npcs = d.get("npcs") or {}
    dialogs = npcs.get("dialogs") or {}
    anchors = {a.get("id"): a for a in d.get("npc_anchors_src") or []}
    pa = (d.get("pano_anchors") or {}).get("viewpoints") or {}
    sprites = d.get("people_sprites") or []
    for nid, n in (npcs.get("npcs") or {}).items():
        w = f"npcs.yaml npc {nid}"
        if n.get("speaker") not in d["speakers"]:
            rep.err(f"{w}: unknown speaker {n.get('speaker')}")
        for pl in n.get("placements", []) or []:
            pw = f"{w} placement {pl.get('id')}"
            fig = pl.get("figure", n.get("figure"))   # a placement may wear its own figure (NpcLogic.figure_of)
            if pl.get("gone"):                     # zone 9: out of the world while `when` holds (no anchor, no dialog)
                check_condition(d, rep, pl.get("when"), pw)
                continue
            an = anchors.get(pl.get("anchor"))
            if an is None:
                rep.err(f"{pw}: unknown anchor {pl.get('anchor')}")
            elif zone2_data.house_vp(d, an.get("vp", "")) and (
                    pl.get("anchor") not in ((pa.get(an.get("vp")) or {}).get("anchors") or {})
                    or not any(sp.get("anchor") == pl.get("anchor") and sp.get("figure") == fig for sp in sprites)):
                pass                               # zone 2: house figures — warned in check_closeups_and_people
            elif (zone7_data.asset_awaiting_render(d, pl.get("anchor"))
                  or zone9_data.asset_awaiting_render(d, pl.get("anchor"))
                  or zone10_data.asset_awaiting_render(d, pl.get("anchor"))) and (
                    pl.get("anchor") not in ((pa.get(an.get("vp")) or {}).get("anchors") or {})
                    or not any(sp.get("anchor") == pl.get("anchor") and sp.get("figure") == fig for sp in sprites)):
                pass                               # zone 7: warned in check_closeups_and_people
            elif pl.get("anchor") not in ((pa.get(an.get("vp")) or {}).get("anchors") or {}):
                rep.err(f"{pw}: anchor {pl.get('anchor')} not rendered for {an.get('vp')} (pano_anchors.yaml)")
            elif not any(sp.get("anchor") == pl.get("anchor") and sp.get("figure") == fig for sp in sprites):
                rep.err(f"{pw}: no sprite of {fig} at {pl.get('anchor')} (tools/render_people.sh)")
            if pl.get("dialog") not in dialogs:
                rep.err(f"{pw}: unknown dialog {pl.get('dialog')}")
            check_condition(d, rep, pl.get("when"), pw)
            ev = (pl.get("on_first_present") or {}).get("event")
            if ev is not None and ev not in d["events"]:
                rep.err(f"{pw}: on_first_present: unknown event {ev}")
        for pt in n.get("patches", []) or []:
            pw = f"{w} patch {pt.get('id')}"
            if pt.get("vp") not in d["viewpoints"]:
                rep.err(f"{pw}: unknown viewpoint {pt.get('vp')}")
            if not any(sp.get("id") == pt.get("sprite") and sp.get("vp") == pt.get("vp") for sp in sprites):
                (rep.warn if (zone9_data.asset_awaiting_render(d, pt.get("sprite"))
                              or zone10_data.asset_awaiting_render(d, pt.get("sprite"))) else rep.err)(
                    f"{pw}: no sprite {pt.get('sprite')} for {pt.get('vp')} (people_sprites.yaml)")
            check_condition(d, rep, pt.get("when"), pw)
    seen_topics: set = set()
    for did, dl in dialogs.items():
        w = f"npcs.yaml dialog {did}"
        for sp in dl.get("participants", []) or []:
            if sp not in d["speakers"]:
                rep.err(f"{w}: unknown participant {sp}")
        for ln in dl.get("intro", []) or []:
            check_line(d, rep, ln, w)
        for t in dl.get("topics", []) or []:
            tw = f"{w} topic {t.get('id')}"
            if t.get("id") in seen_topics:
                rep.err(f"{tw}: duplicate topic id")
            seen_topics.add(t.get("id"))
            check_string(d, rep, t.get("label"), tw)
            if not t.get("lines"):
                rep.err(f"{tw}: no lines")
            for ln in t.get("lines", []) or []:
                check_line(d, rep, ln, tw)
            if t.get("speaker") is not None and t["speaker"] not in d["speakers"]:
                rep.err(f"{tw}: unknown speaker {t['speaker']}")
            check_condition(d, rep, t.get("when"), tw)
            gives = t.get("gives") or {}
            if gives.get("question") is not None and gives["question"] not in d["questions"]:
                rep.err(f"{tw}: unknown question {gives['question']}")
            if gives.get("goal") is not None and gives["goal"] not in d["goals"]:
                rep.err(f"{tw}: unknown goal {gives['goal']}")
            for pid, lns in (t.get("facts") or {}).items():
                if pid not in d["people"]:
                    rep.err(f"{tw}: facts of unknown person {pid}")
                for ln in lns or []:
                    check_line(d, rep, ln, tw)
            if (gives or t.get("fair_play")) and t.get("id") not in d["nodes"]:
                rep.err(f"{tw}: gives something but has no progression node kind: topic")
        fw = dl.get("farewell") or {}
        check_string(d, rep, fw.get("label"), f"{w} farewell")
        for it in fw.get("lines", []) or []:
            if "cycle" in it:                  # a circle of lines, one per farewell (zone 3 DLG-JULB-001/B/C)
                if it.get("line") is not None or not isinstance(it["cycle"], list) or len(it["cycle"]) < 2:
                    rep.err(f"{w} farewell: cycle is a list of ≥ 2 lines and replaces line")
                for ln in it["cycle"] if isinstance(it["cycle"], list) else []:
                    check_line(d, rep, ln, f"{w} farewell cycle")
            else:
                check_line(d, rep, it.get("line"), f"{w} farewell")
            check_condition(d, rep, it.get("when"), f"{w} farewell")
        oe = fw.get("on_end") or {}
        if oe.get("event") is not None and oe["event"] not in d["events"]:
            rep.err(f"{w} farewell: unknown event {oe['event']}")
        la = oe.get("leave_anim")
        if la is not None and la.get("from") not in anchors:
            rep.err(f"{w} farewell leave_anim: unknown anchor {la.get('from')}")
        mt = dl.get("meeting") or {}
        forced = mt.get("forced") or {}
        if forced.get("on_tap") is not None and forced["on_tap"] not in (npcs.get("npcs") or {}):
            rep.err(f"{w} meeting: unknown npc {forced['on_tap']}")
        for v in forced.get("on_exit_to", []) or []:
            if v not in d["viewpoints"]:
                rep.err(f"{w} meeting: unknown viewpoint {v}")
        for k in ("on_figure", "on_menu"):
            check_string(d, rep, (mt.get("tutorial") or {}).get(k), f"{w} meeting.tutorial")
        eb = dl.get("end_beat") or {}
        if eb and eb.get("topic") not in {t.get("id") for t in dl.get("topics", []) or []}:
            rep.err(f"{w}: end_beat topic {eb.get('topic')} is not a topic of this dialog")
        for c in dl.get("carried_from", []) or []:
            if c not in dialogs:
                rep.err(f"{w}: carried_from unknown dialog {c}")
    # progression topic nodes ↔ topics; mirrors
    kinds = ("line", "hotspot", "goal", "question", "topic", "node")
    for nid, n in d["nodes"].items():
        if n.get("kind") not in ("topic", "goal_talk"):
            continue
        w = f"node {nid}"
        if n.get("dialog") not in dialogs:
            rep.err(f"{w}: unknown dialog {n.get('dialog')}")
        if n.get("kind") == "topic" and nid not in seen_topics and not nid.endswith(".meeting"):
            rep.err(f"{w}: no such topic in npcs.yaml")
        check_condition(d, rep, n.get("when"), w)
        needs = any(str(g).startswith(("G-", "Q-")) for g in n.get("gives", []) or []) or n.get("fair_play")
        mirror = n.get("mirror") or []
        if needs and not mirror and not n.get("stays_until_heard"):
            rep.err(f"{w}: mandatory knowledge only in a talk — needs mirror or stays_until_heard (spec 14.3)")
        for m in mirror:
            if not (m in d["lines"] or m in d["hotspots"] or m in d["goals"] or m in d["questions"]
                    or m in seen_topics or m in d["nodes"]):
                rep.err(f"{w}: mirror {m} is not a known {'/'.join(kinds)}")
    for nid, n in d["nodes"].items():
        for dep in (n.get("requires") or {}).get("all_of", []) or []:
            if dep in seen_topics:
                rep.err(f"node {nid}: requires topic {dep} — talks are never gates (spec 14.8 п. 8)")


def check_deduce(d: dict, rep: Report, vals: dict, feedback_rules: dict) -> None:
    """Screen deduce (PIER-01, spec 13.1 / 13.4): look lines, details, answer lists, rules, conclusions, zones."""
    for nid, n in d["nodes"].items():
        if n.get("screen") != "deduce":
            continue
        per = vals.get(nid) or {}
        lay = (d.get("layouts") or {}).get(nid) or {}
        objs = lay.get("objects") or []
        w = f"layouts {nid}"
        if not objs:
            rep.err(f"{w}: deduce screen needs objects")
        strip = float((lay.get("scene") or {}).get("strip_px", 170))
        for o in objs:
            ow = f"{w} {o.get('id')}"
            if not o.get("look"):
                rep.err(f"{ow}: no look line (a tap must never be empty — spec 5.2)")
            else:
                check_line(d, rep, o["look"], ow)
            for lvl in o.get("levels", []) or []:
                if lvl not in LEVELS:
                    rep.err(f"{ow}: unknown level {lvl}")
            for k in ("target", "rule", "rule_if_selected", "rule_if_found"):
                if k in o:
                    rep.err(f"{ow}: '{k}' belongs to the removed search screen (spec 13.1)")
            x, y, ww, hh = o["rect"]
            if not o.get("background") and (ww * 1600 < 95 or hh * (720 - strip) < 95):
                rep.warn(f"{ow}: drawn zone < 48 dp ({ww * 1600:.0f}×{hh * (720 - strip):.0f}); "
                         "the engine widens the touch zone to 48 dp — check overlaps when the art arrives")
        lg = _merged(per, "normal").get("deduce_logic") or {}
        lw = f"values/test.yaml {nid}.deduce_logic"
        if not lg:
            rep.err(f"{lw}: missing")
            continue
        check_string(d, rep, lg.get("question"), lw)
        claims = lg.get("claims") or []
        ans = lg.get("answer") or {}
        if len(claims) != 3:
            rep.err(f"{lw}: claims must be three points")
        for c in claims:
            if not isinstance(ans.get(c), list) or not ans.get(c):
                rep.err(f"{lw}: answer.{c} must be a non-empty list")
            check_string(d, rep, f"pz.pier01.claim.{c}", lw)
        auto = lg.get("auto_conclusion") or {}
        keys_needed = ["pz.pier01.claim.blank", "pz.pier01.slot_empty", "pz.pier01.task.shown", "UI-TUT-10"]
        if not auto:
            keys_needed += ["pz.pier01.conclusion", "pz.pier01.letters", "pz.pier01.task.hidden"]
        for key in keys_needed:
            check_string(d, rep, key, lw)
        if auto:
            # v1.4 (14.8 п. 4): the conclusion builds itself — its text and «why» line exist; no list to pick from
            check_string(d, rep, auto.get("text"), f"{lw}.auto_conclusion")
            check_line(d, rep, auto.get("line"), f"{lw}.auto_conclusion")
            if "conclusion" in ans or lg.get("conclusion_keys"):
                rep.err(f"{lw}: auto_conclusion — answer.conclusion / conclusion_keys must be removed (spec 14.4)")
        scene = lay.get("scene") or {}
        if scene.get("art") and not any((GAME_DIR / "assets" / "cu" / f"{scene['art']}.{e}").exists() for e in ("jpg", "png")):
            rep.err(f"{w}: scene.art {scene['art']} has no picture in assets/cu (tools/render_closeups.sh)")
        for lvl, ln in (scene.get("intro_line_by_level") or {}).items():
            if lvl not in LEVELS:
                rep.err(f"{w}: intro_line_by_level unknown level {lvl}")
            check_line(d, rep, ln, f"{w} intro_line_by_level")
        for o in objs:
            ow = f"{w} {o.get('id')}"
            if auto:
                if not o.get("thumb") or not o.get("caption"):
                    rep.err(f"{ow}: v1.4 needs thumb and caption (spec 14.8 п. 4)")
                else:
                    check_string(d, rep, o["caption"], ow)
                    if not (GAME_DIR / "assets" / "cu" / "thumbs" / f"{o['thumb']}.png").exists():
                        rep.err(f"{ow}: thumbnail assets/cu/thumbs/{o['thumb']}.png missing (tools/cu_zones.py)")
            if o.get("id") in ("coat", "coat_hem"):
                x, y, ww, hh = o["rect"]
                if hh * (720 - strip) < 111 or ww * 1600 < 111:
                    rep.err(f"{ow}: zone must be ≥ 56 dp ({ww * 1600:.0f}×{hh * (720 - strip):.0f} units)")
        for lvl in LEVELS:
            thumbs = [o.get("thumb") for o in objs if lvl in (o.get("levels") or LEVELS) and o.get("thumb")]
            dup = {t for t in thumbs if thumbs.count(t) > 1}
            if dup:
                rep.err(f"{w}: thumbnails repeat on {lvl}: {sorted(dup)}")
        seen_details: dict = {}
        for c in claims:
            for det in ans.get(c) or []:
                if det in seen_details:
                    rep.err(f"{lw}: detail {det} is in answer.{seen_details[det]} and answer.{c} (lists must not overlap)")
                seen_details[det] = c
        rules = feedback_rules.get(nid, set())
        wr = lg.get("wrong_rules") or {}
        for c, block in wr.items():
            names = [block] if isinstance(block, str) else (
                list((block.get("by_detail") or {}).values()) + list((block.get("by_role") or {}).values())
                + ([block["other"]] if block.get("other") else []))
            for r in names:
                if r not in rules:
                    rep.err(f"{lw}: wrong_rules.{c} rule {r} not in progression feedback_rules")
        keys = lg.get("conclusion_keys") or {}
        for k, sk in keys.items():
            check_string(d, rep, sk, lw)
        for lvl in LEVELS:
            v = _merged(per, lvl)
            cfg = v.get("deduce") or {}
            lvw = f"values/test.yaml {nid}.{lvl}.deduce"
            if not cfg:
                rep.err(f"{lvw}: missing")
                continue
            concls = cfg.get("conclusions") or []
            if auto:
                if concls:
                    rep.err(f"{lvw}: conclusions are not allowed with auto_conclusion (spec 14.8 п. 4)")
                if not cfg.get("claims_shown", True):
                    rep.err(f"{lvw}: v1.4 — the points are signed on every level (claims_shown: true)")
            else:
                for c in concls:
                    if c not in keys:
                        rep.err(f"{lvw}: conclusion {c} has no conclusion_keys entry")
                if ans.get("conclusion") not in concls:
                    rep.err(f"{lvw}: answer.conclusion {ans.get('conclusion')} is not among the level's conclusions")
                letters = (d["strings"].get("pz.pier01.letters") or {}).get("ru", "")
                if len(concls) > len(letters):
                    rep.err(f"{lvw}: {len(concls)} conclusions but only {len(letters)} letters in pz.pier01.letters")
            level_details = {o.get("detail") or o.get("id") for o in objs if lvl in (o.get("levels") or LEVELS)}
            for c in claims:
                have = [det for det in ans.get(c) or [] if det in level_details]
                if not have:
                    rep.err(f"{lvw}: no object of the level proves '{c}'")
                if c == "from_below" and len(have) != 1:
                    rep.err(f"{lvw}: answer.from_below must have exactly one detail on the level, got {have}")
            for det in seen_details:
                if not any((o.get("detail") or o.get("id")) == det for o in objs):
                    rep.err(f"{lw}: answer detail {det} is not on any object in layouts")


def check_solve_flow(d: dict, rep: Report) -> None:
    """on_solved_flow (spec 13.2 / 13.4): one reaction per tag, goto, question; goals text_when; line_by_level."""
    for nid, n in d["nodes"].items():
        fl = n.get("on_solved_flow")
        if fl is None:
            continue
        w = f"node {nid} on_solved_flow"
        tags = [r.get("tag") for r in fl.get("reactions") or []]
        if n.get("kind") == "action" and not tags:
            tags = ["clean", "story", "after_errors"]   # v2.0: an action has no reactions (spec 5.7 v2)
        elif n.get("kind") == "action":
            rep.err(f"{w}: an action has no REACT-* lines (spec v2.0 5.7)")
        # zone 10 (slice-10-texts REACT-STUDY06-3E): a reaction may name its levels — one per tag on each level
        for lvl in ("easy", "normal", "hard"):
            lt = [r.get("tag") for r in fl.get("reactions") or [] if lvl in (r.get("levels") or [lvl])] or tags
            for t in ("clean", "story", "after_errors"):
                if lt.count(t) != 1:
                    rep.err(f"{w}: needs exactly one reaction tagged {t} ({lvl}), got {lt.count(t)}")
        for r in fl.get("reactions") or []:
            check_line(d, rep, r.get("line"), w)
            ln = d["lines"].get(r.get("line")) or {}
            if ln and ln.get("speaker_id") != "CLARA":
                rep.err(f"{w}: reaction {r.get('line')} must be Clara's")
        if fl.get("goto") is not None and fl["goto"] not in d["viewpoints"]:
            rep.err(f"{w}: goto unknown viewpoint {fl['goto']}")
        if fl.get("question") is not None and fl["question"] not in d["questions"]:
            rep.err(f"{w}: unknown question {fl['question']}")
    for gid, g in d["goals"].items():
        w = f"goal {gid}"
        if not isinstance(g.get("toast_priority", 1), int):
            rep.err(f"{w}: toast_priority must be a number")
        for tw in g.get("text_when") or []:
            check_condition_flag(d, rep, tw.get("when"), f"{w} text_when")
            check_string(d, rep, tw.get("text"), f"{w} text_when")
            for lvl in tw.get("levels") or []:
                if lvl not in LEVELS:
                    rep.err(f"{w} text_when: unknown level {lvl}")
    for hid, hs in d["hotspots"].items():
        for blk in [hs.get("on_first") or {}, hs.get("action") or {}] + list((hs.get("action") or {}).get("states") or []):
            for lvl, ln in (blk.get("line_by_level") or {}).items():
                if lvl not in LEVELS:
                    rep.err(f"hotspot {hid}: line_by_level unknown level {lvl}")
                check_line(d, rep, ln, f"hotspot {hid} line_by_level")


def check_lines_against_spec(d: dict, rep: Report) -> None:
    """Approved lines = the canon of the spec (sections 4 and 7.3, as sync_lines_from_spec.py reads them).
    Mismatches are warnings (the writer may be mid-way: run sync_lines_from_spec.py); counts go to meta for the
    GDScript test test_line_count_matches_spec."""
    approved = {lid for lid, ln in d["lines"].items() if ln.get("status") == "approved"}
    drafts = {lid for lid, ln in d["lines"].items() if ln.get("status") == "draft"}
    for lid, ln in d["lines"].items():
        if ln.get("status") not in ("approved", "draft", "test", "needed"):
            rep.err(f"line {lid}: unknown status {ln.get('status')}")
    meta = {"approved": len(approved), "draft": len(drafts), "spec_canon": None}
    if SPEC_FILE.exists():
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        import sync_lines_from_spec as sync  # same parser as the tool that copies the texts
        spec = SPEC_FILE.read_text(encoding="utf-8")
        canon = set(sync.parse_rows(sync.section(spec, "## 4. Диалоги и реплики среза", "## 5. Головоломки среза")))
        canon |= set(sync.parse_rows(sync.section(spec, "### 7.3. Подсказки", "## 8. Данные для программиста")))
        canon.add("DLG-INTRO-001")
        canon |= sync.canon_line_ids()    # zone 2: docs/levels/slice-02-texts.md
        meta["spec_canon"] = len(canon)
        not_in_spec = sorted(approved - canon)
        not_approved = sorted(canon - approved)
        if not_in_spec:
            rep.warn(f"lines: approved in YAML but not in spec 4 / 7.3: {', '.join(not_in_spec)}")
        if not_approved:
            rep.warn(f"lines: in spec 4 / 7.3 but not approved in YAML (run sync_lines_from_spec.py): {', '.join(not_approved)}")
        for lid in sorted(drafts & canon):
            rep.warn(f"line {lid}: status draft, but the spec already has it in 4 / 7.3")
    d["meta"]["lines"] = meta


def collect_codes(values: dict) -> dict:
    """{level: [(puzzle, code)]} for every value named 'code' or 'target_time'."""
    out: dict = {lvl: [] for lvl in LEVELS}
    for pz, per in (values or {}).items():
        if not isinstance(per, dict):
            continue
        for lvl in LEVELS:
            v = per.get(lvl)
            if isinstance(v, dict):
                for key in ("code", "target_time"):
                    if key in v:
                        out[lvl].append((pz, str(v[key]).replace(":", "")))
    return out


def check_codes_unique(d: dict, rep: Report) -> None:
    for profile, vals in d["values"].items():
        for lvl, codes in collect_codes(vals).items():
            seen: dict = {}
            for pz, code in codes:
                if code in seen:
                    rep.err(f"values/{profile}.yaml: code {code} repeats in {seen[code]} and {pz} ({lvl})")
                seen[code] = pz


# ---------------------------------------------------------------- brief 99: sources of mandatory puzzles

SOURCE_PREFIXES = ("CL-", "SNAP-", "DOC-", "IT-", "CODE-", "INF-")
PUZZLE_KINDS = ("puzzle", "action")
STORY_KINDS = ("event", "goal_talk")          # nodes the story plays by itself (zone sequences, goal talks)


def _is_source(x) -> bool:
    return isinstance(x, str) and x.startswith(SOURCE_PREFIXES)


def _rule_ids(rule, lvl: str) -> list:
    """autosnap / autocode: "SNAP-…", {all: …} or {easy: …, normal: …}."""
    if isinstance(rule, dict):
        rule = rule.get("all", rule.get(lvl))
    return [rule] if _is_source(rule) else []


def _all_ids(x) -> list:
    out: list = []

    def walk(y) -> None:
        if isinstance(y, dict):
            for v in y.values():
                walk(v)
        elif isinstance(y, list):
            for v in y:
                walk(v)
        elif _is_source(y):
            out.append(y)
    walk(x)
    return out


def _zone_slices(d: dict) -> dict:
    """zone → its slice block (zone 1 — d["slice"])."""
    out = {1: d.get("slice") or {}}
    for z in range(2, 14):
        if d.get(f"slice{z}"):
            out[z] = d[f"slice{z}"]
    return out


class _Zones:
    """Where things live: the zone that brings a location (slice `locations`), viewpoints by their location, nodes by
    their `zone`, gates by the node that opens them; a condition's zone — the latest zone its positive flags need."""

    def __init__(self, d: dict) -> None:
        loc: dict = {}
        for z, sl in sorted(_zone_slices(d).items()):
            for lid in sl.get("locations") or []:
                loc.setdefault(lid, z)
        self.loc = loc
        self.vp = {vid: loc.get(v.get("location"), 1) for vid, v in d["viewpoints"].items()}
        self.node = {nid: int(n.get("zone", 1)) for nid, n in d["nodes"].items()}
        # zone events without a progression node (EV-SUPPER, the scene of zone 4): the slice file that declares them
        for z in range(1, 14):
            f = DATA_DIR / "slices" / f"slice_{z:02d}.yaml"
            if f.exists():
                for ev in (yaml.safe_load(f.read_text(encoding="utf-8")) or {}).get("events") or []:
                    self.node.setdefault(ev.get("id"), z)
        self.gate: dict = {}
        for nid, n in d["nodes"].items():
            for u in n.get("unlocks") or []:
                if str(u).startswith("GT-"):
                    self.gate.setdefault(u, self.node[nid])

    def flag(self, f: str) -> int:
        m = re.match(r"ev\.EV-ZONE(\d+)-ENTER$", f)
        if m:
            return int(m.group(1))
        for p in ("solved.", "ev."):
            if f.startswith(p) and f[len(p):] in self.node:
                return self.node[f[len(p):]]
        if f.startswith("gate."):
            return self.gate.get(f[5:], 1)
        if f.startswith("vp."):
            return self.vp.get(f[3:], 1)
        return 1

    def cond(self, c) -> int:
        """Zone of a condition: its positive flags only ({not_flag}, {not}, {any} say nothing about «when»)."""
        if c is None:
            return 1
        if isinstance(c, str):
            return self.flag(c) if c else 1
        if isinstance(c, list):
            return max([self.cond(x) for x in c] or [1])
        if isinstance(c, dict):
            z = self.flag(str(c["flag"])) if c.get("flag") else 1
            if c.get("all") is not None:
                z = max(z, self.cond(c["all"]))
            return z
        return 1


def _touch_blocks(d: dict, lvl: str):
    """Every touch that hands something over: (touch id «HS» / «HS.child», hotspot, its zone condition, effects block
    kind, ids). Kinds of acquisition as in Interactions.tap_hotspot / tap_child: on_first / state give, autosnap,
    autocode, a document hotspot's doc, take."""
    for hid, h in d["hotspots"].items():
        act = h.get("action") or {}
        conds = [h.get("only_if")]
        blocks = [(hid, h.get("on_first"), conds, None), (hid, act, conds, act.get("kind"))]
        for st in act.get("states") or []:
            blocks.append((hid, st, conds + [st.get("when")], st.get("kind", act.get("kind"))))
        for ch in act.get("children") or []:
            cid = f"{hid}.{ch.get('id')}"
            cc = conds + [ch.get("only_if")]
            blocks += [(cid, ch.get("on_first"), cc, None), (cid, ch, cc, "child")]
            for st in ch.get("states") or []:
                blocks.append((cid, st, cc + [st.get("when")], None))
        for tid, blk, cc, kind in blocks:
            if not isinstance(blk, dict):
                continue
            got = [g for g in blk.get("give") or [] if _is_source(g)]
            got += _rule_ids(blk.get("autosnap"), lvl) + _rule_ids(blk.get("autocode"), lvl)
            if kind == "document" and _is_source(blk.get("doc")):
                got.append(blk["doc"])
            if kind == "take" and _is_source(blk.get("item")):
                got.append(blk["item"])
            if kind == "child" and _is_source(blk.get("take")):
                got.append(blk["take"])
            if got:
                yield tid, h, cc, got


def _node_needs(n: dict, lvl: str) -> tuple[dict, list]:
    """{id: "requires" | "source"} and the any_of alternatives made of sources (each a list of ids)."""
    req = n.get("requires") or {}
    out: dict = {}
    for k in ("clues", "items", "docs"):
        for e in req.get(k) or []:
            if _is_source(e):
                out[e] = "requires"
    for e in (req.get("docs_by_level") or {}).get(lvl, []) or []:
        if _is_source(e):
            out[e] = "requires"
    for f in req.get("flags") or []:
        for p in ("has_doc.", "has_clue.", "has."):
            if str(f).startswith(p) and _is_source(str(f)[len(p):]):
                out[str(f)[len(p):]] = "requires"
    for e in n.get("sources") or []:
        if _is_source(e):
            out.setdefault(e, "source")
    alts = []
    for alt in req.get("any_of") or []:
        alt = alt if isinstance(alt, list) else [alt]
        alts.append([a for a in alt if _is_source(a)])      # node / gate ids of an alternative — the graph's business
    if not any(alts):
        alts = []
    for alt in alts:
        for e in alt:
            out.pop(e, None)
    return out, alts


def _node_deps(d: dict) -> dict:
    """node → every node it needs first (requires.all_of / any_of node ids, transitively)."""
    direct = {}
    for nid, n in d["nodes"].items():
        req = n.get("requires") or {}
        ids = [x for x in req.get("all_of") or [] if x in d["nodes"]]
        for alt in req.get("any_of") or []:
            ids += [x for x in (alt if isinstance(alt, list) else [alt]) if x in d["nodes"]]
        direct[nid] = set(ids)
    out = {}
    for nid in direct:
        seen, stack = set(), list(direct[nid])
        while stack:
            x = stack.pop()
            if x not in seen:
                seen.add(x)
                stack.extend(direct.get(x, ()))
        out[nid] = seen
    return out


def check_mandatory_sources(d: dict, rep: Report) -> dict:
    """Brief 99 (QA full-run r1 Б-1, К-1, К-2, С-4): everything a mandatory puzzle needs — its `sources` and the
    sources in `requires` (clues, items, documents, snapshots) — the player surely has on the main path, on every
    level. A source counts when it is
      • the reward of a mandatory puzzle (or of one the main path forces: required_if, the only giver of a requirement)
        or of a story event, or the start (EV-INTRO), or an auto-grant (`auto_grant`: the mandatory step of the room
        hands over a skipped touch) — not from a puzzle that itself waits for this one, not from a later zone;
      • a touch that the main path forces (its flag is a requirement of a mandatory puzzle);
      • a touch in the puzzle's own room, or in the puzzle's own zone — the player is there and the hint leads there
        (not the puzzle's own hotspot from an earlier zone: a later zone opens the screen from it directly);
      • a branch of a declared fork (slice `forks`) when every branch of that fork gives the puzzle a source.
    A source drawn by the screen itself is listed in progression.yaml checks.sources_on_screen with the reason.
    Also: auto_grant entries are valid (same room as the step, the touch gives the same), test start points do not
    hand over by hand what an auto-grant of their solved steps gives."""
    nodes = d["nodes"]
    zs = _Zones(d)
    deps = _node_deps(d)
    slices = _zone_slices(d)
    on_screen = (d["progression"].get("checks") or {}).get("sources_on_screen") or {}
    stats = {"puzzles": 0, "sources": 0}

    def loc_of_touch(tid: str) -> str:
        h = d["hotspots"].get(tid.split(".")[0]) or {}
        return (d["viewpoints"].get(h.get("vp")) or {}).get("location", "")

    # forks (slice `forks`): branch puzzles and the zone the fork closes in
    forks = []
    for z, sl in slices.items():
        for f in sl.get("forks") or []:
            br = [b for b in f.get("any_of") or [] if b in nodes]
            if len(br) >= 2:
                cz = f.get("closes_in")
                forks.append({"id": f.get("id"), "branches": br,
                              "zone": int(str(cz)[-2:]) if cz else max(zs.node[b] for b in br)})

    # the forced puzzles: mandatory, required_if, and (closure) what they need first or need as their only giver
    forced = {nid for nid, n in nodes.items() if n.get("kind") in PUZZLE_KINDS and n.get("mandatory")}
    for z, sl in slices.items():
        for r in sl.get("required_if") or []:
            if r.get("puzzle") in nodes:
                forced.add(r["puzzle"])
    givers: dict = {}
    for nid, n in nodes.items():
        for lvl in LEVELS:
            for u in list(n.get("unlocks") or []) + list((n.get("unlocks_by_level") or {}).get(lvl, []) or []):
                if _is_source(u):
                    givers.setdefault(u, set()).add(nid)
    changed = True
    while changed:
        changed = False
        for p in list(forced):
            more = {x for x in (nodes[p].get("requires") or {}).get("all_of") or []
                    if x in nodes and nodes[x].get("kind") in PUZZLE_KINDS}
            for lvl in LEVELS:
                need, _ = _node_needs(nodes[p], lvl)
                for e, how in need.items():
                    g = {q for q in givers.get(e, ()) if nodes[q].get("kind") in PUZZLE_KINDS}
                    if how == "requires" and len(g) == 1:
                        more |= g
            if more - forced:
                forced |= more
                changed = True

    # auto_grant entries
    for nid, n in nodes.items():
        for i, ag in enumerate(n.get("auto_grant") or []):
            w = f"node {nid}: auto_grant[{i}]"
            if nid not in forced:
                rep.err(f"{w}: only a mandatory step hands a source over (brief 99)")
            check_line(d, rep, ag.get("line"), w)
            if not ag.get("line"):
                rep.err(f"{w}: no line — Clara says what she takes (brief 99)")
            if ag.get("question") and ag["question"] not in d["questions"]:
                rep.err(f"{w}: unknown question {ag['question']}")
            frm = str(ag.get("from", ""))
            touch = [t for t in _touch_blocks(d, "easy") if t[0] == frm]
            for lvl in ("normal", "hard"):
                touch += [t for t in _touch_blocks(d, lvl) if t[0] == frm]
            if frm.split(".")[0] not in d["hotspots"]:
                rep.err(f"{w}: unknown touch {frm}")
                continue
            gives = {g for t in touch for g in t[3]}
            for g in ag.get("give") or []:
                if not known_entity(d, g):
                    rep.err(f"{w}: gives unknown {g}")
                elif g not in gives:
                    rep.err(f"{w}: {frm} does not give {g} — the auto-grant hands over what the skipped touch gives")
            if loc_of_touch(frm) != n.get("location"):
                rep.err(f"{w}: {frm} is in {loc_of_touch(frm)}, the step in {n.get('location')} — "
                        f"the source is handed over in its own room (brief 99)")
        nav = n.get("nav") or {}
        for s, ln in (nav.get("missing_by_source") or {}).items():
            check_line(d, rep, ln, f"node {nid}: nav.missing_by_source.{s}")

    for lvl in LEVELS:
        # sites: id → [(kind, ref, zone, extra)]
        sites: dict = {}

        def add(e, kind, ref, zone, **kw):
            sites.setdefault(e, []).append(dict(kind=kind, ref=ref, zone=zone, **kw))

        for nid, n in nodes.items():
            kind = "story" if n.get("kind") in STORY_KINDS else ("forced" if nid in forced else "optional")
            got = list(n.get("unlocks") or []) + list((n.get("unlocks_by_level") or {}).get(lvl, []) or [])
            if n.get("on_solved_snap"):
                got.append(n["on_solved_snap"])
            for iid, it in d["items"].items():
                if nid in (it.get("consumed_by") or []):
                    got.append((it.get("after_consumed") or {}).get("to_doc"))
            for e in got:
                if _is_source(e):
                    add(e, kind, nid, zs.node[nid])
            for ag in n.get("auto_grant") or []:
                for e in ag.get("give") or []:
                    add(e, "auto" if nid in forced else "optional", nid, zs.node[nid])
        for eid, ev in d["events"].items():
            for e in _all_ids({k: v for k, v in ev.items() if k in ("give", "give_at_start", "slides", "frames",
                                                                     "give_doc", "autosnap", "gives")}):
                add(e, "story", eid, zs.node.get(eid, 1))
        for z, sl in slices.items():
            for k, v in sl.items():
                if k in ("debug", "forks"):
                    continue
                for blk in (v if isinstance(v, list) else [v]):
                    if isinstance(blk, dict):
                        for e in _all_ids(blk.get("gives")) + _all_ids(blk.get("gives_on")):
                            add(e, "story", f"slice_{z:02d}.{k}", z)
            for f in sl.get("forks") or []:
                for e in _all_ids(f.get("gives")):
                    add(e, "zone", f"slice_{z:02d}.forks.{f.get('id')}", z)
        for dl in d["npcs"]["dialogs"].values():
            for t in dl.get("topics") or []:
                tz = zs.node.get(t.get("id"), 1)
                for e in _all_ids(t.get("gives")):
                    add(e, "zone", f"topic {t.get('id')}", tz)
        for iid, it in d["items"].items():
            for e in _rule_ids(it.get("autosnap"), lvl):
                add(e, "bag", iid, 1)
        # touches; a touch that a forced puzzle requires (its seen.hs flag or a flag it sets) is forced itself
        req_flags: dict = {}
        for p in forced:
            req = nodes[p].get("requires") or {}
            for f in list(req.get("knows") or []) + list(req.get("flags") or []):
                req_flags.setdefault(str(f), zs.node[p])
        for tid, h, cc, got in _touch_blocks(d, lvl):
            z = max(zs.vp.get(h.get("vp"), 1), zs.cond(cc))
            hid = tid.split(".")[0]
            sets = ((d["hotspots"][hid].get("on_first") or {}).get("set") or []) if tid == hid else []
            fz = [req_flags[f] for f in [f"seen.hs.{tid}", *sets] if f in req_flags]
            for e in got:
                if fz:
                    add(e, "forced_touch", tid, min(fz))
                add(e, "touch", tid, z, loc=loc_of_touch(tid), hotspot=hid)

        def ok_site(s: dict, p: str, e: str) -> bool:
            zp = zs.node[p]
            if s["kind"] in ("forced", "auto", "story") and s["zone"] <= zp and p not in deps.get(s["ref"], ()) \
                    and s["ref"] != p:
                return True
            if s["kind"] == "forced_touch" and s["zone"] <= zp:
                return True
            if s["kind"] == "bag":
                return True
            if s["kind"] == "zone" and s["zone"] == zp:
                return True
            if s["kind"] == "touch":
                if s["zone"] == zp:
                    return True
                own = s["hotspot"] == nodes[p].get("hotspot") or s["hotspot"] in (nodes[p].get("alt_hotspots") or [])
                if s["loc"] == nodes[p].get("location") and s["zone"] <= zp and not own:
                    return True
            if s["kind"] == "optional" and s["zone"] <= zp and p not in deps.get(s["ref"], ()):
                need, alts = _node_needs(nodes[p], lvl)
                mine = set(need) | {a for alt in alts for a in alt}
                for f in forks:
                    if s["ref"] in f["branches"] and f["zone"] <= zp and all(
                            mine & {u for u in nodes[b].get("unlocks") or [] if _is_source(u)} for b in f["branches"]):
                        return True
            return False

        def ok(e: str, p: str) -> bool:
            return any(ok_site(s, p, e) for s in sites.get(e, []))

        def where(e: str) -> str:
            s = sites.get(e, [])
            return ", ".join(sorted({f"{x['kind']} {x['ref']} (zone {x['zone']})" for x in s})) or "nothing gives it"

        for p in sorted(forced):
            need, alts = _node_needs(nodes[p], lvl)
            if lvl == "easy":
                stats["puzzles"] += 1
                stats["sources"] += len(need)
            own = {u for u in nodes[p].get("unlocks") or [] if _is_source(u)} | {nodes[p].get("on_solved_snap")}
            for e in sorted(need):
                if e in own:
                    continue            # the puzzle's own reward: its screen draws it, the notebook keeps it after
                if e in on_screen:
                    if sites.get(e):
                        rep.err(f"progression.yaml checks.sources_on_screen: {e} is given by {where(e)} — not a "
                                f"source the screen draws by itself")
                    continue
                if not ok(e, p):
                    rep.err(f"sources (brief 99): {p} (zone {zs.node[p]}, {lvl}) needs {e}, but the main path does not "
                            f"surely give it: {where(e)}. Hand it over at the mandatory step of its room (auto_grant) "
                            f"or give it on the way")
            if alts and not any(all(ok(e, p) for e in alt) for alt in alts):
                rep.err(f"sources (brief 99): {p} ({lvl}) needs one of {alts}, but none is surely given")

    # test start points: nothing by hand that an auto-grant of their solved steps hands over (the smoke runs the real way)
    dbg = d["slice"].get("debug") or {}
    grants: dict = {}
    for nid, n in nodes.items():
        for ag in n.get("auto_grant") or []:
            for g in ag.get("give") or []:
                grants.setdefault(g, set()).add(nid)
    seen_sp = set()
    for sp in list(dbg.get("start_points") or []) + list(dbg.get("test_starts") or []):
        key = (sp.get("id"), tuple(sp.get("give") or []), tuple(sp.get("solved") or []))
        if key in seen_sp:
            continue
        seen_sp.add(key)
        solved = set(sp.get("solved") or []) | set(sp.get("then_solved") or [])
        for g in list(sp.get("give") or []) + list(sp.get("items") or []):
            by = grants.get(g, set()) & solved
            if by:
                rep.err(f"start point {sp.get('id')}: gives {g} by hand, but its solved {sorted(by)[0]} hands it over "
                        f"itself (auto_grant) — drop it from give, the start must go the real way (brief 99)")
    return stats


# ---------------------------------------------------------------- graph

def requirements_met(node: dict, solved: set, items: set, gates: set) -> bool:
    req = node.get("requires") or {}
    for dep in req.get("all_of", []) or []:
        if dep.startswith("GT-"):
            if dep not in gates:
                return False
        elif dep not in solved:
            return False
    for it in req.get("items", []) or []:
        if it not in items:
            return False
    return True


def apply_solve(d: dict, node_id: str, solved: frozenset, items: frozenset, gates: frozenset):
    node = d["nodes"][node_id]
    s, i, g = set(solved), set(items), set(gates)
    s.add(node_id)
    for u in node.get("unlocks", []) or []:
        if u.startswith("GT-"):
            g.add(u)
        elif u in d["items"]:
            i.add(u)
    for iid, it in d["items"].items():
        if node_id in (it.get("consumed_by") or []):
            i.discard(iid)
    return frozenset(s), frozenset(i), frozenset(g)


def check_graph(d: dict, rep: Report) -> dict:
    """Explore every order of solving. Report dead ends and front sizes (каркас 7.6)."""
    start_items = set(d["events"]["EV-INTRO"].get("give_at_start", []))
    for fr in (d["events"]["EV-INTRO"].get("frames", []) or []) + (d["events"]["EV-INTRO"].get("slides", []) or []):
        start_items.update(fr.get("give", []) or [])
    # zone 2 puzzles have their own graph (tools/zone2_data.py check_graph2: world pickups, doors, fronts by room)
    puzzles = [n for n, v in d["nodes"].items() if v.get("kind") == "puzzle" and v.get("zone", 1) == 1]
    start = (frozenset(), frozenset(start_items), frozenset())
    seen = {start}
    stack = [start]
    max_front = 0
    dead = []
    end_node = d["nodes"].get("SLICE-END")
    while stack:
        st = stack.pop()
        solved, items, gates = st
        front = [p for p in puzzles if p not in solved and requirements_met(d["nodes"][p], solved, items, gates)]
        end_ready = end_node is not None and requirements_met(end_node, solved, items, gates)
        max_front = max(max_front, len(front) + (1 if end_ready else 0))
        if not front and len(solved) < len(puzzles):
            dead.append(sorted(solved))
        for p in front:
            nxt = apply_solve(d, p, solved, items, gates)
            if nxt not in seen:
                seen.add(nxt)
                stack.append(nxt)
    if dead:
        rep.err(f"graph: dead ends (unsolvable puzzles remain) after solving {dead[:3]}")
    finals = [s for s in seen if len(s[0]) == len(puzzles)]
    if not finals:
        rep.err("graph: not all puzzles can be solved")
    if end_node is not None and not any(requirements_met(end_node, *s) for s in seen):
        rep.err("graph: slice end is unreachable")
    fronts = d["progression"].get("checks", {}).get("fronts", {})
    if fronts.get("max") and max_front > fronts["max"]:
        rep.warn(f"graph: front of {max_front} tasks exceeds max {fronts['max']}")
    return {"states": len(seen), "max_front": max_front}



# ---------------------------------------------------------------- touch rule: every target has its own 48 dp spot

TOUCH_SIZE = (1600.0, 720.0)     # base screen units (1 dp = 2 units), as scripts/ui/panorama_view.gd
TOUCH_VFOV = 75.0
TOUCH_MIN_UNITS = 48.0           # PanoramaView.MIN_TOUCH_UNITS (24 dp radius)
PITCH_LIMIT = 40.0


def _dir_from(yaw, pitch):
    import numpy as np
    y, p = np.radians(yaw), np.radians(pitch)
    return np.stack([np.sin(y) * np.cos(p), np.sin(p), -np.cos(y) * np.cos(p)], axis=-1)


def _cam_basis(cy, cp):
    import numpy as np
    f = _dir_from(cy, cp)
    r = _dir_from(cy + 90.0, 0.0)
    return f, r, np.cross(r, f)


GAME_PANNINI_D = 0.8              # scripts/core/pano_math.gd PROJECTIONS[PROJECTION].pannini — the default projection
_MODE = {"d": GAME_PANNINI_D, "s": 0.0, "shift": False}


def view_mode(proj) -> dict:
    """viewpoints.yaml `projection` → {d, s, shift} (PanoMath.view_mode; absent — the game's default)."""
    proj = proj or {}
    return {"d": float(proj.get("pannini", GAME_PANNINI_D)), "s": min(1.0, max(0.0, float(proj.get("squeeze", 0.0)))),
            "shift": str(proj.get("pitch", "turn")) == "shift"}


def _set_mode(proj) -> None:
    """The projection the touch rule draws with — the viewpoint's (decision 52), as PanoramaView after set_projection."""
    _MODE.clear()
    _MODE.update(view_mode(proj))


def _to_screen(d, cy, cp):
    """Direction(s) → screen units (PanoMath.dir_to_screen, with the viewpoint's projection _MODE);
    returns (pos[..., 2], visible[...])."""
    import numpy as np
    dd, sq, shift = _MODE["d"], _MODE["s"], _MODE["shift"]
    f, r, u = _cam_basis(cy, 0.0 if shift else cp)
    t = math.tan(math.radians(TOUCH_VFOV) * 0.5)
    w, h = TOUCH_SIZE
    z = d @ f
    vis = z > 0.01
    zs = np.where(vis, z, 1.0)
    x, y = d @ r, d @ u
    px, py = x / zs, y / zs
    if dd > 0.0 or sq > 0.0:
        hn = np.maximum(np.hypot(x, zs), 1e-9)
        c = zs / hn
        big_s = (dd + 1.0) / (dd + c) if dd > 0.0 else 1.0 / c
        px = big_s * x / hn
        py = (y / hn) * ((1.0 - sq) * big_s + sq / np.maximum(c, 1e-4))
    if shift:
        py = py - math.tan(math.radians(cp))
    nx = px / (t * (w / h))
    ny = py / t
    return np.stack([(nx + 1) * 0.5 * w, (1 - ny) * 0.5 * h], axis=-1), vis


def _screen_dirs(pts, cy, cp):
    """Screen units → directions (PanoMath.screen_to_dir with _MODE)."""
    import numpy as np
    dd, sq, shift = _MODE["d"], _MODE["s"], _MODE["shift"]
    f, r, u = _cam_basis(cy, 0.0 if shift else cp)
    t = math.tan(math.radians(TOUCH_VFOV) * 0.5)
    w, h = TOUCH_SIZE
    px = (pts[:, 0] / w * 2 - 1) * t * w / h
    py = (1 - pts[:, 1] / h * 2) * t
    if shift:
        py = py + math.tan(math.radians(cp))
    if dd <= 0.0 and sq <= 0.0:
        d = f[None, :] + r[None, :] * px[:, None] + u[None, :] * py[:, None]
    else:
        if dd > 0.0:
            k = px * px / ((dd + 1.0) ** 2)
            c = np.clip((-k * dd + np.sqrt(1.0 + k * (1.0 - dd * dd))) / (k + 1.0), -1.0, 1.0)
            big_s = (dd + 1.0) / (dd + c)
        else:
            c = 1.0 / np.sqrt(1.0 + px * px)
            big_s = 1.0 / c
        sn = np.sign(px) * np.sqrt(np.maximum(1.0 - c * c, 0.0))
        sy = (1.0 - sq) * big_s + sq / np.maximum(c, 1e-4)
        d = f[None, :] * c[:, None] + r[None, :] * sn[:, None] + u[None, :] * (py / sy)[:, None]
    return d / np.linalg.norm(d, axis=1, keepdims=True)


def _pick_many(pts, cy, cp, hotspots, exits):
    """PanoramaView.pick for many screen points at once. Returns an array of target keys ("hs:<id>" / "ex:<i>" / "")."""
    import numpy as np
    t = math.tan(math.radians(TOUCH_VFOV) * 0.5)
    w, h = TOUCH_SIZE
    d = _screen_dirs(pts, cy, cp)
    yaw = np.degrees(np.arctan2(d[:, 0], -d[:, 2])) % 360.0
    pitch = np.degrees(np.arcsin(np.clip(d[:, 1], -1, 1)))
    min_r = TOUCH_MIN_UNITS / (h * 0.5 / t * math.pi / 180.0)
    n = len(pts)
    best = np.full(n, "", dtype=object)
    best_ratio = np.full(n, np.inf)

    def ang(y2, p2):
        a = _dir_from(yaw, pitch)
        b = _dir_from(y2, p2)
        return np.degrees(np.arccos(np.clip(a @ b, -1, 1)))
    for e in exits:
        rr = max(5.0, min_r * 1.3)
        dist = ang(e["yaw"], e["pitch"])
        sm, vis = _to_screen(_dir_from(e["yaw"], e["pitch"]), cy, cp)
        if e.get("hotspot"):
            x0, y0, bw, bh = -75, -80, 150, 160
        else:
            x0, y0, bw, bh = -110, -70, 220, 140
        if vis:
            inside = (pts[:, 0] >= sm[0] + x0) & (pts[:, 0] <= sm[0] + x0 + bw) & (pts[:, 1] >= sm[1] + y0) & (pts[:, 1] <= sm[1] + y0 + bh)
            dist = np.where(inside, np.minimum(dist, rr * 0.5), dist)
        win = (dist <= rr) & (dist / rr < best_ratio)
        best[win] = ("hs:" + e["hotspot"]) if e.get("hotspot") else f"ex:{e['index']}"
        best_ratio[win] = (dist / rr)[win]
    done = best != ""
    best_pr = np.full(n, -np.inf)
    best_r = np.full(n, np.inf)
    hb = np.full(n, "", dtype=object)
    hratio = np.full(n, np.inf)
    for hs in hotspots:
        rr = max(hs["size_deg"] * 0.5, min_r * float(hs.get("min_touch_dp", 48.0)) / 48.0)   # zone 2: key items 56 dp
        box = hs.get("hit") or {}
        if not box:
            dist = ang(hs["yaw"], hs["pitch"])
            inside = dist <= rr
            key, ratio = rr, dist / rr
        else:
            left, right = box.get("left", rr), box.get("right", rr)
            up, down = box.get("up", rr), box.get("down", rr)
            dy = (yaw - hs["yaw"] + 540.0) % 360.0 - 180.0
            dp = pitch - hs["pitch"]
            nxr = np.abs(dy) / np.where(dy >= 0, max(right, 0.01), max(left, 0.01))
            nyr = np.abs(dp) / np.where(dp >= 0, max(up, 0.01), max(down, 0.01))
            ratio = np.maximum(nxr, nyr)
            inside = ratio <= 1.0
            key = math.sqrt((left + right) * 0.5 * (up + down) * 0.5)
        pr = float(hs.get("priority", 1))
        better = inside & ((pr > best_pr) | ((pr == best_pr) & ((key < best_r) | ((key == best_r) & (ratio < hratio)))))
        hb[better] = "hs:" + hs["id"]
        best_pr[better] = pr
        best_r[better] = key
        hratio[better] = ratio[better]
    return np.where(done, best, hb)


_TOUCH_OFFS = None


def _wins_somewhere(y, p, key, hotspots, exits) -> bool:
    """tests/test_world.gd _wins_somewhere: with the camera on the target, is there a disc of 48 dp (radius 47 units)
    within ±192 units where every sample picks exactly this target?"""
    import numpy as np
    global _TOUCH_OFFS
    if _TOUCH_OFFS is None:
        c = [(dx, dy) for dx in range(-192, 193, 16) for dy in range(-192, 193, 16)]
        c.sort(key=lambda v: math.hypot(*v))
        samp = [(0.0, 0.0)] + [(47 * math.cos(2 * math.pi * k / 16), 47 * math.sin(2 * math.pi * k / 16)) for k in range(16)] \
            + [(24 * math.cos(2 * math.pi * k / 8 + 0.3), 24 * math.sin(2 * math.pi * k / 8 + 0.3)) for k in range(8)]
        _TOUCH_OFFS = (np.array(c, dtype=float), np.array(samp, dtype=float))
    cands, samp = _TOUCH_OFFS
    cy, cp = y % 360.0, max(-PITCH_LIMIT, min(PITCH_LIMIT, p))
    sp, vis = _to_screen(_dir_from(y, p), cy, cp)
    if not vis:
        return False
    w, h = TOUCH_SIZE
    cs = sp[None, :] + cands
    ok = (cs[:, 0] >= 48) & (cs[:, 1] >= 48) & (cs[:, 0] <= w - 48) & (cs[:, 1] <= h - 48)
    cs = cs[ok]
    if len(cs) == 0:
        return False
    pts = (cs[:, None, :] + samp[None, :, :]).reshape(-1, 2)
    got = _pick_many(pts, cy, cp, hotspots, exits).reshape(len(cs), len(samp))
    return bool((got == key).all(axis=1).any())


def check_projections(d: dict, rep: Report) -> None:
    """viewpoints.yaml `projection` (decision 52): known keys, d ≥ 0, squeeze 0…1, pitch turn | shift."""
    for vid, vp in d["viewpoints"].items():
        pj = vp.get("projection")
        if pj is None:
            continue
        w = f"viewpoint {vid} projection"
        if not isinstance(pj, dict):
            rep.err(f"{w}: must be a map {{pannini, squeeze, pitch}}")
            continue
        for k in pj:
            if k not in ("pannini", "squeeze", "pitch"):
                rep.err(f"{w}: unknown key {k}")
        if "pannini" in pj and not (isinstance(pj["pannini"], (int, float)) and 0.0 <= float(pj["pannini"]) <= 2.0):
            rep.err(f"{w}: pannini {pj['pannini']!r} (0…2)")
        if "squeeze" in pj and not (isinstance(pj["squeeze"], (int, float)) and 0.0 <= float(pj["squeeze"]) <= 1.0):
            rep.err(f"{w}: squeeze {pj['squeeze']!r} (0…1)")
        if pj.get("pitch", "turn") not in ("turn", "shift"):
            rep.err(f"{w}: pitch {pj.get('pitch')!r} (turn | shift)")


def _cond_flags(cond) -> set:
    """The plain flags a condition reads (flag / not_flag / strings / lists / all / any / not)."""
    if cond is None:
        return set()
    if isinstance(cond, str):
        return {cond}
    if isinstance(cond, list):
        return set().union(*[_cond_flags(c) for c in cond]) if cond else set()
    if isinstance(cond, dict):
        out = set()
        for k in ("flag", "not_flag"):
            if k in cond:
                out.add(str(cond[k]))
        for k in ("all", "any"):
            for c in cond.get(k, []) or []:
                out |= _cond_flags(c)
        if "not" in cond:
            out |= _cond_flags(cond["not"])
        return out
    return set()


def _cond_eval(cond, asg: dict) -> bool:
    """GameState.cond_ok over an assignment of flags (a flag not assigned counts as set)."""
    if cond is None or cond == "":
        return True
    if isinstance(cond, str):
        return asg.get(cond, True)
    if isinstance(cond, list):
        return all(_cond_eval(c, asg) for c in cond)
    if isinstance(cond, dict):
        if "flag" in cond and not asg.get(str(cond["flag"]), True):
            return False
        if "not_flag" in cond and asg.get(str(cond["not_flag"]), False):
            return False
        if "all" in cond and not all(_cond_eval(c, asg) for c in cond["all"] or []):
            return False
        if "any" in cond and not any(_cond_eval(c, asg) for c in cond["any"] or []):
            return False
        if "not" in cond and _cond_eval(cond["not"], asg):
            return False
    return True


def _swap_flags(conds: list) -> set:
    """slice-13 v0.5 5.1: flags that light one zone and put out another on the same viewpoint (one zone's only_if
    reads the flag set, another's reads it unset — the eyepiece goes out when the telescope's rings light up): such
    zones never stand together, so the touch rule checks each state of the flag alone, like the exits' flags."""
    pos, neg = set(), set()

    def walk(c, negated: bool) -> None:
        if c is None or c == "":
            return
        if isinstance(c, str):
            (neg if negated else pos).add(c)
        elif isinstance(c, list):
            for x in c:
                walk(x, negated)
        elif isinstance(c, dict):
            if "flag" in c:
                (neg if negated else pos).add(str(c["flag"]))
            if "not_flag" in c:
                (pos if negated else neg).add(str(c["not_flag"]))
            for k in ("all", "any"):
                for x in c.get(k, []) or []:
                    walk(x, negated)
            if "not" in c:
                walk(c["not"], not negated)
    for c in conds:
        walk(c, False)
    return {f for f in pos & neg if not f.startswith("difficulty.")}


def check_touch_zones(d: dict, rep: Report) -> None:
    """Designer 2026-11-30 п. 4.1 (урок фонтана): on every viewpoint and level every hotspot, zone mark and transition
    mark has its own ≥ 48 dp spot where it wins the touch rule (PanoramaView.pick: marks first, then priority, then
    the smaller zone, then the nearer centre). Same rule as tests/test_world.gd, but at data-build time, so a crowded
    room (desk, mantel shelf) fails the build before the APK. Hotspots with only_if on another level are skipped."""
    for vid, vp in d["viewpoints"].items():
        _set_mode(vp.get("projection"))
        # zone 5: marks that exist only in some state of the world (exit only_if — GARD-1 leads to the alley, then to the
        #   workshop yard; the chapel door after GT-P09) never stand together: each state of their flags is checked
        #   alone. A zone whose only_if uses only those flags follows the same state; other zones stay as before.
        evars = sorted({f for e in vp.get("exits", []) or [] for f in _cond_flags(e.get("only_if"))}
                       | _swap_flags([(d["hotspots"].get(h) or {}).get("only_if") for h in vp.get("hotspots", []) or []]))
        scenarios, seen_sets = [], set()
        for bits in range(1 << len(evars)):
            asg = {f: bool(bits >> i & 1) for i, f in enumerate(evars)}
            ex_on = tuple(i for i, e in enumerate(vp.get("exits", []) or []) if _cond_eval(e.get("only_if"), asg))
            hs_on = tuple(h for h in vp.get("hotspots", []) or []
                          if not (_cond_flags((d["hotspots"].get(h) or {}).get("only_if")) - {""})
                          or not (_cond_flags((d["hotspots"].get(h) or {}).get("only_if")) <= set(evars))
                          or _cond_eval((d["hotspots"].get(h) or {}).get("only_if"), asg))
            if (ex_on, hs_on) not in seen_sets:
                seen_sets.add((ex_on, hs_on))
                scenarios.append((ex_on, hs_on))
        for lvl in LEVELS:
          for ex_on, hs_on in scenarios:
            hss, exs = [], []
            for hid in vp.get("hotspots", []) or []:
                hs = d["hotspots"].get(hid)
                if not hs or hid not in hs_on:
                    continue
                oi = hs.get("only_if")
                if isinstance(oi, str) and oi.startswith("difficulty.") and oi != f"difficulty.{lvl}":
                    continue
                pos = hs.get("pos") or {}
                t = {"id": hid, "yaw": float(pos.get("yaw", 0)), "pitch": float(pos.get("pitch", 0)),
                     "size_deg": float(pos.get("size_deg", 10)), "priority": float(hs.get("priority", 1)),
                     "min_touch_dp": float(hs.get("min_touch_dp", 48.0))}
                if hs.get("hit"):
                    t["hit"] = hs["hit"]
                if hs.get("over_people"):
                    t["over_people"] = True
                hss.append(t)
                mk = hs.get("mark")
                if mk:
                    exs.append({"index": -1, "hotspot": hid, "yaw": (t["yaw"] + float(mk.get("dyaw", 0))) % 360.0,
                                "pitch": t["pitch"] + float(mk.get("dpitch", 0))})
            plain = [{"index": i, "yaw": exit_mark_yp(e)[0], "pitch": exit_mark_yp(e)[1], "to": e["to"]}
                     for i, e in enumerate(vp.get("exits", []) or []) if i in ex_on]
            exs = plain + exs
            for t in hss:
                if not _wins_somewhere(t["yaw"], t["pitch"], "hs:" + t["id"], hss, exs):
                    rep.err(f"touch rule ({lvl}) {vid}: zone {t['id']} has no 48 dp spot where it wins (move it in the blockout)")
            for e in exs:
                key = ("hs:" + e["hotspot"]) if e.get("hotspot") else f"ex:{e['index']}"
                if not _wins_somewhere(e["yaw"], e["pitch"], key, hss, exs):
                    rep.err(f"touch rule ({lvl}) {vid}: mark → {e.get('to', e.get('hotspot'))} has no 48 dp spot where it wins")
            # people (QA 30.11 M1): a figure (people_sprites.yaml; tap zone of priority 0 as explore_screen.gd _set_figures:
            # box ± max(w/2, 2°), up h/2 + 2° for the «…», down h/2) must stay tappable — marks always win over it, so
            # they may cover at most a quarter of it, and never its head and «…» (top third). Zones no longer count: a
            # person wins over zones where the figure's pixels are seen (PanoramaView.pick_hotspot, revisit 30.12), and
            # off them there is nothing of the person to tap. A figure is often narrower than 48 dp, so this is an area
            # rule, not the 48 dp disc of the zones.
            if lvl == "normal" and (ex_on, hs_on) == scenarios[0]:
                for sp in d.get("people_sprites") or []:
                    if sp.get("vp") != vid or str(sp.get("figure")) == "car":
                        continue
                    if sp.get("tap") is False:
                        continue                      # shown only under its modal dialog (Felix in his doorway)
                    msg = _figure_covered(sp, hss, exs)
                    if msg:
                        loc = d["locations"].get(vp.get("location"), {})
                        text = f"touch rule {vid}: figure {sp['id']} {msg} (move the figure or the zone in the blockout)"
                        if (loc.get("map") or {}).get("page") == "f1":
                            rep.err(text)
                        else:
                            rep.warn(text + " — zone 1, accepted; to the owner/QA")


def _figure_covered(sp: dict, hss: list, exs: list) -> str:
    import numpy as np
    w, h = float(sp["width_deg"]), float(sp["height_deg"])
    left = max(w * 0.5, 2.0)
    up, down = h * 0.5 + 2.0, h * 0.5
    fig = {"id": "FIG", "yaw": float(sp["yaw"]), "pitch": float(sp["pitch"]), "size_deg": max(w, 4.0), "priority": 0.0,
           "hit": {"left": left, "right": left, "up": up, "down": down}}
    cy, cp = fig["yaw"] % 360.0, max(-PITCH_LIMIT, min(PITCH_LIMIT, fig["pitch"]))
    ys = np.linspace(-left * 0.95, left * 0.95, 9)
    ps = np.linspace(-down * 0.95, up * 0.95, 15)
    dirs = np.array([_dir_from(fig["yaw"] + dy, fig["pitch"] + dp) for dp in ps for dy in ys])
    pts, vis = _to_screen(dirs, cy, cp)
    keep = [h for h in hss if h.get("over_people")]           # zones that still win over people (hotspots.yaml)
    got = _pick_many(np.asarray(pts, dtype=float), cy, cp, keep + [fig], exs).reshape(len(ps), len(ys))   # zones: see above
    win = got == "hs:FIG"
    share = float(win.mean())
    top = float(win[ps > (up - (up + down) / 3.0)].mean())
    if share < 0.75:
        return f"is covered by marks (and over_people zones) on {100 - share * 100:.0f} % of it (max 25 %)"
    if top < 0.9:
        return f"head and «…» covered ({100 - top * 100:.0f} %)"
    return ""


def check_marks_on_screen(d: dict, rep: Report) -> None:
    """QA 30.11 M9: turned to a transition mark (or a zone's mark) at the default pitch 0, the mark with its label
    plate is fully on the 1600×720 screen — marks at −38° were under the bottom edge (only the icon's top showed).
    The mark body is the pick rect of PanoramaView (±70 units around the centre, the label plate inside it)."""
    import numpy as np
    w, h = TOUCH_SIZE
    for vid, vp in d["viewpoints"].items():
        marks = [(e["to"], *exit_mark_yp(e)) for e in vp.get("exits", []) or []]
        for hid in vp.get("hotspots", []) or []:
            hs = d["hotspots"].get(hid) or {}
            mk = hs.get("mark")
            if mk:
                pos = hs.get("pos") or {}
                marks.append((f"mark of {hid}", float(pos.get("yaw", 0)) + float(mk.get("dyaw", 0)),
                              float(pos.get("pitch", 0)) + float(mk.get("dpitch", 0))))
        _set_mode(vp.get("projection"))
        for to, yaw, pitch in marks:
            sp, vis = _to_screen(_dir_from(yaw, pitch), yaw, 0.0)
            y = float(np.asarray(sp)[1])
            if not vis or y - 80 < 0 or y + 80 > h - 24:
                rep.err(f"viewpoint {vid}: mark → {to} at pitch {pitch:.1f}° is not fully on screen at pitch 0 "
                        f"(label bottom at {y + 80:.0f} of {h - 24:.0f}; raise it in the blockout: blockout_house.gd _mark)")

# ---------------------------------------------------------------- sound and «живая картинка»

AUDIO_DIR = GAME_DIR / "assets" / "audio"
AUDIO_EXT = (".ogg", ".wav", ".mp3")
AUDIO_BUSES = ("Music", "Ambience", "SFX", "UI", "Voice")
AUDIO_EVENTS = ("ui_tap", "ui_back", "notebook_open", "notebook_close", "bag_open", "bag_close", "map_open", "map_close",
                "item_new", "clue_new", "goal_new", "thought_ready", "hint_wait", "puzzle_wrong", "puzzle_solved",
                "move", "slice_end", "page_turn", "paper", "door_front",
                # for puzzle screens (Audio.play) and puzzle_sounds
                "lock_drum", "lock_wrong", "lock_open", "door_gatehouse", "clock_step", "clock_wrong", "clock_open",
                "key_taken", "key_found", "discovery", "search_found", "track_mark", "tape_scroll", "pen_mark",
                "train_whistle", "car_drive_away",
                # zone 2: door before DLG-FELIX (npcs.yaml sound_before), wiring_screen, hotspots.yaml, clockwork_screen
                "door_secretary", "bell_ring", "bell_ring_far", "clock_melody",
                # zone 3: the supper bell (progression EV-SUPPER-BELL sound, Zone3.update)
                "supper_bell",
                # v2.0: Clara knocks (explore_screen.knock, hotspots/npcs knock: true)
                "door_knock",
                # zone 4: the hall clock strikes eight (slice enter.sound) / three (Night 1 frame sound, ScenePlayer)
                "clock_strike_8", "clock_strike_3",
                # zone 5: nine in the morning (slice_05 enter.sound) / noon (Martha's lunch, Zone5 end)
                "clock_strike_9", "clock_strike_12",
                # zone 8: ten in the evening in the nursery (slice_08 end.sound, explore_screen.finish_zone8)
                "clock_strike_10",
                "clock_strike_11",                                  # zone 9: eleven — Martha in the hall (EV-NIGHT2-CALL)
                "martha_bell")                                      # zone 10: lunch — Martha's bell upstairs (EV-Z10-LUNCH)


def audio_file_exists(rel: str) -> bool:
    p = AUDIO_DIR / rel
    if p.suffix in AUDIO_EXT:
        return p.exists()
    return any(p.with_name(p.name + e).exists() for e in AUDIO_EXT)


def check_clock_melody(d: dict, rep: Report) -> None:
    """The hall clock chime (LL-3) is baked from values by tools/gen_audio_zone2.py; its notes.json says from which.
    The sound must play the notes the notebook shows, so a stale file is a warning (rebuild: gen_audio_zone2.py clock_melody)."""
    side = AUDIO_DIR / "sfx" / "clock_melody.notes.json"
    if not side.exists():
        return
    baked = json.loads(side.read_text(encoding="utf-8"))
    prof = str(d["slice"].get("debug", {}).get("values_profile", "test"))
    for name in sorted({prof, "release"}):
        mel = (((d["values"].get(name) or {}).get("PZ-HALL-01") or {}).get("all") or {}).get("melody")
        if mel is None:
            continue
        if name == baked.get("values_profile") and mel != baked.get("melody"):
            rep.warn(f"audio: sfx/clock_melody was baked from values/{name}.yaml PZ-HALL-01.melody {baked.get('melody')}, "
                     f"now {mel} — rebuild: python3 game/tools/gen_audio_zone2.py clock_melody")
        elif name == prof and baked.get("values_profile") != prof:
            rep.warn(f"audio: sfx/clock_melody was baked for values profile '{baked.get('values_profile')}', "
                     f"the game uses '{prof}' — rebuild: python3 game/tools/gen_audio_zone2.py clock_melody")


def check_audio(d: dict, rep: Report) -> None:
    """data/audio/sound_map.yaml: known buses, events, surfaces, viewpoints and conditions. Missing sound files are
    only warnings (the game skips them silently) — the sound designer adds files step by step."""
    a = d.get("audio") or {}
    missing: set[str] = set()

    def files(lst, where: str) -> None:
        if not isinstance(lst, list) or not lst:
            rep.err(f"{where}: 'files' must be a non-empty list")
            return
        for f in lst:
            if not isinstance(f, str):
                rep.err(f"{where}: file name must be a string: {f}")
            elif not audio_file_exists(f):
                missing.add(f)

    def bus(b, where: str) -> None:
        if b is not None and b not in AUDIO_BUSES:
            rep.err(f"{where}: unknown bus {b} (buses: {', '.join(AUDIO_BUSES)})")

    def layers(lst, where: str) -> None:
        for i, ly in enumerate(lst or []):
            w = f"{where}.ambience[{i}]"
            if not isinstance(ly, dict) or not isinstance(ly.get("file"), str):
                rep.err(f"{w}: needs file")
                continue
            if not audio_file_exists(ly["file"]):
                missing.add(ly["file"])
            if ly.get("only_if") is not None:
                check_condition(d, rep, ly["only_if"], w)

    for b in (a.get("defaults", {}).get("bus_db") or {}):
        bus(b, "audio.defaults.bus_db")
    for name, ev in (a.get("events") or {}).items():
        w = f"audio.events.{name}"
        if name not in AUDIO_EVENTS:
            rep.warn(f"{w}: the game never sends this event (known: {', '.join(AUDIO_EVENTS)})")
        files(ev.get("files"), w)
        bus(ev.get("bus"), w)
    for cls, ov in (a.get("overlays") or {}).items():
        for k in ("open", "close"):
            if ov.get(k) is not None and ov[k] not in (a.get("events") or {}):
                rep.err(f"audio.overlays.{cls}.{k}: unknown event {ov[k]}")
    events = a.get("events") or {}
    for pz, ps in (a.get("puzzle_sounds") or {}).items():
        w = f"audio.puzzle_sounds.{pz}"
        if pz not in d["nodes"]:
            rep.err(f"{w}: unknown puzzle")
        for k in ("wrong", "solved"):
            v = ps.get(k)
            for ev in (v if isinstance(v, list) else [v]):
                if ev not in (None, "") and ev not in events:
                    rep.err(f"{w}.{k}: unknown event {ev}")
    for sid, sc in (a.get("screens") or {}).items():
        for ev in sc.get("on_enter") or []:
            if ev not in events:
                rep.err(f"audio.screens.{sid}.on_enter: unknown event {ev}")
    surfaces = a.get("surfaces") or {}
    for name, sf in surfaces.items():
        files(sf.get("files"), f"audio.surfaces.{name}")
    for key, sf in (a.get("exits") or {}).items():
        parts = str(key).split(">")
        if len(parts) != 2 or any(p not in d["viewpoints"] for p in parts):
            rep.err(f"audio.exits: '{key}' must be <VP>><VP> of known viewpoints")
        if sf not in surfaces:
            rep.err(f"audio.exits.{key}: unknown surface {sf}")
    if a and a.get("default_surface") not in surfaces:
        rep.err(f"audio.default_surface: unknown surface {a.get('default_surface')}")
    for vid, v in (a.get("viewpoints") or {}).items():
        w = f"audio.viewpoints.{vid}"
        if vid not in d["viewpoints"]:
            rep.err(f"{w}: unknown viewpoint")
        if v.get("surface") is not None and v["surface"] not in surfaces:
            rep.err(f"{w}: unknown surface {v['surface']}")
        layers(v.get("ambience"), w)
        for i, sp in enumerate(v.get("spots") or []):
            files(sp.get("files"), f"{w}.spots[{i}]")
            ev = sp.get("every_s")
            if not (isinstance(ev, list) and len(ev) == 2 and 0 < ev[0] <= ev[1]):
                rep.err(f"{w}.spots[{i}]: every_s must be [min, max] seconds")
    for sid, sc in (a.get("screens") or {}).items():
        layers(sc.get("ambience"), f"audio.screens.{sid}")
        mus = sc.get("music")
        if mus is not None:
            if not isinstance(mus, dict) or not isinstance(mus.get("file"), str):
                rep.err(f"audio.screens.{sid}.music: needs {{file, volume_db}}")
            elif not audio_file_exists(mus["file"]):
                rep.err(f"audio.screens.{sid}.music: file not found {mus['file']}")
    for vid, vp in d["viewpoints"].items():
        for ex in vp.get("exits", []) or []:
            if ex.get("surface") is not None and ex["surface"] not in surfaces:
                rep.err(f"viewpoint {vid}: exit to {ex.get('to')}: unknown surface {ex['surface']}")
    for lid, ln in d["lines"].items():
        for f in ("audio_ru", "audio_en"):
            if ln.get(f) and not audio_file_exists(ln[f]):
                rep.warn(f"line {lid}: {f} file not found: {ln[f]}")
    check_clock_melody(d, rep)
    if missing:
        rep.warn(f"audio: {len(missing)} sound file(s) not in game/assets/audio yet (skipped in game): "
                 + ", ".join(sorted(missing)))


FX_KEYS = ("leaves", "fog", "water", "crowns", "birds", "lamps")


def build_ambient_fx(d: dict, rep: Report) -> dict:
    """world/ambient_fx.yaml (what is on, how strong) + generated world/pano_fx.yaml (mask image, crown sectors, lamps)
    → per viewpoint block for the game."""
    src = (d.get("ambient_fx_src") or {}).get("viewpoints") or {}
    gen = (d.get("pano_fx") or {}).get("viewpoints") or {}
    out = {}
    for vid, cfg in src.items():
        w = f"ambient_fx.{vid}"
        if vid not in d["viewpoints"]:
            rep.err(f"{w}: unknown viewpoint")
            continue
        for k in cfg:
            if k not in FX_KEYS:
                rep.err(f"{w}: unknown effect '{k}' (known: {', '.join(FX_KEYS)})")
        g = gen.get(vid)
        if g is None:
            rep.err(f"{w}: no effect mask for this viewpoint — run game/tools/render_fx_masks.sh")
            continue
        mask_file = GAME_DIR / "assets" / "pano_fx" / f"{g['mask']}.png"
        if not mask_file.exists():
            rep.err(f"{w}: mask image missing: {mask_file.relative_to(GAME_DIR)}")
        e = {"mask": g["mask"]}
        for k in ("leaves", "birds"):                 # art pilot 01: painted sprites (assets/fx/<name>.png)
            spr = (cfg.get(k) or {}).get("sprite")
            if spr and not (GAME_DIR / "assets" / "fx" / f"{spr}.png").exists():
                rep.err(f"{w}.{k}: sprite assets/fx/{spr}.png missing")
        for k in ("fog", "water", "crowns", "birds"):
            if k in cfg:
                e[k] = dict(cfg[k])
        if "leaves" in cfg:
            lv = dict(cfg["leaves"])
            if int(lv.get("count", 0)) > 24:
                rep.err(f"{w}.leaves: count ≤ 24 (weak phones)")
            if not lv.get("sectors"):
                lv["sectors"] = g.get("crown_sectors", [])
            if not lv["sectors"]:
                rep.warn(f"{w}.leaves: no tree crowns seen from this viewpoint — leaves will not fall")
            e["leaves"] = lv
        if "lamps" in cfg:
            lamps = []
            for lp in g.get("lamps", []):
                lamps.append({**lp, "flicker": cfg["lamps"].get("flicker", 0.5), "sway_deg": cfg["lamps"].get("sway_deg", 0)})
            if not lamps:
                rep.warn(f"{w}.lamps: no lamp is seen from this viewpoint")
            e["lamps"] = lamps
        out[vid] = e
    return out


# ---------------------------------------------------------------- main

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="validate only")
    ap.add_argument("--quiet", action="store_true")
    args = ap.parse_args()

    rep = Report()
    try:
        d = load_all(rep)
    except (OSError, yaml.YAMLError, KeyError) as exc:
        print(f"ERROR: cannot load data: {exc}", file=sys.stderr)
        return 1
    zone2_data.extend_load(d, rep, DATA_DIR)     # zone 2: slice_02, its events and start points
    zone3_data.extend_load(d, rep, DATA_DIR)     # zone 3: slice_03, its events and start points
    zone4_data.extend_load(d, rep, DATA_DIR)     # zone 4: slice_04, its events and start points
    zone5_data.extend_load(d, rep, DATA_DIR)     # zone 5: slice_05 (11.1)
    zone6_data.extend_load(d, rep, DATA_DIR)     # zone 6: slice_06 (11.1)
    zone7_data.extend_load(d, rep, DATA_DIR)     # zone 7: slice_07 (11.1)
    zone8_data.extend_load(d, rep, DATA_DIR)     # zone 8: slice_08 (11.1)
    zone9_data.extend_load(d, rep, DATA_DIR)     # zone 9: slice_09 (11.1)
    zone10_data.extend_load(d, rep, DATA_DIR)    # zone 10: slice_10 (11.1)
    zone11_data.extend_load(d, rep, DATA_DIR)    # zone 11: slice_11 (11.1)
    zone12_data.extend_load(d, rep, DATA_DIR)    # zone 12: slice_12 (11.1)
    zone13_data.extend_load(d, rep, DATA_DIR)    # zone 13: slice_13 (11.1)
    check_references(d, rep)
    d["map"] = check_pano_anchors(d, rep)
    check_gate01_values(d, rep)
    check_puzzle_values(d, rep)
    check_ticket(d, rep)
    check_kit02_documents(d, rep)
    check_closeups_and_people(d, rep)
    check_item_icons_and_layers(d, rep)
    check_patch_layers(d, rep)
    check_margin_notes(d, rep)
    check_release_levels(d, rep)
    check_card_numbers(d, rep)
    check_text_numbers(d, rep)
    d["item_cards"] = check_item_cards(d, rep)
    check_npcs(d, rep)
    check_solve_flow(d, rep)
    check_lines_against_spec(d, rep)
    check_codes_unique(d, rep)
    check_projections(d, rep)
    check_touch_zones(d, rep)
    check_marks_on_screen(d, rep)
    graph = check_graph(d, rep)
    srcs = check_mandatory_sources(d, rep)          # brief 99: sources of mandatory puzzles on the main path
    check_reactions_until(d, rep)                   # QA full-run r1 Н-8: the end flag of a zone's house reactions
    graph2 = zone2_data.check(d, rep, check_line, check_condition)   # zone 2: spec 9
    graph3 = zone3_data.check(d, rep, check_line)                      # zone 3: spec 11.3
    graph4 = zone4_data.check(d, rep, check_line)                      # zone 4: spec 11.2
    zone5_data.check(d, rep, check_line)                               # zone 5: spec 11.2 (v0.3)
    zone6_data.check(d, rep, check_line)                               # zone 6: spec 11.2 (v0.3)
    zone7_data.check(d, rep, check_line)                               # zone 7: spec 11.2 (v0.2)
    zone8_data.check(d, rep, check_line)                               # zone 8: spec 11.2 (v0.2)
    zone9_data.check(d, rep, check_line)                               # zone 9: spec 11.2 (v0.2)
    zone10_data.check(d, rep, check_line)                              # zone 10: spec 11.2 (v0.3)
    zone11_data.check(d, rep, check_line)                              # zone 11: spec 11.2 (v0.2)
    zone12_data.check(d, rep, check_line)                              # zone 12: spec 11.2 (v0.2)
    zone13_data.check(d, rep, check_line)                              # zone 13: spec 11.2 (v0.3)
    check_audio(d, rep)
    d["ambient_fx"] = build_ambient_fx(d, rep)

    lines = d["lines"].values()
    no_en = sum(1 for ln in lines if ln.get("text_en") is None)
    no_ru = sum(1 for ln in lines if ln.get("text_ru") is None)
    if not args.quiet:
        print(f"data: {len(d['lines'])} lines ({no_ru} without RU, {no_en} without EN), "
              f"{len(d['strings'])} UI strings, {len(d['viewpoints'])} viewpoints, "
              f"{len(d['hotspots'])} hotspots, {len(d['nodes'])} progression nodes; "
              f"graph: {graph['states']} states, max front {graph['max_front']}; "
              f"zone 2 graph: {graph2['states']} states, max front {graph2['max_front']} rooms; "
              f"zone 3 graph: {graph3['states']} states, max front {graph3['max_front']} rooms; "
              f"zone 4 graph: {graph4.get('states', 0)} steps (3 orders × 3 levels)")
        for w in rep.warnings:
            print(f"warning: {w}")
    for e in rep.errors:
        print(f"ERROR: {e}", file=sys.stderr)
    if rep.errors:
        print(f"{len(rep.errors)} error(s); JSON not written", file=sys.stderr)
        return 1
    if not args.check:
        del d["nodes"]  # GDScript builds its own index from progression.nodes
        del d["pano_anchors"]  # the game needs only d["map"]; angles are already in viewpoints/hotspots
        del d["ambient_fx_src"], d["pano_fx"]  # merged into d["ambient_fx"]
        del d["npc_anchors_src"], d["_topic_ids"], d["item_cards_src"]
        zone2_data.finish(d)
        OUT_FILE.parent.mkdir(parents=True, exist_ok=True)
        OUT_FILE.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
        if not args.quiet:
            print(f"wrote {OUT_FILE.relative_to(GAME_DIR.parent)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
