#!/usr/bin/env python3
"""Where the game takes the taps on the close-ups (QA zone 6 paint r1 Б-1).

The game taps the `children` points of hotspots.yaml (closeup_screen.gd child_circle: centre x·W, y·H, radius
max(size·W/2, 48 dp)), not the cu_zones.yaml frames. A repainted close-up can move a thing away from its point; this
draws every child circle over the painted picture (and the cu_zones frames, thin) so the artist sees a miss.

    python3 game/tools/cu_tap_check.py --zone 6            # every close-up with children of the zone's viewpoints,
                                                           # and old close-ups the zone adds points to (only_if with
                                                           # its EV-ZONE<n>-ENTER) — with the zone's patch layers drawn in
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


def zone_event(n: int) -> str:
    return f"EV-ZONE{n}-ENTER"


def children_by_asset(hs, vps=None, assets=None, zone=None) -> dict:
    """{asset: [(hotspot, child)]}. With a zone: the children of its own viewpoints' close-ups, plus the children a zone
    adds to an older close-up (QA zone 7 r1: Ida's gear cards on cu_ida_desk) — an only_if naming EV-ZONE<n>-ENTER."""
    out = {}
    for h in hs:
        a = h.get("action") or {}
        if a.get("kind") != "closeup" or not a.get("children"):
            continue
        asset = a.get("asset")
        if assets and asset not in assets:
            continue
        kids = a["children"]
        if vps is not None and h.get("vp") not in vps:
            if zone is None:
                continue
            if not any(zone_event(zone) in str(c.get("only_if", "")) for c in kids):
                continue                          # the older points stay drawn: a new one must not cover them
        out.setdefault(asset, []).extend((h["id"], c) for c in kids)
    return out


def zone_layers(asset: str, zone) -> list:
    """The patch layers on this close-up that the zone shows (patches.yaml `when` naming EV-ZONE<n>-ENTER):
    [(image path, rect)] — drawn under the circles, so the point is checked on what the player sees."""
    if zone is None:
        return []
    when = (yaml.safe_load((GAME / "data/world/patches.yaml").read_text(encoding="utf-8")) or {}).get("patches") or {}
    lay = (yaml.safe_load((GAME / "data/world/patch_layers.yaml").read_text(encoding="utf-8")) or {}).get("patches") or {}
    out = []
    for pid, pl in lay.items():
        if zone_event(zone) not in str((when.get(pid) or {}).get("when", "")):
            continue
        for e in pl.get("shown_in") or []:
            img = GAME / "assets/patches" / f"{e.get('image')}.png"
            if e.get("closeup") == asset and img.exists():
                out.append((img, e["rect"]))
    return out


def draw(asset: str, kids: list, zones: dict, outdir: Path, layers: list = ()):
    pics = [p for p in (GAME / f"assets/cu/{asset}.jpg", GAME / f"assets/cu/{asset}_day.jpg") if p.exists()]
    made = []
    for pic in pics:
        im = Image.open(pic).convert("RGBA")
        W, H = im.size
        for img, r in layers:
            lay = Image.open(img).convert("RGBA").resize((round(r[2] * W), round(r[3] * H)))
            im.alpha_composite(lay, (round(r[0] * W), round(r[1] * H)))
        im = im.convert("RGB")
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
    kids = children_by_asset(hotspots(), vps, set(a.assets) or None, a.zone)
    zones = yaml.safe_load((GAME / "data/world/cu_zones.yaml").read_text(encoding="utf-8"))
    outdir = Path(a.out) if a.out else ROOT / "builds/cu_taps" / (f"zone{a.zone}" if a.zone else "list")
    outdir.mkdir(parents=True, exist_ok=True)
    made = []
    for asset in sorted(kids):
        made += draw(asset, kids[asset], zones, outdir, zone_layers(asset, a.zone))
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
