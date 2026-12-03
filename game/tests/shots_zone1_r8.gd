extends SceneTree
## Round 8 (owner notes art-v3): №2 one language after a switch in the game, №14 transition marks on the ground,
## №3 the painted falling leaves. Screenshots only.
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_zone1_r8.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var _n := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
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


func _switch_language(ex: Node) -> void:
	ex.open_pause()
	await _frames(3)
	var pm: Node = ex._overlays.get_child(ex._overlays.get_child_count() - 1)
	var sp: Node = pm.open_settings()
	await _frames(3)
	await _shot("%s_settings_before_switch" % _g.lang())
	var stack: Array = [sp]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Button and (n as Button).text == _g.t("settings.language"):
			(n as Button).pressed.emit()
			break
		stack.append_array(n.get_children())
	await _frames(3)
	await _shot("%s_settings_after_switch" % _g.lang())
	sp.close()
	pm.close()
	await _frames(4)


func _leaf_zoom(ex: Node, tag: String) -> void:
	# the leaves keep falling: crop the frame around the nearest leaves on screen and enlarge ×4
	await _frames(2)
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var fx: Node = ex.pano.fx
	var on: Array = []
	for l in fx.leaves:
		var s: Dictionary = ex.pano.screen_pos(l["yaw"], l["pitch"])
		if PanoMath.on_screen(s, ex.pano.size, -40.0):
			on.append([float(l["size"]), s["pos"]])
	on.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	var k := 0
	for o in on.slice(0, 3):
		var c: Vector2 = o[1]
		var r := Rect2i(Vector2i(c) - Vector2i(40, 40), Vector2i(80, 80)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		var part := img.get_region(r)
		part.resize(r.size.x * 4, r.size.y * 4, Image.INTERPOLATE_NEAREST)
		_n += 1
		k += 1
		if shots_dir != "":
			part.save_png("%s/%03d_%s_leaf%d_x4.png" % [shots_dir, _n, tag, k])


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	_g.settings["ambient_fx"] = true
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	# №2: start in RU at the path, switch to EN in the game, then back — the HUD, the marks, the bag, the notebook
	var ex: Node = await _start("normal", {"vp": "VP-PATH-1", "solved": ["PZ-GATE-01"], "items": ["IT-OWL", "IT-TICKET"]})
	ex.pano.look_at_angles(346.7, -8)
	await _shot("ru_path1_hud")
	await _switch_language(ex)
	await _shot("en_path1_hud_after_switch")
	ex.open_notebook()
	await _frames(6)
	await _shot("en_notebook_after_switch")
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)
	ex._open(load("res://scripts/ui/bag_panel.gd").new())
	await _frames(6)
	await _shot("en_bag_after_switch")
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)
	await _switch_language(ex)
	await _shot("ru_path1_hud_switched_back")
	# №14: the marks that were on objects — now on the ground
	for lang in ["ru", "en"]:
		_g.settings["lang"] = lang
		ex = await _start("normal", {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"]})
		ex.pano.look_at_angles(30, -8)
		await _shot(lang + "_alley1_to_house_mark")
	ex = await _start("normal", {"vp": "VP-PATH-1"})
	ex.pano.look_at_angles(179.6, -2)
	await _shot("en_path1_to_fork_mark")
	ex.pano.look_at_angles(346.7, -10)
	await _shot("en_path1_pier_mark")
	_g.settings["lang"] = "ru"
	ex = await _start("normal", {"vp": "VP-GATE-2", "solved": ["PZ-GATE-01"]})
	ex.pano.look_at_angles(180, -12)
	await _shot("ru_gate2_exit_mark")
	ex = await _start("normal", {"vp": "VP-LIV-1"})
	ex.pano.look_at_angles(70, -12)
	await _shot("ru_liv1_window_mark")
	# №3: the falling leaves — painted, each its own shade
	for vp in [["VP-PATH-1", 300.0], ["VP-PIER-1", 330.0], ["VP-GATE-1", 0.0], ["VP-ALLEY-1", 300.0]]:
		ex = await _start("normal", {"vp": vp[0]})
		ex.pano.look_at_angles(vp[1], 10)
		await create_timer(2.0).timeout
		await _shot("leaves_%s" % str(vp[0]).to_lower())
		await _leaf_zoom(ex, "leaves_%s" % str(vp[0]).to_lower())
	_g.delete_save()
	print("R8 SHOTS: %d" % _n)
	quit(0)
