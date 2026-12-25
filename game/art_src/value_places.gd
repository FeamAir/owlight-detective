extends SceneTree
## Places of the value layers on the close-ups (scripts/ui/value_layers*.gd): every blockout value anchor (Anchors,
## e.g. nurs_drawing_car_1, nurs_cube_1, boud_flower_1) projected through the hand-placed close-up camera (Closeups
## marker: look_at, fov — vertical, KEEP_HEIGHT — size) as fractions of the picture, x right, y down; and its radius
## (the anchor's radius at that distance, of the picture's height). Prints JSON {asset: {anchor: [x, y, r]}}.
## The constants in value_layers_zone9.gd are copied from it; when a close-up camera moves, run it again.
##   flock /tmp/owlight-godot.lock godot --headless --path game -s res://art_src/value_places.gd -- \
##       --scene=res://art_src/house_blockout.tscn --assets=cu_nurs_chest,cu_nurs_drawing --prefix=nurs_,boud_,doll_
## --points=<script>: extra anchors from its static points() [{id, pos, radius, vps}] (zone 8: value_points_zone8.gd —
## places the blockout has no anchor for). --vps=VP-A,VP-B: also the same anchors as seen from those viewpoints —
## VALUE_PANO {vp: {anchor: [yaw, pitch, size_deg]}} (the formula of render_panos.gd local_yaw_pitch).

var scene_path := "res://art_src/house_blockout.tscn"
var assets: PackedStringArray = []
var prefixes: PackedStringArray = []
var points_script := ""
var vps: PackedStringArray = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a.begins_with("--assets="):
			assets = a.substr(9).split(",", false)
		elif a.begins_with("--prefix="):
			prefixes = a.substr(9).split(",", false)
		elif a.begins_with("--points="):
			points_script = a.substr(9)
		elif a.begins_with("--vps="):
			vps = a.substr(6).split(",", false)
	_run.call_deferred()


func _run() -> void:
	var scene: Node3D = load(scene_path).instantiate()
	root.add_child(scene)
	for i in 3:
		await process_frame
	if points_script != "":
		for pt in load(points_script).points():
			var mk := Marker3D.new()
			mk.name = str(pt["id"])
			mk.position = pt["pos"]
			mk.set_meta("id", str(pt["id"]))
			mk.set_meta("vps", pt.get("vps", []))
			mk.set_meta("radius", float(pt["radius"]))
			scene.get_node("Anchors").add_child(mk)
	var anchors: Array = scene.get_node("Anchors").get_children()
	var out := {}
	for m in scene.get_node("Closeups").get_children():
		var asset := str(m.name)
		if not assets.is_empty() and not assets.has(asset):
			continue
		var sz: Vector2i = m.get_meta("size", Vector2i(1600, 720))
		var aspect := float(sz.x) / float(sz.y)
		var fov := deg_to_rad(float(m.get_meta("fov", 40.0)))
		var look: Vector3 = m.get_meta("look_at")
		var pos: Vector3 = m.global_position
		var basis := Basis.looking_at(look - pos, Vector3.UP)
		var t := tan(fov * 0.5)
		var row := {}
		for a in anchors:
			var id := str(a.get_meta("id", a.name))
			var ok := prefixes.is_empty()
			for p in prefixes:
				ok = ok or id.begins_with(p)
			if not ok:
				continue
			var v: Vector3 = basis.inverse() * (a.global_position - pos)
			if v.z >= -0.01:
				continue                                 # behind the camera
			var nx := (v.x / -v.z) / (t * aspect)        # −1 … 1
			var ny := (v.y / -v.z) / t
			if absf(nx) > 1.0 or absf(ny) > 1.0:
				continue
			var r := float(a.get_meta("radius", 0.0)) / -v.z / t * 0.5
			row[id] = [snappedf((nx + 1.0) * 0.5, 0.0001), snappedf((1.0 - ny) * 0.5, 0.0001), snappedf(r, 0.0001)]
		out[asset] = row
	print("VALUE_PLACES " + JSON.stringify(out))
	var pano := {}
	for m in scene.get_node("Viewpoints").get_children():
		if not vps.has(str(m.name)):
			continue
		var heading := float(m.get_meta("heading"))
		var eye: Vector3 = m.global_position
		var row := {}
		for a in anchors:
			var id := str(a.get_meta("id", a.name))
			if not str(m.name) in a.get_meta("vps", []):
				continue
			var ok := prefixes.is_empty()
			for p in prefixes:
				ok = ok or id.begins_with(p)
			if not ok:
				continue
			var d: Vector3 = a.global_position - eye
			var yaw := fposmod(rad_to_deg(atan2(d.x, -d.z)) - heading, 360.0)
			var pitch := rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
			var size_deg := rad_to_deg(2.0 * atan(float(a.get_meta("radius", 0.0)) / maxf(d.length(), 0.01)))
			row[id] = [snappedf(yaw, 0.01), snappedf(pitch, 0.01), snappedf(size_deg, 0.01)]
		pano[str(m.name)] = row
	if not vps.is_empty():
		print("VALUE_PANO " + JSON.stringify(pano))
	quit(0)
