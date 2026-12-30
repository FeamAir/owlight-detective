@tool
extends RefCounted
## Zone 10 blockout (docs/levels/slice-10-spec.md v0.3, 4.1–4.4, 5.1–5.5, 7.3, 14.3 A1–A6, 14.4; decisions 78, 79):
## the morning of day 3, under the house.
##   A1 the cellar (VP-CEL-1) under the kitchen, x −12…−5.5, z −63…−53, floor F0 = F − 3.0, the brick vault up to
##      F − 0.3: the flight down east along the north wall (z −63…−62, x −10.9 → −6.5), its head in a dark slot of the
##      vault (the landing behind the kitchen's cellar door is in the wall); the three bottle racks R1, R2, R3 on the
##      west wall, all alike — R2 (z −59.5…−56.5) is the shelf-door of the doll's house cellar (blockout_zone9.gd
##      _doll_cellar), behind it the hollow x −12.4…−12.0 and the ladder down west under the pantry; the heavy door of
##      the boiler room (П31, (−5.5; −58.0)) with its bare stem and the three gauges north of it; barrels on the south
##      wall; two bulbs. Signs of the night walks: the candle stub, wax, the crumbs, the worn path, the smear;
##   A2 the boiler room (VP-BOIL-1) east of it under the yard, x −5.5…+3.5, z −62…−54: the boiler with its firebox
##      (east), the gear panel (BOIL-01) and the steam distributor (BOIL-02) on the north wall, Tarn's scheme of the
##      boiler room with the tube of tracings (BOIL-03) on the south wall, shafts and pipes to the east («to the tower»);
##   A3 the map sheet «Подвал» (page basement, floorplan_basement: tools/pano_bake.py, map_view.gd);
##   A4 the touch anchors of 5.1–5.2 (HS-CEL-*, HS-BOIL-*); the numbers, wheels, hooks and smears that depend on the
##      level are the screens' (value anchors cel_*, boil_*, study_hook_*), not geometry;
##   A5 the layers of 5.3 (patch_begin; built when world/patches.yaml has them or OWLIGHT_Z10_ALL is set): clock_09
##      (HALL-1), kit_laundry, cellar_door_open (KIT-1; pantry_open is zone 4's), bookcase_seam, bookcase_open
##      (STUDY-1/2), boilerdoor_open, rack_open (CEL-1), pipes_set, panel_running, cover_open (BOIL-1);
##   A6 the thresholds cu_pass_threshold_w (behind R2) / _e (behind the study bookcase) by Clara's lantern; the
##   close-ups of 14.4 and the bag icons item_cellar_key, item_flour, item_feather6. No new figures.
##
## Not a scene script: blockout_house.gd build() calls build_house() (one line), after zone 9.

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const CH := 3.2
const C := F + CH
const TI := 0.18
const F0 := F - 3.0                     # the cellar floor
const VAULT := F - 0.3                  # the vault's crown (under the kitchen floor)
const SPRING := F0 + 2.1                # the vault springs from the side walls

# --- the cellar (spec 4.1, 5.1)
const CEL_VP := Vector2(-8.0, -58.0)
const CX0 := -12.0
const CX1 := -5.5 - 0.15                # the inner face of the wall to the boiler room
const CZ0 := -63.0
const CZ1 := -53.0
const STAIR_X0 := -10.9                 # the head (under the kitchen's cellar door)
const STAIR_X1 := -6.5                  # the foot
const STAIR_Z := Vector2(-63.0, -62.0)
const RACKS := [[-62.9, -59.9], [-59.5, -56.5], [-56.1, -53.1]]   # R1, R2 (the door, П33), R3
const RACK_D := 0.5
const RACK_H := 2.2
const HANDLE_Y := 1.1
const P31 := Vector2(-5.5, -58.0)
const P31_W := 1.0
const P31_H := 2.0
const GAUGES := Vector3(-5.85, 1.4, -59.6)
# --- the boiler room (spec 4.1, 5.2)
const BOIL_VP := Vector2(-1.0, -58.0)
const BF0 := F0 - 0.9                    # the boiler room floor (spec v0.5 4.1): 0.9 below the cellar, 5 steps down
const BCEIL := -0.25                     # its flat ceiling, 0.25 under the courtyard's ground: 2.8 m high
const LAND := Vector4(-5.35, -4.35, -58.5, -57.5)   # the landing behind П31 on F0 (x0, x1, z0, z1)
const STEP_X1 := -3.15                   # 5 steps east down to BF0 (rise 0.18, tread 0.24)
const BX0 := -5.5 + 0.15
const BX1 := 3.5
const BZ0 := -62.0
const BZ1 := -54.0
const BOILER := Vector2(2.8, -58.0)
const PANEL := Vector3(1.0, 1.4, -61.9)
const PIPES := Vector3(-3.5, 1.8, -61.9)
const SCHEME := Vector3(-1.0, 1.5, -54.1)
# --- the study bookcase (blockout_house.gd _study: on the tower face x 10, z −55.25…−52.25)
const BC := Vector3(10.21, F, -53.75)
const BC_W := 3.0
const BC_H := 2.35

const BRICK := Color("#7A4A3A")
const WHITEWASH := Color("#B8B0A0")
const DAMP := Color("#8A8478")
const CEL_FLOOR := Color("#5A544A")
const RACK_WOOD := Color("#5A4632")
const BOTTLE := Color("#2E3A2A")
const BARREL := Color("#6A4A30")
const SOOT := Color("#3A3632")
const CAST := Color("#2C2C2E")
const COPPER := Color("#9A5A34")
const BULB := Color("#FFD9A0")
const FIRE := Color("#FF8A3A")
const GREASE := Color("#141414")
const WAX := Color("#E8DEC4")
const LANTERN_WARM := Color("#FFB868")
const PAPER := Color("#EDE5CF")
const OAK := Color("#4A3424")

var b      # the builder: blockout_house.gd
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z10_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry point

func build_house() -> void:
	_cellar()
	_boiler_room()
	_viewpoints()
	_old_points()
	_closeups()
	_plan10()
	b.set_meta("z10_module", self)                     # keeps this RefCounted alive until the signal
	b.ready.connect(_icon_models10, CONNECT_ONE_SHOT)


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _brass(e: float = 0.12) -> StandardMaterial3D:
	return b._mat2(BO.BRASS, 0.3, 0.8, e)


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


## The meshes (and bodies) directly or deeper under `root` whose origin lies in the box lo…hi.
func _in_box(root: Node, lo: Vector3, hi: Vector3) -> Array:
	var out: Array = []
	for c in _all_nodes(root, []):
		if not (c is MeshInstance3D or c is StaticBody3D):
			continue
		var p: Vector3 = (c as Node3D).global_transform.origin if (c as Node3D).is_inside_tree() else (c as Node3D).position
		if p.x >= lo.x and p.x <= hi.x and p.y >= lo.y and p.y <= hi.y and p.z >= lo.z and p.z <= hi.z:
			out.append(c)
	return out


func _show_node(keys: Array, parent: Node3D = null) -> Node3D:
	var n := Node3D.new()
	n.set_meta("show_for", keys)
	(parent if parent else b._geo).add_child(n)
	return n


func _hide_node(keys: Array, parent: Node3D = null) -> Node3D:
	var n := Node3D.new()
	n.set_meta("hide_for", keys)
	(parent if parent else b._geo).add_child(n)
	return n


func _with(n: Node3D) -> Node3D:
	var prev: Node3D = b._geo
	b._geo = n
	return prev


func _obj(id: String) -> void:
	b._obj = id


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


## A door leaf turned `ang` degrees from its closed direction `along` (from the hinge) towards `into`.
func _leaf(hinge: Vector3, along: Vector3, into: Vector3, ang: float, w: float, h: float, col: Color, t: float = 0.05) -> Node3D:
	var root := Node3D.new()
	root.position = hinge
	b._geo.add_child(root)
	var a := deg_to_rad(ang)
	var dir := (along * cos(a) + into * sin(a)).normalized()
	var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var c := dir * w * 0.5 + Vector3(0, h * 0.5, 0)
	b.obox(c, Vector3(w, h, t), bas, _mat(col), root)
	root.set_meta("dir", dir)
	root.set_meta("normal", dir.cross(Vector3.UP))
	return root


## A bare bulb on a short flex: the glass glows, a warm omni without shadows from the bulb itself.
func _bulb(p: Vector3, energy: float, rng: float, shadow: bool = true) -> void:
	b.capsule(p + Vector3(0, 0.05, 0), Vector3(p.x, VAULT, p.z), 0.006, _mat(BO.IRON))
	var g: MeshInstance3D = b.ellipsoid(p, Vector3(0.045, 0.06, 0.045), BULB)
	g.material_override = b._mat2(BULB, 0.1, 0.5, 2.6)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l: OmniLight3D = b._omni(p + Vector3(0, -0.12, 0), BULB, energy, rng, shadow)
	l.omni_attenuation = 1.3


## A plain wine bottle lying on a shelf, its neck out (the «handle» of the racks looks the same on all three).
func _bottle(p: Vector3) -> void:
	var m : StandardMaterial3D = b._mat2(BOTTLE, 0.25, 0.7)
	var body: MeshInstance3D = b.capsule(p + Vector3(-0.14, 0, 0), p + Vector3(0.06, 0, 0), 0.04, m)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	b.capsule(p + Vector3(0.06, 0, 0), p + Vector3(0.15, 0, 0), 0.014, m)


# ================================================================== A1: the cellar

func _cellar() -> void:
	b._room("cel")
	_cellar_shell()
	_stairs()
	for k in 3:
		_rack(k)
	_r2_hollow()
	_p31_cellar()
	_gauges()
	_barrels()
	_night_signs()
	_bulb(Vector3(-9.6, VAULT - 0.35, -60.0), 0.95, 7.0)
	_bulb(Vector3(-8.2, VAULT - 0.35, -55.6), 0.8, 6.5)
	b._omni(Vector3(-8.5, F0 + 1.2, -58.0), Color("#D8C8A8"), 0.25, 9.0, false)          # bounce off the whitewash


