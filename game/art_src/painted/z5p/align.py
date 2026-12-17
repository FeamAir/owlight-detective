"""align.py RENDER PAINTED — best scale+shift of PAINTED onto RENDER (edge correlation). Prints s, dx, dy, score."""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
def edges(im, W=480):
    a = np.asarray(im.convert('L').resize((W, W * im.height // im.width), Image.LANCZOS), np.float32)
    e = np.hypot(ndimage.sobel(a, 0), ndimage.sobel(a, 1)); e = ndimage.gaussian_filter(e, 1.5)
    return (e - e.mean()) / (e.std() + 1e-6)
def fit(r, p):
    R = Image.open(r).convert('RGB').resize((1600, 720)); P = Image.open(p).convert('RGB').resize((1600, 720))
    er = edges(R); h, w = er.shape; best = None
    for s in np.arange(0.80, 1.25, 0.01):
        sw, sh = int(round(1600 * s)), int(round(720 * s))
        Ps = P.resize((sw, sh), Image.LANCZOS)
        ep = edges(Ps, int(round(480 * s)))
        # correlate er with ep for shifts (pad)
        H2, W2 = h + ep.shape[0], w + ep.shape[1]
        F = np.fft.rfft2(er, (H2, W2)) * np.conj(np.fft.rfft2(ep, (H2, W2)))
        c = np.fft.irfft2(F, (H2, W2))
        # overlap-normalise roughly
        i = np.unravel_index(np.argmax(c), c.shape); sc = c[i] / (h * w)
        dy = i[0] if i[0] < H2 // 2 else i[0] - H2; dx = i[1] if i[1] < W2 // 2 else i[1] - W2
        if best is None or sc > best[0]: best = (sc, s, dx * 1600 / 480, dy * 1600 / 480)
    return best
if __name__ == '__main__':
    sc, s, dx, dy = fit(sys.argv[1], sys.argv[2]); print(f"s={s:.2f} dx={dx:.0f} dy={dy:.0f} score={sc:.3f}")
