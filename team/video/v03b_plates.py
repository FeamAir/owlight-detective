#!/usr/bin/env python3
"""Ролик #3 (новый) «Tea for the Thief»: точные слои улик поверх картинок генератора (после fal_call.py).

Всё, что решает загадку, рисуется здесь кодом, а не доверяется генератору:
  след 1–2 — чашка сверху (ручка и ложечка слева, чай с лимоном), молочник полный (генератор);
  след 3 — красный лепесток с зубчатым краем («ножницы-зигзаг»);
  след 4 — белые волоски на тёмном бархате сиденья (чёрная кошка спит в углу кадра — генератор);
  след 5 — тёмное жирное пятно на белом кружеве спинки, на высоте головы;
  гости — часы (циферблат без стрелок и цифр), ложечка на блюдце, чай (лимон / молочный), цветок в петлице
  (гвоздика A, B, C / роза D — одна вырезка одного красного), волоски (рыжие A; белые B, C, D).
Картинки гостей B, C, D из генератора отражены по горизонтали ДО слоёв (генератор всегда давал чашку в правую руку);
после этого слои ставятся по месту, и стороны проверяются на листе. Ряд: руки у всех сложены на коленях, чашек в руках нет (правка генератора) — в ряду нет знаков «лево/право».
Все слои — в «высоком» размере 1536×2752 (картинки 1K увеличены ×2).

  python3 team/video/v03b_plates.py      → gen/P_*.png
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps

G = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v03b-tea/gen")
HW, HH = 1536, 2752
SS = 2   # сглаживание: рисуем вдвое крупнее и уменьшаем

SRC = {
    "t12": "t12_43abe269.png", "t3": "t3_4a2e29e2.png", "t45": "t45_b5ac67ed.png",
    "line": "lineup3_41070115.png", "flowers": "flowers_bf2a7fc0.png",
    "A": ("guestA2_a4be254f.png", False), "B": ("guestB_27eb2b78.png", True),
    "C": ("guestC3_80f00323.png", True), "D": ("guestD_5edd88a8.png", True),
}

# гости (высокие координаты, после отражения B/C/D). side: +1 — правая сторона КАРТИНКИ, −1 — левая.
# A: правша — чашка в правой руке (слева на картинке), часы на левом запястье (справа на картинке), ложечка справа от него (слева на картинке).
# B, C, D: левши — чашка в левой (справа на картинке), часы на правом (слева на картинке), ложечка слева от них (справа на картинке).
GUEST = {
    "A": dict(cup=(768, 1333, 104), watch=(1047, 1800), saucer=(777, 1790, 180, 55), spoon=-1, tea="lemon",
              flower=(965, 1340, 70), kind="carn", hair=((470, 2020, 1040, 2480), (214, 118, 52), 46)),
    "B": dict(cup=(768, 1347, 90), watch=(468, 1735), saucer=(752, 1730, 158, 50), spoon=+1, tea="lemon",
              flower=(580, 1325, 62), kind="carn", hair=((470, 2080, 1100, 2560), (242, 240, 232), 46)),
    "C": dict(cup=(768, 1327, 104), watch=(458, 1762), saucer=(755, 1745, 185, 55), spoon=+1, tea="milk",
              flower=(625, 1385, 66), kind="carn", hair=((460, 2060, 1090, 2540), (242, 240, 232), 46)),
    "D": dict(cup=(783, 1274, 87), watch=(518, 1617), saucer=(767, 1595, 155, 43), spoon=+1, tea="lemon",
              flower=(610, 1310, 70), kind="rose", hair=((440, 2180, 1150, 2650), (242, 240, 232), 70)),
}
LINE_FLOWERS = {"A": (430, 1325, 24, "carn"), "B": (720, 1380, 24, "carn"), "C": (1015, 1470, 26, "carn"),
                "D": (1420, 1552, 28, "rose")}
LINE_CUPS = [((180, 1785, 322, 1892), (-20, 112)), ((333, 1858, 482, 1968), (-80, 104)), ((502, 1950, 658, 2066), (-200, 22))]   # чашки на столике ряда — убрать (ручки давали бы ложный «знак»)
CLOCK = (160, 830, 31)
CUP1 = (900, 1640)          # след 1–2: центр чашки на подносе (t12, высокие координаты)
PETAL = (690, 930)         # след 3 (t3)
GREASE = (750, 965)        # след 5 (t45)
SEAT_HAIR = (700, 1960, 1260, 2280)


def hi(name, mirror=False):
    im = Image.open(G / name).convert("RGB")
    if mirror:
        im = ImageOps.mirror(im)
    if im.size != (HW, HH):
        im = im.resize((HW, HH), Image.LANCZOS)
    return im


def layer():
    return Image.new("RGBA", (HW * SS, HH * SS), (0, 0, 0, 0))


def flat(lay, blur=0.6):
    lay = lay.resize((HW, HH), Image.LANCZOS)
    return lay.filter(ImageFilter.GaussianBlur(blur)) if blur else lay


def shadow(lay, dx=8, dy=12, r=10, a=0.55):
    al = lay.split()[3].point(lambda v: int(v * a))
    sh = Image.new("RGBA", lay.size, (10, 6, 4, 0))
    sh.putalpha(al)
    sh = sh.filter(ImageFilter.GaussianBlur(r))
    out = Image.new("RGBA", lay.size, (0, 0, 0, 0))
    out.alpha_composite(sh, (dx, dy))
    out.alpha_composite(lay)
    return out


S = lambda v: int(round(v * SS))  # noqa: E731


def renderify(lay, lx, ly, rad, seed=3, warm=(1.04, 0.98, 0.88)):
    """Слой → «как в рендере»: тёплый свет лампы с одной стороны, лёгкая тень с другой, мелкое зерно."""
    a = np.asarray(lay, np.float32)
    yy, xx = np.mgrid[0:lay.size[1], 0:lay.size[0]].astype(np.float32)
    g = np.clip(1.08 - 0.30 * np.sqrt((xx - lx) ** 2 + (yy - ly) ** 2) / rad, 0.72, 1.08)
    a[..., :3] *= g[..., None] * np.array(warm, np.float32)
    a[..., :3] += np.random.default_rng(seed).normal(0, 4.0, a.shape[:2])[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


# ----------------------------------------------------------------------------- предметы
def spoon(d, x0, y0, x1, y1, bw, bh_k=0.62):
    """Ложечка: чаша в (x0,y0), конец ручки в (x1,y1); bw — длина чаши."""
    ang = math.atan2(y1 - y0, x1 - x0)
    ca, sa = math.cos(ang), math.sin(ang)
    L = math.hypot(x1 - x0, y1 - y0)
    def pt(u, v):
        return (S(x0 + u * ca - v * sa), S(y0 + u * sa + v * ca))
    # ручка — сужается к чаше
    hw0, hw1 = bw * 0.07, bw * 0.16
    poly = [pt(bw * 0.45, -hw0), pt(L, -hw1), pt(L + hw1, 0), pt(L, hw1), pt(bw * 0.45, hw0)]
    d.polygon(poly, fill=(150, 152, 158, 255))
    d.line([pt(bw * 0.5, -hw0 * 0.3), pt(L, -hw1 * 0.3)], fill=(235, 236, 240, 255), width=max(1, S(bw * 0.04)))
    # чаша
    n = 40
    bowl = [pt(bw * 0.5 * math.cos(2 * math.pi * k / n) - bw * 0.02, bw * 0.5 * bh_k * math.sin(2 * math.pi * k / n))
            for k in range(n)]
    d.polygon(bowl, fill=(160, 162, 168, 255), outline=(95, 97, 104, 255))
    hl = [pt(bw * 0.28 * math.cos(2 * math.pi * k / n) - bw * 0.08, bw * 0.28 * bh_k * math.sin(2 * math.pi * k / n) - bw * 0.06)
          for k in range(n)]
    d.polygon(hl, fill=(232, 234, 238, 255))


def lemon(d, cx, cy, r, squash=1.0):
    d.ellipse((S(cx - r), S(cy - r * squash), S(cx + r), S(cy + r * squash)), fill=(236, 196, 34, 255))
    r2 = r * 0.86
    d.ellipse((S(cx - r2), S(cy - r2 * squash), S(cx + r2), S(cy + r2 * squash)), fill=(250, 240, 190, 255))
    r3 = r * 0.76
    for k in range(9):
        a0, a1 = 2 * math.pi * k / 9 + 0.05, 2 * math.pi * (k + 1) / 9 - 0.05
        pts = [(S(cx + 0.1 * r * math.cos((a0 + a1) / 2)), S(cy + 0.1 * r * squash * math.sin((a0 + a1) / 2)))]
        for j in range(7):
            a = a0 + (a1 - a0) * j / 6
            pts.append((S(cx + r3 * math.cos(a)), S(cy + r3 * squash * math.sin(a))))
        d.polygon(pts, fill=(244, 214, 82, 255))


def cup_top(base, cx, cy):
    """След 1–2: чашка на блюдце сверху. Ручка — точно влево (9 ч), ложечка — на блюдце слева, ручкой наружу."""
    lay = layer()
    d = ImageDraw.Draw(lay)
    R = 232
    d.ellipse((S(cx - R), S(cy - R), S(cx + R), S(cy + R)), fill=(238, 234, 226, 255))
    d.ellipse((S(cx - R + 10), S(cy - R + 10), S(cx + R - 10), S(cy + R - 10)), outline=(190, 150, 60, 255), width=S(5))
    d.ellipse((S(cx - 150), S(cy - 150), S(cx + 150), S(cy + 150)), fill=(214, 208, 198, 255))   # углубление блюдца
    lay = shadow(lay, S(6), S(10), S(9), 0.5)
    d = ImageDraw.Draw(lay)
    spoon(d, cx - 150, cy + 98, cx - 360, cy + 150, 92)
    # ручка чашки — петля слева
    hx = cx - 140
    d.rounded_rectangle((S(hx - 78), S(cy - 30), S(hx + 10), S(cy + 30)), radius=S(30), fill=(248, 246, 242, 255),
                        outline=(170, 160, 150, 255), width=S(3))
    d.rounded_rectangle((S(hx - 56), S(cy - 12), S(hx - 4), S(cy + 12)), radius=S(12), fill=(214, 208, 198, 255))
    # чашка
    r = 140
    d.ellipse((S(cx - r - 6), S(cy - r - 2), S(cx + r + 6), S(cy + r + 12)), fill=(120, 110, 100, 120))
    d.ellipse((S(cx - r), S(cy - r), S(cx + r), S(cy + r)), fill=(250, 248, 244, 255), outline=(180, 172, 160, 255),
              width=S(3))
    d.ellipse((S(cx - r + 8), S(cy - r + 8), S(cx + r - 8), S(cy + r - 8)), outline=(190, 150, 60, 255), width=S(4))
    rt = 116
    d.ellipse((S(cx - rt), S(cy - rt), S(cx + rt), S(cy + rt)), fill=(150, 72, 20, 255))
    d.ellipse((S(cx - rt + 26), S(cy - rt + 18), S(cx + rt - 34), S(cy + rt - 40)), fill=(178, 96, 32, 255))
    d.ellipse((S(cx - rt + 54), S(cy - rt + 34), S(cx + rt - 62), S(cy + rt - 74)), fill=(196, 118, 44, 255))
    lemon(d, cx + 18, cy + 8, 62)
    d.arc((S(cx - rt + 10), S(cy - rt + 10), S(cx + rt - 10), S(cy + rt - 10)), 200, 250, fill=(255, 235, 200, 200),
          width=S(5))
    base.alpha_composite(renderify(flat(lay, 0.8), cx - 260, cy - 300, 520))


def petal(base, cx, cy, L=300, Wd=250, rot=-18, squash=0.8, seed=5):
    """След 3: лепесток гвоздики лежит на ковре — узкий «ноготок» у основания, широкий веер сверху;
    по всему широкому краю и по верху боков частые неровные зубцы («ножницы-зигзаг»). Жилок почти нет."""
    rng = np.random.default_rng(seed)
    left = []
    for j in range(16):
        u = j / 15
        w = 10 + (Wd / 2 - 10) * (math.sin(min(1, u * 1.15) * math.pi / 2) ** 1.6)
        x = -w + (rng.uniform(-9, 9) if u > 0.5 else 0)
        if u > 0.55 and j % 2:
            x -= rng.uniform(8, 16)
        left.append((x, -L * 0.80 * u))
    top = []
    n = 22
    for k in range(n * 2 + 1):
        u = k / (n * 2)
        a = math.pi * (1 - u)
        x = (Wd / 2) * math.cos(a)
        y = -L * 0.80 - (L * 0.20) * math.sin(a)
        amp = rng.uniform(14, 30) if k % 2 == 0 else rng.uniform(-6, 2)
        top.append((x + math.cos(a) * 0.5 * amp, y - math.sin(a) * amp))
    right = [(-x * rng.uniform(0.94, 1.04), y) for x, y in reversed(left)]
    pts = left + top + right
    ca, sa = math.cos(math.radians(rot)), math.sin(math.radians(rot))

    def tr(p):
        x, y = p
        y = (y + L * 0.5) * squash
        return (S(cx + x * ca - y * sa), S(cy + x * sa + y * ca))
    poly = [tr(p) for p in pts]
    lay = layer()
    d = ImageDraw.Draw(lay)
    d.polygon(poly, fill=(200, 22, 36, 255))
    m = Image.new("L", lay.size, 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    sh = layer()
    sd = ImageDraw.Draw(sh)
    bx, by = tr((0, -L * 0.02))
    for k in range(12, 0, -1):     # бледное основание
        f = k / 12
        sd.ellipse((bx - S(70 * f), by - S(70 * f), bx + S(70 * f), by + S(70 * f)), fill=(236, 150, 150, int(200 * (1 - f) + 20)))
    for q in range(9):             # мягкие складки
        px, py = tr((rng.uniform(-Wd * 0.4, Wd * 0.4), -L * rng.uniform(0.35, 0.9)))
        r = S(rng.uniform(25, 50))
        c = (130, 8, 20, 90) if q % 2 else (236, 60, 70, 80)
        sd.ellipse((px - r, py - r * 0.6, px + r, py + r * 0.6), fill=c)
    sh = sh.filter(ImageFilter.GaussianBlur(S(14)))
    lay.alpha_composite(Image.composite(sh, Image.new("RGBA", lay.size, (0, 0, 0, 0)), m))
    d = ImageDraw.Draw(lay)
    d.polygon(poly, outline=(130, 8, 20, 255), width=S(2))
    lay = shadow(lay, S(8), S(12), S(10), 0.6)
    base.alpha_composite(renderify(flat(lay, 0.6), cx - 300, cy - 300, 500))


def hairs(base, box, color, n, seed, wid=2.6, lmin=22, lmax=48):
    """Шерсть: пучки коротких тонких изогнутых волосков (пучок 4–9 шт.) + одиночные."""
    rng = np.random.default_rng(seed)
    lay = layer()
    d = ImageDraw.Draw(lay)
    x0, y0, x1, y1 = box
    centers = [(rng.uniform(x0, x1), rng.uniform(y0, y1)) for _ in range(max(3, n // 7))]
    for q in range(n * 2):
        if q % 3:
            cx, cy = centers[int(rng.integers(len(centers)))]
            x, y = cx + rng.normal(0, 26), cy + rng.normal(0, 18)
        else:
            x, y = rng.uniform(x0, x1), rng.uniform(y0, y1)
        a = rng.uniform(0, math.pi)
        ln = rng.uniform(lmin, lmax) * 0.75
        bend = rng.uniform(-0.9, 0.9)
        pts = []
        for j in range(6):
            u = j / 5 - 0.5
            aa = a + bend * u
            pts.append((S(x + ln * u * math.cos(aa)), S(y + ln * u * math.sin(aa))))
        c = tuple(int(np.clip(v + rng.normal(0, 8), 0, 255)) for v in color)
        d.line(pts, fill=c + (int(rng.uniform(170, 245)),), width=S(wid * rng.uniform(0.6, 1.0)), joint="curve")
    base.alpha_composite(flat(lay, 0.5))


def grease(base, cx, cy, rx=128, ry=84, seed=4):
    """След 5: тёмное жирное пятно на кружеве (затемнение с неровным краем + слабый маслянистый блеск)."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:HH, 0:HW].astype(np.float32)
    ang = np.arctan2(yy - cy, xx - cx)
    wob = 1 + 0.08 * np.sin(3 * ang + 1.1) + 0.05 * np.sin(5 * ang + 0.3) + 0.04 * np.sin(8 * ang)
    r = np.sqrt(((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2) / wob
    a = np.clip((1.02 - r) / 0.14, 0, 1) * (0.80 + 0.20 * np.clip((r - 0.70) / 0.25, 0, 1))   # край пятна темнее
    noise = np.asarray(Image.fromarray((rng.random((HH // 16, HW // 16)) * 255).astype(np.uint8)).resize((HW, HH), Image.BICUBIC),
                       np.float32) / 255
    a = a * (0.78 + 0.22 * noise)
    arr = np.asarray(base.convert("RGB"), np.float32)
    tint = np.array([0.40, 0.29, 0.10], np.float32)
    arr = arr * (1 - a[..., None] * (1 - tint))
    sheen = np.clip(1 - np.sqrt(((xx - cx + rx * 0.25) / (rx * 0.35)) ** 2 + ((yy - cy + ry * 0.3) / (ry * 0.25)) ** 2), 0, 1)
    arr += (sheen * a * 60)[..., None] * np.array([1.0, 0.9, 0.6], np.float32)
    out = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).convert("RGBA")
    base.paste(out)


def watch(base, cx, cy, r=34, strap_h=128):
    """Часы: ремешок поперёк запястья, латунный ободок, светлый циферблат без стрелок и цифр."""
    lay = layer()
    d = ImageDraw.Draw(lay)
    sw = r * 1.1
    d.rounded_rectangle((S(cx - sw / 2), S(cy - strap_h / 2), S(cx + sw / 2), S(cy + strap_h / 2)), radius=S(10),
                        fill=(58, 34, 20, 255))
    for k in (-0.36, 0.36):
        d.line((S(cx - sw / 2 + 4), S(cy + k * strap_h), S(cx + sw / 2 - 4), S(cy + k * strap_h)), fill=(40, 22, 12, 255),
               width=S(3))
    d.rectangle((S(cx - 5), S(cy - r - 12), S(cx + 5), S(cy - r + 2)), fill=(176, 138, 60, 255))
    d.ellipse((S(cx - r), S(cy - r), S(cx + r), S(cy + r)), fill=(206, 166, 74, 255), outline=(120, 88, 34, 255), width=S(2))
    rf = r * 0.76
    d.ellipse((S(cx - rf), S(cy - rf), S(cx + rf), S(cy + rf)), fill=(242, 236, 214, 255))
    d.arc((S(cx - rf + 3), S(cy - rf + 3), S(cx + rf - 3), S(cy + rf - 3)), 200, 260, fill=(255, 255, 255, 255), width=S(4))
    lay = shadow(lay, S(4), S(6), S(5), 0.5)
    base.alpha_composite(flat(lay, 0.6))


def saucer_spoon(base, cx, cy, rx, ry, side):
    lay = layer()
    d = ImageDraw.Draw(lay)
    bx = cx + side * rx * 0.50
    spoon(d, bx, cy - ry * 0.05, cx + side * rx * 1.18, cy + ry * 0.55, rx * 0.34, bh_k=0.5)
    lay = shadow(lay, S(3), S(5), S(4), 0.45)
    base.alpha_composite(flat(lay, 0.5))


def tea_surface(base, cx, cy, rx, kind):
    """Чай в чашке гостя: верх чашки чуть сверху — янтарный с ломтиком лимона или молочный бежевый."""
    ry = rx * 0.30
    lay = layer()
    d = ImageDraw.Draw(lay)
    d.ellipse((S(cx - rx), S(cy - ry), S(cx + rx), S(cy + ry)), fill=(248, 246, 242, 255), outline=(170, 160, 150, 255),
              width=S(2))
    rt, rty = rx * 0.88, ry * 0.80
    if kind == "milk":
        d.ellipse((S(cx - rt), S(cy - rty + 2), S(cx + rt), S(cy + rty + 2)), fill=(206, 172, 128, 255))
        d.ellipse((S(cx - rt * 0.6), S(cy - rty * 0.5), S(cx + rt * 0.3), S(cy + rty * 0.3)), fill=(220, 190, 148, 255))
    else:
        d.ellipse((S(cx - rt), S(cy - rty + 2), S(cx + rt), S(cy + rty + 2)), fill=(150, 72, 20, 255))
        d.ellipse((S(cx - rt * 0.7), S(cy - rty * 0.5), S(cx + rt * 0.5), S(cy + rty * 0.4)), fill=(184, 102, 36, 255))
        lemon(d, cx + rx * 0.12, cy + 2, rx * 0.40, squash=0.34 / 0.40 * 0.75)
    base.alpha_composite(flat(lay, 0.5))


_FL = {}


def flower_cut(kind):
    """Вырезка цветка с чёрного фона (одна картинка → один и тот же красный у гвоздики и розы)."""
    if kind in _FL:
        return _FL[kind]
    im = Image.open(G / SRC["flowers"]).convert("RGB")
    box = (80, 260, 512, 700) if kind == "carn" else (512, 260, 944, 700)
    c = im.crop(box)
    a = np.asarray(c, np.float32)
    m = np.clip((a[..., 0] - 45) / 40, 0, 1)
    mi = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))
    rgba = c.convert("RGBA")
    rgba.putalpha(mi)
    rgba = rgba.crop(rgba.getbbox())
    _FL[kind] = rgba
    return rgba


def put_flower(base, cx, cy, r, kind):
    f = flower_cut(kind)
    s = 2 * r / max(f.size)
    f = f.resize((max(1, int(f.width * s)), max(1, int(f.height * s))), Image.LANCZOS)
    lay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    lay.alpha_composite(f, (int(cx - f.width / 2), int(cy - f.height / 2)))
    base.alpha_composite(shadow(lay, 3, 5, 4, 0.5))


def clock_noon(base, cx, cy, r):
    d = ImageDraw.Draw(base)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(232, 224, 204, 255), outline=(90, 70, 40, 255), width=2)
    for k in range(12):
        a = 2 * math.pi * k / 12
        d.line((cx + (r - 3) * math.sin(a), cy - (r - 3) * math.cos(a), cx + (r - 8) * math.sin(a), cy - (r - 8) * math.cos(a)),
               fill=(40, 30, 20, 255), width=3 if k % 3 == 0 else 1)
    d.line((cx, cy, cx, cy - r * 0.5), fill=(25, 20, 15, 255), width=5)
    d.line((cx, cy, cx, cy - r * 0.8), fill=(25, 20, 15, 255), width=3)
    d.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=(25, 20, 15, 255))


def clone(base, dst_box, dx, dy, feather=24):
    x0, y0, x1, y1 = dst_box
    reg = base.crop((x0 + dx, y0 + dy, x1 + dx, y1 + dy))
    m = Image.new("L", reg.size, 0)
    ImageDraw.Draw(m).rectangle((feather, feather, reg.size[0] - feather, reg.size[1] - feather), fill=255)
    base.paste(reg, (x0, y0), m.filter(ImageFilter.GaussianBlur(feather / 2)))


def remove_sheet(base, box, dx, dy):
    """Белый чехол на полу (ряд): светлые малонасыщенные пиксели в рамке → ковёр со сдвигом."""
    a = np.asarray(base.convert("RGB"), np.float32)
    x0, y0, x1, y1 = box
    sub = a[y0:y1, x0:x1]
    mx, mn = sub.max(-1), sub.min(-1)
    m = ((mx > 95) & (mx - mn < 45)).astype(np.uint8) * 255
    mi = Image.fromarray(m).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(5))
    reg = base.crop((x0 + dx, y0 + dy, x1 + dx, y1 + dy))
    base.paste(reg, (x0, y0), mi)


