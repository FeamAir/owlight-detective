#!/usr/bin/env python3
"""Временная музыка и звуки вступления-слайдшоу (круглый стол 29.11.2026, п. 1; правило владельца:
сейчас бесплатные временные материалы, качество — в конце).

Синтез с нуля (numpy/scipy) на общих функциях `gen_audio.py`; чужих сэмплов нет, лицензия — собственная
работа Owlight. Сиды фиксированы: повторный запуск даёт те же файлы.

Запуск:  python3 game/tools/gen_music.py                 # всё
         python3 game/tools/gen_music.py intro_theme      # только имена с этими префиксами
Затем:   godot --headless --path game --import

Выход:
  music/intro_theme.ogg (+ intro_theme.cues.json) — тема вступления, 33 с, стерео; показ 30 с + хвост
  music/menu_loop.ogg — бесшовный луп меню, 24 с, стерео
  sfx/intro_*.ogg, amb/amb_train_wheels_loop.ogg — звуки слайдов
  sfx/intro_sfx_bed.ogg — вариант Б: все звуки слайдов, сведённые на таймлайн темы (стерео, 33 с)
  assets/audio/drafts/intro_preview_mix_v1.mp3 — превью для обсуждения (тема + звуки), в игру не идёт

Темп 120 уд/мин (доля 0,5 с = тик часов). Все смены слайдов (раскадровка сценариста, writer.md 1.2)
попадают на долю, поэтому акценты музыки стоят ровно на склейках.
Мелодию часов холла (LL-3) здесь НЕ используем: это ответ головоломки акта I.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_audio as G  # noqa: E402
from gen_audio import (SR, band, bell_tone, brown_shape, creak_sound, fade, filt, metal_click,  # noqa: E402
                       note, paper, pencil, periodic_lfo, place, reverb, reverb_circ, room_ir, sos_bp,
                       sos_hp, sos_lp, spectral, stereo, thud, trim_tail, white)

G.TARGET.update({"music": -20.0, "music_bg": -23.0, "bed": -25.0})
ROOT = G.ROOT
DRAFTS = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "drafts"))

# Раскадровка: (id, название, начало, длительность). Итого 30 с.
SLIDES = [
    ("S1", "Контора", 0.0, 5.0),
    ("S2", "Письмо", 5.0, 6.5),
    ("S3", "Сова", 11.5, 3.0),
    ("S4", "Поезд", 14.5, 4.0),
    ("S5", "Платформа", 18.5, 4.0),
    ("S6", "Дорога у озера", 22.5, 5.5),
    ("S7", "Ворота", 28.0, 2.0),
]
SHOW_END = 30.0
FILE_LEN = 33.0
TAIL_FADE = (30.8, 33.0)


# ------------------------------------------------------------------------------------ инструменты
def piano(f, dur, rng, vel=0.6):
    """Фортепиано: негармоничные обертоны, две струны с биением, двухступенчатое затухание, молоточек."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    B = 0.00035
    y = np.zeros(n)
    base_d = float(np.clip(3.2 * (220.0 / f) ** 0.6, 0.6, 9.0))
    for k in range(1, 16):
        fk = k * f * np.sqrt(1 + B * k * k)
        if fk > SR / 2.5:
            break
        a = (1.0 / k ** 1.1) * np.exp(-(k - 1) * (1.15 - vel) * 0.45)
        d = base_d / (1 + 0.35 * (k - 1))
        e = 0.65 * np.exp(-t / (d * 0.22)) + 0.35 * np.exp(-t / d)
        p1, p2 = rng.uniform(0, 2 * np.pi, 2)
        y += a * e * 0.5 * (np.sin(2 * np.pi * fk * t + p1) + np.sin(2 * np.pi * fk * 1.0007 * t + p2))
    att = int(0.003 * SR)
    y[:att] *= np.linspace(0, 1, att)
    ham = filt(sos_lp(1800 + 2500 * vel), white(int(0.006 * SR), rng)) * np.hanning(int(0.006 * SR))
    y[: len(ham)] += 0.04 * vel * ham
    rel = min(n, int(0.25 * SR))  # демпфер: снятие клавиши
    y[-rel:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, rel))
    return y * vel


