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
Zone 4: docs/levels/slice-04-texts.md («## 1. Ужин» … «## 13. Строки интерфейса») → lines_zone4.yaml,
        strings_zone4.yaml (zones 1–3 own their IDs and keys). First run: `--zone 4`; after that «all» includes it.
Zone 5 / 6 / 7 / 8: slice-05…08-texts.md the same way (zones 6–8: «## 1. Вход» … «## 11. Строки интерфейса»).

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
            "ТАРН": "TARN", "ГОЛОС ЗА ДВЕРЬЮ": "IDA", "ДОКТОР": "DOCTOR", "ИДА": "IDA",
            "ХАЛЬД": "HALD"}                              # zone 11 (decision 81): inspector Hald on the phone
EMOTIONS = ("calm", "thoughtful", "surprised", "neutral", "guarded", "upset", "smile", "angry", "sad")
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
    """Rows of tables whose header starts with «Ключ»: (key, ru, en). The usual table is «Ключ | Контекст | RU | EN»;
    a table headed «Ключ | RU | EN» (zone 5 texts 7.2) has no context column — the columns are taken by the header."""
    in_key_table = False
    ru_i, en_i = 2, 3
    for raw in text.splitlines():
        if not raw.startswith("|"):
            in_key_table = False
            continue
        cells = _cells(raw)
        if cells and cells[0] == "Ключ":
            in_key_table = True
            ru_i, en_i = (1, 2) if cells[1:3] == ["RU", "EN"] else (2, 3)
            continue
        if not in_key_table or set(cells[0]) <= {"-", ":"}:
            continue
        m = KEY_RE.match(cells[0])
        if not m or len(cells) <= en_i:
            continue
        yield m.group(1), cells[ru_i], cells[en_i]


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


# ---------------------------------------------------------------- zones 3, 4 (one routine)

LINES3 = ROOT / "game" / "data" / "lines" / "lines_zone3.yaml"
STRINGS3 = ROOT / "game" / "data" / "ui" / "strings_zone3.yaml"
HEADER3 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 3 «Вечер дня 1: библиотека, галерея, Юлиан»") \
    .replace("slice-02-texts.md", "slice-03-texts.md")
HEADER_S3 = HEADER_S2.replace("зоны 2", "зоны 3").replace("slice-02-texts.md", "slice-03-texts.md")
TEXTS4 = ROOT / "docs" / "levels" / "slice-04-texts.md"
LINES4 = ROOT / "game" / "data" / "lines" / "lines_zone4.yaml"
STRINGS4 = ROOT / "game" / "data" / "ui" / "strings_zone4.yaml"
HEADER4 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 4 «Ужин, доктор, ночь 1»") \
    .replace("slice-02-texts.md", "slice-04-texts.md")
HEADER_S4 = HEADER_S2.replace("зоны 2", "зоны 4").replace("slice-02-texts.md", "slice-04-texts.md")
TEXTS5 = ROOT / "docs" / "levels" / "slice-05-texts.md"
LINES5 = ROOT / "game" / "data" / "lines" / "lines_zone5.yaml"
STRINGS5 = ROOT / "game" / "data" / "ui" / "strings_zone5.yaml"
HEADER5 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 5 «Утро дня 2: мастерская, солнечные часы, часовня»") \
    .replace("slice-02-texts.md", "slice-05-texts.md")
HEADER_S5 = HEADER_S2.replace("зоны 2", "зоны 5").replace("slice-02-texts.md", "slice-05-texts.md")
TEXTS6 = ROOT / "docs" / "levels" / "slice-06-texts.md"
LINES6 = ROOT / "game" / "data" / "lines" / "lines_zone6.yaml"
STRINGS6 = ROOT / "game" / "data" / "ui" / "strings_zone6.yaml"
HEADER6 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 6 «День 2 после обеда: комната Иды, шкаф чертежей, признание»") \
    .replace("slice-02-texts.md", "slice-06-texts.md")
HEADER_S6 = HEADER_S2.replace("зоны 2", "зоны 6").replace("slice-02-texts.md", "slice-06-texts.md")
TEXTS7 = ROOT / "docs" / "levels" / "slice-07-texts.md"
LINES7 = ROOT / "game" / "data" / "lines" / "lines_zone7.yaml"
STRINGS7 = ROOT / "game" / "data" / "ui" / "strings_zone7.yaml"
HEADER7 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 7 «День 2, ближе к вечеру: привратник, лодочный сарай, архив»") \
    .replace("slice-02-texts.md", "slice-07-texts.md")
HEADER_S7 = HEADER_S2.replace("зоны 2", "зоны 7").replace("slice-02-texts.md", "slice-07-texts.md")
TEXTS8 = ROOT / "docs" / "levels" / "slice-08-texts.md"
LINES8 = ROOT / "game" / "data" / "lines" / "lines_zone8.yaml"
STRINGS8 = ROOT / "game" / "data" / "ui" / "strings_zone8.yaml"
HEADER8 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 8 «Вечер дня 2: „Полночь“, кабинет секретаря, музыкальный салон»") \
    .replace("slice-02-texts.md", "slice-08-texts.md")
HEADER_S8 = HEADER_S2.replace("зоны 2", "зоны 8").replace("slice-02-texts.md", "slice-08-texts.md")
TEXTS9 = ROOT / "docs" / "levels" / "slice-09-texts.md"
LINES9 = ROOT / "game" / "data" / "lines" / "lines_zone9.yaml"
STRINGS9 = ROOT / "game" / "data" / "ui" / "strings_zone9.yaml"
HEADER9 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 9 «Поздний вечер дня 2: детская, будуар, „Ночь 2“»") \
    .replace("slice-02-texts.md", "slice-09-texts.md")
HEADER_S9 = HEADER_S2.replace("зоны 2", "зоны 9").replace("slice-02-texts.md", "slice-09-texts.md")
TEXTS10 = ROOT / "docs" / "levels" / "slice-10-texts.md"
LINES10 = ROOT / "game" / "data" / "lines" / "lines_zone10.yaml"
STRINGS10 = ROOT / "game" / "data" / "ui" / "strings_zone10.yaml"
HEADER10 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»", "зоны 10 «Утро дня 3: погреб, котельная, вход в ходы»") \
    .replace("slice-02-texts.md", "slice-10-texts.md")
HEADER_S10 = HEADER_S2.replace("зоны 2", "зоны 10").replace("slice-02-texts.md", "slice-10-texts.md")
TEXTS11 = ROOT / "docs" / "levels" / "slice-11-texts.md"
LINES11 = ROOT / "game" / "data" / "lines" / "lines_zone11.yaml"
STRINGS11 = ROOT / "game" / "data" / "ui" / "strings_zone11.yaml"
HEADER11 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»",
                           "зоны 11 «День 3, после обеда: ходы, лента ворот, рассадка, звонок Хальд»") \
    .replace("slice-02-texts.md", "slice-11-texts.md")
