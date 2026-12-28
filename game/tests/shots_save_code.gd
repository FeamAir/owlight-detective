extends SceneTree
## Shots of the save code (owner's test run): the pause with «Код сохранения», its panel with the code of a zone-13
## save, the main menu's «Загрузить код» with a bad code and with the code loaded. Prints the code's length and
## checks that «Продолжить» after loading comes back to the same place with the same solved puzzles.
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/shots_save_code.gd -- --shots=/abs/dir

var main: Node
var _g: Node
var shots_dir := ""
var _fail: Array = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_fail.append(msg)
		printerr("SMOKE FAIL: %s" % msg)


func _shot(name: String) -> void:
	await _frames(4)
	if shots_dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/savecode_%s.png" % [shots_dir, name])


func _find(n: Node, cls: String) -> Node:
	for c in n.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == cls:
			return c
		var f := _find(c, cls)
		if f:
			return f
	return null


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1600, 720)
	_g = root.get_node_or_null("Game")
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	_g.delete_save()
	var sp: Dictionary = (_g.data.raw["slice13"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at("hard", sp)
	_g.state.vp = "VP-OBS-1"
	_g.state.yaw = 147.0
	var ex: Node = main._explore(false)
	await _frames(5)
	var solved_before: Array = _g.state.solved_order.duplicate()
	var clues_before: Array = _g.state.clues.duplicate()
	ex.open_pause()
	await _frames(3)
	var pm: Node = _find(ex, "PauseMenu")
	_expect(pm != null and pm.find_child("SaveCode", true, false) != null, "pause: «Код сохранения»")
	await _shot("1_pause")
	var panel: Node = pm.open_save_code()
	await _frames(3)
	var code: String = panel.code
	solved_before = _g.state.solved_order.duplicate()      # the state the code holds (the arrival may have added)
	clues_before = _g.state.clues.duplicate()
	print("SAVE CODE: zone 13 (hard, %d solved, %d clues): %d chars" % [solved_before.size(), clues_before.size(), code.length()])
	_expect(code.begins_with("OWL"), "the code shown")
	panel.copy()
	await _shot("2_code")
	if shots_dir != "":
		var f := FileAccess.open(shots_dir + "/savecode_zone13.txt", FileAccess.WRITE)
		f.store_string(code)
		f.close()
	# a new build, so to say: the save gone, the main menu, the code pasted
	_g.delete_save()
	_g.new_game("easy")
	main.show_main_menu()
	await _frames(5)
	var mm: Node = _find(main, "MainMenu")
	_expect(mm != null and mm.find_child("LoadCode", true, false) != null, "main menu: «Загрузить код»")
	await _shot("3_menu")
	var lp: Node = mm.open_load_code()
	await _frames(3)
	lp.field.text = code.substr(0, code.length() / 2)
	var bad: Dictionary = lp.load_now()
	_expect(not bool(bad["ok"]) and lp.status.text == _g.t("savecode.err.damaged"), "a cut code: «повреждён» (%s)" % lp.status.text)
	await _shot("4_load_bad")
	lp.field.text = code
	var res: Dictionary = lp.load_now()
	_expect(bool(res["ok"]), "the code loads")
	var st2: Object = res.get("state")
	if st2 != null:
		var miss: Array = solved_before.filter(func(x: Variant) -> bool: return not st2.solved_order.has(x))
		var miss_c: Array = clues_before.filter(func(x: Variant) -> bool: return not st2.clues.has(x))
		_expect(miss.is_empty() and miss_c.is_empty() and st2.solved_order.size() == solved_before.size(),
			"loaded: the same solved puzzles and clues (missing %s %s; %d vs %d)" % [miss, miss_c, st2.solved_order.size(), solved_before.size()])
	await _shot("5_load_ok")
	await create_timer(2.0).timeout
	await _frames(5)
	_expect(_g.state.vp == "VP-OBS-1" and is_equal_approx(_g.state.yaw, 147.0) and _g.state.difficulty == "hard", "the same place, look and level")
	for pz in solved_before:
		_expect(_g.state.is_solved(str(pz)), "after «Продолжить» still solved: %s" % pz)
	_expect(main._screen != null and main._screen.get_script().get_global_name() != "MainMenu", "the game went on")
	await _shot("6_continued")
	_g.delete_save()
	print("SHOTS SAVE CODE: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)
