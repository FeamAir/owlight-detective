#!/usr/bin/env python3
"""Ролик #3 «Not a Sound» (scripts/week1/batch-A.md, «Ролик №3 — финальная версия», правки редактора логики).

Сборка по шаблону style-template-game.md и конвейеру ролика #2 (v02_build.py):
  хук (ночь, Бесс поперёк порога, пустая подставка) → правило (общий план двора) → ворота крупно (замок, ключ у Клары)
  → A / B / C крупно → общий план: итоговая реплика + таймер 5→1 → «Comment A, B or C» → наплыв в кадр 0 (петля).
Клара — единственный голос; слова подозреваемых — её пересказ с буквой («A: “…”»), субтитр = реплика из yaml слово в слово.
Кадры — свои генерации Nano Banana 2 (fal), оживление Kling 2.5 Turbo: хук, B, C. A — неподвижная картинка
(Kling «смягчал» лай) с толчками камеры на каждом «гав» — лай читается без звука. Ответ нигде не показывается.

  python3 team/video/v03_plates.py           # подготовка картинок (один раз)
  python3 team/video/v03_build.py            # собрать
  python3 team/video/v03_build.py --frames   # только контрольные листы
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
MEDIA = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v03-not-a-sound")
GEN = MEDIA / "gen"
SPEC = yaml.safe_load((HERE / "clips" / "v03-not-a-sound.yaml").read_text())
OUT = MEDIA / SPEC["id"]
TEMPO = 1.2
SCALE_H = 1935
Y0 = 7
K = W / 768          # 768×1376 → 1080

FILES = {
    "hook_vid": GEN / "k_hook_e2ff3822.mp4",   # из hook_c.png: Бесс поперёк порога, глаза открыты, пасть закрыта
    "wide": GEN / "wide_81c5828f.png",          # двор утром: A, B внутри, C за запертыми воротами
    "gate": GEN / "gate2_afc7ea81.png",         # ворота крупно: цепь, замок, ключ в руке Клары (зеркало + правка: лица нет)
    "A_still": GEN / "cuA_L.png",               # Бесс лает на A (правка вырезки cropA: оскал, шерсть дыбом)
    "B_vid": GEN / "k_B_844d9298.mp4",
    "C_vid": GEN / "k_C_41f836ef.mp4",
    "owl": Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/pilot2/gen/owl_white_08cbd459.png"),
}
WIDE_BADGE = {"A": (255, 500), "B": (562, 830), "C": (447, 505)}   # 768×1376: A, C — над головой (C — за решёткой), B — у пояса слева (над головой попадал на ворота и в правые 150 px)
CU_BADGE = {"A": (470, 300), "B": (300, 330), "C": (585, 470)}
BARKS = [0.12, 0.55, 0.98, 1.41, 1.84, 2.27]   # A: толчки камеры на «гав» (секунды внутри кадра)
GATE_FOCUS = (420, 700)                        # 768×1376: замок и ключ — сюда наезд в кадре ворот

IVORY, MUSTARD, GREEN = bc.IVORY, bc.MUSTARD, bc.GREEN
F_B = bc.F_SERIF_B


# ----------------------------------------------------------------------------- исходники
def fit(im):
    im = im.convert("RGB").resize((W, SCALE_H), Image.LANCZOS)
    return im.crop((0, Y0, W, Y0 + H))


def read_video(path, t0, t1):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t0), "-t", str(t1 - t0), "-i", str(path),
                          "-vf", f"scale={W}:{SCALE_H}:flags=lanczos,crop={W}:{H}:0:{Y0}", "-f", "rawvideo",
                          "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)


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


def dialog(text, y, speaker="CLARA", size=50):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f, fs = font(F_B, size), font(F_B, 30)
    x0, x1, pad = 60, 920, 26
    lines = wrap(d, text, f, x1 - x0 - 2 * pad)
    lh = int(size * 1.18)
    h = pad + 38 + lh * len(lines) + pad - 6
    d.rounded_rectangle((x0, y, x1, y + h), radius=18, fill=(12, 16, 13, 205), outline=MUSTARD + (255,), width=3)
    d.text((x0 + pad, y + pad - 6), speaker, font=fs, fill=MUSTARD + (255,))
    for i, ln in enumerate(lines):
        d.text((x0 + pad, y + pad + 34 + i * lh), ln, font=f, fill=IVORY + (255,))
    return lay


def badge(lay, letter, cx, cy, r=62):
    d = ImageDraw.Draw(lay)
    d.ellipse((cx - r - 6, cy - r - 6, cx + r + 6, cy + r + 6), fill=(12, 16, 13, 170))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=MUSTARD + (255,), outline=IVORY + (255,), width=5)
    d.text((cx, cy + 4), letter, font=font(F_B, int(r * 1.45)), fill=GREEN + (255,), anchor="mm")


def title_layer():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.text((60, 150), "WHO TOOK THE SADDLE?", font=font(F_B, 72), fill=IVORY + (255,), stroke_width=5,
           stroke_fill=(0, 0, 0, 210))
    f = font(bc.F_SANS_B, 24)
    t = "CASE #3 · Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((60, 250, 60 + tw + 32, 290), radius=20, fill=(12, 16, 13, 180))
    d.text((76, 256), t, font=f, fill=IVORY + (235,))
    return lay


def ai_tag():
    """Маленькая плашка ИИ для кадров без заголовка (крупные планы, таймер)."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(bc.F_SANS_B, 22)
    t = "Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((60, 96, 60 + tw + 28, 132), radius=18, fill=(12, 16, 13, 170))
    d.text((74, 101), t, font=f, fill=IVORY + (225,))
    return lay


