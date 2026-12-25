extends SceneTree
## Zone 8 in the evening (QA zone 8–9 paint r2): the start z8_enter before and after its entry (EV-ZONE8-ENTER — the
## supper of day 2, as main.gd now plays it for the test start, as the game plays it after Martha's bell of zone 7):
## the secretary's office, the salon, and for comparison the gallery and Tarn's study (painted day, toned by the
## engine). For the own-hour panoramas (pan_sec_1_eve, pan_mus_1_eve) also a frame with the engine's tone forced on
## top, for the director to compare. Prints the light of each view.
##   flock /tmp/owlight-godot.lock xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 \
##       -s res://tests/shots_zone8_enter.gd -- --shots=/abs/dir

const VIEWS := [["VP-SEC-1", 0.0, -6.0], ["VP-SEC-1", 160.0, -6.0], ["VP-MUS-1", 80.0, -10.0], ["VP-MUS-1", 275.0, -6.0],
	["VP-GAL-1", 0.0, 0.0], ["VP-STUDY-1", 351.0, -8.0]]

var shots_dir := ""
var bad := 0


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
	root.get_texture().get_image().save_png("%s/z8e_%s.png" % [shots_dir, name])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var g: Node = root.get_node("Game")
	g.delete_save()
	g.settings["lang"] = "ru"
	g.settings["text_speed"] = "instant"
	g.settings["debug_overlay"] = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var PL: GDScript = load("res://scripts/core/pano_light.gd")
	var Z8: GDScript = load("res://scripts/core/zone8_logic.gd")
	var sp: Dictionary = (g.data.raw["slice8"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	g.new_game_at("normal", sp)
	if not Z8.pending_entry(g.state):
		printerr("shots_zone8_enter: z8_enter is not right before the entry of zone 8")
		bad += 1
	await _views(main, PL, "before")
	Z8.enter(g.state)                     # what enter_zone8 does to the state (its scene is the supper's frame)
	Z8.entry_seen(g.state)
	if PL.zone_light(g.state) != "evening":
		printerr("shots_zone8_enter: after the entry the zone's light is ", PL.zone_light(g.state))
		bad += 1
	await _views(main, PL, "after")
	print("SHOTS ZONE 8 ENTER: %s" % ("OK" if bad == 0 else "%d problems" % bad))
	quit(0 if bad == 0 else 1)


func _views(main: Control, PL: GDScript, tag: String) -> void:
	var g: Node = root.get_node("Game")
	for v in VIEWS:
		g.state.vp = str(v[0])
		main._explore(false)
		await _frames(6)
		var ex: Node = main._screen
		ex.hide_goal_plate()
		ex._sub_queue.clear()
		ex._sub_time = 0.001
		ex.pano.marks_hidden = true
		ex.pano.look_at_angles(float(v[1]), float(v[2]))
		var pan := str(g.data.viewpoint(str(v[0])).get("panorama", ""))
		print("LIGHT %s %s %s: zone %s, tone «%s»" % [tag, v[0], pan, PL.zone_light(g.state), PL.of(g.state, pan)])
		var base := "%s_%s_%d" % [tag, str(v[0]), int(v[1])]
		await create_timer(0.3).timeout
		await _shot(base)
		if tag == "after" and PL.of(g.state, pan) == "":
			ex.pano.set_light("evening")
			await _shot(base + "_tone_forced")
			ex.pano.set_light("")
