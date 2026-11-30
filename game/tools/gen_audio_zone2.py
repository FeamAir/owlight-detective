#!/usr/bin/env python3
"""Звуки зоны 2 «Дом, первый этаж, акт I» (круглый стол 30.11.2026, порядок исполнения п. 4; правило владельца:
сейчас только бесплатные временные материалы).

Синтез с нуля (numpy/scipy) на общих функциях `gen_audio.py`; чужих сэмплов нет, лицензия — собственная работа
Owlight. Файлы зоны 1 этот скрипт не трогает. Сиды фиксированы: повторный запуск даёт те же файлы.

Запуск:  python3 game/tools/gen_audio_zone2.py                # всё
         python3 game/tools/gen_audio_zone2.py amb_kitchen    # только имена с этими префиксами
Затем:   godot --headless --path game --import

Выход (game/assets/audio/):
  amb/amb_house_*_loop, amb_hall_clock_big_loop, amb_living_chimney_loop, amb_kitchen_*_loop, amb_study_*_loop
      — бесшовные стерео-лупы комнат (OGG q3, −30 LUFS на слой; громкость в комнате — volume_db в sound_map.yaml)
  amb/amb_house_creak_far_0N, amb/amb_kitchen_crockery_0N — редкие точечные звуки (моно)
  sfx/door_secretary_open, sfx/door_knock, sfx/bell_ring, sfx/bell_ring_far — события зоны 2
  sfx/clock_melody (+ clock_melody.notes.json) — бой часов холла (LL-3), см. ниже

Мелодия часов холла (LL-3). Ноты берутся из values/<профиль>.yaml → PZ-HALL-01.all.melody (профиль — debug.values_profile
в slices/slice_02.yaml). Цвет молоточка → высота — NOTE_COLORS ниже (рабочий вариант A, мажорная пентатоника: любые
сочетания пяти цветов звучат согласно; та же таблица нужна шкатулкам салона, пианоле и колоколам башни — MUS-03, MECH-05).
Форма молоточка звука не меняет. В clock_melody.notes.json записано, по какому профилю и каким нотам собран файл;
data_build.py предупреждает, если ноты в values поменялись, а файл не пересобран. Перед релизной сборкой (профиль
release) файл надо пересобрать: python3 game/tools/gen_audio_zone2.py clock_melody.
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np
import yaml

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_audio as G  # noqa: E402
from gen_audio import (SR, band, brown_shape, creak_sound, fade, filt, metal_click, modal, note,  # noqa: E402
                       periodic_lfo, pink_shape, place, reverb, reverb_circ, room_ir, sos_bp, sos_hp, sos_lp,
                       spectral, stereo, thud, trim_tail, water_drop, white)

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
DATA = os.path.join(GAME, "data")

# Цвет ноты → название ноты (вариант A: C-мажорная пентатоника, 4-я октава — гонги напольных часов).
# Вариант B (обсуждение): «вестминстерский» ряд — red E4, yellow D4, green C4, blue G3, white A4.
NOTE_COLORS = {"red": "C4", "yellow": "D4", "green": "E4", "blue": "G4", "white": "A4"}
MELODY_GAP_S = 1.05      # между ударами: неторопливо, чтобы каждую ноту было слышно отдельно


# ============================================================================== окружение комнат
def room_tone(n, r2, lo=30, hi=300, air=0.08, air_band=(300, 1500)):
    """Комнатный тон: низкий «гул» дома + очень тихий воздух."""
    tone = spectral(n, r2, lambda f: brown_shape(f) * band(lo, hi)(f))
    a = spectral(n, r2, lambda f: pink_shape(f) * band(*air_band)(f)) * air
    return tone * 0.5 + a


def amb_house_hall(L, seed):
    """Холл: большой каменный объём, под парадной дверью слегка тянет ветром."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    gust = 0.3 + 0.7 * periodic_lfo(n, rng, 1, 5)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        draft = spectral(n, r2, lambda f: pink_shape(f) * band(140, 520)(f)) * gust * 0.35
        chans.append(room_tone(n, r2, 25, 220, 0.1, (250, 1200)) + draft)
    return stereo(*chans)


