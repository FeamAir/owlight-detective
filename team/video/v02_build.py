#!/usr/bin/env python3
"""Ролик #2 «Shoes at the Doors» v2 (загадка A4 недели 1; правки по отзывам v02-video-logic / v02-video-analyst).

v2: кадр 0 — общий план с A/B/C (хук — текст на экране), правило одной подписью, A/B/C на табличках дверей,
все трое «out by eleven», метки говорящих A/B/C, таймер 3 с, ~16 с.
v2.2: что звучит = что на экране (Клара читает «A: Out by eleven…»); финал — «Comment A, B or C» 2 с на общем
плане, камера приходит к кадру 0 (петля без скачка); вспышка Клары в конце убрана.

Кадры — свои генерации Nano Banana 2 и 4 оживления Kling 2.5 Turbo. Ничего не зеркалится, кроме хука
(хук сгенерирован на зеркальном коридоре и отзеркален — берет на её правой стороне, коридор совпадает с общим планом).
В оживлённых крупных планах обувь (улика) подменяется неподвижной проверенной картинкой.
Код рисует: заголовок, субтитры, правило обхода, буквы A/B/C, блики-искры на начищенных туфлях, таймер, плашку ИИ.
Ответ: A (дверь 2).

  python3 team/video/v02_build.py            # собрать
  python3 team/video/v02_build.py --frames   # только контрольные кадры (без видео)
"""
import argparse
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_clip as bc  # noqa: E402
import clue_layers as cl  # noqa: E402
import puzzle_clip as pc  # noqa: E402

W, H, FPS, SR = 1080, 1920, 30, 48000
MEDIA = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v02-shoes")
GEN = MEDIA / "gen"
SPEC = yaml.safe_load((HERE / "clips" / "v02-shoes.yaml").read_text())
OUT = MEDIA / SPEC["id"]
TEMPO = 1.2           # v2.2: ×1.2 и паузы ≤0,18 с — ролик ≤17 с при репликах «A: …» целиком
SCALE_H = 1935        # картинки и видео приводятся к 1080×1935, затем срез 7..1927
Y0 = 7

FILES = {
    "hook_vid": GEN / "k_hook_0f550b38.mp4",  # Клара — в конце (петля); из hook2 (уже зеркальный)
    "A_vid": GEN / "k_A_f03fc2eb.mp4", "A_orig": GEN / "cuA2_4a45d230.png", "A_still": GEN / "cuA_L.png",
    "B_vid": GEN / "k_B_5d8fa5b4.mp4", "B_orig": GEN / "cuB2_1fd1ea92.png", "B_still": GEN / "cuB_L.png",
    "C_vid": GEN / "k_C_0b28971b.mp4", "C_orig": GEN / "cuC2_180680f9.png", "C_still": GEN / "cuC_L.png",
    "lineup": GEN / "wide_v2.png",  # общий план: пара у двери 3 одинаковая, таблички A/B/C, у двери 1 пустая
    "owl": Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/pilot2/gen/owl_white_08cbd459.png"),
}
# обувь на крупных планах (768×1376): подмена неподвижной проверенной картинкой
GLASS = {"A": (160, 1065, 625, 1340), "B": (35, 1020, 765, 1340), "C": (168, 1080, 630, 1340)}
# табличка двери на крупных планах (768×1376): вклейка буквы там, где табличку никто не заслоняет
PLATE = {"A": (290, 328, 505, 425), "B": (280, 282, 496, 366), "C": (268, 272, 480, 364)}
CU_BADGE = {"A": (112, 1010), "B": (700, 960), "C": (110, 1010)}
LINEUP_GLASS = {"A": (268, 752), "B": (412, 812), "C": (640, 912)}
# искры-блики на начищенных носках (768×1376): пара у двери 1 и левый туфель двери B
SPARKS = [(160, 754, 0.8), (126, 763, 0.65), (376, 877, 0.95)]
# начищенные туфли на общем плане: эллипсы, где усиливается зеркальный блеск (эталон «почищено»)
SHINY = [(98, 728, 232, 792), (338, 838, 420, 912)]

IVORY, MUSTARD, GREEN = bc.IVORY, bc.MUSTARD, bc.GREEN
F_B, F_I = bc.F_SERIF_B, bc.F_SERIF_I


