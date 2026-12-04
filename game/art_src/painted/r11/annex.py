"""ALLEY-2: the east-wing annex (terrace door, steps, tower door, garden wall) re-projected from ALLEY-1 through a
vertical plane x = XP of the blockout.  annex.py IN OUT"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
W, H = 4096, 2048
XP = float(sys.argv[3]) if len(sys.argv) > 3 else 8.0
A2 = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
A1 = np.asarray(Image.open("/home/user/owlight-detective/game/assets/pano/pan_alley_n1_day.jpg").convert("RGB"), np.float32)
FX1 = np.asarray(Image.open("/home/user/owlight-detective/game/assets/pano_fx/pan_alley_n1_day_fx.png").convert("RGB").resize((W, H), Image.BILINEAR), np.float32)[..., 1] / 255
R2 = np.roll(A2, -2048, axis=1)          # rolled: x' = yaw/360*W
E2 = np.array([-5.0, 1.6, -47.0]); E1 = np.array([0.0, 1.6, -46.0])
XA, XB, YA, YB = int(184 / 360 * W), int(236 / 360 * W), 640, 1140
xx, yy = np.meshgrid(np.arange(XA, XB) + 0.5, np.arange(YA, YB) + 0.5)
yaw = np.radians(xx / W * 360 + 246); pit = np.radians((0.5 - yy / H) * 180)
D = np.stack([np.sin(yaw) * np.cos(pit), np.sin(pit), -np.cos(yaw) * np.cos(pit)], -1)
t = (XP - E2[0]) / D[..., 0]
P = E2 + D * t[..., None]
ok = (t > 0) & (P[..., 1] > -0.05) & (P[..., 2] > -56.5) & (P[..., 2] < -40.3)
ok &= np.where(P[..., 2] <= -44.0, P[..., 1] < 11.5, P[..., 1] < 2.7)
ok &= ~((P[..., 2] < -50.5) & (P[..., 1] > 9.0))
def slab(O, D, lo, hi):
    lo = np.array(lo, float); hi = np.array(hi, float)
    with np.errstate(divide="ignore", invalid="ignore"):
        t1 = (lo - O) / D; t2 = (hi - O) / D
    tn = np.nanmax(np.minimum(t1, t2), -1); tf = np.nanmin(np.maximum(t1, t2), -1)
    return np.where((tf >= tn) & (tf > 0), np.maximum(tn, 0), np.inf)
TOWER = ((5.5, 0, -56), (10, 24.6, -51.5))
ok &= ~(slab(E2, D, *TOWER) < t - 0.05)
d1 = P - E1; r1 = np.linalg.norm(d1, axis=-1); D1 = d1 / r1[..., None]
ok &= ~(slab(E1, D1, *TOWER) < r1 - 0.05)
bear = np.degrees(np.arctan2(D1[..., 0], -D1[..., 2])); p1 = np.degrees(np.arcsin(np.clip(D1[..., 1], -1, 1)))
u1 = ((0.5 + bear / 360) % 1) * W; v1 = (0.5 - p1 / 180) * H
S = np.stack([ndimage.map_coordinates(A1[..., c], [v1 - 0.5, u1 - 0.5], order=1, mode="wrap") for c in range(3)], -1)
sky1 = ndimage.map_coordinates(FX1, [v1 - 0.5, u1 - 0.5], order=1, mode="wrap")
a = ok.astype(np.float32) * np.clip(1 - sky1 * 1.6, 0, 1)
a = ndimage.gaussian_filter(a, 0.8)[..., None]
reg = R2[YA:YB, XA:XB]
R2[YA:YB, XA:XB] = reg * (1 - a) + S * a
np.save("annex_a.npy", a[..., 0]); np.save("annex_box.npy", np.array([XA, XB, YA, YB]))
Image.fromarray(np.clip(np.roll(R2, 2048, axis=1), 0, 255).astype(np.uint8)).save(sys.argv[2])
print("px", ok.sum())
