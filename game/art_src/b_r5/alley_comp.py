# ALLEY-01 backing: lawn with leaves, a muddy path with ragged edges, the gravel drive with churned mud at the fork.
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
SRC = "/home/user/owlight-detective/game/art_src/b_r5/"
OUT = "/home/user/owlight-detective/game/assets/puzzles/"
W, H = 1600, 720
rng = np.random.default_rng(7)

def load(p):
    return np.asarray(Image.open(p).convert("RGB")).astype(np.float32) / 255

def noise(shape, sigma, seed):
    r = np.random.default_rng(seed).standard_normal(shape)
    n = gaussian_filter(r, sigma)
    return n / (n.std() + 1e-6)

def resize(a, w, h):
    return np.asarray(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).resize((w, h), Image.LANCZOS)).astype(np.float32) / 255

# --- lawn: one photo of the leaf-strewn lawn over the whole frame (overcast, damp)
lawn = resize(load(SRC + "lawn/00.png"), W, H) * 0.74
lum = lawn.mean(2, keepdims=True)
lawn = lum + (lawn - lum) * 0.72
lawn = lawn * (1 - 0.1 * np.clip(noise((H, W), 60, 2), -1.5, 1.5))[..., None]

# --- mud of the path: one crop of the photo (no tiling where the path is), wetter darker patches
mud = load(SRC + "mud/00.png")
mh, mw = mud.shape[:2]
mudf = np.zeros((H, W, 3), np.float32)
mudf[:, :] = mud[16:16 + H, :].mean(axis=(0, 1))
mudf[:, 400:400 + 760] = mud[16:16 + H, 260:260 + 760]
mudf[:, :400] = mud[16:16 + H, 0:400][:, ::-1] if False else mud[16:16 + H, 860:1260]
mudf[:, 1160:] = mud[16:16 + H, 0:440]
mudf = mudf * 0.9
wet = noise((H, W), 40, 3)[..., None]
mudf = mudf * (1.0 - 0.12 * np.clip(wet, 0, 2))

# --- gravel drive: finer stones, two crops joined by a soft irregular seam, wet and darker
dr = load(SRC + "drive/00.png")
dr = resize(dr, int(dr.shape[1] * 0.6), int(dr.shape[0] * 0.6))      # 835 x 451
drive = np.zeros((H, W, 3), np.float32)
s1 = dr[40:40 + 160]
s2 = dr[250:250 + 160]
strip = np.zeros((160, W, 3), np.float32)
strip[:, :835] = s1
strip[:, 780:] = s2[:, :820]
xs = np.arange(W)[None, :, None].astype(np.float32)
seam = 805 + noise((160,), 6, 21)[:, None, None] * 20
al = np.clip((xs - seam) / 30 + 0.5, 0, 1)
strip = s1_full = np.where(xs < 835, np.concatenate([s1, np.zeros((160, W - 835, 3), np.float32)], axis=1), 0) * (1 - al) + strip * al
drive[H - 160:] = strip
drive = drive * 0.66 + np.array([0.02, 0.015, 0.0])

yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
# path mask: x 520..1080 with ragged, wandering edges
n1 = noise((H,), 30, 11) * 22 + noise((H,), 7, 12) * 9 + noise((H,), 2, 22) * 4
n2 = noise((H,), 30, 13) * 22 + noise((H,), 7, 14) * 9 + noise((H,), 2, 23) * 4
left = 520 + n1[:, None]
right = 1080 + n2[:, None]
d_in = np.minimum(xx - left, right - xx)                 # >0 inside the path
grain = noise((H, W), 2.0, 15) * 9   # tufts of grass jut into the mud
path_a = np.clip((d_in + grain) / 10 + 0.5, 0, 1)
# drive mask: from y ~600 down, ragged top edge
dtop = 600 + noise((W,), 40, 16)[None, :] * 10 + noise((W,), 6, 17)[None, :] * 5
drive_a = np.clip((yy - dtop + grain) / 8 + 0.5, 0, 1)

img = lawn.copy()
# trampled verge: grass near the path / drive darker, muddier, flattened
fr = np.clip(1 - np.maximum(-d_in, 0) / 38, 0, 1) * (1 - path_a)
frd = np.clip(1 - np.maximum(dtop - yy, 0) / 26, 0, 1) * (1 - drive_a)
f = np.clip(np.maximum(fr, frd) * (0.6 + 0.4 * np.clip(noise((H, W), 6, 18), -1, 1)), 0, 1)[..., None]
img = img * (1 - 0.45 * f) + mudf * 0.55 * 0.6 * f
img = img * (1 - path_a[..., None]) + mudf * path_a[..., None]
# the path near the drive is churned: darker, wetter
churn = np.clip((yy - 500) / 100, 0, 1) * path_a
img = img * (1 - 0.18 * churn[..., None])
img = img * (1 - drive_a[..., None]) + drive * drive_a[..., None]
# mud carried onto the drive in front of the path
carry = drive_a * np.clip(1 - np.abs(xx - 800) / 330, 0, 1) * np.clip(1 - (yy - 600) / 60, 0, 1) * np.clip(noise((H, W), 5, 19) + 0.6, 0, 1)
img = img * (1 - carry[..., None] * 0.6) + mudf * carry[..., None] * 0.6
# overcast vignette, a touch
v = 1 - 0.12 * (((xx - W / 2) / (W / 2)) ** 2)[..., None]
img = np.clip(img * v, 0, 1)
Image.fromarray((img * 255).astype(np.uint8)).save(OUT + "alley_ground.webp", quality=90)
Image.fromarray((np.clip(resize(mud, 512, 276), 0, 1) * 255).astype(np.uint8)).save(OUT + "alley_mud.webp", quality=90)
print("ok")
