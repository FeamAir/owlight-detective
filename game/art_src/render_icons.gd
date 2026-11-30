extends SceneTree
## Bag icons (rework 30.11, designer 3): every child of the house blockout's IconModels node (named by the inspect
## asset of data/world/items.yaml) rendered alone, three-quarter view from above-front (30°), warm light from the top
## left, transparent background, 512×512 → tools/icon_finish.py adds the dark outline and the soft shadow and saves
## game/assets/items/<asset>.png at 256×256 (the bag shows 128 px, the plaque 48 dp).
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/render_icons.gd -- --out=/abs/dir

const SCENE := "res://art_src/house_blockout.tscn"
const PX := 512

var out_dir := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	if out_dir == "":
		printerr("render_icons: --out=/abs/dir is required")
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
	sv.size = Vector2i(PX, PX)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var scene: Node3D = load(SCENE).instantiate()
	sv.add_child(scene)
	var cam := Camera3D.new()
	cam.near = 0.01
	cam.far = 50.0
	cam.fov = 26.0
	sv.add_child(cam)
	cam.make_current()
	for i in 4:
		await physics_frame
	await process_frame
	var env: Environment = scene.get_node("WorldEnvironment").environment
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9A9080")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	scene.get_node("Geometry").visible = false
	var sun: DirectionalLight3D = scene.get_node("Sun")
	sun.visible = false
	var key := DirectionalLight3D.new()
	key.light_color = Color("#FFE8C8")
	key.light_energy = 1.4
	key.rotation_degrees = Vector3(-55, -35, 0)             # from the top left
	sv.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("#C8D4E0")
	fill.light_energy = 0.45
	fill.rotation_degrees = Vector3(-20, 150, 0)
	sv.add_child(fill)
	var models: Node3D = scene.get_node("IconModels")
	models.visible = true
	var list := {}
	for m: Node3D in models.get_children():
		for o: Node3D in models.get_children():
			o.visible = o == m
		var acc: Array = []
		_aabb(m, acc)
		if acc.is_empty():
			continue
		var box: AABB = acc[0]
		var c := box.get_center()
		var dir := Vector3(-0.45, 0.62, 0.64).normalized()     # three-quarter, 30–40° above
		var r := box.size.length() * 0.5
		var dist := r / tan(deg_to_rad(cam.fov * 0.5)) * 1.12
		var pos := c + dir * dist
		cam.global_transform = Transform3D(Basis.looking_at(c - pos, Vector3.UP), pos)
		key.global_transform = Transform3D(Basis.looking_at(Vector3(0.5, -0.8, -0.3).normalized(), Vector3.UP), c)
		for i in 3:
			await RenderingServer.frame_post_draw
		var img := sv.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.save_png("%s/%s.png" % [out_dir, m.name])
		list[str(m.name)] = true
		print("rendered icon ", m.name)
	var fa := FileAccess.open("%s/icons.json" % out_dir, FileAccess.WRITE)
	fa.store_string(JSON.stringify(list.keys()))
	fa.close()
	quit(0)
