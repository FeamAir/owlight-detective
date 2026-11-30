extends SceneTree
## Art pilot 01: turnaround of a generated model (art_src/models/*.glb, loaded with GLTFDocument — the folder has
## .gdignore, so the editor never imports it) under a neutral key/fill light: 4 views side by side in one PNG.
##
##   xvfb-run -a godot --path game --rendering-driver opengl3 -s res://art_src/model_preview.gd -- --glb=/abs/model.glb --out=/abs/out.png [--height=1.6]

const Blockout := preload("res://art_src/blockout.gd")

var glb := ""
var out := ""
var height := 1.6


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--glb="):
			glb = a.substr(6)
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--height="):
			height = float(a.substr(9))
	_run.call_deferred()


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(512, 768)
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var world := Node3D.new()
	sv.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#CFC8BA")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#B0A898")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#FFE6C4")
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-40, -40, 0)
	world.add_child(sun)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(6, 6)
	floor.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("#BDB5A4")
	floor.material_override = fm
	world.add_child(floor)
	var m := Blockout.load_glb(glb, height)
	if m == null:
		printerr("model_preview: cannot load ", glb)
		quit(1)
		return
	world.add_child(m)
	var cam := Camera3D.new()
	cam.fov = 30.0
	sv.add_child(cam)
	cam.make_current()
	var sheet := Image.create(512 * 4, 768, false, Image.FORMAT_RGBA8)
	for k in 4:
		m.rotation_degrees = Vector3(0, k * 90.0, 0)
		var c := Vector3(0, height * 0.5, 0)
		var pos := c + Vector3(0, height * 0.15, height * 2.1)
		cam.global_transform = Transform3D(Basis.looking_at(c - pos, Vector3.UP), pos)
		for i in 4:
			await RenderingServer.frame_post_draw
		var img := sv.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(0, 0, 512, 768), Vector2i(512 * k, 0))
	sheet.save_png(out)
	print("preview ", out)
	quit(0)
