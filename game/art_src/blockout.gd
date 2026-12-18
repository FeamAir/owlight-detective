@tool
extends Node3D
## Slice 01 blockout: the whole outdoor zone + gatehouse interior from simple coloured shapes.
## Not part of the game (art_src/ is excluded from export). Rendered by art_src/render_panos.gd
## (game/tools/render_panos.sh) into 360° panoramas, the zone map and the yaw/pitch of every hotspot,
## overlay and transition mark (data/world/pano_anchors.yaml).
##
## Sources: docs/levels/slice-01-spec.md 3.1–3.5 (what is seen in each direction), docs/story/story-bible.md
## 7.1/7.4 (locations 1, 2, 17), docs/design/visual-and-ux.md 1.2 (palette «Латунь и туман»).
## Deliberately no detail or patterns (owner, 27.11): simple forms, readable colours, shadows and fog.
##
## World axes: X = east, -Z = north, Y = up, metres. Gate line z = 0, house to the north, lake to the west.
## Heading (world yaw) — clockwise from north seen from above, like the game's yaw.
##
## Anchors (Node3D "Anchors"): Marker3D named by the data id it positions; meta:
##   vps      — viewpoints that see it (yaw/pitch computed for each)
##   radius   — object radius in metres → size_deg of the hotspot / overlay
## Viewpoints (Node3D "Viewpoints"): Marker3D at eye height (1.55 m above ground), meta heading, interior.

const EYE := 1.55
const WATER_Y := -7.0

# palette (visual-and-ux 1.2) + a few blockout neutrals
const LAKE_DUSK := Color("#1E2A33")
const WALNUT := Color("#3A2A20")
const BRASS := Color("#C08F45")
const LAMP := Color("#F2C98A")
const IVORY := Color("#EEE4CF")
const INK := Color("#24313F")
const MAPLE := Color("#A4472F")
const MOSS := Color("#5F6B3B")
const FOG := Color("#93A6AB")
const GRASS := Color("#5E6A3E")
const GRASS_DRY := Color("#7A7444")
const GRAVEL := Color("#9A9284")
const GRAVEL_DARK := Color("#6E675C")
const ROAD := Color("#7C7568")
const STONE := Color("#9C978C")
const STONE_DARK := Color("#77736B")
const BRICK := Color("#8A4B3A")
const PLASTER := Color("#A89B88")
const SLATE := Color("#454C55")
const IRON := Color("#2A2E33")
const OAK_LEAF := Color("#6E6233")
const LINDEN := Color("#C39A3E")
const BARK := Color("#4A3B2E")
const HEDGE := Color("#3F4A2C")
const WATER := Color("#4F646C")
const PLANK := Color("#6B5440")
const PLANK_WET := Color("#4E3E30")

var _mats := {}
var _geo: Node3D
var _anchors: Node3D
var _vps: Node3D
var _people: Node3D       # figures and props rendered as separate sprites (hidden in panoramas): render_people.gd
var _closeups: Node3D     # close-up cameras (Marker3D, meta look_at / fov / size / key_light / hide)
## Things the player takes (rework 30.11, designer 2.3): never baked into panoramas or close-ups — built under the
## hidden node Takeables (one child per item and place, meta item / vps / cus) and rendered as separate layers by
## art_src/render_layers.gd, so a taken item vanishes everywhere (data/world/item_layers.yaml, shown_in).
var _takeables: Node3D
var _take_prev: Node3D
var _obj := ""            # current obj_id: meshes built while it is set get meta obj_id (ID pass → touch zones)


func _ready() -> void:
	build()


func build() -> void:
	for c in get_children():
		c.free()
	_mats.clear()
	_geo = _node("Geometry")
	_anchors = _node("Anchors")
	_vps = _node("Viewpoints")
	_people = _node("People")
	_people.visible = false
	_closeups = _node("Closeups")
	_takeables = _node("Takeables")
	_takeables.visible = false
	_environment()
	_terrain()
	_ground_paths()
	_gate_and_fence()
	_gatehouse()
	_alley_trees()
	_forecourt_and_fountain()
	_house()
	_garden_gate()
	_lake_and_pier()
	_trees_around()
	_hills()
	_fork_tracks()
	_people_figures()
	_pilot_statue()
	_viewpoints()
	_closeup_cameras()
	if scene_file_path.ends_with("slice01_blockout.tscn"):   # zone 7 (slice-07 v0.2): the boathouse inside, own file
		load("res://art_src/blockout_zone7.gd").new(self).build_street()


## Start building a takeable item: meshes go under Takeables/<name> until take_end(). vps — viewpoints whose panorama
## shows it, cus — close-ups that show it; state — the reveal state of the close-up it lies in ("" = always).
func take_begin(item_id: String, place: String, vps: Array, cus: Array) -> Node3D:
	var n := Node3D.new()
	n.name = "%s@%s" % [item_id, place]
	n.set_meta("item", item_id)
	n.set_meta("place", place)
	n.set_meta("vps", vps)
	n.set_meta("cus", cus)
	_takeables.add_child(n)
	_take_prev = _geo
	_geo = n
	return n


func take_end() -> void:
	_geo = _take_prev


## Patch layers of painted viewpoints (slice-03 5.5): a later state of a room — the clock hands moved, a door ajar,
## the safe open — built under a node shown only for the view key "state:<id>" (render_panos.gd _toggle), so the
## panoramas and close-ups keep the earlier state; art_src/render_patches.gd renders each patch from its viewpoints
## (vps) and close-ups (cus) as a sprite over the panorama (assets/patches, data/world/patch_layers.yaml; the
## conditions — data/world/patches.yaml). rooms — rooms seen only in that state (the library through the door).
var _patch_prev: Array = []


func patch_begin(id: String, vps: Array, cus: Array, rooms: Array = []) -> Node3D:
	var n := Node3D.new()
	n.name = "patch_" + id
	n.set_meta("show_for", ["state:" + id])
	n.set_meta("patch", id)
	n.set_meta("vps", vps)
	n.set_meta("cus", cus)
	n.set_meta("rooms", rooms)
	_geo.add_child(n)
	_patch_prev.append(_geo)
	_geo = n
	return n


## The earlier state that a patch replaces (the closed door, the old hands): hidden for "state:<id>" of each id.
func patch_hide_begin(ids: Array) -> Node3D:
	var n := Node3D.new()
	n.name = "before_" + "_".join(ids)
	n.set_meta("hide_for", ids.map(func(i: String) -> String: return "state:" + i))
	_geo.add_child(n)
	_patch_prev.append(_geo)
	_geo = n
	return n


func patch_end() -> void:
	_geo = _patch_prev.pop_back()


func _node(n: String) -> Node3D:
	var x := Node3D.new()
	x.name = n
	add_child(x)
	return x


# ------------------------------------------------------------------ terrain height

## Ground height. Plateau y = 0 for the estate; road to the station descends south; to the west the
## slope goes down to the lake (water at y = -7). The brow of the slope (x ≈ -12) hides the pier from the alley
## (story-bible 6.2: «с аллеи мостки скрыты склоном и утренним туманом»).
static func h(x: float, z: float) -> float:
	var y := 0.0
	if z > 14.0:
		y -= minf((z - 14.0) * 0.07, 6.0)
	var s := -12.0 - x
	var shore := 21.0 + 3.0 * sin(z / 19.0)
	if s > 0.0:
		if s < shore:
			y += -7.4 * smoothstep(0.0, shore, s)
		else:
			y += -7.4 - minf(3.0, (s - shore) * 0.2)
	return y


func _gp(x: float, z: float, up: float = 0.0) -> Vector3:
	return Vector3(x, h(x, z) + up, z)


# ------------------------------------------------------------------ primitives

func _mat(c: Color, emission: float = 0.0, rough: float = 0.92) -> StandardMaterial3D:
	var key := "%s/%.2f/%.2f" % [c.to_html(), emission, rough]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


## Material with explicit roughness / specular (wet, glossy, glass). alpha < 1 → transparent.
func _mat2(c: Color, rough: float, spec: float = 0.5, emission: float = 0.0, alpha: float = 1.0) -> StandardMaterial3D:
	var key := "%s/%.2f/%.2f/%.2f/%.2f" % [c.to_html(), rough, spec, emission, alpha]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c, alpha)
	m.roughness = rough
	m.metallic_specular = spec
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


func _mesh(mesh: Mesh, xf: Transform3D, c: Color, emission: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = xf
	mi.material_override = _mat(c, emission)
	if _obj != "":
		mi.set_meta("obj_id", _obj)
	(parent if parent else _geo).add_child(mi)
	return mi


## Oriented box with a material (no collision): centre, size, basis.
func obox(center: Vector3, sz: Vector3, b: Basis, m: Material, parent: Node3D = null) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := _mesh(bm, Transform3D(b, center), Color.WHITE, 0.0, parent)
	mi.material_override = m
	return mi


## Art pilot 01: a material with a texture from art_src/models/ (generated + cleaned, loaded from the file — the
## folder is not imported). uv: repeats across the surface (1 = once). Missing file → the plain colour.
func _tex_mat(file: String, tint: Color = Color.WHITE, uv: Vector2 = Vector2.ONE, emission: float = 0.0) -> StandardMaterial3D:
	var key := "tex/%s/%s/%s/%.2f" % [file, tint.to_html(), str(uv), emission]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = 0.95
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://art_src/models/" + file))
	if img != null and not img.is_empty():
		img.generate_mipmaps()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.uv1_scale = Vector3(uv.x, uv.y, 1.0)
	if emission > 0.0:
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission = tint
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


## A flat textured sheet (QuadMesh: the texture once over the face, unlike BoxMesh's 3×2 atlas) facing `b.z`.
func tquad(center: Vector3, w: float, h: float, b: Basis, m: Material) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	var mi := _mesh(qm, Transform3D(b, center), Color.WHITE, 0.0)
	mi.material_override = m
	return mi


## Capsule between two points (arms, sleeves, legs, folded sleeves of the coat).
func capsule(a: Vector3, b: Vector3, r: float, m: Material, parent: Node3D = null) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(a.distance_to(b) + 2.0 * r, 2.0 * r + 0.001)
	cm.radial_segments = 12
	cm.rings = 4
	var up := (b - a).normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var bas := Basis(side, up, side.cross(up))
	var mi := _mesh(cm, Transform3D(bas, (a + b) * 0.5), Color.WHITE, 0.0, parent)
	mi.material_override = m
	return mi


## Flat polygon (world x, z) at height y with a material (puddles, footprints, leaves, damp patches).
func flat_poly(pts: PackedVector2Array, y: float, m: Material, parent: Node3D = null) -> MeshInstance3D:
	var idx := Geometry2D.triangulate_polygon(pts)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for t in range(0, idx.size(), 3):
		var a := pts[idx[t]]
		var b := pts[idx[t + 1]]
		var c := pts[idx[t + 2]]
		var tri3 := [Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y)]
		if (tri3[1] - tri3[0]).cross(tri3[2] - tri3[0]).y > 0.0:
			tri3 = [tri3[0], tri3[2], tri3[1]]
		for v in tri3:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	if _obj != "":
		mi.set_meta("obj_id", _obj)
	(parent if parent else _geo).add_child(mi)
	return mi


## Irregular blob outline (puddles, pits): n points around a centre, radii rx/rz, noise by seed.
## Art pilot 01 (vision round table 01.12, decision 7): a generated model (image-to-3D, art_src/models/*.glb — the
## folder has .gdignore, so the editor never imports it; loaded at run time with GLTFDocument). Scaled to `height` m,
## feet on y = 0, centred on x/z; every material becomes matte paint (no metal, rough), unshaded parts stay lit by
## the scene. Returns null when the file is missing (the caller keeps the blockout figure).
static func load_glb(path: String, height: float) -> Node3D:
	var abs_path := path if path.begins_with("/") else ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(abs_path):
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(abs_path, st) != OK:
		return null
	var scene: Node3D = doc.generate_scene(st)
	var holder := Node3D.new()
	holder.name = "model"
	holder.add_child(scene)
	var meshes: Array = []
	_glb_meshes(scene, meshes)
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in meshes:
		var b: AABB = mi.transform * mi.get_aabb()     # scene root is at the origin
		box = b if first else box.merge(b)
		first = false
		for k in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(k)
			if m is BaseMaterial3D:
				var bm: BaseMaterial3D = (m as BaseMaterial3D).duplicate()
				bm.metallic = 0.0
				bm.roughness = 0.9
				bm.metallic_specular = 0.2
				mi.set_surface_override_material(k, bm)
	if first or box.size.y <= 0.0:
		return null
	var sc := height / box.size.y
	scene.scale = Vector3(sc, sc, sc)
	scene.position = Vector3(-box.get_center().x * sc, -box.position.y * sc, -box.get_center().z * sc)
	return holder


static func _glb_meshes(n: Node, acc: Array) -> void:
	if n is MeshInstance3D:
		acc.append(n)
	for c in n.get_children():
		_glb_meshes(c, acc)


## Art pilot 01 (vision designer 1.1, 1.4): light presets of a viewpoint (Viewpoints/<VP> meta light). "golden" —
## the golden hour: a low warm sun from the south-west (long shadows across the forecourt), the sky from warm at the
## horizon to the cool lake blue, warmer fog. Returns what it changed so light_restore() puts it back.
static func light_apply(scene: Node, preset: String) -> Dictionary:
	var saved := {}
	if preset != "golden" and preset != "painted_alley":
		return saved
	var sun: DirectionalLight3D = scene.get_node("Sun")
	var env: Environment = scene.get_node("WorldEnvironment").environment
	var sm := env.sky.sky_material as ProceduralSkyMaterial
	saved = {"sun": [sun.rotation_degrees, sun.light_color, sun.light_energy, sun.shadow_blur],
		"env": [env.ambient_light_energy, env.fog_light_color, env.fog_density, env.tonemap_exposure],
		"sky": [sm.sky_top_color, sm.sky_horizon_color, sm.ground_horizon_color, sm.sky_curve] if sm else []}
	sun.rotation_degrees = Vector3(-17, -42, 0)
	sun.light_color = Color("#FFC48A")
	sun.light_energy = 1.0
	if preset == "painted_alley":
		# brief 38: the sun as the painted VP-ALLEY-1 has it — low in the east-south-east (walls facing south and
		# east glow, shadows fall to the west), a warmer and stronger sky fill, as in the painting's shade
		sun.rotation_degrees = Vector3(-15, 72, 0)
		sun.light_color = Color("#FFB97A")
		sun.light_energy = 1.15
	sun.shadow_blur = 1.4
	env.ambient_light_energy = 0.62
	env.fog_light_color = Color("#E6CFA6")
	env.fog_density = 0.0038
	env.tonemap_exposure = 0.92
	if sm:
		sm.sky_top_color = Color("#7E9DB2")
		sm.sky_horizon_color = Color("#EBC48E")
		sm.ground_horizon_color = Color("#D8C4A0")
		sm.sky_curve = 0.18
	return saved


static func light_restore(scene: Node, saved: Dictionary) -> void:
	if saved.is_empty():
		return
	var sun: DirectionalLight3D = scene.get_node("Sun")
	var env: Environment = scene.get_node("WorldEnvironment").environment
	sun.rotation_degrees = saved["sun"][0]
	sun.light_color = saved["sun"][1]
	sun.light_energy = saved["sun"][2]
	sun.shadow_blur = saved["sun"][3]
	env.ambient_light_energy = saved["env"][0]
	env.fog_light_color = saved["env"][1]
	env.fog_density = saved["env"][2]
	env.tonemap_exposure = saved["env"][3]
	var sm := env.sky.sky_material as ProceduralSkyMaterial
	if sm and not saved["sky"].is_empty():
		sm.sky_top_color = saved["sky"][0]
		sm.sky_horizon_color = saved["sky"][1]
		sm.ground_horizon_color = saved["sky"][2]
		sm.sky_curve = saved["sky"][3]


static func blob(c: Vector2, rx: float, rz: float, n: int, seed_v: int, rot: float = 0.0) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var out := PackedVector2Array()
	var ph := rng.randf() * TAU
	for i in n:
		var a := TAU * i / n
		var k := 1.0 + 0.16 * sin(a * 3.0 + ph) + rng.randf_range(-0.06, 0.06)
		out.append(c + Vector2(cos(a) * rx * k, sin(a) * rz * k).rotated(rot))
	return out


func _solid(shape: Shape3D, xf: Transform3D) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.transform = xf
	body.add_child(cs)
	_geo.add_child(body)


