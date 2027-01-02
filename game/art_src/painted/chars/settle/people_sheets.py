#!/usr/bin/env python3
"""people_sheets.py — every people placement (data/people/npcs.yaml × the sprites at its anchor) as the player sees it
on the phone (gameview: the game's projection, vfov 75°, 2340×1080 frame, camera turned to the figure), one labelled
tile each, into chars/all_people_check/sheet_NN.jpg; plus the extra painted sprites no placement names.
  --before DIR YAML   also a before/after sheet (old sprites + old people_sprites.yaml) of the listed sprites: --ba a,b,c
"""
import sys, yaml, argparse, numpy as np
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, str(Path(__file__).parent)); import gameview as gv
G = gv.G; OUT = G / 'art_src/painted/chars/all_people_check'
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf', 18)
TW, TH = 780, 360

def cam(s):
    return s['yaw'], max(-25.0, min(5.0, (s['pitch']) * 0.6))

def shot(imgs, label, scale=1/3):
    s = gv.sprites()[imgs[0]]; y, p = cam(s)
    im = Image.fromarray(gv.view(s['vp'], y, p, imgs, scale))
    d = ImageDraw.Draw(im); d.rectangle([0, 0, im.width, 24], fill=(0, 0, 0)); d.text((6, 2), label, fill=(255, 230, 80), font=F)
    return im

def sheet(tiles, path, cols=3):
    rows = (len(tiles) + cols - 1) // cols
    S = Image.new('RGB', (cols * (TW + 6), rows * (TH + 6)), (20, 20, 20))
    for i, t in enumerate(tiles): S.paste(t.resize((TW, TH)), ((i % cols) * (TW + 6), (i // cols) * (TH + 6)))
    S.save(path, quality=86)

def placements():
    N = yaml.safe_load((G / 'data/people/npcs.yaml').read_text())
    byA = {}
    for s in gv.sprites().values(): byA.setdefault(s['anchor'], []).append(s['image'])
    out, used = [], set()
    for nv in N['npcs']:
        nid = nv['id']
        for p in nv.get('placements', []):
            imgs = byA.get(p.get('anchor')) or []
            byvp = {}
            for i in imgs: byvp.setdefault(gv.sprites()[i]['vp'], []).append(i)
            for vp, ii in byvp.items():
                out.append((f"{p['id']} ({nid.lower()}) — {', '.join(ii)}", ii)); used.update(ii)
    for i in gv.sprites():
        if i not in used and not i.startswith('car_'): out.append((f"(no placement: zone logic) — {i}", [i]))
    return out

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('--before'); ap.add_argument('--before-yaml'); ap.add_argument('--ba', default='')
    a = ap.parse_args()
    if a.ba:
        cur = dict(gv.sprites()); old = {s['image']: s for s in yaml.safe_load(Path(a.before_yaml).read_text())['sprites']}
        tiles = []
        for n in a.ba.split(','):
            gv._SP = old; b = gv.view(old[n]['vp'], *cam(cur[n]), [n], 1/3, sprite_dir=a.before)
            gv._SP = cur; c = gv.view(cur[n]['vp'], *cam(cur[n]), [n], 1/3)
            for im, lab in ((b, 'было'), (c, 'стало')):
                t = Image.fromarray(im); d = ImageDraw.Draw(t); d.rectangle([0, 0, t.width, 24], fill=(0, 0, 0))
                d.text((6, 2), f'{n} — {lab}', fill=(255, 230, 80), font=F); tiles.append(t)
        sheet(tiles, OUT / 'before_after_r6.jpg', cols=2); print('before/after:', len(tiles) // 2)
    else:
        P = placements(); print(len(P), 'tiles')
        for k in range(0, len(P), 12):
            sheet([shot(ii, lab) for lab, ii in P[k:k + 12]], OUT / f'sheet_{k // 12 + 1:02d}.jpg')
