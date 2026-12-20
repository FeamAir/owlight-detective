#!/usr/bin/env python3
"""«Tea for the Thief» — два ролика подачи v03c на одном наборе картинок (круглый стол «Хук» 20.12.2026).

  V1 «You saw the thief» — пролог глазами вора (руки, левая с чаем с лимоном, белые волоски на рукаве, падающий
     зубчатый лепесток; вор откидывает голову на кружево → жирное пятно; рука забирает нефритовую кошку; свеча гаснет) →
     свет, Клара со спины в дверях: «I came in three minutes later. You saw more than I did.» → доска гостей A–D
     (медленный проезд камеры по одной картинке) → сова-таймер 3 с «Which one?» → «Comment A, B, C or D» → петля в кадр 0.
  V2 «PAUSE. Find all 5» — комната после кражи, «PAUSE. The thief left 5 traces.» (Клара) → медленный проезд камеры
     по комнате (поднос, подлокотник, кружево, ковёр) без подписей → та же доска гостей → сова → финал → петля.

Правила: улики не называются, не нумеруются, не обводятся; Клара говорит только завязку и вопрос; сказанное = на экране.
Ничего не отражается. Пол вора не выдаётся (голоса вора нет; шёпот — только текстом).
  python3 team/video/v03c_plates.py         # картинки (один раз)
  python3 team/video/v03c_build.py v1|v2 [--frames]
"""
import argparse
import math
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_clip as bc  # noqa: E402
import clue_layers as cl  # noqa: E402
import puzzle_clip as pc  # noqa: E402
import v03c_plates as vp  # noqa: E402

W, H, FPS, SR = 1080, 1920, 30, 48000
MEDIA = vp.M
GEN, PL = vp.G, vp.PL
IVORY, MUSTARD, GREEN = bc.IVORY, bc.MUSTARD, bc.GREEN
F_B, F_I, F_S = bc.F_SERIF_B, bc.F_SERIF_I, bc.F_SANS_B
OWL = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/pilot2/gen/owl_white_08cbd459.png")
K_POV = GEN / "k_pov_42ff2d69.mp4"
K_CAB = GEN / "k_cab_1a105db1.mp4"
VOICE = {"voice_id": "QkaQEN3vKEXz4Esvof6f", "model_id": "eleven_v3", "language_code": "en", "stability": 0.5,
         "similarity_boost": 0.75, "seed": 1930}
SPECS = {
    "v1": {"id": "v03c1-saw-thief", "voice": VOICE, "max_pause": 0.22,
           "vo": [{"tag": "[softly]", "text": "I came in three minutes later. You saw more than I did."},
                  {"text": "Which one?"}]},
    "v2": {"id": "v03c2-pause-5", "voice": VOICE, "max_pause": 0.22,
           "vo": [{"text": "Pause. The thief left five traces."},
                  {"text": "Which one?"}]},
}
TEMPO = 1.08
# что стоит на экране (= сказанному, слово в слово; 5 = five)
SUBS_BY = {"v1": ["I came in three minutes later. You saw more than I did.", "Which one?"],
           "v2": ["PAUSE. The thief left 5 traces.", "Which one?"]}

VARIANT = None
SPEC = OUT = SUBS = None


def setup(v):
    global VARIANT, SPEC, OUT, SUBS
    VARIANT, SPEC, SUBS = v, SPECS[v], SUBS_BY[v]
    OUT = MEDIA / SPEC["id"]


def font(p, s):
    return ImageFont.truetype(p, s)


def read_video(path, t0, t1):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t0), "-t", str(t1 - t0), "-i", str(path),
                          "-vf", f"scale={W}:-2:flags=lanczos,crop={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)


# ----------------------------------------------------------------------------- голос
def vo_tracks():
    OUT.mkdir(parents=True, exist_ok=True)
    out = []
    for i, vo in enumerate(SPEC["vo"]):
        p, _ = bc.synth(SPEC, MEDIA, i, vo)
        tmp = OUT / f"vo{i + 1:02d}_t.wav"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(p), "-af", f"atempo={TEMPO}", "-ar", str(SR), "-ac", "1",
                        str(tmp)], check=True)
        out.append(bc.vo_audio(tmp, SPEC.get("max_pause", 0.3)))
    return out


