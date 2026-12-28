extends SceneTree
## Shots of «Дело закрыто» (EndScreen13) on RU and EN at 1600 × 720 — EN pass r1 EN-5: the buttons whole on the screen,
## the text clear of the scroll bar. Checks the buttons inside the screen.
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/shots_end13.gd -- --shots=/abs/dir

var shots_dir := ""
var _fail := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1600, 720)
	var g: Node = root.get_node("Game")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame
	var sp: Dictionary = (g.data.raw["slice13"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	for lang in ["ru", "en"]:
		g.settings["lang"] = lang
		g.new_game_at("normal", sp)
		main._show_end13()
		for i in 6:
			await process_frame
		var vr := Rect2(Vector2.ZERO, Vector2(root.size))
		for b in main._screen.find_children("*", "Button", true, false):
			if (b as Control).is_visible_in_tree() and not vr.grow(1).encloses((b as Control).get_global_rect()):
				printerr("SMOKE FAIL: %s: «%s» not whole on the screen %s" % [lang, b.text, (b as Control).get_global_rect()])
				_fail += 1
		if shots_dir != "" and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/end13_%s.png" % [shots_dir, lang])
	g.delete_save()
	g.settings["lang"] = "ru"
	print("SHOTS END13: %s" % ["OK" if _fail == 0 else "FAILED"])
	quit(0 if _fail == 0 else 1)
