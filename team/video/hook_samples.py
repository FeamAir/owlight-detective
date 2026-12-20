#!/usr/bin/env python3
"""Круглый стол «Хук» 20.12.2026: два неподвижных образца кадра (1080×1920) для владельца.

  S1 «You saw the thief» — первая секунда: руки вора (вид глазами вора), левая держит чашку с лимоном,
     белые волоски на тёмном рукаве, кружево на крыле кресла, падающий зубчатый лепесток. Без зеркала.
  S2 «PAUSE. Find all 5» — комната сразу после кражи, 5 следов без пометок, Клара со спины.

Картинки генератора — hook-samples/gen (fal_call.py), точные следы — слоями из v03b_plates.py.
  python3 team/video/hook_samples.py
"""
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import v03b_plates as P  # noqa: E402

M = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/hook-samples")
G = M / "gen"
F_B = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"
F_I = "/usr/share/fonts/truetype/crosextra/Caladea-Italic.ttf"
F_S = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
IVORY = (246, 238, 220)
W, H = 1080, 1920


def font(p, s):
    return ImageFont.truetype(p, s)


def grade(im, dark=1.0, warm=True, vign=0.55, grain=3.2, seed=1, lights=()):
    a = np.asarray(im.convert("RGB"), np.float32)
    h, w = a.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    g = np.full((h, w), dark, np.float32)
    for (lx, ly, rad, k) in lights:
        g += k * np.exp(-(((xx - lx) ** 2 + (yy - ly) ** 2) / (2 * rad ** 2)))
    a *= np.clip(g, 0, 1.15)[..., None]
    if warm:
        a *= np.array([1.03, 1.0, 0.96], np.float32)
    r = np.sqrt(((xx - w / 2) / (w * 0.62)) ** 2 + ((yy - h * 0.48) / (h * 0.62)) ** 2)
    a *= (1 - vign * np.clip(r - 0.45, 0, 1) ** 1.4)[..., None]
    a += np.random.default_rng(seed).normal(0, grain, (h, w))[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def to_frame(im, box):
    return im.crop(box).resize((W, H), Image.LANCZOS)


def text_top(im, big, small, big_size=96, small_size=46, y=150):
    lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    # мягкая тёмная подложка сверху, чтобы текст читался на любом фоне
    sh = Image.new("L", im.size, 0)
    ImageDraw.Draw(sh).rectangle((0, 0, W, y + 330), fill=150)
    sh = sh.filter(ImageFilter.GaussianBlur(90))
    base = im.convert("RGBA")
    base.alpha_composite(Image.merge("RGBA", (*[Image.new("L", im.size, 0)] * 3, sh)))
    yy = y
    for line in big:
        f = font(F_B, big_size)
        tw = d.textlength(line, font=f)
        d.text(((W - tw) / 2, yy), line, font=f, fill=IVORY + (255,), stroke_width=5, stroke_fill=(0, 0, 0, 220))
        yy += int(big_size * 1.08)
    if small:
        f = font(F_I, small_size)
        tw = d.textlength(small, font=f)
        d.text(((W - tw) / 2, yy + 8), small, font=f, fill=(232, 196, 92, 255), stroke_width=3, stroke_fill=(0, 0, 0, 220))
    # метка ИИ — маленькая плашка
    f = font(F_S, 22)
    t = "Clara West is an AI character"
    tw = d.textlength(t, font=f)
    d.rounded_rectangle(((W - tw) / 2 - 14, 48, (W + tw) / 2 + 14, 84), radius=14, fill=(12, 16, 13, 150))
    d.text(((W - tw) / 2, 54), t, font=f, fill=(230, 224, 210, 220))
    base.alpha_composite(lay)
    return base.convert("RGB")


def falling_petal(base, cx, cy, L, rot, blur_len=5):
    """Лепесток в воздухе: тот же зубчатый лепесток, чуть смазан по вертикали (падает)."""
    lay = Image.new("RGBA", (P.HW, P.HH), (0, 0, 0, 0))
    P.petal(lay, cx, cy, L=L, Wd=L * 0.72, rot=rot, squash=0.7, seed=7)
    k = np.zeros((blur_len, 1), np.float32)
    a = np.asarray(lay, np.float32)
    out = np.zeros_like(a)
    for i in range(blur_len):     # смаз сверху вниз
        out += np.roll(a, i, axis=0) * (0.4 + 0.6 * i / blur_len)
    out /= sum(0.4 + 0.6 * i / blur_len for i in range(blur_len))
    lay = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")
    base.alpha_composite(lay)


# ----------------------------------------------------------------------------- S1
def s1():
    src = Image.open(G / "s1pov_e_ddaad054.png").convert("RGB").resize((P.HW, P.HH), Image.LANCZOS)
    base = src.convert("RGBA")
    # больше белых волосков на левом рукаве (генератор дал несколько)
    P.hairs(base, (120, 2150, 360, 2330), (240, 238, 230), 8, seed=11, wid=1.8, lmin=18, lmax=34)
    # падающий лепесток: правее чашки, на тёмном фоне
    falling_petal(base, 1000, 1900, L=124, rot=62)
    im = base.convert("RGB")
    im = grade(im, dark=0.30, vign=0.75, seed=2,
               lights=[(760, 1790, 330, 0.85), (560, 2050, 420, 0.35), (1490, 1900, 200, 0.6),
                       (1010, 1930, 140, 0.35), (120, 1350, 260, 0.25)])
    # холодный лунный свет в окне — немного вернуть
    fr = to_frame(im, (0, 0, P.HW, int(P.HW * 16 / 9)))
    return text_top(fr, ["You're watching", "a thief."], "Watch closely.", big_size=104, y=140)


# ----------------------------------------------------------------------------- S2
def small_cup(base, cx, cy, width=118, squash=0.46):
    """Чашка на блюдце в перспективе: верх как у v03b (ручка и ложечка слева, лимон), сжато по вертикали."""
    lay = Image.new("RGBA", (P.HW, P.HH), (0, 0, 0, 0))
    P.cup_top(lay, 900, 1376)
    lay = lay.crop((900 - 420, 1376 - 270, 900 + 270, 1376 + 270))
    k = width / 470
    w2, h2 = int(lay.width * k), int(lay.height * k * squash)
    lay = lay.resize((w2, h2), Image.LANCZOS)
    # стенка чашки: светлая полоса под верхом
    body = Image.new("RGBA", lay.size, (0, 0, 0, 0))
    ccx, ccy = int(420 * k), int(270 * k * squash)
    r = 140 * k
    d = ImageDraw.Draw(body)
    d.rectangle((ccx - r * 0.98, ccy, ccx + r * 0.98, ccy + r * 0.55), fill=(236, 232, 224, 255))
    d.ellipse((ccx - r * 0.86, ccy + r * 0.55 - r * 0.86 * squash * 0.5, ccx + r * 0.86, ccy + r * 0.55 + r * 0.86 * squash * 0.5),
              fill=(200, 194, 184, 255))
    body.alpha_composite(lay)
    ox, oy = int(cx - ccx), int(cy - ccy)
    sh = Image.new("RGBA", body.size, (8, 6, 4, 0))
    sh.putalpha(body.split()[3].point(lambda v: int(v * 0.5)))
    base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(4)), (ox + 3, oy + 4))
    base.alpha_composite(body, (ox, oy))


