extends RefCounted
## Zone 12 blockout (slice-12-spec v0.2, 4.1–4.4, 5.1–5.3; decision 87 п. 4, slice-13-spec 7.3) — inside the tower:
##   VP-TOW-LANDING, the lower landing at FL (the cheap panorama of 4.1 / 14.3 C1: the engine has no exits out of a
##      close-up): the passage from П36 coming in from the south, the door of the Silent Chamber П37 on the axis
##      (iron straps, the ring, the plate with four discs, the food hatch), the newel stair П38 at the south-west with
##      the grate G1 over its first turn (raised);
##   VP-QUIET-1, the Silent Chamber behind П37: the bench by the east wall (Tarn sits there: fig_tarn, NPC-QUIET-TARN),
##      the charcoal notes on the west wall (QUIET-02), the bowl, mug, jug and candle stub under the hatch;
##   VP-MECH-1, the mechanism room at FM: the cage of the clockwork in the middle with the setting dial on its south side
##      (MECH-04), the back of the great dial on the south wall, the drive frame on the east wall with the shaft from the
##      boiler (MECH-01), the «lock» panel on the north wall (MECH-03), the high lever under the bell wheel (MECH-02),
##      the bell handles on the west wall (MECH-05), the grated ceiling with five bells above, the stair with П39;
##   the stair shaft through the blind vestibule at F with the second grate G2 over it (F + 2.6, decision 87 п. 4) —
##      no viewpoint sees it in zone 12: its close-up cu_tower_tambour and the layer grate_g2_down are for zone 13;
##   layers (world/patches.yaml): quiet_door_open (the landing), grate_p39_open (the mechanism room), grate_g1_down
##      (the landing), grate_g2_down (cu_tower_tambour);
##   close-ups: cu_quiet_door (+ _open), cu_quiet_wall, cu_quiet_bowl, cu_mech_frame, cu_mech_highlever,
##      cu_mech_setdial (+ _back: the great dial from inside, hard), cu_mech_panel, cu_mech_keys, cu_tow_grate_p39,
##      cu_tower_tambour; the bag icon item_signet; the three points on the sheet «Подвал» (node tower).
## Not in the world (5.5): no light under the door П37; no numbers but the dials'; no signs on the panel but the eight.
## Hooked from blockout_house.gd _build (one line), like zone 11. Coordinates — blockout_house.gd (−z north, +x east).

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const F0 := F - 3.0
const FP := F0 - 2.2                     # the passages (zone 11)
const FL := FP - 3.0                     # the lower landing and the chamber (4.1): −7.35
const FM := 16.8                         # the mechanism room
const TX0 := 6.0                         # the tower's inside (4.1)
const TX1 := 9.5
const TZ0 := -55.5
const TZ1 := -52.0
const WT := 0.5                          # the tower's walls
const SKIN := 0.12                       # the rooms' own wall faces inside them (_tower_walls)
const LAND_Z0 := -53.6                   # the landing x 6.0…9.5, z −53.6…−52.0
const LAND_H := 2.6
const DOOR := Vector3(7.75, FL, -53.65)  # П37 (its sill centre)
const DOOR_W := 0.8
const DOOR_H := 1.9
const PART := Vector2(-53.75, -53.55)    # the partition between the landing and the chamber (z)
const COR_X := Vector2(6.45, 7.45)       # v0.5: the passage from П36 beside zone 11's steps, on their west side
const COR_Z0 := -48.6                    # v0.5: its south end — platform A (z −48.6…−47.6, FL + 1.0) at the steps' foot
const COR_PLAT := Vector3(8.55, -47.6, 1.0)   # platform A: its east x, south z, top over FL
const COR_RISE := 0.2                    # v0.5: four steps down northwards, 0.2 × 0.26 (as zone 11's), the fifth onto FL
const COR_TREAD := 0.26
const COR_H := 2.75                      # the passage's ceiling over FL (under PASS-2's floor FL + 2.8); platform A FL + 3.0
const STAIR := Vector2(6.35, -52.8)      # П38: the newel, radius 0.6 (v0.3: x 5.75…6.95, cut into the west wall)
const STAIR_R := 0.6
const STAIR_WALL := 5.75                 # the west wall by the stair is 0.25 (x 5.5…5.75), the outside unchanged
const KEYS_Z := Vector2(-54.9, -53.5)    # MECH-05's handles on the west wall (v0.3)
const STAIR_TOP := FM + 3.2              # the stair's recess in the west wall goes up to over П39
const G1_Y := FL + 2.4
const G2_Y := F + 2.6                    # decision 87 п. 4 (slice-13-spec 7.3): over the vestibule
const P39_Y := FM + 2.6
const QUIET_H := 2.3
const MECH_TOP := 21.6
const CAGE := Vector3(7.75, FM, -54.4)   # the clockwork's cage 1.2 × 0.9 × 1.3
const SETDIAL := Vector3(7.75, FM + 1.2, -53.9)
const DIAL_Y := 19.5                     # the great dial's centre (the south wall from inside)
const HIGH_LEVER := Vector3(6.5, FM + 2.8, -55.2)
const VP_LAND := Vector2(7.95, -52.25)   # on the landing, the door ahead (1.3 m), the stair on the left
const VP_QUIET := Vector2(7.75, -54.2)
const VP_MECH := Vector2(7.9, -52.9)

const STONE := Color("#8A8070")
const STONE_D := Color("#5A5248")
const FLOOR_C := Color("#3A322C")
const DARK := Color("#0E0C0A")
const OAK := Color("#4A3424")
const PLANK := Color("#6A5038")
const IRON := Color("#3A3634")
const RUST := Color("#6A4028")
const BRASS := Color("#B08A3E")
const GLASS := Color("#9AA4A0")
const CHAR := Color("#1C1A18")
const WAX := Color("#E8DEC4")
const BREAD := Color("#A8743E")
const CLAY := Color("#8A5A3A")
const LANTERN := Color("#FFB868")
const MOON := Color("#B8C8E0")
# the signs' colours (signs.yaml colour → shape: red circle, yellow square, green triangle, blue diamond, white hexagon)
const SIGN_COL := {"red": Color("#A8342A"), "yellow": Color("#D8B040"), "green": Color("#4A7A3A"),
		"blue": Color("#3A5A9A"), "white": Color("#E8E4DA")}

var b      # the builder: blockout_house.gd
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z12_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry point

func build_house() -> void:
	_hollow_tower()
	_landing()
	_stair()
	_chamber()
	_mech_room()
	_belfry()
	_vestibule()
	_viewpoints()
	_closeups()
	_plan12()
	b._geo = b._geo_root
	b.set_meta("z12_module", self)
	b.ready.connect(_icon_models12, CONNECT_ONE_SHOT)


# ================================================================== the tower's body above ground

## Zone 1's tower is a solid 4.5 × 24 box; zone 10 rebuilt it as four solid blocks round the study shaft (x 8.6…10,
## z −55…−52.5, up to F + 2.3). Its inside is zone 12's now: the blocks go, the same outside comes back as walls 0.5
## (the inside x 6.0…9.5, z −55.5…−52.0 of 4.1), and the shaft keeps its own walls and ceiling as zone 10 had them
## (the study's bookcase_open layer shows the same faces). The cap at 24 and the roof stay zone 1's.
func _hollow_tower() -> void:
	var shell: Node3D = b._room("shell")
	var gone: Array = []
	for c in _all_nodes(shell, []):
		if not (c is MeshInstance3D or c is StaticBody3D):
			continue
		var q: Vector3 = (c as Node3D).position
		if q.x > 5.4 and q.x < 10.1 and q.z > -56.1 and q.z < -51.4 and q.y > 11.5 and q.y < 14.0:
			gone.append(c)
	for c in gone:
		(c as Node).get_parent().remove_child(c)
		(c as Node).free()
	var sh: Color = BO.STONE.darkened(0.05)
	var top := 24.0
	var sy := F + 2.3                                     # the shaft's ceiling (zone 10)
	_wslab(TX0 - WT, TX0, 0.0, STAIR_TOP, TZ0 - WT, TZ1 + WT, sh)              # west, the stair's recess in it
	_slab(TX0 - WT, TX0, STAIR_TOP, top, TZ0 - WT, TZ1 + WT, sh)
	_slab(TX0, TX1 + WT, 0.0, top, TZ0 - WT, TZ0, sh)                          # north
	_slab(TX0, 7.2, 0.0, top, TZ1, TZ1 + WT, sh)                               # south, the outer door's opening in it
	_slab(8.3, TX1 + WT, 0.0, top, TZ1, TZ1 + WT, sh)
	_slab(7.2, 8.3, 2.55, top, TZ1, TZ1 + WT, sh)
	_slab(TX1, TX1 + WT, sy, top, -55.0, -52.5, sh)                            # east, over the shaft's doorway
	_slab(TX1, TX1 + WT, 0.0, top, TZ0, -55.0, sh)
	_slab(TX1, TX1 + WT, 0.0, top, -52.5, TZ1, sh)
	# the shaft behind the study's bookcase: its west wall (x 8.6), the ends (z −55, −52.5) and the ceiling
	_slab(8.5, 8.6, 0.0, sy + 0.2, -55.0, -52.5, sh)
	_slab(8.5, TX1, 0.0, sy + 0.2, TZ0, -55.0, sh)
	_slab(8.5, TX1, 0.0, sy + 0.2, -52.5, TZ1, sh)
	_slab(8.5, TX1 + WT, sy, sy + 0.2, -55.0, -52.5, sh)
	# the ground inside up to the vestibule's floor, round the stair
	_slab(STAIR.x + STAIR_R, 8.5, 0.0, F - 0.25, TZ0, TZ1, DARK, false)
	_slab(TX0, STAIR.x + STAIR_R, 0.0, F - 0.25, TZ0, STAIR.y - STAIR_R, DARK, false)
	b._geo = b._geo_root


