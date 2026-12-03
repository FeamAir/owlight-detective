extends SceneTree
## Zone 1 art self-check (decision 41, owner notes art v1 п. 1–2, 7): every zone-1 viewpoint all round (8 directions
## level, up, down), every zone-1 close-up and puzzle screen, the key box open with the key on its hook.
## Screenshots only (no checks beyond "it opened"):
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_zone1_panos.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var _n := 0
var _fail: Array = []

const VPS := ["VP-GATE-1", "VP-GATE-2", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"]
const CLOSEUPS := {"VP-GATE-1": ["HS-GATE-PILLARS"], "VP-GATE-2": ["HS-GATE-WEATHERREC", "HS-GATE-RECORDER"],
	"VP-ALLEY-1": ["HS-ALLEY-FOUNTAIN", "HS-ALLEY-BARREL"]}
const PUZZLES := {"VP-GATE-1": ["PZ-GATE-01"], "VP-GATE-2": ["PZ-GATE-02", "PZ-GATE-03"], "VP-ALLEY-2": ["PZ-ALLEY-01"],
	"VP-PIER-1": ["PZ-PIER-01"]}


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


func _clear(ex: Node) -> void:
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	for vp in VPS:
		var tag: String = str(vp).to_lower().replace("vp-", "").replace("-", "")
		var ex: Node = await _start("normal", {"vp": vp})
		for y in [0, 45, 90, 135, 180, 225, 270, 315]:
			ex.pano.look_at_angles(float(y), 0.0)
			ex.pano.reset_marks()
			await _frames(3)
			await _shot("%s_yaw%03d" % [tag, y])
		for yp in [[0, 45], [120, 45], [240, 45], [0, -45], [180, -45]]:
			ex.pano.look_at_angles(float(yp[0]), float(yp[1]))
			await _frames(3)
			await _shot("%s_yaw%03d_pitch%+d" % [tag, yp[0], yp[1]])
		for hs in CLOSEUPS.get(vp, []):
			ex._on_tapped({"type": "hotspot", "id": hs})
			await _frames(6)
			await _shot("%s_cu_%s" % [tag, str(hs).to_lower()])
			await _clear(ex)
		for pz in PUZZLES.get(vp, []):
			ex.open_puzzle(pz)
			await _frames(8)
			await _shot("%s_%s" % [tag, str(pz).to_lower()])
			await _clear(ex)
	# the key box open, the key still on its hook (item layer on the painted close-up)
	var ex2: Node = await _start("normal", {"vp": "VP-GATE-2", "solved": ["PZ-GATE-01"]})   # key not taken yet: the open-box asset forced
	var cu: Control = load("res://scripts/ui/closeup_screen.gd").new().setup("cu_gate_keybox_open", "", "HS-GATE-KEYBOX")
	ex2._open(cu)
	await _frames(8)
	await _shot("gate2_cu_keybox_open")
	await _clear(ex2)
	ex2.pano.look_at_angles(341.0, 0.0)          # art r8: the box painted at −32…−9°, the key layer ≈ 340.6° / +4°
	ex2.pano.vfov = 30.0
	await _frames(3)
	await _shot("gate2_keybox_zoom_key_layer")
	ex2.pano.vfov = 75.0
	# the pier coat in the world, close
	var ex3: Node = await _start("normal", {"vp": "VP-PIER-1"})
	ex3.pano.look_at_angles(3.5, -18.5)          # the coat layer (item_layers.yaml MARK-PIER-COAT: 3.5° / −18.5°)
	ex3.pano.vfov = 25.0
	await _frames(3)
	await _shot("pier1_coat_zoom")
	ex3.pano.vfov = 75.0
	_g.delete_save()
	print("SHOTS: %d shots" % _n)
	quit(0)
