#!/usr/bin/env python3
"""Round 12 (artist): the gatehouse wall clock (VP-GATE-2, hard level) drawn without AI, so it never shows a time:
a wooden case with a pediment and a cream dial with Roman numerals (no hands), two chains with pine-cone weights;
the pendulum as a separate image (pivot at the top centre). Lit from the left (the window), soft shadow on the wall.
  wallclock.py OUT_DIR [W=600]
Prints the dial centre / radius and the pendulum pivot in the fractions viewpoints.yaml (art.face, art.pendulum) uses."""
import math, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage

out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
W = int(sys.argv[2]) if len(sys.argv) > 2 else 600
H = 2 * W
SS = 2                                                  # supersampling
w, h = W * SS, H * SS
rng = np.random.default_rng(12)
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"

# layout (fractions of W for x, of H for y)
CASE = (0.08, 0.095, 0.92, 0.50)                        # main box under the pediment
PED_TOP = 0.03                                          # pediment apex
FACE = (0.5, 0.29, 0.30)                                # dial centre u, v; radius in W
PIVOT = (0.5, 0.505)
CHAINS = [(0.27, 0.74), (0.73, 0.80)]                   # chain u, weight top v
LIGHT = np.array([-0.75, -0.45, 0.5]); LIGHT /= np.linalg.norm(LIGHT)


def wood(hh, ww, base, grain_dir=0, seed=0):
    r = np.random.default_rng(seed)
    n = r.normal(0, 1, (hh, ww))
    if grain_dir == 0:      # vertical grain
        n = ndimage.gaussian_filter(n, (40 * SS, 1.2 * SS))
    else:
        n = ndimage.gaussian_filter(n, (1.2 * SS, 40 * SS))
    n = n / (np.abs(n).max() + 1e-6)
    fine = ndimage.gaussian_filter(r.normal(0, 1, (hh, ww)), 0.8)
    t = 1 + 0.18 * n + 0.04 * fine
    return np.clip(np.array(base)[None, None] * t[..., None], 0, 255)


def shade_from_height(hgt, k=6.0):
    gy, gx = np.gradient(hgt)
    nrm = np.stack([-gx * k, -gy * k, np.ones_like(hgt)], -1)
    nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True)
    return np.clip(nrm @ LIGHT, 0.25, 1.2) / max(LIGHT[2], 1e-3) * 0.75


rgb = np.zeros((h, w, 3), np.float32); a = np.zeros((h, w), np.float32); hgt = np.zeros((h, w), np.float32)
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
u = (xx + 0.5) / w; v = (yy + 0.5) / h

# --- case: back board, frame mouldings, pediment, base shelf
x0, y0, x1, y1 = CASE
box = (u > x0) & (u < x1) & (v > y0) & (v < y1)
ped_h = y0 - PED_TOP
ped = (v >= PED_TOP) & (v <= y0 + 0.004) & (np.abs(u - 0.5) < (0.5 - x0 + 0.03) * (v - PED_TOP) / ped_h)
cornice = (u > x0 - 0.03) & (u < x1 + 0.03) & (v > y0 - 0.006) & (v < y0 + 0.012)
shelf = (u > x0 - 0.03) & (u < x1 + 0.03) & (v > y1 - 0.004) & (v < y1 + 0.016)
finial = ((u - 0.5) ** 2 / 0.035 ** 2 + (v - (PED_TOP - 0.006)) ** 2 / 0.012 ** 2) < 1
case = box | ped | cornice | shelf | finial
W_DARK, W_MID = (70, 40, 22), (104, 62, 34)
woodv = wood(h, w, W_MID, 0, 1); woodh = wood(h, w, W_MID, 1, 2)
rgb = np.where(case[..., None], woodv, rgb); a = np.maximum(a, case.astype(np.float32))
rgb = np.where((cornice | shelf)[..., None], woodh * 0.95, rgb)
rgb = np.where(ped[..., None] & ~cornice[..., None], woodh * 0.9, rgb)
# relief heights
hgt += box * 0.6 + ped * 0.6 + cornice * 1.2 + shelf * 1.2 + finial * 1.4
# carved fretwork on the pediment: a small rosette and two scrolls
cx, cy = 0.5, PED_TOP + ped_h * 0.62
ros = ((u - cx) ** 2 * 4 + (v - cy) ** 2 * 16) < 0.0009
petals = np.cos(np.arctan2((v - cy) * 2, (u - cx)) * 6) * 0.5 + 0.5
hgt += ros * (0.5 + 0.6 * petals)
for sx in (-1, 1):
    sc = ((u - (cx + sx * 0.16)) ** 2 * 4 + (v - (cy + 0.006)) ** 2 * 16)
    ring = np.abs(np.sqrt(sc) - 0.022) < 0.006
    hgt += ring * ped * 0.5
# side pilasters on the box
for px in (x0 + 0.035, x1 - 0.035):
    pil = (np.abs(u - px) < 0.022) & (v > y0 + 0.01) & (v < y1 - 0.01)
    hgt += pil * 0.6
    flute = pil & (np.abs(np.sin((u - px) * math.pi / 0.011)) < 0.35)
    hgt -= flute * 0.2