## Box by centre and size; rot_y in degrees (heading-style: clockwise from above).
func box(center: Vector3, sz: Vector3, c: Color, rot_y: float = 0.0, solid: bool = true, emission: float = 0.0) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = sz
	var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(-rot_y)), center)
	if solid:
		var s := BoxShape3D.new()
		s.size = sz
		_solid(s, xf)
	return _mesh(m, xf, c, emission)


## Vertical cylinder standing on base (centre of the bottom face).
func cyl(base: Vector3, r: float, height: float, c: Color, solid: bool = true, segs: int = 16, r_top: float = -1.0) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r if r_top < 0.0 else r_top
	m.bottom_radius = r
	m.height = height
	m.radial_segments = segs
	m.rings = 1
	var xf := Transform3D(Basis(), base + Vector3(0, height * 0.5, 0))
	if solid:
		var s := CylinderShape3D.new()
		s.radius = r
		s.height = height
		_solid(s, xf)
	return _mesh(m, xf, c)


## Thin disc facing a heading (medallions, clock faces).
func disc(center: Vector3, r: float, thick: float, facing_heading: float, c: Color, emission: float = 0.0) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = thick
	m.radial_segments = 24
	m.rings = 1
	var b := Basis(Vector3.UP, deg_to_rad(-facing_heading)) * Basis(Vector3.RIGHT, deg_to_rad(-90))
	return _mesh(m, Transform3D(b, center), c, emission)


func ellipsoid(center: Vector3, radii: Vector3, c: Color, solid: bool = false) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 14
	m.rings = 8
	var xf := Transform3D(Basis.from_scale(radii * 2.0), center)
	if solid:
		var s := SphereShape3D.new()
		s.radius = minf(radii.x, minf(radii.y, radii.z))
		_solid(s, Transform3D(Basis(), center))
	return _mesh(m, xf, c)


## Gable roof: ridge along Z (north–south) for rot_y 0 (rot_y turns it), base at y0.
func gable(center_base: Vector3, length: float, depth: float, height: float, c: Color, rot_y: float = 0.0) -> void:
	var m := PrismMesh.new()
	m.size = Vector3(depth, height, length)
	var b := Basis(Vector3.UP, deg_to_rad(-rot_y))
	var xf := Transform3D(b, center_base + Vector3(0, height * 0.5, 0))
	_mesh(m, xf, c)
	var s := BoxShape3D.new()
	s.size = Vector3(depth * 0.6, height * 0.6, length)
	_solid(s, xf)


## Hip-ish roof for big blocks: a flattened pyramid (cylinder with 4 segments, rotated 45°).
func hip(center_base: Vector3, sx: float, sz: float, height: float, c: Color) -> void:
	var m := CylinderMesh.new()
	m.bottom_radius = 0.7071
	m.top_radius = 0.18
	m.height = 1.0
	m.radial_segments = 4
	m.rings = 1
	var b := Basis.from_scale(Vector3(sx, height, sz)) * Basis(Vector3.UP, deg_to_rad(45))
	_mesh(m, Transform3D(b, center_base + Vector3(0, height * 0.5, 0)), c)


func anchor(id: String, pos: Vector3, vps: Array, radius: float) -> void:
	var a := Marker3D.new()
	a.name = id.replace(":", "_").replace(">", "_")
	a.position = pos
	a.set_meta("id", id)
	a.set_meta("vps", vps)
	a.set_meta("radius", radius)
	_anchors.add_child(a)


## Transition mark on the ground (id "exit:<from>><to>").
func exit_mark(from_vp: String, to_vp: String, x: float, z: float, up: float = 0.0) -> void:
	anchor("exit:%s>%s" % [from_vp, to_vp], _gp(x, z, up), [from_vp], 0.6)


# ------------------------------------------------------------------ environment

func _environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#8D9CA4")
	sm.sky_horizon_color = Color("#C9CFCD")
	sm.ground_horizon_color = Color("#B8BDB8")
	sm.ground_bottom_color = Color("#6B6F66")
	sm.sky_curve = 0.12
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.95
	env.ambient_light_sky_contribution = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color("#B9C2C2")
	env.fog_light_energy = 1.0
	env.fog_density = 0.0065
	env.fog_sky_affect = 0.55
	env.fog_aerial_perspective = 0.0
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color("#FFF4E6")
	sun.light_energy = 0.6
	sun.shadow_enabled = true
	sun.shadow_blur = 2.5
	sun.directional_shadow_max_distance = 120.0
	sun.rotation_degrees = Vector3(-38, 150, 0)     # overcast morning, sun low in the south-east
	add_child(sun)


# ------------------------------------------------------------------ terrain

func _terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -220.0
	var x1 := 160.0
	var z0 := -230.0
	var z1 := 200.0
	var step := 2.0
	var nx := int((x1 - x0) / step)
	var nz := int((z1 - z0) / step)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var cols := {}
	for i in nx + 1:
		for j in nz + 1:
			var x := x0 + i * step
			var z := z0 + j * step
			var y := h(x, z)
			var n := 0.5 + 0.5 * sin(x * 0.21 + z * 0.13) * cos(z * 0.17 - x * 0.05)
			var c := GRASS.lerp(GRASS_DRY, n * 0.55 + rng.randf() * 0.1)
			if y < -5.6:          # muddy shore, then lake bed
				c = c.lerp(Color("#5B5446"), clampf((-5.6 - y) / 1.2, 0.0, 1.0))
			cols[Vector2i(i, j)] = [Vector3(x, y, z), c]
	for i in nx:
		for j in nz:
			var q := [cols[Vector2i(i, j)], cols[Vector2i(i + 1, j)], cols[Vector2i(i + 1, j + 1)], cols[Vector2i(i, j + 1)]]
			tri(st, q[0], q[1], q[2])
			tri(st, q[0], q[2], q[3])
	st.generate_normals()
	var mesh := st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	var mi := MeshInstance3D.new()
	mi.name = "Terrain"
	mi.mesh = mesh
	mi.material_override = m
	_geo.add_child(mi)
	mi.create_trimesh_collision()
	# far ground ring so the horizon is never empty (fog hides the seam)
	var far := PlaneMesh.new()
	far.size = Vector2(4000, 4000)
	_mesh(far, Transform3D(Basis(), Vector3(2158, -0.6, 0)), Color("#5A6242"))
	# lake
	var wm := PlaneMesh.new()
	wm.size = Vector2(3000, 3000)
	var w := _mesh(wm, Transform3D(Basis(), Vector3(-1520, WATER_Y, 0)), WATER)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = WATER
	wmat.roughness = 0.45
	wmat.metallic_specular = 0.35
	w.material_override = wmat
	var wm2 := PlaneMesh.new()
	wm2.size = Vector2(240, 600)
	var w2 := _mesh(wm2, Transform3D(Basis(), Vector3(-140, WATER_Y, 0)), WATER)
	w2.material_override = wmat


## Adds an upward-facing triangle (Godot front faces are clockwise seen from the front). v = [Vector3, Color].
static func tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	var n: Vector3 = (b[0] - a[0]).cross(c[0] - a[0])
	var order := [a, b, c] if n.y < 0.0 else [a, c, b]
	for v in order:
		st.set_color(v[1].srgb_to_linear())     # compatibility renderer reads vertex colours as linear
		st.add_vertex(v[0])


