@tool
extends RefCounted
## Zone 7 blockout (docs/levels/slice-07-spec.md v0.2, 14.3 A1–A4, 14.4; brief 63): day 2, late afternoon, still light.
##   A1 the boathouse inside (VP-SHED-1) — in the zone 1 box (blockout.gd SHED_*, pier frame t −0.5…3.0, s −5.15…−1.15):
##      built in the street scene for VP-SHED-1 and its close-ups only (meta show_for); the solid box and its floor are
##      hidden there, the outside of the boathouse is unchanged (spec 4.1). The water slip along the far side, the low
##      lattice gate at its mouth under the water door (between the floor and the water), the hoist (PIER-02), the
##      depth map and the oar board (PIER-04), the rigging chest (DOC-SHED-INVENTORY), the corner by the door (PIER-03);
##   A2 the attic archive (VP-ARCH-1) under the main roof: blockout_house.gd's hip is a truncated pyramid (eave 9.0 on
##      x ±15.5, z −84.5…−71.5, flat top 13.0 on x ±3.95, z −79.66…−76.34; slopes N/S 39.6°, E/W 19.1°); the closed
##      attic volume (C2…9.0) goes, the outer faces stay. Inside: knee walls, the roof's inner faces with the skylight
##      hole in the north slope (3.0; −81.75) — the outside of it is blockout_zone5.gd _archive_skylight_out —, rafters,
##      the two chimney stacks, the stove (ARCH-04), the patent chest (ARCH-02), the hat box of photos (ARCH-05), the
##      sloping board under the skylight (ARCH-03), shelves of account folders along the low walls, the hatch (GT-P30);
##      the map page f3 (floorplan_f3: the attic);
##   A3 the old points (5.3): patches automaton_tray, automaton_arm_up (WORK-1), shed_open (PIER-1, from the house
##      scene's PatchViewpoints), hatch_open, idadoor_ajar (GAL-1), clock_16 (HALL-1), frag_on_ida_desk (IDA-1),
##      obs_shutter_ajar — built only when world/patches.yaml has them or OWLIGHT_Z7_ALL is set (preview); the figures
##      felix_study (STUDY-1/2), ida_room (IDA-1), martha_gal_bell (GAL-1); the value anchors shed_weight_1…6,
##      shed_beam_mark, drive_sum_1…5, midnight_plate, hall_mech_plate;
##   A4 the close-ups and screens: cu_shed_hoist, cu_shed_map, cu_shed_chest, cu_shed_search, cu_arch_skylight,
##      cu_arch_chest, cu_arch_stove, cu_arch_photos, cu_work_drive_bay (WORK-04: the drum and the empty axles),
##      cu_study_plate, cu_hall_mech_plate, cu_corr_window (ARCH-05; see the report: the tower is not in it).
##
## Not a scene script: blockout.gd build() calls build_street() (the boathouse, slice01 scene only) and
## blockout_house.gd build() calls build_house() (one line each).

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const CH := 3.2
const F2 := F + CH
const CH2 := 3.5
const C2 := F2 + CH2
const TX := 0.35
const TI := 0.18
const FLW := 0.15           # the workshop floor (blockout_zone5.gd)
# --- the main roof (blockout_house.gd hip(Vector3(0, 9, −78), 31, 13, 4)): a 4-sided cylinder turned 45°, top r 0.18
const EAVE := 9.0
const RTOP := 13.0
const RX := 15.5
const RZN := -84.5
const RZS := -71.5
const TOPX := 3.946         # 15.5 · 0.18 / 0.7071
const TOPZN := -79.655
const TOPZS := -76.345
# --- the skylight in the north slope (zone 5 outside): 1.0 × 1.2 in the slope plane, centre (3.0; −81.75)
const SKY_X := 3.0
const SKY_Z := -81.75
const SKY_W := 1.0
const SKY_L := 1.2
# --- the attic things (spec 4.1, 5.2)
const ARCH_VP := Vector2(0.0, -77.0)
const HATCH := Vector2(-1.0, -83.2)
const STOVE := Vector2(-6.0, -77.0)
const CHEST := Vector2(-4.0, -79.0)
const PHOTOS := Vector2(4.0, -74.0)
const BOARD := Vector2(3.0, -81.4)
# --- the boathouse (pier frame of blockout.gd): VP at its middle, the slip along the far side under the water door
const SH_VP := Vector2(1.25, -3.15)     # (t, s)
const SLIP_S := Vector2(-4.85, -4.05)
const SLIP_T := Vector2(2.0, 3.0)

const ATTIC_WOOD := Color("#5A4632")
const ATTIC_WALL := Color("#7A6A56")
const ROOF_IN := Color("#4E3E2E")
const PAPER := Color("#E6DCC4")
const DAY := Color("#DCE4EA")
const WARM := Color("#FFD8A8")
const BOARDS := Color("#5A4636")
const RUST := Color("#7A4A2A")
const NET := Color("#8A8470")

var b      # the builder: blockout.gd (street) or blockout_house.gd (house)
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z7_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry points

## The street scene (slice01_blockout.tscn): the boathouse inside, VP-SHED-1, its close-ups, the PIER-1 marks.
func build_street() -> void:
	_shed_inside()
	_shed_viewpoint_and_closeups()


func build_house() -> void:
	_attic()
	_attic_viewpoint()
	_old_points()
	_people()
	_closeups()
	b.set_meta("z7_module", self)                      # keeps this RefCounted alive until the signal
	b.ready.connect(_icon_models7, CONNECT_ONE_SHOT)


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _brass(e: float = 0.12) -> StandardMaterial3D:
	return b._mat2(BO.BRASS, 0.3, 0.8, e)


## A two-sided flat polygon (convex, points in order) — the roof's inner faces.
func _poly(pts: Array, col: Color, parent: Node3D = null) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
	for i in range(1, pts.size() - 1):
		for p in [pts[0], pts[i], pts[i + 1]]:
			st.set_normal(n)
			st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	if b._obj != "":
		mi.set_meta("obj_id", b._obj)
	(parent if parent else b._geo).add_child(mi)
	return mi


func _approx(a: Vector3, c: Vector3) -> bool:
	return a.distance_to(c) < 0.02


func _all_nodes(n: Node, acc: Array) -> Array:
	for c in n.get_children():
		acc.append(c)
		_all_nodes(c, acc)
	return acc


func _by_obj(root: Node, oid: String, acc: Array) -> Array:
	for c in root.get_children():
		if str(c.get_meta("obj_id", "")) == oid:
			acc.append(c)
		_by_obj(c, oid, acc)
	return acc


func _add_list_meta(n: Node, key: String, vals: Array) -> void:
	var cur: Array = n.get_meta(key, [])
	for v in vals:
		if not (v in cur):
			cur.append(v)
	n.set_meta(key, cur)


func _show_node(keys: Array, parent: Node3D = null) -> Node3D:
	var n := Node3D.new()
	n.set_meta("show_for", keys)
	(parent if parent else b._geo).add_child(n)
	return n


## Frees (or, with hide_keys, hides for those keys) the boxes of blockout.gd box() at `center` with `size`, anywhere
## under Geometry.
func _box_nodes(center: Vector3, size: Vector3) -> Array:
	var out: Array = []
	for c in _all_nodes(b.get_node("Geometry"), []):
		if c is MeshInstance3D and c.mesh is BoxMesh and _approx(c.position, center) and _approx((c.mesh as BoxMesh).size, size):
			out.append(c)
		elif c is StaticBody3D and _approx(c.position, center) and c.get_child_count() > 0:
			var sh = c.get_child(0).shape
			if sh is BoxShape3D and _approx(sh.size, size):
				out.append(c)
	if out.is_empty():
		push_warning("blockout_zone7: box %s %s not found" % [center, size])
	return out


func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), {}, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	if not rooms.is_empty():
		m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("vp", key)


