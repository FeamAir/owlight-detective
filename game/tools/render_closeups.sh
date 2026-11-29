#!/usr/bin/env bash
# Renders close-up backgrounds from the 3D blockout (game/art_src/render_closeups.gd) into game/assets/cu/*.jpg,
# so that no close-up is an empty placeholder (owner playtest 29.11, п. 8). The puzzle details stay an engine layer.
#
#   game/tools/render_closeups.sh              render all close-ups (~20 s)
#   game/tools/render_closeups.sh --if-stale   only if the blockout or the camera table is newer (used by build_apk.sh)
#
# Needs: Godot 4.7.2 (GODOT) and an OpenGL context (xvfb-run + Mesa is enough). Results are committed.
set -euo pipefail

GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
CU_DIR="$GAME_DIR/assets/cu"
if_stale=0
for a in "$@"; do
  case "$a" in
    --if-stale) if_stale=1 ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

if [ "$if_stale" -eq 1 ]; then
  newest_src=$(stat -c %Y "$GAME_DIR"/art_src/blockout.gd "$GAME_DIR"/art_src/render_closeups.gd "$GAME_DIR"/art_src/*.tscn | sort -n | tail -1)
  oldest_out=$(stat -c %Y "$CU_DIR"/*.jpg 2>/dev/null | sort -n | head -1 || true)
  if [ -n "$oldest_out" ] && [ "$oldest_out" -ge "$newest_src" ]; then
    echo "close-ups are up to date"
    exit 0
  fi
  echo "blockout changed → re-rendering close-ups"
fi

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_closeups.gd -- "--out=$OUT")
if [ -z "${DISPLAY:-}" ]; then
  command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render (install xvfb + Mesa)"; exit 1; }
  run=(xvfb-run -a "${run[@]}")
fi
"${run[@]}" >"$OUT/godot.log" 2>&1 || { tail -30 "$OUT/godot.log"; echo "RENDER FAILED"; exit 1; }
grep -E "^rendered|SCRIPT ERROR|render_closeups" "$OUT/godot.log" || true
if grep -q "SCRIPT ERROR" "$OUT/godot.log"; then tail -30 "$OUT/godot.log"; exit 1; fi
mkdir -p "$CU_DIR" "$GAME_DIR/art_src/ids"
touch "$GAME_DIR/art_src/ids/.gdignore"      # ID passes are inputs of tools/cu_zones.py, not game resources
for f in "$OUT"/*_id.png "$OUT"/*_id.json; do
  [ -e "$f" ] && cp "$f" "$GAME_DIR/art_src/ids/"
done
for f in "$OUT"/*.jpg; do
  name="$(basename "$f")"
  cp "$f" "$CU_DIR/$name"
  # lossy import like the panoramas (no VRAM compression, no mipmaps)
  [ -f "$CU_DIR/$name.import" ] || printf '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.82\nmipmaps/generate=false\n' >"$CU_DIR/$name.import"
done
echo "close-ups written to game/assets/cu/"
# touch zones of the PIER-01 scene and the thumbnails of its points from the ID pass (layouts.yaml is rewritten)
python3 "$GAME_DIR/tools/cu_zones.py" --asset cu_pier_scene_v14 --puzzle PZ-PIER-01
python3 "$GAME_DIR/tools/contrast_check.py" || echo "WARNING: contrast_check found weak objects (see above)"
