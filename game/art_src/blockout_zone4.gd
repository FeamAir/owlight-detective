@tool
extends RefCounted
## Zone 4 blockout (docs/levels/slice-04-spec.md v0.4, 14.4): the doctor's guest room (2nd floor), the orangery
## (rebuilt over the zone 2 annex placeholder), the garden behind the house — gravel path from the garden gate along
## the east wing and the north facade, the maze x −2…20, z −98…−120 with its centre and the chapel north of it — the
## secretary's window on the east wall of the wing, the doctor's sprite in the living room, the patch layers of old
## viewpoints (pantry, orangery door, doctor's door, after-supper cup, hall clock 20/21/22), the static frames
## (supper, «Ночь 1»: hall, dining room) and the close-up cameras of the zone.
##
## Not a scene script: blockout_house.gd build() calls build_house() (one line), the maze check scene
## (blockout_zone4_check.gd over the zone 1 street) calls build_garden(). Methods of the builder `b` (blockout.gd /
## blockout_house.gd) are used directly: box, cyl, obox, anchor, vp, patch_begin, _room, _spot, _omni…
##
## Light: zone 4 is the evening. Its four viewpoints and their close-ups (DUSK_KEYS) get the third light state —
## dusk (decision v0.2): the day sun is hidden for them (meta hide_for), a sky dome after sunset (lilac in the west)
## and a cool low west light are shown only for them (meta show_for), garden lanterns and house lamps burn. The old
## viewpoints keep their light: their zone 4 changes are patch layers over the painted panoramas.
##
## Gating (data_build must stay green while the zone 4 world data is being written by the other programmer): a patch
## layer is built only when its id is already in data/world/patches.yaml — else render_patches.sh would write a layer
## without a condition (data_build error). OWLIGHT_Z4_ALL=1 builds all of them (review renders into builds/).

const BO := preload("res://art_src/blockout.gd")

# house frame (copies of blockout_house.gd constants — a preload of that script here would be cyclic)
const F := 0.85
const CH := 3.2
const C := F + CH
const TX := 0.35
const TI := 0.18
const F2 := C
const CH2 := 3.5
const C2 := F2 + CH2
const EYE := 1.55
const H_FRAME := Color("#A9A293")
const H_FURN_LIGHT := Color("#54443A")
const H_GLASS := Color("#AFC0C4")
const H_LEATHER := Color("#5A2E26")
const H_NEWSPRINT := Color("#BDB6A4")
const H_PAPER := Color("#EDE5CF")
const H_VELVET := Color("#4A1F24")
const H_WARM := Color("#F2C98A")

const DOC_WALL := Color("#4B4F34")         # dark olive (5.1)
const DOC_FLOOR := Color("#4A3A2C")
const DOC_RUG := Color("#5A3A2A")
const BRICK_IN := Color("#7A4636")
const TERRACOTTA := Color("#8A5A44")
const CAST_IRON := Color("#23272B")
const HEDGE_DARK := Color("#2F3A22")
const GRAVEL_EVE := Color("#6E695F")
const STONE_CH := Color("#8E897E")
const LEAF := Color("#3F5A2E")

# --- garden (v0.4 4.1, 5.3, 5.4)
const MZ_X0 := -2.0
const MZ_X1 := 20.0
const MZ_Z0 := -98.0        # south hedge (gate)
const MZ_Z1 := -120.0       # north hedge
const MZ_CELL := 2.0        # 11 × 11 cells: path ~1.3 m between hedges 0.7 m
const MZ_N := 11
const HEDGE_H := 2.2
const HEDGE_T := 0.7
const MZ_GATE := Vector2(9.0, -98.0)
const MZ_C := Vector2(9.0, -109.0)        # centre of the round plaza Ø 12 m
const PLAZA_R := 6.0
const CHAPEL := Rect2(5.0, -132.0, 8.0, 9.0)   # x 5…13, z −132…−123
const CHAPEL_WALL_H := 4.5
const CHAPEL_RIDGE := 7.0
const PATH_X := 19.0        # gravel along the east wall of the wing (spec x ≈ 18.5; 19.0 clears the zone 1 hedge stub)
const PATH_Z := -93.0       # gravel along the north facade

const VP4 := {
	"VP-DOC-1": Vector2(-9.8, -81.0), "VP-CONS-1": Vector2(-7.0, -86.8),
	"VP-GARD-1": Vector2(9.0, -94.0), "VP-MAZE-C": Vector2(9.0, -108.0),
	# old ones the zone 4 marks start from
	"VP-GAL-1": Vector2(-0.6, -78.6), "VP-LIV-1": Vector2(-8.4, -81.2),
}
const DUSK_KEYS := ["VP-DOC-1", "VP-CONS-1", "VP-GARD-1", "VP-MAZE-C", "MAZECHECK"]
const OUT_KEYS := ["VP-GARD-1", "VP-MAZE-C"]
const NIGHT_KEYS := ["state:night1_hall", "state:night1_dining", "state:night1_dining_dark"]

var b      # the builder: blockout_house.gd (house scene) or blockout_zone4_check.gd (zone 1 street + maze)
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z4_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


## A patch is built when its condition exists (patches.yaml) or OWLIGHT_Z4_ALL is set (see the header).
func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry points

func build_house() -> void:
	_dusk()
	_doc_room()
	_orangery()
	build_garden()
	_secretary_window()
	_garden_lamps_house()
	_gardengate_ajar()
	_old_points()
	_frames()
	_viewpoints()
	_closeups()
	# bag icons (render_icons.gd reads IconModels, built by blockout_house.gd after this call): add ours when it is there
	b.set_meta("z4_module", self)                      # keeps this RefCounted alive until the signal
	b.ready.connect(_icon_models4, CONNECT_ONE_SHOT)


## Zone 4 bag icons (items.yaml inspect assets): the oil can, the doctor's 500 g weight (stamp on the underside),
## the cuckoo's own weight (same shape — 6.5 — darker, worn, with the chain hook).
func _icon_models4() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	for asset in ["item_oil_can", "item_doc_weight", "item_cuckoo_weight"]:
		var n := Node3D.new()
		n.name = asset
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		b._geo = n
		i += 1
		var o := Vector3.ZERO
		match asset:
			"item_oil_can":                                 # the same copper oil can as on the pantry shelf
				_oil_can(o)
			"item_doc_weight":                              # the 500 g brass cylinder of the doctor's set
				_weight(o, 0.03, 0.16)
				b.cyl(o + Vector3(0, -0.001, 0), 0.027, 0.002, Color("#9A7436"), false, 24)
			"item_cuckoo_weight":                           # the cuckoo's own weight: same size, older brass, chain hook
				_weight(o, 0.03, 0.16)
				for m in n.get_children():
					if m is MeshInstance3D:
						(m as MeshInstance3D).material_override = b._mat2(BO.BRASS.darkened(0.3), 0.5, 0.6, 0.0)
				var hk: MeshInstance3D = b.torus_at(o + Vector3(0, 0.21, 0), 0.006, 0.011, _mat(BO.IRON.lightened(0.25)))
				hk.transform.basis = Basis(Vector3.FORWARD, deg_to_rad(90.0))
				for k in 3:
					var lk: MeshInstance3D = b.torus_at(o + Vector3(0, 0.235 + k * 0.022, 0), 0.005, 0.009, _mat(BO.IRON.lightened(0.25)))
					lk.transform.basis = Basis(Vector3.RIGHT if k % 2 == 0 else Vector3.FORWARD, deg_to_rad(90.0))
	b._geo = prev


func build_garden() -> void:
	b._geo = b.get_node("Geometry")
	_hedge_gap()
	var g := _garden_room()
	_paths()
	_maze()
	_plaza()
	_chapel()
	b._geo = g
	_lanterns()
	b._geo = b.get_node("Geometry")


func _garden_room() -> Node3D:
	if b.has_method("_room"):
		return b._room("garden")
	var n: Node3D = b.get_node("Geometry").get_node_or_null("Room_garden")
	if n == null:
		n = Node3D.new()
		n.name = "Room_garden"
		b.get_node("Geometry").add_child(n)
	b._geo = n
	return n


# ================================================================== helpers

func _approx(a: Vector3, c: Vector3) -> bool:
	return a.distance_to(c) < 0.02


## Frees a box (mesh + its static body) built by blockout.gd box() at `center` with `size` under `parent`.
func _remove_box(parent: Node, center: Vector3, size: Vector3) -> int:
	var n := 0
	for c in parent.get_children():
		if c is MeshInstance3D and c.mesh is BoxMesh and _approx(c.position, center) and _approx((c.mesh as BoxMesh).size, size):
			c.free()
			n += 1
		elif c is StaticBody3D and _approx(c.position, center) and c.get_child_count() > 0:
			var sh = c.get_child(0).shape
			if sh is BoxShape3D and _approx(sh.size, size):
				c.free()
				n += 1
	if n == 0:
		push_warning("blockout_zone4: box %s %s not found under %s" % [center, size, parent.name])
	return n


func _add_list_meta(n: Node, key: String, vals: Array) -> void:
	var cur: Array = n.get_meta(key, [])
	for v in vals:
		if not (v in cur):
			cur.append(v)
	n.set_meta(key, cur)


## Meshes (and labels) with meta obj_id == oid under `root` (recursive).
func _by_obj(root: Node, oid: String, acc: Array) -> Array:
	for c in root.get_children():
		if str(c.get_meta("obj_id", "")) == oid:
			acc.append(c)
		_by_obj(c, oid, acc)
	return acc


func _lights_and_lamps(root: Node, acc: Array) -> Array:
	for c in root.get_children():
		if c is Light3D:
			acc.append(c)
		elif c is GeometryInstance3D:
			var m = (c as GeometryInstance3D).material_override
			if m is BaseMaterial3D and (m as BaseMaterial3D).emission_enabled and (m as BaseMaterial3D).emission_energy_multiplier >= 0.5:
				acc.append(c)
		_lights_and_lamps(c, acc)
	return acc


func _show_node(keys: Array, parent: Node3D = null) -> Node3D:
	var n := Node3D.new()
	n.set_meta("show_for", keys)
	(parent if parent else b._geo).add_child(n)
	return n


func _with(n: Node3D) -> Node3D:
	var prev: Node3D = b._geo
	b._geo = n
	return prev


## Glass of the evening rooms (orangery, the doctor's window): dark blue, half opaque, no lamp light on it — the
## lamp-lit interior must not wash the dusk outside into a pale day (QA zone 4 r1 С5).
func _dusk_glass() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.04, 0.06, 0.12, 0.62)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


## Brass with a little gloss (the active things).
func _brass(e: float = 0.12) -> StandardMaterial3D:
	return b._mat2(BO.BRASS, 0.3, 0.8, e)


## Upright brass weight: cylinder r, height h, ring on top (the cuckoo's weights and the doctor's set, 5.6).
func _weight(base: Vector3, r: float, h: float) -> void:
	var m: MeshInstance3D = b.cyl(base, r, h, BO.BRASS, false, 20)
	m.material_override = _brass(0.1)
	b.cyl(base + Vector3(0, h, 0), r * 0.92, 0.004, BO.BRASS.darkened(0.25), false, 20)
	var t: MeshInstance3D = b.torus_at(base + Vector3(0, h + r * 0.45, 0), r * 0.22, r * 0.36, _brass(0.1))
	t.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))


## Transition mark like blockout_house.gd _mark (floor mark ≤ 3.45 m away, else raised in the doorway).
func _mark(from_vp: String, to_vp: String, door: Vector2, floor_y: float) -> void:
	var eye: Vector2 = VP4[from_vp]
	var d := eye.distance_to(door)
	var p: Vector3
	if d >= 3.45:
		var q := eye + (door - eye).normalized() * 3.45
		p = Vector3(q.x, floor_y, q.y)
	else:
		p = Vector3(door.x, floor_y + maxf(0.0, EYE + tan(deg_to_rad(-24.0)) * d), door.y)
	b.anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


## Narrow warm accent on an active object from the side of the viewpoint (like blockout_house.gd _accent).
func _accent(target: Vector3, r: float, vp_id: String, back: float = 1.4, up: float = 0.9, energy: float = 3.0) -> void:
	var e: Vector2 = VP4[vp_id]
	var d := Vector2(e.x - target.x, e.y - target.z).normalized() * back
	var from := Vector3(target.x + d.x, target.y + up, target.z + d.y)
	var dist := from.distance_to(target)
	b._spot(from, target, BO.LAMP, energy, rad_to_deg(atan(r * 1.15 / dist)), false, dist * 1.6)


# ================================================================== dusk (third light state)

func _dusk() -> void:
	var sun: Node3D = b.get_node_or_null("Sun")
	if sun:
		_add_list_meta(sun, "hide_for", DUSK_KEYS + NIGHT_KEYS)
	var root := _show_node(DUSK_KEYS, b.get_node("Geometry"))
	root.name = "Z4Dusk"
	var sm := SphereMesh.new()
	sm.radius = 900.0
	sm.height = 1800.0
	sm.radial_segments = 48
	sm.rings = 24
	var dome := MeshInstance3D.new()
	dome.mesh = sm
	dome.position = Vector3(5, 0, -90)
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = normalize(wpos - CAMERA_POSITION_WORLD);
	float e = clamp(d.y, 0.0, 1.0);
	float west = clamp(-d.x * 0.5 + 0.5, 0.0, 1.0);
	vec3 hor = mix(vec3(0.16, 0.18, 0.30), vec3(0.52, 0.40, 0.56), pow(west, 3.0));
	vec3 top = vec3(0.05, 0.07, 0.16);
	vec3 c = mix(hor, top, pow(e, 0.45));
	if (d.y < 0.0) { c = hor * 0.55; }
	ALBEDO = c;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	dome.material_override = m
	root.add_child(dome)
	var dl := DirectionalLight3D.new()
	dl.name = "DuskLight"
	dl.light_color = Color("#8E9CCB")
	dl.light_energy = 0.32
	dl.shadow_enabled = true
	dl.shadow_blur = 3.0
	dl.directional_shadow_max_distance = 80.0
	dl.rotation_degrees = Vector3(-9, -95, 0)          # low from the west, the afterglow
	root.add_child(dl)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("#5A6A9A")
	fill.light_energy = 0.16
	fill.rotation_degrees = Vector3(-60, 30, 0)          # sky fill from above
	root.add_child(fill)
	# the window veils (the misty day outside the zone 2 windows) are not in the dusk views from outside
	for c in _all_nodes(b.get_node("Geometry"), []):
		if c is Node3D and c.has_meta("hide_for") and "FACADE" in c.get_meta("hide_for"):
			_add_list_meta(c, "hide_for", OUT_KEYS + ["MAZECHECK"])


