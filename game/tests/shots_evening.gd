extends SceneTree
## The evening tone of zone 8 (PanoramaView.set_light, pano_evening.gdshader) on painted day rooms: each view as
## painted and with the tone, side by side material for the director. Screenshots only (test_world checks PanoLight):
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 --resolution 1600x720 \
##       -s res://tests/shots_evening.gd -- --shots=/abs/dir
## Output: <shots>/eve_<vp>_<yaw>_day.png and …_eve.png

const VIEWS := [["VP-LIV-1", 318.0, -6.0], ["VP-DIN-1", 0.0, 4.0], ["VP-STUDY-1", 351.0, -8.0], ["VP-HALL-1", 0.0, 2.0],
	["VP-LIB-1", 0.0, 0.0]]
## After GT-P26: the ajar door of П26 with the key plate in its keyhole (secdoor_open + secret_plate_in_door).
const PLATE_VIEWS := [["VP-STUDY-1", 298.0, -4.0], ["VP-STUDY-2", 255.5, -4.0], ["VP-SEC-1", 128.5, -5.0]]

var shots_dir := ""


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
	root.get_texture().get_image().save_png("%s/%s.png" % [shots_dir, name])
	print("SHOT ", name)


func _run() -> void:
	if shots_dir == "":
		push_error("shots_evening: --shots=/abs/dir is required")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var g: Node = root.get_node("Game")
	g.delete_save()
	g.settings["lang"] = "ru"
	g.settings["text_speed"] = "instant"
	g.settings["debug_overlay"] = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	for v in VIEWS:
		g.new_game_at("normal", {"vp": str(v[0]), "solved": ["PZ-GATE-01"]})
		main._explore(false)
		await _frames(6)
		var ex: Node = main._screen
		ex.hide_goal_plate()
		ex.pano.marks_hidden = true
		ex.pano.look_at_angles(float(v[1]), float(v[2]))
		var base := "eve_%s_%d" % [str(v[0]), int(v[1])]
		ex.pano.set_light("")
		await _shot(base + "_day")
		ex.pano.set_light("evening")
		await _shot(base + "_eve")
	for v in PLATE_VIEWS:
		g.new_game_at("normal", {"vp": str(v[0]), "solved": ["PZ-GATE-01"]})
		g.state.set_flag("ev.EV-ZONE8-ENTER")      # as in the game: the zone-2 keyhole badge of the door is gone
		g.state.set_flag("gate.GT-P26")
		main._explore(false)
		await _frames(6)
		var ex2: Node = main._screen
		ex2.hide_goal_plate()
		ex2.pano.look_at_angles(float(v[1]), float(v[2]))
		ex2.pano.set_light("")
		await _shot("plate_%s" % str(v[0]))
	g.delete_save()
	quit(0)