def strings(names, dur, rng, attack=1.0, release=1.5, bright=1500.0, trem=0.0, trem_rate=7.0, swell=None):
    """Струнный пэд: 3 расстроенных голоса на ноту, аддитивная пила без алиасинга, лёгкое вибрато.
    Возвращает стерео (n, 2). swell — функция t -> множитель громкости (крещендо)."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    out = np.zeros((n, 2))
    for ch in range(2):
        acc = np.zeros(n)
        for nm in names:
            f0 = note(nm) if isinstance(nm, str) else nm
            for cents in rng.uniform(-9, 9, 3):
                f = f0 * 2 ** (cents / 1200)
                vib = 1 + 0.0035 * np.clip(t / 1.2, 0, 1) * np.sin(2 * np.pi * rng.uniform(4.6, 5.6) * t + rng.uniform(0, 6.3))
                ph = np.cumsum(f * vib) / SR + rng.uniform(0, 1)
                kmax = int(min(40, (SR / 2.6) / f))
                for k in range(1, kmax + 1):
                    g = (1.0 / k) / (1 + (k * f / bright) ** 2)
                    if g < 0.004:
                        break
                    acc += g * np.sin(2 * np.pi * k * ph)
        acc += 0.02 * filt(sos_bp(900, 3500), white(n, rng))  # смычок
        out[:, ch] = acc
    env = np.clip(t / attack, 0, 1) ** 2 * np.clip((dur - t) / release, 0, 1) ** 1.5
    if swell is not None:
        env = env * swell(t)
    if trem:
        for ch in range(2):
            out[:, ch] *= 1 - trem * (0.5 + 0.5 * np.sin(2 * np.pi * trem_rate * t + ch * 1.3))
    out *= env[:, None]
    return out / (len(names) * 3)


def tick(rng, tock=False):
    """Тик часового механизма в музыке: латунный щелчок + деревянный корпус, мягче, чем у мех. звуков."""
    y = metal_click(rng, 3900 if tock else 4400, 0.006, 0.06, 0.55)
    y = filt(sos_lp(6500), y)
    body = thud(rng, 700 if tock else 820, 0.012, 0.06, 2500)
    return y + 0.35 * body


def fade2(x, fin=0.005, fout=0.05):
    """fade() для стерео (n, 2)."""
    a, b = int(fin * SR), int(fout * SR)
    x[:a] *= np.linspace(0, 1, a)[:, None]
    x[len(x) - b:] *= np.linspace(1, 0, b)[:, None]
    return x


class Mix:
    """Стерео-шина с панорамой (равная мощность). circular=True — для лупа."""

    def __init__(self, dur, circular=False):
        self.n = int(dur * SR)
        self.buf = np.zeros((self.n, 2))
        self.circ = circular

    def add(self, x, at, gain=1.0, pan=0.0):
        i = int(round(at * SR))
        if x.ndim == 1:
            a = (pan + 1) * np.pi / 4
            place(self.buf[:, 0], x, i, gain * np.cos(a), self.circ)
            place(self.buf[:, 1], x, i, gain * np.sin(a), self.circ)
        else:
            place(self.buf[:, 0], x[:, 0], i, gain, self.circ)
            place(self.buf[:, 1], x[:, 1], i, gain, self.circ)


def pan_of(name):
    """Панорама по высоте, как у рояля с места слушателя: низ слева, верх справа (мягко)."""
    return float(np.clip((note(name) - 300) / 1500, -0.45, 0.45))


def space(mix: Mix, seed, wet=0.3, rt=2.4, circular=False):
    rng = np.random.default_rng(seed)
    out = np.zeros_like(mix.buf)
    for ch in range(2):
        ir = room_ir(3.2, rt, 5200, rng, 0.02)
        x = mix.buf[:, ch]
        out[:, ch] = reverb_circ(x, ir, wet) if circular else reverb(x, ir, wet)[: mix.n]
    return out


# ------------------------------------------------------------------------------- тема вступления
def intro_theme():
    rng = np.random.default_rng(501)
    L = FILE_LEN
    keys, pads, box, clock = Mix(L), Mix(L), Mix(L), Mix(L)

    def P(nm, at, dur, vel, g=1.0):
        keys.add(piano(note(nm), dur, rng, vel), at, g, pan_of(nm))

    def S(names, at, dur, g=1.0, **kw):
        pads.add(strings(names, dur, rng, **kw), at, g)

    def M(nm, at, g=0.5, kind="musicbox", dur=2.6):
        box.add(bell_tone(note(nm), dur, rng, kind), at, g, 0.25)

    # С-1 «Контора» 0–5: часы, шкатулка открывает тему (ре минор)
    S(["D3", "A3", "F4"], 0.2, 5.3, 0.9, attack=1.6)
    P("D2", 0.0, 4.8, 0.38); P("A2", 0.0, 4.8, 0.3)
    for nm, at, g in (("A5", 1.0, .5), ("D6", 1.5, .5), ("E6", 2.0, .45), ("F6", 2.5, .55),
                      ("E6", 3.5, .42), ("C#6", 4.0, .45)):
        M(nm, at, g)
    # С-2 «Письмо» 5–11,5: вторая фраза у фортепиано, тревожнее (Bb – Gm – A7)
    M("D6", 5.0, 0.5, "celesta")
    S(["Bb2", "F3", "D4"], 4.9, 2.4, 1.0, attack=0.5)
    S(["G2", "D3", "Bb3"], 6.9, 2.4, 1.0, attack=0.5)
    S(["A2", "E3", "C#4"], 8.9, 2.9, 1.0, attack=0.5)
    S(["G3"], 10.4, 1.4, 0.8, attack=0.4)
    P("Bb1", 5.0, 2.2, 0.5); P("F2", 5.0, 2.2, 0.35)
    P("G1", 7.0, 2.2, 0.48); P("D2", 7.0, 2.2, 0.33)
    P("A1", 9.0, 2.7, 0.5); P("E2", 9.0, 2.7, 0.35)
    for nm, at, d, v in (("D5", 5.0, .6, .55), ("F5", 5.5, .6, .5), ("A5", 6.0, 1.1, .58),
                         ("G5", 7.0, .6, .5), ("Bb5", 7.5, .6, .55), ("A5", 8.0, .6, .5), ("G5", 8.5, .6, .45),
                         ("F5", 9.0, 1.1, .52), ("E5", 10.0, .6, .45), ("G5", 10.5, .6, .48), ("C#5", 11.0, .7, .5)):
        P(nm, at, d + 0.6, v)
    # С-3 «Сова» 11,5–14,5: шкатулка заведена — быстрая фраза, пэд прозрачный
    S(["D3", "A3", "F4"], 11.4, 3.4, 0.6, attack=0.4)
    P("D2", 11.5, 3.0, 0.5); P("D3", 11.5, 2.5, 0.35)
    M("A5", 11.5, 0.35, "celesta", 2.0)  # акцент склейки «наезд на печать → сова»
    for nm, at in (("D6", 11.75), ("F6", 12.0), ("A6", 12.25), ("G6", 12.75), ("F6", 13.0),
                   ("E6", 13.25), ("D6", 13.75)):
        M(nm, at, 0.48)
    # С-4 «Поезд» 14,5–18,5: остинато «колёса» восьмыми, мелодия ведёт к гудку
    S(["F2", "A3", "D4"], 14.4, 2.4, 0.9, attack=0.4)
    S(["C3", "Bb3", "D4", "F4"], 16.4, 2.3, 0.9, attack=0.5, swell=lambda t: 0.7 + 0.5 * t / 2.3)
    vels = (0.42, 0.28, 0.36, 0.28)
    P("D1", 14.5, 2.0, 0.45)
    M("A6", 14.5, 0.32, "celesta", 1.8)  # склейка «глаз совы → фонарь вагона»: блик
    for i in range(15):
        at = 14.5 + 0.25 * i
        pat = ("D2", "A2", "D3", "A2") if at < 16.5 else ("C2", "G2", "C3", "G2")
        P(pat[i % 4], at, 0.32, vels[i % 4], 0.8)
    for nm, at, d in (("A5", 15.0, .5), ("G5", 15.5, .5), ("F5", 16.0, .5), ("E5", 16.5, 1.0),
                      ("F5", 17.5, .5), ("G5", 18.0, .5)):
        P(nm, at, d + 0.6, 0.45)
    # С-5 «Платформа» 18,5–22,5: темнее (Gm – Eb), редкие ноты, тритон A над Eb
    S(["G2", "Bb3", "D4"], 18.4, 2.4, 0.95, attack=0.3)
    S(["Eb3", "G3", "Bb3"], 20.4, 2.4, 0.95, attack=0.6)
    P("G1", 18.5, 2.2, 0.5); P("D2", 18.5, 2.2, 0.32)
    P("Eb2", 20.5, 2.2, 0.45); P("Bb2", 20.5, 2.2, 0.3)
    for nm, at, d, v in (("D5", 19.0, 1.0, .5), ("Bb4", 20.0, .5, .45), ("A4", 20.5, 1.0, .5), ("G4", 21.5, 1.0, .45)):
        P(nm, at, d + 0.7, v)
    # С-6 «Дорога у озера» 22,5–28: педаль A в басах (тремоло, крещендо), Dm/A – Bb/A – G#dim7/A
    S(["A1", "A2"], 22.4, 5.6, 1.1, attack=0.8, release=0.25, bright=900, trem=0.45,
      swell=lambda t: 0.45 + 0.75 * (t / 5.6) ** 1.6)
    S(["D3", "F3", "A3"], 22.4, 2.3, 0.75, attack=0.6, release=0.6)
    S(["Bb2", "D3", "F3"], 24.4, 2.0, 0.85, attack=0.4, release=0.5)
    S(["G#3", "B3", "D4", "F4"], 26.2, 1.75, 1.0, attack=0.3, release=0.2, trem=0.3, trem_rate=9,
      swell=lambda t: 0.7 + 0.5 * t / 1.75)
    P("A1", 22.5, 2.0, 0.45); P("A1", 24.5, 1.8, 0.52); P("A1", 26.25, 1.6, 0.6)
    for nm, at, g in (("A5", 23.0, .42), ("A5", 24.0, .4), ("Bb5", 24.5, .45), ("A5", 25.0, .42),
                      ("A5", 25.75, .4), ("Bb5", 26.0, .42), ("B5", 26.35, .45), ("D6", 26.85, .48), ("F6", 27.35, .52)):
        M(nm, at, g, dur=1.6)
    # С-7 «Ворота» 28–30 (+хвост): разрешение в ре мажор, тема С-1 в мажоре, часы стихают
    S(["D2", "A2", "D3", "F#3", "A3", "D4"], 28.0, 5.0, 1.15, attack=0.35, release=3.0)
    P("D2", 28.0, 5.0, 0.55); P("A2", 28.0, 5.0, 0.42); P("D3", 28.0, 5.0, 0.4)
    for nm, at in (("D4", 28.0), ("F#4", 28.2), ("A4", 28.4), ("D5", 28.6)):
        P(nm, at, 4.4, 0.42)
    for nm, at, g in (("A5", 28.75, .45), ("D6", 29.0, .48), ("E6", 29.25, .45), ("F#6", 29.5, .55)):
        M(nm, at, g, "celesta", 3.2)

    # часы: «тик-так» на каждую долю; в С-6 — вдвое чаще (напряжение); на воротах — два последних удара
    times = [k * 0.5 for k in range(0, 49)] + [24.5 + 0.25 * k for k in range(0, 14)]
    times = sorted(set(round(x, 3) for x in times if x < 27.85))
    for k, at in enumerate(times):
        g = 0.55 if at < 24.5 else 0.5 + 0.25 * (at - 24.5) / 3.3
        if 11.5 <= at < 14.5:
            g *= 0.6  # слайд совы: свой механизм в звуках, часы тише
        clock.add(tick(rng, k % 2 == 1), at, g, -0.3 if k % 2 else 0.3)
    clock.add(tick(rng, False), 29.0, 0.35, 0.2)
    clock.add(tick(rng, True), 30.2, 0.22, -0.2)

    # «шторка» перед разрешением: всё, кроме басовой педали, коротко уходит
    for m in (keys, box):
        i0, i1 = int(27.7 * SR), int(27.98 * SR)
        m.buf[i0:i1] *= np.linspace(1, 0.35, i1 - i0)[:, None]
        m.buf[i1:int(28.0 * SR)] *= 0.35

    music = (space(keys, 601, 0.28) * 1.0 + space(pads, 602, 0.35) * 0.55
             + space(box, 603, 0.4) * 0.75 + space(clock, 604, 0.15, 1.2) * 0.32)
    i0, i1 = int(TAIL_FADE[0] * SR), int(TAIL_FADE[1] * SR)
    music[i0:i1] *= (0.5 + 0.5 * np.cos(np.linspace(0, np.pi, i1 - i0)))[:, None]
    music[i1:] = 0
    music = filt(sos_hp(28), music.T).T
    return fade2(music)


# ------------------------------------------------------------------------------------- луп меню
def menu_loop():
    rng = np.random.default_rng(701)
    L = 24.0
    keys, pads, box, clock = Mix(L, True), Mix(L, True), Mix(L, True), Mix(L, True)
    chords = (("D3", "A3", "F4"), ("Bb2", "F3", "D4"), ("G2", "D3", "Bb3"), ("A2", "E3", "C#4"))
    bass = (("D2", "A2"), ("Bb1", "F2"), ("G1", "D2"), ("A1", "E2"))
    for i, (ch, bs) in enumerate(zip(chords, bass)):
        at = i * 6.0 - 0.6
        pads.add(strings(list(ch), 7.4, rng, attack=1.4, release=1.6, bright=1300), at % L, 1.0)
        keys.add(piano(note(bs[0]), 6.0, rng, 0.36), i * 6.0, 1.0, -0.3)
        keys.add(piano(note(bs[1]), 6.0, rng, 0.28), i * 6.0, 1.0, -0.15)
    mel = (("A5", 1.0), ("D6", 1.5), ("E6", 2.0), ("F6", 2.5),
           ("F6", 7.0), ("E6", 7.5), ("D6", 8.0), ("Bb5", 9.0),
           ("D6", 13.0), ("Bb5", 13.5), ("G5", 14.0), ("A5", 15.0),
           ("E6", 19.0), ("C#6", 19.5), ("A5", 20.0), ("E5", 21.5))
    for nm, at in mel:
        box.add(bell_tone(note(nm), 2.6, rng, "musicbox"), at, 0.42, 0.25)
    for nm, at in (("D5", 3.5), ("A4", 10.0), ("G4", 16.0), ("A4", 22.0)):
        keys.add(piano(note(nm), 2.0, rng, 0.3), at, 1.0, pan_of(nm))
    for k in range(48):
        clock.add(tick(rng, k % 2 == 1), k * 0.5, 0.5, -0.3 if k % 2 else 0.3)
    music = (space(keys, 611, 0.3, circular=True) + space(pads, 612, 0.38, circular=True) * 0.55
             + space(box, 613, 0.42, circular=True) * 0.7 + space(clock, 614, 0.15, 1.2, True) * 0.28)
    # ФВЧ 28 Гц в частотной области (циклически, шов не появляется)
    f = np.fft.rfftfreq(len(music), 1 / SR)
    g = 1 / np.sqrt(1 + (28 / np.maximum(f, 1)) ** 4)
    return np.stack([np.fft.irfft(np.fft.rfft(music[:, c]) * g, len(music)) for c in range(2)], axis=1)


# ---------------------------------------------------------------------------------- звуки слайдов
def envelope_drop():
    rng = np.random.default_rng(801)
    y = np.zeros(int(0.6 * SR))
    place(y, paper(rng, 0.09, 220, 600, 6000), 0, 0.7)
    place(y, thud(rng, 190, 0.03, 0.3, 900), int(0.012 * SR), 0.9)
    place(y, thud(rng, 420, 0.015, 0.15, 1800), int(0.015 * SR), 0.3)  # сургучная печать о дерево
    place(y, paper(rng, 0.25, 30, 500, 3000), int(0.08 * SR), 0.15)
    return fade(trim_tail(reverb(y, room_ir(0.6, 0.45, 5000, rng), 0.15)))


def typewriter_far():
    rng = np.random.default_rng(802)
    y = np.zeros(int(2.8 * SR))
    at = 0.05
    while at < 2.2:
        hit = metal_click(rng, rng.uniform(2200, 2800), 0.01, 0.07, 0.7)
        place(y, hit, int(at * SR), rng.uniform(0.5, 1.0))
        place(y, thud(rng, rng.uniform(260, 320), 0.015, 0.08, 1500), int(at * SR), 0.5)
        at += rng.uniform(0.09, 0.2) + (0.25 if rng.random() < 0.12 else 0)
    for k in range(6):  # перевод каретки — храповик
        place(y, metal_click(rng, 3400, 0.004, 0.03, 0.5), int((2.3 + 0.03 * k) * SR), 0.4)
    y = filt(sos_lp(2600), filt(sos_hp(250), y))
    return fade(trim_tail(reverb(y, room_ir(1.2, 0.9, 3000, rng, 0.02), 0.45)))


def pen_scratch(seed, dur):
    """Стальное перо по плотной бумаге: штрихи слов с паузами и редкий тонкий писк пера."""
    rng = np.random.default_rng(seed)
    n = int(dur * SR)
    t = np.arange(n) / SR
    y = pencil(rng, dur, rate=8, bright=1.25) * 0.8
    gate = np.zeros(n)
    at = 0.03
    while at < dur - 0.1:
        ln = rng.uniform(0.18, 0.45)
        i0, i1 = int(at * SR), int(min(dur, at + ln) * SR)
        gate[i0:i1] = 1
        at += ln + rng.uniform(0.06, 0.18)
    gate = filt(sos_lp(25), gate)
    squeak = np.zeros(n)
    for _ in range(3):
        a = rng.uniform(0.1, dur - 0.2)
        ln = int(0.05 * SR)
        f = rng.uniform(3200, 4800)
        tt = np.arange(ln) / SR
        place(squeak, np.sin(2 * np.pi * f * tt * (1 + 0.02 * tt)) * np.hanning(ln), int(a * SR), 0.12)
    y = (y + squeak) * gate * np.clip(t / 0.02, 0, 1)
    return fade(trim_tail(y))


def owl_windup():
    rng = np.random.default_rng(803)
    y = np.zeros(int(1.4 * SR))
    for w, at0 in enumerate((0.0, 0.42)):  # два завода ключом: храповик + щелчок фиксации
        for k in range(5):
            place(y, metal_click(rng, 4800 + 200 * k, 0.004, 0.03, 0.6), int((at0 + 0.04 * k) * SR), 0.35)
        place(y, metal_click(rng, 3000, 0.02, 0.15, 0.9), int((at0 + 0.22) * SR), 0.9)
    n = int(0.45 * SR)  # «вжик» крыльев: пружина разжимается, мелкие шестерни
    tt = np.arange(n) / SR
    whirr = filt(sos_bp(1500, 6000), white(n, rng)) * (0.5 + 0.5 * np.sin(2 * np.pi * (55 - 40 * tt) * tt))
    whirr *= np.sin(np.pi * tt / tt[-1]) ** 0.8
    for k in range(16):
        place(whirr, metal_click(rng, 6000, 0.002, 0.01, 0.5), int(k * 0.025 * SR), 0.2)
    place(y, whirr, int(0.85 * SR), 0.5)
    return fade(trim_tail(reverb(y, room_ir(0.4, 0.3, 6000, rng), 0.1)))


def train_wheels(L, seed):
    """Перестук колёс в купе: стыки рельсов «та-та … та-та» раз в секунду, гул, дребезг. Бесшовный."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    chans = []
    hits = []
    for p in range(int(L)):
        for off in (0.0, 0.11, 0.48, 0.59):
            hits.append((p + off + rng.normal(0, 0.006), rng.uniform(0.7, 1.0)))
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        rumble = spectral(n, r2, lambda f: brown_shape(f) * band(25, 320)(f)) * 0.8
        rattle = spectral(n, r2, band(1800, 5000)) * (periodic_lfo(n, r2, 20, 70) ** 4) * 0.12
        y = rumble + rattle
        for at, g in hits:
            clk = thud(r2, r2.uniform(85, 105), 0.05, 0.3, 700)
            clk[: int(0.08 * SR)] += 0.25 * metal_click(r2, 1900, 0.01, 0.08, 0.6)
            place(y, clk, int(at * SR) + (40 if ch else 0), 1.6 * g, circular=True)
        chans.append(y)
    ir = room_ir(0.8, 0.5, 3000, rng)
    return stereo(*(reverb_circ(c, ir, 0.25) for c in chans))


