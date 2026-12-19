extends SceneTree
## Zone 9 puzzle screens and snapshots on 1600 × 720 (QA zone9-blockout r1: the doll's house, the ballerina, the train,
## the rose): xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/shots_zone9.gd -- --shots=/abs/dir [--level=hard]

var shots_dir := ""
var lvl := "hard"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		if a.begins_with("--level="):
			lvl = a.substr(8)
	_run.call_deferred()


func _shot(name: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/z9s_%s_%s.png" % [shots_dir, lvl, name])


func _run() -> void:
	# the classes are loaded at run time: in -s mode the Game autoload is not there when this script compiles
	var Zone9: GDScript = load("res://scripts/core/zone9_logic.gd")
	var PzScreen9: GDScript = load("res://scripts/puzzles/zone9_puzzle_screen.gd")
	var SnapV: GDScript = load("res://scripts/ui/snapshot_view.gd")
	var DocV: GDScript = load("res://scripts/ui/document_view.gd")
	var g: Node = root.get_node("Game")
	g.settings["lang"] = "ru"
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame
	var sp: Dictionary = (g.data.raw["slice9"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	g.new_game_at(lvl, sp)
	Zone9.enter(g.state)
	Zone9.lantern_done(g.state)
	for x in ["CL-SIGNS-3", "DOC-NURS-DRAWING", "DOC-NURS-FRIEZE", "SNAP-DOLL-CELLAR", "SNAP-DOLL-PLAN"]:
		g.state.give(x)
	g.state.vp = "VP-NURS-1"
	main._explore(false)
	for i in 10:
		await process_frame
	var ex: Node = main._screen
	for pz in ["PZ-NURS-01", "PZ-NURS-02", "PZ-NURS-03", "PZ-BOUD-01", "PZ-BOUD-02", "PZ-BOUD-03"]:
		ex.open_puzzle(pz)
		await process_frame
		var scr: Node = null
		for c in ex._overlays.get_children():
			if "pz" in c and c.pz == pz:
				scr = c
		if scr == null:
			continue
		for s in PzScreen9.SOURCES9.get(pz, []):
			g.state.set_flag("attached.%s.%s" % [pz, s[0]])
		scr._refresh()
		if pz == "PZ-NURS-02":
			scr.next_stage()
			scr.next_stage()
			scr.toggle_mark("bil", "S")
			scr.toggle_mark("pantry", "W")
			scr._refresh()
		if pz == "PZ-BOUD-01":
			Zone9.boud01_stage_done(g.state, 1)
			scr._stage_ui()
			scr._refresh()
			await _shot(pz + "_stage2")
			Zone9.boud01_stage_done(g.state, 2)
			scr._stage_ui()
			scr._refresh()
		await _shot(pz)
		if pz == "PZ-NURS-02":
			scr._scroll_plan(-2000.0)                  # the bottom of the plan: the kitchen, the cellar inset
			await _shot(pz + "_bottom")
		scr.close()
		await process_frame
	for doc in ["DOC-NURS-FRIEZE", "SNAP-DOLL-CELLAR"]:
		var v: Node = (SnapV.new().setup(doc) if doc.begins_with("SNAP") else DocV.new().setup(doc)) as Node
		ex._open(v)
		await _shot(doc)
		v.close()
	# the doll's cellar rack on every level in both value sets (slice-10-spec 14.3 D4)
	for prof in ["test", "release"]:
		g.data.values_profile = prof
		for lv in ["easy", "normal", "hard"]:
			g.state.difficulty = lv
			var cv: Node = SnapV.new().setup("SNAP-DOLL-CELLAR")
			ex._open(cv)
			await _shot("cellar_%s_%s" % [prof, lv])
			cv.close()
	g.data.values_profile = "test"
	g.state.difficulty = lvl
	g.state.vp = "VP-ALLEY-2"                        # the grounds sheet: the house mark and the compass (QA М-7)
	ex.open_map()
	await _shot("map_grounds")
	quit(0)
