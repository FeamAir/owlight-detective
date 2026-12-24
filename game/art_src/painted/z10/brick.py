# brick.py: a flat brick wall seen straight on, running bond (bw × bh px, mortar m), per-brick colour and wear,
# soot from above. brickwall(H, W, colour BGR, bw, bh, m, seed, y0, x0) -> float32 BGR.
import numpy as np, cv2
def brickwall(H, W, col, bw=230, bh=76, m=9, seed=1, y0=0, x0=0, mortar=(88, 96, 104)):
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); yy += y0; xx += x0
    row = np.floor(yy / bh); off = (row % 2) * bw / 2; colx = np.floor((xx + off) / bw)
    u = (xx + off) - colx * bw; v = yy - row * bh
    jit = lambda s: cv2.GaussianBlur(rng.normal(0, 1, (H, W)).astype(np.float32), (0, 0), s)
    mj = m * (1 + 0.35 * jit(6) / (np.abs(jit(6)).max() + 1e-6))
    inb = ((u > mj / 2) & (u < bw - mj / 2) & (v > mj / 2) & (v < bh - mj / 2)).astype(np.float32)
    inb = cv2.GaussianBlur(inb, (0, 0), 1.0)
    h = (np.sin(row * 12.9898 + colx * 78.233) * 43758.5453) % 1.0
    tone = (0.82 + 0.3 * h)[..., None]
    n = jit(1.0); n /= np.abs(n).max() + 1e-6; n2 = jit(8); n2 /= np.abs(n2).max() + 1e-6
    br = np.asarray(col, np.float32) * tone * (1 + 0.10 * n[..., None] + 0.08 * n2[..., None])
    edge = np.clip(np.minimum(np.minimum(u, bw - u), np.minimum(v, bh - v)) / 6, 0, 1)[..., None]
    br = br * (0.85 + 0.15 * edge)
    mo = np.asarray(mortar, np.float32) * (1 + 0.15 * n[..., None])
    o = mo * (1 - inb[..., None]) + br * inb[..., None]
    return o * (1 - 0.35 * np.clip(1 - yy / (H * 0.6), 0, 1) ** 2)[..., None]   # soot under the ceiling
