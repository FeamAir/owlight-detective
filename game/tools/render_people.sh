#!/usr/bin/env bash
# Renders the figures (Martha, Veronica, Felix) and Martha's car from the 3D blockouts (zone 1 outdoors, zone 2 house)
# as transparent sprites
# (game/art_src/render_people.gd) into game/assets/people/<sprite>@<VP>.png and writes
# game/data/world/people_sprites.yaml (direction and angular size of each sprite per viewpoint) — for the overlay
# of figures over the panoramas (spec 14.3, 14.9 п. 4). The anchors NPC-* themselves are in pano_anchors.yaml.
#
#   game/tools/render_people.sh              (~10 s)
#   game/tools/render_people.sh --if-stale   only if its sources changed (hash stamp, tools/render_guard.py; build_apk.sh)
# Painted / matched sprites and people_sprites.yaml (art_src/painted/protected.txt) are put back after the render.
set -euo pipefail

# one Godot run at a time (CLAUDE.md, owlight-build): take the shared lock unless the caller (build_apk.sh) holds it
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
OUT_ASSETS="$GAME_DIR/assets/people"
YAML="$GAME_DIR/data/world/people_sprites.yaml"
SRC=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_house.gd" "$GAME_DIR/art_src/blockout_zone4.gd" "$GAME_DIR/art_src/blockout_zone5.gd" "$GAME_DIR/art_src/blockout_zone6.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/blockout_zone8.gd" "$GAME_DIR/art_src/blockout_zone9.gd" "$GAME_DIR/art_src/blockout_zone10.gd" "$GAME_DIR/art_src/blockout_zone11.gd" "$GAME_DIR/art_src/blockout_zone12.gd" "$GAME_DIR/art_src/blockout_zone13.gd" "$GAME_DIR/art_src/slice01_blockout.tscn" "$GAME_DIR/art_src/house_blockout.tscn" "$GAME_DIR/art_src/render_people.gd" "$GAME_DIR/tools/sprite_match.py")
. "$GAME_DIR/tools/render_guard.sh"
if [ "${1:-}" = "--stamp" ]; then guard_stamp people "${SRC[@]}"; echo "people: stamp recorded"; exit 0; fi   # outputs declared current
if [ "${1:-}" = "--if-stale" ] && ! guard_stale people "${SRC[@]}"; then echo "people sprites are up to date"; exit 0; fi
# the whole set painted and frozen (art_src/painted/protected.txt): a render could only be thrown away — skip it
if python3 "$GAME_DIR/tools/render_guard.py" protected data/world/people_sprites.yaml; then
  echo "people sprites: painted and protected (art_src/painted/protected.txt) — not rendered"; exit 0
fi
# both scenes (zone 1 outdoors, zone 2 house) every time: the sprites and the YAML are rewritten as a whole
OUT="$(mktemp -d)"
trap 'guard_end; rm -rf "$OUT"' EXIT
guard_begin
for scene in slice01 house; do
  mkdir -p "$OUT/$scene"
  run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_people.gd -- "--out=$OUT/$scene" "--scene=res://art_src/${scene}_blockout.tscn")
  if [ -z "${DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render"; exit 1; }
    run=(xvfb-run -a "${run[@]}")
  fi
  timeout 1800 "${run[@]}" >"$OUT/$scene.log" 2>&1 || { tail -30 "$OUT/$scene.log"; echo "RENDER FAILED"; exit 1; }
  grep -E "^rendered|SCRIPT ERROR" "$OUT/$scene.log" || true
  if grep -q "SCRIPT ERROR" "$OUT/$scene.log"; then tail -30 "$OUT/$scene.log"; exit 1; fi
