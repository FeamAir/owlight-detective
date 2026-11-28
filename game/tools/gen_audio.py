#!/usr/bin/env python3
"""Синтез временных звуков среза 01 (решения владельца №19, №23: только бесплатные средства).

Все звуки делаются здесь с нуля (numpy/scipy), без чужих сэмплов: лицензия — собственная работа
Owlight, ограничений нет (в реестре помечено как CC0-эквивалент / собственность компании).

Запуск:  python3 game/tools/gen_audio.py            # всё
         python3 game/tools/gen_audio.py step_ amb_  # только имена с этими префиксами
Нужно:  python3 + numpy + scipy, ffmpeg с libvorbis. pyloudnorm — необязательно (иначе RMS-нормализация).
Выход:  game/assets/audio/{sfx,amb,ui}/*.ogg  (OGG Vorbis 44,1 кГц; эффекты моно, окружение стерео).

Лупы окружения бесшовные: шум фильтруется в частотной области (циклическая свёртка), огибающие
собираются из гармоник 1/L, события раскладываются по кругу (mod L), реверберация — циклическая.
Сиды фиксированы: повторный запуск даёт те же файлы.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
import wave

import numpy as np
from scipy import signal

SR = 44100
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "audio"))

try:
    import pyloudnorm  # type: ignore
except Exception:  # pragma: no cover
    pyloudnorm = None

# Целевая громкость по категориям (LUFS, интегральная; для коротких — по окну с паузой).
TARGET = {
    "step": -24.0, "amb": -30.0, "amb1": -32.0, "ui": -24.0, "mech": -21.0,
    "paper": -25.0, "sting": -20.0, "door": -22.0,
}
PEAK = 10 ** (-1.0 / 20)  # потолок пика −1 dBFS


# ----------------------------------------------------------------------------------------- базовое
def t_axis(dur: float) -> np.ndarray:
    return np.arange(int(dur * SR)) / SR


def white(n: int, rng) -> np.ndarray:
    return rng.standard_normal(n)


def spectral(n: int, rng, shape) -> np.ndarray:
    """Циклический шум с заданной АЧХ shape(f) -> амплитуда. Периодичен по длине n (бесшовный)."""
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    g = shape(np.maximum(f, 1.0))
    out = np.fft.irfft(spec * g, n)
    return out / (np.std(out) + 1e-12)


def pink_shape(f):
    return 1 / np.sqrt(f)


def brown_shape(f):
    return 1 / f


def band(lo, hi, order=2):
    """Гладкий полосовой «колокол» для spectral()."""
    def s(f):
        a = 1 / np.sqrt(1 + (lo / f) ** (2 * order)) if lo else 1.0
        b = 1 / np.sqrt(1 + (f / hi) ** (2 * order)) if hi else 1.0
        return a * b
    return s


def sos_bp(lo, hi, order=2):
    return signal.butter(order, [lo, hi], btype="bandpass", fs=SR, output="sos")


def sos_lp(fc, order=2):
    return signal.butter(order, fc, btype="lowpass", fs=SR, output="sos")


def sos_hp(fc, order=2):
    return signal.butter(order, fc, btype="highpass", fs=SR, output="sos")


def filt(sos, x):
    return signal.sosfilt(sos, x)


def modal(n: int, modes, exc: np.ndarray | None = None, rng=None) -> np.ndarray:
    """Модальный синтез: сумма затухающих синусов (freq, decay_s, amp). exc — возбуждение (свёртка)."""
    t = np.arange(n) / SR
    y = np.zeros(n)
    for f, d, a in modes:
        ph = rng.uniform(0, 2 * np.pi) if rng is not None else 0.0
        y += a * np.exp(-t / d) * np.sin(2 * np.pi * f * t + ph)
    if exc is not None:
        y = signal.fftconvolve(exc, y)[:n]
    return taper(y)


def taper(y, frac=0.25):
    """Плавный спад в конце буфера: обрезанный хвост резонатора не даёт щелчка."""
    k = max(1, int(len(y) * frac))
    y[-k:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, k))
    return y


def env_exp(n, attack, decay):
    t = np.arange(n) / SR
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    return a * np.exp(-np.maximum(t - attack, 0) / decay)


def place(dst: np.ndarray, src: np.ndarray, at: int, gain=1.0, circular=False):
    n = len(src)
    if circular:
        idx = (np.arange(n) + at) % len(dst)
        np.add.at(dst, idx, src * gain)
    else:
        end = min(len(dst), at + n)
        if at < len(dst):
            dst[at:end] += src[: end - at] * gain


def room_ir(dur, rt60, lp=6000, rng=None, predelay=0.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    ir = rng.standard_normal(n) * np.exp(-6.91 * t / rt60)
    ir = filt(sos_lp(lp), ir)
    pd = int(predelay * SR)
    ir = np.concatenate([np.zeros(pd), ir])
    return ir / np.sqrt(np.sum(ir ** 2))


def reverb(x, ir, wet=0.3):
    y = signal.fftconvolve(x, ir)[: len(x) + len(ir)]
    dry = np.concatenate([x, np.zeros(len(y) - len(x))])
    return dry * (1 - wet) + y * wet


def reverb_circ(x, ir, wet=0.3):
    """Циклическая реверберация для лупов: хвост заворачивается в начало."""
    n = len(x)
    h = np.zeros(n)
    h[: min(n, len(ir))] = ir[:n]
    y = np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(h), n)
    return x * (1 - wet) + y * wet


def periodic_lfo(n, rng, k_lo=1, k_hi=12, smooth=1.0):
    """Медленная периодическая огибающая 0..1 из гармоник 1/L (бесшовная)."""
    t = np.arange(n) / n
    y = np.zeros(n)
    for k in range(k_lo, k_hi + 1):
        y += rng.standard_normal() / (k ** smooth) * np.cos(2 * np.pi * k * t + rng.uniform(0, 2 * np.pi))
    y = (y - y.min()) / (y.max() - y.min() + 1e-12)
    return y


def fade(x, fin=0.002, fout=0.01):
    n = len(x)
    a, b = int(fin * SR), int(fout * SR)
    if a:
        x[:a] *= np.linspace(0, 1, a)
    if b:
        x[n - b:] *= np.linspace(1, 0, b)
    return x


def trim_tail(x, thresh_db=-70):
    a = np.abs(x) if x.ndim == 1 else np.max(np.abs(x), axis=1)
    thr = a.max() * 10 ** (thresh_db / 20)
    idx = np.nonzero(a > thr)[0]
    end = idx[-1] + int(0.01 * SR) if len(idx) else len(a)
    return x[: min(end, len(x))]


# ----------------------------------------------------------------------------------- нормализация
def loudness(x):
    xx = x if x.ndim == 2 else x[:, None]
    if len(xx) < int(0.5 * SR):  # короткие: дополняем тишиной до 0,5 с (окна LUFS 400 мс)
        xx = np.vstack([xx, np.zeros((int(0.5 * SR) - len(xx), xx.shape[1]))])
    if pyloudnorm is not None:
        try:
            m = pyloudnorm.Meter(SR, block_size=0.4)
            v = m.integrated_loudness(xx if xx.shape[1] > 1 else xx[:, 0])
            if np.isfinite(v):
                return v
        except Exception:
            pass
    rms = np.sqrt(np.mean(xx ** 2))
    return 20 * np.log10(rms + 1e-12) - 0.7


def normalize(x, cat):
    lu = loudness(x)
    tgt = TARGET[cat] - (4.0 if len(x) < 0.15 * SR else 0.0)  # короткие щелчки: на слух громче, чем по LUFS
    g = 10 ** ((tgt - lu) / 20)
    y = x * g
    pk = np.max(np.abs(y))
    if pk > PEAK:
        y *= PEAK / pk
    return y


# ------------------------------------------------------------------------------------------ вывод
WRITTEN: list[tuple[str, float, int]] = []


def write(rel: str, x: np.ndarray, cat: str, quality=5):
    x = normalize(np.asarray(x, dtype=np.float64), cat)
    path = os.path.join(ROOT, rel + ".ogg")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    ch = 1 if x.ndim == 1 else x.shape[1]
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with tempfile.TemporaryDirectory() as td:
        wav = os.path.join(td, "a.wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(ch)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-c:a", "libvorbis",
                        "-q:a", str(quality), "-map_metadata", "-1", path], check=True)
    WRITTEN.append((rel, len(x) / SR, ch))


def stereo(l, r):
    return np.stack([l, r], axis=1)


# ===================================================================================== ШАГИ
def step_gravel(seed):
    rng = np.random.default_rng(seed)
    n = int(0.55 * SR)
    y = np.zeros(n)
    # пятка, затем перекат: облако микрощелчков камешков
    for phase_t, phase_len, count, g in ((0.0, 0.12, 70, 1.0), (0.14, 0.22, 55, 0.6)):
        for _ in range(count):
            at = int((phase_t + rng.beta(1.3, 3.0) * phase_len) * SR)
            ln = int(rng.uniform(0.002, 0.007) * SR)
            fc = rng.uniform(1800, 6500)
            g1 = white(ln, rng) * np.exp(-np.arange(ln) / (ln / 3))
            g1 = filt(sos_bp(fc * 0.6, min(fc * 1.5, 20000)), g1)
            place(y, g1, at, g * rng.uniform(0.2, 1.0))
    thump = filt(sos_lp(160), white(n, rng)) * env_exp(n, 0.004, 0.035) * 3.0
    y = y + thump
    y = filt(sos_hp(60), y)
    ir = room_ir(0.3, 0.25, 5000, rng)
    return fade(trim_tail(reverb(y, ir, 0.12)))


def step_grass(seed):
    rng = np.random.default_rng(seed)
    n = int(0.6 * SR)
    t = np.arange(n) / SR
    y = np.zeros(n)
    for t0, dur, g in ((0.0, 0.18, 1.0), (0.13, 0.24, 0.7)):
        ln = int(dur * SR)
        e = np.sin(np.pi * np.linspace(0, 1, ln)) ** 1.5
        s = filt(sos_bp(rng.uniform(350, 600), rng.uniform(2500, 3800)), white(ln, rng)) * e
        place(y, s, int(t0 * SR), g)
    # стебли: редкие сухие щелчки, сырость: мягкий низ
    for _ in range(rng.integers(6, 14)):
        at = int(rng.uniform(0.02, 0.3) * SR)
        ln = int(0.003 * SR)
        place(y, filt(sos_hp(2500), white(ln, rng)) * np.hanning(ln), at, rng.uniform(0.1, 0.35))
    squelch = filt(sos_lp(300), white(n, rng)) * env_exp(n, 0.02, 0.06) * 1.2
    y = y + squelch * (0.6 + 0.4 * rng.random())
    y *= np.exp(-t / 0.4)
    return fade(trim_tail(y))


def step_wood(seed, creak=False):
    rng = np.random.default_rng(seed)
    n = int(0.7 * SR)
    sc = rng.uniform(0.92, 1.08)
    modes = [(f * sc, d, a) for f, d, a in
             ((96, 0.06, 1.0), (152, 0.05, 0.8), (231, 0.04, 0.6), (347, 0.03, 0.45),
              (512, 0.025, 0.35), (790, 0.02, 0.25), (1210, 0.015, 0.15))]
    y = np.zeros(n)
    for t0, g, lp in ((0.0, 1.0, 1800), (0.085 + rng.uniform(0, 0.03), 0.45, 1200)):
        ln = int(0.006 * SR)
        exc = filt(sos_lp(lp), white(ln, rng)) * np.hanning(ln)
        hit = modal(int(0.35 * SR), modes, exc, rng)
        place(y, hit, int(t0 * SR), g)
    knock = filt(sos_bp(1500, 4500), white(int(0.004 * SR), rng)) * 0.3
    place(y, knock, 0)
    if creak:
        y = y + 0.25 * creak_sound(rng, 0.25, 0.12, (520, 880, 1500), rate=(140, 90), n_total=n)
    # глухой отзвук воды под настилом
    y = y + 0.15 * filt(sos_lp(250), white(n, rng)) * env_exp(n, 0.02, 0.12)
    ir = room_ir(0.4, 0.35, 4000, rng)
    return fade(trim_tail(reverb(y, ir, 0.1)))


def step_tile(seed):
    rng = np.random.default_rng(seed)
    n = int(0.6 * SR)
    sc = rng.uniform(0.9, 1.1)
    y = np.zeros(n)
    # пятка: твёрдый щелчок по камню
    ln = int(0.0025 * SR)
    exc = white(ln, rng) * np.hanning(ln)
    heel = modal(int(0.15 * SR), [(1150 * sc, 0.018, 1.0), (1830 * sc, 0.012, 0.6), (2950 * sc, 0.008, 0.5),
                                  (4400 * sc, 0.005, 0.3), (180 * sc, 0.03, 0.8)], exc, rng)
    place(y, heel, 0, 1.0)
    # носок: шарканье
    sl = int(0.07 * SR)
    sh = filt(sos_bp(900, 5000), white(sl, rng)) * np.sin(np.pi * np.linspace(0, 1, sl)) ** 2
    place(y, sh, int(rng.uniform(0.09, 0.12) * SR), 0.12)
    ln2 = int(0.002 * SR)
    toe = modal(int(0.1 * SR), [(1350 * sc, 0.012, 1.0), (2600 * sc, 0.007, 0.5)], white(ln2, rng) * np.hanning(ln2), rng)
    place(y, toe, int(rng.uniform(0.1, 0.13) * SR), 0.35)
    ir = room_ir(0.6, 0.45, 5500, rng, 0.006)  # маленькая комната сторожки
    return fade(trim_tail(reverb(y, ir, 0.28)))


# ============================================================================ ПРИМИТИВЫ ЗВУКОВ
def creak_sound(rng, dur, attack, formants, rate=(120, 60), n_total=None):
    """Скрип: трение stick-slip — поезд импульсов с плавающей частотой через деревянные резонансы."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    r0, r1 = rate
    f_inst = r0 + (r1 - r0) * (t / dur) + 15 * np.sin(2 * np.pi * rng.uniform(2, 5) * t)
    f_inst *= 1 + 0.08 * filt(sos_lp(30), white(n, rng)) / 0.05
    f_inst = np.clip(f_inst, 20, 2000)
    ph = np.cumsum(f_inst) / SR
    pulses = np.diff(np.floor(ph), prepend=0) > 0
    x = pulses.astype(float) * (0.6 + 0.4 * rng.random(n))
    y = np.zeros(n)
    for i, fc in enumerate(formants):
        y += filt(sos_bp(fc * 0.85, fc * 1.18), x) * (1.0 / (i + 1))
    e = np.clip(t / attack, 0, 1) * np.clip((dur - t) / 0.05, 0, 1)
    y *= e
    if n_total:
        y = np.concatenate([y, np.zeros(max(0, n_total - n))])[:n_total]
    return y / (np.max(np.abs(y)) + 1e-9)


