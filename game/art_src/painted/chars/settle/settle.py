#!/usr/bin/env python3
"""settle.py GAME OUT_DIR SPRITE… — a painted figure settled into its painting (owner: «pasted in, not standing»):
light direction and colour, black level / contrast, softness and grain all read from the panorama round the figure;
a light rim on the lamp side, the far side darker; the outline softened ~1 px; a soft cast shadow on the floor away
from the light (faded out before the sprite's edges). Writes OUT_DIR/<sprite>.png and a preview OUT_DIR/<sprite>.jpg."""
import sys, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
G = Path(sys.argv[1]); OUT = Path(sys.argv[2]); OUT.mkdir(parents=True, exist_ok=True)
SP = {s["image"]: s for s in yaml.safe_load((G / "data/world/people_sprites.yaml").read_text())["sprites"]}
VP = {v["id"]: v.get("panorama") for v in yaml.safe_load((G / "data/world/viewpoints.yaml").read_text())["viewpoints"]}
lum = lambda a: a[..., :3] @ np.array([0.299, 0.587, 0.114], np.float32)


def crop(P, yaw, pitch, wd, hd, w, h):
    """equirect window centred on yaw/pitch, wd×hd degrees, resampled to w×h (wraps in yaw)"""
    H, W = P.shape[:2]; ppd = W / 360
    xs = ((yaw - wd / 2) + (np.arange(w) + .5) / w * wd) * ppd % W
    ys = np.clip((90 - (pitch + hd / 2) + (np.arange(h) + .5) / h * hd) * ppd, 0, H - 1)
    mx, my = np.meshgrid(xs.astype(np.float32), ys.astype(np.float32))
    return cv2.remap(P, mx, my, cv2.INTER_LINEAR)


