extends SceneTree
## Zone 11 (second artist): the blockout geometry of close-up cameras, so close-ups are painted in world space like
## the panoramas (one brick on the wall is the same brick in both). For every Closeups marker named in --only:
## the same camera and visible rooms as art_src/render_closeups.gd, two passes in the manner of
## art_src/render_qa_pass.gd (unshaded, no fog, no MSAA):
##   <out>/<asset>_dz.png   linear view depth 0…far_m in 192² steps (R = 64 + high, G = 64 + low, B = 200), sky yellow
##   <out>/<asset>_mi.png   mesh index (64 + 4·k + 2 per channel, base 48), nothing = black
##   <out>/<asset>_geo.json camera origin, basis columns, vertical fov, size, far_m, meshes [n] = {path, obj_id}
## A read-only tool: renders to --out only, changes nothing in the game.
##   flock /tmp/owlight-godot.lock xvfb-run -a godot --path game --rendering-driver opengl3 \
##       -s res://art_src/painted/z11/cu_geo11.gd -- --out=/abs/dir --only=cu_a,cu_b

const Panos := preload("res://art_src/render_panos.gd")
const SIZE := Vector2i(1600, 720)

var out_dir := ""
var only := ""
var far_m := 60.0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7)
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


static func _code48(n: int) -> Color:
	var r := (n / 2304) % 48
	var gg := (n / 48) % 48
	var b := n % 48
	return Color((64 + 4 * r + 2) / 255.0, (64 + 4 * gg + 2) / 255.0, (64 + 4 * b + 2) / 255.0)


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = SIZE
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_DISABLED
	root.add_child(sv)
	var scene: Node3D = load("res://art_src/house_blockout.tscn").instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.near = 0.03
	cam.far = far_m * 1.5
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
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
	var geo: Array = []
	_collect(scene, geo)
	var meshes := [{}]
	var dz := ShaderMaterial.new()
	dz.shader = _shader("""shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_always;
uniform float far_m = 60.0;
void fragment() {
	float t = floor(clamp(-VERTEX.z / far_m, 0.0, 1.0) * 36863.0);
	float hi = floor(t / 192.0);
	float lo = t - hi * 192.0;
	ALBEDO = vec3((64.0 + hi) / 255.0, (64.0 + lo) / 255.0, 200.0 / 255.0);
}
""")
	dz.set_shader_parameter("far_m", far_m)
	var mish := _shader("""shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_always;
uniform vec3 code;
void fragment() { ALBEDO = code; }
""")
	var mats := {}
	var saved := {}
	for g: GeometryInstance3D in geo:
		saved[g] = g.material_override
		var n := meshes.size()
		meshes.append({"path": str(scene.get_path_to(g)), "obj_id": str(g.get_meta("obj_id", ""))})
		var m := ShaderMaterial.new()
		m.shader = mish
		m.set_shader_parameter("code", _code48(n))
		mats[g] = m
	for mk in scene.get_node("Closeups").get_children():
		var asset := str(mk.name)
		if not Panos.wanted(only, asset):
			continue
		Panos.show_for_view(scene, str(mk.get_meta("vp", "")), mk.get_meta("rooms", []))
		var sz: Vector2i = mk.get_meta("size", SIZE)
		sv.size = sz
		cam.fov = float(mk.get_meta("fov", 40.0))
		var look: Vector3 = mk.get_meta("look_at")
		cam.global_transform = Transform3D(Basis.looking_at(look - mk.global_position, Vector3.UP), mk.global_position)
		for pass_name in ["dz", "mi"]:
			env.background_color = Color(1, 1, 0) if pass_name == "dz" else Color.BLACK
			for g: GeometryInstance3D in geo:
				g.material_override = dz if pass_name == "dz" else mats[g]
			for i in 3:
				await RenderingServer.frame_post_draw
			var img := sv.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.save_png("%s/%s_%s.png" % [out_dir, asset, pass_name])
		var b := cam.global_transform.basis
		var o := cam.global_transform.origin
		var info := {"origin": [o.x, o.y, o.z], "x": [b.x.x, b.x.y, b.x.z], "y": [b.y.x, b.y.y, b.y.z],
			"z": [b.z.x, b.z.y, b.z.z], "fov": cam.fov, "size": [sz.x, sz.y], "far_m": far_m, "meshes": meshes}
		var fa := FileAccess.open("%s/%s_geo.json" % [out_dir, asset], FileAccess.WRITE)
		fa.store_string(JSON.stringify(info))
		fa.close()
		print("rendered geo ", asset)
	for g: GeometryInstance3D in geo:
		g.material_override = saved[g]
	quit(0)
