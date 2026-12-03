extends SceneTree
## r8 artist: prints the viewpoint markers of the slice-01 blockout (position, heading).
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var s: Node3D = load("res://art_src/slice01_blockout.tscn").instantiate()
	root.add_child(s)
	await process_frame
	for m in s.get_node("Viewpoints").get_children():
		print("VP ", m.name, " ", m.global_position, " h=", m.get_meta("heading", 0))
	quit(0)
