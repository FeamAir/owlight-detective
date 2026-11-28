#!/usr/bin/env python3
"""Временная озвучка реплик бесплатным синтезом (решение владельца №23) — ПРОБА, не массовая озвучка.

Движки (оба ставятся из apt, без сети к huggingface/github):
  rhvoice  — RHVoice 1.8 (apt: rhvoice rhvoice-russian rhvoice-english). Берём ТОЛЬКО голоса под LGPL-2.1+:
             RU anna, elena, irina, aleksandr; EN slt, clb, bdl, alan. Остальные голоса пакета — CC-BY-NC-ND
             (некоммерческие) или CC-BY-SA (aleksandr-hq) — не используем. См. /usr/share/doc/rhvoice/copyright.
  espeak   — eSpeak NG 1.51 (GPL-3; звук, который он выдаёт, лицензией не ограничен). Роботизированный, для сравнения.

Ударения: в RU-тексте можно ставить знак ударения U+0301 после ударной гласной («замке́») — RHVoice его понимает.
Для отчёта скрипт сам определяет, куда RHVoice ставит ударение без знака: синтезирует слово в фразе с ударением
на каждой гласной и сравнивает с синтезом без знака (вывод RHVoice детерминирован).

Запуск:  python3 game/tools/tts_draft.py            → assets/audio/drafts/tts/*.mp3 + таблица ударений в stdout
Нужно:   RHVoice-test, espeak-ng, ffmpeg (libmp3lame), PyYAML.
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile

import yaml

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(REPO, "assets", "audio", "drafts", "tts")
LINES = os.path.join(REPO, "game", "data", "lines", "lines_ru_en.yaml")
ACC = "́"
VOWELS = "аеёиоуыэюяАЕЁИОУЫЭЮЯ"

# Пробные реплики: 2 Клары, 1 Марты, 1 Феликса, 1 мысль-подсказка.
# ru_fix — правка ударений знаком U+0301 там, где RHVoice ошибается (найдено проверкой ниже).
TRIAL = [
    {"id": "DLG-INTRO-004", "who": "clara"},
    {"id": "DLG-INTRO-026", "who": "clara"},
    {"id": "DLG-INTRO-009", "who": "martha"},
    {"id": "DLG-INTRO-025", "who": "felix"},
    {"id": "HINT-NAV-GATE01-P1", "who": "clara", "ru_fix": {"замке": "замке" + ACC}},
]

# Кастинг для пробы. rate/pitch — проценты RHVoice (100 = как есть). Это варианты, не решение.
CAST = {
    "rhvoice": {
        "clara":  {"ru": ("elena", 100, 100), "en": ("slt", 100, 100)},
        "martha": {"ru": ("irina", 92, 90),   "en": ("clb", 90, 88)},
        "felix":  {"ru": ("aleksandr", 104, 100), "en": ("alan", 100, 100)},
    },
    "espeak": {  # голос, скорость слов/мин, высота 0–99
        "clara":  {"ru": ("ru+f3", 150, 50), "en": ("en-gb+f3", 155, 50)},
        "martha": {"ru": ("ru+f4", 140, 38), "en": ("en-gb+f4", 145, 38)},
        "felix":  {"ru": ("ru+m3", 160, 45), "en": ("en-gb+m3", 165, 45)},
    },
}


def rhvoice_wav(text: str, voice: str, rate=100, pitch=100) -> bytes:
    r = subprocess.run(["RHVoice-test", "-p", voice, "-r", str(rate), "-t", str(pitch), "-o", "/dev/stdout"],
                       input=text.encode(), capture_output=True, check=True)
    return r.stdout


def espeak_wav(text: str, voice: str, speed: int, pitch: int) -> bytes:
    r = subprocess.run(["espeak-ng", "-v", voice, "-s", str(speed), "-p", str(pitch), "--stdout", text],
                       capture_output=True, check=True)
    return r.stdout


def to_mp3(wav: bytes, path: str):
    with tempfile.NamedTemporaryFile(suffix=".wav") as f:
        f.write(wav)
        f.flush()
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", f.name, "-ac", "1", "-ar", "24000",
                        "-af", "loudnorm=I=-18:TP=-1.5:LRA=11", "-c:a", "libmp3lame", "-b:a", "64k",
                        "-map_metadata", "-1", path], check=True)


def stress_report(text: str, voice: str) -> list[tuple[str, str]]:
    """Для каждого многосложного слова: где RHVoice ставит ударение без знака (слово с «´»)."""
    base = hashlib.md5(rhvoice_wav(text, voice)).hexdigest()
    out = []
    for m in re.finditer(r"[А-Яа-яЁё]+", text):
        w = m.group(0)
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


def main():
    os.makedirs(OUT, exist_ok=True)
    lines = {l["line_id"]: l for l in yaml.safe_load(open(LINES, encoding="utf-8"))["lines"]}
    made = []
    for tr in TRIAL:
        ln = lines[tr["id"]]
        short = tr["id"].replace("DLG-", "").replace("HINT-NAV-", "HINT-")
        for lang in ("ru", "en"):
            text = str(ln[f"text_{lang}"]).replace("\n", " ")
            fixed = text
            for a, b in tr.get("ru_fix", {}).items() if lang == "ru" else []:
                fixed = fixed.replace(a, b)
            v, r, p = CAST["rhvoice"][tr["who"]][lang]
            fn = f"{tr['who']}_{lang}_A-rhvoice-{v}_{short}.mp3"
            to_mp3(rhvoice_wav(fixed, v, r, p), os.path.join(OUT, fn))
            made.append(fn)
            if fixed != text:  # для сравнения — та же реплика без правки ударения
                fn = f"{tr['who']}_{lang}_A-rhvoice-{v}_{short}_nofix.mp3"
                to_mp3(rhvoice_wav(text, v, r, p), os.path.join(OUT, fn))
                made.append(fn)
            ev, es, ep = CAST["espeak"][tr["who"]][lang]
            fn = f"{tr['who']}_{lang}_C-espeak-{ev.replace('+', '-')}_{short}.mp3"
            to_mp3(espeak_wav(fixed.replace(ACC, ""), ev, es, ep), os.path.join(OUT, fn))
            made.append(fn)
            if lang == "ru":
                rep = stress_report(text, v)
                print(f"{tr['id']} [{v}] " + ", ".join(f"{a}→{b}" for a, b in rep))
                ipa = subprocess.run(["espeak-ng", "-v", "ru", "-q", "--ipa", text], capture_output=True,
                                     text=True).stdout.strip()
                print(f"    espeak IPA: {ipa}")
    print(f"{len(made)} files -> {OUT}")
    for f in made:
        print("  ", f)


if __name__ == "__main__":
    sys.exit(main())
