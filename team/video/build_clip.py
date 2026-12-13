#!/usr/bin/env python3
"""Сборка вертикального ролика TikTok (1080x1920, 30 fps, H.264 + AAC) по файлу-описанию YAML.

Вход:   team/video/clips/<ролик>.yaml  — кадры, камера, эффекты, текст закадра, субтитры, звуки, обложка.
Выход:  <media>/<id>/  — <id>.mp4, <id>_cover.png, кадры-проверки, голос (кэш), временные файлы.
        Лист стоп-кадров для директора — путь из поля `contact_out` (маленький PNG, можно в git).

Запуск (из корня ветки tiktok):
  python3 team/video/build_clip.py team/video/clips/04-owl-holiday-eve.yaml --media ../tiktok-media
  ключи:  --count     только посчитать знаки закадра (без запросов к ElevenLabs);
          --voice     только озвучить (кэш: повторно не платим за ту же строку с теми же настройками);
          --stills    только стоп-кадры (быстро, для подгонки кадров);
          --no-voice  собрать без голоса (тишина вместо закадра) — черновик.
Нужно: Python 3 + Pillow + numpy + PyYAML, ffmpeg/ffprobe, git (исходники берутся из ветки игры только чтением),
сеть до api.elevenlabs.io (ключ подставляет прокси; в заголовке уходит фиктивное значение).

Всё рисуется кодом (Pillow/numpy), звуки синтезируются (numpy).

Режим `mode: puzzle` (пилот 2, 13.12.2026) — ролик-головоломка без материалов игры:
  фон — свои картинки, сгенерированные на fal.ai (`fal_gen.py`, кэш и журнал трат `fal-usage.csv`);
  улики — точным слоем кодом (`clue_layers.py`): стаканы/лёд/уровни, предметы, план, клавиатура, письмо;
  экранный слой — заголовок, условие, реплики, «Case #», плашка «Clara West · AI detective», таймер с совой;
  камера (наезд) + параллакс фона и слоя улик; звук — голос Клары + «тр-р-р» и тиканье ключика на таймере;
  петля: последние кадры совпадают с первым; безопасные зоны: низ 20 % и правый край свободны.
  python3 team/video/build_clip.py team/video/clips/p2-01-ice-lemonade.yaml --media <папка pilot2>
"""
import argparse
import csv
import datetime
import hashlib
import json
import math
import subprocess
import sys
import urllib.request
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent  # корень ветки tiktok
W, H, FPS = 1080, 1920, 30
SR = 48000
SAFE_TOP, SAFE_BOTTOM, SAFE_RIGHT, SAFE_LEFT = 150, 400, 150, 60

MUSTARD = (0xB0, 0x85, 0x2E)
GREEN = (0x2E, 0x46, 0x36)
RUST = (0x6E, 0x2F, 0x1E)
IVORY = (0xEC, 0xE4, 0xD3)
F_SERIF_B = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"
F_SERIF_I = "/usr/share/fonts/truetype/crosextra/Caladea-Italic.ttf"
F_MONO_B = "/usr/share/fonts/truetype/liberation/LiberationMono-Bold.ttf"
F_SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
F_SANS_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

GAME_REPO = Path("/home/user/owlight-detective")
TTS_URL = "https://api.elevenlabs.io/v1/text-to-speech/{voice}?output_format=mp3_44100_128"
USAGE_CSV = HERE / "voice-usage.csv"


# ----------------------------------------------------------------------------- утилиты
def smooth(u):
    u = min(1.0, max(0.0, u))
    return u * u * (3 - 2 * u)


def keyed(keys, t, default=0.0):
    """Кусочно-линейная функция по ключам [[t, v], ...]."""
    if not keys:
        return default
    if t <= keys[0][0]:
        return keys[0][1]
    for (t0, v0), (t1, v1) in zip(keys, keys[1:]):
        if t <= t1:
            return v0 + (v1 - v0) * smooth((t - t0) / max(1e-6, t1 - t0))
    return keys[-1][1]


def run(cmd, **kw):
    return subprocess.run(cmd, check=True, **kw)


def ffprobe_dur(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         capture_output=True, text=True, check=True).stdout
    return float(out.strip())


def decode_audio(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).copy()


def vo_audio(path, max_pause=0.55, thr_db=-40):
    """Закадр: паузы внутри фразы длиннее max_pause укорачиваются до max_pause (v3 любит секундные паузы)."""
    v = decode_audio(path)
    v = v / (np.abs(v).max() + 1e-9)
    win = int(0.02 * SR)
    n = len(v) // win
    rms = np.sqrt((v[:n * win].reshape(n, win) ** 2).mean(1) + 1e-12)
    quiet = 20 * np.log10(rms) < thr_db
    keep = np.ones(n, bool)
    lim = int(max_pause / 0.02)
    i = 0
    while i < n:
        if quiet[i]:
            j = i
            while j < n and quiet[j]:
                j += 1
            if i > 0 and j < n and j - i > lim:  # только внутренние паузы
                a = i + lim // 2
                keep[a:a + (j - i - lim)] = False
            i = j
        else:
            i += 1
    out = np.concatenate([v[k * win:(k + 1) * win] for k in range(n) if keep[k]] + [v[n * win:]])
    return out.astype(np.float32)