## Draped strip along a polyline of (x, z) points.
func strip(points: Array, width: float, c: Color, up: float = 0.03, c2: Color = Color(0, 0, 0, 0)) -> void:
	var pts: Array = []
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var n := maxi(1, int(a.distance_to(b) / 0.8))
		for k in n:
			pts.append(a.lerp(b, float(k) / n))
	pts.append(points[-1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(width * 100) + points.size()
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_c := c
	for i in pts.size():
		var p: Vector2 = pts[i]
		var d: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var nrm := Vector2(-d.y, d.x) * width * 0.5
		var l := _gp(p.x + nrm.x, p.y + nrm.y, up)
		var r := _gp(p.x - nrm.x, p.y - nrm.y, up)
		var cc := c if c2.a == 0.0 else c.lerp(c2, rng.randf())
		if i > 0:
			tri(st, [prev_l, prev_c], [r, cc], [prev_r, prev_c])
			tri(st, [prev_l, prev_c], [l, cc], [r, cc])
		prev_l = l
		prev_r = r
		prev_c = cc
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	_geo.add_child(mi)


## Flat polygon patch on the plateau (y = 0 area only).
func patch(poly: PackedVector2Array, c: Color, up: float = 0.025) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in range(0, idx.size(), 3):
		var v: Array = []
		for k in 3:
			var p := poly[idx[t + k]]
			v.append([_gp(p.x, p.y, up), c])
		tri(st, v[0], v[1], v[2])
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	_geo.add_child(mi)


func _ground_paths() -> void:
	# road from the station: comes up from the south along the lake, straight into the gate
	strip([Vector2(-26, 200), Vector2(-14, 120), Vector2(-4, 60), Vector2(0, 30), Vector2(0, 0.5)], 5.2, ROAD, 0.03, ROAD.darkened(0.12))
	# the drive (alley) gate → forecourt
	strip([Vector2(0, 0.5), Vector2(0, -45)], 5.0, GRAVEL, 0.035, GRAVEL.darkened(0.1))
	# forecourt in front of the house (between the wings)
	patch(PackedVector2Array([Vector2(-5.5, -44.5), Vector2(9.0, -44.5), Vector2(9.0, -72), Vector2(-5.5, -72)]), GRAVEL)
	# the fork: gravel path down to the lake (ALLEY-01); at the fork the gravel is a little lighter than the drive,
	# so the place reads as «to be looked at» (designer.md п. 4.1)
	strip(FORK_PATH, 1.7, GRAVEL.darkened(0.04), 0.04, GRAVEL.lightened(0.04))
	# path to the garden gate
	strip([Vector2(2.5, -43.5), Vector2(9, -41.2), Vector2(18, -41.2)], 1.6, GRAVEL)


# ------------------------------------------------------------------ gate, pillars, fence

const PILLAR_X := [-5.4, -1.9, 1.9, 5.4]
const FORK_PATH := [Vector2(-2.0, -45.0), Vector2(-8, -46), Vector2(-13, -45.5), Vector2(-17, -43.5), Vector2(-21, -40),
	Vector2(-24, -36.5), Vector2(-26.6, -33.0)]
# Martha's car: from the gate down the drive, round the fountain on its west side, parked by the west wing
const CAR_ROUTE := [Vector2(0, 6), Vector2(0, -44.0), Vector2(-2.4, -48.4), Vector2(-3.55, -52.3), Vector2(-3.4, -56.5),
	Vector2(-3.3, -59.4)]
const CAR_PORCH := Vector3(-3.3, 0, -61.0)
const CAR_GATE := Vector3(-6.6, 0, 7.2)


func _fence_run(xa: float, xb: float, z: float) -> void:
	var y := 0.0
	box(Vector3((xa + xb) * 0.5, 0.25, z), Vector3(absf(xb - xa), 0.5, 0.35), STONE_DARK)
	box(Vector3((xa + xb) * 0.5, 2.05, z), Vector3(absf(xb - xa), 0.07, 0.07), IRON, 0.0, false)
	box(Vector3((xa + xb) * 0.5, 0.75, z), Vector3(absf(xb - xa), 0.06, 0.06), IRON, 0.0, false)
	var n := int(absf(xb - xa) / 0.22)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bar := BoxMesh.new()
	bar.size = Vector3(0.035, 1.85, 0.035)
	mm.mesh = bar
	mm.instance_count = n
	for i in n:
		var x := xa + (i + 0.5) * (xb - xa) / n
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(x, y + 0.5 + 0.92, z)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _mat(IRON)
	_geo.add_child(mmi)
	# posts every 3 m
	var posts := int(absf(xb - xa) / 3.0)
	for i in posts + 1:
		var x := xa + i * (xb - xa) / maxf(1, posts)
		box(Vector3(x, 1.2, z), Vector3(0.09, 2.4, 0.09), IRON, 0.0, false)


func _gate_and_fence() -> void:
	# four stone pillars with cast-iron medallions (spec 3.2: yaw −40…+40°); signs are drawn by the game
	for i in 4:
		var x: float = PILLAR_X[i]
		box(Vector3(x, 2.0, 0), Vector3(1.1, 4.0, 1.1), STONE)
		box(Vector3(x, 4.1, 0), Vector3(1.35, 0.25, 1.35), STONE_DARK)
		ellipsoid(Vector3(x, 4.45, 0), Vector3(0.35, 0.3, 0.35), STONE_DARK)
		var mc := Vector3(x, 3.15, 0.58)
		disc(mc, 0.5, 0.06, 180.0, IRON)
		disc(mc + Vector3(0, 0, 0.02), 0.44, 0.06, 180.0, Color("#3A3A3A"))
		anchor("medallion_%d" % (i + 1), mc + Vector3(0, 0, 0.05), ["VP-GATE-1"], 0.5)
	# open wrought-iron gate leaves, swung inwards
	for side in [-1, 1]:
		var hinge := Vector3(side * 1.35, 0, -0.1)
		var ang: float = 20.0 if side < 0 else 340.0      # closed: pointing to the middle; open 70° inwards
		var leaf_len := 1.35
		var dirv := Vector3(sin(deg_to_rad(ang)), 0, -cos(deg_to_rad(ang)))
		var heading := ang
		for k in 7:
			var p := hinge + dirv * (leaf_len * (k + 0.5) / 7.0)
			box(p + Vector3(0, 1.3, 0), Vector3(0.04, 2.4, 0.04), IRON, 0.0, false)
		var mid := hinge + dirv * leaf_len * 0.5
		box(mid + Vector3(0, 2.45, 0), Vector3(leaf_len, 0.08, 0.06), IRON, heading - 90.0, false)
		box(mid + Vector3(0, 0.35, 0), Vector3(leaf_len, 0.08, 0.06), IRON, heading - 90.0, false)
	# fence between the pillars and along the road
	_fence_run(-4.85, -2.45, 0)
	_fence_run(2.45, 4.85, 0)
	_fence_run(-28.0, -5.95, 0)
	_fence_run(11.5, 46.0, 0)
	anchor("HS-GATE-PILLARS", Vector3(0, 2.6, 0), ["VP-GATE-1"], 6.2)
	anchor("HS-GATE-ROAD", _gp(0, 24, 0.5), ["VP-GATE-1"], 5.0)
	exit_mark("VP-GATE-1", "VP-ALLEY-1", 0.0, 4.6)


# ------------------------------------------------------------------ gatehouse (exterior + interior)

const GH_X0 := 6.5
const GH_X1 := 11.5
const GH_Z0 := -3.0
const GH_Z1 := 3.5
const GH_WALL := 0.3
const GH_H := 3.0
const GH_DOOR_Z := 1.6
# the key box on the east wall: north of the door line, where art round 8 painted it in pan_gate_n2_day
# (front centre yaw ≈ −18.5°, pitch ≈ −1.5° from VP-GATE-2; the key on its hook at ≈ −19°, +3°)
const GH_KEYBOX := Vector3(GH_X1 - GH_WALL - 0.09, 1.6, GH_DOOR_Z - 0.82)


func _gatehouse() -> void:
	var t := GH_WALL
	var cx := (GH_X0 + GH_X1) * 0.5
	var cz := (GH_Z0 + GH_Z1) * 0.5
	var wx := GH_X1 - GH_X0
	var wz := GH_Z1 - GH_Z0
	# north and east walls (solid)
	box(Vector3(cx, GH_H * 0.5, GH_Z0 + t * 0.5), Vector3(wx, GH_H, t), BRICK)
	box(Vector3(GH_X1 - t * 0.5, GH_H * 0.5, cz), Vector3(t, GH_H, wz), BRICK)
	# west wall with the door (door 1.0 × 2.1 at z = GH_DOOR_Z)
	var dz0 := GH_DOOR_Z - 0.5
	var dz1 := GH_DOOR_Z + 0.5
	box(Vector3(GH_X0 + t * 0.5, GH_H * 0.5, (GH_Z0 + dz0) * 0.5), Vector3(t, GH_H, dz0 - GH_Z0), BRICK)
	box(Vector3(GH_X0 + t * 0.5, GH_H * 0.5, (dz1 + GH_Z1) * 0.5), Vector3(t, GH_H, GH_Z1 - dz1), BRICK)
	box(Vector3(GH_X0 + t * 0.5, (2.1 + GH_H) * 0.5, GH_DOOR_Z), Vector3(t, GH_H - 2.1, 1.0), BRICK)
	# door: closed, walnut, brass code-lock plate (HS-GATE-LOCK)
	box(Vector3(GH_X0 + 0.05, 1.05, GH_DOOR_Z), Vector3(0.08, 2.1, 1.0), WALNUT)
	box(Vector3(GH_X0 - 0.03, 1.12, GH_DOOR_Z - 0.3), Vector3(0.04, 0.34, 0.22), BRASS, 0.0, false, 0.15)
	box(Vector3(GH_X0 + 0.12, 1.05, GH_DOOR_Z), Vector3(0.04, 2.1, 1.0), Color("#4A372A"), 0.0, false)   # inner face
	anchor("HS-GATE-LOCK", Vector3(GH_X0 - 0.06, 1.12, GH_DOOR_Z - 0.3), ["VP-GATE-1"], 0.45)
	box(Vector3(GH_X0 - 0.35, 0.08, GH_DOOR_Z), Vector3(0.6, 0.16, 1.3), STONE_DARK)  # step
	# south wall with a window (outside: closed shutters; inside the inner shutter is open → light)
	var wx0 := 9.2
	var wx1 := 10.6
	box(Vector3((GH_X0 + wx0) * 0.5, GH_H * 0.5, GH_Z1 - t * 0.5), Vector3(wx0 - GH_X0, GH_H, t), BRICK)
	box(Vector3((wx1 + GH_X1) * 0.5, GH_H * 0.5, GH_Z1 - t * 0.5), Vector3(GH_X1 - wx1, GH_H, t), BRICK)
	box(Vector3((wx0 + wx1) * 0.5, 0.5, GH_Z1 - t * 0.5), Vector3(wx1 - wx0, 1.0, t), BRICK)
	box(Vector3((wx0 + wx1) * 0.5, 2.55, GH_Z1 - t * 0.5), Vector3(wx1 - wx0, 0.9, t), BRICK)
	# pane: clear glass, no blown-out glare (playtest 29.11 п. 18); the outer shutters are open — the rain gauge
	# funnel stands right outside, its tube goes in through the frame to the upper pen of the weather recorder
	var pane := box(Vector3((wx0 + wx1) * 0.5, 1.55, GH_Z1 - 0.15), Vector3(wx1 - wx0, 1.1, 0.03), Color("#AFC0C4"), 0.0, true)
	pane.material_override = _mat2(Color("#AFC0C4"), 0.05, 0.9, 0.2, 0.28)
	box(Vector3((wx0 + wx1) * 0.5, 1.55, GH_Z1 - 0.14), Vector3(0.04, 1.1, 0.05), IVORY.darkened(0.25), 0.0, false)   # mullion
	box(Vector3((wx0 + wx1) * 0.5, 1.55, GH_Z1 - 0.14), Vector3(wx1 - wx0, 0.04, 0.05), IVORY.darkened(0.25), 0.0, false)
	for sx in [wx0 - 0.36, wx1 + 0.36]:
		box(Vector3(sx, 1.55, GH_Z1 + 0.05), Vector3(0.7, 1.2, 0.05), MOSS.darkened(0.2), 0.0, false)
	var gauge := Vector3(9.55, 0.0, GH_Z1 + 0.45)
	cyl(gauge, 0.04, 1.05, PLANK.darkened(0.2), false, 8)
	cyl(gauge + Vector3(0, 1.05, 0), 0.09, 0.22, Color("#8E9396"), false, 14)
	cyl(gauge + Vector3(0, 1.27, 0), 0.07, 0.14, Color("#8E9396"), false, 16, 0.2)    # funnel
	capsule(gauge + Vector3(0, 1.12, 0), Vector3(9.55, 1.12, GH_Z1 - 0.05), 0.012, _mat(Color("#2B2A28")))
	# floor, ceiling, roof, chimney
	box(Vector3(cx, 0.03, cz), Vector3(wx - 2 * t, 0.06, wz - 2 * t), PLANK)
	box(Vector3(cx, GH_H - 0.05, cz), Vector3(wx, 0.1, wz), Color("#6A5A48"))
	gable(Vector3(cx, GH_H, cz), wz + 0.6, wx + 0.6, 1.7, SLATE, 0.0)
	box(Vector3(7.4, GH_H + 1.4, 2.6), Vector3(0.5, 1.8, 0.5), BRICK.darkened(0.15))
	# --- interior (VP-GATE-2): facing east from the door; keybox ahead on the east wall
	var ix1 := GH_X1 - t
	var iz0 := GH_Z0 + t
	var iz1 := GH_Z1 - t
	# inner plaster faces (slightly inside the brick so they win)
	box(Vector3(cx, GH_H * 0.5, iz0 + 0.01), Vector3(wx - 2 * t, GH_H, 0.02), PLASTER, 0.0, false)
	box(Vector3(ix1 - 0.01, GH_H * 0.5, cz), Vector3(0.02, GH_H, wz - 2 * t), PLASTER, 0.0, false)
	# keybox: dark oak, glass door, brass dial, white tag on the handle (HS-GATE-KEYBOX)
	var kb := GH_KEYBOX
	box(kb, Vector3(0.16, 0.9, 0.7), WALNUT)
	# glass door: closed in the panorama; open in the reveal close-up of GATE-03 (rework 30.11, spec v2.0-C.1)
	var door_closed := Node3D.new()
	door_closed.set_meta("hide_for", ["state:keybox_open"])
	_geo.add_child(door_closed)
	var g0 := _geo
	_geo = door_closed
	box(kb + Vector3(-0.09, 0.08, 0), Vector3(0.02, 0.6, 0.56), Color("#8FA3A8"), 0.0, false, 0.15)
	_geo = g0
	var door_open := Node3D.new()
	door_open.set_meta("show_for", ["state:keybox_open"])
	_geo.add_child(door_open)
	_geo = door_open
	obox(kb + Vector3(-0.38, 0.08, -0.3), Vector3(0.56, 0.6, 0.02), Basis(Vector3.UP, deg_to_rad(-80.0)), _mat2(Color("#8FA3A8"), 0.05, 0.9, 0.15, 0.4))
	_geo = g0
	disc(kb + Vector3(-0.1, -0.32, 0), 0.09, 0.02, 270.0, BRASS, 0.2)
	box(kb + Vector3(-0.11, -0.05, -0.31), Vector3(0.02, 0.12, 0.07), IVORY, 0.0, false, 0.3)
	# behind the glass: six hooks, one key «Кабинет» with a white tag, pale outlines of the keys taken away
	for q in 6:
		var hz := kb.z - 0.22 + q * 0.088
		cyl(kb + Vector3(-0.084, 0.24, hz - kb.z), 0.008, 0.03, BRASS, false, 6)
		if q == 2:
			continue
		box(kb + Vector3(-0.082, 0.12, hz - kb.z), Vector3(0.004, 0.16, 0.035), PLASTER.lightened(0.15), 0.0, false)
	var key_z := kb.z - 0.22 + 2 * 0.088
	# the key «Кабинет» is a separate layer (taken in GATE-03 → the hook is empty everywhere)
	# zone 1 art r16: the painted box is deeper than this one — its hook No. 3 is on the back board (x 11.17,
	# z 0.657, y 1.835). The key hangs from it upright: ring, shank, bit, a light tag on a string below. The closed
	# glass door here is opaque, so the key is drawn just in front of it, scaled towards the eye of VP-GATE-2: from
	# there it covers exactly the painted hook (the empty hook keeps a pale outline of the same key).
	take_begin("IT-STUDY-KEY", "keybox", ["VP-GATE-2"], ["cu_gate_keybox_open"])
	var k_eye := Vector3(8.55, 1.61, 1.6)
	var k_s := (kb.x - 0.115 - k_eye.x) / (11.17 - k_eye.x)
	var kp := func(y: float, z: float) -> Vector3: return k_eye + (Vector3(11.17, y, z) - k_eye) * k_s
	var kz := 0.657
	var ring := _mesh(TorusMesh.new(), Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5).scaled(Vector3.ONE * k_s), kp.call(1.80, kz)), BRASS)
	(ring.mesh as TorusMesh).inner_radius = 0.011
	(ring.mesh as TorusMesh).outer_radius = 0.02
	ring.material_override = _mat2(BRASS, 0.3, 0.8)
	box(kp.call(1.734, kz), Vector3(0.006, 0.098, 0.011) * k_s, BRASS, 0.0, false)
	box(kp.call(1.697, kz + 0.012), Vector3(0.006, 0.024, 0.014) * k_s, BRASS, 0.0, false)
	box(kp.call(1.716, kz + 0.009), Vector3(0.006, 0.008, 0.009) * k_s, BRASS, 0.0, false)
	box(kp.call(1.674, kz), Vector3(0.003, 0.024, 0.002) * k_s, IVORY.darkened(0.3), 0.0, false)
	box(kp.call(1.636, kz), Vector3(0.004, 0.052, 0.034) * k_s, IVORY, 0.0, false, 0.2)
	take_end()
	# the zone: the front of the painted box (it is drawn bigger than this one; hotspots.yaml hit covers all of it)
	anchor("HS-GATE-KEYBOX", kb + Vector3(-0.1, -0.06, 0), ["VP-GATE-2"], 0.46)
	# lamp over the keybox
	box(Vector3(ix1 - 0.2, 2.25, kb.z), Vector3(0.18, 0.12, 0.18), LAMP, 0.0, false, 3.0)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(ix1 - 0.45, 2.2, kb.z)
	lamp.light_color = LAMP
	lamp.light_energy = 1.6
	lamp.omni_range = 4.5
	_geo.add_child(lamp)
	# table under the window, on the light (spec 5.4 v1.4 п. 1): the weather recorder — bigger than the key box,
	# glass hood with a brass frame, drum with the tape, two pens (the upper one tied by the tube to the funnel
	# outside); the weather log open with a pencil across it. A warm lamp over the table — the zone of attention.
	var tc := Vector3(9.75, 0.0, iz1 - 0.42)
	box(tc + Vector3(0, 0.74, 0), Vector3(1.5, 0.06, 0.72), PLANK.lightened(0.1))
	for lx in [-0.68, 0.68]:
		for lz in [-0.28, 0.28]:
			box(tc + Vector3(lx, 0.36, lz), Vector3(0.06, 0.72, 0.06), PLANK.darkened(0.15), 0.0, false)
	var wr := tc + Vector3(-0.3, 0.77, 0.02)
	box(wr + Vector3(0, 0.04, 0), Vector3(0.7, 0.08, 0.42), WALNUT.lightened(0.05), 0.0, false)            # oak base
	box(wr + Vector3(0.2, 0.15, 0.04), Vector3(0.2, 0.14, 0.2), BRASS, 0.0, false).material_override = _mat2(BRASS, 0.35, 0.8)
	var drum := cyl(wr + Vector3(-0.08, 0.08, 0.0), 0.13, 0.24, IVORY, false, 24)
	drum.material_override = _drum_material(false)
	cyl(wr + Vector3(-0.08, 0.32, 0.0), 0.02, 0.03, BRASS, false, 8)
	cyl(wr + Vector3(0.16, 0.08, -0.06), 0.012, 0.3, BRASS, false, 8)                                       # pen post
	for pz in [[0.27, 0.26], [0.13, 0.22]]:                                                                  # upper longer
		var py: float = pz[0]
		var plen: float = pz[1]
		box(wr + Vector3(0.16 - plen * 0.5, py, -0.06), Vector3(plen, 0.008, 0.008), BRASS, 0.0, false)
		var tip := cyl(wr + Vector3(0.16 - plen + 0.01, py - 0.02, -0.06), 0.008, 0.025, Color("#1d3a7a"), false, 6, 0.002)
		tip.material_override = _mat(Color("#1d3a7a"))
	capsule(wr + Vector3(0.16, 0.27, -0.06), Vector3(9.55, 1.12, GH_Z1 - 0.05), 0.01, _mat(Color("#2B2A28")))   # tube to the gauge
	# glass hood with a brass frame (without the frame a clear hood does not read)
	var hood_c := wr + Vector3(0, 0.08 + 0.2, 0)
	var hs := Vector3(0.66, 0.4, 0.38)
	box(hood_c, hs, Color.WHITE, 0.0, false).material_override = _mat2(Color("#DDE8EA"), 0.04, 0.95, 0.0, 0.14)
	var fr := _mat2(BRASS, 0.3, 0.8)
	for sa in [-0.5, 0.5]:
		for sb in [-0.5, 0.5]:
			obox(hood_c + Vector3(sa * hs.x, 0, sb * hs.z), Vector3(0.018, hs.y, 0.018), Basis(), fr)
			obox(hood_c + Vector3(0, sa * hs.y, sb * hs.z), Vector3(hs.x, 0.018, 0.018), Basis(), fr)
			obox(hood_c + Vector3(sa * hs.x, sb * hs.y, 0), Vector3(0.018, 0.018, hs.z), Basis(), fr)
	ellipsoid(hood_c + Vector3(0, hs.y * 0.5 + 0.03, 0), Vector3(0.03, 0.03, 0.03), BRASS)
	anchor("HS-GATE-WEATHERREC", wr + Vector3(0, 0.25, 0), ["VP-GATE-2"], 0.32)
	# the weather log: an open book, two ruled pages tilted to the spine, dark binding, a pencil across
	var lg := tc + Vector3(0.42, 0.775, -0.02)
	box(lg + Vector3(0, 0.005, 0), Vector3(0.5, 0.012, 0.34), Color("#3A2620"), 0.0, false)
	for sx in [-1.0, 1.0]:
		var pg := obox(lg + Vector3(sx * 0.12, 0.022, 0), Vector3(0.235, 0.014, 0.32), Basis(Vector3.FORWARD, deg_to_rad(sx * 6.0)), _page_material())
		pg.name = "LogPage"
	capsule(lg + Vector3(-0.18, 0.04, 0.1), lg + Vector3(0.12, 0.04, -0.06), 0.006, _mat(Color("#C9A13E")))
	anchor("HS-GATE-WEATHERLOG", lg + Vector3(0, 0.03, 0), ["VP-GATE-2"], 0.28)
	cyl(Vector3(9.25, 0, iz1 - 1.05), 0.17, 0.48, PLANK.darkened(0.15), false)                             # stool
	var over := SpotLight3D.new()
	over.position = tc + Vector3(0, 2.1, -0.1)
	over.rotation_degrees = Vector3(-90, 0, 0)
	over.light_color = LAMP
	over.light_energy = 2.0
	over.spot_angle = 40.0
	over.spot_range = 3.0
	over.shadow_enabled = true
	_geo.add_child(over)
	box(tc + Vector3(0, 2.16, -0.1), Vector3(0.22, 0.08, 0.22), LAMP, 0.0, false, 2.0)
	var win := OmniLight3D.new()
	win.position = Vector3(9.9, 1.7, iz1 - 0.6)
	win.light_color = Color("#DDE6EA")
	win.light_energy = 0.9
	win.omni_range = 3.5
	_geo.add_child(win)
	# wall clock (hard only): not baked into the picture — the game draws it (overlay "wallclock")
	anchor("wallclock", Vector3(8.15, 2.05, iz1 - 0.04), ["VP-GATE-2"], 0.17)
	anchor("HS-GATE-WALLCLOCK", Vector3(8.15, 2.05, iz1 - 0.04), ["VP-GATE-2"], 0.25)
	# stove by the door (furniture: matte and darker than the active things)
	box(Vector3(7.25, 0.45, 2.55), Vector3(0.6, 0.9, 0.6), IRON.lightened(0.02))
	cyl(Vector3(7.25, 0.9, 2.55), 0.07, 2.0, IRON, false)
	# gate recorder on a cabinet by the door (HS-GATE-RECORDER; round 8, director: «другой у двери» — against the
	# west wall left of the door, seen from VP-GATE-2 at ~220°, the door at 180°): a HORIZONTAL drum on two brass
	# stands, one pen, single ticks on its tape — unlike the vertical weather drum; its own sconce above
	var rc := Vector3(GH_X0 + GH_WALL + 0.27, 0, GH_DOOR_Z - 0.5 - 0.5)
	box(rc + Vector3(0, 0.42, 0), Vector3(0.5, 0.84, 0.62), WALNUT.lightened(0.08))
	for sz in [-0.22, 0.22]:
		box(rc + Vector3(0, 0.96, sz), Vector3(0.05, 0.24, 0.03), BRASS, 0.0, false).material_override = _mat2(BRASS, 0.3, 0.8)
	var hdrum := CylinderMesh.new()
	hdrum.top_radius = 0.1
	hdrum.bottom_radius = 0.1
	hdrum.height = 0.4
	hdrum.radial_segments = 24
	var hd := _mesh(hdrum, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90)), rc + Vector3(0, 1.0, 0)), IVORY)
	hd.material_override = _drum_material(true)
	box(rc + Vector3(0.1, 1.13, 0.0), Vector3(0.2, 0.02, 0.02), BRASS, 0.0, false)
	cyl(rc + Vector3(0.0, 1.1, 0.0), 0.008, 0.03, Color("#1d3a7a"), false, 6)
	anchor("HS-GATE-RECORDER", rc + Vector3(0, 1.0, 0), ["VP-GATE-2"], 0.32)
	box(Vector3(GH_X0 + GH_WALL + 0.05, 1.75, rc.z), Vector3(0.08, 0.14, 0.14), LAMP, 0.0, false, 2.0)
	var sconce := OmniLight3D.new()
	sconce.position = Vector3(GH_X0 + GH_WALL + 0.3, 1.7, rc.z)
	sconce.light_color = LAMP
	sconce.light_energy = 0.9
	sconce.omni_range = 1.6
	_geo.add_child(sconce)
	# coat hooks, shelf — a bit of life
	box(Vector3(cx, 1.9, iz0 + 0.12), Vector3(1.4, 0.04, 0.22), PLANK, 0.0, false)
	exit_mark("VP-GATE-1", "VP-GATE-2", 3.1, 6.5)
	anchor("exit:VP-GATE-2>VP-GATE-1", Vector3(GH_X0 + 0.2, 0.9, GH_DOOR_Z), ["VP-GATE-2"], 0.5)


