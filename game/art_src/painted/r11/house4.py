"""ALLEY-2 main house + east wing + tower re-projected from ALLEY-1's painting through the blockout geometry.
house2.py BASE OUT"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
W, H = 4096, 2048
A2 = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
A1 = np.asarray(Image.open("/home/user/owlight-detective/game/assets/pano/pan_alley_n1_day.jpg").convert("RGB"), np.float32)
FX1 = np.asarray(Image.open("/home/user/owlight-detective/game/assets/pano_fx/pan_alley_n1_day_fx.png").convert("RGB").resize((W, H), Image.BILINEAR), np.float32)[..., 1] / 255
R2 = np.roll(A2, -2048, axis=1)          # rolled: x' = yaw/360*W
E2 = np.array([-5.0, 1.6, -47.0]); HD2 = 246.0
E1 = np.array([0.0, 1.6, -46.0]); HD1 = 0.0
XA, XB, YA, YB = 1150, 2260, 300, 1110
xx, yy = np.meshgrid(np.arange(XA, XB) + 0.5, np.arange(YA, YB) + 0.5)
yaw = np.radians(xx / W * 360 + HD2); pit = np.radians((0.5 - yy / H) * 180)
D = np.stack([np.sin(yaw) * np.cos(pit), np.sin(pit), -np.cos(yaw) * np.cos(pit)], -1)
BOXES = {"main": ((-15, 0, -84), (15, 9.0, -72)), "east": ((9, 0, -84), (17, 7.5, -44)),
         "tower": ((5.5, 0, -56), (10, 24.6, -51.5)), "west": ((-15, 0, -72), (-5.5, 7.0, -53))}
def slab(O, D, lo, hi):
    lo = np.array(lo, float); hi = np.array(hi, float)
    with np.errstate(divide="ignore", invalid="ignore"):
        t1 = (lo - O) / D; t2 = (hi - O) / D
    tn = np.nanmax(np.minimum(t1, t2), -1); tf = np.nanmin(np.maximum(t1, t2), -1)
    return np.where((tf >= tn) & (tf > 0), np.maximum(tn, 0), np.inf)
def roofs(O, D):
    """main hip roof front slope + east wing west slope (planes, bounded)"""
    out = np.full(D.shape[:-1], np.inf)
    # main: y = 9 + 4*(-71.5 - z)/6.5, z in [-78,-71.5], x in [-15.5,15.5]
    # plane: y - 9 + (4/6.5)(z + 71.5) = 0  -> n = (0,1,4/6.5)
    n = np.array([0, 1, 4 / 6.5]); c = 9 - (4 / 6.5) * 71.5
    with np.errstate(divide="ignore", invalid="ignore"):
        t = (c - O @ n) / (D @ n)
    P = O + D * t[..., None]
    ok = (t > 0) & (P[..., 2] <= -71.5) & (P[..., 2] >= -78) & (np.abs(P[..., 0]) <= 15.5 - (-71.5 - P[..., 2]) * 0)
    out = np.where(ok, t, out)
    # east wing west slope: y = 7.5 + 3.2*(x - 8.7)/4.3, x in [8.7,13], z in [-84.3,-43.7]
    n = np.array([-3.2 / 4.3, 1, 0]); c = 7.5 - 3.2 / 4.3 * 8.7
    with np.errstate(divide="ignore", invalid="ignore"):
        t = (c - O @ n) / (D @ n)
    P = O + D * t[..., None]
    ok = (t > 0) & (P[..., 0] >= 8.7) & (P[..., 0] <= 13) & (P[..., 2] <= -43.7) & (P[..., 2] >= -84.3)
    out = np.minimum(out, np.where(ok, t, np.inf))
    return out
def first_hit(O, D):
    ts = {k: slab(O, D, *b) for k, b in BOXES.items()}
    ts["roof"] = roofs(O, D)
    keys = list(ts); arr = np.stack([ts[k] for k in keys], -1)
    i = np.argmin(arr, -1); t = np.min(arr, -1)
    return t, np.array(keys)[i]
t2, what = first_hit(E2, D)
hit = np.isfinite(t2) & (what != "west") & (what != "tower")
PP = E2 + D * np.where(np.isfinite(t2), t2, 0)[..., None]
# east wing / its roof: only the stretch between the main block and the tower
hit &= ~(((what == "east") | (what == "roof")) & (PP[..., 2] > -56.0) & (PP[..., 0] > 8.0))
P = E2 + D * np.where(np.isfinite(t2), t2, 0)[..., None]
# behind/above the roof: a backdrop plane z=-78 (trees, chimneys of ALLEY-1)
with np.errstate(divide="ignore", invalid="ignore"):
    tb = (-78.0 - E2[2]) / D[..., 2]
back = ~np.isfinite(t2) & (tb > 0)
Pb0 = E2 + D * np.where(tb > 0, tb, 0)[..., None]
back &= (Pb0[..., 0] > -16) & (Pb0[..., 0] < 8.5) & (Pb0[..., 1] < 30) & (Pb0[..., 1] > 7.5)
Pb = E2 + D * np.where(back, tb, 0)[..., None]
P = np.where(back[..., None], Pb, P)
use = hit | back
# visibility from ALLEY-1
d1 = P - E1; r1 = np.linalg.norm(d1, axis=-1); D1 = d1 / np.maximum(r1, 1e-6)[..., None]
t1, w1 = first_hit(E1, D1)
vis = np.where(hit, t1 >= r1 - 0.25, t1 >= r1 - 0.25)
vis = np.where(back & (w1 == "roof"), True, vis)
bear = np.degrees(np.arctan2(D1[..., 0], -D1[..., 2])); p1 = np.degrees(np.arcsin(np.clip(D1[..., 1], -1, 1)))
u1 = ((0.5 + ((bear - HD1 + 180) % 360 - 180) / 360) % 1) * W; v1 = (0.5 - p1 / 180) * H
S = np.stack([ndimage.map_coordinates(A1[..., c], [v1 - 0.5, u1 - 0.5], order=1, mode="wrap") for c in range(3)], -1)
sky1 = ndimage.map_coordinates(FX1, [v1 - 0.5, u1 - 0.5], order=1, mode="wrap")
# ALLEY-1's owl in front of the porch (pano box) is not house
owl = (u1 > 1995) & (u1 < 2110) & (v1 > 945) & (v1 < 1110)
valid = use & vis & ~owl & ~(hit & (P[..., 1] < 1.1))
alpha = valid.astype(np.float32)
alpha = np.where(back, alpha * np.clip(1 - sky1 * 1.6, 0, 1), alpha)     # backdrop: only ALLEY-1's non-sky pixels
holes = use & hit & (~vis | owl)
FX2 = np.roll(np.asarray(Image.open("/home/user/owlight-detective/game/assets/pano_fx/pan_alley_fork_day_fx.png").convert("RGB").resize((W, H), Image.BILINEAR), np.float32)[..., 1] / 255, -2048, axis=1)[YA:YB, XA:XB]
nohit = ~np.isfinite(t2)
yawd = xx / W * 360
reg0 = R2[YA:YB, XA:XB]
lum0 = reg0.mean(-1); blu = reg0[..., 2] - reg0[..., 0]
skyish = (FX2 > 0.6) | ((blu > -5) & (lum0 > 150))
sfz = nohit & (yawd < 162.5) & (yawd > 112) & (alpha < 0.3) & ~skyish & (yy < 1000)
sfz = ndimage.binary_dilation(sfz, iterations=3) & nohit & (alpha < 0.3)
sk = (skyish & ~sfz & nohit).astype(np.float32)
num = ndimage.gaussian_filter(reg0 * sk[..., None], (12, 12, 0)); den = ndimage.gaussian_filter(sk, 12)[..., None]
skyfill = num / np.maximum(den, 1e-3)
np.save("h_sfz.npy", sfz)
out = R2.copy()
reg = out[YA:YB, XA:XB]
a = ndimage.gaussian_filter(alpha, 0.8)[..., None]
out[YA:YB, XA:XB] = reg * (1 - a) + S * a
sf = ndimage.gaussian_filter(sfz.astype(np.float32), 1.5)[..., None] * (1 - a)
out[YA:YB, XA:XB] = out[YA:YB, XA:XB] * (1 - sf) + skyfill * sf
np.save("h_holes.npy", holes); np.save("h_hit.npy", hit); np.save("h_alpha.npy", alpha)
res = np.roll(out, 2048, axis=1)
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=95)
print("hit", hit.sum(), "holes", holes.sum(), "back", (alpha * back).sum())