def final_layer(t="Comment A, B or C"):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 64)
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((540 - tw / 2 - 34, 330, 540 + tw / 2 + 34, 440), radius=24, fill=MUSTARD + (245,))
    d.text((540, 386), t, font=f, fill=GREEN + (255,), anchor="mm")
    return lay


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
HOOK_LEAD = 0.25   # кадр 0 — чистый хук с заголовком (стык петли), окно реплики появляется чуть позже
GAP = 0.1
TIMER_AT = 0.6     # таймер вступает через 0,6 с после начала итоговой реплики (шаблон §1, кадр 6)
TIMER_N = 5
CTA_DUR = 1.0
LOOP_X = 0.4      # последние 0,4 с — наплыв в кадр 0 (петля)


def plan(vos):
    L = [len(v) / SR for v in vos]
    seg = [["hook", HOOK_LEAD + L[0] + GAP, 0, HOOK_LEAD],
           ["rule", L[1] + GAP + 0.05, 1, 0.05],
           ["gate", L[2] + GAP + 0.1, 2, 0.05],
           ["A", max(2.25, L[3] + GAP), 3, 0.05],
           ["B", L[4] + GAP + 0.05, 4, 0.05],
           ["C", L[5] + GAP + 0.05, 5, 0.05],
           ["timer", TIMER_AT + TIMER_N, 6, 0.05],
           ["cta", CTA_DUR, None, 0]]
    t = 0.0
    for s in seg:
        s.append(t)
        t += s[1]
    return seg, t


def _sub(text):
    if len(text) > 2 and text[1:3] == ": " and text[0] in "ABC":
        return f"{text[:3]}“{text[3:]}”"
    return text


SUBS = [_sub(vo["text"]) for vo in SPEC["vo"]]


