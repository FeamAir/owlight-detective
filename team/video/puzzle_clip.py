"""Режим `mode: puzzle` для build_clip.py — ролики-головоломки пилота 2 (без материалов игры).

Описание ролика — YAML (`clips/p2-*.yaml`): сцена (`scene` из clue_layers.SCENES + её параметры),
фоновые картинки (`gen` — файлы из <media>/gen, сгенерированные fal_gen.py), камера, экранный текст,
таймер, голос, звуки. Выход: <media>/<id>/<id>.mp4, <id>_cover.png (кадр 0), <id>_contact.png (6 кадров).
"""
import math
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

import build_clip as bc
import clue_layers as cl

W, H, FPS, SR = bc.W, bc.H, bc.FPS, bc.SR
FONTS = {"serif_b": bc.F_SERIF_B, "serif_i": bc.F_SERIF_I, "serif_bi": cl.F_SERIF_BI, "mono": bc.F_MONO_B,
         "sans": bc.F_SANS, "sans_b": bc.F_SANS_B}
SAFE_BOTTOM_Y = int(H * 0.80)  # нижние 20 % — под подписью и кнопками TikTok
SAFE_RIGHT_X = W - 150         # правый край — колонка кнопок


def col(c, a=255):
    if isinstance(c, str):
        c = {"ivory": bc.IVORY, "mustard": bc.MUSTARD, "green": bc.GREEN, "rust": bc.RUST, "ink": cl.INK}[c]
    return tuple(c[:3]) + ((c[3],) if len(c) == 4 else (a,))


