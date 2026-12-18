#!/usr/bin/env python3
"""Ролик #3 (новый) «Tea for the Thief» — формат «5 улик» (scripts/week1/five-clues-candidates.md, кандидат 1,
все правки редактора логики; сокращения по team/reviews/five-clues-logic.md: таймер 3 с, «Who?» на старт таймера, ряд 1,8 с).

План: хук (Kling: въезд через плечо Клары в закрытую музыкальную комнату) → 5 следов с бейджами 1–5
→ ряд из четырёх гостей (полночь, часы 12:00, буквы A–D) → A / B / C / D крупно (камера сверху вниз: волосы → петлица,
чашка, часы → блюдце → колени; петлица — крупная врезка) → таймер 3→1 с полосой-повтором пяти следов → «Comment A, B, C or D»
→ наплыв в кадр 0 (петля). Клара — единственный голос; слова гостей — её пересказ с буквой («A: “…”»), субтитр = реплика.
Улики нарисованы кодом (v03b_plates.py). Ни один кадр со знаками «лево/право» не отражён после слоёв. Ответ нигде не показан.

  python3 team/video/v03b_plates.py          # слои улик (один раз)
  python3 team/video/v03b_build.py           # собрать
  python3 team/video/v03b_build.py --frames  # только контрольные листы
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
import v03b_plates as vp  # noqa: E402

W, H, FPS, SR = 1080, 1920, 30, 48000
MEDIA = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v03b-tea")
GEN = MEDIA / "gen"
SPEC = yaml.safe_load((HERE / "clips" / "v03b-tea.yaml").read_text())
OUT = MEDIA / SPEC["id"]
TEMPO = 1.22
FILES = {
    "hook_vid": GEN / "k_hook_d93f3dec.mp4",   # из hook2_5e25fc90.png (берет на её правой стороне, лица нет)
    "owl": Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/pilot2/gen/owl_white_08cbd459.png"),
}
PLATES = {k: GEN / f"P_{k}.png" for k in ("t12", "t3", "t45", "line", "A", "B", "C", "D")}

# камера следов: плашка, zoom (от ширины плашки 1536), центр (высокие координаты), лёгкий наезд
TRACE_CAM = {
    "t1": ("t12", 1.40, (548, 1520), 0.05),
    "t2": ("t12", 2.20, (880, 1480), 0.06),
    "t3": ("t3", 2.50, (690, 800), 0.05),
    "t4": ("t45", 1.60, (1000, 1860), 0.05),
    "t5": ("t45", 2.00, (750, 1000), 0.06),
}
GUEST_Z = 1.30
GUEST_PAN = (1050, 1909)            # центр окна по высоте: волосы сверху → колени снизу
LINE_S, LINE_OFF = 0.603, (-6, 113)  # ряд: люди в x 60–920 (правые 150 px — кнопки TikTok)
THUMB = {"t1": ("t12", (650, 1600), 1000), "t2": ("t12", (900, 1580), 560), "t3": ("t3", (690, 930), 480),
         "t4": ("t45", (980, 2120), 640), "t5": ("t45", (750, 965), 560)}   # полоса-повтор: крупно место улики
LINE_BADGE = {"A": (410, 1015), "B": (680, 1065), "C": (994, 1105), "D": (1414, 1175)}

IVORY, MUSTARD, GREEN = bc.IVORY, bc.MUSTARD, bc.GREEN
F_B = bc.F_SERIF_B


def font(p, s):
    return ImageFont.truetype(p, s)


def read_video(path, t0, t1):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t0), "-t", str(t1 - t0), "-i", str(path),
                          "-vf", f"scale={W}:-2:flags=lanczos,crop={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)


# ----------------------------------------------------------------------------- экранные слои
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
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=MUSTARD + (255,), outline=IVORY + (255,), width=max(3, r // 12))
    d.text((cx, cy + r * 0.06), letter, font=font(F_B, int(r * 1.45)), fill=GREEN + (255,), anchor="mm")


def title_layer():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.text((60, 150), "FIVE CLUES", font=font(F_B, 84), fill=IVORY + (255,), stroke_width=5, stroke_fill=(0, 0, 0, 210))
    f = font(bc.F_SANS_B, 24)
    t = "CASE #3 · Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((60, 256, 60 + tw + 32, 296), radius=20, fill=(12, 16, 13, 180))
    d.text((76, 262), t, font=f, fill=IVORY + (235,))
    return lay


def ai_tag():
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(bc.F_SANS_B, 22)
    t = "Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((60, 96, 60 + tw + 28, 132), radius=18, fill=(12, 16, 13, 170))
    d.text((74, 101), t, font=f, fill=IVORY + (225,))
    return lay


def final_layer(t="Comment A, B, C or D"):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(F_B, 60)
    tw = d.textlength(t, font=f)
    d.rounded_rectangle((500 - tw / 2 - 34, 300, 500 + tw / 2 + 34, 404), radius=24, fill=MUSTARD + (245,))
    d.text((500, 352), t, font=f, fill=GREEN + (255,), anchor="mm")
    return lay


def flower_inset(kind, cx=780, cy=560, r=118):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.ellipse((cx - r - 6, cy - r - 6, cx + r + 6, cy + r + 6), fill=(12, 16, 13, 150))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(18, 16, 14, 255), outline=IVORY + (255,), width=5)
    f = vp.flower_cut(kind)
    s = 1.62 * r / max(f.size)
    f = f.resize((int(f.width * s), int(f.height * s)), Image.LANCZOS)
    lay.alpha_composite(f, (int(cx - f.width / 2), int(cy - f.height / 2)))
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
HOOK_LEAD = 0.25
GAP = 0.12
LINE_DUR = 1.8
GUEST_DUR = 3.4
TIMER_N = 3
TIMER_AT = 0.1
CTA_DUR = 1.0
LOOP_X = 0.4


def plan(vos):
    """Сегменты: [имя, длина, индекс реплики, сдвиг реплики от начала сегмента, начало]."""
    L = [len(v) / SR for v in vos]
    seg = [["hook", HOOK_LEAD + L[0] + 0.08, 0, HOOK_LEAD]]
    for i in range(5):
        seg.append([f"t{i + 1}", L[i + 1] + GAP, i + 1, 0.05])
    seg.append(["lineup", LINE_DUR, 6, 0.05])
    seg.append(["A", None, 7, None])
    for k, i in (("B", 8), ("C", 9), ("D", 10)):
        seg.append([k, max(GUEST_DUR, 0.3 + L[i] + 0.3), i, 0.3])
    seg.append(["timer", TIMER_AT + TIMER_N, 11, TIMER_AT])
    seg.append(["cta", CTA_DUR, None, 0])
    # A: реплика ряда («Four guests…») договаривается поверх начала кадра A, потом слова A
    spill = 0.05 + L[6] - LINE_DUR
    a_lead = max(0.3, spill + 0.2)
    seg[7][3] = a_lead
    seg[7][1] = max(GUEST_DUR, a_lead + L[7] + 0.3)
    t = 0.0
    for s in seg:
        s.append(t)
        t += s[1]
    return seg, t


def _sub(text):
    if len(text) > 2 and text[1:3] == ": " and text[0] in "ABCD":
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
    # окна субтитров: от старта реплики до min(конец + 0,25, старт следующей)
    starts = sorted((x[4] + x[3], x[2]) for x in seg if x[2] is not None)
    sub_win = []
    for j, (a0, i) in enumerate(starts):
        a1 = a0 + len(vos[i]) / SR + 0.25
        nxt = starts[j + 1][0] - 0.05 if j + 1 < len(starts) else total
        sub_win.append((a0 - 0.05, min(a1, nxt) if i != 11 else S["timer"][4] + S["timer"][1], i))

    hook_v = read_video(FILES["hook_vid"], 0, S["hook"][1] + 0.1)
    plates = {k: Image.open(p).convert("RGB") for k, p in PLATES.items()}

    title, tag = title_layer(), ai_tag()
    subs = {}
    for i in range(len(SUBS)):
        if i == 0:
            subs[i] = dialog(SUBS[i], 330, size=48)
        elif i <= 5:
            subs[i] = dialog(SUBS[i], 320)
        elif i == 11:
            subs[i] = dialog(SUBS[i], 290, size=48)
        else:
            subs[i] = dialog(SUBS[i], 150, size=48)
    owl = cl.owl_cutout(FILES["owl"])
    timer = pc.Timer({"t": [0, TIMER_N], "from": TIMER_N, "x": 740, "y": 150, "w": 190, "h": 112}, owl)
    cta = final_layer()
    num = {}
    for i in range(1, 6):
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        badge(lay, str(i), 140, 240)
        num[f"t{i}"] = lay
    gbadge, ginset = {}, {}
    for k in "ABCD":
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        badge(lay, k, 140, 470)
        gbadge[k] = lay
        ginset[k] = flower_inset(vp.GUEST[k]["kind"])

    def view(im, z, cx, cy):
        vw = vp.HW / z
        vh = vw * H / W
        x0 = min(max(0, cx - vw / 2), vp.HW - vw)
        y0 = min(max(0, cy - vh / 2), vp.HH - vh)
        return im.crop((int(x0), int(y0), int(x0 + vw), int(y0 + vh))).resize((W, H), Image.LANCZOS), (x0, y0, W / vw)

    # ряд: люди уменьшены, чтобы влезть в x 60–920; поля — размытая тёмная копия
    line = plates["line"]
    bg = line.resize((int(vp.HW * 0.703), int(vp.HH * 0.703)), Image.LANCZOS).crop((0, 0, W, H)).filter(ImageFilter.GaussianBlur(18))
    bg = Image.eval(bg, lambda v: int(v * 0.55))
    sm = line.resize((int(vp.HW * LINE_S), int(vp.HH * LINE_S)), Image.LANCZOS)
    m = Image.new("L", sm.size, 0)
    ImageDraw.Draw(m).rectangle((0, 0, sm.width - 30, sm.height), fill=255)
    bg.paste(sm, LINE_OFF, m.filter(ImageFilter.GaussianBlur(14)))
    line_frame = bg
    line_badges = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for k, (x, y) in LINE_BADGE.items():
        badge(line_badges, k, int(x * LINE_S + LINE_OFF[0]), int(y * LINE_S + LINE_OFF[1]), r=50)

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

    def trace_img(name, u, dur):
        pk, z, (cx, cy), dz = TRACE_CAM[name]
        im, _ = view(plates[pk], z * (1 + dz * bc.smooth(min(1, u / dur))), cx, cy)
        return im

    def line_img(u, dur, z0=1.0, dz=0.03):
        z = z0 + dz * u / max(dur, 1e-6)
        vw, vh = W / z, H / z
        x0, y0 = (W - vw) / 2 * 0.9, (H - vh) * 0.62
        return line_frame.crop((int(x0), int(y0), int(x0 + vw), int(y0 + vh))).resize((W, H), Image.BILINEAR), (x0, y0, z)

    # полоса-повтор пяти следов (для таймера): кадры следов в середине без текста, с бейджами
    strip = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    tw_, th_, gap, sx, sy = 160, 200, 12, 60, 456
    for i in range(5):
        pk, (cx, cy), cw = THUMB[f"t{i + 1}"]
        ch = cw * th_ / tw_
        th = plates[pk].crop((int(cx - cw / 2), int(cy - ch / 2), int(cx + cw / 2), int(cy + ch / 2))).resize((tw_, th_), Image.LANCZOS)
        x = sx + i * (tw_ + gap)
        d = ImageDraw.Draw(strip)
        d.rounded_rectangle((x - 4, sy - 4, x + tw_ + 4, sy + th_ + 4), radius=10, fill=MUSTARD + (255,))
        strip.paste(th, (x, sy))
        badge(strip, str(i + 1), x + 30, sy + 30, r=24)

    def base(name, u, dur):
        lays = []
        if name == "hook":
            im = Image.fromarray(hook_v[min(len(hook_v) - 1, int(u * 24))])
        elif name.startswith("t") and name != "timer":
            im = trace_img(name, u, dur)
            lays.append(num[name])
        elif name == "lineup":
            im, _ = line_img(u, dur)
            lays.append(line_badges)
        elif name in ("timer", "cta"):
            uu = u if name == "timer" else S["timer"][1] + u
            im, _ = line_img(uu, S["timer"][1] + CTA_DUR, z0=1.0, dz=0.02)
            lays.append(line_badges)
        else:   # гость: камера сверху вниз
            k = bc.smooth(min(1.0, u / dur))
            cy = GUEST_PAN[0] + (GUEST_PAN[1] - GUEST_PAN[0]) * k
            im, _ = view(plates[name], GUEST_Z, 768, cy)
            lays += [gbadge[name], ginset[name]]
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
        im = base(name, u, dur)
        lays = [title] if name == "hook" else [tag]
        if name == "timer" or name == "cta":
            lays.append(strip)
        for a0, a1, i in sub_win:
            if a0 <= t < a1:
                lays.append(subs[i])
        if name == "timer":
            lay, _ = timer.at(u)
            if lay is not None:
                lays.append(lay)
        if name == "cta":
            lays.append(cta)
        for l in lays:
            im.alpha_composite(l)
        im = im.convert("RGB")
        if name == "cta" and u > dur - LOOP_X:
            if hook0_frame is None:
                hook0_frame = render(0.0)
            a = min(1.0, (u - (dur - LOOP_X)) / (LOOP_X - 1 / FPS))
            im = Image.blend(im, hook0_frame, bc.smooth(a))
        return im

    if frames_only:
        return seg, total, render

    N = int(total * SR)
    mix = np.zeros(N + SR, np.float32)
    bed = pc.air_bed(total + 1, "room")
    loop = bed[:N].copy()
    X = SR
    r = np.linspace(0, 1, X, dtype=np.float32)
    loop[:X] = loop[:X] * r + bed[N:N + X] * (1 - r)
    mix[:N] += loop * 0.05
    for x in seg:
        if x[2] is not None:
            v = vos[x[2]] * 0.85
            i0 = int((x[4] + x[3]) * SR)
            mix[i0:i0 + len(v)] += v[:len(mix) - i0]
    t_timer = S["timer"][4] + TIMER_AT
    for at, d, turns, g in [(t_timer - 0.45, 0.45, 2, 0.20), (S["cta"][4], 0.7, 3, 0.26)]:
        a = bc.trr(d, turns, seed=int(at * 10)) * g
        i0 = int(at * SR)
        mix[i0:i0 + len(a)] += a[:len(mix) - i0]
    for q in range(TIMER_N):
        b = pc.ratchet(3, 22, seed=q + 20) * (0.14 if q < TIMER_N - 1 else 0.2)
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
    times = [0.0, S["hook"][4] + 2.5] + [S[f"t{i}"][4] + S[f"t{i}"][1] * 0.6 for i in range(1, 6)] + \
            [S["lineup"][4] + 1.0] + [S[k][4] + S[k][1] * f for k in "ABCD" for f in (0.15, 0.85)] + \
            [S["timer"][4] + 1.5, S["cta"][4] + 0.3]
    cols = 6
    rows = (len(times) + cols - 1) // cols
    th = [render(t).resize((270, 480), Image.LANCZOS) for t in times]
    sheet = Image.new("RGB", (cols * 270 + (cols + 1) * 12, rows * (480 + 44) + 12), (16, 16, 16))
    d = ImageDraw.Draw(sheet)
    for k, (im, t) in enumerate(zip(th, times)):
        x, y = 12 + (k % cols) * 282, 12 + (k // cols) * 524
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
