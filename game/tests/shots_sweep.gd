extends SceneTree
## QA sweep of the zone-1 panoramas (QA zone1-sweep-r1): every viewpoint all round, so seams, sky panels, broken
## slopes and other art faults cannot hide between a few hand-picked angles.
## For each viewpoint: yaw 0…330° every 30° at pitch −60, −30, 0, +30, +60, plus straight down (−90) and straight
## up (+90). The game's normal field of view (vfov 75°), the game's HUD and marks as the player sees them.
## Screen 2000×923 by default (the owner's phone, as the owner's screenshots are scaled), --size=WxH to change.
## Note: the player can tilt only to ±40° (PanoramaView.PITCH_LIMIT, +8° rubber band while dragging). Frames past
## that are taken on purpose (the clamp is held off for the shot) to see what is painted there; the report has to say
## whether a fault is inside the reachable band (|pitch| ≤ 40 + vfov/2 = 77.5° at the frame centre line).
## Screenshots only, no checks:
##   xvfb-run -a -s "-screen 0 2400x1200x24" flock /tmp/owlight-godot.lock godot --path game \
##       --rendering-driver opengl3 --resolution 2000x923 -s res://tests/shots_sweep.gd -- --shots=/abs/dir
## Options: --vps=VP-GATE-1,VP-PIER-1 (default: all six), --size=2000x923, --clean (no HUD buttons / marks: art only).
## Output: <shots>/<tag>/<tag>_p<pitch>_y<yaw>.png, e.g. gate1/gate1_p-30_y090.png; <shots>/sweep_index.txt.

const VPS := ["VP-GATE-1", "VP-GATE-2", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"]
const PITCHES := [-60, -30, 0, 30, 60]
const YAW_STEP := 30
const VFOV := 75.0

var shots_dir := ""
var vps: Array = VPS.duplicate()
var screen := Vector2i(2000, 923)
var clean := false
var main: Control
var _g: Node
var _n := 0
var _index: PackedStringArray = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--vps="):
			vps = Array(a.substr(6).split(",", false))
		elif a.begins_with("--size="):
			var p := a.substr(7).split("x")
			screen = Vector2i(int(p[0]), int(p[1]))
		elif a == "--clean":
			clean = true
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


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


## Points the camera; past the game's ±40° the soft stop is held off (the view thinks a finger is down and dragging,
## so no inertia, no snap back and no long press).
func _aim(pano: Control, y: float, p: float) -> void:
	pano.look_at_angles(y, 0.0)
	pano.vfov = VFOV
	var past: bool = absf(p) > pano.PITCH_LIMIT
	pano._touch_down = past
	pano._moved = past
	pano._long_fired = past
	pano.pitch = p
	pano.reset_marks()


func _shot(dir: String, name: String, pano: Control, y: float, p: float) -> void:
	await _frames(4)
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path := "%s/%s.png" % [dir, name]
	img.save_png(path)
	_n += 1
	var reach := "reachable" if absf(p) <= 40.0 else "past_limit"
	_index.append("%s\t%s\tyaw=%d\tpitch=%d\t%dx%d\t%s\tpano_pitch=%.1f" % [name, path, int(y), int(p), img.get_width(),
		img.get_height(), reach, pano.pitch])
	if img.get_size() != screen:
		push_warning("sweep: frame %s is %s, not %s" % [name, img.get_size(), screen])


func _run() -> void:
	if shots_dir == "":
		push_error("sweep: --shots=/abs/dir is required")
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
	_index.append("# shots_sweep: screen %dx%d, vfov %.0f, yaw step %d, pitches %s + ±90, clean=%s" % [screen.x, screen.y,
		VFOV, YAW_STEP, str(PITCHES), str(clean)])
	for vp in vps:
		var tag: String = str(vp).to_lower().replace("vp-", "").replace("-", "")
		var dir := "%s/%s" % [shots_dir, tag]
		DirAccess.make_dir_recursive_absolute(dir)
		var ex: Node = await _start("normal", {"vp": vp})
		var pano: Control = ex.pano
		if clean:
			pano.marks_hidden = true
			for c in ex.get_children():
				if c != pano and c is CanvasItem and c != ex._overlays:
					c.visible = false
		_index.append("# %s panorama size %s" % [vp, str(pano.size)])
		for p in PITCHES:
			for y in range(0, 360, YAW_STEP):
				_aim(pano, float(y), float(p))
				await _shot(dir, "%s_p%+03d_y%03d" % [tag, p, y], pano, float(y), float(p))
		for p in [-90, 90]:
			_aim(pano, 0.0, float(p))
			await _shot(dir, "%s_p%+03d_y000" % [tag, p], pano, 0.0, float(p))
		_aim(pano, 0.0, 0.0)
		pano._touch_down = false
	var f := FileAccess.open(shots_dir + "/sweep_index.txt", FileAccess.WRITE)
	f.store_string("\n".join(_index) + "\n")
	f.close()
	_g.delete_save()
	print("SWEEP: %d shots in %s" % [_n, shots_dir])
	quit(0)