# ------------------------------------------------------------------ trees

func tree(x: float, z: float, height: float, crown: float, leaf: Color, solid: bool = true) -> void:
	var base := _gp(x, z, -0.1)
	cyl(base, 0.22 * height / 8.0 + 0.08, height * 0.65, BARK, solid, 8)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(x * 131.0 + z * 17.0))
	for k in 3:
		var off := Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5)) * crown
		var r := crown * rng.randf_range(0.62, 0.8)
		var c := leaf.lerp(leaf.darkened(0.25), rng.randf())
		ellipsoid(base + Vector3(0, height * 0.62 + k * crown * 0.35, 0) + off, Vector3(r, r * 0.85, r), c, solid and k == 0)


func _alley_trees() -> void:
	var z := -4.5
	var i := 0
	while z > -42.0:
		var leaf := LINDEN if i % 3 != 1 else MAPLE.lightened(0.1)
		tree(-4.6, z, 8.0, 2.3, leaf)
		tree(4.6, z - 1.0, 8.0, 2.3, LINDEN if i % 3 != 2 else MAPLE.lightened(0.1))
		z -= 7.0
		i += 1
	# fallen leaves under the trees
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in 90:
		var px := rng.randf_range(-7.0, 7.0)
		if absf(px) < 2.4:
			px = signf(px) * 2.6 + px * 0.2
		var pz := rng.randf_range(-42.0, -2.0)
		var lc := LINDEN if rng.randf() < 0.65 else MAPLE
		box(_gp(px, pz, 0.03), Vector3(rng.randf_range(0.3, 0.8), 0.01, rng.randf_range(0.3, 0.8)), lc.darkened(0.1), rng.randf() * 90.0, false)


