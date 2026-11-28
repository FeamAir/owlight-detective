#!/usr/bin/env bash
# «Живая картинка»: renders effect masks of the slice 01 blockout (game/art_src/slice01_blockout.tscn):
#   game/assets/pano_fx/<panorama>_fx.png   R water, G sky, B tree crowns (equirect 1024×512, same mapping as the panorama)
#   game/data/world/pano_fx.yaml            where the crowns and the lamps are, per viewpoint (generated)
#
#   game/tools/render_fx_masks.sh              (~20 s)
#   game/tools/render_fx_masks.sh --if-stale   only if the blockout is newer than the masks (used by build_apk.sh)
#
# Needs the same as render_panos.sh: Godot 4.7.2 (GODOT), an OpenGL context (xvfb-run + Mesa), Python 3 with numpy,
# Pillow, PyYAML. The results are committed (PNG ~10–40 KB each), so the APK build does not need a GPU.
set -euo pipefail

GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
if_stale=0
for a in "$@"; do
  case "$a" in
    --if-stale) if_stale=1 ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

if [ "$if_stale" -eq 1 ]; then
  newest_src=$(stat -c %Y "$GAME_DIR"/art_src/blockout.gd "$GAME_DIR"/art_src/slice01_blockout.tscn "$GAME_DIR"/art_src/render_fx_masks.gd | sort -n | tail -1)
  oldest_out=$(stat -c %Y "$GAME_DIR"/assets/pano_fx/*.png "$GAME_DIR"/data/world/pano_fx.yaml 2>/dev/null | sort -n | head -1 || echo 0)
  if [ -n "$oldest_out" ] && [ "$oldest_out" -ge "$newest_src" ]; then
    echo "effect masks are up to date"
    exit 0
  fi
  echo "blockout changed → re-rendering effect masks"
fi

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_fx_masks.gd -- "--out=$OUT" "--face=512")
if [ -z "${DISPLAY:-}" ]; then
  command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render (install xvfb + Mesa)"; exit 1; }
  run=(xvfb-run -a "${run[@]}")
fi
echo "== render effect masks"
"${run[@]}" >"$OUT/godot.log" 2>&1 || { tail -30 "$OUT/godot.log"; echo "RENDER FAILED"; exit 1; }
grep -E "^fx masks|^rendered|SCRIPT ERROR" "$OUT/godot.log" || true
if grep -q "SCRIPT ERROR" "$OUT/godot.log"; then tail -30 "$OUT/godot.log"; exit 1; fi
python3 "$GAME_DIR/tools/fx_mask_bake.py" --in "$OUT"
