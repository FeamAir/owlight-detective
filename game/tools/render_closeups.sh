#!/usr/bin/env bash
# Renders close-up backgrounds from the 3D blockouts (game/art_src/render_closeups.gd) into game/assets/cu/*.jpg,
# so that no close-up is an empty placeholder (owner playtest 29.11, п. 8). The puzzle details stay an engine layer.
# Scenes: zone 1 (slice01_blockout.tscn) and zone 2 (house_blockout.tscn: every close-up with its ID pass →
# game/data/world/cu_zones.yaml, the touch zones of the parts).
#
#   game/tools/render_closeups.sh                  render all close-ups
#   game/tools/render_closeups.sh --if-stale       only the scenes whose sources changed since their last full render
#                                                  (hash stamps, tools/render_guard.py; used by build_apk.sh)
# Painted close-ups (art_src/painted/protected.txt) are never overwritten: they are saved before and put back after.
#   game/tools/render_closeups.sh --scene=house    one scene (slice01 | house)
#
# Needs: Godot 4.7.2 (GODOT) and an OpenGL context (xvfb-run + Mesa is enough). Results are committed.
set -euo pipefail

# one Godot run at a time (CLAUDE.md, owlight-build): take the shared lock unless the caller (build_apk.sh) holds it
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
CU_DIR="$GAME_DIR/assets/cu"
HOUSE_PREFIXES=(cu_hall_ cu_corr_ cu_liv_ cu_din_ cu_kit_ cu_study_ photo_ cu_lib_ cu_gal_ cu_jul_ cu_bil_ cu_doc_ cu_cons_ cu_gard_ cu_maze_ cu_work_ cu_chap_ cu_ida_ cu_arch_)
if_stale=0
stamp_only=0
only=""
cu_only=""
for a in "$@"; do
  case "$a" in
    --only=*) cu_only="$a" ;;   # assets: a comma list, prefix* allowed (zone 3: --only=cu_lib_*,cu_gal_*,…)
    --if-stale) if_stale=1 ;;
    --stamp) stamp_only=1 ;;     # declare the outputs in the tree current for the sources as they are (no render)
    --scene=*) only="${a#--scene=}" ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

tools_src=("$GAME_DIR/art_src/render_closeups.gd" "$GAME_DIR/tools/photo_finish.py" "$GAME_DIR/tools/cu_zones.py")
src_slice01=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/slice01_blockout.tscn" "${tools_src[@]}")
src_house=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_house.gd" "$GAME_DIR/art_src/blockout_zone4.gd" "$GAME_DIR/art_src/blockout_zone5.gd" "$GAME_DIR/art_src/blockout_zone6.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/blockout_zone8.gd" "$GAME_DIR/art_src/blockout_zone9.gd" "$GAME_DIR/art_src/blockout_zone10.gd" "$GAME_DIR/art_src/blockout_zone11.gd" "$GAME_DIR/art_src/blockout_zone12.gd" "$GAME_DIR/art_src/blockout_zone13.gd" "$GAME_DIR/art_src/house_blockout.tscn" "${tools_src[@]}")
. "$GAME_DIR/tools/render_guard.sh"
trap guard_end EXIT
if [ "$stamp_only" -eq 1 ]; then
  for sc in slice01 house; do s_="src_$sc[@]"; guard_stamp "closeups_$sc" "${!s_}"; done
  echo "closeups: stamps recorded"; exit 0
fi

stale() { local srcs="src_$1[@]"; guard_stale "closeups_$1" "${!srcs}"; }

render() {   # scene
  local scene="$1" OUT
  guard_begin
  OUT="$(mktemp -d)"
  run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_closeups.gd -- "--out=$OUT" "--scene=res://art_src/${scene}_blockout.tscn" ${cu_only:+"$cu_only"})
  if [ -z "${DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render (install xvfb + Mesa)"; rm -rf "$OUT"; exit 1; }
    run=(xvfb-run -a "${run[@]}")
  fi
  echo "== close-ups of $scene"
  timeout 1800 "${run[@]}" >"$OUT/godot.log" 2>&1 || { tail -30 "$OUT/godot.log"; echo "RENDER FAILED"; rm -rf "$OUT"; exit 1; }
  grep -E "^rendered|SCRIPT ERROR|render_closeups" "$OUT/godot.log" || true
  if grep -q "SCRIPT ERROR" "$OUT/godot.log"; then tail -30 "$OUT/godot.log"; rm -rf "$OUT"; exit 1; fi
  mkdir -p "$CU_DIR" "$GAME_DIR/art_src/ids"
  touch "$GAME_DIR/art_src/ids/.gdignore"      # ID passes are inputs of tools/cu_zones.py, not game resources
  for f in "$OUT"/*_id.png; do [ -e "$f" ] && python3 "$GAME_DIR/tools/id_snap.py" "$f"; done   # exact legend colours
  for f in "$OUT"/*_id.png "$OUT"/*_id.json; do
    [ -e "$f" ] && cp "$f" "$GAME_DIR/art_src/ids/"
  done
  local prot
  prot="$(python3 "$GAME_DIR/tools/render_guard.py" list)"
  for f in "$OUT"/*.jpg; do
    [ -e "$f" ] || continue
    name="$(basename "$f")"
    if grep -qxF "assets/cu/$name" <<<"$prot"; then continue; fi   # painted: not even for a moment (guard_end checks)
    case "$name" in
      photo_*) python3 "$GAME_DIR/tools/photo_finish.py" "$f" "$CU_DIR/$name" ;;   # sepia, vignette, grain
      *) if [ -f "$GAME_DIR/art_src/painted/cu/$name" ]; then cp "$GAME_DIR/art_src/painted/cu/$name" "$CU_DIR/$name"   # brief 38: AI-painted close-up wins
         else cp "$f" "$CU_DIR/$name"; fi ;;
    esac
    # lossy import like the panoramas (no VRAM compression, no mipmaps)
    [ -f "$CU_DIR/$name.import" ] || printf '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.82\nmipmaps/generate=false\n' >"$CU_DIR/$name.import"
  done
  rm -rf "$OUT"
  if [ "$scene" = "slice01" ]; then
    # touch zones of the PIER-01 scene and the thumbnails of its points from the ID pass (layouts.yaml is rewritten)
    python3 "$GAME_DIR/tools/cu_zones.py" --asset cu_pier_scene_v14 --puzzle PZ-PIER-01
  else
    python3 "$GAME_DIR/tools/cu_zones.py" --zones-yaml "${HOUSE_PREFIXES[@]}"
    python3 "$GAME_DIR/tools/cu_zones.py" --liv03     # LIV-03 differences from the ID passes of the photographs
  fi
  guard_end                                      # painted close-ups and their touch zones back
  if [ -z "$cu_only" ]; then local srcs="src_$scene[@]"; guard_stamp "closeups_$scene" "${!srcs}"; fi   # a full render only
}

any=0
for scene in slice01 house; do
  [ -n "$only" ] && [ "$only" != "$scene" ] && continue
  if [ "$if_stale" -eq 1 ] && ! stale "$scene"; then
    echo "close-ups of $scene are up to date"
    continue
  fi
  render "$scene"
  any=1
done
echo "close-ups written to game/assets/cu/"
[ "$any" -eq 1 ] && { python3 "$GAME_DIR/tools/contrast_check.py" || echo "WARNING: contrast_check found weak objects (see above)"; }
exit 0
