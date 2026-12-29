#!/usr/bin/env python3
"""refsheet.py OUT "TITLE" FIGURE.png X0,Y0,X1,Y1 REF.png [REF2.png …] — a character's reference sheet (the pilot's
layout): the 4-view references (fal) one under another, then the painted figure, a detail up close (box in the
figure picture's pixels) and the silhouette filled and at 64 px. The generator's corner signatures are covered."""
import sys, numpy as np
from PIL import Image, ImageDraw
out, title, fig, box = sys.argv[1:5]; refs = sys.argv[5:]; box = tuple(map(int, box.split(",")))
rows = []
for r in refs:
    R = Image.open(r).convert("RGB"); R = R.resize((1600, int(R.height * 1600 / R.width))); a = np.asarray(R).copy(); h = a.shape[0]
    for x0, x1 in ((0, 260), (1340, 1600)):
        a[h - 60:h, x0:x1] = np.median(a[h - 60:h, 600:1000].reshape(-1, 3), 0)
    rows.append(Image.fromarray(a))
C0 = Image.open(fig).convert("RGBA"); m = np.asarray(C0)[..., 3] > 20; ys, xs = np.nonzero(m)
C = C0.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)); H2 = 700; Cf = C.resize((max(1, int(C.width * H2 / C.height)), H2))
D = C0.crop(box); D = D.resize((max(1, int(D.width * H2 / D.height)), H2)); bg = (128, 128, 128)
top = sum(r.height for r in rows); S = Image.new("RGB", (1600, top + H2 + 60), (60, 52, 48)); y = 0
for r in rows:
    S.paste(r, (0, y)); y += r.height
f = Image.new("RGB", Cf.size, bg); f.paste(Cf, (0, 0), Cf); S.paste(f, (20, top + 40))
d = Image.new("RGB", D.size, bg); d.paste(D, (0, 0), D); S.paste(d, (40 + Cf.width, top + 40))
sil = Image.new("RGB", Cf.size, (235, 230, 220)); sil.paste((30, 28, 26), (0, 0), Cf.split()[3].point(lambda v: 255 if v > 60 else 0))
s64 = sil.resize((max(1, int(sil.width * 64 / sil.height)), 64)); x = 60 + Cf.width + d.width
S.paste(s64, (x, top + 40)); S.paste(s64.resize((s64.width * 4, 256), Image.NEAREST), (x, top + 120))
from PIL import ImageFont
ImageDraw.Draw(S).text((10, top + 4), title, fill=(230, 220, 200), font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 18)); S.save(out, quality=88); print(out)
