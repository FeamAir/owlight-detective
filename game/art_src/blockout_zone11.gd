extends RefCounted
## Zone 11 blockout (slice-11-spec v0.2, 4.1–4.4, 5.1–5.5, 14.3 A1–A5, 14.4) — the secret passages under the house:
##   VP-PASS-1, the west node under the pantry: the ladder down from R2's hollow (П33, zone 10), the steep flight up to
##      the billiard room's panel (П34) with its plank back and latch, the cache niche on a padlock (PASS-04, the plate
##      «_ _ / _ _»), the crawl with the bell wire on the west wall (PASS-01) and the peephole far up it, the main
##      passage going off east; wax drips by the ladder, crumbs by the niche;
##   VP-PASS-2, the east node under the study: the iron ladder up to the shaft behind the bookcase (П32), the row of
##      periscope niches on the east wall (PASS-03: the lantern's niche L, the mirrors, the grating at the end), the
##      first fork's mark on the south wall (PASS-02) beside the steps down into the maze (PASS-05);
##   the main passage between them (z −52.5, under the yard); both nodes lit only by Clara's lantern (4.4);
##   close-ups (14.4): cu_pass_cache (+ _open), cu_pass_wire, cu_pass_peephole, cu_pass_fork (one fork, the mark as
##      variants: cu_pass_fork_<n|e|s|w|ring|arcs> and the first fork's arrow with the sign of the north
##      cu_pass_fork_first_<n|e|w>), cu_pass_valve (+ _dash: the «end» mark), cu_tower_landing, cu_bil_p34, and the
##      backdrops of the code-drawn screens cu_pass_periscope, cu_pass_marks, cu_pass_plan;
##   layers on the painted rooms (5.3): bil_p34_open (VP-BIL-1, the panel by the south wall swung out), clock_15
##      (VP-HALL-1, the clock at three); the sheet «Подвал» gets the passages (A3).
## Not in the world (5.5): no arrows, rings, arcs or dashes on the walls except the fork marks; no numbers by the niche
## but the plate; no mirrors or windows but the periscope's niches; no crumbs past the first fork.
## Hooked from blockout_house.gd _build (one line), like zone 10. Coordinates — blockout_house.gd (−z north, +x east).

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const CH := 3.2
const C := F + CH
const TI := 0.18
const F0 := F - 3.0                      # the cellar floor (zone 10)
const FP := F0 - 2.2                     # the passages' floor (4.1)
const PW := 1.0                          # passage width
const PH := 2.0                          # passage height
const WT := 0.3                          # wall thickness
# the west node (VP-PASS-1)
const WX0 := -15.0
const WX1 := -12.4
const WZ0 := -61.0
const WZ1 := -55.0
const WCR := FP + 2.2                    # its crown
const VP1 := Vector2(-14.1, -58.0)       # spec (−13.6; −58.0) is on the ladder (it lands at −13.9): 0.5 m west of it
const LAD_TOP := Vector3(-12.75, F0 + 0.1, -58.0)    # zone 10's ladder (_r2_hollow), the same here
const LAD_FOOT := Vector3(-13.9, F0 - 2.1, -58.0)
const HOLE := Vector4(-13.5, -12.4, -58.4, -57.6)    # the hole in the vault for it (x0, x1, z0, z1)
const SX := -13.63                       # the flight to П34: the billiard room's 2nd south panel (x −14.03…−13.23)
const SW := 0.8
const S_Z0 := -60.1                      # its foot (in the node: the trap's run is ~2.3 m, ~66°)
const S_Z1 := -63.0                      # its head: the panel (П34)
const S_N := 18                          # v0.4: a ship's ladder, 18 rises of ~0.29 (the 18th is the landing)
const LAND_Z := S_Z1 + 0.6               # the landing 0.6 deep before the panel
const SHAFT_Z := -60.0                   # the shaft over the trap opens in the node's vault from here north
const NICHE := Vector3(-13.7, FP + 0.4, WZ1)          # the cache niche: centre x, its sill, the south wall
const NICHE_W := 0.8
const NICHE_H := 0.6
const NICHE_D := 0.35
const SLOT := Vector3(WX0, FP + 1.5, -58.6)           # the crawl: its sill on the west wall
const LATCH_PULL := Vector3(WX0, FP + 1.3, -59.4)     # the latch's pull lever (HS-PASS-P34, ~326° from the eye)
const SLOT_W := 0.45
# the east node (VP-PASS-2)
const EX0 := 7.5
const EX1 := 10.0
const EZ0 := -56.0
const EZ1 := -51.5
const ECR := FP + 2.4
const VP2 := Vector2(8.4, -53.8)
const ELAD_X := 8.6                      # the iron ladder on the north wall, up into the shaft (П32)
const MAZE_X := Vector2(7.85, 8.55)      # the steps down into the maze, in the south wall
const MARK := Vector3(9.05, FP + 1.2, EZ1)            # the first fork's mark, on the south wall
const PERI_Y := FP + 1.4                 # the periscope's row of niches on the east wall
# the main passage: east from the west node's south-east corner, south to z −52.5, east to the east node
const MZ := -52.5
const LEG_X := Vector2(-12.4, -11.4)

const BRICK := Color("#4E3428")
const BRICK2 := Color("#44302A")
const MORTAR := Color("#8A7A68")
const FLOOR_C := Color("#3A322C")
const DARK := Color("#0E0C0A")
const SOOT := Color("#2A2420")
const OAK := Color("#4A3424")
const PLANK := Color("#6A5038")
const IRON := Color("#3A3634")
const RUST := Color("#6A4028")
const GREASE := Color("#141414")
const WAX := Color("#E8DEC4")
const CRUMB := Color("#B89060")
const BREAD := Color("#A8743E")
const CLOTH := Color("#C8BCA0")
const PAPER := Color("#EDE5CF")
const WIRE := Color("#2A2622")
const KNOB := Color("#E8E4DA")
const STONE := Color("#9A9080")
const GROOVE := Color("#1A1612")
const LANTERN := Color("#FFB868")
const DAY := Color("#F4E8C8")

var b      # the builder: blockout_house.gd
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z11_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry point

func build_house() -> void:
	_west_node()
	_main_passage()
	_east_node()
	_fork_set()
	_valve_set()
	_tower_landing()
	_viewpoints()
	_old_points()
	_closeups()
	_plan11()
	b._geo = b._geo_root


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _obj(id: String) -> void:
	b._obj = id


func _all_nodes(n: Node, acc: Array) -> Array:
	for c in n.get_children():
		acc.append(c)
		_all_nodes(c, acc)
	return acc


func _add_list_meta(n: Node, key: String, vals: Array) -> void:
	var cur: Array = n.get_meta(key, [])
	for v in vals:
		if not (v in cur):
			cur.append(v)
	n.set_meta(key, cur)


func _show_node(keys: Array) -> Node3D:
	var n := Node3D.new()
	n.set_meta("show_for", keys)
	b._geo.add_child(n)
	return n


func _r_at(eye: Vector2, p: Vector3, size_deg: float) -> float:
	return Vector2(p.x - eye.x, p.z - eye.y).length() * tan(deg_to_rad(size_deg * 0.5))


## Brick slab between two corners (axis-aligned), a little mortar tone in rows on its face is left to the painter.
func _slab(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, col: Color = BRICK, solid: bool = true) -> void:
	if x1 - x0 <= 0.001 or y1 - y0 <= 0.001 or z1 - z0 <= 0.001:
		return
	b.box(Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0), col, 0.0, solid)


## A chamfer of the vault along z (from the wall top at x_wall, y0 to x_wall + dx, y1), z0…z1.
func _chamfer_z(x_wall: float, dx: float, y0: float, y1: float, z0: float, z1: float, col: Color) -> void:
	if z1 - z0 <= 0.001:
		return
	var p0 := Vector2(x_wall, y0)
	var p1 := Vector2(x_wall + dx, y1)
	var c := (p0 + p1) * 0.5
	var ang := atan2(p1.y - p0.y, p1.x - p0.x)
	b.obox(Vector3(c.x, c.y + 0.05, (z0 + z1) * 0.5), Vector3(p0.distance_to(p1) + 0.04, 0.1, z1 - z0), Basis(Vector3.BACK, ang), _mat(col))


## The same along x (the wall at z_wall, the chamfer towards z_wall + dz).
func _chamfer_x(z_wall: float, dz: float, y0: float, y1: float, x0: float, x1: float, col: Color) -> void:
	if x1 - x0 <= 0.001:
		return
	var p0 := Vector2(z_wall, y0)
	var p1 := Vector2(z_wall + dz, y1)
	var c := (p0 + p1) * 0.5
	var ang := atan2(p1.y - p0.y, p1.x - p0.x)
	b.obox(Vector3((x0 + x1) * 0.5, c.y + 0.05, c.x), Vector3(x1 - x0, 0.1, p0.distance_to(p1) + 0.04), Basis(Vector3.RIGHT, -ang), _mat(col))


## Brick courses: thin darker strips on a wall face (reads as masonry in the lantern's light). `n` the face normal.
func _courses(origin: Vector3, along: Vector3, n: Vector3, length: float, y0: float, y1: float) -> void:
	var y := y0 + 0.16
	var k := 0
	while y < y1 - 0.05:
		var c := origin + along * (length * 0.5) + n * 0.004
		c.y = y
		var sz := Vector3(absf(along.x) * length + absf(n.x) * 0.006, 0.012, absf(along.z) * length + absf(n.z) * 0.006)
		b.box(c, sz, BRICK.darkened(0.25), 0.0, false)
		y += 0.32 + (0.02 if k % 2 == 0 else 0.0)
		k += 1


## A groove (carved stroke) on a vertical plane: origin, right and up unit vectors of the plane, its normal n; a and
## b in metres on the plane.
func _groove(o: Vector3, r: Vector3, u: Vector3, n: Vector3, a: Vector2, bb: Vector2, w: float, col: Color = GROOVE) -> void:
	var pa := o + r * a.x + u * a.y
	var pb := o + r * bb.x + u * bb.y
	var d := pb - pa
	var ln := d.length()
	if ln < 0.001:
		return
	var x := d / ln
	var y := n.cross(x)
	var m: MeshInstance3D = b.obox((pa + pb) * 0.5 + n * 0.003, Vector3(ln + w * 0.5, w, 0.006), Basis(x, y, n), _mat(col))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Clara's lantern (4.4): a warm omni at hand height by the eye, a weak fill; nothing else lights the passages.
func _lantern(eye: Vector2, toward: float) -> void:
	var a := deg_to_rad(toward)
	var p := Vector3(eye.x + sin(a) * 0.25, FP + 1.15, eye.y - cos(a) * 0.25)
	var l: OmniLight3D = b._omni(p, LANTERN, 7.0, 5.5, true)
	l.omni_attenuation = 2.0
	var f: OmniLight3D = b._omni(p + Vector3(0, 0.3, 0), LANTERN, 0.3, 9.0, false)
	f.omni_attenuation = 1.0