def settle(name):
    s = SP[name]; P = cv2.cvtColor(cv2.imread(str(G / "assets/pano" / (VP[s["vp"]] + ".jpg"))), cv2.COLOR_BGR2RGB).astype(np.float32)
    import os
    src = Path(os.environ["SETTLE_SRC"]) / f"{name}.raw.png" if os.environ.get("SETTLE_SRC") else G / "assets/people" / f"{name}.png"
    A0 = np.asarray(Image.open(src).convert("RGBA")).astype(np.float32)
    h, w = A0.shape[:2]; rgb, al = A0[..., :3].copy(), A0[..., 3] / 255
    bg = crop(P, s["yaw"], s["pitch"], s["width_deg"], s["height_deg"], w, h)
    K = 3                                                         # the surroundings: 3× the sprite box
    big = crop(P, s["yaw"], s["pitch"], s["width_deg"] * K, s["height_deg"] * 1.6, w * K, int(h * 1.6))
    bh, bw = big.shape[:2]; inner = np.zeros((bh, bw), bool)
    oy, ox = int(h * 0.3), w * (K - 1) // 2; inner[oy:oy + h, ox:ox + w] = True
    Lb = lum(big); ring = ~inner
    # light: a plane fitted to the blurred brightness round the figure — its slope points to the light
    Lbb = cv2.GaussianBlur(Lb, (0, 0), max(4, w / 8))
    yy, xx = np.mgrid[0:bh, 0:bw].astype(np.float32)
    M = np.c_[np.ones(ring.sum()), (xx[ring] - bw / 2) / bw, (yy[ring] - bh / 2) / bh]
    c, *_ = np.linalg.lstsq(M, Lbb[ring], rcond=None)
    d = np.array([c[1], c[2] * 0.6], np.float32); g = np.linalg.norm(d)
    d = d / (g + 1e-6); d[1] = min(d[1], -0.35); d = d / np.linalg.norm(d);   # light from above
    strength = float(np.clip(g / max(c[0], 1) * 1.5, 0.15, 0.6))
    bright = Lb[ring] > np.percentile(Lb[ring], 96)
    light_col = big[ring][bright].mean(0); light_col = light_col / max(light_col.max(), 1) * 255
    # levels: the figure's black / white end where the painting's do
    fig = al > 0.5; Lf = lum(rgb)
    fb, fw = np.percentile(Lf[fig], [2, 98]); pb, pw = np.percentile(Lb[ring], [3, 97])
    tb, tw = min(max(fb, pb * 0.95), fb + 12), max(min(fw, pw * 0.95), fw * 0.86)   # gentle: never crush a face
    nL = tb + (Lf - fb) * (tw - tb) / max(fw - fb, 1)
    rgb = rgb * (nL / np.maximum(Lf, 1))[..., None]
    # colour: a share of the painting's own cast
    cast = big[ring].mean(0); cast = cast / max(lum(cast[None])[0], 1)
    lc = light_col / max(lum(light_col[None])[0], 1)
    tint = np.clip((0.7 + 0.3 * cast) * (0.85 + 0.15 * lc), 0.9, 1.1); rgb = rgb * tint / lum(tint[None])[0]   # a tint, no hue change
    # directional light across the figure, a rim on the lamp side
    ys, xs = np.nonzero(fig); cx, cy = xs.mean(), ys.mean(); span = max(np.ptp(xs), np.ptp(ys) * 0.5, 1)
    fy, fx = np.mgrid[0:h, 0:w].astype(np.float32)
    side = np.clip(((fx - cx) * d[0] + (fy - cy) * d[1]) / (span / 2), -1, 1)
    rgb = rgb * (1 + strength * 0.6 * side)[..., None]
    ab = cv2.GaussianBlur(al, (0, 0), 2.0); gy, gx = np.gradient(ab)
    nrm = np.sqrt(gx ** 2 + gy ** 2) + 1e-6
    facing = np.clip(-(gx * d[0] + gy * d[1]) / nrm, 0, 1)          # outward normal towards the light
    band = np.clip(al - cv2.erode(al, np.ones((5, 5))), 0, 1)
    band = cv2.GaussianBlur(band, (0, 0), 1.0)
    rim = band * facing * strength * 1.2
    rgb = rgb * (1 - rim[..., None] * 0.5) + light_col * rim[..., None] * 0.5
    # softness and grain of the painting
    hp = Lb - cv2.GaussianBlur(Lb, (0, 0), 1.5); grain = float(np.clip(hp[ring].std(), 1.0, 6.0))
    rgb = cv2.GaussianBlur(rgb, (0, 0), 0.6)
    rng = np.random.default_rng(abs(hash(name)) % 2 ** 32)
    rgb = rgb + rng.normal(0, grain * 0.7, (h, w))[..., None]
    al2 = cv2.GaussianBlur(al, (0, 0), 0.9)
    al2 = np.where(cv2.erode(fig.astype(np.uint8), np.ones((5, 5))) > 0, al, al2)   # soft rim, solid inside
    # cast shadow on the floor away from the light, faded before the canvas edges
    foot = ys.max(); fw_ = np.ptp(xs)
    sx = -d[0]; L_ = (np.ptp(ys)) * 0.28
    sh = np.zeros((h, w), np.float32)
    for t in np.linspace(0, 1, 24):
        ccx = cx + sx * L_ * t; ccy = foot - 2 + abs(sx) * 0 + t * 2
        rx = fw_ * (0.42 - 0.12 * t); ry = max(3.0, np.ptp(ys) * 0.022)
        e = np.clip(1 - (((fx - ccx) / rx) ** 2 + ((fy - ccy) / ry) ** 2), 0, 1)
        sh = np.maximum(sh, e * (1 - t) ** 1.2)
    sh = cv2.GaussianBlur(sh, (0, 0), max(2.0, np.ptp(ys) * 0.012)) * 0.45 * (0.6 + strength)
    # contact shadow right under the shoes: dark, tight (each shoe's columns at the feet line)
    cols = np.nonzero(fig[max(0, foot - 6):foot + 1].any(0))[0]
    if len(cols):
        ct = np.zeros((h, w), np.float32)
        for x in cols: ct[max(0, foot - 1):min(h, foot + 3), x] = 1
        ct = cv2.GaussianBlur(cv2.dilate(ct, np.ones((3, 7))), (0, 0), 2.5)
        sh = np.maximum(sh, np.clip(ct * 1.6, 0, 0.85))
    edge = np.minimum.reduce([fx, w - 1 - fx, fy * 0 + 99, h - 1 - fy]) / 10.0
    sh = sh * np.clip(edge, 0, 1)
    shade = (bg * 0.35)
    outA = al2 + sh * (1 - al2)
    outC = (rgb * al2[..., None] + shade * (sh * (1 - al2))[..., None]) / np.maximum(outA[..., None], 1e-4)
    # keep sprite_match's own contact shadow where it is darker / stronger
    keep = (A0[..., 3] / 255 > outA) & ~fig
    outC[keep] = A0[..., :3][keep]; outA[keep] = A0[..., 3][keep] / 255
    out = np.dstack([np.clip(outC, 0, 255), np.clip(outA * 255, 0, 255)]).astype(np.uint8)
    Image.fromarray(out, "RGBA").save(OUT / f"{name}.png")
    # preview: before | after over the painting, 2×
    def comp(a):
        a = a.astype(np.float32); k = a[..., 3:] / 255
        return np.clip(bg * (1 - k) + a[..., :3] * k, 0, 255).astype(np.uint8)
    pv = np.concatenate([comp(A0), comp(out)], 1)
    Image.fromarray(pv).resize((pv.shape[1] * 2 // 2, pv.shape[0] * 2 // 2)).save(OUT / f"{name}.jpg", quality=88)
    print(f"{name}: light dir {d.round(2)} strength {strength:.2f}, levels {fb:.0f}-{fw:.0f} → {tb:.0f}-{tw:.0f}, grain {grain:.1f}")


for n in sys.argv[3:]:
    settle(n)