# ----------------------------------------------------------------------------- план
# сегмент: [имя, длина, индекс реплики | None, сдвиг реплики, начало]
POV_D, LACE_D, CAB_D, OUT_D = 2.8, 1.9, 2.8, 0.55
BOARD_HOLD = {"v1": 1.45, "v2": 1.25}
MOVE, ZOOM_OUT = 0.45, 0.55
TIMER_N, CTA_D, LOOP_X = 3, 1.0, 0.4


def plan(vos):
    L = [len(v) / SR for v in vos]
    seg = []
    if VARIANT == "v1":
        seg += [["pov", POV_D, None, 0], ["lace", LACE_D, None, 0], ["cab", CAB_D, None, 0], ["out", OUT_D, None, 0],
                ["lights", max(3.6, 0.45 + L[0] + 0.35), 0, 0.45]]
    else:
        seg += [["pause", max(3.0, 0.15 + L[0] + 0.45), 0, 0.15], ["pass", 7.2, None, 0]]
    hold = BOARD_HOLD[VARIANT]
    seg.append(["board", 4 * hold + 3 * MOVE + 0.1 + ZOOM_OUT, None, 0])
    seg.append(["timer", TIMER_N + 0.1, 1, 0.1])
    seg.append(["cta", CTA_D, None, 0])
    t = 0.0
    for s in seg:
        s[1] = round(s[1] * FPS) / FPS
        s.append(t)
        t += s[1]
    return seg, t


# ----------------------------------------------------------------------------- экранные слои
def ai_tag():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_S, 22)
    t = "Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle(((W - tw) / 2 - 14, 48, (W + tw) / 2 + 14, 84), radius=14, fill=(12, 16, 13, 160))
    d.text(((W - tw) / 2, 54), t, font=f, fill=(230, 224, 210, 225))
    return lay


def top_shade(h=420, a=150):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).rectangle((0, 0, W, h), fill=a)
    m = m.filter(ImageFilter.GaussianBlur(90))
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    lay.putalpha(m)
    return lay


def centered(d, y, text, f, fill, stroke=5):
    tw = d.textlength(text, font=f)
    d.text(((W - tw) / 2, y), text, font=f, fill=fill, stroke_width=stroke, stroke_fill=(0, 0, 0, 220))


def thief_text():
    """Шёпот вора — только текстом (голоса вора нет: пол не выдаём)."""
    lay = top_shade(430, 170)
    d = ImageDraw.Draw(lay)
    centered(d, 128, "Watch me.", font(F_I, 92), (246, 238, 220, 255))
    centered(d, 236, "You still won't catch me.", font(F_I, 70), (232, 196, 92, 255), 4)
    return lay


def pause_text():
    lay = top_shade(430, 150)
    d = ImageDraw.Draw(lay)
    centered(d, 120, "PAUSE.", font(F_B, 124), (246, 238, 220, 255))
    centered(d, 262, "The thief left 5 traces.", font(F_I, 62), (232, 196, 92, 255), 3)
    return lay


def wrap(d, text, f, maxw):
    words, lines, cur = text.split(), [], ""
    for w_ in words:
        t = (cur + " " + w_).strip()
        if d.textlength(t, font=f) <= maxw or not cur:
            cur = t
        else:
            lines.append(cur)
            cur = w_
    lines.append(cur)
    return lines


def dialog(text, y=140, size=54):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f, fs = font(F_B, size), font(F_B, 30)
    x0, x1, pad = 60, 920, 26
    lines = wrap(d, text, f, x1 - x0 - 2 * pad)
    lh = int(size * 1.18)
    h = pad + 38 + lh * len(lines) + pad - 6
    d.rounded_rectangle((x0, y, x1, y + h), radius=18, fill=(12, 16, 13, 210), outline=MUSTARD + (255,), width=3)
    d.text((x0 + pad, y + pad - 6), "CLARA", font=fs, fill=MUSTARD + (255,))
    for i, ln in enumerate(lines):
        d.text((x0 + pad, y + pad + 34 + i * lh), ln, font=f, fill=IVORY + (255,))
    return lay


