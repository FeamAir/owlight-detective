extends SceneTree
## Renders close-up backgrounds of slice 01 from the 3D blockout (art_src/slice01_blockout.tscn), so that no
## close-up is an empty placeholder (owner playtest 29.11, п. 8: the rain barrel opened a blank screen).
## The camera stands on the line from the viewpoint the player taps from to the hotspot anchor and frames the
## object; the fountain is seen from above (its close-up is «Фонтан сверху»). Puzzle details (signs, water
## levels, tape marks) stay an engine layer on top, as before.
## Hand-placed cameras (blockout node Closeups, Marker3D meta look_at / fov / size / key_light / id_pass) are
## rendered as well: v1.4 the PIER-01 scene `cu_pier_scene_v14` (camera CAM-PIER-01) with its key light, plus the
## ID pass `<asset>_id.png` — every mesh with meta obj_id in its own flat colour, the rest black, no fog/MSAA —
## for tools/cu_zones.py (touch zones in layouts.yaml and the thumbnails of the deduce points).
## Output: <out>/<asset>.jpg (1600×720 or the marker size), <out>/<asset>_id.png + <out>/<asset>_id.json.
## tools/render_closeups.sh copies them to game/assets/cu/ and runs cu_zones.py.
##
## Zone 2 (--scene=res://art_src/house_blockout.tscn): every close-up is a marker with its ID pass; a marker's meta
## rooms / vp choose the visible rooms and the per-viewpoint door states (render_panos.gd show_for_view); the scene
## keeps its own interior light (root meta interior_lighting). The SHOTS table below is zone 1 only.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_closeups.gd -- --out=/abs/dir [--only=asset[,asset|prefix*]] [--scene=res://…]

const SCENE := "res://art_src/slice01_blockout.tscn"
const Panos := preload("res://art_src/render_panos.gd")
const SIZE := Vector2i(1600, 720)

# asset → camera: anchor (hotspot marker in the blockout), vp (where the player looks from), fill (share of the
# frame height the object takes), fov, top (look straight down from this height, metres), lift (camera up, m)
const SHOTS := {
	"cu_gate_pillars": {"anchor": "HS-GATE-PILLARS", "vp": "VP-GATE-1", "fill": 0.85, "fov": 55.0},
	"cu_gate_lock": {"anchor": "HS-GATE-LOCK", "vp": "VP-GATE-1", "fill": 0.6, "fov": 40.0},
	"cu_gate_weatherrec": {"anchor": "HS-GATE-WEATHERREC", "vp": "VP-GATE-2", "fill": 0.55, "fov": 40.0, "lift": 0.35},
	"cu_gate_recorder": {"anchor": "HS-GATE-RECORDER", "vp": "VP-GATE-2", "fill": 0.55, "fov": 40.0, "lift": 0.2},
	"cu_alley_fountain": {"anchor": "HS-ALLEY-FOUNTAIN", "vp": "VP-ALLEY-1", "fov": 50.0, "top": 7.5},
	"cu_alley_barrel": {"anchor": "HS-ALLEY-BARREL", "vp": "VP-ALLEY-1", "fill": 0.6, "fov": 40.0, "lift": 0.5},
	"cu_alley_terrace": {"anchor": "HS-ALLEY-TERRACE", "vp": "VP-ALLEY-1", "fill": 0.6, "fov": 40.0},
	"cu_pier_scene": {"anchor": "HS-PIER-SCENE", "vp": "VP-PIER-1", "fill": 0.7, "fov": 45.0, "lift": 0.6},
}

