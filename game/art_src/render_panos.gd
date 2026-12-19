extends SceneTree
## Renders the slice 01 blockout (art_src/slice01_blockout.tscn):
##   - six 90° cube faces per viewpoint (camera at eye height, local frame: -Z = the viewpoint's yaw 0);
##   - the zone map (orthographic top view, north up);
##   - yaw/pitch/size_deg of every anchor from every viewpoint that sees it + occlusion check (ray cast).
## Output: <out>/<VP>_<face>.png, <out>/map.png, <out>/bake.json. The cube → equirect conversion and the
## YAML update are done by tools/pano_bake.py (called by tools/render_panos.sh).
##
## Zone 2 (house interior, art_src/house_blockout.tscn): --scene=res://art_src/house_blockout.tscn. A scene with the root
## meta interior_lighting keeps its own ambient/fog; a viewpoint's meta `rooms` shows only those Room_* nodes of
## Geometry (and their lights), `exposure` sets the tone mapping; nodes with meta show_for / hide_for (viewpoint
## lists) are toggled per viewpoint. --ao also writes a linear depth cube (<VP>_<face>_depth.png, 16 bit in R/G,
## faces widened by AO_MARGIN for the neighbours) — tools/pano_bake.py computes the ambient occlusion from it
## (the Compatibility renderer has no SSAO). The root meta floorplan goes into bake.json (floor map, pano_bake.py).
##
## Run (needs a GPU context: xvfb + Mesa is enough):
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_panos.gd -- --out=/abs/dir [--face=2048] [--only=VP-GATE-1[,VP…]] [--no-render] [--scene=res://…] [--ao]

const DEFAULT_SCENE := "res://art_src/slice01_blockout.tscn"
const Blockout := preload("res://art_src/blockout.gd")
const AO_FACE := 512              # depth faces: central 512 px = the 90° face, + margin on every side
const AO_MARGIN := 40
const DEPTH_FAR := 40.0           # metres mapped to the 16-bit depth range
# face name → [forward, up] in the viewpoint's local frame (forward -Z = yaw 0, right +X, up +Y)
const FACES := {
	"front": [Vector3(0, 0, -1), Vector3(0, 1, 0)],
	"right": [Vector3(1, 0, 0), Vector3(0, 1, 0)],
	"back": [Vector3(0, 0, 1), Vector3(0, 1, 0)],
	"left": [Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	"up": [Vector3(0, 1, 0), Vector3(0, 0, 1)],
	"down": [Vector3(0, -1, 0), Vector3(0, 0, -1)],
}
# map frame (world metres): x -50…22, z -90…16, 12 px per metre
const MAP_CENTER := Vector2(-14.0, -37.0)
const MAP_SIZE_M := Vector2(72.0, 106.0)
const MAP_PX_PER_M := 12.0

var out_dir := ""
var face_px := 2048
var only := ""
var no_render := false
var scene_path := DEFAULT_SCENE
var ao := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--face="):
			face_px = int(a.substr(7))
		elif a.begins_with("--only="):
			only = a.substr(7)
		elif a == "--no-render":
			no_render = true
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a == "--ao":
			ao = true
	if out_dir == "":
		printerr("render_panos: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


static func local_yaw_pitch(eye: Vector3, heading: float, p: Vector3) -> Vector2:
	var d := p - eye
	var world_yaw := rad_to_deg(atan2(d.x, -d.z))
	var yaw := fposmod(world_yaw - heading, 360.0)
	var pitch := rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
	return Vector2(yaw, pitch)


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(face_px, face_px)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	sv.positional_shadow_atlas_size = 2048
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
	var base_ambient := env.ambient_light_energy
	var base_exposure := env.tonemap_exposure
	var own_light := bool(scene.get_meta("interior_lighting", false))
	var space := scene.get_world_3d().direct_space_state
	var bake := {"face_px": face_px, "viewpoints": {}, "anchors": {}, "scene": scene_path}
	if scene.has_meta("floorplan"):
		bake["floorplan"] = scene.get_meta("floorplan")
	for fk in ["floorplan_f2", "floorplan_f3", "floorplan_basement"]:   # zone 3: floor 2; zone 7: the attic; zone 10: the basement
		if scene.has_meta(fk):
			bake[fk] = scene.get_meta(fk)
	var depth_mat := _depth_material()
	var anchors: Array = scene.get_node("Anchors").get_children()
	for a in anchors:
		bake["anchors"][a.get_meta("id")] = [a.global_position.x, a.global_position.y, a.global_position.z]
	var problems := 0
	for m in scene.get_node("Viewpoints").get_children():
		var vp_id := str(m.name)
		var heading := float(m.get_meta("heading"))
		var eye: Vector3 = m.global_position
		var entry := {"heading": heading, "eye": [eye.x, eye.y, eye.z], "interior": bool(m.get_meta("interior")), "anchors": {}}
		if m.has_meta("rooms"):
			entry["rooms"] = m.get_meta("rooms")
		if m.has_meta("panorama"):              # zone 5: the panorama name before viewpoints.yaml has the point
			entry["panorama"] = m.get_meta("panorama")
		if m.has_meta("variant_of"):            # zone 5 (A5): a day twin of a viewpoint — image only, no anchors
			entry["variant_of"] = m.get_meta("variant_of")
		for a in anchors:
			if not (vp_id in a.get_meta("vps")):
				continue
			var p: Vector3 = a.global_position
			var yp := local_yaw_pitch(eye, heading, p)
			var dist := eye.distance_to(p)
			var r := float(a.get_meta("radius"))
			var size_deg := rad_to_deg(2.0 * atan(r / maxf(dist, 0.01)))
			var q := PhysicsRayQueryParameters3D.create(eye, p)
			var hit := space.intersect_ray(q)
			var occ := ""
			if not hit.is_empty() and eye.distance_to(hit["position"]) < dist - maxf(0.35, r * 0.8):
				occ = str(hit["collider"].get_parent().get_path()) if hit["collider"] else "?"
				problems += 1
				printerr("OCCLUDED: %s from %s by %s at %.1f m (anchor %.1f m)" % [a.get_meta("id"), vp_id, occ, eye.distance_to(hit["position"]), dist])
			entry["anchors"][a.get_meta("id")] = {"yaw": snappedf(yp.x, 0.1), "pitch": snappedf(yp.y, 0.1),
				"size_deg": snappedf(size_deg, 0.1), "dist": snappedf(dist, 0.1), "occluded_by": occ}
		bake["viewpoints"][vp_id] = entry
		if no_render or not wanted(only, vp_id):
			continue
		if own_light:
			env.tonemap_exposure = base_exposure * float(m.get_meta("exposure", 1.0))
		else:
			env.ambient_light_energy = base_ambient * (0.42 if entry["interior"] else 1.0)
			env.fog_enabled = not entry["interior"]
		show_for_view(scene, vp_id, m.get_meta("rooms", []))
		var lit := Blockout.light_apply(scene, str(m.get_meta("light", "")))     # art pilot 01: per-viewpoint light
		var rig := Basis(Vector3.UP, deg_to_rad(-heading))
		for face in FACES:
			var f: Vector3 = FACES[face][0]
			var u: Vector3 = FACES[face][1]
			var r3 := f.cross(u)
			cam.global_transform = Transform3D(rig * Basis(r3, u, -f), eye)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img := sv.get_texture().get_image()
			img.save_png("%s/%s_%s.png" % [out_dir, vp_id, face])
		if ao:
			await _depth_faces(sv, scene, cam, env, depth_mat, vp_id, rig, eye)
		Blockout.light_restore(scene, lit)
		print("rendered ", vp_id)
	env.ambient_light_energy = base_ambient
	env.tonemap_exposure = base_exposure
	show_for_view(scene, "", [])

	# zone map: orthographic, north up
	var map_px := Vector2i(int(MAP_SIZE_M.x * MAP_PX_PER_M), int(MAP_SIZE_M.y * MAP_PX_PER_M))
	sv.size = map_px
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = MAP_SIZE_M.y
	cam.global_transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(MAP_CENTER.x, 120.0, MAP_CENTER.y))
	var map := {"size_px": [map_px.x, map_px.y], "center_m": [MAP_CENTER.x, MAP_CENTER.y], "px_per_m": MAP_PX_PER_M, "viewpoints": {}}
	for m in scene.get_node("Viewpoints").get_children():
		var g: Vector3 = m.global_position
		map["viewpoints"][str(m.name)] = {
			"u": snappedf((g.x - MAP_CENTER.x) / MAP_SIZE_M.x + 0.5, 0.0001),
			"v": snappedf((g.z - MAP_CENTER.y) / MAP_SIZE_M.y + 0.5, 0.0001),
			"heading": float(m.get_meta("heading"))}
	bake["map"] = map
	if not no_render and only == "" and scene_path == DEFAULT_SCENE:
		env.fog_enabled = false
		var sun: DirectionalLight3D = scene.get_node("Sun")
		sun.directional_shadow_max_distance = 200.0
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		sv.get_texture().get_image().save_png("%s/map.png" % out_dir)
		print("rendered map ", map_px)

	var fa := FileAccess.open("%s/bake.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(bake, "  ", false))
	fa.close()
	print("bake.json written; occlusion problems: ", problems)
	quit(0)


## --only: "" = all; a comma list of names; an entry ending in * is a prefix (zone 3: --only=VP-LIB-1,VP-GAL-1 /
## render_closeups --only=cu_lib_*,cu_gal_* — the painted zone 2 is not re-rendered).
static func wanted(only: String, name: String) -> bool:
	if only == "":
		return true
	for o in only.split(","):
		if o == name or (o.ends_with("*") and name.begins_with(o.trim_suffix("*"))):
			return true
	return false


## Per-viewpoint visibility: Geometry/Room_<id> nodes listed in `rooms` (all when the list is empty), nodes with
## meta show_for / hide_for (viewpoint ids). vp_id "" = everything back to the defaults.
static func show_for_view(scene: Node, vp_id: String, rooms: Array) -> void:
	var geo := scene.get_node_or_null("Geometry")
	if geo:
		for c in geo.get_children():
			if str(c.name).begins_with("Room_"):
				c.visible = rooms.is_empty() or str(c.name).substr(5) in rooms
	_toggle(scene, vp_id)


static func _toggle(n: Node, vp_id: String) -> void:
	if n is Node3D:
		if n.has_meta("show_for"):
			(n as Node3D).visible = vp_id != "" and vp_id in n.get_meta("show_for")
		elif n.has_meta("hide_for"):
			(n as Node3D).visible = vp_id == "" or not (vp_id in n.get_meta("hide_for"))
	for c in n.get_children():
		_toggle(c, vp_id)


## Linear view depth into R (high byte) and G (low byte), 0…DEPTH_FAR metres (unshaded, linear tone mapping: the
## read-back bytes are the shader's values — checked on Mesa/Compatibility).
static func _depth_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_always;
uniform float far_m = 40.0;
void fragment() {
	float v = clamp(-VERTEX.z / far_m, 0.0, 1.0) * 255.0;
	float hi = floor(v) / 255.0;
	float lo = fract(v);
	ALBEDO = vec3(hi, lo, 0.0);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("far_m", DEPTH_FAR)
	return m


func _collect_geo(n: Node, out: Array) -> void:
	if n is GeometryInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect_geo(c, out)


## Six widened depth faces of a viewpoint (AO_FACE + 2·AO_MARGIN px; the central AO_FACE px are the 90° face).
func _depth_faces(sv: SubViewport, scene: Node3D, cam: Camera3D, env: Environment, mat: ShaderMaterial, vp_id: String, rig: Basis, eye: Vector3) -> void:
	var geo: Array = []
	_collect_geo(scene, geo)
	var saved := {}
	for g: GeometryInstance3D in geo:
		saved[g] = g.material_override
		g.material_override = mat
	var keep := [env.tonemap_mode, env.tonemap_exposure, env.glow_enabled, env.fog_enabled, env.background_mode, env.background_color, env.adjustment_enabled]
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.glow_enabled = false
	env.fog_enabled = false
	env.adjustment_enabled = false
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(1, 1, 0)
	var size0 := sv.size
	var px := AO_FACE + 2 * AO_MARGIN
	sv.size = Vector2i(px, px)
	sv.msaa_3d = Viewport.MSAA_DISABLED
	var fov0 := cam.fov
	cam.fov = rad_to_deg(2.0 * atan(float(px) / float(AO_FACE)))
	for face in FACES:
		var f: Vector3 = FACES[face][0]
		var u: Vector3 = FACES[face][1]
		cam.global_transform = Transform3D(rig * Basis(f.cross(u), u, -f), eye)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		sv.get_texture().get_image().save_png("%s/%s_%s_depth.png" % [out_dir, vp_id, face])
	cam.fov = fov0
	sv.size = size0
	sv.msaa_3d = Viewport.MSAA_4X
	for g in saved:
		g.material_override = saved[g]
	env.tonemap_mode = keep[0]
	env.tonemap_exposure = keep[1]
	env.glow_enabled = keep[2]
	env.fog_enabled = keep[3]
	env.background_mode = keep[4]
	env.background_color = keep[5]
	env.adjustment_enabled = keep[6]
