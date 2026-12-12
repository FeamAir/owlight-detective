#!/usr/bin/env python3
"""Собирает аватары и шаблон обложки TikTok для Клары Вест (без лица).

Источники — собственные материалы игры (ветка игры, только чтение):
  game/art_src/painted/items/item_owl.png  — заводная сова Клары (1024, с прозрачностью)
  game/assets/portraits/clara.png          — портрет; берём ТОЛЬКО контур (силуэт), лицо не видно
  game/assets/intro/intro_s1_office.webp   — контора «Атласа», лампа, дождь (фон обложки)

Запуск:  python3 make_visuals.py <папка_с_исходниками> [<папка_вывода>]
Исходники достаются так (пример):
  git -C <репо игры> show origin/<ветка-игры>:game/art_src/painted/items/item_owl.png > src/item_owl.png
  ... clara.png, intro_s1_office.webp — так же.
Только Pillow, ничего платного.
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps, ImageChops

SRC = Path(sys.argv[1] if len(sys.argv) > 1 else "src")
OUT = Path(sys.argv[2] if len(sys.argv) > 2 else Path(__file__).parent)

MUSTARD = (0xB0, 0x85, 0x2E)
GREEN = (0x2E, 0x46, 0x36)
RUST = (0x6E, 0x2F, 0x1E)
BRASS = (0xB0, 0x8D, 0x57)
IVORY = (0xEC, 0xE4, 0xD3)
GRAPHITE = (0x3A, 0x3A, 0x3D)

F_SERIF_B = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"
F_SERIF_I = "/usr/share/fonts/truetype/crosextra/Caladea-Italic.ttf"
F_MONO_B = "/usr/share/fonts/truetype/liberation/LiberationMono-Bold.ttf"
F_SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"

S = 720  # размер аватара


def radial(size, inner, outer, cx=0.5, cy=0.5, power=1.6):
    """Радиальный градиент inner -> outer."""
    w, h = size
    g = Image.radial_gradient("L").resize((w, h))  # 0 в центре, 255 по краю
    if (cx, cy) != (0.5, 0.5):
        big = Image.radial_gradient("L").resize((w * 2, h * 2))
        ox, oy = int(w * (1 - cx)), int(h * (1 - cy))
        g = big.crop((ox, oy, ox + w, oy + h))
    g = g.point(lambda v: int(255 * min(1.0, (v / 255) ** (1 / power) * 1.0)))
    a = Image.new("RGB", size, inner)
    b = Image.new("RGB", size, outer)
    return Image.composite(b, a, g)


def ring(img, color, width, inset=0):
    d = ImageDraw.Draw(img)
    d.ellipse((inset, inset, img.width - 1 - inset, img.height - 1 - inset), outline=color, width=width)
    return img


def circle_mask(size, scale=4):
    m = Image.new("L", (size * scale, size * scale), 0)
    ImageDraw.Draw(m).ellipse((0, 0, size * scale - 1, size * scale - 1), fill=255)
    return m.resize((size, size), Image.LANCZOS)


def paste_with_shadow(base, sprite, xy, offset=(0, 16), blur=24, opacity=160):
    a = sprite.split()[-1]
    sh = Image.new("RGBA", sprite.size, (8, 12, 10, 0))
    sh.putalpha(a.point(lambda v: v * opacity // 255))
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    layer.paste(sh, (xy[0] + offset[0], xy[1] + offset[1]), sh)
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    base.alpha_composite(layer)
    base.alpha_composite(sprite, xy)
    return base


def load_owl():
    owl = Image.open(SRC / "item_owl.png").convert("RGBA")
    return owl.crop(owl.getbbox())


def owl_only(owl):
    """Срезаем деревянную подставку: оставляем сову до лап."""
    w, h = owl.size
    return owl.crop((0, 0, w, int(h * 0.80)))


def finish_avatar(img):
    img = img.convert("RGB")
    out = Image.new("RGB", img.size, GREEN)
    out.paste(img, (0, 0), circle_mask(img.width))  # за кругом — фон (TikTok всё равно режет)
    return out


# ---------- Аватар A: сова крупно на тёмно-зелёном, лампа, горчичное кольцо ----------
def avatar_a():
    bg = radial((S, S), (0x4A, 0x62, 0x47), (0x14, 0x20, 0x18), cx=0.42, cy=0.38, power=1.3).convert("RGBA")
    owl = owl_only(load_owl())
    th = int(S * 0.80)
    owl = owl.resize((int(owl.width * th / owl.height), th), Image.LANCZOS)
    x = (S - owl.width) // 2
    y = S - owl.height - int(S * 0.02)
    paste_with_shadow(bg, owl, (x, y), offset=(10, 14), blur=26, opacity=170)
    # тёплый блик «лампы» слева сверху
    glow = radial((S, S), (255, 214, 140), (0, 0, 0), cx=0.25, cy=0.2, power=0.9)
    bg = Image.blend(bg.convert("RGB"), ImageChops.screen(bg.convert("RGB"), glow), 0.18).convert("RGBA")
    img = finish_avatar(bg)
    ring(img, MUSTARD, 24, inset=0)
    ring(img, RUST, 6, inset=26)
    return img


# ---------- Аватар B: силуэт-«вырезка» 1930-х в берете (контур портрета) + латунная сова в её левом кармане ----------
def _smooth(mask, k=9):
    """Сглаживаем контур: убираем мелкие завитки, лицо и черты не видны (сплошная заливка)."""
    m = mask.filter(ImageFilter.MaxFilter(k)).filter(ImageFilter.MinFilter(k))   # закрыть дырки
    m = m.filter(ImageFilter.MinFilter(k)).filter(ImageFilter.MaxFilter(k))      # убрать выступы
    return m.filter(ImageFilter.GaussianBlur(4)).point(lambda v: 255 if v > 128 else 0)


def avatar_b():
    por = Image.open(SRC / "clara.png").convert("RGBA")
    r, g, b, al = por.split()
    body = _smooth(al.point(lambda v: 255 if v > 110 else 0), 11)
    # берет: зеленоватые пиксели в верхней трети, только главное пятно (заливка от точки внутри берета)
    ber = ImageChops.multiply(ImageChops.subtract(g, r).point(lambda v: 255 if v > 2 else 0), body)
    ber = _smooth(ber, 7)
    ImageDraw.floodfill(ber, (380, 100), 128)
    ber = ber.point(lambda v: 255 if v == 128 else 0)
    box = body.getbbox()
    body, ber = body.crop(box), ber.crop(box)
    th = int(S * 1.0)
    sz = (int(body.width * th / body.height), th)
    body, ber = body.resize(sz, Image.LANCZOS), ber.resize(sz, Image.LANCZOS)
    bg = radial((S, S), (0xE6, 0xC8, 0x86), (0xB0, 0x85, 0x2E), cx=0.5, cy=0.40, power=1.1).convert("RGBA")
    x = (S - sz[0]) // 2 + int(S * 0.01)
    y = int(S * 0.11)
    fig = Image.new("RGBA", sz, (0x2A, 0x17, 0x11, 255))
    fig.putalpha(body)
    bg.alpha_composite(fig, (x, y))
    # берет тёмно-зелёный с тонким светлым краем
    edge = ber.filter(ImageFilter.MaxFilter(7))
    rim = Image.new("RGBA", sz, (0x6F, 0x8A, 0x72, 255)); rim.putalpha(ImageChops.multiply(edge, body))
    bg.alpha_composite(rim, (x, y))
    bt = Image.new("RGBA", sz, GREEN + (255,)); bt.putalpha(ber)
    bg.alpha_composite(bt, (x, y))
    # сова: её левый карман = правая сторона кадра (вид спереди), над клапаном видна голова
    owl = owl_only(load_owl())
    head = owl.crop((0, 0, owl.width, int(owl.height * 0.60)))
    tw = int(S * 0.25)
    head = head.resize((tw, int(head.height * tw / head.width)), Image.LANCZOS)
    ox, oy = int(S * 0.59), int(S * 0.69)
    paste_with_shadow(bg, head, (ox, oy), offset=(3, 6), blur=8, opacity=200)
    d = ImageDraw.Draw(bg)
    fy = oy + int(head.height * 0.80)
    d.polygon([(ox - 22, fy), (ox + tw + 22, fy - 6), (ox + tw + 16, fy + 40), (ox - 16, fy + 46)],
              fill=(0x2A, 0x17, 0x11, 255))
    d.line([(ox - 22, fy), (ox + tw + 22, fy - 6)], fill=MUSTARD + (255,), width=4)
    img = finish_avatar(bg)
    ring(img, GREEN, 24, inset=0)
    ring(img, RUST, 6, inset=26)
    return img


# ---------- Аватар C: глаза совы крупным планом на тёмно-рыжем ----------
def avatar_c():
    bg = radial((S, S), (0x8A, 0x42, 0x28), (0x2E, 0x12, 0x0C), cx=0.5, cy=0.42, power=1.2).convert("RGBA")
    owl = load_owl()
    head = owl.crop((0, 0, owl.width, int(owl.height * 0.50)))
    tw = int(S * 1.05)
    head = head.resize((tw, int(head.height * tw / head.width)), Image.LANCZOS)
    x = (S - tw) // 2
    y = int(S * 0.10)
    paste_with_shadow(bg, head, (x, y), offset=(0, 18), blur=30, opacity=170)
    img = finish_avatar(bg)
    ring(img, MUSTARD, 24, inset=0)
    ring(img, GREEN, 8, inset=26)
    return img


def circle_preview(img, d):
    small = img.resize((d, d), Image.LANCZOS)
    out = Image.new("RGBA", (d, d), (0, 0, 0, 0))
    out.paste(small, (0, 0), circle_mask(d))
    return out


def text_center(draw, cx, y, text, font, fill):
    w = draw.textlength(text, font=font)
    draw.text((cx - w / 2, y), text, font=font, fill=fill)


def comparison(avatars):
    W, H = 1500, 900
    sheet = Image.new("RGB", (W, H), (0xF4, 0xF0, 0xE6))
    d = ImageDraw.Draw(sheet)
    ft = ImageFont.truetype(F_SERIF_B, 40)
    fl = ImageFont.truetype(F_SANS, 20)
    fs = ImageFont.truetype(F_SANS, 16)
    d.text((40, 24), "Clara West - TikTok avatar options (no face)", font=ft, fill=GRAPHITE)
    col = W // 3
    for i, (name, img) in enumerate(avatars):
        cx = col * i + col // 2
        big = circle_preview(img, 380)
        sheet.paste(big, (cx - 190, 100), big)
        text_center(d, cx, 492, name, fl, GRAPHITE)
        # 100 px в цвете и серым — на светлом и тёмном фоне (как в ленте)
        y0 = 540
        for j, (bgc, label) in enumerate([((255, 255, 255), "light"), ((22, 22, 24), "dark")]):
            bx = cx - 230 + j * 230
            d.rectangle((bx, y0, bx + 220, y0 + 250), fill=bgc)
            p = circle_preview(img, 100)
            g = circle_preview(img.convert("L").convert("RGB"), 100)
            sheet.paste(p, (bx + 5, y0 + 20), p)
            sheet.paste(g, (bx + 115, y0 + 20), g)
            t = circle_preview(img, 48)
            sheet.paste(t, (bx + 30, y0 + 150), t)
            tg = circle_preview(img.convert("L").convert("RGB"), 48)
            sheet.paste(tg, (bx + 140, y0 + 150), tg)
            lc = (120, 120, 120) if j == 0 else (170, 170, 170)
            d.text((bx + 8, y0 + 125), "100 px  colour / grey", font=fs, fill=lc)
            d.text((bx + 8, y0 + 205), "48 px", font=fs, fill=lc)
    d.text((40, H - 70), "Sources: own game art (brass clockwork owl item_owl, outline of portrait clara.png - face not shown).",
           font=fs, fill=(90, 90, 90))
    d.text((40, H - 44), "Palette: mustard #B0852E, dark green #2E4636, dark rust #6E2F1E (passport 3.1).",
           font=fs, fill=(90, 90, 90))
    return sheet


# ---------------------------- Обложка 1080x1920 ----------------------------
CW, CH = 1080, 1920
SAFE_TOP, SAFE_BOTTOM, SAFE_RIGHT, SAFE_LEFT = 150, 400, 150, 60


def cover_background():
    """Фон-пример: контора «Атласа» (вступление игры), лампа и окно с дождём, вертикальный кадр."""
    im = Image.open(SRC / "intro_s1_office.webp").convert("RGB")
    # кадр 9:16 вокруг окна и лампы
    h = im.height
    w = int(h * 9 / 16)
    x0 = min(im.width - w, 1230 - w // 2)
    crop = im.crop((x0, 0, x0 + w, h)).resize((CW, CH), Image.LANCZOS)
    crop = crop.filter(ImageFilter.GaussianBlur(1.2))
    return crop


def cover_overlay(title_top="CASE OF THE WEEK", title_part="PART 1", subtitle="The insurance claim that burned too neatly"):
    ov = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    # затемнение сверху под заголовок и снизу под интерфейс TikTok
    grad = Image.linear_gradient("L").resize((CW, 760))
    top = Image.new("RGBA", (CW, 760), (10, 14, 12, 0))
    top.putalpha(ImageOps.invert(grad).point(lambda v: v * 215 // 255))
    ov.alpha_composite(top, (0, 0))
    bot = Image.new("RGBA", (CW, 620), (10, 14, 12, 0))
    bot.putalpha(grad.resize((CW, 620)).point(lambda v: v * 170 // 255))
    ov.alpha_composite(bot, (0, CH - 620))

    x0, x1 = SAFE_LEFT, CW - SAFE_RIGHT
    y = 300  # внутри безопасной зоны и внутри центра 3:4 (сетка профиля)
    # ярлык рубрики — горчичная плашка, тёмно-зелёный текст
    f_tag = ImageFont.truetype(F_MONO_B, 50)
    tw = d.textlength(title_top, font=f_tag)
    d.rectangle((x0, y, x0 + tw + 48, y + 78), fill=MUSTARD + (255,))
    d.text((x0 + 24, y + 10), title_top, font=f_tag, fill=GREEN)
    # «PART 1» — тёмно-рыжая плашка
    f_part = ImageFont.truetype(F_MONO_B, 50)
    pw = d.textlength(title_part, font=f_part)
    d.rectangle((x0, y + 92, x0 + pw + 48, y + 170), fill=RUST + (255,))
    d.text((x0 + 24, y + 102), title_part, font=f_part, fill=IVORY)
    # заголовок ролика — крупно, слоновая кость, до 3 строк, ширина до x1
    f_h = ImageFont.truetype(F_SERIF_B, 88)
    words, lines, cur = subtitle.split(), [], ""
    for wd in words:
        t = (cur + " " + wd).strip()
        if d.textlength(t, font=f_h) <= (x1 - x0):
            cur = t
        else:
            lines.append(cur)
            cur = wd
    lines.append(cur)
    ty = y + 205
    for ln in lines[:3]:
        d.text((x0 + 3, ty + 4), ln, font=f_h, fill=(0, 0, 0, 160))
        d.text((x0, ty), ln, font=f_h, fill=IVORY + (255,))
        ty += 100
    # подпись «Clara West» и линия
    f_sig = ImageFont.truetype(F_SERIF_I, 44)
    ty += 24
    d.line((x0, ty + 26, x0 + 90, ty + 26), fill=MUSTARD + (255,), width=4)
    d.text((x0 + 108, ty), "Clara West, Atlas Assurance", font=f_sig, fill=MUSTARD + (255,))
    # плашка AI — мелко, но читаемо; внизу безопасной зоны слева
    f_ai = ImageFont.truetype(F_SANS, 30)
    label = "AI character"
    lw = d.textlength(label, font=f_ai)
    by = CH - SAFE_BOTTOM - 70
    d.rounded_rectangle((x0, by, x0 + lw + 40, by + 50), radius=25, fill=(10, 14, 12, 180), outline=IVORY + (200,), width=2)
    d.text((x0 + 20, by + 7), label, font=f_ai, fill=IVORY + (255,))
    return ov


def cover_guides():
    g = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    red = (220, 40, 40, 90)
    d.rectangle((0, 0, CW, SAFE_TOP), fill=red)
    d.rectangle((0, CH - SAFE_BOTTOM, CW, CH), fill=red)
    d.rectangle((CW - SAFE_RIGHT, SAFE_TOP, CW, CH - SAFE_BOTTOM), fill=red)
    # центр 3:4 — так обложка видна в сетке профиля
    y34 = (CH - int(CW * 4 / 3)) // 2
    for k in range(0, CW, 30):
        d.line((k, y34, k + 15, y34), fill=(255, 230, 80, 230), width=4)
        d.line((k, CH - y34, k + 15, CH - y34), fill=(255, 230, 80, 230), width=4)
    f = ImageFont.truetype(F_SANS, 30)
    d.text((20, 60), "TOP 150 px: status bar / tabs - keep clear", font=f, fill=(255, 255, 255, 255))
    d.text((20, CH - 300), "BOTTOM 400 px: caption, music, nickname", font=f, fill=(255, 255, 255, 255))
    d.text((20, y34 - 44), "profile grid shows only the 3:4 band between yellow lines", font=f, fill=(255, 230, 80, 255))
    tmp = Image.new("RGBA", (700, 50), (0, 0, 0, 0))
    ImageDraw.Draw(tmp).text((0, 0), "RIGHT 150 px: like / comment / share", font=f, fill=(255, 255, 255, 255))
    tmp = tmp.rotate(90, expand=True)
    g.alpha_composite(tmp, (CW - 100, 700))
    return g


def save_png(img, path, colors=None):
    if colors:
        img = img.convert("RGB").quantize(colors=colors, method=Image.MEDIANCUT, dither=Image.FLOYDSTEINBERG)
    img.save(path, optimize=True)
    print(path, path.stat().st_size // 1024, "KB")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    av = [("A - owl on dark green", avatar_a()),
          ("B - beret silhouette + owl", avatar_b()),
          ("C - owl eyes on rust", avatar_c())]
    names = ["avatar_a_owl_green.png", "avatar_b_silhouette_owl.png", "avatar_c_owl_eyes_rust.png"]
    for (_, img), n in zip(av, names):
        save_png(img, OUT / n)
    save_png(comparison(av), OUT / "avatar-options.png")

    bg = cover_background().convert("RGBA")
    ov = cover_overlay()
    save_png(cover_overlay(title_top="CASE OF THE WEEK", title_part="PART 1", subtitle=" "), OUT / "cover_overlay_1080x1920.png")
    ex = bg.copy()
    ex.alpha_composite(ov)
    save_png(ex, OUT / "cover_example_1080x1920.png")
    gd = ex.copy()
    gd.alpha_composite(cover_guides())
    save_png(gd, OUT / "cover_safezones_1080x1920.png")


if __name__ == "__main__":
    main()