def tick_train(n, rng, period, f_tick, f_tock, body, gain, offset=0.0, jitter=0.0004, decay=0.008, hump=0.0):
    """Ход часов по кругу лупа: «тик» и «так» разной высоты; period должен делить длину лупа нацело."""
    beats = int(round(n / (period * SR)))
    step = n / beats
    y = np.zeros(n)
    for i in range(beats):
        at = int(offset * SR + i * step + (hump * SR if i % 2 else 0) + rng.normal(0, jitter) * SR)
        c = metal_click(rng, f_tick if i % 2 == 0 else f_tock, decay, 0.1, 0.6)
        if body:
            c = c + modal(len(c), body, white(int(0.001 * SR), rng), rng) * 0.7
        place(y, c, at % n, gain * rng.uniform(0.85, 1.0), circular=True)
    return y


def amb_house_clocks_far(L, seed):
    """«Тикает отовсюду»: три часов в соседних комнатах, в разных темпах, глухо, через стены."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    l, r = np.zeros(n), np.zeros(n)
    clocks = (  # период, тик, так, корпус, громкость, панорама (0 — слева)
        (0.5, 2500, 2100, [(380, 0.03, 1.0), (900, 0.02, 0.5)], 1.0, 0.25),
        (0.4, 3400, 3000, [(620, 0.02, 1.0)], 0.6, 0.8),
        (0.75, 1900, 1650, [(260, 0.05, 1.0), (610, 0.03, 0.5)], 0.8, 0.55),
    )
    for k, (per, ft, fk, body, g, pan) in enumerate(clocks):
        y = tick_train(n, rng, per, ft, fk, body, g, offset=0.11 * k, hump=0.006)
        y = filt(sos_lp(1800 - 300 * k), y)           # через стены и двери — без верха
        l += y * (1 - pan)
        r += y * pan
    ir = room_ir(1.4, 1.3, 2500, rng, 0.02)
    bed = [spectral(n, np.random.default_rng(seed * 10 + c), lambda f: brown_shape(f) * band(30, 200)(f)) * 0.02
           for c in range(2)]
    return stereo(reverb_circ(l, ir, 0.6) + bed[0], reverb_circ(r, ir, 0.6) + bed[1])


def amb_hall_clock_big(L, seed):
    """Напольные часы холла после HALL-01: секундный маятник (1 удар в секунду), глубокий деревянный корпус."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    y = tick_train(n, rng, 1.0, 1500, 1250, [(150, 0.08, 1.0), (330, 0.06, 0.7), (720, 0.03, 0.4)], 1.0,
                   offset=0.5, jitter=0.0002, decay=0.02, hump=0.004)
    # тихий «шелест» анкерного колеса между ударами
    y += filt(sos_bp(2500, 6000), white(n, rng)) * 0.004
    ir = room_ir(1.8, 1.6, 5000, rng, 0.012)
    y = reverb_circ(y, ir, 0.35)
    return stereo(y * 0.95, y * 0.85)


def amb_house_corridor(L, seed):
    """Восточный коридор: узко, суше холла, чуть «гулче» на средних (деревянные панели)."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    sway = 0.6 + 0.4 * periodic_lfo(n, rng, 1, 4)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        mid = spectral(n, r2, lambda f: pink_shape(f) * band(250, 700, 3)(f)) * 0.08 * sway
        chans.append(room_tone(n, r2, 35, 260, 0.05) + mid)
    return stereo(*chans)


def amb_living_chimney(L, seed):
    """Гостиная: камин не топлен (изразцы сняты, лежат в газете) — только тяга в трубе: низкий гул с порывами."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    gust = 0.25 + 0.75 * periodic_lfo(n, rng, 1, 7) ** 1.5
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        flue = spectral(n, r2, lambda f: pink_shape(f) * (band(55, 160, 3)(f) + 0.5 * band(200, 330, 4)(f)))
        hiss = spectral(n, r2, lambda f: pink_shape(f) * band(600, 2200)(f)) * 0.08
        chans.append(flue * gust * 0.7 + hiss * gust ** 2 + room_tone(n, r2, 30, 200, 0.04) * 0.6)
    return stereo(*chans)