## Floor, walls (brick under patchy whitewash), the barrel vault spanning x (four facets), the end walls.
func _cellar_shell() -> void:
	_obj("cel_floor")
	b.box(Vector3((CX0 + CX1) * 0.5, F0 - 0.1, (CZ0 + CZ1) * 0.5), Vector3(CX1 - CX0 + 0.8, 0.2, CZ1 - CZ0 + 0.8), CEL_FLOOR)
	for i in 8:                                                                    # flags, a second tone
		for j in 12:
			if (i + j) % 3 == 0:
				b.box(Vector3(CX0 + (i + 0.5) * (CX1 - CX0) / 8.0, F0 + 0.003, CZ0 + (j + 0.5) * 10.0 / 12.0),
					Vector3((CX1 - CX0) / 8.0 - 0.03, 0.006, 10.0 / 12.0 - 0.03), CEL_FLOOR.darkened(0.05), 0.0, false)
	_obj("cel_walls")
	var h := SPRING - F0
	var r2z0: float = RACKS[1][0]                                                  # W, in two parts: R2's hollow opens
	var r2z1: float = RACKS[1][1]                                                  #   between them (the wall stops at SPRING)
	b.box(Vector3(CX0 - 0.2, F0 + h * 0.5, (CZ0 - 0.4 + r2z0) * 0.5), Vector3(0.4, h, r2z0 - CZ0 + 0.4), WHITEWASH)
	b.box(Vector3(CX0 - 0.2, F0 + h * 0.5, (CZ1 + 0.4 + r2z1) * 0.5), Vector3(0.4, h, CZ1 + 0.4 - r2z1), WHITEWASH)
	var hz := P31_W * 0.5
	b.box(Vector3(-5.5, (F0 + VAULT) * 0.5, (CZ0 + P31.y - hz) * 0.5), Vector3(0.3, VAULT - F0, P31.y - hz - CZ0), WHITEWASH)    # E, the door's
	b.box(Vector3(-5.5, (F0 + VAULT) * 0.5, (CZ1 + P31.y + hz) * 0.5), Vector3(0.3, VAULT - F0, CZ1 - P31.y - hz), WHITEWASH)    #   jambs
	b.box(Vector3(-5.5, (F0 + P31_H + VAULT) * 0.5, P31.y), Vector3(0.3, VAULT - F0 - P31_H, P31_W), WHITEWASH)
	b.box(Vector3((CX0 + CX1) * 0.5, (F0 + VAULT) * 0.5, CZ0 - 0.2), Vector3(CX1 - CX0 + 0.8, VAULT - F0, 0.4), WHITEWASH)   # N
	b.box(Vector3((CX0 + CX1) * 0.5, (F0 + VAULT) * 0.5, CZ1 + 0.2), Vector3(CX1 - CX0 + 0.8, VAULT - F0, 0.4), WHITEWASH)   # S
	# patches of damp and bare brick (no marks, no numbers — 5.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1031
	for k in 22:
		var on_w := k % 2 == 0
		var zz := rng.randf_range(CZ0 + 0.4, CZ1 - 0.4)
		var yy := rng.randf_range(F0 + 0.2, SPRING - 0.3)
		var col: Color = WHITEWASH.darkened(0.12) if k % 3 != 0 else WHITEWASH.lerp(BRICK, 0.35)
		if on_w:
			if zz > -60.0 and zz < -56.0:
				continue                                                       # not on R2's wall behind the rack
			b.box(Vector3(CX0 + 0.004, yy, zz), Vector3(0.008, rng.randf_range(0.2, 0.6), rng.randf_range(0.3, 0.9)), col, 0.0, false)
		else:
			b.box(Vector3(rng.randf_range(CX0 + 0.5, CX1 - 0.5), yy, CZ1 - 0.004), Vector3(rng.randf_range(0.3, 0.9), rng.randf_range(0.2, 0.6), 0.008), col, 0.0, false)
	# the vault: four facets from the side walls up to the crown (span along x, the axis along z)
	_obj("cel_vault")
	var mid := (CX0 + CX1) * 0.5
	var half := (CX1 - CX0) * 0.5
	var steps := [[0.0, 0.0], [0.5, 0.45], [0.82, 0.75], [1.0, 1.0]]            # (rise fraction, x fraction to the crown)
	for side in [-1.0, 1.0]:
		for s in 3:
			var a0: Array = steps[s]
			var a1: Array = steps[s + 1]
			var x0: float = mid + side * half * (1.0 - float(a0[1]))
			var x1: float = mid + side * half * (1.0 - float(a1[1]))
			var y0: float = SPRING + (VAULT - SPRING) * float(a0[0])
			var y1: float = SPRING + (VAULT - SPRING) * float(a1[0])
			var p0 := Vector2(x0, y0)
			var p1 := Vector2(x1, y1)
			var c := (p0 + p1) * 0.5
			var ln := p0.distance_to(p1)
			var ang := atan2(p1.y - p0.y, p1.x - p0.x)
			var col := WHITEWASH.darkened(0.08 + 0.04 * s)
			b.obox(Vector3(c.x, c.y + 0.06, (CZ0 + CZ1) * 0.5), Vector3(ln + 0.02, 0.12, CZ1 - CZ0 + 0.8),
				Basis(Vector3.BACK, ang), _mat(col))
	# the vault's lunette over the flight: a dark slot where the stair goes up through it
	# (spec v0.5 4.1): the opening x −10.9…−7.8, z −63…−62 cut down through the facets (its dark soffit), framed in
	# oak 0.08 m; the warm daylight from the kitchen's open door falls in at the flight's head (always on: the cellar is
	# reached only after П24)
	_obj("cel_stairwell")
	var sx0 := STAIR_X0
	var sx1 := -7.8
	var sy := SPRING + 0.19
	b.box(Vector3((sx0 + sx1) * 0.5, (sy + VAULT + 0.1) * 0.5, -62.5), Vector3(sx1 - sx0, VAULT + 0.1 - sy, 1.0), Color("#0E0C0A"), 0.0, false)
	b.box(Vector3((sx0 + sx1) * 0.5, sy - 0.04, -62.0 + 0.04), Vector3(sx1 - sx0 + 0.16, 0.08, 0.08), OAK, 0.0, false)
	for xx in [sx0 - 0.04, sx1 + 0.04]:
		b.box(Vector3(xx, sy - 0.04, -62.5), Vector3(0.08, 0.08, 1.0), OAK, 0.0, false)
	b._omni(Vector3(-10.6, F - 0.2, -62.6), Color("#E8DCC0"), 0.15, 3.0, false)
	_obj("")


## The flight down east along the north wall: 15 steps of brick and oak treads from the slot in the vault to the
## floor by (−6.5; −62.5); a wooden handrail on the room side with the black smear at hand height (CEL-02 smear).
func _stairs() -> void:
	_obj("cel_stairs")
	var n := 15
	var run := (STAIR_X1 - STAIR_X0) / n
	var rise := (F - F0) / n
	for k in n:
		var top := F - (k + 1) * rise
		var x := STAIR_X0 + (k + 0.5) * run
		b.box(Vector3(x, (F0 + top) * 0.5, -62.5), Vector3(run + 0.005, top - F0, 1.0), BRICK.darkened(0.15))
		b.box(Vector3(x - 0.01, top + 0.015, -62.5), Vector3(run + 0.03, 0.03, 1.02), OAK.lightened(0.05), 0.0, false)
	# the handrail on posts along the open (south) side
	var rz := -62.0 + 0.04
	for k in 4:
		var x := STAIR_X1 - 0.15 - k * 1.25
		var t := (STAIR_X1 - x) / (STAIR_X1 - STAIR_X0)
		var foot := F0 + t * (F - F0)
		b.box(Vector3(x, foot + 0.45, rz), Vector3(0.05, 0.9, 0.05), OAK, 0.0, false)
	var r0 := Vector3(STAIR_X1 - 0.1, F0 + 0.95, rz)
	var r1 := Vector3(STAIR_X0 + 1.4, F0 + 0.95 + (STAIR_X1 - STAIR_X0 - 1.5) / (STAIR_X1 - STAIR_X0) * (F - F0), rz)
	_obj("cel_handrail")
	b.capsule(r0, r1, 0.025, _mat(OAK.lightened(0.08)))
	_obj("")
	b.anchor("exit_stair_foot", Vector3(STAIR_X1, F0 + 0.3, -61.8), [], 0.3)


## Rack k (R1, R2, R3) on the west wall: posts, four shelves, every shelf a row of the same bottles lying necks out;
## the row at 1.1 m is the one of the handles (on R2 they turn — the screen; R1 and R3 look the same). R2 is a
## shelf-door: built under its own node (hidden in rack_open), a step off the wall like the doll's (no gap, no hinge
## seen — 5.5).
func _rack(k: int) -> void:
	var z0: float = RACKS[k][0]
	var z1: float = RACKS[k][1]
	var root: Node3D = b._geo
	if k == 1:
		root = _hide_node(["state:rack_open"])
	var pv := _with(root)
	_rack_body(z0, z1, k)
	b._geo = pv
	if k == 1:
		for i in 5:                                                             # the handles' places (screen: 3/4/5)
			b.anchor("cel_handle_%d" % (i + 1), Vector3(CX0 + RACK_D - 0.02, F0 + HANDLE_Y, z1 - 0.3 - i * (z1 - z0 - 0.6) / 4.0), ["VP-CEL-1"], 0.06)


func _rack_body(z0: float, z1: float, k: int) -> void:
	_obj("cel_rack_%d" % (k + 1))
	var x := CX0 + RACK_D * 0.5
	for zz in [z0 + 0.04, (z0 + z1) * 0.5, z1 - 0.04]:
		b.box(Vector3(x, F0 + RACK_H * 0.5, zz), Vector3(RACK_D, RACK_H, 0.06), RACK_WOOD, 0.0, false)
	b.box(Vector3(CX0 + 0.03, F0 + RACK_H * 0.5, (z0 + z1) * 0.5), Vector3(0.04, RACK_H, z1 - z0), RACK_WOOD.darkened(0.3), 0.0, false)   # back boards
	for s in 5:
		var y := F0 + 0.15 + s * 0.48
		b.box(Vector3(x, y, (z0 + z1) * 0.5), Vector3(RACK_D, 0.03, z1 - z0), RACK_WOOD.lightened(0.05), 0.0, false)
		if s == 4:
			continue
		var by := y + 0.055
		if absf(by - (F0 + HANDLE_Y)) < 0.25:
			by = F0 + HANDLE_Y                                                 # the handle row exactly at 1.1
		var nb := int((z1 - z0 - 0.2) / 0.12)
		for i in nb:
			_bottle(Vector3(x + 0.06, by, z0 + 0.16 + i * 0.12))
	_obj("")


## Behind R2: the hollow in the wall (x −12.4…−12.0) and the ladder down west under the pantry into the dark (zone 11).
## Seen only when the rack is turned (rack_open) and on the threshold close-up.
func _r2_hollow() -> void:
	_obj("cel_hollow")
	var z0: float = RACKS[1][0]
	var z1: float = RACKS[1][1]
	b.box(Vector3(-12.2, F0 + 1.2, z0 - 0.1), Vector3(0.4, 2.4, 0.2), WHITEWASH.darkened(0.3))
	b.box(Vector3(-12.2, F0 + 1.2, z1 + 0.1), Vector3(0.4, 2.4, 0.2), WHITEWASH.darkened(0.3))
	b.box(Vector3(-12.2, F0 + 2.35, (z0 + z1) * 0.5), Vector3(0.4, 0.1, z1 - z0), WHITEWASH.darkened(0.3))
	# the shaft beyond: black walls, the ladder leaning down to the west
	var sc := Vector3(-13.3, F0 - 0.5, -58.0)
	for zz in [-59.2, -56.8]:
		b.box(Vector3(sc.x, sc.y, zz), Vector3(2.0, 3.4, 0.1), Color("#3A332B"))
	b.box(Vector3(-14.35, sc.y, -58.0), Vector3(0.1, 3.4, 2.5), Color("#2E2822"))
	b.box(Vector3(sc.x, F0 + 1.25, -58.0), Vector3(2.0, 0.1, 2.5), Color("#1A1612"))
	b.box(Vector3(sc.x, F0 - 2.2, -58.0), Vector3(2.0, 0.1, 2.5), Color("#0A0908"))
	b.box(Vector3(-12.55, F0 - 0.05, -58.0), Vector3(0.3, 0.1, 2.3), CEL_FLOOR.darkened(0.2))                     # the sill
	_obj("cel_ladder")
	var wood := _mat(OAK.lightened(0.15))
	for s in [-0.25, 0.25]:
		b.capsule(Vector3(-12.75, F0 + 0.1, -58.0 + s), Vector3(-13.9, F0 - 2.1, -58.0 + s), 0.025, wood)
	for k in 6:
		var t := 0.08 + k * 0.17
		var p := Vector3(-12.75, F0 + 0.1, -58.0).lerp(Vector3(-13.9, F0 - 2.1, -58.0), t)
		b.capsule(p + Vector3(0, 0, -0.25), p + Vector3(0, 0, 0.25), 0.018, wood)
	# the grease on the top rung (the threshold close-up: a black gleam)
	b.capsule(Vector3(-12.88, F0 - 0.14, -58.1), Vector3(-12.88, F0 - 0.14, -57.9), 0.02, b._mat2(GREASE, 0.15, 0.9))
	_obj("")


