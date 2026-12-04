"""ALLEY-2: the drive to the gate re-projected from ALLEY-1's painted drive (ground plane), plus ALLEY-1's two short
pillars with open iron leaves as billboards at the same world place. drive.py BASE OUT"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
from geo import pano_dirs, world_to_pix, sample
A2 = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
A1 = np.asarray(Image.open("/home/user/owlight-detective/game/assets/pano/pan_alley_n1_day.jpg").convert("RGB"), np.float32)
H, W = A2.shape[:2]
S = 0.85                          # blockout drive half-width 2.5 m -> ALLEY-1's painted drive (~2.1 m)
X0, Y0, X1, Y1 = 380, 1030, 1420, 1700
d = pano_dirs("A2", X0, Y0, X1, Y1)
t = np.where(d[..., 1] < -1e-4, 1.6 / np.maximum(-d[..., 1], 1e-4), np.inf)
wx = -5.0 + d[..., 0] * t; wz = -47.0 + d[..., 2] * t
inside = np.isfinite(t) & (np.abs(wx) <= 3.25) & (wz <= 0.0) & (wz >= -46.0)
# sample ALLEY-1 at the remapped ground point
P = np.stack([wx * S, np.zeros_like(wx), wz], -1)
u, v, r = world_to_pix("A1", np.where(inside[..., None], P, np.array([0, 0, -40.0])))
G = sample(A1, u, v)
# ALLEY-1 pillar pixels (rolled coords -> original): ground behind them is unknown
ur = (u + 2048) % 4096
bad = (((ur > 1838) & (ur < 1935)) | ((ur > 2160) & (ur < 2258))) & (v > 1000) & (v < 1148)
# blend weight: full inside |x|<=2.9, fade to 3.25; fade at the near end into the forecourt
w = np.clip((3.25 - np.abs(wx)) / 0.35, 0, 1) * inside
w *= np.clip((wz + 46.0) / 1.5, 0, 1)
# keep ALLEY-2 tree trunks standing in front of the drive (dark, unsaturated, above the drive)
reg = A2[Y0:Y1, X0:X1]
lum = reg.mean(-1); sat = (reg.max(-1) - reg.min(-1)) / np.maximum(reg.max(-1), 1)
trunk = ndimage.binary_opening((lum < 55) & (sat < 0.55), iterations=1)
trunk = ndimage.binary_dilation(trunk, iterations=1)
lab, n = ndimage.label(trunk)
sizes = ndimage.sum(trunk, lab, range(1, n + 1))
keep = np.isin(lab, 1 + np.where(sizes > 400)[0])
w = w * (1 - ndimage.gaussian_filter(keep.astype(np.float32), 1.2))
w = ndimage.gaussian_filter(w, 1.0)
out = A2.copy()
out[Y0:Y1, X0:X1] = reg * (1 - w[..., None]) + G * w[..., None]
holes = (bad & (w > 0.3))
# pillars (billboards) from ALLEY-1, same world place as seen from ALLEY-1 (x = +-2.28/S, z = -37.4)
A1r = np.roll(A1, 2048, axis=1)
def pillar(x0, x1, y0, y1, wxp, flip_leaf_side):
    crop = A1r[y0:y1, x0:x1].copy()
    lumc = crop.mean(-1)
    a = np.zeros(lumc.shape, np.float32)
    return crop, a
PIL_SPECS = [  # rolled A1 box (x0,x1,y0,y1), stone box, leaf box, world x
    ((1838, 1935, 1004, 1146), (1843, 1914, 1004, 1144), (1903, 1932, 1030, 1146), 2.28 / S),
    ((2160, 2258, 1004, 1148), (2178, 2254, 1004, 1146), (2163, 2190, 1030, 1148), -2.26 / S)]
mask_all = np.zeros((H, W), np.float32)
for (bx0, bx1, by0, by1), (sx0, sx1, sy0, sy1), (lx0, lx1, ly0, ly1), px in PIL_SPECS:
    crop = A1r[by0:by1, bx0:bx1]
    al = np.zeros(crop.shape[:2], np.float32)
    al[sy0 - by0:sy1 - by0, sx0 - bx0:sx1 - bx0] = 1
    lc = crop[ly0 - by0:ly1 - by0, lx0 - bx0:lx1 - bx0].mean(-1)
    al[ly0 - by0:ly1 - by0, lx0 - bx0:lx1 - bx0] = np.maximum(al[ly0 - by0:ly1 - by0, lx0 - bx0:lx1 - bx0], (lc < 75).astype(np.float32))
    # A1 distance of this pillar
    ua, va, ra = world_to_pix("A1", np.array([px * S, 0, -37.4]))
    ub, vb, rb = world_to_pix("A2", np.array([px, 0, -37.4]))
    k = (ra / rb)
    # base row of crop = by1 (ground); horizontal centre = centre of stone box
    cx = (sx0 + sx1) / 2 - bx0; base = by1 - by0
    hh, ww = crop.shape[:2]
    nw, nh = max(1, int(round(ww * k))), max(1, int(round(hh * k)))
    ci = np.asarray(Image.fromarray(crop.astype(np.uint8)).resize((nw, nh), Image.LANCZOS), np.float32)
    ai = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).resize((nw, nh), Image.BILINEAR), np.float32) / 255
    ox = int(round(float(ub) - cx * k)); oy = int(round(float(vb) - base * k))
    sl = out[oy:oy + nh, ox:ox + nw]
    out[oy:oy + nh, ox:ox + nw] = sl * (1 - ai[..., None]) + ci * ai[..., None]
    mask_all[oy:oy + nh, ox:ox + nw] = np.maximum(mask_all[oy:oy + nh, ox:ox + nw], ai)
    print("pillar", px, "A2 at", float(ub), float(vb), "scale", float(k), "size", nw, nh)
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=95)
full = np.zeros((H, W), np.float32); full[Y0:Y1, X0:X1] = w
np.save(sys.argv[2] + ".w.npy", full); np.save(sys.argv[2] + ".pil.npy", mask_all)
hf = np.zeros((H, W), bool); hf[Y0:Y1, X0:X1] = holes; np.save(sys.argv[2] + ".holes.npy", hf)
print("holes px", holes.sum())