## A transition mark at a point (exit:<from>><to>).
func _exit(from_vp: String, to_vp: String, p: Vector3) -> void:
	b.anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


# ================================================================== A1: the west node (VP-PASS-1)

## Zone 10's shaft behind R2 (_r2_hollow: black walls round x −14.35…−12.3, z −59.2…−56.8, below F0 + 1.3) is drawn
## only for the cellar's views, but its bodies stand round VP-PASS-1's eye and would block its anchors: they go.
func _unsolid_hollow() -> void:
	var cel: Node3D = b._room("cel")
	var gone: Array = []
	for c in _all_nodes(cel, []):
		if c is StaticBody3D:
			var q: Vector3 = (c as Node3D).position
			if q.x > -14.45 and q.x < -12.9 and q.z > -59.3 and q.z < -56.7 and q.y < F0 + 1.3:
				gone.append(c)
	for c in gone:
		(c as Node).get_parent().remove_child(c)
		(c as Node).free()
	b._geo = b._geo_root

func _west_node() -> void:
	_unsolid_hollow()
	b._room("pass1")
	_obj("pass1_floor")
	_slab(WX0 - WT, WX1 + WT, FP - 0.2, FP, WZ0 - WT, WZ1 + WT, FLOOR_C)
	_obj("pass1_walls")
	var wy0 := FP
	var wy1 := WCR
	# west (x −15), the crawl's slot in it
	var s0 := SLOT.z - SLOT_W * 0.5
	var s1 := SLOT.z + SLOT_W * 0.5
	_slab(WX0 - WT, WX0, wy0, wy1, WZ0 - WT, s0)
	_slab(WX0 - WT, WX0, wy0, wy1, s1, WZ1 + WT)
	_slab(WX0 - WT, WX0, wy0, SLOT.y, s0, s1)
	# east (x −12.4): the main passage leaves at its south end (z −56…−55)
	_slab(WX1, WX1 + WT, wy0, wy1, WZ0 - WT, -56.0)
	_slab(WX1, WX1 + WT, FP + PH, wy1, -56.0, WZ1)
	# north (z −61): the flight to П34 goes up out of it
	_slab(WX0 - WT, SX - SW * 0.5, wy0, wy1, WZ0 - WT, WZ0)
	_slab(SX + SW * 0.5, WX1 + WT, wy0, wy1, WZ0 - WT, WZ0)
	# south (z −55): the cache niche in it
	var n0 := NICHE.x - NICHE_W * 0.5
	var n1 := NICHE.x + NICHE_W * 0.5
	_slab(WX0 - WT, n0, wy0, wy1, WZ1, WZ1 + WT)
	_slab(n1, WX1 + WT, wy0, wy1, WZ1, WZ1 + WT)
	_slab(n0, n1, wy0, NICHE.y, WZ1, WZ1 + WT)
	_slab(n0, n1, NICHE.y + NICHE_H, wy1, WZ1, WZ1 + WT)
	for f in [[Vector3(WX0, 0, WZ0), Vector3(0, 0, 1), Vector3(1, 0, 0), WZ1 - WZ0],
			[Vector3(WX1, 0, WZ0), Vector3(0, 0, 1), Vector3(-1, 0, 0), -56.0 - WZ0],
			[Vector3(WX0, 0, WZ1), Vector3(1, 0, 0), Vector3(0, 0, -1), n0 - WX0],
			[Vector3(n1, 0, WZ1), Vector3(1, 0, 0), Vector3(0, 0, -1), WX1 - n1]]:
		_courses(f[0], f[1], f[2], float(f[3]), FP, FP + 1.7)
	_vault_w()
	_ladder_w()
	_flight_p34()
	_niche()
	_crawl()
	_signs_w()
	_lantern(VP1, 180.0)
	_obj("")


## The vault along z: walls up to FP + 1.75, chamfers 0.45 in, the flat crown; the hole for the ladder by the east
## wall, a dark shaft above it to R2's hollow and the cellar's light falling in at its east side.
func _vault_w() -> void:
	_obj("pass1_vault")
	var sp := FP + 1.75
	var vc := BRICK.darkened(0.12)
	_chamfer_z(WX0, 0.45, sp, WCR, WZ0, SLOT.z - SLOT_W * 0.5, vc)               # the crawl goes up through it
	_chamfer_z(WX0, 0.45, sp, WCR, SLOT.z + SLOT_W * 0.5, WZ1, vc)
	_slab(WX0 - 0.3, WX0 + 0.5, sp, WCR + 0.8, SLOT.z - SLOT_W * 0.5 - 0.06, SLOT.z - SLOT_W * 0.5, SOOT, false)
	_slab(WX0 - 0.3, WX0 + 0.5, sp, WCR + 0.8, SLOT.z + SLOT_W * 0.5, SLOT.z + SLOT_W * 0.5 + 0.06, SOOT, false)
	_slab(WX0 - 0.75, WX0 + 0.5, WCR + 0.8, WCR + 0.9, SLOT.z - SLOT_W * 0.5 - 0.06, SLOT.z + SLOT_W * 0.5 + 0.06, DARK, false)
	_chamfer_z(WX1, -0.45, sp, WCR, WZ0, HOLE.z, vc)
	_chamfer_z(WX1, -0.45, sp, WCR, HOLE.w, WZ1, vc)
	var tx0 := SX - SW * 0.5
	var tx1 := SX + SW * 0.5
	_chamfer_x(WZ0, 0.45, sp, WCR, WX0, tx0, vc)                                     # the trap's shaft goes up through it
	_chamfer_x(WZ0, 0.45, sp, WCR, tx1, WX1, vc)
	_slab(WX0 + 0.4, tx0, WCR, WCR + 0.12, WZ0 + 0.4, HOLE.z, vc.darkened(0.05))
	_slab(tx1, WX1 - 0.4, WCR, WCR + 0.12, WZ0 + 0.4, HOLE.z, vc.darkened(0.05))
	_slab(tx0, tx1, WCR, WCR + 0.12, SHAFT_Z, HOLE.z, vc.darkened(0.05))
	_slab(WX0 + 0.4, WX1 - 0.4, WCR, WCR + 0.12, HOLE.w, WZ1, vc.darkened(0.05))
	_slab(WX0 + 0.4, HOLE.x, WCR, WCR + 0.12, HOLE.z, HOLE.w, vc.darkened(0.05))
	# the shaft over the hole: black sides up to F0 + 1.25 (zone 10's hollow), the sill and the doorway to the cellar
	_obj("pass1_shaft")
	var top := F0 + 1.25
	_slab(HOLE.x - 0.1, HOLE.y + 0.2, WCR, top, HOLE.z - 0.1, HOLE.z, SOOT, false)
	_slab(HOLE.x - 0.1, HOLE.y + 0.2, WCR, top, HOLE.w, HOLE.w + 0.1, SOOT, false)
	_slab(HOLE.x - 0.1, HOLE.x, WCR, top, HOLE.z, HOLE.w, SOOT, false)
	_slab(HOLE.x, HOLE.y + 0.2, top, top + 0.1, HOLE.z, HOLE.w, DARK, false)
	# the cellar beyond R2's doorway (x −12.2): its whitewash in the bulbs' light, seen up the shaft
	var g: MeshInstance3D = b.box(Vector3(-12.05, F0 + 0.62, -58.0), Vector3(0.02, 1.2, 0.8), Color("#8A7C64"), 0.0, false, 0.6)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l: OmniLight3D = b._omni(Vector3(-12.5, F0 + 0.5, -58.0), Color("#E8D8B0"), 1.2, 2.6, false)
	l.omni_attenuation = 1.5


## Zone 10's ladder from R2's hollow (the same poles and rungs) — its foot by the eye, rising east to the hole.
func _ladder_w() -> void:
	_obj("pass1_ladder")
	var wood := _mat(OAK.lightened(0.15))
	for s in [-0.25, 0.25]:
		b.capsule(LAD_TOP + Vector3(0, 0, s), LAD_FOOT + Vector3(0, 0, s), 0.025, wood)
	for k in 6:
		var t := 0.08 + k * 0.17
		var p := LAD_TOP.lerp(LAD_FOOT, t)
		b.capsule(p + Vector3(0, 0, -0.25), p + Vector3(0, 0, 0.25), 0.018, wood)
	b.capsule(Vector3(-12.88, F0 - 0.14, -58.1), Vector3(-12.88, F0 - 0.14, -57.9), 0.02, b._mat2(GREASE, 0.15, 0.9))
	# the drips of wax at its foot (obžitost', 5.1)
	_obj("pass1_wax")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1101
	for k in 9:
		var p := Vector3(LAD_FOOT.x + rng.randf_range(-0.35, 0.5), FP + 0.004, -58.0 + rng.randf_range(-0.45, 0.45))
		b.ellipsoid(p, Vector3(rng.randf_range(0.012, 0.024), 0.004, rng.randf_range(0.012, 0.024)), WAX)
	_obj("")


## The way to П34 (4.1, v0.4): a ship's ladder (~66°) north from the node up to the billiard room's floor — two oak
## strings, 17 open plank treads (rises of ~0.29, the 18th is the landing), an iron handrail on each side; at the head
## a landing 0.6 deep before the panel's plank back, the latch lever (black smear), the room's daylight round its
## edges. The trap stands in a brick shaft 0.8 wide (the panel's width) that opens in the node's vault, so its foot
## and lower treads are in VP-PASS-1's view and the head ~5 m up (cu_bil_p34).
func _flight_p34() -> void:
	_obj("pass1_flight")
	var rise := (F - FP) / S_N
	var g := (S_Z0 - LAND_Z) / (S_N - 1)
	var x0 := SX - SW * 0.5
	var x1 := SX + SW * 0.5
	var wood := _mat(OAK.lightened(0.12))
	var foot := Vector3(0, FP, S_Z0 + 0.05)
	var head := Vector3(0, F, LAND_Z)
	for sx in [x0 + 0.05, x1 - 0.05]:                                               # the strings
		var a := Vector3(sx, foot.y + 0.05, foot.z)
		var e := Vector3(sx, head.y + 0.05, head.z)
		var d := (e - a).normalized()
		b.obox((a + e) * 0.5, Vector3(0.06, 0.2, a.distance_to(e)), Basis(Vector3(1, 0, 0), d.cross(Vector3(1, 0, 0)), d), wood)
	for k in range(1, S_N):                                                         # the treads, open between
		var zc := S_Z0 - (k - 0.5) * g
		b.box(Vector3(SX, FP + k * rise - 0.02, zc), Vector3(SW - 0.16, 0.04, 0.17), PLANK.darkened(0.06 * (k % 2)), 0.0, false)
	_slab(x0 - WT, x1 + WT, FP - 0.2, FP, S_Z1 - 0.1, WZ0 - WT, FLOOR_C)                 # the floor under the trap
	# the landing: a brick mass under it, an oak deck
	_slab(x0, x1, FP, F - 0.04, S_Z1 - 0.05, LAND_Z, BRICK2)
	b.box(Vector3(SX, F - 0.02, (S_Z1 + LAND_Z) * 0.5), Vector3(SW, 0.04, LAND_Z - S_Z1), OAK, 0.0, false)
	_slab(x1, x1 + 0.2, F, F + 2.0, S_Z1 - 0.05, S_Z1 + 0.15, BRICK2)                                         # the jamb
	# the shaft: its sides from the node's vault spring up, the far wall over the node, a flat soffit at F + 2.4
	for xs in [[x0 - WT, x0], [x1, x1 + WT]]:
		_slab(float(xs[0]), float(xs[1]), FP, F + 2.4, S_Z1 - 0.1, WZ0, BRICK)
		_slab(float(xs[0]), float(xs[1]), WCR, F + 2.4, WZ0, SHAFT_Z, BRICK)
	_slab(x0 - WT, x1 + WT, WCR, F + 2.4, SHAFT_Z, SHAFT_Z + 0.2, BRICK.darkened(0.1))
	_slab(x0 - 0.1, x1 + 0.1, F + 2.4, F + 2.55, S_Z1 - 0.15, SHAFT_Z + 0.2, BRICK.darkened(0.15))
	_slab(x0 - 0.1, x1 + 0.1, F + 2.0, F + 2.4, S_Z1 - 0.15, S_Z1 + 0.05, BRICK.darkened(0.15))               # the lintel
	# the handrails, iron, both sides: posts at the foot and at the landing
	var im := _mat(IRON.lightened(0.12))
	for sx in [x0 + 0.05, x1 - 0.05]:
		var hp0 := Vector3(sx, FP + 0.95, S_Z0 + 0.05)
		var hp1 := Vector3(sx, F + 0.95, LAND_Z)
		b.capsule(hp0, hp1, 0.016, im)
		b.capsule(Vector3(sx, FP + 0.05, S_Z0 + 0.05), hp0, 0.014, im)
		b.capsule(Vector3(sx, F + 0.05, LAND_Z - 0.3), Vector3(sx, F + 0.95, LAND_Z - 0.3), 0.014, im)
		b.capsule(hp1, Vector3(sx, F + 0.95, LAND_Z - 0.3), 0.016, im)
	_p34_back()
	_latch_pull()