def train_whistle_near():
    rng = np.random.default_rng(804)
    n = int(2.8 * SR)
    t = np.arange(n) / SR
    e = np.clip(t / 0.12, 0, 1) * np.clip((1.9 - t) / 0.35, 0, 1)
    y = sum(a * np.sin(2 * np.pi * f * t * (1 + 0.002 * np.sin(2 * np.pi * 5.5 * t)))
            for f, a in ((392, 1.0), (466.2, 0.85), (587.3, 0.6), (784, 0.25), (932, 0.1)))  # соль минор
    y = (y + 0.35 * filt(sos_bp(500, 5000), white(n, rng))) * e
    y = filt(sos_lp(3500), y)
    return fade(trim_tail(reverb(y, room_ir(2.0, 1.8, 3500, rng, 0.03), 0.35)))


def steam_hiss():
    rng = np.random.default_rng(805)
    n = int(2.4 * SR)
    t = np.arange(n) / SR
    e = np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.9) * (1 + 0.15 * np.sin(2 * np.pi * 9 * t))
    y = filt(sos_bp(1400, 9500), white(n, rng)) * e
    y += 0.3 * filt(sos_lp(250), white(n, rng)) * np.exp(-t / 0.3)
    return fade(trim_tail(reverb(y, room_ir(1.5, 1.4, 4000, rng, 0.02), 0.3)))


