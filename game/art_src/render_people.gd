extends SceneTree
## Renders the figures of slice 01 (blockout node People: Martha, Veronica, Felix, Martha's car) as separate
## sprites with a transparent background, one per (figure spot, viewpoint that sees it), so the game can lay them
## over the panorama by the story (spec 14.3, 14.9 п. 4; designer.md п. 7.2): figures move with events, so they are
## never baked into the panoramas. The camera stands at the viewpoint's eye and looks at the figure, the rest of the
## world is hidden (same sun, fog and sky light as the panorama, so the colours match).
## Output: <out>/<sprite>@<VP>.png and <out>/people.json — for each sprite the image, the direction of its centre
## (yaw, pitch in the viewpoint's frame) and its angular size (width_deg, height_deg): the overlay is a quad of
## that size centred there. tools/render_people.sh copies them to game/assets/people/ and writes
## game/data/world/people_sprites.yaml.
## Occlusion (v1.4, programmer B): the sprite is laid OVER the panorama, so whatever stands between the eye and the
## figure in the blockout (the fountain bowls in front of Martha's car on VP-ALLEY-1) must cut the sprite. For every
## sprite two more passes with flat unshaded colours: <name>.S.png — the figure alone in white (its silhouette), and
## <name>.V.png — the figure in white with the whole blockout geometry in black (what of it is visible). The shell
## script multiplies the sprite's alpha by V / S, so nearer geometry hides the figure exactly as in the panorama.
##
## Zone 2 (--scene=res://art_src/house_blockout.tscn, root meta interior_lighting): the room lights stay on for the
## figure (only the meshes of Geometry are hidden), the rooms of the viewpoint (meta rooms) are the ones shown.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_people.gd -- --out=/abs/dir [--scene=res://…]

const SCENE := "res://art_src/slice01_blockout.tscn"
const Panos := preload("res://art_src/render_panos.gd")
const Blockout := preload("res://art_src/blockout.gd")
const PX_PER_DEG := 24.0          # ≈ 2.5× the screen density of the panorama view (720 px / 75°): crisp on phones
const MAX_PX := 768
const MARGIN := 1.08
const CATCHER_M := 3.6         # art pilot 01: the shadow-catcher square under a model figure (shadow ≤ 1.8 m long)