HEADER_S11 = HEADER_S2.replace("зоны 2", "зоны 11").replace("slice-02-texts.md", "slice-11-texts.md")
TEXTS12 = ROOT / "docs" / "levels" / "slice-12-texts.md"
LINES12 = ROOT / "game" / "data" / "lines" / "lines_zone12.yaml"
STRINGS12 = ROOT / "game" / "data" / "ui" / "strings_zone12.yaml"
HEADER12 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»",
                           "зоны 12 «Башня: Тихая камера и механизм»") \
    .replace("slice-02-texts.md", "slice-12-texts.md")
HEADER_S12 = HEADER_S2.replace("зоны 2", "зоны 12").replace("slice-02-texts.md", "slice-12-texts.md")
TEXTS13 = ROOT / "docs" / "levels" / "slice-13-texts.md"
LINES13 = ROOT / "game" / "data" / "lines" / "lines_zone13.yaml"
STRINGS13 = ROOT / "game" / "data" / "ui" / "strings_zone13.yaml"
HEADER13 = HEADER2.replace("зоны 2 «Дом, первый этаж, акт I»",
                           "зоны 13 «Обсерватория и обвинение» (финал) и эпилога") \
    .replace("slice-02-texts.md", "slice-13-texts.md")
HEADER_S13 = HEADER_S2.replace("зоны 2", "зоны 13").replace("slice-02-texts.md", "slice-13-texts.md")

