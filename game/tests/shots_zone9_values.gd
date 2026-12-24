extends SceneTree
## Zone 9 close-ups with their value layers (slice-09-spec 10; scripts/ui/value_layers_zone9.gd) in both value sets on
## every level — one painting, the layers differ: test / release side by side for the tester and artist 2.
##   flock /tmp/owlight-godot.lock xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 \
##       -s res://tests/shots_zone9_values.gd -- --shots=/abs/dir

var shots_dir := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	_run.call_deferred()


func _shot(name: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/z9v_%s.png" % [shots_dir, name])


func _run() -> void:
	var VL: GDScript = load("res://scripts/ui/value_layers.gd")
	var VL9: GDScript = load("res://scripts/ui/value_layers_zone9.gd")
	var g: Node = root.get_node("Game")
	g.settings["lang"] = "ru"
	var sp: Dictionary = (g.data.raw["slice9"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	g.new_game_at("hard", sp)
	var holder := Control.new()
	holder.size = Vector2(1600, 720)
	root.add_child(holder)
	var bad := 0
	for asset in VL9.ASSETS:
		var tex: Texture2D = g.data.texture("cu", asset)
		if tex == null:
			printerr("shots_zone9_values: no picture ", asset)
			bad += 1
			continue
		for prof in ["test", "release"]:
			g.data.values_profile = prof
			for lv in ["easy", "normal", "hard"]:
				g.state.difficulty = lv
				for c in holder.get_children():
					c.queue_free()
				var pic := TextureRect.new()
				pic.texture = tex
				pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				pic.size = holder.size
				holder.add_child(pic)
				var ov: Control = VL.overlay(asset, tex.get_size())
				ov.size = holder.size
				holder.add_child(ov)
				await _shot("%s_%s_%s" % [asset, prof, lv])
	g.data.values_profile = "test"
	print("SHOTS ZONE 9 VALUES: %s" % ("OK" if bad == 0 else "%d problems" % bad))
	quit(0 if bad == 0 else 1)