## П31 from the cellar: a heavy iron-bound door in the east wall (it opens into the boiler room), the bare square
## stem where a handwheel should be (IT-VALVE-KEY, CEL-05). Hidden for boilerdoor_open.
func _p31_cellar() -> void:
	var x := -5.5 - 0.15
	_obj("cel_p31_frame")
	for s in [-1.0, 1.0]:
		b.box(Vector3(x - 0.04, F0 + P31_H * 0.5, P31.y + s * (P31_W * 0.5 + 0.06)), Vector3(0.08, P31_H, 0.12), BO.IRON.lightened(0.1), 0.0, false)
	b.box(Vector3(x - 0.04, F0 + P31_H + 0.06, P31.y), Vector3(0.08, 0.12, P31_W + 0.24), BO.IRON.lightened(0.1), 0.0, false)
	var closed := _hide_node(["state:boilerdoor_open"])
	var pv := _with(closed)
	_obj("cel_p31")
	b.box(Vector3(x + 0.1, F0 + P31_H * 0.5, P31.y), Vector3(0.12, P31_H - 0.02, P31_W - 0.02), Color("#4A4440"))
	for yy in [0.3, 1.0, 1.7]:
		b.box(Vector3(x + 0.03, F0 + yy, P31.y), Vector3(0.02, 0.08, P31_W - 0.04), BO.IRON, 0.0, false)
	for zz in [-0.38, 0.38]:
		for yy in [0.3, 1.0, 1.7]:
			b.cyl(Vector3(x + 0.02, F0 + yy, P31.y + zz), 0.018, 0.01, BO.IRON.lightened(0.2), false, 8)
	_obj("cel_p31_stem")
	var st: MeshInstance3D = b.box(Vector3(x - 0.06, F0 + 1.05, P31.y), Vector3(0.12, 0.035, 0.035), BO.IRON.lightened(0.25), 0.0, false)
	st.material_override = b._mat2(BO.IRON.lightened(0.3), 0.3, 0.8)
	b.disc(Vector3(x + 0.015, F0 + 1.05, P31.y), 0.06, 0.02, 270.0, BO.IRON.lightened(0.15))
	b._geo = pv
	_obj("")
	b.anchor("HS-CEL-DOOR", Vector3(x, F0 + 1.0, P31.y), ["VP-CEL-1"], _r_at(CEL_VP, Vector3(x, 0, P31.y), 22.0))
	# boilerdoor_open: the leaf swung into the boiler room, the warm room and its firebox glow beyond
	if _want_patch("boilerdoor_open"):
		b.patch_begin("boilerdoor_open", ["VP-CEL-1"], [], ["boil"])
		_obj("cel_p31_open")
		var lf := _leaf(Vector3(-5.5 + 0.12, F0, P31.y + P31_W * 0.5 - 0.02), Vector3(0, 0, -1), Vector3(1, 0, 0), 95.0, P31_W - 0.04, P31_H - 0.02, Color("#4A4440"), 0.12)
		lf.name = "p31_leaf"
		_obj("")
		b.patch_end()


## Three gas bottles with gauges north of the door (A, B by the door, C the spare), the six bypass taps between
## them, Tarn's brass plate and the counter on the safety valve. Pointers, scales and the counter are the screen's
## (values caps/start) — here blank dials (anchors cel_gauge_A/B/C).
func _gauges() -> void:
	var x := -5.5 - 0.15
	_obj("cel_gauges")
	var zs := {"A": -59.05, "B": -59.6, "C": -60.2}
	for k: String in zs:
		var z: float = zs[k]
		var tank: MeshInstance3D = b.cyl(Vector3(x - 0.16, F0, z), 0.13, 1.15, Color("#5A5E58"), false, 14)
		tank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		b.ellipsoid(Vector3(x - 0.16, F0 + 1.15, z), Vector3(0.13, 0.07, 0.13), Color("#5A5E58"))
		b.capsule(Vector3(x - 0.16, F0 + 1.2, z), Vector3(x - 0.16, F0 + GAUGES.y - 0.08, z), 0.012, _brass())
		var dial := Vector3(x - 0.16, F0 + GAUGES.y, z)
		b.cyl(dial + Vector3(0, -0.075, 0), 0.075, 0.15, BO.BRASS, false, 18).rotation_degrees = Vector3(0, 0, 90)
		b.disc(dial + Vector3(-0.08, 0, 0), 0.065, 0.01, 270.0, BO.IVORY)
		b.anchor("cel_gauge_%s" % k, dial + Vector3(-0.09, 0, 0), ["VP-CEL-1"], 0.07)
	# the bypass pipes along the wall between the necks, three taps on each run (both directions)
	b.capsule(Vector3(x - 0.05, F0 + 1.22, -58.9), Vector3(x - 0.05, F0 + 1.22, -60.35), 0.014, _mat(COPPER))
	b.capsule(Vector3(x - 0.05, F0 + 1.05, -58.9), Vector3(x - 0.05, F0 + 1.05, -60.35), 0.014, _mat(COPPER))
	for i in 6:
		var z := -59.15 - i * 0.2
		var y := F0 + (1.22 if i % 2 == 0 else 1.05)
		b.cyl(Vector3(x - 0.08, y - 0.03, z), 0.022, 0.06, BO.BRASS, false, 10)
		b.box(Vector3(x - 0.12, y + 0.01, z), Vector3(0.012, 0.012, 0.08), BO.IRON, 0.0, false)
		b.anchor("cel_tap_%d" % (i + 1), Vector3(x - 0.1, y, z), ["VP-CEL-1"], 0.04)
	# Tarn's plate (two rules; lettering — the screen) and the safety valve with its counter
	var pl: MeshInstance3D = b.box(Vector3(x - 0.012, F0 + 1.82, -59.6), Vector3(0.012, 0.16, 0.34), BO.BRASS, 0.0, false)
	pl.material_override = _brass(0.1)
	b.anchor("cel_plate", Vector3(x - 0.02, F0 + 1.82, -59.6), ["VP-CEL-1"], 0.12)
	b.cyl(Vector3(x - 0.1, F0 + 1.58, -60.5), 0.05, 0.1, BO.BRASS, false, 12)
	b.box(Vector3(x - 0.15, F0 + 1.63, -60.5), Vector3(0.012, 0.05, 0.08), BO.IVORY, 0.0, false)
	b.anchor("cel_counter", Vector3(x - 0.16, F0 + 1.63, -60.5), ["VP-CEL-1"], 0.04)
	_obj("")
	b.anchor("HS-CEL-GAUGES", Vector3(x - 0.15, F0 + GAUGES.y, GAUGES.z), ["VP-CEL-1"], _r_at(CEL_VP, Vector3(x, 0, GAUGES.z), 16.0))


## The barrels «by years» on the south wall (chalk strokes, not readable — 5.5), a thermometer on the wall.
func _barrels() -> void:
	_obj("cel_barrels")
	for k in 5:
		var bx := -11.1 + k * 1.15
		var bp := Vector3(bx, F0 + 0.42, CZ1 - 0.5)
		var br: MeshInstance3D = b.cyl(bp + Vector3(0, -0.42, 0), 0.36, 0.84, BARREL, true, 16)
		br.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for yy in [0.12, 0.72]:
			b.cyl(bp + Vector3(0, yy - 0.42, 0), 0.365, 0.04, BO.IRON, false, 16)
		for s in 2:                                                            # a chalk scrawl, no digits
			b.box(bp + Vector3(-0.05 + s * 0.1, 0.0, -0.365), Vector3(0.07, 0.012, 0.004), Color("#D8D4C8"), 25.0 * (s * 2 - 1), false)
	b.cyl(Vector3(-6.4, F0 + 1.4, CZ1 - 0.03), 0.012, 0.3, Color("#C8C2B0"), false, 8)
	_obj("")


