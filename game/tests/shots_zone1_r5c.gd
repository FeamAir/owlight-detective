extends SceneTree
## Round 5c: the pier coat layer moved (yaw 0°, pitch −21°, 20° × 7°). VP-PIER-1 all round, the coat close, the coat
## from VP-PATH-1; check: every point of the coat's rect picks HS-PIER-SCENE (the screen centre aimed at it).
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_zone1_r5c.gd -- --shots=/abs/dir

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


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var fails := 0
	var ex: Node = await _start("normal", {"vp": "VP-PIER-1"})
	for y in [0, 45, 90, 135, 180, 225, 270, 315]:
		ex.pano.look_at_angles(float(y), 0.0)
		ex.pano.reset_marks()
		await _frames(3)
		await _shot("pier1_yaw%03d" % y)
	for yp in [[0, -21], [0, -45], [330, -20], [30, -20], [45, -21], [315, -21], [45, -40], [315, -40]]:
		ex.pano.look_at_angles(float(yp[0]), float(yp[1]))
		await _frames(3)
		await _shot("pier1_yaw%03d_pitch%+d" % [yp[0], yp[1]])
	ex.pano.look_at_angles(0.0, -21.0)
	ex.pano.vfov = 30.0
	await _frames(3)
	await _shot("pier1_coat_zoom")
	ex.pano.vfov = 75.0
	# the tap zone: the screen centre aimed at points of the coat's rect
	var cs: Vector2 = ex.pano.size * 0.5
	for yy in [-9.5, -5.0, 0.0, 5.0, 9.5]:
		for pp in [-24.3, -21.0, -17.7]:
			ex.pano.look_at_angles(fposmod(yy, 360.0), pp)
			await _frames(2)
			var hit: Dictionary = ex.pano.pick(cs)
			if str(hit.get("id", "")) != "HS-PIER-SCENE":
				fails += 1
				print("R5C FAIL: coat point yaw %.1f pitch %.1f picks %s" % [yy, pp, str(hit)])
	# the coat from the path above
	var ex2: Node = await _start("normal", {"vp": "VP-PATH-1"})
	ex2.pano.look_at_angles(348.6, -18.4)
	await _frames(3)
	await _shot("path1_toward_coat")
	ex2.pano.vfov = 25.0
	await _frames(3)
	await _shot("path1_coat_zoom")
	ex2.pano.vfov = 75.0
	_g.delete_save()
	print("R5C SHOTS: %d, coat tap fails: %d" % [_n, fails])
	quit(1 if fails > 0 else 0)