# dial bezel and glass door frame (square frame around the dial)
fu, fv, fr = FACE
r_px = lambda du, dv: np.sqrt(du ** 2 + (dv * 2) ** 2)          # v is in H = 2W
rd = r_px(u - fu, v - fv)
frame = (np.abs(u - fu) < fr + 0.075) & (np.abs(v - fv) * 2 < fr + 0.075) & (rd > fr + 0.018)
hgt += frame * 0.35
bezel = (rd > fr) & (rd < fr + 0.028)
hgt += bezel * (1.3 + 0.4 * np.cos((rd - fr) / 0.028 * math.pi))
brass = np.array([170, 128, 62], np.float32)
rgb = np.where(bezel[..., None], brass[None, None] * (0.85 + 0.15 * rng.random((h, w, 1))), rgb)

# --- dial: cream painted tin, slightly aged, numerals, minute track
dial = rd <= fr
paper = np.array([214, 196, 156], np.float32)
age = ndimage.gaussian_filter(rng.normal(0, 1, (h, w)), 25 * SS)
age = 1 - 0.07 * (age / (np.abs(age).max() + 1e-6)) - 0.10 * np.clip((rd / fr) ** 4, 0, 1)
rgb = np.where(dial[..., None], paper[None, None] * age[..., None], rgb)
im = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))
dr = ImageDraw.Draw(im)
C = (fu * w, fv * h); R = fr * w
ink = (38, 30, 24)
for k in range(60):                                      # minute track
    ang = math.radians(k * 6)
    r0 = R * (0.86 if k % 5 else 0.82); r1 = R * 0.90
    wdt = max(1, int(R * (0.012 if k % 5 else 0.006)))
    dr.line([(C[0] + r0 * math.sin(ang), C[1] - r0 * math.cos(ang)), (C[0] + r1 * math.sin(ang), C[1] - r1 * math.cos(ang))], fill=ink, width=wdt)
for rr in (0.80, 0.905):
    dr.ellipse([C[0] - R * rr, C[1] - R * rr, C[0] + R * rr, C[1] + R * rr], outline=ink, width=max(1, int(R * 0.006)))
font = ImageFont.truetype(FONT, int(R * 0.17))
NUM = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
for k, s in enumerate(NUM):
    ang = math.radians(k * 30)
    rr = R * 0.645
    # numerals upright (QA r9: radial ones read reversed on the left half)
    tw, th = dr.textbbox((0, 0), s, font=font)[2:]
    tile = Image.new("RGBA", (tw + 8, th + 8), (0, 0, 0, 0))
    ImageDraw.Draw(tile).text((4, 2), s, font=font, fill=ink + (255,))
    rr = R * (0.60 if s in ("VIII", "IIII") else 0.63 if s == "XII" else 0.645)
    px = C[0] + rr * math.sin(ang) - tile.width / 2; py = C[1] - rr * math.cos(ang) - tile.height / 2
    im.paste(tile, (int(px), int(py)), tile)
# a small maker's cartouche (no letters that read as anything) and the two winding holes
dr.ellipse([C[0] - R * 0.16, C[1] + R * 0.30, C[0] + R * 0.16, C[1] + R * 0.40], outline=ink, width=max(1, int(R * 0.005)))
rgb = np.asarray(im, np.float32)
# --- relief light on everything
sh = shade_from_height(ndimage.gaussian_filter(hgt, 1.5 * SS), k=2.2)
rgb = rgb * np.where(dial[..., None], 0.97, sh[..., None])
# dial: soft light from the left, the bezel's shadow inside its rim on the right
grad = 1.03 - 0.10 * (u - fu) / fr
inner = np.clip(1 - (fr - rd) / 0.03, 0, 1) * np.clip((u - fu) / fr + 0.3, 0, 1)
rgb = np.where(dial[..., None], rgb * (grad - 0.22 * inner)[..., None], rgb)
# glass: a faint diagonal reflection over the dial
refl = dial & (np.abs((u - fu) + (v - fv) * 2 * 0.8 + 0.12) < 0.035)
rgb = np.where(refl[..., None], rgb * 0.85 + 255 * 0.15, rgb)