## The latch's pull (HS-PASS-P34 at ~326°, spec v0.3 5.1: apart from the exit up the flight): an iron lever on the west
## wall by the flight's foot, its rod up the wall and along the flight's west side to the latch at the head.
func _latch_pull() -> void:
	_obj("pass1_latch_pull")
	var im := _mat(IRON.lightened(0.1))
	var lv := LATCH_PULL
	b.box(lv + Vector3(0.02, 0.0, 0.0), Vector3(0.04, 0.16, 0.1), IRON)                                  # its bracket
	b.capsule(lv + Vector3(0.05, 0.0, 0.0), lv + Vector3(0.12, -0.2, 0.0), 0.014, im)                     # the lever
	b.ellipsoid(lv + Vector3(0.12, -0.21, 0.0), Vector3(0.025, 0.025, 0.025), Color("#5A4A3A"))
	b.capsule(lv + Vector3(0.06, -0.16, 0.0), lv + Vector3(0.11, -0.2, 0.0), 0.017, b._mat2(GREASE, 0.15, 0.9))
	var r0 := lv + Vector3(0.03, 0.08, 0.0)
	var r1 := Vector3(WX0 + 0.03, FP + 1.7, lv.z)
	var r2 := Vector3(SX - SW * 0.5 + 0.03, WCR - 0.05, WZ0 + 0.02)
	var r3 := Vector3(SX - SW * 0.5 + 0.03, F + 1.05, S_Z1 + 0.12)
	for seg in [[r0, r1], [r1, r2], [r2, r3]]:
		b.capsule(seg[0], seg[1], 0.006, im)
	_obj("")


## П34 from the passage: the back of the billiard room's panel — planks and two battens, the latch's lever on the east
## (the hinge is west), its smear of black grease (5.4); the room's daylight through the gaps.
func _p34_back() -> void:
	_obj("pass1_p34")
	var z := S_Z1 + 0.02
	var x0 := SX - SW * 0.5 + 0.02
	var x1 := SX + SW * 0.5 - 0.02
	var crack: MeshInstance3D
	for k in 2:                                                                      # the light round the panel
		crack = b.box(Vector3([x0 - 0.006, x1 + 0.006][k], F + 1.0, z - 0.02), Vector3(0.008, 1.98, 0.01), DAY, 0.0, false, 4.0)
		crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crack = b.box(Vector3(SX, F + 2.0, z - 0.02), Vector3(SW - 0.02, 0.008, 0.01), DAY, 0.0, false, 4.0)
	crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 4:                                                                      # planks
		var w := (x1 - x0) / 4.0
		b.box(Vector3(x0 + (k + 0.5) * w, F + 1.0, z), Vector3(w - 0.01, 1.98, 0.03), PLANK.darkened(0.04 * (k % 2)), 0.0, false)
	for yy in [F + 0.45, F + 1.6]:                                                   # battens
		b.box(Vector3(SX, yy, z + 0.03), Vector3(x1 - x0, 0.12, 0.03), PLANK.darkened(0.15), 0.0, false)
	b.box(Vector3(SX, F + 1.0, z + 0.03), Vector3(0.1, 1.15, 0.03), PLANK.darkened(0.15), 0.0, false)     # the brace
	# the latch: a keeper on the jamb, the bar across, the lever turned down
	var lp := Vector3(x1 - 0.12, F + 1.05, z + 0.06)
	b.box(lp + Vector3(0.1, 0, 0), Vector3(0.05, 0.1, 0.04), IRON)                                    # keeper
	b.box(lp + Vector3(-0.05, 0, 0.0), Vector3(0.26, 0.03, 0.02), IRON.lightened(0.1), 0.0, false)    # bar
	b.capsule(lp + Vector3(-0.08, 0, 0.02), lp + Vector3(-0.08, -0.16, 0.04), 0.012, _mat(IRON.lightened(0.1)))   # lever
	b.capsule(lp + Vector3(-0.08, -0.12, 0.045), lp + Vector3(-0.08, -0.17, 0.05), 0.016, b._mat2(GREASE, 0.15, 0.9))


## PASS-04's cache (6.1): the niche in the south wall, a small plank door on a hasp and a combination padlock of four
## wheels; on its brass plate «_ _ / _ _» (four places and a slash, 5.4); crumbs on the sill and below. Open
## (cu_pass_cache_open): the door swung west, inside the bread in a cloth and the scrap of a plan with a black smear.
func _niche() -> void:
	_obj("pass1_niche")
	var n0 := NICHE.x - NICHE_W * 0.5
	var n1 := NICHE.x + NICHE_W * 0.5
	var y0 := NICHE.y
	var y1 := NICHE.y + NICHE_H
	var zb := WZ1 + NICHE_D
	_slab(n0, n1, y0 - 0.05, y0, WZ1 - 0.04, zb, STONE.darkened(0.3))               # the sill (proud of the wall)
	_slab(n0, n1, y0, y1, zb, zb + 0.08, BRICK2.darkened(0.2))
	_slab(n0 - 0.08, n0, y0, y1, WZ1, zb, BRICK2.darkened(0.15))
	_slab(n1, n1 + 0.08, y0, y1, WZ1, zb, BRICK2.darkened(0.15))
	_slab(n0, n1, y1, y1 + 0.08, WZ1, zb, BRICK2.darkened(0.25))
	var closed := Node3D.new()
	closed.set_meta("hide_for", ["state:cache_open"])
	b._geo.add_child(closed)
	var prev: Node3D = b._geo
	b._geo = closed
	_niche_door(0.0)
	b._geo = prev
	var opened := _show_node(["state:cache_open"])
	b._geo = opened
	_niche_door(105.0)
	_obj("pass1_cache_inside")
	var cl := Vector3(NICHE.x - 0.12, y0 + 0.02, WZ1 + 0.18)
	b.box(cl, Vector3(0.36, 0.02, 0.26), CLOTH, 0.0, false)
	b.ellipsoid(cl + Vector3(0, 0.08, 0), Vector3(0.14, 0.07, 0.09), BREAD)
	b.ellipsoid(cl + Vector3(0.1, 0.05, 0.05), Vector3(0.07, 0.045, 0.06), BREAD.darkened(0.1))
	var sp := Vector3(NICHE.x + 0.2, y0 + 0.006, WZ1 + 0.16)
	b.obox(sp, Vector3(0.16, 0.003, 0.12), Basis(Vector3.UP, 0.3), b._mat2(PAPER, 0.95, 0.1, 0.1))
	for k in 3:
		b.obox(sp + Vector3(-0.03 + k * 0.03, 0.003, -0.02 + k * 0.015), Vector3(0.07, 0.001, 0.004), Basis(Vector3.UP, 0.3 + k * 0.4), _mat(Color("#5A6A8A")))
	b.obox(sp + Vector3(0.05, 0.004, 0.035), Vector3(0.04, 0.001, 0.025), Basis(Vector3.UP, 0.8), b._mat2(GREASE, 0.15, 0.9))
	b._geo = prev
	# crumbs on the sill and the floor below (only here — 5.5)
	_obj("pass1_crumbs")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1104
	for k in 14:
		var onsill := k < 5
		var p := Vector3(NICHE.x + rng.randf_range(-0.3, 0.3), (y0 + 0.004) if onsill else (FP + 0.004),
			(WZ1 - rng.randf_range(0.0, 0.035)) if onsill else (WZ1 - rng.randf_range(0.05, 0.45)))
		b.box(p, Vector3(0.012, 0.008, 0.01), CRUMB, rng.randf_range(0, 90), false)
	_obj("")


