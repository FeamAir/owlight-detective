extends SceneTree
## Item cards as the player sees them (owner 10.12): every card of world/item_cards.yaml opened over its viewpoint, its
## line on screen. Screenshots only, no checks (smoke_ui._check_item_cards checks the tap):
##   xvfb-run -a -s "-screen 0 2400x1200x24" flock /tmp/owlight-godot.lock godot --path game \
##       --rendering-driver opengl3 --resolution 2340x1080 -s res://tests/shots_item_cards.gd -- --shots=/abs/dir
## Output: <shots>/card_<HS>.png (and the live card's picture alone: <shots>/live_<HS>.png, for the sheet).

var shots_dir := ""
var main: Control
var _g: Node


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	if shots_dir == "":
		push_error("shots_item_cards: --shots=/abs/dir is required")
		quit(1)
		return
	var screen := Vector2i(2340, 1080)
	DisplayServer.window_set_size(screen)
	root.size = screen
	DirAccess.make_dir_recursive_absolute(shots_dir)
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var ids: Array = _g.data.ids("hotspots")
	ids.sort()
	for hid in ids:
		var card: Dictionary = _g.data.item_card(hid)
		if card.is_empty():
			continue
		var hs: Dictionary = _g.data.hotspot(hid)
		var lvl := "hard" if str(hs.get("only_if", "")) == "difficulty.hard" else "normal"
		_g.new_game_at(lvl, {"vp": str(hs["vp"]), "solved": ["PZ-GATE-01"]})
		main._explore(false)
		await _frames(6)
		var ex: Node = main._screen
		ex.hide_goal_plate()
		ex._sub_queue.clear()
		ex._sub_time = 0.001
		ex.pano.look_at_angles(float(hs["pos"]["yaw"]), float(hs["pos"]["pitch"]))
		await _frames(3)
		ex._on_tapped({"type": "hotspot", "id": hid})
		await _frames(20)
		await RenderingServer.frame_post_draw
		var img: Image = root.get_texture().get_image()
		img.save_png("%s/card_%s.png" % [shots_dir, hid])
		var c: Node = null
		for o in ex._overlays.get_children():
			if o.get_script() != null and o.get_script().get_global_name() == "ItemCard":
				c = o
		if c != null and c.is_live():
			var r: Rect2 = root.get_final_transform() * c.frame_rect().grow(-float(c.FRAME))   # UI units → window pixels
			img.get_region(Rect2i(r.position, r.size)).save_png("%s/live_%s.png" % [shots_dir, hid])
		print("SHOT card %s (%s, live %s)" % [hid, lvl, c != null and c.is_live()])
		if c != null:
			c.close()
		await _frames(3)
	_g.delete_save()
	quit(0)