var out_dir := ""
var scene_path := SCENE
var interior := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
	if out_dir == "":
		printerr("render_people: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _aabb(n: Node, acc: Array) -> void:
	if n is Node3D and (not (n as Node3D).visible or n.has_meta("catcher")):
		return
	if n is GeometryInstance3D:
		var g: GeometryInstance3D = n
		var b: AABB = g.global_transform * g.get_aabb()
		if acc.is_empty():
			acc.append(b)
		else:
			acc[0] = acc[0].merge(b)
	for c in n.get_children():
		_aabb(c, acc)


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(256, 256)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var scene: Node3D = load(scene_path).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.near = 0.05
	cam.far = 500.0
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame
	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.background_mode = Environment.BG_CLEAR_COLOR
	interior = bool(scene.get_meta("interior_lighting", false))
	_geo_show(scene, false)
	var people: Node3D = scene.get_node("People")
	people.visible = true
	var geo_nodes: Array = []
	_collect(scene.get_node("Geometry"), geo_nodes)
	var geo_orig := {}
	for g: GeometryInstance3D in geo_nodes:
		geo_orig[g] = g.material_override
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.albedo_color = Color.WHITE
	var vps := {}
	for m in scene.get_node("Viewpoints").get_children():
		vps[str(m.name)] = m
	var figs: Array = people.get_children()
	var out := {"px_per_deg": PX_PER_DEG, "sprites": []}
	for f: Node3D in figs:
		for other: Node3D in figs:
			other.visible = other == f
		for vp_id in f.get_meta("vps"):
			var v: Node3D = vps[vp_id]
			if interior:
				Panos.show_for_view(scene, vp_id, v.get_meta("rooms", []))
				_geo_show(scene, false)            # show_for_view switches tagged meshes back on: not in the figure pass
			else:
				Panos._toggle(f, vp_id)            # art pilot 01: a model figure on some viewpoints only
			var painted: bool = vp_id in Blockout.PAINTED_VPS
			# a painted panorama: the figures take the PAINTING's light (preset figure_light), not the blockout's
			var lit := Blockout.light_apply(scene, str(v.get_meta("figure_light", v.get_meta("light", ""))))
			# art pilot 01, a viewpoint with its own light: the buildings cast their shadows on the figure (drawn as
			# shadow casters only), and the figure's own shadow is caught only where it stands in the sun
			var casters: bool = not lit.is_empty() and not interior and not painted
			var catcher: MeshInstance3D = null
			if casters:
				_geo_casters(scene, geo_nodes, true)
				if not _in_shade(scene, f):
					catcher = _shadow_catcher(f)
			else:
				catcher = _shadow_catcher(f)
			var acc: Array = []
			_aabb(f, acc)
			var box: AABB = acc[0]
			if catcher:                                 # the frame takes in the shadow on the ground too
				var sd: Vector3 = -(scene.get_node("Sun") as Node3D).global_transform.basis.z
				var flat := Vector3(sd.x, 0, sd.z).normalized()
				box = box.expand(f.global_position + flat * CATCHER_M * 0.5 + Vector3(0, 0.02, 0))
			var eye: Vector3 = v.global_position
			var heading := float(v.get_meta("heading"))
			var c := box.get_center()
			var bas := Basis.looking_at(c - eye, Vector3.UP)
			var inv := bas.inverse()
			var th := 0.0
			var tv := 0.0
			for k in 8:
				var corner := box.get_endpoint(k)
				var lc := inv * (corner - eye)            # camera space: -z forward
				var z := maxf(-lc.z, 0.05)
				th = maxf(th, absf(lc.x) / z)
				tv = maxf(tv, absf(lc.y) / z)
			th *= MARGIN
			tv *= MARGIN
			var vdeg := rad_to_deg(2.0 * atan(tv))
			var hdeg := rad_to_deg(2.0 * atan(th))
			# brief 38: over a painted panorama the figure is rendered at 2.5× so faces hold after relighting / matching
			var k_px := 2.5 if painted else 1.0
			var hpx := clampi(int(vdeg * PX_PER_DEG * k_px), 64, int(MAX_PX * k_px))
			var wpx := clampi(int(hpx * th / tv), 32, int(MAX_PX * 2 * k_px))
			sv.size = Vector2i(wpx, hpx)
			cam.fov = vdeg
			cam.global_transform = Transform3D(bas, eye)
			if not interior:
				env.fog_enabled = not bool(v.get_meta("interior"))
			for i in 3:
				await RenderingServer.frame_post_draw
			var img := sv.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			var name := "%s@%s" % [str(f.get_meta("sprite")), vp_id]
			img.save_png("%s/%s.png" % [out_dir, name])
			if casters:
				_geo_casters(scene, geo_nodes, false)
			# occlusion masks: silhouette alone (S) and visible part among the blockout (V)
			var fig_nodes: Array = []
			_collect(f, fig_nodes)
			var fig_orig := {}
			for g: GeometryInstance3D in fig_nodes:
				fig_orig[g] = g.material_override
				g.material_override = white
				if _is_shadow(g):
					g.visible = false     # the contact shadow lies on the ground: it is never «behind» anything
			var env_state := [env.fog_enabled, env.glow_enabled, env.tonemap_mode, env.adjustment_enabled, env.volumetric_fog_enabled]
			env.fog_enabled = false
			env.glow_enabled = false
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			env.adjustment_enabled = false
			env.volumetric_fog_enabled = false
			for pass_name in ["S", "V"]:
				_geo_show(scene, pass_name == "V")
				for g: GeometryInstance3D in geo_nodes:
					g.material_override = black if pass_name == "V" else geo_orig[g]
				for i in 3:
					await RenderingServer.frame_post_draw
				var mimg := sv.get_texture().get_image()
				mimg.convert(Image.FORMAT_RGBA8)
				mimg.save_png("%s/%s.%s.png" % [out_dir, name, pass_name])
			_geo_show(scene, false)
			for g: GeometryInstance3D in geo_nodes:
				g.material_override = geo_orig[g]
			for g: GeometryInstance3D in fig_nodes:
				g.material_override = fig_orig[g]
				g.visible = true
			env.fog_enabled = env_state[0]
			env.glow_enabled = env_state[1]
			env.tonemap_mode = env_state[2]
			env.adjustment_enabled = env_state[3]
			env.volumetric_fog_enabled = env_state[4]
			var d := c - eye
			var yaw := fposmod(rad_to_deg(atan2(d.x, -d.z)) - heading, 360.0)
			var pitch := rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
			out["sprites"].append({"id": str(f.get_meta("sprite")), "figure": str(f.get_meta("figure")), "anchor": str(f.get_meta("anchor")),
				"vp": vp_id, "image": name, "tap": bool(f.get_meta("tap", true)), "yaw": snappedf(yaw, 0.1), "pitch": snappedf(pitch, 0.1),
				"width_deg": snappedf(hdeg, 0.1), "height_deg": snappedf(vdeg, 0.1), "dist": snappedf(eye.distance_to(c), 0.1),
				"px": [wpx, hpx]})
			Blockout.light_restore(scene, lit)
			if catcher:
				catcher.queue_free()
			print("rendered sprite ", name, " ", Vector2i(wpx, hpx))
	var fa := FileAccess.open("%s/people.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(out, "  ", false))
	fa.close()
	quit(0)


## Zone 1: the whole Geometry node (its lamps too, as before). Interior: only the meshes — the room lights stay on.
func _geo_show(scene: Node, on: bool) -> void:
	var geo: Node3D = scene.get_node("Geometry")
	if not interior:
		geo.visible = on
		return
	geo.visible = true
	var meshes: Array = []
	_collect(geo, meshes)
	for g: GeometryInstance3D in meshes:
		g.visible = on


func _collect(n: Node, acc: Array) -> void:
	if n is GeometryInstance3D:
		acc.append(n)
	for c in n.get_children():
		_collect(c, acc)


func _is_shadow(g: GeometryInstance3D) -> bool:
	if g.has_meta("catcher"):
		return true
	return g is MeshInstance3D and (g as MeshInstance3D).mesh is CylinderMesh and ((g as MeshInstance3D).mesh as CylinderMesh).height < 0.01


## Art pilot 01: a model figure (meta shadow_catcher on its model node, visible here) casts its sun shadow on a
## ground disc that shows ONLY the shadow (shader shadow_to_opacity): the sprite carries the long golden-hour shadow,
## the panorama under it stays as it is. Returns the catcher (freed after the sprite) or null.
func _shadow_catcher(f: Node3D) -> MeshInstance3D:
	var has := false
	for c in f.get_children():
		if c is Node3D and c.has_meta("shadow_catcher") and (c as Node3D).visible:
			has = true
	if not has:
		return null
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(CATCHER_M, CATCHER_M)
	mi.mesh = pm
	mi.position = Vector3(0, 0.015, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("catcher", true)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode shadow_to_opacity, unshaded_disabled_placeholder;
void fragment() { ALBEDO = vec3(0.12, 0.09, 0.07); ALPHA = 0.0; }
""".replace(", unshaded_disabled_placeholder", "")
	var sm := ShaderMaterial.new()
	sm.shader = sh
	mi.material_override = sm
	f.add_child(mi)
	return mi


## Art pilot 01: the scene geometry as invisible shadow casters (on) or back to normal (off; the Geometry node hidden
## again as for every sprite of zone 1).
var _cast_keep := {}


func _geo_casters(scene: Node3D, geo_nodes: Array, on: bool) -> void:
	scene.get_node("Geometry").visible = on
	for g: GeometryInstance3D in geo_nodes:
		if on:
			_cast_keep[g] = g.cast_shadow
			if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		elif _cast_keep.has(g):
			g.cast_shadow = _cast_keep[g]


## Is the figure's chest in a building's shadow? (a ray towards the sun against the solid blockout)
func _in_shade(scene: Node3D, f: Node3D) -> bool:
	var to_sun: Vector3 = (scene.get_node("Sun") as Node3D).global_transform.basis.z
	var p := f.global_position + Vector3(0, 1.1, 0)
	var q := PhysicsRayQueryParameters3D.create(p, p + to_sun * 80.0)
	return not scene.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