done
mkdir -p "$OUT_ASSETS"
rm -f "$OUT_ASSETS"/*.png "$OUT_ASSETS"/*.png.import
python3 - "$OUT" "$OUT_ASSETS" "$YAML" <<'PY'
import json, sys, shutil
from pathlib import Path
import yaml
from PIL import Image
root, dst, ypath = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
doc = {"sprites": []}
for scene_dir in sorted(p for p in root.iterdir() if p.is_dir()):
    d = json.loads((scene_dir / "people.json").read_text())
    doc["px_per_deg"] = d["px_per_deg"]
    for sp in d["sprites"]:
        sp["_dir"] = str(scene_dir)
        doc["sprites"].append(sp)
# viewpoints with an AI-painted panorama (art_src/painted/<panorama>.jpg): keep the raw sprite and its silhouette for
# tools/sprite_match.py (light, colour, grain, matte, shadow and occlusion matched to the painting)
vps_y = yaml.safe_load((dst.parent.parent / "data" / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
painted_dir = dst.parent.parent / "art_src" / "painted"
painted = {v["id"] for v in vps_y if (painted_dir / f"{v.get('panorama')}.jpg").exists()}
(painted_dir / "masks").mkdir(parents=True, exist_ok=True)
for s in doc["sprites"]:
    src = Path(s.pop("_dir"))
    im = Image.open(src / f"{s['image']}.png").convert("RGBA")
    raw = im.copy() if s["vp"] in painted else None
    # occlusion by nearer blockout geometry (render_people.gd: S — silhouette alone, V — visible part): alpha *= V / S
    sp, vp_ = src / f"{s['image']}.S.png", src / f"{s['image']}.V.png"
    if sp.exists() and vp_.exists():
        S = Image.open(sp).convert("RGBA")
        V = Image.open(vp_).convert("RGBA")
        px, ps, pv = im.load(), S.load(), V.load()
        hidden = 0
        for y in range(im.size[1]):
            for x in range(im.size[0]):
                r, g, b, a_ = px[x, y]
                if a_ == 0:
                    continue
                sv = ps[x, y][0] * ps[x, y][3] / 255.0
                if sv < 8:
                    continue
                vv = pv[x, y][0] * pv[x, y][3] / 255.0
                k = max(0.0, min(1.0, vv / sv))
                if k < 0.98:
                    na = int(round(a_ * k))
                    hidden += 1 if na < a_ // 2 else 0
                    px[x, y] = (r, g, b, na)
        if hidden:
            print(f"  {s['image']}: {hidden} px hidden behind nearer geometry")
    bb = im.getbbox()                       # crop the empty margin, keep the angular frame consistent
    if bb:
        w, h = im.size
        x0, y0, x1, y1 = bb
        kx, ky = s["width_deg"] / w, s["height_deg"] / h      # degrees per pixel (small angles: linear)
        cx, cy = (x0 + x1) / 2 - w / 2, (y0 + y1) / 2 - h / 2
        s["yaw"] = round((s["yaw"] + cx * kx) % 360, 2)
        s["pitch"] = round(s["pitch"] - cy * ky, 2)
        s["width_deg"] = round((x1 - x0) * kx, 2)
        s["height_deg"] = round((y1 - y0) * ky, 2)
        im = im.crop(bb)
        s["px"] = list(im.size)
        if raw is not None:
            raw.crop(bb).save(painted_dir / "masks" / f"{s['image']}.raw.png")
            Image.open(src / f"{s['image']}.S.png").convert("L").crop(bb).save(painted_dir / "masks" / f"{s['image']}.S.png")
            im.save(painted_dir / "masks" / f"{s['image']}.occ.png")
    im.save(dst / f"{s['image']}.png", optimize=True)
    (dst / f"{s['image']}.png.import").write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n')
head = ("# GENERATED by game/tools/render_people.sh from the 3D blockout (art_src/blockout.gd People) — do not edit.\n"
        "# One sprite per figure spot and viewpoint: image (assets/people/<image>.png, transparent), centre yaw/pitch\n"
        "# in the viewpoint's frame, angular size width_deg × height_deg (the overlay quad), anchor — NPC-* of npcs.yaml\n"
        "# (PROP-CAR-* — Martha's car, patches martha_car_gate / martha_car_porch). Shadow included in the sprite.\n")
ypath.write_text(head + yaml.safe_dump({"sprites": doc["sprites"]}, allow_unicode=True, sort_keys=False, width=160))
print(f"{len(doc['sprites'])} sprites → {dst}, {ypath.name}")
PY
python3 "$GAME_DIR/tools/sprite_match.py" people
guard_end
guard_stamp people "${SRC[@]}"
