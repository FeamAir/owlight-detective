extends SceneTree
## Zone 4 visibility check (slice-04-spec v0.4 4.4 п. 1, 2, 2а), zone 5 annex check (slice-05-spec 4.4, A6: scene
## zone5_check.tscn or the house): six cube faces per viewpoint, flat colours, no MSAA:
##   <VP>_<face>_mask.png — every mesh black except the zone 4 garden (meta z4_mask): hedge green, statue/plaza blue,
##                          chapel red; zone 5: annex magenta, its path cyan. Glass and other transparent surfaces do not hide (as in the ID pass).
##   <VP>_<face>_xray.png — the same garden with nothing in front (where it would be if the painting differs).
## tools/zone4_maze_check.py turns them into equirect masks over the painted panoramas and counts the pixels.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_zone4_check.gd -- \
##       --out=/abs/dir --scene=res://art_src/zone4_check.tscn --vps=VP-GATE-1,VP-ALLEY-1 [--face=1024] [--key=VP-…]

const FACES := {
	"front": [Vector3(0, 0, -1), Vector3(0, 1, 0)],
	"right": [Vector3(1, 0, 0), Vector3(0, 1, 0)],
	"back": [Vector3(0, 0, 1), Vector3(0, 1, 0)],
	"left": [Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	"up": [Vector3(0, 1, 0), Vector3(0, 0, 1)],
	"down": [Vector3(0, -1, 0), Vector3(0, 0, -1)],
}
const COLS := {"hedge": Color(0, 1, 0), "statue": Color(0, 0, 1), "chapel": Color(1, 0, 0),
	"annex": Color(1, 0, 1), "path": Color(0, 1, 1)}      # zone 5 (A6): the workshop annex and the path round it
const Panos := preload("res://art_src/render_panos.gd")

var out_dir := ""
var scene_path := "res://art_src/zone4_check.tscn"
var vps := ""
var face_px := 1024
var add_rooms: Array = []          # --add-rooms=garden: rooms shown besides the viewpoint's own (house scene)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a.begins_with("--vps="):
			vps = a.substr(6)
		elif a.begins_with("--add-rooms="):
			add_rooms = Array(a.substr(12).split(","))
		elif a.begins_with("--face="):
			face_px = int(a.substr(7))
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.disable_fog = true
	return m


func _collect(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_collect(c, acc)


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
	cam.far = 3000.0
	sv.add_child(cam)
	cam.make_current()
	for i in 3:
		await process_frame
	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.fog_enabled = false
	env.glow_enabled = false
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.adjustment_enabled = false
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	var geo: Array = []
	_collect(scene, geo)
	var black := _flat(Color.BLACK)
	var mats := {}
	for k in COLS:
		mats[k] = _flat(COLS[k])
	var info := {}
	for vp_id in vps.split(","):
		var m: Node3D = scene.get_node("Viewpoints").get_node_or_null(vp_id)
		if m == null:
			printerr("render_zone4_check: no viewpoint ", vp_id)
			continue
		var rooms: Array = m.get_meta("rooms", [])
		Panos.show_for_view(scene, vp_id, rooms + add_rooms if not rooms.is_empty() else rooms)
		var heading := float(m.get_meta("heading"))
		var eye: Vector3 = m.global_position
		info[vp_id] = {"heading": heading, "eye": [eye.x, eye.y, eye.z]}
		var rig := Basis(Vector3.UP, deg_to_rad(-heading))
		for pass_name in ["mask", "xray"]:
			for g: GeometryInstance3D in geo:
				var k := str(g.get_meta("z4_mask", ""))
				var transparent := g.material_override is BaseMaterial3D and (g.material_override as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
				if not g.has_meta("z4_saved"):
					g.set_meta("z4_saved", [g.material_override, g.visible])
				var sv0: Array = g.get_meta("z4_saved")
				g.visible = sv0[1]
				if k != "":
					g.material_override = mats[k]
				elif pass_name == "xray" or transparent or g.material_override is ShaderMaterial:
					g.visible = false
				else:
					g.material_override = black
			for face in FACES:
				var f: Vector3 = FACES[face][0]
				var u: Vector3 = FACES[face][1]
				cam.global_transform = Transform3D(rig * Basis(f.cross(u), u, -f), eye)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				sv.get_texture().get_image().save_png("%s/%s_%s_%s.png" % [out_dir, vp_id, face, pass_name])
		print("rendered ", vp_id)
	var fa := FileAccess.open("%s/check.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(info, "  "))
	fa.close()
	quit(0)
