extends SceneTree
## The «Сад» map sheet (slice-04-spec v0.4 4.5): orthographic top view of art_src/zone4_check.tscn, north up, frame
## x −25…+35, z −36…−140 at the scale of «Усадьба» (render_panos.gd MAP_PX_PER_M = 12 px/m). The maze is drawn as
## a solid hedge block (its paths are the MAZE-01 puzzle — never on the map), the chapel grey («закрыто»).
## Output: <out>/map_garden.png + map_garden.json (frame, viewpoint positions u/v).
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_zone4_map.gd -- --out=/abs/dir
##
## Zone 5 (slice-05-spec 4.3): --overlays also writes transparent sheets of the same frame from zone5_check.tscn —
## map_garden_workshop.png (the annex and the path round it: shown after the first visit of VP-WORK-0) and
## map_garden_chapel_open.png (the chapel in its own colours: after GT-P09, over the grey of the base sheet).

const X0 := -25.0
const X1 := 35.0
const Z0 := -140.0
const Z1 := -36.0
const PX_PER_M := 12.0

var out_dir := ""
var overlays := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a == "--overlays":
			overlays = true
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _hide_tagged(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D and n.has_meta("z4_mask"):
		acc.append(n)
	for c in n.get_children():
		_hide_tagged(c, acc)


func _run() -> void:
	var size := Vector2i(int((X1 - X0) * PX_PER_M), int((Z1 - Z0) * PX_PER_M))
	var sv := SubViewport.new()
	sv.size = size
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var scene: Node3D = load("res://art_src/zone4_check.tscn").instantiate()
	sv.add_child(scene)
	var Blockout = load("res://art_src/blockout.gd")
	var tagged: Array = []
	_hide_tagged(scene, tagged)
	var hedge_m := StandardMaterial3D.new()
	hedge_m.albedo_color = Color("#2F3A22")
	var chap_m := StandardMaterial3D.new()
	chap_m.albedo_color = Color("#161616")      # «закрыто»: flat dark grey — under the pencil it reads as a grey block, the open chapel (overlay) as the other roofs (QA zone 5 r1 Н-3)
	for g: GeometryInstance3D in tagged:
		if str(g.get_meta("z4_mask")) == "chapel":
			g.material_override = chap_m
		else:
			g.visible = false
	var blk := MeshInstance3D.new()                   # the maze as one block (no paths)
	var bm := BoxMesh.new()
	bm.size = Vector3(22.7, 2.2, 22.7)
	blk.mesh = bm
	blk.position = Vector3(9.0, 1.1, -109.0)
	blk.material_override = hedge_m
	scene.add_child(blk)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = Z1 - Z0
	cam.far = 400.0
	sv.add_child(cam)
	var c := Vector2((X0 + X1) * 0.5, (Z0 + Z1) * 0.5)
	cam.global_transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(c.x, 120.0, c.y))
	cam.make_current()
	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.fog_enabled = false
	(scene.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 200.0
	for i in 4:
		await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png("%s/map_garden.png" % out_dir)
	var vps := {}
	var vpn := scene.get_node_or_null("Viewpoints")
	for vp in [["VP-ALLEY-1", Vector2(0, -46)], ["VP-GARD-1", Vector2(9, -94)], ["VP-MAZE-C", Vector2(9, -108)],
			["VP-WORK-0", Vector2(19.5, -62.5)], ["VP-WORK-1", Vector2(19.8, -71.4)], ["VP-CHAP-1", Vector2(9, -125)]]:   # zone 5 (4.3)
		var p: Vector2 = vp[1]
		if vpn != null and vpn.get_node_or_null(str(vp[0])) != null:
			var g: Vector3 = (vpn.get_node(str(vp[0])) as Node3D).global_position
			p = Vector2(g.x, g.z)
		vps[vp[0]] = {"x": p.x, "z": p.y, "u": snappedf((p.x - X0) / (X1 - X0), 0.0001), "v": snappedf((p.y - Z0) / (Z1 - Z0), 0.0001)}
	var fa := FileAccess.open("%s/map_garden.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify({"size_px": [size.x, size.y], "center_m": [c.x, c.y], "px_per_m": PX_PER_M,
		"frame_m": {"x": [X0, X1], "z": [Z0, Z1]}, "viewpoints": vps}, "  "))
	fa.close()
	print("rendered map_garden ", size)
	if overlays:
		sv.remove_child(scene)
		scene.free()
		await _overlay(sv, cam, ["annex", "path"], "map_garden_workshop")
		await _overlay(sv, cam, ["chapel"], "map_garden_chapel_open")
	quit(0)


## Only the meshes tagged z4_mask in `tags`, in their own colours, lit as the base sheet, on a transparent background.
func _overlay(sv: SubViewport, cam: Camera3D, tags: Array, name: String) -> void:
	var scene: Node3D = load("res://art_src/zone5_check.tscn").instantiate()
	sv.add_child(scene)
	sv.transparent_bg = true
	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.fog_enabled = false
	env.background_mode = Environment.BG_CLEAR_COLOR
	(scene.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 200.0
	var all: Array = []
	_all_geo(scene, all)
	for g: GeometryInstance3D in all:
		g.visible = str(g.get_meta("z4_mask", "")) in tags
	cam.make_current()
	for i in 4:
		await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png("%s/%s.png" % [out_dir, name])
	print("rendered ", name)
	sv.remove_child(scene)
	scene.free()


func _all_geo(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_all_geo(c, acc)