# Zone n ≥ 3: texts file, the body with the line tables (from the first section to «## 13. Строки интерфейса»),
# output files, headers. The earlier zones' files own their IDs and keys (a repeat is skipped and reported).
LATER_ZONES = {
    "3": {"texts": TEXTS3, "first": "## 1. Вход и вечер", "lines": LINES3, "strings": STRINGS3,
          "header": HEADER3, "header_s": HEADER_S3, "title": "slice-03-texts"},
    "4": {"texts": TEXTS4, "first": "## 1. Ужин", "lines": LINES4, "strings": STRINGS4,
          "header": HEADER4, "header_s": HEADER_S4, "title": "slice-04-texts"},
    # zone 5: the line tables end at «## 10. Строки интерфейса» (texts v0.1)
    "5": {"texts": TEXTS5, "first": "## 1. Утро", "end": "## 10. Строки интерфейса", "lines": LINES5,
          "strings": STRINGS5, "header": HEADER5, "header_s": HEADER_S5, "title": "slice-05-texts"},
    # zone 6: the line tables are sections 1–10, «## 11. Строки интерфейса» ends them (texts v0.1, 0 «Программисту»)
    "6": {"texts": TEXTS6, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES6,
          "strings": STRINGS6, "header": HEADER6, "header_s": HEADER_S6, "title": "slice-06-texts"},
    # zone 7: the same — sections 1–10, «## 11. Строки интерфейса» ends them (texts v0.2, 0 «Программисту (sync)»)
    "7": {"texts": TEXTS7, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES7,
          "strings": STRINGS7, "header": HEADER7, "header_s": HEADER_S7, "title": "slice-07-texts"},
    # zone 8: the same as zone 7 (texts v0.1, 0 «Программисту (sync)»)
    "8": {"texts": TEXTS8, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES8,
          "strings": STRINGS8, "header": HEADER8, "header_s": HEADER_S8, "title": "slice-08-texts"},
    # zone 9: the same as zones 7–8 (texts v0.1, 0 «Программисту (sync)», 13 п. 13)
    "9": {"texts": TEXTS9, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES9,
          "strings": STRINGS9, "header": HEADER9, "header_s": HEADER_S9, "title": "slice-09-texts"},
    # zone 10: the same (texts v0.1, spec 14.3 C: «## 1. Вход» … «## 11. Строки интерфейса»)
    "10": {"texts": TEXTS10, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES10,
           "strings": STRINGS10, "header": HEADER10, "header_s": HEADER_S10, "title": "slice-10-texts"},
    # zone 11: the same (texts v0.1, spec v0.2 14.3 D: «## 1. Вход» … «## 11. Строки интерфейса»)
    "11": {"texts": TEXTS11, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES11,
           "strings": STRINGS11, "header": HEADER11, "header_s": HEADER_S11, "title": "slice-11-texts"},
    # zone 12: the same (texts v0.1, 0 and 13 п. 13: «## 1. Вход» … «## 11. Строки интерфейса»)
    "12": {"texts": TEXTS12, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES12,
           "strings": STRINGS12, "header": HEADER12, "header_s": HEADER_S12, "title": "slice-12-texts"},
    # zone 13 (the finale and the epilogue): the same (texts v0.1, 0 «Программисту (sync)», 13 п. 10)
    "13": {"texts": TEXTS13, "first": "## 1. Вход", "end": "## 11. Строки интерфейса", "lines": LINES13,
           "strings": STRINGS13, "header": HEADER13, "header_s": HEADER_S13, "title": "slice-13-texts"},
}


def _zkey(z: str) -> int:
    """Zones in number order: «10» comes after «9» (the keys are strings)."""
    return int(z)


