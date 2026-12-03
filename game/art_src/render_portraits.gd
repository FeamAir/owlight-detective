extends SceneTree
## Zone 1 art round 3 (owner notes art v1 п. 4, decision 39): dialog portraits from the SAME 3D models as the figures
## in the world. One bust / half-body render per speaker with a transparent background, turned three-quarters towards
## the middle of the screen (the engine never mirrors): the people on the left of the dialog look right, Clara on the
## right looks left. Warm low key light like the zone's golden hour, a soft fill, a rim from behind.
## The renders go through a Kontext face / material pass (tools/portrait_finish.py) to become the portraits in
## game/assets/portraits/<portrait>.png (DialogueBox.portrait_texture).
##
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 -s res://art_src/render_portraits.gd -- --out=/abs/dir

const Blockout := preload("res://art_src/blockout.gd")

const W := 832
const H := 1040
## portrait name → model, standing height (as in blockout.gd FIGURES), turn (deg; + looks to screen right)
const PEOPLE := {
	"martha": {"glb": "res://art_src/models/marta.glb", "height": 1.6, "turn": 28.0},
	"veronica": {"glb": "res://art_src/models/veronica.glb", "height": 1.68, "turn": 28.0},
	"felix": {"glb": "res://art_src/models/felix.glb", "height": 1.78, "turn": 28.0},
	"clara": {"glb": "res://art_src/models/clara.glb", "height": 1.66, "turn": -28.0},
}
## the frame: from a little above the head down to the waist (fraction of the standing height)
const TOP := 1.03
const BOTTOM := 0.52

var out_dir := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(W, H)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var world := Node3D.new()
	sv.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9FA6B4")
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var key := DirectionalLight3D.new()           # low warm sun from the front-left
	key.light_color = Color("#FFD9A8")
	key.light_energy = 0.95
	key.shadow_enabled = true
	key.rotation_degrees = Vector3(-22, -35, 0)
	world.add_child(key)
	var rim := DirectionalLight3D.new()           # warm rim from behind-right
	rim.light_color = Color("#FFE2B8")
	rim.light_energy = 0.5
	rim.rotation_degrees = Vector3(-15, 150, 0)
	world.add_child(rim)
	var cam := Camera3D.new()
	cam.fov = 18.0
	sv.add_child(cam)
	cam.make_current()
	for name in PEOPLE:
		var cfg: Dictionary = PEOPLE[name]
		var h: float = cfg["height"]
		var m := Blockout.load_glb(str(cfg["glb"]), h)
		if m == null:
			printerr("render_portraits: cannot load ", cfg["glb"])
			continue
		world.add_child(m)
		m.rotation_degrees = Vector3(0, float(cfg["turn"]), 0)
		var span := h * (TOP - BOTTOM)
		var cy := h * (TOP + BOTTOM) * 0.5
		var dist := span * 0.5 / tan(deg_to_rad(cam.fov * 0.5))
		var pos := Vector3(0, cy + 0.04, dist)
		cam.global_transform = Transform3D(Basis.looking_at(Vector3(0, cy, 0) - pos, Vector3.UP), pos)
		for i in 6:
			await RenderingServer.frame_post_draw
		var img := sv.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.save_png(out_dir.path_join("%s_render.png" % name))
		print("portrait render ", name)
		world.remove_child(m)
		m.queue_free()
	quit(0)