func _all_nodes(n: Node, acc: Array) -> Array:
	for c in n.get_children():
		acc.append(c)
		_all_nodes(c, acc)
	return acc


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _obj(id: String) -> void:
	b._obj = id


func _slab(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, col: Color = STONE, solid: bool = true) -> MeshInstance3D:
	if x1 - x0 <= 0.001 or y1 - y0 <= 0.001 or z1 - z0 <= 0.001:
		return null
	return b.box(Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0), col, 0.0, solid)


## A slab of the west wall with the stair's recess (v0.3, 4.1): where the stair's z range crosses it, the wall keeps
## only x … STAIR_WALL (0.25 of stone outside) — the newel stair is cut into the wall's thickness.
func _wslab(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, col: Color = STONE, solid: bool = true) -> void:
	var s0 := STAIR.y - STAIR_R - 0.02
	var s1 := STAIR.y + STAIR_R + 0.02
	if z1 <= s0 or z0 >= s1 or x1 <= STAIR_WALL:
		_slab(x0, x1, y0, y1, z0, z1, col, solid)
		return
	if z0 < s0:
		_slab(x0, x1, y0, y1, z0, s0, col, solid)
	if z1 > s1:
		_slab(x0, x1, y0, y1, s1, z1, col, solid)
	# the recess: its back (a full wall keeps its outer 0.25; a room's skin becomes the recess's own back face, the
	#   outer wall being in Room_shell, hidden in the rooms' views — QA: the lake seen through the mechanism room's wall)
	_slab(minf(x0, STAIR_WALL - SKIN), STAIR_WALL, y0, y1, maxf(z0, s0), minf(z1, s1), col, solid)
	if x1 - x0 < WT:                                     # a skin: the recess's two sides up to the skin's face
		_slab(STAIR_WALL, x1, y0, y1, maxf(z0, s0), maxf(z0, s0) + 0.04, col, solid)
		_slab(STAIR_WALL, x1, y0, y1, minf(z1, s1) - 0.04, minf(z1, s1), col, solid)


func _r_at(eye: Vector2, p: Vector3, size_deg: float) -> float:
	return Vector2(p.x - eye.x, p.z - eye.y).length() * tan(deg_to_rad(size_deg * 0.5))


func _exit(from_vp: String, to_vp: String, p: Vector3) -> void:
	b.anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


## Clara's lantern by the eye (4.4): a warm omni at hand height, a weak fill.
func _lantern(eye: Vector2, y: float, toward: float, energy: float = 6.0) -> void:
	var a := deg_to_rad(toward)
	var p := Vector3(eye.x + sin(a) * 0.25, y + 1.15, eye.y - cos(a) * 0.25)
	var l: OmniLight3D = b._omni(p, LANTERN, energy, 6.0, true)
	l.omni_attenuation = 2.0
	l.omni_shadow_mode = OmniLight3D.SHADOW_CUBE        # QA Н-5: no paraboloid seams (black triangles in the corners)
	var f: OmniLight3D = b._omni(p + Vector3(0, 0.4, 0), LANTERN, 0.35, 9.0, false)
	f.omni_attenuation = 1.0


## Stone courses on a wall face (reads as masonry in the lantern's light). `n` the face normal.
func _courses(origin: Vector3, along: Vector3, n: Vector3, length: float, y0: float, y1: float) -> void:
	var y := y0 + 0.3
	while y < y1 - 0.05:
		var c := origin + along * (length * 0.5) + n * 0.004
		c.y = y
		var sz := Vector3(absf(along.x) * length + absf(n.x) * 0.006, 0.014, absf(along.z) * length + absf(n.z) * 0.006)
		b.box(c, sz, STONE_D, 0.0, false)
		y += 0.42


## The four walls of the tower's inside between y0 and y1 (outside the field x 6.0…9.5, z −55.5…−52.0).
func _tower_walls(y0: float, y1: float, col: Color = STONE) -> void:
	# inner skins (SKIN thick): the walls' outer faces are _hollow_tower's (no two faces in one plane)
	_wslab(TX0 - SKIN, TX0, y0, y1, TZ0 - SKIN, TZ1 + SKIN, col)
	_slab(TX1, TX1 + SKIN, y0, y1, TZ0 - SKIN, TZ1 + SKIN, col)
	_slab(TX0, TX1, y0, y1, TZ0 - SKIN, TZ0, col)
	_slab(TX0, TX1, y0, y1, TZ1, TZ1 + SKIN, col)


## A grate of iron bars: a flat square frame (w × w) with bars both ways, centred at c, lying flat (horizontal) or
## standing (vertical, in the xz-plane facing +z).
func _grate(c: Vector3, w: float, flat: bool, mat: Material) -> void:
	var n := 7
	for k in n:
		var t := -w * 0.5 + w * (k + 0.5) / n
		if flat:
			b.obox(c + Vector3(t, 0, 0), Vector3(0.03, 0.03, w), Basis.IDENTITY, mat)
			b.obox(c + Vector3(0, 0, t), Vector3(w, 0.03, 0.03), Basis.IDENTITY, mat)
		else:
			b.obox(c + Vector3(t, 0, 0), Vector3(0.03, w, 0.03), Basis.IDENTITY, mat)
			b.obox(c + Vector3(0, t, 0), Vector3(w, 0.03, 0.03), Basis.IDENTITY, mat)
	if flat:
		for s in [-1.0, 1.0]:
			b.obox(c + Vector3(s * w * 0.5, 0, 0), Vector3(0.05, 0.05, w), Basis.IDENTITY, mat)
			b.obox(c + Vector3(0, 0, s * w * 0.5), Vector3(w, 0.05, 0.05), Basis.IDENTITY, mat)
	else:
		for s in [-1.0, 1.0]:
			b.obox(c + Vector3(s * w * 0.5, 0, 0), Vector3(0.05, w, 0.05), Basis.IDENTITY, mat)
			b.obox(c + Vector3(0, s * w * 0.5, 0), Vector3(w, 0.05, 0.05), Basis.IDENTITY, mat)


## A grate over the stair well (G1, G2, П39): `down` — lying across the well at y; raised — standing up against the
## west wall of the well, its lower edge at y (the slot it comes out of).
func _stair_grate(y: float, down: bool) -> void:
	var mat: StandardMaterial3D = b._mat2(IRON.lightened(0.15), 0.5, 0.6)
	var w := STAIR_R * 2.0 + 0.1
	if down:
		_grate(Vector3(STAIR.x, y, STAIR.y), w, true, mat)
	else:
		var c := Vector3(STAIR.x, y + w * 0.5, TZ1 - 0.06)
		_grate(c, w, false, mat)
	# the slot in the wall (the grate's rail), always there
	b.box(Vector3(STAIR.x, y, TZ1 - 0.02), Vector3(w + 0.1, 0.08, 0.04), DARK, 0.0, false)


