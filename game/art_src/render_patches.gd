extends SceneTree
## Patch layers of painted viewpoints (slice-03 5.5, QA zone 3 r1 Р6): every blockout node with meta patch
## (blockout.gd patch_begin — shown only for the view key "state:<id>") is rendered from each of its viewpoints and
## close-ups TWICE with the same camera — the room as painted (base: the panorama's view key) and the room in the
## patch's state (the patch's nodes on, the nodes of patch_hide_begin off, its extra rooms shown). The shell script
## keeps the pixels that differ (the patch) as a sprite over the panorama — like the figures, centre yaw/pitch and
## angular size — or as a cut-out of the close-up (rect in fractions of the frame).
## Output: <out>/<patch>@<target>.A.png (base), .B.png (patch state), .M.png (the patch's own meshes and its extra
## rooms in white over black — the mask for the artist), <out>/patches.json.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_patches.gd -- --out=/abs/dir --scene=res://…

const Panos := preload("res://art_src/render_panos.gd")
const PX_PER_DEG := 24.0
const MAX_PX := 1600
const MARGIN := 1.35          # room around the changed part: the diff decides the final crop

var out_dir := ""
var scene_path := "res://art_src/house_blockout.tscn"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--scene="):
			scene_path = a.substr(8)
	if out_dir == "":
		printerr("render_patches: --out=/abs/dir is required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _find(n: Node, key: String, acc: Array) -> void:
	if n.has_meta(key):
		acc.append(n)
	for c in n.get_children():
		_find(c, key, acc)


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


## The view keys of a render: a node with show_for is on when one of the keys is in it; with hide_for — off when one is.
static func _toggle(n: Node, keys: Array) -> void:
	if n is Node3D:
		if n.has_meta("show_for"):
			var on := false
			for k in keys:
				on = on or k in n.get_meta("show_for")
			(n as Node3D).visible = on
		elif n.has_meta("hide_for"):
			var off := false
			for k in keys:
				off = off or k in n.get_meta("hide_for")
			(n as Node3D).visible = not off
	for c in n.get_children():
		_toggle(c, keys)


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(256, 256)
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
	var out := {"patches": []}
	var patches: Array = []
	_find(scene.get_node("Geometry"), "patch", patches)
	var hiders: Array = []
	_find(scene.get_node("Geometry"), "hide_for", hiders)
	var env: Environment = scene.get_node("WorldEnvironment").environment
	var own_light := bool(scene.get_meta("interior_lighting", false))
	var base_amb := env.ambient_light_energy
	var base_exp := env.tonemap_exposure
	var vps := {}
	for m in scene.get_node("Viewpoints").get_children():
		vps[str(m.name)] = m
	if scene.has_node("PatchViewpoints"):             # zone 1 points seen from the house scene for patches only
		for m in scene.get_node("PatchViewpoints").get_children():   # (blockout_zone4.gd: VP-ALLEY-1, gardengate_ajar)
			vps[str(m.name)] = m
	var cus := {}
	for m in scene.get_node("Closeups").get_children():
		cus[str(m.name)] = m
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.albedo_color = Color.WHITE
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	var geo_nodes: Array = []
	_collect(scene.get_node("Geometry"), geo_nodes)
	for p: Node3D in patches:
		var id := str(p.get_meta("patch"))
		var state := "state:" + id
		# the changed part: the patch's meshes and the meshes it hides
		var acc: Array = []
		_aabb(p, acc)
		var own: Array = []
		_collect(p, own)
		for r in p.get_meta("rooms", []):           # a room seen only in this state is part of the patch too
			var rn := scene.get_node("Geometry").get_node_or_null("Room_" + str(r))
			if rn:
				_collect(rn, own)
		for h: Node in hiders:
			if state in h.get_meta("hide_for"):
				_aabb(h, acc)
		if acc.is_empty():
			continue
		var box: AABB = acc[0]
		# a patch may name the part of the world its panorama layers frame (meta frame_box): when the meshes it hides
		# reach round the viewpoint, their bounds would make a near-180° camera and a layer of a few pixels (zone 10
		# QA r1 В-5: bookcase_open at VP-STUDY-1 — 63×61 px). The diff still decides the crop inside the frame.
		if p.has_meta("frame_box"):
			box = p.get_meta("frame_box")
		var targets: Array = []
		for vp_id in p.get_meta("vps", []):
			if vps.has(vp_id):
				targets.append(["vp", vp_id, vps[vp_id]])
			else:
				printerr("render_patches: %s — unknown viewpoint %s" % [id, vp_id])
		for cu_id in p.get_meta("cus", []):
			if cus.has(cu_id):
				targets.append(["cu", cu_id, cus[cu_id]])
			else:
				printerr("render_patches: %s — unknown close-up %s" % [id, cu_id])
		for tg in targets:
			var kind: String = tg[0]
			var tid: String = tg[1]
			var mk: Node3D = tg[2]
			var key: String = str(mk.get_meta("vp", tid)) if kind == "cu" else tid
			var rooms: Array = mk.get_meta("rooms", [])
			var eye: Vector3 = mk.global_position
			var entry := {"patch": id, "kind": kind, "target": tid}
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
				entry["cam"] = {"yaw": entry["yaw"], "pitch": entry["pitch"], "vfov": vdeg, "hfov": hdeg}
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
			var name := "%s@%s" % [id, tid]
			# A — as painted; B — in the patch's state (its extra rooms on: the library behind the door)
			for pass_name in ["A", "B"]:
				var b: bool = pass_name == "B"
				Panos.show_for_view(scene, key, rooms + (Array(p.get_meta("rooms", [])) if b else []))
				_toggle(scene, [key, state] if b else [key])
				for i in 4:
					await RenderingServer.frame_post_draw
				var img := sv.get_texture().get_image()
				img.convert(Image.FORMAT_RGBA8)
				img.save_png("%s/%s.%s.png" % [out_dir, name, pass_name])
			# M — the patch's own meshes in white among the scene in black (what the artist paints)
			var keep_mat := {}
			for g: GeometryInstance3D in geo_nodes:
				keep_mat[g] = g.material_override
				g.material_override = white if g in own else black
			var keep := [env.fog_enabled, env.glow_enabled, env.tonemap_mode]
			env.fog_enabled = false
			env.glow_enabled = false
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			for i in 4:
				await RenderingServer.frame_post_draw
			var mimg := sv.get_texture().get_image()
			mimg.convert(Image.FORMAT_RGBA8)
			mimg.save_png("%s/%s.M.png" % [out_dir, name])
			for g in keep_mat:
				g.material_override = keep_mat[g]
			env.fog_enabled = keep[0]
			env.glow_enabled = keep[1]
			env.tonemap_mode = keep[2]
			if kind == "vp":
				# the camera's own rays at nine points of the picture (pano space: minus the heading) — the bake checks
				# the `cam` the game maps the layer with against them (QA zone 4: layers must land < 0.2° from the render)
				var rays := []
				var hd := float(mk.get_meta("heading"))
				for v in [0.0, 0.5, 1.0]:
					for u in [0.0, 0.5, 1.0]:
						var r := cam.project_ray_normal(Vector2(u, v) * Vector2(sv.size))
						var yw := fposmod(rad_to_deg(atan2(r.x, -r.z)) - hd, 360.0)
						var pt := rad_to_deg(atan2(r.y, Vector2(r.x, r.z).length()))
						rays.append([u, v, yw, pt])
				entry["rays"] = rays
			entry["image"] = name
			out["patches"].append(entry)
			print("rendered patch ", name)
	Panos.show_for_view(scene, "", [])
	var fa := FileAccess.open("%s/patches.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(out, "  ", false))
	fa.close()
	quit(0)
