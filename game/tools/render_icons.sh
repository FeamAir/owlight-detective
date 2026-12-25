#!/usr/bin/env bash
# Bag icons of all items (rework 30.11, designer 3): models in the house blockout (IconModels) → art_src/render_icons.gd
# → tools/icon_finish.py (outline, soft shadow, 256×256) → game/assets/items/<inspect asset>.png. data_build.py fails
# if an item has no icon of its own (the placeholder is a build error).
#
#   game/tools/render_icons.sh              (~20 s)
#   game/tools/render_icons.sh --if-stale   only if its sources changed (hash stamp, tools/render_guard.py; build_apk.sh)
set -euo pipefail
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
OUT_ASSETS="$GAME_DIR/assets/items"
SRC=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_house.gd" "$GAME_DIR/art_src/blockout_zone4.gd" "$GAME_DIR/art_src/blockout_zone5.gd" "$GAME_DIR/art_src/blockout_zone6.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/blockout_zone8.gd" "$GAME_DIR/art_src/blockout_zone9.gd" "$GAME_DIR/art_src/blockout_zone10.gd" "$GAME_DIR/art_src/blockout_zone11.gd" "$GAME_DIR/art_src/blockout_zone12.gd" "$GAME_DIR/art_src/blockout_zone13.gd" "$GAME_DIR/art_src/house_blockout.tscn" "$GAME_DIR/art_src/render_icons.gd" "$GAME_DIR/tools/icon_finish.py")
while IFS= read -r f; do SRC+=("$f"); done < <(ls "$GAME_DIR"/art_src/painted/items/*.png 2>/dev/null)
. "$GAME_DIR/tools/render_guard.sh"
if [ "${1:-}" = "--stamp" ]; then guard_stamp icons "${SRC[@]}"; echo "icons: stamp recorded"; exit 0; fi   # outputs declared current
if [ "${1:-}" = "--if-stale" ] && ! guard_stale icons "${SRC[@]}"; then echo "item icons are up to date"; exit 0; fi
# one Godot run at a time (CLAUDE.md, owlight-build): take the shared lock unless the caller (build_apk.sh) holds it
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
OUT="$(mktemp -d)"
trap 'guard_end; rm -rf "$OUT"' EXIT
guard_begin
run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_icons.gd -- "--out=$OUT")
if [ -z "${DISPLAY:-}" ]; then
  command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render"; exit 1; }
  run=(xvfb-run -a "${run[@]}")
fi
timeout 900 "${run[@]}" >"$OUT/godot.log" 2>&1 || { tail -30 "$OUT/godot.log"; echo "RENDER FAILED"; exit 1; }
if grep -q "SCRIPT ERROR" "$OUT/godot.log"; then grep -A3 "SCRIPT ERROR" "$OUT/godot.log" | head -20; exit 1; fi
mkdir -p "$OUT_ASSETS"
python3 "$GAME_DIR/tools/icon_finish.py" "$OUT" "$OUT_ASSETS"
guard_end
guard_stamp icons "${SRC[@]}"
