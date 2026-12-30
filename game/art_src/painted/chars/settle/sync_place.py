# sprite_base.json made to agree with people_sprites.yaml: base + <VP>_sprite_place.json override == the current entry
import json, yaml
from pathlib import Path
G = Path('/tmp/claude-0/s/765200107827/scratchpad/wt12/game'); PA = G / 'art_src/painted'
SP = yaml.safe_load((G / 'data/world/people_sprites.yaml').read_text())['sprites']
bp = PA / 'masks/sprite_base.json'; base = json.loads(bp.read_text())
for s in SP:
    k = s['image']; f = PA / f"{s['vp']}_sprite_place.json"
    ov = (json.loads(f.read_text()) if f.exists() else {}).get(k)
    if k not in base and not ov: continue          # sprite_place takes the entry itself as the base
    o = ov or {}; sc = float(o.get('scale', 1.0)); raw = PA / 'masks' / f'{k}.raw.png'
    b = {'yaw': (s['yaw'] - float(o.get('dyaw', 0))) % 360, 'pitch': s['pitch'] - float(o.get('dpitch', 0)),
         'stamp': raw.stat().st_mtime if raw.exists() else 0, 'w': s['width_deg'] / sc, 'h': s['height_deg'] / sc}
    if s.get('dist') is not None: b['dist'] = s['dist'] * sc
    if base.get(k) != b: print('base', k, base.get(k), '->', {x: round(v, 3) for x, v in b.items()})
    base[k] = b
bp.write_text(json.dumps(base, indent=1))