# ----------------------------------------------------------------------------- исходники
def fit(im, mirror=False):
    """768×1376 / 1072×1928 → 1080×1935 → срез 1080×1920 (в этом ролике без зеркала)."""
    im = im.convert("RGB").resize((W, SCALE_H), Image.LANCZOS)
    if mirror:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    return im.crop((0, Y0, W, Y0 + H))


def read_video(path, t0, t1, mirror=False):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t0), "-t", str(t1 - t0), "-i", str(path),
                          "-vf", f"scale={W}:{SCALE_H}:flags=lanczos,crop={W}:{H}:0:{Y0}" + (",hflip" if mirror else ""),
                          "-f", "rawvideo",
                          "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)


def glass_mask(key):
    x0, y0, x1, y1 = GLASS[key]
    k = W / 768
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).rounded_rectangle((x0 * k, y0 * k - Y0, x1 * k, y1 * k - Y0), radius=30, fill=255)
    return np.asarray(m.filter(ImageFilter.GaussianBlur(14)), np.float32)[..., None] / 255


# ----------------------------------------------------------------------------- экранные слои
def font(p, s):
    return ImageFont.truetype(p, s)


def wrap(d, text, f, maxw):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if d.textlength(t, font=f) <= maxw or not cur:
            cur = t
        else:
            lines.append(cur)
            cur = w
    lines.append(cur)
    return lines


def dialog(text, y, speaker="CLARA", size=50, anchor_bottom=False):
    """Окно диалога в духе игры: тёмная панель, горчичная рамка, имя говорящего."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f, fs = font(F_B, size), font(F_B, 30)
    x0, x1, pad = 60, 920, 26
    lines = wrap(d, text, f, x1 - x0 - 2 * pad)
    lh = int(size * 1.18)
    h = pad + 38 + lh * len(lines) + pad - 6
    if anchor_bottom:
        y = y - h
    d.rounded_rectangle((x0, y, x1, y + h), radius=18, fill=(12, 16, 13, 205), outline=MUSTARD + (255,), width=3)
    d.text((x0 + pad, y + pad - 6), speaker, font=fs, fill=MUSTARD + (255,))
    for i, ln in enumerate(lines):
        d.text((x0 + pad, y + pad + 34 + i * lh), ln, font=f, fill=IVORY + (255,))
    return lay


def claim(text):
    """Слова подозреваемого на крупном плане: одна строка вверху (заголовок в это время скрыт)."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f, fs = font(F_B, 50), font(F_B, 28)
    tw = d.textlength(text, font=f)
    x0, y = 60, 150
    d.rounded_rectangle((x0, y, x0 + tw + 52, y + 118), radius=18, fill=(12, 16, 13, 215), outline=MUSTARD + (255,), width=3)
    d.text((x0 + 26, y + 10), "CLARA", font=fs, fill=MUSTARD + (255,))
    d.text((x0 + 26, y + 44), text, font=f, fill=IVORY + (255,))
    return lay


def badge(lay, letter, cx, cy, r=62):
    d = ImageDraw.Draw(lay)
    d.ellipse((cx - r - 6, cy - r - 6, cx + r + 6, cy + r + 6), fill=(12, 16, 13, 170))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=MUSTARD + (255,), outline=IVORY + (255,), width=5)
    d.text((cx, cy + 4), letter, font=font(F_B, int(r * 1.45)), fill=GREEN + (255,), anchor="mm")


def title_layer():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.text((60, 150), "WHO'S LYING?", font=font(F_B, 84), fill=IVORY + (255,), stroke_width=5,
           stroke_fill=(0, 0, 0, 210))
    # плашка ИИ — по плану канала
    f = font(bc.F_SANS_B, 24)
    t = "CASE #2 · Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((60, 252, 60 + tw + 32, 292), radius=20, fill=(12, 16, 13, 180))
    d.text((76, 258), t, font=f, fill=IVORY + (235,))
    return lay


def hook_layer(text="Shoes don't lie. One guest does."):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 66)
    tw = d.textlength(text, font=f)
    d.rounded_rectangle((60, 322, 60 + tw + 52, 430), radius=20, fill=(12, 16, 13, 215), outline=MUSTARD + (255,), width=3)
    d.text((86, 376), text, font=f, fill=IVORY + (255,), anchor="lm")
    return lay


