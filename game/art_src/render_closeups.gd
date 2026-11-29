extends SceneTree
## Renders close-up backgrounds of slice 01 from the 3D blockout (art_src/slice01_blockout.tscn), so that no
## close-up is an empty placeholder (owner playtest 29.11, п. 8: the rain barrel opened a blank screen).
## The camera stands on the line from the viewpoint the player taps from to the hotspot anchor and frames the
## object; the fountain is seen from above (its close-up is «Фонтан сверху»). Puzzle details (signs, water
## levels, tape marks) stay an engine layer on top, as before.
## Output: <out>/<asset>.jpg (1600×720). tools/render_closeups.sh copies them to game/assets/cu/.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_closeups.gd -- --out=/abs/dir

const SCENE := "res://art_src/slice01_blockout.tscn"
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


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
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
	var scene: Node3D = load(SCENE).instantiate()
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
	for asset in SHOTS:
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
