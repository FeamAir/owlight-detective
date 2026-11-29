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
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_people.gd -- --out=/abs/dir

const SCENE := "res://art_src/slice01_blockout.tscn"
const PX_PER_DEG := 24.0          # ≈ 2.5× the screen density of the panorama view (720 px / 75°): crisp on phones
const MAX_PX := 768
const MARGIN := 1.08

var out_dir := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	if out_dir == "":
		printerr("render_people: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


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


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(256, 256)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var scene: Node3D = load(SCENE).instantiate()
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
	scene.get_node("Geometry").visible = false
	var people: Node3D = scene.get_node("People")
	people.visible = true
	var vps := {}
	for m in scene.get_node("Viewpoints").get_children():
		vps[str(m.name)] = m
	var figs: Array = people.get_children()
	var out := {"px_per_deg": PX_PER_DEG, "sprites": []}
	for f: Node3D in figs:
		for other: Node3D in figs:
			other.visible = other == f
		var acc: Array = []
		_aabb(f, acc)
		var box: AABB = acc[0]
		for vp_id in f.get_meta("vps"):
			var v: Node3D = vps[vp_id]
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
			var hpx := clampi(int(vdeg * PX_PER_DEG), 64, MAX_PX)
			var wpx := clampi(int(hpx * th / tv), 32, MAX_PX * 2)
			sv.size = Vector2i(wpx, hpx)
			cam.fov = vdeg
			cam.global_transform = Transform3D(bas, eye)
			env.fog_enabled = not bool(v.get_meta("interior"))
			for i in 3:
				await RenderingServer.frame_post_draw
			var img := sv.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			var name := "%s@%s" % [str(f.get_meta("sprite")), vp_id]
			img.save_png("%s/%s.png" % [out_dir, name])
			var d := c - eye
			var yaw := fposmod(rad_to_deg(atan2(d.x, -d.z)) - heading, 360.0)
			var pitch := rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
			out["sprites"].append({"id": str(f.get_meta("sprite")), "figure": str(f.get_meta("figure")), "anchor": str(f.get_meta("anchor")),
				"vp": vp_id, "image": name, "yaw": snappedf(yaw, 0.1), "pitch": snappedf(pitch, 0.1),
				"width_deg": snappedf(hdeg, 0.1), "height_deg": snappedf(vdeg, 0.1), "dist": snappedf(eye.distance_to(c), 0.1),
				"px": [wpx, hpx]})
			print("rendered sprite ", name, " ", Vector2i(wpx, hpx))
	var fa := FileAccess.open("%s/people.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(out, "  ", false))
	fa.close()
	quit(0)