def _zone_body(z: str) -> str:
    text = LATER_ZONES[z]["texts"].read_text(encoding="utf-8")
    # headings at a line start: the texts' own rules (section 0) quote these headings in running text
    return section(text, "\n" + LATER_ZONES[z]["first"], "\n" + LATER_ZONES[z].get("end", "## 13. Строки интерфейса"))


def zone_lines(z: str) -> dict[str, tuple[str, str, str]]:
    """Every line table of the zone's texts (sections 1–12). Zone 3: DLG-SUP-001 is a sound without a line («—»):
    the subtitle is the key sfx.supper_bell (texts 6.4), so it is not a line."""
    return parse_rows_ctx(_zone_body(z))


def zone_strings(z: str) -> dict[str, tuple[str, str]]:
    text = LATER_ZONES[z]["texts"].read_text(encoding="utf-8")
    return {k: (TEST_MARK.sub("", ru), TEST_MARK.sub("", en)) for k, ru, en in _key_tables(text)}


def zone3_lines() -> dict[str, tuple[str, str, str]]:
    return zone_lines("3")


def zone3_strings() -> dict[str, tuple[str, str]]:
    return zone_strings("3")


def _earlier(z: str) -> tuple[list[Path], list[Path]]:
    """Line and string files of the zones before z."""
    lines, strings = [LINES, LINES2], [STRINGS, STRINGS2]
    for k in sorted(LATER_ZONES, key=_zkey):
        if _zkey(k) < _zkey(z):
            lines.append(LATER_ZONES[k]["lines"])
            strings.append(LATER_ZONES[k]["strings"])
    return lines, strings


def sync_zone(z: str, dry: bool, prune: bool = False) -> int:
    cfg = LATER_ZONES[z]
    if not cfg["texts"].exists():
        return 0
    lines_path, strings_path = cfg["lines"], cfg["strings"]
    earlier = f"1–{int(z) - 1}"
    zl = zone_lines(z)
    line_files, string_files = _earlier(z)
    owned: dict[str, tuple] = {}
    for path in line_files:
        for e in (yaml.safe_load(path.read_text(encoding="utf-8")) or {}).get("lines", []) if path.exists() else []:
            owned[e["line_id"]] = (e.get("text_ru"), e.get("text_en"))
    old_l = (yaml.safe_load(lines_path.read_text(encoding="utf-8")) or {}).get("lines", []) \
        if lines_path.exists() else []
    index = {e["line_id"]: e for e in old_l}
    changed, added, repeated = [], [], []
    out: list[dict] = []
    for line_id, (ru, en, ctx) in zl.items():
        if line_id in owned:
            if owned[line_id] != (ru, en):
                repeated.append(line_id)
            continue
        e = index.get(line_id)
        if e is None:
            e = {"line_id": line_id, **meta_from_context(ctx), "status": "approved",
                 "text_ru": None, "text_en": None, "audio_ru": None, "audio_en": None}
            _set_text(e, ru, en)
            added.append(line_id)
        elif _set_text(e, ru, en):
            changed.append(line_id)
        out.append(e)
    gone = [e for e in old_l if e["line_id"] not in zl]
    if not prune:
        out.extend(gone)
    print(f"zone {z} ({cfg['title']} → {lines_path.name}): {len(zl)} lines; changed {len(changed)}, "
          f"added {len(added)}")
    if repeated:
        print(f"  ID of zones {earlier} with another text (zone {earlier} text kept; writer to align):",
              ", ".join(repeated))
    if gone and prune:
        print("  no longer in the texts — removed (--prune, the writer renamed or dropped them):",
              ", ".join(e["line_id"] for e in gone))
    elif gone:
        print("  no longer in the texts (kept, check; --prune removes them):", ", ".join(e["line_id"] for e in gone))
    if not dry and (changed or added or (prune and gone) or not lines_path.exists()):
        _write_lines(lines_path, cfg["header"], out)
        print(f"wrote {lines_path.relative_to(ROOT)}")
    # UI strings
    zs = zone_strings(z)
    base: dict = {}
    for path in string_files:
        if path.exists():
            base.update((yaml.safe_load(path.read_text(encoding="utf-8")) or {}).get("strings", {}))
    old = (yaml.safe_load(strings_path.read_text(encoding="utf-8")) or {}).get("strings", {}) \
        if strings_path.exists() else {}
    block, differ, changed_s = [], [], []
    for key, (ru, en) in zs.items():
        ru_t, en_t = ru.replace("\\n", "\n"), en.replace("\\n", "\n")
        if key in base:
            if base[key].get("ru") != ru_t or base[key].get("en") != en_t:
                differ.append(key)
            continue
        if old.get(key) != {"ru": ru_t, "en": en_t}:
            changed_s.append(key)
        pad = max(1, 24 - len(key) - 1)
        block.append(f"  {key}:{' ' * pad}{{ ru: {_yaml_str(ru)}, en: {_yaml_str(en)} }}")
    removed = [k for k in old if k not in zs]
    print(f"zone {z} UI strings ({cfg['title']} → {strings_path.name}): {len(zs)} keys; written {len(block)} "
          f"(new or changed {len(changed_s)})")
    if differ:
        print(f"  key of zones {earlier} with another text (kept there; writer to align):", ", ".join(differ))
    if dry or (not changed_s and not removed and strings_path.exists()):
        return 0
    text_out = cfg["header_s"] + "strings:\n" + "\n".join(block) + "\n"
    parsed = yaml.safe_load(text_out)["strings"]
    for key, (ru, en) in zs.items():
        if key in parsed and parsed[key] != {"ru": ru.replace("\\n", "\n"), "en": en.replace("\\n", "\n")}:
            raise SystemExit(f"{strings_path.name}: {key} does not round-trip")
    strings_path.write_text(text_out, encoding="utf-8")
    print(f"wrote {strings_path.relative_to(ROOT)}")
    return 0


