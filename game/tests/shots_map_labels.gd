extends SceneTree
## The map sheets of the house, the garden and the grounds with every place visited (QA zone 8 r1 В-5, r2 В-r2-1:
## labels readable, apart; on the grounds sheet the house is one place, the garden has its own sheet).
## Screenshots only, the layout is checked by test_world.test_map_labels_do_not_overlap:
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 --resolution 1600x720 \
##       -s res://tests/shots_map_labels.gd -- --shots=/abs/dir [--lang=en]
## Output: <shots>/map_<page>_<here>_<lang>.png

var shots_dir := ""
var lang := "ru"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		if a.begins_with("--lang="):
			lang = a.substr(7)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	if shots_dir == "":
		push_error("shots_map_labels: --shots=/abs/dir is required")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var g: Node = root.get_node("Game")
	g.delete_save()
	g.settings["lang"] = lang
	g.settings["text_speed"] = "instant"
	g.settings["debug_overlay"] = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var all: Array = g.data.ids("viewpoints")
	for here in ["VP-HALL-1", "VP-LIV-1", "VP-MUS-1", "VP-SEC-1", "VP-CONS-1", "VP-GAL-1", "VP-GARD-1", "VP-ALLEY-1", "VP-PIER-1"]:
		g.new_game_at("normal", {"vp": here, "solved": ["PZ-GATE-01"]})
		for id in all:
			g.state.set_flag("vp." + id)
		main._explore(false)
		await _frames(6)
		var ex: Node = main._screen
		ex.hide_goal_plate()
		ex.open_map()
		await _frames(8)
		await RenderingServer.frame_post_draw
		var page := str(g.data.map_page_of(here).get("page", "grounds"))
		root.get_texture().get_image().save_png("%s/map_%s_%s_%s.png" % [shots_dir, page, here, lang])
		print("SHOT map %s %s" % [page, here])
	g.delete_save()
	quit(0)