def car_door():
    rng = np.random.default_rng(806)
    y = np.zeros(int(0.9 * SR))
    place(y, thud(rng, 85, 0.08, 0.6, 500), 0, 1.0)
    place(y, thud(rng, 210, 0.03, 0.3, 1200), int(0.004 * SR), 0.5)
    place(y, metal_click(rng, 2400, 0.02, 0.15, 0.8), int(0.01 * SR), 0.5)  # защёлка
    for k in range(5):  # дребезг кузова
        place(y, metal_click(rng, rng.uniform(1200, 2500), 0.01, 0.06, 0.5), int((0.04 + 0.03 * k) * SR), 0.12)
    return fade(trim_tail(reverb(y, room_ir(1.0, 0.9, 4000, rng, 0.02), 0.2)))


def gate_creak():
    """Кованая створка ворот: скрип петли (металл), в конце лёгкий удар о упор."""
    rng = np.random.default_rng(807)
    dur = 1.5
    y = np.zeros(int((dur + 0.6) * SR))
    place(y, creak_sound(rng, dur, 0.2, (950, 1750, 2900, 4300), (95, 55)), int(0.03 * SR), 0.8)
    place(y, metal_click(rng, 1300, 0.08, 0.5, 0.8), int((dur + 0.02) * SR), 0.35)
    place(y, thud(rng, 120, 0.05, 0.3, 600), int((dur + 0.02) * SR), 0.3)
    return fade(trim_tail(reverb(y, room_ir(1.4, 1.2, 4500, rng, 0.03), 0.3)))