func _niche_door(ang: float) -> void:
	var n0 := NICHE.x - NICHE_W * 0.5 + 0.03
	var w := NICHE_W - 0.06
	var h := NICHE_H - 0.04
	var root := Node3D.new()
	root.position = Vector3(n0, NICHE.y + 0.02, WZ1 - 0.02)
	root.rotation.y = deg_to_rad(-ang) if ang > 0.0 else 0.0
	b._geo.add_child(root)
	for k in 3:
		b.obox(Vector3((k + 0.5) * w / 3.0, h * 0.5, 0.0), Vector3(w / 3.0 - 0.008, h, 0.025), Basis.IDENTITY, _mat(PLANK.darkened(0.05 * k)), root)
	b.obox(Vector3(w * 0.5, h * 0.25, -0.018), Vector3(w, 0.06, 0.012), Basis.IDENTITY, _mat(PLANK.darkened(0.2)), root)
	b.obox(Vector3(w * 0.5, h * 0.75, -0.018), Vector3(w, 0.06, 0.012), Basis.IDENTITY, _mat(PLANK.darkened(0.2)), root)
	# the hasp and the staple on the east edge, the padlock in it (closed only)
	b.obox(Vector3(w - 0.06, h * 0.5, -0.022), Vector3(0.14, 0.035, 0.008), Basis.IDENTITY, _mat(IRON), root)
	if ang == 0.0:
		var lk := Vector3(NICHE.x + NICHE_W * 0.5 - 0.1, NICHE.y + 0.02 + h * 0.5 - 0.1, WZ1 - 0.065)
		var brass: StandardMaterial3D = b._mat2(BO.BRASS, 0.35, 0.75, 0.08)
		b.capsule(lk + Vector3(-0.025, 0.07, 0.01), lk + Vector3(0.025, 0.07, 0.01), 0.008, _mat(IRON.lightened(0.2)))   # shackle
		for sx in [-0.025, 0.025]:
			b.capsule(lk + Vector3(sx, 0.04, 0.01), lk + Vector3(sx, 0.07, 0.01), 0.008, _mat(IRON.lightened(0.2)))
		b.obox(lk, Vector3(0.09, 0.075, 0.03), Basis.IDENTITY, brass)                                 # the body
		for k in 4:                                                                                    # four wheels
			b.cyl(lk + Vector3(-0.03 + k * 0.02, -0.055, 0.0), 0.009, 0.012, Color("#8A7A50"), false, 10)
		# the plate «_ _ / _ _» on the body's face
		var o := lk + Vector3(0, 0.01, -0.016)
		for k in 4:
			var xx: float = [-0.03, -0.015, 0.015, 0.03][k]
			_groove(o, Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1), Vector2(xx - 0.005, -0.008), Vector2(xx + 0.005, -0.008), 0.0025)
		_groove(o, Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1), Vector2(-0.004, -0.01), Vector2(0.004, 0.012), 0.0025)
	else:
		# the open padlock hangs from the staple on the wall's edge
		var lk2 := Vector3(NICHE.x + NICHE_W * 0.5 + 0.04, NICHE.y + h * 0.5 - 0.12, WZ1 - 0.04)
		b.obox(lk2, Vector3(0.09, 0.075, 0.03), Basis(Vector3.UP, 0.4), b._mat2(BO.BRASS, 0.35, 0.75, 0.08))
		b.capsule(lk2 + Vector3(-0.02, 0.04, 0), lk2 + Vector3(-0.02, 0.1, 0), 0.008, _mat(IRON.lightened(0.2)))


## PASS-01 (6.2, 5.4): the crawl's slot in the west wall, going up into the dark (a faint spot of the peephole far up);
## the bell wire («Гостиная», zone 2's colour and knobs) along the wall into it; a fresh twist on it with a branch down
## and the branch's torn end bent by a tug.
func _crawl() -> void:
	_obj("pass1_crawl")
	var s0 := SLOT.z - SLOT_W * 0.5
	var s1 := SLOT.z + SLOT_W * 0.5
	_slab(WX0 - 0.7, WX0 - 0.6, SLOT.y, WCR + 0.8, s0, s1, DARK, false)
	_slab(WX0 - 0.7, WX0, SLOT.y - 0.04, SLOT.y, s0, s1, STONE.darkened(0.35))
	_slab(WX0 - 0.7, WX0, SLOT.y, WCR + 0.8, s0 - 0.06, s0, SOOT, false)
	_slab(WX0 - 0.7, WX0, SLOT.y, WCR + 0.8, s1, s1 + 0.06, SOOT, false)
	_slab(WX0 - 0.7, WX0 - 0.2, WCR + 0.8, WCR + 0.9, s0, s1, DARK, false)
	var pk: MeshInstance3D = b.disc(Vector3(WX0 - 0.58, FP + 1.95, SLOT.z), 0.016, 0.004, 90.0, DAY, 4.0)   # the peephole's light
	pk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_obj("pass1_wire")
	var wm := _mat(WIRE)
	var xw := WX0 + 0.02
	var wy := FP + 1.65
	var a0 := Vector3(xw, WCR - 0.25, -57.35)                        # down from the vault (from the cellar's wall)
	var a1 := Vector3(xw, wy, -57.35)
	var a2 := Vector3(xw, wy, s1 - 0.08)
	var a3 := Vector3(xw - 0.05, SLOT.y + 0.03, SLOT.z + 0.05)
	var a4 := Vector3(xw - 0.4, SLOT.y + 0.55, SLOT.z)
	for seg in [[a0, a1], [a1, a2], [a2, a3], [a3, a4]]:
		b.capsule(seg[0], seg[1], 0.009, wm)
	for p in [a0.lerp(a1, 0.5), a1.lerp(a2, 0.2), a1.lerp(a2, 0.8)]:
		var kn: MeshInstance3D = b.cyl(p + Vector3(0, -0.012, 0), 0.016, 0.024, KNOB, false, 8)
		kn.rotation.z = deg_to_rad(90)
	var tw := Vector3(xw + 0.005, wy, -57.97)                        # the twist (cu_pass_wire 0.42, 0.55)
	for k in 4:
		b.capsule(tw + Vector3(0.004, -0.004 + k * 0.0, 0.012 * k - 0.018), tw + Vector3(0.004, 0.004, 0.012 * k - 0.012), 0.006, _mat(Color("#8A6A40")))
	var br := tw + Vector3(0.01, -0.42, 0.03)
	b.capsule(tw, br, 0.007, wm)
	var torn := br + Vector3(0.07, -0.05, 0.06)                      # bent by the tug, the copper bright at its end
	b.capsule(br, torn, 0.007, wm)
	b.capsule(torn, torn + Vector3(0.012, -0.004, 0.01), 0.004, b._mat2(Color("#C87A44"), 0.3, 0.8, 0.2))
	_obj("")


## Only the fork marks carry signs (5.5): none here. The grease on the latch, the wax, the crumbs are obžitost'.
func _signs_w() -> void:
	pass


# ================================================================== the main passage (west → east, z −52.5)

func _main_passage() -> void:
	b._room("passmain")
	_obj("passmain")
	var y1 := FP + PH
	var lx0 := LEG_X.x
	var lx1 := LEG_X.y
	# the leg: east out of the west node (z −56…−55), south to the passage
	_slab(lx0, lx1, FP - 0.2, FP, -56.0, MZ + 0.5, FLOOR_C)
	_slab(lx0 - WT, lx0, FP, y1, WZ1, MZ + 0.5 + WT, BRICK)                    # its west wall (south of the node)
	_slab(lx1, lx1 + WT, FP, y1, -56.0 - WT, MZ - 0.5, BRICK)                 # its east wall
	_slab(lx0, lx1 + WT, FP, y1, -56.0 - WT, -56.0, BRICK)                    # its north end
	_slab(lx0 - WT, lx1, y1, y1 + 0.15, -56.0, MZ + 0.5, BRICK.darkened(0.15))
	# the passage
	_slab(lx1, EX0, FP - 0.2, FP, MZ - 0.5, MZ + 0.5, FLOOR_C)
	_slab(lx1, EX0, FP, y1, MZ - 0.5 - WT, MZ - 0.5, BRICK)
	_slab(lx0 - WT, EX0, FP, y1, MZ + 0.5, MZ + 0.5 + WT, BRICK)
	_slab(lx1, EX0, y1, y1 + 0.15, MZ - 0.5, MZ + 0.5, BRICK.darkened(0.15))
	for xs in [[lx1, EX0]]:
		_courses(Vector3(float(xs[0]), 0, MZ - 0.5), Vector3(1, 0, 0), Vector3(0, 0, 1), float(xs[1]) - float(xs[0]), FP, y1 - 0.2)
		_courses(Vector3(float(xs[0]), 0, MZ + 0.5), Vector3(1, 0, 0), Vector3(0, 0, -1), float(xs[1]) - float(xs[0]), FP, y1 - 0.2)
	_courses(Vector3(lx1, 0, -56.0), Vector3(0, 0, 1), Vector3(-1, 0, 0), 3.0, FP, y1 - 0.2)
	_obj("")


# ================================================================== A2: the east node (VP-PASS-2)

func _east_node() -> void:
	b._room("pass2")
	_obj("pass2_floor")
	_slab(EX0 - WT, EX1 + WT, FP - 0.2, FP, EZ0 - WT, EZ1 + WT, FLOOR_C)
	_obj("pass2_walls")
	var y1 := ECR
	_slab(EX0 - WT, EX0, FP, y1, EZ0 - WT, MZ - 0.5)                          # west, the main passage in it
	_slab(EX0 - WT, EX0, FP, y1, MZ + 0.5, EZ1 + WT)
	_slab(EX0 - WT, EX0, FP + PH, y1, MZ - 0.5, MZ + 0.5)
	_slab(EX1, EX1 + WT, FP, y1, EZ0 - WT, EZ1 + WT)                          # east (the periscope's niches)
	_slab(EX0 - WT, EX1 + WT, FP, y1, EZ0 - WT, EZ0)                          # north (the ladder)
	_slab(EX0 - WT, MAZE_X.x, FP, y1, EZ1, EZ1 + WT)                          # south, the steps down in it
	_slab(MAZE_X.y, EX1 + WT, FP, y1, EZ1, EZ1 + WT)
	_slab(MAZE_X.x, MAZE_X.y, FP + 1.9, y1, EZ1, EZ1 + WT)
	_courses(Vector3(EX0, 0, EZ0), Vector3(0, 0, 1), Vector3(1, 0, 0), MZ - 0.5 - EZ0, FP, FP + 1.8)
	_courses(Vector3(EX1, 0, EZ0), Vector3(0, 0, 1), Vector3(-1, 0, 0), EZ1 - EZ0, FP, FP + 1.15)
	_courses(Vector3(EX0, 0, EZ0), Vector3(1, 0, 0), Vector3(0, 0, 1), EX1 - EX0, FP, FP + 1.8)
	_courses(Vector3(MAZE_X.y, 0, EZ1), Vector3(1, 0, 0), Vector3(0, 0, -1), EX1 - MAZE_X.y, FP, FP + 1.0)
	_courses(Vector3(EX0, 0, EZ1), Vector3(1, 0, 0), Vector3(0, 0, -1), MAZE_X.x - EX0, FP, FP + 1.8)
	# the vault: along z, the ladder's shaft through it at the north-west
	_obj("pass2_vault")
	var sp := FP + 1.9
	var vc := BRICK.darkened(0.12)
	var hx0 := ELAD_X - 0.45                                                   # the hatch over the lower ladder (v0.4)
	var hx1 := ELAD_X + 0.45
	var hz1 := EZ0 + 0.8
	_chamfer_z(EX0, 0.45, sp, ECR, EZ0, EZ1, vc)
	_chamfer_z(EX1, -0.45, sp, ECR, EZ0, EZ1, vc)
	_chamfer_x(EZ1, -0.45, sp, ECR, EX0, EX1, vc)
	_slab(EX0 + 0.4, EX1 - 0.4, ECR, ECR + 0.12, hz1, EZ1 - 0.4, vc.darkened(0.05))
	_slab(EX0 + 0.4, hx0, ECR, ECR + 0.12, EZ0, hz1, vc.darkened(0.05))
	_slab(hx1, EX1 - 0.4, ECR, ECR + 0.12, EZ0, hz1, vc.darkened(0.05))
	_hatch(hx0, hx1, hz1)
	_ladder_e()
	_periscope()
	_maze_steps()
	_first_mark(MARK, Vector3(-1, 0, 0), "")
	_lantern(VP2, 90.0)
	_obj("")


