extends SceneTree
## Headless test runner:  godot --headless --path game -s res://tests/run_tests.gd
## Runs every method named test_* in tests/test_*.gd. Exit code 0 = all passed.

const TEST_FILES := [
	"res://tests/test_pano_math.gd",
	"res://tests/test_projection_layers.gd",
	"res://tests/test_code_lock.gd",
	"res://tests/test_game_state.gd",
	"res://tests/test_hints.gd",
	"res://tests/test_content.gd",
	"res://tests/test_puzzles.gd",
	"res://tests/test_world.gd",
	"res://tests/test_audio.gd",
	"res://tests/test_solve_flow.gd",
	"res://tests/test_npcs.gd",
	"res://tests/test_zone2_puzzles.gd",
	"res://tests/test_zone2_flow.gd",
	"res://tests/test_zone2_qa.gd",
	"res://tests/test_dialog_ui.gd",
	"res://tests/test_zone2_texts.gd",
	"res://tests/test_house_life.gd",
	"res://tests/test_zone3.gd",
	"res://tests/test_zone4.gd",
	"res://tests/test_zone5.gd",
	"res://tests/test_zone6.gd",
	"res://tests/test_zone7.gd",
	"res://tests/test_zone8.gd",
	"res://tests/test_zone9.gd",
	"res://tests/test_zone10.gd",
	"res://tests/test_zone11.gd",
	"res://tests/test_zone12.gd",
	"res://tests/test_zone13.gd",
	"res://tests/test_save_code.gd",
	"res://tests/test_sources.gd",
]


func _initialize() -> void:
	_run.call_deferred()       # inside the running tree: nodes (AudioManager) need it


func _run() -> void:
	var data := GameData.new()
	if not data.load_file():
		printerr("FATAL: ", data.load_error)
		quit(2)
		return
	var total := 0
	var failed := 0
	for path in TEST_FILES:
		var script: GDScript = load(path)
		if script == null:
			printerr("FATAL: cannot load ", path)
			failed += 1
			continue
		for m in script.get_script_method_list():
			var name: String = m["name"]
			if not name.begins_with("test_"):
				continue
			var t: TestCase = script.new()
			t.data = data
			t.call(name)
			total += 1
			if t.failures.is_empty():
				print("  ok   %s :: %s" % [path.get_file(), name])
			else:
				failed += 1
				for f in t.failures:
					printerr("  FAIL %s :: %s — %s" % [path.get_file(), name, f])
	print("%d tests, %d failed" % [total, failed])
	quit(1 if failed > 0 else 0)