def s2():
    base = Image.open(G / "s2room_6989e9c6.png").convert("RGBA")   # 1536×2752 = размер слоёв v03b
    # след 1–2: чашка (ручка и ложечка слева, чай с лимоном) — поверх чашки генератора, левее на подносе
    small_cup(base, 1318, 1590, width=150, squash=0.58)
    # молоко в молочнике до края (не трогали)
    d = ImageDraw.Draw(base)
    d.ellipse((1396, 1590, 1436, 1603), fill=(236, 234, 226, 255))
    # след 3: лепесток на ковре
    P.petal(base, 640, 1800, L=112, Wd=84, rot=-30, squash=0.62, seed=5)
    # след 4: белые волоски на бархате (верх правого подлокотника и сиденье у края — то, что видно сзади)
    P.hairs(base, (1090, 1644, 1175, 1672), (236, 234, 228), 7, seed=8, wid=1.3, lmin=10, lmax=18)
    # след 5: жирное пятно на кружеве (место головы)
    P.grease(base, 818, 1410, rx=38, ry=17, seed=4)
    im = grade(base.convert("RGB"), dark=0.86, vign=0.5, seed=3,
               lights=[(1300, 1600, 260, 0.12), (818, 1420, 220, 0.08)])
    x0, y0, w = 200, 250, 1336
    fr = to_frame(im, (x0, y0, x0 + w, y0 + int(w * 16 / 9)))
    return text_top(fr, ["PAUSE."], "The thief left 5 traces.", big_size=120, small_size=58, y=130)


def main():
    out = M
    a = s1()
    a.save(out / "sample1_you_saw_the_thief.png")
    b = s2()
    b.save(out / "sample2_pause_find_5.png")
    for n, im in (("sample1", a), ("sample2", b)):
        im.resize((540, 960), Image.LANCZOS).save(out / "work" / f"{n}_540.png")
    print("ok")


if __name__ == "__main__":
    main()