## The signs of the night walks (CEL-02, cu_cel_floor; spec 6.1): the candle stub in its wax on the bottom step,
## crumbs at the rail's foot, wax drops along the steps and the floor, the path worn in the dust from the stair
## to the racks — it ends a step before them, the same for all three (they are not told apart by it, 5.5); the
## spent match by R3. Targets by level are the screen's; anchors cel_floor_<target> for its silhouettes.
func _night_signs() -> void:
	_obj("cel_signs")
	var foot := Vector3(STAIR_X1 + 0.15, F0, -62.3)
	var run := (STAIR_X1 - STAIR_X0) / 15.0
	var step := Vector3(STAIR_X0 + 13.5 * run, F0 + (F - F0) / 15.0 + 0.03, -62.75)        # the bottom step's tread
	b.cyl(step, 0.07, 0.008, WAX, false, 12)
	b.cyl(step + Vector3(0, 0.008, 0), 0.017, 0.05, WAX, false, 10)
	for k in 7:                                                                # crumbs
		b.box(foot + Vector3(-0.1 + k * 0.035, 0.007, 0.25 + (k % 3) * 0.03), Vector3(0.016, 0.012, 0.014), Color("#B89060"), float(k) * 37.0, false)
	for k in 6:                                                                # wax drops, a chain to the west
		b.cyl(Vector3(-6.9 - k * 0.55, F0 + 0.011, -61.25 + k * 0.03), 0.018, 0.004, WAX, false, 8)
	# the dust (spec v0.5 5.1): a pale film over the whole floor but the trodden path — 0.45 m from the stair foot
	# (−6.6; −61.1) west along z −61.1 to x −11.0, then the strip x −11.5…−11.0 along all three racks, the same tone
	# everywhere (CEL_FLOOR over the flags): by R1, R2 and R3 the floor is the same
	var dust := Color("#7A7466")
	var dy := F0 + 0.008
	var pz0 := -61.1 - 0.225
	var pz1 := -61.1 + 0.225
	for r: Array in [[-11.0, CX1, CZ0, pz0], [-11.0, CX1, pz1, CZ1], [-6.6, CX1, pz0, pz1]]:
		b.box(Vector3((float(r[0]) + float(r[1])) * 0.5, dy, (float(r[2]) + float(r[3])) * 0.5),
			Vector3(float(r[1]) - float(r[0]), 0.002, float(r[3]) - float(r[2])), dust, 0.0, false)
	b.box(Vector3((-11.0 - 6.6) * 0.5, dy, -61.1), Vector3(11.0 - 6.6, 0.002, 0.45), CEL_FLOOR, 0.0, false)        # the path
	b.box(Vector3(-11.25, dy, -58.0), Vector3(0.5, 0.002, 9.8), CEL_FLOOR, 0.0, false)                             # the strip
	_obj("cel_match")
	b.box(Vector3(CX0 + RACK_D + 0.18, F0 + 0.012, -54.2), Vector3(0.05, 0.006, 0.006), Color("#2A1E14"), 30.0, false)
	_obj("")
	b.anchor("cel_floor_crumbs", foot + Vector3(-0.05, 0.02, 0.28), [], 0.05)
	b.anchor("cel_floor_wax", Vector3(-7.45, F0 + 0.013, -61.22), [], 0.05)
	b.anchor("cel_floor_path", Vector3(-9.0, F0 + 0.01, -61.1), [], 0.1)
	b.anchor("cel_floor_smear", Vector3(-7.4, F0 + 1.15, -61.96), [], 0.05)
	b.anchor("cel_floor_match", Vector3(CX0 + RACK_D + 0.18, F0 + 0.01, -54.2), [], 0.05)
	# the smear on the handrail at hand height (graphite black, a gleam)
	_obj("cel_smear")
	b.capsule(Vector3(-7.25, F0 + 1.24, -61.96), Vector3(-7.55, F0 + 1.31, -61.96), 0.03, b._mat2(GREASE, 0.15, 0.9))
	_obj("")
	b.anchor("HS-CEL-FLOOR", Vector3(-9.5, F0 + 0.05, -61.0), ["VP-CEL-1"], _r_at(CEL_VP, Vector3(-9.5, 0, -61.0), 20.0))
	b.anchor("HS-CEL-RACKS", Vector3(-11.75, F0 + 1.1, -58.0), ["VP-CEL-1"], _r_at(CEL_VP, Vector3(-11.75, 0, -58.0), 44.0))
	# the bell wire (Q-WIRE, zone 2's "extra wire down"; DLG-CEL-020; spec v0.4 5.1): through the vault by the stair
	# head (−10.9; −62.8), west under the vault along the north wall ~1 m on white knobs, into the west wall in the
	# corner over R1; the touch point is the hole itself (spec v0.5 5.1)
	_obj("cel_wire")
	var wm := _mat(Color("#2A2622"))
	var w0 := Vector3(-10.9, SPRING + 0.21, -62.8)
	var w1 := Vector3(-11.93, SPRING + 0.05, -62.55)
	b.capsule(w0 + Vector3(0, 0.12, 0), w0, 0.009, wm)
	b.capsule(w0, w1, 0.009, wm)
	for k in 3:
		b.cyl(w0.lerp(w1, 0.15 + k * 0.33) + Vector3(0, -0.01, 0), 0.02, 0.025, Color("#E8E4DA"), false, 8)
	b.disc(Vector3(-11.97, SPRING + 0.05, -62.55), 0.025, 0.005, 90.0, Color("#141210"))      # the hole in the masonry
	_obj("")
	b.anchor("HS-CEL-WIRE", Vector3(-11.9, SPRING + 0.07, -62.55), ["VP-CEL-1"], _r_at(CEL_VP, Vector3(-11.9, 0, -62.55), 10.0))
	# (at the hole: the point (−12.0, 2.4) itself is inside the house plinth — the occlusion check of render_panos)
	# rack_open: R2 turned into the passage on its north post, the hollow and the ladder behind
	if _want_patch("rack_open"):
		b.patch_begin("rack_open", ["VP-CEL-1"], ["cu_cel_racks"])
		var z0: float = RACKS[1][0]
		var z1: float = RACKS[1][1]
		var piv := Node3D.new()
		piv.position = Vector3(CX0, F0, z0)
		piv.rotation_degrees = Vector3(0, -32.0, 0)                        # the south end swings west, into the hollow
		b._geo.add_child(piv)
		var inner := Node3D.new()
		inner.position = Vector3(-CX0, -F0, -z0)
		piv.add_child(inner)
		var pv := _with(inner)
		_rack_body(z0, z1, 1)
		b._geo = pv
		# Clara's lantern held at the threshold: a weak warm light reaching down the shaft (cu_pass_threshold_w)
		b._omni(Vector3(-12.3, F0 + 0.9, -58.0), LANTERN_WARM, 0.5, 4.0, false)
		b.patch_end()


# ================================================================== A2: the boiler room

func _boiler_room() -> void:
	b._room("boil")
	_obj("boil_shell")
	b.box(Vector3((BX0 + BX1) * 0.5, BF0 - 0.1, (BZ0 + BZ1) * 0.5), Vector3(BX1 - BX0 + 0.8, 0.2, BZ1 - BZ0 + 0.8), CEL_FLOOR.darkened(0.15))
	b.box(Vector3((BX0 + BX1) * 0.5, BCEIL + 0.15, (BZ0 + BZ1) * 0.5), Vector3(BX1 - BX0 + 0.8, 0.3, BZ1 - BZ0 + 0.8), SOOT)
	b.box(Vector3(BX1 + 0.2, (BF0 + BCEIL) * 0.5, (BZ0 + BZ1) * 0.5), Vector3(0.4, BCEIL - BF0, BZ1 - BZ0 + 0.8), BRICK.darkened(0.3))
	b.box(Vector3((BX0 + BX1) * 0.5, (BF0 + BCEIL) * 0.5, BZ0 - 0.2), Vector3(BX1 - BX0 + 0.8, BCEIL - BF0, 0.4), BRICK.darkened(0.25))
	b.box(Vector3((BX0 + BX1) * 0.5, (BF0 + BCEIL) * 0.5, BZ1 + 0.2), Vector3(BX1 - BX0 + 0.8, BCEIL - BF0, 0.4), BRICK.darkened(0.25))
	# the west wall is the cellar's east wall (x −5.5); seen from here its face is at BX0 — soot-dark plaster
	b.box(Vector3(BX0 + 0.004, (BF0 + BCEIL) * 0.5, -60.0), Vector3(0.008, BCEIL - BF0, 3.6), SOOT.lightened(0.15), 0.0, false)
	b.box(Vector3(BX0 + 0.004, (BF0 + BCEIL) * 0.5, -55.9), Vector3(0.008, BCEIL - BF0, 3.6), SOOT.lightened(0.15), 0.0, false)
	b.box(Vector3(BX0 + 0.004, (F0 + P31_H + BCEIL) * 0.5, -58.0), Vector3(0.008, BCEIL - F0 - P31_H, 1.0), SOOT.lightened(0.15), 0.0, false)
	b.box(Vector3(BX0 + 0.004, (BF0 + F0) * 0.5, -58.0), Vector3(0.008, F0 - BF0, 1.0), SOOT.lightened(0.15), 0.0, false)   # under the sill
	# the cellar's floor and walls end at x −5.5: the boiler room's west wall below F0 (the drop behind the door)
	b.box(Vector3(-5.5, (BF0 + F0) * 0.5, (BZ0 + BZ1) * 0.5), Vector3(0.3, F0 - BF0, BZ1 - BZ0 + 0.8), SOOT, 0.0, false)
	for k in 4:                                                                # the iron beams under the ceiling
		b.box(Vector3(-4.0 + k * 2.2, BCEIL - 0.08, (BZ0 + BZ1) * 0.5), Vector3(0.14, 0.16, BZ1 - BZ0), CAST, 0.0, false)
	_obj("")
	_boiler()
	_panel()
	_distributor()
	_scheme()
	_p31_boiler()
	_landing()
	# the lamp over the panel (warm, shadowed) and the firebox's glow; a dim fill
	var lp := Vector3(0.6, BCEIL - 0.5, -60.6)
	b.capsule(lp + Vector3(0, 0.1, 0), Vector3(lp.x, BCEIL, lp.z), 0.006, _mat(BO.IRON))
	b.cyl(lp + Vector3(0, 0.02, 0), 0.16, 0.1, Color("#3A4A3A"), false, 14, 0.05)
	var g: MeshInstance3D = b.ellipsoid(lp, Vector3(0.05, 0.06, 0.05), BULB)
	g.material_override = b._mat2(BULB, 0.1, 0.5, 2.6)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l: OmniLight3D = b._omni(lp + Vector3(0, -0.1, 0), BULB, 0.85, 7.0, true)
	l.omni_attenuation = 1.3
	b._omni(Vector3(-3.0, BCEIL - 0.4, -57.0), BULB, 0.7, 6.0, false)
	b._omni(Vector3(BOILER.x - 1.0, BF0 + 0.6, BOILER.y), FIRE, 0.9, 4.5, false)
	b._omni(Vector3(-1.0, BF0 + 1.5, -58.0), Color("#C8B090"), 0.25, 9.0, false)


## The boiler with its firebox on the east wall: a riveted iron drum on a brick bed, the firebox door at 0.8 (ajar
## a finger, a red glow — the boiler is warm; BOIL-04 — the charred sheets inside are the screen's), the flue up,
## shafts and pipes along the ceiling into the east wall («to the tower», decor).
func _boiler() -> void:
	var bc := Vector3(BOILER.x, BF0, BOILER.y)
	_obj("boil_bed")
	b.box(bc + Vector3(0, 0.25, 0), Vector3(1.2, 0.5, 2.2), BRICK.darkened(0.2))
	_obj("boil_boiler")
	var drum: MeshInstance3D = b.cyl(bc + Vector3(0, 0.5, 0), 0.62, 1.5, CAST, true, 20)
	drum.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	b.ellipsoid(bc + Vector3(0, 2.0, 0), Vector3(0.62, 0.22, 0.62), CAST)
	for yy in [0.7, 1.2, 1.7]:
		b.cyl(bc + Vector3(0, yy, 0), 0.63, 0.03, CAST.lightened(0.15), false, 20)
	b.cyl(bc + Vector3(0, 2.15, 0), 0.14, BCEIL - BF0 - 2.15, CAST.lightened(0.05), false, 12)      # the flue
	_obj("boil_firebox")
	var fd := bc + Vector3(-0.62, 0.8, 0)
	b.box(fd + Vector3(-0.02, 0, 0), Vector3(0.05, 0.42, 0.52), CAST.lightened(0.12), 0.0, false)
	var glow: MeshInstance3D = b.box(fd + Vector3(-0.005, -0.215, 0), Vector3(0.03, 0.02, 0.46), FIRE, 0.0, false, 2.2)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.box(fd + Vector3(-0.06, 0.12, 0.18), Vector3(0.04, 0.04, 0.1), BO.BRASS.darkened(0.3), 0.0, false)       # the latch
	b.box(fd + Vector3(-0.03, -0.5, 0), Vector3(0.06, 0.08, 0.6), CAST.lightened(0.08), 0.0, false)            # ash door
	_obj("boil_shafts")
	# the shafts east into the wall: from a bearing plate on the west wall, hung from the ceiling along the way
	# (QA r1 М-2: they began in the air right over the viewpoint)
	for k in 2:
		var y := BCEIL - 0.3 - k * 0.22
		var z := -59.6 + k * 0.4
		b.capsule(Vector3(BX0 + 0.05, y, z), Vector3(BX1 + 0.2, y, z), 0.04, b._mat2(BO.IRON.lightened(0.2), 0.35, 0.7))
		b.box(Vector3(BX0 + 0.03, y, z), Vector3(0.06, 0.16, 0.16), CAST, 0.0, false)              # the bearing plate
		for x in [-4.0, -1.6, 0.4, 2.0]:
			var hh := BCEIL - y                                                              # up to the ceiling
			b.box(Vector3(x, y + hh * 0.5, z), Vector3(0.06, hh, 0.06), CAST, 0.0, false)           # hangers
			b.box(Vector3(x, y, z), Vector3(0.12, 0.1, 0.12), CAST, 0.0, false)                     # their bearings
	for k in 2:                                                                    # steam pipes from the boiler top
		var z := -57.4 + k * 0.3
		b.capsule(Vector3(BOILER.x, BCEIL - 0.25, z), Vector3(BX1 + 0.2, BCEIL - 0.25, z), 0.05, _mat(COPPER.darkened(0.2)))
		b.capsule(Vector3(BOILER.x, BF0 + 2.1, z), Vector3(BOILER.x, BCEIL - 0.25, z), 0.05, _mat(COPPER.darkened(0.2)))
	# the feed to the distributor under the ceiling, down the north wall to the board's top
	var fy := BCEIL - 0.15
	b.capsule(Vector3(BOILER.x - 0.4, fy, -58.6), Vector3(-3.5, fy, -58.6), 0.05, _mat(COPPER.darkened(0.2)))
	b.capsule(Vector3(-3.5, fy, -58.6), Vector3(-3.5, fy, -61.75), 0.05, _mat(COPPER.darkened(0.2)))
	b.capsule(Vector3(-3.5, fy, -61.75), Vector3(-3.5, BF0 + PIPES.y + 0.65, -61.75), 0.05, _mat(COPPER.darkened(0.2)))
	_obj("")
	b.anchor("HS-BOIL-FIREBOX", fd + Vector3(-0.05, 0, 0), ["VP-BOIL-1"], _r_at(BOIL_VP, fd, 18.0))
	b.anchor("boil_firebox_door", fd + Vector3(-0.05, 0, 0), [], 0.2)