func _all_nodes(n: Node, acc: Array) -> Array:
	for c in n.get_children():
		acc.append(c)
		_all_nodes(c, acc)
	return acc


# ================================================================== VP-DOC-1: the doctor's guest room (5.1)

func _doc_room() -> void:
	var shell: Node3D = b._room("shell")
	# the closed volume of zone 3 goes; the north wall gets the window (the gallery partition already has the door, DOORS)
	_remove_box(shell, Vector3(-9.75, (F2 + C2) * 0.5, -81.0), Vector3(10.5 - TI, CH2, 6.0 - TX))
	_remove_box(shell, Vector3(-9.75, (C + C2 + 0.05) * 0.5, -84.0 + TX * 0.5), Vector3(10.5, C2 + 0.05 - C, TX))
	b._op("z", -84.0, -9.8, 1.1, F2 + 0.9, F2 + 2.6)
	b._geo = shell
	b.wall("z", -84.0, -15.0, -4.5, C, C2 + 0.05, TX, BO.PLASTER, TX * 0.5)
	b._room("doc")
	b._floor2(-15.0, -4.5, -84.0, -78.0, DOC_FLOOR)
	b._ceiling2(-15.0, -4.5, -84.0, -78.0, DOC_WALL.darkened(0.3))
	b._faces([
		["z", -84.0, -15.0, -4.5, 1, true],
		["z", -78.0, -15.0, -4.5, -1],
		["x", -15.0, -84.0, -78.0, 1, true],
		["x", -4.5, -84.0, -78.0, -1],
	], DOC_WALL, F2, C2, DOC_WALL.darkened(0.35), 0.95)
	_rug2(-12.6, -7.6, -81.8, -79.3, DOC_RUG)
	_doc_window()
	# the door to the gallery: casing on the room side, the leaf open 70° into the room (hinge at the north jamb);
	# the same leaf is seen from the gallery when the patch docdoor_ajar is on (decision 42)
	_casing2("x", -4.5 - TI * 0.5 - 0.025, -83.0, 1.0, 2.2, BO.WALNUT.darkened(0.2))
	_leaf2(Vector3(-4.5 - TI * 0.5, F2, -83.5), Vector3(0, 0, 1), Vector3(-1, 0, 0), 100.0, 0.96, 2.18, BO.WALNUT)   # wide open: the room reads through the doorway (QA r1 Н6)
	# --- HS-DOC-DESK (−13.8; −82.6), 0.78: the open journal, the lamp, pince-nez in its case; no vial (v0.3)
	var dk := Vector3(-13.8, F2, -82.6)
	b._table(dk, 1.25, 0.66, 0.78, BO.WALNUT)
	b._chair(dk + Vector3(0.0, 0, 0.62), 0.0)
	b._obj = "journal"
	b.obox(dk + Vector3(0.05, 0.792, 0.02), Vector3(0.46, 0.012, 0.32), Basis(Vector3.UP, deg_to_rad(8.0)), _mat(H_PAPER, 0.05))
	b.obox(dk + Vector3(0.05, 0.799, 0.02), Vector3(0.012, 0.004, 0.3), Basis(Vector3.UP, deg_to_rad(8.0)), _mat(Color("#7A6A54")))
	for k in 6:                                        # ruled lines (the text is a document, class B)
		b.obox(dk + Vector3(-0.07 + (k % 2) * 0.24, 0.8, -0.08 + int(k / 2.0) * 0.07), Vector3(0.17, 0.002, 0.006),
			Basis(Vector3.UP, deg_to_rad(8.0)), _mat(Color("#55606E")))
	b._obj = "pincenez"
	b.box(dk + Vector3(0.42, 0.8, -0.12), Vector3(0.12, 0.03, 0.05), Color("#2A2220"), 0.0, false)
	b._obj = ""
	b.cyl(dk + Vector3(-0.45, 0.78, -0.18), 0.07, 0.02, BO.BRASS.darkened(0.3), false, 12)
	b.cyl(dk + Vector3(-0.45, 0.8, -0.18), 0.012, 0.32, BO.BRASS.darkened(0.3), false, 8)
	b.box(dk + Vector3(-0.45, 1.14, -0.14), Vector3(0.3, 0.1, 0.14), Color("#2E5A3A"), 0.0, false, 0.6)   # green banker's shade
	b._omni(dk + Vector3(-0.35, 1.05, 0.0), H_WARM, 0.9, 3.5, true)
	b.anchor("HS-DOC-DESK", dk + Vector3(0.05, 0.8, 0.02), ["VP-DOC-1"], 0.42)
	_accent(dk + Vector3(0.05, 0.8, 0.02), 0.32, "VP-DOC-1", 1.2, 1.2, 2.4)
	# --- HS-DOC-KIT: the chest of drawers by the west wall, the oak medicine box with the balance lock on its lid
	var cm := Vector3(-14.32, F2, -79.4)
	b.box(cm + Vector3(0, 0.45, 0), Vector3(0.55, 0.9, 1.2), BO.WALNUT.darkened(0.05))
	for k in 3:
		b.box(cm + Vector3(0.28, 0.18 + k * 0.27, 0), Vector3(0.01, 0.2, 1.08), BO.WALNUT.darkened(0.2), 0.0, false)
		b.box(cm + Vector3(0.29, 0.18 + k * 0.27, 0), Vector3(0.02, 0.03, 0.12), BO.BRASS.darkened(0.4), 0.0, false)
	var kb := cm + Vector3(0.02, 0.9, 0.0)
	b._obj = "kit_box"
	b.box(kb + Vector3(0, 0.12, 0), Vector3(0.36, 0.24, 0.52), Color("#7A5A34"), 0.0, false)
	b._obj = "kit_table"
	b.box(kb + Vector3(0, 0.245, 0.06), Vector3(0.3, 0.006, 0.3), H_PAPER.darkened(0.08), 0.0, false, 0.04)   # the table under glass
	b.box(kb + Vector3(0, 0.25, 0.06), Vector3(0.31, 0.006, 0.31), Color.WHITE, 0.0, false).material_override = b._mat2(Color("#C9D4D6"), 0.05, 0.9, 0.0, 0.3)
	b._obj = "kit_lock"
	b.box(kb + Vector3(0, 0.29, -0.16), Vector3(0.03, 0.06, 0.03), BO.BRASS, 0.0, false).material_override = _brass()
	var beam := kb + Vector3(0, 0.325, -0.16)
	b.obox(beam + Vector3(0, 0, 0.0), Vector3(0.012, 0.012, 0.3), Basis(), _brass())        # the beam, arms 3 : 1 (notches)
	b.obox(beam + Vector3(0, 0, 0.075), Vector3(0.014, 0.014, 0.008), Basis(), _mat(Color("#2A2018")))  # the pivot
	for pz in [-0.075 - 0.075, 0.075 + 0.025]:
		b.cyl(beam + Vector3(0, -0.03, pz), 0.035, 0.008, BO.BRASS, false, 16).material_override = _brass()
	b._obj = "kit_note"
	b.box(kb + Vector3(0.12, 0.25, -0.2), Vector3(0.08, 0.004, 0.05), H_PAPER, 15.0, false, 0.05)          # «по рецепту. С. К.»
	b._obj = ""
	b.anchor("HS-DOC-KIT", kb + Vector3(0, 0.2, 0), ["VP-DOC-1"], 0.34)
	_accent(kb + Vector3(0, 0.25, 0), 0.3, "VP-DOC-1", 1.3, 1.1, 2.6)
	# open state (after DOC-02, close-up cu_doc_kit_open): lid up, the one vial, the letter under it
	var kopen := _show_node(["state:doc_kit_open"])
	var pv := _with(kopen)
	b._obj = "kit_inside"
	b.box(kb + Vector3(0, 0.21, 0), Vector3(0.32, 0.02, 0.48), Color("#3E2C1E"), 0.0, false)
	b._obj = "kit_letter"
	b.box(kb + Vector3(0, 0.226, 0.06), Vector3(0.16, 0.004, 0.22), Color("#E8DCC0"), 8.0, false, 0.05)
	b._obj = "kit_vial"
	b.cyl(kb + Vector3(0.02, 0.23, 0.05), 0.022, 0.1, Color("#3A5A6A"), false, 12).material_override = b._mat2(Color("#4A6E7E"), 0.08, 0.9, 0.05, 0.75)
	b.box(kb + Vector3(0.02, 0.27, 0.073), Vector3(0.03, 0.04, 0.002), H_PAPER, 0.0, false, 0.05)            # label (moon, scale — layer)
	b._obj = ""
	b._geo = pv
	# --- HS-DOC-SCALES (−7.0; −79.0), 0.8: the two-pan balance and the box of six brass cylinder weights
	var sc := Vector3(-7.0, F2, -79.0)
	b._table(sc, 0.8, 0.5, 0.8, BO.WALNUT)
	b._obj = "scales"
	b.box(sc + Vector3(-0.18, 0.81, 0), Vector3(0.18, 0.02, 0.14), BO.WALNUT.darkened(0.2), 0.0, false)
	b.cyl(sc + Vector3(-0.18, 0.82, 0), 0.012, 0.3, BO.BRASS, false, 8).material_override = _brass()
	b.box(sc + Vector3(-0.18, 1.12, 0), Vector3(0.36, 0.012, 0.012), BO.BRASS, 0.0, false).material_override = _brass()
	for px in [-0.17, 0.17]:
		b.box(sc + Vector3(-0.18 + px, 1.02, 0), Vector3(0.003, 0.2, 0.003), BO.BRASS, 0.0, false)
		b.cyl(sc + Vector3(-0.18 + px, 0.92, 0), 0.07, 0.01, BO.BRASS, false, 18).material_override = _brass()
	b._obj = "weights"
	b.box(sc + Vector3(0.2, 0.83, 0), Vector3(0.34, 0.06, 0.2), Color("#4A2E22"), 0.0, false)
	b.box(sc + Vector3(0.2, 0.86, 0), Vector3(0.32, 0.004, 0.18), H_VELVET, 0.0, false)
	# 20 … 1000 g; size ∝ mass^(1/3), the 500 g one = the cuckoo's weight (cylinder Ø 6 cm, 16 cm — the blockout cuckoo)
	var masses := [20, 50, 100, 200, 500, 1000]
	var wx := 0.06
	for i in masses.size():
		var k := pow(float(masses[i]) / 500.0, 1.0 / 3.0)
		var r := 0.03 * k
		_weight(sc + Vector3(wx + r, 0.862, 0.0), r, 0.16 * k)
		wx += 2.0 * r + 0.012
	b._obj = ""
	b.anchor("HS-DOC-SCALES", sc + Vector3(0.0, 0.95, 0), ["VP-DOC-1"], 0.36)
	_accent(sc + Vector3(0.05, 0.9, 0), 0.34, "VP-DOC-1", 1.2, 1.0, 2.6)
	# --- the open bag on the armchair (−11.5; −78.6): empty, brass plate «Д-р С. Корд»
	var ac := Vector3(-11.5, F2, -78.6)
	b.box(ac + Vector3(0, 0.22, 0), Vector3(0.8, 0.44, 0.75), H_LEATHER)
	b.box(ac + Vector3(0, 0.7, 0.3), Vector3(0.8, 0.6, 0.16), H_LEATHER)
	for sx in [-0.36, 0.36]:
		b.box(ac + Vector3(sx, 0.55, 0), Vector3(0.1, 0.25, 0.75), H_LEATHER.darkened(0.1))
	b._obj = "bag"
	b.box(ac + Vector3(0, 0.6, -0.02), Vector3(0.42, 0.28, 0.22), Color("#1E1A18"), 0.0, false)
	b.box(ac + Vector3(0, 0.75, -0.13), Vector3(0.42, 0.02, 0.1), Color("#2A2420"), -20.0, false)             # open jaws
	b.box(ac + Vector3(0, 0.75, 0.09), Vector3(0.42, 0.02, 0.1), Color("#2A2420"), 20.0, false)
	b.box(ac + Vector3(0, 0.61, -0.13), Vector3(0.11, 0.035, 0.004), BO.BRASS, 0.0, false).material_override = _brass(0.15)
	b._obj = ""
	b.anchor("HS-DOC-BAG", ac + Vector3(0, 0.62, -0.05), ["VP-DOC-1"], 0.3)
	# --- life: bed (N wall, west of the window; the NE corner stays free for the door), washstand (E), frock coat on a
	# stand (S), a pendant lamp
	var bd := Vector3(-11.95, F2, -82.95)
	b.box(bd + Vector3(0, 0.25, 0), Vector3(1.4, 0.5, 2.0), BO.WALNUT)
	b.box(bd + Vector3(0, 0.55, 0.05), Vector3(1.34, 0.12, 1.86), Color("#C9C2B2"), 0.0, false)
	b.box(bd + Vector3(0, 0.63, 0.25), Vector3(1.38, 0.06, 1.5), Color("#4A5A44"), 0.0, false)                # smooth cover, made
	b.box(bd + Vector3(0, 0.66, -0.75), Vector3(0.9, 0.12, 0.35), Color("#DAD4C6"), 0.0, false)              # pillow
	b.box(bd + Vector3(0, 0.75, -0.98), Vector3(1.4, 1.0, 0.08), BO.WALNUT.darkened(0.1), 0.0, false)
	b.box(Vector3(-10.72, F2 + 0.3, -83.55), Vector3(0.45, 0.6, 0.38), BO.WALNUT)                               # night table
	b.cyl(Vector3(-10.72, F2 + 0.6, -83.55), 0.05, 0.25, BO.BRASS.darkened(0.35), false, 8)
	b._lamp_shade(Vector3(-10.72, F2 + 0.92, -83.55), Vector3(0.2, 0.14, 0.2), 1.8)
	b._omni(Vector3(-10.72, F2 + 1.1, -83.1), H_WARM, 0.6, 4.0, false)
	var ws := Vector3(-4.95, F2, -80.4)
	b.box(ws + Vector3(0, 0.42, 0), Vector3(0.48, 0.84, 0.8), BO.WALNUT.darkened(0.05))
	b.cyl(ws + Vector3(0, 0.84, 0), 0.17, 0.08, Color("#D9D4C8"), false, 18)
	b.cyl(ws + Vector3(0.0, 0.84, 0.28), 0.06, 0.24, Color("#D9D4C8"), false, 12)
	b.box(ws + Vector3(0.2, 1.55, 0), Vector3(0.03, 0.6, 0.45), Color("#9AA6A8"), 0.0, false, 0.05)          # mirror
	var cs := Vector3(-9.2, F2, -78.45)
	b.cyl(cs, 0.18, 0.03, BO.WALNUT, false, 10)
	b.cyl(cs, 0.025, 1.75, BO.WALNUT, false, 8)
	b.box(cs + Vector3(0, 1.25, 0.0), Vector3(0.5, 0.95, 0.18), Color("#26262A"), 0.0, false)                # frock coat
	b.box(cs + Vector3(0, 1.72, 0), Vector3(0.4, 0.06, 0.1), Color("#1A1A1E"), 0.0, false)
	var pend := Vector3(-11.0, 0, -80.6)                 # pendant lamp off the viewpoint's axis (the zenith stays clean)
	b.capsule(Vector3(pend.x, C2, pend.z), Vector3(pend.x, C2 - 0.7, pend.z), 0.008, _mat(BO.IRON))
	b._lamp_shade(Vector3(pend.x, C2 - 0.75, pend.z), Vector3(0.3, 0.12, 0.3), 1.6)
	b._omni(Vector3(pend.x, C2 - 1.0, pend.z), H_WARM, 0.85, 8.0, false)
	b._omni(Vector3(-11.5, F2 + 2.0, -80.0), Color("#E4D8CC"), 0.25, 7.0, false)
	_mark("VP-DOC-1", "VP-GAL-1", Vector2(-4.5, -83.0), F2)


