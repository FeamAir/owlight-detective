extends SceneTree
# temporary diagnostic (zone 4 blockout): what is visible in render_people's martha_hall pass besides Martha
const Panos := preload("res://art_src/render_panos.gd")
func _initialize() -> void:
	_run.call_deferred()
func _all(n: Node, acc: Array) -> Array:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_all(c, acc)
	return acc
func _run() -> void:
	var sv := SubViewport.new()
	root.add_child(sv)
	var scene: Node3D = load("res://art_src/house_blockout.tscn").instantiate()
	sv.add_child(scene)
	await process_frame
	var v: Node3D = scene.get_node("Viewpoints/VP-HALL-1")
	Panos.show_for_view(scene, "VP-HALL-1", v.get_meta("rooms", []))
	for g in _all(scene.get_node("Geometry"), []):
		g.visible = false
	var people: Node3D = scene.get_node("People")
	for f in people.get_children():
		f.visible = str(f.name) == "martha_hall" or (f.has_meta("sprite") and str(f.get_meta("sprite")) == "martha_hall")
	var eye := v.global_position
	for g: GeometryInstance3D in _all(scene, []):
		if not g.is_visible_in_tree():
			continue
		var c: Vector3 = (g.global_transform * g.get_aabb()).get_center()
		var d := c - eye
		var yaw := fposmod(rad_to_deg(atan2(d.x, -d.z)), 360.0)
		var pitch := rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
		if absf(yaw - 295.0) < 15.0 and pitch > -20.0 and pitch < 12.0:
			print("VISIBLE ", g.get_path(), " yaw ", snappedf(yaw, 0.1), " pitch ", snappedf(pitch, 0.1), " d ", snappedf(d.length(), 0.1))
	quit(0)
