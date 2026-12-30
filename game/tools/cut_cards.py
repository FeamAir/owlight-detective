#!/usr/bin/env python3
"""Item cards (owner 10.12: «предмет должен появляться перед экраном»): a tap on a thing that has no close-up of its
own shows the thing large in a frame over the dimmed panorama, the line as a subtitle under it (scripts/ui/item_card.gd).
Which taps get a card — world/item_cards.yaml (kinds, skip, cards). Their pictures are cut here from the painted
panorama, no AI: a rectilinear view centred on the touch zone (its hit box, or the circle size_deg), the zone plus a
margin on every side (item_cards.yaml margin, 0.18 of the zone's size), bicubic at a higher resolution (long side
CARD_PX, about 2–9× the panorama's own pixels) with a light unsharp mask.

  python3 game/tools/cut_cards.py            → game/assets/cu/auto/card_<HS>.jpg + game/assets/cu/auto/cards.json
  python3 game/tools/cut_cards.py --check    → only lists what is missing or stale (exit 1 if anything is)
  python3 game/tools/cut_cards.py --sheet OUT.jpg [--zone 1|2]   → all cards of the zone(s) in a grid (for the owner)

cards.json keeps, per card, the panorama it was cut from (sha1) and the zone it was cut around: data_build.py fails on
a card without a picture and warns when the panorama was repainted or the zone moved since (run this tool again).
A card painted by hand (art_src/painted/cards/card_<HS>.jpg) is copied instead of the cut.
A hotspot whose action names its own `asset` (assets/cu/<asset>) uses that picture and is not cut.
Libraries: numpy, scipy, Pillow, PyYAML — commercial use allowed.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import shutil
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage

GAME = Path(__file__).resolve().parent.parent
DATA = GAME / "data"
OUT = GAME / "assets" / "cu" / "auto"
MANIFEST = OUT / "cards.json"
PAINTED = GAME / "art_src" / "painted" / "cards"   # hand-painted cards (same name) win over the cut
CARD_PX = 960                 # long side of a cut card
ASPECT = (0.62, 1.75)         # w / h: a very tall or wide zone gets more of its surroundings on the short side
SHEET_LIVE: dict = {}       # --live HS=path.png: a frame of a live card taken in the game (tests/shots_item_cards.gd)
ZONE1 = {"VP-GATE-1", "VP-GATE-2", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"}


def load_cfg() -> dict:
    p = DATA / "world" / "item_cards.yaml"
    return yaml.safe_load(p.read_text(encoding="utf-8")) or {}


def card_targets(hotspots: dict, cfg: dict) -> dict:
    """{hotspot id: {asset, cut[, live]}} of every tap that shows a card: its action kind is in cfg.kinds and it is not
    in cfg.skip. asset — the picture name under assets/cu/ (auto/card_<HS> when cut here); cut — True when cut here;
    live — the thing is drawn by the engine over the panorama (the hard-mode wall clock): the card shows the panorama
    itself seen close (scripts/ui/item_card.gd), nothing to cut."""
    kinds = set(cfg.get("kinds") or [])
    skip = set((cfg.get("skip") or {}).keys())
    out = {}
    for hid, hs in hotspots.items():
        act = hs.get("action") or {}
        if act.get("kind") not in kinds or hid in skip:
            continue
        ent = (cfg.get("cards") or {}).get(hid) or {}
        own = act.get("asset") or ent.get("asset")
        if ent.get("live"):
            out[hid] = {"asset": "", "cut": False, "live": True}
        elif own:
            out[hid] = {"asset": str(own), "cut": False}
        else:
            out[hid] = {"asset": f"auto/card_{hid}", "cut": True}
    return out


def zone_box(hs: dict) -> tuple[float, float, float, float]:
    """(centre yaw, centre pitch, half width°, half height°) of the touch zone (hit box, or the circle size_deg)."""
    pos = hs["pos"]
    r = float(pos.get("size_deg", 10)) * 0.5
    box = hs.get("hit") or {}
    left, right = float(box.get("left", r)), float(box.get("right", r))
    up, down = float(box.get("up", r)), float(box.get("down", r))
    return (float(pos["yaw"]) + (right - left) * 0.5, float(pos["pitch"]) + (up - down) * 0.5,
            (left + right) * 0.5, (up + down) * 0.5)


def cut_spec(hs: dict, margin: float) -> dict:
    cy, cp, hw, hh = zone_box(hs)
    hw, hh = hw * (1.0 + 2.0 * margin), hh * (1.0 + 2.0 * margin)
    tw, th = math.tan(math.radians(min(hw, 70.0))), math.tan(math.radians(min(hh, 70.0)))
    a = tw / th
    if a < ASPECT[0]:
        tw = th * ASPECT[0]
    elif a > ASPECT[1]:
        th = tw / ASPECT[1]
    if tw >= th:
        w, h = CARD_PX, int(round(CARD_PX * th / tw))
    else:
        w, h = int(round(CARD_PX * tw / th)), CARD_PX
    return {"yaw": round(cy, 3), "pitch": round(cp, 3), "tan_w": round(tw, 5), "tan_h": round(th, 5), "w": w, "h": h}


def _dirs(spec: dict) -> np.ndarray:
    """Rectilinear view (camera turned to yaw / pitch, as pano_view.basis): unit directions (h, w, 3)."""
    y, p = math.radians(spec["yaw"]), math.radians(spec["pitch"])
    f = np.array([math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p)])
    r = np.array([math.cos(y), 0.0, math.sin(y)])
    u = np.cross(r, f)
    w, h = spec["w"], spec["h"]
    px = ((np.arange(w) + 0.5) / w * 2.0 - 1.0) * spec["tan_w"]
    py = (1.0 - (np.arange(h) + 0.5) / h * 2.0) * spec["tan_h"]
    X, Y = np.meshgrid(px, py)
    d = f + r * X[..., None] + u * Y[..., None]
    return d / np.linalg.norm(d, axis=-1, keepdims=True)


def cut(eq: np.ndarray, spec: dict) -> Image.Image:
    d = _dirs(spec)
    hh, ww = eq.shape[:2]
    yaw = np.degrees(np.arctan2(d[..., 0], -d[..., 2]))
    pitch = np.degrees(np.arcsin(np.clip(d[..., 1], -1.0, 1.0)))
    x = np.mod(yaw / 360.0 + 0.5, 1.0) * ww - 0.5
    y = (0.5 - pitch / 180.0) * hh - 0.5
    pad = 4                                                  # wrap the seam for the cubic kernel
    src = np.concatenate([eq[:, -pad:], eq, eq[:, :pad]], axis=1).astype(np.float32)
    coords = [np.clip(y, 0, hh - 1), x + pad]
    img = np.stack([ndimage.map_coordinates(src[..., c], coords, order=3, mode="nearest") for c in range(3)], -1)
    im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))
    return im.filter(ImageFilter.UnsharpMask(radius=2.0, percent=60, threshold=2))


def sha1(p: Path) -> str:
    return hashlib.sha1(p.read_bytes()).hexdigest()


def world() -> tuple[dict, dict]:
    hs = {h["id"]: h for h in yaml.safe_load((DATA / "world" / "hotspots.yaml").read_text(encoding="utf-8"))["hotspots"]}
    vps = {v["id"]: v for v in yaml.safe_load((DATA / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]}
    return hs, vps


def stale(hid: str, hs: dict, vps: dict, cfg: dict, man: dict) -> str:
    """Why the cut card of hid is missing or out of date ("" — up to date)."""
    if not (OUT / f"card_{hid}.jpg").exists():
        return "no picture"
    m = man.get(hid)
    if not m:
        return "not in cards.json"
    pano = GAME / "assets" / "pano" / f"{vps[hs['vp']]['panorama']}.jpg"
    if m.get("pano") != pano.stem or (pano.exists() and m.get("pano_sha1") != sha1(pano)):
        return f"panorama {pano.stem} repainted since"
    if m.get("spec") != cut_spec(hs, card_margin(hid, cfg)):
        return "touch zone moved since"
    return ""


def card_margin(hid: str, cfg: dict) -> float:
    return float(((cfg.get("cards") or {}).get(hid) or {}).get("margin", cfg.get("margin", 0.18)))


def build(only_stale: bool = False) -> int:
    hs, vps = world()
    cfg = load_cfg()
    targets = card_targets(hs, cfg)
    man = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {}
    OUT.mkdir(parents=True, exist_ok=True)
    eqs: dict = {}
    n = 0
    for hid, t in sorted(targets.items()):
        if not t["cut"]:
            continue
        if only_stale and not stale(hid, hs[hid], vps, cfg, man):
            continue
        h = hs[hid]
        pano = GAME / "assets" / "pano" / f"{vps[h['vp']]['panorama']}.jpg"
        if pano not in eqs:
            eqs[pano] = np.asarray(Image.open(pano).convert("RGB"))
        spec = cut_spec(h, card_margin(hid, cfg))
        painted = PAINTED / f"card_{hid}.jpg"
        if painted.exists():           # a card the artist painted (the cut came out too soft) is copied as is
            shutil.copyfile(painted, OUT / f"card_{hid}.jpg")
        else:
            cut(eqs[pano], spec).save(OUT / f"card_{hid}.jpg", quality=90)
        native = 2.0 * math.degrees(math.atan(max(spec["tan_w"], spec["tan_h"]))) * eqs[pano].shape[1] / 360.0
        man[hid] = {"vp": h["vp"], "pano": pano.stem, "pano_sha1": sha1(pano), "spec": spec,
                    "upscale": round(max(spec["w"], spec["h"]) / native, 1)}
        print(f"card_{hid}.jpg  {spec['w']}×{spec['h']}  from {pano.stem} (×{man[hid]['upscale']} of the panorama)")
        n += 1
    for hid in list(man):
        if hid not in targets or not targets[hid]["cut"]:
            del man[hid]
            (OUT / f"card_{hid}.jpg").unlink(missing_ok=True)
            (OUT / f"card_{hid}.jpg.import").unlink(missing_ok=True)
    MANIFEST.write_text(json.dumps(man, ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    print(f"cut_cards: {n} card(s) cut, {sum(1 for t in targets.values() if t['cut'])} cut cards in all")
    return 0


def check() -> int:
    hs, vps = world()
    cfg = load_cfg()
    man = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {}
    bad = 0
    for hid, t in sorted(card_targets(hs, cfg).items()):
        why = stale(hid, hs[hid], vps, cfg, man) if t["cut"] else ""
        if why:
            print(f"{hid}: {why}")
            bad += 1
    return 1 if bad else 0


def sheet(out: str, zone: str | None) -> int:
    """All cards of the zone(s) in a grid: the card as the player sees it, its hotspot, viewpoint and line."""
    hs, vps = world()
    cfg = load_cfg()
    lines = {}
    for f in sorted((DATA / "lines").glob("*.yaml")):
        for ln in (yaml.safe_load(f.read_text(encoding="utf-8")) or {}).get("lines", []) or []:
            if isinstance(ln, dict) and ln.get("line_id"):
                lines[ln["line_id"]] = ln.get("text_ru") or ""
    items = []
    for hid, t in sorted(card_targets(hs, cfg).items(), key=lambda kv: (hs[kv[0]]["vp"], kv[0])):
        z = "1" if hs[hid]["vp"] in ZONE1 else "2"
        if zone and z != zone:
            continue
        p = next((GAME / "assets" / "cu" / f"{t['asset']}.{e}" for e in ("jpg", "png", "webp")
                  if (GAME / "assets" / "cu" / f"{t['asset']}.{e}").exists()), None)
        if t.get("live"):
            lp = SHEET_LIVE.get(hid)
            p = Path(lp) if lp and Path(lp).exists() else None
        items.append((hid, hs[hid]["vp"], p, lines.get((hs[hid].get("action") or {}).get("line", ""), "")))
    cw, chh, cols = 520, 400, 4
    rows = max(1, math.ceil(len(items) / cols))
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 14)
    except OSError:
        font = small = ImageFont.load_default()
    W, cellh = cols * (cw + 12) + 12, chh + 78
    im = Image.new("RGB", (W, rows * (cellh + 12) + 12), (24, 28, 34))
    dr = ImageDraw.Draw(im)
    for i, (hid, vp, p, text) in enumerate(items):
        x0, y0 = 12 + (i % cols) * (cw + 12), 12 + (i // cols) * (cellh + 12)
        dr.rectangle([x0, y0, x0 + cw, y0 + chh], fill=(10, 10, 10))
        if p:
            c = Image.open(p).convert("RGB")
            k = min((cw - 16) / c.width, (chh - 16) / c.height)
            c = c.resize((max(1, int(c.width * k)), max(1, int(c.height * k))), Image.LANCZOS)
            px, py = x0 + (cw - c.width) // 2, y0 + (chh - c.height) // 2
            im.paste(c, (px, py))
            dr.rectangle([px - 3, py - 3, px + c.width + 2, py + c.height + 2], outline=(192, 143, 69), width=3)
        else:
            dr.text((x0 + 20, y0 + chh // 2), "НЕТ КАРТИНКИ", fill=(255, 80, 80), font=font)
        dr.text((x0, y0 + chh + 6), f"{hid}  ({vp})", fill=(242, 201, 138), font=font)
        t = text if len(text) <= 70 else text[:68] + "…"
        dr.text((x0, y0 + chh + 32), t, fill=(220, 220, 220), font=small)
        if hid in SHEET_LIVE:
            dr.text((x0, y0 + chh + 52), "живая: рисует игра (кадр из игры)", fill=(150, 200, 150), font=small)
        elif p and "auto" not in str(p):
            dr.text((x0, y0 + chh + 52), f"своя картинка: {p.name}", fill=(150, 200, 150), font=small)
    im.save(out, quality=88)
    print(f"{out}: {len(items)} card(s)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--stale", action="store_true", help="cut only the missing / out-of-date cards")
    ap.add_argument("--sheet", default="")
    ap.add_argument("--zone", default=None, choices=["1", "2"])
    ap.add_argument("--live", action="append", default=[], help="HS=frame.png of a live card (for the sheet)")
    a = ap.parse_args()
    for kv in a.live:
        k, _, v = kv.partition("=")
        SHEET_LIVE[k] = v
    if a.check:
        return check()
    if a.sheet:
        return sheet(a.sheet, a.zone)
    return build(a.stale)


if __name__ == "__main__":
    sys.exit(main())
