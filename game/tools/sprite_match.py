#!/usr/bin/env python3
"""Brief 38: people, the car and puzzle marks must look like PART of an AI-painted panorama, not pasted on it.

For every viewpoint with a painted panorama (art_src/painted/<panorama>.jpg) this post-processes what the engine lays
over it, against the painting around each sprite:

  people   assets/people/<sprite>@<VP>.png (render_people.sh keeps the raw render and the silhouette in
           art_src/painted/masks/): softness and grain of the painting (it is ~11 px/deg, the sprites 24), light and
           colour pulled to the painting around the figure (luminance gain, warm/cool cast, contrast), a soft matte
           edge, a contact shadow at the feet, the cast shadow tinted and softened, haze with distance, and occlusion
           re-derived from the painting where it differs from the blockout (art_src/painted/<VP>_occluders.json:
           {"<sprite image>": {"ignore_blockout": true, "hide": [[[yaw, pitch], …], …]}} — yaw/pitch of the viewpoint).
  layers   assets/layers/MARK-*@VP-… (puzzle marks the engine draws exactly): pressed into the painted ground —
           the ground's own colour, darker, soft edge.

  python3 game/tools/sprite_match.py people|layers|all [--only=<sprite image>,…]
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw
from scipy import ndimage

GAME = Path(__file__).resolve().parent.parent
PAINTED = GAME / "art_src" / "painted"
PX_PER_DEG_PAINT = 4096 / 360.0
PRESSED = {"MARK-ALLEY-TRACKS"}
SIG_COLLECT: dict = {}        # (vp, anchor) → softness of each figure (first pass)
ONLY: set = set()             # --only=<image>,<image>: rewrite just these sprites (people)
SIG_SHARED: dict = {}         # (vp, anchor) → the shared softness (second pass)            # marks pressed into the ground; other MARK- layers are things lying there


def painted_vps() -> dict:
    vps = yaml.safe_load((GAME / "data" / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
    return {v["id"]: PAINTED / f"{v['panorama']}.jpg" for v in vps if (PAINTED / f"{v.get('panorama')}.jpg").exists()}


def _pano_region(pano: np.ndarray, yaw: float, pitch: float, wdeg: float, hdeg: float) -> np.ndarray:
    H, W = pano.shape[:2]
    x0 = int(((0.5 + (yaw - wdeg / 2) / 360.0) % 1.0) * W)
    x1 = x0 + max(2, int(wdeg / 360.0 * W))
    y0 = int((0.5 - (pitch + hdeg / 2) / 180.0) * H)
    y1 = int((0.5 - (pitch - hdeg / 2) / 180.0) * H)
    xs = np.arange(x0, x1) % W
    return pano[max(y0, 0):min(y1, H)][:, xs]


def _ycc(a: np.ndarray) -> np.ndarray:
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    y = 0.299 * r + 0.587 * g + 0.114 * b
    return np.stack([y, b - y, r - y], -1)


def _rgb(c: np.ndarray) -> np.ndarray:
    y, cb, cr = c[..., 0], c[..., 1], c[..., 2]
    r = cr + y
    b = cb + y
    g = (y - 0.299 * r - 0.114 * b) / 0.587
    return np.stack([r, g, b], -1)


def _polys_mask(polys: list, s: dict, w: int, h: int) -> np.ndarray:
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    for poly in polys:
        pts = []
        for yw, pt in poly:
            dy = ((yw - s["yaw"] + 180) % 360) - 180
            pts.append(((dy / s["width_deg"] + 0.5) * w, (0.5 - (pt - s["pitch"]) / s["height_deg"]) * h))
        d.polygon(pts, fill=255)
    return ndimage.gaussian_filter(np.asarray(m, np.float32) / 255.0, 1.6)


def raw_stamp(raw: Path) -> str:
    """The render a base belongs to: a hash of the raw render's bytes — the same on every clone (an mtime is not:
    a fresh checkout re-dated the bases and the place offsets were applied a second time, 30.12)."""
    return hashlib.sha1(raw.read_bytes()).hexdigest()[:16] if raw.exists() else "none"


def sprite_place() -> None:
    """Sprites moved onto the painted ground (art_src/painted/<VP>_sprite_place.json: {image: {dyaw, dpitch, scale}}).
    scale (optional) — the figure moved nearer / farther: its angular size × scale and dist / scale (the bottom of the
    sprite is then where dpitch puts it, from the scaled centre). The offset is applied once per render: the render's
    own yaw/pitch/size/dist are kept in the mask folder."""
    sp_path = GAME / "data" / "world" / "people_sprites.yaml"
    text = sp_path.read_text(encoding="utf-8")
    head = "".join(l for l in text.splitlines(True) if l.startswith("#"))
    doc = yaml.safe_load(text)
    base_p = PAINTED / "masks" / "sprite_base.json"
    base = json.loads(base_p.read_text()) if base_p.exists() else {}
    moved = 0
    for s in doc["sprites"]:
        f = PAINTED / f"{s['vp']}_sprite_place.json"
        ov = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {}
        key = s["image"]
        raw = PAINTED / "masks" / f"{key}.raw.png"
        stamp = raw_stamp(raw)
        b0 = base.get(key)
        if b0 is None or b0.get("stamp") != stamp:     # a fresh render: its own position is the base
            b0 = {"yaw": s["yaw"], "pitch": s["pitch"], "stamp": stamp}
            base[key] = b0
        for k_, v_ in (("w", s["width_deg"]), ("h", s["height_deg"]), ("dist", s.get("dist"))):
            b0.setdefault(k_, v_)                       # bases written before `scale` hold the render's own size
        o = ov.get(key, {})
        k = float(o.get("scale", 1.0))
        s["yaw"] = round((b0["yaw"] + float(o.get("dyaw", 0.0))) % 360, 2)
        s["pitch"] = round(b0["pitch"] + float(o.get("dpitch", 0.0)), 2)
        s["width_deg"] = round(float(b0["w"]) * k, 2)
        s["height_deg"] = round(float(b0["h"]) * k, 2)
        if b0.get("dist") is not None:
            s["dist"] = round(float(b0["dist"]) / k, 1)
        moved += 1 if o else 0
    base_p.write_text(json.dumps(base, indent=1))
    sp_path.write_text(head + yaml.safe_dump(doc, allow_unicode=True, sort_keys=False, width=160), encoding="utf-8")
    if moved:
        print(f"sprite_match: {moved} sprite(s) moved onto the painted ground")


def people() -> None:
    sprite_place()
    vps = painted_vps()
    sprites = yaml.safe_load((GAME / "data" / "world" / "people_sprites.yaml").read_text(encoding="utf-8"))["sprites"]
    for vp, pano_path in vps.items():
        pano = np.asarray(Image.open(pano_path).convert("RGB"), np.float32)
        occl_path = PAINTED / f"{vp}_occluders.json"
        occl = json.loads(occl_path.read_text()) if occl_path.exists() else {}
        for s in sprites:
            if s["vp"] != vp:
                continue
            name = s["image"]
            raw_p, sil_p = PAINTED / "masks" / f"{name}.raw.png", PAINTED / "masks" / f"{name}.S.png"
            out_p = GAME / "assets" / "people" / f"{name}.png"
            if not raw_p.exists() or not sil_p.exists():
                print(f"sprite_match: {name}: no raw render / silhouette — run tools/render_people.sh")
                continue
            o = occl.get(name, {})
            occ_p = PAINTED / "masks" / f"{name}.occ.png"
            base = Image.open(raw_p if o.get("ignore_blockout") else occ_p).convert("RGBA")
            relit_p = PAINTED / "masks" / f"{name}.relit.png"
            # IC-Light result still belongs to this render if it has the same size (a new model / pose changes it);
            # a re-render with the same figure keeps the relit colours (tools/figure_relight.py costs money)
            relit = relit_p.exists() and Image.open(relit_p).size == Image.open(raw_p).size
            if relit:                      # pilot 02c: IC-Light's figure (colours), the render's alpha / occlusion
                rl = np.asarray(Image.open(relit_p).convert("RGBA"), np.float32)
                bb = np.asarray(base, np.float32)
                bb[..., :3] = rl[..., :3]
                base = Image.fromarray(bb.astype(np.uint8), "RGBA")
            a = np.asarray(base, np.float32) / 255.0
            rgb, alpha = a[..., :3] * 255.0, a[..., 3]
            h, w = alpha.shape
            sil = np.asarray(Image.open(sil_p).convert("L").resize((w, h)), np.float32) / 255.0
            fig = (sil > 0.5) & (alpha > 0.02)
            shadow = (alpha > 0.02) & ~fig
            # --- the painting around the figure: below the waist (ground and wall at the same depth)
            ring = _pano_region(pano, s["yaw"], s["pitch"] - s["height_deg"] * 0.15, s["width_deg"] * 2.2, s["height_deg"] * 1.1)
            bg = _ycc(ring.reshape(-1, 3))
            bg_y, bg_c = np.median(bg[:, 0]), np.median(bg[:, 1:], axis=0)
            hf = ring.mean(-1) - ndimage.gaussian_filter(ring.mean(-1), 1.2)
            grain = float(np.std(hf))
            if fig.sum() < 20:
                continue
            c = _ycc(rgb)
            fy, fstd = np.mean(c[fig, 0]), np.std(c[fig, 0]) + 1e-3
            gain = float(np.clip(bg_y * 1.0 / max(fy, 1.0), 0.5, 1.45))     # as bright as its surroundings
            if relit:                     # IC-Light already lit it: only a nudge (dark clothes stay dark)
                gain = float(np.clip(gain ** 0.3, 0.85, 1.12))
            con = float(np.clip(np.std(bg[:, 0]) * 0.95 / (fstd * gain), 0.9, 2.2)) if not relit else 1.0   # the surroundings' contrast after the exposure
            c = c * gain                                     # exposure: luminance and chroma together
            c[..., 0] = (c[..., 0] - fy * gain) * con + fy * gain
            # the light's colour: a gentle cast towards the surroundings' tint (their own colours stay — no green faces)
            c[..., 1:] = c[..., 1:] * 0.95 + np.clip(bg_c, -40, 40) * 0.18
            # in the shade of a building the painting has no direct sun: flatten the render's sun side, less chroma
            dark_bg = float(np.clip((90.0 - bg_y) / 50.0, 0.0, 1.0))
            if dark_bg > 0:
                yl = c[..., 0]
                c[..., 0] = yl * (1 - 0.12 * dark_bg) + ndimage.gaussian_filter(yl, 3) * 0.12 * dark_bg
                c[..., 1:] *= 1.0 - 0.05 * dark_bg
            # haze with distance (the painting's air): a little of the surroundings' colour
            haze = float(np.clip((s.get("dist", 10.0) - 8.0) / 150.0, 0.0, 0.08))
            c = c * (1 - haze) + np.array([bg_y, *bg_c]) * haze
            # highlights roll off instead of clipping (pale faces)
            yv = c[..., 0]
            c[..., 0] = np.where(yv > 185, 185 + (yv - 185) / (1 + (yv - 185) / 70.0), yv)
            out = _rgb(c)
            # --- softness of the painting: it carries ~11 px/deg, the sprite 24 → blur to the same detail, then grain
            sig = max(0.5, (s["px"][1] / max(s["height_deg"], 1e-3)) / PX_PER_DEG_PAINT * 0.35)
            base_sig = sig
            # round 2: the painting around the figure may be softer still (depth of field, haze): the figure gets
            # the same detail — its high-frequency energy (at the painting's scale) brought to the surroundings'
            k_ds = max(1, int(round((s["px"][1] / max(s["height_deg"], 1e-3)) / PX_PER_DEG_PAINT)))
            def _hf(img2d: np.ndarray, m: np.ndarray | None = None) -> float:
                hf2 = img2d - ndimage.gaussian_filter(img2d, 1.0)
                return float(np.std(hf2[m] if m is not None else hf2))
            ring_l = ring.mean(-1)
            bg_hf = _hf(ring_l)
            lum0 = out.mean(-1)
            inner = ndimage.binary_erosion(fig, iterations=3)
            for _ in range(8):
                test = ndimage.gaussian_filter(lum0, sig)[::k_ds, ::k_ds]
                m_ds = inner[::k_ds, ::k_ds]
                if m_ds.sum() < 30 or _hf(test, m_ds) <= bg_hf * 1.05:
                    break
                sig *= 1.25
            sig = min(sig, base_sig * 1.9, 6.0)
            # figures standing together (one anchor) are at one distance: one softness for all of them
            if SIG_SHARED.get((vp, round(float(np.log(max(float(s.get("dist", 10.0)), 1.0)) / np.log(1.6))))) is not None:
                sig = SIG_SHARED[(vp, round(float(np.log(max(float(s.get("dist", 10.0)), 1.0)) / np.log(1.6))))]
            else:
                SIG_COLLECT.setdefault((vp, round(float(np.log(max(float(s.get("dist", 10.0)), 1.0)) / np.log(1.6)))), []).append(sig)
            # the head (top ~14 % of the figure) is not softened, it gets a little local contrast instead: faces read
            rows_f = np.where(fig.any(1))[0]
            head = np.zeros_like(fig, dtype=np.float32)
            if len(rows_f):
                hb = rows_f.min() + int((rows_f.max() - rows_f.min()) * 0.14)
                head[: hb + 1] = 1.0
                head = ndimage.gaussian_filter(head, 4) * fig
            for k in range(3):
                soft = ndimage.gaussian_filter(out[..., k], sig)
                sharp = ndimage.gaussian_filter(out[..., k], sig * 0.6) + (out[..., k] - ndimage.gaussian_filter(out[..., k], 2.0)) * 0.15
                out[..., k] = soft * (1 - head) + sharp * head
            rng = np.random.default_rng(abs(hash(name)) % 2**32)
            out += rng.normal(0, min(grain * 0.25, 2.0), out.shape[:2])[..., None] * (1 - head[..., None] * 0.7)   # film grain only, not the painting's texture
            # --- light wrap: the painting's light bleeds over the figure's rim (2–3 px band), so it sits in the air
            ring_rgb = np.median(ring.reshape(-1, 3), axis=0)
            band = fig & ~ndimage.binary_erosion(fig, iterations=max(3, int(sig * 2.5)))
            bandw = ndimage.gaussian_filter(band.astype(np.float32), max(1.0, sig)) * fig
            out = out * (1 - 0.45 * bandw[..., None]) + ring_rgb * 0.45 * bandw[..., None]
            # colours just outside the silhouette = the nearest figure colour (a soft matte must not pull in the
            # black of the transparent render: that drew a dark outline)
            _, (iy, ix) = ndimage.distance_transform_edt(~fig, return_indices=True)
            out = np.where(fig[..., None], out, out[iy, ix])
            # --- matte: soft edge, no hard cut-out
            fa = ndimage.gaussian_filter(np.where(fig, alpha, 0.0), sig * 1.1 + 1.5 * k_ds * 0.5)
            fa = np.clip(fa * 1.1, 0, 1) * (ndimage.binary_dilation(fig, iterations=2 + int(1.5 * k_ds)))
            # --- cast shadow: the painting's own shade colour, soft, not black
            # the ground right under the feet (not the wall behind): its own colour in shade
            gnd = _pano_region(pano, s["yaw"], s["pitch"] - s["height_deg"] * 0.5, s["width_deg"] * 1.4, s["height_deg"] * 0.12)
            shade_col = (np.median(gnd.reshape(-1, 3), axis=0) if gnd.size else ring_rgb) * 0.38
            sa = ndimage.gaussian_filter(np.where(shadow, alpha, 0.0), 2.2) * 0.7
            # --- contact shadow / occlusion at the feet
            rows = np.where(fig.any(1))[0]
            cols = np.where(fig.any(0))[0]
            yb = rows.max()
            fw = cols.max() - cols.min() + 1
            yy, xx = np.mgrid[0:h, 0:w]
            cx = (cols.min() + cols.max()) / 2
            # ground contact: under every column the ground line (lower envelope of the bottom outline); the darkness
            # fades with the gap between the figure's bottom and the ground (wheels and soles touch, the body is AO)
            bottom = np.full(w, -1)
            for x in cols:
                bottom[x] = np.where(fig[:, x])[0].max()
            xs_b = cols
            ys_b = bottom[cols].astype(np.float32)
            # lower envelope: running max over a window of ~a wheel / foot width
            win = max(3, int(fw * 0.18))
            env = ndimage.maximum_filter1d(ys_b, win, mode="nearest")
            env = ndimage.uniform_filter1d(env, max(3, win // 2), mode="nearest")
            scale_px = max(4.0, (rows.max() - rows.min()) * 0.035)
            ca = np.zeros((h, w), np.float32)
            for i, x in enumerate(xs_b):
                gap = max(0.0, env[i] - ys_b[i])
                strength = float(np.exp(-gap / (scale_px * 2.5)))
                y_from = int(ys_b[i]) - int(scale_px * 0.3)
                y_to = min(h - 1, int(env[i] + scale_px * 0.8))
                ca[max(0, y_from):y_to + 1, x] = np.maximum(ca[max(0, y_from):y_to + 1, x], strength)
            ca = ndimage.gaussian_filter(ca, max(1.5, scale_px * 0.35)) * 0.65
            ell = np.clip(1 - (((xx - cx) / (fw * 0.55)) ** 2 + ((yy - yb) / scale_px) ** 2), 0, 1)
            ca = np.maximum(ca, ndimage.gaussian_filter(ell, 1.5) * 0.4)
            sa = np.clip(sa + ca * (1 - sa), 0, 0.85)
            # composite: shadow under the figure
            A = fa + sa * (1 - fa)
            col = (out * fa[..., None] + shade_col * (sa * (1 - fa))[..., None]) / np.maximum(A[..., None], 1e-4)
            # --- occlusion from the painting
            if o.get("hide"):
                A = A * (1 - _polys_mask(o["hide"], s, w, h))
            res = np.dstack([np.clip(col, 0, 255), np.clip(A * 255, 0, 255)]).astype(np.uint8)
            if ONLY and name not in ONLY:
                continue                   # --only: the others are measured (shared softness) but not rewritten
            Image.fromarray(res, "RGBA").save(out_p, optimize=True)
            print(f"sprite_match: {name}: gain {gain:.2f}, haze {haze:.2f}, blur {sig:.2f}px, grain {grain:.1f}"
                  + (", painted occluders" if o else ""))


def layers() -> None:
    vps = painted_vps()
    il = GAME / "data" / "world" / "item_layers.yaml"
    if not il.exists():
        return
    items = (yaml.safe_load(il.read_text(encoding="utf-8")) or {}).get("items") or {}
    for vp, pano_path in vps.items():
        pano = np.asarray(Image.open(pano_path).convert("RGB"), np.float32)
        for iid, ent in items.items():
            if not iid.startswith("MARK-"):
                continue
            for sh in ent.get("shown_in", []):
                if sh.get("vp") != vp:
                    continue
                p = GAME / "assets" / "layers" / f"{sh['image']}.png"
                keep = PAINTED / "masks" / f"{sh['image']}.raw.png"       # the render as made (idempotent re-runs)
                if (PAINTED / "layers" / f"{sh['image']}.png").exists():
                    keep = PAINTED / "layers" / f"{sh['image']}.png"         # painted over the render (round 3)
                elif not keep.exists() or keep.stat().st_mtime < p.stat().st_mtime - 1:
                    keep.parent.mkdir(parents=True, exist_ok=True)
                    Image.open(p).save(keep)
                im = np.asarray(Image.open(keep).convert("RGBA"), np.float32)
                h, w = im.shape[:2]
                ground = _pano_region(pano, sh["yaw"], sh["pitch"], sh["width_deg"], sh["height_deg"])
                g = np.asarray(Image.fromarray(ground.astype(np.uint8)).resize((w, h), Image.BILINEAR), np.float32)
                a = im[..., 3] / 255.0
                if iid not in PRESSED:
                    # a thing lying in the world (the pier coat and hat): it must read at once — only the light's
                    # colour of the spot, a little softness and a soft contact shadow round it; never darker than
                    # 1.35 × its surroundings
                    gy = float(np.median(g.mean(-1)))
                    rgb = im[..., :3]
                    fy = float(rgb[a > 0.5].mean()) if (a > 0.5).any() else 1.0
                    gain = float(np.clip(max(gy * 1.35 / max(fy, 1), 0.75), 0.75, 1.15))
                    tint = np.median(g.reshape(-1, 3), axis=0)
                    tint = tint / max(tint.mean(), 1)
                    col = rgb * gain * (0.85 + 0.15 * tint)
                    for k in range(3):
                        col[..., k] = ndimage.gaussian_filter(col[..., k], 0.6)
                    obj = ndimage.gaussian_filter(a, 0.8)
                    shd = np.clip(ndimage.gaussian_filter(ndimage.binary_dilation(a > 0.5, iterations=3).astype(np.float32), 2.5) - obj, 0, 1) * 0.45
                    A = obj + shd * (1 - obj)
                    out = (col * obj[..., None] + g * 0.35 * (shd * (1 - obj))[..., None]) / np.maximum(A[..., None], 1e-4)
                    Image.fromarray(np.dstack([np.clip(out, 0, 255), np.clip(A, 0, 1) * 255]).astype(np.uint8), "RGBA").save(p, optimize=True)
                    if keep.parent.name == "masks":
                        keep.touch()              # the kept render stays newer than its output: re-runs never re-process
                    print(f"sprite_match: object layer {iid} matched (gain {gain:.2f})")
                    continue
                lum = im[..., :3].mean(-1)
                top = max(np.percentile(lum[a > 0.1], 95) if (a > 0.1).any() else 1.0, 1.0)
                rel = np.clip(lum / top, 0, 1.2)                       # ridges light, soles dark, heels darkest
                col = g * (0.32 + 0.78 * rel[..., None])               # pressed into this very ground
                aa = np.clip(a * 0.95, 0, 1)
                Image.fromarray(np.dstack([np.clip(col, 0, 255), aa * 255]).astype(np.uint8), "RGBA").save(p, optimize=True)
                if keep.parent.name == "masks":
                    keep.touch()                  # the kept render stays newer than its output: re-runs never re-process
                print(f"sprite_match: layer {sh['image']} pressed into the painted ground")


def painted_layers() -> None:
    """Zone 1 art round 3: item layers painted over their render (art_src/painted/layers/<image>.png) win over what
    render_layers.sh made. A close-up / item layer is copied as is; a MARK- layer is the source sprite_match
    processes instead of the render (layers())."""
    d = PAINTED / "layers"
    for f in sorted(d.glob("*.png")) if d.exists() else []:
        if f.stem.startswith("MARK-"):
            continue
        dst = GAME / "assets" / "layers" / f.name
        if not dst.exists() or dst.read_bytes() != f.read_bytes():
            dst.write_bytes(f.read_bytes())
            print(f"sprite_match: painted layer {f.stem}")


def layer_rects() -> None:
    """Close-up layers moved onto the painted spot (art_src/painted/layer_rects.json)."""
    ov_p = PAINTED / "layer_rects.json"
    il = GAME / "data" / "world" / "item_layers.yaml"
    if not ov_p.exists() or not il.exists():
        return
    ov = json.loads(ov_p.read_text(encoding="utf-8"))
    text = il.read_text(encoding="utf-8")
    head = "".join(l for l in text.splitlines(True) if l.startswith("#"))
    doc = yaml.safe_load(text)
    n = 0
    for iid, places in ov.items():
        for sh in (doc.get("items", {}).get(iid, {}) or {}).get("shown_in", []):
            if sh.get("closeup") in places:
                sh["rect"] = places[sh["closeup"]]
                n += 1
    il.write_text(head + yaml.safe_dump(doc, allow_unicode=True, sort_keys=True, width=160, default_flow_style=None), encoding="utf-8")
    print(f"sprite_match: {n} close-up layer rect(s) moved onto the painting")


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "all"
    for a in sys.argv[2:]:
        if a.startswith("--only="):
            ONLY.update(x for x in a[len("--only="):].split(",") if x)
    if what in ("people", "all"):
        people()                                   # pass 1: each figure's own softness
        SIG_SHARED.update({k: float(np.exp(np.mean(np.log(v)))) for k, v in SIG_COLLECT.items()})
        people()                                   # pass 2: figures of one spot share it
    if what in ("layers", "all"):
        painted_layers()
        layers()
        layer_rects()