def amb_house_dining(L, seed):
    """Столовая — самая светлая комната: за окном сад (листва и ветер, глухо через стекло), тихий тон."""
    n = int(L * SR)
    leaves = G.amb_leaves(L, seed + 1)
    wind = G.amb_wind(L, seed + 2, 150, 700, (1, 8))
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        outside = leaves[:, ch] * 0.35 + wind[:, ch] * 0.5
        outside = np.fft.irfft(np.fft.rfft(outside) * sos_lp_circ(n, 2200), n)   # шов чистый (циклический фильтр)
        chans.append(room_tone(n, r2, 30, 260, 0.06) + outside * 0.5)
    return stereo(*chans)


def sos_lp_circ(n, fc, order=2):
    """АЧХ ФНЧ для циклической фильтрации в частотной области (замкнутый луп без щелчка на шве)."""
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1.0)
    return 1 / np.sqrt(1 + (f / fc) ** (2 * order))


def amb_kitchen_stove(L, seed):
    """Кухня: плита на угле — ровное гудение топки, редкие потрескивания; кафель, посуда, отражения ярче."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    flick = 0.6 + 0.4 * periodic_lfo(n, rng, 3, 30, 0.6)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        roar = spectral(n, r2, lambda f: brown_shape(f) * band(40, 380)(f)) * flick * 0.6
        y = np.zeros(n)
        for _ in range(int(L * 2.2)):                      # угли трещат: короткие сухие щелчки
            ln = int(r2.uniform(0.002, 0.008) * SR)
            c = filt(sos_bp(r2.uniform(900, 2500), 6000), white(ln, r2)) * np.hanning(ln)
            place(y, c, int(r2.uniform(0, n)), r2.uniform(0.15, 1.0), circular=True)
        y = np.fft.irfft(np.fft.rfft(y) * sos_lp_circ(n, 3500), n)      # за чугунной дверцей
        tone = room_tone(n, r2, 40, 320, 0.09, (400, 2500))
        chans.append(tone + roar + 0.45 * y / (np.std(y) + 1e-9) * 0.25)
    ir = room_ir(0.6, 0.45, 6000, rng, 0.006)
    return stereo(*(reverb_circ(c, ir, 0.18) for c in chans))


def amb_kitchen_kettle(L, seed):
    """Чайник на краю плиты: тихо «поёт» и побулькивает, до кипения не доходит."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    sing = 0.5 + 0.5 * periodic_lfo(n, rng, 1, 6)
    y = np.zeros(n)
    for _ in range(int(L * 14)):
        s = water_drop(rng, rng.uniform(350, 900), rng.uniform(0.02, 0.05))
        place(y, s, int(rng.uniform(0, n)), rng.uniform(0.05, 0.35), circular=True)
    y = np.fft.irfft(np.fft.rfft(y) * sos_lp_circ(n, 2500), n)          # под крышкой
    hiss = spectral(n, rng, band(2500, 7000, 3)) * 0.06 * sing ** 2
    y = y / (np.std(y) + 1e-9) * 0.4 + hiss
    ir = room_ir(0.5, 0.4, 6000, rng, 0.004)
    y = reverb_circ(y, ir, 0.2)
    return stereo(y * 0.7, y * 1.0)                        # плита справа от Марты (yaw ≈ 95°)


def amb_study_room(L, seed):
    """Кабинет — самая тёплая и тёмная комната: ковёр, книги, тяжёлые шторы. Почти тишина, за окном — ветер."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    gust = 0.3 + 0.7 * periodic_lfo(n, rng, 1, 5)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        outside = spectral(n, r2, lambda f: pink_shape(f) * band(120, 420)(f)) * gust * 0.18
        chans.append(room_tone(n, r2, 28, 180, 0.03, (300, 900)) + outside)
    return stereo(*chans)


def amb_study_mantelclock(L, seed):
    """Каминные часы в кабинете: мелкий светлый ход (2,5 удара в секунду), маленький латунный корпус, сухая комната."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    y = tick_train(n, rng, 0.4, 4100, 3600, [(1150, 0.012, 1.0), (2400, 0.008, 0.4)], 1.0,
                   offset=0.2, decay=0.004, hump=0.005)
    ir = room_ir(0.4, 0.25, 5000, rng, 0.003)
    y = reverb_circ(y, ir, 0.15)
    return stereo(y * 0.7, y * 0.9)