# ---------------------------------------------------------------------- вариант Б: дорожка звуков
def intro_bed(parts):
    """Все звуки слайдов на таймлайне темы. parts — уже посчитанные сигналы (те же, что в файлах)."""
    m = Mix(FILE_LEN)

    def loop_seg(x, t0, t1, fin, fout, gain, lp=None):
        n = int((t1 - t0) * SR)
        seg = np.resize(x, (n, 2)) if x.ndim == 2 else np.resize(x, n)
        if lp:
            seg = filt(sos_lp(lp), seg.T).T
        e = np.ones(n)
        a, b = int(fin * SR), int(fout * SR)
        e[:a] = np.linspace(0, 1, a)
        e[n - b:] = np.linspace(1, 0, b)
        m.add(seg * (e[:, None] if seg.ndim == 2 else e), t0, gain)

    def norm(x, lufs):
        return x * 10 ** ((lufs - G.loudness(x)) / 20)

    rain = norm(G.amb_rain_window(30, 21), -30)
    station = norm(G.amb_station(42, 22), -30)
    car = norm(G.amb_car(20, 23), -30)
    wind = norm(G.amb_wind(60, 11), -30)
    wheels = norm(parts["amb/amb_train_wheels_loop"], -30)

    def sfx(name, at, lufs, pan=0.0):
        m.add(norm(parts[name], lufs), at, 1.0, pan)

    loop_seg(rain, 0.0, 5.6, 0.4, 0.8, 1.3)                 # С-1 дождь за окном
    loop_seg(rain[int(5.0 * SR):], 5.0, 14.6, 0.6, 0.4, 0.55, lp=2500)  # С-2, С-3: та же контора, тише
    sfx("sfx/intro_typewriter_far", 0.8, -36, 0.5)          # далёкая машинка
    sfx("sfx/intro_envelope_drop", 4.55, -26, 0.0)         # конверт на стол
    sfx("sfx/intro_pen_scratch_01", 5.4, -30, 0.1)          # С-2 строка 1
    sfx("sfx/intro_pen_scratch_02", 8.9, -30, 0.1)          # строка 2
    sfx("sfx/intro_owl_windup", 11.7, -26, 0.15)            # С-3 сова
    loop_seg(wheels, 14.35, 18.75, 0.35, 0.5, 1.0)          # С-4 колёса
    sfx("sfx/intro_train_whistle", 18.05, -27, -0.2)         # гудок на склейке 18,5
    loop_seg(station, 18.4, 22.8, 0.4, 0.5, 1.0)            # С-5 станция
    sfx("sfx/intro_steam_hiss", 19.1, -30, 0.35)            # пар
    loop_seg(car, 22.4, 28.1, 0.5, 0.45, 1.0, lp=900)       # С-6 мотор (снаружи — глуше)
    sfx("sfx/intro_car_door", 28.15, -26, 0.2)              # С-7 дверца
    for k, at in enumerate((28.7, 29.15, 29.6)):
        sfx(f"sfx/step_gravel_0{k + 1}", at, -30, -0.1)
    sfx("sfx/intro_gate_creak", 29.4, -29, -0.35)           # створка
    loop_seg(wind, 27.9, FILE_LEN, 1.2, 2.0, 0.9)           # ветер панорамы VP-GATE-1
    return fade2(m.buf)