# --- chains and weights
for cu, wv in CHAINS:
    ch = (np.abs(u - cu) < 0.012) & (v > y1 + 0.01) & (v < wv)
    link = np.sin((v - y1) * h / (9 * SS) * math.pi)
    oval = ch & ((np.abs(u - cu) * w / SS) < (3.5 + 2.5 * np.abs(link)))
    col = np.array([120, 104, 80]) * (0.7 + 0.35 * (link > 0))[..., None]
    rgb = np.where(oval[..., None], col, rgb); a = np.maximum(a, oval * 0.95)
    # pine-cone weight: a cylinder with scales, rounded ends
    wl = 0.12; wr_ = 0.055
    wt = (v >= wv) & (v <= wv + wl) & (np.abs(u - cu) < wr_ * (0.85 + 0.15 * np.sin(np.clip((v - wv) / wl, 0, 1) * math.pi)))
    tip = ((u - cu) ** 2 / (wr_ * 0.6) ** 2 + (v - (wv + wl)) ** 2 / 0.012 ** 2) < 1
    hook = ((u - cu) ** 2 / 0.012 ** 2 + (v - (wv - 0.004)) ** 2 / 0.006 ** 2) < 1
    wt = wt | tip | hook
    xs = (u - cu) / wr_
    cyl = np.sqrt(np.clip(1 - xs ** 2, 0, 1))
    scales = 0.5 + 0.5 * np.sign(np.sin((v - wv) * h / (14 * SS) * math.pi + np.round(xs * 4) * 1.5))
    lam = np.clip(0.35 + 0.75 * cyl * (1 - 0.55 * (xs + 0.2)), 0.15, 1.1)
    iron = np.array([62, 52, 42]) * (lam * (0.85 + 0.2 * scales))[..., None]
    rgb = np.where(wt[..., None], iron, rgb); a = np.maximum(a, wt.astype(np.float32))

# --- soft shadow on the wall (light from the window on the left): offset right/down, only outside the object
sha = ndimage.gaussian_filter(ndimage.shift(a, (0.012 * h, 0.03 * w), order=0), 6 * SS) * 0.45
alpha = np.maximum(a, sha * (1 - a))
rgb = np.where((a > 0)[..., None], rgb, 0)
# overall level to the dim gatehouse
rgb *= 0.82
img = np.dstack([np.clip(rgb, 0, 255), alpha * 255])
body = Image.fromarray(img.astype(np.uint8), "RGBA").resize((W, H), Image.LANCZOS)
body.save(out / "gate_wallclock_body.png")

# --- pendulum: rod, brass bob, pivot ring; size 2.6 x 7.6 deg -> aspect 0.342
PW = int(W * 2.6 / 9.3 * 1.0); PH = int(round(PW * 7.6 / 2.6))
pw, ph = PW * SS, PH * SS
py, px = np.mgrid[0:ph, 0:pw].astype(np.float32)
pu = (px + .5) / pw; pv = (py + .5) / ph
prgb = np.zeros((ph, pw, 3), np.float32); pa = np.zeros((ph, pw), np.float32)
ring = np.abs(np.sqrt(((pu - 0.5) * pw) ** 2 + ((pv - 0.018) * ph) ** 2) - 0.11 * pw) < 0.035 * pw
rod = (np.abs(pu - 0.5) < 0.045) & (pv > 0.03) & (pv < 0.80)
br = 0.42; bc = 1 - br * pw / ph - 0.01
bob = ((pu - 0.5) * pw) ** 2 + ((pv - bc) * ph) ** 2 < (br * pw) ** 2
dd = np.sqrt(((pu - 0.5) * pw) ** 2 + ((pv - bc) * ph) ** 2) / (br * pw)
bh = np.sqrt(np.clip(1 - dd ** 2, 0, 1)) * 0.4 + 0.6 * (dd < 0.78) + 0.25 * (np.abs(dd - 0.55) < 0.05)
gy, gx = np.gradient(ndimage.gaussian_filter(bh, 1.5) * 25)
nn = np.stack([-gx, -gy, np.ones_like(gx)], -1); nn /= np.linalg.norm(nn, axis=-1, keepdims=True)
lam = np.clip(nn @ LIGHT, 0.2, 1.2)
prgb = np.where(bob[..., None], np.array([176, 132, 60]) * (0.45 + 0.75 * lam)[..., None], prgb)
spec = bob & ((((pu - 0.37) * pw) ** 2 + ((pv - (bc - 0.035)) * ph) ** 2) < (0.07 * pw) ** 2)
prgb = np.where(spec[..., None], np.array([235, 205, 140]), prgb)
rodc = np.array([150, 116, 64]) * (1.0 - 0.5 * np.clip((pu - 0.5) / 0.045, -1, 1))[..., None]
prgb = np.where((rod | ring)[..., None] & ~bob[..., None], rodc, prgb)
pa = (rod | ring | bob).astype(np.float32)
prgb *= 0.82
pend = Image.fromarray(np.dstack([np.clip(prgb, 0, 255), pa * 255]).astype(np.uint8), "RGBA").resize((PW, PH), Image.LANCZOS)
pend.save(out / "gate_wallclock_pendulum.png")
print(f"body {W}x{H}: face u={FACE[0]} v={FACE[1]} r={FACE[2]} (dial centre {FACE[0]*W:.0f},{FACE[1]*H:.0f} px, radius {FACE[2]*W:.0f} px); "
      f"pendulum pivot u={PIVOT[0]} v={PIVOT[1]} ({PIVOT[0]*W:.0f},{PIVOT[1]*H:.0f} px); pendulum image {PW}x{PH}, pivot at its top centre")