## The gear panel on the north wall (BOIL-01): a brass board under a glazed door, the machine's shaft with wheel E on
## the left, the tower's shaft with wheel O on the right, the empty sockets and the brass bridges between them, the
## tray of wheels below, the lever «house / tower» (N, H); the cover on its east side (F6 behind it). Wheels, teeth,
## bridges' numbers and arrows are the screen's (anchors boil_panel_*). panel_running / cover_open — layers.
func _panel() -> void:
	var pc := Vector3(PANEL.x, BF0 + PANEL.y, BZ0 + 0.06)
	_obj("boil_panel")
	b.box(pc, Vector3(1.6, 1.2, 0.06), Color("#5A4A30"))
	var face: MeshInstance3D = b.box(pc + Vector3(0, 0, 0.035), Vector3(1.5, 1.1, 0.01), BO.BRASS, 0.0, false)
	face.material_override = b._mat2(BO.BRASS.darkened(0.4), 0.65, 0.35)              # matt: the lamp is right above it
	b.box(pc + Vector3(0, -0.72, 0.12), Vector3(1.3, 0.1, 0.24), Color("#4A3A26"))                              # the tray
	for k in 2:                                                                    # the two shafts through the board
		var sx := -0.6 + k * 1.2
		b.cyl(pc + Vector3(sx, 0.0, 0.04), 0.035, 0.12, BO.IRON, false, 10).rotation_degrees = Vector3(90, 0, 0)
		# the wheels E (machine) and O (tower) on them: a toothed brass disc each (their teeth are BOIL-01's numbers)
		var wc := pc + Vector3(sx, 0.0, 0.075)
		b.disc(wc, 0.16, 0.02, 180.0, BO.BRASS.darkened(0.15))
		for t in 14:
			var ta := TAU * t / 14.0
			b.obox(wc + Vector3(cos(ta), sin(ta), 0) * 0.175, Vector3(0.03, 0.025, 0.02), Basis(Vector3.BACK, ta), _mat(BO.BRASS.darkened(0.15)))
	for k in 3:                                                                    # the sockets: U1 U2 above, L1 below
		var sp: Vector3 = [Vector3(-0.2, 0.25, 0.05), Vector3(0.2, 0.25, 0.05), Vector3(0.0, -0.25, 0.05)][k]
		b.cyl(pc + sp, 0.02, 0.02, BO.IRON, false, 8).rotation_degrees = Vector3(90, 0, 0)
		b.anchor("boil_panel_socket_%d" % (k + 1), pc + sp + Vector3(0, 0, 0.02), [], 0.1)
	b.anchor("boil_panel_E", pc + Vector3(-0.6, 0, 0.06), [], 0.15)
	b.anchor("boil_panel_O", pc + Vector3(0.6, 0, 0.06), [], 0.15)
	b.anchor("boil_panel_tray", pc + Vector3(0, -0.66, 0.2), [], 0.3)
	# the glazed door (frame + glass) and the lever on the west side
	var gm : StandardMaterial3D = b._mat2(Color("#C8D0C8"), 0.45, 0.2, 0.0, 0.12)
	b.obox(pc + Vector3(0, 0, 0.09), Vector3(1.5, 1.1, 0.01), Basis(), gm)
	for s in [-1.0, 1.0]:
		b.box(pc + Vector3(s * 0.76, 0, 0.09), Vector3(0.04, 1.14, 0.03), Color("#5A4A30"), 0.0, false)
		b.box(pc + Vector3(0, s * 0.56, 0.09), Vector3(1.56, 0.04, 0.03), Color("#5A4A30"), 0.0, false)
	b.box(pc + Vector3(-0.92, -0.1, 0.06), Vector3(0.12, 0.3, 0.04), BO.IRON, 0.0, false)
	b.capsule(pc + Vector3(-0.92, -0.1, 0.09), pc + Vector3(-0.92, 0.12, 0.18), 0.015, _mat(BO.IRON.lightened(0.2)))
	b.anchor("boil_panel_lever", pc + Vector3(-0.92, 0.0, 0.12), [], 0.12)
	# the cover on the east side: closed — a riveted box (hidden for cover_open)
	var closed := _hide_node(["state:cover_open"])
	var pv := _with(closed)
	_obj("boil_cover")
	b.box(pc + Vector3(1.0, 0.1, 0.1), Vector3(0.3, 0.5, 0.16), Color("#6A5A3A"))
	for yy in [-0.12, 0.32]:
		b.cyl(pc + Vector3(1.0, 0.1 + yy, 0.185), 0.012, 0.01, BO.BRASS, false, 8).rotation_degrees = Vector3(90, 0, 0)
	b._geo = pv
	_obj("")
	b.anchor("HS-BOIL-PANEL", pc + Vector3(0, 0, 0.1), ["VP-BOIL-1"], _r_at(BOIL_VP, pc, 20.0))
	if _want_patch("cover_open"):
		b.patch_begin("cover_open", ["VP-BOIL-1"], ["cu_boil_panel"])
		var lf := _leaf(pc + Vector3(1.15, -0.15, 0.1), Vector3(-1, 0, 0), Vector3(0, 0, 1), 110.0, 0.3, 0.5, Color("#6A5A3A"), 0.03)
		lf.name = "cover_leaf"
		b.box(pc + Vector3(1.0, 0.1, 0.04), Vector3(0.26, 0.46, 0.02), Color("#2A241C"), 0.0, false)           # the niche
		var fm : StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.15)
		var fe: MeshInstance3D = b.ellipsoid(pc + Vector3(1.0, 0.1, 0.06), Vector3(0.022, 0.08, 0.004), BO.BRASS)  # F6 upright
		fe.material_override = fm
		b.patch_end()
	if _want_patch("panel_running"):
		b.patch_begin("panel_running", ["VP-BOIL-1"], ["cu_boil_panel"])
		# the chain wheels turning (motion blur discs) and the shafts' coupling lit by the lamp
		for sp: Vector3 in [Vector3(-0.6, 0.0, 0.07), Vector3(-0.2, 0.25, 0.07), Vector3(0.2, 0.25, 0.07), Vector3(0.6, 0.0, 0.07)]:
			var d: MeshInstance3D = b.disc(pc + sp, 0.15, 0.015, 180.0, BO.BRASS.darkened(0.15))
			d.material_override = b._mat2(BO.BRASS.darkened(0.1), 0.4, 0.6, 0.0, 0.75)
		b.box(pc + Vector3(-0.92, -0.1, 0.12), Vector3(0.03, 0.03, 0.03), Color("#E8E0C0"), 0.0, false, 1.5)  # the lit tell-tale
		b.patch_end()


## The steam distributor on the north wall (BOIL-02): a grid of turning sections on a dark board, the steam inlet
## from the boiler on its left, the six outlets along the edges with brass number plates (1–6, the plates — the
## numbers are the screen's: anchors boil_outlet_1…6), Tarn's plate «only where it is told». pipes_set — layer.
func _distributor() -> void:
	var dc := Vector3(PIPES.x, BF0 + PIPES.y, BZ0 + 0.05)
	_obj("boil_distributor")
	b.box(dc, Vector3(1.5, 1.3, 0.05), Color("#161412"))
	for i in 5:
		for j in 5:
			var p := dc + Vector3(-0.56 + i * 0.28, -0.48 + j * 0.24, 0.04)
			b.box(p, Vector3(0.22, 0.2, 0.03), Color("#DCD6C8"), 0.0, false)          # the sections: light iron on the dark board
			b.disc(p + Vector3(0, 0, 0.02), 0.03, 0.012, 180.0, COPPER.darkened(0.1))
	b.capsule(dc + Vector3(-0.95, -0.1, 0.06), dc + Vector3(-0.72, -0.1, 0.06), 0.035, _mat(COPPER.darkened(0.2)))   # inlet
	var outs := [Vector3(-0.4, 0.72, 0), Vector3(0.0, 0.72, 0), Vector3(0.4, 0.72, 0), Vector3(0.84, 0.25, 0), Vector3(0.84, -0.2, 0), Vector3(0.2, -0.72, 0)]
	for k in 6:
		var op: Vector3 = dc + outs[k] + Vector3(0, 0, 0.06)
		b.cyl(op + Vector3(0, -0.04, 0), 0.03, 0.08, COPPER, false, 10)
		var pl: MeshInstance3D = b.box(op + Vector3(0.0, 0.08 if outs[k].y > 0 else -0.08, 0.0), Vector3(0.07, 0.05, 0.008), BO.BRASS, 0.0, false)
		pl.material_override = _brass(0.1)
		b.anchor("boil_outlet_%d" % (k + 1), op, [], 0.05)
	var tp: MeshInstance3D = b.box(dc + Vector3(-0.98, 0.5, 0.04), Vector3(0.3, 0.16, 0.01), BO.BRASS, 0.0, false)
	tp.material_override = _brass(0.1)
	b.anchor("boil_pipes_plate", dc + Vector3(-0.98, 0.5, 0.05), [], 0.1)
	_obj("")
	b.anchor("HS-BOIL-PIPES", dc + Vector3(0, 0, 0.06), ["VP-BOIL-1"], _r_at(BOIL_VP, dc, 22.0))
	if _want_patch("pipes_set"):
		b.patch_begin("pipes_set", ["VP-BOIL-1"], ["cu_boil_pipes"])
		# steam let through: the two routed runs warm (copper glows a little), a wisp at the inlet
		for seg in [[Vector3(-0.72, -0.1, 0.07), Vector3(-0.42, -0.1, 0.07)], [Vector3(-0.42, -0.1, 0.07), Vector3(-0.42, 0.72, 0.07)],
				[Vector3(-0.42, -0.1, 0.07), Vector3(0.84, -0.1, 0.07)], [Vector3(0.84, -0.1, 0.07), Vector3(0.84, -0.2, 0.07)]]:
			b.capsule(dc + seg[0], dc + seg[1], 0.03, b._mat2(Color("#D08A50"), 0.3, 0.6, 0.35))
		b.ellipsoid(dc + Vector3(-0.95, 0.05, 0.12), Vector3(0.08, 0.12, 0.06), Color("#E8E4DC")).material_override = b._mat2(Color("#E8E4DC"), 0.9, 0.1, 0.2, 0.35)
		b.patch_end()