## The hatch in the node's vault (v0.4, 4.1): an oak frame round a 0.9 × 0.8 opening, the leaf swung up against the
## north side, dark above — the hidden landing at ~F − 2.5 (ECR + 0.3) is not seen from the node; from it zone 10's
## rungs go on up the shaft's west wall to the study (frozen, not here).
func _hatch(x0: float, x1: float, z1: float) -> void:
	_obj("pass2_hatch")
	var z0 := EZ0
	var fr := OAK.darkened(0.1)
	b.box(Vector3((x0 + x1) * 0.5, ECR - 0.03, z1 - 0.04), Vector3(x1 - x0 + 0.1, 0.1, 0.08), fr, 0.0, false)
	for xx in [x0 + 0.04, x1 - 0.04]:
		b.box(Vector3(xx, ECR - 0.03, (z0 + z1) * 0.5), Vector3(0.08, 0.1, z1 - z0), fr, 0.0, false)
	# the leaf, up on its hinges at the south edge, leaning north into the dark; two iron straps
	var root := Node3D.new()
	root.position = Vector3((x0 + x1) * 0.5, ECR + 0.1, z1 - 0.05)
	root.rotation.x = deg_to_rad(80)
	b._geo.add_child(root)
	b.obox(Vector3(0, 0, -0.38), Vector3(x1 - x0 - 0.1, 0.04, 0.76), Basis.IDENTITY, _mat(PLANK.darkened(0.2)), root)
	for sx in [-0.25, 0.25]:
		b.obox(Vector3(sx, -0.025, -0.3), Vector3(0.05, 0.01, 0.6), Basis.IDENTITY, _mat(IRON), root)
	# the landing's dark box over it
	var top := ECR + 1.3
	_slab(x0 - 0.1, x0, ECR - 0.05, top, z0, z1, SOOT, false)
	_slab(x1, x1 + 0.1, ECR - 0.05, top, z0, z1, SOOT, false)
	_slab(x0, x1, ECR - 0.05, top, z1, z1 + 0.1, SOOT, false)
	_slab(x0 - 0.1, x1 + 0.1, ECR - 0.05, top, z0 - 0.12, z0 - 0.02, SOOT, false)        # in the north wall's thickness
	_slab(x0 - 0.1, x1 + 0.1, top, top + 0.1, z0, z1 + 0.1, DARK, false)
	_obj("")


## The lower flight (v0.4, 4.1): an iron ladder on the node's north wall, 9 rungs of 0.3 from the floor up through the
## hatch to the hidden landing (F − 2.5); its rails go on 0.9 over the landing to hold on.
func _ladder_e() -> void:
	_obj("pass2_ladder")
	var im := _mat(IRON.lightened(0.15))
	var z := EZ0 + 0.12
	var land := ECR + 0.3
	for sx in [-0.24, 0.24]:
		b.capsule(Vector3(ELAD_X + sx, FP, z), Vector3(ELAD_X + sx, land + 0.9, z), 0.016, im)
		for yy in [FP + 0.6, ECR - 0.2]:
			b.capsule(Vector3(ELAD_X + sx, yy, z), Vector3(ELAD_X + sx, yy, EZ0), 0.01, im)
	var rise := (land - FP) / 9.0
	for k in 9:
		var y := FP + (k + 1) * rise
		b.capsule(Vector3(ELAD_X - 0.24, y, z), Vector3(ELAD_X + 0.24, y, z), 0.012, im)
	b.capsule(Vector3(ELAD_X - 0.12, FP + 1.32, z + 0.01), Vector3(ELAD_X + 0.08, FP + 1.32, z + 0.01), 0.015, b._mat2(GREASE, 0.15, 0.9))
	_obj("")


## PASS-03 (6.3): on the east wall at 1.4 a row of small openings on a stone sill — the lantern's niche L (larger),
## four niches with a mirror's bright edge set slantwise in each, the iron grating at the south end; no other mirror
## or window in the passages (5.5). The beam's plan is the screen's (code, values).
func _periscope() -> void:
	_obj("pass2_periscope")
	var x := EX1 - 0.004
	var y := PERI_Y
	_slab(EX1 - 0.07, EX1, y - 0.2, y - 0.16, -54.6, -52.95, STONE.darkened(0.2))     # the sill
	var cells := [[-54.38, 0.24, 0.28, "L"], [-54.08, 0.14, 0.2, "M"], [-53.85, 0.14, 0.2, "M"],
			[-53.62, 0.14, 0.2, "M"], [-53.39, 0.14, 0.2, "M"], [-53.12, 0.2, 0.24, "G"]]
	for c in cells:
		var zc := float(c[0])
		var w := float(c[1])
		var h := float(c[2])
		b.box(Vector3(x, y - 0.16 + h * 0.5, zc), Vector3(0.008, h, w), DARK, 0.0, false)
		_slab(EX1 - 0.05, EX1 - 0.004, y - 0.16 + h, y - 0.12 + h, zc - w * 0.5 - 0.02, zc + w * 0.5 + 0.02, STONE.darkened(0.3), false)
		match str(c[3]):
			"M":                                                                        # the mirror's edge, slant
				var g: MeshInstance3D = b.obox(Vector3(x - 0.004, y - 0.16 + h * 0.5, zc), Vector3(0.004, h * 0.8, 0.012),
					Basis(Vector3.UP, deg_to_rad(45)), b._mat2(Color("#D8DCE0"), 0.05, 1.0, 0.5))
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"G":                                                                        # the grating
				for k in 4:
					b.capsule(Vector3(x - 0.01, y - 0.15, zc - w * 0.5 + (k + 0.5) * w / 4.0), Vector3(x - 0.01, y - 0.17 + h, zc - w * 0.5 + (k + 0.5) * w / 4.0), 0.007, _mat(IRON.lightened(0.1)))
				b.capsule(Vector3(x - 0.012, y - 0.16 + h * 0.5, zc - w * 0.5), Vector3(x - 0.012, y - 0.16 + h * 0.5, zc + w * 0.5), 0.007, _mat(IRON.lightened(0.1)))
			"L":                                                                        # soot over the lantern's niche
				b.box(Vector3(x - 0.002, y - 0.08 + h, zc), Vector3(0.006, 0.12, w * 0.8), SOOT, 0.0, false)
	_obj("")


## The steps down into the maze (PASS-05): in the south wall, 10 steps down south into the dark.
func _maze_steps() -> void:
	_obj("pass2_maze_steps")
	var x0 := MAZE_X.x
	var x1 := MAZE_X.y
	var rise := 0.2
	var tread := 0.26
	for k in 10:
		var z0 := EZ1 + k * tread
		var top := FP - (k + 1) * rise
		_slab(x0, x1, top - 0.2, top, z0, z0 + tread + 0.01, BRICK2.darkened(0.04 * (k % 2)))
	for xs in [[x0 - WT, x0], [x1, x1 + WT]]:
		_slab(float(xs[0]), float(xs[1]), FP - 2.4, FP + 1.9, EZ1, EZ1 + 10 * tread + 0.3, BRICK)
	var a := Vector3((x0 + x1) * 0.5, FP + 1.9, EZ1)
	var e := Vector3((x0 + x1) * 0.5, FP + 1.9 - 10 * rise, EZ1 + 10 * tread)
	var d := (e - a).normalized()
	b.obox((a + e) * 0.5 + Vector3(0, 0.06, 0), Vector3(x1 - x0 + 0.2, 0.12, a.distance_to(e) + 0.2), Basis(Vector3(1, 0, 0), d.cross(Vector3(1, 0, 0)), d), _mat(BRICK.darkened(0.15)))
	_slab(x0 - 0.1, x1 + 0.1, FP - 2.6, FP + 0.2, EZ1 + 10 * tread + 0.2, EZ1 + 10 * tread + 0.35, DARK, false)
	_slab(7.1, 9.3, FP - 3.2, FP + 2.6, EZ1 + 3.2, EZ1 + 3.3, DARK, false)           # a dark shell round it all
	_slab(7.1, 9.3, FP - 3.3, FP - 3.2, EZ1, EZ1 + 3.3, DARK, false)
	_slab(7.1, 7.2, FP - 3.2, FP + 2.6, EZ1 + 0.3, EZ1 + 3.3, DARK, false)
	_slab(9.2, 9.3, FP - 3.2, FP + 2.6, EZ1 + 0.3, EZ1 + 3.3, DARK, false)
	_slab(7.1, 9.3, FP + 2.6, FP + 2.7, EZ1 + 0.3, EZ1 + 3.3, DARK, false)
	_slab(x0 - 0.1, x1 + 0.1, FP - 2.4, FP - 2.2, EZ1 + 6 * tread, EZ1 + 10 * tread + 0.3, DARK, false)
	_obj("")


## The first fork's mark on a wall (6.4): a smoothed stone tablet with the sign of the north (a four-pointed star of the
## compass rose, its north ray blackened, no letter, no ring) and the arrow beside it. `glyph`: "" — the arrow left
## undefined (a worn, chiselled patch: the panorama does not fix its direction, the values do — test W, release E, v0.4);
## n / e / s / w — the arrow (up the tablet = north). `n` — the wall's normal (towards the viewer).
func _first_mark(p: Vector3, r: Vector3, glyph: String) -> void:
	_obj("pass_mark")
	var n := r.cross(Vector3.UP)                 # out of the wall, towards the viewer
	b.obox(p + n * 0.01, Vector3(0.42, 0.3, 0.02), Basis(r, Vector3.UP, n), _mat(STONE))
	var o := p + n * 0.02
	_north_sign(o + r * -0.12, r, n)
	if glyph == "":
		# 5.2 (v0.4): strokes that add up to no direction — all of one length, apart (no point where two meet), at
		# angles spread evenly, scattered on a 3 × 3 grid
		var angs := [20.0, 140.0, 80.0, 160.0, 50.0, 110.0, 0.0, 130.0, 70.0]
		for k in 9:
			var c := Vector2(0.03 + (k % 3) * 0.045, -0.06 + int(k / 3.0) * 0.06)
			var d := Vector2(cos(deg_to_rad(float(angs[k]))), sin(deg_to_rad(float(angs[k])))) * 0.014
			_groove(o, r, Vector3.UP, n, c - d, c + d, 0.006, STONE.darkened(0.35))
	else:
		_arrow(o + r * 0.07, r, n, glyph)
	_obj("")


## The sign of the north: a small four-pointed star; the north ray filled black, the others in outline.
func _north_sign(o: Vector3, r: Vector3, n: Vector3) -> void:
	var u := Vector3.UP
	var L := 0.06
	var s := 0.016
	for k in 4:
		var ang := k * PI * 0.5
		var dir := Vector2(sin(ang), cos(ang))                     # k 0 — up (north), 1 — right (east)…
		var side := Vector2(dir.y, -dir.x)
		var tip := dir * L
		var l := side * s
		var rr := -side * s
		if k == 0:
			for t in 5:
				var f := t / 4.0
				_groove(o, r, u, n, l * (1.0 - f) + rr * f, tip, 0.006, GREASE)
		else:
			_groove(o, r, u, n, l, tip, 0.004)
			_groove(o, r, u, n, rr, tip, 0.004)
	b.disc(o + n * 0.004, 0.006, 0.004, rad_to_deg(atan2(n.x, -n.z)), GROOVE)


