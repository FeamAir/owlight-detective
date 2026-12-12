#!/usr/bin/env bash
# The build's render step on a clean tree changes nothing (QA: build_apk.sh re-rendered the blockout over painted
# art). Checks out a commit (default HEAD) into a temporary git worktree, runs every render_*.sh --if-stale there with
# GODOT=false (a job that would render fails loudly instead of rendering), and wants `git status` empty after it.
#   game/tools/test_render_if_stale.sh [REV]
set -uo pipefail
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="$(git -C "$GAME_DIR" rev-parse --show-toplevel)"
REV="${1:-HEAD}"
WT="$(mktemp -d)/wt"
cleanup() { git -C "$REPO" worktree remove --force "$WT" >/dev/null 2>&1; rm -rf "$(dirname "$WT")"; }
trap cleanup EXIT
git -C "$REPO" worktree add --detach "$WT" "$REV" >/dev/null 2>&1 || { echo "FAIL: cannot check out $REV"; exit 1; }
fail=0
for s in panos fx_masks closeups people layers icons; do
  out=$(cd "$WT" && OWLIGHT_LOCK_HELD=1 GODOT=false DISPLAY=:0 "game/tools/render_$s.sh" --if-stale 2>&1)
  rc=$?
  if [ $rc -ne 0 ] || ! echo "$out" | grep -qiE "up to date|not rendered"; then
    echo "FAIL: render_$s.sh --if-stale wants to render on a clean tree (its sources differ from art_src/render_stamps.json):"
    echo "$out" | tail -5 | sed 's/^/    /'
    fail=1
  fi
  if echo "$out" | grep -qiE "re-render|== render|== close-ups"; then fail=1; fi
done
st=$(git -C "$WT" status --porcelain)
if [ -n "$st" ]; then
  echo "FAIL: the tree changed:"; echo "$st" | head -20 | sed 's/^/    /'; fail=1
fi
if [ $fail -eq 0 ]; then echo "render --if-stale on a clean tree: OK (nothing rendered, git status empty)"; else echo "render --if-stale on a clean tree: FAILED"; fi
exit $fail
