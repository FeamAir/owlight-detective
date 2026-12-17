"""glass5.py PAINT GEO.npz OUT [art.png] — the chapel's leaded window (spec 6.8a, LL-2) drawn onto VP-CHAP-1.

The window: north wall, centre (9, 3.6, -131.57), 1.4 x 2.2 m. The top 1.0 m repeats the hall painting's composition
(canvas fractions u from the left, v from the top): full moon (0.22, 0.14), owl on a post with its eye at (0.61, 0.31),
horizon 0.58, grass below; under it the post and the grass go on in lead lines. Plain glass only (no colour: the stars
and the lead line of the puzzle are layers, not painted here).
"""
import math
import sys
sys.path.insert(0, '/home/user/owlight-detective/game/tools')
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
import pano_geom as pg

PX = 500                      # pixels per metre on the glass
GW, GH = 1.4, 2.2
CX, CY, CZ = 9.0, 3.6, -131.57


def art(seed=7):
    """The window as seen from inside against daylight, 700 x 1100 px (top = top of the window)."""
    rng = np.random.default_rng(seed)
    W, H = int(GW * PX), int(GH * PX)
    comp_h = PX * 1.0
    hz = 0.58 * comp_h
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    # base light through the glass: sky pale grey-green, graded darker to the top (grisaille wash); grass darker
    sky = np.stack([150 + 55 * (yy / hz), 156 + 54 * (yy / hz), 150 + 48 * (yy / hz)], -1)
    grass = np.stack([124 + 0 * yy, 128 + 0 * yy, 116 + 0 * yy], -1)
    A = np.where((yy < hz)[..., None], sky, grass)
    # lower part: the landscape continues a little lighter towards the bottom
    low = yy > comp_h
    A[low] = A[low] * (1.0 + 0.12 * ((yy[low] - comp_h) / (H - comp_h)))[:, None]
    # glass texture: each pane a slightly different tint, seeds and streaks
    noise = nd.gaussian_filter(rng.normal(0, 1, (H, W)), 6) * 6 + nd.gaussian_filter(rng.normal(0, 1, (H, W)), 1.2) * 3
    A += noise[..., None]
    img = Image.fromarray(np.clip(A, 0, 255).astype(np.uint8))
    d = ImageDraw.Draw(img)
    # grisaille: soft cloud bands in the sky, grass strokes below the horizon
    for k in range(9):
        y0 = rng.uniform(0.08, 0.5) * comp_h; x0 = rng.uniform(-50, W)
        d.ellipse([x0, y0, x0 + rng.uniform(120, 260), y0 + rng.uniform(10, 24)], fill=(140, 146, 140))
    for k in range(900):
        x0 = rng.uniform(0, W); y0 = rng.uniform(hz + 6, H)
        ln = rng.uniform(10, 34); a = rng.uniform(-0.35, 0.35)
        c = int(rng.uniform(86, 112))
        d.line([x0, y0, x0 + ln * math.sin(a), y0 - ln * math.cos(a)], fill=(c, c + 8, c - 6), width=2)
    img = img.filter(ImageFilter.GaussianBlur(0.8))
    d = ImageDraw.Draw(img)
    # the moon: full, pale
    mx, my, mr = 0.22 * W, 0.14 * comp_h, 54
    d.ellipse([mx - mr, my - mr, mx + mr, my + mr], fill=(232, 230, 214))
    for k in range(6):
        a = rng.uniform(0, 6.28); r = rng.uniform(5, 30); s = rng.uniform(8, 16)
        d.ellipse([mx + r * math.cos(a) - s, my + r * math.sin(a) - s, mx + r * math.cos(a) + s, my + r * math.sin(a) + s], fill=(214, 212, 196))
    # the post (continues to the bottom of the window) and the owl
    ex, ey = 0.61 * W, 0.31 * comp_h
    px0, px1 = ex - 12, ex + 26
    d.rectangle([px0, ey + 95, px1, H], fill=(84, 76, 66))
    d.line([px0 + 9, ey + 110, px0 + 9, H], fill=(70, 63, 55), width=3)
    body = [ex - 40, ey + 2, ex + 48, ey + 104]
    d.ellipse(body, fill=(96, 82, 66))
    d.ellipse([ex - 32, ey - 32, ex + 38, ey + 30], fill=(104, 90, 72))                    # head
    d.polygon([(ex - 26, ey - 22), (ex - 24, ey - 40), (ex - 12, ey - 28)], fill=(96, 82, 66))   # short ear tufts
    d.polygon([(ex + 32, ey - 22), (ex + 30, ey - 40), (ex + 18, ey - 28)], fill=(96, 82, 66))
    d.ellipse([ex - 22, ey - 16, ex + 28, ey + 22], fill=(150, 140, 120))                  # facial disc
    for sx in (0.0, 22.0):                                                                  # eyes; (ex, ey) = left eye
        d.ellipse([ex + sx - 7, ey - 7, ex + sx + 7, ey + 7], fill=(226, 214, 160))
        d.ellipse([ex + sx - 3, ey - 3, ex + sx + 3, ey + 3], fill=(40, 34, 28))
    d.polygon([(ex + 11, ey + 6), (ex + 7, ey + 14), (ex + 15, ey + 14)], fill=(60, 52, 44))
    for k in range(5):                                                                      # breast feathers
        yb = ey + 40 + k * 11
        d.arc([ex - 24, yb - 8, ex + 32, yb + 8], 20, 160, fill=(80, 68, 56), width=2)
    # lead cames: frame, horizon, composition edge, panes around moon, owl and post, irregular pane network
    lead = (34, 34, 38)
    lw = 5
    d.rectangle([0, 0, W - 1, H - 1], outline=lead, width=lw + 4)
    d.line([0, hz, W, hz], fill=lead, width=lw)
    d.line([0, comp_h, W, comp_h], fill=lead, width=lw)
    d.ellipse([mx - mr, my - mr, mx + mr, my + mr], outline=lead, width=lw)
    d.ellipse(body, outline=lead, width=lw - 1)
    d.ellipse([ex - 32, ey - 32, ex + 38, ey + 30], outline=lead, width=lw - 1)
    d.line([px0, ey + 100, px0, H], fill=lead, width=lw); d.line([px1, ey + 100, px1, H], fill=lead, width=lw)
    # sky panes: a few gently curved cames that avoid the moon and the owl
    for (x0, y0, x1, y1) in [(0, 0.32 * comp_h, mx - mr - 10, 0.36 * comp_h), (mx + mr + 6, 0.22 * comp_h, ex - 46, 0.26 * comp_h),
                             (ex + 52, 0.2 * comp_h, W, 0.17 * comp_h), (mx + 4, my + mr + 4, mx + 30, hz),
                             (ex + 50, 0.42 * comp_h, W, 0.47 * comp_h), (0.38 * W, 0, 0.36 * W, 0.22 * comp_h)]:
        d.line([x0, y0, (x0 + x1) / 2, (y0 + y1) / 2 + 6, x1, y1], fill=lead, width=lw - 1, joint='curve')
    # grass panes and the lower landscape: rolling lines of meadow, a few cames
    for k, yv in enumerate([0.75, 0.92, 1.25, 1.55, 1.85]):
        y0 = yv * comp_h
        pts = [(x, y0 + 14 * math.sin(x / 90.0 + k)) for x in range(0, W + 20, 20)]
        pts = [(x, y) for (x, y) in pts if not (px0 - 4 < x < px1 + 4)] if yv > 0.62 else pts
        segs = [[]]
        for p in pts:
            if segs[-1] and p[0] - segs[-1][-1][0] > 25:
                segs.append([])
            segs[-1].append(p)
        for sgm in segs:
            if len(sgm) > 1:
                d.line(sgm, fill=lead, width=lw - 1)
    # iron saddle bars across the whole window every ~0.44 m
    for yb in np.arange(0.44, GH, 0.44):
        d.line([0, yb * PX, W, yb * PX], fill=(28, 28, 30), width=4)
    # every pane its own piece of glass: a slight shift in brightness and tint
    a = np.asarray(img, np.float32)
    lead_px = a.mean(-1) < 46
    lab, n = nd.label(~lead_px)
    f = rng.uniform(0.9, 1.1, n + 1); tr = rng.uniform(-5, 5, n + 1)
    a = a * f[lab][..., None] + tr[lab][..., None] * np.array([1.0, 0.6, -0.4])
    a[lead_px] = np.asarray(img, np.float32)[lead_px]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def main():
    paint, geo, out = sys.argv[1:4]
    G = art() if len(sys.argv) < 5 else Image.open(sys.argv[4]).convert('RGB')
    if len(sys.argv) >= 5 and sys.argv[4].endswith('.save'):
        pass
    A = np.asarray(Image.open(paint).convert('RGB').resize((4096, 2048), Image.LANCZOS), np.float32).copy()
    H, W = A.shape[:2]
    g = pg.load('VP-CHAP-1', W, scene='house', pass_dir=Path('qapass'))
    D = pg.world_from_local(pg.local_dirs(W), g.heading).astype(np.float64)
    eye = np.asarray(g.eye, np.float64)
    t = (CZ - eye[2]) / np.where(np.abs(D[..., 2]) < 1e-6, -1e-6, D[..., 2])
    X = eye[0] + t * D[..., 0]; Y = eye[1] + t * D[..., 1]
    lx = X - (CX - GW / 2); ly = (CY + GH / 2) - Y          # metres from the window's top-left
    z = np.load(geo)
    near = z['o_chap_glass'] if 'o_chap_glass' in z.files else np.zeros((H, W), bool)
    near = nd.binary_dilation(near, iterations=6)
    inside = (t > 0) & (lx >= 0) & (lx <= GW) & (ly >= 0) & (ly <= GH) & near
    Ga = np.asarray(G, np.float32)
    # supersample 3x3 inside each pixel's footprint for clean lead lines
    acc = np.zeros((int(inside.sum()), 3)); n = 0
    fx = np.gradient(lx, axis=1)[inside]; fy = np.gradient(ly, axis=0)[inside]
    for oy in (-1 / 3, 0, 1 / 3):
        for ox in (-1 / 3, 0, 1 / 3):
            u = (lx[inside] + ox * fx) * PX; v = (ly[inside] + oy * fy) * PX
            acc += np.stack([nd.map_coordinates(Ga[..., c], [v, u], order=1, mode='nearest') for c in range(3)], -1); n += 1
    A[inside] = acc / n
    # the stone reveal 8 cm around the glass: darker stone
    rim = (t > 0) & near & ~inside & (lx > -0.12) & (lx < GW + 0.12) & (ly > -0.12) & (ly < GH + 0.12)
    A[rim] = A[rim] * 0.55 + np.array([120, 116, 108]) * 0.2
    Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(out)
    G.save(Path(out).with_name('glass_art.png'))
    print('glass ->', out, int(inside.sum()), 'px')


if __name__ == '__main__':
    main()
