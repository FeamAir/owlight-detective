import numpy as np, planes, tex, geo
from PIL import Image
from scipy import ndimage
W = 4096
h = planes.hits(W)
wd = h["wd"]; E = geo.EYE
fl, ce = h["floor"], h["ceil"]
out = {}
# floor
pf = h["pf"]; fpx = np.minimum(h["tf"], 30) * (2 * np.pi / W) / np.maximum(np.abs(wd[..., 1]), 0.02)
frgb, inrug = tex.floor_rgb(pf[..., 0], pf[..., 2], fpx)
# ceiling with beams (analytic: bottom plane, then sides where the ray reaches the ceiling inside a beam span)
yb = tex.C0 - tex.BEAM_H
dy = np.maximum(wd[..., 1], 1e-4)
tb = (yb - E[1]) / dy; xb = E[0] + tb * wd[..., 0]; zb = E[2] + tb * wd[..., 2]
tcc = (tex.C0 - E[1]) / dy; xc = E[0] + tcc * wd[..., 0]; zc = E[2] + tcc * wd[..., 2]
def inbeam(x): return np.min(np.abs(x[..., None] - tex.BEAM_X), -1) < tex.BEAM_W / 2
bot = inbeam(xb); side = ~bot & inbeam(xc)
crgb = tex.ceiling_rgb(xc, zc)
wood = tex.boards(zb * 0 + xb * 0.3 + 100, zb) * 0.55
crgb = np.where(bot[..., None], tex.boards(zb + 200, xb * 3) * 0.6, crgb)
crgb = np.where(side[..., None], tex.boards(zc + 300, xc * 3) * 0.38, crgb)
# cornice: a dark moulding band where the ceiling meets the walls
dw = np.minimum(np.minimum(np.abs(xc - 9.35), np.abs(xc - 16.65)), np.minimum(np.abs(zc + 56.91), np.abs(zc + 44.35)))
crgb = np.where(((dw < 0.16) & ~bot)[..., None], crgb * 0.55 + tex.srgb("#3A2A1E") * 0.45, crgb)
np.save("tex_floor.npy", frgb.astype(np.float16)); np.save("tex_ceil.npy", crgb.astype(np.float16))
np.save("m_floor.npy", fl); np.save("m_ceil.npy", ce)
# init: blockout beauty, floor/ceiling replaced by the textures lit like the blockout
b = np.asarray(Image.open("eq_beauty.png").convert("RGB").resize((W, W // 2), Image.BILINEAR), np.float32)
lum = b.mean(-1)
alb = np.where(inrug, np.mean(tex.srgb("#5A2C24")), np.mean(tex.srgb("#3E3024")))
shade_f = ndimage.gaussian_filter(lum, 2) / alb
calb = np.mean(tex.srgb("#3A2A20")) * 0.75
shade_c = ndimage.gaussian_filter(lum, 2) / calb
init = b.copy()
init[fl] = (frgb * np.clip(shade_f, 0, 2.5)[..., None] * 0.75)[fl]
init[ce] = (crgb * np.clip(shade_c, 0, 2.5)[..., None] * 0.36)[ce]
Image.fromarray(np.clip(init, 0, 255).astype(np.uint8)).save("init4k.png")
Image.fromarray(np.clip(init, 0, 255).astype(np.uint8)).resize((2048, 1024), Image.LANCZOS).save("init.png")
Image.fromarray(np.clip(init, 0, 255).astype(np.uint8)).resize((2048, 1024), Image.LANCZOS).save("init_v.jpg")
