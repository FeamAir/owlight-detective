#!/usr/bin/env bash
# Runs all checks headless: data validation (Python), GDScript unit tests, UI smoke run.
# Usage: game/tools/run_tests.sh            (from anywhere)
# Env:   GODOT — path to the Godot 4.7 binary (default: godot in PATH)
set -euo pipefail

# One Godot run at a time: smoke tests share user://save_slot1.json and the import cache, so parallel runs
# (two agents, or a manual screenshot run) break each other. Waits for the other run instead of failing.
if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi

GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
LOG_DIR="$(mktemp -d)"
trap 'rm -rf "$LOG_DIR"' EXIT

echo "== data: YAML → JSON + checks"
python3 "$GAME_DIR/tools/data_build.py"
python3 "$GAME_DIR/tools/gen_placeholders.py"

echo "== tools: panorama auto-checks, unit tests on synthetic data (tools/test_pano_qa.py)"
python3 "$GAME_DIR/tools/test_pano_qa.py" 2>&1 | tail -3
echo "== tools: render guard — painted art never overwritten, staleness by source hash (tools/test_render_guard.py)"
python3 "$GAME_DIR/tools/test_render_guard.py" 2>&1 | tail -3
echo "== tools: sprite placement idempotent on a fresh clone — bases keyed by render content, not mtime (tools/test_sprite_place.py)"
python3 "$GAME_DIR/tools/test_sprite_place.py" 2>&1 | tail -3
echo "== tools: render_patches.sh — painted layers and their frames, .import files and protected.txt kept (tools/test_render_patches.py)"
python3 "$GAME_DIR/tools/test_render_patches.py" 2>&1 | tail -3
echo "== tools: render_*.sh --if-stale on a clean checkout of HEAD renders nothing (tools/test_render_if_stale.sh)"
"$GAME_DIR/tools/test_render_if_stale.sh" HEAD
echo "== tools: pano_bake — anchors locked by artists stay put (tools/test_pano_bake_locks.py)"
python3 "$GAME_DIR/tools/test_pano_bake_locks.py" 2>&1 | tail -3
echo "== tools: data_build — PZ-KIT-02 documents from values (tools/test_data_build_kit02.py)"
python3 "$GAME_DIR/tools/test_data_build_kit02.py" 2>&1 | tail -3
echo "== tools: data_build — numbers of the notebook cards from values (tools/test_data_build_cards.py)"
python3 "$GAME_DIR/tools/test_data_build_cards.py" 2>&1 | tail -3
echo "== tools: data_build — sources of mandatory puzzles on the main path, auto-grants, start points (brief 99; tools/test_data_build_sources.py)"
python3 "$GAME_DIR/tools/test_data_build_sources.py" 2>&1 | tail -3
echo "== tools: data_build — placement figures, reactions_until, LIV-03 pixels_same (QA full-run r1; tools/test_data_build_r1.py)"
python3 "$GAME_DIR/tools/test_data_build_r1.py" 2>&1 | tail -3

echo "== tools: zone 3 solvers — spec examples and unique answers (tools/test_zone3_solvers.py)"
python3 "$GAME_DIR/tools/test_zone3_solvers.py" 2>&1 | tail -3
echo "== tools: zone 4 solvers — spec examples and unique answers (tools/test_zone4_solvers.py)"
python3 "$GAME_DIR/tools/test_zone4_solvers.py" 2>&1 | tail -3
echo "== tools: zone 5 solvers — spec examples and unique answers (tools/test_zone5_solvers.py)"
python3 "$GAME_DIR/tools/test_zone5_solvers.py" 2>&1 | tail -3
echo "== tools: zone 6 solvers — spec examples and unique answers (tools/test_zone6_solvers.py)"
python3 "$GAME_DIR/tools/test_zone6_solvers.py" 2>&1 | tail -3
echo "== tools: zone 7 solvers — spec examples and unique answers (tools/test_zone7_solvers.py)"
python3 "$GAME_DIR/tools/test_zone7_solvers.py" 2>&1 | tail -3
echo "== tools: zone 8 solvers — spec examples and unique answers (tools/test_zone8_solvers.py)"
python3 "$GAME_DIR/tools/test_zone8_solvers.py" 2>&1 | tail -3
echo "== tools: zone 9 solvers — spec examples and unique answers (tools/test_zone9_solvers.py)"
python3 "$GAME_DIR/tools/test_zone9_solvers.py" 2>&1 | tail -3
echo "== tools: zone 10 solvers — spec examples, unique answers, the pipe generator (tools/test_zone10_solvers.py)"
python3 "$GAME_DIR/tools/test_zone10_solvers.py" 2>&1 | tail -3
echo "== tools: zone 11 solvers — spec examples, unique answers, the maze generator (tools/test_zone11_solvers.py)"
python3 "$GAME_DIR/tools/test_zone11_solvers.py" 2>&1 | tail -3
echo "== tools: zone 12 solvers — spec examples, unique answers, the panel simulator (tools/test_zone12_solvers.py)"
python3 "$GAME_DIR/tools/test_zone12_solvers.py" 2>&1 | tail -3
echo "== tools: zone 13 solvers — spec examples, one answer, the pin generator, the accusation (tools/test_zone13_solvers.py)"
python3 "$GAME_DIR/tools/test_zone13_solvers.py" 2>&1 | tail -3
echo "== tools: save code of the owner's test run — encode / decode / damaged / old format (tools/test_save_code.py)"
python3 "$GAME_DIR/tools/test_save_code.py" 2>&1 | tail -3

