extends SceneTree
## QA gate (decision 41), additions to shots_zone1_panos.gd / shots_zone1_ui.gd: the screens those two do not take.
## Every zone-1 puzzle on all three levels, the bowls of the hard level, each bag item examined, the bag, the notebook
## tabs, the map; RU and EN for the talks and the puzzles; the start screens (main menu, settings, difficulty, pause)
## in RU and EN on three phone shapes. Screenshots only. --only=start takes just the start screens.
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_zone1_gate.gd -- --shots=/abs/dir

var shots_dir := ""
var only := ""
var main: Control
var _g: Node
var _n := 0

const PUZZLES := {"PZ-GATE-01": "VP-GATE-1", "PZ-PIER-01": "VP-PIER-1", "PZ-ALLEY-01": "VP-ALLEY-2",
	"PZ-GATE-02": "VP-GATE-2", "PZ-GATE-03": "VP-GATE-2"}
const ITEMS := ["IT-OWL", "IT-TICKET", "IT-GLASSES", "IT-STUDY-KEY"]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--only="):
			only = a.substr(7)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await _frames(4)
	await RenderingServer.frame_post_draw
	_n += 1
	root.get_texture().get_image().save_png("%s/%03d_%s.png" % [shots_dir, _n, name])


func _start(level: String, sp: Dictionary) -> Node:
	_g.new_game_at(level, sp)
	main._explore(false)
	await _frames(6)
	var ex: Node = main._screen
	ex.hide_goal_plate()
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	await _frames(2)
	return ex


func _clear(ex: Node) -> void:
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)


func _screen_size(sz: Vector2i) -> void:
	DisplayServer.window_set_size(sz)
	root.size = sz
	await _frames(4)


func _start_screens() -> void:
	for sz in [Vector2i(1600, 720), Vector2i(1920, 1080), Vector2i(2400, 1080)]:
		await _screen_size(sz)
		for lang in ["ru", "en"]:
			_g.settings["lang"] = lang
			var tag := "start_%s_%dx%d" % [lang, sz.x, sz.y]
			main.show_main_menu()
			await _frames(6)
			await _shot(tag + "_menu")
			var sp1: Node = main._screen.open_settings()
			await _frames(6)
			await _shot(tag + "_settings")
			sp1.queue_free()
			main._choose_difficulty()
			await _frames(6)
			await _shot(tag + "_difficulty")
			main._screen._pick("easy")
			await _frames(3)
			await _shot(tag + "_difficulty_easy")
			var ex: Node = await _start("normal", {"vp": "VP-GATE-1"})
			ex.open_pause()
			await _frames(6)
			await _shot(tag + "_pause")
			var pm: Node = ex._overlays.get_child(ex._overlays.get_child_count() - 1)
			pm.open_settings()
			await _frames(6)
			await _shot(tag + "_pause_settings")
			await _clear(ex)
	_g.settings["lang"] = "ru"
	await _screen_size(Vector2i(1600, 720))
	main.show_main_menu()
	await _frames(4)


func _through(dlg: Node, tag: String) -> void:
	var k := 0
	for i in 60:
		if not is_instance_valid(dlg) or not dlg.is_inside_tree() or dlg.state == "menu":
			return
		var box: Node = dlg.box()
		if box and box._i >= 0 and box._i < box.lines.size():
			box._shown_chars = 1e9
			if k < 2:
				k += 1
				await _shot("%s_%d" % [tag, k])
			box._advance()
			box._changed_at = 0
		await _frames(2)


func _talk(ex: Node, npc: String, tag: String) -> void:
	ex.talk_to(npc)
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	if dlg == null:
		return
	await _through(dlg, tag)
	await _shot(tag + "_menu")
	dlg.on_back()
	await create_timer(0.6).timeout


func _puzzles(lang: String, levels: Array) -> void:
	_g.settings["lang"] = lang
	for lvl in levels:
		for pz in PUZZLES:
			var solved: Array = ["PZ-GATE-01"]
			if pz != "PZ-GATE-01" and pz != "PZ-PIER-01":
				solved.append("PZ-PIER-01")
			var items: Array = ["IT-TICKET"] if pz == "PZ-GATE-03" else []
			var ex: Node = await _start(lvl, {"vp": PUZZLES[pz], "solved": solved if pz != "PZ-GATE-01" else [],
				"items": items})
			ex.open_puzzle(pz)
			await _frames(8)
			await _shot("%s_%s_%s" % [lang, str(pz).to_lower(), lvl])
			await _clear(ex)


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)

	# 0. the start screens: main menu, its settings, difficulty (nothing / easy picked), pause and its settings —
	# RU and EN, 1600×720 (the base), 1920×1080 (16:9) and 2400×1080 (20:9)
	await _start_screens()
	if only == "start":
		print("SHOTS: %d shots" % _n)
		quit(0)
		return

	# 1. every zone-1 puzzle on the three levels (RU)
	await _puzzles("ru", ["easy", "normal", "hard"])

	# 2. the bowls on every level, each bowl
	for lvl in ["easy", "hard"]:
		var ex: Node = await _start(lvl, {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"]})
		ex._on_tapped({"type": "hotspot", "id": "HS-ALLEY-FOUNTAIN"})
		await _frames(6)
		var cu: Node = null
		for c in ex._overlays.get_children():
			if c.get_script() != null and c.get_script().get_global_name() == "CloseupScreen":
				cu = c
		if cu:
			for s in cu.bowls():
				cu._bowl_zoom = s
				cu._layer.queue_redraw()
				await _shot("ru_bowl_%s_%s" % [s, lvl])
		await _clear(ex)

	# 3. the bag and each item examined; the notebook tabs; the map (normal, late state)
	var ex2: Node = await _start("normal", {"vp": "VP-GATE-2",
		"solved": ["PZ-GATE-01", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"], "items": ITEMS})
	ex2._open(load("res://scripts/ui/bag_panel.gd").new())
	await _frames(6)
	await _shot("ru_bag")
	await _clear(ex2)
	for it in ITEMS:
		ex2._open(load("res://scripts/ui/item_inspect.gd").new().setup(it))
		await _frames(6)
		await _shot("ru_item_%s" % str(it).to_lower())
		await _clear(ex2)
	ex2.open_notebook()
	await _frames(6)
	var nb: Node = ex2._overlays.get_child(ex2._overlays.get_child_count() - 1)
	for t in nb._tab_list():
		nb._select(t)
		await _frames(4)
		await _shot("ru_notebook_%s" % t)
	await _clear(ex2)
	ex2.open_map()
	await _frames(8)
	await _shot("ru_map")
	await _clear(ex2)

	# 4. EN: the talks and the puzzles
	_g.settings["lang"] = "en"
	var ex3: Node = await _start("normal", {"id": "after_intro", "vp": "VP-GATE-1"})
	await _talk(ex3, "MARTHA", "en_gate")
	ex3 = await _start("normal", {"vp": "VP-ALLEY-1"})
	await _talk(ex3, "FELIX", "en_fount")
	ex3 = await _start("normal", {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"]})
	await _talk(ex3, "MARTHA", "en_porch")
	await _puzzles("en", ["easy", "normal", "hard"])
	ex3 = await _start("normal", {"vp": "VP-GATE-2",
		"solved": ["PZ-GATE-01", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"], "items": ITEMS})
	ex3.open_notebook()
	await _frames(6)
	await _shot("en_notebook_case")
	await _clear(ex3)
	ex3.open_map()
	await _frames(8)
	await _shot("en_map")
	_g.settings["lang"] = "ru"
	_g.delete_save()
	print("SHOTS: %d shots" % _n)
	quit(0)