func _omni(pos: Vector3, col: Color, energy: float, rng: float, shadow: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = shadow
	b._geo.add_child(l)
	return l


func _spot(pos: Vector3, target: Vector3, col: Color, energy: float, angle: float, shadow: bool, rng: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.spot_angle = angle
	l.spot_angle_attenuation = 0.7
	l.spot_range = rng
	l.shadow_enabled = shadow
	var d := (target - pos).normalized()
	l.transform = Transform3D(Basis.looking_at(d, Vector3.FORWARD if absf(d.y) > 0.97 else Vector3.UP), pos)
	b._geo.add_child(l)
	return l


## Touch radius for an angular size seen from a point.
func _r_at(eye: Vector2, p: Vector3, size_deg: float) -> float:
	return Vector2(p.x - eye.x, p.z - eye.y).length() * tan(deg_to_rad(size_deg * 0.5))


## Transition mark like blockout_house.gd _mark (floor mark ≤ 3.45 m away, else raised in the doorway).
func _mark(from_vp: String, eye: Vector2, to_vp: String, door: Vector2, floor_y: float) -> void:
	var d := eye.distance_to(door)
	var p: Vector3
	if d >= 3.45:
		var q := eye + (door - eye).normalized() * 3.45
		p = Vector3(q.x, floor_y, q.y)
	else:
		p = Vector3(door.x, floor_y + maxf(0.0, 1.55 + tan(deg_to_rad(-24.0)) * d), door.y)
	b.anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


# ================================================================== A1: the boathouse inside (street scene)

## Pier frame point (blockout.gd _pl): t along the pier, s to its right, up above the deck.
func _pl(t: float, s: float, up: float = 0.0) -> Vector3:
	return b._pl(t, s, up)


func _pb(extra: float = 0.0) -> Basis:
	return b._pier_basis(extra)


## A box in the pier frame: size x across (s), y up, z along (t).
func _sbox(t: float, s: float, up: float, sz: Vector3, col: Color, parent: Node3D = null) -> MeshInstance3D:
	return b.obox(_pl(t, s, up), sz, _pb(), _mat(col), parent)


func _shed_inside() -> void:
	var stc := (BO.SHED_T0 + BO.SHED_T1) * 0.5
	var ssc := (BO.SHED_S0 + BO.SHED_S1) * 0.5
	var sl: float = BO.SHED_T1 - BO.SHED_T0
	var sw: float = BO.SHED_S1 - BO.SHED_S0
	var keys := ["VP-SHED-1"]
	# the solid box and the outer floor go for the inside (outside — PIER-1, PATH-1 — they stay)
	for n in _box_nodes(_pl(stc, ssc, 1.25), Vector3(sw, 2.8, sl)):
		_add_list_meta(n, "hide_for", keys)
	var fl: Node = b.get_node("Geometry").find_child("ShedFloor", true, false)
	if fl:
		_add_list_meta(fl, "hide_for", keys)
	# the bank rises under the back half of the shed (it stands on it): inside, the grass came up through the floor.
	# Through the door only the pier, the lake and the far ring are seen — the terrain goes for the inside.
	var ter: Node = b.get_node("Geometry").find_child("Terrain", true, false)
	if ter:
		_add_list_meta(ter, "hide_for", keys)
	var root := _show_node(keys, b.get_node("Geometry") as Node3D)
	var prev: Node3D = b._geo
	b._geo = root
	var t0: float = BO.SHED_T0
	var t1: float = BO.SHED_T1
	var s0: float = BO.SHED_S0
	var s1: float = BO.SHED_S1
	var wet := BO.PLANK_WET
	# floor boards across (s), the slip cut out along the far side under the water door
	var t := t0
	var k := 0
	while t < t1 - 0.01:
		var tc := t + 0.11
		var col := BO.PLANK.darkened(0.12 + 0.05 * (k % 3))
		if tc > SLIP_T.x and tc < SLIP_T.y:
			_sbox(tc, (s0 + SLIP_S.x) * 0.5, -0.03, Vector3(SLIP_S.x - s0, 0.05, 0.2), col)
			_sbox(tc, (SLIP_S.y + s1) * 0.5, -0.03, Vector3(s1 - SLIP_S.y, 0.05, 0.2), col)
		else:
			_sbox(tc, (s0 + s1) * 0.5, -0.03, Vector3(sw, 0.05, 0.2), col)
		t += 0.22
		k += 1
	# the slip: dark water below, its timber edges
	b.obox(_pl((SLIP_T.x + SLIP_T.y) * 0.5, (SLIP_S.x + SLIP_S.y) * 0.5, BO.WATER_Y - BO.DECK_Y + 0.02),
		Vector3(SLIP_S.y - SLIP_S.x + 0.4, 0.02, SLIP_T.y - SLIP_T.x + 0.4), _pb(), b._mat2(Color("#1E2A2E"), 0.05, 0.95))
	for ss in [SLIP_S.x, SLIP_S.y]:
		_sbox((SLIP_T.x + SLIP_T.y) * 0.5, ss, -0.25, Vector3(0.08, 0.45, SLIP_T.y - SLIP_T.x), wet.darkened(0.2))
	_sbox(SLIP_T.x, (SLIP_S.x + SLIP_S.y) * 0.5, -0.25, Vector3(SLIP_S.y - SLIP_S.x, 0.45, 0.08), wet.darkened(0.2))
	# walls of vertical boards with thin gaps (the day comes in as lines); the door and the water door from inside
	_board_wall("t", t0, s0, s1, [])
	_board_wall("t", t1, s0, s1, [[BO.SHED_DOOR_S - 0.5, BO.SHED_DOOR_S + 0.5, 2.0]])
	_board_wall("s", s0, t0, t1, [])
	_board_wall("s", s1, t0, t1, [])
	# the gable inside: two roof slopes of boards, the tie beam and the ridge
	var rise := 1.6
	var half := sw * 0.5 + 0.3
	var ang := atan2(rise, half)
	for side in [-1.0, 1.0]:                       # two-sided quads (the zone 1 prism is seen from inside otherwise)
		var e0 := _pl(t0 - 0.3, ssc + side * half, 2.61)
		var e1 := _pl(t1 + 0.3, ssc + side * half, 2.61)
		var r1 := _pl(t1 + 0.3, ssc, 2.61 + rise)
		var r0 := _pl(t0 - 0.3, ssc, 2.61 + rise)
		_poly([e0, e1, r1, r0], BOARDS.darkened(0.2))
	_sbox(stc, ssc, 2.62, Vector3(sw, 0.12, 0.14), BOARDS.darkened(0.35))
	_sbox(stc, ssc, 2.65 + rise - 0.12, Vector3(0.12, 0.12, sl + 0.3), BOARDS.darkened(0.35))
	for tt in [t0 + 0.1, t1 - 0.1]:
		_gable_end(tt, ssc, half, rise)
	for ss in [s0 + 0.02, s1 - 0.02]:              # the eave strips: side walls up under the slopes
		_sbox(stc, ss, 2.78, Vector3(0.03, 0.3, sl), BOARDS.darkened(0.25))
	# the door to the pier, open (after П06 the player came in): the zone 1 leaf and padlock hidden, the leaf ajar outwards
	for n in _box_nodes(_pl(t1 + 0.03, BO.SHED_DOOR_S, 0.95), Vector3(1.0, 2.0, 0.06)):
		_add_list_meta(n, "hide_for", keys)
	for n in _box_nodes(_pl(t1 + 0.08, BO.SHED_DOOR_S + 0.32, 0.9), Vector3(0.1, 0.14, 0.05)):
		_add_list_meta(n, "hide_for", keys)
	_door_leaf(35.0)
	_hoist()
	_map_and_oars()
	_rig_chest()
	_search_corner()
	_water_gate()
	_shed_life()
	# light: the late-afternoon day through the board gaps (the sun of the scene), the open door, the slip's water
	_omni(_pl(stc, ssc, 2.0), Color("#C8CCC8"), 0.5, 5.0)
	_omni(_pl(t1 - 0.3, BO.SHED_DOOR_S, 1.2), Color("#E8E6DE"), 0.9, 3.2)
	_omni(_pl((SLIP_T.x + SLIP_T.y) * 0.5, (SLIP_S.x + SLIP_S.y) * 0.5, -0.4), Color("#A8C0C8"), 0.5, 3.5)
	b._geo = prev


## The boathouse door ajar outwards by `ang` (hinge on the far side of the door, as the padlock is on the pier side).
func _door_leaf(ang_deg: float) -> void:
	var hinge := _pl(BO.SHED_T1 + 0.03, BO.SHED_DOOR_S - 0.5, 0.0)
	var along := (_pl(0, 1.0) - _pl(0, 0)).normalized()
	var out := (_pl(1.0, 0) - _pl(0, 0)).normalized()
	var a := deg_to_rad(ang_deg)
	var dir := (along * cos(a) + out * sin(a)).normalized()
	b.obox(hinge + dir * 0.5 + Vector3(0, 0.95, 0), Vector3(1.0, 2.0, 0.06), Basis(dir, Vector3.UP, dir.cross(Vector3.UP)), _mat(Color("#4A3829")))


## The two triangular gable ends (boards), at t = tt.
func _gable_end(tt: float, ssc: float, half: float, rise: float) -> void:
	var a := _pl(tt, ssc - half + 0.3, 2.65)
	var c := _pl(tt, ssc + half - 0.3, 2.65)
	var top := _pl(tt, ssc, 2.65 + rise - 0.06)
	_poly([a, c, top], BOARDS.darkened(0.15))


## A wall of vertical boards along `ax` ("t": a front/back wall at t = at, running over s a0…a1; "s": a side wall at
## s = at over t a0…a1). holes: [[a, b, height]] — door openings from the floor.
func _board_wall(ax: String, at: float, a0: float, a1: float, holes: Array) -> void:
	var w := 0.18
	var x := a0
	var k := 0
	while x < a1 - 0.02:
		var c := x + w * 0.5
		var hh := 2.65
		var y0 := 0.0
		for h in holes:
			if c > float(h[0]) and c < float(h[1]):
				y0 = float(h[2])
		if y0 < hh:
			var col := BOARDS.darkened(0.04 * (k % 4))
			var y := (y0 + hh) * 0.5
			if ax == "t":
				_sbox(at, c, y, Vector3(w - 0.014, hh - y0, 0.03), col)
			else:
				_sbox(c, at, y, Vector3(0.03, hh - y0, w - 0.014), col)
		x += w
		k += 1
	# a horizontal batten at 1.0 and 2.0 m (the boards are nailed to it)
	for y in ([2.1] if not holes.is_empty() else [0.9, 2.1]):
		if ax == "t":
			_sbox(at - signf(at - 1.25) * 0.03, (a0 + a1) * 0.5, y, Vector3(a1 - a0, 0.08, 0.03), BOARDS.darkened(0.3))
		else:
			_sbox((a0 + a1) * 0.5, at - signf(at + 3.15) * 0.03, y, Vector3(0.03, 0.08, a1 - a0), BOARDS.darkened(0.3))


## HS-SHED-HOIST (5.1, 6.2): the beam across the back wall at 2.2 m, the pole (~3 m, iron hook) hung level on two
## slings under it, the rope from its middle over the pulley block to the empty counterweight hook; the shelf with
## the cast weights below (values: shed_weight_1…6 — notches in fives), the pole's weight cut into the beam
## (shed_beam_mark). No other notched weights in the boathouse (5.5).
func _hoist() -> void:
	var tb: float = BO.SHED_T0 + 0.22
	b._obj = "shed_hoist"
	_sbox(tb, -3.15, 2.2, Vector3(3.9, 0.16, 0.14), ATTIC_WOOD.darkened(0.1))                 # the beam
	var pole_up := 1.86
	var s_a := -4.6
	var s_b := -1.7
	var pole_a := _pl(tb + 0.1, s_a, pole_up)
	var pole_b := _pl(tb + 0.1, s_b, pole_up)
	b.capsule(pole_a, pole_b, 0.024, _mat(Color("#8A6A44")))                                     # the pole
	b.capsule(pole_a, pole_a + (_pl(tb + 0.1, s_a - 0.12, pole_up - 0.1) - pole_a), 0.012, _mat(BO.IRON))   # iron hook
	b.torus_at(_pl(tb + 0.1, s_a - 0.12, pole_up - 0.13), 0.03, 0.045, _mat(BO.IRON))
	for ss in [s_a + 0.45, s_b - 0.45]:                                                           # the two slings
		b.capsule(_pl(tb + 0.1, ss - 0.12, pole_up), _pl(tb + 0.05, ss, 2.12), 0.008, _mat(Color("#B8A878")))
		b.capsule(_pl(tb + 0.1, ss + 0.12, pole_up), _pl(tb + 0.05, ss, 2.12), 0.008, _mat(Color("#B8A878")))
	var pul := _pl(tb + 0.12, -1.45, 2.02)                                                       # the pulley block
	b.obox(pul, Vector3(0.06, 0.16, 0.1), _pb(), _mat(ATTIC_WOOD))
	b.cyl(pul + Vector3(0, -0.02, 0), 0.06, 0.03, BO.IRON, false, 12).transform.basis = _pb() * Basis(Vector3.FORWARD, deg_to_rad(90.0))
	b.capsule(_pl(tb + 0.1, -3.15, pole_up), _pl(tb + 0.1, -3.15, 2.12), 0.007, _mat(Color("#B8A878")))
	b.capsule(_pl(tb + 0.12, -3.15, 2.12), pul + Vector3(0, 0.05, 0), 0.007, _mat(Color("#B8A878")))
	var hk := _pl(tb + 0.12, -1.45, 1.2)                                                         # the empty counterweight hook
	b.capsule(pul + Vector3(0, -0.06, 0), hk, 0.007, _mat(Color("#B8A878")))
	b.torus_at(hk + Vector3(0, -0.04, 0), 0.025, 0.04, _mat(BO.IRON))
	b._obj = "shed_weights"
	_sbox(BO.SHED_T0 + 0.2, -2.3, 1.0, Vector3(1.4, 0.04, 0.32), ATTIC_WOOD)                    # the shelf
	for k in 6:
		var w := _pl(BO.SHED_T0 + 0.2, -2.85 + k * 0.22, 1.02)
		b.cyl(w, 0.07 - 0.004 * (k % 3), 0.1 + 0.015 * (k % 2), BO.IRON.lightened(0.15), false, 14)
		b.anchor("shed_weight_%d" % (k + 1), w + Vector3(0, 0.06, 0), ["VP-SHED-1"], 0.07)
	b._obj = ""
	b.anchor("shed_beam_mark", _pl(tb + 0.075, -3.15, 2.2), ["VP-SHED-1"], 0.12)
	b.anchor("HS-SHED-HOIST", _pl(tb + 0.1, -3.0, 1.6), ["VP-SHED-1"], _r_at(_shed_eye2(), _pl(tb, -3.0), 40.0))


func _shed_eye2() -> Vector2:
	var e := _pl(SH_VP.x, SH_VP.y)
	return Vector2(e.x, e.z)


## HS-SHED-MAP (5.1, 6.4): the depth map under glass on the back wall near the far corner, the oar board beside it on
## the far wall — pairs of oars on numbered hooks (the numbers are a values layer; 5.5: no boats, oars or numbers
## anywhere else).
func _map_and_oars() -> void:
	var t0: float = BO.SHED_T0 + 0.03
	b._obj = "shed_map"
	_sbox(t0, -4.2, 1.42, Vector3(0.7, 0.52, 0.03), ATTIC_WOOD.darkened(0.2))
	_sbox(t0 + 0.02, -4.2, 1.42, Vector3(0.62, 0.44, 0.01), Color("#C8C4A8"))
	_sbox(t0 + 0.03, -4.28, 1.4, Vector3(0.22, 0.16, 0.004), Color("#6E8A94"))                 # the lake on the map
	_sbox(t0 + 0.035, -4.12, 1.46, Vector3(0.05, 0.03, 0.004), Color("#6A5A44"))                # the pier drawn
	b.obox(_pl(t0 + 0.04, -4.2, 1.42), Vector3(0.62, 0.44, 0.004), _pb(), b._mat2(Color("#DDE6EA"), 0.05, 0.9, 0.0, 0.18))
	b._obj = "shed_oars"
	var sw: float = BO.SHED_S0 + 0.03
	_sbox(0.2, sw, 1.3, Vector3(0.03, 1.5, 1.2), ATTIC_WOOD.darkened(0.15))                     # the board
	for p in 3:
		var tc := -0.2 + p * 0.4
		b.box(_pl(tc, sw + 0.05, 1.95), Vector3(0.1, 0.06, 0.08), BO.IRON, BO.PIER_HEADING, false)   # the hook
		b.anchor("shed_oar_hook_%d" % (p + 1), _pl(tc, sw + 0.03, 2.02), ["VP-SHED-1"], 0.06)
		for o in [-0.06, 0.06]:
			b.capsule(_pl(tc + o, sw + 0.08, 0.7), _pl(tc + o, sw + 0.08, 1.95), 0.018, _mat(Color("#9A7A54")))
			_sbox(tc + o, sw + 0.08, 0.58, Vector3(0.02, 0.32, 0.09), Color("#9A7A54"))          # the blade
	b._obj = ""
	b.anchor("HS-SHED-MAP", _pl(t0 + 0.05, -4.5, 1.4), ["VP-SHED-1"], _r_at(_shed_eye2(), _pl(t0, -4.5), 18.0))


## HS-SHED-CHEST (5.1): the rigging chest on the far wall, the lid up; inside coiled rope, shackles and Tarn's
## inventory (a card on the inside of the lid — DOC-SHED-INVENTORY).
func _rig_chest() -> void:
	var cs := _pl(1.0, BO.SHED_S0 + 0.32, 0.0)
	b._obj = "shed_chest"
	b.obox(cs + Vector3(0, 0.22, 0), Vector3(0.48, 0.44, 0.85), _pb(), _mat(Color("#5A4030")))
	b.obox(cs + Vector3(0, 0.441, 0), Vector3(0.42, 0.005, 0.79), _pb(), _mat(Color("#1E1812")))          # dark inside
	var lid_c := _pl(1.0, BO.SHED_S0 + 0.1, 0.7)
	b.obox(lid_c, Vector3(0.04, 0.5, 0.85), _pb() * Basis(Vector3.BACK, deg_to_rad(-12.0)), _mat(Color("#5A4030")))
	b._obj = "shed_inventory"
	b.obox(lid_c + (_pl(1.0, BO.SHED_S0 + 0.13, 0.0) - _pl(1.0, BO.SHED_S0 + 0.1, 0.0)), Vector3(0.006, 0.26, 0.2),
		_pb() * Basis(Vector3.BACK, deg_to_rad(-12.0)), _mat(PAPER))
	b._obj = "shed_chest"
	b.torus_at(cs + Vector3(0, 0.47, 0), 0.08, 0.14, _mat(Color("#B8A878"))).scale = Vector3(1, 0.4, 1)    # rope coil
	b._obj = ""
	b.anchor("HS-SHED-CHEST", cs + Vector3(0, 0.45, 0), ["VP-SHED-1"], _r_at(_shed_eye2(), cs, 16.0))


## HS-SHED-SEARCH (5.1, 6.3): the deck-side wall by the door — the dry hook with the wisps on the nail beside it, the
## string on the hook (hard), the shelf below with the dry ring of the hat in the dust, the net on the wall (pressed,
## hard), the threshold. No other hooks, nails or dry spots by the door (5.5); the hinge and the lock neutral.
func _search_corner() -> void:
	var sw: float = BO.SHED_S1 - 0.03
	b._obj = "shed_search_hook"
	var hk := _pl(2.3, sw, 1.62)
	b.box(hk, Vector3(0.04, 0.04, 0.1), BO.IRON.lightened(0.15), BO.PIER_HEADING, false)
	b.capsule(hk + (_pl(2.3, sw - 0.08, 1.62) - _pl(2.3, sw, 1.62)), hk + (_pl(2.3, sw - 0.1, 1.7) - _pl(2.3, sw, 1.62)), 0.01, _mat(BO.IRON.lightened(0.15)))
	b.anchor("shed_hook", hk, ["VP-SHED-1"], 0.06)
	b._obj = "shed_search_nail"
	b.box(_pl(2.48, sw - 0.02, 1.68), Vector3(0.012, 0.012, 0.04), BO.IRON, BO.PIER_HEADING, false)
	b._obj = "shed_search_shelf"
	_sbox(2.3, sw - 0.14, 1.2, Vector3(0.26, 0.03, 0.6), ATTIC_WOOD)
	_sbox(2.3, sw - 0.14, 1.218, Vector3(0.24, 0.004, 0.58), Color("#8A8070"))                  # the dust
	b._obj = "shed_search_net"
	_sbox(1.55, sw - 0.02, 1.5, Vector3(0.02, 0.9, 0.7), NET.darkened(0.2))
	for k in 6:
		_sbox(1.55, sw - 0.035, 1.12 + k * 0.15, Vector3(0.006, 0.008, 0.68), NET.lightened(0.1))
	b._obj = "shed_threshold"
	_sbox(BO.SHED_T1 - 0.05, BO.SHED_DOOR_S, 0.012, Vector3(1.0, 0.03, 0.12), BO.PLANK.darkened(0.25))
	b._obj = ""
	var c := _pl(2.4, BO.SHED_S1 - 0.4, 1.0)
	b.anchor("HS-SHED-SEARCH", c, ["VP-SHED-1"], _r_at(_shed_eye2(), c, 30.0))


## The low lattice gate at the slip's mouth under the water door (between the floor and the water): rusty bolt, a
## cobweb from the bolt to the frame (PIER-03 target; on the panorama — painting, the touch is in the search screen).
func _water_gate() -> void:
	var tg: float = BO.SHED_T1 - 0.06
	var sc := (SLIP_S.x + SLIP_S.y) * 0.5
	var lo: float = BO.WATER_Y - BO.DECK_Y + 0.05
	var hh := -0.05 - lo
	b._obj = "shed_watergate"
	for k in 9:
		_sbox(tg, SLIP_S.x + 0.06 + k * 0.135, lo + hh * 0.5, Vector3(0.025, hh, 0.025), RUST)
	for y in [lo + 0.08, lo + hh - 0.06]:
		_sbox(tg, sc, y, Vector3(SLIP_S.y - SLIP_S.x, 0.03, 0.025), RUST)
	_sbox(tg - 0.03, SLIP_S.y - 0.15, lo + hh * 0.55, Vector3(0.18, 0.035, 0.03), RUST.darkened(0.25))   # the bolt
	b.obox(_pl(tg - 0.035, SLIP_S.y - 0.05, lo + hh * 0.75), Vector3(0.14, 0.14, 0.004), _pb() * Basis(Vector3.BACK, 0.6),
		b._mat2(Color("#E8E8E8"), 1.0, 0.0, 0.0, 0.35))                                               # cobweb
	b._obj = ""
	# the water door above the slip (inside of the zone 1 door): its boards are part of the front board wall


## Nets on the back wall corner, a lantern on a hook under the ridge, a coil of rope, a bucket of tar — no hooks or
## oars by the door (5.5).
func _shed_life() -> void:
	b._obj = "shed_lantern"
	var ln := _pl(1.25, -3.15, 2.3)
	b.capsule(ln + Vector3(0, 0.35, 0), ln + Vector3(0, 0.12, 0), 0.006, _mat(BO.IRON))
	b.cyl(ln, 0.07, 0.12, Color("#8A9AA0"), false, 10)
	b.cyl(ln + Vector3(0, 0.12, 0), 0.06, 0.03, BO.IRON, false, 10)
	b._obj = ""
	_sbox(BO.SHED_T0 + 0.05, -1.5, 1.4, Vector3(0.5, 1.1, 0.02), NET.darkened(0.1))
	b.torus_at(_pl(0.2, -1.6, 0.05), 0.12, 0.24, _mat(Color("#8C7B5A"))).scale = Vector3(1, 0.3, 1)
	b.cyl(_pl(0.0, -4.6, 0.0), 0.16, 0.32, Color("#2A2420"), false, 12)                          # tar bucket


func _shed_viewpoint_and_closeups() -> void:
	var e := _pl(SH_VP.x, SH_VP.y)
	b.vp("VP-SHED-1", e.x, e.z, 60.0, true, BO.DECK_Y)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("panorama", "pan_shed_1_day")
	m.set_meta("exposure", 1.2)
	# marks: SHED-1 → PIER-1 through the door (277°); PIER-1 → SHED-1 at the door (the gate HS-PIER-SHED is the lock)
	var door := _pl(BO.SHED_T1, BO.SHED_DOOR_S)
	_mark("VP-SHED-1", Vector2(e.x, e.z), "VP-PIER-1", Vector2(door.x, door.z), BO.DECK_Y)
	b.anchor("exit:VP-PIER-1>VP-SHED-1", _pl(BO.SHED_T1 + 0.6, BO.SHED_DOOR_S, 0.0), ["VP-PIER-1"], 0.6)
	# close-ups (spec A4): the hoist, the map with the oar board, the chest, the corner by the door and the gate
	var k := "VP-SHED-1"
	_cu("cu_shed_hoist", _pl(1.6, -3.1, 1.55), _pl(BO.SHED_T0, -3.1, 1.55), 66.0, [], k)
	_cu("cu_shed_map", _pl(1.3, -3.6, 1.5), _pl(BO.SHED_T0 + 0.2, -4.75, 1.4), 56.0, [], k)
	_cu("cu_shed_chest", _pl(1.0, -3.95, 1.35), _pl(1.0, BO.SHED_S0 + 0.32, 0.4), 50.0, [], k)
	_cu("cu_shed_search", _pl(0.75, -3.0, 1.45), _pl(2.8, -2.4, 0.75), 70.0, [], k)


# ================================================================== A2: the attic archive (house scene)

func _slope_y(z: float) -> float:              # the north / south slope at z (outer surface)
	if z < TOPZN:
		return EAVE + (z - RZN) * (RTOP - EAVE) / (TOPZN - RZN)
	if z > TOPZS:
		return EAVE + (RZS - z) * (RTOP - EAVE) / (RZS - TOPZS)
	return RTOP


func _half_x(y: float) -> float:              # half width of the roof at height y (the hip lines)
	return RX - (y - EAVE) / (RTOP - EAVE) * (RX - TOPX)


func _attic() -> void:
	var shell: Node3D = b._room("shell")
	for n in _box_nodes(Vector3(0, (C2 + 9.0) * 0.5, -78), Vector3(30, 9.0 - C2, 12)):
		n.free()
	b._geo = shell
	var h := 9.0 - C2
	var ym := (C2 + 9.0) * 0.5
	b.box(Vector3(0, ym, -84.0 + TX * 0.5), Vector3(30, h, TX), BO.PLASTER)
	b.box(Vector3(0, ym, -72.0 - TX * 0.5), Vector3(30, h, TX), BO.PLASTER)
	b.box(Vector3(-15.0 + TX * 0.5, ym, -78.0), Vector3(TX, h, 12.0 - 2 * TX), BO.PLASTER)
	b.box(Vector3(15.0 - TX * 0.5, ym, -78.0), Vector3(TX, h, 12.0 - 2 * TX), BO.PLASTER)
	# the east wing's gable roof (ridge 12.2 over x 13) runs through the attic's east end: not drawn from inside
	for n in _all_nodes(b.get_node("Geometry"), []):
		if n is MeshInstance3D and n.mesh is PrismMesh and _approx(n.position, Vector3(13, 7.5 + 4.7 * 0.5, -66.175)):
			_add_list_meta(n, "hide_for", ["VP-ARCH-1"])
		# the main hip's bottom cap (a disc at the eave, 9.0, facing down) closed every close-up below eye height
		if n is MeshInstance3D and n.mesh is CylinderMesh and _approx(n.position, Vector3(0, 11.0, -78.0)):
			_add_list_meta(n, "hide_for", ["VP-ARCH-1"])
	b._room("arch")
	var x0 := -15.0 + TX
	var x1 := 15.0 - TX
	var zn := -84.0 + TX
	var zs := -72.0 - TX
	# the floor: boards, the hatch hole (−1.0; −83.2) 0.8 × 0.8
	var hx := Vector2(HATCH.x - 0.4, HATCH.x + 0.4)
	var hz := Vector2(HATCH.y - 0.4, HATCH.y + 0.4)
	var fcol := ATTIC_WOOD.darkened(0.1)
	b.box(Vector3((x0 + hx.x) * 0.5, C2 + 0.03, -78.0), Vector3(hx.x - x0, 0.06, zs - zn), fcol)
	b.box(Vector3((hx.y + x1) * 0.5, C2 + 0.03, -78.0), Vector3(x1 - hx.y, 0.06, zs - zn), fcol)
	b.box(Vector3(HATCH.x, C2 + 0.03, (zn + hz.x) * 0.5), Vector3(0.8, 0.06, hz.x - zn), fcol)
	b.box(Vector3(HATCH.x, C2 + 0.03, (hz.y + zs) * 0.5), Vector3(0.8, 0.06, zs - hz.y), fcol)
	for k in 14:
		b.box(Vector3(0, C2 + 0.062, zn + 0.4 + k * 0.82), Vector3(x1 - x0, 0.004, 0.012), fcol.darkened(0.3), 0.0, false)
	# the knee walls (inner faces) up into the roof
	for w in [["z", zn, x0, x1, 9.85], ["z", zs, x0, x1, 9.85], ["x", x0, zn, zs, 9.35], ["x", x1, zn, zs, 9.35]]:
		var top: float = w[4]
		if w[0] == "z":
			b.box(Vector3((float(w[2]) + float(w[3])) * 0.5, (C2 + top) * 0.5, float(w[1]) + (0.012 if float(w[1]) < -78 else -0.012)),
				Vector3(float(w[3]) - float(w[2]), top - C2, 0.02), ATTIC_WALL, 0.0, false)
		else:
			b.box(Vector3(float(w[1]) + (0.012 if float(w[1]) < 0 else -0.012), (C2 + top) * 0.5, (float(w[2]) + float(w[3])) * 0.5),
				Vector3(0.02, top - C2, float(w[3]) - float(w[2])), ATTIC_WALL, 0.0, false)
	_roof_inside()
	_rafters()
	for ch in [Vector2(-6.0, -78.0), Vector2(7.0, -79.0)]:                         # the chimney stacks (blockout_house)
		b.box(Vector3(ch.x, (C2 + RTOP) * 0.5, ch.y), Vector3(0.9, RTOP - C2, 0.9), BO.BRICK.darkened(0.25), 0.0, false)
	_skylight_inside()
	_board()
	_stove()
	_patent_chest()
	_photo_box()
	_shelves()
	_hatch_top()
	# light: the even grey day of the skylight (spec 4.2), weak fill so the low corners are not black
	_omni(Vector3(0.0, 11.5, -78.0), Color("#C9CCD0"), 0.9, 16.0)
	_omni(Vector3(-9.0, 10.0, -78.0), Color("#C9CCD0"), 0.3, 9.0)
	_omni(Vector3(9.0, 10.0, -77.0), Color("#C9CCD0"), 0.3, 9.0)


## The roof's inner faces (0.06 under the outer hip): N and S slopes, E and W slopes, the flat top; the skylight
## hole in the north slope.
func _roof_inside() -> void:
	var d := 0.15
	var col := ROOF_IN
	b._obj = "attic_roof"
	var nw := Vector3(-RX, EAVE - d, RZN)
	var ne := Vector3(RX, EAVE - d, RZN)
	var sw := Vector3(-RX, EAVE - d, RZS)
	var se := Vector3(RX, EAVE - d, RZS)
	var tnw := Vector3(-TOPX, RTOP - d, TOPZN)
	var tne := Vector3(TOPX, RTOP - d, TOPZN)
	var tsw := Vector3(-TOPX, RTOP - d, TOPZS)
	var tse := Vector3(TOPX, RTOP - d, TOPZS)
	_poly([sw, se, tse, tsw], col)                                    # south slope
	_poly([nw, tnw, tsw, sw], col.darkened(0.08))                     # west
	_poly([ne, se, tse, tne], col.darkened(0.08))                     # east
	_poly([tnw, tne, tse, tsw], col.darkened(0.15))                   # flat top
	# north slope around the hole: z of the hole's lower / upper edges in the slope
	var th := atan2(RTOP - EAVE, TOPZN - RZN)
	var za := SKY_Z - SKY_L * 0.5 * cos(th)
	var zb := SKY_Z + SKY_L * 0.5 * cos(th)
	var pa := func(x: float, z: float) -> Vector3: return Vector3(x, _slope_y(z) - d, z)
	var ya := _slope_y(za)
	var yb := _slope_y(zb)
	_poly([nw, ne, pa.call(_half_x(ya), za), pa.call(-_half_x(ya), za)], col)                         # below the hole
	_poly([pa.call(-_half_x(yb), zb), pa.call(_half_x(yb), zb), tne, tnw], col)                       # above it
	_poly([pa.call(-_half_x(ya), za), pa.call(SKY_X - SKY_W * 0.5, za), pa.call(SKY_X - SKY_W * 0.5, zb), pa.call(-_half_x(yb), zb)], col)
	_poly([pa.call(SKY_X + SKY_W * 0.5, za), pa.call(_half_x(ya), za), pa.call(_half_x(yb), zb), pa.call(SKY_X + SKY_W * 0.5, zb)], col)
	b._obj = ""


## Rafters on the N/S slopes every 1.5 m, two purlins each side, tie beams across under the flat top.
func _rafters() -> void:
	var col := ATTIC_WOOD.darkened(0.3)
	var th := atan2(RTOP - EAVE, TOPZN - RZN)
	var ln := (TOPZN - RZN) / cos(th)
	for k in range(-2, 3):                     # full rafters within the flat top's width (the hip lines beyond)
		var x := k * 1.5
		if absf(x - SKY_X) < 0.65:
			continue
		for side in [-1.0, 1.0]:
			var zc := (RZN + TOPZN) * 0.5 if side < 0 else (RZS + TOPZS) * 0.5
			var yc := (EAVE + RTOP) * 0.5 - 0.15
			b.obox(Vector3(x, yc, zc), Vector3(0.1, 0.16, ln), Basis(Vector3.RIGHT, side * th), _mat(col))
	for zz in [-79.4, -78.0, -76.6]:
		b.box(Vector3(0, RTOP - 0.25, zz), Vector3(2.0 * TOPX, 0.18, 0.16), col, 0.0, false)
	var zt := RZN + (11.0 - EAVE) / (RTOP - EAVE) * (TOPZN - RZN)                   # collar ties N–S at 11.0
	for xx in [-12.0, -6.0, 0.0, 6.0, 12.0]:
		b.box(Vector3(xx, 11.0, -78.0), Vector3(0.14, 0.16, 2.0 * (-78.0 - zt)), col, 0.0, false)


## The skylight from inside (ARCH-03): the lining of the hole, the frame and the glazing bar, the even north daylight
## (a pale glowing pane — the sky is not drawn; the glass outside is blockout_zone5.gd), the beam down onto the board.
func _skylight_inside() -> void:
	var th := atan2(RTOP - EAVE, TOPZN - RZN)
	var n := Vector3(0.0, cos(th), -sin(th))              # out of the slope (north and up)
	var dd := Vector3(0.0, sin(th), cos(th))              # up the slope
	var bas := Basis(Vector3(1, 0, 0), n, dd)
	var p := Vector3(SKY_X, _slope_y(SKY_Z), SKY_Z)
	b._obj = "arch_skylight"
	b.obox(p + n * 0.02, Vector3(SKY_W, 0.01, SKY_L), bas, b._mat2(DAY, 1.0, 0.0, 2.2))           # the daylight pane
	var fr := _mat(Color("#6A5A48"))
	for sx in [-1.0, 1.0]:                                                                       # the lining (reveal)
		b.obox(p + Vector3(sx * (SKY_W * 0.5 + 0.03), 0, 0) - n * 0.08, Vector3(0.06, 0.2, SKY_L + 0.12), bas, fr)
	for sy in [-1.0, 1.0]:
		b.obox(p + dd * sy * (SKY_L * 0.5 + 0.03) - n * 0.08, Vector3(SKY_W + 0.12, 0.2, 0.06), bas, fr)
	b.obox(p + n * 0.0, Vector3(0.04, 0.05, SKY_L), bas, fr)                                     # the glazing bar
	b._obj = ""
	_spot(p - n * 0.3, Vector3(BOARD.x, C2 + 0.85, BOARD.y), Color("#E2E8EE"), 3.2, 26.0, true, 6.0)
	_omni(p - n * 0.6, Color("#DCE2E8"), 0.8, 4.0)
	# dust in the beam: a faint glowing shaft from the window to the board
	var top := p - n * 0.15
	var bot := Vector3(BOARD.x, C2 + 0.9, BOARD.y)
	var shaft: MeshInstance3D = b.capsule(top, bot, 0.32, b._mat2(Color("#F0F0E8"), 1.0, 0.0, 0.4, 0.06))
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.anchor("HS-ARCH-SKYLIGHT", p - n * 0.05, ["VP-ARCH-1"], _r_at(ARCH_VP, p, 20.0))


## The sloping board for the sheets under the skylight (3.0; −81.4), 0.8 m: an old drawing table, the top tilted
## towards the room; empty (the patent and the fragment are the ARCH-03 screen).
func _board() -> void:
	var c := Vector3(BOARD.x, C2, BOARD.y)
	b._obj = "arch_board"
	for sx in [-0.4, 0.4]:
		for sz in [-0.25, 0.25]:
			b.box(c + Vector3(sx, 0.36, sz), Vector3(0.05, 0.72, 0.05), ATTIC_WOOD.darkened(0.2), 0.0, false)
	b.obox(c + Vector3(0, 0.8, 0), Vector3(0.95, 0.03, 0.62), Basis(Vector3.RIGHT, deg_to_rad(-18.0)), _mat(Color("#8A7458")))
	b.obox(c + Vector3(0, 0.71, 0.3), Vector3(0.95, 0.03, 0.04), Basis(), _mat(ATTIC_WOOD))   # the ledge
	b._obj = ""
	b.anchor("arch_board_top", c + Vector3(0, 0.82, 0), ["VP-ARCH-1"], 0.3)


## HS-ARCH-STOVE (−6.0; −77.0): a cast-iron stove at the chimney, its door ajar with burnt scraps inside, the flue into
## the stack; beside it on a crate the folder of accounts (no name on it — «Гримм» only in the letters, 5.5).
func _stove() -> void:
	var c := Vector3(STOVE.x, C2, STOVE.y)
	b._obj = "arch_stove"
	for sx in [-0.2, 0.2]:
		for sz in [-0.18, 0.18]:
			b.box(c + Vector3(sx, 0.08, sz), Vector3(0.05, 0.16, 0.05), BO.IRON, 0.0, false)
	b.box(c + Vector3(0, 0.45, 0), Vector3(0.5, 0.58, 0.46), Color("#2E2C2A"))
	b.box(c + Vector3(0, 0.76, 0), Vector3(0.56, 0.04, 0.52), Color("#3A3836"), 0.0, false)
	b.box(c + Vector3(0, 0.42, 0.235), Vector3(0.26, 0.24, 0.01), Color("#0E0C0A"), 0.0, false)          # the dark mouth
	b.obox(c + Vector3(0.22, 0.42, 0.33), Vector3(0.26, 0.24, 0.02), Basis(Vector3.UP, deg_to_rad(-60.0)), _mat(Color("#34322F")))   # door ajar
	for k in 4:
		b.box(c + Vector3(-0.08 + k * 0.05, 0.32, 0.18), Vector3(0.05, 0.004, 0.04), Color("#C8BBA0").darkened(0.2 + 0.15 * (k % 2)), 20.0 * k, false)
	b.cyl(c + Vector3(0, 0.78, -0.1), 0.07, 0.5, Color("#2A2826"), false, 12)
	b.capsule(c + Vector3(0, 1.28, -0.1), Vector3(STOVE.x, C2 + 1.35, -77.55), 0.07, _mat(Color("#2A2826")))
	b._obj = "arch_invoice_folder"
	var cr := c + Vector3(0.7, 0, 0.1)
	b.box(cr + Vector3(0, 0.2, 0), Vector3(0.45, 0.4, 0.35), ATTIC_WOOD)
	b.box(cr + Vector3(0, 0.42, 0), Vector3(0.24, 0.04, 0.32), Color("#7A6A4A"), 8.0, false)
	b.box(cr + Vector3(0, 0.445, 0), Vector3(0.22, 0.006, 0.3), PAPER.darkened(0.08), 8.0, false)
	b._obj = ""
	b.anchor("HS-ARCH-STOVE", c + Vector3(0.2, 0.5, 0.1), ["VP-ARCH-1"], _r_at(ARCH_VP, c, 14.0))
	b._omni(c + Vector3(1.2, 1.0, 0.6), WARM.lerp(Color("#D0D0D0"), 0.6), 0.5, 2.5, false)


## HS-ARCH-CHEST (−4.0; −79.0): an iron-bound chest, the lock of five numbered wheels on its front, the brass plate of
## the «Совиные часы» works with the owl in a circle on the lid (the patent sheet is the only other owl mark here).
func _patent_chest() -> void:
	var c := Vector3(CHEST.x, C2, CHEST.y)
	var face := Basis(Vector3.UP, deg_to_rad(-63.0))          # turned to the viewpoint (297° → its front at 117°)
	b._obj = "arch_chest"
	b.obox(c + Vector3(0, 0.27, 0), Vector3(0.95, 0.5, 0.55), face, _mat(Color("#5A3E28")))
	b.obox(c + Vector3(0, 0.55, 0), Vector3(0.97, 0.08, 0.57), face, _mat(Color("#4E3622")))
	for k in [-0.36, 0.0, 0.36]:                                                                 # the iron bands
		b.obox(c + face * Vector3(k, 0.3, 0), Vector3(0.05, 0.6, 0.58), face, _mat(BO.IRON))
	var fz := face * Vector3(0, 0, 0.29)
	b.obox(c + fz + Vector3(0, 0.33, 0), Vector3(0.36, 0.12, 0.03), face, _mat(BO.BRASS.darkened(0.3)))   # the lock plate
	for k in 5:
		var wp := c + fz * 1.06 + face * Vector3(-0.14 + k * 0.07, 0.33, 0)
		var wc: MeshInstance3D = b.cyl(wp, 0.025, 0.05, BO.BRASS, false, 12)
		wc.transform.basis = face * Basis(Vector3.FORWARD, deg_to_rad(90.0))
		wc.position = wp
		wc.material_override = _brass(0.1)
	b._obj = "arch_chest_plate"
	b.obox(c + Vector3(0, 0.596, 0), Vector3(0.22, 0.006, 0.14), face, _brass(0.12))
	b.torus_at(c + Vector3(0, 0.6, 0), 0.035, 0.045, _mat(BO.INK))
	b.ellipsoid(c + Vector3(0, 0.6, 0), Vector3(0.016, 0.004, 0.022), BO.INK)
	b._obj = ""
	b.anchor("HS-ARCH-CHEST", c + Vector3(0, 0.4, 0), ["VP-ARCH-1"], _r_at(ARCH_VP, c, 16.0))
	b.anchor("arch_chest_wheels", c + fz * 1.08 + Vector3(0, 0.33, 0), ["VP-ARCH-1"], 0.18)


## HS-ARCH-PHOTOS (4.0; −74.0): a round hat box on the floor, the lid leaning on it, old photographs inside.
func _photo_box() -> void:
	var c := Vector3(PHOTOS.x, C2, PHOTOS.y)
	b._obj = "arch_photos"
	b.cyl(c, 0.24, 0.22, Color("#6A5A48"), false, 18)
	b.cyl(c + Vector3(0, 0.218, 0), 0.22, 0.004, Color("#1E1A16"), false, 18)
	var lid: MeshInstance3D = b.cyl(c + Vector3(-0.3, 0.12, 0.1), 0.25, 0.05, Color("#7A6A54"), false, 18)
	lid.transform.basis = Basis(Vector3.FORWARD, deg_to_rad(70.0))
	_omni(c + Vector3(-0.3, 1.0, 0.3), Color("#E4DED2"), 0.7, 2.2)   # fill on the box (its close-up was one flat brown)
	for k in 3:
		b.box(c + Vector3(-0.06 + k * 0.05, 0.24 + k * 0.01, -0.02 + k * 0.03), Vector3(0.12, 0.004, 0.09), Color("#C8BCA0").darkened(0.1 * k), 15.0 * k - 10.0, false)
	b._obj = ""
	b.anchor("HS-ARCH-PHOTOS", c + Vector3(0, 0.2, 0), ["VP-ARCH-1"], _r_at(ARCH_VP, c, 14.0))


## Shelves of account folders tied with string along the low walls (years on the spines — digits only, 1901–1931, a
## painting matter; no 5-digit numbers, 5.5).
func _shelves() -> void:
	var cols := [Color("#6A5440"), Color("#5A4A3A"), Color("#7A644A"), Color("#4E4234"), Color("#6E5E4A")]
	var runs := [["x", -15.0 + TX + 0.25, -83.0, -73.0], ["x", 15.0 - TX - 0.25, -83.0, -73.0],
		["z", -72.0 - TX - 0.25, -13.5, -3.0], ["z", -72.0 - TX - 0.25, 6.0, 13.5]]
	var k := 0
	for r in runs:
		var a0: float = r[2]
		var a1: float = r[3]
		for lvl in 3:
			var y := C2 + 0.05 + lvl * 0.42
			if r[0] == "x":
				b.box(Vector3(float(r[1]), y, (a0 + a1) * 0.5), Vector3(0.4, 0.03, a1 - a0), ATTIC_WOOD, 0.0, false)
			else:
				b.box(Vector3((a0 + a1) * 0.5, y, float(r[1])), Vector3(a1 - a0, 0.03, 0.4), ATTIC_WOOD, 0.0, false)
			var a := a0 + 0.05
			while a < a1 - 0.2:
				var w := 0.18 + 0.05 * (k % 3)
				var col: Color = cols[k % cols.size()]
				if r[0] == "x":
					b.box(Vector3(float(r[1]), y + 0.17, a + w * 0.5), Vector3(0.32, 0.3, w - 0.02), col, 0.0, false)
				else:
					b.box(Vector3(a + w * 0.5, y + 0.17, float(r[1])), Vector3(w - 0.02, 0.3, 0.32), col, 0.0, false)
				a += w
				k += 1


## The hatch from above: the dark hole, the leaf standing open on its hinges, the ladder's top rails.
func _hatch_top() -> void:
	b._obj = "arch_hatch"
	b.box(Vector3(HATCH.x, C2 + 0.005, HATCH.y), Vector3(0.78, 0.01, 0.78), Color("#0C0B0A"), 0.0, false)
	b.box(Vector3(HATCH.x, C2 + 0.4, HATCH.y - 0.42), Vector3(0.8, 0.8, 0.03), BO.WALNUT.darkened(0.1), 0.0, false)
	for sx in [-0.25, 0.25]:
		b.box(Vector3(HATCH.x + sx, C2 + 0.45, HATCH.y + 0.25), Vector3(0.05, 0.9, 0.05), ATTIC_WOOD, 0.0, false)
	b.box(Vector3(HATCH.x, C2 + 0.88, HATCH.y + 0.25), Vector3(0.55, 0.04, 0.04), ATTIC_WOOD, 0.0, false)
	b._obj = ""


func _attic_viewpoint() -> void:
	b.vp("VP-ARCH-1", ARCH_VP.x, ARCH_VP.y, 32.0, true, C2)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["arch", "shell"])
	m.set_meta("exposure", 1.2)
	m.set_meta("panorama", "pan_arch_1_day")
	_mark("VP-ARCH-1", ARCH_VP, "VP-GAL-1", HATCH, C2)
	_mark("VP-GAL-1", Vector2(-0.6, -78.6), "VP-ARCH-1", HATCH, F2)
	# the map page f3 (the attic): one room, the hatch as a ladder
	var plan := {"floor": "f3", "level_y": C2, "rooms": [
			{"id": "archive", "name_key": "room.archive", "state": "zone", "poly": [[-15.0, -84.0], [15.0, -84.0], [15.0, -72.0], [-15.0, -72.0]]}],
		"doors": [], "windows": [], "landmarks": [],
		"stairs": [{"room": "archive", "x0": HATCH.x - 0.4, "x1": HATCH.x + 0.4, "z0": HATCH.y - 0.4, "z1": HATCH.y + 0.4, "up": "down", "kind": "hatch"}]}
	b.set_meta("floorplan_f3", plan)


# ================================================================== A3: old points

func _old_points() -> void:
	_work()
	_gallery()
	_hall_and_study()
	_ida()
	_pier_patch()
	_tower_shutter()


## VP-WORK-1: the tray on the shelf (on the clean square, automaton_tray); after WORK-04 the right arm raised to the
## door with the anchor key in the palm (automaton_arm_up). The drum and the empty axles in the chest (WORK-04 screen,
## state:work04_bay). The drawing's numbers between the axles: drive_sum_1…5 (values layer).
func _work() -> void:
	var wsh: Node = b.get_node("Geometry").get_node_or_null("Room_workshop")
	if wsh == null:
		return
	var prev: Node3D = b._geo
	b._geo = wsh
	var c := Vector3(17.9, FLW, -74.0)
	var face := Basis(Vector3.UP, deg_to_rad(-160.0))
	var fwd: Vector3 = face * Vector3(0, 0, -1)
	var rt: Vector3 = face * Vector3(1, 0, 0)
	var el := c + Vector3(0, 1.08, 0) + rt * 0.3 + fwd * 0.12
	var mids := [(c + Vector3(0, 1.38, 0) + rt * 0.24 + el) * 0.5, (el + el + fwd * 0.32 + Vector3(0, 0.03, 0)) * 0.5]
	for n in _all_nodes(wsh, []):
		if n is MeshInstance3D and n.mesh is CapsuleMesh:
			for mp in mids:
				if _approx(n.position, mp):
					_add_list_meta(n, "hide_for", ["state:automaton_arm_up"])
	var shelf := Vector3(17.04 + 0.2, FLW + 1.1, -72.9)
	if _want_patch("automaton_tray"):
		b.patch_begin("automaton_tray", ["VP-WORK-1"], ["cu_work_automaton"])
		_tray(shelf + Vector3(0.02, 0.016, 0.02))
		b.patch_end()
	if _want_patch("automaton_arm_up"):
		b.patch_begin("automaton_arm_up", ["VP-WORK-1"], ["cu_work_automaton"])
		var livery := _mat(Color("#2C3A52"))
		var sh := c + Vector3(0, 1.38, 0) + rt * 0.24
		var el2 := sh + rt * 0.08 + fwd * 0.18 + Vector3(0, 0.22, 0)
		var hand := el2 + fwd * 0.2 + Vector3(0, 0.22, 0)
		b.capsule(sh, el2, 0.05, livery)
		b.capsule(el2, hand, 0.045, livery)
		b.ellipsoid(hand + Vector3(0, 0.03, 0), Vector3(0.04, 0.02, 0.05), Color("#C8B89A"))
		_anchor_key(hand + Vector3(0, 0.06, 0), face)
		b.patch_end()
	# WORK-04 screen: the drum with its gear and the empty axles up to the arm lever, inside the open chest
	var bay := _show_node(["state:work04_bay"], wsh as Node3D)
	b._geo = bay
	var bc := c + Vector3(0, 1.15, 0) + fwd * 0.12
	b.obox(bc, Vector3(0.2, 0.24, 0.02), face, _mat(Color("#1A1A1E")))
	var axb := face * Basis(Vector3.RIGHT, deg_to_rad(90.0))
	var drum: MeshInstance3D = b.cyl(bc + Vector3(-0.06, -0.08, 0) + fwd * 0.03, 0.035, 0.04, BO.BRASS.darkened(0.2), false, 16)
	drum.transform.basis = axb
	drum.material_override = _brass(0.08)
	for k in 5:
		var ap := bc + rt * (-0.03 + 0.025 * k) + Vector3(0, -0.05 + 0.04 * k, 0) + fwd * 0.03
		var ax: MeshInstance3D = b.cyl(ap, 0.005, 0.05, BO.IRON.lightened(0.4), false, 8)
		ax.transform.basis = axb
		b.anchor("work_axle_%d" % (k + 1), ap, [], 0.02)
	b._geo = wsh as Node3D
	# the drawing's numbers between the axles (values; easy — the teeth of each axle): on the sheet, left to right
	var dc := Vector3(17.04 + 0.05 + 0.006, FLW + 1.5, -71.8)
	for k in 5:
		b.anchor("drive_sum_%d" % (k + 1), dc + Vector3(0.004, -0.2 + (k % 2) * 0.12, -0.36 + k * 0.18), ["VP-WORK-1"], 0.06)
	b._geo = prev


## The gear tray (as Ida's, zone 6: 0.4 × 0.4, brass gears in sockets, Tarn's tag).
func _tray(p: Vector3) -> void:
	b.box(p + Vector3(0, 0.02, 0), Vector3(0.34, 0.04, 0.4), Color("#8A6A44"), 0.0, false)
	for i in 2:
		for j in 3:
			b.cyl(p + Vector3(-0.08 + i * 0.16, 0.045, -0.12 + j * 0.12), 0.04 - 0.008 * ((i + j) % 3), 0.012, BO.BRASS, false, 14).material_override = _brass(0.1)
	b.box(p + Vector3(-0.2, 0.03, 0.12), Vector3(0.04, 0.003, 0.07), PAPER.darkened(0.05), 0.0, false)


## The anchor key: a long iron key, its ring carrying a small brass anchor.
func _anchor_key(p: Vector3, face: Basis) -> void:
	var dir: Vector3 = face * Vector3(1, 0, 0)
	b.capsule(p - dir * 0.05, p + dir * 0.06, 0.007, _mat(BO.IRON.lightened(0.3)))
	b.torus_at(p - dir * 0.075, 0.012, 0.022, _mat(BO.IRON.lightened(0.3)))
	b.obox(p + dir * 0.07 + Vector3(0, -0.012, 0), Vector3(0.012, 0.02, 0.006), face, _mat(BO.IRON.lightened(0.3)))
	b.capsule(p - dir * 0.1 + Vector3(0, -0.01, 0), p - dir * 0.1 + Vector3(0, -0.05, 0), 0.004, _brass())
	b.capsule(p - dir * 0.12 + Vector3(0, -0.045, 0), p - dir * 0.08 + Vector3(0, -0.045, 0), 0.004, _brass())


## VP-GAL-1: the hatch open after П30 (hatch_open: the leaf hanging down, the folding ladder to the floor, dark
## rafters in the hole); Ida's door ajar all zone (idadoor_ajar, the same leaf as zone 6).
func _gallery() -> void:
	var gal: Node3D = b._room("gal")
	for n in _by_obj(gal, "hatch", []):
		_add_list_meta(n, "hide_for", ["state:hatch_open"])
	if _want_patch("hatch_open"):
		b.patch_begin("hatch_open", ["VP-GAL-1"], ["cu_gal_hatch"])
		b.box(Vector3(HATCH.x, C2 - 0.075, HATCH.y), Vector3(0.78, 0.01, 0.78), Color("#0C0B0A"), 0.0, false)
		for k in 3:
			b.box(Vector3(HATCH.x - 0.25 + k * 0.25, C2 - 0.082, HATCH.y), Vector3(0.05, 0.004, 0.78), Color("#2A2018"), 0.0, false)
		b.obox(Vector3(HATCH.x, C2 - 0.5, HATCH.y - 0.4), Vector3(0.8, 0.8, 0.03), Basis(Vector3.RIGHT, deg_to_rad(8.0)), _mat(BO.WALNUT.darkened(0.1)))
		var top := Vector3(HATCH.x, C2 - 0.06, HATCH.y + 0.3)
		var foot := Vector3(HATCH.x, F2, HATCH.y + 1.9)
		for sx in [-0.24, 0.24]:
			b.capsule(top + Vector3(sx, 0, 0), foot + Vector3(sx, 0, 0), 0.025, _mat(Color("#7A5E40")))
		for k in 11:
			var p := top.lerp(foot, (k + 0.5) / 11.0)
			b.box(p, Vector3(0.48, 0.03, 0.08), Color("#7A5E40"), 0.0, false)
		b.patch_end()
	var ida: Node = b.get_node("Geometry").get_node_or_null("Room_ida")
	if _want_patch("idadoor_ajar"):
		for n in _by_obj(gal, "door_ida", []):
			_add_list_meta(n, "hide_for", ["state:idadoor_ajar"])
		if ida:            # the inside leaf (zone 6, 88°) gives way to the ajar one
			for n in (ida as Node3D).get_children():
				if n is Node3D and not (n is MeshInstance3D) and _approx((n as Node3D).position, Vector3(4.5 + TI * 0.5, F2, -83.5)):
					_add_list_meta(n, "hide_for", ["state:idadoor_ajar"])
		b.patch_begin("idadoor_ajar", ["VP-GAL-1"], [], ["ida"])
		var hinge := Vector3(4.5 + TI * 0.5, F2, -83.5)
		var ang := deg_to_rad(22.0)
		var dir := (Vector3(0, 0, 1) * cos(ang) + Vector3(1, 0, 0) * sin(ang)).normalized()
		var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
		b.obox(hinge + dir * 0.48 + Vector3(0, 1.09, 0), Vector3(0.96, 2.18, 0.05), bas, _mat(BO.WALNUT))
		b.obox(hinge + dir * 0.86 + Vector3(0, 1.04, 0), Vector3(0.04, 0.04, 0.1), bas, _brass())
		b.patch_end()


## VP-HALL-1: four o'clock all zone (clock_16, values EV-ZONE7-ENTER.clock); the plate of the movement behind the
## open trunk door (hall_mech_plate: patent and serial numbers — values). VP-STUDY-1: the plate on «Полночь»'s
## base (midnight_plate). Both the same look (5.4): a small brass plate, two engraved lines.
func _hall_and_study() -> void:
	var hall: Node3D = b._room("hall")
	var ck := Vector3(0, F, -81.25)
	if _want_patch("clock_16"):
		var before: Node = hall.find_child("before_clock_18_clock_19", false, false)
		if before:
			_add_list_meta(before, "hide_for", ["state:clock_16"])
		b.patch_begin("clock_16", ["VP-HALL-1"], ["cu_hall_clock"])
		for hand in [[120.0, 0.11, 0.022], [0.0, 0.17, 0.014]]:
			var ha := deg_to_rad(float(hand[0]))
			var hl := float(hand[1])
			b.obox(ck + Vector3(sin(ha) * hl * 0.5, 1.98 + cos(ha) * hl * 0.5, 0.242), Vector3(float(hand[2]), hl, 0.005),
				Basis(Vector3.FORWARD, -ha), _mat(BO.INK))
		b.patch_end()
	b._obj = "hall_mech_plate"
	var hp := ck + Vector3(0.12, 1.52, 0.183)
	b.box(hp, Vector3(0.14, 0.07, 0.004), BO.BRASS, 0.0, false).material_override = _brass(0.15)
	for k in 2:
		b.box(hp + Vector3(0, 0.012 - k * 0.024, 0.003), Vector3(0.1, 0.006, 0.002), BO.INK, 0.0, false)
	b._obj = ""
	b.anchor("hall_mech_plate", hp + Vector3(0, 0, 0.004), ["VP-HALL-1"], 0.06)
	b._room("study")
	var ow := Vector3(15.2, F, -51.5) + Vector3(-0.06, 0.79, -0.05) + Vector3(0.12, 0.02, 0.0)
	b._obj = "midnight_plate"
	var mp := ow + Vector3(-0.121, 0.02, 0.0)
	b.obox(mp, Vector3(0.004, 0.026, 0.07), Basis(), _brass(0.15))
	for k in 2:
		b.obox(mp + Vector3(-0.003, 0.005 - k * 0.01, 0), Vector3(0.002, 0.003, 0.05), Basis(), _mat(BO.INK))
	b._obj = ""
	b.anchor("midnight_plate", mp + Vector3(-0.004, 0, 0), ["VP-STUDY-1"], 0.04)


## VP-IDA-1: after EV-FRAG-IDA the fragment (two tracings on the brass clip) on the desk under the lamp.
func _ida() -> void:
	if not _want_patch("frag_on_ida_desk"):
		return
	b._room("ida")
	var dk := Vector3(13.8, F2, -82.6)
	var top := dk.y + 0.78
	b.patch_begin("frag_on_ida_desk", ["VP-IDA-1"], ["cu_ida_desk"])
	var tr := StandardMaterial3D.new()
	tr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tr.albedo_color = Color(0.95, 0.93, 0.86, 0.8)
	var p := Vector3(dk.x + 0.32, top + 0.022, dk.z - 0.05)
	b.obox(p, Vector3(0.2, 0.002, 0.14), Basis(Vector3.UP, deg_to_rad(10.0)), tr)
	b.obox(p + Vector3(0.008, 0.003, 0.006), Vector3(0.2, 0.002, 0.14), Basis(Vector3.UP, deg_to_rad(14.0)), tr)
	b.obox(p + Vector3(0, 0.008, -0.068), Vector3(0.05, 0.012, 0.02), Basis(Vector3.UP, deg_to_rad(10.0)), _brass(0.15))
	b.patch_end()


## A zone 1 viewpoint seen from the house scene for patches only (render_patches.gd reads PatchViewpoints).
func _patch_vp(id: String, pos: Vector3, heading: float) -> void:
	var pv: Node = b.get_node_or_null("PatchViewpoints")
	if pv == null:
		pv = Node3D.new()
		pv.name = "PatchViewpoints"
		b.add_child(pv)
	if pv.has_node(id):
		return
	var m := Marker3D.new()
	m.name = id
	m.position = pos
	m.set_meta("heading", heading)
	m.set_meta("interior", false)
	m.set_meta("rooms", ["shell"])
	pv.add_child(m)


## VP-PIER-1 (zone 1 street, rendered from the house scene's PatchViewpoints like gardengate_ajar): the boathouse door
## ajar outwards, the dark inside in the gap, the padlock open on the hasp with the anchor key in it.
func _pier_patch() -> void:
	if not _want_patch("shed_open"):
		return
	_patch_vp("VP-PIER-1", b._pier_pt(BO.PIER_VP_T) + Vector3(0, 0.06 + BO.EYE, 0), BO.PIER_HEADING)
	var prev: Node3D = b._geo
	b._geo = b.get_node("Geometry")
	for n in _box_nodes(_pl(BO.SHED_T1 + 0.03, BO.SHED_DOOR_S, 0.95), Vector3(1.0, 2.0, 0.06)):
		_add_list_meta(n, "hide_for", ["state:shed_open"])
	for n in _box_nodes(_pl(BO.SHED_T1 + 0.08, BO.SHED_DOOR_S + 0.32, 0.9), Vector3(0.1, 0.14, 0.05)):
		_add_list_meta(n, "hide_for", ["state:shed_open"])
	b.patch_begin("shed_open", ["VP-PIER-1"], [])
	_sbox(BO.SHED_T1 + 0.005, BO.SHED_DOOR_S, 0.95, Vector3(0.96, 1.96, 0.01), Color("#141210"))   # the dark inside
	_door_leaf(35.0)
	var out := (_pl(1.0, 0) - _pl(0, 0)).normalized()                    # +t (out of the door)
	var hasp := _pl(BO.SHED_T1 + 0.06, BO.SHED_DOOR_S + 0.55, 0.9)        # on the frame by the door
	b.obox(hasp + Vector3(0, -0.07, 0), Vector3(0.08, 0.1, 0.04), _pb(), _brass(0.2))      # the padlock, hanging
	b.torus_at(hasp + Vector3(0, 0.0, 0), 0.025, 0.035, _mat(BO.IRON.lightened(0.2)))
	_anchor_key(hasp + Vector3(0, -0.09, 0) + out * 0.04, _pb())
	b.patch_end()
	b._geo = prev


## The observatory shutter: two wooden leaves under the tower's cornice (closed in the world, the 1911 photo too);
## obs_shutter_ajar opens one leaf. Placed on the WEST face — the corridor window cannot see the tower's top (report).
func _tower_shutter() -> void:
	var prev: Node3D = b._geo
	b._room("shell")
	var x := 7.75 - 2.25 - 0.02
	var y0 := 21.6
	var y1 := 23.2
	var z := -53.75
	b._obj = "obs_shutter"
	b.patch_hide_begin(["obs_shutter_ajar"])
	for sz in [-0.33, 0.33]:
		b.box(Vector3(x, (y0 + y1) * 0.5, z + sz), Vector3(0.05, y1 - y0, 0.64), Color("#4A3A2A"), 0.0, false)
	b.patch_end()
	b.box(Vector3(x + 0.005, y1 + 0.08, z), Vector3(0.1, 0.12, 1.5), BO.STONE_DARK, 0.0, false)
	b._obj = ""
	if _want_patch("obs_shutter_ajar"):
		# PATH-1 only: from ALLEY-1/2 the A/B difference also took in a sky wedge at the tower's roof edge (unexplained,
		# see the report); and on every painted view the painted tower is not where the blockout's is — the artist
		# paints this layer (art_src/painted/patches), or the director moves ARCH-05 (spec 13.2 п. 5).
		for v in [["VP-PATH-1", -18.6, -42.1, 238.0]]:
			_patch_vp(str(v[0]), Vector3(float(v[1]), b.h(float(v[1]), float(v[2])) + BO.EYE, float(v[2])), float(v[3]))
		b.patch_begin("obs_shutter_ajar", ["VP-PATH-1"], [])
		b.box(Vector3(x + 0.01, (y0 + y1) * 0.5, z), Vector3(0.02, y1 - y0, 1.26), Color("#141210"), 0.0, false)
		b.box(Vector3(x, (y0 + y1) * 0.5, z + 0.33), Vector3(0.05, y1 - y0, 0.64), Color("#4A3A2A"), 0.0, false)
		var hinge := Vector3(x, (y0 + y1) * 0.5, z - 0.65)
		var dir := Vector3(-sin(deg_to_rad(40.0)), 0, cos(deg_to_rad(40.0)))
		b.obox(hinge + dir * 0.32, Vector3(0.64, y1 - y0, 0.05), Basis(Vector3.UP, atan2(-dir.z, dir.x)), _mat(Color("#4A3A2A")))
		b.patch_end()
	b._geo = prev


# ================================================================== people (sprites: render_people.gd)

func _figure(sprite: String, fig_id: String, pos: Vector3, heading: float, anchor: String, vps: Array) -> Node3D:
	var fig: Node3D = b.person(fig_id, pos, heading)
	fig.name = sprite
	fig.set_meta("sprite", sprite)
	fig.set_meta("figure", fig_id)
	fig.set_meta("anchor", anchor)
	fig.set_meta("vps", vps)
	fig.set_meta("tap", true)
	b.anchor(anchor, pos + Vector3(0, 0.85, 0), vps, 0.85)
	return fig


## A seated figure's chair, legs and arms on a table top at `table_y` (local frame: facing −z).
func _seated_base(fig: Node3D, legs: Color, chair: bool, table_y: float, sleeves: StandardMaterial3D) -> void:
	var wood := _mat(BO.WALNUT)
	if chair:
		b._part_box(fig, Vector3(0, 0.43, 0.05), Vector3(0.42, 0.04, 0.42), wood, 0.0)
		b._part_box(fig, Vector3(0, 0.8, 0.25), Vector3(0.42, 0.7, 0.04), wood, 0.0)
		for sx in [-0.18, 0.18]:
			for sz in [-0.13, 0.23]:
				b._part_box(fig, Vector3(sx, 0.21, sz), Vector3(0.035, 0.42, 0.035), wood, 0.0)
	for sx in [-0.08, 0.08]:
		b._part_capsule(fig, Vector3(sx, 0.5, 0.05), Vector3(sx, 0.5, -0.3), 0.075, _mat(legs))
		b._part_capsule(fig, Vector3(sx, 0.47, -0.32), Vector3(sx, 0.06, -0.34), 0.045, _mat(legs.darkened(0.2)))
		b._part_box(fig, Vector3(sx, 0.03, -0.4), Vector3(0.08, 0.05, 0.18), _mat(Color("#1E1A18")), 0.0)
	for sx in [-1.0, 1.0]:
		b._part_capsule(fig, Vector3(sx * 0.18, 0.98, 0.05), Vector3(sx * 0.2, table_y, -0.14), 0.05, sleeves)
		b._part_capsule(fig, Vector3(sx * 0.2, table_y, -0.14), Vector3(sx * 0.08, table_y + 0.02, -0.42), 0.042, sleeves)


func _people() -> void:
	# STUDY-1/2: Felix at Tarn's desk, on a chair at its north end (dk + (−0.2, 0, −1.45), facing south), papers in stacks
	# before him. Not in Tarn's chair behind it: from STUDY-1 the desk's zone (HS-STUDY-DESK, r 1.0) covered him
	# whole (touch rule: a figure ≤ 25 % covered), and STUDY-2 was 2.26 m from that chair (≥ 2.5 m). Here: STUDY-1 3.1 m,
	# STUDY-2 3.5 m, beside the desk zone.
	var fz := Vector3(15.0, F, -51.5 - 1.45)
	var fel: Node3D = _figure("felix_study", "fig_felix_seated", fz, 180.0, "NPC-STUDY-FELIX", ["VP-STUDY-1", "VP-STUDY-2"])
	var suit := _mat(Color("#4A4D52"))
	_seated_base(fel, Color("#3A3D42"), true, 0.8, suit)
	b._part_capsule(fel, Vector3(0, 0.62, 0.06), Vector3(0, 1.0, 0.04), 0.17, suit)
	b._part_box(fel, Vector3(0, 1.0, -0.11), Vector3(0.1, 0.16, 0.02), _mat(BO.IVORY), 0.0)
	b._part_sphere(fel, Vector3(0, 1.22, 0.0), Vector3(0.1, 0.125, 0.1), _mat(Color("#DDBFA6")))
	b._part_sphere(fel, Vector3(0, 1.29, 0.01), Vector3(0.105, 0.065, 0.11), _mat(Color("#1D1D1D")))
	# the papers on the desk's end: one tied stack and the sheet he reads (no more — wider, the figure ran under the desk zone)
	b._part_box(fel, Vector3(-0.12, 0.84, -0.6), Vector3(0.2, 0.08, 0.22), _mat(PAPER.darkened(0.04)), 0.0)
	b._part_box(fel, Vector3(0.1, 0.805, -0.55), Vector3(0.21, 0.006, 0.26), _mat(PAPER), 0.0)
	# IDA-1: Ida at her desk (13.0; −82.2), 3.4 m (spec 5.3), facing the desk (east), her own chair
	var ida: Node3D = _figure("ida_room", "fig_ida", Vector3(13.0, F2, -82.2), 90.0, "NPC-IDA-IDA", ["VP-IDA-1"])
	var cardigan := _mat(Color("#6A5A48"))
	_seated_base(ida, Color("#3A3E4A"), true, 0.79, cardigan)
	b._part_capsule(ida, Vector3(0, 0.62, 0.08), Vector3(0, 0.98, 0.06), 0.15, cardigan)
	b._part_box(ida, Vector3(0, 1.02, -0.07), Vector3(0.11, 0.05, 0.03), _mat(BO.IVORY), 0.0)
	b._part_sphere(ida, Vector3(0, 1.16, 0.02), Vector3(0.095, 0.115, 0.095), _mat(Color("#E2C4AC")))
	b._part_sphere(ida, Vector3(0, 1.21, 0.04), Vector3(0.105, 0.08, 0.105), _mat(Color("#2A2220")))
	b._part_sphere(ida, Vector3(0, 1.15, 0.06), Vector3(0.1, 0.07, 0.08), _mat(Color("#2A2220")))
	# GAL-1: Martha with the hand bell to supper — beside Ida's door, where she stood in zone 6
	var mar: Node3D = _figure("martha_gal_bell", "fig_martha", Vector3(4.0, F2, -80.6), 246.0, "NPC-GAL-MARTHA-BELL", ["VP-GAL-1"])
	b._part_capsule(mar, Vector3(0.24, 1.3, 0.0), Vector3(0.3, 1.45, -0.25), 0.05, _mat(BO.MOSS))
	b._part_capsule(mar, Vector3(0.3, 1.45, -0.27), Vector3(0.3, 1.62, -0.27), 0.012, _mat(BO.WALNUT))
	b._part_cone(mar, Vector3(0.3, 1.3, -0.27), 0.07, 0.025, 0.14, _brass(0.15))


# ================================================================== A4: close-ups and screens (house scene)

func _closeups() -> void:
	var ar := ["arch"]
	_cu("cu_arch_skylight", Vector3(SKY_X, C2 + 1.4, -77.5), Vector3(SKY_X, C2 + 2.12, -81.6), 46.0, ar, "VP-ARCH-1")   # the glass (y ≈ 11.27) above, the board below
	_cu("cu_arch_chest", Vector3(CHEST.x + 0.75, C2 + 1.35, CHEST.y + 0.55), Vector3(CHEST.x, C2 + 0.4, CHEST.y), 46.0, ar, "VP-ARCH-1")
	_cu("cu_arch_stove", Vector3(STOVE.x + 1.25, C2 + 1.2, STOVE.y + 0.55), Vector3(STOVE.x + 0.3, C2 + 0.45, STOVE.y + 0.1), 50.0, ar, "VP-ARCH-1")
	_cu("cu_arch_photos", Vector3(PHOTOS.x - 0.45, C2 + 1.0, PHOTOS.y - 0.5), Vector3(PHOTOS.x - 0.05, C2 + 0.18, PHOTOS.y), 34.0, ar, "VP-ARCH-1")
	# WORK-04: the open chest of the automaton, close (the drum and the axles; values: the gears are the screen's)
	var c := Vector3(17.9, FLW, -74.0)
	var fwd: Vector3 = Basis(Vector3.UP, deg_to_rad(-160.0)) * Vector3(0, 0, -1)
	_cu("cu_work_drive_bay", c + Vector3(0, 1.2, 0) + fwd * 0.75, c + Vector3(0, 1.15, 0), 32.0, ["workshop"], "state:work04_bay")
	# the two plates (Ф-IV-2)
	var ck := Vector3(0, F, -81.25)
	_cu("cu_hall_mech_plate", ck + Vector3(0.0, 1.55, 0.75), ck + Vector3(0, 1.5, 0.14), 30.0, ["hall"], "VP-HALL-1")
	var ow := Vector3(15.2, F, -51.5) + Vector3(-0.06, 0.79, -0.05) + Vector3(0.12, 0.02, 0.0)
	_cu("cu_study_plate", ow + Vector3(-0.42, 0.12, 0.05), ow + Vector3(-0.12, 0.02, 0), 30.0, ["study"], "VP-STUDY-1")
	# ARCH-05: the view of the tower from the corridor window (the window is beside the tower: see the report)
	_cu("cu_corr_window", Vector3(9.55, F + 1.75, -59.17), Vector3(7.75, 14.0, -55.0), 70.0, ["corr"], "VP-CORR-1")


# ================================================================== bag icons (items.yaml inspect assets, zone 7)

## The anchor key (IT-ANCHOR-KEY) and the hook pole (IT-HOOK-POLE: ~3 m, an iron hook; the icon shows its hook end).
func _icon_models7() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	for asset in ["item_anchor_key", "item_hook_pole"]:
		var n := Node3D.new()
		n.name = asset
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		b._geo = n
		i += 1
		var o := Vector3.ZERO
		match asset:
			"item_anchor_key":
				var ir := _mat(BO.IRON.lightened(0.3))
				b.capsule(o + Vector3(-0.05, 0, 0), o + Vector3(0.07, 0, 0), 0.007, ir)
				b.torus_at(o + Vector3(-0.075, 0, 0), 0.013, 0.024, ir).transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
				b.box(o + Vector3(0.068, 0, 0.012), Vector3(0.016, 0.006, 0.022), BO.IRON.lightened(0.3), 0.0, false)
				var br := _brass(0.12)
				b.capsule(o + Vector3(-0.11, 0, 0), o + Vector3(-0.15, 0, 0), 0.004, br)            # the anchor's shank
				b.capsule(o + Vector3(-0.15, 0, -0.02), o + Vector3(-0.15, 0, 0.02), 0.004, br)     # its stock
				b.capsule(o + Vector3(-0.11, 0, -0.022), o + Vector3(-0.105, 0, 0.022), 0.004, br)  # the arms
				b.torus_at(o + Vector3(-0.098, 0, 0), 0.004, 0.009, br).transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
			"item_hook_pole":
				b.capsule(o + Vector3(-0.2, 0, 0), o + Vector3(0.12, 0, 0), 0.012, _mat(Color("#8A6A44")))
				var ir2 := _mat(BO.IRON.lightened(0.15))
				b.capsule(o + Vector3(0.11, 0, 0), o + Vector3(0.17, 0, 0), 0.009, ir2)
				b.capsule(o + Vector3(0.17, 0, 0), o + Vector3(0.2, 0, 0.03), 0.007, ir2)
				b.capsule(o + Vector3(0.2, 0, 0.03), o + Vector3(0.18, 0, 0.055), 0.007, ir2)
				b.capsule(o + Vector3(0.12, 0, 0), o + Vector3(0.1, 0, -0.03), 0.006, ir2)        # the hook's back spur
	b._geo = prev