## Tarn's scheme of the boiler room on the south wall (BOIL-03): a framed sheet — the boiler, the distributor, six
## outlets with the ends of their lines and the register crosses (the screen draws them: anchors boil_scheme_*),
## and the tube of tracings in a bracket beside it.
func _scheme() -> void:
	var sc := Vector3(SCHEME.x, BF0 + SCHEME.y, BZ1 - 0.04)
	_obj("boil_scheme")
	b.box(sc, Vector3(1.3, 0.95, 0.03), Color("#4A3A28"), 0.0, false)
	var sh: MeshInstance3D = b.box(sc + Vector3(0, 0, -0.02), Vector3(1.2, 0.85, 0.008), PAPER.darkened(0.08), 0.0, false)
	sh.material_override = b._mat2(PAPER.darkened(0.08), 0.95, 0.1, 0.05)
	var ink := BO.INK
	b.box(sc + Vector3(0.38, -0.05, -0.026), Vector3(0.22, 0.32, 0.004), ink, 0.0, false)                 # the boiler (drawn)
	b.box(sc + Vector3(-0.3, 0.15, -0.026), Vector3(0.26, 0.2, 0.004), ink, 0.0, false)                   # the distributor
	b.box(sc + Vector3(0.06, 0.05, -0.026), Vector3(0.44, 0.012, 0.004), ink, 0.0, false)
	for k in 6:                                                                    # the outlets' line ends round the edge
		var a := -0.5 + k * 0.2
		b.box(sc + Vector3(a, 0.36, -0.026), Vector3(0.012, 0.1, 0.004), ink, 0.0, false)
		b.anchor("boil_scheme_outlet_%d" % (k + 1), sc + Vector3(a, 0.38, -0.03), [], 0.03)
	for k in 3:
		b.anchor("boil_scheme_cross_%d" % (k + 1), sc + Vector3(-0.45 + k * 0.45, -0.3, -0.03), [], 0.03)
	_obj("boil_tube")
	var tb := sc + Vector3(0.82, -0.25, -0.08)
	b.box(tb + Vector3(0, 0.0, 0.05), Vector3(0.12, 0.04, 0.06), BO.IRON, 0.0, false)
	var tube: MeshInstance3D = b.cyl(tb + Vector3(0, -0.35, 0), 0.05, 0.7, Color("#6A5A42"), false, 12)
	tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	b.cyl(tb + Vector3(0, 0.35, 0), 0.052, 0.05, BO.BRASS, false, 12)
	_obj("")
	b.anchor("HS-BOIL-SCHEME", sc + Vector3(0, 0, -0.03), ["VP-BOIL-1"], _r_at(BOIL_VP, sc, 20.0))

## Behind П31 (spec v0.5 4.1): the landing on the cellar's level F0, five steps down east to BF0, a rail on the south.
func _landing() -> void:
	_obj("boil_steps")
	var lx := (LAND.x + LAND.y) * 0.5
	var lz := (LAND.z + LAND.w) * 0.5
	var wz := LAND.w - LAND.z
	b.box(Vector3(lx, (BF0 + F0) * 0.5, lz), Vector3(LAND.y - LAND.x, F0 - BF0, wz), CEL_FLOOR.darkened(0.1))
	var tread := (STEP_X1 - LAND.y) / 5.0
	for k in 5:
		var top := F0 - 0.18 * (k + 1)
		var x0 := LAND.y + k * tread
		if top - BF0 > 0.01:
			b.box(Vector3(x0 + tread * 0.5, (BF0 + top) * 0.5, lz), Vector3(tread, top - BF0, wz), CEL_FLOOR.darkened(0.05 + 0.02 * k))
		b.box(Vector3(x0 + 0.02, top + 0.004, lz), Vector3(0.04, 0.008, wz - 0.02), OAK, 0.0, false)                # the nosing
	var iron := _mat(BO.IRON.lightened(0.15))
	var rz := LAND.w - 0.04
	var r0 := Vector3(LAND.x + 0.1, F0 + 0.95, rz)
	var r1 := Vector3(LAND.y, F0 + 0.95, rz)
	var r2 := Vector3(STEP_X1, BF0 + 0.95, rz)
	b.capsule(r0, r1, 0.022, iron)
	b.capsule(r1, r2, 0.022, iron)
	for pp: Vector3 in [r0, r1, r1.lerp(r2, 0.5), r2]:
		b.capsule(Vector3(pp.x, pp.y - 0.95, rz), pp, 0.016, iron)
	_obj("")


## П31 from the boiler room: the open doorway when the door is open; closed, the plain back of the leaf (the stem's
## square socket). From here only after П31, so the leaf stands open into the room (the way back to the cellar).
func _p31_boiler() -> void:
	_obj("boil_p31")
	for s in [-1.0, 1.0]:
		b.box(Vector3(BX0 + 0.04, F0 + P31_H * 0.5, P31.y + s * (P31_W * 0.5 + 0.06)), Vector3(0.08, P31_H, 0.12), BO.IRON.lightened(0.1), 0.0, false)
	b.box(Vector3(BX0 + 0.04, F0 + P31_H + 0.06, P31.y), Vector3(0.08, 0.12, P31_W + 0.24), BO.IRON.lightened(0.1), 0.0, false)
	var open := _hide_node(["VP-CEL-1"])
	var pv := _with(open)
	_leaf(Vector3(-5.5 + 0.12, F0, P31.y + P31_W * 0.5 - 0.02), Vector3(0, 0, -1), Vector3(1, 0, 0), 95.0, P31_W - 0.04, P31_H - 0.02, Color("#4A4440"), 0.12)
	b._geo = pv
	_obj("")


# ================================================================== A3: viewpoints, transitions, the map

func _viewpoints() -> void:
	b.vp("VP-CEL-1", CEL_VP.x, CEL_VP.y, 270.0, true, F0)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["cel"])
	m.set_meta("exposure", 0.9)
	m.set_meta("panorama", "pan_cel_1")
	b.vp("VP-BOIL-1", BOIL_VP.x, BOIL_VP.y, 90.0, true, BF0)
	m = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["boil", "cel"])
	m.set_meta("exposure", 1.0)
	m.set_meta("panorama", "pan_boil_1")
	_mark("VP-CEL-1", CEL_VP, "VP-KIT-1", Vector2(STAIR_X1 + 0.1, -61.8), F0)
	_mark("VP-KIT-1", Vector2(-7.4, -61.3), "VP-CEL-1", Vector2(-10.9, -63.0), F)
	_mark("VP-CEL-1", CEL_VP, "VP-BOIL-1", P31, F0)
	_mark("VP-BOIL-1", BOIL_VP, "VP-CEL-1", P31, F0)


## The sheet «Подвал» (spec 4.3, like the attic's f3): the cellar and the boiler room, П31 between them, the flight
## up to the kitchen; the passages are not on it before zone 11. Room ids are the map nodes (programmer 1:
## locations LOC-CELLAR / LOC-BOILER, page basement).
func _plan10() -> void:
	# level_y between the two floors: both eyes (F0 + 1.6 and BF0 + 1.6) are on this page (pano_bake: level + 1…2.5)
	var plan := {"floor": "basement", "level_y": F0 - 0.45, "rooms": [
			{"id": "cellar", "name_key": "room.cellar", "state": "zone", "poly": [[CX0, CZ0], [-5.5, CZ0], [-5.5, CZ1], [CX0, CZ1]]},
			{"id": "boiler", "name_key": "room.boiler", "state": "zone", "poly": [[-5.5, BZ0], [BX1, BZ0], [BX1, BZ1], [-5.5, BZ1]]}],
		"doors": [{"ax": "x", "at": -5.5, "c": P31.y, "w": P31_W, "kind": "key", "a": "cellar", "b": "boiler"}],
		"windows": [], "landmarks": [],
		"stairs": [{"room": "cellar", "x0": STAIR_X0, "x1": STAIR_X1, "z0": STAIR_Z.x, "z1": STAIR_Z.y, "up": "up", "kind": "stairs"},
			{"room": "boiler", "x0": LAND.y, "x1": STEP_X1, "z0": LAND.z, "z1": LAND.w, "up": "west", "kind": "stairs"}]}
	b.set_meta("floorplan_basement", plan)


# ================================================================== A5: the old points (5.3)

func _old_points() -> void:
	_kitchen()
	_study()
	_hall_clock()


