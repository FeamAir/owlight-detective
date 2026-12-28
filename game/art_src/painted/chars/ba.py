#!/usr/bin/env python3
"""ba.py REF_COMMIT OUT SPRITE… — «заготовка / новая фигура» sheet: each sprite over its painted panorama (an equirect
crop around it, a check picture, not the engine's projection): the sprite of REF_COMMIT above, the current one below."""
import io, subprocess, sys, yaml, numpy as np
from pathlib import Path
from PIL import Image
G = Path(__file__).resolve().parents[3]; ref, out = sys.argv[1:3]
S = {s["image"]: s for s in yaml.safe_load((G / "data/world/people_sprites.yaml").read_text())["sprites"]}
V = {v["id"]: v.get("panorama") for v in yaml.safe_load((G / "data/world/viewpoints.yaml").read_text())["viewpoints"]}
cols = []
for name in sys.argv[3:]:
    s = S[name]; P = Image.open(G / "art_src/painted" / f"{V[s['vp']]}.jpg").convert("RGB"); W, H = P.size; ppd = W / 360
    wd, hd = s["width_deg"], s["height_deg"]; ch = hd * 1.7; cw = max(wd * 2.2, ch * 0.75)
    x0 = int((s["yaw"] - cw / 2) * ppd) % W; y0 = max(0, int((90 - s["pitch"] - ch / 2) * ppd))
    crop = Image.fromarray(np.roll(np.asarray(P), -x0, axis=1)[y0:y0 + int(ch * ppd), :int(cw * ppd)])
    pair = []
    for src in ("old", "new"):
        if src == "old":
            b = subprocess.run(["git", "-C", str(G), "show", f"{ref}:game/assets/people/{name}.png"], capture_output=True).stdout
            sp = Image.open(io.BytesIO(b)).convert("RGBA")
        else:
            sp = Image.open(G / "assets/people" / f"{name}.png").convert("RGBA")
        sp = sp.resize((max(1, int(wd * ppd)), max(1, int(hd * ppd))), Image.LANCZOS)
        c = crop.copy(); c.paste(sp, (int((cw - wd) / 2 * ppd), int((90 - s["pitch"] - hd / 2) * ppd) - y0), sp)
        k = 380 / c.size[1]; pair.append(c.resize((int(c.size[0] * k), 380), Image.LANCZOS))
    col = Image.new("RGB", (max(p.size[0] for p in pair), 770), (40, 36, 34)); col.paste(pair[0], (0, 0)); col.paste(pair[1], (0, 390))
    cols.append(col)
Wt = sum(c.size[0] for c in cols) + 10 * (len(cols) - 1); o = Image.new("RGB", (Wt, 770), (40, 36, 34)); x = 0
for c in cols:
    o.paste(c, (x, 0)); x += c.size[0] + 10
o.save(out, quality=88); print(out)
