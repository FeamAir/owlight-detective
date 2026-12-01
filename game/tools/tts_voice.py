#!/usr/bin/env python3
"""Временная озвучка всех реплик среза бесплатным синтезом RHVoice (решение директора: вариант 3, audio-options.md 7.3).

Что делает:
  game/data/lines/*.yaml (lines_ru_en.yaml — зона 1, lines_zone2.yaml — зона 2, …; заготовки *_stub.yaml — нет)
      →  game/assets/audio/voice/{ru,en}/{LINE_ID}.ogg  (одна папка на все зоны: ID реплик уникальны)
  (моно, 24 кГц, Ogg Vorbis q2, громкость по EBU R128: речь −18 LUFS, мысли −21 LUFS, тишина по краям обрезана).
  Игра подхватывает файлы сама: data/audio/sound_map.yaml → voice.auto_path = "voice/{lang}/{id}".

Данные:
  game/data/audio/voice_cast.yaml          кастинг: говорящий → голос RHVoice, темп, высота; поправки для мыслей
  game/data/audio/pronunciation_ru.yaml    ударения и замены RU (применяются перед синтезом)
  game/data/audio/pronunciation_en.yaml    замены EN (Dr → Doctor, время словами)
  game/assets/audio/voice/manifest.json    хеш (текст после замен + голос + настройки) каждого файла

Инкрементально: файл пересобирается, только если изменился его хеш (текст, словарь, голос, настройки кодека)
или файла нет. Файлы реплик, которые больше не озвучиваются (строку удалили, стала зависеть от уровня, сменился
говорящий на «без голоса»), удаляются — но только те, что записаны в манифест этим скриптом.

Что пропускается (с причиной в выводе):
  - говорящего нет в voice_cast.yaml (или speaker_id пустой), стиль из skip_styles (письмо Тарна);
  - текста нет (null / [TEXT NEEDED]);
  - параметры шаблона ({…}) зависят от уровня сложности: один файл на реплику не совпадёт с субтитром
    на других уровнях (LOGIC-GATE-01, LOGIC-GATE-03). Если значение одно на все уровни — подставляется.

Проверка ударений (--check-stress): вывод RHVoice детерминирован, поэтому для каждого многосложного слова
без знака ударения скрипт синтезирует реплику со знаком на каждой гласной по очереди и сравнивает с исходной —
совпадение показывает, куда движок ставит ударение сам. Слова, где ударение задал словарь, помечаются «dict».

Запуск:
  python3 game/tools/tts_voice.py                    # озвучить изменённое
  python3 game/tools/tts_voice.py --dry-run          # что будет сделано, без синтеза
  python3 game/tools/tts_voice.py --force            # пересобрать всё
  python3 game/tools/tts_voice.py --only DLG-INTRO-004 --lang ru
  python3 game/tools/tts_voice.py --check-stress [--words-out FILE]   # отчёт об ударениях RU (без записи файлов)
Нужно: RHVoice-test (apt: rhvoice rhvoice-russian rhvoice-english), ffmpeg с libvorbis, PyYAML.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor

import yaml

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
DATA = os.path.join(GAME, "data")
LINES_DIR = os.path.join(DATA, "lines")
CAST = os.path.join(DATA, "audio", "voice_cast.yaml")
PRON = {"ru": os.path.join(DATA, "audio", "pronunciation_ru.yaml"),
        "en": os.path.join(DATA, "audio", "pronunciation_en.yaml")}
OUT = os.path.join(GAME, "assets", "audio", "voice")
MANIFEST = os.path.join(OUT, "manifest.json")
LANGS = ("ru", "en")
LEVELS = ("easy", "normal", "hard")

PIPELINE = "v1:trim-50dB:pad80/200ms:loudnorm2pass-TP-1.5:mono24k:vorbis-q{q}"
ACC = "́"
VOWELS = "аеёиоуыэюяАЕЁИОУЫЭЮЯ"
WORD_RE = re.compile(r"[А-Яа-яЁё́]+")


# ------------------------------------------------------------------ числа и время словами
RU_UNITS = ["ноль", "один", "два", "три", "четыре", "пять", "шесть", "семь", "восемь", "девять", "десять",
            "одиннадцать", "двенадцать", "тринадцать", "четырнадцать", "пятнадцать", "шестнадцать",
            "семнадцать", "восемнадцать", "девятнадцать"]
RU_TENS = {20: "двадцать", 30: "тридцать", 40: "сорок", 50: "пятьдесят"}
EN_UNITS = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven",
            "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
EN_TENS = {20: "twenty", 30: "thirty", 40: "forty", 50: "fifty"}


def num_words(n: int, lang: str) -> str:
    units, tens, sep = (RU_UNITS, RU_TENS, " ") if lang == "ru" else (EN_UNITS, EN_TENS, "-")
    if n < 20:
        return units[n]
    t, u = divmod(n, 10)
    return tens[t * 10] + (sep + units[u] if u else "")


def time_words(m: re.Match, lang: str) -> str:
    h, mi = int(m.group(1)), int(m.group(2))
    hw = num_words(h, lang)
    if lang == "ru":
        if mi == 0:
            return f"{hw} ноль-ноль"
        return f"{hw} ноль {num_words(mi, lang)}" if mi < 10 else f"{hw} {num_words(mi, lang)}"
    if mi == 0:
        return f"{hw} hundred"
    return f"{hw} oh {num_words(mi, lang)}" if mi < 10 else f"{hw} {num_words(mi, lang)}"


TIME_RE = re.compile(r"\b([01]?\d|2[0-3]):([0-5]\d)\b")


# ------------------------------------------------------------------ словарь произношения
def plus_to_acc(s: str) -> str:
    """'зам+ок' → 'замо́к' (знак «+» ставится ПЕРЕД ударной гласной; в синтез уходит U+0301 после неё)."""
    return re.sub(r"\+([" + VOWELS + "aeiouyAEIOUY])", lambda m: m.group(1) + ACC, s)


def keep_case(src: str, dst: str) -> str:
    return dst[:1].upper() + dst[1:] if src[:1].isupper() else dst


class Pron:
    def __init__(self, lang: str):
        self.lang = lang
        p = PRON[lang]
        d = (yaml.safe_load(open(p, encoding="utf-8")) or {}) if os.path.exists(p) else {}
        self.raw_hash = hashlib.sha256(json.dumps(d, ensure_ascii=False, sort_keys=True).encode()).hexdigest()
        self.lines = {k: [(plus_to_acc(str(r["find"])), plus_to_acc(str(r["to"]))) for r in v]
                      for k, v in (d.get("lines") or {}).items()}
        self.replace = [(plus_to_acc(str(r["find"])), plus_to_acc(str(r["to"]))) for r in d.get("replace") or []]
        self.context = [(re.compile(r["re"]), plus_to_acc(str(r["to"])), r.get("why", ""))
                        for r in d.get("context") or []]
        self.words = {}
        for k, v in (d.get("words") or {}).items():
            self.words[str(k).lower()] = plus_to_acc(str(v))
        self.watch = [str(w).lower() for w in d.get("watch") or []]
        self.used: dict[str, set] = defaultdict(set)   # правило → реплики (для отчёта)

    def apply(self, line_id: str, text: str) -> str:
        t = text
        for a, b in self.lines.get(line_id, []):
            if a not in t:
                print(f"  ! {line_id}: правка «{a}» из pronunciation_{self.lang}.yaml не найдена в тексте", file=sys.stderr)
            t = t.replace(a, b)
            self.used[f"lines:{a}"].add(line_id)
        for a, b in self.replace:
            if a in t:
                t = t.replace(a, b)
                self.used[f"replace:{a}"].add(line_id)
        for rx, to, _ in self.context:
            t2 = rx.sub(to, t)
            if t2 != t:
                self.used[f"context:{rx.pattern}"].add(line_id)
            t = t2
        t = TIME_RE.sub(lambda m: time_words(m, self.lang), t)
        if self.lang == "ru" and self.words:
            def sub(m: re.Match) -> str:
                w = m.group(0)
                if ACC in w:
                    return w
                r = self.words.get(w.lower())
                if r is None:
                    return w
                self.used[f"words:{w.lower()}"].add(line_id)
                return keep_case(w, r)
            t = WORD_RE.sub(sub, t)
        elif self.words:
            for k, v in self.words.items():
                t = re.sub(r"\b" + re.escape(k) + r"\b", v, t, flags=re.IGNORECASE)
        return t


# ------------------------------------------------------------------ выбор реплик
def load_lines() -> list:
    """Все lines/*.yaml, кроме заготовок *_stub.yaml (как data_build.merged_lines): lines_ru_en.yaml первым.
    Повтор ID в двух файлах — ошибка (data_build.py её тоже ловит)."""
    names = sorted((f for f in os.listdir(LINES_DIR) if f.endswith(".yaml") and not f.endswith("_stub.yaml")),
                   key=lambda f: (f != "lines_ru_en.yaml", f))
    out, seen = [], {}
    for name in names:
        for ln in (yaml.safe_load(open(os.path.join(LINES_DIR, name), encoding="utf-8")) or {}).get("lines") or []:
            lid = ln.get("line_id")
            if lid in seen:
                sys.exit(f"{lid}: реплика есть и в {seen[lid]}, и в {name}")
            seen[lid] = name
            out.append(ln)
    return out


def load_values_profile() -> dict:
    sl = yaml.safe_load(open(os.path.join(DATA, "slices", "slice_01.yaml"), encoding="utf-8")) or {}
    prof = str(sl.get("slice", {}).get("debug", {}).get("values_profile", "test"))
    v = yaml.safe_load(open(os.path.join(DATA, "values", f"{prof}.yaml"), encoding="utf-8")) or {}
    if not v and prof != "test":
        v = yaml.safe_load(open(os.path.join(DATA, "values", "test.yaml"), encoding="utf-8")) or {}
    return v


def _find_key(node, key: str, lang: str):
    """Ищет key в словаре значений (рекурсивно). Значение-словарь {ru:…, en:…} разворачивается по языку."""
    if isinstance(node, dict):
        for k, sub in node.items():          # сначала вложенные (logic_words.<lang>.arrival важнее target_time)
            if k in LANGS and k != lang:
                continue
            if k != key:
                r = _find_key(sub, key, lang)
                if r is not None:
                    return r
        if key in node:
            v = node[key]
            if isinstance(v, dict) and lang in v:
                v = v[lang]
            if isinstance(v, (str, int, float)):
                return str(v)
    return None


def resolve_param(values: dict, param: str, lang: str) -> tuple[str | None, str]:
    """Значение параметра шаблона, если оно одно на все уровни. Иначе (None, причина)."""
    found = set()
    for pz, node in values.items():
        if not isinstance(node, dict):
            continue
        base = node.get("all", {}) if isinstance(node.get("all"), dict) else {}
        for lvl in LEVELS:
            merged = dict(base)
            if isinstance(node.get(lvl), dict):
                merged.update(node[lvl])
            r = _find_key(merged, param, lang)
            if r is not None:
                found.add(r)
    if len(found) == 1:
        return found.pop(), ""
    if not found:
        return None, f"значение {{{param}}} не найдено в values"
    return None, f"{{{param}}} зависит от уровня: " + " / ".join(sorted(found))


def select(lines: list, cast: dict, values: dict, langs) -> tuple[list, list]:
    jobs, skipped = [], []
    for ln in lines:
        lid = ln["line_id"]
        spk = ln.get("speaker_id")
        if not spk or spk not in cast["speakers"]:
            skipped.append((lid, "*", f"говорящий {spk or '—'} без голоса"))
            continue
        style = ln.get("style") or "speech"
        if style in cast.get("skip_styles", []):
            skipped.append((lid, "*", f"стиль {style} (без голоса)"))
            continue
        for lang in langs:
            raw = ln.get(f"text_{lang}")
            if raw is None or str(raw).strip() == "" or "TEXT NEEDED" in str(raw):
                skipped.append((lid, lang, "нет текста"))
                continue
            if ln.get(f"template_{lang}"):
                params = re.findall(r"\{(\w+)\}", str(ln[f"template_{lang}"]))
                bad = [resolve_param(values, p, lang)[1] for p in params if resolve_param(values, p, lang)[0] is None]
                if bad:
                    skipped.append((lid, lang, "шаблон по уровням: " + "; ".join(bad)))
                    continue
            text = " ".join(str(raw).split())
            reason = ""
            for p in re.findall(r"\{(\w+)\}", text):
                val, why = resolve_param(values, p, lang)
                if val is None:
                    reason = why
                    break
                text = text.replace("{" + p + "}", val)
            if reason:
                skipped.append((lid, lang, "шаблон: " + reason))
                continue
            jobs.append({"id": lid, "lang": lang, "speaker": spk, "style": style, "text": text})
    return jobs, skipped


# ------------------------------------------------------------------ синтез и кодек
def rhvoice_version() -> str:
    try:
        r = subprocess.run(["dpkg-query", "-W", "-f=${Version}", "rhvoice"], capture_output=True, text=True)
        return r.stdout.strip() or "unknown"
    except OSError:
        return "unknown"


def rhvoice_wav(text: str, voice: str, rate: int = 100, pitch: int = 100) -> bytes:
    r = subprocess.run(["RHVoice-test", "-p", voice, "-r", str(rate), "-t", str(pitch), "-o", "/dev/stdout"],
                       input=text.encode("utf-8"), capture_output=True, check=True)
    if len(r.stdout) < 1000:
        raise RuntimeError(f"RHVoice вернул пустой звук для «{text[:40]}…» ({voice})")
    return r.stdout


TRIM = ("silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.03,areverse,"
        "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.06,areverse")


def encode(wav: bytes, path: str, lufs: float, q: int):
    with tempfile.TemporaryDirectory() as td:
        src = os.path.join(td, "in.wav")
        open(src, "wb").write(wav)
        meas = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", src, "-af",
                               f"{TRIM},loudnorm=I={lufs}:TP=-1.5:LRA=11:print_format=json", "-f", "null", "-"],
                              capture_output=True, text=True, check=True).stderr
        js = json.loads(meas[meas.rindex("{"): meas.rindex("}") + 1])
        ln = (f"loudnorm=I={lufs}:TP=-1.5:LRA=11:measured_I={js['input_i']}:measured_TP={js['input_tp']}:"
              f"measured_LRA={js['input_lra']}:measured_thresh={js['input_thresh']}:offset={js['target_offset']}:"
              f"linear=true")
        tmp = path + ".tmp.ogg"
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", src, "-af",
                        f"{TRIM},{ln},adelay=80,apad=pad_dur=0.2,aresample=24000", "-ac", "1", "-ar", "24000",
                        "-c:a", "libvorbis", "-q:a", str(q), "-map_metadata", "-1", tmp], check=True)
        os.replace(tmp, path)


def duration(path: str) -> float:
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                       capture_output=True, text=True)
    try:
        return round(float(r.stdout.strip()), 2)
    except ValueError:
        return 0.0


# ------------------------------------------------------------------ проверка ударений
def detect_stress(text: str, voice: str) -> list[tuple[str, str]]:
    """[(слово, слово со знаком там, где RHVoice ставит ударение сам | 'dict' | '?')] для многосложных слов."""
    base = hashlib.md5(rhvoice_wav(text, voice)).hexdigest()
    out = []
    for m in WORD_RE.finditer(text):
        w = m.group(0)
        if ACC in w:
            out.append((w.replace(ACC, ""), "dict:" + w))
            continue
        vpos = [i for i, ch in enumerate(w) if ch in VOWELS]
        if len(vpos) < 2 or "ё" in w.lower():
            continue
        found = "?"
        for i in vpos:
            marked = w[: i + 1] + ACC + w[i + 1:]
            t2 = text[: m.start()] + marked + text[m.end():]
            if hashlib.md5(rhvoice_wav(t2, voice)).hexdigest() == base:
                found = marked
                break
        out.append((w, found))
    return out


def check_stress(jobs: list, cast: dict, pron: Pron, words_out: str | None):
    ru = [j for j in jobs if j["lang"] == "ru"]
    voice = cast["speakers"]["CLARA"]["ru"]["voice"]
    texts = [(j["id"], pron.apply(j["id"], j["text"])) for j in ru]
    with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        reps = list(ex.map(lambda t: detect_stress(t[1], voice), texts))
    by_word = defaultdict(lambda: defaultdict(list))
    unstressed = defaultdict(list)
    for (lid, t), rep in zip(texts, reps):
        print(f"{lid}: " + ", ".join(b if not b.startswith("dict:") else b[5:] + "(dict)" for _, b in rep))
        for w, b in rep:
            by_word[w.lower()][b.lower()].append(lid)
            if b == "?":
                unstressed[w.lower()].append(lid)
    print("\n== Омографы и слова под наблюдением (watch в pronunciation_ru.yaml)")
    for w in pron.watch:
        for form, ids in sorted(by_word.get(w, {}).items()):
            print(f"  {w:12s} → {form:14s} {', '.join(ids)}")
    print("\n== Слова, у которых ударение разное в разных репликах")
    for w, forms in sorted(by_word.items()):
        if len(forms) > 1:
            print(f"  {w}: " + "; ".join(f"{f} ({', '.join(i)})" for f, i in forms.items()))
    print("\n== Многосложные слова, которые движок читает без ударения")
    for w, ids in sorted(unstressed.items()):
        print(f"  {w}: {', '.join(ids)}")
    if words_out:
        with open(words_out, "w", encoding="utf-8") as f:
            for w, forms in sorted(by_word.items()):
                for form, ids in forms.items():
                    f.write(f"{w}\t{form}\t{len(ids)}\t{' '.join(ids)}\n")
        print(f"\nСловник ({len(by_word)} слов) → {words_out}")


# ------------------------------------------------------------------ main
def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--only", nargs="*", help="только эти LINE_ID")
    ap.add_argument("--lang", choices=LANGS)
    ap.add_argument("--quality", type=int, default=2, help="Vorbis -q:a (по умолчанию 2)")
    ap.add_argument("--check-stress", action="store_true")
    ap.add_argument("--words-out")
    ap.add_argument("--jobs", type=int, default=os.cpu_count() or 4)
    a = ap.parse_args()

    cast = yaml.safe_load(open(CAST, encoding="utf-8"))
    allowed = set(cast["allowed_voices"])
    for spk, c in cast["speakers"].items():
        for lang in LANGS:
            if c[lang]["voice"] not in allowed:
                sys.exit(f"{spk}/{lang}: голос {c[lang]['voice']} не из списка LGPL (allowed_voices)")
    lines = load_lines()
    langs = (a.lang,) if a.lang else LANGS
    jobs, skipped = select(lines, cast, load_values_profile(), langs)
    if a.only:
        jobs = [j for j in jobs if j["id"] in set(a.only)]
    pron = {lang: Pron(lang) for lang in LANGS}

    if a.check_stress:
        check_stress(jobs, cast, pron["ru"], a.words_out)
        return 0

    eng = f"rhvoice {rhvoice_version()}"
    pipe = PIPELINE.format(q=a.quality)
    man = json.load(open(MANIFEST, encoding="utf-8")) if os.path.exists(MANIFEST) else {}
    files = man.get("files", {})
    todo, keep = [], set()
    # Lines already voiced with ElevenLabs (manifest_elevenlabs.json) are owned by that pipeline: RHVoice never
    # overwrites them, even with --force. Change such a line → re-voice it with the ElevenLabs generator.
    el_path = os.path.join(OUT, "manifest_elevenlabs.json")
    el_files = json.load(open(el_path, encoding="utf-8")).get("files", {}) if os.path.exists(el_path) else {}
    el_owned = set(el_files.keys())
    for j in jobs:
        if f"{j['lang']}/{j['id']}" in el_owned:
            skipped.append((j["id"], j["lang"], "ElevenLabs (manifest_elevenlabs.json)"))
            keep.add(f"{j['lang']}/{j['id']}")      # never treat an ElevenLabs file as stale
            continue
        c = cast["speakers"][j["speaker"]][j["lang"]]
        mod = cast.get("style_mods", {}).get(j["style"], {})
        rate = round(c.get("rate", 100) * float(mod.get("rate_mul", 1.0)))
        lufs = float(cast.get("lufs", -18)) + float(mod.get("lufs_add", 0))
        text = pron[j["lang"]].apply(j["id"], j["text"])
        if re.search(r"\d", text):
            print(f"  ! {j['id']}/{j['lang']}: цифры в тексте после замен: «{text}»", file=sys.stderr)
        key = f"{j['lang']}/{j['id']}"
        spec = {"text": text, "voice": c["voice"], "rate": rate, "pitch": c.get("pitch", 100), "lufs": lufs,
                "engine": eng, "pipeline": pipe}
        h = hashlib.sha256(json.dumps(spec, ensure_ascii=False, sort_keys=True).encode()).hexdigest()[:16]
        path = os.path.join(OUT, j["lang"], j["id"] + ".ogg")
        keep.add(key)
        if not a.force and files.get(key, {}).get("hash") == h and os.path.exists(path):
            continue
        todo.append((key, path, h, spec, j))

    stale = [k for k in files if k not in keep and not a.only and (not a.lang or k.startswith(a.lang + "/"))]
    print(f"Реплик к озвучке: {len(jobs)} файлов; новых/изменённых: {len(todo)}; удалить устаревших: {len(stale)}; "
          f"пропущено: {len(skipped)}")
    for lid, lang, why in skipped:
        print(f"  пропуск {lid} [{lang}]: {why}")
    if a.dry_run:
        for key, *_ in todo:
            print("  будет:", key)
        for k in stale:
            print("  удалить:", k)
        return 0

    def work(item):
        key, path, h, spec, j = item
        os.makedirs(os.path.dirname(path), exist_ok=True)
        encode(rhvoice_wav(spec["text"], spec["voice"], spec["rate"], spec["pitch"]), path, spec["lufs"], a.quality)
        return key, {"hash": h, "speaker": j["speaker"], "style": j["style"], "voice": spec["voice"],
                     "rate": spec["rate"], "pitch": spec["pitch"], "lufs": spec["lufs"], "text": spec["text"],
                     "dur": duration(path), "bytes": os.path.getsize(path)}

    with ThreadPoolExecutor(max_workers=a.jobs) as ex:
        for key, rec in ex.map(work, todo):
            files[key] = rec
    for k in stale:
        p = os.path.join(OUT, k + ".ogg")
        for f in (p, p + ".import"):
            if os.path.exists(f):
                os.remove(f)
        files.pop(k, None)
    man = {"_comment": "Создаётся game/tools/tts_voice.py. Временная озвучка RHVoice (LGPL-голоса), в релиз не идёт.",
           "engine": eng, "pipeline": pipe, "files": dict(sorted(files.items()))}
    os.makedirs(OUT, exist_ok=True)
    with open(MANIFEST, "w", encoding="utf-8") as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
        f.write("\n")
    tot = sum(r["bytes"] for r in files.values())
    dur = sum(r["dur"] for r in files.values())
    for lang in LANGS:
        n = sum(1 for k in files if k.startswith(lang + "/"))
        b = sum(r["bytes"] for k, r in files.items() if k.startswith(lang + "/"))
        print(f"  {lang}: {n} файлов, {b / 1024:.0f} КБ")
    print(f"Итого: {len(files)} файлов, {tot / 1024 / 1024:.2f} МБ, {dur / 60:.1f} мин звука → {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