## An arrow carved on a wall plane at o: "n" up, "e" right, "s" down, "w" left (a map's convention).
func _arrow(o: Vector3, r: Vector3, n: Vector3, dir: String) -> void:
	var v := {"n": Vector2(0, 1), "e": Vector2(1, 0), "s": Vector2(0, -1), "w": Vector2(-1, 0)}[dir] as Vector2
	var tip := v * 0.075
	var tail := -v * 0.075
	_groove(o, r, Vector3.UP, n, tail, tip, 0.014)
	for sgn in [-1.0, 1.0]:
		var bk := tip - v.rotated(sgn * deg_to_rad(35)) * 0.055
		_groove(o, r, Vector3.UP, n, tip, bk, 0.012)


## The legend's symbols (CL-HALL-DIAL): «0» a ring (no dot, no second ring), «repeat» two arcs, «end» a dash.
func _symbol(o: Vector3, r: Vector3, n: Vector3, sym: String) -> void:
	var u := Vector3.UP
	match sym:
		"ring":
			for k in 20:
				var a0 := k * TAU / 20.0
				var a1 := (k + 1) * TAU / 20.0
				_groove(o, r, u, n, Vector2(cos(a0), sin(a0)) * 0.06, Vector2(cos(a1), sin(a1)) * 0.06, 0.012)
		"arcs":
			for row in [0.035, -0.035]:
				for k in 8:
					var a0 := deg_to_rad(30 + k * 15.0)
					var a1 := deg_to_rad(30 + (k + 1) * 15.0)
					var c := Vector2(0, row - 0.04)
					_groove(o, r, u, n, c + Vector2(cos(a0), sin(a0)) * 0.07, c + Vector2(cos(a1), sin(a1)) * 0.07, 0.011)
		"dash":
			_groove(o, r, u, n, Vector2(-0.07, 0), Vector2(0.07, 0), 0.016)


# ================================================================== the forks, the valve, the tower (close-ups only)

const FORK := Vector3(30.0, -12.0, -40.0)      # under the yard, deep: a set for cu_pass_fork only (no viewpoint)

## One fork of the maze (cu_pass_fork, 14.4: one picture, the mark as a variant): the passage comes from the south
## into a crossing, goes on north, left and right; the mark on the north-east pier's south face, at 1.4.
func _fork_set() -> void:
	b._room("z11fork")
	_obj("fork")
	var o := FORK
	var h := PH
	var hw := PW * 0.5
	_slab(o.x - 3.5, o.x + 3.5, o.y - 0.2, o.y, o.z - 4.0, o.z + 4.0, FLOOR_C)
	_slab(o.x - 3.5, o.x + 3.5, o.y + h, o.y + h + 0.15, o.z - 4.0, o.z + 4.0, BRICK.darkened(0.2))
	for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:                    # the four corner masses
		var sx := float(q[0])
		var sz := float(q[1])
		var xa := o.x + sx * hw
		var xb := o.x + sx * 3.5
		var za := o.z + sz * hw
		var zb := o.z + sz * 4.0
		_slab(minf(xa, xb), maxf(xa, xb), o.y, o.y + h, minf(za, zb), maxf(za, zb), BRICK)
	_slab(o.x - 3.5, o.x - 3.4, o.y, o.y + h, o.z - hw, o.z + hw, DARK, false)       # the dark ends
	_slab(o.x + 3.4, o.x + 3.5, o.y, o.y + h, o.z - hw, o.z + hw, DARK, false)
	_slab(o.x - hw, o.x + hw, o.y, o.y + h, o.z - 4.0, o.z - 3.9, DARK, false)
	_courses(Vector3(o.x + hw, 0, o.z + hw), Vector3(0, 0, 1), Vector3(-1, 0, 0), 3.5, o.y, o.y + h - 0.2)
	_courses(Vector3(o.x - hw, 0, o.z + hw), Vector3(0, 0, 1), Vector3(1, 0, 0), 3.5, o.y, o.y + h - 0.2)
	_courses(Vector3(o.x + hw, 0, o.z - hw), Vector3(1, 0, 0), Vector3(0, 0, 1), 3.0, o.y, o.y + h - 0.2)
	_courses(Vector3(o.x - 3.5, 0, o.z - hw), Vector3(1, 0, 0), Vector3(0, 0, 1), 3.0, o.y, o.y + h - 0.2)
	# the tablet: on the NE mass's south face (the north wall of the east branch), seen ahead-right
	var tp := Vector3(o.x + hw + 0.32, o.y + 1.4, o.z - hw)
	b.obox(tp + Vector3(0, 0, 0.01), Vector3(0.34, 0.3, 0.02), Basis.IDENTITY, _mat(STONE))
	var tn := Vector3(0, 0, 1)
	var tr := Vector3(1, 0, 0)
	var to := tp + Vector3(0, 0, 0.021)
	for g in ["n", "e", "s", "w"]:
		var node := _show_node(["state:mark_" + g])
		var prev: Node3D = b._geo
		b._geo = node
		_arrow(to, tr, tn, g)
		b._geo = prev
	for g in ["ring", "arcs"]:
		var node := _show_node(["state:mark_" + g])
		var prev: Node3D = b._geo
		b._geo = node
		_symbol(to, tr, tn, g)
		b._geo = prev
	for g in ["n", "e", "w"]:                                          # the first fork: the sign of the north + the arrow
		var node := _show_node(["state:mark_first_" + g])
		var prev: Node3D = b._geo
		b._geo = node
		_north_sign(to + tr * -0.09, tr, tn)
		_arrow(to + tr * 0.07, tr, tn, g)
		b._geo = prev
	_obj("")


const VALVE := Vector3(30.0, -12.0, -60.0)

## The valve (cu_pass_valve, PASS-05; П36 behind): an iron sluice plate across the passage in a riveted frame, the
## spindle and handwheel at its top, a chain; the dash «end» on the wall beside it as a variant (_dash).
func _valve_set() -> void:
	b._room("z11valve")
	_obj("valve")
	var o := VALVE
	var hw := PW * 0.5
	_slab(o.x - hw, o.x + hw, o.y - 0.2, o.y, o.z - 0.5, o.z + 4.0, FLOOR_C)
	_slab(o.x - hw - WT, o.x - hw, o.y, o.y + PH, o.z - 0.5, o.z + 4.0, BRICK)
	_slab(o.x + hw, o.x + hw + WT, o.y, o.y + PH, o.z - 0.5, o.z + 4.0, BRICK)
	_slab(o.x - hw - WT, o.x + hw + WT, o.y + PH, o.y + PH + 0.15, o.z - 0.5, o.z + 4.0, BRICK.darkened(0.2))
	_courses(Vector3(o.x - hw, 0, o.z), Vector3(0, 0, 1), Vector3(1, 0, 0), 4.0, o.y, o.y + PH - 0.2)
	_courses(Vector3(o.x + hw, 0, o.z), Vector3(0, 0, 1), Vector3(-1, 0, 0), 4.0, o.y, o.y + PH - 0.2)
	_slab(o.x - hw, o.x + hw, o.y, o.y + PH, o.z - 0.55, o.z - 0.45, DARK, false)
	# the frame and the plate
	var im := _mat(IRON)
	for sx in [-1.0, 1.0]:
		b.box(Vector3(o.x + sx * (hw - 0.06), o.y + PH * 0.5, o.z), Vector3(0.12, PH, 0.14), IRON)
		for k in 6:
			b.ellipsoid(Vector3(o.x + sx * (hw - 0.06), o.y + 0.25 + k * 0.3, o.z + 0.075), Vector3(0.012, 0.012, 0.008), RUST)
	b.box(Vector3(o.x, o.y + PH - 0.08, o.z), Vector3(PW, 0.16, 0.14), IRON)
	b.box(Vector3(o.x, o.y + 0.85, o.z - 0.01), Vector3(PW - 0.24, 1.7, 0.04), RUST.darkened(0.25))
	for k in 3:
		b.box(Vector3(o.x, o.y + 0.3 + k * 0.55, o.z + 0.015), Vector3(PW - 0.26, 0.05, 0.02), IRON)
	b.capsule(Vector3(o.x, o.y + 1.7, o.z + 0.03), Vector3(o.x, o.y + PH + 0.0, o.z + 0.03), 0.022, im)   # spindle
	var wc := Vector3(o.x, o.y + 1.78, o.z + 0.12)
	for k in 12:
		var a0 := k * TAU / 12.0
		var a1 := (k + 1) * TAU / 12.0
		b.capsule(wc + Vector3(cos(a0), sin(a0), 0) * 0.16, wc + Vector3(cos(a1), sin(a1), 0) * 0.16, 0.014, im)
	for k in 3:
		var a := k * TAU / 3.0
		b.capsule(wc, wc + Vector3(cos(a), sin(a), 0) * 0.16, 0.01, im)
	b.capsule(wc + Vector3(0.05, 0.03, 0.02), wc + Vector3(0.06, -0.08, 0.03), 0.015, b._mat2(GREASE, 0.15, 0.9))
	var node := _show_node(["state:mark_dash"])
	var prev: Node3D = b._geo
	b._geo = node
	var tp := Vector3(o.x - hw + 0.001, o.y + 1.4, o.z + 0.9)
	b.obox(tp + Vector3(0.01, 0, 0), Vector3(0.02, 0.24, 0.3), Basis.IDENTITY, _mat(STONE))
	_symbol(tp + Vector3(0.021, 0, 0), Vector3(0, 0, -1), Vector3(1, 0, 0), "dash")
	b._geo = prev
	_obj("")


const TOWER := Vector3(7.05, -9.5, -53.75)     # the tower's lower landing (П36 behind it), deep under the tower

## The lower landing of the tower (cu_tower_landing, 6.9 end; v0.4, 14.4 — the door must read): a round stone floor,
## the newel stair winding up on the left, dark; straight on a short passage east and at its end, 4.9 m from the
## camera and on its axis, the door of the quiet chamber — oak, three iron bands, a ring handle and a lock plate, their
## highlights the brightest after the lantern's pool. Clara's lantern, set down on the floor ahead, throws its warm
## pool along the passage to the door's foot. **No light under the door or in its gaps** (14.4: it would say someone
## is inside). A dim daylight from the tower's windows high above, weaker than the door.
const TOWER_DOOR := 4.0                        # the door's face, east of the newel (x)

