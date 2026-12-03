extends SceneTree
## Ходики в сторожке (VP-GATE-2, сложный, HS-GATE-WALLCLOCK 95°/+15°): кадр и увеличенный кроп циферблата.
## Стрелки — время из активных values (PZ-GATE-03.decoys.wall_clock). Screenshots only.
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_wallclock.gd -- --shots=/abs/dir [--art=/abs/dir]
## --art: a folder with trial gate_wallclock_body.png / gate_wallclock_pendulum.png (not imported) to look at the
## painted path before the art is in assets/layers.

var shots_dir := ""
var art_dir := ""
var main: Control
var _g: Node


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--art="):
			art_dir = a.substr(6)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	_g.new_game_at("hard", {"vp": "VP-GATE-2", "solved": ["PZ-GATE-01"]})
	main._explore(false)
	await _frames(6)
	var ex: Node = main._screen
	ex.hide_goal_plate()
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.pano.look_at_angles(95, 15)
	if art_dir != "":
		for dc in ex.pano.decals:
			if dc.get("kind") == "wallclock":
				for k in [["body_tex", "body_image"], ["pendulum_tex", "pendulum_image"]]:
					var img0 := Image.load_from_file("%s/%s.png" % [art_dir, str(dc["art"][k[1]])])
					dc[k[0]] = ImageTexture.create_from_image(img0) if img0 != null else null
	await create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/gate2_hard_wallclock_95_15%s.png" % [shots_dir, "_art" if art_dir != "" else ""])
	for dc in ex.pano.decals:
		if dc.get("kind") == "wallclock":
			print("WALLCLOCK time=", dc.get("time"), " body=", dc.get("body_tex") != null, " pendulum=", dc.get("pendulum_tex") != null)
			var s: Dictionary = ex.pano.screen_pos(dc["yaw"], dc["pitch"])
			var c: Vector2 = s["pos"]
			var half := 160
			var r := Rect2i(Vector2i(c) - Vector2i(half, half), Vector2i(half * 2, half * 2)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
			var crop := img.get_region(r)
			crop.resize(crop.get_width() * 3, crop.get_height() * 3, Image.INTERPOLATE_NEAREST)
			crop.save_png("%s/gate2_hard_wallclock_zoom%s.png" % [shots_dir, "_art" if art_dir != "" else ""])
	quit(0)
