#!/usr/bin/env python3
"""Round 8 (artist): «one object from every viewpoint» sheets. For each key object and each VP that sees it: the
engine-identical view of the painted panorama (top) over the same view of the blockout equirect (bottom).
argv: GUIDE_DIR (…/g with <VP>/strip/w2048_beauty.png, full ±89.9°) PANO_DIR OUT_DIR [SAMPLE_DIR]"""
import math, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, "/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/r5")
from view import view  # noqa: E402

VP = {"VP-GATE-1": ((0.0, 1.55, 10.0), 0.0, "gate_n1"), "VP-ALLEY-1": ((0.0, 1.55, -46.0), 0.0, "alley_n1"),
      "VP-ALLEY-2": ((-5.0, 1.55, -47.0), 246.0, "alley_fork"), "VP-PATH-1": ((-18.6, -0.58, -42.1), 238.0, "path_n1"),
      "VP-PIER-1": ((-39.92, -4.69, -25.25), 240.0, "pier_n1")}
OBJ = {"tower": ((7.75, 14.0, -53.75), 32.0), "house": ((0.0, 6.0, -70.0), 34.0), "fountain": ((0.0, 1.0, -52.0), 6.5),
       "shed": ((-27.5, -5.0, -25.0), 9.0), "pier": ((-36.0, -6.0, -27.5), 24.0),
       "gatehouse": ((9.0, 1.8, 0.25), 8.0), "gate": ((0.0, 2.0, 0.0), 14.0)}
gdir, pdir, odir = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
odir.mkdir(parents=True, exist_ok=True)


def blk(vp):
    a = np.asarray(Image.open(gdir / vp / "strip" / "w2048_beauty.png").convert("RGB"), np.float32)
    return np.concatenate([a[:1], a, a[-1:]], 0)


cache = {}
for on, (p, size) in OBJ.items():
    cells = []
    for vn, (e, h, pano) in VP.items():
        dx, dy, dz = p[0] - e[0], p[1] - e[1], p[2] - e[2]
        d = math.hypot(dx, dz)
        if d < 3 or (on == "gate" and vn == "VP-GATE-1" and False):
            continue
        yaw = (math.degrees(math.atan2(dx, -dz)) - h + 540) % 360 - 180
        pitch = math.degrees(math.atan2(dy, d))
        fov = max(24.0, min(80.0, 2 * math.degrees(math.atan(size / 2 / d)) * 1.5))
        if on in ("tower",) and pitch > 30:
            pitch = 30.0
        if vn not in cache:
            cache[vn] = (np.asarray(Image.open(pdir / f"pan_{pano}_day.jpg").convert("RGB"), np.float32), blk(vn))
        a, b = cache[vn]
        top = Image.fromarray(np.clip(view(a, yaw, pitch, fov, 640, 400), 0, 255).astype(np.uint8))
        bot = Image.fromarray(np.clip(view(b, yaw, pitch, fov, 640, 400), 0, 255).astype(np.uint8))
        c = Image.new("RGB", (640, 806), "white")
        c.paste(top, (0, 0)); c.paste(bot, (0, 406))
        dr = ImageDraw.Draw(c)
        dr.rectangle((0, 0, 640, 18), fill="black")
        dr.text((4, 3), f"{vn}  yaw {yaw:.0f}  pitch {pitch:.0f}  {d:.0f} m  (top: panorama, bottom: blockout)", fill="yellow")
        cells.append(c)
    if not cells:
        continue
    n = len(cells)
    sheet = Image.new("RGB", (640 * min(n, 3) + 6 * (min(n, 3) - 1), 806 * math.ceil(n / 3) + 6 * (math.ceil(n / 3) - 1)), "grey")
    for k, c in enumerate(cells):
        sheet.paste(c, ((k % 3) * 646, (k // 3) * 812))
    sheet.save(odir / f"obj_{on}.jpg", quality=88)
    print(on, n)