echo "== import"
"$GODOT" --headless --path "$GAME_DIR" --import >"$LOG_DIR/import.log" 2>&1 || { cat "$LOG_DIR/import.log"; exit 1; }

fail=0
run() {   # name, script
  local name="$1" script="$2"
  echo "== $name"
  # watchdog: a script error inside an awaited UI step would otherwise hang the run
  if ! timeout 900 "$GODOT" --headless --path "$GAME_DIR" -s "$script" >"$LOG_DIR/$name.log" 2>&1; then
    fail=1
  fi
  # script errors do not change the exit code of the engine — treat them as failures
  if grep -qE "SCRIPT ERROR|Parse Error" "$LOG_DIR/$name.log"; then
    fail=1
  fi
  grep -E "FAIL|SCRIPT ERROR|Parse Error|tests,|SMOKE" "$LOG_DIR/$name.log" || true
}
run unit res://tests/run_tests.gd
run smoke res://tests/smoke_ui.gd
run smoke2 res://tests/smoke_zone2.gd     # zone 2: the real screens of the house (slice-02-spec 10.1)
run smoke3 res://tests/smoke_zone3.gd     # zone 3: the evening to the supper (zone 4) on every level (slice-03-spec, decision 55)
run smoke4 res://tests/smoke_zone4.gd     # zone 4: after supper to Night 1 → the morning of zone 5 on every level (slice-04-spec v0.4)
run smoke5 res://tests/smoke_zone5.gd     # zone 5: the morning to the lunch → the afternoon of zone 6 on every level (slice-05-spec v0.6)
run smoke6 res://tests/smoke_zone6.gd     # zone 6: the afternoon to Ida's confession → zone 7 on every level, both branches of Ф-III-1
run smoke7 res://tests/smoke_zone7.gd     # zone 7: before supper to the supper of day 2 (zone 8) on every level, both plates of Ф-IV-2
run smoke8 res://tests/smoke_zone8.gd     # zone 8: the evening of day 2 into zone 9 on every level, both branches of Ф-IV-1
run smoke9 res://tests/smoke_zone9.gd     # zone 9: the nursery, the boudoir, «Ночь 2» to «Конец зоны 9» on every level
run smoke10 res://tests/smoke_zone10.gd   # zone 10: the cellar, the boiler room, the passage to «Конец зоны 10» on every level, both branches of Ф-V-1
run smoke11 res://tests/smoke_zone11.gd   # zone 11: the passages, the tape, the supper grid, the call to Hald, the maze to «Конец зоны 11» on every level
run smoke12 res://tests/smoke_zone12.gd   # zone 12: the tower — the door, Tarn, the notes, the mechanism, the bells, П39 to «Конец зоны 12» on every level
run smoke13 res://tests/smoke_zone13.gd   # zone 13: the observatory, the accusation, the epilogue to «Дело закрыто» in the main menu on every level
run smoke_buttons res://tests/smoke_buttons.gd   # decision 92: every button on every puzzle screen of every zone ≥ 96 × 96, inside the screen, none over another

if [ "$fail" -ne 0 ]; then
  echo "TESTS FAILED"
  exit 1
fi
echo "ALL TESTS PASSED"
