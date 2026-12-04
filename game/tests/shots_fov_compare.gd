extends SceneTree
## Comparison frames of the projection variants (PanoMath.PROJECTIONS; owner 04.12.2026: on a 2340×1080 phone the
## objects at the left/right edge are stretched). For every variant: VP-ALLEY-1 facing the fountain and turned right
## by 20/35/50/80° (the tower passes to the left edge), one frame of VP-GATE-2 and of VP-PIER-1, and one frame with
## the debug overlay (zone outlines over the picture — taps line up with what is drawn). Screenshots only, no checks:
##   xvfb-run -a -s "-screen 0 2400x1200x24" flock /tmp/owlight-godot.lock godot --path game \
##       --rendering-driver opengl3 --resolution 2340x1080 -s res://tests/shots_fov_compare.gd -- --shots=/abs/dir
## Options: --size=WxH (default 2340x1080), --short (one frame per variant: VP-ALLEY-1 turned 80°, for the 16:9 sheet).
## Output: <shots>/<WxH>/<variant>_<frame>.png.

const ALLEY_YAWS := [0, 20, 35, 50, 80]

var shots_dir := ""
var screen := Vector2i(2340, 1080)
var short := false
var main: Control
var _g: Node
var _n := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--size="):
			var p := a.substr(7).split("x")
			screen = Vector2i(int(p[0]), int(p[1]))
		elif a == "--short":
			short = true
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _start(vp: String) -> Node:
	_g.new_game_at("normal", {"vp": vp})
	main._explore(false)
	await _frames(6)
	var ex: Node = main._screen
	ex.hide_goal_plate()
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	await _frames(2)
	return ex


func _shot(dir: String, name: String, pano: Control, y: float, p: float, debug: bool = false) -> void:
	pano.look_at_angles(y, p)
	pano.reset_marks()
	pano.show_debug = debug
	await _frames(4)
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [dir, name])
	_n += 1
	if img.get_size() != screen:
		push_warning("fov-compare: frame %s is %s, not %s" % [name, img.get_size(), screen])
	pano.show_debug = false


func _run() -> void:
	if shots_dir == "":
		push_error("fov-compare: --shots=/abs/dir is required")
		quit(1)
		return
	DisplayServer.window_set_size(screen)
	root.size = screen
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var dir := "%s/%dx%d" % [shots_dir, screen.x, screen.y]
	DirAccess.make_dir_recursive_absolute(dir)
	var keep := PanoMath.projection
	for v in PanoMath.PROJECTIONS:
		PanoMath.projection = v
		var ex: Node = await _start("VP-ALLEY-1")
		var pano: Control = ex.pano
		var pv: Vector2 = pano.projection()
		print("FOV %s: vfov %.1f hfov %.1f d %.2f" % [v, pv.x, PanoMath.hfov(pano.size, pv.x, pv.y), pv.y])
		if short:
			await _shot(dir, "%s_alley_y080" % v, pano, 80.0, 0.0)
			continue
		for y in ALLEY_YAWS:
			await _shot(dir, "%s_alley_y%03d" % [v, y], pano, float(y), 0.0)
		await _shot(dir, "%s_alley_y035_debug" % v, pano, 35.0, 0.0, true)
		ex = await _start("VP-GATE-2")
		await _shot(dir, "%s_gate2" % v, ex.pano, 60.0, 5.0)
		ex = await _start("VP-PIER-1")
		await _shot(dir, "%s_pier1" % v, ex.pano, 0.0, 0.0)
	PanoMath.projection = keep
	_g.delete_save()
	print("FOV-COMPARE: %d shots in %s" % [_n, dir])
	quit(0)