def final_layer(t="Lock it in: A, B or C?"):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 64)
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((540 - tw / 2 - 34, 330, 540 + tw / 2 + 34, 440), radius=24, fill=MUSTARD + (245,))
    d.text((540, 386), t, font=f, fill=GREEN + (255,), anchor="mm")
    return lay


# ----------------------------------------------------------------------------- голос
def vo_tracks():
    out = []
    for i, vo in enumerate(SPEC["vo"]):
        p, _ = bc.synth(SPEC, MEDIA, i, vo)
        tmp = OUT / f"vo{i + 1:02d}_t.wav"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(p), "-af", f"atempo={TEMPO}", "-ar", str(SR), "-ac", "1",
                        str(tmp)], check=True)
        v = bc.vo_audio(tmp, SPEC.get("max_pause", 0.3))
        out.append(v)
    return out


# ----------------------------------------------------------------------------- план
HOOK_LEAD = 0.7   # кадр 0: хук-текст на общем плане, голос правила вступает после
TIMER_N = 3
CTA_DUR = 1.8     # «Comment A, B or C» на общем плане
Z0 = 1.05         # масштаб общего плана в кадре 0 — к нему же камера приходит в последнем кадре (петля)


def plan(vos):
    L = [len(v) / SR for v in vos]
    seg = []
    t = 0.0
    # (имя, длина, реплика, начало реплики внутри сегмента)
    seg.append(["wide", HOOK_LEAD + L[0] + 0.1, 0, HOOK_LEAD])
    seg.append(["A", max(2.0, L[1] + 0.18), 1, 0.06])
    seg.append(["B", L[2] + 0.18, 2, 0.06])
    seg.append(["C", max(2.0, L[3] + 0.18), 3, 0.06])
    seg.append(["timer", float(TIMER_N), 4, 0.05])
    seg.append(["cta", CTA_DUR, None, 0])   # v2.2: финал на общем плане, без вспышки Клары — стык с кадром 0 без скачка
    for s in seg:
        s.append(t)
        t += s[1]
    return seg, t


def _sub(text):
    """v2.2: субтитр = ровно то, что звучит (текст реплики из yaml). «A: Out by …» → «A: “Out by …”» (кавычки не звучат)."""
    if len(text) > 2 and text[1:3] == ": " and text[0] in "ABC":
        return f"{text[:3]}“{text[3:]}”"
    return text


SUBS = [_sub(vo["text"]) for vo in SPEC["vo"]]   # все с меткой CLARA (Клара — единственный голос)
RULE = "Every pair · from the stairs · door by door"   # напоминание из слов реплики 1