def sync_zone3(dry: bool) -> int:
    return sync_zone("3", dry)


def canon_line_ids() -> set[str]:
    """Approved line IDs of all zones (data_build.check_lines_against_spec)."""
    ids = set(zone1_lines())
    if TEXTS2.exists():
        ids |= set(zone2_lines())
    for z, cfg in LATER_ZONES.items():
        # zone 4 joins the canon once its lines file exists (the first `--zone 4` run, after spec v0.3)
        if cfg["texts"].exists() and (z == "3" or cfg["lines"].exists()):
            ids |= set(zone_lines(z))
    return ids


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--prune", action="store_true",
                    help="zones 3+: drop lines that are no longer in the zone's texts (a renamed ID), instead of keeping them")
    ap.add_argument("--zone", choices=("1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "all"), default="all")
    args = ap.parse_args()
    # «all» = zones 1–3, and zone 4 only once lines_zone4.yaml exists: the first zone-4 run is an explicit
    # `--zone 4`, after the level designer's spec v0.3 (coordinator, 11.12)
    zones = ({"1", "2", "3"} | ({"4"} if LINES4.exists() else set()) | ({"5"} if LINES5.exists() else set())
              | ({"6"} if LINES6.exists() else set()) | ({"7"} if LINES7.exists() else set())
              | ({"8"} if LINES8.exists() else set()) | ({"9"} if LINES9.exists() else set())
              | ({"10"} if LINES10.exists() else set()) | ({"11"} if LINES11.exists() else set())
              | ({"12"} if LINES12.exists() else set()) | ({"13"} if LINES13.exists() else set())) \
        if args.zone == "all" else {args.zone}
    early = zones - set(LATER_ZONES)
    rc = sync_lines(early, args.dry_run) if early else 0
    if "2" in zones:
        rc = rc or sync_strings(args.dry_run)
    for z in sorted(LATER_ZONES, key=_zkey):
        if z in zones:
            rc = rc or sync_zone(z, args.dry_run, args.prune)
    return rc


if __name__ == "__main__":
    sys.exit(main())
