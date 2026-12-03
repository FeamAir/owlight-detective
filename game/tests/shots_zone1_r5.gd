extends SceneTree
## Round 5 quick look (programmer B): the zone-1 puzzle screens and the windows fixed after QA r4, three levels.
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_zone1_r5.gd -- --shots=/abs/dir [--only=PZ-ALLEY-01,PZ-GATE-03] [--lang=en] [--extra]
## --extra: also the bowls, the notebook «Люди», the map, the fountain close-up, PIER-01 looking at the coat.

var shots_dir := ""
var only := ""
var lang := "ru"
var extra := false
var main: Control
var _g: Node
var _n := 0

const PUZZLES := {"PZ-GATE-01": "VP-GATE-1", "PZ-PIER-01": "VP-PIER-1", "PZ-ALLEY-01": "VP-ALLEY-2",
	"PZ-GATE-02": "VP-GATE-2", "PZ-GATE-03": "VP-GATE-2"}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--only="):
			only = a.substr(7)
		elif a.begins_with("--lang="):
			lang = a.substr(7)
		elif a == "--extra":
			extra = true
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
	await _frames(2)
	return ex


func _clear(ex: Node) -> void:
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)


func _top(ex: Node) -> Node:
	return ex._overlays.get_child(ex._overlays.get_child_count() - 1) if ex._overlays.get_child_count() > 0 else null


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = lang
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	for lvl in ["easy", "normal", "hard"]:
		for pz in PUZZLES:
			if only != "" and not (pz in only.split(",")):
				continue
			var solved: Array = ["PZ-GATE-01"]
			if pz != "PZ-GATE-01" and pz != "PZ-PIER-01":
				solved.append("PZ-PIER-01")
			var items: Array = ["IT-TICKET"] if pz == "PZ-GATE-03" else []
			var ex: Node = await _start(lvl, {"vp": PUZZLES[pz], "solved": solved if pz != "PZ-GATE-01" else [], "items": items})
			ex.open_puzzle(pz)
			await _frames(8)
			await _shot("%s_%s_%s" % [lang, str(pz).to_lower(), lvl])
			if pz == "PZ-PIER-01" and extra:
				var ded: Node = _top(ex)
				ded.tap_at(Vector2(0.58, 0.55))
				await _frames(6)
				await _shot("%s_pier01_look_coat_%s" % [lang, lvl])
			await _clear(ex)
	if extra:
		for lvl in ["easy", "hard"]:
			var ex: Node = await _start(lvl, {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"]})
			ex._on_tapped({"type": "hotspot", "id": "HS-ALLEY-FOUNTAIN"})
			await _frames(6)
			await _shot("%s_cu_fountain_%s" % [lang, lvl])
			var cu: Node = _top(ex)
			for s in cu.bowls():
				cu._bowl_zoom = s
				cu._layer.queue_redraw()
				await _shot("%s_bowl_%s_%s" % [lang, s, lvl])
			await _clear(ex)
		var ex2: Node = await _start("normal", {"vp": "VP-GATE-2", "solved": ["PZ-GATE-01", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"],
			"items": ["IT-OWL", "IT-TICKET"]})
		ex2._on_tapped({"type": "hotspot", "id": "HS-GATE-RECORDER"})
		await _frames(6)
		await _shot("%s_cu_gate_recorder" % lang)
		await _clear(ex2)
		ex2._open(load("res://scripts/ui/item_inspect.gd").new().setup("IT-OWL"))
		await _frames(6)
		await _shot("%s_item_owl" % lang)
		await _clear(ex2)
		ex2.open_notebook()
		await _frames(6)
		var nb: Node = _top(ex2)
		nb._select("people")
		await _frames(6)
		await _shot("%s_notebook_people" % lang)
		await _clear(ex2)
		ex2.open_map()
		await _frames(6)
		await _shot("%s_map" % lang)
		await _clear(ex2)
	_g.delete_save()
	print("R5 SHOTS: %d" % _n)
	quit()
