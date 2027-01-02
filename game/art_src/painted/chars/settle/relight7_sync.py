#!/usr/bin/env python3
"""relight7_sync.py — after relight7.py grew the canvases (cast shadows, glow): each sprite's box in
people_sprites.yaml grows by exactly the added pixels on each side, so the figure stays where it was
(width_deg += (l+r)/ppx, height_deg += (t+b)/ppy, yaw += (r-l)/2/ppx, pitch -= (b-t)/2/ppy), px is set to the
asset's real size for every sprite, then masks/sprite_base.json is made to agree (base + <VP>_sprite_place.json
override == the entry). Run once per relight7 run; synced pads are marked."""
import sys, json, re
from pathlib import Path
from PIL import Image
G = Path(__file__).resolve().parents[4]; PA = G / 'art_src/painted'
sys.path.insert(0, str(G / 'tools')); import sprite_match as sm, yaml
pp = Path(__file__).with_name('relight7_pads.json'); pads = json.loads(pp.read_text())
yp = G / 'data/world/people_sprites.yaml'; txt = yp.read_text()
doc = yaml.safe_load(txt); SP = doc['sprites']


def put(seg, key, val):
    return re.sub(r"(\n  %s: )[-0-9.]+" % key, lambda m: m.group(1) + str(val), seg, 1)


for s in SP:
    k = s['image']; i = txt.index(f"  image: {k}\n"); j = txt.find('\n- ', i); j = len(txt) if j < 0 else j
    seg = txt[i:j]
    p = pads.get(k)
    if p and not p.get('synced'):
        ppx, ppy = p['w_px'] / s['width_deg'], p['h_px'] / s['height_deg']
        s['yaw'] = round(s['yaw'] + (p['r'] - p['l']) / 2 / ppx, 2)
        s['pitch'] = round(s['pitch'] - (p['b'] - p['t']) / 2 / ppy, 2)
        s['width_deg'] = round(s['width_deg'] + (p['l'] + p['r']) / ppx, 2)
        s['height_deg'] = round(s['height_deg'] + (p['t'] + p['b']) / ppy, 2)
        for key in ('yaw', 'pitch', 'width_deg', 'height_deg'): seg = put(seg, key, s[key])
        p['synced'] = True
    w, h = Image.open(G / 'assets/people' / f'{k}.png').size
    seg2 = re.sub(r"\n  px:\n  - \d+\n  - \d+", f"\n  px:\n  - {w}\n  - {h}", seg, 1)
    if seg2 == seg and s.get('px') != [w, h] and 'px:' not in seg: seg2 = seg + f"\n  px:\n  - {w}\n  - {h}"
    txt = txt[:i] + seg2 + txt[j:]
yp.write_text(txt)
pp.write_text(json.dumps(pads, indent=1) + '\n')
bp = PA / 'masks/sprite_base.json'; base = json.loads(bp.read_text())
for s in SP:
    k = s['image']; f = PA / f"{s['vp']}_sprite_place.json"
    ov = (json.loads(f.read_text()) if f.exists() else {}).get(k)
    if k not in base and not ov: continue
    o = ov or {}; sc = float(o.get('scale', 1.0)); raw = PA / 'masks' / f'{k}.raw.png'
    b = {'yaw': (s['yaw'] - float(o.get('dyaw', 0))) % 360, 'pitch': s['pitch'] - float(o.get('dpitch', 0)),
         'stamp': sm.raw_stamp(raw), 'w': s['width_deg'] / sc, 'h': s['height_deg'] / sc}
    if s.get('dist') is not None: b['dist'] = s['dist'] * sc
    base[k] = b
bp.write_text(json.dumps(base, indent=1))