var out_dir := ""
var only := ""
var scene_path := SCENE


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
	if out_dir == "":
		printerr("render_closeups: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = SIZE
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	sv.positional_shadow_atlas_size = 2048
	root.add_child(sv)
	var scene: Node3D = load(scene_path).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.near = 0.03
	cam.far = 3000.0
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame
	var env: Environment = scene.get_node("WorldEnvironment").environment
	var base_ambient := env.ambient_light_energy
	var anchors := {}
	for a in scene.get_node("Anchors").get_children():
		anchors[a.get_meta("id")] = a
	var vps := {}
	for m in scene.get_node("Viewpoints").get_children():
		vps[str(m.name)] = m
	var fails := 0
	for m in scene.get_node("Closeups").get_children():
		if not Panos.wanted(only, str(m.name)):
			continue
		Panos.show_for_view(scene, str(m.get_meta("vp", "")), m.get_meta("rooms", []))
		await _marker_shot(sv, scene, cam, env, m)
	Panos.show_for_view(scene, "", [])
	for asset in (SHOTS if scene_path == SCENE else {}):
		if not Panos.wanted(only, asset):
			continue
		var s: Dictionary = SHOTS[asset]
		var a: Node3D = anchors.get(s["anchor"])
		var v: Node3D = vps.get(s["vp"])
		if a == null or v == null:
			printerr("render_closeups: %s — no anchor %s or viewpoint %s" % [asset, s["anchor"], s["vp"]])
			fails += 1
			continue
		var p: Vector3 = a.global_position
		var eye: Vector3 = v.global_position
		var r := float(a.get_meta("radius"))
		var interior := bool(v.get_meta("interior"))
		cam.fov = float(s.get("fov", 40.0))
		if s.has("top"):
			# straight down, the side the player came from (the viewpoint) at the bottom of the picture
			var back := Vector3(eye.x - p.x, 0, eye.z - p.z).normalized()
			var base := p - Vector3(0, 0.8, 0)
			cam.global_transform = Transform3D(Basis.looking_at(Vector3.DOWN, -back), base + Vector3(0, float(s["top"]), 0))
		else:
			var dir := (p - eye).normalized()
			var dist := r / tan(deg_to_rad(cam.fov) * 0.5) / float(s.get("fill", 0.6))
			dist = minf(dist, eye.distance_to(p))           # never behind the viewpoint (walls)
			var pos := p - dir * dist + Vector3(0, float(s.get("lift", 0.0)), 0)
			cam.global_transform = Transform3D(Basis.looking_at(p - pos, Vector3.UP), pos)
		env.ambient_light_energy = base_ambient * (0.7 if interior else 1.0)
		env.fog_enabled = not interior
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := sv.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg("%s/%s.jpg" % [out_dir, asset], 0.86)
		print("rendered ", asset)
	env.ambient_light_energy = base_ambient
	quit(1 if fails > 0 else 0)


## True when a show_for ancestor of n names one of states (n is part of one of these states of the scene).
func _in_states(n: Node, states: Array) -> bool:
	if states.is_empty():
		return false
	var p := n.get_parent()
	while p:
		for st in p.get_meta("show_for", []):
			if st in states:
				return true
		p = p.get_parent()
	return false


func _collect(n: Node, out: Array) -> void:
	if n is GeometryInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


static func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.disable_fog = true
	return m


## Colour of obj_id number i in the ID pass (distinct, far from black; tools/cu_zones.py reads the json map).
static func id_color(i: int) -> Color:
	var r := 40 + (i * 53) % 200
	var g := 40 + (i * 97 + 80) % 200
	var b := 40 + (i * 151 + 160) % 200
	return Color8(r, g, b)


func _marker_shot(sv: SubViewport, scene: Node3D, cam: Camera3D, env: Environment, m: Node3D) -> void:
	var asset := str(m.name)
	var sz: Vector2i = m.get_meta("size", SIZE)
	sv.size = sz
	cam.fov = float(m.get_meta("fov", 40.0))
	var look: Vector3 = m.get_meta("look_at")
	cam.global_transform = Transform3D(Basis.looking_at(look - m.global_position, Vector3.UP), m.global_position)
	if not bool(scene.get_meta("interior_lighting", false)):
		env.fog_enabled = true
	var key: Dictionary = m.get_meta("key_light", {})
	var light: SpotLight3D = null
	var amb0 := env.ambient_light_energy
	env.ambient_light_energy = amb0 * float(key.get("ambient", 1.0))
	if not key.is_empty():
		light = SpotLight3D.new()
		var kp: Vector3 = key["pos"]
		var kt: Vector3 = key.get("target", look)
		light.light_color = key.get("color", Color.WHITE)
		light.light_energy = float(key.get("energy", 1.5))
		light.spot_angle = float(key.get("angle", 25.0))
		light.spot_range = kp.distance_to(kt) * 2.0
		light.shadow_enabled = true
		scene.add_child(light)
		light.global_transform = Transform3D(Basis.looking_at(kt - kp, Vector3.FORWARD if absf((kt - kp).normalized().y) > 0.95 else Vector3.UP), kp)
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := sv.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_jpg("%s/%s.jpg" % [out_dir, asset], 0.88)
	print("rendered ", asset, " ", sz)
	env.ambient_light_energy = amb0
	if light:
		light.queue_free()
	if not bool(m.get_meta("id_pass", false)):
		sv.size = SIZE
		return
	# ID pass: flat colours by obj_id, everything else black; no fog, no MSAA, linear tone mapping
	var geo: Array = []
	_collect(scene, geo)
	var saved := {}
	var ids := {}
	var black := _flat(Color.BLACK)
	var interior := bool(scene.get_meta("interior_lighting", false))
	var hidden: Array = []
	for g: GeometryInstance3D in geo:
		saved[g] = g.material_override
		var oid := str(g.get_meta("obj_id", ""))
		# zone 2: glass (buffet front, clock trunk, windows) does not cover the parts behind it in the ID pass
		if interior and g.visible and not g.has_meta("id_keep") and g.material_override is BaseMaterial3D and (g.material_override as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			g.visible = false
			hidden.append(g)
			continue
		# numbered only when drawn: the colours repeat after 200 ids (id_color), the whole house has more (zone 6)
		if oid == "" or not g.is_visible_in_tree():
			# one scene in several states (LIV-03 photos, marker meta id_states): an object hidden in this state keeps
			# its number, so every state's legend gives an object the same colour
			if oid != "" and not ids.has(oid) and _in_states(g, m.get_meta("id_states", [])):
				ids[oid] = ids.size() + 1
			g.material_override = black
			continue
		if not ids.has(oid):
			ids[oid] = ids.size() + 1
		g.material_override = _flat(id_color(int(ids[oid])))
	var keep := {"fog": env.fog_enabled, "tone": env.tonemap_mode, "bg": env.background_mode, "bgc": env.background_color,
		"amb": env.ambient_light_source}
	env.fog_enabled = false
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	sv.msaa_3d = Viewport.MSAA_DISABLED
	for i in 3:
		await RenderingServer.frame_post_draw
	var idimg := sv.get_texture().get_image()
	idimg.convert(Image.FORMAT_RGB8)
	idimg.save_png("%s/%s_id.png" % [out_dir, asset])
	var legend := {}
	for oid in ids:
		var c := id_color(int(ids[oid]))
		legend[oid] = [c.r8, c.g8, c.b8]
	var fa := FileAccess.open("%s/%s_id.json" % [out_dir, asset], FileAccess.WRITE)
	fa.store_string(JSON.stringify({"size": [sz.x, sz.y], "ids": legend}, "  "))
	fa.close()
	print("rendered id pass ", asset, " ", ids.keys())
	for g in saved:
		g.material_override = saved[g]
	for g: GeometryInstance3D in hidden:
		g.visible = true
	env.fog_enabled = keep["fog"]
	env.tonemap_mode = keep["tone"]
	env.background_mode = keep["bg"]
	env.background_color = keep["bgc"]
	env.ambient_light_source = keep["amb"]
	sv.msaa_3d = Viewport.MSAA_4X
	sv.size = SIZE
