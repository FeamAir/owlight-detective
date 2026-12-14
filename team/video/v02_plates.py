#!/usr/bin/env python3
"""Ролик #2 v2: подготовка неподвижных кадров.
- общий план: пара у двери 3 — одна и та же пара (правка вырезки crop3b), таблички дверей 2/3/4 → A/B/C, табличка 1 — пустая;
- крупные планы: таблички 2/3/4 → A/B/C (в видео вклеиваются только там, где табличку никто не заслоняет).
Цифра стирается построчной интерполяцией латуни слева-справа, буква рисуется кодом (Caladea Bold, «гравировка»)."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

G = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v02-shoes/gen")
FB = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"


def erase(im, box):
    a = np.asarray(im, np.float32).copy()
    x0, y0, x1, y1 = box
    for y in range(y0, y1):
        l, r = a[y, x0 - 2:x0].mean(0), a[y, x1:x1 + 2].mean(0)
        for x in range(x0, x1):
            u = (x - x0 + 0.5) / (x1 - x0)
            a[y, x] = l * (1 - u) + r * u
    out = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    # мягко склеить и вернуть зерно латуни
    reg = out.crop((x0 - 2, y0 - 2, x1 + 2, y1 + 2)).filter(ImageFilter.GaussianBlur(1.2))
    n = np.random.default_rng(1).normal(0, 2.0, (reg.height, reg.width, 1))
    reg = Image.fromarray(np.clip(np.asarray(reg, np.float32) + n, 0, 255).astype(np.uint8))
    out.paste(reg, (x0 - 2, y0 - 2))
    return out


def letter(im, ch, cx, cy, h):
    f = ImageFont.truetype(FB, int(h * 1.38))
    lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    d.text((cx + max(1, h // 30), cy + max(1, h // 30)), ch, font=f, fill=(255, 225, 150, 110), anchor="mm")
    d.text((cx, cy), ch, font=f, fill=(32, 22, 12, 245), anchor="mm")
    out = im.convert("RGBA")
    out.alpha_composite(lay.filter(ImageFilter.GaussianBlur(0.5)))
    return out.convert("RGB")


def wide():
    w = Image.open(G / "wide_fix.png").convert("RGB")
    c = Image.open(G / "crop3b_d6d6bb06.png").convert("RGB").resize((260, 195), Image.LANCZOS)
    mk = Image.new("L", (260, 195), 0)
    ImageDraw.Draw(mk).rounded_rectangle((38, 28, 252, 185), radius=20, fill=255)
    w.paste(c, (300, 790), mk.filter(ImageFilter.GaussianBlur(6)))
    for box in [(204, 429, 220, 458), (311, 416, 332, 450), (466, 399, 492, 442), (714, 371, 748, 422)]:
        w = erase(w, box)
    w = letter(w, "A", 321, 434, 30)
    w = letter(w, "B", 479, 421, 38)
    w = letter(w, "C", 731, 397, 46)
    w.save(G / "wide_v2.png")


CU = {  # файл, рамка цифры, центр и высота буквы (768×1376)
    "A": ("cuA2_4a45d230.png", (366, 340, 420, 412), (392, 377), 66),
    "B": ("cuB2_1fd1ea92.png", (362, 290, 414, 348), (388, 320), 56),
    "C": ("cuC2_180680f9.png", (354, 285, 404, 352), (380, 319), 62),
}


def closeups():
    for k, (f, box, c, h) in CU.items():
        im = Image.open(G / f).convert("RGB").resize((768, 1376))
        im = letter(erase(im, box), k, c[0], c[1], h)
        im.save(G / f"cu{k}_L.png")



def tin_b():
    """v2: пустая банка у B — повёрнута к камере, видно пустое серебряное дно (правка вырезки tinB)."""
    b = Image.open(G / "cuB_L.png").convert("RGB")
    t = Image.open(G / "tinB_6cb54478.png").convert("RGB").resize((320, 240), Image.LANCZOS)
    mk = Image.new("L", (320, 240), 0)
    ImageDraw.Draw(mk).rounded_rectangle((6, 14, 314, 234), radius=30, fill=255)
    b.paste(t, (430, 1100), mk.filter(ImageFilter.GaussianBlur(8)))
    b.save(G / "cuB_L.png")


if __name__ == "__main__":
    wide()
    closeups()
    tin_b()
