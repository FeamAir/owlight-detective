#!/usr/bin/env python3
"""«Tea for the Thief» — подача v03c (круглый стол «Хук» 20.12): картинки для двух роликов на одном наборе.

  ROOM — комната сразу после кражи (s2room из hook-samples), вдвое крупнее (3072×5504), 5 следов слоями, без пометок:
         чашка на подносе (ручка и ложечка слева, янтарный чай с лимоном), молочник полный, лепесток с зубчатым краем на ковре,
         белые волоски на зелёном бархате подлокотника, жирное пятно на кружеве спинки.
  LACE / LACE_G — кружево спинки кресла крупно (чистое / с пятном) — для пролога V1.
  PETAL — спрайт падающего лепестка (зубчатый край, крупно) — для пролога V1.
  BOARD — четверо гостей A–D на одной доске 2×2 (готовые P_A…P_D из v03b, все улики уже слоями; ничего не отражается).

Ничего не зеркалим. Буквы A–D — просто буквы, без кружков.
  python3 team/video/v03c_plates.py
"""
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import v03b_plates as P  # noqa: E402

M = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v03c-hooks")
G = M / "gen"
HS = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/hook-samples/gen")
VB = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v03b-tea/gen")
PL = M / "plates"
F_B = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"

# доска гостей: клетка = плашка гостя 1536 шир., по высоте y 420–2560; k — масштаб «доска → экран» на общем плане
CELL_Y0, CELL_Y1 = 420, 2560
CW, CH = 1536, CELL_Y1 - CELL_Y0
GUT = 34
K = 1536 / 446                       # на общем плане клетка 446 px шириной
BW, BH = int(1080 * K), int(1920 * K)
GX0, GY0 = int(62 * K), int(300 * K)  # левый верхний угол сетки на доске (экран: x 62, y 300)
CELLS = {"A": (GX0, GY0), "B": (GX0 + CW + GUT, GY0), "C": (GX0, GY0 + CH + GUT), "D": (GX0 + CW + GUT, GY0 + CH + GUT)}


