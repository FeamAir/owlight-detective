extends SceneTree
## Art pilot 01: screenshots of the kitchen notices close-up as the game shows it (CloseupScreen with the engine's
## text on the cork board) in RU and EN.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/pilot_shots.gd -- --out=/abs/dir

var out := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _run() -> void:
	for i in 6:
		await process_frame
	var g: Node = root.get_node("Game")
	for lang in ["ru", "en"]:
		g.set_language(lang)
		var cu: Control = CloseupScreen.new().setup("cu_kit_notices", "", "HS-KIT-NOTICES")
		root.add_child(cu)
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/cu_kit_notices_%s.png" % [out, lang])
		print("shot ", lang)
		cu.queue_free()
		await process_frame
	quit(0)