def mirror_patch(base, box, feather=14):
    x0, y0, x1, y1 = box
    reg = ImageOps.mirror(base.crop(box))
    m = Image.new("L", reg.size, 0)
    ImageDraw.Draw(m).ellipse((feather, feather, reg.size[0] - feather, reg.size[1] - feather), fill=255)
    base.paste(reg, (x0, y0), m.filter(ImageFilter.GaussianBlur(feather / 2)))


# ----------------------------------------------------------------------------- сборка картинок
def main():
    out = {}
    im = hi(SRC["t12"]).convert("RGBA")
    cup_top(im, *CUP1)
    out["P_t12"] = im

    im = hi(SRC["t3"]).convert("RGBA")
    clone(im, (0, 1330, HW, 1960), 0, -600)          # фигура в пальто и кресло на дальнем плане → ковёр
    clone(im, (0, 1900, HW, 2752), 0, -1150)
    petal(im, *PETAL)
    out["P_t3"] = im

    im = hi(SRC["t45"]).convert("RGBA")
    hairs(im, SEAT_HAIR, (244, 242, 236), 95, 7, wid=3.4, lmin=30, lmax=62)
    grease(im, *GREASE)
    out["P_t45"] = im

    im = hi(SRC["line"]).convert("RGBA")
    remove_sheet(im, (760, 1960, HW, 2420), -720, 120)
    for box, (dx, dy) in LINE_CUPS:
        clone(im, box, dx, dy, feather=10)
    for k, (x, y, r, kind) in LINE_FLOWERS.items():
        put_flower(im, x, y, r, kind)
    clock_noon(im, *CLOCK)
    out["P_line"] = im

    for k, g in GUEST.items():
        f, mir = SRC[k]
        im = hi(f, mir).convert("RGBA")
        x0, y0, x1, y1 = g["hair"][0]
        hairs(im, (x0, y0, x1, y1), g["hair"][1], g["hair"][2], ord(k), wid=3.0, lmin=28, lmax=58)
        if k == "D":   # «шерсть повсюду»: ещё на рукавах и на груди
            hairs(im, (330, 1700, 520, 2000), g["hair"][1], 18, 91, wid=3.0, lmin=24, lmax=50)
            hairs(im, (930, 1450, 1150, 1800), g["hair"][1], 18, 92, wid=3.0, lmin=24, lmax=50)
        saucer_spoon(im, *g["saucer"], g["spoon"])
        tea_surface(im, *g["cup"], g["tea"])
        watch(im, *g["watch"])
        put_flower(im, *g["flower"], g["kind"])
        out[f"P_{k}"] = im

    for k, im in out.items():
        im.convert("RGB").save(G / f"{k}.png")
        print(G / f"{k}.png")


if __name__ == "__main__":
    main()
