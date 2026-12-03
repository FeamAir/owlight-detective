import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, binary_erosion, label, find_objects
SRC = "/home/user/owlight-detective/game/art_src/b_r5/"
OUT = "/home/user/owlight-detective/game/assets/puzzles/"
W, H = 1600, 720
def load(p, size=None):
    im = Image.open(p).convert("RGB")
    if size: im = im.resize(size, Image.LANCZOS)
    return np.asarray(im).astype(np.float32) / 255
k = load(SRC + "ground_fix/00.png", (W, H))
c = load("comp1.webp")
# the mud's own small lumps back at reduced strength (high-pass of the composite) — on the path only
hp = np.stack([gaussian_filter(c[..., i], 1.0) - gaussian_filter(c[..., i], 6) for i in range(3)], -1)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
lum = k.mean(2)
# path = brownish, low-saturation, not green, above the gravel
g = k[..., 1] - (k[..., 0] + k[..., 2]) / 2
from scipy.ndimage import binary_closing, binary_opening
grass = k[..., 1] > k[..., 0] * 1.04
pm = (~grass) & (yy < 592) & (xx > 470) & (xx < 1130)
pm = binary_opening(binary_closing(pm, iterations=6), iterations=4).astype(np.float32)
pm = gaussian_filter(pm, 3)
out = k + hp * 0.3 * pm[..., None]
# fine grit: a few small pale stones pressed into the mud
rng = np.random.default_rng(5)
for _ in range(420):
    x = rng.uniform(500, 1100); y = rng.uniform(0, 590)
    if pm[int(y), int(x)] < 0.8: continue
    r = rng.uniform(1.2, 3.2)
    m = np.exp(-(((xx - x) / r) ** 2 + ((yy - y) / (r * 0.8)) ** 2))
    sl = (slice(max(0, int(y - 8)), int(y + 8)), slice(max(0, int(x - 8)), int(x + 8)))
    tone = rng.uniform(0.32, 0.5)
    out[sl] = out[sl] * (1 - m[sl][..., None] * 0.8) + np.array([tone, tone * 0.96, tone * 0.9]) * m[sl][..., None] * 0.8
