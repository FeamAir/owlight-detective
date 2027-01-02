#!/usr/bin/env python3
"""reshadow_sync.py — after reshadow.py padded canvases: the sprite's box grows down by exactly the added rows
(people_sprites.yaml height_deg += dh, pitch −= dh/2, so the figure stays where it was), then masks/sprite_base.json is
made to agree (base + <VP>_sprite_place.json override == the entry; stamps are content hashes). Run once per reshadow."""
import sys, json, re
from pathlib import Path
G = Path(__file__).resolve().parents[4]; PA = G / 'art_src/painted'
sys.path.insert(0, str(G / 'tools')); import sprite_match as sm, yaml
pads = json.loads(Path(__file__).with_name('reshadow_pads.json').read_text())
yp = G / 'data/world/people_sprites.yaml'; txt = yp.read_text()
doc = yaml.safe_load(txt); SP = doc['sprites']
for s in SP:
    p = pads.get(s['image'])
    if not p or p.get('synced'): continue
    dh = p['dh_deg']; newh = round(s['height_deg'] + dh, 2); newp = round(s['pitch'] - dh / 2, 2)
    # edit the text in place (keeps the file's comments and layout)
    blk = re.search(r"(  image: %s\n(?:  .*\n)*?)" % re.escape(s['image']), txt)
    i = txt.index(f"  image: {s['image']}\n"); j = txt.find('\n- ', i); j = len(txt) if j < 0 else j
    seg = txt[i:j]
    seg = re.sub(r"(\n  pitch: )[-0-9.]+", lambda m: m.group(1) + str(newp), seg, 1)
    seg = re.sub(r"(\n  height_deg: )[-0-9.]+", lambda m: m.group(1) + str(newh), seg, 1)
    txt = txt[:i] + seg + txt[j:]
    s['pitch'], s['height_deg'] = newp, newh; p['synced'] = True
yp.write_text(txt)
Path(__file__).with_name('reshadow_pads.json').write_text(json.dumps(pads, indent=1) + '\n')
bp = PA / 'masks/sprite_base.json'; base = json.loads(bp.read_text())
for s in SP:
    k = s['image']; f = PA / f"{s['vp']}_sprite_place.json"
    ov = (json.loads(f.read_text()) if f.exists() else {}).get(k)
    if k not in base and not ov: continue
    o = ov or {}; sc = float(o.get('scale', 1.0)); raw = PA / 'masks' / f'{k}.raw.png'
    b = {'yaw': (s['yaw'] - float(o.get('dyaw', 0))) % 360, 'pitch': s['pitch'] - float(o.get('dpitch', 0)),
         'stamp': sm.raw_stamp(raw), 'w': s['width_deg'] / sc, 'h': s['height_deg'] / sc}
    if s.get('dist') is not None: b['dist'] = s['dist'] * sc
    if base.get(k) != b: print('base', k, base.get(k), '->', b)
    base[k] = b
bp.write_text(json.dumps(base, indent=1))