# ============================================================================== точечные звуки
def creak_far(seed, dur, formants, rate):
    """Половица скрипнула где-то наверху (наверху доктор и Ида): глухо, далеко."""
    rng = np.random.default_rng(seed)
    y = np.zeros(int((dur + 1.4) * SR))
    place(y, creak_sound(rng, dur, 0.12, formants, rate), int(0.03 * SR), 0.8)
    place(y, thud(rng, 85, 0.07, 0.4, 400), int(dur * 0.7 * SR), 0.3)
    y = filt(sos_lp(1300), y)
    return fade(trim_tail(reverb(y, room_ir(1.2, 1.0, 1800, rng, 0.02), 0.5)))


def crockery(seed, n_hits):
    """Марта на кухне: чашка о блюдце, ложечка."""
    rng = np.random.default_rng(seed)
    y = np.zeros(int(1.8 * SR))
    at = 0.03
    for k in range(n_hits):
        base = rng.uniform(2300, 3300) if k % 2 == 0 else rng.uniform(4200, 5200)
        ln = int(0.0008 * SR)
        hit = modal(int(0.5 * SR), [(base, 0.12, 1.0), (base * 2.32, 0.07, 0.5), (base * 3.9, 0.04, 0.25)],
                    white(ln, rng) * np.hanning(ln), rng)
        place(y, hit, int(at * SR), rng.uniform(0.4, 1.0))
        at += rng.uniform(0.12, 0.45)
    return fade(trim_tail(reverb(y, room_ir(0.6, 0.45, 6000, rng, 0.006), 0.25)))


# ============================================================================== события
def door_secretary():
    """Дверь секретаря (Феликс выходит в коридор, EV-STUDY-OPEN): латунная ручка, короткий скрип, створка."""
    rng = np.random.default_rng(201)
    n = int(2.0 * SR)
    y = np.zeros(n)
    place(y, metal_click(rng, 2100, 0.02, 0.2, 0.9), 0, 0.7)                 # ручка
    place(y, metal_click(rng, 1500, 0.035, 0.25, 0.8), int(0.09 * SR), 1.0)  # язычок вышел
    place(y, thud(rng, 170, 0.03, 0.2, 900), int(0.09 * SR), 0.4)
    place(y, creak_sound(rng, 0.75, 0.1, (620, 1050, 1800, 2900), (190, 110)), int(0.2 * SR), 0.45)
    air = filt(sos_lp(600), white(int(0.8 * SR), rng)) * np.sin(np.pi * np.linspace(0, 1, int(0.8 * SR)))
    place(y, air, int(0.2 * SR), 0.4)
    return fade(trim_tail(reverb(y, room_ir(0.8, 0.6, 4500, rng, 0.008), 0.22)))


def door_knock():
    """Клара стучит в деревянную дверь (дверь секретаря, v2.0 заметка владельца 1): три удара костяшками,
    «тук — тук-тук», филёнка дубовой двери гудит коротко, коридор отвечает сухим отзвуком."""
    rng = np.random.default_rng(221)
    n = int(1.3 * SR)
    y = np.zeros(n)
    panel = [(185, 0.035, 1.0), (310, 0.028, 0.7), (520, 0.02, 0.45), (870, 0.012, 0.3), (1450, 0.006, 0.18)]
    for at, g in ((0.0, 1.0), (0.24, 0.85), (0.40, 0.92)):
        ln = int(0.0035 * SR)
        exc = filt(sos_lp(2600), white(ln, rng)) * np.hanning(ln)               # костяшки: короткий жёсткий удар
        body = modal(int(0.3 * SR), [(f * rng.uniform(0.98, 1.02), d, a) for f, d, a in panel], exc, rng)
        place(y, body, int(at * SR), g * rng.uniform(0.92, 1.0))
        place(y, thud(rng, 120, 0.03, 0.2, 500), int(at * SR), 0.35 * g)         # глухая масса двери
    return fade(trim_tail(reverb(y, room_ir(0.7, 0.5, 4000, rng, 0.008), 0.2)))