# fallen leaves on the path: cut from the lawn photo (orange / yellow blobs), pasted flat and a little darker (wet)
lawn = load(SRC + "lawn/00.png")
lm = (lawn[..., 0] > lawn[..., 1] * 1.08) & (lawn[..., 0] > 0.35)
lm = binary_erosion(lm, iterations=1)
lab, n = label(lm)
objs = find_objects(lab)
cands = [i for i, s in enumerate(objs) if 22 <= s[0].stop - s[0].start <= 48 and 22 <= s[1].stop - s[1].start <= 48]
rng.shuffle(cands)
placed = 0
for i in cands:
    if placed >= 16: break
    s = objs[i]
    patch = lawn[s]; mask = (lab[s] == i + 1).astype(np.float32)
    mask = gaussian_filter(mask, 0.7)
    x = int(rng.uniform(520, 1060)); y = int(rng.uniform(10, 560))
    h, w = mask.shape
    if pm[min(H - 1, y + h // 2), min(W - 1, x + w // 2)] < 0.9: continue
    # avoid the middle band where the prints and pits are: leaves only near the edges of the path
    if 600 < x < 980 and rng.uniform() < 0.8: continue
    out[y:y + h, x:x + w] = out[y:y + h, x:x + w] * (1 - mask[..., None]) + (patch.mean(2, keepdims=True) * 0.4 + patch * 0.6) * 0.55 * mask[..., None]
    placed += 1
# a dark wet line where the mud meets the grass verge
edge = gaussian_filter(pm, 6) * (1 - pm)
out = out * (1 - 0.3 * np.clip(edge * 3, 0, 1))[..., None]
out = np.clip(out, 0, 1)
# wavy verges: shift the pixels sideways near both edges of the path by a slow noise along y
from scipy.ndimage import map_coordinates
def nz(n, sig, seed):
    r = gaussian_filter(np.random.default_rng(seed).standard_normal(n), sig); return r / r.std()
dl = (nz(H, 34, 31) * 22 + nz(H, 12, 32) * 5)[:, None]
dr_ = (nz(H, 34, 33) * 22 + nz(H, 12, 34) * 5)[:, None]
wl = np.exp(-((xx - 525) / 110) ** 2) * np.clip((612 - yy) / 30, 0, 1)
wr = np.exp(-((xx - 1095) / 110) ** 2) * np.clip((612 - yy) / 30, 0, 1)
sx = xx + dl * wl + dr_ * wr
out = np.stack([map_coordinates(out[..., i], [yy, sx], order=1, mode="nearest") for i in range(3)], -1)
# mud trodden out onto the gravel in front of the path: a ragged tongue, thinning out
mudc = np.array([0.33, 0.25, 0.18])
r2 = np.random.default_rng(8).standard_normal((H, W))
spill = gaussian_filter(r2, 5); spill /= spill.std()
reach = 596 + 46 * np.exp(-((xx - 800) / 260) ** 2) + gaussian_filter(np.random.default_rng(9).standard_normal(W), 14)[None, :] * 60
a = np.clip((reach - yy) / 14, 0, 1) * (yy > 570) * np.clip((spill + 0.9) / 1.2, 0, 1) * np.clip(1 - np.abs(xx - 805) / 330, 0, 1)
a = np.maximum(a, np.clip((600 + gaussian_filter(np.random.default_rng(10).standard_normal(W), 4)[None, :] * 14 - yy) / 6, 0, 1) * (yy > 570) * ((xx > 505) & (xx < 1105)))
a = gaussian_filter(a, 1.5)[..., None]
out = out * (1 - a * 0.75) + (out.mean(2, keepdims=True) * 0.3 + mudc * 0.7) * a * 0.75
# tyre ruts across the drive (the calibration sample: sharp edges, gravel pushed into ridges, no water)
for i, yc in enumerate([626.0, 672.0]):
    wav = yc + gaussian_filter(np.random.default_rng(40 + i).standard_normal(W), 60) * 30 + np.linspace(-3, 3, W) * (1 if i else -1)
    wav = wav[None, :]
    half = 14.0 + gaussian_filter(np.random.default_rng(60 + i).standard_normal(W), 3)[None, :] * 1.5
    d = yy - wav
    inside = np.clip((half - np.abs(d)) * 1.2, 0, 1)                    # 1 px soft edge: the cut is sharp
    blurred = np.stack([gaussian_filter(out[..., c], 2.2) for c in range(3)], -1)
    fine = gaussian_filter(np.random.default_rng(70 + i).standard_normal((H, W)), 0.9)
    fine = fine / fine.std()
    pressed = blurred * 0.22 + np.array([0.25, 0.215, 0.17]) + fine[..., None] * 0.035
    # inner shadow under the upper wall, light on the lower wall (light from the top left)
    sh = np.clip(1 - (d + half) / 6, 0, 1) * inside
    lit = np.clip(1 - (half - d) / 4, 0, 1) * inside
    out = out * (1 - inside[..., None]) + pressed * inside[..., None]
    out = out * (1 - 0.35 * sh[..., None]) + 0.2 * lit[..., None] * np.array([0.9, 0.85, 0.75])
    # ridges of pushed gravel just outside both edges: brighter, a little raised
    for sgn in (-1, 1):
        rd = np.exp(-((d - sgn * (half + 4)) / 3.0) ** 2) * (0.6 + 0.4 * np.clip(gaussian_filter(np.random.default_rng(50 + i * 2 + (sgn > 0)).standard_normal((H, W)), 2) * 2, -1, 1))
        out = out * (1 + 0.28 * rd[..., None] * (1 if sgn < 0 else 0.6))
    out = np.clip(out, 0, 1)
Image.fromarray((out * 255).astype(np.uint8)).save(OUT + "alley_ground.webp", quality=90)
print("ok", placed)