## One sign glyph (signs.yaml 1–8) on a face: o the centre, r the right, u the up, s the size. Kept as simple
## silhouettes (owl, key, gear, moon, feather, pendulum, star, wave).
func _sign(o: Vector3, r: Vector3, u: Vector3, s: float, sign: int, col: Color) -> void:
	var n := r.cross(u).normalized()
	var bs := Basis(r, u, n)
	var m := _mat(col)
	var p := func(x: float, y: float) -> Vector3: return o + r * x * s + u * y * s + n * 0.004
	match sign:
		1:                                        # owl: a body and two eyes
			b.obox(p.call(0, -0.1), Vector3(0.5, 0.7, 0.01) * s, bs, m)
			for sx in [-0.14, 0.14]:
				b.obox(p.call(sx, 0.36), Vector3(0.18, 0.18, 0.01) * s, bs, m)
		2:                                        # key: a bow and a bit
			b.obox(p.call(0, 0.3), Vector3(0.36, 0.3, 0.01) * s, bs, m)
			b.obox(p.call(0, -0.1), Vector3(0.1, 0.6, 0.01) * s, bs, m)
			b.obox(p.call(0.12, -0.32), Vector3(0.16, 0.08, 0.01) * s, bs, m)
		3:                                        # gear: a hub and teeth
			b.obox(p.call(0, 0), Vector3(0.44, 0.44, 0.01) * s, bs, m)
			for k in 4:
				var a := k * PI / 4.0
				b.obox(p.call(0, 0), Vector3(0.72, 0.1, 0.01) * s, Basis(n, a) * bs, m)
		4:                                        # moon: a crescent (two bars)
			b.obox(p.call(-0.12, 0), Vector3(0.12, 0.7, 0.01) * s, bs, m)
			b.obox(p.call(0.0, 0.3), Vector3(0.3, 0.1, 0.01) * s, Basis(n, -0.5) * bs, m)
			b.obox(p.call(0.0, -0.3), Vector3(0.3, 0.1, 0.01) * s, Basis(n, 0.5) * bs, m)
		5:                                        # feather: a slanted vane and a quill
			b.obox(p.call(0, 0.05), Vector3(0.22, 0.7, 0.01) * s, Basis(n, -0.4) * bs, m)
			b.obox(p.call(0.15, -0.38), Vector3(0.04, 0.2, 0.01) * s, Basis(n, -0.4) * bs, m)
		6:                                        # pendulum: a rod and a bob
			b.obox(p.call(0, 0.15), Vector3(0.05, 0.6, 0.01) * s, bs, m)
			b.obox(p.call(0, -0.25), Vector3(0.3, 0.3, 0.01) * s, Basis(n, PI / 4.0) * bs, m)
		7:                                        # star: two crossed bars and a diagonal pair
			for k in 4:
				b.obox(p.call(0, 0), Vector3(0.75, 0.09, 0.01) * s, Basis(n, k * PI / 4.0) * bs, m)
		8:                                        # wave: three short slanted bars
			for k in 3:
				b.obox(p.call(-0.25 + k * 0.25, 0), Vector3(0.24, 0.08, 0.01) * s, Basis(n, 0.6 if k % 2 == 0 else -0.6) * bs, m)


# ================================================================== the lower landing (4.1, cu_tower_landing → VP-TOW-LANDING)

func _landing() -> void:
	b._room("z12land")
	_obj("z12_land_floor")
	_slab(TX0, TX1, FL - 0.25, FL, LAND_Z0 - 0.2, TZ1, FLOOR_C)
	_passage()
	_obj("z12_land_walls")
	_wslab(TX0 - WT, TX0, FL, FL + LAND_H, LAND_Z0 - 0.2, TZ1 + WT)                          # west, the stair's recess
	_slab(STAIR_WALL, TX0, FL - 0.25, FL, STAIR.y - STAIR_R, STAIR.y + STAIR_R, FLOOR_C)       # the recess's floor
	_slab(TX1, TX1 + WT, FL, FL + LAND_H, LAND_Z0 - 0.2, TZ1 + WT)                           # east
	_slab(TX0, COR_X.x, FL, FL + LAND_H, TZ1, TZ1 + WT)                                      # south, the mouth in it
	_slab(COR_X.y, TX1, FL, FL + LAND_H, TZ1, TZ1 + WT)
	_slab(COR_X.x, COR_X.y, FL + 2.0, FL + LAND_H, TZ1, TZ1 + WT)                           # v0.5: the mouth 2.0 high
	_slab(TX0 - WT, TX1 + WT, FL + LAND_H, FL + LAND_H + 0.2, LAND_Z0 - 0.2, TZ1 + WT, STONE_D)   # the vault (flat in blockout)
	_courses(Vector3(TX0, 0, LAND_Z0), Vector3(0, 0, 1), Vector3(1, 0, 0), STAIR.y - STAIR_R - LAND_Z0, FL, FL + LAND_H)   # up to the stair
	_courses(Vector3(TX1, 0, LAND_Z0), Vector3(0, 0, 1), Vector3(-1, 0, 0), TZ1 - LAND_Z0, FL, FL + LAND_H)
	_partition(true)
	_door_closed()
	_lantern(VP_LAND, FL, 0.0, 3.0)
	_obj("")
	if _want_patch("quiet_door_open"):
		b.patch_begin("quiet_door_open", ["VP-TOW-LANDING"], ["cu_quiet_door"])
		_door_leaf_open()
		b._omni(Vector3(DOOR.x + 0.3, FL + 0.5, PART.x - 0.9), Color("#FFC888"), 0.8, 2.5, false)
		b.patch_end()
	b._geo = b._geo_root


## The wall between the landing and the chamber with the doorway of П37 (in the landing's room or the chamber's).
func _partition(landing_side: bool) -> void:
	_obj("z12_partition")
	var x0 := DOOR.x - DOOR_W * 0.5
	var x1 := DOOR.x + DOOR_W * 0.5
	var top := FL + (LAND_H if landing_side else QUIET_H)
	_slab(TX0, x0, FL, top, PART.x, PART.y)
	_slab(x1, TX1, FL, top, PART.x, PART.y)
	_slab(x0, x1, FL + DOOR_H, top, PART.x, PART.y)
	_slab(x0 - 0.06, x0, FL, FL + DOOR_H, PART.x - 0.02, PART.y + 0.02, STONE_D)         # the jambs
	_slab(x1, x1 + 0.06, FL, FL + DOOR_H, PART.x - 0.02, PART.y + 0.02, STONE_D)


## П37 shut (seen from the landing, +z side): oak planks, three iron straps, the ring, the plate with the owl and the
## four discs at 1.3, the food hatch 0.25 × 0.2 at 0.9 bolted from outside; no light under it (5.5).
func _door_closed() -> void:
	var hide: Node3D = b.patch_hide_begin(["quiet_door_open"])
	hide.name = "before_quiet_door_open"
	_obj("z12_door")
	var z := PART.y - 0.04
	b.box(Vector3(DOOR.x, FL + DOOR_H * 0.5, z), Vector3(DOOR_W - 0.02, DOOR_H - 0.01, 0.07), OAK)
	for k in 3:
		b.box(Vector3(DOOR.x, FL + 0.3 + k * 0.7, z + 0.04), Vector3(DOOR_W - 0.04, 0.06, 0.012), IRON, 0.0, false)
	b.torus_at(Vector3(DOOR.x + 0.26, FL + 1.0, z + 0.06), 0.008, 0.05, b._mat2(IRON.lightened(0.2), 0.4, 0.7)).rotation_degrees = Vector3(90, 0, 0)
	_obj("z12_door_plate")
	var pc := Vector3(DOOR.x, FL + 1.3, z + 0.05)
	b.box(pc, Vector3(0.34, 0.34, 0.012), BRASS.darkened(0.35), 0.0, false)
	_sign(pc + Vector3(0, 0, 0.007), Vector3.RIGHT, Vector3.UP, 0.09, 1, BRASS.lightened(0.2))
	for k in 4:                                          # the four discs round the owl (QUIET-01): top, right, bottom, left
		var a := k * PI * 0.5
		var dc := pc + Vector3(sin(a) * 0.12, cos(a) * 0.12, 0.012)
		var dm: MeshInstance3D = b.disc(dc, 0.04, 0.012, 0.0, BRASS)
		dm.material_override = b._mat2(BRASS, 0.3, 0.8, 0.05)
	_obj("z12_door_hatch")
	b.box(Vector3(DOOR.x, FL + 0.9, z + 0.045), Vector3(0.25, 0.2, 0.012), OAK.darkened(0.3), 0.0, false)
	b.box(Vector3(DOOR.x + 0.08, FL + 0.9, z + 0.06), Vector3(0.18, 0.03, 0.02), IRON, 0.0, false)      # the bolt
	_obj("")
	b.patch_end()


## П37 open: the leaf swung out onto the landing on its west hinge (Tarn: «только дверь не закрывай»).
func _door_leaf_open() -> void:
	var hinge := Vector3(DOOR.x - DOOR_W * 0.5, FL + DOOR_H * 0.5, PART.y + 0.02)
	var dir := Vector3(cos(deg_to_rad(80.0)), 0, sin(deg_to_rad(80.0)))       # towards the landing (+z), a little east
	var c := hinge + dir * (DOOR_W * 0.5)
	var bs := Basis(Vector3.UP, -atan2(dir.z, dir.x))
	b.obox(c, Vector3(DOOR_W - 0.02, DOOR_H - 0.01, 0.07), bs, _mat(OAK))
	for k in 3:
		b.obox(c + Vector3(0, -DOOR_H * 0.5 + 0.3 + k * 0.7, 0), Vector3(DOOR_W - 0.04, 0.06, 0.08), bs, _mat(IRON))


# ================================================================== the newel stair П38 and its grates (4.1; G1, G2, П39)

func _stair() -> void:
	b._room("z12stair")
	_obj("z12_stair")
	var o := Vector3(STAIR.x, 0, STAIR.y)
	b.cyl(Vector3(o.x, FL, o.z), 0.1, MECH_TOP - FL, STONE_D, true, 10)                    # the newel, all the way up
	var y := FL
	var k := 0
	while y < FM + 3.0:
		var a := deg_to_rad(90.0 + k * 22.5)                                              # winders, anticlockwise up
		var c := o + Vector3(cos(a), 0, sin(a)) * (STAIR_R * 0.5 + 0.05)
		c.y = y + 0.05
		b.obox(c, Vector3(STAIR_R - 0.05, 0.1, 0.3), Basis(Vector3.UP, -a), _mat(STONE.darkened(0.05 + 0.04 * (k % 2))))
		y += 0.19
		k += 1
	_obj("z12_grate_g1")
	# G1 over the first turn (FL + 2.4): raised now, comes down in zone 13 (lock mode, slice-13-spec 7.3)
	var g1: Node3D = b.patch_hide_begin(["grate_g1_down"])
	g1.name = "before_grate_g1_down"
	_stair_grate(G1_Y, false)
	b.patch_end()
	if _want_patch("grate_g1_down"):
		b.patch_begin("grate_g1_down", ["VP-TOW-LANDING"], [])
		_stair_grate(G1_Y, true)
		b.patch_end()
	_obj("")
	b._geo = b._geo_root


