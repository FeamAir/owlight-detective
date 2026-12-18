#!/usr/bin/env python3
"""Where the game takes the taps on the close-ups (QA zone 6 paint r1 Б-1).

The game taps the `children` points of hotspots.yaml (closeup_screen.gd child_circle: centre x·W, y·H, radius
max(size·W/2, 48 dp)), not the cu_zones.yaml frames. A repainted close-up can move a thing away from its point; this
draws every child circle over the painted picture (and the cu_zones frames, thin) so the artist sees a miss.

    python3 game/tools/cu_tap_check.py --zone 6            # every close-up with children of the zone's viewpoints
    python3 game/tools/cu_tap_check.py cu_ida_desk ...     # these close-ups
    --out DIR   (default builds/cu_taps/<zone or "list">): one overlay per close-up and sheet.jpg
"""
import argparse, re
from pathlib import Path
import yaml
from PIL import Image, ImageDraw

GAME = Path(__file__).resolve().parents[1]
ROOT = GAME.parent
SCREEN_W = 2340.0          # reference phone width in px; UiKit.TAP = 96 px there (48 dp)
TAP_R = 48.0


def hotspots():
    return yaml.safe_load((GAME / "data/world/hotspots.yaml").read_text(encoding="utf-8"))["hotspots"]


def zone_vps(n: int) -> set:
    """The zone's own viewpoints: the slice's viewpoints_* lists (other zones' VPs are only mentioned there)."""
    p = GAME / f"data/slices/slice_{n:02d}.yaml"
    txt = p.read_text(encoding="utf-8")
    own = set()
    for line in txt.splitlines():
        if re.match(r"\s*viewpoints\w*\s*:", line):
            own |= set(re.findall(r"VP-[A-Z0-9]+-[A-Z0-9]+", line))
    return own or set(re.findall(r"VP-[A-Z0-9]+-[A-Z0-9]+", txt))


def children_by_asset(hs, vps=None, assets=None) -> dict:
    out = {}
    for h in hs:
        a = h.get("action") or {}
        if a.get("kind") != "closeup" or not a.get("children"):
            continue
        asset = a.get("asset")
        if vps is not None and h.get("vp") not in vps:
            continue
        if assets and asset not in assets:
            continue
        out.setdefault(asset, []).extend((h["id"], c) for c in a["children"])
    return out


def draw(asset: str, kids: list, zones: dict, outdir: Path):
    pics = [p for p in (GAME / f"assets/cu/{asset}.jpg", GAME / f"assets/cu/{asset}_day.jpg") if p.exists()]
    made = []
    for pic in pics:
        im = Image.open(pic).convert("RGB")
        W, H = im.size
        d = ImageDraw.Draw(im)
        for name, z in (zones.get(pic.stem, {}) or {}).get("zones", {}).items():
            d.rectangle([z["x"] * W, z["y"] * H, (z["x"] + z["w"]) * W, (z["y"] + z["h"]) * H], outline=(255, 60, 60), width=2)
            d.text((z["x"] * W + 3, z["y"] * H + 2), name, fill=(255, 90, 90))
        for hs, c in kids:
            cx, cy = float(c["x"]) * W, float(c["y"]) * H
            r = max(float(c["size"]) * W * 0.5, TAP_R * W / SCREEN_W)
            d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(60, 255, 255), width=4)
            d.line([cx - 8, cy, cx + 8, cy], fill=(60, 255, 255), width=3)
            d.line([cx, cy - 8, cx, cy + 8], fill=(60, 255, 255), width=3)
            d.text((cx - r, cy - r - 14), str(c["id"]), fill=(60, 255, 255))
        d.text((8, 6), pic.stem, fill=(255, 255, 0))
        o = outdir / f"{pic.stem}_taps.jpg"
        im.save(o, quality=88)
        made.append(o)
    return made


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("assets", nargs="*")
    ap.add_argument("--zone", type=int)
    ap.add_argument("--out")
    a = ap.parse_args()
    vps = zone_vps(a.zone) if a.zone else None
    kids = children_by_asset(hotspots(), vps, set(a.assets) or None)
    zones = yaml.safe_load((GAME / "data/world/cu_zones.yaml").read_text(encoding="utf-8"))
    outdir = Path(a.out) if a.out else ROOT / "builds/cu_taps" / (f"zone{a.zone}" if a.zone else "list")
    outdir.mkdir(parents=True, exist_ok=True)
    made = []
    for asset in sorted(kids):
        made += draw(asset, kids[asset], zones, outdir)
        print(asset, ", ".join(f'{c["id"]} ({c["x"]}, {c["y"]}, {c["size"]})' for _, c in kids[asset]))
    if made:
        tw, th = 800, 360
        sheet = Image.new("RGB", (tw * 2, th * ((len(made) + 1) // 2)), (20, 20, 20))
        for i, p in enumerate(made):
            sheet.paste(Image.open(p).resize((tw, th)), ((i % 2) * tw, (i // 2) * th))
        sheet.save(outdir / "sheet.jpg", quality=85)
    print(f"{len(made)} close-ups → {outdir}")


if __name__ == "__main__":
    main()