# ----------------------------------------------------------------------------- лепесток (зубцы читаются на телефоне)
def petal_sprite(L=420, seed=3, color=(196, 18, 34)):
    """Лепесток гвоздики: узкое основание, широкий веер; по верхнему краю 11 крупных острых зубцов «ножницы-зигзаг».
    Рисуется ×4 и уменьшается. Возвращает RGBA ~L×L."""
    s = 4
    Wd = L * 0.86
    n = 600
    lay = Image.new("RGBA", (int(L * 1.2 * s), int(L * 1.2 * s)), (0, 0, 0, 0))
    cx, cy = lay.width / 2, lay.height * 0.92
    rng = np.random.default_rng(seed)
    pts = []
    # левый бок от основания вверх
    for j in range(14):
        u = j / 13
        w = L * 0.05 + (Wd / 2 - L * 0.05) * math.sin(min(1.0, u * 1.1) * math.pi / 2) ** 1.4
        pts.append((cx - w * s, cy - L * 0.70 * u * s))
    # верхний край: дуга с зубцами
    teeth = 11
    for k in range(teeth * 2 + 1):
        u = k / (teeth * 2)
        a = math.pi * (1 - u)
        r_out = 1.0 if k % 2 == 0 else 0.80 + rng.uniform(-0.02, 0.02)
        x = (Wd / 2) * math.cos(a) * (r_out if k % 2 else 1.0)
        y = -L * 0.70 - L * 0.28 * math.sin(a) * r_out - (L * 0.035 if k % 2 == 0 else 0)
        pts.append((cx + x * s, cy + y * s))
    for j in range(13, -1, -1):
        u = j / 13
        w = L * 0.05 + (Wd / 2 - L * 0.05) * math.sin(min(1.0, u * 1.1) * math.pi / 2) ** 1.4
        pts.append((cx + w * s, cy - L * 0.70 * u * s))
    d = ImageDraw.Draw(lay)
    d.polygon(pts, fill=color + (255,))
    m = Image.new("L", lay.size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    # объём: светлое основание, тёмные складки к краю, светлый блик
    sh = Image.new("RGBA", lay.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    for k in range(14, 0, -1):
        f = k / 14
        r = L * 0.22 * f * s
        sd.ellipse((cx - r, cy - r * 1.2, cx + r, cy + r * 0.4), fill=(240, 170, 160, int(210 * (1 - f) + 10)))
    for q in range(7):
        a = math.pi * (0.15 + 0.7 * q / 6)
        x1, y1 = cx + math.cos(a) * Wd * 0.42 * s, cy - (L * 0.70 + L * 0.2 * math.sin(a)) * s
        sd.line((cx, cy - L * 0.1 * s, x1, y1), fill=(120, 6, 18, 70), width=int(L * 0.03 * s))
    sd.ellipse((cx - L * 0.30 * s, cy - L * 0.80 * s, cx - L * 0.02 * s, cy - L * 0.55 * s), fill=(255, 120, 120, 60))
    sh = sh.filter(ImageFilter.GaussianBlur(L * 0.03 * s))
    lay.alpha_composite(Image.composite(sh, Image.new("RGBA", lay.size, (0, 0, 0, 0)), m))
    d = ImageDraw.Draw(lay)
    d.line(pts + [pts[0]], fill=(110, 4, 16, 255), width=int(max(2, L * 0.012) * s))
    lay = lay.resize((lay.width // s, lay.height // s), Image.LANCZOS)
    return lay.crop(lay.getbbox())


def place(base, spr, cx, cy, rot=0, scale=1.0, squash=1.0, shadow=0.55, blur=0.0):
    sp = spr.resize((max(1, int(spr.width * scale)), max(1, int(spr.height * scale * squash))), Image.LANCZOS)
    sp = sp.rotate(rot, resample=Image.BICUBIC, expand=True)
    if blur:
        sp = sp.filter(ImageFilter.GaussianBlur(blur))
    if shadow:
        a = sp.split()[3].point(lambda v: int(v * shadow))
        s = Image.new("RGBA", sp.size, (8, 4, 2, 0))
        s.putalpha(a)
        s = s.filter(ImageFilter.GaussianBlur(max(2, sp.width * 0.03)))
        base.alpha_composite(s, (int(cx - sp.width / 2 + sp.width * 0.04), int(cy - sp.height / 2 + sp.height * 0.06)))
    base.alpha_composite(sp, (int(cx - sp.width / 2), int(cy - sp.height / 2)))


# ----------------------------------------------------------------------------- мелкие слои на 2× картинке комнаты
def hairs2(base, box, n, seed, wid=2.2, lmin=16, lmax=30, color=(244, 242, 236)):
    rng = np.random.default_rng(seed)
    lay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    x0, y0, x1, y1 = box
    for _ in range(n):
        x, y = rng.uniform(x0, x1), rng.uniform(y0, y1)
        a = rng.uniform(-0.6, 0.6) + (0 if rng.random() < 0.6 else math.pi / 2)
        ln = rng.uniform(lmin, lmax)
        bend = rng.uniform(-0.8, 0.8)
        pts = []
        for j in range(6):
            u = j / 5 - 0.5
            aa = a + bend * u
            pts.append((x + ln * u * math.cos(aa), y + ln * u * math.sin(aa)))
        c = tuple(int(np.clip(v + rng.normal(0, 6), 0, 255)) for v in color)
        d.line(pts, fill=c + (int(rng.uniform(200, 255)),), width=max(1, int(round(wid * rng.uniform(0.7, 1.0)))), joint="curve")
    base.alpha_composite(lay.filter(ImageFilter.GaussianBlur(0.5)))


def tray_cup(base, s=2):
    """Чашка генератора на подносе (центр верха ~ (1321,1587) в 1536-координатах): янтарный чай с лимоном,
    ясная ручка-петля слева, ложечка на блюдце слева; молочник — белое молоко до края."""
    sx = lambda v: v * s  # noqa: E731
    lay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cx, cy, rx, ry = 1321.5, 1587.5, 28.5, 9.0
    # ручка — петля слева от стенки чашки
    hx, hy = 1290.0, 1597.0
    d.ellipse((sx(hx - 9.5), sx(hy - 7.5), sx(hx + 4.5), sx(hy + 7.5)), outline=(246, 242, 234, 255), width=int(sx(3.2)))
    d.arc((sx(hx - 9.5), sx(hy - 7.5), sx(hx + 4.5), sx(hy + 7.5)), 90, 250, fill=(150, 138, 126, 255), width=int(sx(1.0)))
    # чай
    d.ellipse((sx(cx - rx), sx(cy - ry), sx(cx + rx), sx(cy + ry)), fill=(146, 70, 20, 255))
    d.ellipse((sx(cx - rx * 0.7), sx(cy - ry * 0.55), sx(cx + rx * 0.45), sx(cy + ry * 0.35)), fill=(182, 100, 36, 255))
    # ломтик лимона
    lx, ly, lr = cx + 3, cy + 0.5, 11.5
    d.ellipse((sx(lx - lr), sx(ly - lr * 0.34), sx(lx + lr), sx(ly + lr * 0.34)), fill=(238, 200, 40, 255))
    d.ellipse((sx(lx - lr * 0.84), sx(ly - lr * 0.27), sx(lx + lr * 0.84), sx(ly + lr * 0.27)), fill=(250, 238, 170, 255))
    for k in range(8):
        a = 2 * math.pi * k / 8
        d.line((sx(lx), sx(ly), sx(lx + lr * 0.72 * math.cos(a)), sx(ly + lr * 0.24 * math.sin(a))), fill=(240, 206, 80, 255),
               width=int(sx(0.8)))
    # ободок чашки поверх чая (тонкое кольцо)
    d.ellipse((sx(cx - rx - 1.5), sx(cy - ry - 1.2), sx(cx + rx + 1.5), sx(cy + ry + 1.2)), outline=(248, 244, 236, 255),
              width=int(sx(1.8)))
    # ложечка: чаша на блюдце слева от чашки, ручка уходит влево-вниз на поднос
    P.SS = 1
    P.spoon(d, sx(1281), sx(1615), sx(1243), sx(1626), sx(10), bh_k=0.5)
    P.SS = 2
    # молоко в молочнике — до края, белое
    d.ellipse((sx(1398), sx(1590), sx(1432), sx(1601)), fill=(240, 238, 230, 255))
    d.ellipse((sx(1404), sx(1592), sx(1420), sx(1597)), fill=(252, 251, 246, 255))
    sh = Image.new("RGBA", base.size, (6, 4, 2, 0))
    sh.putalpha(lay.split()[3].point(lambda v: int(v * 0.45)))
    base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(3)), (3, 4))
    base.alpha_composite(lay.filter(ImageFilter.GaussianBlur(0.7)))


def grease2(base, cx, cy, rx, ry, seed=4):
    """Тёмное жирное пятно (своё, для любой картинки)."""
    W_, H_ = base.size
    x0, y0, x1, y1 = int(cx - rx * 1.6), int(cy - ry * 1.6), int(cx + rx * 1.6), int(cy + ry * 1.6)
    reg = base.crop((x0, y0, x1, y1)).convert("RGB")
    a_ = np.asarray(reg, np.float32)
    h, w = a_.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    lcx, lcy = cx - x0, cy - y0
    ang = np.arctan2(yy - lcy, xx - lcx)
    wob = 1 + 0.08 * np.sin(3 * ang + 1.1) + 0.05 * np.sin(5 * ang + 0.3) + 0.04 * np.sin(8 * ang)
    r = np.sqrt(((xx - lcx) / rx) ** 2 + ((yy - lcy) / ry) ** 2) / wob
    al = np.clip((1.02 - r) / 0.16, 0, 1) * (0.78 + 0.22 * np.clip((r - 0.7) / 0.25, 0, 1))
    rng = np.random.default_rng(seed)
    noise = np.asarray(Image.fromarray((rng.random((max(2, h // 12), max(2, w // 12))) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC),
                       np.float32) / 255
    al = al * (0.80 + 0.20 * noise)
    tint = np.array([0.42, 0.31, 0.12], np.float32)
    a_ = a_ * (1 - al[..., None] * (1 - tint))
    sheen = np.clip(1 - np.sqrt(((xx - lcx + rx * 0.25) / (rx * 0.35)) ** 2 + ((yy - lcy + ry * 0.3) / (ry * 0.25)) ** 2), 0, 1)
    a_ += (sheen * al * 55)[..., None] * np.array([1.0, 0.9, 0.6], np.float32)
    out = base.copy()
    out.paste(Image.fromarray(np.clip(a_, 0, 255).astype(np.uint8)).convert("RGBA"), (x0, y0))
    return out


def grade(im, dark=1.0, lights=(), vign=0.5, seed=1, grain=2.5):
    a = np.asarray(im.convert("RGB"), np.float32)
    h, w = a.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    g = np.full((h, w), dark, np.float32)
    for (lx, ly, rad, k) in lights:
        g += k * np.exp(-(((xx - lx) ** 2 + (yy - ly) ** 2) / (2 * rad ** 2)))
    a *= np.clip(g, 0, 1.15)[..., None]
    a *= np.array([1.03, 1.0, 0.96], np.float32)
    r = np.sqrt(((xx - w / 2) / (w * 0.62)) ** 2 + ((yy - h * 0.48) / (h * 0.62)) ** 2)
    a *= (1 - vign * np.clip(r - 0.45, 0, 1) ** 1.4)[..., None]
    a += np.random.default_rng(seed).normal(0, grain, (h, w))[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


# ----------------------------------------------------------------------------- сборка
def room():
    s = 2
    src = Image.open(HS / "s2room_6989e9c6.png").convert("RGB")
    base = src.resize((src.width * s, src.height * s), Image.LANCZOS).convert("RGBA")
    tray_cup(base, s)
    pet = petal_sprite(L=150)
    place(base, pet, 640 * s, 1800 * s, rot=28, scale=1.0, squash=0.62, shadow=0.6)
    # белые волоски на верху правого подлокотника и на боку спинки (видно сзади)
    hairs2(base, (1086 * s, 1640 * s, 1180 * s, 1676 * s), 34, 8, wid=2.4, lmin=14, lmax=26)
    hairs2(base, (1004 * s, 1600 * s, 1050 * s, 1700 * s), 10, 9, wid=2.2, lmin=12, lmax=22)
    base = grease2(base, 818 * s, 1412 * s, 40 * s, 17 * s, seed=4)
    im = grade(base, dark=0.88, vign=0.45, seed=3, lights=[(1320 * s, 1600 * s, 260 * s, 0.10)])
    return im


def lace():
    src = Image.open(G / "lace2_772074a1.png").convert("RGB")
    base = src.resize((1080, int(1080 * src.height / src.width)), Image.LANCZOS)
    clean = base.copy()
    g = grease2(base.convert("RGBA"), 537, 770, 125, 62, seed=6).convert("RGB")
    return clean, g


def board():
    bg = Image.open(VB / "P_line.png").convert("RGB").resize((BW // 4, BH // 4), Image.LANCZOS)
    bg = bg.filter(ImageFilter.GaussianBlur(10))
    bg = Image.eval(bg, lambda v: int(v * 0.35)).resize((BW, BH), Image.BILINEAR)
    d = ImageDraw.Draw(bg)
    f = ImageFont.truetype(F_B, int(84 * K))
    for k, (x, y) in CELLS.items():
        cell = Image.open(VB / f"P_{k}.png").convert("RGB").crop((0, CELL_Y0, CW, CELL_Y1))
        d.rectangle((x - 10, y - 10, x + CW + 10, y + CH + 10), fill=(10, 9, 8))
        bg.paste(cell, (x, y))
    # буквы: просто буквы в левом верхнем углу клетки (на обоях), с тенью
    lay = Image.new("RGBA", bg.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    for k, (x, y) in CELLS.items():
        tx, ty = x + int(30 * K), y + int(14 * K)
        ld.text((tx, ty), k, font=f, fill=(246, 238, 220, 255), stroke_width=int(4 * K), stroke_fill=(0, 0, 0, 230))
    sh = lay.split()[3].filter(ImageFilter.GaussianBlur(int(6 * K)))
    shl = Image.new("RGBA", bg.size, (0, 0, 0, 0))
    shl.putalpha(sh.point(lambda v: int(v * 0.6)))
    out = bg.convert("RGBA")
    out.alpha_composite(shl)
    out.alpha_composite(lay)
    return out.convert("RGB")


def main():
    PL.mkdir(parents=True, exist_ok=True)
    room().save(PL / "room2x.png")
    c, g = lace()
    c.save(PL / "lace.png")
    g.save(PL / "lace_g.png")
    petal_sprite(L=260, seed=3).save(PL / "petal.png")
    board().save(PL / "board.png")
    print("ok", PL)


if __name__ == "__main__":
    main()