# ================================================================== the Silent Chamber (VP-QUIET-1, 4.1, 5.2)

func _chamber() -> void:
	b._room("z12quiet")
	_obj("z12_quiet_floor")
	_slab(TX0, TX1, FL - 0.25, FL, TZ0, PART.y, FLOOR_C)
	_obj("z12_quiet_walls")
	_slab(TX0 - WT, TX0, FL, FL + QUIET_H, TZ0 - WT, PART.y)
	_slab(TX1, TX1 + WT, FL, FL + QUIET_H, TZ0 - WT, PART.y)
	_slab(TX0, TX1, FL, FL + QUIET_H, TZ0 - WT, TZ0)
	_slab(TX0 - WT, TX1 + WT, FL + QUIET_H, FL + QUIET_H + 0.2, TZ0 - WT, PART.y, STONE_D)
	_courses(Vector3(TX0, 0, TZ0), Vector3(0, 0, 1), Vector3(1, 0, 0), PART.x - TZ0, FL, FL + QUIET_H)
	_courses(Vector3(TX1, 0, TZ0), Vector3(0, 0, 1), Vector3(-1, 0, 0), PART.x - TZ0, FL, FL + QUIET_H)
	_courses(Vector3(TX0, 0, TZ0), Vector3(1, 0, 0), Vector3(0, 0, 1), TX1 - TX0, FL, FL + QUIET_H)
	_partition(false)
	# the doorway open: the leaf swung out onto the landing (the landing's room is seen through it)
	_obj("z12_quiet_bench")
	_slab(TX1 - 0.45, TX1, FL, FL + 0.42, -55.3, -53.9, PLANK)                           # the bench by the east wall
	_slab(TX1 - 0.5, TX1 - 0.05, FL + 0.42, FL + 0.48, -55.2, -54.0, Color("#6A6050"))   # a folded blanket
	_obj("z12_quiet_notes")
	_notes()
	_obj("z12_quiet_bowl")
	var bw := Vector3(7.4, FL, -53.8)
	b.cyl(bw + Vector3(0, 0, -0.05), 0.11, 0.05, CLAY, false, 14)                         # the bowl
	b.ellipsoid(bw + Vector3(0.02, 0.05, -0.05), Vector3(0.06, 0.025, 0.04), BREAD)       # a crust of the bread
	b.cyl(bw + Vector3(0.2, 0, -0.08), 0.04, 0.09, CLAY.lightened(0.15), false, 10)        # the mug
	b.cyl(bw + Vector3(-0.22, 0, -0.1), 0.07, 0.24, CLAY.darkened(0.15), false, 12)        # the jug
	_obj("z12_quiet_candle")
	var cd := bw + Vector3(0.38, 0, -0.06)
	b.cyl(cd, 0.04, 0.012, IRON, false, 10)
	b.cyl(cd + Vector3(0, 0.012, 0), 0.018, 0.05, WAX, false, 8)
	var fl: MeshInstance3D = b.ellipsoid(cd + Vector3(0, 0.075, 0), Vector3(0.006, 0.014, 0.006), Color("#FFD080"))
	fl.material_override = b._mat2(Color("#FFD080"), 0.2, 0.2, 3.0)
	var cl: OmniLight3D = b._omni(cd + Vector3(0, 0.1, 0), Color("#FFC070"), 0.9, 4.0, true)
	cl.omni_attenuation = 1.6
	_obj("")
	# Tarn on the bench (fig_tarn, seated, 1.35 m from the eye, at 90°)
	var tarn: Node3D = _figure("tarn_quiet", "fig_tarn", Vector3(9.0, FL, -54.6), 270.0, "NPC-QUIET-TARN", ["VP-QUIET-1"],
			true, 0.75, 0.6)
	_tarn_seated(tarn)
	_lantern(VP_QUIET, FL, 270.0, 2.2)
	b._geo = b._geo_root


## A blockout figure with its sprite (as blockout_zone9.gd _figure; the render guard knows the sprites by this call):
## the anchor sits `ah` above the floor (seated Tarn: 0.75), radius `ar`.
func _figure(sprite: String, fig_id: String, pos: Vector3, heading: float, anchor: String, vps: Array, tap: bool = true,
		ah: float = 0.85, ar: float = 0.85) -> Node3D:
	var fig: Node3D = b.person(fig_id, pos, heading)
	fig.name = sprite
	fig.set_meta("sprite", sprite)
	fig.set_meta("figure", fig_id)
	fig.set_meta("anchor", anchor)
	fig.set_meta("vps", vps)
	fig.set_meta("tap", tap)
	b.anchor(anchor, pos + Vector3(0, ah, 0), vps, ar)
	return fig


## The charcoal notes on the west wall (x 6.05, z −55.3…−53.9, 0.8…1.9): rows of small clock faces with two hands,
## some rows crossed out, some ticked (QUIET-02 draws its own screen; here only the look of the wall).
func _notes() -> void:
	var x := TX0 + 0.005
	var rows := 6
	for r in rows:
		var y := FL + 1.85 - r * 0.19
		for c in 6:
			var z := -55.2 + c * 0.22
			var o := Vector3(x, y, z)
			var ring: MeshInstance3D = b.torus_at(o, 0.004, 0.06, _mat(CHAR))
			ring.rotation_degrees = Vector3(0, 0, 90)
			var ha := deg_to_rad(float((r * 37 + c * 71) % 360))
			b.obox(o + Vector3(0.002, cos(ha) * 0.025, -sin(ha) * 0.025), Vector3(0.002, 0.05, 0.006), Basis(Vector3.RIGHT, ha), _mat(CHAR))
		if r in [1, 3]:
			b.obox(Vector3(x + 0.004, y, -54.65), Vector3(0.002, 0.008, 1.35), Basis(Vector3.RIGHT, 0.05), _mat(CHAR))     # crossed
		if r in [4]:
			b.obox(Vector3(x + 0.004, y - 0.02, -53.98), Vector3(0.002, 0.008, 0.06), Basis(Vector3.RIGHT, 0.7), _mat(CHAR))  # the tick
			b.obox(Vector3(x + 0.004, y + 0.01, -53.93), Vector3(0.002, 0.008, 0.1), Basis(Vector3.RIGHT, -0.9), _mat(CHAR))


## Tarn, old and weak, seated on the bench (the bench in the world): an old dark suit gone grey with dust, the
## waistcoat, a white beard, the hands on the knees; no brass on him — the signet he gives to Clara.
func _tarn_seated(fig: Node3D) -> void:
	var suit := _mat(Color("#4A4642"))
	var skin := _mat(Color("#B89C84"))
	var white := _mat(Color("#9C9890"))                  # QA Н-6: grey-white, not a blown-out patch in the lantern
	for sx in [-0.09, 0.09]:
		b._part_capsule(fig, Vector3(sx, 0.47, 0.05), Vector3(sx, 0.47, -0.3), 0.075, suit)          # thighs
		b._part_capsule(fig, Vector3(sx, 0.44, -0.32), Vector3(sx, 0.06, -0.36), 0.05, suit)         # shins
		b._part_box(fig, Vector3(sx, 0.03, -0.42), Vector3(0.09, 0.05, 0.2), _mat(Color("#1E1A18")), 0.0)
	b._part_capsule(fig, Vector3(0, 0.6, 0.12), Vector3(0, 1.0, 0.04), 0.17, suit)                    # torso, a little bent
	b._part_box(fig, Vector3(0, 0.88, -0.1), Vector3(0.2, 0.3, 0.03), _mat(Color("#3A3632")), 0.0)    # waistcoat
	for sx in [-1.0, 1.0]:
		b._part_capsule(fig, Vector3(sx * 0.2, 1.0, 0.05), Vector3(sx * 0.17, 0.66, -0.12), 0.055, suit)
		b._part_capsule(fig, Vector3(sx * 0.17, 0.66, -0.12), Vector3(sx * 0.11, 0.52, -0.3), 0.045, suit)
		b._part_sphere(fig, Vector3(sx * 0.11, 0.5, -0.33), Vector3(0.045, 0.03, 0.05), skin)
	b._part_sphere(fig, Vector3(0, 1.17, -0.02), Vector3(0.1, 0.12, 0.1), skin)                       # head
	b._part_sphere(fig, Vector3(0, 1.22, 0.02), Vector3(0.105, 0.075, 0.105), white)                  # white hair
	b._part_sphere(fig, Vector3(0, 1.09, -0.08), Vector3(0.075, 0.07, 0.05), white)                   # beard


# ================================================================== the mechanism room (VP-MECH-1, 4.1, 5.3)