def servant_bell(rng, dur=2.4):
    """Колокольчик на пружине (щит звонков): язычок бьёт несколько раз, пружина гасит качание."""
    n = int(dur * SR)
    y = np.zeros(n)
    f0 = 1320.0
    modes = [(f0, 0.9, 1.0), (f0 * 2.12, 0.5, 0.45), (f0 * 2.93, 0.35, 0.3), (f0 * 4.1, 0.2, 0.15), (f0 * 0.62, 0.6, 0.12)]
    ln = int(0.0007 * SR)
    hit = modal(n, modes, white(ln, rng) * np.hanning(ln), rng)
    at, g = 0.0, 1.0
    while at < dur * 0.55 and g > 0.06:                   # серия ударов язычка, всё реже и тише
        place(y, hit, int(at * SR), g)
        at += rng.uniform(0.075, 0.095) * (1 + at * 0.8)
        g *= rng.uniform(0.72, 0.82)
    return y


def bell_ring():
    """PZ-KIT-01 решён: цепь замкнулась — на щите опускается флажок и звенит колокольчик (близко)."""
    rng = np.random.default_rng(211)
    n = int(2.8 * SR)
    y = np.zeros(n)
    place(y, metal_click(rng, 2700, 0.012, 0.1, 0.6), 0, 0.35)              # флажок упал
    place(y, thud(rng, 260, 0.02, 0.15, 1500), int(0.005 * SR), 0.3)
    place(y, servant_bell(rng), int(0.06 * SR), 0.9)
    return fade(trim_tail(reverb(y, room_ir(0.7, 0.5, 6000, rng, 0.005), 0.2)))


def bell_ring_far():
    """Шнур в гостиной дёрнули — колокольчик звенит на кухне, через две комнаты."""
    rng = np.random.default_rng(212)
    n = int(3.4 * SR)
    y = np.zeros(n)
    place(y, servant_bell(rng, 2.2), int(0.25 * SR), 1.0)                   # провод + дорога звука
    y = filt(sos_lp(2400), y)
    y = filt(sos_hp(500), y)
    return fade(trim_tail(reverb(y, room_ir(1.6, 1.4, 2200, rng, 0.03), 0.6)))


def gong(f, dur, rng):
    """Гонг-стержень напольных часов: удар молоточка, неровный ряд обертонов стержня (1 : 2,76 : 5,40 : 8,93)."""
    n = int(dur * SR)
    modes = [(f, 3.2, 1.0), (f * 2.76, 1.4, 0.45), (f * 5.40, 0.6, 0.22), (f * 8.93, 0.25, 0.08),
             (f * 2.0, 1.8, 0.06)]
    ln = int(0.0015 * SR)
    exc = filt(sos_lp(5000), white(ln, rng)) * np.hanning(ln)
    y = modal(n, [(fr, d, a) for fr, d, a in modes if fr < SR / 2.2], exc, rng)
    t = np.arange(n) / SR
    y *= 1 + 0.04 * np.sin(2 * np.pi * 4.5 * t)            # лёгкое биение стержня
    return y


def melody_notes() -> tuple[str, list, list]:
    sl = yaml.safe_load(open(os.path.join(DATA, "slices", "slice_02.yaml"), encoding="utf-8")) or {}
    prof = str((sl.get("slice") or sl).get("debug", {}).get("values_profile", "test"))
    v = yaml.safe_load(open(os.path.join(DATA, "values", f"{prof}.yaml"), encoding="utf-8")) or {}
    mel = v["PZ-HALL-01"]["all"]["melody"]
    bad = [c for c, _ in mel if c not in NOTE_COLORS]
    if bad:
        sys.exit(f"PZ-HALL-01.melody: нет высоты для цветов {bad} (NOTE_COLORS в gen_audio_zone2.py)")
    return prof, mel, [NOTE_COLORS[c] for c, _ in mel]