def metal_click(rng, base=3200, decay=0.012, n=0.08, bright=1.0):
    ln = int(0.0012 * SR)
    exc = white(ln, rng) * np.hanning(ln)
    ratios = (1.0, 1.59, 2.41, 3.37, 4.6)
    modes = [(base * r * rng.uniform(0.98, 1.02), decay / (1 + 0.5 * i), bright ** i * (1 / (i + 1) ** 0.5))
             for i, r in enumerate(ratios)]
    return modal(int(n * SR), modes, exc, rng)


def bell_tone(f, dur, rng, kind="celesta", amp=1.0):
    """Мягкий колокольчик / музыкальная шкатулка / маримба без «синтетического бипа»."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    if kind == "musicbox":
        parts = ((1, 1.6, 1.0), (2.0, 0.7, 0.15), (5.4, 0.25, 0.25), (11.8, 0.08, 0.1))
    elif kind == "marimba":
        parts = ((1, 0.45, 1.0), (3.93, 0.12, 0.35), (9.2, 0.04, 0.1))
    else:  # celesta
        parts = ((1, 1.1, 1.0), (2.0, 0.5, 0.25), (3.0, 0.25, 0.1), (4.16, 0.15, 0.08))
    y = np.zeros(n)
    for r, d, a in parts:
        if f * r < SR / 2.2:
            y += a * np.exp(-t / d) * np.sin(2 * np.pi * f * r * t + rng.uniform(0, 6.28))
    att = int(0.002 * SR)
    y[:att] *= np.linspace(0, 1, att)
    click = filt(sos_hp(3000), white(int(0.003 * SR), rng)) * 0.05
    y[: len(click)] += click
    return taper(y) * amp


def note(name):
    names = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    base = names[name[0]]
    i = 1
    if name[1] in "#b":
        base += 1 if name[1] == "#" else -1
        i = 2
    octv = int(name[i:])
    return 440.0 * 2 ** ((base + (octv - 4) * 12) / 12)


def pencil(rng, dur, rate=12, bright=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    am = 0.5 + 0.5 * np.sin(2 * np.pi * rate * t + 0.5 * np.sin(2 * np.pi * 3 * t)) ** 2
    y = filt(sos_bp(2200, 7500 * bright), white(n, rng)) * am
    y += 0.3 * filt(sos_bp(500, 1500), white(n, rng)) * am
    e = np.clip(t / 0.02, 0, 1) * np.clip((dur - t) / 0.04, 0, 1)
    return y * e


def paper(rng, dur, density=25, lo=700, hi=6500):
    n = int(dur * SR)
    y = np.zeros(n)
    cnt = int(density * dur)
    for _ in range(cnt):
        ln = int(rng.uniform(0.004, 0.04) * SR)
        fc = rng.uniform(lo, hi)
        b = filt(sos_bp(max(200, fc * 0.5), min(fc * 1.8, 19000)), white(ln, rng)) * np.hanning(ln)
        place(y, b, int(rng.uniform(0, dur) * SR), rng.uniform(0.2, 1.0))
    t = np.arange(n) / SR
    y += 0.2 * filt(sos_bp(lo, hi), white(n, rng))
    return y * np.sin(np.pi * t / dur) ** 0.7


def thud(rng, f=110, decay=0.05, n=0.25, lp=600):
    ln = int(0.008 * SR)
    exc = filt(sos_lp(lp), white(ln, rng)) * np.hanning(ln)
    return modal(int(n * SR), [(f, decay, 1.0), (f * 1.7, decay * 0.6, 0.5), (f * 2.6, decay * 0.4, 0.25)], exc, rng)


def water_drop(rng, f0=None, dur=0.06):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f0 = f0 or rng.uniform(900, 2200)
    f = f0 * (1 + 1.6 * t / dur)
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / (dur / 3.5))
    y[: int(0.0015 * SR)] += white(int(0.0015 * SR), rng) * 0.3
    return y


def crow_caw(rng, f0=420, dur=0.3, harsh=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = f0 * (1.08 - 0.15 * t / dur) * (1 + 0.02 * np.sin(2 * np.pi * 30 * t))
    ph = np.cumsum(f) / SR
    saw = 2 * (ph % 1) - 1
    src = saw + harsh * 0.6 * filt(sos_bp(500, 4000), white(n, rng))
    src *= 1 + 0.5 * np.sign(np.sin(2 * np.pi * f0 / 2 * t))  # «рык» субгармоники
    y = filt(sos_bp(900, 1500), src) + 0.6 * filt(sos_bp(1900, 2600), src) + 0.3 * filt(sos_bp(3000, 3800), src)
    e = np.clip(t / 0.03, 0, 1) * np.clip((dur - t) / 0.08, 0, 1)
    return y * e


# ================================================================================ ОКРУЖЕНИЕ
def amb_wind(L, seed, lo=150, hi=900, gust_k=(1, 10)):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    out = []
    gust = 0.35 + 0.65 * periodic_lfo(n, rng, *gust_k)
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        a = spectral(n, r2, lambda f: pink_shape(f) * band(lo, hi)(f))
        b = spectral(n, r2, lambda f: pink_shape(f) * band(hi * 0.8, hi * 3)(f))  # верх «свистит» на порывах
        out.append(a * gust + 0.5 * b * gust ** 2.5)
    return stereo(*out)


def amb_leaves(L, seed):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    gust = periodic_lfo(n, rng, 1, 14) ** 2
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        base = spectral(n, r2, band(1800, 9000))
        # шелест: плотные короткие «искры», плотность растёт с порывом
        y = np.zeros(n)
        count = int(L * 90)
        times = r2.uniform(0, n, count).astype(int)
        keep = r2.random(count) < 0.15 + 0.85 * gust[times]
        for at in times[keep]:
            ln = int(r2.uniform(0.002, 0.012) * SR)
            fc = r2.uniform(2000, 8000)
            g = filt(sos_bp(fc * 0.6, min(fc * 1.6, 19000)), white(ln, r2)) * np.hanning(ln)
            place(y, g, at, r2.uniform(0.1, 1.0), circular=True)
        y = y / (np.std(y) + 1e-9)
        chans.append(base * (0.1 + 0.6 * gust) + 0.6 * y * (0.1 + gust))
    return stereo(*chans)


def amb_water_pier(L, seed):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    t = np.arange(n) / n
    # волна: период ~3,3 с, слегка неровный, кратен длине лупа
    k = int(round(L / 3.3))
    wave_env = np.zeros(n)
    for j, (kk, a) in enumerate(((k, 1.0), (k * 2, 0.35), (k + 3, 0.4), (k - 2, 0.3))):
        wave_env += a * np.cos(2 * np.pi * kk * t + rng.uniform(0, 6.28))
    wave_env = np.clip((wave_env - wave_env.min()) / (wave_env.max() - wave_env.min()), 0, 1) ** 2.2
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        lap = spectral(n, r2, lambda f: pink_shape(f) * band(120, 1400)(f))
        hiss = spectral(n, r2, band(1500, 6000))
        y = lap * (0.15 + wave_env) + 0.15 * hiss * wave_env
        # «клоп» под досками на гребне волны и мелкие капли
        peaks = signal.find_peaks(wave_env, distance=int(1.5 * SR), height=0.5)[0]
        for p in peaks:
            ln = int(0.09 * SR)
            clop = modal(ln, [(r2.uniform(230, 330), 0.03, 1.0), (r2.uniform(520, 700), 0.02, 0.5)],
                         filt(sos_lp(900), white(int(0.01 * SR), r2)), r2)
            place(y, clop * 4, p + int(r2.uniform(-0.1, 0.1) * SR), r2.uniform(0.4, 1.0), circular=True)
            for _ in range(r2.integers(1, 4)):
                place(y, water_drop(r2, r2.uniform(700, 1600), 0.05), p + int(r2.uniform(0.05, 0.5) * SR),
                      r2.uniform(0.2, 0.6), circular=True)
        chans.append(y)
    ir = room_ir(1.2, 1.0, 4000, rng)
    return stereo(*(reverb_circ(c, ir, 0.15) for c in chans))


def amb_drip(L, seed, rate=1.6):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    chans = [np.zeros(n), np.zeros(n)]
    cnt = int(L * rate)
    for _ in range(cnt):
        at = int(rng.uniform(0, n))
        pan = rng.uniform(0.1, 0.9)
        kind = rng.random()
        if kind < 0.45:      # капля в лужу
            s = water_drop(rng, None, rng.uniform(0.04, 0.08))
        elif kind < 0.8:     # капля по листу
            ln = int(0.012 * SR)
            s = filt(sos_bp(1200, 5000), white(ln, rng)) * np.exp(-np.arange(ln) / (ln / 5))
        else:                # капля по доске / жести
            s = metal_click(rng, rng.uniform(1500, 2600), 0.02, 0.1, 0.6) * 0.5
        g = rng.uniform(0.15, 1.0) ** 1.5
        place(chans[0], s, at, g * (1 - pan), circular=True)
        place(chans[1], s, at, g * pan, circular=True)
    bed = [spectral(n, np.random.default_rng(seed + c), lambda f: pink_shape(f) * band(200, 3000)(f)) * 0.01
           for c in range(2)]
    ir = room_ir(1.0, 0.8, 5000, rng)
    return stereo(*(reverb_circ(chans[c] + bed[c], ir, 0.25) for c in range(2)))


def amb_gatehouse(L, seed):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    gust = 0.4 + 0.6 * periodic_lfo(n, rng, 1, 6)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        tone = spectral(n, r2, lambda f: brown_shape(f) * band(40, 400)(f)) * 0.5
        wind = spectral(n, r2, lambda f: pink_shape(f) * band(100, 350)(f)) * gust * 0.6  # ветер за стеной
        chans.append(tone + wind)
    return stereo(*chans)


def amb_recorders(L, seed):
    """Часовые барабаны самописцев: тихое частое тиканье (4 удара/с), два прибора чуть разного темпа."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    chans = [np.zeros(n), np.zeros(n)]
    for dev, (beats, pan, base) in enumerate(((int(L * 4), 0.35, 5200), (int(L * 4) - int(L / 10), 0.7, 6100))):
        step = n / beats
        for i in range(beats):
            at = int(i * step + rng.normal(0, 0.0007) * SR)
            c = metal_click(rng, base * (1.0 if i % 2 else 0.93), 0.004, 0.03, 0.5)
            g = 0.5 * rng.uniform(0.85, 1.0)
            place(chans[0], c, at, g * (1 - pan), circular=True)
            place(chans[1], c, at, g * pan, circular=True)
    ir = room_ir(0.5, 0.4, 6000, rng, 0.004)
    return stereo(*(np.roll(reverb_circ(c, ir, 0.3), int(0.12 * SR)) for c in chans))