func _mech_room() -> void:
	b._room("z12mech")
	_obj("z12_mech_floor")
	_slab(TX0, TX1, FM - 0.25, FM, TZ0, TZ1, PLANK.darkened(0.25))
	_slab(STAIR.x - STAIR_R, STAIR.x + STAIR_R, FM - 0.25, FM, STAIR.y - STAIR_R, STAIR.y + STAIR_R, DARK, false)   # the well
	_obj("z12_mech_walls")
	_tower_walls(FM, MECH_TOP + 0.3)
	_courses(Vector3(TX0, 0, TZ0), Vector3(0, 0, 1), Vector3(1, 0, 0), STAIR.y - STAIR_R - TZ0, FM, MECH_TOP)
	_courses(Vector3(TX1, 0, TZ0), Vector3(0, 0, 1), Vector3(-1, 0, 0), TZ1 - TZ0, FM, MECH_TOP)
	_cage()
	_great_dial()
	_frame()
	_panel()
	_high_lever()
	_keys()
	_obj("z12_mech_ceiling")
	_grate_ceiling()
	_obj("z12_grate_p39")
	var p: Node3D = b.patch_hide_begin(["grate_p39_open"])
	p.name = "before_grate_p39_open"
	_stair_grate(P39_Y, true)
	b.patch_end()
	if _want_patch("grate_p39_open"):
		b.patch_begin("grate_p39_open", ["VP-MECH-1"], ["cu_tow_grate_p39"])
		_stair_grate(P39_Y, false)
		b.patch_end()
	_obj("")
	_lantern(VP_MECH, FM, 0.0, 4.5)
	# the cold moonlight from above through the belfry's louvres (4.4)
	var mo: SpotLight3D = b._spot(Vector3(7.75, MECH_TOP + 1.8, -53.75), Vector3(7.75, FM, -53.75), MOON, 1.4, 50.0, true, 9.0)
	mo.light_energy = 1.2
	b._geo = b._geo_root


## The clockwork in its cage (1.2 × 0.9 × 1.3, centre (7.75; −54.4)), the setting dial on the south side (MECH-04)
## with the rod up to the hands.
func _cage() -> void:
	_obj("z12_cage")
	var c := CAGE
	var hx := 0.6
	var hz := 0.45
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			b.box(c + Vector3(sx * hx, 0.65, sz * hz), Vector3(0.05, 1.3, 0.05), IRON)
	for yy in [0.05, 1.28]:
		b.box(c + Vector3(0, yy, -hz), Vector3(1.2, 0.04, 0.04), IRON, 0.0, false)
		b.box(c + Vector3(0, yy, hz), Vector3(1.2, 0.04, 0.04), IRON, 0.0, false)
		b.box(c + Vector3(-hx, yy, 0), Vector3(0.04, 0.04, 0.9), IRON, 0.0, false)
		b.box(c + Vector3(hx, yy, 0), Vector3(0.04, 0.04, 0.9), IRON, 0.0, false)
	var bm: StandardMaterial3D = b._mat2(BRASS, 0.35, 0.8, 0.05)
	for k in 4:                                           # wheels inside
		var wm: MeshInstance3D = b.disc(c + Vector3(-0.35 + k * 0.23, 0.5 + 0.12 * (k % 2), 0), 0.12 + 0.04 * (k % 2), 0.025, 0.0, BRASS)
		wm.material_override = bm
	_obj("z12_setdial")
	var sd := SETDIAL
	var face: MeshInstance3D = b.disc(sd + Vector3(0, 0, 0.01), 0.175, 0.02, 0.0, Color("#E8E0C8"))
	face.rotation_degrees = Vector3(90, 0, 0)
	for k in 12:
		var a := k * TAU / 12.0
		b.box(sd + Vector3(sin(a) * 0.15, cos(a) * 0.15, 0.025), Vector3(0.012, 0.025, 0.004), BO.INK, 0.0, false)
	b.obox(sd + Vector3(0, 0.05, 0.03), Vector3(0.012, 0.1, 0.004), Basis.IDENTITY, _mat(BO.INK))
	b.obox(sd + Vector3(0, 0.035, 0.032), Vector3(0.016, 0.07, 0.004), Basis.IDENTITY, _mat(BO.INK))
	# the drive to the hands (v0.5 п. 7: on the dial's axis, never beside it — a rod off the centre read as a third
	#   hand): a short round shaft out of the dial's centre into a bevel box, from the box a rod down below the dial's
	#   rim and low across to the setting dial. Thick, lighter iron, the box — so nothing of it reads as a flat hand.
	var rod := IRON.lightened(0.25)
	var box := Vector3(7.75, DIAL_Y, TZ1 - 0.6)
	var low := FM + 1.35
	var sh: MeshInstance3D = b.cyl(Vector3.ZERO, 0.035, 0.44, rod, false, 10)
	sh.transform = Transform3D(Basis(Vector3(1, 0, 0), PI * 0.5), Vector3(box.x, box.y, (box.z + TZ1 - 0.16) * 0.5))
	b.box(box, Vector3(0.2, 0.2, 0.2), IRON.darkened(0.25), 0.0, false)
	b.box(Vector3(box.x, (low + box.y - 0.1) * 0.5, box.z), Vector3(0.05, box.y - 0.1 - low, 0.05), rod, 0.0, false)
	b.box(Vector3(box.x, low, (box.z + sd.z) * 0.5), Vector3(0.05, 0.05, box.z - sd.z + 0.05), rod, 0.0, false)
	b.box(Vector3(sd.x, (sd.y + low) * 0.5 + 0.05, sd.z), Vector3(0.04, low - sd.y + 0.1, 0.04), rod, 0.0, false)


## The great dial from inside (south wall z −52.05, centre y 19.5): matt glass, the numerals mirrored, the hands.
func _great_dial() -> void:
	# QA С-7: the back of the great dial reads as one — pale frosted glass lit from outside (the evening), the twelve
	#   marks and the hands dark on it, mirrored (seen from inside, anticlockwise); an iron ring and the hands' arbor
	_obj("z12_great_dial")
	var c := Vector3(7.75, DIAL_Y, TZ1 - 0.04)
	var g: MeshInstance3D = b.disc(c, 1.2, 0.02, 0.0, GLASS)
	g.rotation_degrees = Vector3(90, 0, 0)
	g.material_override = b._mat2(Color("#D8D2C0"), 0.9, 0.0, 0.35)
	# the iron ring (TorusMesh radii are its inner / outer edges — 0.04…1.2 was the «brown sack» of QA С-7)
	b.torus_at(c + Vector3(0, 0, -0.02), 1.17, 1.25, _mat(IRON)).rotation_degrees = Vector3(90, 0, 0)
	var ink := _mat(CHAR)
	for k in 12:
		var a := -k * TAU / 12.0                                                          # mirrored: anticlockwise
		var long := 0.3 if k % 3 == 0 else 0.18
		b.obox(c + Vector3(sin(a) * (1.08 - long * 0.5), cos(a) * (1.08 - long * 0.5), -0.03),
			Vector3(0.07 if k % 3 == 0 else 0.045, long, 0.01), Basis(Vector3(0, 0, 1), -a), ink)
	# the numerals painted on the outside face, seen through the glass from inside — mirrored (spec 6.6: «цифры видны
	#   зеркально сквозь стекло»): a two-sided label facing out, read from its back
	for k in range(1, 13):
		var na := k * TAU / 12.0                                                          # clockwise from outside
		var l := Label3D.new()
		l.text = str(k)
		l.font_size = 64
		l.pixel_size = 0.2 / 64.0
		l.modulate = Color("#2A1E14")
		l.outline_size = 0
		l.shaded = false
		l.double_sided = true
		l.position = c + Vector3(sin(na) * 0.78, cos(na) * 0.78, -0.035)
		l.set_meta("obj_id", "z12_great_dial")
		b._geo.add_child(l)
	# the hands at 12:00 (the clock stopped; values PZ-MECH-04 start)
	b.obox(c + Vector3(0, 0.25, -0.045), Vector3(0.07, 0.5, 0.015), Basis.IDENTITY, ink)
	b.obox(c + Vector3(0, 0.4, -0.05), Vector3(0.045, 0.8, 0.015), Basis.IDENTITY, ink)
	b.obox(c + Vector3(0, 0.5, -0.045), Vector3(0.13, 0.13, 0.015), Basis(Vector3(0, 0, 1), PI * 0.25), ink)   # the spade
	b.cyl(c + Vector3(0, 0, -0.12), 0.05, 0.1, IRON, false, 10).rotation_degrees = Vector3(90, 0, 0)