# ------------------------------------------------------------------------------------------ вывод
def write_tagged(rel, x, cat, quality=5, tags=None):
    """Как gen_audio.write, но с тегами Vorbis (таймкоды слайдов)."""
    x = G.normalize(np.asarray(x, dtype=np.float64), cat)
    path = os.path.join(ROOT, rel + ".ogg")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    ch = 1 if x.ndim == 1 else x.shape[1]
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2")
    meta = []
    for k, v in (tags or {}).items():
        meta += ["-metadata", f"{k}={v}"]
    with tempfile.TemporaryDirectory() as td:
        wav = os.path.join(td, "a.wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(ch)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", str(quality),
                        "-map_metadata", "-1", *meta, path], check=True)
    G.WRITTEN.append((rel, len(x) / SR, ch))
    return x


ACCENTS = [
    (0.0, "часы и бас: начало темы"), (1.0, "шкатулка: тема (ре минор)"),
    (4.55, "звук: конверт ложится на стол (за 0,45 с до склейки)"),
    (5.0, "склейка С-1→С-2: смена аккорда (Bb), вступает фортепиано"),
    (5.4, "звук: перо, строка 1"), (8.9, "звук: перо, строка 2"),
    (11.5, "склейка С-2→С-3: разрешение в Dm, шкатулка заведена"),
    (14.5, "склейка С-3→С-4: остинато «колёса»"),
    (18.5, "склейка С-4→С-5: гудок (звук), Gm, темнее"),
    (22.5, "склейка С-5→С-6: басовая педаль A, тремоло, крещендо"),
    (24.5, "часы вдвое чаще"), (26.25, "G#dim7 — пик напряжения (пальто)"),
    (27.7, "«шторка»: всё, кроме басов, приглушается"),
    (28.0, "склейка С-6→С-7: разрешение в ре мажор, часы смолкают"),
    (30.0, "конец показа: аккорд держится, переход в панораму"),
    (30.8, "начало встроенного затухания"), (33.0, "конец файла"),
]


