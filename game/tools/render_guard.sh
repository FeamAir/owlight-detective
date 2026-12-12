# Sourced by the render scripts (tools/render_*.sh) — see tools/render_guard.py.
#   guard_stale <job> <src>…   true when the job's sources differ from its stamp (art_src/render_stamps.json)
#   guard_stamp <job> <src>…   record them after a complete render
#   guard_begin                save the painted / protected files (art_src/painted/protected.txt) once per run
#   guard_end                  put them back byte for byte (the EXIT trap calls it, also after a failure)
_GUARD=""
guard_stale() { python3 "$GAME_DIR/tools/render_guard.py" stale "$@"; }
guard_stamp() { python3 "$GAME_DIR/tools/render_guard.py" stamp "$@"; }
guard_begin() {
  [ -n "$_GUARD" ] && return 0
  _GUARD="$(mktemp -d)"
  python3 "$GAME_DIR/tools/render_guard.py" save "$_GUARD"
}
guard_end() {
  [ -z "$_GUARD" ] && return 0
  python3 "$GAME_DIR/tools/render_guard.py" restore "$_GUARD" | grep -v "^render guard: 0 " || true
  rm -rf "$_GUARD"
  _GUARD=""
}