## The drive frame on the east wall (x 9.45, z −55.2…−52.5) and the vertical shaft from the boiler coming out of the
## floor at (9.1; −55.1) (MECH-01): a gap where one wheel is missing, the pawls, the tray of spare wheels.
func _frame() -> void:
	_obj("z12_frame")
	var x := TX1 - 0.05
	b.box(Vector3(x - 0.04, FM + 1.0, -53.85), Vector3(0.08, 1.8, 2.7), OAK.darkened(0.2))
	b.cyl(Vector3(9.1, FM, -55.1), 0.06, 1.6, IRON, true, 10)
	var bm: StandardMaterial3D = b._mat2(BRASS, 0.35, 0.8, 0.05)
	for k in 4:
		var z := -54.9 + k * 0.6
		if k == 2:
			b.cyl(Vector3(x - 0.12, FM + 1.2, z), 0.02, 0.1, IRON, false, 8).rotation_degrees = Vector3(0, 0, 90)   # the empty axle
			continue
		var w: MeshInstance3D = b.disc(Vector3(x - 0.12, FM + 1.2 + 0.1 * (k % 2), z), 0.18 + 0.05 * (k % 2), 0.04, 0.0, BRASS)
		w.rotation_degrees = Vector3(0, 0, 90)
		w.material_override = bm
	for k in 3:                                           # the pawls
		b.obox(Vector3(x - 0.16, FM + 1.55, -54.6 + k * 0.6), Vector3(0.03, 0.18, 0.04), Basis(Vector3.RIGHT, 0.4), _mat(IRON))
	b.box(Vector3(x - 0.25, FM + 0.6, -53.4), Vector3(0.35, 0.05, 0.6), PLANK)               # the tray
	for k in 3:
		var w: MeshInstance3D = b.disc(Vector3(x - 0.25, FM + 0.64, -53.6 + k * 0.2), 0.08 + 0.02 * k, 0.02, 0.0, BRASS)
		w.material_override = bm


## The «lock» panel on the north wall (z −55.45, x 6.4…9.1) behind glass: levers and wheels with signs, the links.
func _panel() -> void:
	_obj("z12_panel")
	var z := TZ0 + 0.05
	b.box(Vector3(7.75, FM + 1.3, z + 0.03), Vector3(2.7, 1.3, 0.06), OAK.darkened(0.1))
	var signs := [1, 3, 4, 5, 6, 7, 8]
	for k in signs.size():
		var x := 6.65 + k * 0.37
		var o := Vector3(x, FM + 1.55, z + 0.07)
		b.box(o, Vector3(0.22, 0.22, 0.01), Color("#D8CCB0"), 0.0, false)
		_sign(o + Vector3(0, 0, 0.006), Vector3.RIGHT, Vector3.UP, 0.14, int(signs[k]), BO.INK)
		if k % 2 == 0:
			b.box(o + Vector3(0, -0.4, 0.04), Vector3(0.04, 0.3, 0.04), IRON, 0.0, false)          # a lever
			b.ellipsoid(o + Vector3(0, -0.25, 0.06), Vector3(0.035, 0.035, 0.035), BRASS)
		else:
			var w: MeshInstance3D = b.disc(o + Vector3(0, -0.38, 0.04), 0.1, 0.03, 0.0, IRON)      # a wheel
			w.rotation_degrees = Vector3(90, 0, 0)
	for k in 3:                                           # the links (thin rods behind the glass)
		b.obox(Vector3(7.2 + k * 0.55, FM + 1.0, z + 0.065), Vector3(0.6, 0.012, 0.01), Basis(Vector3.BACK, 0.25 * (k - 1)), _mat(IRON))
	var gl: MeshInstance3D = b.box(Vector3(7.75, FM + 1.3, z + 0.1), Vector3(2.6, 1.2, 0.01), GLASS, 0.0, false)
	gl.material_override = b._mat2(GLASS, 0.1, 0.9, 0.0, 0.18)


## The high lever (6.5; FM + 2.8; −55.2) under the bell wheel — out of Clara's reach (~2.1); a hook eye on its end.
func _high_lever() -> void:
	_obj("z12_highlever")
	var p := HIGH_LEVER
	var wm: MeshInstance3D = b.disc(p + Vector3(0, 0.5, -0.1), 0.35, 0.05, 0.0, IRON)
	wm.rotation_degrees = Vector3(90, 0, 0)
	b.box(p + Vector3(0, 0.5, -0.2), Vector3(0.08, 0.08, 0.2), IRON, 0.0, false)
	b.obox(p + Vector3(0.12, 0.2, 0), Vector3(0.05, 0.7, 0.05), Basis(Vector3.BACK, -0.5), _mat(IRON))
	b.torus_at(p + Vector3(0.28, -0.08, 0), 0.01, 0.04, _mat(IRON.lightened(0.2)))
	b.box(p + Vector3(-0.1, 0.25, -0.05), Vector3(0.18, 0.04, 0.01), Color("#D8CCB0"), 0.0, false)    # the mode plate


## The bell handles on the west wall (x 6.05, z −54.9…−53.5 — v0.3: clear of the stair, FM + 0.9): five pull
## handles, a wire from each up to the bells; the handles' shapes (easy), the casing and its wiring plate (hard) are
## the MECH-05 screen's (the levels differ, the panorama is one), here plain.
func _keys() -> void:
	_obj("z12_keys")
	var x := TX0 + 0.05
	b.box(Vector3(x + 0.02, FM + 0.9, (KEYS_Z.x + KEYS_Z.y) * 0.5), Vector3(0.05, 0.35, KEYS_Z.y - KEYS_Z.x), OAK.darkened(0.2))
	var step := (KEYS_Z.y - KEYS_Z.x) / 5.0
	for k in 5:
		var z := KEYS_Z.x + step * (k + 0.5)
		b.box(Vector3(x + 0.14, FM + 0.9, z), Vector3(0.22, 0.05, 0.05), IRON, 0.0, false)
		b.ellipsoid(Vector3(x + 0.27, FM + 0.9, z), Vector3(0.04, 0.05, 0.05), OAK.lightened(0.2))
		b.box(Vector3(x + 0.03, (FM + 1.1 + MECH_TOP) * 0.5, z), Vector3(0.008, MECH_TOP - FM - 1.1, 0.008), IRON, 0.0, false)


## The grated ceiling (MECH_TOP) the bells hang above; the well of the stair left open.
func _grate_ceiling() -> void:
	var mat: StandardMaterial3D = b._mat2(IRON, 0.6, 0.5)
	var x := TX0
	while x <= TX1:
		b.obox(Vector3(x, MECH_TOP, (TZ0 + TZ1) * 0.5), Vector3(0.04, 0.05, TZ1 - TZ0), Basis.IDENTITY, mat)
		x += 0.25
	var z := TZ0
	while z <= TZ1:
		b.obox(Vector3((TX0 + TX1) * 0.5, MECH_TOP, z), Vector3(TX1 - TX0, 0.05, 0.04), Basis.IDENTITY, mat)
		z += 0.25


## The belfry over the grated ceiling (21.8…24.0): five bells in a ring, position 0 over the stair, the positions
## clockwise seen from below (6.8, v0.3). Which colour hangs where is values' PZ-MECH-05.<lvl>.bells — different by
## level and by test / release — so the hammers' tags here are plain; the MECH-05 screen draws the colours and shapes.
func _belfry() -> void:
	b._room("z12mech")
	_obj("z12_bells")
	var c := Vector3(7.75, 22.6, -53.75)
	var a0 := atan2(STAIR.y - c.z, STAIR.x - c.x)          # towards the stair
	for k in 5:
		var a := a0 - k * TAU / 5.0                          # clockwise from below = anticlockwise seen from above
		var p := c + Vector3(cos(a), 0, sin(a)) * 1.1
		var bell: MeshInstance3D = b.cyl(p, 0.32, 0.5, BRASS.darkened(0.15), false, 16, 0.14)
		bell.material_override = b._mat2(BRASS.darkened(0.15), 0.35, 0.8, 0.03)
		b.box(p + Vector3(0, -0.12, 0), Vector3(0.06, 0.1, 0.06), IRON.lightened(0.3), 0.0, false)   # the hammer's tag
	_tower_walls(MECH_TOP + 0.3, 24.0, STONE_D)
	for k in 4:                                           # the louvres (dark slots, the moon's light comes through)
		var y := 22.4 + k * 0.35
		b.box(Vector3(TX0 - 0.26, y, -53.75), Vector3(0.04, 0.05, 1.6), DARK, 0.0, false)
	_obj("")
	b._geo = b._geo_root


# ================================================================== the vestibule at F and G2 (decision 87 п. 4)

