extends SceneTree
## Zone 8 by values over the painting (QA zone 8 paint r1 С-3…С-6; scripts/ui/value_layers_zone8.gd, closeup_layers.gd)
## in one run, every level, both value sets: the close-ups with their layers (cu_sec_safe, cu_mus_pianola,
## cu_mus_boxes), the puzzle screens over their painted close-ups (SEC-02, MUS-01, MUS-03, STUDY-05, SEC-01, SEC-03),
## the documents over theirs (the calendar, the schedule, the plate) and the panoramas at the safe, the pianola and the
## glass case. Prints SHOTS ZONE 8 VALUES: OK; a missing picture or a backdrop without its layers is a problem.
##   flock /tmp/owlight-godot.lock xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 \
##       -s res://tests/shots_zone8_values.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var bad := 0
# loaded, not named: a SceneTree script compiles before the autoloads, and these use Game
var VL8: GDScript
var CL: GDScript
var DV: GDScript


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	await _frames(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/z8v_%s.png" % [shots_dir, name])


func _problem(msg: String) -> void:
	printerr("shots_zone8_values: ", msg)
	bad += 1


func _run() -> void:
	_g = root.get_node("Game")
	VL8 = load("res://scripts/ui/value_layers_zone8.gd")
	CL = load("res://scripts/ui/closeup_layers.gd")
	DV = load("res://scripts/ui/document_view.gd")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var start: Dictionary = (_g.data.raw["slice8"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	for prof in ["test", "release"]:
		_g.data.values_profile = prof
		for lv in ["easy", "normal", "hard"]:
			var sp := start.duplicate(true)
			sp["vp"] = "VP-SEC-1"
			_g.new_game_at(lv, sp)
			await _closeups(prof, lv)
			await _panos(prof, lv)
			if prof == "test":
				await _screens(lv)
	_g.data.values_profile = "test"
	print("SHOTS ZONE 8 VALUES: %s" % ("OK" if bad == 0 else "%d problems" % bad))
	quit(0 if bad == 0 else 1)


## The three close-ups with their value layer, full brightness (as CloseupScreen shows them).
func _closeups(prof: String, lv: String) -> void:
	for asset in VL8.ASSETS:
		if _g.data.texture("cu", asset) == null:
			_problem("no picture " + asset)
			continue
		var holder := Control.new()                     # the picture's own frame (as shots_zone9_values)
		holder.size = Vector2(1600, 720)
		root.add_child(holder)
		var box: Control = CL.backdrop(asset, 1.0)
		holder.add_child(box)
		await _shot("%s_%s_%s" % [asset, prof, lv])
		var lay: Node = box.get_child(1)
		if not lay.has_values():
			_problem(asset + ": no value layer")
		holder.queue_free()
		await _frames(1)


## The panoramas at the places of the layer.
func _panos(prof: String, lv: String) -> void:
	for view in [["VP-SEC-1", "HS-SEC-SAFE", "safe"], ["VP-MUS-1", "HS-MUS-PIANOLA", "pianola"], ["VP-MUS-1", "HS-MUS-BOXES", "case"]]:
		_g.state.vp = view[0]
		main._explore(false)
		await _frames(6)
		var ex: Node = main._screen
		ex.hide_goal_plate()
		ex._sub_queue.clear()
		ex._sub_time = 0.001
		var h: Dictionary = _g.data.hotspot(view[1]).get("pos", {})
		ex.pano.look_at_angles(float(h["yaw"]), float(h["pitch"]))
		var n: int = ex.pano.decals.filter(func(d: Dictionary) -> bool: return d.get("kind") == "value8").size()
		if n == 0:
			_problem("%s %s: no value decals" % [view[0], lv])
		await create_timer(0.4).timeout
		await _shot("pano_%s_%s_%s" % [view[2], prof, lv])


## The puzzle screens and the documents over their painted close-ups (dimmed, with the layers).
func _screens(lv: String) -> void:
	_g.state.vp = "VP-SEC-1"
	main._explore(false)
	await _frames(6)
	var ex: Node = main._screen
	for pz in ["PZ-SEC-02", "PZ-SEC-01", "PZ-STUDY-05", "PZ-MUS-01", "PZ-MUS-03", "PZ-SEC-03"]:
		ex.open_puzzle(pz)
		await _frames(6)
		var scr: Node = ex._overlays.get_children().back() if ex._overlays.get_child_count() > 0 else null
		if scr == null:
			_problem(pz + ": no screen")
			continue
		if scr.has_method("backdrop_layers") and scr.backdrop_layers() == null:
			_problem("%s: the painted close-up has no layers on the screen" % pz)
		await _shot("screen_%s_%s" % [pz, lv])
		scr.queue_free()
		await _frames(2)
	for d in ["DOC-SEC-CALENDAR", "DOC-SEC-SCHEDULE", "DOC-MUS-PLATE"]:
		var dv: Node = DV.new().setup(d)
		root.add_child(dv)
		await _frames(4)
		if dv.get_node_or_null("Backdrop") == null:
			_problem(d + ": no backdrop")
		await _shot("doc_%s_%s" % [d, lv])
		dv.queue_free()
		await _frames(2)
