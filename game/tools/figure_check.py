#!/usr/bin/env python3
"""Figures against the painting: light and sharpness (round table 2026-12-06 zone 2, decision 7; designer.md 4.2 —
«вклеенность»). Measures what tools/sprite_match.py corrects, after it ran, as the player sees it: each sprite of
data/world/people_sprites.yaml (assets/people/<image>.png) laid over its panorama at its yaw / pitch / size.

  lum      |mean luminance of the figure − mean luminance of the ring| / ring (designer.md 4.2) — REPORTED ONLY:
           on the accepted zone 1 figures it is 15…77 % (a dark coat against sunlit stone is the clothes, not the
           light), so it cannot be a verdict
  light    highlights: 95th percentile of the figure's luminance / the ring's — the light falling on both; verdict
           when outside [1/light_max_ratio, light_max_ratio]
  warm     difference of warmth (R − B, 0…255) figure vs ring — reported
  sharp    detail of the figure / detail of the ring (std of the 1-px high-pass at the painting's scale), max(a/b, b/a)
  shadow   mean opacity of the sprite just under the feet, outside the body (the contact shadow is in the sprite);
           not judged when the sprite is cut at the bottom by something in front (the fountain before the car)

Thresholds: game/data/qa/pano_qa.yaml (section figure), set so that the accepted zone 1 figures pass (06.12):
light 0.34…1.50, sharp ≤ 2.85 there. This is a coarse check: it catches a figure lit for another room or a
missing shadow, not a subtle mismatch. Explained places: `accepted` (what: <sprite id>, where: <VP>, why).

  python3 game/tools/figure_check.py [--zone zone1|zone2] [--pano-dir DIR] [--sheet out.jpg]
Exit code: 0 — nothing over the thresholds, 1 — figures listed, 2 — setup error.
Libraries: numpy, scipy, Pillow, PyYAML — commercial use allowed.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import obj_match as om  # noqa: E402
import pano_geom as pg  # noqa: E402

PANO_W = 4096          # measured at the painting's own resolution


def luma(a: np.ndarray) -> np.ndarray:
    return a[..., 0] * 0.2126 + a[..., 1] * 0.7152 + a[..., 2] * 0.0722


def place(s: dict, W: int) -> tuple[int, int, int, int]:
    """Sprite rectangle in the equirect (x0, y0, w, h) — the overlay quad, linear in angle (small sprites)."""
    H = W // 2
    ppd = W / 360.0
    w = max(2, int(round(s["width_deg"] * ppd)))
    h = max(2, int(round(s["height_deg"] * ppd)))
    xc, yc = pg.angles_to_pix(s["yaw"], s["pitch"], W)
    return int(round(float(xc) - w / 2)), int(round(float(yc) - h / 2)), w, h


def measure(pano: np.ndarray, sprite: np.ndarray, s: dict, cfg: dict) -> dict:
    W = pano.shape[1]
    x0, y0, w, h = place(s, W)
    sp = np.asarray(Image.fromarray(sprite).resize((w, h), Image.LANCZOS), np.float32)
    rgb, al = sp[..., :3], sp[..., 3] / 255.0
    body = al > 0.85
    if body.sum() < 20:
        return {"skip": "figure too small"}
    cols = np.arange(x0, x0 + w) % W
    ys = np.clip(np.arange(y0, y0 + h), 0, pano.shape[0] - 1)
    under = pano[ys][:, cols]
    # what the player sees: the sprite over the painting
    comp = rgb * al[..., None] + under * (1 - al[..., None])
    # ring: 1…(0.35 × figure width) around the silhouette, in the painting, not covered by the sprite at all
    pad = max(4, int(0.35 * w))
    X0, Y0 = x0 - pad, y0 - pad
    colsR = np.arange(X0, X0 + w + 2 * pad) % W
    ysR = np.arange(Y0, Y0 + h + 2 * pad)
    okY = (ysR >= 0) & (ysR < pano.shape[0])
    big = np.zeros((len(ysR), len(colsR)), bool)
    big[pad:pad + h, pad:pad + w] = al > 0.02
    ring = ndimage.binary_dilation(big, iterations=pad) & ~ndimage.binary_dilation(big, iterations=2)
    ring &= okY[:, None]
    region = pano[np.clip(ysR, 0, pano.shape[0] - 1)][:, colsR]
    ring_px = region[ring]
    fig_px = comp[body]
    ly_f, ly_r = float(luma(fig_px).mean()), float(luma(ring_px).mean())
    out = {"lum_fig": ly_f, "lum_ring": ly_r, "lum": abs(ly_f - ly_r) / max(ly_r, 1.0),
           "light": float(np.percentile(luma(fig_px), 95) / max(np.percentile(luma(ring_px), 95), 1.0)),
           "warm": float((fig_px[:, 0] - fig_px[:, 2]).mean() - (ring_px[:, 0] - ring_px[:, 2]).mean())}
    # detail at the painting's scale
    L = luma(region)
    Lc = L.copy()
    Lc[pad:pad + h, pad:pad + w] = luma(comp)
    hf = Lc - ndimage.gaussian_filter(Lc, 1.0)
    inner = ndimage.binary_erosion(body, iterations=2)
    inner_big = np.zeros_like(big)
    inner_big[pad:pad + h, pad:pad + w] = inner
    ring_in = ring & ~ndimage.binary_dilation(big, iterations=3)
    a = float(np.std(hf[inner_big])) if inner_big.sum() > 20 else float("nan")
    b = float(np.std(hf[ring_in])) if ring_in.sum() > 20 else float("nan")
    out["sharp_fig"], out["sharp_ring"] = a, b
    out["sharp"] = max(a / max(b, 0.3), b / max(a, 0.3)) if np.isfinite(a) and np.isfinite(b) else float("nan")
    # contact shadow: the band just under the body's lowest rows, outside the body
    rows = np.where(body.any(1))[0]
    yb = rows.max()
    band = np.zeros_like(body)
    bcols = np.where(body[max(0, yb - max(2, h // 20)):yb + 1].any(0))[0]
    if len(bcols):
        band[yb + 2:min(h, yb + 2 + max(2, h // 15)), bcols.min():bcols.max() + 1] = True   # past the soft edge
    band &= ~body
    out["shadow"] = float(al[band].mean()) if band.sum() else 0.0
    bw = np.where(body.any(0))[0]
    out["cut_bottom"] = bool(yb >= h - 2 or (len(bw) and body[yb].sum() > 0.5 * (bw.max() - bw.min() + 1)))
    out["shadow_in_sprite"] = bool(band.sum())
    return out


def run(zone_name: str, cfg: dict, pano_dir: Path | None = None) -> dict:
    zone = cfg["zones"][zone_name]
    fc = cfg["figure"]
    pano_dir = Path(pano_dir) if pano_dir else pg.GAME / "assets" / "pano"
    pano_of = pg.viewpoints()
    sprites = yaml.safe_load((pg.GAME / "data" / "world" / "people_sprites.yaml").read_text(encoding="utf-8"))["sprites"]
    res = {"figures": [], "fail": [], "_P": {}}
    for s in sprites:
        v = s["vp"]
        if v not in zone["viewpoints"]:
            continue
        f = pano_dir / f"{pano_of.get(v, '')}.jpg"
        img = pg.GAME / "assets" / "people" / f"{s['image']}.png"
        if not f.exists() or not img.exists():
            continue
        if v not in res["_P"]:
            res["_P"][v] = pg.load_pano(f, PANO_W)
        r = measure(res["_P"][v], np.asarray(Image.open(img).convert("RGBA")), s, fc)
        r.update({"id": s["id"], "vp": v, "image": s["image"], "yaw": s["yaw"], "pitch": s["pitch"], "s": s})
        if "skip" in r:
            res["figures"].append(r)
            continue
        why = []
        lm = fc["light_max_ratio"]
        if not (1.0 / lm <= r["light"] <= lm):
            why.append(f"light ×{r['light']:.2f} of the painting around it (highlights)")
        if np.isfinite(r["sharp"]) and r["sharp"] > fc["sharp_max_ratio"]:
            why.append(f"sharpness ×{r['sharp']:.1f} " + ("sharper" if r["sharp_fig"] > r["sharp_ring"] else "softer"))
        if r["shadow"] < fc["shadow_min"] and not r["cut_bottom"]:
            why.append(f"no contact shadow (opacity {r['shadow']:.2f})")
        r["why"] = why
        r["bad"] = bool(why) and not om._accepted(zone, s["id"], v)
        res["figures"].append(r)
        if r["bad"]:
            res["fail"].append(f"{s['id']} @ {v} (yaw {s['yaw']:.0f}°): " + "; ".join(why))
    return res


def sheet(res: dict, out: Path) -> int:
    cells = []
    for r in res["figures"]:
        if "skip" in r:
            continue
        P = res["_P"][r["vp"]]
        s = r["s"]
        x0, y0, w, h = place(s, P.shape[1])
        pad = int(0.6 * max(w, h))
        cols = np.arange(x0 - pad, x0 + w + pad) % P.shape[1]
        ys = np.clip(np.arange(y0 - pad // 2, y0 + h + pad // 2), 0, P.shape[0] - 1)
        crop = P[ys][:, cols].copy()
        sp = np.asarray(Image.open(pg.GAME / "assets" / "people" / f"{s['image']}.png").convert("RGBA").resize(
            (w, h), Image.LANCZOS), np.float32)
        a = sp[..., 3:] / 255.0
        sub = crop[pad // 2:pad // 2 + h, pad:pad + w]
        crop[pad // 2:pad // 2 + h, pad:pad + w] = sp[..., :3] * a + sub * (1 - a)
        im = Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8))
        im.thumbnail((300, 300))
        cells.append((im, f"{r['id']} @ {r['vp']}", f"light x{r['light']:.2f} sharp x{r['sharp']:.1f} "
                      f"shadow {r['shadow']:.2f}", r["bad"]))
    return om.write_sheet(cells, out)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--zone", default="zone1")
    ap.add_argument("--pano-dir", default="")
    ap.add_argument("--config", default=str(om.CONFIG))
    ap.add_argument("--sheet", default="")
    a = ap.parse_args()
    cfg = om.load_config(Path(a.config))
    try:
        res = run(a.zone, cfg, Path(a.pano_dir) if a.pano_dir else None)
    except (FileNotFoundError, KeyError) as e:
        print(f"figure_check: setup error: {e}")
        return 2
    print(f"== figure_check {a.zone}")
    for r in res["figures"]:
        if "skip" in r:
            print(f"  --   {r['id']:18s} @ {r['vp']:11s} {r['skip']}")
            continue
        print(f"  {'BAD ' if r['bad'] else ('expl' if r['why'] else 'ok  ')} {r['id']:18s} @ {r['vp']:11s} "
              f"light ×{r['light']:.2f}, lum {r['lum'] * 100:4.0f}% (info), warm {r['warm']:+5.1f}, "
              f"sharp ×{r['sharp']:.2f}, shadow {r['shadow']:.2f}")
    if a.sheet:
        sheet(res, Path(a.sheet))
    print(f"\nfigure_check: {'НЕ ГОДНО' if res['fail'] else 'годно'} — {len(res['fail'])} figure(s)")
    for f in res["fail"]:
        print("  - " + f)
    return 1 if res["fail"] else 0


if __name__ == "__main__":
    sys.exit(main())