func _rug2(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	b.box(Vector3((x0 + x1) * 0.5, F2 + 0.018, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.016, z1 - z0), col, 0.0, false)
	var w := 0.12
	for zz in [z0 + w * 0.5, z1 - w * 0.5]:
		b.box(Vector3((x0 + x1) * 0.5, F2 + 0.022, zz), Vector3(x1 - x0, 0.012, w), col.darkened(0.3), 0.0, false)
	for xx in [x0 + w * 0.5, x1 - w * 0.5]:
		b.box(Vector3(xx, F2 + 0.022, (z0 + z1) * 0.5), Vector3(w, 0.012, z1 - z0), col.darkened(0.3), 0.0, false)


## Casing on one face of an x-wall opening at a level (the house _casing is for the ground floor).
func _casing2(ax: String, o: float, c: float, w: float, h: float, col: Color, base: float = F2) -> void:
	if ax == "x":
		b.box(Vector3(o, base + h + 0.06, c), Vector3(0.04, 0.12, w + 0.24), col, 0.0, false)
		b.box(Vector3(o, base + h * 0.5, c - w * 0.5 - 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
		b.box(Vector3(o, base + h * 0.5, c + w * 0.5 + 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
	else:
		b.box(Vector3(c, base + h + 0.06, o), Vector3(w + 0.24, 0.12, 0.04), col, 0.0, false)
		b.box(Vector3(c - w * 0.5 - 0.06, base + h * 0.5, o), Vector3(0.12, h, 0.04), col, 0.0, false)
		b.box(Vector3(c + w * 0.5 + 0.06, base + h * 0.5, o), Vector3(0.12, h, 0.04), col, 0.0, false)


## A door leaf turned `ang` degrees from its closed direction `along` (from the hinge) towards `into`.
func _leaf2(hinge: Vector3, along: Vector3, into: Vector3, ang: float, w: float, h: float, col: Color, glass: bool = false) -> Node3D:
	var root := Node3D.new()
	root.position = hinge
	b._geo.add_child(root)
	var a := deg_to_rad(ang)
	var dir := (along * cos(a) + into * sin(a)).normalized()
	var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var c := dir * w * 0.5 + Vector3(0, h * 0.5, 0)
	b.obox(c, Vector3(w, h, 0.05), bas, _mat(col), root)
	if glass:
		for k in 2:
			b.obox(c + Vector3(0, -h * 0.22 + k * h * 0.47, 0), Vector3(w - 0.2, h * 0.36, 0.06), bas, _dusk_glass(), root)
	else:
		for k in 2:
			b.obox(c + Vector3(0, -h * 0.2 + k * h * 0.42, 0), Vector3(w - 0.24, h * 0.34, 0.06), bas, _mat(col.darkened(0.12)), root)
	b.obox(c + dir * (w * 0.4) + Vector3(0, -0.05, 0), Vector3(0.04, 0.04, 0.1), bas, _mat(BO.BRASS.darkened(0.2)), root)
	return root


func _doc_window() -> void:
	b._room("doc")
	var c := -9.8
	var y0 := F2 + 0.9
	var y1 := F2 + 2.6
	var wd := 1.1
	var fr := _mat(H_FRAME)
	for side in [-1.0, 1.0]:
		var o: float = -84.0 + TX * 0.5 + side * (TX * 0.5 + 0.03)
		b.obox(Vector3(c, y1 + 0.045, o), Vector3(wd + 0.18, 0.09, 0.05), Basis(), fr)
		b.obox(Vector3(c, y0 - 0.045, o), Vector3(wd + 0.18, 0.09, 0.05), Basis(), fr)
		b.obox(Vector3(c - wd * 0.5 - 0.045, (y0 + y1) * 0.5, o), Vector3(0.09, y1 - y0, 0.05), Basis(), fr)
		b.obox(Vector3(c + wd * 0.5 + 0.045, (y0 + y1) * 0.5, o), Vector3(0.09, y1 - y0, 0.05), Basis(), fr)
	b.obox(Vector3(c, (y0 + y1) * 0.5, -84.0 + TX * 0.5), Vector3(wd, y1 - y0, 0.02), Basis(), _dusk_glass())
	b.obox(Vector3(c, (y0 + y1) * 0.5, -84.0 + TX * 0.5), Vector3(0.04, y1 - y0, 0.04), Basis(), fr)
	b.obox(Vector3(c, y0 + (y1 - y0) * 0.6, -84.0 + TX * 0.5), Vector3(wd, 0.04, 0.04), Basis(), fr)
	b.obox(Vector3(c, y0 - 0.02, -84.0 + TX + 0.08), Vector3(wd + 0.3, 0.04, 0.18), Basis(), _mat(H_FRAME.darkened(0.2)))
	for sx in [-1.0, 1.0]:                                  # curtains open, dark green
		b.box(Vector3(c + sx * (wd * 0.5 + 0.2), F2 + 1.75, -84.0 + TX + 0.1), Vector3(0.36, 3.0, 0.05), Color("#2E3A2A"), 0.0, false)
	b.anchor("HS-DOC-WINDOW", Vector3(c, (y0 + y1) * 0.5, -84.0 + TX + 0.05), ["VP-DOC-1"], 0.6)


# ================================================================== VP-CONS-1: the orangery (5.2)

func _orangery() -> void:
	var r: Node3D = b._room("orangery")
	for ch in r.get_children():
		ch.free()
	var x0 := -9.5
	var x1 := -4.5
	var z0 := -89.0
	var z1 := -84.0
	var yr0 := F + 3.45      # lean-to roof: high at the house wall …
	var yr1 := F + 2.75      # … low at the north glass
	b.box(Vector3(-7.0, F * 0.5, -86.5), Vector3(5.0, F, 5.0), BO.STONE_DARK)
	for i in 10:                                         # floor: terracotta tiles in a check
		for j in 10:
			var tc := TERRACOTTA if (i + j) % 2 == 0 else TERRACOTTA.darkened(0.15)
			b.box(Vector3(x0 + 0.25 + i * 0.5, F + 0.005, z0 + 0.25 + j * 0.5), Vector3(0.49, 0.01, 0.49), tc, 0.0, false)
	# south: brick face of the house wall (the door hole x −8.15…−7.05, 2.3 high); west: blind brick wall to the salon
	var bz := -84.0 - 0.02
	b.box(Vector3((x0 + -8.15) * 0.5, F + yr0 * 0.5 - F * 0.5, bz), Vector3(-8.15 - x0, yr0 - F, 0.04), BRICK_IN, 0.0, false)
	b.box(Vector3((-7.05 + x1) * 0.5, F + (yr0 - F) * 0.5, bz), Vector3(x1 - -7.05, yr0 - F, 0.04), BRICK_IN, 0.0, false)
	b.box(Vector3(-7.6, (F + 2.3 + yr0) * 0.5, bz), Vector3(1.1, yr0 - F - 2.3, 0.04), BRICK_IN, 0.0, false)
	b.box(Vector3(x0 + 0.1, F + (yr0 - F) * 0.5, -86.5), Vector3(0.2, yr0 - F, 5.0), BRICK_IN.darkened(0.08))
	_casing2("z", bz - 0.02, -7.6, 1.1, 2.3, BO.WALNUT.darkened(0.2), F)
	# north and east: low brick knee wall, then glass in a cast-iron frame; 6 bays per side (crosscheck DOC-1, GARD-1)
	var knee := 0.45
	var gm: StandardMaterial3D = _dusk_glass()     # QA r1 С5: dusk behind the glass, not a pale day
	var im := _mat(CAST_IRON)
	b.box(Vector3(-7.0, F + knee * 0.5, z0 + 0.1), Vector3(5.0, knee, 0.2), BRICK_IN)
	b.box(Vector3(x1 - 0.1, F + knee * 0.5, -86.5), Vector3(0.2, knee, 5.0), BRICK_IN)
	var yn := F + knee
	b.obox(Vector3(-7.0, (yn + yr1) * 0.5, z0 + 0.05), Vector3(5.0, yr1 - yn, 0.02), Basis(), gm)
	for k in 7:
		var xx := x0 + k * 5.0 / 6.0
		b.obox(Vector3(xx, (yn + yr1) * 0.5, z0 + 0.05), Vector3(0.05, yr1 - yn, 0.07), Basis(), im)
	b.obox(Vector3(-7.0, yn + 1.25, z0 + 0.05), Vector3(5.0, 0.04, 0.06), Basis(), im)
	b.obox(Vector3(-7.0, yr1, z0 + 0.05), Vector3(5.1, 0.08, 0.1), Basis(), im)
	# east glass: top follows the roof slope (a trapezoid as a box + sloped top bar)
	var slope := Basis(Vector3.RIGHT, -atan2(yr0 - yr1, z1 - z0))
	for k in 7:
		var zz := z0 + k * 5.0 / 6.0
		var top := yr1 + (yr0 - yr1) * (zz - z0) / (z1 - z0)
		b.obox(Vector3(x1 - 0.05, (yn + top) * 0.5, zz), Vector3(0.07, top - yn, 0.05), Basis(), im)
		if k < 6:
			var zm := zz + 5.0 / 12.0
			var tm := yr1 + (yr0 - yr1) * (zm - z0) / (z1 - z0)
			b.obox(Vector3(x1 - 0.05, (yn + tm) * 0.5, zm), Vector3(0.02, tm - yn, 5.0 / 6.0), Basis(), gm)
	b.obox(Vector3(x1 - 0.05, yn + 1.25, -86.5), Vector3(0.06, 0.04, 5.0), Basis(), im)
	# roof: glass on rafters running down to the north, 6 bays
	var rlen := Vector2(z1 - z0, yr0 - yr1).length()
	var rc := Vector3(-7.0, (yr0 + yr1) * 0.5 + 0.02, -86.5)
	b.obox(rc, Vector3(5.0, 0.02, rlen), slope, gm)
	for k in 7:
		b.obox(Vector3(x0 + k * 5.0 / 6.0, rc.y - 0.04, rc.z), Vector3(0.05, 0.07, rlen), slope, im)
	b.obox(Vector3(-7.0, yr0 - 0.02, z1 - 0.05), Vector3(5.0, 0.1, 0.1), Basis(), im)
	b.box(Vector3(-7.0, yr1 - 0.06, z0 - 0.08), Vector3(5.2, 0.1, 0.16), CAST_IRON, 0.0, false)                 # gutter
	# the outer glazed double door in the north glass (−7.0; −89.0), bolted outside (DLG-CONS-006)
	b._obj = "outdoor"
	for sx in [-1.0, 1.0]:
		b.obox(Vector3(-7.0 + sx * 0.3, F + 1.15, z0 + 0.06), Vector3(0.58, 2.3, 0.04), Basis(), im)
		b.obox(Vector3(-7.0 + sx * 0.3, F + 1.25, z0 + 0.06), Vector3(0.44, 1.9, 0.05), Basis(), gm)
	b.box(Vector3(-7.0, F + 1.1, z0 - 0.04), Vector3(0.9, 0.05, 0.03), BO.IRON.lightened(0.1), 0.0, false)        # the bolt outside
	b.box(Vector3(-7.45, F + 1.1, z0 - 0.06), Vector3(0.06, 0.12, 0.05), BO.IRON, 0.0, false)
	b._obj = ""
	b.anchor("HS-CONS-OUTDOOR", Vector3(-7.0, F + 1.2, z0 + 0.1), ["VP-CONS-1"], 0.65)
	# --- HS-CONS-PALM (−8.6; −88.2): the big palm in its tub, scraps of paper in the soil and on the stand (#9)
	var pt := Vector3(-8.6, F, -88.2)
	b.box(pt + Vector3(0, 0.08, 0), Vector3(0.9, 0.16, 0.9), Color("#4A3A2C"))                                  # stand
	b._obj = "palm_tub"
	b.cyl(pt + Vector3(0, 0.16, 0), 0.36, 0.5, Color("#6A4A30"), true, 16, 0.42)
	b.cyl(pt + Vector3(0, 0.64, 0), 0.4, 0.03, Color("#2E2218"), false, 16)                                  # soil
	b._obj = "palm_scraps"
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	for k in 7:
		var a := rng.randf() * TAU
		var rr := rng.randf_range(0.08, 0.3)
		b.box(pt + Vector3(cos(a) * rr, 0.68, sin(a) * rr), Vector3(0.06, 0.004, 0.045), H_PAPER if k % 2 == 0 else Color("#DCE6F0"), rng.randf() * 180.0, false, 0.06)
	for k in 2:
		b.box(pt + Vector3(0.36 + k * 0.05, 0.165, 0.2 - k * 0.12), Vector3(0.05, 0.004, 0.04), H_PAPER, 30.0 + k * 50.0, false, 0.06)
	b._obj = ""
	b.cyl(pt + Vector3(0, 0.66, 0), 0.09, 1.7, Color("#5A4632"), false, 10, 0.06)
	for k in 9:
		var a2 := TAU * k / 9.0
		var tip := pt + Vector3(cos(a2) * 1.15, 2.05 - (k % 3) * 0.25, sin(a2) * 1.15)
		var bs := pt + Vector3(0, 2.35, 0)
		b.capsule(bs, tip, 0.012, _mat(LEAF.darkened(0.1)))
		var mid := (bs + tip) * 0.5
		var dd := (tip - bs).normalized()
		b.obox(mid, Vector3(0.38, 0.01, 1.15), Basis.looking_at(dd, Vector3.UP), _mat(LEAF.lightened(0.05 * (k % 2))))
	var f9 := _face_vp(pt, "VP-CONS-1")             # plates turned to the viewpoint (QA r1 Н7: 5 and 9 unreadable)
	_plate(pt + Vector3(sin(deg_to_rad(f9)) * 0.45, 0.48, -cos(deg_to_rad(f9)) * 0.45), f9, "9")
	b.anchor("HS-CONS-PALM", pt + Vector3(0, 0.66, 0), ["VP-CONS-1"], 0.42)
	_accent(pt + Vector3(0, 0.68, 0), 0.4, "VP-CONS-1", 1.0, 1.4, 3.0)
	# --- HS-CONS-PLANTS: plants 1–9, white enamel plates with large numbers; W shelf 1–4, a fern on a stand 5,
	# N shelf (east of the door) 6–7, a citrus tub 8 by the east glass, the palm 9
	var shw := Vector3(-9.15, F, -86.45)
	b.box(shw + Vector3(0, 0.72, 0), Vector3(0.42, 0.04, 2.9), BO.WALNUT.darkened(0.1))
	for zz in [-1.4, 1.4]:
		b.box(shw + Vector3(0, 0.36, zz), Vector3(0.4, 0.72, 0.05), BO.WALNUT.darkened(0.15), 0.0, false)
	b.box(shw + Vector3(0, 0.25, 0), Vector3(0.4, 0.03, 2.85), BO.WALNUT.darkened(0.15), 0.0, false)
	var shn := Vector3(-5.55, F, -88.6)
	b.box(shn + Vector3(0, 0.72, 0), Vector3(1.5, 0.04, 0.42), BO.WALNUT.darkened(0.1))
	for xx in [-0.72, 0.72]:
		b.box(shn + Vector3(xx, 0.36, 0), Vector3(0.05, 0.72, 0.4), BO.WALNUT.darkened(0.15), 0.0, false)
	var plants := [
		[shw + Vector3(0, 0.74, -1.05), 90.0, "1"], [shw + Vector3(0, 0.74, -0.35), 90.0, "2"],
		[shw + Vector3(0, 0.74, 0.35), 90.0, "3"], [shw + Vector3(0, 0.74, 1.05), 90.0, "4"],
		[Vector3(-8.9, F + 0.55, -84.75), _face_vp(Vector3(-8.9, F, -84.75), "VP-CONS-1"), "5"],
		[shn + Vector3(-0.38, 0.74, 0), 180.0, "6"], [shn + Vector3(0.38, 0.74, 0), 180.0, "7"],
	]
	b.box(Vector3(-8.9, F + 0.27, -84.75), Vector3(0.36, 0.54, 0.36), BO.WALNUT.darkened(0.15))              # fern stand
	for i in plants.size():
		var pp: Vector3 = plants[i][0]
		b.cyl(pp, 0.13, 0.2, TERRACOTTA, false, 12, 0.16)
		b.ellipsoid(pp + Vector3(0, 0.42, 0), Vector3(0.24, 0.26 + (i % 3) * 0.05, 0.24), LEAF.lerp(BO.MOSS, 0.3 * (i % 2)))
		var face := deg_to_rad(float(plants[i][1]))
		_plate(pp + Vector3(sin(face) * 0.17, 0.1, -cos(face) * 0.17) * Vector3(1, 1, 1), float(plants[i][1]), str(plants[i][2]))
	var ct := Vector3(-5.35, F, -85.9)
	b.cyl(ct, 0.28, 0.45, Color("#5A4632"), true, 4)                                                          # citrus in a square tub
	b.ellipsoid(ct + Vector3(0, 1.0, 0), Vector3(0.45, 0.55, 0.45), LEAF.darkened(0.05))
	for k in 6:
		var a3 := TAU * k / 6.0
		b.ellipsoid(ct + Vector3(cos(a3) * 0.33, 0.95 + (k % 2) * 0.2, sin(a3) * 0.33), Vector3(0.035, 0.035, 0.035), Color("#D9882A"))
	_plate(ct + Vector3(-0.29, 0.3, 0.0), 270.0, "8")
	b.anchor("HS-CONS-PLANTS", shw + Vector3(0.0, 1.0, 0), ["VP-CONS-1"], 1.4)
	# --- HS-CONS-PIPES (−5.6; −84.1): the pipe scheme in a frame at 1.4, the brass valves below at 1.0, the schedule
	var pw := Vector3(-5.6, F, -84.0 - 0.045)
	b._obj = "pipe_scheme"
	b.box(pw + Vector3(0, 1.45, -0.01), Vector3(0.62, 0.46, 0.03), BO.WALNUT, 0.0, false)
	b.box(pw + Vector3(0, 1.45, -0.03), Vector3(0.54, 0.38, 0.005), H_PAPER, 0.0, false, 0.05)
	var ink := Color("#2A3440")
	b.box(pw + Vector3(0, 1.58, -0.034), Vector3(0.01, 0.05, 0.002), ink, 0.0, false)                          # pump → 3 → 9
	b.box(pw + Vector3(0, 1.555, -0.034), Vector3(0.34, 0.008, 0.002), ink, 0.0, false)
	for i in 3:
		var bx := -0.17 + i * 0.17
		b.box(pw + Vector3(bx, 1.5, -0.034), Vector3(0.008, 0.1, 0.002), ink, 0.0, false)
		b.box(pw + Vector3(bx, 1.45, -0.034), Vector3(0.12, 0.008, 0.002), ink, 0.0, false)
		for j in 3:
			b.box(pw + Vector3(bx - 0.055 + j * 0.055, 1.38, -0.034), Vector3(0.006, 0.13, 0.002), ink, 0.0, false)
	b._obj = "valves"
	b.box(pw + Vector3(-0.05, F * 0.0 + 1.0, -0.06), Vector3(1.2, 0.05, 0.05), Color("#6E5A3A"), 0.0, false)  # the manifold
	for i in 12:
		var vx := -0.6 + 0.05 + i * 0.1
		b.box(pw + Vector3(vx, 0.96, -0.08), Vector3(0.02, 0.08, 0.02), Color("#6E5A3A"), 0.0, false)
		b.disc(pw + Vector3(vx, 1.07, -0.09), 0.032, 0.01, 180.0, BO.BRASS).material_override = _brass(0.15)
	b._obj = "schedule"
	b.box(pw + Vector3(0.62, 1.35, -0.02), Vector3(0.3, 0.4, 0.004), H_PAPER.darkened(0.04), 0.0, false, 0.05)
	for k in 5:
		b.box(pw + Vector3(0.62, 1.48 - k * 0.06, -0.024), Vector3(0.26, 0.003, 0.002), Color("#8A8478"), 0.0, false)
	b._obj = ""
	b.anchor("HS-CONS-PIPES", pw + Vector3(0.0, 1.3, -0.05), ["VP-CONS-1"], 0.55)
	_accent(pw + Vector3(0.05, 1.25, 0), 0.6, "VP-CONS-1", 1.3, 1.0, 2.8)
	# --- HS-CONS-PUMP (−4.9; −84.6): cast-iron cabinet with the pump handle, a door with no keyhole
	var pm := Vector3(-4.95, F, -84.6)
	b._obj = "pump"
	b.box(pm + Vector3(0, 0.45, 0), Vector3(0.48, 0.9, 0.44), Color("#3A3E3A"))
	b.box(pm + Vector3(-0.245, 0.45, 0), Vector3(0.01, 0.7, 0.34), Color("#2E322E"), 0.0, false)               # the door, W face
	b.cyl(pm + Vector3(0.05, 0.9, 0), 0.05, 0.12, CAST_IRON, false, 10)
	b.capsule(pm + Vector3(0.05, 1.02, 0), pm + Vector3(-0.3, 1.25, 0.0), 0.016, _mat(CAST_IRON))
	b.box(pm + Vector3(-0.3, 1.25, 0), Vector3(0.05, 0.05, 0.12), BO.WALNUT, 0.0, false)
	b._obj = ""
	b.anchor("HS-CONS-PUMP", pm + Vector3(-0.1, 0.55, 0), ["VP-CONS-1"], 0.4)
	b.capsule(pm + Vector3(-0.2, 0.1, 0.22), Vector3(-6.4, F + 0.06, -84.4), 0.02, _mat(Color("#6E5A3A")))       # pipe runs
	b.capsule(Vector3(-6.4, F + 0.06, -84.4), Vector3(-8.8, F + 0.06, -84.4), 0.02, _mat(Color("#6E5A3A")))
	var pump_open := _show_node(["state:pump_open"])
	var pv := _with(pump_open)
	b._obj = "garden_book"
	b.box(pm + Vector3(-0.1, 0.42, 0), Vector3(0.2, 0.03, 0.15), Color("#4A3A2A"), 0.0, false)
	b._obj = ""
	b._geo = pv
	# --- bench by the east glass (−5.0; −87.6): two cups, a plaid, the lamp (lit — Clara lights it on entering)
	var bn := Vector3(-5.05, F, -87.6)
	b.box(bn + Vector3(0, 0.42, 0), Vector3(0.45, 0.06, 1.5), BO.WALNUT)
	for zz in [-0.65, 0.65]:
		b.box(bn + Vector3(0, 0.2, zz), Vector3(0.4, 0.4, 0.06), BO.IRON, 0.0, false)
	b.box(bn + Vector3(0.05, 0.47, 0.25), Vector3(0.4, 0.05, 0.6), Color("#6A3A2E"), 8.0, false)                 # plaid
	for k in 2:
		b.cyl(bn + Vector3(-0.05, 0.45, -0.25 - k * 0.2), 0.035, 0.065, BO.IVORY.darkened(0.15), false, 12, 0.045)
	b.cyl(bn + Vector3(0, 0.45, -0.6), 0.06, 0.08, BO.BRASS.darkened(0.3), false, 10)
	b.anchor("HS-CONS-BENCH", bn + Vector3(0, 0.5, -0.3), ["VP-CONS-1"], 0.45)
	var lit := _show_node(["VP-CONS-1", "state:orangery_open", "state:orangery_lit"])
	var pl := _with(lit)
	b.cyl(bn + Vector3(0, 0.53, -0.6), 0.05, 0.16, BO.LAMP, false, 10).material_override = _mat(BO.LAMP, 2.6)
	b._omni(bn + Vector3(-0.2, 0.9, -0.6), H_WARM, 1.6, 6.0, true)
	b._omni(Vector3(-7.0, F + 2.6, -86.5), H_WARM, 0.45, 6.0, false)
	b._geo = pl
	b._omni(Vector3(-7.0, F + 2.2, -86.0), Color("#C8CED8"), 0.12, 7.0, false)        # the dusk through the glass
	_mark("VP-CONS-1", "VP-LIV-1", Vector2(-7.6, -84.0), F)


## Heading (clockwise from north) from p towards a zone 4 viewpoint.
func _face_vp(p: Vector3, vp: String) -> float:
	var e: Vector2 = VP4[vp]
	return fposmod(rad_to_deg(atan2(e.x - p.x, -(e.y - p.z))), 360.0)


## White enamel number plate on a stick facing a heading (numbers 1–9 are fixed: painted, spec 10.2).
func _plate(pos: Vector3, facing: float, txt: String) -> void:
	var bas := Basis(Vector3.UP, deg_to_rad(-facing))
	b._obj = "plate_" + txt
	b.obox(pos, Vector3(0.11, 0.08, 0.008), bas, _mat(BO.IVORY, 0.08))
	var fwd: Vector3 = bas * Vector3(0, 0, -1)
	b._digits(txt, pos + fwd * 0.006, 180.0 - facing, 0.07, Color("#14110E"))
	b._obj = ""


# ================================================================== garden: path, maze, plaza, chapel (v0.4)

## The zone 1 hedge north of the garden-gate corridor (z −43, x 13…35) gets the opening of the path to the north.
func _hedge_gap() -> void:
	var g: Node = b.get_node("Geometry")
	if _remove_box(g, Vector3(24, 0.85, -43.0), Vector3(22, 1.7, 1.1)) == 0:
		return
	var gx0 := PATH_X - 0.9
	var gx1 := PATH_X + 0.9
	b.box(Vector3((13.0 + gx0) * 0.5, 0.85, -43.0), Vector3(gx0 - 13.0, 1.7, 1.1), BO.HEDGE)
	b.box(Vector3((gx1 + 35.0) * 0.5, 0.85, -43.0), Vector3(35.0 - gx1, 1.7, 1.1), BO.HEDGE)


func _gravel(a: Vector2, c: Vector2, w: float) -> void:
	var d := c - a
	var mid := (a + c) * 0.5
	var ang := rad_to_deg(atan2(d.x, -d.y))
	b.box(Vector3(mid.x, b.h(mid.x, mid.y) + 0.025, mid.y), Vector3(w, 0.05, d.length() + w), GRAVEL_EVE, ang, false)


func _paths() -> void:
	_gravel(Vector2(13.4, -41.15), Vector2(PATH_X, -41.15), 1.6)
	_gravel(Vector2(PATH_X, -41.15), Vector2(PATH_X, PATH_Z), 1.6)
	_gravel(Vector2(PATH_X, PATH_Z), Vector2(-6.0, PATH_Z), 1.8)
	_gravel(Vector2(9.0, PATH_Z), Vector2(9.0, MZ_Z0 + 0.3), 1.6)


func _hedge(a: Vector2, c: Vector2, col: Color = HEDGE_DARK, h: float = HEDGE_H) -> void:
	var d := c - a
	var mid := (a + c) * 0.5
	var horiz := absf(d.x) > absf(d.y)
	var sz := Vector3(absf(d.x) + HEDGE_T, h, HEDGE_T) if horiz else Vector3(HEDGE_T, h, absf(d.y) + HEDGE_T)
	var m: MeshInstance3D = b.box(Vector3(mid.x, h * 0.5, mid.y), sz, col)
	m.set_meta("z4_mask", "hedge")


func _cell_xz(i: int, j: int) -> Vector2:
	return Vector2(MZ_X0 + (i + 0.5) * MZ_CELL, MZ_Z0 - (j + 0.5) * MZ_CELL)


## The 3D maze is a picture of a maze, not the puzzle (the plan on the plaque is the values layer of MAZE-01): an 11 ×
## 11 grid carved by a fixed-seed backtracker around the round plaza, the gate at cell (5, 0), the plaza opened to
## the south (5, 2) and to the north axis (the chapel). Hedges 2.2 m, paths ~1.3 m.
func _maze() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var rr := PLAZA_R + 0.9                       # the ring hedge around the plaza
	var inner := {}                               # cells inside the ring: no grid hedges
	var axis := {Vector2i(5, 9): true, Vector2i(5, 10): true}    # corridor plaza → iron gate → chapel
	for i in MZ_N:
		for j in MZ_N:
			if _cell_xz(i, j).distance_to(MZ_C) < rr:
				inner[Vector2i(i, j)] = true
	var open := {}
	var seen := {Vector2i(5, 0): true}
	var stack := [Vector2i(5, 0)]
	while not stack.is_empty():
		var cur: Vector2i = stack.back()
		var nb := []
		for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = cur + dd
			if n.x < 0 or n.y < 0 or n.x >= MZ_N or n.y >= MZ_N or seen.has(n) or inner.has(n) or axis.has(n):
				continue
			nb.append(n)
		if nb.is_empty():
			stack.pop_back()
			continue
		var nx: Vector2i = nb[rng.randi() % nb.size()]
		open[_wkey(cur, nx)] = true
		seen[nx] = true
		stack.append(nx)
	open[_wkey(Vector2i(5, 9), Vector2i(5, 10))] = true
	var hm := HEDGE_DARK
	# outer hedge with the gate (south, x 8…10) and the iron chapel gate (north, x 8…10)
	_hedge(Vector2(MZ_X0, MZ_Z0), Vector2(8.0, MZ_Z0))
	_hedge(Vector2(10.0, MZ_Z0), Vector2(MZ_X1, MZ_Z0))
	_hedge(Vector2(MZ_X0, MZ_Z1), Vector2(8.0, MZ_Z1))
	_hedge(Vector2(10.0, MZ_Z1), Vector2(MZ_X1, MZ_Z1))
	_hedge(Vector2(MZ_X0, MZ_Z0), Vector2(MZ_X0, MZ_Z1))
	_hedge(Vector2(MZ_X1, MZ_Z0), Vector2(MZ_X1, MZ_Z1))
	for i in MZ_N:
		for j in MZ_N:
			var c := Vector2i(i, j)
			var x0 := MZ_X0 + i * MZ_CELL
			var zs := MZ_Z0 - j * MZ_CELL
			for nbw in [[Vector2i(i, j - 1), Vector2(x0, zs), Vector2(x0 + MZ_CELL, zs)], [Vector2i(i - 1, j), Vector2(x0, zs), Vector2(x0, zs - MZ_CELL)]]:
				var o: Vector2i = nbw[0]
				if o.x < 0 or o.y < 0:
					continue
				if open.has(_wkey(c, o)) or (inner.has(c) and inner.has(o)):
					continue
				var a: Vector2 = nbw[1]
				var e2: Vector2 = nbw[2]
				if ((a + e2) * 0.5).distance_to(MZ_C) < rr + 0.4:
					continue                       # the ring hedge bounds the plaza there
				_hedge(a, e2, hm)
	# the plaza ring: hedge segments on a circle, open to the south (from the maze) and to the north axis
	var nseg := 28
	for k in nseg:
		var a0 := TAU * k / nseg
		var a1 := TAU * (k + 1) / nseg
		var am := (a0 + a1) * 0.5
		var deg := fposmod(rad_to_deg(am), 360.0)          # 0 = north (−z), clockwise
		if deg < 9.0 or deg > 351.0 or absf(deg - 180.0) < 9.0:
			continue
		var p0 := MZ_C + Vector2(sin(a0), -cos(a0)) * rr
		var p1 := MZ_C + Vector2(sin(a1), -cos(a1)) * rr
		var pm := (p0 + p1) * 0.5
		var m: MeshInstance3D = b.box(Vector3(pm.x, HEDGE_H * 0.5, pm.y), Vector3(p0.distance_to(p1) + 0.12, HEDGE_H, HEDGE_T), hm, rad_to_deg(am))
		m.set_meta("z4_mask", "hedge")
	# the gate of the maze (9; −98): wrought iron, two stone posts; the plaque with the plan on the right post
	for sx in [-1.0, 1.0]:
		var gp: MeshInstance3D = b.box(Vector3(MZ_GATE.x + sx * 1.05, 1.2, MZ_GATE.y), Vector3(0.4, 2.4, 0.4), BO.STONE)
		gp.set_meta("z4_mask", "hedge")
	b._obj = "maze_gate"
	for k in 9:
		var bar: MeshInstance3D = b.box(Vector3(MZ_GATE.x - 0.8 + k * 0.2, 0.95, MZ_GATE.y), Vector3(0.025, 1.8, 0.025), BO.IRON, 0.0, false)
		bar.set_meta("z4_mask", "hedge")
	for yy in [0.2, 1.0, 1.82]:
		b.box(Vector3(MZ_GATE.x, yy, MZ_GATE.y), Vector3(1.7, 0.04, 0.04), BO.IRON, 0.0, false)
	b._obj = ""
	b.anchor("HS-GARD-GATE", Vector3(MZ_GATE.x, 1.1, MZ_GATE.y), ["VP-GARD-1"], 0.9)
	# the plaque on its own lectern right of the gate, turned to VP-GARD-1 (~35°: apart from the gate mark at 0°)
	var pq := Vector3(11.2, 0.0, -97.1)
	var pb := Basis(Vector3.UP, atan2(VP4["VP-GARD-1"].x - pq.x, VP4["VP-GARD-1"].y - pq.z))
	b.box(pq + Vector3(0, 0.6, 0), Vector3(0.14, 1.2, 0.14), BO.STONE_DARK, 0.0, false)
	b._obj = "plan_plaque"
	b.obox(pq + pb * Vector3(0, 1.3, 0.04), Vector3(0.5, 0.36, 0.03), pb * Basis(Vector3.RIGHT, deg_to_rad(-25.0)), _brass(0.2))
	b.obox(pq + pb * Vector3(0, 1.3, 0.06), Vector3(0.44, 0.3, 0.006), pb * Basis(Vector3.RIGHT, deg_to_rad(-25.0)), _mat(Color("#D8CBA4"), 0.1))
	b._obj = ""
	b.anchor("HS-GARD-PLAN", pq + pb * Vector3(0, 1.3, 0.06), ["VP-GARD-1"], 0.32)
	# the first fork post behind the gate (9; −100.5): an empty medallion (the sign is a values layer)
	var fp := Vector3(9.0, 0.0, -100.5)
	b.box(fp + Vector3(0, 0.55, 0), Vector3(0.12, 1.1, 0.12), BO.STONE_DARK, 0.0, false).set_meta("z4_mask", "hedge")
	b._obj = "fork_sign_1"
	b.disc(fp + Vector3(0, 1.0, 0.07), 0.09, 0.02, 180.0, BO.BRASS.darkened(0.25))
	b._obj = ""


func _wkey(a: Vector2i, c: Vector2i) -> String:
	var lo := a if (a.x < c.x or (a.x == c.x and a.y < c.y)) else c
	var hi := c if lo == a else a
	return "%d:%d-%d:%d" % [lo.x, lo.y, hi.x, hi.y]


func _plaza() -> void:
	var c3 := Vector3(MZ_C.x, 0.0, MZ_C.y)
	# paving with an 8-ray compass rose (no signs)
	var pav: MeshInstance3D = b.cyl(c3, PLAZA_R + 0.4, 0.04, Color("#77736A"), false, 40)
	pav.set_meta("z4_mask", "statue")
	for k in 8:
		var a := TAU * k / 8.0
		var l := 2.6 if k % 2 == 0 else 1.6
		b.obox(c3 + Vector3(sin(a) * l * 0.5, 0.045, -cos(a) * l * 0.5), Vector3(0.22, 0.01, l), Basis(Vector3.UP, -a), _mat(Color("#6E685C")))
	# the sundial (9; −109.3): column, bronze ring with 8 empty sockets, the gnomon socket EMPTY (5.4, 5.7)
	var dc := Vector3(9.0, 0.0, -109.3)
	b._obj = "dial"
	var col: MeshInstance3D = b.cyl(dc, 0.18, 0.92, BO.STONE, true, 14)
	col.set_meta("z4_mask", "statue")
	b.cyl(dc + Vector3(0, 0.92, 0), 0.34, 0.06, BO.STONE_DARK, false, 24)
	b.cyl(dc + Vector3(0, 0.98, 0), 0.3, 0.025, Color("#6A5A3A"), false, 32)
	for k in 8:
		var a2 := TAU * k / 8.0
		b.cyl(dc + Vector3(sin(a2) * 0.24, 1.0, -cos(a2) * 0.24), 0.028, 0.006, Color("#2A2620"), false, 12)
	b.cyl(dc + Vector3(0, 1.0, 0), 0.025, 0.008, Color("#111111"), false, 10)        # the empty gnomon socket
	b._obj = ""
	b.anchor("HS-MAZE-DIAL", dc + Vector3(0, 1.0, 0), ["VP-MAZE-C"], 0.34)
	# four statues on pedestals N (moved 2 m east off the axis MAZE-C → chapel door, director), E, S, W; an empty brass medallion on each pedestal, facing the centre
	var sts := [Vector2(11.0, -114.5), Vector2(14.5, -109.0), Vector2(7.0, -103.5), Vector2(3.5, -109.0)]   # N, S off the axis (QA r1 Н4)
	b._obj = "statues"
	for i in sts.size():
		var s: Vector2 = sts[i]
		var p := Vector3(s.x, 0.0, s.y)
		var toc := (MZ_C - s).normalized()
		var pd: MeshInstance3D = b.box(p + Vector3(0, 0.55, 0), Vector3(0.7, 1.1, 0.7), BO.STONE)
		pd.set_meta("z4_mask", "statue")
		b.disc(p + Vector3(toc.x * 0.36, 0.75, toc.y * 0.36), 0.12, 0.02, rad_to_deg(atan2(toc.x, -toc.y)), BO.BRASS.darkened(0.2))
		var fig: MeshInstance3D = b.capsule(p + Vector3(0, 1.3, 0), p + Vector3(0, 2.35, 0), 0.22, _mat(STONE_CH))
		fig.set_meta("z4_mask", "statue")
		var hd: MeshInstance3D = b.ellipsoid(p + Vector3(0, 2.75, 0), Vector3(0.14, 0.17, 0.14), STONE_CH)
		hd.set_meta("z4_mask", "statue")
		var arm: MeshInstance3D = b.capsule(p + Vector3(0, 2.35, 0), p + Vector3(toc.x * 0.4, 1.95 + 0.25 * (i % 2), toc.y * 0.4), 0.06, _mat(STONE_CH))
		arm.set_meta("z4_mask", "statue")
	b._obj = ""
	b.anchor("HS-MAZE-STATUES", Vector3(14.5, 1.6, -109.0), ["VP-MAZE-C"], 0.7)
	b.anchor("maze_statue_n", Vector3(11.0, 1.6, -114.5), ["VP-MAZE-C"], 0.7)
	b.anchor("maze_statue_w", Vector3(3.5, 1.6, -109.0), ["VP-MAZE-C"], 0.7)
	b.anchor("maze_statue_s", Vector3(7.0, 1.6, -103.5), ["VP-MAZE-C"], 0.7)
	# the iron gate on the north axis in the outer hedge (see-through: the chapel door is seen from the centre)
	for k in 9:
		var gb: MeshInstance3D = b.box(Vector3(9.0 - 0.8 + k * 0.2, 0.95, MZ_Z1), Vector3(0.025, 1.8, 0.025), BO.IRON, 0.0, false)
		gb.set_meta("z4_mask", "hedge")
	for sx in [-1.0, 1.0]:
		b.box(Vector3(9.0 + sx * 1.05, 1.2, MZ_Z1), Vector3(0.4, 2.4, 0.4), BO.STONE).set_meta("z4_mask", "hedge")
	b.anchor("exit:VP-MAZE-C>VP-GARD-1", Vector3(9.0, 0.0, -104.6), ["VP-MAZE-C"], 0.6)


func _chapel() -> void:
	var x0 := CHAPEL.position.x
	var x1 := x0 + CHAPEL.size.x
	var zn := CHAPEL.position.y
	var zs := zn + CHAPEL.size.y            # −123, the door side
	var cc := Vector3((x0 + x1) * 0.5, 0.0, (zn + zs) * 0.5)
	b._obj = "chapel"
	var body: MeshInstance3D = b.box(cc + Vector3(0, CHAPEL_WALL_H * 0.5, 0), Vector3(x1 - x0, CHAPEL_WALL_H, zs - zn), STONE_CH)
	body.set_meta("z4_mask", "chapel")
	var roof := PrismMesh.new()
	roof.size = Vector3(x1 - x0 + 0.5, CHAPEL_RIDGE - CHAPEL_WALL_H, zs - zn + 0.5)
	var rm: MeshInstance3D = b._mesh(roof, Transform3D(Basis(), cc + Vector3(0, (CHAPEL_WALL_H + CHAPEL_RIDGE) * 0.5, 0)), BO.SLATE)
	rm.set_meta("z4_mask", "chapel")
	var rs := BoxShape3D.new()
	rs.size = Vector3(x1 - x0, (CHAPEL_RIDGE - CHAPEL_WALL_H) * 0.6, zs - zn)
	b._solid(rs, Transform3D(Basis(), cc + Vector3(0, CHAPEL_WALL_H + 0.8, 0)))
	# the door (9; −123): oak, two steps, a lock with three sign discs (empty — the signs are values of zone 5)
	for k in 2:
		b.box(Vector3(9.0, 0.1 + k * 0.2, zs + 0.5 - k * 0.25), Vector3(2.2 - k * 0.3, 0.2 + k * 0.2, 0.5), BO.STONE, 0.0, false).set_meta("z4_mask", "chapel")
	b.box(Vector3(9.0, 1.85, zs + 0.03), Vector3(1.5, 2.9, 0.06), BO.STONE_DARK, 0.0, false)
	var dr: MeshInstance3D = b.box(Vector3(9.0, 1.8, zs + 0.07), Vector3(1.2, 2.7, 0.06), Color("#4A3424"), 0.0, false)
	dr.set_meta("z4_mask", "chapel")
	for k in 3:
		b.disc(Vector3(8.8 + k * 0.2, 1.65, zs + 0.11), 0.07, 0.02, 180.0, BO.BRASS.darkened(0.2))
	b._obj = ""
	b.anchor("HS-MAZE-CHAPEL", Vector3(9.0, 1.9, zs + 0.1), ["VP-MAZE-C"], 0.9)


func _lantern(p: Vector2, h: float = 2.4) -> void:
	var base := Vector3(p.x, b.h(p.x, p.y), p.y)
	b.cyl(base, 0.05, h, BO.IRON, true, 8)
	b.box(base + Vector3(0, h + 0.15, 0), Vector3(0.22, 0.3, 0.22), BO.IRON, 0.0, false)
	b.box(base + Vector3(0, h + 0.15, 0), Vector3(0.18, 0.24, 0.24), BO.LAMP, 0.0, false, 3.2)
	b.box(base + Vector3(0, h + 0.15, 0), Vector3(0.24, 0.24, 0.18), BO.LAMP, 0.0, false, 3.2)
	var l := OmniLight3D.new()
	l.position = base + Vector3(0, h + 0.1, 0)
	l.light_color = BO.LAMP
	l.light_energy = 0.9
	l.omni_range = 7.0
	l.shadow_enabled = true
	b._geo.add_child(l)


func _lanterns() -> void:
	for p in [Vector2(PATH_X + 1.1, -60.0), Vector2(PATH_X + 1.1, -80.0), Vector2(15.0, PATH_Z + 1.1),
			Vector2(7.6, -96.6), Vector2(1.0, PATH_Z + 1.1), Vector2(6.6, -104.0), Vector2(11.4, -104.0)]:
		_lantern(p)


# ================================================================== secretary's window, lamps of the house

func _secretary_window() -> void:
	b._room("shell")
	# east wall of the wing x = 17: stone face as zone 1 (decision 42), the one window of the secretary's office
	var ws := BO.STONE.darkened(0.05)
	b.box(Vector3(17.02, 3.75, -64.0), Vector3(0.04, 7.5, 40.0), ws, 0.0, false)
	b.box(Vector3(17.08, 7.3, -64.0), Vector3(0.16, 0.26, 40.16), ws.lightened(0.06), 0.0, false)
	b.box(Vector3(17.05, 3.95, -64.0), Vector3(0.1, 0.18, 40.1), ws.lightened(0.04), 0.0, false)
	b.box(Vector3(17.04, 0.3, -64.0), Vector3(0.08, 0.6, 40.0), BO.STONE_DARK, 0.0, false)
	b.cyl(Vector3(17.14, 0.0, -83.8), 0.05, 7.25, BO.IRON, false, 8)                                        # downpipe NE
	var wz := -66.0
	var y0 := 1.75
	var y1 := 3.25
	var wd := 1.2
	var fr := _mat(BO.IVORY.darkened(0.15))
	b._obj = "sec_window"
	b.box(Vector3(17.03, (y0 + y1) * 0.5, wz), Vector3(0.02, y1 - y0, wd), Color("#1C1A1C"), 0.0, false)      # drawn curtain behind glass
	b.box(Vector3(17.06, y1 + 0.05, wz), Vector3(0.06, 0.1, wd + 0.2), BO.IVORY.darkened(0.15), 0.0, false)
	b.box(Vector3(17.06, y0 - 0.05, wz), Vector3(0.06, 0.1, wd + 0.2), BO.IVORY.darkened(0.15), 0.0, false)
	for zz in [wz - wd * 0.5 - 0.05, wz, wz + wd * 0.5 + 0.05]:
		b.obox(Vector3(17.06, (y0 + y1) * 0.5, zz), Vector3(0.06, y1 - y0, 0.06 if zz == wz else 0.1), Basis(), fr)
	for k in 2:
		b.obox(Vector3(17.06, y0 + (y1 - y0) * (k + 1) / 3.0, wz), Vector3(0.05, 0.04, wd), Basis(), fr)
	b.box(Vector3(17.1, y0 - 0.12, wz), Vector3(0.16, 0.08, wd + 0.3), ws.lightened(0.06), 0.0, false)
	b._obj = ""


## VP-ALLEY-1: the garden gate ajar after GT-P08 (spec 5.5, QA r1 Н5). The point belongs to the zone 1 scene; the house
## scene has the same street (blockout.gd builders), so the patch is rendered here from a marker that only
## render_patches.gd reads (node PatchViewpoints — render_panos never renders it). The closed bars of blockout.gd
## _garden_gate are hidden in the state, an open leaf (35° into the garden) replaces them.
func _gardengate_ajar() -> void:
	if not _want_patch("gardengate_ajar"):
		return
	var pv := Node3D.new()
	pv.name = "PatchViewpoints"
	b.add_child(pv)
	var m := Marker3D.new()
	m.name = "VP-ALLEY-1"
	m.position = Vector3(0.0, b.h(0.0, -46.0) + BO.EYE, -46.0)
	m.set_meta("heading", 0.0)
	m.set_meta("interior", false)
	m.set_meta("rooms", ["shell"])
	pv.add_child(m)
	var geo: Node3D = b.get_node("Geometry")
	var prev: Node3D = b._geo
	b._geo = geo
	b.patch_begin("gardengate_ajar", ["VP-ALLEY-1"], [])
	# QA zone4 r1 (artist): the painted gate of pan_alley_n1_day stands lower than the blockout one — the leaf spans
	# yaw 110…115°, pitch −3…−11° there (the blockout gate: +1…−6°). The ajar leaf is drawn where the painting has
	# the gate: the gate the painting implies (hinge at yaw 115° on the x = 13 line, 1.33 m leaf to yaw 110°, bottom
	# at −11°, 1.97 m tall), opened 35° into the garden, then scaled ×0.5 towards the eye — the same picture, but in
	# front of the blockout ground (the real-size one would be under it). The blockout's own gate is left alone (the
	# painting has nothing there). A layer for the artist to repaint, not a world object.
	var eye: Vector3 = m.position
	var sc := 0.5
	var hz := -46.0 + 13.0 / -tan(deg_to_rad(115.0))
	var hd := Vector2(13.0, hz + 46.0).length()
	var bot := eye.y - hd * tan(deg_to_rad(11.0))
	var tall := hd * (tan(deg_to_rad(11.0)) - tan(deg_to_rad(3.0)))
	var hinge := Vector3(13.0, bot, hz)
	var dir := Vector3(sin(deg_to_rad(35.0)), 0, -cos(deg_to_rad(35.0)))
	var leaf := 1.33
	var to := func(q: Vector3) -> Vector3: return eye + (q - eye) * sc
	var rb := Basis(Vector3.UP, atan2(dir.x, dir.z))
	var bars: Array[MeshInstance3D] = []
	for k in 8:
		var q: Vector3 = hinge + dir * (0.05 + k * (leaf - 0.1) / 7.0) + Vector3(0, tall * 0.5, 0)
		bars.append(b.box(to.call(q), Vector3(0.03, tall, 0.03) * sc, BO.IRON, 0.0, false))
	for ry in [tall - 0.06, 0.12]:
		var q2: Vector3 = hinge + dir * (leaf * 0.5) + Vector3(0, ry, 0)
		bars.append(b.obox(to.call(q2), Vector3(0.05, 0.06, leaf) * sc, rb, _mat(BO.IRON)))
	for mi in bars:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.patch_end()
	b._geo = prev


## House windows seen from VP-GARD-1 (5.3): the two library windows glow warm (the library is shown through them),
## the orangery is dark glass until GT-P11 (patch orangery_lit), the doctor's window dark.
func _garden_lamps_house() -> void:
	b._room("lib")
	for wx in [8.1, 13.9]:
		var l := _show_node(OUT_KEYS + ["MAZECHECK"])
		var p := _with(l)
		b._omni(Vector3(wx, F + 2.2, -82.6), H_WARM, 1.6, 6.0, false)
		b._geo = p
	if _want_patch("orangery_lit"):
		b._room("orangery")
		b.patch_begin("orangery_lit", ["VP-GARD-1"], [])
		# the bench lamp seen from the garden through the glass: its shade glowing and the warm light in the panes
		var bl := Vector3(-5.05, F + 0.53, -88.2)
		b.cyl(bl, 0.05, 0.16, BO.LAMP, false, 10).material_override = _mat(BO.LAMP, 2.6)
		b._omni(bl + Vector3(-0.2, 0.4, 0.0), H_WARM, 1.6, 6.0, false)
		b._omni(Vector3(-7.0, F + 2.6, -86.5), H_WARM, 0.45, 6.0, false)
		# QA r1 Н5: from VP-GARD-1 the lit orangery must read at phone size — the whole glass glows warm (a soft
		# warm volume just inside the panes), not only the lamp (0.66° before)
		var gl := StandardMaterial3D.new()
		gl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gl.albedo_color = Color(1.0, 0.72, 0.38, 0.55)
		gl.cull_mode = BaseMaterial3D.CULL_DISABLED
		b.obox(Vector3(-7.0, F + 1.45, -86.5), Vector3(4.7, 2.5, 4.7), Basis(), gl)
		b.patch_end()


# ================================================================== old viewpoints: patches and the doctor

func _old_points() -> void:
	# --- VP-LIV-1: the doctor in the armchair (sprite cord_liv), the orangery door: rusty hinges, swollen; open state
	_cord_liv()
	var liv: Node3D = b._room("liv")
	var door: Node3D = liv.get_node_or_null("OrangeryDoor")
	b._obj = "orangery_hinges"
	var hz := -84.0 + TX + 0.04
	for yy in [F + 0.35, F + 1.95]:
		b.box(Vector3(-8.13, yy, hz), Vector3(0.05, 0.14, 0.03), Color("#8A4A24"), 0.0, false)
	b._obj = "orangery_gap"
	b.box(Vector3(-7.07, F + 1.05, hz), Vector3(0.012, 0.5, 0.02), Color("#0E0C0A"), 0.0, false)
	b._obj = ""
	if door:
		_add_list_meta(door, "hide_for", ["state:orangery_open", "VP-CONS-1"])
	# the open leaf: swung 100° into the living room (the same leaf from CONS-1)
	var op := _show_node(["state:orangery_open", "VP-CONS-1"])
	var pv := _with(op)
	_leaf2(Vector3(-8.15, F, -84.0 + TX * 0.5), Vector3(1, 0, 0), Vector3(0, 0, 1), 100.0, 1.06, 2.28, BO.WALNUT.lightened(0.05), true)
	b._geo = pv
	if _want_patch("orangery_open"):
		b.patch_begin("orangery_open", ["VP-LIV-1"], [])
		# CONS-01 used them: the oil can on the floor by the jamb, the poker leaning on the wall (spec 893)
		_oil_can(Vector3(-6.85, F, -83.55))
		b.capsule(Vector3(-6.55, F + 0.02, -83.45), Vector3(-6.45, F + 0.78, -83.72), 0.009, _mat(BO.IRON.lightened(0.2)))
		b.patch_end()
	_mark("VP-LIV-1", "VP-CONS-1", Vector2(-7.6, -84.0), F)
	# --- VP-GAL-1: the doctor's door — the closed leaf hidden in the ajar state and for VP-DOC-1 (the leaf of the
	# doc room is open 70°); the patch shows the room through the doorway
	var gal: Node3D = b._room("gal")
	for n in _by_obj(gal, "door_doc", []):
		_add_list_meta(n, "hide_for", ["state:docdoor_ajar", "VP-DOC-1"])
	if _want_patch("docdoor_ajar"):
		b.patch_begin("docdoor_ajar", ["VP-GAL-1"], [], ["doc"])
		# QA r1 Н6: the doctor's room seen through the doorway must read — the lamps of the room light its east part
		b._omni(Vector3(-6.2, F2 + 1.9, -82.4), H_WARM, 1.4, 4.5, false)
		b._omni(Vector3(-7.5, F2 + 1.2, -80.5), H_WARM, 0.8, 4.0, false)
		b.patch_end()
	# QA r1 Н6: the locked-door zone sits on the keyhole, not over the whole narrow door (the mark → room is below it)
	var dd: Node = b.get_node("Anchors").get_node_or_null("HS-GAL-DOCDOOR") if b.has_node("Anchors") else null
	if dd == null:
		for c in _all_nodes(b, []):
			if c is Marker3D and str(c.get_meta("id", "")) == "HS-GAL-DOCDOOR":
				dd = c
				break
	if dd:
		(dd as Node3D).position = Vector3(-4.4, F2 + 1.02, -82.62)
		dd.set_meta("radius", 0.26)
	_mark("VP-GAL-1", "VP-DOC-1", Vector2(-4.5, -83.0), F2)
	# --- VP-KIT-1: the pantry door open, the oil can on the shelf by the door (layer IT-OIL-CAN on cu_kit_pantry)
	var kit: Node3D = b._room("kit")
	for n in _by_obj(kit, "pantry_door", []):
		_add_list_meta(n, "hide_for", ["state:pantry_open"])
	var po := _show_node(["state:pantry_open"])
	pv = _with(po)
	b._obj = "pantry_door_open"
	_leaf2(Vector3(-12.0 + TI * 0.5, F, -57.55), Vector3(0, 0, -1), Vector3(-1, 0, 0), 100.0, 0.86, 1.78, H_FURN_LIGHT.darkened(0.1))
	b._obj = ""
	b._geo = pv
	b._room("pantry")
	b._floor(-15.0, -12.0, -63.0, -53.0, Color("#4A4238"))
	var shp := Vector3(-12.45, F, -58.4)
	b._obj = "pantry_shelf"
	b.box(shp + Vector3(0, 1.0, 0), Vector3(0.5, 0.03, 0.7), H_FURN_LIGHT, 0.0, false)
	b.box(shp + Vector3(0, 1.45, 0), Vector3(0.5, 0.03, 0.7), H_FURN_LIGHT, 0.0, false)
	for k in 3:
		b.cyl(shp + Vector3(-0.1, 1.47, -0.25 + k * 0.2), 0.06, 0.16, Color("#6A6A5A"), false, 10)
	b._obj = ""
	b.box(Vector3(-13.6, F + 1.5, -58.0), Vector3(0.05, 3.0, 9.6), Color("#2A2520"), 0.0, false)              # dark depth
	b._spot(Vector3(-10.8, F + 2.4, -58.6), shp + Vector3(0, 1.1, 0), H_WARM, 2.4, 25.0, false, 4.0)
	b.take_begin("IT-OIL-CAN", "pantry", [], ["cu_kit_pantry"])
	_oil_can(shp + Vector3(0.05, 1.015, 0.12))
	b.take_end()
	if _want_patch("pantry_open"):
		b._room("kit")
		b.patch_begin("pantry_open", ["VP-KIT-1"], [], ["pantry"])
		b.patch_end()
	b.anchor("HS-KIT-PANTRY-IN", Vector3(-12.6, F + 1.1, -58.0), ["VP-KIT-1"], 0.45)
	# --- VP-DIN-1: after supper — the host's cup left at the head of the table (cards stay, 9.7)
	if _want_patch("din_after_supper"):
		b._room("din")
		b.patch_begin("din_after_supper", ["VP-DIN-1"], ["cu_din_cards"])
		# QA r1 С5: the crockery of the painted table is cleared — a bare, freshly wiped table top over the whole
		# table (a shade lighter than the painted wood, so the layer covers the table; the artist paints over it),
		# the place cards stay (9.7, they stand above it), the host's cup is left
		var tt := Vector3(-9.8, F + 0.769, -75.1)
		b.box(tt, Vector3(4.16, 0.008, 1.06), Color("#D9D3C4"), 0.0, false)
		var cp := Vector3(-11.6, F + 0.773, -75.1)
		b.cyl(cp, 0.085, 0.012, BO.IVORY.darkened(0.05), false, 18)
		b.cyl(cp + Vector3(0, 0.012, 0), 0.045, 0.085, BO.IVORY, false, 18, 0.06)
		b.patch_end()
	# --- VP-HALL-1: the clock at 20, 21, 22 (values EV-AFTER-SUPPER … ; spec 7.1)
	var hall: Node3D = b._room("hall")
	var before: Node = hall.find_child("before_clock_18_clock_19", false, false)
	var ck := Vector3(0, F, -81.25)
	if before:
		_add_list_meta(before, "hide_for", ["state:clock_20", "state:clock_21", "state:clock_22"] + NIGHT_KEYS)
	for pt in [["clock_20", 240.0], ["clock_21", 270.0], ["clock_22", 300.0], ["night_0300", 90.0]]:
		var pid: String = pt[0]
		if pid.begins_with("clock") and not _want_patch(pid):
			continue
		if pid.begins_with("clock"):
			b.patch_begin(pid, ["VP-HALL-1"], ["cu_hall_clock"])
		else:
			var nn := _show_node(NIGHT_KEYS)
			b._patch_prev.append(b._geo)
			b._geo = nn
		for hand in [[float(pt[1]), 0.11, 0.022], [0.0, 0.17, 0.014]]:
			var ha := deg_to_rad(float(hand[0]))
			var hl := float(hand[1])
			b.obox(ck + Vector3(sin(ha) * hl * 0.5, 1.98 + cos(ha) * hl * 0.5, 0.242), Vector3(float(hand[2]), hl, 0.005),
				Basis(Vector3.FORWARD, -ha), _mat(BO.INK))
		b.patch_end()


func _oil_can(p: Vector3) -> void:
	var cu: StandardMaterial3D = b._mat2(Color("#B8783A"), 0.32, 0.8, 0.12)
	var body: MeshInstance3D = b.cyl(p, 0.06, 0.07, Color("#B8783A"), false, 16, 0.03)
	body.material_override = cu
	b.capsule(p + Vector3(0.0, 0.06, 0.0), p + Vector3(0.0, 0.2, -0.12), 0.007, cu)
	b.capsule(p + Vector3(0.0, 0.03, 0.055), p + Vector3(0.0, 0.1, 0.1), 0.01, cu)


## The doctor (Silas Cord) in an armchair by the fireplace, VP-LIV-1 (−11.0; −79.4), 3.2 m, ~235° (5.5): a sprite,
## the chair is part of it (the painted room has no chair there).
func _cord_liv() -> void:
	var pos := Vector3(-11.0, F, -79.4)
	var fig: Node3D = b.person("fig_cord", pos, 60.0)       # facing the room (towards VP-LIV-1)
	fig.name = "cord_liv"
	fig.set_meta("sprite", "cord_liv")
	fig.set_meta("figure", "fig_cord")
	fig.set_meta("anchor", "NPC-LIV-CORD")
	fig.set_meta("vps", ["VP-LIV-1"])
	fig.set_meta("tap", true)
	_cord_seated(fig, Vector3.ZERO, true)
	b.anchor("NPC-LIV-CORD", pos + Vector3(0, 0.85, 0), ["VP-LIV-1"], 0.8)


## Seated doctor (local frame of the figure root: −z = forward): grey frock coat, waistcoat, white hair and
## side-whiskers, pince-nez on a ribbon, a watch chain; armchair optional.
func _cord_seated(root: Node3D, o: Vector3, chair: bool) -> void:
	var coat := _mat(Color("#3E4044"))
	var skin := _mat(Color("#D9B79A"))
	var hair := _mat(Color("#D8D4CC"))
	if chair:
		var lc := _mat(H_LEATHER.darkened(0.1))
		b._part_box(root, o + Vector3(0, 0.22, 0.05), Vector3(0.8, 0.44, 0.78), lc, 0.0)
		b._part_box(root, o + Vector3(0, 0.75, 0.38), Vector3(0.8, 0.75, 0.16), lc, -8.0)
		for sx in [-0.38, 0.38]:
			b._part_box(root, o + Vector3(sx, 0.56, 0.05), Vector3(0.1, 0.26, 0.74), lc, 0.0)
	var legs := _mat(Color("#2E3034"))
	for sx in [-0.1, 0.1]:
		b._part_capsule(root, o + Vector3(sx, 0.5, 0.05), o + Vector3(sx, 0.5, -0.38), 0.075, legs)
		b._part_capsule(root, o + Vector3(sx, 0.5, -0.4), o + Vector3(sx, 0.06, -0.44), 0.065, legs)
		b._part_box(root, o + Vector3(sx, 0.04, -0.5), Vector3(0.1, 0.06, 0.24), _mat(Color("#141414")), 0.0)
	b._part_capsule(root, o + Vector3(0, 0.62, 0.12), o + Vector3(0, 1.08, 0.08), 0.2, coat)                  # stout torso
	b._part_box(root, o + Vector3(0, 0.88, -0.09), Vector3(0.28, 0.36, 0.04), _mat(Color("#4E4A3E")), 0.0)    # waistcoat
	b._part_box(root, o + Vector3(0, 1.08, -0.1), Vector3(0.12, 0.1, 0.02), _mat(BO.IVORY), 0.0)
	b._part_sphere(root, o + Vector3(0.08, 0.85, -0.12), Vector3(0.03, 0.006, 0.006), _mat(BO.BRASS))        # watch chain
	b._part_capsule(root, o + Vector3(-0.24, 1.1, 0.08), o + Vector3(-0.26, 0.72, -0.18), 0.065, coat)
	b._part_capsule(root, o + Vector3(0.24, 1.1, 0.08), o + Vector3(0.22, 0.72, -0.2), 0.065, coat)
	b._part_box(root, o + Vector3(0, 0.66, -0.26), Vector3(0.36, 0.02, 0.26), _mat(H_NEWSPRINT), 10.0)       # the newspaper
	b._part_sphere(root, o + Vector3(0, 1.3, 0.04), Vector3(0.115, 0.135, 0.115), skin)
	b._part_sphere(root, o + Vector3(0, 1.37, 0.07), Vector3(0.12, 0.08, 0.12), hair)
	for sx in [-0.1, 0.1]:
		b._part_sphere(root, o + Vector3(sx, 1.25, 0.0), Vector3(0.035, 0.07, 0.05), hair)                   # whiskers
	b._part_box(root, o + Vector3(0, 1.31, -0.075), Vector3(0.12, 0.025, 0.01), _mat(Color("#2A2A2A")), 0.0) # pince-nez


# ================================================================== static frames: supper, «Ночь 1»

func _frames() -> void:
	# --- scene_supper (2.1): lamps lit, seen from Clara's place at the east end; Veronica, Julian, the doctor,
	# Felix; the host's empty chair at the west end; Ida absent; Martha serves; no place cards (9.7)
	var din: Node3D = b._room("din")
	for i in 6:
		for n in _by_obj(din, "place_card_%d" % (i + 1), []):
			_add_list_meta(n, "hide_for", ["state:supper"])
	var sup := _show_node(["state:supper"])
	var pv := _with(sup)
	var tc := Vector3(-9.8, F, -75.1)
	b._chair(tc + Vector3(-2.45, 0, 0), 90.0)                       # the host's chair, empty
	var seats := {"veronica": [-1.45, -0.72], "julian": [0.0, -0.72], "cord": [-1.45, 0.72], "felix": [0.0, 0.72]}
	var cols := {"veronica": [Color("#5A2430"), Color("#3A2A20")], "julian": [Color("#DCD6CA"), Color("#5A3A22")],
		"cord": [Color("#3E4044"), Color("#D8D4CC")], "felix": [Color("#4A4D52"), Color("#1D1D1D")]}
	for who in seats:
		var s: Array = seats[who]
		var sp := tc + Vector3(float(s[0]), 0, float(s[1]))
		var root := Node3D.new()
		root.position = sp
		root.rotation_degrees = Vector3(0, 180.0 if float(s[1]) < 0 else 0.0, 0)
		b._geo.add_child(root)
		if who == "cord":
			_cord_seated(root, Vector3(0, 0, 0.12), false)
		else:
			_diner(root, cols[who][0], cols[who][1], who == "veronica")
	for pl in [Vector2(-1.45, -0.4), Vector2(0.0, -0.4), Vector2(-1.45, 0.4), Vector2(0.0, 0.4), Vector2(-1.95, 0.0), Vector2(1.6, 0.0)]:
		var pp := tc + Vector3(pl.x, 0.765, pl.y)
		b.cyl(pp, 0.13, 0.012, BO.IVORY.darkened(0.05), false, 20)
		b.cyl(pp + Vector3(0.18, 0, 0.0), 0.03, 0.14, Color("#C9D4D6"), false, 10)
	for x in [-0.75, 0.75]:
		b.cyl(tc + Vector3(x, 0.765, 0), 0.04, 0.05, BO.BRASS.darkened(0.2), false, 10)
		b.cyl(tc + Vector3(x, 0.815, 0), 0.015, 0.22, BO.IVORY, false, 8)
		b.box(tc + Vector3(x, 1.06, 0), Vector3(0.02, 0.04, 0.02), BO.LAMP, 0.0, false, 4.0)
		b._omni(tc + Vector3(x, 1.15, 0), H_WARM, 0.5, 3.0, false)
	b.box(tc + Vector3(0.3, 0.8, 0), Vector3(0.36, 0.08, 0.24), Color("#E2DCCF"), 0.0, false)                  # tureen
	var mf: Node3D = b.person("fig_martha", Vector3(-11.6, F, -76.4), 120.0)
	mf.get_parent().remove_child(mf)
	b._geo.add_child(mf)
	b._geo = pv
	# --- «Ночь 1» (5.5, 9.5): two static frames, lamps out; the hall clock at three; from the dining room the strip
	# of light under the billiard door (closed), and the same with the light gone
	for rid in ["hall", "din", "pass", "bil", "liv", "corr", "gal", "shell"]:
		var r: Node3D = b._rooms.get(rid)
		if r == null:
			continue
		for n in _lights_and_lamps(r, []):
			_add_list_meta(n, "hide_for", NIGHT_KEYS)
	for n in _by_obj(din, "billiard_door", []):
		_add_list_meta(n, "hide_for", NIGHT_KEYS)
	var night := _show_node(NIGHT_KEYS, b._room("hall"))
	pv = _with(night)
	b._omni(Vector3(0, F + 2.6, -73.0), Color("#6C7EA8"), 0.35, 12.0, false)          # moonlight from the fanlight
	b._spot(Vector3(0, F + 3.0, -71.0), Vector3(0, F + 1.5, -79.0), Color("#7C8CB8"), 1.2, 30.0, true, 12.0)
	b._geo = pv
	var nd := _show_node(NIGHT_KEYS, b._room("din"))
	pv = _with(nd)
	b._omni(Vector3(-6.0, F + 2.4, -74.0), Color("#5C6C98"), 0.3, 9.0, false)
	b.box(Vector3(-12.4, F + 1.1, -72.0 + TI * 0.5 + 0.03), Vector3(0.98, 2.18, 0.05), BO.WALNUT, 0.0, false)  # closed
	b._geo = pv
	var strip := _show_node(["state:night1_hall", "state:night1_dining"], b._room("din"))
	pv = _with(strip)
	b.box(Vector3(-12.4, F + 0.008, -72.0 + TI * 0.5 + 0.12), Vector3(0.9, 0.01, 0.16), BO.LAMP, 0.0, false, 2.6)
	b._spot(Vector3(-12.4, F + 0.05, -71.4), Vector3(-12.4, F, -73.6), H_WARM, 1.6, 40.0, false, 3.0)
	b._geo = pv


## A seated diner seen over the table (torso, arms, head, hair); a lady's hair up.
func _diner(root: Node3D, coat: Color, hair: Color, lady: bool) -> void:
	var cm := _mat(coat)
	b._part_capsule(root, Vector3(0, 0.55, 0.05), Vector3(0, 1.05, 0.02), 0.17, cm)
	b._part_capsule(root, Vector3(-0.22, 1.08, 0.02), Vector3(-0.2, 0.8, -0.25), 0.055, cm)
	b._part_capsule(root, Vector3(0.22, 1.08, 0.02), Vector3(0.2, 0.8, -0.25), 0.055, cm)
	b._part_sphere(root, Vector3(0, 1.28, 0), Vector3(0.1, 0.125, 0.1), _mat(Color("#E0C2A8")))
	b._part_sphere(root, Vector3(0, 1.34, 0.02), Vector3(0.11, 0.075, 0.115), _mat(hair))
	if lady:
		b._part_sphere(root, Vector3(0, 1.38, 0.1), Vector3(0.07, 0.06, 0.07), _mat(hair))


# ================================================================== viewpoints, close-ups

func _viewpoints() -> void:
	var vps: Node3D = b._vps
	b.vp("VP-DOC-1", VP4["VP-DOC-1"].x, VP4["VP-DOC-1"].y, 270.0, true, F2)
	var m: Node3D = vps.get_child(vps.get_child_count() - 1)
	m.set_meta("rooms", ["doc", "gal", "orangery", "salon", "garden", "lib", "shell"])
	m.set_meta("exposure", 1.15)
	b.vp("VP-CONS-1", VP4["VP-CONS-1"].x, VP4["VP-CONS-1"].y, 0.0, true, F)
	m = vps.get_child(vps.get_child_count() - 1)
	m.set_meta("rooms", ["orangery", "liv", "doc", "garden", "shell"])
	m.set_meta("exposure", 1.1)
	for o in [["VP-GARD-1", 0.0], ["VP-MAZE-C", 0.0]]:
		var id: String = o[0]
		b.vp(id, VP4[id].x, VP4[id].y, float(o[1]), false)
		m = vps.get_child(vps.get_child_count() - 1)
		m.set_meta("rooms", ["garden", "lib", "orangery", "salon", "shell"])
		m.set_meta("exposure", 1.25)
	var to_corner := (Vector2(PATH_X, PATH_Z) - VP4["VP-GARD-1"]).normalized() * 3.45 + VP4["VP-GARD-1"]
	b.anchor("exit:VP-GARD-1>VP-ALLEY-1", Vector3(to_corner.x, 0.0, to_corner.y), ["VP-GARD-1"], 0.6)
	b.anchor("exit:VP-GARD-1>VP-MAZE-C", Vector3(9.0, 0.0, -97.4), ["VP-GARD-1"], 0.6)
	b.anchor("garden_library_windows", Vector3(11.0, F + 2.6, -84.0), ["VP-GARD-1"], 3.2)
	b.anchor("garden_orangery", Vector3(-7.0, F + 1.8, -89.0), ["VP-GARD-1"], 2.6)


func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String, light: Dictionary = {}) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), light, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("vp", key)


func _closeups() -> void:
	var dk := Vector3(-13.8, F2, -82.6)
	_cu("cu_doc_desk", dk + Vector3(0.75, 1.45, 0.45), dk + Vector3(0.0, 0.8, 0.0), 44.0, ["doc"], "VP-DOC-1")
	var kb := Vector3(-14.3, F2 + 0.9, -79.4)
	_cu("cu_doc_kit", kb + Vector3(0.75, 0.6, 0.15), kb + Vector3(0, 0.25, 0), 36.0, ["doc"], "VP-DOC-1")
	_cu("cu_doc_kit_open", kb + Vector3(0.75, 0.6, 0.15), kb + Vector3(0, 0.25, 0), 36.0, ["doc"], "state:doc_kit_open")
	var sc := Vector3(-7.0, F2, -79.0)
	_cu("cu_doc_scales", sc + Vector3(-0.4, 1.35, -0.8), sc + Vector3(0.1, 0.92, 0), 34.0, ["doc"], "VP-DOC-1")
	var ac := Vector3(-11.5, F2, -78.6)
	_cu("cu_doc_bag", ac + Vector3(0.1, 1.25, -0.95), ac + Vector3(0, 0.62, -0.08), 36.0, ["doc"], "VP-DOC-1",
		{"pos": ac + Vector3(0.6, 1.6, -0.9), "target": ac + Vector3(0, 0.6, -0.05), "color": Color("#FFE6C0"), "energy": 3.0, "angle": 22.0})
	_cu("cu_doc_window", Vector3(-9.8, F2 + 1.6, -82.6), Vector3(-8.5, F2 - 0.6, -95.0), 50.0, ["doc", "orangery", "salon", "garden"], "VP-DOC-1")
	var pt := Vector3(-8.6, F, -88.2)
	_cu("cu_cons_palm", pt + Vector3(0.9, 1.6, 0.8), pt + Vector3(0, 0.66, 0), 44.0, ["orangery"], "VP-CONS-1")
	_cu("cu_cons_plants", Vector3(-7.4, F + 1.45, -86.4), Vector3(-9.15, F + 0.85, -86.45), 56.0, ["orangery"], "VP-CONS-1")
	_cu("cu_cons_plants_n", Vector3(-5.8, F + 1.5, -86.6), Vector3(-5.6, F + 0.9, -88.6), 54.0, ["orangery"], "VP-CONS-1")
	_cu("cu_cons_pipes", Vector3(-5.5, F + 1.3, -85.7), Vector3(-5.5, F + 1.22, -84.05), 52.0, ["orangery"], "VP-CONS-1")
	_cu("cu_cons_pump", Vector3(-5.9, F + 1.15, -85.3), Vector3(-4.95, F + 0.55, -84.6), 46.0, ["orangery"], "VP-CONS-1")
	_cu("cu_cons_pump_open", Vector3(-5.9, F + 1.15, -85.3), Vector3(-4.95, F + 0.55, -84.6), 46.0, ["orangery"], "state:pump_open")
	_cu("cu_cons_bench", Vector3(-6.4, F + 1.3, -87.4), Vector3(-5.05, F + 0.5, -87.6), 46.0, ["orangery"], "VP-CONS-1")
	var pq := Vector3(11.2, 1.3, -97.1)                # the plaque (build_garden), seen square from in front
	var pdir := (Vector3(9.0, 1.3, -94.0) - pq).normalized()
	_cu("cu_gard_plan", pq + pdir * 0.62 + Vector3(0, 0.27, 0), pq, 34.0, ["garden"], "VP-GARD-1")
	_cu("cu_gard_gate", Vector3(9.0, 1.6, -94.6), Vector3(9.0, 1.1, -98.0), 50.0, ["garden"], "VP-GARD-1")
	_cu("cu_maze_dial", Vector3(9.0, 1.75, -108.2), Vector3(9.0, 0.98, -109.3), 40.0, ["garden"], "VP-MAZE-C")
	_cu("cu_maze_statues", Vector3(12.0, 1.6, -108.0), Vector3(14.5, 1.6, -109.0), 50.0, ["garden"], "VP-MAZE-C")
	_cu("cu_maze_chapel", Vector3(9.0, 1.7, -115.4), Vector3(9.0, 2.2, -123.0), 44.0, ["garden"], "VP-MAZE-C")
	_cu("cu_liv_orangery", Vector3(-7.6, F + 1.3, -82.2), Vector3(-7.6, F + 1.15, -84.0), 56.0, ["liv", "orangery"], "VP-LIV-1")
	_cu("cu_kit_pantry", Vector3(-10.6, F + 1.5, -58.6), Vector3(-12.45, F + 1.05, -58.3), 44.0, ["kit", "pantry"], "state:pantry_open")
	# cu_gal_cuckoo_weight (5.8): the underside of a weight (the stamp — a values layer by level) — a small studio far
	# away (the painted cu_gal_cuckoo has no blockout twin): case board, the brass cylinder on its cord, seen from below
	var ws := Vector3(300.0, 40.0, 60.0)
	var st := _show_node(["state:cuckoo_weight"], b.get_node("Geometry"))
	var pv := _with(st)
	b.box(ws + Vector3(0, 0.3, -0.12), Vector3(0.8, 1.2, 0.03), Color("#4A3524"), 0.0, false)
	var wb := ws + Vector3(0, 0.1, 0)
	b._obj = "cuckoo_weight_bottom"
	_weight(wb, 0.03, 0.16)
	b.cyl(wb + Vector3(0, -0.001, 0), 0.027, 0.002, Color("#9A7436"), false, 24)
	b._obj = ""
	b.capsule(wb + Vector3(0, 0.19, 0), wb + Vector3(0, 0.6, 0), 0.0015, _mat(Color("#CDBFA2")))
	b._spot(wb + Vector3(0.25, -0.35, 0.45), wb, BO.LAMP, 0.6, 30.0, true, 2.0)
	b._omni(wb + Vector3(-0.3, 0.2, 0.4), Color("#C8B8A0"), 0.4, 2.0, false)
	b._geo = pv
	b.cu_camera("cu_gal_cuckoo_weight", wb + Vector3(0.0, -0.13, 0.11), wb + Vector3(0, 0.01, 0), 40.0, Vector2i(1600, 720), {"ambient": 0.6, "pos": wb + Vector3(0.3, -0.4, 0.5), "target": wb, "color": Color("#FFE2B8"), "energy": 0.35, "angle": 30.0}, true)
	b._closeups.get_child(b._closeups.get_child_count() - 1).set_meta("rooms", ["none"])
	b._closeups.get_child(b._closeups.get_child_count() - 1).set_meta("vp", "state:cuckoo_weight")
	# frames (no panorama): the supper from Clara's place, «Ночь 1» hall and dining room
	_cu("scene_supper", Vector3(-6.9, F + 1.28, -75.1), Vector3(-11.8, F + 0.85, -75.1), 50.0, ["din"], "state:supper")
	_cu("night1_hall", Vector3(0.0, F + 1.5, -73.2), Vector3(0.0, F + 1.4, -81.25), 58.0, ["hall"], "state:night1_hall", {"ambient": 0.18, "pos": Vector3(0, F + 3.0, -72.2), "target": Vector3(0, F + 1.5, -81.0), "color": Color("#8090C0"), "energy": 0.5, "angle": 28.0})
	for k in ["night1_dining", "night1_dining_dark"]:
		_cu(k, Vector3(-6.0, F + 1.5, -76.4), Vector3(-12.4, F + 0.8, -72.2), 52.0, ["din"], "state:" + k, {"ambient": 0.14, "pos": Vector3(-5.0, F + 2.8, -74.0), "target": Vector3(-10.0, F + 0.8, -74.0), "color": Color("#6A7AA8"), "energy": 0.35, "angle": 45.0})
