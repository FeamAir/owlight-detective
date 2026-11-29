extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var g: Node = root.get_node("Game")
	g.settings["debug_overlay"] = true
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	for lvl in ["easy", "normal", "hard"]:
		g.new_game_at(lvl, {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01","PZ-GATE-03","PZ-PIER-01","PZ-ALLEY-01","PZ-GATE-02"]})
		main._explore(false)
		for i in 5: await process_frame
		var ex = main._screen
		ex._set_targets("VP-ALLEY-1")
		print(lvl, " size ", ex.pano.size, " hs ", ex.pano.hotspots.map(func(h): return h["id"]))
		for pv in [0.0, 1.2, 8.0]:
			ex.pano.look_at_angles(0, pv)
			for i in 3: await process_frame
			var sp = ex.pano.screen_pos(0, 1.2)
			print(" view pitch ", pv, " door screen ", sp["pos"], " pick ", ex.pano.pick(sp["pos"]))
		ex.pano.look_at_angles(0, 3)
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/claude-0/shots6/diag_%s.png" % lvl)
	quit()
