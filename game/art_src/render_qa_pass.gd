extends SceneTree
## Geometry pass of a blockout for the panorama auto-checks (round table 2026-12-06 zone 2, decision 7;
## tools/pano_qa.py, obj_match.py, flat_check.py). For every viewpoint, six 90° cube faces in the same frame as
## render_panos.gd (camera at the eye, -Z = the viewpoint's yaw 0), two passes, no lights, no fog, no MSAA:
##   <out>/<VP>_<face>_dz.png   linear view depth 0…far_m in 192² steps: R = 64 + high, G = 64 + low, B = 200; the
##                              sky = (255, 255, 0)
##   <out>/<VP>_<face>_mi.png   mesh index: every visible GeometryInstance3D its own number n ≥ 1, base 48 per
##                              channel (byte = 64 + 4·k + 2); the sky / nothing = black
## Bytes below ~56 do not read back exactly on Mesa/Compatibility (a dark-end curve: 2 → 4, 6 → 9 …), so every code
## lives in 64…255, with a ±1 margin.
## and <out>/qa_pass.json: scene, face_px, far_m, viewpoints {eye, heading, interior, rooms}, anchors {pos, radius,
## vps}, meshes [n] = {path, obj_id, crown, glass}. The cube → equirect step and the world positions are in
## tools/pano_geom.py. Interior scenes: transparent meshes (glass) are left out (as the close-up ID pass), so the
## pass shows what is seen through a window or a glass door. People and Takeables stay hidden (they are layers).
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_qa_pass.gd -- --out=/abs/dir
##       [--scene=res://art_src/house_blockout.tscn] [--face=768] [--only=VP-A,VP-B] [--far=400]
## (one Godot run at a time: wrap in `flock /tmp/owlight-godot.lock`; tools/pano_geom.py --render does this.)

const Panos := preload("res://art_src/render_panos.gd")

var out_dir := ""
var scene_path := "res://art_src/slice01_blockout.tscn"
var face_px := 768
var only: Array = []
var far_m := 400.0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a.begins_with("--face="):
			face_px = int(a.substr(7))
		elif a.begins_with("--only="):
			only = Array(a.substr(7).split(","))
		elif a.begins_with("--far="):
			far_m = float(a.substr(6))
	if out_dir == "":
		printerr("render_qa_pass: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _collect(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_collect(c, acc)


func _shader(code: String) -> Shader:
	var sh := Shader.new()
	sh.code = code
	return sh


## Tree crowns (spheres 2–8 m, as render_guides.gd): the painting replaces them by real trees, so the checks treat
## them as «foliage, shape unknown».
static func _crown(g: GeometryInstance3D) -> bool:
	if not (g is MeshInstance3D and (g as MeshInstance3D).mesh is SphereMesh):
		return false
	var sc := g.global_transform.basis.get_scale().x
	return sc >= 2.0 and sc <= 8.0


static func _glass(g: GeometryInstance3D) -> bool:
	return g.material_override is BaseMaterial3D and (g.material_override as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED


static func _code48(n: int) -> Color:
	var r := (n / 2304) % 48
	var gg := (n / 48) % 48
	var b := n % 48
	return Color((64 + 4 * r + 2) / 255.0, (64 + 4 * gg + 2) / 255.0, (64 + 4 * b + 2) / 255.0)


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(face_px, face_px)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_DISABLED
	root.add_child(sv)
	var scene: Node3D = load(scene_path).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.fov = 90.0
	cam.near = 0.05
	cam.far = far_m * 1.5
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame

	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.glow_enabled = false
	env.fog_enabled = false
	env.adjustment_enabled = false
	env.background_mode = Environment.BG_COLOR
	var interior := bool(scene.get_meta("interior_lighting", false))

	var geo: Array = []
	_collect(scene, geo)
	var meshes := [{}]                       # index 0 = nothing
	var dz_mat := ShaderMaterial.new()
	dz_mat.shader = _shader("""shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_always;
uniform float far_m = 400.0;
void fragment() {
	float t = floor(clamp(-VERTEX.z / far_m, 0.0, 1.0) * 36863.0);
	float hi = floor(t / 192.0);
	float lo = t - hi * 192.0;
	ALBEDO = vec3((64.0 + hi) / 255.0, (64.0 + lo) / 255.0, 200.0 / 255.0);
}
""")
	dz_mat.set_shader_parameter("far_m", far_m)
	var mi_shader := _shader("""shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_always;
uniform vec3 code;
void fragment() { ALBEDO = code; }
""")
	var mi_mats := {}
	var saved := {}
	for g: GeometryInstance3D in geo:
		saved[g] = g.material_override
		var n := meshes.size()
		meshes.append({"path": str(scene.get_path_to(g)), "obj_id": str(g.get_meta("obj_id", "")),
			"crown": _crown(g), "glass": _glass(g)})
		var m := ShaderMaterial.new()
		m.shader = mi_shader
		m.set_shader_parameter("code", _code48(n))
		mi_mats[g] = m

	var out := {"scene": scene_path, "face_px": face_px, "far_m": far_m, "interior": interior, "viewpoints": {},
		"anchors": {}, "meshes": meshes}
	for a in scene.get_node("Anchors").get_children():
		out["anchors"][str(a.get_meta("id"))] = {"pos": [a.global_position.x, a.global_position.y, a.global_position.z],
			"radius": float(a.get_meta("radius")), "vps": a.get_meta("vps")}
	for m in scene.get_node("Viewpoints").get_children():
		var vp_id := str(m.name)
		var heading := float(m.get_meta("heading"))
		var eye: Vector3 = m.global_position
		out["viewpoints"][vp_id] = {"eye": [eye.x, eye.y, eye.z], "heading": heading,
			"interior": bool(m.get_meta("interior")), "rooms": m.get_meta("rooms", [])}
		if not only.is_empty() and not (vp_id in only):
			continue
		Panos.show_for_view(scene, vp_id, m.get_meta("rooms", []))
		var hidden: Array = []
		if interior:
			for g: GeometryInstance3D in geo:
				if g.visible and _glass(g):
					g.visible = false
					hidden.append(g)
		var rig := Basis(Vector3.UP, deg_to_rad(-heading))
		for pass_name in ["dz", "mi"]:
			env.background_color = Color(1, 1, 0) if pass_name == "dz" else Color.BLACK
			for g: GeometryInstance3D in geo:
				g.material_override = dz_mat if pass_name == "dz" else mi_mats[g]
			for face in Panos.FACES:
				var f: Vector3 = Panos.FACES[face][0]
				var u: Vector3 = Panos.FACES[face][1]
				cam.global_transform = Transform3D(rig * Basis(f.cross(u), u, -f), eye)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := sv.get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				img.save_png("%s/%s_%s_%s.png" % [out_dir, vp_id, face, pass_name])
		for g: GeometryInstance3D in hidden:
			g.visible = true
		print("rendered qa pass ", vp_id)
	for g: GeometryInstance3D in geo:
		g.material_override = saved[g]
	Panos.show_for_view(scene, "", [])
	var fa := FileAccess.open("%s/qa_pass.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(out, " ", false))
	fa.close()
	print("qa_pass.json written, meshes: ", meshes.size() - 1)
	quit(0)
