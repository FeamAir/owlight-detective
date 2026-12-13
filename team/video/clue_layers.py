"""Точные слои улик и сцены роликов-головоломок (пилот 2, 13.12.2026).

Фоны — свои картинки, сгенерированные на fal.ai (`fal_gen.py`, кэш в <media>/gen). Ни одной картинки игры.
Всё, от чего зависит ответ (стаканы, лёд, уровни, буквы, предметы на столе, книги, рамка, план комнаты,
клавиатура, письмо, штемпель), рисуется здесь кодом — точно по сценарию.

Сцена строится на холсте SS×(1080×1920) (запас резкости под наезд камеры).
Координаты в функциях — в пикселях итогового кадра 1080×1920; умножение на SS — внутри.
Каждая сцена возвращает dict: bg (RGB), fg (RGBA или None), anim (fn(t, bg_crop_box) -> None, по желанию).
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

W, H = 1080, 1920
SS = 1.5
CW, CH = int(W * SS), int(H * SS)

MUSTARD = (0xB0, 0x85, 0x2E)
GREEN = (0x2E, 0x46, 0x36)
RUST = (0x6E, 0x2F, 0x1E)
IVORY = (0xEC, 0xE4, 0xD3)
INK = (24, 30, 48)
F_SERIF_B = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"
F_SERIF_I = "/usr/share/fonts/truetype/crosextra/Caladea-Italic.ttf"
F_SERIF_BI = "/usr/share/fonts/truetype/crosextra/Caladea-BoldItalic.ttf"
F_MONO_B = "/usr/share/fonts/truetype/liberation/LiberationMono-Bold.ttf"
F_SANS_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
F_SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def S(v):
    return v * SS


def font(path, px):
    return ImageFont.truetype(path, int(round(px * SS)))


def cover_fit(img, w, h, dy=0.0):
    """Вписать картинку «с обрезкой» в w×h; dy — сдвиг вверх (доля h), низ продлевается растяжкой нижней полосы."""
    img = img.convert("RGB")
    s = max(w / img.width, h / img.height)
    im = img.resize((int(img.width * s + 0.5), int(img.height * s + 0.5)), Image.LANCZOS)
    x0 = (im.width - w) // 2
    out = Image.new("RGB", (w, h))
    off = int(dy * h)
    out.paste(im.crop((x0, off, x0 + w, min(im.height, off + h))), (0, 0))
    got = im.height - off
    if got < h:
        strip = im.crop((x0, im.height - 8, x0 + w, im.height)).resize((w, h - got), Image.BILINEAR)
        out.paste(strip, (0, got))
    return out


def owl_cutout(path):
    """Латунная сова с белого фона: заливка фона от краёв, мягкий край."""
    im = Image.open(path).convert("RGB")
    a = np.asarray(im, np.int16)
    mn, mx = a.min(2), a.max(2)
    bgish = ((mn > 196) & (mx - mn < 30)).astype(np.uint8) * 255
    m = Image.fromarray(bgish).copy()
    for xy in [(0, 0), (m.width - 1, 0), (0, m.height - 1), (m.width - 1, m.height - 1)]:
        ImageDraw.floodfill(m, xy, 128)
    mask = (np.asarray(m) != 128).astype(np.uint8) * 255
    alpha = Image.fromarray(mask).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    im = im.convert("RGBA")
    im.putalpha(alpha)
    return im.crop(alpha.getbbox())


# ----------------------------------------------------------------------------- общие элементы
def pill(d, x, y, text, fnt, fill, color, pad=(20, 8), outline=None):
    tw = d.textlength(text, font=fnt)
    asc, desc = fnt.getmetrics()
    hgt = asc + desc
    box = (x, y, x + tw + 2 * S(pad[0]), y + hgt + 2 * S(pad[1]))
    d.rounded_rectangle(box, radius=hgt / 2 + S(pad[1]), fill=fill, outline=outline, width=int(S(2)))
    d.text((x + S(pad[0]), y + S(pad[1])), text, font=fnt, fill=color)
    return box


def letter_badge(d, cx, cy, letter, r=44):
    r = S(r)
    d.ellipse((cx - r - S(4), cy - r - S(4), cx + r + S(4), cy + r + S(4)), fill=(0, 0, 0, 120))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=IVORY + (255,), outline=GREEN + (255,), width=int(S(5)))
    d.text((cx, cy + S(2)), letter, font=font(F_SERIF_B, 62), fill=GREEN + (255,), anchor="mm")


# ----------------------------------------------------------------------------- 1. ЛЁД В ЛИМОНАДЕ
LEMON = (238, 196, 62)
LEMON_PALE = (247, 238, 196)  # B: заметно бледнее — разбавлен растаявшим льдом


def _cube(d, cx, cy, s, ang, inside):
    """Кубик льда с острыми углами: передняя грань + верхняя грань (видно, что это куб), яркие рёбра."""
    s2 = s / 2
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))

    def rot(px, py):
        return (cx + px * ca - py * sa, cy + px * sa + py * ca)

    front = [rot(-s2, -s2 * 0.7), rot(s2, -s2 * 0.7), rot(s2, s2), rot(-s2, s2)]
    top = [rot(-s2, -s2 * 0.7), rot(-s2 + s * 0.22, -s2 * 0.7 - s * 0.3), rot(s2 + s * 0.22, -s2 * 0.7 - s * 0.3),
           rot(s2, -s2 * 0.7)]
    side = [rot(s2, -s2 * 0.7), rot(s2 + s * 0.22, -s2 * 0.7 - s * 0.3), rot(s2 + s * 0.22, s2 - s * 0.3), rot(s2, s2)]
    body = (248, 244, 222, 215) if inside else (236, 246, 250, 225)
    d.polygon(front, fill=body)
    d.polygon(top, fill=(255, 255, 250, 240))
    d.polygon(side, fill=(214, 220, 214, 220) if not inside else (226, 214, 160, 220))
    edge = (120, 104, 60, 255)
    w = max(2, int(s * 0.05))
    for poly in (front, top, side):
        d.line(poly + [poly[0]], fill=edge, width=w, joint="curve")
    # блик-грань
    d.line([rot(-s2 + s * 0.12, -s2 * 0.5), rot(-s2 + s * 0.12, s2 - s * 0.12)], fill=(255, 255, 255, 235),
           width=max(2, int(s * 0.07)))


def _pebble(lay, cx, cy, s, ang, ly, col):
    """Подтаявший кубик (≈ 60 % кубика A): скруглённые углы, прозрачный, с гранями и бликом;
    плавает, нижняя часть под поверхностью лимонада (тонирована)."""
    pad = int(s)
    tile = Image.new("RGBA", (int(s * 3), int(s * 3)), (0, 0, 0, 0))
    d = ImageDraw.Draw(tile)
    c0 = s * 1.5
    w, h = s, s * 0.86
    d.rounded_rectangle((c0 - w / 2, c0 - h / 2, c0 + w / 2, c0 + h / 2), radius=s * 0.3,
                        fill=(236, 246, 250, 165), outline=(110, 96, 56, 255), width=max(2, int(s * 0.07)))
    d.arc((c0 - w / 2 + s * 0.12, c0 - h / 2 + s * 0.06, c0 + w / 2 - s * 0.12, c0 - h / 2 + s * 0.5), 200, 340,
          fill=(255, 255, 255, 235), width=max(2, int(s * 0.07)))
    d.line((c0 - w / 2 + s * 0.16, c0 - h / 2 + s * 0.22, c0 - w / 2 + s * 0.16, c0 + h / 2 - s * 0.2),
           fill=(255, 255, 255, 240), width=max(2, int(s * 0.09)))
    d.ellipse((c0 + s * 0.08, c0 - s * 0.12, c0 + s * 0.26, c0 + s * 0.04), fill=(255, 255, 255, 220))
    tile = tile.rotate(ang, resample=Image.BICUBIC)
    x0, y0 = int(cx - c0), int(cy - c0)
    # погружённая часть: тон лимонада поверх льда
    a = np.asarray(tile).copy()
    rows = np.arange(a.shape[0])[:, None] + y0
    under = (rows > ly) & (a[..., 3] > 0)
    a[..., 0] = np.where(under, (a[..., 0] * 0.55 + col[0] * 0.45), a[..., 0])
    a[..., 1] = np.where(under, (a[..., 1] * 0.55 + col[1] * 0.45), a[..., 1])
    a[..., 2] = np.where(under, (a[..., 2] * 0.55 + col[2] * 0.45), a[..., 2])
    lay.alpha_composite(Image.fromarray(a.astype(np.uint8)), (x0, y0))


def draw_glass(lay, cx, bottom, w, h, level, ice, pale=False):
    """Высокий стакан (координаты кадра). level — доля высоты внутренней части; ice: 'cubes4' / 'pebbles4' / None."""
    cx, bottom, w, h = S(cx), S(bottom), S(w), S(h)
    d = ImageDraw.Draw(lay, "RGBA")
    top = bottom - h
    wt, wb = w, w * 0.84
    base = h * 0.07
    # тень на столе
    sh = Image.new("RGBA", lay.size, (0, 0, 0, 0))
    ds = ImageDraw.Draw(sh)
    ds.ellipse((cx - wb * 0.75, bottom - S(16), cx + wb * 0.95, bottom + S(18)), fill=(40, 30, 10, 120))
    lay.alpha_composite(sh.filter(ImageFilter.GaussianBlur(S(9))))
    d = ImageDraw.Draw(lay, "RGBA")

    def xw(y):  # полуширина внутренней части на высоте y
        u = (bottom - y) / h
        return (wb + (wt - wb) * u) / 2 - S(9)

    inner_bot = bottom - base
    inner_h = inner_bot - (top + S(6))
    # стекло: лёгкая дымка
    d.polygon([(cx - wt / 2, top), (cx + wt / 2, top), (cx + wb / 2, bottom), (cx - wb / 2, bottom)],
              fill=(235, 240, 238, 46))
    # лимонад
    ly = inner_bot - inner_h * level
    col = LEMON_PALE if pale else LEMON
    steps = 24
    for i in range(steps):
        y0 = ly + (inner_bot - ly) * i / steps
        y1 = ly + (inner_bot - ly) * (i + 1) / steps
        k = 0.92 + 0.12 * i / steps
        c = tuple(int(min(255, v * k)) for v in col)
        d.polygon([(cx - xw(y0), y0), (cx + xw(y0), y0), (cx + xw(y1), y1), (cx - xw(y1), y1)], fill=c + (225,))
    # поверхность (мениск)
    sw = xw(ly)
    d.ellipse((cx - sw, ly - S(9), cx + sw, ly + S(9)), fill=tuple(min(255, v + 14) for v in col) + (240,),
              outline=(170, 130, 30, 200), width=int(S(2)))
    # лёд
    iw = 2 * xw(inner_bot)
    if ice == "cubes4":
        s = w / 3.0  # кубик ≈ 1/3 ширины стакана
        yb = inner_bot - s * 0.55
        cubes = [(-0.27, yb, -6, True), (0.27, yb + S(2), 8, True),
                 (-0.12, yb - s * 0.86, 14, False), (0.2, yb - s * 0.9, -10, False)]
        for fx_, cy, ang, _ in cubes:
            inside = cy - s * 0.2 > ly
            _cube(d, cx + fx_ * iw, cy, s * 0.92, ang, inside)
    elif ice == "pebbles4":
        ps = w / 3.0 * 0.92 * 0.6  # ≈ 60 % ребра кубика A (замечание директора 13.12)
        sw_ = 2 * xw(ly)
        for k, (fx_, dy, ang) in enumerate([(-0.36, 0.05, 12), (-0.12, -0.08, -8), (0.12, 0.06, 20), (0.36, -0.04, -14)]):
            _pebble(lay, cx + fx_ * sw_, ly + ps * (0.08 + dy), ps, ang, ly, col)
        d = ImageDraw.Draw(lay, "RGBA")
    # стенки и блики
    lw = int(S(4))
    d.line([(cx - wt / 2, top), (cx - wb / 2, bottom)], fill=(255, 255, 255, 170), width=lw)
    d.line([(cx + wt / 2, top), (cx + wb / 2, bottom)], fill=(255, 255, 255, 150), width=lw)
    d.line([(cx - wt / 2 + S(16), top + S(30)), (cx - wb / 2 + S(16), bottom - S(40))], fill=(255, 255, 255, 110),
           width=int(S(7)))
    d.ellipse((cx - wt / 2, top - S(11), cx + wt / 2, top + S(11)), outline=(255, 255, 255, 200), width=lw)
    d.ellipse((cx - wb / 2, bottom - base, cx + wb / 2, bottom + S(6)), fill=(230, 236, 232, 90),
              outline=(255, 255, 255, 170), width=lw)


def scene_lemonade(gen, cfg):
    src = Image.open(gen["people"]).convert("RGB")
    # убрать мелкий предмет у левого края стола (салфетка/вилка): заплатка соседней текстурой стола
    patch = src.crop((60, 1420, 120, 1560)).resize((60, 140))
    src.paste(patch, (0, 1420))
    # лицо A краснее (по сценарию «раскраснелся»)
    a = np.asarray(src, np.float32)
    yy, xx = np.mgrid[0:src.height, 0:src.width].astype(np.float32)
    m = np.exp(-(((xx - 235) / 70) ** 2 + ((yy - 1015) / 85) ** 2))
    a[..., 0] *= 1 + 0.16 * m
    a[..., 1] *= 1 - 0.10 * m
    a[..., 2] *= 1 - 0.12 * m
    src = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    bg = cover_fit(src, CW, CH, dy=cfg.get("shift", 110) / 1920)
    bg = bg.filter(ImageFilter.GaussianBlur(S(1.4)))  # люди «чуть размыты» за стаканами
    fg = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    G = cfg["glasses"]
    for g in G:
        draw_glass(fg, g["x"], g["bottom"], g["w"], g["h"], g["level"], g.get("ice"), g.get("pale", False))
    d = ImageDraw.Draw(fg, "RGBA")
    for b in cfg["badges"]:
        letter_badge(d, S(b["x"]), S(b["y"]), b["l"])
    awning = cfg.get("awning_y", 330)

    def anim(t, img):
        """Край тента колышется (период 3 с — петля не рвётся)."""
        y1 = int(S(awning))
        band = img.crop((0, 0, CW, y1))
        arr = np.asarray(band).copy()
        for row in range(0, y1, 2):
            sh = int(round(S(2.2) * math.sin(2 * math.pi * (t / 3.0) + row / S(60)) * (row / y1)))
            if sh:
                arr[row:row + 2] = np.roll(arr[row:row + 2], sh, axis=1)
        img.paste(Image.fromarray(arr), (0, 0))

    return {"bg": bg, "fg": fg, "anim": anim}


# ----------------------------------------------------------------------------- 2. НАБРОСОК СВИДЕТЕЛЯ
def _pencil(img):
    """Фото → «цветные карандаши на бумаге»: контур через осветление, бумага, немного цвета."""
    g = ImageOps.grayscale(img)
    inv = ImageOps.invert(g).filter(ImageFilter.GaussianBlur(S(5)))
    ga = np.asarray(g, np.float32)
    ia = np.asarray(inv, np.float32)
    dodge = np.clip(ga * 255 / (256 - ia), 0, 255)
    dodge = 255 - (255 - dodge) * 1.6
    rng = np.random.default_rng(5)
    paper = 238 + rng.normal(0, 5, (img.height // 3, img.width // 3))
    paper = np.asarray(Image.fromarray(paper.clip(0, 255).astype(np.uint8)).resize(img.size, Image.BILINEAR), np.float32)
    lines = np.clip(dodge, 0, 255) / 255
    col = np.asarray(img.convert("RGB"), np.float32)
    grey = col.mean(2, keepdims=True)
    tint = grey + (col - grey) * 0.55
    out = paper[..., None] * lines[..., None] * 0.80 + tint * 0.20 * lines[..., None] + 18
    out = out * np.array([1.0, 0.985, 0.95])
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


def _hatch_fill(lay, poly, color, spacing=5, ang=60, alpha=200):
    """Заливка штриховкой (карандаш) внутри многоугольника."""
    m = Image.new("L", lay.size, 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    bb = m.getbbox()
    if not bb:
        return
    h = Image.new("RGBA", lay.size, (0, 0, 0, 0))
    dh = ImageDraw.Draw(h)
    x0, y0, x1, y1 = bb
    sp = S(spacing)
    k = math.tan(math.radians(ang))
    span = (y1 - y0) / k if k else 0
    x = x0 - span
    i = 0
    while x < x1:
        jit = (i * 37 % 7 - 3) * 0.3
        dh.line((x + jit, y1, x + span + jit, y0), fill=color + (alpha,), width=max(1, int(S(1.6))))
        x += sp
        i += 1
    h.putalpha(ImageChops.multiply(h.split()[-1], m))
    lay.alpha_composite(h)


def _sketch_line(d, pts, closed=True, w=2.2, col=(60, 58, 64)):
    pts = list(pts) + ([pts[0]] if closed else [])
    d.line(pts, fill=col + (235,), width=max(1, int(S(w))), joint="curve")


def desk_objects(lay, P, style, cfg):
    """Предметы на столе и книги на полке. P(x,y) — перевод координат исходной картинки в холст.
    style: 'photo' или 'sketch'. Различия наброска — в cfg['sketch']."""
    d = ImageDraw.Draw(lay, "RGBA")
    sk = style == "sketch"
    diff = cfg["sketch"] if sk else {}
    sc = cfg["_scale"]  # px холста на px исходника

    def R(v):
        return v * sc

    # --- книги на полке (5 на фото, 4 на наброске)
    nb = diff.get("books", 5)
    bx, by = cfg["shelf"]["x"], cfg["shelf"]["y"]
    cols = [(120, 36, 30), (40, 70, 52), (150, 110, 40), (52, 60, 92), (110, 60, 30)]
    x = bx
    for i in range(nb):
        bw, bh = 19, 66 - (i % 3) * 6
        x0, y0 = P(x, by - bh)
        x1, y1 = P(x + bw, by)
        if sk:
            _hatch_fill(lay, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], cols[i], spacing=3.5, alpha=170)
            _sketch_line(d, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)])
        else:
            d.rectangle((x0, y0, x1, y1), fill=cols[i] + (255,), outline=(30, 20, 12, 255), width=int(S(1.5)))
            d.line((x0 + R(4), y0 + R(10), x1 - R(4), y0 + R(10)), fill=(200, 170, 90, 220), width=int(S(2)))
            d.line((x0 + R(4), y1 - R(12), x1 - R(4), y1 - R(12)), fill=(200, 170, 90, 220), width=int(S(2)))
        x += bw + 3
    # --- ваза с двумя тюльпанами (красная на фото, синяя на наброске)
    vx, vy = cfg["vase"]
    vcol = (40, 80, 200) if diff.get("vase") == "blue" else (196, 34, 30)
    body = [P(vx - 15, vy - 52), P(vx + 15, vy - 52), P(vx + 22, vy - 24), P(vx + 16, vy), P(vx - 16, vy),
            P(vx - 22, vy - 24)]
    for k, (dx, tip) in enumerate([(-8, vy - 100), (9, vy - 92)]):  # стебли и бутоны
        s0, s1 = P(vx + dx * 0.4, vy - 50), P(vx + dx, tip + 8)
        d.line((s0, s1), fill=(50, 110, 40, 255) if not sk else (60, 110, 60, 220), width=int(S(3)))
        tx, ty = P(vx + dx, tip)
        r = R(9)
        tul = [(tx - r, ty - r * 0.4), (tx - r * 0.4, ty - r * 1.3), (tx, ty - r * 0.6), (tx + r * 0.4, ty - r * 1.3),
               (tx + r, ty - r * 0.4), (tx + r * 0.8, ty + r), (tx - r * 0.8, ty + r)]
        if sk:
            _hatch_fill(lay, tul, (200, 60, 90), spacing=2.5, alpha=200)
            _sketch_line(d, tul)
        else:
            d.polygon(tul, fill=(220, 70, 110, 255), outline=(120, 20, 50, 255))
    if sk:
        _hatch_fill(lay, body, vcol, spacing=2.6, alpha=230)
        _sketch_line(d, body, w=2.6)
    else:
        d.polygon(body, fill=vcol + (255,), outline=(70, 10, 10, 255))
        hl = [P(vx - 10, vy - 46), P(vx - 6, vy - 46), P(vx - 10, vy - 10), P(vx - 14, vy - 12)]
        d.polygon(hl, fill=(255, 190, 170, 170))
    # --- настольная лампа с белым стеклянным абажуром (на наброске — нет)
    if not diff.get("no_lamp"):
        lx, lyb = cfg["lamp"]
        d.ellipse((*P(lx - 20, lyb - 8), *P(lx + 20, lyb + 3)), fill=(150, 112, 50, 255), outline=(70, 50, 20, 255))
        d.rectangle((*P(lx - 3, lyb - 70), *P(lx + 3, lyb - 6)), fill=(170, 130, 60, 255))
        shade = [P(lx - 30, lyb - 66), P(lx + 30, lyb - 66), P(lx + 18, lyb - 102), P(lx - 18, lyb - 102)]
        d.polygon(shade, fill=(252, 250, 240, 255), outline=(170, 160, 130, 255))
        glow = Image.new("RGBA", lay.size, (0, 0, 0, 0))
        gx, gy = P(lx, lyb - 84)
        ImageDraw.Draw(glow).ellipse((gx - R(60), gy - R(50), gx + R(60), gy + R(50)), fill=(255, 220, 150, 70))
        lay.alpha_composite(glow.filter(ImageFilter.GaussianBlur(R(18))))
        d = ImageDraw.Draw(lay, "RGBA")
    # --- рамка: на фото — ровно задником к окну (картонная спинка + ножка); на наброске — лицом, портрет
    fx_, fyb = cfg["frame"]
    fw, fh = 50, 66
    fr = [P(fx_ - fw / 2, fyb - fh), P(fx_ + fw / 2, fyb - fh), P(fx_ + fw / 2, fyb), P(fx_ - fw / 2, fyb)]
    if diff.get("frame_face"):
        _sketch_line(d, fr, w=2.8)
        inner = [P(fx_ - fw / 2 + 6, fyb - fh + 6), P(fx_ + fw / 2 - 6, fyb - 6)]
        _hatch_fill(lay, fr, (140, 100, 50), spacing=3, alpha=120)
        d.rectangle((*inner[0], *inner[1]), fill=(244, 238, 222, 255), outline=(60, 58, 64, 230), width=int(S(1.6)))
        ox, oy = P(fx_, fyb - fh / 2)
        d.ellipse((ox - R(17), oy - R(25), ox + R(17), oy + R(25)), outline=(60, 58, 64, 255), width=int(S(2)))
        # пожилая женщина: седой узел волос, лицо, высокий воротник
        d.ellipse((ox - R(9), oy - R(20), ox + R(9), oy - R(13)), fill=(150, 150, 150, 255))  # узел
        d.ellipse((ox - R(9), oy - R(15), ox + R(9), oy + R(6)), fill=(236, 214, 190, 255), outline=(80, 70, 70, 255),
                  width=int(S(1.4)))
        d.arc((ox - R(10), oy - R(17), ox + R(10), oy - R(2)), 180, 360, fill=(120, 120, 120, 255), width=int(S(3)))
        d.line((ox - R(5), oy - R(6), ox - R(2), oy - R(6)), fill=(50, 40, 40, 255), width=int(S(1.4)))
        d.line((ox + R(2), oy - R(6), ox + R(5), oy - R(6)), fill=(50, 40, 40, 255), width=int(S(1.4)))
        d.arc((ox - R(4), oy - R(3), ox + R(4), oy + R(3)), 20, 160, fill=(120, 60, 60, 255), width=int(S(1.4)))
        d.polygon([P(fx_ - 13, fyb - 22), P(fx_ + 13, fyb - 22), P(fx_ + 6, fyb - 30), P(fx_ - 6, fyb - 30)],
                  fill=(70, 60, 80, 255))
        d.rectangle((*P(fx_ - 13, fyb - 22), *P(fx_ + 13, fyb - 10)), fill=(70, 60, 80, 255))
    else:
        if sk:
            _hatch_fill(lay, fr, (150, 130, 100), spacing=3, alpha=150)
            _sketch_line(d, fr, w=2.4)
        else:
            d.polygon(fr, fill=(122, 104, 82, 255), outline=(60, 46, 30, 255))
            d.rectangle((*P(fx_ - fw / 2 + 4, fyb - fh + 4), *P(fx_ + fw / 2 - 4, fyb - 4)), outline=(150, 132, 108, 255),
                        width=int(S(1.5)))
            d.line((P(fx_, fyb - fh * 0.55), P(fx_ + 4, fyb)), fill=(70, 54, 36, 255), width=int(S(4)))  # ножка
            d.ellipse((*P(fx_ - 3, fyb - fh * 0.58), *P(fx_ + 3, fyb - fh * 0.52)), fill=(200, 180, 120, 255))
    # --- стопка книг
    sx, syb = cfg["stack"]
    for k, (wdt, c) in enumerate([(70, (90, 40, 30)), (62, (40, 60, 50)), (66, (130, 100, 50))]):
        y1_ = syb - k * 13
        box = [P(sx - wdt / 2 + k * 3, y1_ - 13), P(sx + wdt / 2 + k * 3, y1_ - 13), P(sx + wdt / 2 + k * 3, y1_),
               P(sx - wdt / 2 + k * 3, y1_)]
        if sk:
            _hatch_fill(lay, box, c, spacing=3, alpha=150)
            _sketch_line(d, box)
        else:
            d.polygon(box, fill=c + (255,), outline=(25, 18, 10, 255))
            d.line((box[0][0] + R(3), box[0][1] + R(4), box[1][0] - R(3), box[1][1] + R(4)), fill=(230, 220, 190, 200),
                   width=int(S(1.5)))


def room_plan(size, letter=64):
    """План комнаты (вид сверху): окно — A (нижняя стена), дверь — B (правая стена, ближе к окну, чем стол),
    стул за столом — C. Буквы крупные (≥ 60 px в кадре): план несёт ответ."""
    s = int(S(size))
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, s - 1, s - 1), radius=S(14), fill=(244, 238, 222, 250), outline=INK + (255,),
                        width=int(S(4)))
    d.text((S(14), S(8)), "PLAN", font=font(F_MONO_B, 24), fill=INK + (255,))
    m = S(30)
    x0, y0, x1, y1 = m, S(46), s - m, s - S(84)
    lw = int(S(7))
    d.line((x0, y0, x1, y0), fill=INK, width=lw)
    d.line((x0, y0, x0, y1), fill=INK, width=lw)
    wx0, wx1 = x0 + (x1 - x0) * 0.3, x0 + (x1 - x0) * 0.7  # окно в нижней стене
    d.line((x0, y1, wx0, y1), fill=INK, width=lw)
    d.line((wx1, y1, x1, y1), fill=INK, width=lw)
    d.rectangle((wx0, y1 - S(5), wx1, y1 + S(5)), fill=(150, 190, 230), outline=INK, width=int(S(2)))
    dy0, dy1 = y0 + (y1 - y0) * 0.62, y0 + (y1 - y0) * 0.97  # дверь — ближе к окну, чем стол
    d.line((x1, y0, x1, dy0), fill=INK, width=lw)
    d.line((x1, dy1, x1, y1), fill=INK, width=lw)
    r_ = dy1 - dy0
    d.arc((x1 - r_, dy1 - r_, x1 + r_, dy1 + r_), 180, 270, fill=INK, width=int(S(2)))
    d.line((x1, dy0, x1 - r_ * 0.05, dy0), fill=INK, width=int(S(3)))
    d.line((x1, dy1, x1 - r_, dy1), fill=INK, width=int(S(4)))
    cx, cy = (x0 + x1) / 2 - (x1 - x0) * 0.08, y0 + (y1 - y0) * 0.42  # стол, стул за ним (дальше от окна)
    dw, dh = (x1 - x0) * 0.36, (y1 - y0) * 0.11
    d.rectangle((cx - dw / 2, cy - dh / 2, cx + dw / 2, cy + dh / 2), fill=(170, 120, 70), outline=INK, width=int(S(3)))
    ch = (y1 - y0) * 0.09
    d.rectangle((cx - ch / 2, cy - dh / 2 - ch - S(4), cx + ch / 2, cy - dh / 2 - S(4)), fill=(120, 80, 40), outline=INK,
                width=int(S(2)))
    fb = font(F_SERIF_B, letter)
    R = S(letter * 0.56)
    spots = [((wx0 + wx1) / 2, y1 + S(6) + R, "A"), (x1 - R - S(34), (dy0 + dy1) / 2 - S(8), "B"),
             (cx + dw / 2 + R + S(6), cy - dh / 2 - ch / 2 - S(4), "C")]
    for (lx, ly, L) in spots:
        d.ellipse((lx - R, ly - R, lx + R, ly + R), fill=MUSTARD, outline=INK, width=int(S(3)))
        d.text((lx, ly + S(2)), L, font=fb, fill=INK, anchor="mm")
    return im


def scene_witness(gen, cfg):
    canvas = Image.new("RGB", (CW, CH))
    # фон: тёмно-зелёное сукно с зерном
    rng = np.random.default_rng(2)
    yy = np.linspace(0, 1, CH, dtype=np.float32)[:, None, None]
    base = np.array(GREEN, np.float32) * (0.55 + 0.25 * (1 - yy))
    noise = rng.normal(0, 4, (CH // 4, CW // 4)).astype(np.float32)
    noise = np.asarray(Image.fromarray((noise + 128).clip(0, 255).astype(np.uint8)).resize((CW, CH)), np.float32) - 128
    canvas = Image.fromarray(np.clip(base + noise[..., None] * 0.6, 0, 255).astype(np.uint8))
    src = Image.open(gen["study"]).convert("RGB")
    cx0, cy0, cx1, cy1 = cfg["crop"]
    # гладкая задняя стенка стола: панель поверх ящиков/проёма (текстура — боковина стола, растянутая)
    if cfg.get("panel"):
        pb = cfg["panel"]
        wood = src.crop(tuple(cfg["panel_tex"])).resize((pb[2] - pb[0], pb[3] - pb[1]), Image.BICUBIC)
        wood = Image.fromarray((np.asarray(wood, np.float32) * 0.92).clip(0, 255).astype(np.uint8))
        src.paste(wood, (pb[0], pb[1]))
        ImageDraw.Draw(src).line((pb[0], pb[1], pb[2], pb[1]), fill=(60, 34, 18), width=3)
    # убрать лишний предмет генератора (подставку-пюпитр на столе): шкаф за ним достраивается полосами
    for (x0, y0, x1, y1, sx0, sx1) in cfg.get("fill_strips", []):
        strip = src.crop((sx0, y0, sx1, y1))
        x = x0
        while x < x1:
            w_ = min(strip.width, x1 - x)
            src.paste(strip.crop((0, 0, w_, strip.height)), (x, y0))
            x += w_
    for (x0, y0, x1, y1, dy) in cfg.get("fill_shift", []):  # то же место шкафа, только полкой выше
        src.paste(src.crop((x0, y0 - dy, x1, y1 - dy)), (x0, y0))
    for (x0, y0, x1, y1, sx, sy) in cfg.get("fill_rects", []):  # стойка шкафа и т.п.: цвет взят рядом
        colr = src.getpixel((sx, sy))
        ImageDraw.Draw(src).rectangle((x0, y0, x1, y1), fill=colr)
        ImageDraw.Draw(src).line((x0, y0, x0, y1), fill=tuple(int(v * 0.7) for v in colr), width=2)
    if cfg.get("chair_back"):  # спинка стула за столом (стул стоит за столом, лицом к окну)
        c = cfg["chair_back"]
        dc_ = ImageDraw.Draw(src)
        x0, x1, yt, yb = c["x0"], c["x1"], c["top"], c["bottom"]
        wood_c, dark = (104, 56, 26), (58, 30, 12)
        pw_ = (x1 - x0) * 0.09
        dc_.rectangle((x0, yt + 10, x0 + pw_, yb), fill=wood_c, outline=dark, width=2)
        dc_.rectangle((x1 - pw_, yt + 10, x1, yb), fill=wood_c, outline=dark, width=2)
        dc_.rounded_rectangle((x0 - 6, yt, x1 + 6, yt + (yb - yt) * 0.22), radius=10, fill=wood_c, outline=dark, width=2)
        mx = (x0 + x1) / 2
        dc_.rectangle((mx - (x1 - x0) * 0.12, yt + (yb - yt) * 0.2, mx + (x1 - x0) * 0.12, yb), fill=(118, 66, 32),
                      outline=dark, width=2)
        dc_.line((x0 + pw_ + 4, yt + 14, x1 - pw_ - 4, yt + 14), fill=(150, 96, 52), width=3)
    room = src.crop((cx0, cy0, cx1, cy1))
    pw, ph = int(S(cfg["pw"])), int(S(cfg["ph"]))
    room = room.resize((pw, ph), Image.LANCZOS)
    sc = pw / (cx1 - cx0)
    cfg["_scale"] = sc

    def P(x, y):
        return ((x - cx0) * sc, (y - cy0) * sc)

    # фото: предметы в «фото»-стиле, тёплая тонировка
    photo = room.convert("RGBA")
    desk_objects(photo, P, "photo", cfg)
    photo = photo.convert("RGB")
    # набросок: карандаш по той же картинке + предметы в стиле наброска с 4 отличиями
    sketch = _pencil(room).convert("RGBA")
    desk_objects(sketch, P, "sketch", cfg)
    sketch = sketch.convert("RGB")
    px = int(S(cfg["px"]))
    for img, y, tag in [(photo, cfg["photo_y"], "photo"), (sketch, cfg["sketch_y"], "sketch")]:
        y = int(S(y))
        sh = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
        ImageDraw.Draw(sh).rectangle((px + S(8), y + S(10), px + pw + S(8), y + ph + S(10)), fill=(0, 0, 0, 150))
        canvas = Image.alpha_composite(canvas.convert("RGBA"), sh.filter(ImageFilter.GaussianBlur(S(8)))).convert("RGB")
        border = 10 if tag == "photo" else 4  # noqa
        dc = ImageDraw.Draw(canvas)
        dc.rectangle((px - S(border), y - S(border), px + pw + S(border), y + ph + S(border)),
                     fill=(248, 244, 232) if tag == "photo" else (236, 230, 214))
        canvas.paste(img, (px, y))
    fg = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    plan = room_plan(cfg["plan"]["size"], cfg["plan"].get("letter", 64))
    fg.alpha_composite(plan, (int(S(cfg["plan"]["x"])), int(S(cfg["plan"]["y"]))))
    d = ImageDraw.Draw(fg, "RGBA")
    f = font(F_MONO_B, 30)
    pill(d, px + S(12), int(S(cfg["sketch_y"])) + int(S(cfg["ph"])) - S(60), "HIS SKETCH", f, (40, 36, 30, 210), IVORY)
    return {"bg": canvas, "fg": fg, "anim": None}


# ----------------------------------------------------------------------------- 3. ДАТИРОВАНО НАПЕРЁД
KEY_ROWS = ["1234567890", "QWERTYUIOP", "ASDFGHJKL;", "ZXCVBNM,./"]


def shift_right(text):
    m = {}
    for r in KEY_ROWS:
        for i, c in enumerate(r[:-1]):
            m[c] = r[i + 1]
    return "".join(m.get(c, c) for c in text)


def keyboard(lay, x0, y0, pitch, offsets):
    d = ImageDraw.Draw(lay, "RGBA")
    p = S(pitch)
    rows_w = max(len(r) + o for r, o in zip(KEY_ROWS, offsets)) * p
    pad = S(22)
    # корпус машинки (передняя часть)
    d.rounded_rectangle((S(x0) - pad, S(y0) - pad, S(x0) + rows_w + pad, S(y0) + 4 * p + pad), radius=S(26),
                        fill=(18, 18, 20, 245), outline=(80, 76, 66, 255), width=int(S(3)))
    fk = font(F_SANS_B, 36)
    for ri, (row, off) in enumerate(zip(KEY_ROWS, offsets)):
        for ci, ch in enumerate(row):
            cx = S(x0) + (ci + off + 0.5) * p
            cy = S(y0) + (ri + 0.5) * p
            r = p * 0.43
            d.ellipse((cx - r - S(3), cy - r - S(3), cx + r + S(3), cy + r + S(3)), fill=(150, 150, 146, 255))
            d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(14, 14, 14, 255), outline=(210, 206, 196, 255),
                      width=int(S(3)))
            d.text((cx, cy + S(1)), ch, font=fk, fill=(240, 234, 214, 255), anchor="mm")


def scene_letter(gen, cfg):
    bg = cover_fit(Image.open(gen["desk"]), CW, CH)
    fg = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    k = cfg["keyboard"]
    keyboard(fg, k["x"], k["y"], k["pitch"], k["offsets"])
    # конверт
    e = cfg["envelope"]
    env = Image.new("RGBA", (int(S(e["w"])), int(S(e["h"]))), (0, 0, 0, 0))
    de = ImageDraw.Draw(env)
    de.rectangle((0, 0, env.width - 1, env.height - 1), fill=(222, 204, 168, 255), outline=(150, 124, 84, 255),
                 width=int(S(2)))
    de.line((0, 0, env.width * 0.5, env.height * 0.45, env.width, 0), fill=(176, 150, 106, 255), width=int(S(2)))
    # надрыв сверху
    de.line([(env.width * 0.08, S(3)), (env.width * 0.3, S(9)), (env.width * 0.55, S(4))], fill=(120, 96, 64, 255),
            width=int(S(2)))
    de.text((S(40), env.height * 0.58), "Miss Clara West", font=font(F_SERIF_BI, 44), fill=INK + (255,))
    # штемпель: круг, крупно «13 DEC»
    pr = S(e["pm_r"])
    pcx, pcy = env.width - pr - S(26), pr + S(22)
    ink = (52, 40, 110, 235)
    de.ellipse((pcx - pr, pcy - pr, pcx + pr, pcy + pr), outline=ink, width=int(S(5)))
    de.ellipse((pcx - pr * 0.76, pcy - pr * 0.76, pcx + pr * 0.76, pcy + pr * 0.76), outline=ink, width=int(S(3)))
    fsm = font(F_SANS_B, 24)
    city = e["city"]
    for i, ch in enumerate(city):
        a = math.radians(-150 + 120 * i / max(1, len(city) - 1))
        rr = pr * 0.86
        de.text((pcx + rr * math.cos(a), pcy + rr * math.sin(a)), ch, font=fsm, fill=ink, anchor="mm")
    de.text((pcx, pcy - S(2)), "13 DEC", font=font(F_SANS_B, 38), fill=ink, anchor="mm")
    for j in range(4):  # волнистые линии гашения
        yy = pcy - S(30) + j * S(20)
        pts = [(pcx - pr - S(150) + q * S(12), yy + S(5) * math.sin(q)) for q in range(12)]
        de.line(pts, fill=ink, width=int(S(3)))
    env = env.rotate(e["rot"], resample=Image.BICUBIC, expand=True)
    sh = Image.new("RGBA", fg.size, (0, 0, 0, 0))
    sh.alpha_composite(Image.new("RGBA", env.size, (0, 0, 0, 140)), (int(S(e["x"]) + S(10)), int(S(e["y"]) + S(12))))
    a_env = env.split()[-1]
    shm = Image.new("L", fg.size, 0)
    shm.paste(a_env, (int(S(e["x"]) + S(10)), int(S(e["y"]) + S(12))))
    shadow = Image.new("RGBA", fg.size, (0, 0, 0, 0))
    shadow.putalpha(shm.point(lambda v: v * 130 // 255).filter(ImageFilter.GaussianBlur(S(10))))
    fg.alpha_composite(shadow)
    fg.alpha_composite(env, (int(S(e["x"])), int(S(e["y"]))))
    # письмо (машинопись) — точный текст
    L = cfg["letter"]
    lt = Image.new("RGBA", (int(S(L["w"])), int(S(L["h"]))), (0, 0, 0, 0))
    dl = ImageDraw.Draw(lt)
    rng = np.random.default_rng(4)
    pap = (244 + rng.normal(0, 3, (lt.height // 4, lt.width // 4))).clip(0, 255).astype(np.uint8)
    pap = Image.fromarray(pap).resize(lt.size, Image.BILINEAR)
    paper = Image.merge("RGBA", [pap, pap.point(lambda v: v - 6), pap.point(lambda v: v - 26), Image.new("L", lt.size, 255)])
    lt.alpha_composite(paper)
    dl.rectangle((0, 0, lt.width - 1, lt.height - 1), outline=(190, 176, 150, 255), width=int(S(2)))
    fm = font(F_MONO_B, L["font"])
    date = shift_right("13 DECEMBER")
    body = shift_right("YOUR HAND IS BORROWED")
    assert date == "24 FRVR,NRT" and body == "UPIT JSMF OD NPTTPERF"
    mg = S(L.get("margin", 44))
    dl.text((lt.width - mg, S(54)), date, font=fm, fill=(30, 28, 32, 255), anchor="ra")
    dl.text((mg, S(L["body_y"])), body, font=fm, fill=(30, 28, 32, 255))
    dl.text((lt.width - S(60), S(L["sig_y"])), "C. West", font=font(F_SERIF_BI, 70), fill=(28, 40, 110, 255),
            anchor="ra")
    dl.line((lt.width - S(330), S(L["sig_y"] + 86), lt.width - S(70), S(L["sig_y"] + 80)), fill=(28, 40, 110, 200),
            width=int(S(3)))
    lt = lt.rotate(L["rot"], resample=Image.BICUBIC, expand=True)
    shm = Image.new("L", fg.size, 0)
    shm.paste(lt.split()[-1], (int(S(L["x"]) + S(12)), int(S(L["y"]) + S(16))))
    shadow = Image.new("RGBA", fg.size, (0, 0, 0, 0))
    shadow.putalpha(shm.point(lambda v: v * 150 // 255).filter(ImageFilter.GaussianBlur(S(12))))
    fg.alpha_composite(shadow)
    fg.alpha_composite(lt, (int(S(L["x"])), int(S(L["y"]))))
    return {"bg": bg, "fg": fg, "anim": None}


SCENES = {"lemonade": scene_lemonade, "witness": scene_witness, "letter": scene_letter}
