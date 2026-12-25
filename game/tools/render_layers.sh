#!/usr/bin/env bash
# Layers of the things the player takes (rework 30.11, designer 2.3, spec v2.0-C.1): renders every item of the
# blockouts' Takeables node alone (art_src/render_layers.gd), for every panorama and close-up that shows it, with
# occlusion masks → game/assets/layers/<item>@<place>@<target>.png and game/data/world/item_layers.yaml
# (shown_in of each item: sprite yaw/pitch/size on a panorama, rect on a close-up). The panoramas and close-ups never
# contain these things: a taken item vanishes by not drawing its layer.
#
#   game/tools/render_layers.sh              both scenes (~1 min)
#   game/tools/render_layers.sh --if-stale   only if its sources changed (hash stamp, tools/render_guard.py; build_apk.sh)
# Painted / hand-made layers and item_layers.yaml (art_src/painted/protected.txt) are put back after the render.
set -euo pipefail

# one Godot run at a time (CLAUDE.md, owlight-build): take the shared lock unless the caller (build_apk.sh) holds it
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
OUT_ASSETS="$GAME_DIR/assets/layers"
YAML="$GAME_DIR/data/world/item_layers.yaml"
SRC=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_house.gd" "$GAME_DIR/art_src/blockout_zone4.gd" "$GAME_DIR/art_src/blockout_zone5.gd" "$GAME_DIR/art_src/blockout_zone6.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/blockout_zone8.gd" "$GAME_DIR/art_src/blockout_zone9.gd" "$GAME_DIR/art_src/blockout_zone10.gd" "$GAME_DIR/art_src/blockout_zone11.gd" "$GAME_DIR/art_src/blockout_zone12.gd" "$GAME_DIR/art_src/blockout_zone13.gd" "$GAME_DIR/art_src/slice01_blockout.tscn" "$GAME_DIR/art_src/house_blockout.tscn" "$GAME_DIR/art_src/render_layers.gd" "$GAME_DIR/tools/sprite_match.py")
. "$GAME_DIR/tools/render_guard.sh"
if [ "${1:-}" = "--stamp" ]; then guard_stamp layers "${SRC[@]}"; echo "layers: stamp recorded"; exit 0; fi   # outputs declared current
if [ "${1:-}" = "--if-stale" ] && ! guard_stale layers "${SRC[@]}"; then echo "item layers are up to date"; exit 0; fi
# the whole set painted and frozen (art_src/painted/protected.txt): a render could only be thrown away — skip it
if python3 "$GAME_DIR/tools/render_guard.py" protected data/world/item_layers.yaml; then
  echo "item layers: painted and protected (art_src/painted/protected.txt) — not rendered"; exit 0
fi
OUT="$(mktemp -d)"
trap 'guard_end; rm -rf "$OUT"' EXIT
guard_begin
for scene in slice01 house; do
  mkdir -p "$OUT/$scene"
  run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_layers.gd -- "--out=$OUT/$scene" "--scene=res://art_src/${scene}_blockout.tscn")
  if [ -z "${DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render"; exit 1; }
    run=(xvfb-run -a "${run[@]}")
  fi
  timeout 1800 "${run[@]}" >"$OUT/$scene.log" 2>&1 || { tail -30 "$OUT/$scene.log"; echo "RENDER FAILED"; exit 1; }
  grep -E "^rendered|SCRIPT ERROR" "$OUT/$scene.log" | grep -v "^rendered layer" || true
  if grep -q "SCRIPT ERROR" "$OUT/$scene.log"; then tail -30 "$OUT/$scene.log"; exit 1; fi
done
mkdir -p "$OUT_ASSETS"
rm -f "$OUT_ASSETS"/*.png "$OUT_ASSETS"/*.png.import
python3 - "$OUT" "$OUT_ASSETS" "$YAML" <<'PY'
import json, sys
from pathlib import Path
import numpy as np
import yaml
from PIL import Image
root, dst, ypath = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
items = {}
n = 0
for scene_dir in sorted(p for p in root.iterdir() if p.is_dir()):
    for L in json.loads((scene_dir / "layers.json").read_text())["layers"]:
        im = np.asarray(Image.open(scene_dir / f"{L['image']}.png").convert("RGBA")).astype(np.float32)
        S = np.asarray(Image.open(scene_dir / f"{L['image']}.S.png").convert("RGBA")).astype(np.float32)
        V = np.asarray(Image.open(scene_dir / f"{L['image']}.V.png").convert("RGBA")).astype(np.float32)
        sv = S[..., 0] * S[..., 3] / 255.0
        vv = V[..., 0] * V[..., 3] / 255.0
        k = np.where(sv >= 8, np.clip(vv / np.maximum(sv, 1), 0, 1), 1.0)
        im[..., 3] *= k
        a = im[..., 3]
        ys, xs = np.nonzero(a > 8)
        if len(xs) == 0:
            print(f"  {L['image']}: fully hidden — skipped")
            continue
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        h, w = a.shape
        if L["kind"] == "vp":
            kx, ky = L["width_deg"] / w, L["height_deg"] / h
            cx, cy = (x0 + x1) / 2 - w / 2, (y0 + y1) / 2 - h / 2
            sh = {"vp": L["target"], "yaw": round(float((L["yaw"] + cx * kx) % 360), 2), "pitch": round(float(L["pitch"] - cy * ky), 2),
                  "width_deg": round(float((x1 - x0) * kx), 2), "height_deg": round(float((y1 - y0) * ky), 2)}
        else:
            sh = {"closeup": L["target"], "rect": [round(float(x0) / w, 4), round(float(y0) / h, 4), round(float(x1 - x0) / w, 4), round(float(y1 - y0) / h, 4)]}
        hidden = float(1 - k[sv >= 8].mean()) if (sv >= 8).any() else 0.0
        if hidden > 0.02:
            sh["occluded"] = round(hidden, 3)
        out = Image.fromarray(np.clip(im[y0:y1, x0:x1], 0, 255).astype(np.uint8), "RGBA")
        name = L["image"].replace("@", "_at_")
        out.save(dst / f"{name}.png", optimize=True)
        (dst / f"{name}.png.import").write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n')
        sh["image"] = name
        sh["place"] = L["place"]
        items.setdefault(L["item"], {"shown_in": []})["shown_in"].append(sh)
        n += 1
head = ("# GENERATED by game/tools/render_layers.sh (blockout node Takeables, art_src/render_layers.gd) — do not edit.\n"
        "# Things the player takes are never baked into panoramas or close-ups (rework 30.11, designer 2.3): each place\n"
        "# where an item is seen is a layer — on a panorama a sprite (centre yaw/pitch, width_deg × height_deg, as the\n"
        "# figures), on a close-up a cut-out (rect: x, y, w, h in fractions of the frame). image: assets/layers/<image>.png.\n"
        "# place — where it lies: the starting place (mantel, spices, hearth, keybox), a reveal container (buffet,\n"
        "# box, clock_tray, drawer — shown when the container is open) or where it ends up (clock: the bob after HALL-01,\n"
        "# desk: the mirror after STUDY-03). The engine draws a layer while the item is not taken (taken.<IT>).\n")
ypath.write_text(head + yaml.safe_dump({"items": items}, allow_unicode=True, sort_keys=True, width=160, default_flow_style=None))
print(f"{n} item layers → {dst}, {ypath.name}")
PY
python3 "$GAME_DIR/tools/sprite_match.py" layers     # brief 38: marks pressed into painted panoramas
guard_end
guard_stamp layers "${SRC[@]}"
