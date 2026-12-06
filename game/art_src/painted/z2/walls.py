import numpy as np, planes, tex, json
from PIL import Image
from scipy import ndimage
W = 4096
h = planes.hits(W)
r = np.asarray(Image.fromarray(np.load("eq_distc.npy")).resize((W, W // 2), Image.NEAREST))
n = h["n"]
b = np.asarray(Image.open("eq_beauty.png").convert("RGB").resize((W, W // 2), Image.BILINEAR), np.float32) + 1
ids = np.asarray(Image.open("eq_id.png").convert("RGB").resize((W, W // 2), Image.NEAREST), np.int32)
leg = json.load(open("blk/views.json"))["ids"]
idk = ids[..., 0] * 65536 + ids[..., 1] * 256 + ids[..., 2]
excl = np.zeros(idk.shape, bool)
for k in ("terrace_door", "secretary_door", "safe", "desk", "alcove_bed", "alcove_hooks"):
    c = int(leg[k], 16); excl |= idk == c
rg, gb = b[..., 0] / b[..., 1], b[..., 1] / b[..., 2]
hue = (np.abs(rg - np.median(rg[(np.abs(n[..., 1]) < 0.3) & (np.abs(r - h["tw"]) < 0.2)])) < 0.3) & (np.abs(gb - np.median(gb[(np.abs(n[..., 1]) < 0.3) & (np.abs(r - h["tw"]) < 0.2)])) < 0.35)
wall = (np.abs(n[..., 1]) < 0.3) & (np.abs(r - h["tw"]) < 0.2) & hue & ~excl
wall = ndimage.binary_opening(wall, iterations=1)
np.save("m_wall.npy", wall)
pw = h["pw"]; y = pw[..., 1]
# along-wall coordinate
s = np.where(np.abs(n[..., 0]) > 0.5, pw[..., 2], pw[..., 0])
green = tex.srgb("#6A6440") * (0.85 + 0.25 * tex.fbm(s * 1.5, y * 1.5, 51, 4))[..., None]
pan = tex.boards(y * 0 + s * 1.0 + 500, s * 0 + y * 0.2 + s * 0.0) * 0.45
# wainscot: panels 0.6 m wide, rail at F + 0.95, skirting at F + 0.15
F = 0.85
ws = tex.srgb("#4A3020") * (0.85 + 0.3 * tex.fbm(s * 0.5, y * 30, 53, 3))[..., None]
u = (s / 0.62) - np.floor(s / 0.62)
frame = (np.minimum(u, 1 - u) * 0.62 < 0.06) | (y < F + 0.22) | (y > F + 0.82)
ws = np.where(frame[..., None], ws * 1.15, ws * 0.85)
rail = (np.abs(y - (F + 0.95)) < 0.035)
ws = np.where(rail[..., None], tex.srgb("#5A3A24"), ws)
skirt = y < F + 0.15
ws = np.where(skirt[..., None], tex.srgb("#2E1E14"), ws)
albw = np.where((y < F + 0.99)[..., None], ws, green)
lum = ndimage.gaussian_filter(b.mean(-1), 2)
shade = lum / np.mean(tex.srgb("#3A2A20"))
init = np.asarray(Image.open("init4k.png").convert("RGB"), np.float32)
init[wall] = (albw * np.clip(shade, 0, 3)[..., None] * 1.0)[wall]
Image.fromarray(np.clip(init, 0, 255).astype(np.uint8)).save("init4k_w.png")
im = Image.fromarray(np.clip(init, 0, 255).astype(np.uint8)).resize((2048, 1024), Image.LANCZOS)
im.save("init_w.png"); im.save("init_w_v.jpg")
