#!/usr/bin/env python3
"""gameview.py — a placement as the player sees it on the phone: the painted panorama through the game's projection
(tools/pano_view.py: Pannini, vfov 75°, 2340×1080, the viewpoint's own projection mode) with the people sprites of
that moment drawn over it in their angular boxes (people_sprites.yaml, linear in angle like figure_check.place).

  view(vp, cam_yaw, cam_pitch, images, scale=0.5) → RGB uint8 array
  python3 gameview.py VP-HALL-1 71 -8 veronica_stairs@VP-HALL-1 [more sprites] --out shot.jpg
"""
import sys, argparse, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
G = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(G / 'tools'))
import pano_view as pv

_SP = None; _PANO = {}
def sprites():
    global _SP
    if _SP is None:
        _SP = {s['image']: s for s in yaml.safe_load((G / 'data/world/people_sprites.yaml').read_text())['sprites']}
    return _SP

def pano_of(vp):
    if vp not in _PANO:
        name = {v['id']: v['panorama'] for v in yaml.safe_load((G / 'data/world/viewpoints.yaml').read_text())['viewpoints']}[vp]
        _PANO[vp] = np.asarray(Image.open(G / 'assets/pano' / f'{name}.jpg').convert('RGB'), np.float32)
    return _PANO[vp]

def view(vp, cam_yaw, cam_pitch, images, scale=0.5, sprite_dir=None, vfov=None, geo=None):
    """vfov: a zoomed look (default the game's 75°); geo: {image: sprite dict} overrides for sprites not yet in the yaml."""
    m = pv.mode_of(vp)
    dirs = pv.view_dirs(cam_yaw, cam_pitch, scale=scale, mode=m, vfov=vfov or pv.VFOV)
    img = pv.sample(pano_of(vp), dirs).astype(np.float32)
    ex, ey = pv.eq_coords(dirs, 3600)              # 0.1° units
    yaw = ex / 10.0 - 180.0; pitch = 90.0 - ey / 10.0
    for n in images:
        s = (geo or {}).get(n) or sprites()[n]
        A = np.asarray(Image.open(Path(sprite_dir or G / 'assets/people') / f'{n}.png').convert('RGBA'), np.float32)
        dy = (yaw - s['yaw'] + 180.0) % 360.0 - 180.0
        u = (dy / s['width_deg'] + 0.5) * A.shape[1] - 0.5
        v = (0.5 - (pitch - s['pitch']) / s['height_deg']) * A.shape[0] - 0.5
        # the sprite is seen smaller than its canvas: pre-shrink so the sample is not aliased (like the mipmaps)
        spx = A.shape[0] / max(1.0, float(((u > 0) & (u < A.shape[1]) & (v > 0) & (v < A.shape[0])).sum(0).max()))
        if spx > 1.5:
            k = 1.0 / spx; A2 = cv2.resize(A, (max(2, int(A.shape[1] * k)), max(2, int(A.shape[0] * k))), interpolation=cv2.INTER_AREA)
            u = (u + 0.5) * k - 0.5; v = (v + 0.5) * k - 0.5; A = A2
        pre = A.copy(); pre[..., :3] *= pre[..., 3:] / 255.0
        S = cv2.remap(pre, u.astype(np.float32), v.astype(np.float32), cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=0)
        a = S[..., 3:] / 255.0
        img = S[..., :3] + img * (1 - a)
    return np.clip(img, 0, 255).astype(np.uint8)

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('vp'); ap.add_argument('yaw', type=float); ap.add_argument('pitch', type=float)
    ap.add_argument('images', nargs='*'); ap.add_argument('--out', default='shot.jpg'); ap.add_argument('--scale', type=float, default=0.5)
    a = ap.parse_args()
    Image.fromarray(view(a.vp, a.yaw, a.pitch, a.images, a.scale)).save(a.out, quality=90)