func _tower_landing() -> void:
	b._room("z11tower")
	_obj("tower_landing")
	var o := TOWER
	b.cyl(o + Vector3(0, -0.2, 0), 2.0, 0.2, STONE.darkened(0.25), true, 24)
	for k in 24:                                                                   # the round wall
		var a := k * TAU / 24.0
		if a < deg_to_rad(20) or a > deg_to_rad(340):
			continue                                                               # the passage east (its mouth clear)
		var p := o + Vector3(cos(a), 0, sin(a)) * 2.1
		b.obox(p + Vector3(0, 1.6, 0), Vector3(0.3, 3.2, 0.6), Basis(Vector3.UP, -a), _mat(STONE.darkened(0.45)))
	b.cyl(o + Vector3(0, 3.2, 0), 2.3, 0.15, DARK, false, 24)
	b.cyl(o + Vector3(0, 0, 0), 0.18, 3.2, STONE.darkened(0.4), true, 12)           # the newel
	for k in 11:                     # the winders: from the passage's mouth up round the north side, on the frame's left
		var a := deg_to_rad(338 - k * 13.0)
		var y := o.y + (k + 1) * 0.2
		var c := o + Vector3(cos(a), 0, sin(a)) * 1.0
		c.y = y - 0.05
		b.obox(c, Vector3(1.7, 0.1, 0.38), Basis(Vector3.UP, -a), _mat(STONE.darkened(0.3 + 0.04 * (k % 2))))
	# the passage east, the door at its end
	var dx := o.x + TOWER_DOOR
	var hw := 0.6                                  # QA r1 Н-2: wide enough that the near wall leaves the door whole
	_slab(o.x + 1.9, dx + 0.3, o.y - 0.2, o.y, o.z - hw, o.z + hw, STONE.darkened(0.2))
	_slab(o.x + 1.9, dx + 0.3, o.y, o.y + 3.3, o.z - hw - WT, o.z - hw, STONE.darkened(0.45))
	_slab(o.x + 1.9, dx + 0.3, o.y, o.y + 3.3, o.z + hw, o.z + hw + WT, STONE.darkened(0.45))
	_slab(o.x + 1.9, dx + 0.3, o.y + PH + 0.2, o.y + PH + 0.35, o.z - hw - WT, o.z + hw + WT, DARK)
	_slab(o.x + 1.75, o.x + 1.95, o.y + PH + 0.2, o.y + 3.35, o.z - 1.0, o.z + 1.0, STONE.darkened(0.45))   # over the mouth
	_slab(dx, dx + 0.3, o.y, o.y + PH + 0.2, o.z - hw, o.z + hw, STONE.darkened(0.45))       # the wall the door is in
	var face := dx - 0.08
	b.box(Vector3(dx - 0.04, o.y + 1.0, o.z), Vector3(0.08, 2.0, 0.9), Color("#5A3E28"))         # the leaf, no gap round it
	for k in 4:                                                                    # its planks
		b.box(Vector3(face - 0.002, o.y + 1.0, o.z - 0.33 + k * 0.22), Vector3(0.004, 1.96, 0.012), Color("#2E2016"), 0.0, false)
	b.box(Vector3(dx - 0.02, o.y + 2.06, o.z), Vector3(0.14, 0.12, 1.1), STONE.darkened(0.2), 0.0, false)   # the lintel
	b.box(Vector3(face + 0.05, o.y + 0.01, o.z), Vector3(0.2, 0.02, 0.95), STONE.darkened(0.3), 0.0, false)   # the sill, unlit
	var iron: StandardMaterial3D = b._mat2(Color("#7A7470"), 0.18, 1.0, 0.25)                        # bands, ring, plate: catch the lantern
	for k in 3:
		b.obox(Vector3(face - 0.012, o.y + 0.35 + k * 0.65, o.z), Vector3(0.02, 0.07, 0.86), Basis.IDENTITY, iron)
		for j in 5:
			b.obox(Vector3(face - 0.024, o.y + 0.35 + k * 0.65, o.z - 0.36 + j * 0.18), Vector3(0.012, 0.025, 0.025), Basis.IDENTITY, iron)
	var rc := Vector3(face - 0.04, o.y + 1.0, o.z + 0.28)                         # the ring handle on its boss
	b.obox(rc + Vector3(0.02, 0.06, 0), Vector3(0.02, 0.06, 0.06), Basis.IDENTITY, iron)
	for k in 14:
		var a0 := k * TAU / 14.0
		var a1 := (k + 1) * TAU / 14.0
		b.capsule(rc + Vector3(0, sin(a0), cos(a0)) * 0.065, rc + Vector3(0, sin(a1), cos(a1)) * 0.065, 0.009, iron)
	var kp := Vector3(face - 0.014, o.y + 1.18, o.z + 0.28)                       # the lock plate and its keyhole
	b.obox(kp, Vector3(0.012, 0.16, 0.09), Basis.IDENTITY, iron)
	b.obox(kp + Vector3(-0.007, -0.01, 0), Vector3(0.004, 0.05, 0.014), Basis.IDENTITY, _mat(DARK))
	# П36 behind (the valve's side): a dark doorway at the west
	_slab(o.x - 2.3, o.x - 2.0, o.y, o.y + PH, o.z - 0.5, o.z + 0.5, DARK, false)
	# Clara's lantern set down ahead, its pool on the floor runs to the door
	var lp := o + Vector3(2.3, 0.0, 0.28)
	b.cyl(lp, 0.07, 0.03, IRON, false, 10)
	var gl: MeshInstance3D = b.cyl(lp + Vector3(0, 0.03, 0), 0.055, 0.14, Color("#FFD9A0"), false, 10)
	gl.material_override = b._mat2(Color("#FFD9A0"), 0.1, 0.5, 2.2)
	b.cyl(lp + Vector3(0, 0.17, 0), 0.07, 0.04, IRON, false, 10)
	b.capsule(lp + Vector3(-0.05, 0.21, 0), lp + Vector3(0.05, 0.21, 0), 0.006, _mat(IRON))
	var l: OmniLight3D = b._omni(lp + Vector3(0, 0.12, 0), LANTERN, 1.5, 3.2, true)
	l.omni_attenuation = 1.3
	# the daylight from the tower's windows, high and dim, on the stair's upper turns only
	var dl: OmniLight3D = b._omni(o + Vector3(0.6, 2.9, -1.2), Color("#B8C4D0"), 0.9, 3.5, false)
	dl.omni_attenuation = 1.5
	_obj("")


# ================================================================== viewpoints and anchors (5.1, 5.2)

func _viewpoints() -> void:
	b.vp("VP-PASS-1", VP1.x, VP1.y, 180.0, true, FP)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["pass1", "passmain"])
	m.set_meta("exposure", 0.28)                 # lantern only (4.4): the house's ambient kept low, the lantern strong
	m.set_meta("panorama", "pan_pass_1")
	b.vp("VP-PASS-2", VP2.x, VP2.y, 90.0, true, FP)
	m = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["pass2", "passmain"])
	m.set_meta("exposure", 0.28)
	m.set_meta("panorama", "pan_pass_2")
	# VP-PASS-1 (5.1)
	var p := LATCH_PULL + Vector3(0.08, -0.08, 0.0)
	b.anchor("HS-PASS-P34", p, ["VP-PASS-1"], _r_at(VP1, p, 12.0))
	p = Vector3(NICHE.x, FP + 0.7, WZ1 - 0.02)
	b.anchor("HS-PASS-CACHE", p, ["VP-PASS-1"], _r_at(VP1, p, 14.0))
	p = Vector3(WX0 - 0.05, FP + 1.9, SLOT.z)
	b.anchor("HS-PASS-WIRE", p, ["VP-PASS-1"], _r_at(VP1, p, 12.0))
	_exit("VP-PASS-1", "VP-BIL-1", Vector3(SX, FP + 1.9, -60.9))          # on the trap's lower treads (the latch: HS-PASS-P34)
	_exit("VP-PASS-1", "VP-CEL-1", Vector3(-13.0, FP + 1.75, -58.0))
	_exit("VP-PASS-1", "VP-PASS-2", Vector3(-12.2, FP + 1.0, -55.5))
	# VP-PASS-2 (5.2)
	p = Vector3(EX1 - 0.03, PERI_Y - 0.05, -53.75)
	b.anchor("HS-PASS-MIRRORS", p, ["VP-PASS-2"], _r_at(VP2, p, 44.0))
	p = MARK + Vector3(0, 0, -0.03)
	b.anchor("HS-PASS-MARKS", p, ["VP-PASS-2"], _r_at(VP2, p, 14.0))
	p = Vector3((MAZE_X.x + MAZE_X.y) * 0.5, FP + 0.15, EZ1 + 0.15)
	b.anchor("HS-PASS-MAZE", p, ["VP-PASS-2"], _r_at(VP2, p, 14.0))
	_exit("VP-PASS-2", "VP-STUDY-1", Vector3(ELAD_X, FP + 1.4, EZ0 + 0.1))
	_exit("VP-PASS-2", "VP-PASS-1", Vector3(EX0 + 0.1, FP + 1.0, MZ))
	# the way back from the billiard room (the panel, bil_p34_open)
	_exit("VP-BIL-1", "VP-PASS-1", Vector3(SX, F + 1.0, -62.95))
	_exit("VP-CEL-1", "VP-PASS-1", Vector3(-11.9, F0 + 2.0, -58.0))           # over R2's hollow (zone 10)
	# beside the bookcase's doorway (the case's own touch zone, HS-STUDY-BOOKCASE, stays free)
	_exit("VP-STUDY-1", "VP-PASS-2", Vector3(10.0, F + 2.2, -51.95))         # by the case's south post (pitch < 15)


# ================================================================== A3: the sheet «Подвал» with the passages

func _plan11() -> void:
	var plan: Dictionary = b.get_meta("floorplan_basement", {})
	if plan.is_empty():
		return
	plan["level_ys"] = [float(plan.get("level_y", F0 - 0.45)), FP - 0.45]
	var x0 := SX - SW * 0.5
	var x1 := SX + SW * 0.5
	(plan["rooms"] as Array).append({"id": "passages", "name_key": "room.passages", "state": "zone", "poly": [
		[WX0, WZ0], [x0, WZ0], [x0, S_Z1], [x1, S_Z1], [x1, WZ0], [WX1, WZ0], [WX1, -56.0], [LEG_X.y, -56.0],
		[LEG_X.y, MZ - 0.5], [EX0, MZ - 0.5], [EX0, EZ0], [EX1, EZ0], [EX1, EZ1], [EX0, EZ1], [EX0, MZ + 0.5],
		[LEG_X.x, MZ + 0.5], [LEG_X.x, WZ1], [WX0, WZ1]]})
	var st: Array = plan["stairs"]
	st.append({"room": "passages", "x0": x0, "x1": x1, "z0": S_Z1, "z1": S_Z0, "up": "up", "kind": "stairs"})
	st.append({"room": "passages", "x0": LAD_FOOT.x, "x1": WX1, "z0": -58.25, "z1": -57.75, "up": "east", "kind": "stairs"})
	st.append({"room": "passages", "x0": ELAD_X - 0.25, "x1": ELAD_X + 0.25, "z0": EZ0, "z1": EZ0 + 0.3, "up": "up", "kind": "stairs"})
	st.append({"room": "passages", "x0": MAZE_X.x, "x1": MAZE_X.y, "z0": EZ1, "z1": EZ1 + 0.8, "up": "down", "kind": "stairs"})
	b.set_meta("floorplan_basement", plan)