# ----------------------------------------------------------------------------- экранный слой
def text_block(it, k=1.0):
    """Текст (с переносом) в прямоугольнике-подложке. Возвращает слой RGBA размера кадра×k
    (k = SS для текста «в сцене»: он едет вместе с камерой и не наезжает на панели)."""
    lay = Image.new("RGBA", (int(W * k), int(H * k)), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = ImageFont.truetype(FONTS[it.get("font", "serif_b")], int(it.get("size", 48) * k))
    x, y = it["x"] * k, it["y"] * k
    maxw = it.get("maxw", SAFE_RIGHT_X - it["x"] - 20) * k
    lines = []
    for para in it["text"].split("\n"):
        lines += bc.wrap(d, para, f, maxw)
    lh = it.get("lh", int(it.get("size", 48) * 1.22)) * k
    widest = max(d.textlength(ln, font=f) for ln in lines)
    align = it.get("align", "left")
    pad = it.get("pad", 18) * k
    bx0 = x if align == "left" else (x - widest / 2 if align == "center" else x - widest)
    if it.get("box"):
        d.rounded_rectangle((bx0 - pad, y - pad * 0.6, bx0 + widest + pad, y + lh * len(lines) + pad * 0.4),
                            radius=it.get("radius", 16) * k, fill=col(it["box"]))
    for i, ln in enumerate(lines):
        lw = d.textlength(ln, font=f)
        lx = bx0 if align == "left" else (x - lw / 2 if align == "center" else x - lw)
        d.text((lx, y + i * lh), ln, font=f, fill=col(it.get("color", "ivory")),
               stroke_width=int(it.get("stroke", 0) * k), stroke_fill=(0, 0, 0, 220))
    bb = lay.getbbox()
    bb = bb and tuple(v / k for v in bb)
    if bb and (bb[3] > SAFE_BOTTOM_Y or (bb[2] > SAFE_RIGHT_X and bb[1] > 700)):
        print(f"  ВНИМАНИЕ: текст «{it['text'][:30]}» заходит в безопасную зону: {bb}")
    return lay


def plate_layer(it, k=1.0):
    """«Case #N» (горчица) + «Clara West · AI detective» (тёмная плашка) — одна строка."""
    lay = Image.new("RGBA", (int(W * k), int(H * k)), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    sz = it.get("size", 32)
    f1 = ImageFont.truetype(bc.F_MONO_B, int(sz * k))
    f2 = ImageFont.truetype(bc.F_SANS, int((sz - 2) * k))
    x, y = it["x"] * k, it["y"] * k
    tw = d.textlength(it["case"], font=f1)
    hh = (sz + 18) * k
    d.rectangle((x, y, x + tw + 32 * k, y + hh), fill=bc.MUSTARD + (255,))
    d.text((x + 16 * k, y + 8 * k), it["case"], font=f1, fill=bc.GREEN + (255,))
    x2 = x + tw + 46 * k
    t2 = it.get("plate", "Clara West · AI detective")
    tw2 = d.textlength(t2, font=f2)
    d.rounded_rectangle((x2, y, x2 + tw2 + 36 * k, y + hh), radius=hh / 2, fill=(10, 14, 12, 190),
                        outline=bc.IVORY + (200,), width=max(2, int(2 * k)))
    d.text((x2 + 18 * k, y + 9 * k), t2, font=f2, fill=bc.IVORY + (255,))
    return lay


class Timer:
    """Таймер N→1: латунная сова (своя генерация, вырезана с белого фона) + крупная цифра на тёмной плашке."""

    def __init__(self, it, owl):
        self.it = it
        self.layers = {}
        n0 = it.get("from", 8)
        for n in range(1, n0 + 1):
            lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            d = ImageDraw.Draw(lay)
            x, y, w, h = it["x"], it["y"], it.get("w", 190), it.get("h", 112)
            d.rounded_rectangle((x, y, x + w, y + h), radius=h / 2, fill=(10, 14, 12, 205), outline=bc.MUSTARD + (255,),
                                width=4)
            oh = h - 14
            o = owl.resize((int(oh * owl.width / owl.height), oh), Image.LANCZOS)
            lay.alpha_composite(o, (x + 14, y + 7))
            f = ImageFont.truetype(bc.F_SERIF_B, int(h * 0.82))
            d.text((x + w - 22, y + h / 2 + 2), str(n), font=f, fill=bc.IVORY + (255,), anchor="rm")
            if it.get("label"):
                fl = ImageFont.truetype(bc.F_SANS_B, 30)
                d.text((x + w / 2, y + h + 10), it["label"], font=fl, fill=bc.IVORY + (255,), anchor="ma",
                       stroke_width=3, stroke_fill=(0, 0, 0, 200))
            self.layers[n] = lay
        self.n0 = n0

    def at(self, t):
        t0, t1 = self.it["t"]
        if not (t0 <= t < t1):
            return None, 0
        n = max(1, self.n0 - int((t - t0) / ((t1 - t0) / self.n0)))
        return self.layers[n], 1.0


def alpha_for(t, t0, t1, total, fade=0.2):
    if t < t0 or t >= t1:
        return 0.0
    a = 1.0
    if t0 > 0:
        a = min(a, (t - t0) / fade)
    if t1 < total:
        a = min(a, (t1 - t) / fade)
    return max(0.0, min(1.0, a))


# ----------------------------------------------------------------------------- камера
def cam_at(keys, t):
    """keys: [[t, cx, cy, z], ...] в координатах кадра; плавно между ключами."""
    if t <= keys[0][0]:
        return keys[0][1:]
    for k0, k1 in zip(keys, keys[1:]):
        if t <= k1[0]:
            u = bc.smooth((t - k0[0]) / max(1e-6, k1[0] - k0[0]))
            return [a + (b - a) * u for a, b in zip(k0[1:], k1[1:])]
    return keys[-1][1:]


def crop_box(cx, cy, z):
    vw, vh = cl.CW / z, cl.CH / z
    x0 = min(max(0, cx * cl.SS - vw / 2), cl.CW - vw)
    y0 = min(max(0, cy * cl.SS - vh / 2), cl.CH - vh)
    return (x0, y0, x0 + vw, y0 + vh)


# ----------------------------------------------------------------------------- звук
def ratchet(n_clicks, rate, seed, hard=1.0):
    rng = np.random.default_rng(seed)
    L = int(0.018 * SR)
    out = np.zeros(int((n_clicks / rate + 0.05) * SR), np.float32)
    tt = np.arange(L) / SR
    for c in range(n_clicks):
        i0 = max(0, int((c / rate + rng.uniform(-0.002, 0.002)) * SR))
        env = np.exp(-tt * 280)
        ring = np.sin(2 * np.pi * 3100 * tt) * 0.6 + np.sin(2 * np.pi * 4870 * tt) * 0.35 + np.sin(2 * np.pi * 1650 * tt) * 0.25
        noise = rng.normal(0, 1, L) * np.exp(-tt * 900)
        out[i0:i0 + L] += ((0.5 * noise + ring * env) * hard).astype(np.float32)
    return out / (np.abs(out).max() + 1e-9)


def air_bed(seconds, kind, seed=11):
    """Тихий фон: «terrace» — тёплый воздух/далёкий шелест; «room» — комнатная тишина. Свой синтез."""
    rng = np.random.default_rng(seed)
    n = int(seconds * SR)
    f = np.fft.rfft(rng.normal(0, 1, n).astype(np.float32))
    fr = np.fft.rfftfreq(n, 1 / SR)
    if kind == "terrace":
        shape = 1 / np.sqrt(np.maximum(fr, 30)) * (fr > 80) * (fr < 5000)
    else:
        shape = 1 / np.maximum(fr, 30) * (fr > 40) * (fr < 1500)
    x = np.fft.irfft(f * shape, n).astype(np.float32)
    x /= np.abs(x).max() + 1e-9
    slow = 0.75 + 0.25 * np.sin(np.arange(n) / SR * 2 * np.pi / 5.0)
    return x * slow.astype(np.float32)


def build_audio_puzzle(spec, total, vo_paths, outdir):
    N = int(total * SR)
    mix = np.zeros(N + SR, np.float32)
    amb = spec.get("ambience")
    if amb:
        X = SR
        b = air_bed(total + 1.0, amb["kind"])
        loop = b[:N].copy()
        r = np.linspace(0, 1, X, dtype=np.float32)
        loop[:X] = loop[:X] * r + b[N:N + X] * (1 - r)  # бесшовная петля фона
        mix[:N] += loop * amb.get("gain", 0.05)
    for k, s in enumerate(spec.get("sfx", [])):
        if s["name"] == "trr":
            a = bc.trr(s.get("dur", 1.0), s.get("turns", 3), seed=k + 3) * s.get("gain", 0.3)
        elif s["name"] == "ticks":  # ключик совы во время таймера: короткая серия щелчков каждую секунду
            a = np.zeros(int(s["dur"] * SR) + SR, np.float32)
            for q in range(int(s["dur"])):
                burst = ratchet(3, 22, seed=q + 20, hard=1.0) * (0.75 + 0.25 * (q == int(s["dur"]) - 1))
                i0 = int(q * SR)
                a[i0:i0 + len(burst)] += burst
            a *= s.get("gain", 0.22)
        else:
            continue
        i0 = int(s["at"] * SR)
        mix[i0:i0 + len(a)] += a[:len(mix) - i0]
    for i, vo in enumerate(spec.get("vo", [])):
        if i in vo_paths:
            v = bc.vo_audio(vo_paths[i], spec.get("max_pause", 0.55)) * 0.85
            i0 = int(vo["at"] * SR)
            end = vo["at"] + len(v) / SR
            if end > total - 0.2:
                print(f"  ВНИМАНИЕ: реплика {i + 1} кончается на {end:.2f} с, ролик {total} с")
            mix[i0:i0 + len(v)] += v[:len(mix) - i0]
    mix = mix[:N]
    wav = outdir / "mix.wav"
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(mix, -1, 1) * 32767).astype(np.int16).tobytes())
    return wav