## The blind vestibule by the tower's outer door at F (4.1: the stair goes through it, the player does not see it in
## zone 12). G2 over it at F + 2.6 (slice-13-spec 7.3, «на высоте F + 2,6»): raised in zone 12, lowered together with
## G1 in zone 13's lock mode (layer grate_g2_down, flag ev.EV-TOWER-LOCK — zone 13 sets it in EV-FELIX-RUNS; it
## lowers G1 too). The vestibule x 6.0…8.5, z −53.6…−52.0 by zone 1's outer door (7.75; −51.5) — spec v0.3 п. 9.
func _vestibule() -> void:
	b._room("z12tambour")
	_obj("z12_tambour")
	# the floor at F round the stair (it goes through), the shaft's wall on the east (x 8.5): the vestibule is x 6…8.5
	_slab(STAIR.x + STAIR_R, 8.5, F - 0.25, F, TZ0, TZ1, FLOOR_C)
	_slab(TX0, STAIR.x + STAIR_R, F - 0.25, F, TZ0, STAIR.y - STAIR_R, FLOOR_C)
	_slab(8.4, 8.5, F, F + 3.2, TZ0, TZ1, STONE)
	_wslab(TX0 - SKIN, TX0, F, F + 3.2, TZ0 - SKIN, TZ1 + SKIN, STONE)                # west, north, south skins
	_slab(TX0, 8.4, F, F + 3.2, TZ0 - SKIN, TZ0, STONE)
	_slab(TX0, 7.2, F, F + 3.2, TZ1, TZ1 + SKIN, STONE)
	_slab(8.3, 8.4, F, F + 3.2, TZ1, TZ1 + SKIN, STONE)
	_slab(7.2, 8.3, 2.55, F + 3.2, TZ1, TZ1 + SKIN, STONE)
	_slab(TX0 - WT, TX1 + WT, F + 3.2, F + 3.4, TZ0 - WT, TZ1 + WT, STONE_D)
	_slab(STAIR.x - STAIR_R, STAIR.x + STAIR_R, F + 3.2, F + 3.4, STAIR.y - STAIR_R, STAIR.y + STAIR_R, DARK, false)
	# the outer door from inside: zone 1's door on the south face (x 7.75, z −51.47, 1.1 × 2.4 from the ground), here
	# its inner leaf in the opening of the south wall, shut and barred (zone 13: the way out at dawn)
	var dz := TZ1 + 0.06
	_slab(7.2, 8.3, 0.0, F, TZ1, TZ1 + WT, STONE_D)
	b.box(Vector3(7.75, F + 0.85, dz), Vector3(1.1, 1.7, 0.07), OAK)
	for k in 3:
		b.box(Vector3(7.75, F + 0.25 + k * 0.6, dz - 0.04), Vector3(1.06, 0.06, 0.012), IRON, 0.0, false)
	b.box(Vector3(7.75, F + 0.9, dz - 0.08), Vector3(1.3, 0.07, 0.05), IRON)                          # the bar
	b.box(Vector3(7.2 - 0.06, F + 0.9, dz - 0.06), Vector3(0.06, 0.12, 0.08), IRON, 0.0, false)
	b.box(Vector3(8.3 + 0.06, F + 0.9, dz - 0.06), Vector3(0.06, 0.12, 0.08), IRON, 0.0, false)
	_obj("z12_grate_g2")
	var g: Node3D = b.patch_hide_begin(["grate_g2_down"])
	g.name = "before_grate_g2_down"
	_stair_grate(G2_Y, false)
	b.patch_end()
	if _want_patch("grate_g2_down"):
		b.patch_begin("grate_g2_down", [], ["cu_tower_tambour"])
		_stair_grate(G2_Y, true)
		b.patch_end()
	var l: OmniLight3D = b._omni(Vector3(7.75, F + 2.2, -53.5), LANTERN, 1.2, 6.0, true)
	l.omni_attenuation = 1.5
	_obj("")
	b._geo = b._geo_root


# ================================================================== viewpoints, anchors, exits (5.1–5.3)

func _viewpoints() -> void:
	b.vp("VP-TOW-LANDING", VP_LAND.x, VP_LAND.y, 0.0, true, FL)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["z12land", "z12stair", "z12quiet"])   # v0.5 п. 6: Room_pass2 (the dark shell) not in this bake
	m.set_meta("exposure", 0.3)
	m.set_meta("panorama", "pan_tow_landing")
	b.vp("VP-QUIET-1", VP_QUIET.x, VP_QUIET.y, 270.0, true, FL)
	m = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["z12quiet", "z12land", "z12stair"])
	m.set_meta("exposure", 0.3)
	m.set_meta("panorama", "pan_quiet_1")
	b.vp("VP-MECH-1", VP_MECH.x, VP_MECH.y, 0.0, true, FM)
	m = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["z12mech", "z12stair"])
	m.set_meta("exposure", 0.32)
	m.set_meta("panorama", "pan_mech_1")
	# the landing (5.1)
	var p := Vector3(DOOR.x, FL + 1.3, PART.y + 0.02)
	b.anchor("HS-TOW-DOOR", p, ["VP-TOW-LANDING"], _r_at(VP_LAND, p, 16.0))
	p = Vector3(DOOR.x, FL + 0.9, PART.y + 0.02)
	b.anchor("HS-TOW-HATCH", p, ["VP-TOW-LANDING"], _r_at(VP_LAND, p, 9.0))
	_exit("VP-TOW-LANDING", "VP-QUIET-1", Vector3(DOOR.x, FL + 1.8, PART.y + 0.05))     # over the door (after П37)
	_exit("VP-TOW-LANDING", "VP-MECH-1", Vector3(STAIR.x, FL + 1.4, STAIR.y))
	# the mark at the corridor's mouth (z −51.7): further along it zone 11's maze-step walls (x 7.35…7.85, from z −51.5,
	# down to FL + 0.6) stand in the corridor of spec 4.1 — a question for the LD / programmer 2 (report)
	# HS-TOW-BACK: v0.5 п. 5 gives (6.95; FL + 1.45; −51.6), but from the landing's eye (7.95; −52.25) that point is behind
	#   the mouth's east jamb (x 7.45) — the mark in the mouth's opening instead, as near to it as is seen
	_exit("VP-TOW-LANDING", "VP-PASS-2", Vector3(7.15, FL + 1.45, -51.9))
	# the chamber (5.2)
	p = Vector3(TX0 + 0.02, FL + 1.35, -54.6)
	b.anchor("HS-QUIET-WALL", p, ["VP-QUIET-1"], _r_at(VP_QUIET, p, 30.0))
	p = Vector3(7.45, FL + 0.08, -53.85)
	b.anchor("HS-QUIET-BOWL", p, ["VP-QUIET-1"], 0.22)
	_exit("VP-QUIET-1", "VP-TOW-LANDING", Vector3(DOOR.x, FL + 1.45, PART.y + 0.2))
	# the mechanism room (5.3)
	p = Vector3(7.75, FM + 1.3, TZ0 + 0.1)
	b.anchor("HS-MECH-PANEL", p, ["VP-MECH-1"], _r_at(VP_MECH, p, 28.0))
	p = Vector3(TX1 - 0.12, FM + 1.2, -53.9)
	b.anchor("HS-MECH-FRAME", p, ["VP-MECH-1"], _r_at(VP_MECH, p, 24.0))
	p = SETDIAL + Vector3(0, 0, 0.03)
	b.anchor("HS-MECH-SETDIAL", p, ["VP-MECH-1"], 0.2)
	p = Vector3(TX0 + 0.25, FM + 0.9, (KEYS_Z.x + KEYS_Z.y) * 0.5)
	b.anchor("HS-MECH-KEYS", p, ["VP-MECH-1"], _r_at(VP_MECH, p, 20.0))
	p = HIGH_LEVER + Vector3(0.15, 0.1, 0)
	b.anchor("HS-MECH-HIGHLEVER", p, ["VP-MECH-1"], _r_at(VP_MECH, p, 12.0))
	p = Vector3(STAIR.x, P39_Y, STAIR.y)
	b.anchor("HS-MECH-GRATE", p, ["VP-MECH-1"], 0.45)
	_exit("VP-MECH-1", "VP-TOW-LANDING", Vector3(STAIR.x + 0.4, FM + 1.35, STAIR.y - 0.05))  # over the near treads (the label on screen)
	# zone 11's east node: the way back to the landing is the maze steps themselves (HS-PASS-MAZE turns into a move
	# after the zone 12 entry, hotspots.yaml mark_when) — no mark of its own there


# ================================================================== close-ups

func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String, light: Dictionary = {}) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), light, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms)
	m.set_meta("vp", key)


