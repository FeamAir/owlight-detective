extends SceneTree
## Layers of the things the player takes (rework 30.11, designer 2.3, spec v2.0-C.1): every child of the hidden node
## Takeables (meta item / place / vps / cus — blockout.gd take_begin) is rendered ALONE with a transparent background
## from every viewpoint (a sprite: centre yaw/pitch + angular size, like the figures of render_people.gd) and from
## every close-up camera that shows it (a cut-out: rect in fractions of the frame). The panoramas and close-ups
## themselves never contain these things (Takeables is hidden there), so the game hides a taken item by not drawing
## its layer — the shelf, the hook or the cloth stays empty with its dent.
## Occlusion as for the figures: <name>.S.png — the item alone in white, <name>.V.png — the item in white among the
## scene geometry in black (glass and other transparent surfaces do not hide it); the shell script multiplies alpha.
## Output: <out>/<item>@<place>@<target>.png (+ .S / .V), <out>/layers.json.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_layers.gd -- --out=/abs/dir --scene=res://…

const Panos := preload("res://art_src/render_panos.gd")
const PX_PER_DEG := 24.0
const MAX_PX := 1600          # brief 38: the ALLEY-01 marks span ~90° and must stay sharp
const MARGIN := 1.15

var out_dir := ""
var scene_path := "res://art_src/slice01_blockout.tscn"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
	if out_dir == "":
		printerr("render_layers: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _collect(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_collect(c, acc)


func _aabb(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		var g: GeometryInstance3D = n
		var b: AABB = g.global_transform * g.get_aabb()
		if acc.is_empty():
			acc.append(b)
		else:
			acc[0] = acc[0].merge(b)
	for c in n.get_children():
		_aabb(c, acc)


static func _transparent(g: GeometryInstance3D) -> bool:
	var m: Variant = g.material_override
	return m is BaseMaterial3D and (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(256, 256)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	sv.positional_shadow_atlas_size = 2048
	root.add_child(sv)
	var scene: Node3D = load(scene_path).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.near = 0.02
	cam.far = 500.0
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame
	var out := {"layers": []}
	var takeables := scene.get_node_or_null("Takeables")
	if takeables == null or takeables.get_child_count() == 0:
		_write(out)
		quit(0)
		return
	var env: Environment = scene.get_node("WorldEnvironment").environment
	var own_light := bool(scene.get_meta("interior_lighting", false))
	var base_amb := env.ambient_light_energy
	var base_exp := env.tonemap_exposure
	env.background_mode = Environment.BG_CLEAR_COLOR
	var geo_nodes: Array = []
	_collect(scene.get_node("Geometry"), geo_nodes)
	var geo_mat := {}
	for g: GeometryInstance3D in geo_nodes:
		geo_mat[g] = g.material_override
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.albedo_color = Color.WHITE
	var vps := {}
	for m in scene.get_node("Viewpoints").get_children():
		vps[str(m.name)] = m
	var cus := {}
	for m in scene.get_node("Closeups").get_children():
		cus[str(m.name)] = m
	takeables.visible = true
	var items: Array = takeables.get_children()
	for t: Node3D in items:
		for other: Node3D in items:
			other.visible = other == t
		var acc: Array = []
		_aabb(t, acc)
		if acc.is_empty():
			continue
		var box: AABB = acc[0]
		var t_nodes: Array = []
		_collect(t, t_nodes)
		var targets: Array = []
		for vp_id in t.get_meta("vps", []):
			if vps.has(vp_id):
				targets.append(["vp", vp_id, vps[vp_id]])
		for cu_id in t.get_meta("cus", []):
			if cus.has(cu_id):
				targets.append(["cu", cu_id, cus[cu_id]])
		for tg in targets:
			var kind: String = tg[0]
			var tid: String = tg[1]
			var mk: Node3D = tg[2]
			Panos.show_for_view(scene, str(mk.get_meta("vp", tid)) if kind == "cu" else tid, mk.get_meta("rooms", []))
			var eye: Vector3 = mk.global_position
			var entry := {"item": str(t.get_meta("item")), "place": str(t.get_meta("place")), "kind": kind, "target": tid}
			if kind == "vp":
				var c := box.get_center()
				var bas := Basis.looking_at(c - eye, Vector3.UP)
				var inv := bas.inverse()
				var th := 0.0
				var tv := 0.0
				for k in 8:
					var lc := inv * (box.get_endpoint(k) - eye)
					var z := maxf(-lc.z, 0.05)
					th = maxf(th, absf(lc.x) / z)
					tv = maxf(tv, absf(lc.y) / z)
				th = maxf(th * MARGIN, 0.004)
				tv = maxf(tv * MARGIN, 0.004)
				var vdeg := rad_to_deg(2.0 * atan(tv))
				var hdeg := rad_to_deg(2.0 * atan(th))
				var hpx := clampi(int(vdeg * PX_PER_DEG * 2.0), 64, MAX_PX)
				var wpx := clampi(int(hpx * th / tv), 32, MAX_PX * 2)
				sv.size = Vector2i(wpx, hpx)
				cam.fov = vdeg
				cam.global_transform = Transform3D(bas, eye)
				var heading := float(mk.get_meta("heading"))
				var d := c - eye
				entry["yaw"] = snappedf(fposmod(rad_to_deg(atan2(d.x, -d.z)) - heading, 360.0), 0.01)
				entry["pitch"] = snappedf(rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())), 0.01)
				entry["width_deg"] = snappedf(hdeg, 0.01)
				entry["height_deg"] = snappedf(vdeg, 0.01)
				if own_light:
					env.tonemap_exposure = base_exp * float(mk.get_meta("exposure", 1.0))
				else:
					env.ambient_light_energy = base_amb * (0.42 if bool(mk.get_meta("interior", false)) else 1.0)
					env.fog_enabled = not bool(mk.get_meta("interior", false))
			else:
				var sz: Vector2i = mk.get_meta("size", Vector2i(1600, 720))
				sv.size = sz
				cam.fov = float(mk.get_meta("fov", 40.0))
				var look: Vector3 = mk.get_meta("look_at")
				cam.global_transform = Transform3D(Basis.looking_at(look - eye, Vector3.UP), eye)
				env.tonemap_exposure = base_exp
				env.ambient_light_energy = base_amb
				entry["frame"] = [sz.x, sz.y]
			# beauty: the item alone, the scene's lights on (meshes of the geometry hidden)
			for g: GeometryInstance3D in geo_nodes:
				g.visible = false
			for i in 3:
				await RenderingServer.frame_post_draw
			var name := "%s@%s@%s" % [entry["item"], entry["place"], tid]
			var img := sv.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			img.save_png("%s/%s.png" % [out_dir, name])
			# masks: S — the item alone, V — the item among the opaque geometry in black
			var t_mat := {}
			for g: GeometryInstance3D in t_nodes:
				t_mat[g] = g.material_override
				g.material_override = white
			var keep := [env.fog_enabled, env.glow_enabled, env.tonemap_mode]
			env.fog_enabled = false
			env.glow_enabled = false
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			for pass_name in ["S", "V"]:
				for g: GeometryInstance3D in geo_nodes:
					g.visible = pass_name == "V" and not _transparent(g)
					g.material_override = black if pass_name == "V" else geo_mat[g]
				for i in 3:
					await RenderingServer.frame_post_draw
				var mimg := sv.get_texture().get_image()
				mimg.convert(Image.FORMAT_RGBA8)
				mimg.save_png("%s/%s.%s.png" % [out_dir, name, pass_name])
			for g: GeometryInstance3D in geo_nodes:
				g.material_override = geo_mat[g]
				g.visible = true
			for g in t_mat:
				g.material_override = t_mat[g]
			env.fog_enabled = keep[0]
			env.glow_enabled = keep[1]
			env.tonemap_mode = keep[2]
			entry["image"] = name
			out["layers"].append(entry)
			print("rendered layer ", name)
	Panos.show_for_view(scene, "", [])
	_write(out)
	quit(0)


func _write(out: Dictionary) -> void:
	var fa := FileAccess.open("%s/layers.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(out, "  ", false))
	fa.close()
