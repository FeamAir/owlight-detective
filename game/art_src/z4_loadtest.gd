extends SceneTree
func _init():
	for p in ["res://art_src/house_blockout.tscn", "res://art_src/zone4_check.tscn"]:
		var t := Time.get_ticks_msec()
		var ps = load(p)
		var n = ps.instantiate()
		root.add_child(n)
		await process_frame
		var vps := 0
		var anc := 0
		for c in n.find_children("*", "Marker3D", true, false):
			if c.has_meta("heading"): vps += 1
			if c.has_meta("id"): anc += 1
		print("LOADTEST ", p, " ms=", Time.get_ticks_msec() - t, " vps=", vps, " anchors=", anc)
		n.queue_free()
	quit()