# ----------------------------------------------------------------------------- исходники
def fetch_sources(spec, media):
    """Картинки игры — только чтение из ветки игры (git show) в кэш <media>/src."""
    srcdir = media / "src"
    srcdir.mkdir(parents=True, exist_ok=True)
    out = {}
    for name, gpath in spec["sources"].items():
        dst = srcdir / gpath.replace("/", "_")
        if not dst.exists():
            data = subprocess.run(["git", "-C", str(GAME_REPO), "show", f"{spec['game_ref']}:{gpath}"],
                                  capture_output=True, check=True).stdout
            dst.write_bytes(data)
        out[name] = dst
    return out


# ----------------------------------------------------------------------------- голос
def vo_text(vo):
    return (vo.get("tag", "") + " " + vo["text"]).strip()


def vo_file(spec, media, idx, vo):
    v = spec["voice"]
    key = json.dumps([v, vo_text(vo), vo.get("take", 0)], sort_keys=True)
    h = hashlib.sha1(key.encode()).hexdigest()[:8]
    return media / spec["id"] / "voice" / f"vo{idx + 1:02d}_{h}.mp3"


def synth(spec, media, idx, vo, dry=False):
    path = vo_file(spec, media, idx, vo)
    text = vo_text(vo)
    if path.exists():
        return path, 0
    if dry:
        return None, len(text)
    v = spec["voice"]
    body = {"text": text, "model_id": v["model_id"], "language_code": v.get("language_code", "en"),
            "voice_settings": {"stability": v["stability"], "similarity_boost": v["similarity_boost"]}}
    if "style" in v:
        body["voice_settings"]["style"] = v["style"]
    if "seed" in v:
        body["seed"] = v["seed"] + vo.get("take", 0)
    req = urllib.request.Request(TTS_URL.format(voice=v["voice_id"]), data=json.dumps(body).encode(), method="POST",
                                 headers={"xi-api-key": "proxy-injects-real-key", "Content-Type": "application/json",
                                          "Accept": "audio/mpeg"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
            cost = r.headers.get("character-cost") or r.headers.get("x-character-count") or ""
            rid = r.headers.get("request-id") or ""
    except urllib.error.HTTPError as e:
        sys.exit(f"ElevenLabs: ошибка {e.code}: {e.read()[:400]!r} — голос не получен, ролик не собираю.")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    new = not USAGE_CSV.exists()
    with USAGE_CSV.open("a", newline="") as f:
        w = csv.writer(f)
        if new:
            w.writerow(["date", "clip", "line", "chars_sent", "credits_header", "model", "seed", "file", "text"])
        w.writerow([datetime.date.today().isoformat(), spec["id"], idx + 1, len(text), cost, v["model_id"],
                    body.get("seed", ""), path.name, text])
    return path, len(text)


# ----------------------------------------------------------------------------- спрайты
def make_folders(n=4, label=None, w=420):
    """Стопка картонных папок (вид спереди-сверху, низкий ракурс); label — ярлык-закладка на верхней папке."""
    h = int(w * 0.62)
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    manila = [(176, 140, 88), (160, 124, 76), (186, 150, 96), (150, 116, 70), (170, 134, 84)]
    y = h - 8
    rng = np.random.default_rng(7 + n)
    for i in range(n):
        th, top_h = 26, 30
        off = int(rng.integers(-10, 10))
        x0, x1 = 20 + off, w - 20 + off
        c = manila[i % len(manila)]
        d.rectangle((x0, y - th, x1, y), fill=tuple(int(v * 0.7) for v in c))  # передний торец
        d.line((x0, y - th // 2, x1, y - th // 2), fill=tuple(int(v * 0.55) for v in c), width=2)
        d.polygon([(x0, y - th), (x1, y - th), (x1 - 14, y - th - top_h), (x0 + 14, y - th - top_h)], fill=c)
        y -= th
    if label:
        top_y = y - 30
        d.rounded_rectangle((60, top_y - 64, 170, top_y + 6), radius=8, fill=(196, 162, 108))
        d.rectangle((72, top_y - 54, 158, top_y - 6), fill=(236, 228, 211))
        f = ImageFont.truetype(F_SERIF_B, 46)
        d.text((115, top_y - 31), label, font=f, fill=(31, 42, 58), anchor="mm")
        d.line((w * 0.55, top_y + 4, w * 0.55, h - 8), fill=(110, 47, 30), width=5)  # тесёмка
    return im.crop(im.getbbox()).filter(ImageFilter.GaussianBlur(0.8))


def load_sprite(kind, paths):
    if kind == "@folders":
        return make_folders(4)
    if kind.startswith("@folder:"):  # одна папка с ярлыком, напр. "@folder:1"
        return make_folders(1, label=kind.split(":", 1)[1])
    im = Image.open(paths[kind]).convert("RGBA")
    return im.crop(im.getbbox())


def tilt_head(sprite, cut_v, pivot, deg):
    """Наклон головы заводной совы: голова (выше линии cut_v) поворачивается вокруг pivot."""
    if abs(deg) < 0.05:
        return sprite
    w, h = sprite.size
    cut = int(cut_v * h)
    body = sprite.copy()
    a = np.asarray(body.split()[-1]).copy()
    a[:cut - 6] = 0
    ramp = np.linspace(0, 1, 12)[:, None]
    a[cut - 6:cut + 6] = (a[cut - 6:cut + 6] * ramp).astype(np.uint8)
    body.putalpha(Image.fromarray(a))
    head = sprite.copy()
    a2 = np.asarray(head.split()[-1]).copy()
    a2[cut + 6:] = 0
    head.putalpha(Image.fromarray(a2))
    px, py = pivot[0] * w, pivot[1] * h
    head = head.rotate(deg, resample=Image.BICUBIC, center=(px, py))
    out = Image.new("RGBA", sprite.size, (0, 0, 0, 0))
    out.alpha_composite(body)
    out.alpha_composite(head)
    return out


# ----------------------------------------------------------------------------- кадр
class Shot:
    def __init__(self, d, paths, sprites_cache):
        self.d = d
        self.bg = Image.open(paths[d["bg"]]).convert("RGB")
        if d.get("pad"):  # продлить картинку вниз тёмным «передним краем стола»: низ кадра всё равно под кнопками TikTok
            P = int(d["pad"])
            w0, h0 = self.bg.size
            ext = Image.new("RGB", (w0, h0 + P))
            ext.paste(self.bg, (0, 0))
            strip = self.bg.crop((0, h0 - 6, w0, h0)).resize((w0, P), Image.BILINEAR).filter(ImageFilter.GaussianBlur(30))
            g = np.linspace(0.5, 0.06, P, dtype=np.float32)[:, None, None]
            strip = Image.fromarray((np.asarray(strip, np.float32) * g).astype(np.uint8))
            ext.paste(strip, (0, h0))
            # мягкий шов: последние 40 px картинки плавно темнеют к уровню полосы
            arr = np.asarray(ext, np.float32).copy()
            F = 40
            arr[h0 - F:h0] *= np.linspace(1.0, 0.55, F, dtype=np.float32)[:, None, None]
            ext = Image.fromarray(arr.astype(np.uint8))
            self.bg = ext
        if d.get("bg_blur"):
            self.bg = self.bg.filter(ImageFilter.GaussianBlur(d["bg_blur"]))
        self.dur = float(d["dur"])
        self.sprites = []
        for s in d.get("sprites", []):
            if s["src"] not in sprites_cache:
                sprites_cache[s["src"]] = load_sprite(s["src"], paths)
            self.sprites.append((s, sprites_cache[s["src"]]))
        fx = d.get("fx", {})
        self.fx = fx
        rng = np.random.default_rng(abs(hash(d.get("name", "shot"))) % 2**32)
        n = 900
        self.parts = {"x": rng.random(n), "y": rng.random(n), "s": rng.random(n), "p": rng.random(n)}

    def cam(self, t):
        c = self.d["cam"]
        u = smooth(t / self.dur) if c.get("ease", True) else min(1, max(0, t / self.dur))
        f, to = c["from"], c.get("to", c["from"])
        return {k: f[k] + (to[k] - f[k]) * u for k in ("x", "y", "h")}

    def mapper(self, t):
        c = self.cam(t)
        vh = min(c["h"], self.bg.height, self.bg.width * H / W)
        vw = vh * W / H
        # окно камеры не выходит за края картинки
        x0 = min(max(0.0, c["x"] - vw / 2), self.bg.width - vw)
        y0 = min(max(0.0, c["y"] - vh / 2), self.bg.height - vh)
        s = H / vh
        return x0, y0, vw, vh, s

    def lamp(self, t):
        lo = self.fx.get("lamp_off")
        if not lo:
            return 1.0
        t0, t1 = lo["t"], lo["t"] + lo.get("fade", 0.35)
        if t < t0 - 0.35:
            return 1.0
        if t < t0:  # короткое «моргание» перед выключением
            return 0.75 + 0.25 * (math.sin((t - t0) * 60) > 0)
        return 1.0 - smooth((t - t0) / (t1 - t0))

    def render(self, t):
        x0, y0, vw, vh, s = self.mapper(t)
        frame = self.bg.resize((W, H), Image.BICUBIC, box=(x0, y0, x0 + vw, y0 + vh))
        img = np.asarray(frame, np.float32) / 255.0

        def to_out(px, py):
            return (px - x0) * s, (py - y0) * s

        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        L = self.lamp(t)
        fx = self.fx

        # мерцание лампы + тёплый свет
        for g in fx.get("glow", []):
            gx, gy = to_out(g["x"], g["y"])
            r = g["r"] * s
            m = np.exp(-(((xx - gx) ** 2 + (yy - gy) ** 2) / (r * r)))
            fl = 1.0 + g.get("flicker", 0.0) * (0.6 * math.sin(t * 7.3) + 0.4 * math.sin(t * 17.1 + 1.3)) \
                * (0.7 + 0.3 * math.sin(t * 2.1))
            col = np.array(g.get("color", [1.0, 0.82, 0.55]), np.float32)
            img = img * (1 + g["strength"] * L * fl * m[..., None] * col)

        # затемнение при выключенной лампе (кроме «светлых» прямоугольников — окно)
        keepmask = None
        if "lamp_off" in fx:
            dark = fx["lamp_off"].get("dark", 0.18)
            k = dark + (1 - dark) * L
            keepmask = np.zeros((H, W), np.float32)
            for (a, b, c, e) in fx["lamp_off"].get("keep", []):
                ax, ay = to_out(a, b)
                cx_, cy_ = to_out(c, e)
                keepmask[max(0, int(ay)):max(0, int(cy_)), max(0, int(ax)):max(0, int(cx_))] = 1
            keepmask = np.asarray(Image.fromarray((keepmask * 255).astype(np.uint8)).filter(
                ImageFilter.GaussianBlur(14)), np.float32) / 255
            kk = keepmask * fx["lamp_off"].get("keep_level", 0.85) + (1 - keepmask) * k
            img = img * kk[..., None] if L < 1 else img

        # дождь и снег в окне
        rain_amt = keyed(fx.get("rain", {}).get("keys"), t, 0) if "rain" in fx else 0
        snow_amt = keyed(fx.get("snow", {}).get("keys"), t, 0) if "snow" in fx else 0
        if rain_amt > 0.01 or snow_amt > 0.01:
            rects = (fx.get("rain") or fx.get("snow"))["rects"]
            layer = Image.new("L", (W, H), 0)
            dl = ImageDraw.Draw(layer)
            P = self.parts
            for (a, b, c, e) in rects:
                ax, ay = to_out(a, b)
                bx, by = to_out(c, e)
                rw, rh = bx - ax, by - ay
                if rain_amt > 0.01:
                    n = int(160 * rain_amt)
                    for i in range(n):
                        sp = 0.9 + 0.6 * P["s"][i]
                        py = ay + ((P["y"][i] + t * sp * 1.6) % 1.0) * rh
                        px = ax + P["x"][i] * rw + (py - ay) * 0.04
                        ln = (18 + 26 * P["s"][i]) * s / 2.67
                        dl.line((px, py, px + ln * 0.08, py + ln), fill=int(70 + 80 * P["p"][i]), width=2)
                if snow_amt > 0.01:
                    n = int(260 * snow_amt)
                    for i in range(n):
                        j = (i * 7 + 3) % len(P["x"])
                        sp = 0.12 + 0.12 * P["s"][j]
                        py = ay + ((P["y"][j] + t * sp) % 1.0) * rh
                        px = ax + ((P["x"][j] + 0.03 * math.sin(t * 1.3 + 9 * P["p"][j])) % 1.0) * rw
                        rr = (2.0 + 3.6 * P["s"][j]) * s / 2.67
                        dl.ellipse((px - rr, py - rr, px + rr, py + rr), fill=int(150 + 100 * P["p"][j]))
            clip = Image.new("L", (W, H), 0)
            dc = ImageDraw.Draw(clip)
            for (a, b, c, e) in rects:
                ax, ay = to_out(a, b)
                bx, by = to_out(c, e)
                dc.rectangle((ax, ay, bx, by), fill=255)
            layer = layer.filter(ImageFilter.GaussianBlur(1.1))
            la = np.asarray(layer, np.float32) / 255 * np.asarray(clip, np.float32) / 255
            col = np.array([0.80, 0.88, 0.95], np.float32)
            vis = 0.6
            cm = np.asarray(clip.filter(ImageFilter.GaussianBlur(6)), np.float32)[..., None] / 255
            haze = 0.28 * snow_amt * cm  # снежная дымка: окно светлеет, нарисованный дождь уходит
            img = img * (1 - haze) + np.array([0.42, 0.50, 0.58], np.float32) * haze
            img = img * (1 - la[..., None] * vis) + col * la[..., None] * vis

        # спрайты (сова, папки, пальто)
        pil = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8)).convert("RGBA")
        for sdesc, spr in self.sprites:
            sx = keyed(sdesc.get("x_keys"), t, sdesc["x"]) if sdesc.get("x_keys") else sdesc["x"]
            sy = keyed(sdesc.get("y_keys"), t, sdesc["y"]) if sdesc.get("y_keys") else sdesc["y"]
            sh = sdesc["h"] * s
            sw = sh * spr.width / spr.height
            ox, oy = to_out(sx, sy)
            src = spr
            if sdesc.get("tilt"):
                tl = sdesc["tilt"]
                src = tilt_head(spr, tl["cut"], tl["pivot"], keyed(tl["keys"], t, 0))
            im = src.resize((max(1, int(sw)), max(1, int(sh))), Image.LANCZOS)
            # свет: тень/тёплый тон/выключение лампы
            arr = np.asarray(im, np.float32)
            shade = sdesc.get("shade", 1.0) * (sdesc.get("lamp_dark", 0.1) + (1 - sdesc.get("lamp_dark", 0.1)) * L
                                               if "lamp_off" in fx else 1.0)
            warm = np.array([1.0 + sdesc.get("warm", 0), 1.0, 1.0 - sdesc.get("warm", 0)], np.float32)
            arr[..., :3] = np.clip(arr[..., :3] * shade * warm, 0, 255)
            # мягкий градиент света по спрайту (свет сбоку)
            if sdesc.get("side_light"):
                sl = sdesc["side_light"]
                ramp = np.linspace(1 - sl, 1 + sl * 0.4, arr.shape[1], dtype=np.float32)
                if sdesc.get("light_from", "right") == "left":
                    ramp = ramp[::-1]
                arr[..., :3] = np.clip(arr[..., :3] * ramp[None, :, None], 0, 255)
            im = Image.fromarray(arr.astype(np.uint8))
            px, py = int(ox - sw / 2), int(oy - sh)
            # тень на столе
            if sdesc.get("shadow", True):
                a = im.split()[-1].point(lambda v: v * 150 // 255)
                shadow = Image.new("RGBA", im.size, (6, 4, 2, 0))
                shadow.putalpha(a)
                lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                lay.paste(shadow, (px + int(sw * 0.06), py + int(sh * 0.03)), shadow)
                lay = lay.filter(ImageFilter.GaussianBlur(max(2, sh * 0.03)))
                pil.alpha_composite(lay)
            pil.alpha_composite(im, (px, py))
            # блик в стеклянных глазах
            ang = keyed(sdesc["tilt"]["keys"], t, 0) if sdesc.get("tilt") else 0.0
            for gl in sdesc.get("glints", []):
                amt = math.exp(-((t - gl["t"]) ** 2) / (2 * gl.get("w", 0.25) ** 2))
                if amt < 0.02:
                    continue
                for (u, v) in gl["eyes"]:
                    if ang:
                        pu, pv = sdesc["tilt"]["pivot"]
                        dx, dy = (u - pu) * sw, (v - pv) * sh
                        ra = math.radians(ang)
                        u = pu + (dx * math.cos(ra) + dy * math.sin(ra)) / sw
                        v = pv + (-dx * math.sin(ra) + dy * math.cos(ra)) / sh
                    gx, gy = px + u * sw - sw * 0.02, py + v * sh - sh * 0.012
                    star = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                    ds = ImageDraw.Draw(star)
                    R = sw * 0.06 * (0.6 + 0.4 * amt)
                    al = int(210 * amt)
                    ds.line((gx - R, gy, gx + R, gy), fill=(255, 226, 170, al // 2), width=2)
                    ds.line((gx, gy - R, gx, gy + R), fill=(255, 226, 170, al // 2), width=2)
                    ds.ellipse((gx - R * 0.25, gy - R * 0.25, gx + R * 0.25, gy + R * 0.25), fill=(255, 240, 210, al))
                    star = star.filter(ImageFilter.GaussianBlur(2.2))
                    pil.alpha_composite(star)
        return pil.convert("RGB")


# ----------------------------------------------------------------------------- оформление
_vign = None


def finish(rgb, t, total, frame_idx, grade):
    global _vign
    if _vign is None:
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        r = np.sqrt(((xx - W / 2) / (W * 0.62)) ** 2 + ((yy - H / 2) / (H * 0.62)) ** 2)
        _vign = (1 - grade.get("vignette", 0.35) * np.clip(r, 0, 1.3) ** 2)[..., None].astype(np.float32)
    img = np.asarray(rgb, np.float32) / 255
    img = img * _vign
    # плёночное зерно
    rng = np.random.default_rng(frame_idx)
    gr = rng.normal(0, 1, (H // 4, W // 4)).astype(np.float32)
    gr = np.asarray(Image.fromarray(((gr * 40) + 128).clip(0, 255).astype(np.uint8)).resize((W, H), Image.BILINEAR),
                    np.float32) / 255 - 0.5
    img = img + gr[..., None] * grade.get("grain", 0.05)
    # затемнение начала/конца
    fi, fo = grade.get("fade_in", 0.25), grade.get("fade_out", 0.6)
    k = min(1, t / fi if fi else 1, (total - t) / fo if fo else 1)
    img = img * max(0, k)
    return Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))


def wrap(draw, text, font, maxw):
    words, lines, cur = text.split(), [], ""
    for wd in words:
        t = (cur + " " + wd).strip()
        if draw.textlength(t, font=font) <= maxw:
            cur = t
        else:
            lines.append(cur)
            cur = wd
    lines.append(cur)
    return lines


def subtitle_layer(text):
    """Крупный субтитр в безопасной зоне: x от 60 до 930 (правые 150 px — кнопки), низ не ниже 1920-400."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = ImageFont.truetype(F_SERIF_B, 74)
    x0, x1 = SAFE_LEFT, W - SAFE_RIGHT
    lines = wrap(d, text, f, x1 - x0 - 60)
    lh = 88
    bottom = H - SAFE_BOTTOM - 70
    top = bottom - lh * len(lines)
    cx = (x0 + x1) / 2
    widest = max(d.textlength(ln, font=f) for ln in lines)
    d.rounded_rectangle((cx - widest / 2 - 30, top - 18, cx + widest / 2 + 30, bottom + 12), radius=22,
                        fill=(8, 10, 9, 150))
    for i, ln in enumerate(lines):
        y = top + i * lh + lh / 2
        d.text((cx, y), ln, font=f, fill=IVORY + (255,), anchor="mm", stroke_width=4, stroke_fill=(0, 0, 0, 200))
    return lay


def badge_layer(text):
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = ImageFont.truetype(F_SANS, 30)
    lw = d.textlength(text, font=f)
    x, y = SAFE_LEFT, SAFE_TOP + 30
    d.rounded_rectangle((x, y, x + lw + 40, y + 50), radius=25, fill=(10, 14, 12, 170), outline=IVORY + (200,), width=2)
    d.text((x + 20, y + 7), text, font=f, fill=IVORY + (255,))
    return lay


def cover(frame, c):
    """Обложка по шаблону team/visuals (ярлык рубрики, заголовок, подпись, плашка AI) поверх стоп-кадра."""
    base = frame.convert("RGBA")
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    grad = Image.linear_gradient("L").resize((W, 760))
    top = Image.new("RGBA", (W, 760), (10, 14, 12, 0))
    top.putalpha(ImageOps.invert(grad).point(lambda v: v * 215 // 255))
    ov.alpha_composite(top, (0, 0))
    bot = Image.new("RGBA", (W, 620), (10, 14, 12, 0))
    bot.putalpha(grad.resize((W, 620)).point(lambda v: v * 170 // 255))
    ov.alpha_composite(bot, (0, H - 620))
    x0, x1 = SAFE_LEFT, W - SAFE_RIGHT
    y = 300
    f_tag = ImageFont.truetype(F_MONO_B, 50)
    tw = d.textlength(c["label"], font=f_tag)
    d.rectangle((x0, y, x0 + tw + 48, y + 78), fill=MUSTARD + (255,))
    d.text((x0 + 24, y + 10), c["label"], font=f_tag, fill=GREEN)
    y += 92
    if c.get("part"):
        pw = d.textlength(c["part"], font=f_tag)
        d.rectangle((x0, y, x0 + pw + 48, y + 78), fill=RUST + (255,))
        d.text((x0 + 24, y + 10), c["part"], font=f_tag, fill=IVORY)
        y += 92
    f_h = ImageFont.truetype(F_SERIF_B, 96)
    ty = y + 24
    for ln in wrap(d, c["title"], f_h, x1 - x0)[:3]:
        d.text((x0 + 3, ty + 4), ln, font=f_h, fill=(0, 0, 0, 160))
        d.text((x0, ty), ln, font=f_h, fill=IVORY + (255,))
        ty += 108
    f_sig = ImageFont.truetype(F_SERIF_I, 44)
    ty += 24
    d.line((x0, ty + 26, x0 + 90, ty + 26), fill=MUSTARD + (255,), width=4)
    d.text((x0 + 108, ty), "Clara West, Atlas Assurance", font=f_sig, fill=MUSTARD + (255,))
    f_ai = ImageFont.truetype(F_SANS, 30)
    lw = d.textlength("AI character", font=f_ai)
    by = H - SAFE_BOTTOM - 70
    d.rounded_rectangle((x0, by, x0 + lw + 40, by + 50), radius=25, fill=(10, 14, 12, 180), outline=IVORY + (200,), width=2)
    d.text((x0 + 20, by + 7), "AI character", font=f_ai, fill=IVORY + (255,))
    base.alpha_composite(ov)
    return base.convert("RGB")


# ----------------------------------------------------------------------------- звук (синтез)
def trr(dur=1.1, turns=3, seed=1):
    """«Тр-р-р» заводного ключика: серии щелчков храповика (затухающие металлические импульсы), паузы между оборотами."""
    rng = np.random.default_rng(seed)
    n = int(dur * SR)
    out = np.zeros(n, np.float32)
    turn_len = dur / turns
    for k in range(turns):
        t0 = k * turn_len
        rate = 30 + rng.uniform(-3, 3)
        clicks = int(turn_len * 0.78 * rate)
        for c in range(clicks):
            tc = t0 + c / rate + rng.uniform(-0.002, 0.002)
            i0 = max(0, int(tc * SR))
            L = int(0.018 * SR)
            if i0 + L >= n:
                break
            tt = np.arange(L) / SR
            env = np.exp(-tt * (260 + rng.uniform(-40, 40)))
            noise = rng.normal(0, 1, L) * np.exp(-tt * 900)
            ring = (np.sin(2 * np.pi * 3100 * tt) * 0.6 + np.sin(2 * np.pi * 4870 * tt) * 0.35
                    + np.sin(2 * np.pi * 1650 * tt) * 0.25)
            amp = 0.55 + 0.45 * (c / max(1, clicks))  # пружина натягивается — щелчки твёрже
            out[i0:i0 + L] += (amp * (0.5 * noise + ring * env)).astype(np.float32)
    # лёгкое «тело» игрушки: низкий резонанс
    b = np.convolve(out, np.exp(-np.arange(400) / 80.0), mode="same") * 0.02
    out = out + b.astype(np.float32)
    return out / (np.abs(out).max() + 1e-9)


def rain_bed(seconds, seed=3):
    """Тихий шум дождя: розовый шум через простые фильтры + редкие капли. Свой синтез."""
    rng = np.random.default_rng(seed)
    n = int(seconds * SR)
    white = rng.normal(0, 1, n).astype(np.float32)
    f = np.fft.rfft(white)
    freqs = np.fft.rfftfreq(n, 1 / SR)
    shape = 1 / np.sqrt(np.maximum(freqs, 20)) * (freqs < 7000) * (freqs > 120)
    pink = np.fft.irfft(f * shape, n).astype(np.float32)
    pink /= np.abs(pink).max() + 1e-9
    drops = np.zeros(n, np.float32)
    for _ in range(int(seconds * 14)):
        i = rng.integers(0, n - 800)
        tt = np.arange(800) / SR
        drops[i:i + 800] += (np.sin(2 * np.pi * rng.uniform(1800, 4200) * tt) * np.exp(-tt * 300)
                             * rng.uniform(0.05, 0.2)).astype(np.float32)
    return pink * 0.8 + drops


def build_audio(spec, shots, starts, total, vo_paths, media):
    mix = np.zeros(int(total * SR) + SR, np.float32)
    amb = spec.get("ambience", {})
    if amb.get("rain"):
        bed = rain_bed(total + 1)
        tt = np.arange(len(bed)) / SR
        lvl = np.array([keyed(amb.get("keys", [[0, 1]]), x) for x in tt[::480]], np.float32)
        env = np.interp(tt, tt[::480], lvl).astype(np.float32)
        mix[:len(bed)] += bed * env * amb["rain"]
    for i, sh in enumerate(shots):
        for sfx in sh.d.get("sfx", []):
            if sfx["name"] == "trr":
                s = trr(sfx.get("dur", 1.1), sfx.get("turns", 3), seed=i + 1) * sfx.get("gain", 0.32)
            elif sfx["name"] == "click":  # выключатель лампы
                L = int(0.05 * SR)
                tt = np.arange(L) / SR
                s = (np.random.default_rng(9).normal(0, 1, L) * np.exp(-tt * 300)
                     + np.sin(2 * np.pi * 900 * tt) * np.exp(-tt * 120)).astype(np.float32)
                s = s / np.abs(s).max() * sfx.get("gain", 0.25)
            else:
                continue
            i0 = int((starts[i] + sfx["at"]) * SR)
            mix[i0:i0 + len(s)] += s[:len(mix) - i0]
        if vo_paths.get(i):
            v = vo_audio(vo_paths[i], spec.get("max_pause", 0.55)) * 0.85
            i0 = int((starts[i] + sh.d["vo"]["at"]) * SR)
            mix[i0:i0 + len(v)] += v[:len(mix) - i0]
    mix = mix[:int(total * SR)]
    fo = int(0.6 * SR)
    mix[-fo:] *= np.linspace(1, 0, fo)
    wav = media / spec["id"] / "mix.wav"
    pcm = (np.clip(mix, -1, 1) * 32767).astype(np.int16)
    import wave
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    return wav


# ----------------------------------------------------------------------------- сборка
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("clip")
    ap.add_argument("--media", default=str(ROOT.parent / "tiktok-media"))
    ap.add_argument("--count", action="store_true")
    ap.add_argument("--voice", action="store_true")
    ap.add_argument("--stills", action="store_true")
    ap.add_argument("--no-voice", action="store_true")
    ap.add_argument("--audio-only", action="store_true", help="puzzle: пересвести звук и заменить его в готовом mp4")
    a = ap.parse_args()

    spec = yaml.safe_load(Path(a.clip).read_text())
    media = Path(a.media).resolve()
    if spec.get("mode") == "puzzle":
        import puzzle_clip
        return puzzle_clip.main_puzzle(spec, a, media)
    outdir = media / spec["id"]
    outdir.mkdir(parents=True, exist_ok=True)

    # 1. голос
    vo_paths, spent, pending = {}, 0, 0
    for i, sd in enumerate(spec["shots"]):
        if "vo" not in sd:
            continue
        if a.no_voice:
            continue
        p, n = synth(spec, media, i, sd["vo"], dry=a.count)
        pending += n if a.count else 0
        spent += 0 if a.count else n
        if p:
            vo_paths[i] = p
    if a.count:
        allt = sum(len(vo_text(sd["vo"])) for sd in spec["shots"] if "vo" in sd)
        print(f"знаков в закадре (с тегами): {allt}; ещё не озвучено: {pending}")
        return
    print(f"голос: потрачено сейчас {spent} знаков; файлы: {[p.name for p in vo_paths.values()]}")
    if a.voice:
        return

    # 2. длительности: кадр не короче закадра + хвост
    paths = fetch_sources(spec, media)
    cache = {}
    shots = [Shot(sd, paths, cache) for sd in spec["shots"]]
    for i, sh in enumerate(shots):
        if i in vo_paths:
            need = sh.d["vo"]["at"] + len(vo_audio(vo_paths[i], spec.get("max_pause", 0.55))) / SR + sh.d["vo"].get("tail", 0.35)
            if need > sh.dur:
                print(f"кадр {i + 1}: удлиняю {sh.dur:.2f} -> {need:.2f} с (закадр длиннее)")
                sh.dur = need
    starts, acc = [], 0.0
    for sh in shots:
        starts.append(acc)
        acc += sh.dur
    total = acc
    print(f"длительность: {total:.2f} с; начала кадров: {[round(s, 2) for s in starts]}")
    xf = spec.get("crossfade", 0.4)
    grade = spec.get("grade", {})
    subs = [subtitle_layer(sh.d["sub"]) if sh.d.get("sub") else None for sh in shots]
    badge = badge_layer(spec.get("badge", "AI character"))

    def frame_at(t, idx):
        i = max(k for k in range(len(shots)) if starts[k] <= t + 1e-9)
        lt = t - starts[i]
        img = shots[i].render(lt)
        # наплыв на границе кадров
        if i + 1 < len(shots) and shots[i + 1].d.get("xfade", True) and starts[i + 1] - t < xf / 2:
            w = 0.5 - (starts[i + 1] - t) / xf
            img = Image.blend(img, shots[i + 1].render(t - starts[i + 1]), max(0, w))
        elif i > 0 and shots[i].d.get("xfade", True) and lt < xf / 2:
            w = 0.5 + lt / xf
            img = Image.blend(shots[i - 1].render(t - starts[i - 1]), img, min(1, w))
        img = finish(img, t, total, idx, grade).convert("RGBA")
        # субтитр текущего кадра
        sh = shots[i]
        if subs[i] is not None:
            s0 = sh.d["vo"]["at"] - 0.1 if "vo" in sh.d else 0.1
            s1 = sh.dur - 0.12
            al = min(1, (lt - s0) / 0.15, (s1 - lt) / 0.15)
            if al > 0:
                lay = subs[i] if al >= 1 else Image.fromarray(
                    (np.asarray(subs[i], np.float32) * [1, 1, 1, al]).astype(np.uint8))
                img.alpha_composite(lay)
        img.alpha_composite(badge)
        return img.convert("RGB")

    # 3. стоп-кадры и лист для директора
    stills = []
    for t in spec.get("contact", []):
        im = frame_at(t, int(t * FPS))
        p = outdir / f"still_{t:05.2f}.png"
        im.save(p)
        stills.append((t, im))
    if stills and spec.get("contact_out"):
        th_w = 300
        th_h = int(th_w * H / W)
        pad = 16
        sheet = Image.new("RGB", (pad + len(stills) * (th_w + pad), th_h + 2 * pad + 40), (24, 26, 25))
        d = ImageDraw.Draw(sheet)
        f = ImageFont.truetype(F_SANS, 22)
        for k, (t, im) in enumerate(stills):
            sheet.paste(im.resize((th_w, th_h), Image.LANCZOS), (pad + k * (th_w + pad), pad))
            d.text((pad + k * (th_w + pad), th_h + pad + 8), f"{t:.1f} s", font=f, fill=IVORY)
        cp = ROOT / spec["contact_out"]
        sheet.save(cp, optimize=True)
        print("лист стоп-кадров:", cp, cp.stat().st_size // 1024, "KB")
    if spec.get("cover"):
        c = spec["cover"]
        ci = shots[c["shot"] - 1]
        frame = ci.render(c["t"])
        frame = finish(frame, 5.0, 100.0, 0, dict(grade, grain=0.03))
        cv = cover(frame, c)
        cp = outdir / f"{spec['id']}_cover.png"
        cv.save(cp, optimize=True)
        print("обложка:", cp)
    if a.stills:
        return

    # 4. звук
    wav = build_audio(spec, shots, starts, total, vo_paths, media)

    # 5. видео
    mp4 = outdir / f"{spec['id']}.mp4"
    nfr = int(round(total * FPS))
    cmd = ["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
           "-i", "-", "-i", str(wav), "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-pix_fmt", "yuv420p",
           "-profile:v", "high", "-level", "4.1", "-r", str(FPS),
           "-af", "loudnorm=I=-14:TP=-1.5:LRA=11", "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2",
           "-shortest", "-movflags", "+faststart", str(mp4)]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for k in range(nfr):
        t = k / FPS
        p.stdin.write(frame_at(t, k).tobytes())
        if k % 60 == 0:
            print(f"  кадр {k}/{nfr}", flush=True)
    p.stdin.close()
    if p.wait() != 0:
        sys.exit("ffmpeg: ошибка кодирования")
    print("готово:", mp4, f"{mp4.stat().st_size / 1e6:.1f} МБ", f"{ffprobe_dur(mp4):.2f} с")


if __name__ == "__main__":
    main()