def amb_wallclock(L, seed, beat=0.5):
    """Ходики: «тик-так» с маятником, 2 удара в секунду, деревянный корпус."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    beats = int(round(L / beat))
    y = np.zeros(n)
    step = n / beats
    for i in range(beats):
        at = int(i * step + (0.008 * SR if i % 2 else 0))  # лёгкая «хромота» хода
        f = 2600 if i % 2 == 0 else 2150
        c = metal_click(rng, f, 0.01, 0.12, 0.6)
        body = modal(int(0.12 * SR), [(420, 0.03, 1.0), (980, 0.02, 0.6)],
                     white(int(0.001 * SR), rng), rng) * 0.6
        place(y, c + body, at, rng.uniform(0.9, 1.0), circular=True)
    ir = room_ir(0.5, 0.4, 6000, rng, 0.004)
    y = np.roll(reverb_circ(y, ir, 0.3), int(beat * SR / 2))  # шов — между ударами
    return stereo(y * 0.9, y * 0.75)  # ходики слева-центр; движок может панорамировать по yaw


def amb_fountain(L, seed):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        bed = spectral(n, r2, band(600, 5000)) * 0.25
        y = np.zeros(n)
        for _ in range(int(L * 35)):
            s = water_drop(r2, r2.uniform(500, 1600), r2.uniform(0.015, 0.04))
            place(y, s, int(r2.uniform(0, n)), r2.uniform(0.05, 0.4), circular=True)
        chans.append(bed + y)
    ir = room_ir(0.8, 0.6, 5000, rng)
    return stereo(*(reverb_circ(c, ir, 0.2) for c in chans))


def amb_rain_window(L, seed):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    gust = 0.6 + 0.4 * periodic_lfo(n, rng, 1, 8)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        outside = spectral(n, r2, lambda f: pink_shape(f) * band(300, 2500)(f)) * gust
        y = np.zeros(n)
        for _ in range(int(L * 60)):  # капли по стеклу
            ln = int(0.006 * SR)
            s = modal(int(0.03 * SR), [(r2.uniform(2500, 4500), 0.006, 1.0)], white(ln, r2) * np.hanning(ln), r2)
            place(y, s, int(r2.uniform(0, n)), r2.uniform(0.05, 0.5), circular=True)
        chans.append(outside + 0.6 * y / (np.std(y) + 1e-9))
    ir = room_ir(0.7, 0.5, 4500, rng)
    return stereo(*(reverb_circ(c, ir, 0.2) for c in chans))


def amb_car(L, seed):
    """Салон автомобиля 1930-х: низкий четырёхтактный гул, дорога, дребезг."""
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    t = np.arange(n) / SR
    f0 = round(28 * L) / L  # целое число периодов в лупе
    wob = 0.6 * np.sin(2 * np.pi * (2 / L) * t) + 0.3 * np.sin(2 * np.pi * (5 / L) * t)
    ph = 2 * np.pi * f0 * t + wob
    eng = sum((1 / k) * np.sin(k * ph + k * 0.7) for k in range(1, 14))
    eng *= 1 + 0.3 * np.sin(ph / 2)
    chans = []
    for ch in range(2):
        r2 = np.random.default_rng(seed * 10 + ch)
        road = spectral(n, r2, lambda f: brown_shape(f) * band(30, 500)(f))
        rattle = spectral(n, r2, band(1500, 4000)) * (periodic_lfo(n, r2, 20, 60) ** 4) * 0.15
        e = np.fft.irfft(np.fft.rfft(eng) * band(20, 400)(np.maximum(np.fft.rfftfreq(n, 1 / SR), 1)), n)
        e /= np.std(e) + 1e-9
        chans.append(0.7 * e + 0.8 * road + rattle)
    return stereo(*chans)


def amb_station(L, seed):
    rng = np.random.default_rng(seed)
    n = int(L * SR)
    w = amb_wind(L, seed + 3, 120, 600, (1, 6)) * 0.7
    chans = [w[:, 0].copy(), w[:, 1].copy()]
    # пар: шипение паровоза у платформы, периодическими выдохами
    for k in range(int(L / 7)):
        at = int((k * 7 + rng.uniform(0, 3)) * SR)
        ln = int(rng.uniform(1.0, 2.2) * SR)
        s = filt(sos_bp(1500, 8000), white(ln, rng)) * np.sin(np.pi * np.linspace(0, 1, ln)) ** 0.5
        pan = rng.uniform(0.5, 0.8)
        place(chans[0], s, at, 0.35 * (1 - pan), circular=True)
        place(chans[1], s, at, 0.35 * pan, circular=True)
    ir = room_ir(1.5, 1.4, 4000, rng)
    return stereo(*(reverb_circ(c, ir, 0.3) for c in chans))


def loop_check(x):
    """Скачок на шве лупа относительно типичного шага сигнала (для отчёта)."""
    a = x if x.ndim == 1 else x[:, 0]
    jump = abs(a[0] - a[-1])
    typ = np.percentile(np.abs(np.diff(a)), 99) + 1e-12
    return jump / typ  # < 1: шов не выделяется среди обычных шагов сигнала


# ============================================================================== СБОРКА ВСЕГО
def build(only):
    def want(name):
        return not only or any(name.startswith(p) for p in only)

    jobs = []
    # --- шаги (моно, 4 варианта)
    for i in range(4):
        jobs += [
            (f"sfx/step_gravel_{i+1:02d}", lambda i=i: step_gravel(100 + i), "step"),
            (f"sfx/step_grass_{i+1:02d}", lambda i=i: step_grass(200 + i), "step"),
            (f"sfx/step_wood_{i+1:02d}", lambda i=i: step_wood(300 + i, creak=(i in (1, 3))), "step"),
            (f"sfx/step_tile_{i+1:02d}", lambda i=i: step_tile(400 + i), "step"),
        ]
    # --- окружение (стерео, бесшовные лупы)
    jobs += [
        ("amb/amb_wind_light_loop", lambda: amb_wind(60, 11), "amb"),
        ("amb/amb_wind_lake_loop", lambda: amb_wind(60, 12, 100, 600, (1, 8)), "amb"),
        ("amb/amb_leaves_loop", lambda: amb_leaves(45, 13), "amb"),
        ("amb/amb_water_pier_loop", lambda: amb_water_pier(40, 14), "amb"),
        ("amb/amb_drip_after_rain_loop", lambda: amb_drip(40, 15), "amb"),
        ("amb/amb_drip_barrel_loop", lambda: amb_drip(30, 16, 0.9), "amb"),
        ("amb/amb_fountain_trickle_loop", lambda: amb_fountain(30, 17), "amb"),
        ("amb/amb_gatehouse_room_loop", lambda: amb_gatehouse(30, 18), "amb"),
        ("amb/amb_gatehouse_recorders_loop", lambda: amb_recorders(20, 19), "amb"),
        ("amb/amb_wallclock_tick_loop", lambda: amb_wallclock(30, 20), "amb"),
        ("amb/amb_rain_window_loop", lambda: amb_rain_window(30, 21), "amb"),
        ("amb/amb_station_fog_loop", lambda: amb_station(42, 22), "amb"),
        ("amb/amb_car_interior_loop", lambda: amb_car(20, 23), "amb"),
    ]
    # --- точечные звуки окружения (моно, движок разбрасывает случайно)
    def crows(seed, n_caws, f0):
        rng = np.random.default_rng(seed)
        y = np.zeros(int(2.6 * SR))
        at = 0.05
        for _ in range(n_caws):
            place(y, crow_caw(rng, f0 * rng.uniform(0.95, 1.05), rng.uniform(0.25, 0.35)), int(at * SR))
            at += rng.uniform(0.45, 0.7)
        y = filt(sos_lp(3200), y)
        return fade(trim_tail(reverb(y, room_ir(1.8, 1.6, 3000, rng, 0.03), 0.55)))

    def jackdaw(seed, n_calls):
        rng = np.random.default_rng(seed)
        y = np.zeros(int(2.0 * SR))
        at = 0.05
        for _ in range(n_calls):
            place(y, crow_caw(rng, rng.uniform(850, 1000), rng.uniform(0.08, 0.12), 0.5), int(at * SR))
            at += rng.uniform(0.18, 0.4)
        y = filt(sos_lp(4500), y)
        return fade(trim_tail(reverb(y, room_ir(1.5, 1.4, 3500, rng, 0.03), 0.5)))

    def whistle():
        rng = np.random.default_rng(31)
        n = int(3.0 * SR)
        t = np.arange(n) / SR
        e = np.clip(t / 0.25, 0, 1) * np.clip((2.0 - t) / 0.4, 0, 1)
        y = sum(a * np.sin(2 * np.pi * f * t * (1 + 0.003 * np.sin(2 * np.pi * 5 * t)))
                for f, a in ((392, 1.0), (494, 0.8), (587, 0.6), (784, 0.2)))
        y = (y + 0.4 * filt(sos_bp(300, 2500), white(n, rng))) * e
        y = filt(sos_lp(2000), y)
        return fade(trim_tail(reverb(y, room_ir(2.5, 2.2, 2500, rng, 0.05), 0.6)))

    jobs += [
        ("amb/amb_crow_far_01", lambda: crows(41, 3, 420), "amb1"),
        ("amb/amb_crow_far_02", lambda: crows(42, 2, 380), "amb1"),
        ("amb/amb_crow_far_03", lambda: crows(43, 4, 450), "amb1"),
        ("amb/amb_jackdaw_far_01", lambda: jackdaw(44, 3), "amb1"),
        ("amb/amb_jackdaw_far_02", lambda: jackdaw(45, 5), "amb1"),
        ("amb/amb_train_whistle_far", whistle, "amb1"),
    ]

    # --- интерфейс (моно)
    def ui_tap():
        rng = np.random.default_rng(51)
        ln = int(0.001 * SR)
        y = modal(int(0.06 * SR), [(2300, 0.008, 1.0), (3900, 0.005, 0.4), (620, 0.012, 0.5)],
                  white(ln, rng) * np.hanning(ln), rng)
        return fade(trim_tail(y))

    def ui_move():  # тихий «тик» перехода между точками (под шагами)
        rng = np.random.default_rng(52)
        y = paper(rng, 0.18, 30, 1500, 5000) * 0.6
        return fade(trim_tail(y))

    def notebook(open_=True):
        rng = np.random.default_rng(53 if open_ else 54)
        n = int(0.9 * SR)
        y = np.zeros(n)
        cover = thud(rng, 150, 0.035, 0.2, 900) + 0.3 * filt(sos_bp(400, 2000), white(int(0.2 * SR), rng)) * env_exp(int(0.2 * SR), 0.003, 0.03)
        pages = paper(rng, 0.35, 60, 1000, 6000)
        if open_:
            place(y, cover, 0, 1.0)
            place(y, pages, int(0.06 * SR), 0.5)
        else:
            place(y, pages, 0, 0.4)
            place(y, cover, int(0.22 * SR), 1.0)
        return fade(trim_tail(reverb(y, room_ir(0.3, 0.25, 6000, rng), 0.12)))

    def page_turn():
        rng = np.random.default_rng(55)
        n = int(0.32 * SR)
        t = np.arange(n) / SR
        y = filt(sos_bp(900, 7000), white(n, rng)) * np.sin(np.pi * t / t[-1]) ** 2
        y += paper(rng, 0.32, 40, 1500, 6000) * 0.5
        return fade(y)

    def bag(open_=True):
        rng = np.random.default_rng(56 if open_ else 57)
        n = int(0.8 * SR)
        y = np.zeros(n)
        rustle = paper(rng, 0.45, 45, 400, 3000)
        clink = metal_click(rng, 2400, 0.05, 0.3, 0.8) + 0.6 * metal_click(rng, 3700, 0.03, 0.3, 0.8)
        if open_:
            place(y, clink, 0, 0.5)
            place(y, rustle, int(0.05 * SR), 1.0)
        else:
            place(y, rustle * np.linspace(1, 0.4, len(rustle)), 0, 0.8)
            place(y, clink, int(0.3 * SR), 0.5)
        return fade(trim_tail(y))

    def item_pickup():
        rng = np.random.default_rng(58)
        n = int(0.6 * SR)
        y = np.zeros(n)
        place(y, paper(rng, 0.25, 40, 500, 3500), 0, 0.7)
        place(y, thud(rng, 180, 0.03, 0.2, 1200), int(0.2 * SR), 0.6)
        return fade(trim_tail(y))

    def clue_new():
        rng = np.random.default_rng(59)
        n = int(1.6 * SR)
        y = np.zeros(n)
        place(y, pencil(rng, 0.32, 14), 0, 0.7)
        place(y, bell_tone(note("E6"), 1.2, rng), int(0.3 * SR), 0.35)
        place(y, bell_tone(note("B6"), 1.0, rng), int(0.42 * SR), 0.25)
        return fade(trim_tail(reverb(y, room_ir(1.0, 0.9, 6000, rng), 0.25)))

    def goal_new():
        rng = np.random.default_rng(60)
        n = int(1.8 * SR)
        y = np.zeros(n)
        stroke = pencil(rng, 0.38, 3, 0.8)
        place(y, stroke, 0, 0.8)
        place(y, bell_tone(note("G4"), 1.2, rng, "marimba"), int(0.36 * SR), 0.6)
        place(y, bell_tone(note("D5"), 1.2, rng, "marimba"), int(0.5 * SR), 0.5)
        return fade(trim_tail(reverb(y, room_ir(1.0, 0.9, 5000, rng), 0.25)))

    def thought_ready():
        rng = np.random.default_rng(61)
        n = int(2.4 * SR)
        y = np.zeros(n)
        for k, (nm, a) in enumerate((("G5", 0.6), ("B5", 0.5), ("D6", 0.45), ("G6", 0.3))):
            place(y, bell_tone(note(nm), 1.8, rng, "musicbox"), int(k * 0.13 * SR), a)
        return fade(trim_tail(reverb(y, room_ir(1.4, 1.2, 6000, rng), 0.3)))

    def hint_wait():
        rng = np.random.default_rng(62)
        n = int(1.6 * SR)
        y = np.zeros(n)
        place(y, bell_tone(note("D5"), 1.3, rng, "musicbox"), 0, 0.5)
        place(y, metal_click(rng, 4200, 0.006, 0.05, 0.5), int(0.25 * SR), 0.15)
        return fade(trim_tail(reverb(y, room_ir(1.2, 1.0, 6000, rng), 0.3)))

    def ui_back():
        rng = np.random.default_rng(63)
        ln = int(0.001 * SR)
        y = modal(int(0.06 * SR), [(1700, 0.01, 1.0), (2900, 0.006, 0.4), (480, 0.014, 0.5)],
                  white(ln, rng) * np.hanning(ln), rng)
        return fade(trim_tail(y))

    jobs += [
        ("ui/ui_tap", ui_tap, "ui"),
        ("ui/ui_back", ui_back, "ui"),
        ("ui/ui_move_tick", ui_move, "ui"),
        ("ui/ui_notebook_open", lambda: notebook(True), "ui"),
        ("ui/ui_notebook_close", lambda: notebook(False), "ui"),
        ("ui/ui_page_turn", page_turn, "ui"),
        ("ui/ui_bag_open", lambda: bag(True), "ui"),
        ("ui/ui_bag_close", lambda: bag(False), "ui"),
        ("ui/ui_item_pickup", item_pickup, "ui"),
        ("ui/ui_clue_new", clue_new, "ui"),
        ("ui/ui_goal_new", goal_new, "ui"),
        ("ui/ui_thought_ready", thought_ready, "ui"),
        ("ui/ui_hint_wait", hint_wait, "ui"),
    ]

    # --- механизмы (моно)
    def drum_click(seed):
        rng = np.random.default_rng(seed)
        n = int(0.12 * SR)
        y = np.zeros(n)
        place(y, metal_click(rng, 5200 * rng.uniform(0.95, 1.05), 0.003, 0.03, 0.4), 0, 0.25)  # храповик
        place(y, metal_click(rng, 3100 * rng.uniform(0.95, 1.05), 0.014, 0.1, 0.8), int(0.018 * SR), 1.0)
        return fade(trim_tail(y))

    def code_wrong():
        rng = np.random.default_rng(71)
        n = int(0.5 * SR)
        y = np.zeros(n)
        place(y, metal_click(rng, 1800, 0.006, 0.05, 0.4), 0, 0.25)  # ручка дёрнулась
        place(y, thud(rng, 120, 0.04, 0.25, 500), int(0.03 * SR), 1.0)   # глухой упор, без звона
        place(y, thud(rng, 210, 0.02, 0.15, 700), int(0.09 * SR), 0.35)  # отскок
        return fade(trim_tail(y))

    def code_right():
        rng = np.random.default_rng(72)
        n = int(0.9 * SR)
        y = np.zeros(n)
        place(y, metal_click(rng, 1900, 0.02, 0.3, 0.9), 0, 0.6)
        place(y, metal_click(rng, 1300, 0.06, 0.4, 0.9), int(0.06 * SR), 1.0)  # язычок ушёл
        sp = int(0.35 * SR)  # пружина: короткий «дзынь» со спадом
        tt = np.arange(sp) / SR
        spring = np.sin(2 * np.pi * np.cumsum(900 - 500 * tt / tt[-1]) / SR) * np.exp(-tt / 0.08)
        place(y, spring, int(0.07 * SR), 0.15)
        place(y, thud(rng, 160, 0.04, 0.2, 800), int(0.07 * SR), 0.6)
        return fade(trim_tail(reverb(y, room_ir(0.4, 0.3, 6000, rng), 0.12)))

    def door_creak(seed, dur, formants, rate, low=False):
        rng = np.random.default_rng(seed)
        n = int((dur + 0.6) * SR)
        y = np.zeros(n)
        cr = creak_sound(rng, dur, 0.15, formants, rate)
        place(y, cr, int(0.05 * SR), 0.8)
        air = filt(sos_lp(400 if low else 700), white(int(dur * SR), rng)) * np.sin(np.pi * np.linspace(0, 1, int(dur * SR)))
        place(y, air, 0, 0.6)
        place(y, thud(rng, 90 if low else 130, 0.06, 0.4, 600), int((dur - 0.05) * SR), 0.04)
        return fade(trim_tail(reverb(y, room_ir(0.9, 0.7, 4000, rng, 0.01), 0.2)))

    def clock_tick(seed, f):
        rng = np.random.default_rng(seed)
        return fade(trim_tail(metal_click(rng, f, 0.006, 0.05, 0.6)))

    def latch_wrong():
        rng = np.random.default_rng(81)
        n = int(0.45 * SR)
        y = np.zeros(n)
        for k, at in enumerate((0, 0.045, 0.08)):
            place(y, metal_click(rng, 2600 + 300 * k, 0.008, 0.06, 0.6), int(at * SR), 0.6 - 0.15 * k)
        place(y, thud(rng, 240, 0.02, 0.15, 900), int(0.01 * SR), 0.5)
        return fade(trim_tail(y))

    def latch_open():
        rng = np.random.default_rng(82)
        n = int(1.4 * SR)
        y = np.zeros(n)
        place(y, metal_click(rng, 2900, 0.03, 0.3, 0.9), 0, 1.0)
        place(y, metal_click(rng, 2100, 0.05, 0.3, 0.9), int(0.05 * SR), 0.7)
        place(y, creak_sound(rng, 0.35, 0.08, (1400, 2300, 3600), (260, 180)), int(0.15 * SR), 0.2)
        glass = modal(int(1.0 * SR), [(3150, 0.35, 1.0), (4870, 0.25, 0.5), (7300, 0.15, 0.3)],
                      white(int(0.001 * SR), rng), rng)
        place(y, glass, int(0.5 * SR), 0.05)
        return fade(trim_tail(reverb(y, room_ir(0.5, 0.4, 6000, rng), 0.15)))

    def key_pickup():
        rng = np.random.default_rng(83)
        n = int(0.9 * SR)
        y = np.zeros(n)
        for _ in range(9):
            place(y, metal_click(rng, rng.uniform(2500, 6000), rng.uniform(0.03, 0.08), 0.3, 0.9),
                  int(rng.beta(1.5, 3) * 0.4 * SR), rng.uniform(0.3, 1.0))
        place(y, paper(rng, 0.25, 30, 500, 3000), int(0.3 * SR), 0.3)
        return fade(trim_tail(y))

    def tape_scroll():
        rng = np.random.default_rng(84)
        n = int(0.6 * SR)
        t = np.arange(n) / SR
        y = filt(sos_bp(1200, 6000), white(n, rng)) * np.sin(np.pi * t / t[-1]) ** 1.5 * 0.6
        y += paper(rng, 0.6, 15, 1500, 5000) * 0.3
        return fade(y)

    def search_found():
        rng = np.random.default_rng(85)
        n = int(0.8 * SR)
        y = np.zeros(n)
        place(y, pencil(rng, 0.28, 6), 0, 0.8)  # обвести карандашом
        place(y, bell_tone(note("A5"), 0.6, rng, "marimba"), int(0.22 * SR), 0.3)
        return fade(trim_tail(y))

    def gravel_touch():
        return step_gravel(150)[: int(0.25 * SR)] * np.linspace(1, 0.2, int(0.25 * SR))

    jobs += [
        ("sfx/mech_drum_click_01", lambda: drum_click(61), "mech"),
        ("sfx/mech_drum_click_02", lambda: drum_click(62), "mech"),
        ("sfx/mech_drum_click_03", lambda: drum_click(63), "mech"),
        ("sfx/mech_code_wrong", code_wrong, "mech"),
        ("sfx/mech_code_right", code_right, "mech"),
        ("sfx/door_gatehouse_open", lambda: door_creak(73, 1.3, (480, 820, 1350, 2200), (150, 70)), "door"),
        ("sfx/door_front_open", lambda: door_creak(74, 1.8, (300, 560, 980, 1700), (110, 50), True), "door"),
        ("sfx/mech_clock_tick_01", lambda: clock_tick(75, 4300), "mech"),
        ("sfx/mech_clock_tick_02", lambda: clock_tick(76, 3900), "mech"),
        ("sfx/mech_clock_latch_wrong", latch_wrong, "mech"),
        ("sfx/mech_clock_latch_open", latch_open, "mech"),
        ("sfx/item_keys_jingle", key_pickup, "mech"),
        ("sfx/paper_rustle_01", lambda: fade(paper(np.random.default_rng(91), 0.5, 40)), "paper"),
        ("sfx/paper_rustle_02", lambda: fade(paper(np.random.default_rng(92), 0.7, 30, 500, 5000)), "paper"),
        ("sfx/paper_rustle_03", lambda: fade(paper(np.random.default_rng(93), 0.4, 60, 1000, 7000)), "paper"),
        ("sfx/paper_tape_scroll", tape_scroll, "paper"),
        ("sfx/pen_mark", lambda: fade(pencil(np.random.default_rng(94), 0.25, 9)), "paper"),
        ("sfx/search_found", search_found, "ui"),
        ("sfx/gravel_touch", lambda: fade(gravel_touch()), "step"),
    ]

    # --- музыкальные акценты (моно)
    def motif(notes, kind="celesta", gap=0.16, pad=None, tail=2.5, seed=101, amp=0.6):
        rng = np.random.default_rng(seed)
        n = int((len(notes) * gap + tail) * SR)
        y = np.zeros(n)
        for k, nm in enumerate(notes):
            if nm:
                place(y, bell_tone(note(nm), tail, rng, kind), int(k * gap * SR), amp)
        if pad:
            t = np.arange(n) / SR
            p = sum(np.sin(2 * np.pi * note(nm) * t) * 0.5 + 0.25 * np.sin(4 * np.pi * note(nm) * t) for nm in pad)
            p *= np.clip(t / 0.4, 0, 1) * np.exp(-np.maximum(t - 0.4, 0) / 1.2) * 0.12
            y += p
        return fade(trim_tail(reverb(y, room_ir(2.0, 1.8, 6000, rng, 0.01), 0.35)))

    def bowed(nm, dur, rng):
        n = int(dur * SR)
        t = np.arange(n) / SR
        f = note(nm) * (1 + 0.004 * np.sin(2 * np.pi * 5.2 * t))
        ph = np.cumsum(f) / SR
        saw = 2 * (ph % 1) - 1
        y = filt(sos_lp(1200), saw) + 0.05 * filt(sos_bp(1000, 3000), white(n, rng))
        return y * np.clip(t / 0.6, 0, 1) * np.clip((dur - t) / 0.8, 0, 1)

    def discovery():
        rng = np.random.default_rng(111)
        n = int(4.0 * SR)
        y = np.zeros(n)
        place(y, bowed("D3", 3.4, rng), 0, 0.35)
        place(y, bowed("G#3", 3.0, rng), int(0.25 * SR), 0.22)  # тритон: «не сходится»
        place(y, bell_tone(note("D6"), 2.0, rng, "celesta"), int(0.5 * SR), 0.3)
        place(y, bell_tone(note("G#5"), 2.0, rng, "celesta"), int(0.9 * SR), 0.25)
        return fade(trim_tail(reverb(y, room_ir(2.5, 2.2, 5000, rng, 0.02), 0.4)))

    def fail_soft():
        rng = np.random.default_rng(112)
        n = int(1.5 * SR)
        y = np.zeros(n)
        place(y, bell_tone(note("E4"), 1.0, rng, "marimba"), 0, 0.6)
        place(y, bell_tone(note("D#4"), 1.0, rng, "marimba"), int(0.18 * SR), 0.5)
        return fade(trim_tail(reverb(y, room_ir(1.0, 0.8, 4000, rng), 0.25)))

    jobs += [
        ("sfx/sting_solve_01", lambda: motif(["G5", "D6", "B5", "G6"], seed=101), "sting"),
        ("sfx/sting_solve_02", lambda: motif(["E5", "G5", "B5", "E6"], seed=102, gap=0.14), "sting"),
        ("sfx/sting_solve_03", lambda: motif(["A5", "C#6", "E6", None, "A6"], "musicbox", 0.13, seed=103), "sting"),
        ("sfx/sting_key_found", lambda: motif(["D5", "A5", "F#5", "D6", "A6"], "celesta", 0.17, ["D4", "A4"], 3.0, 104), "sting"),
        ("sfx/sting_discovery", discovery, "sting"),
        ("sfx/sting_fail_soft", fail_soft, "sting"),
        ("sfx/sting_slice_end", lambda: motif(["G4", "D5", "B4", "G5", None, "F#5", "D5", "A5", None, "G5"],
                                               "musicbox", 0.22, ["G3", "D4", "B3"], 4.0, 105, 0.55), "sting"),
    ]

    report = []
    for name, fn, cat in jobs:
        if not want(name.split("/")[-1]):
            continue
        x = fn()
        if "_loop" in name:
            report.append((name, loop_check(x)))
        write(name, x, cat, 3 if name.startswith("amb/") and "_loop" in name else 5)
    for rel, dur, ch in WRITTEN:
        print(f"{rel:42s} {dur:6.2f} s  {'mono' if ch == 1 else 'stereo'}")
    for name, j in report:
        print(f"loop seam {name}: jump/p99_step = {j:.2f}")
    print(f"{len(WRITTEN)} files -> {ROOT}")


if __name__ == "__main__":
    build(sys.argv[1:])
