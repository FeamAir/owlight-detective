#!/usr/bin/env python3
"""people_sheets.py [--suffix r7] — every people placement (data/people/npcs.yaml × the sprites at its anchor) as the player sees it
on the phone (gameview: the game's projection, vfov 75°, 2340×1080 frame, camera turned to the figure), one labelled
tile each, into chars/all_people_check/sheet_NN.jpg; plus the extra painted sprites no placement names.
  Round 7: the camera aims at the figure itself (its solid body in the asset, not the canvas, which now also holds
  the cast shadow) and each tile is zoomed so the figure is ≥ 1/4 of its height (the vfov is in the label; the
  phone's own vfov is 75°); plus 1:1 crops of the phone frame (2340×1080, vfov 75°) round every figure → crops_<suffix>/.
  --before DIR YAML   also a before/after sheet (old sprites + old people_sprites.yaml) of the listed sprites: --ba a,b,c
"""
import sys, yaml, argparse, numpy as np
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, str(Path(__file__).parent)); import gameview as gv
G = gv.G; OUT = G / 'art_src/painted/chars/all_people_check'
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf', 18)
TW, TH = 780, 360

def body(s):
    """(yaw, pitch of the centre, angular height) of the figure's solid body inside the sprite's box."""
    A = np.asarray(Image.open(G / 'assets/people' / f"{s['image']}.png").convert('RGBA'))[..., 3] > 230
    ys, xs = np.nonzero(A); h, w = A.shape
    cx, cy = (xs.min() + xs.max() + 1) / 2 / w, (ys.min() + ys.max() + 1) / 2 / h
    return (s['yaw'] - s['width_deg'] / 2 + cx * s['width_deg'], s['pitch'] + s['height_deg'] / 2 - cy * s['height_deg'],
            (ys.max() - ys.min() + 1) / h * s['height_deg'])

def cam(s):
    y, p, _ = body(s)
    return y, max(-40.0, min(10.0, p))

def zoom(s):
    return float(min(75.0, max(10.0, body(s)[2] * 2.3)))

def shot(imgs, label, scale=1/3):
    s = gv.sprites()[imgs[0]]; y, p = cam(s); vf = zoom(s)
    im = Image.fromarray(gv.view(s['vp'], y, p, imgs, scale, vfov=vf))
    d = ImageDraw.Draw(im); d.rectangle([0, 0, im.width, 24], fill=(0, 0, 0))
    d.text((6, 2), f"{label}  [vfov {vf:.0f}°]", fill=(255, 230, 80), font=F)
    return im

def crop(n, path):
    """1:1 pixels of the phone frame (vfov 75°, 2340×1080) round the figure."""
    s = gv.sprites()[n]; y, p = cam(s); _, _, hd = body(s)
    im = Image.fromarray(gv.view(s['vp'], y, p, [n], 1.0))
    fh = hd / 75.0 * im.height; ch = int(min(im.height, max(160, fh * 1.35))); cw = int(ch * 0.8)
    cx, cy = im.width // 2, im.height // 2
    box = (cx - cw // 2, max(0, cy - ch // 2), cx + cw // 2, min(im.height, cy - ch // 2 + ch))
    im.crop(box).save(path, quality=90)
    return im.crop(box)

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
    ap = argparse.ArgumentParser(); ap.add_argument('--suffix', default=''); ap.add_argument('--before'); ap.add_argument('--before-yaml'); ap.add_argument('--ba', default='')
    a = ap.parse_args()
    if a.ba:
        cur = dict(gv.sprites()); old = {s['image']: s for s in yaml.safe_load(Path(a.before_yaml).read_text())['sprites']}
        tiles = []
        for n in a.ba.split(','):
            gv._SP = cur; cc = cam(cur[n]); vf = zoom(cur[n])
            gv._SP = old; b = gv.view(old[n]['vp'], *cc, [n], 1/3, sprite_dir=a.before, vfov=vf)
            gv._SP = cur; c = gv.view(cur[n]['vp'], *cc, [n], 1/3, vfov=vf)
            for im, lab in ((b, 'было'), (c, 'стало')):
                t = Image.fromarray(im); d = ImageDraw.Draw(t); d.rectangle([0, 0, t.width, 24], fill=(0, 0, 0))
                d.text((6, 2), f'{n} — {lab}', fill=(255, 230, 80), font=F); tiles.append(t)
        sheet(tiles, OUT / f"before_after{'_' + a.suffix if a.suffix else ''}.jpg", cols=2); print('before/after:', len(tiles) // 2)
    else:
        P = placements(); print(len(P), 'tiles')
        for k in range(0, len(P), 12):
            sheet([shot(ii, lab) for lab, ii in P[k:k + 12]], OUT / f"sheet_{k // 12 + 1:02d}{'_' + a.suffix if a.suffix else ''}.jpg")
        if a.suffix:
            CD = OUT / f'crops_{a.suffix}'; CD.mkdir(exist_ok=True); cs = []
            for n in gv.sprites():
                if not n.startswith('car_'): cs.append((n, crop(n, CD / f'{n}.jpg')))
            print(len(cs), 'crops')
