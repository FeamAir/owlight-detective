"""touch5.py — small hand fixes on a 4096 panorama.

  fill  PAINT GEO.npz OUT SPEC DX DY [feather=2]
        Cover SPEC with the paint copied from DX, DY pixels away (wall continues under an invented thing).
  blk   PAINT BLK GEO.npz OUT SPEC tint=r,g,b [gain=1] [contrast=1] [grain=4] [dil=1]
        Put the blockout's own shape back (exact place and silhouette) recoloured: luminance of the blockout,
        times a material colour, with a little grain — for small objects the painting lost or invented.

SPEC: comma list of geo keys (o_ prefix optional, ':N' dilates by N px) or box:yaw0:yaw1:pitch0:pitch1 (degrees).
"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

W, H = 4096, 2048


def load(p):
    return np.asarray(Image.open(p).convert('RGB').resize((W, H), Image.LANCZOS), np.float32)


def spec_mask(z, spec):
    m = np.zeros((H, W), bool)
    for s in spec.split(','):
        if s.startswith('box:'):
            y0, y1, p0, p1 = map(float, s[4:].split(':'))
            x0 = int((0.5 + y0 / 360) * W); x1 = int((0.5 + y1 / 360) * W)
            r0 = int((0.5 - max(p0, p1) / 180) * H); r1 = int((0.5 - min(p0, p1) / 180) * H)
            m[r0:r1, x0:x1] = True
            continue
        k, _, d = s.partition(':')
        a = z[k if k.startswith('o_') else 'o_' + k]
        if a.shape != (H, W):
            a = np.asarray(Image.fromarray(a.astype(np.uint8) * 255).resize((W, H), Image.NEAREST)) > 127
        if d:
            a = nd.binary_dilation(a, iterations=int(d))
        m |= a
    return m


def main():
    mode = sys.argv[1]
    if mode == 'fill':
        paint, geo, out, spec, dx, dy = sys.argv[2:8]
        fe = float(sys.argv[8]) if len(sys.argv) > 8 else 2.0
        A = load(paint); z = np.load(geo)
        m = spec_mask(z, spec)
        S = np.roll(A, (-int(dy), -int(dx)), (0, 1))
        ring = nd.binary_dilation(m, iterations=12) & ~nd.binary_dilation(m, iterations=3)
        S = S + (A[ring].mean(0) - S[ring].mean(0))      # match the surrounding tone
        mf = nd.gaussian_filter(m.astype(np.float32), fe)[..., None]
        O = A * (1 - mf) + S * mf
    else:
        paint, blk, geo, out, spec = sys.argv[2:7]
        kw = dict(a.split('=', 1) for a in sys.argv[7:])
        A = load(paint); B = load(blk); z = np.load(geo)
        m = spec_mask(z, spec)
        if int(kw.get('dil', 1)):
            m = nd.binary_dilation(m, iterations=int(kw.get('dil', 1)))
        tint = np.array([float(x) for x in kw.get('tint', '1,1,1').split(',')], np.float32)
        L = B.mean(-1)
        Lm = L[m].mean() if m.any() else 1
        L2 = Lm + (L - Lm) * float(kw.get('contrast', 1.0))
        rng = np.random.default_rng(int(kw.get('seed', 3)))
        gr = nd.gaussian_filter(rng.normal(0, 1, (H, W)), 0.7) * float(kw.get('grain', 4))
        C = (L2 * float(kw.get("gain", 1.0)) + gr)[..., None] * tint
        mf = nd.gaussian_filter(m.astype(np.float32), 0.6)[..., None]
        O = A * (1 - mf) + C * mf
    Image.fromarray(np.clip(O, 0, 255).astype(np.uint8)).save(out)
    print(mode, '->', out)


if __name__ == '__main__':
    main()
