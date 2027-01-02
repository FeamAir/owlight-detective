#!/usr/bin/env python3
"""prep8.py — people round 8 places (review docs/qa/people-pasted-review-r2.md), written as <VP>_sprite_place.json
overrides on the render's own place (masks/sprite_base.json); run before relight7.py, then sprite_match.sprite_place().
  ida_lib       → the reading corner of the library (yaw ≈ 327°): sits in the corner chair behind the small desk of the
                  panorama, lit by its floor lamp; her head at the chair's top rail (pano y 1055 of 2048), her hands and
                  book on the desk top (y 1113); the sprite's own desk goes (relight7.json seat).
  martha_gal(_bell) → 0.35 m towards the camera: wholly in front of the gallery railing (the balusters no longer cross
                  her legs); ver_boud → 0.5 m from the door towards the camera.
Steps keep the real height (heights method: eye 1.55 m, d = 1.55 / tan|feet pitch|): scale = d / (d − step)."""
import json, math, sys
from pathlib import Path
import numpy as np
from PIL import Image
G = Path(__file__).resolve().parents[4]; PA = G / 'art_src/painted'
base = json.loads((PA / 'masks/sprite_base.json').read_text())
EYE = 1.55


def rows(n):
    a = np.asarray(Image.open(G / 'assets/people' / f'{n}.png').convert('RGBA'))[..., 3] > 230
    r = np.nonzero(a.any(1))[0]; return r.min(), r.max(), a.shape[0]


def ov_file(vp):
    f = PA / f'{vp}_sprite_place.json'
    return f, (json.loads(f.read_text()) if f.exists() else {})


def step(n, vp, dm, note):
    f, ov = ov_file(vp); o = ov.get(n, {}); b = base[n]
    k0 = float(o.get('scale', 1.0)); h = b['h'] * k0; pitch = b['pitch'] + float(o.get('dpitch', 0))
    top, bot, H = rows(n)
    feet = pitch + h / 2 - (bot + 1) / H * h
    d = EYE / math.tan(math.radians(-feet)); d2 = d - dm; k = d / d2
    feet2 = -math.degrees(math.atan(EYE / d2)); h2 = h * k
    pitch2 = feet2 - h2 / 2 + (bot + 1) / H * h2
    o = dict(o); o['scale'] = round(k0 * k, 4); o['dpitch'] = round(pitch2 - b['pitch'], 3); o.setdefault('dyaw', 0.0)
    ov[n] = o; ov['_note_r8_' + n.split('@')[0]] = note
    f.write_text(json.dumps(ov, indent=1, ensure_ascii=False) + '\n')
    top_p = pitch2 + h2 / 2 - top / H * h2
    print(f'{n}: d {d:.2f} → {d2:.2f} m, scale {k0:.3f} → {o["scale"]}, feet {feet:.2f} → {feet2:.2f}°, '
          f'height {EYE + d2 * math.tan(math.radians(top_p)):.2f} m')


def ida_corner():
    n, vp = 'ida_lib@VP-LIB-1', 'VP-LIB-1'; b = base[n]
    top, _, H = rows(n); W = 274
    PW, PH = 4096, 2048; ppd = PW / 360
    y_head, y_desk, desk_row, col_c, x_chair = 1055.0, 1113.0, 262, 136.0, 1674.0
    sc = (y_desk - y_head) / (desk_row - top)                       # pano px per sprite px
    h2, w2 = H * sc / ppd, W * sc / ppd
    yc = y_head + (H / 2 - top) * sc; pitch2 = (0.5 - yc / PH) * 180
    yaw_face = (x_chair / PW - 0.5) * 360
    yaw2 = yaw_face + (W / 2 - col_c) * sc / ppd
    k = h2 / b['h']
    f, ov = ov_file(vp)
    ov['_note'] = ('people r8 (02.01, artist 2): Ida sits in the reading corner — the chair behind the small desk under '
                   'the floor lamp (pano x 1674, the desk top at y 1113 of 2048), not in front of a painted box; '
                   'the old spot was a desk of the sprite itself seen straight on (review r2: «cardboard»).')
    ov[n] = {'dyaw': round((yaw2 - b['yaw'] + 180) % 360 - 180, 3), 'dpitch': round(pitch2 - b['pitch'], 3), 'scale': round(k, 4)}
    f.write_text(json.dumps(ov, indent=1, ensure_ascii=False) + '\n')
    print(f'{n}: yaw {yaw2 % 360:.2f}, pitch {pitch2:.2f}, {w2:.2f}×{h2:.2f}°, dist {b["dist"] / k:.1f} m')


if __name__ == '__main__':
    ida_corner()
    for n in ('martha_gal@VP-GAL-1', 'martha_gal_bell@VP-GAL-1'):
        step(n, 'VP-GAL-1', 0.35, 'people r8: 0.35 m towards the camera, wholly in front of the railing (review r2: the '
             'balusters crossed her legs while the handrail ran behind her back)')
    step('ver_boud@VP-BOUD-1', 'VP-BOUD-1', 0.5, 'people r8: 0.5 m off the door towards the camera (review r2: «glued to the door»)')