def clock_melody():
    """Бой часов холла (LL-3): 5 ударов по гонгам, ноты — из values (цвет → высота по NOTE_COLORS)."""
    prof, mel, names = melody_notes()
    rng = np.random.default_rng(221)
    tail = 4.0
    n = int((len(names) * MELODY_GAP_S + tail) * SR)
    y = np.zeros(n)
    place(y, metal_click(rng, 1200, 0.03, 0.2, 0.7), 0, 0.25)               # взвод боя: рычажок щёлкнул
    for k, nm in enumerate(names):
        place(y, gong(note(nm), tail + 1.0, rng), int((0.35 + k * MELODY_GAP_S) * SR), 0.8)
    y = fade(trim_tail(reverb(y, room_ir(2.2, 2.0, 5000, rng, 0.015), 0.32), -60))
    side = os.path.join(G.ROOT, "sfx", "clock_melody.notes.json")
    os.makedirs(os.path.dirname(side), exist_ok=True)
    with open(side, "w", encoding="utf-8") as f:
        json.dump({"_comment": "Создаётся game/tools/gen_audio_zone2.py. По каким нотам собран clock_melody.ogg "
                               "(data_build.py сверяет с values).",
                   "values_profile": prof, "melody": mel, "notes": names, "note_colors": NOTE_COLORS,
                   "onsets_s": [round(0.35 + k * MELODY_GAP_S, 2) for k in range(len(names))]},
                  f, ensure_ascii=False, indent=1)
        f.write("\n")
    return y


# ============================================================================== сборка
def build(only):
    def want(name):
        return not only or any(name.startswith(p) for p in only)

    jobs = [
        ("amb/amb_house_hall_loop", lambda: amb_house_hall(36, 301), "amb"),
        ("amb/amb_house_clocks_far_loop", lambda: amb_house_clocks_far(30, 302), "amb"),
        ("amb/amb_hall_clock_big_loop", lambda: amb_hall_clock_big(24, 303), "amb"),
        ("amb/amb_house_corridor_loop", lambda: amb_house_corridor(30, 304), "amb"),
        ("amb/amb_living_chimney_loop", lambda: amb_living_chimney(40, 305), "amb"),
        ("amb/amb_house_dining_loop", lambda: amb_house_dining(30, 306), "amb"),
        ("amb/amb_kitchen_stove_loop", lambda: amb_kitchen_stove(30, 307), "amb"),
        ("amb/amb_kitchen_kettle_loop", lambda: amb_kitchen_kettle(20, 308), "amb"),
        ("amb/amb_study_room_loop", lambda: amb_study_room(30, 309), "amb"),
        ("amb/amb_study_mantelclock_loop", lambda: amb_study_mantelclock(24, 310), "amb"),
        ("amb/amb_house_creak_far_01", lambda: creak_far(321, 0.6, (380, 700, 1150), (90, 55)), "amb1"),
        ("amb/amb_house_creak_far_02", lambda: creak_far(322, 0.9, (330, 620, 1000), (70, 40)), "amb1"),
        ("amb/amb_house_creak_far_03", lambda: creak_far(323, 0.4, (450, 820, 1400), (120, 80)), "amb1"),
        ("amb/amb_kitchen_crockery_01", lambda: crockery(331, 2), "amb1"),
        ("amb/amb_kitchen_crockery_02", lambda: crockery(332, 3), "amb1"),
        ("sfx/door_secretary_open", door_secretary, "door"),
        ("sfx/door_knock", door_knock, "door"),
        ("sfx/bell_ring", bell_ring, "mech"),
        ("sfx/bell_ring_far", bell_ring_far, "door"),
        ("sfx/clock_melody", clock_melody, "sting"),
    ]
    report = []
    for name, fn, cat in jobs:
        if not want(name.split("/")[-1]):
            continue
        x = fn()
        if "_loop" in name:
            report.append((name, G.loop_check(x)))
        G.write(name, x, cat, 3 if "_loop" in name else 5)
    for rel, dur, ch in G.WRITTEN:
        size = os.path.getsize(os.path.join(G.ROOT, rel + ".ogg"))
        print(f"{rel:40s} {dur:6.2f} s  {'mono' if ch == 1 else 'stereo'}  {size / 1024:6.0f} KB")
    for name, j in report:
        print(f"loop seam {name}: jump/p99_step = {j:.2f}")
    print(f"{len(G.WRITTEN)} files -> {G.ROOT}")


if __name__ == "__main__":
    build(sys.argv[1:])
