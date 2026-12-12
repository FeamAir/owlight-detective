#!/usr/bin/env python3
"""Second half of tools/render_fx_masks.sh: cube-face effect masks → equirect masks + data/world/pano_fx.yaml.

Input: the directory written by art_src/render_fx_masks.gd (<VP>_<face>.png, fx.json).
Output:
  game/assets/pano_fx/<panorama>_fx.png   equirect 1024×512, same mapping as the panorama (u = 0.5 + yaw/360):
                                          R = water, G = sky, B = tree crowns (soft edges)
  game/data/world/pano_fx.yaml            GENERATED: per viewpoint — mask image, where the tree crowns are
                                          (yaw sectors with weights, for falling leaves), share of water / sky,
                                          lamps seen from the viewpoint (yaw/pitch/size_deg)

Usage: python3 game/tools/fx_mask_bake.py --in DIR [--width 1024] [--only VP-A,VP-B]
  --only: bake just these viewpoints; their masks and pano_fx.yaml entries are replaced, all others are kept as they are
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pano_bake import FACES, cube_to_equirect  # noqa: E402  (same cube → equirect contract as the panoramas)

GAME = Path(__file__).resolve().parent.parent
DATA = GAME / "data"
OUT = GAME / "assets" / "pano_fx"
SECTOR = 10  # degrees per leaf sector

IMPORT_LOSSLESS = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=0
mipmaps/generate=false
"""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="src", required=True, nargs="+", help="one directory per scene (zone 1, house)")
    ap.add_argument("--width", type=int, default=1024)
    ap.add_argument("--only", default="", help="comma-separated viewpoint ids: update only these, keep the rest")
    args = ap.parse_args()
    only = {v.strip() for v in args.only.split(",") if v.strip()}
    fx = {"viewpoints": {}}
    src_of = {}
    for d in args.src:
        part = json.loads((Path(d) / "fx.json").read_text(encoding="utf-8"))
        for vp, e in part["viewpoints"].items():
            fx["viewpoints"][vp] = e
            src_of[vp] = Path(d)
    vps_yaml = yaml.safe_load((DATA / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
    pano_name = {v["id"]: v.get("panorama") for v in vps_yaml}
    OUT.mkdir(parents=True, exist_ok=True)
    doc = {"generated_by": "game/tools/render_fx_masks.sh from game/art_src/slice01_blockout.tscn and house_blockout.tscn", "viewpoints": {}}
    if only:
        missing = only - set(fx["viewpoints"])
        if missing:
            print("not rendered:", ", ".join(sorted(missing)))
            return 1
        old = yaml.safe_load((DATA / "world" / "pano_fx.yaml").read_text(encoding="utf-8")) or {}
        doc["viewpoints"] = dict(old.get("viewpoints") or {})
    # a mask only where «Живая картинка» is switched on (ambient_fx.yaml) or a mask exists already: the masks are
    # drawn from the blockout, and on the painted zones 3–4 nothing uses them (QA: build_apk.sh made 8 new ones)
    amb = yaml.safe_load((DATA / "world" / "ambient_fx.yaml").read_text(encoding="utf-8")) or {}
    wanted = set((amb.get("viewpoints") or {}).keys()) | {vp for vp in fx["viewpoints"]
                                                         if pano_name.get(vp) and (OUT / f"{pano_name[vp]}_fx.png").exists()}
    for vp, e in fx["viewpoints"].items():
        if only and vp not in only:
            continue
        if vp not in wanted:
            continue
        name = pano_name.get(vp)
        if not name:
            continue
        src = src_of[vp]
        faces = {f: np.asarray(Image.open(src / f"{vp}_{f}.png").convert("RGB"), dtype=np.float32) for f in FACES}
        eq = cube_to_equirect(faces, args.width)
        dst = OUT / f"{name}_fx.png"
        Image.fromarray(eq).save(dst, optimize=True)
        imp = dst.with_name(dst.name + ".import")
        if not imp.exists():
            imp.write_text(IMPORT_LOSSLESS, encoding="utf-8")
        h, w = eq.shape[:2]
        m = eq.astype(np.float32) / 255.0
        upper = m[: h // 2]                       # pitch ≥ 0
        band = upper[int(h * (0.5 - 60 / 180)):, :, 2]  # crowns, pitch 0…60°
        sectors = []
        for k in range(360 // SECTOR):
            yaw_c = k * SECTOR + SECTOR / 2
            # u = 0.5 + yaw/360 → column range of this yaw sector
            u0 = (0.5 + (k * SECTOR) / 360.0) % 1.0
            c0 = int(u0 * w)
            c1 = c0 + int(w * SECTOR / 360)
            cols = np.arange(c0, c1) % w
            wgt = float(band[:, cols].mean())
            if wgt >= 0.02:
                sectors.append([round(yaw_c, 1), round(wgt, 3)])
        doc["viewpoints"][vp] = {
            "mask": f"{name}_fx",
            "interior": e["interior"],
            "water": round(float(m[:, :, 0].mean()), 4),
            "sky": round(float(upper[:, :, 1].mean()), 4),
            "crown_sectors": sectors,
            "lamps": [{k: lp[k] for k in ("yaw", "pitch", "size_deg")} for lp in e["lamps"]],
        }
        print(f"{dst.relative_to(GAME)} {w}x{h} {dst.stat().st_size // 1024} KB; water {doc['viewpoints'][vp]['water']:.3f}, "
              f"sky {doc['viewpoints'][vp]['sky']:.3f}, crown sectors {len(sectors)}, lamps {len(e['lamps'])}")
    header = ("# GENERATED by game/tools/render_fx_masks.sh (3D blockout game/art_src/slice01_blockout.tscn) — do not edit.\n"
              "# Effect masks of each panorama (assets/pano_fx/<mask>.png: R water, G sky, B tree crowns), where the crowns are\n"
              "# (crown_sectors: [yaw centre, weight] in 10° sectors, pitch 0…60°) and the lamps seen from the viewpoint.\n"
              "# What is switched on where is authored in world/ambient_fx.yaml.\n")
    (DATA / "world" / "pano_fx.yaml").write_text(header + yaml.safe_dump(doc, allow_unicode=True, sort_keys=False, width=140,
                                                                          default_flow_style=None), encoding="utf-8")
    print("pano_fx.yaml written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