def _lufs(path):
    r = subprocess.run(["ffmpeg", "-nostats", "-i", str(path), "-af", "ebur128", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    tail = r[r.rindex("Summary:"):]
    return float(tail.split("I:")[1].split("LUFS")[0])


def normalize_wav(wav, target=-14.0, ceiling_db=-1.5):
    """Громкость −14 LUFS: усиление по замеру + мягкий ограничитель пиков (щелчки ключика) на −1,5 dB."""
    with wave.open(str(wav)) as w:
        x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32767
    out = wav.with_name("mix_norm.wav")
    for _ in range(3):  # ограничитель чуть снижает громкость — подгоняем за 2–3 шага
        g = 10 ** ((target - _lufs(wav if _ == 0 else out)) / 20)
        x = x * g
        c = 10 ** (ceiling_db / 20)
        x = np.where(np.abs(x) > c * 0.8, np.sign(x) * (c * 0.8 + (c * 0.2) * np.tanh((np.abs(x) - c * 0.8) / (c * 0.2))), x)
        st = np.repeat(x[:, None], 2, axis=1)
        with wave.open(str(out), "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((np.clip(st, -1, 1) * 32767).astype(np.int16).tobytes())
        if abs(_lufs(out) - target) < 0.5:
            break
    print(f"  звук: {_lufs(out):.1f} LUFS")
    return out


def remux_audio(mp4, wav):
    """Заменить звук в готовом ролике без пересборки кадров."""
    tmp = mp4.with_name(mp4.stem + "_tmp.mp4")
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(mp4), "-i", str(wav), "-map", "0:v", "-map", "1:a",
                    "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2", "-shortest",
                    "-movflags", "+faststart", str(tmp)], check=True)
    tmp.replace(mp4)


# ----------------------------------------------------------------------------- сборка
def main_puzzle(spec, a, media):
    outdir = media / spec["id"]
    outdir.mkdir(parents=True, exist_ok=True)
    total = float(spec["duration"])

    # голос (кэш как в build_clip: та же строка с теми же настройками не оплачивается повторно)
    vo_paths, spent = {}, 0
    for i, vo in enumerate(spec.get("vo", [])):
        if a.no_voice:
            break
        p, n = bc.synth(spec, media, i, vo, dry=a.count)
        spent += n
        if p:
            vo_paths[i] = p
    if a.count:
        print(f"знаков в закадре (с тегами): {sum(len(bc.vo_text(v)) for v in spec.get('vo', []))}; ещё не озвучено: {spent}")
        return
    print(f"голос: потрачено сейчас {spent} знаков")
    if a.voice:
        return

    # сцена
    gen = {k: (media / v) for k, v in spec["gen"].items()}
    sc = cl.SCENES[spec["scene"]](gen, spec.get("scene_cfg", {}))
    bg, fg, anim = sc["bg"], sc["fg"], sc.get("anim")
    owl = cl.owl_cutout(media / spec["owl"])
    par = spec.get("parallax", 0.8)
    keys = spec["camera"]

    # экранный слой
    items, scene_items = [], []
    for it in spec.get("overlays", []):
        kind = it.get("type", "text")
        k = cl.SS if it.get("space") == "scene" else 1.0
        lay = plate_layer(it, k) if kind == "plate" else text_block(it, k)
        (scene_items if k != 1.0 else items).append((it.get("t", [0, total]), lay))
    timer = Timer(spec["timer"], owl) if spec.get("timer") else None
    grade = spec.get("grade", {"vignette": 0.25, "grain": 0.035, "fade_in": 0, "fade_out": 0})

    def frame_at(t, idx):
        cx, cy, z = cam_at(keys, t)
        bx, by, bz = cam_at(keys, 0)
        # параллакс: фон движется меньше слоя улик
        zb = 1 + (z - 1) * par
        cbx, cby = bx + (cx - bx) * par, by + (cy - by) * par
        box_b = crop_box(cbx, cby, zb)
        src = bg
        if anim:
            src = bg.copy()
            anim(t, src)
        img = src.resize((W, H), Image.BICUBIC, box=box_b).convert("RGBA")
        box_f = crop_box(cx, cy, z)
        if fg is not None:
            img.alpha_composite(fg.resize((W, H), Image.BICUBIC, box=box_f))
        for (t0, t1), lay in scene_items:  # текст «в сцене» — едет с камерой
            al = alpha_for(t, t0, t1, total)
            if al > 0:
                part = lay.resize((W, H), Image.BICUBIC, box=box_f)
                if al < 1:
                    arr = np.asarray(part).copy()
                    arr[..., 3] = (arr[..., 3] * al).astype(np.uint8)
                    part = Image.fromarray(arr)
                img.alpha_composite(part)
        img = bc.finish(img.convert("RGB"), t, total, idx, grade).convert("RGBA")
        for (t0, t1), lay in items:
            al = alpha_for(t, t0, t1, total)
            if al <= 0:
                continue
            if al < 1:
                arr = np.asarray(lay).copy()
                arr[..., 3] = (arr[..., 3] * al).astype(np.uint8)
                lay = Image.fromarray(arr)
            img.alpha_composite(lay)
        if timer:
            lay, _ = timer.at(t)
            if lay is not None:
                img.alpha_composite(lay)
        return img.convert("RGB")

    # обложка (кадр 0) и лист из 6 кадров
    f0 = frame_at(0.0, 0)
    f0.save(outdir / f"{spec['id']}_cover.png", optimize=True)
    times = spec.get("contact", [0, total * 0.15, total * 0.35, total * 0.55, total * 0.8, total - 1 / FPS])
    tw, th, pad = 340, int(340 * H / W), 14
    sheet = Image.new("RGB", (pad + 3 * (tw + pad), pad + 2 * (th + pad + 34)), (24, 26, 25))
    d = ImageDraw.Draw(sheet)
    fnt = ImageFont.truetype(bc.F_SANS, 22)
    for k, t in enumerate(times):
        im = frame_at(t, int(t * FPS))
        im.save(outdir / f"still_{t:05.2f}.png")
        x = pad + (k % 3) * (tw + pad)
        y = pad + (k // 3) * (th + pad + 34)
        sheet.paste(im.resize((tw, th), Image.LANCZOS), (x, y))
        d.text((x, y + th + 6), f"{t:.2f} s", font=fnt, fill=bc.IVORY)
    cp = outdir / f"{spec['id']}_contact.png"
    sheet.save(cp, optimize=True)
    print("лист:", cp)
    if a.stills:
        return

    wav = normalize_wav(build_audio_puzzle(spec, total, vo_paths, outdir))
    mp4 = outdir / f"{spec['id']}.mp4"
    if getattr(a, "audio_only", False) and mp4.exists():
        remux_audio(mp4, wav)
        print("звук заменён:", mp4)
        return
    nfr = int(round(total * FPS))
    cmd = ["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
           "-i", "-", "-i", str(wav), "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-pix_fmt", "yuv420p",
           "-profile:v", "high", "-level", "4.1", "-r", str(FPS),
           "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2",
           "-t", f"{total:.3f}", "-movflags", "+faststart", str(mp4)]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for k in range(nfr):
        p.stdin.write(frame_at(k / FPS, k).tobytes())
        if k % 90 == 0:
            print(f"  кадр {k}/{nfr}", flush=True)
    p.stdin.close()
    if p.wait() != 0:
        sys.exit("ffmpeg: ошибка кодирования")
    print("готово:", mp4, f"{mp4.stat().st_size / 1e6:.1f} МБ", f"{bc.ffprobe_dur(mp4):.2f} с")
