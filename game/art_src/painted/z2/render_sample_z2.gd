extends SceneTree
## zone 2 study (z2) copy of r5/render_sample.gd + an exact distance pass «dist». r8 artist copy of render_guides.gd with --eye=x;y;z (free camera for object samples).
## Art pilot 02 (brief 34): the blockout as the SKELETON of an AI-painted panorama. For one viewpoint, a set of
## perspective views (pano yaw / pitch / fov, square) is rendered in three passes:
##   <out>/<VP>_v<k>_beauty.png  the blockout with the panorama's lights (composition, light direction)
##   <out>/<VP>_v<k>_depth.png   linear depth, near = white … far_m = black (control image for the generator)
##   <out>/<VP>_v<k>_id.png      every mesh with meta obj_id in its own flat colour (render_closeups.id_color), the
##                               rest black — to check after painting that the things stayed where the touch zones are
## and <out>/views.json (view list, id colours). tools/pano_paint.py does the generation and the stitching.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_guides.gd -- --out=/abs/dir
##       --scene=res://art_src/house_blockout.tscn --vp=VP-HALL-1 --views=0:0:90,45:0:90,… [--px=1024] [--far=14]

const Panos := preload("res://art_src/render_panos.gd")
const Closeups := preload("res://art_src/render_closeups.gd")
const Blockout := preload("res://art_src/blockout.gd")