## VP-KIT-1: the laundry basket on the chair by the table and the list on the table (kit_laundry, the whole zone;
## DOC-KITCHEN-LAUNDRY — the same sheet); the cellar door open on the dark landing (cellar_door_open, after П24).
## In the pantry (zone 4 builds it, seen through pantry_open): the empty bread shelf and the flour sack (cu_kit_pantry).
func _kitchen() -> void:
	var kit: Node3D = b._room("kit")
	var tc := Vector3(-8.75, F, -58.5)
	if _want_patch("kit_laundry"):
		b.patch_begin("kit_laundry", ["VP-KIT-1"], ["cu_kit_laundry"])
		_laundry(tc)
		b.patch_end()
	for n in _by_obj(kit, "cellar_door", []):
		_add_list_meta(n, "hide_for", ["state:cellar_door_open"])
	if _want_patch("cellar_door_open"):
		b.patch_begin("cellar_door_open", ["VP-KIT-1"], [])
		var z := -63.0 + TI * 0.5
		# the dark landing behind the leaf (spec v0.5 4.1): 0.9 × 2.0, 0.3 deep (floor, back, sides), the top of the
		# handrail at its east edge going down out of sight; no steps seen from the kitchen
		var lc := Color("#221C16")                       # QA r1 М-1: a shade lighter, so the landing reads at all
		var zb := z - 0.3
		b.box(Vector3(-10.9, F + 0.01, z - 0.15), Vector3(0.9, 0.02, 0.3), lc, 0.0, false)
		b.box(Vector3(-10.9, F + 1.0, zb), Vector3(0.9, 2.0, 0.02), lc, 0.0, false)
		for sx in [-0.45, 0.45]:
			b.box(Vector3(-10.9 + sx, F + 1.0, z - 0.15), Vector3(0.02, 2.0, 0.3), lc, 0.0, false)
		b.capsule(Vector3(-10.9 + 0.36, F + 0.9, z - 0.08), Vector3(-10.9 + 0.42, F + 0.05, zb + 0.04), 0.03, _mat(OAK.lightened(0.3)))
		b.box(Vector3(-10.9, F + 0.02, z + 0.06), Vector3(0.88, 0.04, 0.1), OAK.lightened(0.05), 0.0, false)    # the sill
		# hinged on the west jamb (the closed door's keyhole is on the east, zone 2): opened to the west wall, it leaves
		# the doorway — the dark landing and the rail — in view of VP-KIT-1 (south-east of it)
		# QA r1 М-1: a panelled leaf down to the floor (not a flat grey sheet over it): four raised
		# panels, the knob and the kick plate on its face to the kitchen
		var lf := _leaf(Vector3(-10.9 - 0.45, F + 0.005, z + 0.04), Vector3(1, 0, 0), Vector3(0, 0, 1), 100.0, 0.88, 2.0, Color("#4A443B"))
		var ld: Vector3 = lf.get_meta("dir")
		var ln: Vector3 = lf.get_meta("normal")
		var lb := Basis(ld, Vector3.UP, ln)
		var face := 0.03 * (1.0 if ln.dot(Vector3(1, 0, 0.3)) > 0.0 else -1.0)            # the side seen from the kitchen
		for pr in [[0.25, 0.47, 0.6], [0.63, 0.47, 0.6], [0.25, 1.42, 0.8], [0.63, 1.42, 0.8]]:
			b.obox(ld * float(pr[0]) + Vector3(0, float(pr[1]), 0) + ln * face, Vector3(0.28, float(pr[2]), 0.012), lb,
				_mat(Color("#37322B")), lf)
		b.obox(ld * 0.44 + Vector3(0, 0.06, 0) + ln * face, Vector3(0.84, 0.12, 0.01), lb, _mat(Color("#5A5246")), lf)   # kick plate
		b.obox(ld * 0.8 + Vector3(0, 0.98, 0) + ln * face * 1.6, Vector3(0.05, 0.05, 0.04), lb, _mat(BO.BRASS), lf)      # knob
		b.patch_end()
	b._room("pantry")
	_obj("pantry_bread_shelf")
	var shp := Vector3(-12.45, F, -58.3)                          # in cu_kit_pantry's view (zone 4's camera aims here)
	b.box(shp + Vector3(0, 0.55, 0), Vector3(0.5, 0.03, 0.7), Color("#8A6A48"), 0.0, false)
	b.box(shp + Vector3(0, 0.575, 0), Vector3(0.4, 0.02, 0.5), Color("#C8BCA0"), 0.0, false)          # the cloth
	# the bread on it as the painted cu_kit_pantry (zone 4) has the pantry; gone in zone 10 (pantry_morning: the
	# empty cloth and crumbs — cu_kit_pantry is painted, so the change is a layer, not a re-render)
	var loaves := _hide_node(["state:pantry_morning"])
	for k in 2:
		_with(loaves)
		b.ellipsoid(shp + Vector3(0, 0.64, -0.12 + k * 0.24), Vector3(0.09, 0.06, 0.11), Color("#A8743E"))
	b._geo = b._room("pantry")
	if _want_patch("pantry_morning"):
		b.patch_begin("pantry_morning", [], ["cu_kit_pantry"])
		for k in 5:
			b.box(shp + Vector3(-0.1 + k * 0.05, 0.592, -0.15 + (k % 2) * 0.12), Vector3(0.014, 0.01, 0.012), Color("#B89060"), 0.0, false)
		b.patch_end()
		b._room("pantry")
	_obj("pantry_flour")
	var fs := Vector3(-12.95, F, -57.7)
	b.ellipsoid(fs + Vector3(0, 0.32, 0), Vector3(0.24, 0.34, 0.22), Color("#D8D0BC"))
	b.cyl(fs + Vector3(0, 0.6, 0), 0.12, 0.1, Color("#D0C8B2"), false, 10)
	b.ellipsoid(fs + Vector3(0, 0.71, 0), Vector3(0.14, 0.03, 0.13), Color("#F0ECE2"))                   # flour at the mouth
	_obj("")
	b._geo = b._geo_root


## The wicker basket of linen on the chair west of the table, the list for the laundress on the table's corner.
func _laundry(tc: Vector3) -> void:
	_obj("kit_laundry")
	var bp := tc + Vector3(-1.0, 0.45, 0.1)
	b.cyl(bp, 0.3, 0.32, Color("#9A7A4A"), false, 16, 0.34)
	for k in 4:
		b.ellipsoid(bp + Vector3(-0.12 + k * 0.08, 0.34, -0.05 + (k % 2) * 0.1), Vector3(0.12, 0.06, 0.1), [Color("#E8E4DA"), Color("#D8DCE0"), Color("#ECE6D8"), Color("#C8C0B0")][k])
	_obj("kit_laundry_list")
	var lp := tc + Vector3(-0.55, 0.792, 0.32)
	var lm : StandardMaterial3D = b._mat2(PAPER, 0.95, 0.1, 0.12)
	b.obox(lp, Vector3(0.16, 0.002, 0.22), Basis(Vector3.UP, 0.25), lm)
	for k in 5:
		b.obox(lp + Vector3(0.0, 0.002, -0.07 + k * 0.035), Vector3(0.1 - (k % 2) * 0.03, 0.001, 0.006), Basis(Vector3.UP, 0.25), _mat(BO.INK))
	_obj("")


## The study bookcase on the tower face (STUDY-06, П32): bookcase_seam — the seam round its frame and the black smear
## on the post by the bottom shelf (after CL-JULIAN-SHELF); bookcase_open — the whole case swung out on its south
## post, the doorway in the tower face behind, the shaft with iron rungs down. The hooks, slots' smears and noses
## are the screen's (values slots / target / decoys; anchors study_hook_slot_A…C).
func _study() -> void:
	var st: Node3D = b._room("study")
	var face_x := 10.0 + 0.21 + 0.19                                              # the case's front plane
	for k in 3:
		b.anchor("study_hook_slot_%s" % ["A", "B", "C"][k], Vector3(10.08, F + 0.32, BC.z - 0.6 + k * 0.6), [], 0.06)
	if _want_patch("bookcase_seam"):
		b.patch_begin("bookcase_seam", ["VP-STUDY-1", "VP-STUDY-2"], ["cu_study_bookcase"])
		for s in [-1.0, 1.0]:
			b.box(Vector3(face_x - 0.01, F + BC_H * 0.5, BC.z + s * (BC_W * 0.5 + 0.012)), Vector3(0.36, BC_H + 0.1, 0.012), Color("#141210"), 0.0, false)
		b.box(Vector3(face_x - 0.01, F + BC_H + 0.12, BC.z), Vector3(0.36, 0.012, BC_W + 0.03), Color("#141210"), 0.0, false)
		b.capsule(Vector3(face_x + 0.005, F + 0.28, BC.z + BC_W * 0.5 - 0.03), Vector3(face_x + 0.005, F + 0.42, BC.z + BC_W * 0.5 - 0.05), 0.018, b._mat2(GREASE, 0.15, 0.9))
		b.patch_end()
	# the case as it stands (and the tower face's wall behind it): hidden in bookcase_open
	for n in _in_box(st, Vector3(10.03, F - 0.1, BC.z - BC_W * 0.5 - 0.1), Vector3(10.7, F + BC_H + 0.3, BC.z + BC_W * 0.5 + 0.1)):
		_add_list_meta(n, "hide_for", ["state:bookcase_open"])
	# the tower face behind it: the plaster wall is cut into its pieces round the doorway for good (the same look in
	# the closed state), and only the doorway's piece is hidden in bookcase_open — the layer is the doorway and the case,
	# not the whole wall (QA r1 В-5)
	var tower_face := _in_box(st, Vector3(9.98, F - 0.5, -56.1), Vector3(10.029, C + 0.5, -51.4))
	for n in tower_face:
		if n is MeshInstance3D and (n as MeshInstance3D).mesh is BoxMesh:
			_split_tower_face(n as MeshInstance3D)
		else:
			_add_list_meta(n, "hide_for", ["state:bookcase_open"])
	# the tower (zone 1's solid 4.5 × 24 box) is rebuilt for good round the shaft behind the case (x 8.6…10,
	# z −55…−52.5, up to F + 2.3): the same outside, a hollow inside that only the open case shows; hiding the whole
	# box in the patch would make the patch 24 m tall
	var shell: Node3D = b._room("shell")
	for n in _in_box(shell, Vector3(7.7, 11.0, -53.8), Vector3(7.8, 13.0, -53.7)):
		n.get_parent().remove_child(n)
		n.free()
	var sh: Color = BO.STONE.darkened(0.05)
	b.box(Vector3(7.05, 12.0, -53.75), Vector3(3.1, 24.0, 4.5), sh)
	b.box(Vector3(9.3, 12.0, -55.5), Vector3(1.4, 24.0, 1.0), sh)
	b.box(Vector3(9.3, 12.0, -52.0), Vector3(1.4, 24.0, 1.0), sh)
	b.box(Vector3(9.3, (F + 2.3 + 24.0) * 0.5, -53.75), Vector3(1.4, 24.0 - F - 2.3, 2.5), sh)
	if _want_patch("bookcase_open"):
		b._room("study")
		var pn: Node3D = b.patch_begin("bookcase_open", ["VP-STUDY-1", "VP-STUDY-2"], ["cu_study_bookcase_open"])
		# the panorama layers frame the case swung out and the doorway (brief 98: x to 12.5, the free south end; the shaft's
		# depth, never seen from the room, stays out of the frame)
		pn.set_meta("frame_box", AABB(Vector3(8.9, F - 0.6, DOOR_Z0 - 0.35), Vector3(3.6, 3.2, DOOR_Z1 - DOOR_Z0 + 0.7)))
		_bookcase_open()
		b.patch_end()
	b._geo = b._geo_root


func _bookcase_open() -> void:
	# brief 98: the hidden hinges are on the NORTH post; the south end swings out into the study by 34°, so from
	# VP-STUDY-1 (south-east of the doorway) the whole opening reads past the case
	var th := 34.0
	var hinge := Vector3(10.4, F, BC.z - BC_W * 0.5)
	var bas := Basis(Vector3.UP, deg_to_rad(th))
	var c: Vector3 = hinge + bas * (BC - hinge)
	b._bookcase(c, BC_W, BC_H, 90.0 - th, 12)
	# the tower face round the doorway stays (_study cut it into pieces; only the doorway's piece is hidden)
	# the shaft: dark stone, the iron rungs down its west wall, the grease on the top rung
	b.box(Vector3(8.62, F - 1.0, -53.75), Vector3(0.04, 6.0, 2.5), Color("#3A332B"), 0.0, false)
	for zz in [-55.0, -52.5]:
		b.box(Vector3(9.3, F - 1.6, zz), Vector3(1.4, 3.4, 0.04), Color("#3A332B"), 0.0, false)
	b._omni(Vector3(9.6, F + 0.4, -53.75), LANTERN_WARM, 0.5, 2.0, false)                # Clara's lantern at the threshold
	b.box(Vector3(9.3, F - 3.2, -53.75), Vector3(1.4, 0.1, 2.5), Color("#0A0908"), 0.0, false)
	b.box(Vector3(9.3, F - 0.03, -53.75), Vector3(1.4, 0.04, 2.5), Color("#0E0C0A"), 0.0, false)          # the hole
	b.box(Vector3(9.8, F + 0.01, -53.75), Vector3(0.4, 0.02, 2.4), STUDY_SILL, 0.0, false)
	for k in 7:
		var y := F - 0.25 - k * 0.32
		b.capsule(Vector3(8.75, y, -54.0), Vector3(8.75, y, -53.5), 0.015, _mat(BO.IRON.lightened(0.2)))
	b.capsule(Vector3(8.76, F - 0.25, -53.92), Vector3(8.76, F - 0.25, -53.62), 0.02, b._mat2(GREASE, 0.15, 0.9))

