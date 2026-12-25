#!/usr/bin/env bash
# Renders the 3D blockouts into:
#   game/assets/pano/pan_*.jpg          360° panoramas (equirect 2:1), one per viewpoint
#   game/assets/map/map_grounds.jpg     zone map (top view, zone 1 scene)
#   game/assets/map/map_floor1.png      pencil floor plan of the house + game/data/world/floorplan_f1.json (zone 2 scene)
#   game/data/world/pano_anchors.yaml   yaw/pitch/size_deg of hotspots, overlays and transition marks from the 3D scenes
# and rewrites yaw/pitch/size_deg in game/data/world/hotspots.yaml and viewpoints.yaml from the anchors.
# Scenes: art_src/slice01_blockout.tscn (zone 1, outdoors) and art_src/house_blockout.tscn (zone 2, house ground floor,
# with ambient occlusion from a depth pass — the Compatibility renderer has no SSAO). Each scene is baked on its own;
# pano_bake.py keeps the viewpoints of the other one.
#
#   game/tools/render_panos.sh                 full quality (cube faces 2048 → equirect 4096×2048)
#   game/tools/render_panos.sh --fast          preview (faces 768 → 2048×1024)
#   game/tools/render_panos.sh --if-stale      only the scenes whose sources changed since their last full render
#                                              (hash stamps, tools/render_guard.py; build_apk.sh). Painted files
#                                              (art_src/painted/protected.txt: panoramas, the grounds map) are put back.
#   game/tools/render_panos.sh --scene=house   only one scene (slice01 | house)
#   game/tools/render_panos.sh --scene=house --only=VP-LIB-1,VP-GAL-1   only these viewpoints' panoramas (anchors and the
#                                              floor plans are baked for all; zone 3: the painted zone 2 is not touched)
#
# Needs: Godot 4.7.2 (GODOT), an OpenGL context — xvfb-run + Mesa (llvmpipe) is enough on a headless machine,
# Python 3 with numpy, Pillow, PyYAML. The results are committed, so the APK build does not need a GPU unless a
# blockout changed.
set -euo pipefail

# one Godot run at a time (CLAUDE.md, owlight-build): take the shared lock unless the caller (build_apk.sh) holds it
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
face=2048
width=4096
if_stale=0
stamp_only=0
only=""
vps_only=""
for a in "$@"; do
  case "$a" in
    --only=*) vps_only="$a" ;;
    --fast) face=768; width=2048 ;;
    --if-stale) if_stale=1 ;;
    --stamp) stamp_only=1 ;;     # declare the outputs in the tree current for the sources as they are (no render)
    --scene=*) only="${a#--scene=}" ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

# scene → sources and the panoramas it produces
tools_src=("$GAME_DIR/art_src/render_panos.gd" "$GAME_DIR/tools/pano_bake.py")
src_slice01=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/slice01_blockout.tscn" "${tools_src[@]}")
src_house=("$GAME_DIR/art_src/blockout.gd" "$GAME_DIR/art_src/blockout_house.gd" "$GAME_DIR/art_src/blockout_zone4.gd" "$GAME_DIR/art_src/blockout_zone5.gd" "$GAME_DIR/art_src/blockout_zone6.gd" "$GAME_DIR/art_src/blockout_zone7.gd" "$GAME_DIR/art_src/blockout_zone8.gd" "$GAME_DIR/art_src/blockout_zone9.gd" "$GAME_DIR/art_src/blockout_zone10.gd" "$GAME_DIR/art_src/blockout_zone11.gd" "$GAME_DIR/art_src/blockout_zone12.gd" "$GAME_DIR/art_src/blockout_zone13.gd" "$GAME_DIR/art_src/house_blockout.tscn" "${tools_src[@]}")
. "$GAME_DIR/tools/render_guard.sh"
trap guard_end EXIT
if [ "$stamp_only" -eq 1 ]; then
  for sc in slice01 house; do s_="src_$sc[@]"; guard_stamp "panos_$sc" "${!s_}"; done
  echo "panos: stamps recorded"; exit 0
fi

stale() { local srcs="src_$1[@]"; guard_stale "panos_$1" "${!srcs}"; }

run_scene() {   # scene
  local scene="$1" extra=()
  [ "$scene" = "house" ] && extra=(--ao)
  local OUT
  guard_begin
  OUT="$(mktemp -d)"
  run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_panos.gd -- "--out=$OUT" "--face=$face"
       "--scene=res://art_src/${scene}_blockout.tscn" "${extra[@]}" ${vps_only:+"$vps_only"})
  if [ -z "${DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render (install xvfb + Mesa)"; rm -rf "$OUT"; exit 1; }
    run=(xvfb-run -a "${run[@]}")
  fi
  echo "== render $scene blockout (faces ${face}px)"
  timeout 3600 "${run[@]}" >"$OUT/godot.log" 2>&1 || { tail -30 "$OUT/godot.log"; echo "RENDER FAILED"; rm -rf "$OUT"; exit 1; }
  grep -E "^rendered|OCCLUDED|SCRIPT ERROR" "$OUT/godot.log" || true
  if grep -q "SCRIPT ERROR" "$OUT/godot.log"; then tail -30 "$OUT/godot.log"; rm -rf "$OUT"; exit 1; fi
  echo "== bake $scene: equirect ${width}×$((width / 2)), map / floor plan, anchors"
  local rc=0
  python3 "$GAME_DIR/tools/pano_bake.py" --in "$OUT" --width "$width" || rc=$?
  rm -rf "$OUT"
  guard_end
  if [ "$rc" -eq 0 ] && [ -z "$vps_only" ] && [ "$face" -eq 2048 ]; then local srcs="src_$scene[@]"; guard_stamp "panos_$scene" "${!srcs}"; fi
  return $rc
}

rc=0
for scene in slice01 house; do
  [ -n "$only" ] && [ "$only" != "$scene" ] && continue
  if [ "$if_stale" -eq 1 ] && ! stale "$scene"; then
    echo "panoramas of $scene are up to date"
    continue
  fi
  [ "$if_stale" -eq 1 ] && echo "$scene blockout changed → re-rendering its panoramas"
  run_scene "$scene" || rc=$?
done
exit $rc
