#!/usr/bin/env python3
"""Ролик #3 «Not a Sound»: подготовка неподвижных кадров (после генерации fal_call.py).
- водяные значки генератора внизу справа (надпись/компас) заклеиваются брусчаткой из того же кадра;
- A: голова и загривок собаки заменены правкой вырезки cropA (оскал, зубы, шерсть дыбом) — лай читается без звука."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

G = Path("/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/v03-not-a-sound/gen")


def patch(src, dst, box, dx, dy):
    im = Image.open(G / src).convert("RGB")
    x0, y0, x1, y1 = box
    reg = im.crop((x0 + dx, y0 + dy, x1 + dx, y1 + dy))
    m = Image.new("L", reg.size, 0)
    ImageDraw.Draw(m).rectangle((6, 6, reg.size[0] - 6, reg.size[1] - 6), fill=255)
    im.paste(reg, (x0, y0), m.filter(ImageFilter.GaussianBlur(4)))
    im.save(G / dst)


def dog_a():
    base = Image.open(G / "cuA_c.png").convert("RGB")
    ed = Image.open(G / "cropA_aa07c2e7.png").convert("RGB").resize((468, 624), Image.LANCZOS)
    m = Image.new("L", (468, 624), 0)
    ImageDraw.Draw(m).rounded_rectangle((60, 70, 440, 470), radius=60, fill=255)   # голова, шея, загривок
    base.paste(ed, (300, 560), m.filter(ImageFilter.GaussianBlur(18)))
    base.save(G / "cuA_L.png")


if __name__ == "__main__":
    patch("hook_0a5598c2.png", "hook_c.png", (520, 1312, 768, 1376), -300, -130)   # «GAME FRAME…» + компас
    patch("cuA2_756d820d.png", "cuA_c.png", (700, 1310, 768, 1376), -200, -90)
    patch("cuB_8789133a.png", "cuB_c.png", (700, 1310, 768, 1376), -200, -90)
    dog_a()