const STUDY_SILL := Color("#3A2E24")
const DOOR_Z0 := -55.1                  # the doorway in the tower face behind the study bookcase (z, and its height)
const DOOR_Z1 := -52.4
const DOOR_H := 2.3


## The tower face's plaster wall cut round the doorway: north and south of it, the lintel above, the doorway's piece
## (hidden in bookcase_open). Same material and metas as the wall, so the closed state renders as before.
func _split_tower_face(m: MeshInstance3D) -> void:
	var gb: AABB = m.global_transform * m.get_aabb() if m.is_inside_tree() else m.transform * m.get_aabb()
	var mat: Material = m.material_override if m.material_override else m.mesh.surface_get_material(0)
	var parent: Node = m.get_parent()
	var lo := gb.position
	var hi := gb.end
	var pieces: Array = [
		[Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, hi.y, DOOR_Z0), false],
		[Vector3(lo.x, lo.y, DOOR_Z1), Vector3(hi.x, hi.y, hi.z), false],
		[Vector3(lo.x, F + DOOR_H, DOOR_Z0), Vector3(hi.x, hi.y, DOOR_Z1), false],
		[Vector3(lo.x, lo.y, DOOR_Z0), Vector3(hi.x, F + DOOR_H, DOOR_Z1), true]]
	for pc in pieces:
		var a: Vector3 = pc[0]
		var z: Vector3 = pc[1]
		if z.z - a.z <= 0.001 or z.y - a.y <= 0.001:
			continue
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = z - a
		mi.mesh = bm
		mi.material_override = mat
		mi.cast_shadow = m.cast_shadow
		mi.layers = m.layers
		for k in m.get_meta_list():
			var mv: Variant = m.get_meta(k)
			mi.set_meta(k, mv.duplicate() if mv is Array or mv is Dictionary else mv)
		parent.add_child(mi)
		var c := (a + z) * 0.5
		if mi.is_inside_tree():
			mi.global_position = c
		else:
			mi.position = c
		if bool(pc[2]):
			_add_list_meta(mi, "hide_for", ["state:bookcase_open"])
	parent.remove_child(m)
	m.free()


## VP-HALL-1: the clock at nine (the whole zone; values EV-ZONE10-ENTER.clock — programmer 1).
func _hall_clock() -> void:
	var hall: Node3D = b._room("hall")
	var before: Node = hall.find_child("before_clock_18_clock_19", false, false)
	if before:
		_add_list_meta(before, "hide_for", ["state:clock_09"])
	if _want_patch("clock_09"):
		var ck := Vector3(0, F, -81.25)
		b.patch_begin("clock_09", ["VP-HALL-1"], ["cu_hall_clock"])
		for hand in [[270.0, 0.11, 0.022], [0.0, 0.17, 0.014]]:
			var ha := deg_to_rad(float(hand[0]))
			var hl := float(hand[1])
			b.obox(ck + Vector3(sin(ha) * hl * 0.5, 1.98 + cos(ha) * hl * 0.5, 0.242), Vector3(float(hand[2]), hl, 0.005),
				Basis(Vector3.FORWARD, -ha), _mat(BO.INK))
		b.patch_end()
	b._geo = b._geo_root


# ================================================================== close-ups (14.4)

func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String, light: Dictionary = {}) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), light, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms)
	m.set_meta("vp", key)


func _closeups() -> void:
	var cel := ["cel"]
	var lamp := {"color": BULB, "energy": 0.45, "angle": 30.0, "ambient": 0.45}
	var lantern := {"color": LANTERN_WARM, "energy": 0.7, "angle": 28.0, "ambient": 0.35}
	# the cellar
	var fl := Vector3(-8.6, F0, -61.0)
	_cu("cu_cel_floor", fl + Vector3(1.6, 2.1, 1.9), fl + Vector3(-0.4, 0.0, -0.4), 58.0, cel, "VP-CEL-1", lamp.merged({"pos": fl + Vector3(1.0, 2.0, 1.0), "target": fl}))
	var ga := Vector3(-5.8, F0 + 1.3, -59.6)
	_cu("cu_cel_gauges", ga + Vector3(-1.5, 0.2, 0.0), ga + Vector3(0, -0.05, 0), 46.0, cel, "VP-CEL-1", lamp.merged({"pos": ga + Vector3(-1.2, 0.8, 0.4), "target": ga}))
	var rk := Vector3(-11.6, F0 + 1.15, -58.0)
	_cu("cu_cel_racks", rk + Vector3(4.2, 0.2, 0.0), rk, 64.0, cel, "VP-CEL-1", lantern.merged({"pos": rk + Vector3(2.0, 0.6, 0.5), "target": rk}))
	_cu("cu_cel_rack", Vector3(-9.6, F0 + 1.25, -58.0), Vector3(-11.6, F0 + HANDLE_Y, -58.0), 60.0, cel, "VP-CEL-1",
		lamp.merged({"pos": Vector3(-10.4, F0 + 1.8, -57.6), "target": Vector3(-11.6, F0 + 1.1, -58.0)}))
	_cu("cu_pass_threshold_w", Vector3(-11.2, F0 + 1.45, -57.7), Vector3(-13.0, F0 - 0.6, -58.0), 56.0, cel, "state:rack_open",
		lantern.merged({"pos": Vector3(-11.4, F0 + 1.2, -57.6), "target": Vector3(-12.8, F0 - 0.6, -58.0), "energy": 1.4, "angle": 40.0, "ambient": 0.25}))
	# the boiler room
	var bo := ["boil"]
	var bl := {"color": BULB, "energy": 0.5, "angle": 30.0, "ambient": 0.45}
	var ps := Vector3(PIPES.x, BF0 + PIPES.y, BZ0 + 0.08)
	_cu("cu_boil_pipes", ps + Vector3(0, -0.1, 1.75), ps, 42.0, bo, "VP-BOIL-1", bl.merged({"pos": ps + Vector3(0.4, 0.6, 1.4), "target": ps, "energy": 1.6}))
	var pn := Vector3(PANEL.x + 0.15, BF0 + PANEL.y - 0.1, BZ0 + 0.1)
	_cu("cu_boil_panel", pn + Vector3(0, 0.0, 1.95), pn, 46.0, bo, "VP-BOIL-1", bl.merged({"pos": pn + Vector3(-0.4, 0.6, 1.4), "target": pn}))
	var scc := Vector3(SCHEME.x + 0.15, BF0 + SCHEME.y - 0.05, BZ1 - 0.06)
	_cu("cu_boil_scheme", scc + Vector3(0, 0.0, -1.85), scc, 46.0, bo, "VP-BOIL-1", bl.merged({"pos": scc + Vector3(0.4, 0.6, -1.4), "target": scc}))
	var fb := Vector3(BOILER.x - 0.66, BF0 + 0.8, BOILER.y)
	_cu("cu_boil_firebox", fb + Vector3(-1.1, 0.25, 0.25), fb, 44.0, bo, "VP-BOIL-1", {"color": FIRE, "energy": 0.4, "angle": 30.0, "ambient": 0.4,
		"pos": fb + Vector3(-0.8, 0.5, 0.2), "target": fb})
	# the kitchen and the study
	var tc := Vector3(-8.75, F, -58.5)
	_cu("cu_kit_laundry", tc + Vector3(-0.2, 1.65, 1.35), tc + Vector3(-0.75, 0.6, 0.15), 44.0, ["kit", "shell"], "state:kit_laundry")
	var bk := Vector3(10.3, F + 0.35, BC.z)
	_cu("cu_study_bookcase", bk + Vector3(1.7, 0.25, 0.0), bk + Vector3(0, -0.2, 0), 50.0, ["study", "shell"], "VP-STUDY-1")
	_cu("cu_study_bookcase_open", Vector3(12.2, F + 1.55, -51.6), Vector3(9.6, F + 0.8, -54.2), 50.0, ["study", "shell"], "state:bookcase_open")
	_cu("cu_pass_threshold_e", Vector3(10.6, F + 1.5, -53.6), Vector3(9.1, F - 1.2, -53.75), 56.0, ["study", "shell"], "state:bookcase_open",
		lantern.merged({"pos": Vector3(10.3, F + 1.3, -53.4), "target": Vector3(9.2, F - 1.0, -53.75), "energy": 1.4, "angle": 40.0, "ambient": 0.25}))


# ================================================================== the bag icons (items.yaml inspect asset)

## IT-CELLAR-KEY (a big iron key), IT-FLOUR (a handful of flour on a scrap of paper), IT-FEATHER-6 (as F2–F5: a brass
## feather, six notches by the quill, a crescent moon on the vane).
func _icon_models10() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	for asset in ["item_cellar_key", "item_flour", "item_feather6"]:
		var n := Node3D.new()
		n.name = asset
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		b._geo = n
		i += 1
		var o := Vector3.ZERO
		match asset:
			"item_cellar_key":
				var iron : StandardMaterial3D = b._mat2(BO.IRON.lightened(0.35), 0.45, 0.7)
				b.box(o, Vector3(0.2, 0.016, 0.016), BO.IRON, 0.0, false).material_override = iron
				b.torus_at(o + Vector3(-0.13, 0, 0), 0.022, 0.045, iron)
				b.box(o + Vector3(0.085, 0, 0.03), Vector3(0.035, 0.016, 0.05), BO.IRON, 0.0, false).material_override = iron
				b.box(o + Vector3(0.07, 0, 0.045), Vector3(0.012, 0.016, 0.02), BO.IRON, 0.0, false).material_override = iron
			"item_flour":
				b.obox(o, Vector3(0.2, 0.003, 0.17), Basis(Vector3.UP, 0.3), b._mat2(Color("#C8B894"), 0.95, 0.1))
				var fm : StandardMaterial3D = b._mat2(Color("#F2EEE4"), 0.95, 0.1, 0.05)
				b.ellipsoid(o + Vector3(0, 0.02, 0), Vector3(0.07, 0.03, 0.06), Color("#F2EEE4")).material_override = fm
				b.ellipsoid(o + Vector3(0.05, 0.008, 0.03), Vector3(0.03, 0.01, 0.025), Color("#F2EEE4")).material_override = fm
			"item_feather6":
				var bm : StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.12)
				b.ellipsoid(o + Vector3(0, 0.004, 0), Vector3(0.025, 0.004, 0.08), BO.BRASS).material_override = bm
				for k in 6:
					b.box(o + Vector3(0, 0.008, -0.058 + k * 0.02), Vector3(0.042, 0.001, 0.004), BO.BRASS.darkened(0.35), 0.0, false)
				var moon: MeshInstance3D = b.disc(o + Vector3(0.0, 0.0095, -0.01), 0.014, 0.001, 0.0, BO.INK)
				moon.rotation_degrees = Vector3(90, 0, 0)
				var cut: MeshInstance3D = b.disc(o + Vector3(0.006, 0.0102, -0.013), 0.012, 0.001, 0.0, BO.BRASS)
				cut.rotation_degrees = Vector3(90, 0, 0)
				cut.material_override = bm
				b.box(o + Vector3(0, 0.004, 0.1), Vector3(0.004, 0.004, 0.05), BO.BRASS.darkened(0.1), 0.0, false)
	b._geo = prev
