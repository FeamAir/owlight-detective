extends SceneTree
## «Живая картинка»: renders effect masks of the slice 01 blockout (art_src/slice01_blockout.tscn) for every
## viewpoint — the same camera and cube faces as art_src/render_panos.gd, but every surface is drawn flat:
##   red   = water (lake, fountain bowl, rain barrel)  → ripples and glints
##   green = sky                                       → fog wisps, birds
##   blue  = tree crowns                               → falling leaves come from these directions, crowns sway
##   black = everything else
## and the yaw/pitch of the lamps (emissive LAMP boxes) seen from each viewpoint (ray-checked).
## Output: <out>/<VP>_<face>.png, <out>/fx.json. tools/fx_mask_bake.py turns them into
## assets/pano_fx/<panorama>_fx.png (equirect 1024×512) and data/world/pano_fx.yaml.
##
## Zone 2: --scene=res://art_src/house_blockout.tscn (rooms per viewpoint as in render_panos.gd; sky = the windows).
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_fx_masks.gd -- --out=/abs/dir [--face=512] [--scene=res://…]

const SCENE := "res://art_src/slice01_blockout.tscn"
const Panos := preload("res://art_src/render_panos.gd")
const FACES := {
	"front": [Vector3(0, 0, -1), Vector3(0, 1, 0)],
	"right": [Vector3(1, 0, 0), Vector3(0, 1, 0)],
	"back": [Vector3(0, 0, 1), Vector3(0, 1, 0)],
	"left": [Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	"up": [Vector3(0, 1, 0), Vector3(0, 0, 1)],
	"down": [Vector3(0, -1, 0), Vector3(0, 0, -1)],
}
const WATER := Color("#4F646C")
const LAMP := Color("#F2C98A")

var out_dir := ""
var face_px := 512
var scene_path := SCENE


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--face="):
			face_px = int(a.substr(7))
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
	if out_dir == "":
		printerr("render_fx_masks: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


static func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.disable_fog = true
	return m


static func _is_water(c: Color) -> bool:
	for w in [WATER, WATER.darkened(0.15), WATER.lightened(0.25)]:
		if c.is_equal_approx(w):
			return true
	return false


func _collect(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(face_px, face_px)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var scene: Node3D = load(scene_path).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.fov = 90.0
	cam.near = 0.05
	cam.far = 3000.0
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame

	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 1, 0)
	env.fog_enabled = false
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.glow_enabled = false
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	var black := _flat(Color(0, 0, 0))
	var red := _flat(Color(1, 0, 0))
	var blue := _flat(Color(0, 0, 1))
	var meshes: Array = []
	_collect(scene, meshes)
	var lamps: Array = []
	var n_water := 0
	var n_crown := 0
	for mi: MeshInstance3D in meshes:
		var m: Variant = mi.material_override
		var col := Color(0, 0, 0)
		var emissive := false
		if m is StandardMaterial3D:
			col = m.albedo_color
			emissive = m.emission_enabled and m.emission_energy_multiplier >= 2.0
		var sc := mi.global_transform.basis.get_scale()
		if _is_water(col):
			mi.material_override = red
			n_water += 1
		elif mi.mesh is SphereMesh and sc.x >= 2.0 and sc.x <= 8.0:
			mi.material_override = blue
			n_crown += 1
		else:
			mi.material_override = black
			if emissive and col.is_equal_approx(LAMP):
				var aabb: AABB = mi.global_transform * mi.get_aabb()
				lamps.append({"pos": aabb.get_center(), "radius": aabb.size.length() * 0.5})
	print("fx masks: %d water meshes, %d crowns, %d lamps" % [n_water, n_crown, lamps.size()])

	var space := scene.get_world_3d().direct_space_state
	var res := {"face_px": face_px, "viewpoints": {}}
	for mk in scene.get_node("Viewpoints").get_children():
		var vp_id := str(mk.name)
		var heading := float(mk.get_meta("heading"))
		var eye: Vector3 = mk.global_position
		var entry := {"heading": heading, "interior": bool(mk.get_meta("interior")), "lamps": []}
		for lp in lamps:
			var p: Vector3 = lp["pos"]
			var dist := eye.distance_to(p)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, p))
			if not hit.is_empty() and eye.distance_to(hit["position"]) < dist - 0.4:
				continue
			var d := p - eye
			var yaw := fposmod(rad_to_deg(atan2(d.x, -d.z)) - heading, 360.0)
			var pitch := rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
			var size_deg := rad_to_deg(2.0 * atan(float(lp["radius"]) / maxf(dist, 0.01)))
			entry["lamps"].append({"yaw": snappedf(yaw, 0.1), "pitch": snappedf(pitch, 0.1),
				"size_deg": snappedf(size_deg, 0.1), "dist": snappedf(dist, 0.1)})
		Panos.show_for_view(scene, vp_id, mk.get_meta("rooms", []))
		var rig := Basis(Vector3.UP, deg_to_rad(-heading))
		for face in FACES:
			var f: Vector3 = FACES[face][0]
			var u: Vector3 = FACES[face][1]
			cam.global_transform = Transform3D(rig * Basis(f.cross(u), u, -f), eye)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			sv.get_texture().get_image().save_png("%s/%s_%s.png" % [out_dir, vp_id, face])
		res["viewpoints"][vp_id] = entry
		print("rendered fx mask ", vp_id, " lamps ", entry["lamps"].size())
	var fa := FileAccess.open("%s/fx.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(res, "  ", false))
	fa.close()
	quit(0)