def question_layer(frac):
    """«Which one?» + полоса, которая тает за 3 с (без цифр)."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 104)
    t = "Which one?"
    tw = d.textlength(t, font=f)
    x = 420 - tw / 2
    d.text((x, 118), t, font=f, fill=IVORY + (255,), stroke_width=6, stroke_fill=(0, 0, 0, 230))
    bx0, bx1, by = 110, 730, 262
    d.rounded_rectangle((bx0 - 4, by - 4, bx1 + 4, by + 16), radius=10, fill=(12, 16, 13, 200))
    if frac > 0:
        d.rounded_rectangle((bx0, by, bx0 + (bx1 - bx0) * frac, by + 12), radius=6, fill=MUSTARD + (255,))
    return lay


def cta_layer(t="Comment A, B, C or D"):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 62)
    tw = d.textlength(t, font=f)
    cx = 500
    d.rounded_rectangle((cx - tw / 2 - 34, 150, cx + tw / 2 + 34, 258), radius=24, fill=MUSTARD + (248,))
    d.text((cx, 204), t, font=f, fill=GREEN + (255,), anchor="mm")
    return lay


class Owl:
    """Заводная сова Клары: ключик крутится (сжатие по ширине), на каждый щелчок сова чуть качается."""

    def __init__(self, h=200):
        o = cl.owl_cutout(OWL)
        k = h / o.height
        o = o.resize((int(o.width * k), h), Image.LANCZOS)
        cut = int(o.width * 0.79)
        self.key = o.crop((cut, int(h * 0.2), o.width, int(h * 0.46)))
        body = o.copy()
        a = np.asarray(body.split()[3]).copy()
        a[int(h * 0.2):int(h * 0.46), cut:] = 0
        body.putalpha(Image.fromarray(a))
        self.body, self.cut, self.h = body, cut, h

    def at(self, u, x, y):
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ph = u * 2 * math.pi * 1.2
        kw = max(2, int(self.key.width * abs(math.cos(ph))))
        key = self.key.resize((kw, self.key.height), Image.BILINEAR)
        im = self.body.copy()
        im.alpha_composite(key, (self.cut, int(self.h * 0.2)))
        sec = u - math.floor(u)
        ang = (4.0 if int(u) % 2 else -4.0) * math.exp(-sec * 6)
        im = im.rotate(ang, resample=Image.BICUBIC, expand=True)
        sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
        sh.putalpha(im.split()[3].point(lambda v: int(v * 0.55)))
        lay.alpha_composite(sh.filter(ImageFilter.GaussianBlur(8)), (x + 6, y + 10))
        lay.alpha_composite(im, (x, y))
        return lay


# ----------------------------------------------------------------------------- камера
def view(im, cx, cy, vw, flt=Image.BILINEAR):
    vh = vw * H / W
    x0 = min(max(0, cx - vw / 2), im.width - vw)
    y0 = min(max(0, cy - vh / 2), im.height - vh)
    return im.resize((W, H), flt, box=(x0, y0, x0 + vw, y0 + vh))


def keyed(keys, t):
    if t <= keys[0][0]:
        return keys[0][1:]
    for k0, k1 in zip(keys, keys[1:]):
        if t <= k1[0]:
            u = bc.smooth((t - k0[0]) / max(1e-6, k1[0] - k0[0]))
            return [a + (b - a) * u for a, b in zip(k0[1:], k1[1:])]
    return keys[-1][1:]


def board_keys(hold):
    """Проезд по доске: A → B → C → D (у каждого — медленно сверху вниз), потом общий план."""
    vw = 1480
    keys, t = [], 0.0
    for i, k in enumerate("ABCD"):
        x, y = vp.CELLS[k]
        cx = x + vp.CW / 2
        keys.append([t, cx, y + vp.CH * 0.44, vw])
        t += hold
        keys.append([t, cx, y + vp.CH * 0.60, vw])
        if i < 3:
            t += MOVE
    t += 0.1
    full = [vp.BW / 2, vp.BH / 2, vp.BW]
    keys.append([t + ZOOM_OUT] + full)
    return keys, full


ROOM_FULL = (868 * 2, 1438 * 2, 1336 * 2)
PASS_KEYS = [  # (t от начала «pass», cx, cy, vw) — координаты room2x
    [0.0, *ROOM_FULL],
    [1.0, 1335 * 2, 1592 * 2, 340 * 2],
    [2.1, 1328 * 2, 1594 * 2, 320 * 2],     # поднос: чашка, ложечка, молочник
    [2.8, 1128 * 2, 1652 * 2, 430 * 2],
    [3.6, 1120 * 2, 1648 * 2, 410 * 2],     # подлокотник: белые волоски
    [4.2, 830 * 2, 1430 * 2, 440 * 2],
    [5.0, 822 * 2, 1425 * 2, 420 * 2],      # кружево: пятно
    [5.6, 645 * 2, 1798 * 2, 300 * 2],
    [6.4, 642 * 2, 1800 * 2, 280 * 2],      # ковёр: лепесток
    [7.2, *ROOM_FULL],
]


# ----------------------------------------------------------------------------- звук (свой синтез)
def _t(d):
    return np.arange(int(d * SR)) / SR


def s_tick(hi=True, seed=1):
    rng = np.random.default_rng(seed)
    t = _t(0.06)
    f = 2350 if hi else 1900
    x = np.sin(2 * np.pi * f * t) * np.exp(-t * 110) * 0.6 + rng.normal(0, 1, len(t)) * np.exp(-t * 700) * 0.5
    x += np.sin(2 * np.pi * 820 * t) * np.exp(-t * 160) * 0.3
    return x.astype(np.float32)


def s_clink(seed=2):
    rng = np.random.default_rng(seed)
    t = _t(0.9)
    x = np.zeros_like(t)
    for f, a, dk in [(2660, 1.0, 6), (3990, 0.6, 8), (5430, 0.45, 10), (7120, 0.3, 13), (1720, 0.25, 5)]:
        x += a * np.sin(2 * np.pi * f * (1 + rng.uniform(-0.004, 0.004)) * t) * np.exp(-t * dk)
    x += rng.normal(0, 1, len(t)) * np.exp(-t * 900) * 0.6
    return (x / np.abs(x).max()).astype(np.float32)


def s_creak(d=0.55, seed=3):
    rng = np.random.default_rng(seed)
    n = int(d * SR)
    out = np.zeros(n, np.float32)
    t = 0.0
    while t < d - 0.03:
        rate = 55 + 45 * math.sin(math.pi * t / d) + rng.uniform(-8, 8)
        i0 = int(t * SR)
        tt = _t(0.02)
        p = (np.sin(2 * np.pi * 980 * tt) * 0.6 + np.sin(2 * np.pi * 1560 * tt) * 0.4) * np.exp(-tt * 260)
        L = min(len(p), n - i0)
        out[i0:i0 + L] += p[:L] * (0.5 + 0.5 * math.sin(math.pi * t / d))
        t += 1 / rate
    return out / (np.abs(out).max() + 1e-9)


def s_chime(f0=294.0, d=2.6):
    t = _t(d)
    x = np.zeros_like(t)
    for r, a, dk in [(0.5, 0.5, 0.9), (1.0, 1.0, 1.4), (1.19, 0.45, 1.8), (1.5, 0.4, 2.0), (2.0, 0.35, 2.6),
                     (2.74, 0.2, 3.4), (3.0, 0.18, 3.8)]:
        x += a * np.sin(2 * np.pi * f0 * r * t) * np.exp(-t * dk)
    x *= np.minimum(1, t / 0.004)
    return (x / np.abs(x).max()).astype(np.float32)


def s_noise_env(d, lp, env, seed=4):
    rng = np.random.default_rng(seed)
    n = int(d * SR)
    x = rng.normal(0, 1, n)
    x = np.convolve(x, np.ones(lp) / lp, mode="same")
    x *= env(np.arange(n) / SR)
    return (x / (np.abs(x).max() + 1e-9)).astype(np.float32)


def s_blow():
    return s_noise_env(0.45, 18, lambda t: np.sin(np.pi * np.minimum(1, t / 0.45)) ** 0.7 * np.exp(-t * 2.5), 5)


def s_whoosh(d=0.5):
    return s_noise_env(d, 26, lambda t: np.sin(np.pi * t / d) ** 2, 6)


def s_switch():
    t = _t(0.12)
    rng = np.random.default_rng(7)
    x = np.zeros_like(t)
    for at in (0.0, 0.035):
        m = t >= at
        tt = t[m] - at
        x[m] += np.sin(2 * np.pi * 180 * tt) * np.exp(-tt * 60) * 0.7 + rng.normal(0, 1, m.sum()) * np.exp(-tt * 500) * 0.6
    return (x / np.abs(x).max()).astype(np.float32)


def s_heart():
    t = _t(0.5)
    x = np.sin(2 * np.pi * 52 * t) * np.exp(-t * 18)
    t2 = t - 0.22
    x += np.where(t2 > 0, np.sin(2 * np.pi * 48 * np.maximum(t2, 0)) * np.exp(-np.maximum(t2, 0) * 22) * 0.7, 0)
    return (x / np.abs(x).max()).astype(np.float32)


def s_crackle(d, seed=8, rate=9):
    rng = np.random.default_rng(seed)
    n = int(d * SR)
    out = np.zeros(n, np.float32)
    for _ in range(int(d * rate)):
        i = int(rng.integers(0, max(1, n - 600)))
        tt = np.arange(600) / SR
        out[i:i + 600] += (rng.normal(0, 1, 600) * np.exp(-tt * 1500) * rng.uniform(0.2, 1)).astype(np.float32)
    return out


# ----------------------------------------------------------------------------- сборка
def build(frames_only=False):
    OUT.mkdir(parents=True, exist_ok=True)
    vos = vo_tracks()
    seg, total = plan(vos)
    total = round(total * FPS) / FPS
    S = {x[0]: x for x in seg}
    print("план:", [(s[0], round(s[4], 2), round(s[1], 2)) for s in seg], "итого", round(total, 2))
    L = [len(v) / SR for v in vos]

    tag = ai_tag()
    owl = Owl(200)
    cta = cta_layer()
    board = Image.open(PL / "board.png").convert("RGB")
    bkeys, bfull = board_keys(BOARD_HOLD[VARIANT])
    room = Image.open(PL / "room2x.png").convert("RGB")
    sub0 = dialog(SUBS[0]) if VARIANT == "v1" else pause_text()

    grain_rng = np.random.default_rng(5)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    vign = (1 - 0.22 * np.clip(np.sqrt(((xx - W / 2) / (W * 0.75)) ** 2 + ((yy - H / 2) / (H * 0.75)) ** 2) - 0.35, 0, 1) ** 1.5)

    def finish(im, gain=None):
        a = np.asarray(im, np.float32)
        g = vign if gain is None else vign * gain
        a = a * g[..., None]
        a[..., 0] *= 1.03
        a[..., 2] *= 0.96
        a += grain_rng.normal(0, 3.0, (H // 2, W // 2, 1)).repeat(2, 0).repeat(2, 1)
        return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGBA")

    # --- V1: пролог
    if VARIANT == "v1":
        pov = read_video(K_POV, 0, 1.30)            # руки: только первые 1,3 с (дальше правая рука тянется к чашке)
        cab = read_video(K_CAB, 0.9, 4.45)
        lace_c = Image.open(PL / "lace.png").convert("RGB").crop((0, 0, W, H))
        lace_g = Image.open(PL / "lace_g.png").convert("RGB").crop((0, 0, W, H))
        petal = Image.open(PL / "petal.png").convert("RGBA")
        pr, pg, pb, pa = petal.split()          # приглушить под свет свечи
        petal = Image.merge("RGBA", [c.point(lambda v: int(v * 0.82)) for c in (pr, pg, pb)] + [pa])
        thief = thief_text()
        s = W / 1536
        static = np.full((H, W), 0.30, np.float32)
        candle = np.zeros((H, W), np.float32)
        for (lx, ly, rad, k, fl) in [(760, 1790, 330, .85, 0), (560, 2050, 420, .35, 0), (1490, 1900, 200, .6, 1),
                                     (1010, 1930, 140, .35, 0), (120, 1350, 260, .25, 0)]:
            gmap = k * np.exp(-(((xx - lx * s) ** 2 + (yy - (ly * s - 11)) ** 2) / (2 * (rad * s) ** 2)))
            if fl:
                candle += gmap
            else:
                static += gmap
        rv = np.sqrt(((xx - W / 2) / (W * 0.62)) ** 2 + ((yy - H * 0.48) / (H * 0.62)) ** 2)
        static *= 1
        pov_v = (1 - 0.75 * np.clip(rv - 0.45, 0, 1) ** 1.4).astype(np.float32)
        lace_gain = (0.92 - 0.25 * np.clip(rv - 0.5, 0, 1)).astype(np.float32)

    def flick(t, seed=0):
        return 1 + 0.07 * math.sin(t * 23.0 + seed) + 0.05 * math.sin(t * 37.0 + 1.7 + seed) + 0.03 * math.sin(t * 61.0)

    def base(name, u, dur, t):
        if name == "pov":
            half = dur / 2
            k = u / half if u < half else (dur - u) / half
            fi = min(len(pov) - 1, int(bc.smooth(k) * (len(pov) - 1)))
            im = Image.fromarray(pov[fi])
            z = 1.0 + 0.05 * u / dur
            im = view(im, W / 2, H * 0.55, W / z)
            gain = np.clip(static + candle * flick(t), 0, 1.15) * pov_v
            out = finish(im, gain)
            # лепесток падает справа от чашки (виден уже в кадре 0)
            py = 640 + 270 * u
            px = 735 + 34 * math.sin(1.7 * u + 0.4)
            rot = 14 * math.sin(2.1 * u) - 8
            vp.place(out, petal, px, py, rot=rot, scale=0.60, blur=0.6, squash=0.92 + 0.08 * math.sin(3.0 * u), shadow=0.0)
            return out, [thief]
        if name == "lace":
            sh_keys = [[0.0, 980, 120, 0.0], [0.25, 780, 520, 0.55], [0.5, 560, 760, 0.80], [1.1, 560, 760, 0.80],
                       [1.4, 900, 250, 0.3], [1.6, 1100, 0, 0.0]]
            cx, cy, a = keyed(sh_keys, u)
            g = bc.smooth((u - 0.55) / 0.4)
            im = Image.blend(lace_c, lace_g, g)
            z = 1.0 + 0.08 * u / dur
            im = view(im, W / 2, H * 0.42, W / z)
            sh = 1 - a * np.exp(-(((xx - cx) / 340) ** 2 + ((yy - cy) / 280) ** 2) * 1.6)
            gain = lace_gain * sh * (0.95 + 0.05 * flick(t, 2))
            return finish(im, gain), []
        if name == "cab":
            fi = min(len(cab) - 1, int(u / dur * (len(cab) - 1)))
            im = Image.fromarray(cab[fi])
            im = view(im, W / 2, H / 2, W / (1.0 + 0.04 * u / dur))
            return finish(im, np.full((H, W), 0.82, np.float32) * (0.96 + 0.04 * flick(t, 4))), []
        if name == "out":
            fi = len(cab) - 1
            im = view(Image.fromarray(cab[fi]), W / 2, H / 2, W / 1.04)
            k = max(0.0, 1 - u / 0.22)
            return finish(im, np.full((H, W), 0.82 * k ** 1.5, np.float32)), []
        if name == "lights":
            lv = keyed([[0, 0.0], [0.08, 0.75], [0.14, 0.15], [0.24, 0.9], [0.3, 0.6], [0.4, 1.0]], u)[0]
            cx0, cy0, vw0 = ROOM_FULL
            k = u / dur
            im = view(room, cx0 + 120 * k, cy0 + 60 * k, vw0 * (1 - 0.10 * k))
            return finish(im, np.full((H, W), lv, np.float32)), [sub0] if u >= S["lights"][3] - 0.05 else []
        if name == "pause":
            cx0, cy0, vw0 = ROOM_FULL
            im = view(room, cx0, cy0, vw0 * (1 - 0.02 * u / dur))
            return finish(im), [sub0]
        if name == "pass":
            cx, cy, vw = keyed(PASS_KEYS, u)
            return finish(view(room, cx, cy, vw)), []
        if name == "board":
            cx, cy, vw = keyed(bkeys, u)
            return finish(view(board, cx, cy, vw)), []
        im = view(board, *bfull)   # timer / cta
        return finish(im), []

    hook0 = None

    def render(t):
        nonlocal hook0
        s = [x for x in seg if x[4] <= t + 1e-9][-1]
        name, dur, vi, vat, t0 = s
        u = t - t0
        im, lays = base(name, u, dur, t)
        for l in lays:
            im.alpha_composite(l)
        if name == "timer":
            uu = max(0.0, u - 0.1)
            im.alpha_composite(question_layer(max(0.0, 1 - uu / TIMER_N)))
            im.alpha_composite(owl.at(uu, 770, 70))
        if name == "cta":
            im.alpha_composite(cta)
        im.alpha_composite(tag)
        im = im.convert("RGB")
        if name == "cta" and u > dur - LOOP_X:
            if hook0 is None:
                hook0 = render(0.0)
            a = min(1.0, (u - (dur - LOOP_X)) / (LOOP_X - 1 / FPS))
            im = Image.blend(im, hook0, bc.smooth(a))
        return im

    if frames_only:
        return seg, total, render

    # ---------------- звук
    N = int(total * SR)
    mix = np.zeros(N + 4 * SR, np.float32)

    def add(x, at, g):
        i0 = int(at * SR)
        if i0 >= N:
            return
        mix[i0:i0 + len(x)] += x[:len(mix) - i0] * g

    bed = pc.air_bed(total + 1, "room")
    rain = bc.rain_bed(total + 1, seed=4)
    rain_g = np.ones(int((total + 1) * SR), np.float32)
    if VARIANT == "v1":
        t_l = S["lights"][4]
        rain_g[:int(t_l * SR)] = 0.55
        add(bed[:N] * 0.05, 0, 1)
        add(rain[:N] * rain_g[:N], 0, 0.045)
        # пролог: тиканье, звяк чашки, треск свечи, сердце
        add(s_clink(), 0.03, 0.34)
        add(s_crackle(S["out"][4]), 0, 0.05)
        for q in range(int(S["out"][4] / 0.5)):
            add(s_tick(q % 2 == 0, q), q * 0.5, 0.22)
        for q in range(int(S["out"][4] / 0.9)):
            add(s_heart(), 0.4 + q * 0.9, 0.16)
        add(s_creak(0.55), S["lace"][4] + 0.15, 0.20)
        add(s_creak(0.4, seed=9), S["lace"][4] + 1.2, 0.12)
        for q in range(3):
            add(s_chime(), S["cab"][4] + 0.05 + q * 0.85, 0.26)
        add(s_blow(), S["out"][4] - 0.05, 0.40)
        add(s_switch(), t_l, 0.45)
        add(s_whoosh(), S["board"][4] - 0.25, 0.18)
        t_tick0 = t_l
    else:
        add(bed[:N] * 0.05, 0, 1)
        add(rain[:N], 0, 0.06)
        add(s_clink(), S["pass"][4] + 1.0, 0.16)
        add(s_whoosh(0.45), S["pass"][4] - 0.2, 0.12)
        add(s_whoosh(), S["board"][4] - 0.25, 0.18)
        t_tick0 = 0.0
    # часы в комнате — тиканье до таймера
    tt = t_tick0
    q = 0
    while tt < S["timer"][4]:
        add(s_tick(q % 2 == 0, 40 + q), tt, 0.12)
        tt += 0.5
        q += 1
    # голос
    for x in seg:
        if x[2] is not None:
            add(vos[x[2]], x[4] + x[3], 0.85)
    # сова: «тр-р-р» перед таймером, щелчки каждую секунду, «тр-р-р» в финале
    t_timer = S["timer"][4] + 0.1
    add(bc.trr(0.45, 2, seed=11), t_timer - 0.45, 0.20)
    for q in range(TIMER_N):
        add(pc.ratchet(3, 22, seed=q + 20), t_timer + q, 0.14 if q < TIMER_N - 1 else 0.2)
    add(bc.trr(0.7, 3, seed=12), S["cta"][4], 0.24)
    mix = mix[:N]
    fo = int(0.3 * SR)
    mix[-fo:] *= np.linspace(1, 0.4, fo)
    wav = OUT / "mix.wav"
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(mix, -1, 1) * 32767).astype(np.int16).tobytes())
    wavn = pc.normalize_wav(wav)

    mp4 = OUT / f"{SPEC['id']}.mp4"
    nfr = int(round(total * FPS))
    ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
                           "-r", str(FPS), "-i", "-", "-i", str(wavn), "-c:v", "libx264", "-preset", "medium",
                           "-crf", "18", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
                           "-shortest", "-movflags", "+faststart", str(mp4)], stdin=subprocess.PIPE)
    for i in range(nfr):
        ff.stdin.write(render(i / FPS).tobytes())
    ff.stdin.close()
    ff.wait()
    print(mp4)
    return seg, total, render


def sheets(seg, total, render):
    """Контрольный лист: кадры в размере телефона 540×960 (4 в ряд) + последние 3 с и кадр 0."""
    S = {x[0]: x for x in seg}
    if VARIANT == "v1":
        times = [0.0, 1.4, 2.7, S["lace"][4] + 0.3, S["lace"][4] + 1.5, S["cab"][4] + 0.8, S["cab"][4] + 2.0,
                 S["lights"][4] + 0.2, S["lights"][4] + 2.0]
    else:
        times = [0.0, 1.5] + [S["pass"][4] + k for k in (1.6, 3.3, 4.7, 6.1)]
    b = S["board"][4]
    hold = BOARD_HOLD[VARIANT]
    times += [b + 0.5 + i * (hold + MOVE) for i in range(4)] + [S["timer"][4] + 1.5, S["cta"][4] + 0.3]
    cols = 4
    rows = (len(times) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * 540 + (cols + 1) * 10, rows * (960 + 40) + 10), (16, 16, 16))
    d = ImageDraw.Draw(sheet)
    for k, t in enumerate(times):
        im = render(t).resize((540, 960), Image.LANCZOS)
        x, y = 10 + (k % cols) * 550, 10 + (k // cols) * 1000
        sheet.paste(im, (x, y))
        d.text((x, y + 964), f"{t:.2f} s", font=font(bc.F_SANS, 26), fill=IVORY)
        im.save(OUT / f"phone_{k:02d}_{t:05.2f}.png")
    sheet.save(OUT / f"{SPEC['id']}_contact540.png")
    tl = [total - 3 + k / 4 for k in range(12)] + [total - 1 / FPS, 0.0]
    th = [render(t).resize((216, 384), Image.LANCZOS) for t in tl]
    sh2 = Image.new("RGB", (7 * 216 + 8 * 10, 2 * 384 + 2 * 40 + 10), (16, 16, 16))
    d = ImageDraw.Draw(sh2)
    for k, (im, t) in enumerate(zip(th, tl)):
        x, y = 10 + (k % 7) * 226, 10 + (k // 7) * 424
        sh2.paste(im, (x, y))
        d.text((x, y + 388), f"{t:.2f} s" + (" (кадр 0)" if k == len(tl) - 1 else ""), font=font(bc.F_SANS, 22), fill=IVORY)
    sh2.save(OUT / f"{SPEC['id']}_end3s.png")
    render(0.0).save(OUT / f"{SPEC['id']}_cover.png")
    print(OUT / f"{SPEC['id']}_contact540.png")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("variant", choices=["v1", "v2"])
    ap.add_argument("--frames", action="store_true")
    a = ap.parse_args()
    setup(a.variant)
    seg, total, render = build(a.frames)
    sheets(seg, total, render)