func _trees_around() -> void:
	# old oaks west of the gate (spec 3.2, 270°)
	for p in [Vector2(-10, -4), Vector2(-16, -7), Vector2(-23, -3.5), Vector2(-30, -8), Vector2(-37, -4), Vector2(-13, -14),
			Vector2(-20, -18), Vector2(-27, -16)]:
		tree(p.x, p.y, 10.0, 3.6, OAK_LEAF)
	# maples east of the gatehouse (spec 3.2, 90°)
	for p in [Vector2(14.5, -5), Vector2(19, -3.5), Vector2(24, -7), Vector2(30, -4), Vector2(36, -8), Vector2(17, -12),
			Vector2(26, -15)]:
		tree(p.x, p.y, 8.5, 2.8, MAPLE)
	# outside the fence along the road
	for p in [Vector2(-9, 8), Vector2(9, 12), Vector2(-12, 24), Vector2(12, 28), Vector2(16, 18)]:
		tree(p.x, p.y, 9.0, 3.0, OAK_LEAF.lerp(MAPLE, 0.3))
	# behind the house and along the slope to the lake
	for p in [Vector2(-22, -60), Vector2(-26, -70), Vector2(-18, -86), Vector2(0, -95), Vector2(20, -95), Vector2(28, -70),
			Vector2(32, -50), Vector2(-30, -52), Vector2(-12, -30), Vector2(-20, -26), Vector2(-8, -22), Vector2(-33, -12)]:
		tree(p.x, p.y, 10.0, 3.4, OAK_LEAF if int(p.x) % 2 == 0 else LINDEN.darkened(0.15))
	# shore willows-ish near the pier (keep the view along the pier free)
	for p in [Vector2(-25, -56), Vector2(-34, -45)]:
		tree(p.x, p.y, 7.0, 2.6, MOSS.lightened(0.1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in 70:
		var px := rng.randf_range(10.0, 38.0)
		var pz := rng.randf_range(-16.0, -1.0)
		box(_gp(px, pz, 0.03), Vector3(rng.randf_range(0.3, 0.7), 0.01, rng.randf_range(0.3, 0.7)), MAPLE, rng.randf() * 90.0, false)


# ------------------------------------------------------------------ forecourt, fountain, house

func _forecourt_and_fountain() -> void:
	var f := Vector3(0, 0, -52)
	# basin with 4 bowls around the owl (spec 3.4: owl on a pedestal, 4 bowls)
	cyl(f, 2.6, 0.55, STONE)
	cyl(f + Vector3(0, 0.55, 0), 2.35, 0.02, WATER.darkened(0.15), false, 24)
	cyl(f, 0.42, 1.0, STONE_DARK)
	for k in 4:
		var a := deg_to_rad(45.0 + 90.0 * k)
		var bp := f + Vector3(sin(a), 0, -cos(a)) * 1.5
		cyl(bp, 0.12, 0.85, STONE_DARK, false, 8)
		cyl(bp + Vector3(0, 0.85, 0), 0.24, 0.16, STONE, false, 16, 0.48)
	# the owl: body, head, ear tufts, two pale eyes (one owl per frame — visual-and-ux 1.1)
	ellipsoid(f + Vector3(0, 1.28, 0), Vector3(0.3, 0.36, 0.27), STONE.lightened(0.05), true)
	ellipsoid(f + Vector3(0, 1.72, 0), Vector3(0.24, 0.2, 0.22), STONE.lightened(0.05))
	for sx in [-0.13, 0.13]:
		box(f + Vector3(sx, 1.92, 0), Vector3(0.07, 0.14, 0.06), STONE, sx * 120.0, false)
		disc(f + Vector3(sx * 0.75, 1.74, 0.2), 0.055, 0.02, 180.0, IVORY.darkened(0.1))
	anchor("HS-ALLEY-FOUNTAIN", f + Vector3(0, 0.8, 0), ["VP-ALLEY-1"], 2.6)
	# Martha's car is not baked into the panoramas: it moves by the story (gate → porch), so it is a separate
	# sprite like the figures (People/car_*), see _people_figures()


func _window_row(x0: float, x1: float, z: float, y: float, n: int, facing: float, lit: Array = []) -> void:
	for i in n:
		var x := x0 + (i + 0.5) * (x1 - x0) / n
		var is_lit := i in lit
		var c := LAMP if is_lit else Color("#3B4650")
		var e := 1.6 if is_lit else 0.0
		var off := 0.06 if facing == 180.0 else -0.06
		box(Vector3(x, y, z + off), Vector3(1.0, 1.6, 0.06), IVORY.darkened(0.15), 0.0, false)
		box(Vector3(x, y, z + off * 1.6), Vector3(0.82, 1.42, 0.04), c, 0.0, false, e)


func _window_col(x: float, z0: float, z1: float, y: float, n: int, lit: Array = []) -> void:
	for i in n:
		var z := z0 + (i + 0.5) * (z1 - z0) / n
		var is_lit := i in lit
		var c := LAMP if is_lit else Color("#3B4650")
		box(Vector3(x - 0.06, y, z), Vector3(0.06, 1.6, 1.0), IVORY.darkened(0.15), 0.0, false)
		box(Vector3(x - 0.1, y, z), Vector3(0.04, 1.42, 0.82), c, 0.0, false, 1.6 if is_lit else 0.0)


func _house() -> void:
	# main block: south facade z = -72, front door in the middle (HS-ALLEY-FRONTDOOR)
	box(Vector3(0, 4.5, -78), Vector3(30, 9.0, 12), PLASTER)
	box(Vector3(0, 0.4, -71.9), Vector3(30.4, 0.8, 0.2), STONE_DARK, 0.0, false)
	hip(Vector3(0, 9.0, -78), 31.0, 13.0, 4.0, SLATE)
	box(Vector3(-6, 13.6, -78), Vector3(0.9, 2.0, 0.9), BRICK.darkened(0.1))
	box(Vector3(7, 13.6, -79), Vector3(0.9, 2.0, 0.9), BRICK.darkened(0.1))
	_window_row(-15, -2, -72, 2.6, 5, 180.0, [1])
	_window_row(2, 15, -72, 2.6, 5, 180.0, [])
	_window_row(-15, 15, -72, 6.6, 11, 180.0, [3, 8])
	# porch: steps, two columns, small roof, lantern; walnut double door
	for k in 3:
		box(Vector3(0, 0.15 + k * 0.3, -70.2 + k * 0.5 - 0.5), Vector3(4.0 - k * 0.3, 0.3, 1.0), STONE)
	box(Vector3(0, 0.85, -71.3), Vector3(3.6, 0.1, 1.6), STONE_DARK, 0.0, false)
	for sx in [-1.6, 1.6]:
		cyl(Vector3(sx, 0.9, -70.6), 0.16, 2.9, IVORY.darkened(0.1), true, 10)
	box(Vector3(0, 3.9, -71.1), Vector3(4.0, 0.25, 2.0), SLATE)
	box(Vector3(0, 2.15, -71.93), Vector3(1.6, 2.6, 0.12), WALNUT)
	box(Vector3(0, 2.15, -71.86), Vector3(0.04, 2.5, 0.04), Color("#2A1E17"), 0.0, false)
	anchor("HS-ALLEY-FRONTDOOR", Vector3(0, 2.1, -71.8), ["VP-ALLEY-1"], 0.9)
	box(Vector3(0, 3.6, -71.7), Vector3(0.24, 0.34, 0.24), LAMP, 0.0, false, 2.2)
	var porch_lamp := OmniLight3D.new()
	porch_lamp.position = Vector3(0, 3.3, -71.0)
	porch_lamp.light_color = LAMP
	porch_lamp.light_energy = 1.2
	porch_lamp.omni_range = 4.0
	_geo.add_child(porch_lamp)
	# west (service) wing projects south; its SE corner has the downpipe and the rain barrel
	box(Vector3(-10.25, 3.5, -62.5), Vector3(9.5, 7.0, 19.0), PLASTER.darkened(0.05))
	gable(Vector3(-10.25, 7.0, -62.5), 19.6, 10.1, 7.0, SLATE, 0.0)          # r37: 54° roof, the east slope shows from the alley
	box(Vector3(-10.25, 14.0, -57.45), Vector3(1.0, 3.0, 0.9), BRICK, 0.0, false)  # r37: chimney on the ridge, 4.5 m behind the gable
	_window_col(-5.5, -70, -54, 2.4, 4, [1])
	_window_row(-14.5, -6, -53.0, 2.4, 3, 180.0, [])
	# downpipe + overflowing barrel (HS-ALLEY-BARREL)
	cyl(Vector3(-5.35, 0.9, -53.15), 0.06, 6.1, STONE_DARK.darkened(0.2), false, 8)
	var bar := Vector3(-4.95, 0, -52.55)
	cyl(bar, 0.4, 0.92, PLANK.darkened(0.1), true, 14)
	for q in 12:                                   # staves
		var a := TAU * q / 12.0
		obox(bar + Vector3(cos(a) * 0.405, 0.46, sin(a) * 0.405), Vector3(0.2, 0.92, 0.03),
			Basis(Vector3.UP, -a + PI * 0.5), _mat2(PLANK.darkened(0.12 + 0.06 * (q % 2)), 0.45, 0.5))
	for ry in [0.15, 0.78]:
		torus_at(bar + Vector3(0, ry, 0), 0.4, 0.44, _mat2(IRON, 0.4, 0.6))
	cyl(bar + Vector3(0, 0.915, 0), 0.4, 0.012, WATER.lightened(0.25), false, 18).material_override = _mat2(WATER.lightened(0.3), 0.03, 1.0)
	for q in 3:                                    # overflow: thin streams down the side
		var a := 2.2 + q * 0.35
		var top := bar + Vector3(cos(a) * 0.44, 0.92, sin(a) * 0.44)
		capsule(top, top + Vector3(cos(a) * 0.03, -0.9, sin(a) * 0.03), 0.008, _mat2(Color("#C6D6DA"), 0.03, 1.0, 0.1, 0.55))
	flat_poly(blob(Vector2(bar.x, bar.z), 1.0, 0.85, 18, 77), 0.012, _mat2(GRAVEL_DARK.darkened(0.35), 0.1, 0.9))   # wet ground
	anchor("HS-ALLEY-BARREL", bar + Vector3(0, 0.55, 0), ["VP-ALLEY-1"], 0.55)
	# east wing (Tarn's study) projects south along the forecourt
	# r33 (owner v9: «нормальная дверь, стена и крыльцо»): one stone building like the tower — plinth, string course,
	# cornice and fascia under a hipped roof with 0.3 m eaves, quoins on the free corners, downpipe at the SW corner,
	# one glass double door (study floor F 0.85, blockout_house.gd) on a stone porch with cheeks; no ground-floor
	# windows on the study front (inside the study there are none), three windows upstairs
	var wing_stone := STONE.darkened(0.05)
	box(Vector3(13, 3.75, -64), Vector3(8, 7.5, 40), wing_stone)
	# r25 (D2/D3): wing roof ridge 12.2 m, hipped south end = gable to the ridge end + square pyramid there
	gable(Vector3(13, 7.5, -66.175), 36.25, 8.6, 4.7, SLATE, 0.0)
	var wing_hip := CylinderMesh.new()
	wing_hip.bottom_radius = 0.7071
	wing_hip.top_radius = 0.0
	wing_hip.height = 1.0
	wing_hip.radial_segments = 4
	wing_hip.rings = 1
	_mesh(wing_hip, Transform3D(Basis.from_scale(Vector3(8.6, 4.7, 8.6)) * Basis(Vector3.UP, deg_to_rad(45)), Vector3(13, 9.85, -48.05)), SLATE)
	# fascia board along the eaves, stone cornice under it, string course between the floors, plinth
	box(Vector3(8.72, 7.44, -64.0), Vector3(0.06, 0.2, 40.6), SLATE.darkened(0.3), 0.0, false)
	box(Vector3(13, 7.44, -43.72), Vector3(8.6, 0.2, 0.06), SLATE.darkened(0.3), 0.0, false)
	box(Vector3(8.92, 7.3, -64.08), Vector3(0.16, 0.26, 40.16), wing_stone.lightened(0.06), 0.0, false)
	box(Vector3(13, 7.3, -43.92), Vector3(8.16, 0.26, 0.16), wing_stone.lightened(0.06), 0.0, false)
	box(Vector3(8.95, 3.95, -64.05), Vector3(0.1, 0.18, 40.1), wing_stone.lightened(0.04), 0.0, false)
	box(Vector3(13, 3.95, -43.95), Vector3(8.1, 0.18, 0.1), wing_stone.lightened(0.04), 0.0, false)
	box(Vector3(8.96, 0.3, -64.04), Vector3(0.08, 0.6, 40.08), STONE_DARK, 0.0, false)
	box(Vector3(13, 0.3, -43.96), Vector3(8.08, 0.6, 0.08), STONE_DARK, 0.0, false)
	# quoins on the free corners (SW, SE): long and short stones in turn
	for k in 19:
		var qy := 0.6 + 0.35 * k + 0.175
		if qy > 7.15:
			break
		var lw := 0.55 if k % 2 == 0 else 0.32
		var ls := 0.32 if k % 2 == 0 else 0.55
		for cx in [9.0, 17.0]:
			var sgn := -1.0 if cx == 9.0 else 1.0
			box(Vector3(cx + sgn * 0.02, qy, -44.0 - lw * 0.5), Vector3(0.04, 0.31, lw), wing_stone.lightened(0.1), 0.0, false)
			box(Vector3(cx - sgn * ls * 0.5, qy, -43.98), Vector3(ls, 0.31, 0.04), wing_stone.lightened(0.1), 0.0, false)
	# downpipe at the SW corner, with a hopper under the eaves
	cyl(Vector3(8.86, 0.0, -44.22), 0.05, 7.25, IRON, false, 8)
	box(Vector3(8.84, 7.1, -44.22), Vector3(0.18, 0.2, 0.2), IRON, 0.0, false)
	# upstairs windows: the corridor row to the north, three over the study
	_window_col(9.0, -70, -57, 5.8, 3, [])
	for wz in [-50.0, -47.3, -45.2]:
		box(Vector3(8.94, 5.2, wz), Vector3(0.06, 1.6, 0.95), IVORY.darkened(0.15), 0.0, false)
		box(Vector3(8.9, 5.2, wz), Vector3(0.04, 1.42, 0.78), Color("#3B4650"), 0.0, false)
		box(Vector3(8.93, 4.36, wz), Vector3(0.12, 0.08, 1.1), wing_stone.lightened(0.06), 0.0, false)
	_window_col(9.0, -70, -57, 2.5, 3, [0])
	# study terrace porch: landing at the study floor (0.85), four steps down to the drive, stone cheeks both sides
	# glass double door (HS-ALLEY-TERRACE): white frame, glass, centre mullion; stone surround and lintel
	box(Vector3(8.3, 0.425, -47.3), Vector3(1.4, 0.85, 2.5), STONE)
	for k in 3:
		var top := 0.85 - 0.2125 * (k + 1)
		box(Vector3(7.6 - 0.35 * k - 0.175, top * 0.5, -47.3), Vector3(0.35, top, 2.5), STONE)
	for zz in [-48.65, -45.95]:
		box(Vector3(8.3, 0.55, zz), Vector3(1.4, 1.1, 0.2), wing_stone)
		for k in 3:
			var ch := 0.85 - 0.2125 * (k + 1) + 0.25
			box(Vector3(7.6 - 0.35 * k - 0.175, ch * 0.5, zz), Vector3(0.35, ch, 0.2), wing_stone)
		box(Vector3(8.3, 1.13, zz), Vector3(1.46, 0.06, 0.26), wing_stone.lightened(0.08), 0.0, false)
	box(Vector3(8.97, 1.85, -47.3), Vector3(0.05, 2.2, 1.95), wing_stone.lightened(0.1), 0.0, false)
	box(Vector3(8.95, 3.1, -47.3), Vector3(0.1, 0.3, 2.1), wing_stone.lightened(0.1), 0.0, false)
	box(Vector3(8.95, 1.825, -47.3), Vector3(0.06, 1.95, 1.6), IVORY, 0.0, false)
	box(Vector3(8.92, 1.825, -47.3), Vector3(0.04, 1.75, 1.42), Color("#9FB3B8"), 0.0, false, 0.35)
	box(Vector3(8.9, 1.825, -47.3), Vector3(0.04, 1.95, 0.06), IVORY.darkened(0.1), 0.0, false)
	anchor("HS-ALLEY-TERRACE", Vector3(8.85, 1.6, -47.3), ["VP-ALLEY-1"], 0.8)
	# wall lantern beside the door
	box(Vector3(8.9, 2.55, -45.95), Vector3(0.16, 0.3, 0.16), LAMP.darkened(0.3), 0.0, false)
	# clock tower attached to the east wing (door without a handle; dial high and dark — not readable)
	box(Vector3(7.75, 12.0, -53.75), Vector3(4.5, 24.0, 4.5), STONE.darkened(0.05))
	box(Vector3(7.75, 24.3, -53.75), Vector3(5.0, 0.6, 5.0), STONE_DARK)
	hip(Vector3(7.75, 24.6, -53.75), 5.0, 5.0, 4.0, SLATE.darkened(0.1))
	disc(Vector3(7.75, 19.5, -51.45), 1.4, 0.08, 180.0, Color("#5A5245"))
	disc(Vector3(7.75, 19.5, -51.4), 1.2, 0.04, 180.0, Color("#6E6556"))
	box(Vector3(7.75, 1.2, -51.47), Vector3(1.1, 2.4, 0.08), WALNUT.darkened(0.1))
	box(Vector3(7.75, 2.55, -51.48), Vector3(1.5, 0.25, 0.1), STONE_DARK, 0.0, false)
	anchor("HS-ALLEY-TOWERDOOR", Vector3(7.75, 1.2, -51.4), ["VP-ALLEY-1"], 0.7)
	anchor("tower_dial", Vector3(7.75, 19.5, -51.4), [], 1.4)


func _garden_gate() -> void:
	# hedge with a wrought garden gate east of the forecourt (HS-ALLEY-GARDENGATE, boundary)
	for zz in [-43.0, -39.3]:
		box(Vector3(24, 0.85, zz), Vector3(22, 1.7, 1.1), HEDGE)
	box(Vector3(17.5, 0.85, -36), Vector3(1.1, 1.7, 6), HEDGE)
	box(Vector3(17.5, 0.85, -46.5), Vector3(1.1, 1.7, 6), HEDGE)
	for zz in [-42.2, -40.1]:
		box(Vector3(13.0, 1.0, zz), Vector3(0.45, 2.0, 0.45), STONE)
	for k in 8:
		box(Vector3(13.0, 0.95, -41.95 + k * 0.23), Vector3(0.03, 1.7, 0.03), IRON, 0.0, false)
	box(Vector3(13.0, 1.75, -41.15), Vector3(0.05, 0.06, 1.65), IRON, 0.0, false)
	anchor("HS-ALLEY-GARDENGATE", Vector3(13.0, 1.0, -41.15), ["VP-ALLEY-1"], 1.0)
	exit_mark("VP-ALLEY-1", "VP-GATE-1", 0.0, -40.8)
	exit_mark("VP-ALLEY-1", "VP-ALLEY-2", -4.1, -46.0)


# ------------------------------------------------------------------ lake, pier, boathouse

const PIER_P0 := Vector2(-26.5, -33.0)
const PIER_HEADING := 240.0
const PIER_LEN := 13.0                           # owner (04.12): was 22 — the boathouse a few steps behind VP-PIER-1
const PIER_W := 1.9
const DECK_Y := -6.3


func _pier_pt(t: float, side: float = 0.0) -> Vector3:
	var a := deg_to_rad(PIER_HEADING)
	var f := Vector2(sin(a), -cos(a))
	var r := Vector2(cos(a), sin(a))      # right of the heading
	var p := PIER_P0 + f * t + r * side
	return Vector3(p.x, DECK_Y, p.y)


## Point on the pier frame: t along the pier from the shore end, s to the right, up above the deck.
func _pl(t: float, s: float, up: float = 0.0) -> Vector3:
	return _pier_pt(t, s) + Vector3(0, up, 0)


func _pier_basis(extra_rot: float = 0.0) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(-(PIER_HEADING + extra_rot)))


## Flat polygon given in pier coordinates (t, s) at a height above the deck.
func _pier_poly(ts: PackedVector2Array, up: float, m: Material) -> MeshInstance3D:
	var w := PackedVector2Array()
	for p in ts:
		var q := _pl(p.x, p.y)
		w.append(Vector2(q.x, q.z))
	return flat_poly(w, DECK_Y + up, m)


# the pier end (spec 5.2 v1.4, camera CAM-PIER-01): a small net hut beside the last metres of the pier, its eave
# over the deck (dry strip — the «сухо» reference, hard: eave_dry), the gutter and a full bucket, a wet oilskin on
# the hut wall, a fogged storm lantern on a bollard, a sou'wester on a bollard (hard), the pale coat with the hat
# owner (04.12): the pier cut from 22 m to 13 m at the shore side — everything from the VP to the end (hut, gutter,
# bucket, oilskin, coat, buoy, rod, coil, gull) moved 9 m to the shore with the VP, the same distances from the VP
const HUT_T0 := 10.55
const HUT_T1 := 13.0
const HUT_S0 := -2.25
const HUT_S1 := -0.95
const EAVE_S := -0.55
const COAT_T := 11.05
const COAT_S := 0.3
const COAT_LAYER_K := Vector3(1.5, 1.2, 1.2)      # scale of the coat LAYER in its own axes (x across, y up, z along)
const PIER_VP_T := 6.5                           # VP-PIER-1: half way along the pier, 4.5 m before the hut
# the boathouse by the shore end, on the left of the pier (pier frame t, s): its gable front with the padlocked door
# faces the lake end — from VP-PIER-1 turned round it is 3.5 m behind, the door seen nearly face on (owner 04.12)
const SHED_T0 := -0.5
const SHED_T1 := 3.0                             # front wall (doors), facing the VP
const SHED_S0 := -5.15
const SHED_S1 := -1.15                           # side wall along the pier deck
const SHED_DOOR_S := -1.85                       # the padlocked door, next to the pier
const LANDING_T1 := 4.2                          # a deck landing from the pier to that door (no left railing there)


func _lake_and_pier() -> void:
	var pb := _pier_basis()
	var wet := _mat2(Color("#2A2018"), 0.2, 0.8)
	var wet2 := _mat2(Color("#241B14"), 0.2, 0.85)
	var dry := _mat2(PLANK.lightened(0.06), 1.0, 0.05)
	# water film in the gaps between the planks (glossy, a little sky in it)
	obox(_pl(PIER_LEN * 0.5, 0.0, -0.045), Vector3(PIER_W - 0.02, 0.03, PIER_LEN), pb, _mat2(Color("#3B4A50"), 0.08, 0.9))
	# planks across the pier, 0.14 m with 1.2 cm gaps; under the hut eave a dry segment
	var t := 0.0
	var k := 0
	while t + 0.14 <= PIER_LEN + 0.001:
		var tc := t + 0.07
		var m: Material = wet if k % 3 != 1 else wet2
		_obj = "boards"
		if tc > HUT_T0 and tc < HUT_T1:
			var w1 := PIER_W * 0.5 - EAVE_S
			obox(_pl(tc, EAVE_S + w1 * 0.5, -0.015), Vector3(w1 - 0.004, 0.05, 0.14), pb, m)
			_obj = "eave_dry"
			var w2 := EAVE_S - (-PIER_W * 0.5)
			obox(_pl(tc, -PIER_W * 0.5 + w2 * 0.5, -0.015), Vector3(w2, 0.05, 0.14), pb, dry)
		else:
			obox(_pl(tc, 0.0, -0.015), Vector3(PIER_W, 0.05, 0.14), pb, m)
		_obj = ""
		t += 0.152
		k += 1
	var deck_body := StaticBody3D.new()
	var dcs := CollisionShape3D.new()
	var dsh := BoxShape3D.new()
	dsh.size = Vector3(PIER_W, 0.1, PIER_LEN)
	dcs.shape = dsh
	deck_body.transform = Transform3D(pb, _pl(PIER_LEN * 0.5, 0.0, -0.05))
	deck_body.add_child(dcs)
	_geo.add_child(deck_body)
	# piles and railings, counted from the far end (the left railing stops at the hut and starts after the boathouse
	# landing; a right post at the shore end)
	var posts: Array = [[0.0, PIER_W * 0.5 - 0.08]]
	t = PIER_LEN
	while t >= -0.01:
		for side in [-PIER_W * 0.5 + 0.08, PIER_W * 0.5 - 0.08]:
			if side < 0.0 and (t > HUT_T0 - 1.2 or t < LANDING_T1 + 0.1):
				continue
			if side > 0.0 and absf(t - (COAT_T - 0.8)) < 1.0:
				continue                     # keep the close-up frame clear (CAM-PIER-01)
			posts.append([t, side])
		t -= 2.75
	for ps in posts:
		var p := _pier_pt(ps[0], ps[1])
		cyl(Vector3(p.x, WATER_Y - 2.5, p.z), 0.11, 2.5 + (DECK_Y - WATER_Y) + 0.95, PLANK.darkened(0.25), false, 8)
	box(_pl(PIER_LEN * 0.5, PIER_W * 0.5 - 0.08, 0.95), Vector3(0.08, 0.08, PIER_LEN), PLANK.darkened(0.15), PIER_HEADING, false)
	var lr0 := LANDING_T1 + 0.1
	box(_pl((lr0 + HUT_T0 - 1.2) * 0.5, -PIER_W * 0.5 + 0.08, 0.95), Vector3(0.08, 0.08, HUT_T0 - 1.2 - lr0), PLANK.darkened(0.15), PIER_HEADING, false)
	# the landing from the pier deck to the boathouse door
	var lw := SHED_DOOR_S - 0.75 + PIER_W * 0.5
	obox(_pl((SHED_T1 + LANDING_T1) * 0.5, -PIER_W * 0.5 + lw * 0.5, -0.015), Vector3(absf(lw), 0.05, LANDING_T1 - SHED_T1), pb, wet)
	_pier_hut(pb)
	# the coat and hat (PIER-01) must read at once (owner): over the painted panoramas they are not in the painting
	# but a layer the engine draws (MARK-PIER-COAT), lit by IC-Light like the figures; the close-ups keep them
	var keep_geo := _geo
	var coat_n := Node3D.new()
	coat_n.name = "pier_coat_marks"
	coat_n.set_meta("hide_for", PAINTED_VPS)
	_geo.add_child(coat_n)
	_geo = coat_n
	_pier_coat()
	_geo = keep_geo
	var coat_take := take_begin("MARK-PIER-COAT", "pier", ["VP-PIER-1"], [])
	_pier_coat()
	take_end()
	# zone 1 round 8 (director): the coat lies by the hut, beside the gutter and the bucket, as in the close-up
	# PIER-01 («в конце мостков — пальто»); from VP-PIER-1 (4.5 m before it) it reads large — scaled in place
	var c0 := _pl(COAT_T, COAT_S)
	var cb := _pier_basis(15.0)
	coat_take.transform = Transform3D(cb * Basis.from_scale(COAT_LAYER_K) * cb.inverse(), c0) * Transform3D(Basis(), -c0)
	_pier_wet_things(pb)
	# gull on the last pile (animation in the panorama, not a thing of the puzzle)
	var pile := _pier_pt(PIER_LEN, PIER_W * 0.5 - 0.08)
	ellipsoid(pile + Vector3(0, 1.1, 0), Vector3(0.12, 0.1, 0.22), IVORY)
	# panorama-only things (spec 3.5 v1.4): lifebuoy on a left railing post, fishing rod along the right railing
	var buoy := _pl(PIER_VP_T + 2.6, -PIER_W * 0.5 - 0.04, 0.72)   # round 8: on the left railing ahead of the VP
	var tor := TorusMesh.new()
	tor.inner_radius = 0.17
	tor.outer_radius = 0.29
	tor.rings = 24
	var bb := pb * Basis(Vector3.FORWARD, deg_to_rad(90))
	_mesh(tor, Transform3D(bb, buoy), IVORY.darkened(0.05))
	for q in 4:
		var a := TAU * q / 4.0 + 0.4
		var seg := buoy + pb * Vector3(0, cos(a) * 0.23, -sin(a) * 0.23)
		obox(seg, Vector3(0.07, 0.11, 0.11), pb * Basis(Vector3.RIGHT, -a), _mat(MAPLE.lightened(0.1)))
	anchor("HS-PIER-LIFEBUOY", buoy, ["VP-PIER-1"], 0.32)
	# round 8: the rod lies along the right railing between the VP and the coat, butt near, tip up on the railing
	var rod_a := _pl(PIER_VP_T + 0.9, PIER_W * 0.5 - 0.2, 0.05)
	var rod_b := _pl(PIER_VP_T + 3.3, PIER_W * 0.5 - 0.05, 1.0)
	capsule(rod_a, rod_b, 0.018, _mat(Color("#8A6A3E")))
	cyl(_pl(PIER_VP_T + 1.3, PIER_W * 0.5 - 0.22, 0.12), 0.07, 0.07, Color("#555A5E"), false, 12)
	anchor("HS-PIER-ROD", _pl(PIER_VP_T + 2.5, PIER_W * 0.5 - 0.12, 0.6), ["VP-PIER-1"], 0.4)
	cyl(_pl(PIER_VP_T + 1.0, -0.5, 0.0) + Vector3(0, 0.03, 0), 0.22, 0.08, Color("#8C7B5A"), false, 14)   # rope coil
	anchor("HS-PIER-SCENE", _pl(HUT_T0 + 0.6, -0.4, 0.6), ["VP-PIER-1"], 1.6)   # round 8: the pier end with the hut
	anchor("pier_coat", _pl(COAT_T, COAT_S, 0.2), ["VP-PATH-1", "VP-PIER-1"], 0.4)
	# boathouse at the shore end, left of the pier, on piles (the back on the bank): gable front with the padlocked
	# door (HS-PIER-SHED, next to the pier, the landing before it) and the wide water door, facing the lake end
	var stc := (SHED_T0 + SHED_T1) * 0.5
	var ssc := (SHED_S0 + SHED_S1) * 0.5
	var sl := SHED_T1 - SHED_T0
	var sw := SHED_S1 - SHED_S0
	var floor := box(_pl(stc, ssc, -0.15), Vector3(sw + 0.3, 0.1, sl + 0.3), PLANK.darkened(0.2), PIER_HEADING)
	floor.name = "ShedFloor"
	for q in 4:
		var sp := _pl(SHED_T0 + (q / 2) * sl, SHED_S0 + (q % 2) * sw)
		cyl(Vector3(sp.x, WATER_Y - 2.0, sp.z), 0.13, 2.6, PLANK.darkened(0.3), false, 8)
	box(_pl(stc, ssc, 1.25), Vector3(sw, 2.8, sl), Color("#5A4636"), PIER_HEADING)
	gable(_pl(stc, ssc, 2.65), sl + 0.6, sw + 0.6, 1.6, SLATE.darkened(0.05), PIER_HEADING)
	box(_pl(SHED_T1 + 0.03, (SHED_S0 + SHED_DOOR_S) * 0.5 - 0.3, 1.0), Vector3(2.1, 2.0, 0.06), Color("#3A2D22"), PIER_HEADING, false)   # wide water door
	box(_pl(SHED_T1 + 0.03, SHED_DOOR_S, 0.95), Vector3(1.0, 2.0, 0.06), Color("#4A3829"), PIER_HEADING, false)
	box(_pl(SHED_T1 + 0.08, SHED_DOOR_S + 0.32, 0.9), Vector3(0.1, 0.14, 0.05), BRASS, PIER_HEADING, false, 0.2)
	anchor("HS-PIER-SHED", _pl(SHED_T1 + 0.11, SHED_DOOR_S + 0.32, 0.9), ["VP-PIER-1"], 0.45)
	box(_pl(stc, SHED_S1 + 0.25, 2.62), Vector3(0.14, 0.1, sl + 0.7), STONE_DARK, PIER_HEADING, false)   # gutter of the boathouse
	# path steps down to the pier head
	exit_mark("VP-PIER-1", "VP-PATH-1", -24.9, -35.4)
	var deck := _pier_pt(LANDING_T1 + 0.5)          # on the deck just past the boathouse (not on its wall)
	anchor("exit:VP-PATH-1>VP-PIER-1", deck + Vector3(0, 0.1, 0), ["VP-PATH-1"], 0.6)
	exit_mark("VP-PATH-1", "VP-ALLEY-2", -13.4, -45.4)
	# far shore
	for q in 9:
		var a := deg_to_rad(200.0 + q * 22.0)
		var p := Vector3(-260 + 170.0 * sin(a), -9.0, 60.0 * q - 220.0)
		ellipsoid(p, Vector3(90, 22 + 6 * (q % 3), 70), Color("#55604E"))


func _pier_hut(pb: Basis) -> void:
	var tw := HUT_T1 - HUT_T0
	var sw := HUT_S1 - HUT_S0
	var tc := (HUT_T0 + HUT_T1) * 0.5
	var sc := (HUT_S0 + HUT_S1) * 0.5
	var wall := _mat2(Color("#4C3B2D"), 0.35, 0.6)          # weathered boards, wet
	obox(_pl(tc, sc, -0.05), Vector3(sw + 0.1, 0.1, tw + 0.1), pb, _mat2(Color("#3E3127"), 0.25, 0.8))   # its own deck
	obox(_pl(tc, sc, 0.92), Vector3(sw, 1.84, tw), pb, wall)
	var hb := StaticBody3D.new()
	var hcs := CollisionShape3D.new()
	var hsh := BoxShape3D.new()
	hsh.size = Vector3(sw, 1.84, tw)
	hcs.shape = hsh
	hb.transform = Transform3D(pb, _pl(tc, sc, 0.92))
	hb.add_child(hcs)
	_geo.add_child(hb)
	for q in 6:                                                  # vertical battens on the side facing the pier
		obox(_pl(HUT_T0 + 0.2 + q * (tw - 0.4) / 5.0, HUT_S1 + 0.012, 0.92), Vector3(0.025, 1.84, 0.06), pb, _mat2(Color("#3A2C21"), 0.35, 0.6))
	obox(_pl(HUT_T0 + 1.1, HUT_S1 + 0.01, 0.95), Vector3(0.02, 1.5, 0.7), pb, _mat(Color("#2E241B")))     # door
	# sloping roof: high at the back, eave over the pier deck (s = EAVE_S)
	var rw := EAVE_S - (HUT_S0 - 0.15)
	var roof_basis := pb * Basis(Vector3.FORWARD, deg_to_rad(-12.0))
	obox(_pl(HUT_T0 + tw * 0.5, (HUT_S0 - 0.15 + EAVE_S) * 0.5, 1.98), Vector3(rw, 0.05, tw + 0.3), roof_basis, _mat2(SLATE, 0.3, 0.7))
	# gutter along the eave and a downpipe at the front end into the bucket
	var gut := _mat2(Color("#6F7477"), 0.3, 0.7)
	obox(_pl(HUT_T0 + tw * 0.5 - 0.05, EAVE_S + 0.03, 1.74), Vector3(0.08, 0.07, tw + 0.25), pb, gut)
	capsule(_pl(HUT_T1 - 0.3, EAVE_S + 0.03, 1.74), _pl(HUT_T1 - 0.3, EAVE_S + 0.03, 0.42), 0.03, gut)
	# full bucket under the downpipe; water to the brim, trembling drips (fx), a dark overflow patch around it
	var bk := _pl(HUT_T1 - 0.3, EAVE_S + 0.03, 0.0)
	_obj = "bucket"
	cyl(bk, 0.17, 0.32, Color("#55595C"), false, 16, 0.2).material_override = _mat2(Color("#4F5356"), 0.5, 0.5)
	var wd := cyl(bk + Vector3(0, 0.318, 0), 0.195, 0.006, Color("#9DB0B6"), false, 18)
	wd.material_override = _mat2(Color("#9DB0B6"), 0.04, 1.0)
	torus_at(bk + Vector3(0, 0.32, 0), 0.19, 0.205, _mat2(Color("#5C6064"), 0.3, 0.7))
	_obj = ""
	flat_poly(blob(Vector2(bk.x, bk.z), 0.34, 0.3, 16, 31), DECK_Y + 0.013, _mat2(Color("#2A2019"), 0.08, 0.9))
	# lantern on a short bollard by the hut corner: milky fogged glass, no drops (decoy «туман»)
	var bl := _pl(HUT_T0 + 1.35, HUT_S1 + 0.2, 0.0)
	bl.y -= 0.17
	cyl(bl + Vector3(0, 0.17, 0), 0.09, 0.25, PLANK.darkened(0.3), false, 10)
	_obj = "lamp_post"
	cyl(bl + Vector3(0, 0.42, 0), 0.085, 0.03, IRON, false, 12)
	var glass := cyl(bl + Vector3(0, 0.45, 0), 0.07, 0.17, Color("#D9D6C4"), false, 14)
	glass.material_override = _mat2(Color("#DCD8C6"), 0.9, 0.1, 0.25)
	cyl(bl + Vector3(0, 0.62, 0), 0.08, 0.04, IRON, false, 12)
	torus_at(bl + Vector3(0, 0.72, 0), 0.035, 0.05, _mat(IRON))
	for q in 4:
		var a := TAU * q / 4.0 + 0.6
		cyl(bl + Vector3(cos(a) * 0.075, 0.45, sin(a) * 0.075), 0.008, 0.17, IRON, false, 6)
	_obj = ""
	# the fisherman's oilskin on a hook of the hut wall: wet all over, glossy, drops at the hem, a puddle under it
	var oil := _mat2(Color("#6E5F25"), 0.12, 0.9)
	var ot := HUT_T0 + 0.55
	var os := HUT_S1 + 0.1
	_obj = "oilskin"
	ellipsoid(_pl(ot, os + 0.02, 1.18), Vector3(0.13, 0.15, 0.12), Color("#6E5F25")).material_override = oil   # hood
	var cone := CylinderMesh.new()
	cone.top_radius = 0.12
	cone.bottom_radius = 0.3
	cone.height = 0.92
	cone.radial_segments = 14
	var cmi := _mesh(cone, Transform3D(pb * Basis.from_scale(Vector3(0.55, 1, 1)), _pl(ot, os + 0.04, 0.6)), Color.WHITE)
	cmi.material_override = oil
	capsule(_pl(ot - 0.22, os + 0.08, 0.98), _pl(ot - 0.3, os + 0.1, 0.42), 0.05, oil)
	capsule(_pl(ot + 0.22, os + 0.08, 0.98), _pl(ot + 0.3, os + 0.1, 0.42), 0.05, oil)
	var drop_m := _mat2(Color("#C9DCE2"), 0.03, 1.0, 0.15)
	for q in 6:
		ellipsoid(_pl(ot - 0.24 + q * 0.095, os + 0.2, 0.12 + (q % 2) * 0.04), Vector3(0.012, 0.018, 0.012), Color.WHITE).material_override = drop_m
	_obj = ""
	flat_poly(blob(Vector2(_pl(ot, os + 0.2).x, _pl(ot, os + 0.2).z), 0.3, 0.2, 16, 41), DECK_Y + 0.014, _mat2(Color("#28201A"), 0.05, 1.0))
	capsule(_pl(ot, HUT_S1 + 0.01, 1.32), _pl(ot, HUT_S1 + 0.08, 1.3), 0.012, _mat(IRON))   # hook


## Paper texture of a recorder drum: printed red-brown hour grid, blue pen line (rain teeth on the weather drum,
## single ticks on the gate drum). Made in code — no picture file.
func _drum_material(gate: bool) -> StandardMaterial3D:
	var img := Image.create(256, 128, false, Image.FORMAT_RGB8)
	img.fill(Color("#F1E8D2"))
	var grid := Color("#9C4A3E")
	for x in range(0, 256, 16):
		for y in 128:
			img.set_pixel(x, y, grid.lerp(Color("#F1E8D2"), 0.45 if x % 64 else 0.0))
	for y in [24, 64, 104]:
		for x in 256:
			img.set_pixel(x, y, grid.lerp(Color("#F1E8D2"), 0.5))
	var ink := Color("#1d3a7a")
	for x in 256:
		var y := 60
		if gate:
			y = 80
			if x % 53 == 7 or x % 53 == 8:
				for yy in range(40, 82):
					img.set_pixel(x, yy, ink)
		else:
			y = 50 if x < 150 or x > 200 else (20 if x % 6 < 3 else 36)
		for d in 2:
			img.set_pixel(x, clampi(y + d, 0, 127), ink)
		if not gate:
			var wy := 96 + int(sin(x / 17.0) * 8.0)
			img.set_pixel(x, wy, ink)
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.8
	m.emission_enabled = true
	m.emission = Color("#F1E8D2")
	m.emission_energy_multiplier = 0.12
	return m


## Ruled page of the weather log (blue lines, a few lines of pencil «handwriting»).
func _page_material() -> StandardMaterial3D:
	var img := Image.create(128, 160, false, Image.FORMAT_RGB8)
	img.fill(Color("#EFE6D0"))
	for y in range(14, 160, 12):
		for x in 128:
			img.set_pixel(x, y, Color("#8FA6C8"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for row in 6:
		var y := 12 + row * 12
		var x := 8
		while x < 110:
			var w := rng.randi_range(6, 18)
			for xx in range(x, mini(x + w, 120)):
				img.set_pixel(xx, y - 2, Color("#3A3A44"))
				img.set_pixel(xx, y - 3, Color("#3A3A44"))
			x += w + 5
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.9
	return m


func torus_at(c: Vector3, r_in: float, r_out: float, m: Material) -> MeshInstance3D:
	var tm := TorusMesh.new()
	tm.inner_radius = r_in
	tm.outer_radius = r_out
	tm.rings = 24
	tm.ring_segments = 8
	var mi := _mesh(tm, Transform3D(Basis(), c), Color.WHITE)
	mi.material_override = m
	return mi


## The coat (spec 5.2 v1.4): pale sand-grey wool, folded, collar away from the camera, hat on it near the collar;
## sleeves folded across, double-breasted buttons, belt, folds; the near right corner of the skirt is turned back —
## the damp, dark, smooth underside up (coat_hem). Dry and matte on top, not a single leaf on it.
func _pier_coat() -> void:
	var cb := _pier_basis(15.0)
	var o := _pl(COAT_T, COAT_S, 0.0)
	var cloth := Color("#A89D86")
	var wool := _mat2(cloth, 1.0, 0.04)
	var wool_l := _mat2(cloth.lightened(0.08), 1.0, 0.04)
	var wool_d := _mat2(cloth.darkened(0.06), 1.0, 0.04)
	var fold_m := _mat2(cloth.darkened(0.14), 1.0, 0.04)
	var W := 0.8
	var L := 0.56
	var P := func(x: float, y: float, z: float) -> Vector3: return o + cb * Vector3(x, y, z)   # z > 0 — towards the camera
	_obj = "coat"
	obox(P.call(0, 0.04, 0), Vector3(W, 0.08, L), cb, wool)
	obox(P.call(0, 0.095, -0.01), Vector3(W - 0.03, 0.03, L - 0.04), cb, wool_l)
	# collar across the far edge, lapels in a V towards the camera
	obox(P.call(0, 0.125, -L * 0.5 + 0.06), Vector3(W * 0.62, 0.035, 0.11), cb, wool_l)
	for sx in [-1.0, 1.0]:
		obox(P.call(sx * 0.1, 0.117, -L * 0.5 + 0.2), Vector3(0.09, 0.022, 0.27), cb * Basis(Vector3.UP, deg_to_rad(sx * 24.0)), wool_l)
	# sleeves folded across the body, cuffs
	capsule(P.call(-0.33, 0.12, -0.14), P.call(0.1, 0.12, 0.15), 0.038, wool_d)
	capsule(P.call(0.33, 0.12, -0.14), P.call(-0.1, 0.12, 0.15), 0.038, wool_d)
	for sx in [-1.0, 1.0]:
		capsule(P.call(sx * 0.1, 0.12, 0.15), P.call(sx * 0.05, 0.12, 0.19), 0.04, fold_m)
	# folds
	for q in 3:
		obox(P.call(-0.25 + q * 0.2, 0.112, 0.05 + q * 0.03), Vector3(0.012, 0.008, 0.22), cb * Basis(Vector3.UP, deg_to_rad(35.0)), fold_m)
	# belt with a brass buckle
	obox(P.call(0, 0.113, 0.06), Vector3(W + 0.02, 0.014, 0.05), cb, _mat2(cloth.darkened(0.2), 1.0, 0.04))
	cyl(P.call(0.0, 0.118, 0.06), 0.028, 0.008, BRASS, false, 12)
	# horn buttons, two rows (a small glint)
	var btn := _mat2(Color("#2B2420"), 0.4, 0.6)
	for bx in [-0.07, 0.07]:
		for bz in [-0.03, 0.12]:
			var bm := CylinderMesh.new()
			bm.top_radius = 0.02
			bm.bottom_radius = 0.02
			bm.height = 0.01
			bm.radial_segments = 12
			_mesh(bm, Transform3D(cb, P.call(bx, 0.116, bz)), Color.WHITE).material_override = btn
	_obj = ""
	# the turned-back corner: a triangle of damp, dark, smooth underside lying on the near right corner
	var damp := _mat2(Color("#2B2720"), 0.22, 0.7)
	_obj = "coat_hem"
	var tri_pts := [Vector3(W * 0.5 - 0.36, 0.0, L * 0.5), Vector3(W * 0.5, 0.0, L * 0.5), Vector3(W * 0.5, 0.0, L * 0.5 - 0.32)]
	var flap := PackedVector2Array()
	for q in tri_pts:
		var w3: Vector3 = P.call(q.x, 0, q.z)
		flap.append(Vector2(w3.x, w3.z))
	# the flap lies on top of the corner (turned back over it): its centroid pulled in so it reads as folded cloth
	var cen := (flap[0] + flap[1] + flap[2]) / 3.0
	var flap2 := PackedVector2Array()
	for q in flap:
		flap2.append(cen + (q - cen) * 1.02)
	flat_poly(flap2, o.y + 0.118, damp)
	capsule(P.call(W * 0.5 - 0.36, 0.115, L * 0.5), P.call(W * 0.5, 0.115, L * 0.5 - 0.32), 0.012, wool)   # fold edge
	# the near edge under the corner is dark and wet too (where it lay on the boards)
	obox(P.call(W * 0.5 - 0.18, 0.03, L * 0.5 + 0.002), Vector3(0.36, 0.06, 0.006), cb, damp)
	_obj = ""
	# the hat on the coat near the collar: dry felt, matte, no highlights
	var hat_c: Vector3 = P.call(-0.12, 0.13, -0.08)
	var felt := _mat2(Color("#5E5348"), 1.0, 0.03)
	_obj = "hat"
	var brim := cyl(hat_c, 0.18, 0.012, Color.WHITE, false, 28)
	brim.material_override = felt
	var crown := cyl(hat_c + Vector3(0, 0.01, 0), 0.1, 0.075, Color.WHITE, false, 20, 0.085)
	crown.material_override = felt
	var dent := cyl(hat_c + Vector3(0, 0.084, 0), 0.055, 0.006, Color.WHITE, false, 16)
	dent.material_override = _mat2(Color("#4E443A"), 1.0, 0.03)
	var band := cyl(hat_c + Vector3(0, 0.012, 0), 0.103, 0.028, Color.WHITE, false, 20)
	band.material_override = _mat2(Color("#2A1E17"), 0.9, 0.1)
	_obj = ""


## Wet things of the pier end: the puddle (sky in it), wet maple and linden leaves stuck to the boards everywhere
## except the coat, the sou'wester on a bollard (hard).
func _pier_wet_things(pb: Basis) -> void:
	# puddle in a dip of the boards, in front of the coat on the right
	var pc := _pl(COAT_T - 0.2, 0.8)
	_obj = "puddle"
	flat_poly(blob(Vector2(pc.x, pc.z), 0.36, 0.22, 22, 7, deg_to_rad(PIER_HEADING)), DECK_Y + 0.016, _mat2(Color("#1F1812"), 0.1, 0.9))
	flat_poly(blob(Vector2(pc.x, pc.z), 0.31, 0.18, 22, 7, deg_to_rad(PIER_HEADING)), DECK_Y + 0.019, _mat2(Color("#5E7378"), 0.03, 1.0, 0.0))
	obox(pc + Vector3(0, 0.021, 0) + pb * Vector3(0.05, 0, -0.04), Vector3(0.16, 0.002, 0.012), pb * Basis(Vector3.UP, 0.4), _mat2(Color.WHITE, 0.05, 1.0, 0.6))
	_obj = ""
	# leaves: flat five-lobed shapes, darker and glossy (wet); none on the coat, the hat or in the puddle
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var cb := _pier_basis(15.0)
	var co := _pl(COAT_T, COAT_S)
	var placed := 0
	_obj = "leaves"
	while placed < 46:
		var t := rng.randf_range(COAT_T - 1.6, PIER_LEN - 0.1)
		var s := rng.randf_range(-PIER_W * 0.5 + 0.05, PIER_W * 0.5 - 0.05)
		var w := _pl(t, s)
		var lc := cb.inverse() * (w - co)
		if absf(lc.x) < 0.5 and absf(lc.z) < 0.4:
			continue                                   # the coat
		if Vector2(w.x - pc.x, w.z - pc.z).length() < 0.4:
			continue                                   # the puddle
		if s < EAVE_S and t > HUT_T0 - 0.2:
			continue                                   # under the eave: dry, nothing blown there
		var col: Color = (MAPLE if rng.randf() < 0.55 else LINDEN).darkened(0.5)
		var sz := rng.randf_range(0.045, 0.07)
		var star := PackedVector2Array()
		var rot := rng.randf() * TAU
		for q in 10:
			var a := TAU * q / 10.0
			var rr := sz * (1.0 if q % 2 == 0 else 0.55)
			star.append(Vector2(w.x, w.z) + Vector2(cos(a + rot), sin(a + rot)) * rr)
		flat_poly(star, DECK_Y + 0.013 + placed * 0.0001, _mat2(col, 0.2, 0.8))
		placed += 1
	_obj = ""
	# hard: the sou'wester on a bollard by the right railing — soaked, brim drooping, the same glossy oilskin colour
	var bp := _pl(COAT_T + 0.7, PIER_W * 0.5 - 0.14, 0.0)
	cyl(bp, 0.08, 0.42, PLANK.darkened(0.3), false, 10)
	var oil := _mat2(Color("#6E5F25"), 0.12, 0.9)
	_obj = "sou_wester"
	var dome := ellipsoid(bp + Vector3(0, 0.47, 0), Vector3(0.1, 0.085, 0.11), Color.WHITE)
	dome.material_override = oil
	var brim := CylinderMesh.new()
	brim.top_radius = 0.15
	brim.bottom_radius = 0.19
	brim.height = 0.05
	brim.radial_segments = 20
	var bmi := _mesh(brim, Transform3D(pb * Basis.from_scale(Vector3(1.0, 1.0, 1.25)), bp + Vector3(0, 0.425, 0) + pb * Vector3(0, 0, 0.03)), Color.WHITE)
	bmi.material_override = oil
	for q in 4:
		ellipsoid(bp + Vector3(0, 0.39, 0) + pb * Vector3(-0.12 + q * 0.08, 0, 0.2), Vector3(0.01, 0.016, 0.01), Color.WHITE).material_override = _mat2(Color("#C9DCE2"), 0.03, 1.0, 0.15)
	_obj = ""


# ------------------------------------------------------------------ the fork: footprints, pits, tyre ruts (VP-ALLEY-2)

## Polygon draped on the terrain (each vertex at ground + up) with a material.
func drape_poly(pts: PackedVector2Array, up: float, m: Material) -> MeshInstance3D:
	var idx := Geometry2D.triangulate_polygon(pts)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in range(0, idx.size(), 3):
		var v: Array = []
		for k in 3:
			var p := pts[idx[t + k]]
			v.append(_gp(p.x, p.y, up))
		if (v[1] - v[0]).cross(v[2] - v[0]).y > 0.0:
			v = [v[0], v[2], v[1]]
		for q in v:
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	if _obj != "":
		mi.set_meta("obj_id", _obj)
	_geo.add_child(mi)
	return mi


## Point and direction on a polyline of (x, z) at a distance d from its start.
static func along(path: Array, d: float) -> Array:
	var left := d
	for i in path.size() - 1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var l := a.distance_to(b)
		if left <= l or i == path.size() - 2:
			var dir := (b - a).normalized()
			return [a + dir * minf(left, l), dir]
		left -= l
	return [path[0], Vector2.RIGHT]


## Sole outline (heel narrow and round, toe wide), length 0.29 m, toe towards `dir`.
static func sole(c: Vector2, dir: Vector2, grow: float = 0.0) -> PackedVector2Array:
	var prof := [[0.0, 0.0], [0.04, 0.03], [0.14, 0.038], [0.3, 0.036], [0.46, 0.032], [0.62, 0.042], [0.78, 0.05],
		[0.9, 0.046], [0.97, 0.032], [1.0, 0.0]]
	var right := Vector2(-dir.y, dir.x)
	var out := PackedVector2Array()
	for p in prof:
		out.append(c + dir * ((p[0] - 0.5) * (0.29 + grow * 2.0)) + right * (p[1] + grow))
	for i in range(prof.size() - 2, 0, -1):
		var p: Array = prof[i]
		out.append(c + dir * ((p[0] - 0.5) * (0.29 + grow * 2.0)) - right * (p[1] + grow))
	return out


## A fresh footprint in wet gravel: sharp pressed-up rim (lighter), dark sole, darker deeper heel.
func footprint(c: Vector2, dir: Vector2, ridge: Material, sole_m: Material, heel_m: Material) -> void:
	drape_poly(sole(c, dir, 0.03), 0.045, ridge)
	drape_poly(sole(c, dir), 0.05, sole_m)
	drape_poly(blob(c - dir * 0.1, 0.035, 0.032, 10, int(absf(c.x * 97.0 + c.y * 31.0)), dir.angle()), 0.052, heel_m)


## Viewpoints whose panorama is AI-painted over the blockout (brief 34, 38: art_src/painted/<panorama>.jpg). Puzzle
## marks must stay exact there, so they are not in the painting: the engine draws them as a layer (MARK-…).
const PAINTED_VPS := ["VP-GATE-1", "VP-GATE-2", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"]


func _fork_tracks() -> void:
	# the prints and pits of ALLEY-01: in the blockout as before (hidden for painted viewpoints), and once more as
	# the layer MARK-ALLEY-TRACKS drawn by the engine over the painted panoramas (item_layers.yaml)
	var keep := _geo
	var marks := Node3D.new()
	marks.name = "fork_marks"
	marks.set_meta("hide_for", PAINTED_VPS)
	_geo.add_child(marks)
	_geo = marks
	_fork_prints()
	_geo = keep
	take_begin("MARK-ALLEY-TRACKS", "fork", PAINTED_VPS, [])
	_fork_prints()
	take_end()
	_fork_ruts()


func _fork_prints() -> void:
	var ridge := _mat2(GRAVEL.darkened(0.22), 0.9, 0.2)
	var sole_m := _mat2(GRAVEL_DARK.darkened(0.38), 0.55, 0.45)
	var heel_m := _mat2(GRAVEL_DARK.darkened(0.55), 0.4, 0.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	_obj = "gravel"
	# the first 3 m by the drive are trampled: prints overlapping at random angles, none whole
	for q in 10:
		var at: Array = along(FORK_PATH, rng.randf_range(0.3, 3.0))
		var c: Vector2 = at[0] + Vector2(at[1].y, -at[1].x) * rng.randf_range(-0.45, 0.45)
		footprint(c, Vector2.from_angle(rng.randf() * TAU), ridge, sole_m, heel_m)
	# two chains down the path: the left one to the lake (toe downhill), the right one back (toe to the drive)
	for chain in [[0.28, 1.0], [-0.3, -1.0]]:
		var d := 3.2 if chain[1] > 0.0 else 3.5
		var foot := 0
		while d < 16.5:
			var at2: Array = along(FORK_PATH, d)
			var dir: Vector2 = at2[1]
			var lft := Vector2(dir.y, -dir.x)            # left of the way down to the lake (x east, z south)
			var c2: Vector2 = at2[0] + lft * (float(chain[0]) + (0.11 if foot % 2 == 0 else -0.11))
			footprint(c2, dir * float(chain[1]), ridge, sole_m, heel_m)
			d += 0.7
			foot += 1
	# old pits from before the rain, washed and full of water (no rim)
	var pit := _mat2(Color("#6F8790"), 0.05, 0.95, 0.05)
	var pit_rim := _mat2(GRAVEL_DARK.darkened(0.15), 0.8, 0.2)
	for q in 7:
		var at3: Array = along(FORK_PATH, 1.0 + q * 1.6 + rng.randf_range(-0.3, 0.3))
		var c3: Vector2 = at3[0] + Vector2(at3[1].y, -at3[1].x) * rng.randf_range(-0.6, 0.6)
		drape_poly(blob(c3, 0.13, 0.11, 12, 300 + q), 0.042, pit_rim)
		drape_poly(blob(c3, 0.1, 0.085, 12, 300 + q), 0.046, pit)
	_obj = ""


func _fork_ruts() -> void:
	anchor("HS-ALLEY-GRAVEL", _gp(-7.0, -45.8, 0.05), ["VP-ALLEY-2"], 0.68)
	# Martha's fresh tyre ruts: two tracks with pressed-up ridges along the drive, round the fountain to the wing
	var rut_m := GRAVEL_DARK.darkened(0.3)
	_obj = "ruts"
	for off in [-0.72, 0.72]:
		var pts: Array = []
		for i in CAR_ROUTE.size():
			var a2: Vector2 = CAR_ROUTE[maxi(i - 1, 0)]
			var b2: Vector2 = CAR_ROUTE[mini(i + 1, CAR_ROUTE.size() - 1)]
			var dd := (b2 - a2).normalized()
			pts.append(CAR_ROUTE[i] + Vector2(-dd.y, dd.x) * off)
		strip(pts, 0.17, rut_m, 0.052)
		for r_off in [-0.12, 0.12]:
			var rp: Array = []
			for i in pts.size():
				var a3: Vector2 = pts[maxi(i - 1, 0)]
				var b3: Vector2 = pts[mini(i + 1, pts.size() - 1)]
				var d3 := (b3 - a3).normalized()
				rp.append(pts[i] + Vector2(-d3.y, d3.x) * r_off)
			strip(rp, 0.05, GRAVEL.lightened(0.06), 0.056)
	_obj = ""
	anchor("HS-ALLEY-RUTS", _gp(-1.3, -48.2, 0.05), ["VP-ALLEY-2"], 0.75)
	exit_mark("VP-ALLEY-2", "VP-PATH-1", -12.0, -46.9)
	exit_mark("VP-ALLEY-2", "VP-ALLEY-1", -1.0, -46.6)


# ------------------------------------------------------------------ people (sprites over the panoramas)

## A figure from primitives (designer.md п. 7.1): no face — recognised by silhouette and colour; one brass accent.
## Built under People (hidden in panoramas); art_src/render_people.gd renders each one alone with a transparent
## background from every viewpoint that sees its spot. Anchor NPC-* (pano_anchors.yaml) = the figure's centre.
func person(id: String, pos: Vector3, heading: float) -> Node3D:
	var root := Node3D.new()
	root.name = id
	root.position = pos
	root.rotation_degrees = Vector3(0, -heading, 0)
	_people.add_child(root)
	var skin := _mat(Color("#D9B79A"))
	var shadow := _mat2(Color(0, 0, 0), 1.0, 0.0, 0.0, 0.35)
	var sh := CylinderMesh.new()
	sh.top_radius = 0.38
	sh.bottom_radius = 0.38
	sh.height = 0.004
	var smi := MeshInstance3D.new()
	smi.mesh = sh
	smi.position = Vector3(0, 0.02, 0)
	smi.scale = Vector3(1.0, 1.0, 0.7)
	smi.material_override = shadow
	root.add_child(smi)
	match id:
		"fig_martha":
			var moss := _mat(MOSS)
			_part_cone(root, Vector3(0, 0, 0), 0.34, 0.2, 1.02, moss)                       # dress
			_part_box(root, Vector3(0, 0.6, -0.17), Vector3(0.36, 0.78, 0.03), _mat(IVORY), -6.0)   # apron
			_part_capsule(root, Vector3(0, 1.0, 0), Vector3(0, 1.32, 0), 0.17, moss)         # torso
			_part_capsule(root, Vector3(-0.22, 1.33, 0), Vector3(-0.27, 0.86, -0.04), 0.06, moss)
			_part_capsule(root, Vector3(0.22, 1.33, 0), Vector3(0.27, 0.86, -0.04), 0.06, moss)
			_part_sphere(root, Vector3(0, 1.5, 0), Vector3(0.11, 0.13, 0.11), skin)
			_part_sphere(root, Vector3(0, 1.56, 0.03), Vector3(0.125, 0.11, 0.125), _mat(Color("#B9B2A6")))   # grey hair
			_part_sphere(root, Vector3(0, 1.6, 0.11), Vector3(0.07, 0.065, 0.07), _mat(Color("#B9B2A6")))     # bun
			_part_box(root, Vector3(0, 1.3, 0.02), Vector3(0.44, 0.1, 0.3), _mat(Color("#6E3A2E")), 0.0)       # shawl
			_part_sphere(root, Vector3(0.29, 0.85, -0.06), Vector3(0.045, 0.06, 0.02), _mat2(BRASS, 0.3, 0.8))  # keys
		"fig_veronica":
			var maple := _mat(Color("#7A3324"))
			_part_capsule(root, Vector3(-0.08, 0.05, 0), Vector3(-0.08, 0.45, 0), 0.055, _mat(IRON))
			_part_capsule(root, Vector3(0.08, 0.05, 0), Vector3(0.08, 0.45, 0), 0.055, _mat(IRON))
			_part_cone(root, Vector3(0, 0.34, 0), 0.26, 0.19, 1.0, maple)                    # long coat
			_part_box(root, Vector3(0, 0.98, 0), Vector3(0.42, 0.05, 0.3), _mat(Color("#4A1F16")), 0.0)          # belt
			_part_capsule(root, Vector3(-0.21, 1.32, 0), Vector3(-0.24, 0.9, -0.02), 0.055, maple)
			_part_capsule(root, Vector3(0.21, 1.32, 0), Vector3(0.24, 0.9, -0.02), 0.055, maple)
			_part_sphere(root, Vector3(0, 1.52, 0), Vector3(0.1, 0.125, 0.1), _mat(Color("#E3C6AE")))
			_part_sphere(root, Vector3(0, 1.59, 0), Vector3(0.13, 0.1, 0.13), _mat(Color("#3A2A20")))           # cloche
			_part_cone(root, Vector3(0, 1.5, 0), 0.16, 0.13, 0.05, _mat(Color("#3A2A20")))
		"fig_felix":
			var suit := _mat(Color("#4A4D52"))
			_part_capsule(root, Vector3(-0.09, 0.05, 0), Vector3(-0.09, 0.82, 0), 0.07, _mat(Color("#3A3D42")))
			_part_capsule(root, Vector3(0.09, 0.05, 0), Vector3(0.09, 0.82, 0), 0.07, _mat(Color("#3A3D42")))
			_part_capsule(root, Vector3(0, 0.9, 0), Vector3(0, 1.36, 0), 0.19, suit)         # jacket
			_part_box(root, Vector3(0, 1.34, -0.17), Vector3(0.1, 0.18, 0.02), _mat(IVORY), 0.0)                # shirt
			_part_sphere(root, Vector3(0.1, 1.3, -0.18), Vector3(0.022, 0.022, 0.01), _mat2(BRASS, 0.3, 0.8))   # pin
			_part_capsule(root, Vector3(-0.24, 1.38, 0), Vector3(-0.27, 0.92, 0), 0.06, suit)
			_part_capsule(root, Vector3(0.24, 1.38, 0), Vector3(0.28, 0.93, -0.05), 0.06, suit)
			_part_box(root, Vector3(-0.33, 1.1, 0), Vector3(0.04, 0.34, 0.26), _mat(IVORY), 0.0)                # folder
			_part_sphere(root, Vector3(0, 1.62, 0), Vector3(0.105, 0.13, 0.105), _mat(Color("#DDBFA6")))
			_part_sphere(root, Vector3(0, 1.69, 0.01), Vector3(0.11, 0.07, 0.115), _mat(Color("#1D1D1D")))      # hair
		"fig_julian":
			# zone 3 (slice-03 5.2): Julian — young, dinner jacket off, white shirt, dark waistcoat, a deck in hand
			var trousers := _mat(Color("#25272B"))
			_part_capsule(root, Vector3(-0.09, 0.05, 0), Vector3(-0.09, 0.84, 0), 0.07, trousers)
			_part_capsule(root, Vector3(0.09, 0.05, 0), Vector3(0.09, 0.84, 0), 0.07, trousers)
			_part_capsule(root, Vector3(0, 0.92, 0), Vector3(0, 1.36, 0), 0.18, _mat(Color("#DCD6CA")))   # shirt
			_part_box(root, Vector3(0, 1.12, -0.16), Vector3(0.34, 0.42, 0.04), _mat(Color("#2E2A30")), 0.0)   # waistcoat
			_part_capsule(root, Vector3(-0.23, 1.36, 0), Vector3(-0.2, 0.98, -0.16), 0.055, _mat(Color("#DCD6CA")))
			_part_capsule(root, Vector3(0.23, 1.36, 0), Vector3(0.2, 0.98, -0.16), 0.055, _mat(Color("#DCD6CA")))
			_part_box(root, Vector3(0, 0.98, -0.22), Vector3(0.09, 0.03, 0.06), _mat(Color("#7A2E2A")), 0.0)    # the deck
			_part_sphere(root, Vector3(0, 1.58, 0), Vector3(0.1, 0.125, 0.1), _mat(Color("#E0C2A8")))
			_part_sphere(root, Vector3(0, 1.65, 0.02), Vector3(0.112, 0.07, 0.115), _mat(Color("#5A3A22")))    # hair
		"car":
			var body := _mat2(Color("#2C3B35"), 0.35, 0.6)
			_part_box(root, Vector3(0, 0.6, 0), Vector3(1.7, 0.7, 4.0), body, 0.0)
			_part_box(root, Vector3(0, 1.25, 0.3), Vector3(1.5, 0.6, 2.0), _mat2(Color("#26332E"), 0.35, 0.6), 0.0)
			_part_box(root, Vector3(0, 1.28, -0.72), Vector3(1.42, 0.44, 0.04), _mat2(Color("#8FA3A8"), 0.1, 0.9), 0.0)
			for wxz in [Vector2(-0.85, -1.3), Vector2(0.85, -1.3), Vector2(-0.85, 1.3), Vector2(0.85, 1.3)]:
				var wm := CylinderMesh.new()
				wm.top_radius = 0.36
				wm.bottom_radius = 0.36
				wm.height = 0.2
				var wmi := MeshInstance3D.new()
				wmi.mesh = wm
				wmi.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(90)), Vector3(wxz.x, 0.36, wxz.y))
				wmi.material_override = _mat(IRON)
				root.add_child(wmi)
			for lx in [-0.6, 0.6]:
				_part_sphere(root, Vector3(lx, 0.75, -2.0), Vector3(0.1, 0.1, 0.04), _mat(LAMP, 0.6))
			smi.scale = Vector3(2.6, 1.0, 6.2)
	return root


func _part_capsule(root: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = a.distance_to(b) + 2.0 * r
	cm.radial_segments = 12
	cm.rings = 4
	var up := (b - a).normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.transform = Transform3D(Basis(side, up, side.cross(up)), (a + b) * 0.5)
	mi.material_override = m
	root.add_child(mi)


func _part_cone(root: Node3D, base: Vector3, r_bottom: float, r_top: float, height: float, m: Material) -> void:
	var cm := CylinderMesh.new()
	cm.bottom_radius = r_bottom
	cm.top_radius = r_top
	cm.height = height
	cm.radial_segments = 16
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = base + Vector3(0, height * 0.5, 0)
	mi.scale = Vector3(1.0, 1.0, 0.8)
	mi.material_override = m
	root.add_child(mi)


func _part_box(root: Node3D, c: Vector3, sz: Vector3, m: Material, tilt_x: float) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(tilt_x)), c)
	mi.material_override = m
	root.add_child(mi)


func _part_sphere(root: Node3D, c: Vector3, radii: Vector3, m: Material) -> void:
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 14
	sm.rings = 8
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.transform = Transform3D(Basis.from_scale(radii * 2.0), c)
	mi.material_override = m
	root.add_child(mi)


## Figures and props at their spots (npcs.yaml anchors; spec 14.3). meta: anchor (NPC-* id), sprite id, viewpoints
## that see the spot (a sprite is rendered for each). The anchors NPC-* are the centres of the figures of the spot.
## Art pilot 01 (vision round table 01.12, decision 7; designer 2.2–2.4 A1): the painted-miniature figure — a model
## from image-to-3D (art_src/models, cleaned by tools/model_clean.py) stands in the scene instead of the blockout
## figure, only for the listed viewpoints (the rest keep the old figure until the pilot is accepted). Same sun, sky
## and fog as the panorama; its shadow falls on a shadow-catcher under it (render_people.gd keeps that shadow).
## Pilot 02 (brief 34): realistic people and car (FLUX concept → Kontext back view → Rodin), VP-ALLEY-1 only.
const PILOT_MODELS := {
	"martha_porch": {"glb": "res://art_src/models/marta.glb", "height": 1.6, "vps": PAINTED_VPS, "turn": 0.0},
	"veronica_fount": {"glb": "res://art_src/models/veronica.glb", "height": 1.68, "vps": PAINTED_VPS, "turn": 0.0},
	"felix_fount": {"glb": "res://art_src/models/felix.glb", "height": 1.78, "vps": PAINTED_VPS, "turn": 0.0},
	"car_porch": {"glb": "res://art_src/models/car.glb", "height": 1.72, "vps": PAINTED_VPS, "turn": 0.0},
	"martha_gate": {"glb": "res://art_src/models/marta.glb", "height": 1.6, "vps": PAINTED_VPS, "turn": 0.0},
	"car_gate": {"glb": "res://art_src/models/car.glb", "height": 1.72, "vps": PAINTED_VPS, "turn": 0.0},
}


func _pilot_figure(fig: Node3D, cfg: Dictionary) -> void:
	var model := load_glb(str(cfg["glb"]), float(cfg["height"]))
	if model == null:
		return
	var old := Node3D.new()
	old.name = "blockout_figure"
	old.set_meta("hide_for", cfg["vps"])
	var parts: Array = fig.get_children()
	fig.add_child(old)
	for c in parts:
		if c is MeshInstance3D and (c as MeshInstance3D).mesh is CylinderMesh and ((c as MeshInstance3D).mesh as CylinderMesh).height < 0.01:
			continue                                   # the contact shadow disc stays for both
		fig.remove_child(c)
		old.add_child(c)
	model.set_meta("show_for", cfg["vps"])
	model.rotation_degrees = Vector3(0, 180.0 + float(cfg.get("turn", 0.0)), 0)   # the model faces +z; the figure faces its heading
	model.set_meta("shadow_catcher", true)
	fig.add_child(model)


## Art pilot 01 (vision designer 3.1): «Дама с фонарём», limestone with moss, on the lawn at the fork where the
## drive meets the forecourt (by the SE corner of the west wing), turned to the drive. A place «just to look at»: no
## touch zone yet (her line is writer.md 4; the hotspot comes with the level designer's pass). Shown on VP-ALLEY-1 only
## while the pilot is on trial (VP-ALLEY-2 is re-rendered when it is accepted).
func _pilot_statue() -> void:
	var st := load_glb("res://art_src/models/statue_lantern.glb", 2.75)
	if st == null:
		return
	st.name = "statue_lady_lantern"
	st.position = _gp(-6.55, -50.6, -0.03)
	st.rotation_degrees = Vector3(0, 55.0, 0)
	st.set_meta("show_for", ["VP-ALLEY-1"])
	_geo.add_child(st)


func _people_figures() -> void:
	var spots := [
		# id, figure, x, z, heading (the way the figure faces), anchor, viewpoints
		["martha_gate", "fig_martha", -4.4, 5.6, 135.0, "NPC-GATE", ["VP-GATE-1"]],
		["car_gate", "car", CAR_GATE.x, CAR_GATE.z, 350.0, "PROP-CAR-GATE", ["VP-GATE-1"]],
		["veronica_fount", "fig_veronica", 3.9, -51.6, 210.0, "NPC-FOUNT", ["VP-ALLEY-1", "VP-ALLEY-2"]],
		["felix_fount", "fig_felix", 5.2, -50.6, 235.0, "NPC-FOUNT", ["VP-ALLEY-1", "VP-ALLEY-2"]],
		["martha_porch", "fig_martha", -4.6, -58.4, 170.0, "NPC-PORCH", ["VP-ALLEY-1", "VP-ALLEY-2"]],
		["car_porch", "car", CAR_PORCH.x, CAR_PORCH.z, 180.0, "PROP-CAR-PORCH", ["VP-ALLEY-1", "VP-ALLEY-2"]],
	]
	var groups := {}
	for sp in spots:
		var fig := person(str(sp[1]), _gp(float(sp[2]), float(sp[3])), float(sp[4]))
		fig.name = str(sp[0])
		if PILOT_MODELS.has(str(sp[0])):
			_pilot_figure(fig, PILOT_MODELS[str(sp[0])])
		fig.set_meta("sprite", str(sp[0]))
		fig.set_meta("figure", str(sp[1]))
		fig.set_meta("anchor", str(sp[5]))
		fig.set_meta("vps", sp[6])
		var aid := str(sp[5])
		if not groups.has(aid):
			groups[aid] = {"pts": [], "vps": sp[6], "h": 1.7 if str(sp[1]) != "car" else 1.6}
		groups[aid]["pts"].append(_gp(float(sp[2]), float(sp[3])))
	for aid in groups:
		var g: Dictionary = groups[aid]
		var c := Vector3.ZERO
		for p in g["pts"]:
			c += p
		c /= float(g["pts"].size())
		var spread := 0.0
		for p in g["pts"]:
			spread = maxf(spread, Vector2(p.x - c.x, p.z - c.z).length())
		anchor(aid, c + Vector3(0, float(g["h"]) * 0.5, 0), g["vps"], float(g["h"]) * 0.5 + spread)


func _hills() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for k in 16:
		var a := deg_to_rad(k * 22.5 + rng.randf_range(-6, 6))
		var d := rng.randf_range(380, 520)
		var p := Vector3(sin(a) * d, -12.0, -cos(a) * d)
		if p.x < -150:
			p.x -= 120
		ellipsoid(p, Vector3(rng.randf_range(110, 170), rng.randf_range(36, 60), rng.randf_range(110, 170)), Color("#59644F").lerp(Color("#6A6E5C"), rng.randf()))


# ------------------------------------------------------------------ viewpoints

func vp(id: String, x: float, z: float, heading: float, interior: bool = false, ground: float = NAN) -> void:
	var m := Marker3D.new()
	m.name = id
	var gy := h(x, z) if is_nan(ground) else ground
	m.position = Vector3(x, gy + EYE, z)
	m.set_meta("heading", heading)
	m.set_meta("interior", interior)
	_vps.add_child(m)


func _viewpoints() -> void:
	vp("VP-GATE-1", 0.0, 10.0, 0.0)                               # on the road, facing the gate
	vp("VP-GATE-2", 8.55, GH_DOOR_Z, 90.0, true, 0.06)             # inside the gatehouse, facing the keybox
	vp("VP-ALLEY-1", 0.0, -46.0, 0.0)                              # south edge of the forecourt, fountain ahead
	_vps.get_node("VP-ALLEY-1").set_meta("light", "golden")        # art pilot 01: golden hour (this viewpoint only)
	_vps.get_node("VP-ALLEY-1").set_meta("figure_light", "painted_alley")   # brief 38: the painting's sun
	vp("VP-ALLEY-2", -5.0, -47.0, 246.0)                           # the fork (spec 3.6 v1.4): yaw 0 down the path to the lake
	vp("VP-PATH-1", -18.6, -42.1, 238.0)                           # on the path down, pier below ahead
	var p := _pier_pt(PIER_VP_T)
	vp("VP-PIER-1", p.x, p.z, PIER_HEADING, false, DECK_Y + 0.06)  # half way along the pier, facing the hut


# ------------------------------------------------------------------ close-up cameras (designer.md п. 0)

## Marker3D per close-up asset that needs a hand-placed camera (the rest are framed by render_closeups.gd from
## the viewpoint → hotspot line). meta: look_at, fov (vertical), size (px), key_light {pos, color, energy, angle},
## id_pass (render the obj_id map for touch zones / thumbnails, tools/cu_zones.py).
func cu_camera(id: String, pos: Vector3, look: Vector3, fov: float, size: Vector2i, key: Dictionary = {}, id_pass: bool = false) -> void:
	var m := Marker3D.new()
	m.name = id
	m.position = pos
	m.set_meta("look_at", look)
	m.set_meta("fov", fov)
	m.set_meta("size", size)
	m.set_meta("key_light", key)
	m.set_meta("id_pass", id_pass)
	_closeups.add_child(m)


func _closeup_cameras() -> void:
	# GATE-03 reveal (rework 30.11): the key box open, the key on its hook (layer IT-STUDY-KEY@keybox)
	var kb := GH_KEYBOX
	cu_camera("cu_gate_keybox_open", kb + Vector3(-0.95, 0.12, 0.25), kb + Vector3(-0.1, 0.05, 0.0), 42.0, Vector2i(1600, 720), {}, true)
	_closeups.get_child(_closeups.get_child_count() - 1).set_meta("vp", "state:keybox_open")
	# CAM-PIER-01: Clara crouches on the pier, looking at the end; the coat in the middle; light from the fog on it.
	# Frame = the scene of the deduce screen (1600 × (720 − strip 170)), rendered at 2×.
	var cam := _pl(COAT_T - 1.95, 0.05, 1.08)
	var look := _pl(COAT_T + 0.25, -0.05, 0.0)
	cu_camera("cu_pier_scene_v14", cam, look, 34.0, Vector2i(2400, 825),
		{"pos": _pl(COAT_T - 0.3, COAT_S, 2.6), "target": _pl(COAT_T, COAT_S, 0.0), "color": Color("#F4F0E6"), "energy": 1.1, "angle": 20.0, "ambient": 0.55},
		true)