def cues_json():
    return {
        "file": "res://assets/audio/music/intro_theme.ogg",
        "bpm": 120, "beat_s": 0.5,
        "show_end_s": SHOW_END, "file_len_s": FILE_LEN, "tail_fade_s": list(TAIL_FADE),
        "skip_fade_out_s": 0.8,
        "slides": [{"id": i, "title": tl, "start_s": s, "end_s": round(s + d, 3), "dur_s": d}
                   for i, tl, s, d in SLIDES],
        "accents": [{"t_s": t, "what": w} for t, w in ACCENTS],
        "bed": "res://assets/audio/sfx/intro_sfx_bed.ogg",
        "note": "Временная музыка (синтез gen_music.py). Таймкоды — раскадровка writer.md 1.2. "
                "Тап ускоряет: вариант А — музыка идёт своим ходом; вариант Б — seek на начало следующего "
                "слайда с кроссфейдом 0,15 с. Пропуск: затухание skip_fade_out_s.",
    }


def build(only):
    def want(name):
        return not only or any(name.split("/")[-1].startswith(p) for p in only)

    parts = {}
    sfx_jobs = [
        ("sfx/intro_envelope_drop", envelope_drop, "paper"),
        ("sfx/intro_typewriter_far", typewriter_far, "amb1"),
        ("sfx/intro_pen_scratch_01", lambda: pen_scratch(811, 1.6), "paper"),
        ("sfx/intro_pen_scratch_02", lambda: pen_scratch(812, 1.1), "paper"),
        ("sfx/intro_owl_windup", owl_windup, "mech"),
        ("sfx/intro_train_whistle", train_whistle_near, "amb1"),
        ("sfx/intro_steam_hiss", steam_hiss, "amb1"),
        ("sfx/intro_car_door", car_door, "door"),
        ("sfx/intro_gate_creak", gate_creak, "door"),
        ("amb/amb_train_wheels_loop", lambda: train_wheels(16, 821), "amb"),
    ]
    need_bed = want("intro_sfx_bed")
    for name, fn, cat in sfx_jobs:
        if want(name) or need_bed:
            parts[name] = fn()
            if want(name):
                q = 3 if "_loop" in name else 5
                write_tagged(name, parts[name], cat, q)
    for k in range(1, 4):
        parts[f"sfx/step_gravel_0{k}"] = G.step_gravel(99 + k)

    theme = bed = None
    if want("intro_theme") or want("intro_preview"):
        theme = intro_theme()
        if want("intro_theme"):
            tags = {"TITLE": "Owl Hill - intro theme (temp)", "ARTIST": "Owlight (synth, gen_music.py)",
                    "COMMENT": "Temporary synth music. Slide cues in intro_theme.cues.json",
                    "BPM": "120", "SHOW_END": f"{SHOW_END:.3f}"}
            for i, tl, s, d in SLIDES:
                tags[f"CUE_{i}"] = f"{s:.3f}"
            tags["CUES"] = ",".join(f"{s:.3f}" for _, _, s, _ in SLIDES)
            theme = write_tagged("music/intro_theme", theme, "music", 6, tags)
            with open(os.path.join(ROOT, "music", "intro_theme.cues.json"), "w", encoding="utf-8") as fh:
                json.dump(cues_json(), fh, ensure_ascii=False, indent=2)
                fh.write("\n")
        else:
            theme = G.normalize(theme, "music")
    if need_bed or want("intro_preview"):
        bed = intro_bed(parts)
        if need_bed:
            bed = write_tagged("sfx/intro_sfx_bed", bed, "bed", 5,
                               {"TITLE": "Intro SFX bed (temp)", "COMMENT": "Aligned to intro_theme cues"})
        else:
            bed = G.normalize(bed, "bed")
    if want("menu_loop"):
        x = menu_loop()
        print(f"loop seam music/menu_loop: jump/p99_step = {G.loop_check(x):.2f}")
        write_tagged("music/menu_loop", x, "music_bg", 6, {"TITLE": "Owl Hill - menu loop (temp)",
                                                          "ARTIST": "Owlight (synth, gen_music.py)",
                                                          "LOOP": "seamless, 24 s, 12 bars @120"})
    if want("intro_preview") and theme is not None and bed is not None:
        mix = theme * 0.85 + bed * 0.9
        mix *= min(1.0, G.PEAK / np.max(np.abs(mix)))
        os.makedirs(DRAFTS, exist_ok=True)
        pcm = (np.clip(mix, -1, 1) * 32767).astype("<i2")
        with tempfile.TemporaryDirectory() as td:
            wav = os.path.join(td, "a.wav")
            with wave.open(wav, "wb") as w:
                w.setnchannels(2)
                w.setsampwidth(2)
                w.setframerate(SR)
                w.writeframes(pcm.tobytes())
            out = os.path.join(DRAFTS, "intro_preview_mix_v1.mp3")
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-c:a", "libmp3lame", "-b:a", "128k",
                            out], check=True)
        print(f"preview -> {out}")
    for rel, dur, ch in G.WRITTEN:
        print(f"{rel:36s} {dur:6.2f} s  {'mono' if ch == 1 else 'stereo'}")


if __name__ == "__main__":
    build(sys.argv[1:])