def rule_layer(y=1460):
    """Правило обхода — отдельная плашка на ковре под обувью (во время таймера)."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 46)
    tw = d.textlength(RULE, font=f)
    x0 = 60
    d.rounded_rectangle((x0, y, x0 + tw + 44, y + 66), radius=16, fill=(12, 16, 13, 200), outline=MUSTARD + (255,), width=3)
    d.text((x0 + 22, y + 33), RULE, font=f, fill=IVORY + (255,), anchor="lm")
    return lay


def spark(lay, cx, cy, s, a):
    """Блик-искра на начищенном носке: мягкое пятно + четыре луча (рисуем слоем, не генератором)."""
    s, a = float(s), float(a)
    if s <= 1 or a <= 0:
        return
    g = Image.new("RGBA", (int(4 * s), int(4 * s)), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    c = 2 * s
    d.ellipse((c - s * 0.55, c - s * 0.55, c + s * 0.55, c + s * 0.55), fill=(255, 250, 235, int(120 * a)))
    g = g.filter(ImageFilter.GaussianBlur(s * 0.25))
    d = ImageDraw.Draw(g)
    for (dx, dy, L) in ((1, 0, 1.9), (0, 1, 1.9), (0.7, 0.7, 0.9), (0.7, -0.7, 0.9)):
        w = max(1, int(s * 0.09))
        d.line((c - dx * s * L, c - dy * s * L, c + dx * s * L, c + dy * s * L), fill=(255, 255, 245, int(235 * a)), width=w)
    d.ellipse((c - s * 0.16, c - s * 0.16, c + s * 0.16, c + s * 0.16), fill=(255, 255, 255, int(255 * a)))
    lay.alpha_composite(g, (int(cx - c), int(cy - c)))


def build(frames_only=False):
    OUT.mkdir(parents=True, exist_ok=True)
    vos = vo_tracks()
    seg, total = plan(vos)
    total = round(total * FPS) / FPS
    print("план:", [(s[0], round(s[4], 2), round(s[1], 2)) for s in seg], "итого", round(total, 2))
    S = {x[0]: x for x in seg}

    # исходники кадров
    src = {}
    k_px = W / 768
    for k in "ABC":
        s = S[k]
        v = read_video(FILES[f"{k}_vid"], 0.3, 0.3 + s[1] + 0.1).astype(np.float32)
        still = np.asarray(fit(Image.open(FILES[f"{k}_still"]).resize((768, 1376))), np.float32)
        orig = np.asarray(fit(Image.open(FILES[f"{k}_orig"]).resize((768, 1376))), np.float32)
        m = glass_mask(k)
        v = v * (1 - m) + still[None] * m                     # улика — неподвижная, проверенная
        # буква на табличке: только там, где кадр совпадает с исходной картинкой (табличку никто не заслоняет)
        x0, y0, x1, y1 = PLATE[k]
        X0, Y0_, X1, Y1 = int(x0 * k_px), int(y0 * k_px - Y0), int(x1 * k_px), int(y1 * k_px - Y0)
        ob = np.asarray(Image.fromarray(orig[Y0_:Y1, X0:X1].astype(np.uint8)).filter(ImageFilter.GaussianBlur(4)), np.float32)
        for i in range(len(v)):
            reg = v[i, Y0_:Y1, X0:X1]
            rb = np.asarray(Image.fromarray(reg.astype(np.uint8)).filter(ImageFilter.GaussianBlur(4)), np.float32)
            occ = (np.abs(rb - ob).mean(-1) > 30).astype(np.uint8) * 255   # заслоняет человек (сдвиг на 1-2 px не в счёт)
            occ = Image.fromarray(occ).filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(2))
            a = 1 - np.asarray(occ, np.float32)[..., None] / 255
            v[i, Y0_:Y1, X0:X1] = reg * (1 - a) + still[Y0_:Y1, X0:X1] * a
        src[k] = v.astype(np.uint8)

    lineup = fit(Image.open(FILES["lineup"]))
    # v2: светлее коридор и свет на обувь; зеркальный блеск начищенных усилен (одинаково для обоих эталонов)
    a = np.asarray(lineup, np.float32) / 255
    a = a ** 0.82
    yy, xx = np.mgrid[0:H, 0:W]
    pool = np.exp(-(((yy - 1240) / 330.0) ** 2))[..., None]          # полоса света вдоль обуви
    a = a * (1.0 + 0.22 * pool)
    gl = Image.new("L", (W, H), 0)
    dg = ImageDraw.Draw(gl)
    for (x0, y0, x1, y1) in SHINY:
        dg.ellipse((x0 * k_px, y0 * k_px - Y0, x1 * k_px, y1 * k_px - Y0), fill=255)
    gm = np.asarray(gl.filter(ImageFilter.GaussianBlur(6)), np.float32)[..., None] / 255
    lum = a.mean(-1, keepdims=True)
    boosted = np.clip(a + 0.9 * np.clip(lum - 0.32, 0, 1) ** 1.2, 0, 1)   # блики ярче, тёмное не трогаем
    a = a * (1 - gm) + boosted * gm
    lineup = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))
    lineup = lineup.filter(ImageFilter.UnsharpMask(radius=2, percent=60, threshold=2))
    lineup_hi = lineup.resize((W * 2, H * 2), Image.LANCZOS)

    title = title_layer()
    hook = hook_layer()
    subs = {0: dialog(SUBS[0], 320, size=46), 4: dialog(SUBS[4], 320, size=50)}
    for i in (1, 2, 3):
        subs[i] = dialog(SUBS[i], 150, size=50)
    owl = cl.owl_cutout(FILES["owl"])
    timer = pc.Timer({"t": [0, TIMER_N], "from": TIMER_N, "x": 740, "y": 150, "w": 190, "h": 112}, owl)
    lock = final_layer("Comment A, B or C")
    rule_bottom = rule_layer()

    cu_badge = {}
    for k in "ABC":
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bx, by = CU_BADGE[k]
        badge(lay, k, int(bx * W / 768), int(by * W / 768 - Y0))
        cu_badge[k] = lay

    def lineup_frame(z, ay):
        cx = W / 2
        vw, vh = W / z, H / z
        x0 = min(max(0, cx - vw / 2), W - vw)
        y0 = min(max(0, ay - ay / z), H - vh)
        im = lineup_hi.crop((int(x0 * 2), int(y0 * 2), int((x0 + vw) * 2), int((y0 + vh) * 2))).resize((W, H), Image.LANCZOS)
        return im, (x0, y0, z)

    def lineup_badges(view):
        x0, y0, z = view
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        for k, (gx, gy) in LINEUP_GLASS.items():
            X = (gx * W / 768 - x0) * z
            Y = (gy * W / 768 - Y0 - y0) * z
            badge(lay, k, int(X), int(Y - 60), r=56)
        return lay

    def lineup_sparks(lay, view, t):
        x0, y0, z = view
        for j, (gx, gy, k) in enumerate(SPARKS):
            X = (gx * W / 768 - x0) * z
            Y = (gy * W / 768 - Y0 - y0) * z
            ph = 0.5 + 0.5 * np.sin(2 * np.pi * (t * SPARK_F + j * 0.37))
            spark(lay, X, Y, 26 * k * (0.75 + 0.45 * ph), 0.65 + 0.35 * ph)

    SPARK_F = max(1, round(total * 0.9)) / total   # целое число вспышек за ролик: в петле блики не прыгают
    grain_rng = np.random.default_rng(5)
    vign = None

    def finish(im):
        nonlocal vign
        a = np.asarray(im, np.float32)
        if vign is None:
            yy, xx = np.mgrid[0:H, 0:W]
            r = np.sqrt(((xx - W / 2) / (W * 0.75)) ** 2 + ((yy - H / 2) / (H * 0.75)) ** 2)
            vign = (1 - 0.22 * np.clip(r - 0.35, 0, 1) ** 1.5)[..., None].astype(np.float32)
        a = a * vign
        a[..., 0] *= 1.03
        a[..., 2] *= 0.96
        a += grain_rng.normal(0, 3.2, (H // 2, W // 2, 1)).repeat(2, 0).repeat(2, 1)
        return np.clip(a, 0, 255).astype(np.uint8)

    def cu_bright(im):   # крупные планы чуть светлее (v2: «тёмная гамма теряется в ленте»)
        a = np.asarray(im, np.float32) / 255
        return Image.fromarray(np.clip(255 * a ** 0.88, 0, 255).astype(np.uint8))

    def render(t):
        s = [x for x in seg if x[4] <= t][-1]
        name, dur, vi, vat, t0 = s
        u = t - t0
        lays = [] if name in "ABC" else [title]
        if name in ("wide", "timer", "cta"):
            ay = 700
            if name == "wide":   # движение в первую секунду: быстрый отъезд Z0→1.00, потом стоит
                z = 1.0 + (Z0 - 1) * (1 - bc.smooth(min(1.0, u / 0.9)))
            elif name == "timer":
                z = 1.0 + 0.02 * u / dur
            else:                # cta: плавный наезд 1.02→Z0, последний кадр = кадр 0 (петля без скачка)
                z = 1.02 + (Z0 - 1.02) * bc.smooth(min(1.0, u / max(1e-6, dur - 1 / FPS)))
            im, view = lineup_frame(z, ay)
            bl = lineup_badges(view)
            lineup_sparks(bl, view, t)
            lays.append(bl)
            if name == "wide" and u < HOOK_LEAD:
                lays.append(hook)
            if name == "timer":
                lays.append(rule_bottom)
            if name == "cta":
                lays.append(lock)
        elif name in "ABC":
            v = src[name]
            im = cu_bright(Image.fromarray(v[min(len(v) - 1, int(u * 24))]))
            z = 1.0 + 0.04 * u / dur
            vw, vh = W / z, H / z
            cx0, cy0 = (W - vw) / 2, (H - vh) * 0.3
            im = im.crop((int(cx0), int(cy0), int(cx0 + vw), int(cy0 + vh))).resize((W, H), Image.BILINEAR)
            if name == "B":
                sp = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                ph = 0.5 + 0.5 * np.sin(2 * np.pi * u * 0.9)
                spark(sp, (165 * W / 768 - cx0) * z, (1149 * W / 768 - Y0 - cy0) * z, 34 * (0.75 + 0.45 * ph), 0.65 + 0.35 * ph)
                lays.append(sp)
            lays.append(cu_badge[name])
        im = Image.fromarray(finish(im)).convert("RGBA")
        for x in seg:
            if x[2] is not None:
                a0 = x[4] + x[3]
                a1 = a0 + len(vos[x[2]]) / SR + 0.25
                if a0 - 0.05 <= t < min(a1, x[4] + x[1]):
                    lays.append(subs[x[2]])
        if name == "timer":
            lay, _ = timer.at(u)
            if lay is not None:
                lays.append(lay)
        for l in lays:
            im.alpha_composite(l)
        return im.convert("RGB")

    if frames_only:
        return seg, total, render

    # звук
    N = int(total * SR)
    mix = np.zeros(N + SR, np.float32)
    bed = pc.air_bed(total + 1, "room")[:N]
    mix[:N] += bed * 0.05
    for x in seg:
        if x[2] is not None:
            v = vos[x[2]] * 0.85
            i0 = int((x[4] + x[3]) * SR)
            mix[i0:i0 + len(v)] += v[:len(mix) - i0]
    t_timer = S["timer"][4]
    for at, d, turns, g in [(t_timer - 0.45, 0.45, 2, 0.28), (S["cta"][4], 0.7, 3, 0.30)]:
        a = bc.trr(d, turns, seed=int(at * 10)) * g
        i0 = int(at * SR)
        mix[i0:i0 + len(a)] += a[:len(mix) - i0]
    for q in range(TIMER_N):
        b = pc.ratchet(3, 22, seed=q + 20) * (0.18 if q < TIMER_N - 1 else 0.24)
        i0 = int((t_timer + q) * SR)
        mix[i0:i0 + len(b)] += b
    n = int(0.8 * SR)   # «вжух» на открытии (отъезд камеры)
    sw = np.random.default_rng(2).normal(0, 1, n).astype(np.float32)
    sw = np.convolve(sw, np.ones(40) / 40, mode="same") * np.sin(np.linspace(0, np.pi, n)) * 0.25
    mix[:n] += sw
    mix = mix[:N]
    fo = int(0.2 * SR)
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
    S = {x[0]: x for x in seg}
    times = [0.0, S["wide"][4] + 2.5, S["A"][4] + 1.0, S["B"][4] + 1.4, S["C"][4] + 1.0, S["timer"][4] + 1.5,
             S["cta"][4] + 0.6, total - 1 / FPS]
    th = [render(t).resize((270, 480), Image.LANCZOS) for t in times]
    sheet = Image.new("RGB", (4 * 270 + 5 * 12, 2 * 480 + 2 * 44 + 12), (16, 16, 16))
    d = ImageDraw.Draw(sheet)
    for k, (im, t) in enumerate(zip(th, times)):
        x, y = 12 + (k % 4) * 282, 12 + (k // 4) * 536
        sheet.paste(im, (x, y))
        d.text((x, y + 486), f"{t:.1f} s", font=font(bc.F_SANS, 24), fill=IVORY)
    sheet.save(OUT / f"{SPEC['id']}_contact.png")
    render(0.0).save(OUT / f"{SPEC['id']}_cover.png")
    for f in OUT.glob("frame_*.png"):
        f.unlink()
    for t in times:
        render(t).save(OUT / f"frame_{t:05.2f}.png")
    print(OUT / f"{SPEC['id']}_contact.png")
    # последние 3 с по 4 кадра в секунду + кадр 0 (проверка финала и стыка петли)
    tl = [total - 3 + k / 4 for k in range(12)] + [total - 1 / FPS, 0.0]
    th = [render(t).resize((216, 384), Image.LANCZOS) for t in tl]
    sheet = Image.new("RGB", (7 * 216 + 8 * 10, 2 * 384 + 2 * 40 + 10), (16, 16, 16))
    d = ImageDraw.Draw(sheet)
    for k, (im, t) in enumerate(zip(th, tl)):
        x, y = 10 + (k % 7) * 226, 10 + (k // 7) * 424
        sheet.paste(im, (x, y))
        d.text((x, y + 388), f"{t:.2f} s" + (" (кадр 0)" if k == len(tl) - 1 else ""), font=font(bc.F_SANS, 22), fill=IVORY)
    sheet.save(OUT / f"{SPEC['id']}_end3s.png")
    print(OUT / f"{SPEC['id']}_end3s.png")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--frames", action="store_true")
    a = ap.parse_args()
    seg, total, render = build(a.frames)
    sheets(seg, total, render)