# ================================================================== A4 / 5.3: layers on the painted rooms

func _old_points() -> void:
	_billiard_panel()
	_hall_clock()


## bil_p34_open (VP-BIL-1, after GT-P34): the 2nd panel from the west of the south wall swung into the room on its west
## edge; behind it the dark doorway and the head of the flight going down; the panel's plank back seen edge-on.
func _billiard_panel() -> void:
	var bil: Node3D = b._room("bil")
	var px := SX
	var zf := -63.0 - TI * 0.5 - 0.03                                             # the panels' plane (blockout_house)
	var shut: Array = []
	for c in _all_nodes(bil, []):
		if c is MeshInstance3D:
			var q: Vector3 = (c as Node3D).position
			if absf(q.x - px) < 0.05 and absf(q.z - zf) < 0.02 and absf(q.y - (F + 1.6)) < 0.05:
				shut.append(c)
	for n in shut:
		_add_list_meta(n, "hide_for", ["state:bil_p34_open"])
	if _want_patch("bil_p34_open"):
		b.patch_begin("bil_p34_open", ["VP-BIL-1"], [])
		var x0 := px - SW * 0.5
		var x1 := px + SW * 0.5
		# the doorway: 0.8 × 2.0 dark, the wall's panelling above it as before (the leaf is the panel's lower part)
		b.box(Vector3(px, F + 1.0, zf + 0.012), Vector3(SW, 2.0, 0.006), DARK, 0.0, false)     # on the wall's face
		# the reveals of the wall round it (bare brick, lit by the room) and the head step's oak nosing: the opening
		# reads against the dark walnut
		for sx in [-1.0, 1.0]:
			b.box(Vector3(px + sx * (SW * 0.5 - 0.04), F + 1.0, zf + 0.004), Vector3(0.08, 2.0, 0.01), Color("#9A7A62"), 0.0, false)
		b.box(Vector3(px, F + 2.0 - 0.04, zf + 0.004), Vector3(SW, 0.08, 0.01), Color("#9A7A62"), 0.0, false)
		b.box(Vector3(px, F + 0.03, zf + 0.004), Vector3(SW - 0.16, 0.06, 0.01), Color("#8A6A48"), 0.0, false)
		b.box(Vector3(px, F + 2.5, zf), Vector3(0.8, 1.0, 0.02), WALNUT_D, 0.0, false)
		b.box(Vector3(px, F + 0.01, -63.0 + 0.1), Vector3(SW, 0.02, 0.2), OAK.darkened(0.3), 0.0, false)    # the head
		var g: MeshInstance3D = b.box(Vector3(px, F - 0.3, -62.6), Vector3(SW - 0.1, 0.02, 0.4), Color("#2A2018"), 0.0, false)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# the leaf on its west edge, swung 75° into the room
		var root := Node3D.new()
		root.position = Vector3(x0, F, zf - 0.01)
		root.rotation.y = deg_to_rad(75)
		b._geo.add_child(root)
		b.obox(Vector3(0.4, 1.0, 0.0), Vector3(0.8, 2.0, 0.03), Basis.IDENTITY, _mat(WALNUT_D), root)
		b.obox(Vector3(0.4, 1.0, 0.025), Vector3(0.76, 1.96, 0.02), Basis.IDENTITY, _mat(PLANK), root)
		b.obox(Vector3(0.72, 1.05, 0.05), Vector3(0.18, 0.03, 0.02), Basis.IDENTITY, _mat(IRON), root)
		b.patch_end()
	b._geo = b._geo_root

const WALNUT_D := Color("#4A3020")


## clock_15 (VP-HALL-1, the whole zone): the hands at three (as zone 10's clock_09).
func _hall_clock() -> void:
	var hall: Node3D = b._room("hall")
	var before: Node = hall.find_child("before_clock_18_clock_19", false, false)
	if before:
		_add_list_meta(before, "hide_for", ["state:clock_15"])
	if _want_patch("clock_15"):
		var ck := Vector3(0, F, -81.25)
		b.patch_begin("clock_15", ["VP-HALL-1"], ["cu_hall_clock"])
		for hand in [[90.0, 0.11, 0.022], [0.0, 0.17, 0.014]]:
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
	var lantern := {"color": LANTERN, "energy": 1.1, "angle": 34.0, "ambient": 0.3}
	var p1 := ["pass1", "passmain"]
	# the cache, shut and open (PASS-04)
	var nc := Vector3(NICHE.x, NICHE.y + 0.3, WZ1)
	_cu("cu_pass_cache", nc + Vector3(0.1, 0.25, -1.25), nc + Vector3(0.05, -0.05, 0), 40.0, p1, "VP-PASS-1",
		lantern.merged({"pos": nc + Vector3(0.5, 0.6, -0.9), "target": nc}))
	_cu("cu_pass_cache_open", nc + Vector3(0.05, 0.45, -1.1), nc + Vector3(0.0, -0.15, 0.15), 42.0, p1, "state:cache_open",
		lantern.merged({"pos": nc + Vector3(0.4, 0.7, -0.8), "target": nc + Vector3(0, -0.2, 0.15)}))
	# the wire and the crawl (PASS-01): the twist at (0.42, 0.55), the crawl's spot at (0.78, 0.3) — values spots
	var wl := Vector3(WX0, FP + 1.69, -58.11)
	_cu("cu_pass_wire", wl + Vector3(0.85, 0.0, 0.0), wl, 50.0, p1, "VP-PASS-1",
		lantern.merged({"pos": wl + Vector3(0.7, 0.3, 0.35), "target": wl, "energy": 0.9}))
	# the peephole: the living room by day through the hole in its west wall (an iris of dark round the view)
	var pe := Vector3(-14.5, F + 1.55, -80.6)
	var lk := Vector3(-8.0, F + 1.0, -81.6)
	_iris(pe, lk, 0.09, 0.028)
	_cu("cu_pass_peephole", pe, lk, 56.0, ["liv", "shell", "z11iris"], "VP-LIV-1")
	# the fork and its marks (PASS-02), the valve (PASS-05), the tower's lower landing (the end)
	var fk := FORK
	var fcam := fk + Vector3(-0.25, 1.45, 1.05)
	var flook := fk + Vector3(0.45, 1.3, -0.6)
	var fl := lantern.merged({"pos": fk + Vector3(-0.3, 1.3, 0.8), "target": fk + Vector3(0.8, 1.35, -0.5), "energy": 1.5, "angle": 50.0})
	_cu("cu_pass_fork", fcam, flook, 64.0, ["z11fork"], "", fl)
	for nm in ["cu_pass_fork_n", "cu_pass_fork_e", "cu_pass_fork_s", "cu_pass_fork_w", "cu_pass_fork_ring",
			"cu_pass_fork_arcs", "cu_pass_fork_first_n", "cu_pass_fork_first_e", "cu_pass_fork_first_w"]:
		_cu(nm, fcam, flook, 64.0, ["z11fork"], "state:mark_" + nm.substr(13), fl)
	var vo := VALVE
	var vcam := vo + Vector3(0.1, 1.4, 2.0)
	var vlook := vo + Vector3(0.0, 1.0, 0.0)
	var vl := lantern.merged({"pos": vo + Vector3(0.2, 1.3, 2.2), "target": vo + Vector3(0, 1.0, 0), "energy": 1.4, "angle": 45.0})
	_cu("cu_pass_valve", vcam, vlook, 56.0, ["z11valve"], "", vl)
	_cu("cu_pass_valve_dash", vcam, vlook, 56.0, ["z11valve"], "state:mark_dash", vl)
	var to := TOWER
	# 14.4 v0.4: the door on the axis, 4.9 m off, over a third of the frame's height; the stair dark on the left
	_cu("cu_tower_landing", to + Vector3(-0.9, 1.45, 0.65), to + Vector3(TOWER_DOOR, 1.0, 0.0), 56.0, ["z11tower"], "",
		{"color": LANTERN, "energy": 0.3, "angle": 8.0, "ambient": 0.16, "pos": to + Vector3(-0.8, 1.4, 0.65), "target": to + Vector3(TOWER_DOOR, 1.05, 0.0)})
	# П34 from the flight's head (cu_bil_p34): the plank back, the latch's lever with the smear
	var pb := Vector3(SX, F + 1.0, S_Z1)
	_cu("cu_bil_p34", pb + Vector3(0.0, -0.35, 0.55), pb + Vector3(0.12, 0.05, 0.0), 72.0, p1, "VP-PASS-1",
		lantern.merged({"pos": pb + Vector3(-0.2, -0.4, 0.45), "target": pb, "energy": 0.9}))
	# the backdrops of the code-drawn screens: the periscope's row, the first fork's mark, the steps into the maze
	var pr := Vector3(EX1, PERI_Y - 0.06, -53.75)
	_cu("cu_pass_periscope", pr + Vector3(-1.3, 0.1, 0.0), pr, 46.0, ["pass2", "passmain"], "VP-PASS-2",
		lantern.merged({"pos": pr + Vector3(-0.9, 0.5, 0.4), "target": pr}))
	_cu("cu_pass_marks", MARK + Vector3(-0.35, 0.15, -1.2), MARK + Vector3(-0.2, -0.05, 0), 44.0, ["pass2", "passmain"], "VP-PASS-2",
		lantern.merged({"pos": MARK + Vector3(-0.6, 0.4, -0.8), "target": MARK}))
	var ms := Vector3((MAZE_X.x + MAZE_X.y) * 0.5, FP + 0.4, EZ1)
	_cu("cu_pass_plan", ms + Vector3(0.1, 1.3, -1.6), ms + Vector3(0, -0.4, 0.6), 50.0, ["pass2", "passmain"], "VP-PASS-2",
		lantern.merged({"pos": ms + Vector3(0.3, 1.0, -0.9), "target": ms + Vector3(0, -0.5, 0.5)}))


## A ring of dark round the view axis just in front of a camera (the peephole's edge): inner radius r_in at 0.12 m.
func _iris(cam: Vector3, look: Vector3, d: float, r_in: float) -> void:
	b._room("z11iris")
	var fwd := (look - cam).normalized()
	var rt := fwd.cross(Vector3.UP).normalized()
	var up := rt.cross(fwd).normalized()
	var c := cam + fwd * d
	var dm: StandardMaterial3D = b._mat2(Color("#0A0807"), 1.0, 0.0)
	for ring in [[r_in, r_in * 2.2, 64], [r_in * 2.2, r_in * 12.0, 32]]:
		var r0 := float(ring[0])
		var r1 := float(ring[1])
		var nseg := int(ring[2])
		for k in nseg:
			var a := k * TAU / nseg
			var dir := rt * cos(a) + up * sin(a)
			var tg := fwd.cross(dir)
			var w := TAU * r1 / nseg * 1.15
			var m: MeshInstance3D = b.obox(c + dir * (r0 + r1) * 0.5, Vector3((r1 - r0), w, 0.002), Basis(dir, tg, fwd), dm)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b._geo = b._geo_root