func _closeups() -> void:
	var lantern := {"color": LANTERN, "energy": 0.55, "angle": 40.0, "ambient": 0.2}
	var land := ["z12land", "z12stair", "z12quiet"]
	var pc := Vector3(DOOR.x, FL + 1.2, PART.y)
	_cu("cu_quiet_door", pc + Vector3(0.05, 0.1, 1.3), pc + Vector3(0, -0.05, 0), 46.0, land, "VP-TOW-LANDING",
		lantern.merged({"pos": pc + Vector3(0.5, 0.4, 1.0), "target": pc}))
	_cu("cu_quiet_door_open", pc + Vector3(0.05, 0.1, 1.3), pc + Vector3(0, -0.05, 0), 46.0, land, "state:quiet_door_open",
		lantern.merged({"pos": pc + Vector3(0.5, 0.4, 1.0), "target": pc}))
	var qt := ["z12quiet", "z12land"]
	var wc := Vector3(TX0, FL + 1.35, -54.6)
	_cu("cu_quiet_wall", wc + Vector3(1.4, 0.0, 0.0), wc, 52.0, qt, "VP-QUIET-1",
		lantern.merged({"pos": wc + Vector3(1.1, 0.4, 0.5), "target": wc, "energy": 0.9}))
	var bw := Vector3(7.5, FL + 0.05, -53.85)
	_cu("cu_quiet_bowl", bw + Vector3(0.0, 0.75, -0.75), bw, 46.0, qt, "VP-QUIET-1",
		lantern.merged({"pos": bw + Vector3(-0.3, 0.8, -0.6), "target": bw, "energy": 0.8}))
	var mech := ["z12mech", "z12stair"]
	var fr := Vector3(TX1 - 0.12, FM + 1.1, -53.85)
	_cu("cu_mech_frame", Vector3(8.0, FM + 1.45, -52.75), fr, 60.0, mech, "VP-MECH-1",
		lantern.merged({"pos": Vector3(8.3, FM + 1.9, -52.6), "target": fr}))
	var hl := HIGH_LEVER + Vector3(0, 0.2, 0)
	_cu("cu_mech_highlever", Vector3(VP_MECH.x - 0.6, FM + 1.6, -54.0), hl, 44.0, mech, "VP-MECH-1",
		lantern.merged({"pos": Vector3(7.4, FM + 1.8, -54.2), "target": hl}))
	var sd := SETDIAL
	_cu("cu_mech_setdial", sd + Vector3(0.0, 0.25, 0.75), sd, 40.0, mech, "VP-MECH-1",
		lantern.merged({"pos": sd + Vector3(0.4, 0.5, 0.7), "target": sd}))
	var gd := Vector3(7.75, DIAL_Y, TZ1)
	_cu("cu_mech_setdial_back", gd + Vector3(0.7, -0.9, -2.3), gd + Vector3(0.2, 0, 0), 60.0, mech, "VP-MECH-1",
		lantern.merged({"pos": gd + Vector3(0.6, -1.5, -1.8), "target": gd, "energy": 0.9}))
	var pn := Vector3(7.75, FM + 1.3, TZ0 + 0.1)
	_cu("cu_mech_panel", Vector3(8.05, FM + 2.1, -53.9), pn + Vector3(0, -0.1, 0), 72.0, mech, "VP-MECH-1",
		lantern.merged({"pos": Vector3(8.4, FM + 2.3, -54.3), "target": pn}))
	var ky := Vector3(TX0 + 0.2, FM + 1.0, -54.0)
	_cu("cu_mech_keys", Vector3(7.1, FM + 1.75, -54.25), ky + Vector3(0, 0.05, -0.2), 70.0, mech, "VP-MECH-1",
		lantern.merged({"pos": Vector3(7.05, FM + 1.9, -55.0), "target": ky}))
	var gp := Vector3(STAIR.x, P39_Y, STAIR.y)
	# from above the grate's level, the room's side (QA: from below the winders hid it)
	_cu("cu_tow_grate_p39", Vector3(STAIR.x + 1.3, FM + 3.4, STAIR.y - 0.35), gp, 56.0, mech, "VP-MECH-1",
		lantern.merged({"pos": Vector3(STAIR.x + 1.0, FM + 3.6, STAIR.y - 0.2), "target": gp}))
	# zone 13's vestibule (slice-13-spec 14.3 A2): the stair's foot at F, G2 above, the outer door; its layer
	# grate_g2_down (zone 13 sets tower.g2_down)
	var tb := Vector3(STAIR.x, F + 1.6, STAIR.y)
	# from the vestibule's north-east corner (the shaft's wall behind): the stair with G2 on the left, the door ahead
	_cu("cu_tower_tambour", Vector3(8.2, F + 1.5, -55.25), Vector3(7.3, F + 1.5, -52.3), 72.0, ["z12tambour", "z12stair"], "",
		lantern.merged({"pos": Vector3(8.1, F + 2.0, -54.8), "target": tb, "energy": 0.8}))


# ================================================================== the sheet «Подвал»: the tower (A3)

## v0.5 (журнал п. 1–5): the passage from П36 runs beside zone 11's maze steps on their west side (x 6.45…7.45) and
## meets them end-on through platform A at their foot (x 6.45…8.55, z −48.6…−47.6, FL + 1.0, ceiling FL + 3.0):
## from the platform four steps down northwards (0.2 × 0.26), the fifth onto FL at z −49.64, then the floor FL to the
## tower's wall. Its own walls (west x 6.15…6.45, east x 7.45…7.55 — it also hides the steps' side wall below FL + 0.6)
## and ceiling FL + 2.75. Zone 11's steps and their walls are not touched; Room_pass2 is not in the landing's view.
func _passage() -> void:
	var x0 := COR_X.x
	var x1 := COR_X.y
	var top := FL + COR_PLAT.z
	_slab(x0, x1, FL - 0.25, FL, TZ1, COR_Z0 - 4.0 * COR_TREAD, FLOOR_C)                      # the floor FL to z −49.64
	for k in 4:                                          # tops FL + 0.2 … + 0.8, northwards down
		var z1 := COR_Z0 - (3 - k) * COR_TREAD
		_slab(x0, x1, FL - 0.25, FL + (k + 1) * COR_RISE, z1 - COR_TREAD, z1, FLOOR_C.lightened(0.04 * (k % 2)))
	_slab(x0, COR_PLAT.x, FL - 0.25, top, COR_Z0, COR_PLAT.y, FLOOR_C)                          # platform A
	_slab(7.85, COR_PLAT.x, FL - 0.25, top, -48.9, COR_Z0, FLOOR_C)                            # П36: the strip at the foot
	var wall := STONE.darkened(0.12)
	_slab(x0 - 0.3, x0, FL - 0.25, FL + 3.0, TZ1 + WT, COR_PLAT.y + 0.3, wall)                   # west
	_slab(x1, x1 + 0.1, FL - 0.25, FL + COR_H, TZ1 + WT, COR_Z0, wall)                          # east (thin, to the ceiling)
	_slab(x0 - 0.3, COR_PLAT.x + 0.3, FL - 0.25, FL + 3.0, COR_PLAT.y, COR_PLAT.y + 0.3, wall)   # platform A: south
	_slab(COR_PLAT.x, COR_PLAT.x + 0.3, FL - 0.25, FL + 3.0, COR_Z0, COR_PLAT.y + 0.3, wall)     # and east
	_slab(x0 - 0.3, x1 + 0.1, FL + COR_H, FL + COR_H + 0.15, TZ1 + WT, COR_Z0, STONE_D)          # the ceilings
	_slab(x0 - 0.3, COR_PLAT.x + 0.3, FL + 3.0, FL + 3.15, COR_Z0, COR_PLAT.y + 0.3, STONE_D)
	_slab(x0 - 0.3, x1 + 0.1, FL + COR_H, FL + 3.0, COR_Z0 - 0.02, COR_Z0 + 0.02, wall, false)   # the ceilings' step face


## The three points stand on the basement sheet in the tower's square (the sheet «Башня», a side cut, is not built —
## a question for the level designer): the room «tower» and the levels FL and FM for pano_bake.
func _plan12() -> void:
	var plan: Dictionary = b.get_meta("floorplan_basement", {})
	if plan.is_empty():
		return
	var ys: Array = plan.get("level_ys", [float(plan.get("level_y", F0 - 0.45))])
	ys.append(FL - 0.45)                 # the landing and the chamber; the mechanism room is on the grounds sheet
	plan["level_ys"] = ys
	(plan["rooms"] as Array).append({"id": "tower", "name_key": "room.tower_landing", "state": "zone", "poly": [
		[TX0, TZ0], [TX1, TZ0], [TX1, TZ1], [COR_X.y, TZ1], [COR_X.y, COR_Z0], [COR_PLAT.x, COR_Z0], [COR_PLAT.x, COR_PLAT.y],
		[COR_X.x, COR_PLAT.y], [COR_X.x, TZ1], [TX0, TZ1]]})
	(plan["stairs"] as Array).append({"room": "tower", "x0": STAIR.x - STAIR_R, "x1": STAIR.x + STAIR_R,
		"z0": STAIR.y - STAIR_R, "z1": STAIR.y + STAIR_R, "up": "up", "kind": "stairs"})
	b.set_meta("floorplan_basement", plan)


# ================================================================== the bag icon (items.yaml inspect asset)

## IT-SIGNET: Tarn's signet ring — a brass ring with a flat bezel, «Сова в круге» cut into it.
func _icon_models12() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var n := Node3D.new()
	n.name = "item_signet"
	n.position = Vector3(500.0 + root.get_child_count() * 3.0, 0, 0)
	root.add_child(n)
	b._geo = n
	var bm: StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.12)
	b.torus_at(Vector3.ZERO, 0.012, 0.05, bm).rotation_degrees = Vector3(90, 0, 0)
	var bez: MeshInstance3D = b.disc(Vector3(0, 0.055, 0), 0.032, 0.012, 0.0, BO.BRASS)
	bez.material_override = bm
	var ring: MeshInstance3D = b.torus_at(Vector3(0, 0.062, 0), 0.002, 0.024, _mat(BO.BRASS.darkened(0.45)))
	ring.rotation_degrees = Vector3.ZERO
	b.ellipsoid(Vector3(0, 0.063, 0.002), Vector3(0.008, 0.002, 0.012), BO.BRASS.darkened(0.45))
	for sx in [-0.004, 0.004]:
		b.ellipsoid(Vector3(sx, 0.064, -0.008), Vector3(0.003, 0.002, 0.003), BO.BRASS.darkened(0.45))
	b._geo = prev