def build(frames_only=False):
    OUT.mkdir(parents=True, exist_ok=True)
    vos = vo_tracks()
    seg, total = plan(vos)
    total = round(total * FPS) / FPS
    print("план:", [(s[0], round(s[4], 2), round(s[1], 2)) for s in seg], "итого", round(total, 2))
    S = {x[0]: x for x in seg}

    src = {"hook": read_video(FILES["hook_vid"], 0, S["hook"][1] + 0.1)}
    for k in "BC":
        src[k] = read_video(FILES[f"{k}_vid"], 0.15, 0.15 + S[k][1] + 0.1)
    hook0 = Image.fromarray(src["hook"][0])
    wide_hi = fit(Image.open(FILES["wide"])).resize((W * 2, H * 2), Image.LANCZOS)
    gate_hi = fit(Image.open(FILES["gate"])).resize((W * 2, H * 2), Image.LANCZOS)
    a_hi = fit(Image.open(FILES["A_still"])).resize((W * 2, H * 2), Image.LANCZOS)

    title, tag = title_layer(), ai_tag()
    subs = {0: dialog(SUBS[0], 320, size=48), 1: dialog(SUBS[1], 320), 2: dialog(SUBS[2], 320, size=48),
            6: dialog(SUBS[6], 320)}
    for i in (3, 4, 5):
        subs[i] = dialog(SUBS[i], 150)
    owl = cl.owl_cutout(FILES["owl"])
    timer = pc.Timer({"t": [0, TIMER_N], "from": TIMER_N, "x": 740, "y": 150, "w": 190, "h": 112}, owl)
    cta = final_layer()
    cu_badge = {}
    for k in "ABC":
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bx, by = CU_BADGE[k]
        badge(lay, k, int(bx * K), int(by * K - Y0))
        cu_badge[k] = lay

    def view(hi, z, cx, cy):
        vw, vh = W / z, H / z
        x0 = min(max(0, cx - vw / 2), W - vw)
        y0 = min(max(0, cy - vh / 2), H - vh)
        im = hi.crop((int(x0 * 2), int(y0 * 2), int((x0 + vw) * 2), int((y0 + vh) * 2))).resize((W, H), Image.LANCZOS)
        return im, (x0, y0, z)

    def wide_badges(v):
        x0, y0, z = v
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        for k, (gx, gy) in WIDE_BADGE.items():
            badge(lay, k, int((gx * K - x0) * z), int((gy * K - Y0 - y0) * z), r=54)
        return lay

    WIDE_C = (590, 990)    # центр общего плана (люди и ворота), 1080-координаты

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

    def base(name, u, dur, t):
        """Картинка кадра без экранного текста + слои, привязанные к картинке (буквы)."""
        lays = []
        if name == "hook":
            v = src["hook"]
            im = Image.fromarray(v[min(len(v) - 1, int(u * 24))])
        elif name in ("rule", "timer", "cta"):
            if name == "rule":
                z = 1.22 + 0.04 * bc.smooth(u / dur)
            elif name == "timer":
                z = 1.24 + 0.05 * u / dur
            else:
                z = 1.29
            im, vw = view(wide_hi, z, *WIDE_C)
            lays.append(wide_badges(vw))
        elif name == "gate":
            z = 1.0 + 0.08 * bc.smooth(u / dur)
            im, _ = view(gate_hi, z, GATE_FOCUS[0] * K, GATE_FOCUS[1] * K - Y0)
        elif name == "A":
            # «гав»: короткий толчок камеры к собаке/человеку, затухает за 0,12 с; неподвижная проверенная картинка
            kick = sum(np.exp(-(u - b) / 0.06) for b in BARKS if 0 <= u - b < 0.3)
            z = 1.0 + 0.03 * u / dur + 0.018 * kick
            im, _ = view(a_hi, z, 560 * K, 760 * K - Y0 - 8 * kick)
            lays.append(cu_badge["A"])
        else:   # B, C — Kling, камера стоит, лёгкий наезд
            v = src[name]
            im = Image.fromarray(v[min(len(v) - 1, int(u * 24))])
            z = 1.0 + 0.04 * u / dur
            vw, vh = W / z, H / z
            cx0, cy0 = (W - vw) / 2, (H - vh) * 0.3
            im = im.crop((int(cx0), int(cy0), int(cx0 + vw), int(cy0 + vh))).resize((W, H), Image.BILINEAR)
            lays.append(cu_badge[name])
        im = Image.fromarray(finish(im)).convert("RGBA")
        for l in lays:
            im.alpha_composite(l)
        return im

    hook0_frame = None

    def render(t):
        nonlocal hook0_frame
        s = [x for x in seg if x[4] <= t + 1e-9][-1]
        name, dur, vi, vat, t0 = s
        u = t - t0
        im = base(name, u, dur, t)
        lays = []
        if name in ("hook", "rule", "gate"):
            lays.append(title)
        else:
            lays.append(tag)
        for x in seg:
            if x[2] is not None:
                a0 = x[4] + x[3]
                a1 = a0 + len(vos[x[2]]) / SR + 0.25
                if a0 - 0.05 <= t < min(a1, x[4] + x[1]):
                    lays.append(subs[x[2]])
        if name == "timer" and u >= TIMER_AT:
            lay, _ = timer.at(u - TIMER_AT)
            if lay is not None:
                lays.append(lay)
        if name == "cta":
            lays.append(cta)
        for l in lays:
            im.alpha_composite(l)
        im = im.convert("RGB")
        if name == "cta" and u > dur - LOOP_X:
            # петля: наплыв в кадр 0 (хук с заголовком); последний кадр = кадр 0
            if hook0_frame is None:
                hook0_frame = render(0.0)
            a = min(1.0, (u - (dur - LOOP_X)) / (LOOP_X - 1 / FPS))
            im = Image.blend(im, hook0_frame, bc.smooth(a))
        return im

    if frames_only:
        return seg, total, render

    # звук: тихий уличный воздух, «вжух» на открытии, ключик совы перед таймером и в финале, щелчки каждую секунду
    N = int(total * SR)
    mix = np.zeros(N + SR, np.float32)
    bed = pc.air_bed(total + 1, "terrace")
    loop = bed[:N].copy()
    X = SR
    r = np.linspace(0, 1, X, dtype=np.float32)
    loop[:X] = loop[:X] * r + bed[N:N + X] * (1 - r)
    mix[:N] += loop * 0.045
    for x in seg:
        if x[2] is not None:
            v = vos[x[2]] * 0.85
            i0 = int((x[4] + x[3]) * SR)
            mix[i0:i0 + len(v)] += v[:len(mix) - i0]
    t_timer = S["timer"][4] + TIMER_AT
    for at, d, turns, g in [(t_timer - 0.45, 0.45, 2, 0.24), (S["cta"][4], 0.7, 3, 0.28)]:
        a = bc.trr(d, turns, seed=int(at * 10)) * g
        i0 = int(at * SR)
        mix[i0:i0 + len(a)] += a[:len(mix) - i0]
    for q in range(TIMER_N):
        b = pc.ratchet(3, 22, seed=q + 20) * (0.16 if q < TIMER_N - 1 else 0.22)
        i0 = int((t_timer + q) * SR)
        mix[i0:i0 + len(b)] += b
    n = int(0.8 * SR)
    sw = np.random.default_rng(2).normal(0, 1, n).astype(np.float32)
    sw = np.convolve(sw, np.ones(40) / 40, mode="same") * np.sin(np.linspace(0, np.pi, n)) * 0.22
    mix[:n] += sw
    mix = mix[:N]
    fo = int(0.25 * SR)
    mix[-fo:] *= np.linspace(1, 0.5, fo)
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
    times = [0.0, S["hook"][4] + 2.0, S["rule"][4] + 1.2, S["gate"][4] + 2.0, S["A"][4] + 1.0, S["B"][4] + 1.2,
             S["C"][4] + 1.2, S["timer"][4] + 2.5, S["cta"][4] + 0.4, total - 1 / FPS]
    th = [render(t).resize((270, 480), Image.LANCZOS) for t in times]
    sheet = Image.new("RGB", (5 * 270 + 6 * 12, 2 * 480 + 2 * 44 + 12), (16, 16, 16))
    d = ImageDraw.Draw(sheet)
    for k, (im, t) in enumerate(zip(th, times)):
        x, y = 12 + (k % 5) * 282, 12 + (k // 5) * 536
        sheet.paste(im, (x, y))
        d.text((x, y + 486), f"{t:.1f} s", font=font(bc.F_SANS, 24), fill=IVORY)
    sheet.save(OUT / f"{SPEC['id']}_contact.png")
    render(0.0).save(OUT / f"{SPEC['id']}_cover.png")
    for f in OUT.glob("frame_*.png"):
        f.unlink()
    for t in times:
        render(t).save(OUT / f"frame_{t:05.2f}.png")
    print(OUT / f"{SPEC['id']}_contact.png")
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
