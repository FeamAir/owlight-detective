#!/usr/bin/env bash
# «Живая картинка»: renders effect masks of the slice 01 blockout (game/art_src/slice01_blockout.tscn):
#   game/assets/pano_fx/<panorama>_fx.png   R water, G sky, B tree crowns (equirect 1024×512, same mapping as the panorama)
#   game/data/world/pano_fx.yaml            where the crowns and the lamps are, per viewpoint (generated)
#
#   game/tools/render_fx_masks.sh              (~20 s)
#   game/tools/render_fx_masks.sh --if-stale   only if its sources changed (hash stamp, tools/render_guard.py; build_apk.sh)
# The masks fitted to the painted panoramas and pano_fx.yaml (art_src/painted/protected.txt) are put back after it;
# a viewpoint gets a mask only if «Живая картинка» is switched on there (ambient_fx.yaml) or it had one already.
#   game/tools/render_fx_masks.sh --only=VP-STUDY-1[,VP-…]   only these viewpoints: renders just the scene they are in
#                                              (zone 2 → house) and updates only their masks and pano_fx.yaml entries
#
# Needs the same as render_panos.sh: Godot 4.7.2 (GODOT), an OpenGL context (xvfb-run + Mesa), Python 3 with numpy,
# Pillow, PyYAML. The results are committed (PNG ~10–40 KB each), so the APK build does not need a GPU.
set -euo pipefail

# one Godot run at a time (CLAUDE.md, owlight-build): take the shared lock unless the caller (build_apk.sh) holds it
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
if_stale=0
stamp_only=0
only=""
for a in "$@"; do
  case "$a" in
    --if-stale) if_stale=1 ;;
    --stamp) stamp_only=1 ;;     # declare the masks in the tree current for the sources as they are (no render)
    --only=*) only="${a#--only=}" ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

SRC=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_house.gd" "$GAME_DIR/art_src/blockout_zone4.gd" "$GAME_DIR/art_src/blockout_zone5.gd" "$GAME_DIR/art_src/blockout_zone6.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/blockout_zone8.gd" "$GAME_DIR/art_src/blockout_zone9.gd" "$GAME_DIR/art_src/blockout_zone10.gd" "$GAME_DIR/art_src/blockout_zone11.gd" "$GAME_DIR/art_src/blockout_zone12.gd" "$GAME_DIR/art_src/blockout_zone13.gd" "$GAME_DIR/art_src/slice01_blockout.tscn" "$GAME_DIR/art_src/house_blockout.tscn" "$GAME_DIR/art_src/render_fx_masks.gd" "$GAME_DIR/tools/fx_mask_bake.py" "$GAME_DIR/data/world/ambient_fx.yaml")
. "$GAME_DIR/tools/render_guard.sh"
if [ "$stamp_only" -eq 1 ]; then guard_stamp fx_masks "${SRC[@]}"; echo "fx_masks: stamp recorded"; exit 0; fi
if [ "$if_stale" -eq 1 ]; then
  if ! guard_stale fx_masks "${SRC[@]}"; then
    echo "effect masks are up to date"
    exit 0
  fi
  echo "sources changed → re-rendering effect masks"
fi

if [ -z "$only" ] && python3 "$GAME_DIR/tools/render_guard.py" protected data/world/pano_fx.yaml; then
  echo "effect masks: fitted to the paintings and protected (art_src/painted/protected.txt) — not rendered"; exit 0
fi
OUT="$(mktemp -d)"
trap 'guard_end; rm -rf "$OUT"' EXIT
guard_begin
scenes=(slice01 house)                # both scenes (~20 s each): pano_fx.yaml is rewritten as a whole
if [ -n "$only" ]; then                # --only: the house scene for zone 2 viewpoints (VP-HALL/CORR/STUDY/LIV/DIN/KIT), else slice01
  if echo "$only" | grep -qE '(^|,)VP-(HALL|CORR|STUDY|LIV|DIN|KIT)'; then scenes=(house); else scenes=(slice01); fi
fi
for scene in "${scenes[@]}"; do
  mkdir -p "$OUT/$scene"
  run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_fx_masks.gd -- "--out=$OUT/$scene" "--face=512"
       "--scene=res://art_src/${scene}_blockout.tscn")
  if [ -z "${DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render (install xvfb + Mesa)"; exit 1; }
    run=(xvfb-run -a "${run[@]}")
  fi
  echo "== render effect masks of $scene"
  timeout 1800 "${run[@]}" >"$OUT/$scene.log" 2>&1 || { tail -30 "$OUT/$scene.log"; echo "RENDER FAILED"; exit 1; }
  grep -E "^fx masks|^rendered|SCRIPT ERROR" "$OUT/$scene.log" || true
  if grep -q "SCRIPT ERROR" "$OUT/$scene.log"; then tail -30 "$OUT/$scene.log"; exit 1; fi
done
if [ -n "$only" ]; then
  python3 "$GAME_DIR/tools/fx_mask_bake.py" --in "$OUT/${scenes[0]}" --only "$only"
else
  python3 "$GAME_DIR/tools/fx_mask_bake.py" --in "$OUT/slice01" "$OUT/house"
fi
guard_end
[ -z "$only" ] && guard_stamp fx_masks "${SRC[@]}"
exit 0
