"""padk.py prep RENDER OUT.png         — pad the close-up render (1600x720) to 2000x900 with blurred edge extension
   padk.py fit RENDER PAINTED OUT.jpg   — align the painted padded frame to the padded render (scale+shift), crop 1600x720"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
PX, PY = 200, 90
def padded(r):
    a = np.asarray(Image.open(r).convert('RGB').resize((1600, 720)), np.float32)
    p = np.pad(a, ((PY, PY), (PX, PX), (0, 0)), mode='edge')
    b = ndimage.gaussian_filter(p, (25, 25, 0))
    m = np.zeros(p.shape[:2], np.float32); m[PY:-PY, PX:-PX] = 1; m = ndimage.gaussian_filter(m, 6)[..., None]
    return p * m + b * (1 - m)
def edges(a, W=500):
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert('L')
    g = np.asarray(im.resize((W, W * im.height // im.width), Image.LANCZOS), np.float32)
    e = ndimage.gaussian_filter(np.hypot(ndimage.sobel(g, 0), ndimage.sobel(g, 1)), 1.5)
    return (e - e.mean()) / (e.std() + 1e-6)
if sys.argv[1] == 'prep':
    Image.fromarray(np.clip(padded(sys.argv[2]), 0, 255).astype(np.uint8)).save(sys.argv[3])
else:
    R = np.asarray(Image.open(sys.argv[2]).convert('RGB').resize((1600, 720)), np.float32)
    P = Image.open(sys.argv[3]).convert('RGB').resize((2000, 900), Image.LANCZOS)
    er = edges(R, 400); h, w = er.shape; k = 400 / 1600; best = None
    for s in np.arange(0.85, 1.20, 0.01):
        Ps = np.asarray(P.resize((round(2000 * s), round(900 * s)), Image.LANCZOS), np.float32)
        ep = edges(Ps, round(500 * s))
        H2, W2 = h + ep.shape[0], w + ep.shape[1]
        c = np.fft.irfft2(np.fft.rfft2(er, (H2, W2)) * np.conj(np.fft.rfft2(ep, (H2, W2))), (H2, W2))
        i = np.unravel_index(np.argmax(c), c.shape)
        dy = i[0] if i[0] < H2 // 2 else i[0] - H2; dx = i[1] if i[1] < W2 // 2 else i[1] - W2
        if best is None or c[i] > best[0]: best = (c[i], s, dx / k, dy / k)
    _, s, dx, dy = best
    print(f"s={s:.2f} dx={dx:.0f} dy={dy:.0f}")
    Ps = P.resize((round(2000 * s), round(900 * s)), Image.LANCZOS)
    C = Image.new('RGB', (1600, 720)); C.paste(Ps, (int(round(dx)), int(round(dy))))
    ok = dx <= 0 and dy <= 0 and dx + Ps.width >= 1600 and dy + Ps.height >= 720
    print("covers frame" if ok else "DOES NOT COVER FRAME")
    C.save(sys.argv[4], quality=92)
    Image.blend(Image.fromarray(R.astype(np.uint8)), C, 0.5).save(sys.argv[4].replace('.jpg', '_blend.jpg'))
