#!/usr/bin/env bash
# «Живая картинка»: renders effect masks of the slice 01 blockout (game/art_src/slice01_blockout.tscn):
#   game/assets/pano_fx/<panorama>_fx.png   R water, G sky, B tree crowns (equirect 1024×512, same mapping as the panorama)
#   game/data/world/pano_fx.yaml            where the crowns and the lamps are, per viewpoint (generated)
#
#   game/tools/render_fx_masks.sh              (~20 s)
#   game/tools/render_fx_masks.sh --if-stale   only if the blockout is newer than the masks (used by build_apk.sh)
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
only=""
for a in "$@"; do
  case "$a" in
    --if-stale) if_stale=1 ;;
    --only=*) only="${a#--only=}" ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

if [ "$if_stale" -eq 1 ]; then
  newest_src=$(stat -c %Y "$GAME_DIR"/art_src/blockout.gd "$GAME_DIR"/art_src/blockout_house.gd "$GAME_DIR"/art_src/*.tscn "$GAME_DIR"/art_src/render_fx_masks.gd | sort -n | tail -1)
  oldest_out=$(stat -c %Y "$GAME_DIR"/assets/pano_fx/*.png "$GAME_DIR"/data/world/pano_fx.yaml 2>/dev/null | sort -n | head -1 || echo 0)
  if [ -n "$oldest_out" ] && [ "$oldest_out" -ge "$newest_src" ]; then
    echo "effect masks are up to date"
    exit 0
  fi
  echo "blockout changed → re-rendering effect masks"
fi

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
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
