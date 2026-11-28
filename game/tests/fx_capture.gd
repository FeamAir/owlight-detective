extends SceneTree
## «Живая картинка»: frame series of the ambient effects and a rough frame-time measurement.
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/fx_capture.gd -- --out=/abs/dir
## For every outdoor viewpoint and a few directions: N frames 0.12 s apart (effects on) + one frame with effects off;
## then the average frame time over 3 s with effects on and off (vsync off, no frame cap). On a desktop with Mesa
## llvmpipe (software GL) the absolute numbers mean little — the ratio on/off is what to look at.

var out := ""
var frames := 10


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--frames="):
			frames = int(a.substr(9))
	_run.call_deferred()


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)


func _measure(ex: Node, seconds: float) -> float:
	var n := 0
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < int(seconds * 1e6):
		await process_frame
		n += 1
	return (Time.get_ticks_usec() - t0) / 1000.0 / maxf(n, 1)


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var g: Node = root.get_node("Game")
	g.settings["lang"] = "ru"
	g.settings["text_speed"] = "instant"
	g.settings["debug_overlay"] = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var views := {"VP-GATE-1": [0, 100, 280], "VP-ALLEY-1": [0, 150], "VP-PATH-1": [0, 330, 60], "VP-PIER-1": [0, 30, 330], "VP-GATE-2": [0, 90]}
	var report: Array = []
	for vp in views:
		g.new_game_at("normal", {"vp": vp, "solved": ["PZ-GATE-01"]})
		g.state.tutorial["done"] = true
		main._explore(false)
		for i in 10:
			await process_frame
		var ex: Node = main._screen
		ex._place.modulate.a = 0.0
		ex.pano.idle_fps = 0
		ex._sub_panel.visible = false
		for yaw in views[vp]:
			ex.pano.look_at_angles(yaw, -4.0)
			g.settings["ambient_fx"] = true
			ex.apply_fx(vp)
			ex.pano.fx._bird_t = 0.4          # make a bird cross early for the pictures
			for i in 12:
				await process_frame
			for f in frames:
				var t := create_timer(0.12)
				await t.timeout
				ex._place.modulate.a = 0.0
				await _shot("%s/%s_y%03d_f%02d.png" % [out, vp, yaw, f])
			g.settings["ambient_fx"] = false
			ex.apply_fx(vp)
			for i in 3:
				await process_frame
			await _shot("%s/%s_y%03d_off.png" % [out, vp, yaw])
		# frame time: effects on vs off
		ex.pano.look_at_angles(views[vp][0], -4.0)
		g.settings["ambient_fx"] = true
		ex.apply_fx(vp)
		var on := await _measure(ex, 3.0)
		g.settings["ambient_fx"] = false
		ex.apply_fx(vp)
		var off := await _measure(ex, 3.0)
		var line := "%s: frame %.2f ms with effects (%.0f fps), %.2f ms without (%.0f fps)" % [vp, on, 1000.0 / on, off, 1000.0 / off]
		print(line)
		report.append(line)
	var f2 := FileAccess.open(out + "/fps.txt", FileAccess.WRITE)
	f2.store_string("\n".join(report) + "\n")
	f2.close()
	g.settings["ambient_fx"] = true
	quit(0)