var out_dir := ""
var scene_path := "res://art_src/house_blockout.tscn"
var vp_id := "VP-HALL-1"
var views: Array = []
var px := 1024
var pw := 0
var far_m := 14.0
var eye_override := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a.begins_with("--vp="):
			vp_id = a.substr(5)
		elif a.begins_with("--pw="):
			pw = int(a.substr(5))
		elif a.begins_with("--px="):
			px = int(a.substr(5))
		elif a.begins_with("--eye="):
			eye_override = a.substr(6)
		elif a.begins_with("--far="):
			far_m = float(a.substr(6))
		elif a.begins_with("--views="):
			for v in a.substr(8).split(","):
				var p := v.split(":")
				views.append([float(p[0]), float(p[1]), float(p[2])])
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _collect(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_collect(c, acc)


func _depth_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float far_m = 14.0;
void fragment() { float d = clamp(-VERTEX.z / far_m, 0.0, 1.0); ALBEDO = vec3(pow(1.0 - d, 1.6)); }
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("far_m", far_m)
	return m


func _normal_mat() -> ShaderMaterial:
	# r9: world-space normal (x, y, z) * 0.5 + 0.5 — to tell walls from ground exactly (8-bit depth is too coarse)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
void fragment() { vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); ALBEDO = n * 0.5 + 0.5; }
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(pw if pw > 0 else px, px)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	sv.positional_shadow_atlas_size = 4096
	root.add_child(sv)
	var scene: Node3D = load(scene_path).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.near = 0.05
	cam.far = 500.0
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame
	var m: Node3D = scene.get_node("Viewpoints").get_node(vp_id)
	var heading := float(m.get_meta("heading"))
	var eye: Vector3 = m.global_position
	if eye_override != "":
		var q := eye_override.split(";")
		eye = Vector3(float(q[0]), float(q[1]), float(q[2]))
	var env: Environment = scene.get_node("WorldEnvironment").environment
	if bool(scene.get_meta("interior_lighting", false)):
		env.tonemap_exposure *= float(m.get_meta("exposure", 1.0))
	else:
		env.ambient_light_energy *= 0.42 if bool(m.get_meta("interior")) else 1.0
		env.fog_enabled = not bool(m.get_meta("interior"))
	Panos.show_for_view(scene, vp_id, m.get_meta("rooms", []))
	Blockout.light_apply(scene, str(m.get_meta("light", "")))
	var geo: Array = []
	_collect(scene.get_node("Geometry"), geo)
	var saved := {}
	for g: GeometryInstance3D in geo:
		saved[g] = g.material_override
	var ids := {}
	var id_mats := {}
	for g: GeometryInstance3D in geo:
		var oid := str(g.get_meta("obj_id", ""))
		if oid != "" and not ids.has(oid):
			ids[oid] = ids.size() + 1
			id_mats[oid] = Closeups._flat(Closeups.id_color(ids[oid]))
	var black := Closeups._flat(Color.BLACK)
	var white := Closeups._flat(Color.WHITE)
	var depth := _depth_mat()
	var normal := _normal_mat()
	var dist := _dist_mat()
	var meta := {"vp": vp_id, "heading": heading, "px": px, "pw": pw if pw > 0 else px, "far_m": far_m, "views": [], "ids": {}}
	for oid in ids:
		meta["ids"][oid] = (Closeups.id_color(ids[oid]) as Color).to_html(false)
	for k in views.size():
		var y: float = views[k][0]
		var p: float = views[k][1]
		cam.fov = views[k][2]
		cam.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-heading - y)) * Basis(Vector3.RIGHT, deg_to_rad(p)), eye)
		var keep := [env.fog_enabled, env.glow_enabled, env.tonemap_mode, env.background_mode, env.background_color, env.tonemap_exposure]
		for pass_name in ["beauty", "depth", "id", "crowns", "normal", "dist"]:
			for g: GeometryInstance3D in geo:
				if pass_name == "beauty":
					g.material_override = saved[g]
				elif pass_name == "depth":
					g.material_override = depth
				elif pass_name == "dist":
					g.material_override = dist
				elif pass_name == "normal":
					g.material_override = normal
				elif pass_name == "crowns":
					g.material_override = white if _crown(g) else black
				else:
					var oid := str(g.get_meta("obj_id", ""))
					g.material_override = id_mats[oid] if oid != "" else black
			if pass_name != "beauty":
				env.fog_enabled = false
				env.glow_enabled = false
				env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
				env.background_mode = Environment.BG_COLOR             # the sky is «infinitely far» / no thing
				env.background_color = Color.BLACK
				env.tonemap_exposure = 1.0                               # z2: exact codes in the control passes
				sv.msaa_3d = Viewport.MSAA_DISABLED
			for i in 3:
				await RenderingServer.frame_post_draw
			var img := sv.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.save_png("%s/%s_v%d_%s.png" % [out_dir, vp_id, k, pass_name])
			env.fog_enabled = keep[0]
			env.glow_enabled = keep[1]
			env.tonemap_mode = keep[2]
			env.background_mode = keep[3]
			env.background_color = keep[4]
			env.tonemap_exposure = keep[5]
			sv.msaa_3d = Viewport.MSAA_4X
		for g: GeometryInstance3D in geo:
			g.material_override = saved[g]
		meta["views"].append({"k": k, "yaw": y, "pitch": p, "fov": views[k][2]})
		print("rendered view ", k, " yaw ", y, " pitch ", p)
	var fa := FileAccess.open("%s/views.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(meta, "  ", false))
	fa.close()
	quit(0)


## Tree crowns of the blockout (spheres 2–8 m, as render_fx_masks.gd): left out of the control passes, so the
## generator paints real trees there instead of following the balls.
static func _crown(g: GeometryInstance3D) -> bool:
	if not (g is MeshInstance3D and (g as MeshInstance3D).mesh is SphereMesh):
		return false
	var sc := g.global_transform.basis.get_scale().x
	return sc >= 2.0 and sc <= 8.0


## z2 (zone 2 study reference): exact radial distance, 16 bit in R (coarse) + G (fine), metres / far_m.
func _dist_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float far_m = 14.0;
vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c)); }
void fragment() {
	float v = clamp(length(VERTEX) / far_m, 0.0, 0.99999) * 255.0;
	float hi = floor(v);
	float lo = floor(fract(v) * 255.0 + 0.5);
	ALBEDO = vec3(hi / 255.0, lo / 255.0, 0.0);   // the compatibility renderer writes unshaded albedo as is
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("far_m", far_m)
	return m
