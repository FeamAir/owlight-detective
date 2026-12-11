#!/usr/bin/env python3
"""Pull canonical RU/EN texts from the level documents into the game data.

Zone 1: docs/levels/slice-01-spec.md (sections 4 and 7.3) → game/data/lines/lines_ru_en.yaml (spec v1.1, section 4).
Zone 2: docs/levels/slice-02-texts.md (all tables, slice-02-spec.md 4) →
        • line tables `ID | Контекст | RU | EN | …` (IDs DLG-/FB-/LOGIC-/HINT-/REACT-) → game/data/lines/lines_zone2.yaml;
        • key tables `Ключ | Где | RU | EN | …` (UI strings, documents, cards, goals) → game/data/ui/strings_zone2.yaml.
        Both files are generated (data_build.py reads lines/*.yaml and ui/strings*.yaml); lines_ru_en.yaml and
        strings.yaml (zone 1, hand comments) are not rewritten unless zone 1 itself changed.

The tool copies the texts; per-line metadata already in the YAML (speaker, emotion, style, params, templates, audio)
is preserved. New zone-2 lines get speaker / emotion / style from the «Контекст» column (« · МАРТА (neutral)»,
«КЛАРА (мысли, thoughtful)»; no speaker → CLARA, thought). Lines whose text has {param} get template_ru/en and params.
An ID that zone 1 already owns (slice-01-spec) keeps the zone-1 text; a different zone-2 text is reported as a conflict.
A UI key that strings.yaml already defines keeps its zone-1 text; a difference is reported.

Zone 3: docs/levels/slice-03-texts.md the same way → game/data/lines/lines_zone3.yaml, game/data/ui/strings_zone3.yaml
        (IDs and keys that zones 1–2 already own are skipped and reported if the text differs).

Usage:
    python3 game/tools/sync_lines_from_spec.py            # rewrite the YAML
    python3 game/tools/sync_lines_from_spec.py --dry-run  # only print what would change (per zone)
    python3 game/tools/sync_lines_from_spec.py --zone 1   # only zone 1 (as before zone 2)
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SPEC = ROOT / "docs" / "levels" / "slice-01-spec.md"
TEXTS2 = ROOT / "docs" / "levels" / "slice-02-texts.md"
TEXTS3 = ROOT / "docs" / "levels" / "slice-03-texts.md"
LINES = ROOT / "game" / "data" / "lines" / "lines_ru_en.yaml"
STRINGS = ROOT / "game" / "data" / "ui" / "strings.yaml"
ID_RE = re.compile(r"^`?\**((?:DLG|FB|LOGIC|HINT|REACT)-[A-Z0-9-]+)\**`?$")
KEY_RE = re.compile(r"^`?([A-Za-z][A-Za-z0-9_]*(?:[.-][A-Za-z0-9_]+)+)`?$")
RU_RE = re.compile(r"^«(.*)»(?:\s*\(.*\))?$", re.S)
EN_RE = re.compile(r'^"(.*)"(?:\s*\(.*\))?$', re.S)
PARAM_RE = re.compile(r"\{([a-z_]+)\}")
FIELD_ORDER = ("line_id", "speaker_id", "emotion", "style", "status", "params",
               "template_ru", "template_en", "text_ru", "text_en", "audio_ru", "audio_en", "note")
SPEAKERS = {"МАРТА": "MARTHA", "ВЕРОНИКА": "VERONICA", "ФЕЛИКС": "FELIX", "ЮЛИАН": "JULIAN", "КЛАРА": "CLARA",
            "ТАРН": "TARN", "ГОЛОС ЗА ДВЕРЬЮ": "IDA"}
EMOTIONS = ("calm", "thoughtful", "surprised", "neutral", "guarded", "upset", "smile", "angry")
HEADER = """\
# Все реплики, мысли, подсказки, показ логики и реакции на ошибку (решение №11).
# Поля: line_id, speaker_id, emotion, style (speech / thought / letter), status, text_ru, text_en, audio_ru, audio_en.
# status: approved (сценарист, spec v1.1), test, draft, needed.
# text_en: null → в сборке на EN показывается RU с пометкой [EN]. text_ru: null → [TEXT NEEDED: <id>].
#
# КАНОН ТЕКСТОВ — docs/levels/slice-01-spec.md, разделы 4 и 7.3 (зона 1) и docs/levels/slice-02-texts.md (зона 2).
#   Тексты сюда переносит   python3 game/tools/sync_lines_from_spec.py
# Здесь правьте только служебные поля (говорящий, эмоция, стиль, аудио, template_ru/en для реплик-шаблонов,
# где значения зависят от уровня) — тексты text_ru/text_en перезапишутся из спецификации.
"""


def section(text: str, start: str, end: str) -> str:
    a = text.index(start)
    b = text.index(end, a)
    return text[a:b]


def _cells(raw: str) -> list[str]:
    return [c.strip() for c in raw.strip().strip("|").split("|")]


def parse_rows(block: str) -> dict[str, tuple[str, str]]:
    return {k: (v[0], v[1]) for k, v in parse_rows_ctx(block).items()}


def parse_rows_ctx(block: str) -> dict[str, tuple[str, str, str]]:
    """Line rows: {id: (ru, en, context)} — context is the cell right after the ID (zone 2 «Контекст»)."""
    found: dict[str, tuple[str, str, str]] = {}
    for raw in block.splitlines():
        if not raw.startswith("|"):
            continue
        cells = _cells(raw)
        line_id = None
        id_at = -1
        for i, c in enumerate(cells):
            m = ID_RE.match(c)
            if m:
                line_id = m.group(1)
                id_at = i
                break
        if not line_id:
            continue
        ru = en = None
        for i, c in enumerate(cells):
            m = RU_RE.match(c)
            if m and ru is None:
                ru = m.group(1)
                for c2 in cells[i + 1:]:
                    m2 = EN_RE.match(c2)
                    if m2:
                        en = m2.group(1)
                        break
                break
        if ru is not None:
            ctx = cells[id_at + 1] if id_at + 1 < len(cells) else ""
            ru = re.sub(r"\s*\[(?:ТЕСТ|TEST)\]", "", ru)
            en = re.sub(r"\s*\[(?:ТЕСТ|TEST)\]", "", en) if en is not None else None
            found[line_id] = (ru, en, ctx)
    return found


def parse_letter(block: str) -> tuple[str, str]:
    """DLG-INTRO-001: two-column table RU | EN right after its heading."""
    start = block.index("**DLG-INTRO-001**")
    ru_lines, en_lines = [], []
    for raw in block[start:].splitlines()[1:]:
        if raw.startswith("| RU") or raw.startswith("|---"):
            continue
        if not raw.startswith("|"):
            if ru_lines:
                break
            continue
        cells = _cells(raw)
        if len(cells) >= 2:
            ru_lines.append(cells[0])
            en_lines.append(cells[1])
    return "\n".join(ru_lines), "\n".join(en_lines)


# ---------------------------------------------------------------- zone 1

def zone1_lines() -> dict[str, tuple[str, str]]:
    spec = SPEC.read_text(encoding="utf-8")
    sec4 = section(spec, "## 4. Диалоги и реплики среза", "## 5. Головоломки среза")
    sec73 = section(spec, "### 7.3. Подсказки", "## 8. Данные для программиста")
    texts = parse_rows(sec4)
    texts.update(parse_rows(sec73))
    texts["DLG-INTRO-001"] = parse_letter(sec4)
    return texts


# ---------------------------------------------------------------- zone 2

def zone2_lines() -> dict[str, tuple[str, str, str]]:
    """Every line table of slice-02-texts.md (sections 1–10), with the context cell. Rows marked LEGACY in the context
    (texts 10.9: kept until the programmer switched the graph and the screens — done in v2.0) are dropped."""
    text = TEXTS2.read_text(encoding="utf-8")
    body = section(text, "## 1. Вход в дом", "## 11. Строки интерфейса")
    return {k: v for k, v in parse_rows_ctx(body).items() if not v[2].strip().startswith("LEGACY")}


def zone2_legacy() -> set[str]:
    """IDs the writer marked LEGACY (lines 10.9 and keys 11.2): removed from the data after the v2.0 switch."""
    text = TEXTS2.read_text(encoding="utf-8")
    body = section(text, "## 1. Вход в дом", "## 11. Строки интерфейса")
    out = {k for k, v in parse_rows_ctx(body).items() if v[2].strip().startswith("LEGACY")}
    for raw in text.splitlines():
        cells = _cells(raw) if raw.startswith("|") else []
        if len(cells) >= 4 and cells[1].startswith("LEGACY"):
            m = KEY_RE.match(cells[0])
            if m:
                out.add(m.group(1))
    return out


def _key_tables(text: str):
    """Rows of tables whose header starts with «Ключ»: (key, ru, en)."""
    in_key_table = False
    for raw in text.splitlines():
        if not raw.startswith("|"):
            in_key_table = False
            continue
        cells = _cells(raw)
        if cells and cells[0] == "Ключ":
            in_key_table = True
            continue
        if not in_key_table or set(cells[0]) <= {"-", ":"}:
            continue
        m = KEY_RE.match(cells[0])
        if not m or len(cells) < 4:
            continue
        yield m.group(1), cells[2], cells[3]


def _ledger_hard(ru_hint: str, en_hint: str, base: tuple[str, str]) -> tuple[str, str]:
    """doc.ledger.hard is written as «как Н; после «X» — «Y»; …»: build the page from the normal one."""
    out = []
    for hint, page, q in ((ru_hint, base[0], ("«", "»")), (en_hint, base[1], ('"', '"'))):
        rows = page.split("\\n")
        pat = re.compile(re.escape(q[0]) + r"([^" + re.escape(q[1]) + r"]+)" + re.escape(q[1]) + r"\s*—\s*"
                         + re.escape(q[0]) + r"([^" + re.escape(q[1]) + r"]+)" + re.escape(q[1]))
        for after, row in pat.findall(hint):
            for i, r in enumerate(rows):
                if r.startswith(after):
                    rows.insert(i + 1, row)
                    break
        out.append("\\n".join(rows))
    return out[0], out[1]


TEST_MARK = re.compile(r"\s*\[(?:ТЕСТ|TEST)\]")   # the writer's [ТЕСТ] marks a test value; the player never sees it


def zone2_strings() -> dict[str, tuple[str, str]]:
    text = TEXTS2.read_text(encoding="utf-8")
    out: dict[str, tuple[str, str]] = {}
    legacy = zone2_legacy()
    for key, ru, en in _key_tables(text):
        if key in legacy:
            continue                      # LEGACY 11.2 — the old board's keys, gone with the v2.0 screens
        out[key] = (TEST_MARK.sub("", ru), TEST_MARK.sub("", en))
    h = out.get("doc.ledger.hard")
    if h and h[0].startswith("как Н") and "doc.ledger.normal" in out:
        out["doc.ledger.hard"] = _ledger_hard(h[0], h[1], out["doc.ledger.normal"])
    return out


def meta_from_context(ctx: str) -> dict:
    """speaker_id / emotion / style from the «Контекст» cell of a zone-2 table."""
    sp = "CLARA"
    best = None
    for ru, sid in SPEAKERS.items():
        i = ctx.find(ru)
        if i >= 0 and (best is None or i < best):
            best, sp = i, sid
    tail = ctx[best:] if best is not None else ctx
    emotion = None
    for em in EMOTIONS:
        if re.search(rf"\b{em}\b", tail if best is not None else ctx):
            emotion = em
            break
    thought = sp == "CLARA" and (best is None or "мысли" in tail.split(")")[0])
    meta = {"speaker_id": sp, "style": "thought" if thought else "speech"}
    if emotion:
        meta["emotion"] = emotion
    return meta


# ---------------------------------------------------------------- writing

def dump_entry(entry: dict) -> str:
    ordered = {k: entry[k] for k in FIELD_ORDER if k in entry}
    ordered.update({k: v for k, v in entry.items() if k not in ordered})
    text = yaml.safe_dump([ordered], allow_unicode=True, sort_keys=False, width=1000)
    return text


def _set_text(e: dict, ru: str, en: str | None) -> bool:
    changed = e.get("text_ru") != ru or e.get("text_en") != en
    e["text_ru"], e["text_en"] = ru, en
    e["status"] = "approved"
    e.pop("note", None)  # notes were "text needed" reminders; the text is now canonical
    params = sorted(set(PARAM_RE.findall(ru)) | set(PARAM_RE.findall(en or "")))
    if params:
        e.setdefault("params", params)
        e.setdefault("template_ru", ru)
        if en is not None:
            e.setdefault("template_en", en)
        if e.get("template_ru") != ru and "{" in ru:
            e["template_ru"] = ru
            changed = True
        if en is not None and e.get("template_en") != en and "{" in en:
            e["template_en"] = en
            changed = True
    elif any(k in e for k in ("params", "template_ru", "template_en")):
        # the spec text has no {param} any more: a stale template would override the new text on screen
        for k in ("params", "template_ru", "template_en"):
            e.pop(k, None)
        changed = True
    return changed


LINES2 = ROOT / "game" / "data" / "lines" / "lines_zone2.yaml"
STRINGS2 = ROOT / "game" / "data" / "ui" / "strings_zone2.yaml"
HEADER2 = """\
# Реплики зоны 2 «Дом, первый этаж, акт I». GENERATED: python3 game/tools/sync_lines_from_spec.py
# КАНОН ТЕКСТОВ — docs/levels/slice-02-texts.md (таблицы «ID | Контекст | RU | EN»). text_ru / text_en / template_*
# перезаписываются оттуда; служебные поля (speaker_id, emotion, style, params, audio) здесь можно править — они
# сохраняются. Новые ID получают говорящего и эмоцию из столбца «Контекст». Формат записи — как lines_ru_en.yaml.
"""
HEADER_S2 = """\
# Строки интерфейса и документы зоны 2. GENERATED: python3 game/tools/sync_lines_from_spec.py — не править руками.
# КАНОН — docs/levels/slice-02-texts.md (таблицы «Ключ | Где | RU | EN»; перевод строки — \\n).
# data_build.py читает ui/strings.yaml + ui/strings_*.yaml; ключ заглушки (*_stub.yaml), уже определённый здесь,
# заглушкой не перекрывается (предупреждение).
"""


def _write_lines(path: Path, header: str, entries: list[dict]) -> None:
    out = [header, "lines:\n"]
    for e in entries:
        out.append("  " + dump_entry(e).replace("\n", "\n  ").rstrip() + "\n")
    path.write_text("".join(out), encoding="utf-8")


def sync_lines(zones: set[str], dry: bool) -> int:
    data = yaml.safe_load(LINES.read_text(encoding="utf-8"))
    entries = data["lines"]
    index = {e["line_id"]: e for e in entries}
    z1 = zone1_lines()
    z2 = zone2_lines() if "2" in zones and TEXTS2.exists() else {}
    old2 = (yaml.safe_load(LINES2.read_text(encoding="utf-8")) or {}).get("lines", []) if LINES2.exists() else []
    index2 = {e["line_id"]: e for e in old2}
    rc = 0
    if "1" in zones:
        changed, added = [], []
        for line_id, (ru, en) in z1.items():
            e = index.get(line_id)
            if e is None:
                e = {"line_id": line_id, "speaker_id": "CLARA", "style": "thought", "status": "approved",
                     "text_ru": ru, "text_en": en, "audio_ru": None, "audio_en": None}
                entries.append(e)
                index[line_id] = e
                added.append(line_id)
                continue
            if e.get("text_ru") != ru or e.get("text_en") != en:
                changed.append(line_id)
            e["text_ru"], e["text_en"] = ru, en
            e["status"] = "approved"
            e.pop("note", None)
        missing = sorted(set(index) - set(z1))
        print(f"zone 1 (slice-01-spec → lines_ru_en.yaml): {len(z1)} lines; changed {len(changed)}, added {len(added)}; "
              f"in YAML but not in spec: {len(missing)}")
        if added:
            print("  added (check speaker/style):", ", ".join(added))
        if missing:
            print("  not in spec (kept as is):", ", ".join(missing))
        if (changed or added) and not dry:
            # zone 1 changed: the whole file is rewritten from the data, as before zone 2 (hand comments are lost)
            out = [HEADER, "lines:\n"]
            for e in entries:
                out.append("  " + dump_entry(e).replace("\n", "\n  ").rstrip() + "\n")
            LINES.write_text("".join(out), encoding="utf-8")
            print(f"wrote {LINES.relative_to(ROOT)}")
    if z2:
        changed, added, conflicts = [], [], []
        out2: list[dict] = []
        for line_id, (ru, en, ctx) in z2.items():
            if line_id in z1 or line_id in index:
                if line_id in z1 and z1[line_id] != (ru, en):
                    conflicts.append(line_id)
                continue
            e = index2.get(line_id)
            if e is None:
                e = {"line_id": line_id, **meta_from_context(ctx), "status": "approved",
                     "text_ru": None, "text_en": None, "audio_ru": None, "audio_en": None}
                _set_text(e, ru, en)
                added.append(line_id)
            elif _set_text(e, ru, en):
                changed.append(line_id)
            out2.append(e)
        legacy = zone2_legacy()
        gone = [e for e in old2 if e["line_id"] not in z2 and e["line_id"] not in legacy]
        dropped = [e["line_id"] for e in old2 if e["line_id"] in legacy]
        if dropped:
            print("  LEGACY dropped (v2.0 graph and screens switched):", ", ".join(dropped))
            changed.extend(dropped)
        out2.extend(gone)
        print(f"zone 2 (slice-02-texts → lines_zone2.yaml): {len(z2)} lines; changed {len(changed)}, "
              f"added {len(added)}, zone-1 IDs repeated: {sum(1 for k in z2 if k in z1 or k in index)}")
        if changed:
            print("  changed:", ", ".join(changed))
        if gone:
            print("  no longer in the texts (kept, check):", ", ".join(e["line_id"] for e in gone))
        if conflicts:
            print("  CONFLICT (zone 1 text kept; writer to align):", ", ".join(conflicts))
        if not dry and (changed or added or not LINES2.exists()):
            _write_lines(LINES2, HEADER2, out2)
            print(f"wrote {LINES2.relative_to(ROOT)}")
    return rc


def _yaml_str(s: str) -> str:
    return '"' + s.replace("\\n", "\n").replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def sync_strings(dry: bool) -> int:
    if not TEXTS2.exists():
        return 0
    z2 = zone2_strings()
    base = (yaml.safe_load(STRINGS.read_text(encoding="utf-8")) or {}).get("strings", {})
    old = (yaml.safe_load(STRINGS2.read_text(encoding="utf-8")) or {}).get("strings", {}) if STRINGS2.exists() else {}
    block, kept, differ, changed = [], [], [], []
    for key, (ru, en) in z2.items():
        ru_t, en_t = ru.replace("\\n", "\n"), en.replace("\\n", "\n")
        if key in base:
            if base[key].get("ru") != ru_t or base[key].get("en") != en_t:
                differ.append(key)
            kept.append(key)
            continue
        if old.get(key) != {"ru": ru_t, "en": en_t}:
            changed.append(key)
        pad = max(1, 24 - len(key) - 1)
        block.append(f"  {key}:{' ' * pad}{{ ru: {_yaml_str(ru)}, en: {_yaml_str(en)} }}")
    print(f"zone 2 UI strings (slice-02-texts → strings_zone2.yaml): {len(z2)} keys; written {len(block)} "
          f"(new or changed {len(changed)}); already in strings.yaml {len(kept)}")
    if differ:
        print("  in strings.yaml with another text (kept there):", ", ".join(differ))
    removed = [k for k in old if k not in z2]          # keys gone from the texts (LEGACY 11.2) leave the file too
    if removed:
        print("  removed (no longer in the texts):", ", ".join(removed))
    if dry or (not changed and not removed and STRINGS2.exists()):
        return 0
    out = HEADER_S2 + "strings:\n" + "\n".join(block) + "\n"
    parsed = yaml.safe_load(out)["strings"]   # must stay valid and give back the same texts
    for key, (ru, en) in z2.items():
        if key in parsed and parsed[key] != {"ru": ru.replace("\\n", "\n"), "en": en.replace("\\n", "\n")}:
            raise SystemExit(f"strings_zone2: {key} does not round-trip")
    STRINGS2.write_text(out, encoding="utf-8")
    print(f"wrote {STRINGS2.relative_to(ROOT)}")
    return 0


# ---------------------------------------------------------------- zone 3

LINES3 = ROOT / "game" / "data" / "lines" / "lines_zone3.yaml"
STRINGS3 = ROOT / "game" / "data" / "ui" / "strings_zone3.yaml"
HEADER3 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 3 «Вечер дня 1: библиотека, галерея, Юлиан»") \
    .replace("slice-02-texts.md", "slice-03-texts.md")
HEADER_S3 = HEADER_S2.replace("зоны 2", "зоны 3").replace("slice-02-texts.md", "slice-03-texts.md")


def zone3_lines() -> dict[str, tuple[str, str, str]]:
    """Every line table of slice-03-texts.md (sections 1–12). DLG-SUP-001 is a sound without a line («—»): the
    subtitle is the key sfx.supper_bell (texts 6.4), so it is not a line."""
    text = TEXTS3.read_text(encoding="utf-8")
    body = section(text, "## 1. Вход и вечер", "## 13. Строки интерфейса")
    return parse_rows_ctx(body)


def zone3_strings() -> dict[str, tuple[str, str]]:
    text = TEXTS3.read_text(encoding="utf-8")
    return {k: (TEST_MARK.sub("", ru), TEST_MARK.sub("", en)) for k, ru, en in _key_tables(text)}


def sync_zone3(dry: bool) -> int:
    if not TEXTS3.exists():
        return 0
    z3 = zone3_lines()
    owned: dict[str, tuple] = {}
    for path in (LINES, LINES2):
        for e in (yaml.safe_load(path.read_text(encoding="utf-8")) or {}).get("lines", []) if path.exists() else []:
            owned[e["line_id"]] = (e.get("text_ru"), e.get("text_en"))
    old3 = (yaml.safe_load(LINES3.read_text(encoding="utf-8")) or {}).get("lines", []) if LINES3.exists() else []
    index3 = {e["line_id"]: e for e in old3}
    changed, added, repeated = [], [], []
    out3: list[dict] = []
    for line_id, (ru, en, ctx) in z3.items():
        if line_id in owned:
            if owned[line_id] != (ru, en):
                repeated.append(line_id)
            continue
        e = index3.get(line_id)
        if e is None:
            e = {"line_id": line_id, **meta_from_context(ctx), "status": "approved",
                 "text_ru": None, "text_en": None, "audio_ru": None, "audio_en": None}
            _set_text(e, ru, en)
            added.append(line_id)
        elif _set_text(e, ru, en):
            changed.append(line_id)
        out3.append(e)
    gone = [e for e in old3 if e["line_id"] not in z3]
    out3.extend(gone)
    print(f"zone 3 (slice-03-texts → lines_zone3.yaml): {len(z3)} lines; changed {len(changed)}, added {len(added)}")
    if repeated:
        print("  ID of zones 1–2 with another text (zone 1–2 text kept; writer to align):", ", ".join(repeated))
    if gone:
        print("  no longer in the texts (kept, check):", ", ".join(e["line_id"] for e in gone))
    if not dry and (changed or added or not LINES3.exists()):
        _write_lines(LINES3, HEADER3, out3)
        print(f"wrote {LINES3.relative_to(ROOT)}")
    # UI strings
    z3s = zone3_strings()
    base = dict((yaml.safe_load(STRINGS.read_text(encoding="utf-8")) or {}).get("strings", {}))
    if STRINGS2.exists():
        base.update((yaml.safe_load(STRINGS2.read_text(encoding="utf-8")) or {}).get("strings", {}))
    old = (yaml.safe_load(STRINGS3.read_text(encoding="utf-8")) or {}).get("strings", {}) if STRINGS3.exists() else {}
    block, differ, changed_s = [], [], []
    for key, (ru, en) in z3s.items():
        ru_t, en_t = ru.replace("\\n", "\n"), en.replace("\\n", "\n")
        if key in base:
            if base[key].get("ru") != ru_t or base[key].get("en") != en_t:
                differ.append(key)
            continue
        if old.get(key) != {"ru": ru_t, "en": en_t}:
            changed_s.append(key)
        pad = max(1, 24 - len(key) - 1)
        block.append(f"  {key}:{' ' * pad}{{ ru: {_yaml_str(ru)}, en: {_yaml_str(en)} }}")
    removed = [k for k in old if k not in z3s]
    print(f"zone 3 UI strings (slice-03-texts → strings_zone3.yaml): {len(z3s)} keys; written {len(block)} "
          f"(new or changed {len(changed_s)})")
    if differ:
        print("  key of zones 1–2 with another text (kept there; writer to align):", ", ".join(differ))
    if dry or (not changed_s and not removed and STRINGS3.exists()):
        return 0
    out = HEADER_S3 + "strings:\n" + "\n".join(block) + "\n"
    parsed = yaml.safe_load(out)["strings"]
    for key, (ru, en) in z3s.items():
        if key in parsed and parsed[key] != {"ru": ru.replace("\\n", "\n"), "en": en.replace("\\n", "\n")}:
            raise SystemExit(f"strings_zone3: {key} does not round-trip")
    STRINGS3.write_text(out, encoding="utf-8")
    print(f"wrote {STRINGS3.relative_to(ROOT)}")
    return 0


def canon_line_ids() -> set[str]:
    """Approved line IDs of all zones (data_build.check_lines_against_spec)."""
    ids = set(zone1_lines())
    if TEXTS2.exists():
        ids |= set(zone2_lines())
    if TEXTS3.exists():
        ids |= set(zone3_lines())
    return ids


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--zone", choices=("1", "2", "3", "all"), default="all")
    args = ap.parse_args()
    zones = {"1", "2", "3"} if args.zone == "all" else {args.zone}
    rc = sync_lines(zones - {"3"}, args.dry_run) if zones - {"3"} else 0
    if "2" in zones:
        rc = rc or sync_strings(args.dry_run)
    if "3" in zones:
        rc = rc or sync_zone3(args.dry_run)
    return rc


if __name__ == "__main__":
    sys.exit(main())
