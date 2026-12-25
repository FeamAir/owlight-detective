extends RefCounted
## Zone 13 blockout (slice-13-spec v0.4, 4.1–4.4, 5.1; 14.3 A1) — the observatory under the tower's hip roof:
##   VP-OBS-1 by the south slope, next to the hatch of П39 (the top of zone 12's newel stair, the lid thrown back);
##   the telescope in the middle (the pier 1.1, the tube 1.6, the azimuth circle with the rings of OBS-02, the empty
##   eyepiece socket of OBS-01, the filter wheel), the round screen table of the camera obscura on the east (OBS-03) with
##   the diagonal mirror on its rod from the telescope, the celestial globe on the west with the brass meridian and the
##   crown — the wind rose of 8 sockets (OBS-04, OBS-05), Tarn's desk on the north (the documents after OBS-05);
##   the slopes of the hip seen from inside (boards), 8 glazed slits by the ridge, 4 round oculi — the moonlight.
## Not in the decor (5.3): no star drawings but the table's map and the globe (the engine draws both), no «sunwise»
##   arrow, no clock marks, no names on the desk's papers.
## The spec's azimuths in 5.1 are approximate: the anchors are where the things stand (4.1); a few are moved a little so
##   that the touch zones keep apart (5: ≥ 14°) — the desk a little east, the globe a little south, the eyepiece on the tube's west
##   side (report to the LD). The tower's outside is not changed (13.2 п. 1): everything is inside zone 1's roof.
## Hooked from blockout_house.gd _build (one line), like zones 11 and 12. Coordinates — blockout_house.gd (−z north).

const BO := preload("res://art_src/blockout.gd")

const FY := 24.6                         # the floor: the top of the roof band (4.1)
const C := Vector2(7.75, -53.75)         # the tower's centre
const ROOF_H := 3.9                      # the inside of zone 1's hip (base 5.0, height 4.0, top 0.18 / 0.7071)
const ROOF_HALF := 2.4
const ROOF_TOP := 0.18 / 0.7071
const HATCH := Vector2(6.8, -52.8)       # П39 (4.1): the stair of zone 12 comes up here
const HATCH_W := 1.0
const PIER := Vector3(7.75, FY, -53.75)  # the telescope's pier 1.1
const PIER_H := 1.1
const PIVOT := Vector3(7.75, FY + 1.42, -53.75)
const TUBE_EL := 30.0                    # the tube looks north, 30° up
const TUBE_L := 1.6
const EYEPIECE := Vector3(7.6, FY + 1.22, -53.36)
const TABLE := Vector3(9.0, FY, -53.75)  # the screen table, Ø 1.1, 0.8 high
const TABLE_R := 0.55
const TABLE_H := 0.8
const GLOBE := Vector3(6.2, FY, -54.1)   # the globe on its stand 0.9, Ø 0.7 (4.1: (6.4; −54.6) — a little to the south)
const GLOBE_R := 0.35
const DESK := Vector3(8.55, FY, -55.25)  # Tarn's desk 1.2 × 0.6 (4.1: (7.75; −55.4) — east, out from behind the tube)
const VP_OBS := Vector2(8.1, -52.6)      # 4.1

const BOARD := Color("#5A4632")
const BOARD_D := Color("#3E3024")
const FLOOR_C := Color("#4A3A2C")
const DARK := Color("#0E0C0A")
const OAK := Color("#4A3424")
const IRON := Color("#3A3634")
const BRASS := Color("#B08A3E")
const PAPER := Color("#D8D0BC")
const SCREEN := Color("#E4DECE")
const GLASS := Color("#9AA4A0")
const LANTERN := Color("#FFB868")
const MOON := Color("#B8C8E0")

var b      # the builder: blockout_house.gd


func _init(builder) -> void:
	b = builder


# ================================================================== entry point

func build_house() -> void:
	b._room("z13obs")
	_floor()
	_roof_inside()
	_telescope()
	_table()
	_globe()
	_desk()
	_lights()
	_obj("")
	b._geo = b._geo_root
	_viewpoint()
	_closeups()
	b.set_meta("z13_module", self)                     # keeps this RefCounted alive until the scene's ready
	b.ready.connect(_icon_models13, CONNECT_ONE_SHOT)


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _obj(id: String) -> void:
	b._obj = id


func _slab(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, col: Color, solid: bool = true) -> MeshInstance3D:
	if x1 - x0 <= 0.001 or y1 - y0 <= 0.001 or z1 - z0 <= 0.001:
		return null
	return b.box(Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0), col, 0.0, solid)


func _r_at(eye: Vector2, p: Vector3, size_deg: float) -> float:
	return Vector2(p.x - eye.x, p.z - eye.y).length() * tan(deg_to_rad(size_deg * 0.5))


## Half the width of the roof's inside at height y (the hip narrows linearly up to its flat top).
func _half(y: float) -> float:
	return ROOF_HALF * (1.0 - (1.0 - ROOF_TOP) * clampf((y - FY) / ROOF_H, 0.0, 1.0))


## A flat thing lying on the inside of a slope: side 0 south, 1 east, 2 north, 3 west; `along` — across the slope from
## its middle, y — the height; size (across, up the slope); the face looks into the room.
func _on_slope(side: int, along: float, y: float, w: float, h: float, col: Color, emission: float = 0.0) -> void:
	var run := ROOF_HALF * (1.0 - ROOF_TOP)
	var up := Vector3(0, ROOF_H, -run).normalized()          # the south slope going up (towards the centre)
	var bs := Basis(Vector3.RIGHT, up, Vector3.RIGHT.cross(up).normalized())
	var p := Vector3(along, y, _half(y) - 0.03)
	var turn := Basis(Vector3.UP, -side * PI * 0.5)
	var m: StandardMaterial3D = _mat(col, emission)
	b.obox(Vector3(C.x, 0, C.y) + turn * p, Vector3(w, h, 0.02), turn * bs, m)


# ================================================================== the floor and the hatch П39 (4.1)

func _floor() -> void:
	_obj("z13_floor")
	var h0 := HATCH - Vector2(HATCH_W, HATCH_W) * 0.5
	var h1 := HATCH + Vector2(HATCH_W, HATCH_W) * 0.5
	var x0 := C.x - ROOF_HALF
	var x1 := C.x + ROOF_HALF
	var z0 := C.y - ROOF_HALF
	var z1 := C.y + ROOF_HALF
	# the boards round the hatch's opening
	_slab(x0, x1, FY - 0.12, FY, z0, h0.y, FLOOR_C)
	_slab(x0, x1, FY - 0.12, FY, h1.y, z1, FLOOR_C)
	_slab(x0, h0.x, FY - 0.12, FY, h0.y, h1.y, FLOOR_C)
	_slab(h1.x, x1, FY - 0.12, FY, h0.y, h1.y, FLOOR_C)
	var z := z0 + 0.22
	while z < z1:
		b.box(Vector3(C.x, FY + 0.002, z), Vector3(x1 - x0, 0.004, 0.012), BOARD_D, 0.0, false)
		z += 0.22
	_obj("z13_hatch")
	# the well below: dark, the top of the newel and the last steps (zone 12's stair, П38 → П39)
	_slab(h0.x, h1.x, FY - 1.6, FY - 1.5, h0.y, h1.y, DARK, false)
	b.cyl(Vector3(HATCH.x, FY - 1.5, HATCH.y), 0.08, 1.45, OAK.darkened(0.3), false, 10)
	for k in 3:
		var a := deg_to_rad(200.0 + k * 35.0)
		var d := Vector3(cos(a), 0, sin(a))
		var st: MeshInstance3D = b.box(Vector3(HATCH.x, FY - 0.4 - k * 0.22, HATCH.y) + d * 0.3, Vector3(0.45, 0.05, 0.22),
				OAK.darkened(0.15 + k * 0.1), 0.0, false)
		st.rotation.y = -a
	# the frame and the lid thrown back to the west (hinged on the west edge, standing against the slope)
	var iron: StandardMaterial3D = b._mat2(IRON.lightened(0.1), 0.55, 0.6)
	for s in [-1.0, 1.0]:
		b.obox(Vector3(HATCH.x + s * HATCH_W * 0.5, FY + 0.02, HATCH.y), Vector3(0.05, 0.04, HATCH_W + 0.05), Basis.IDENTITY, iron)
		b.obox(Vector3(HATCH.x, FY + 0.02, HATCH.y + s * HATCH_W * 0.5), Vector3(HATCH_W + 0.05, 0.04, 0.05), Basis.IDENTITY, iron)
	var lid := Basis(Vector3.BACK, deg_to_rad(-75.0))
	var hinge := Vector3(h0.x, FY + 0.03, HATCH.y)
	b.obox(hinge + lid * Vector3(-0.0, 0.5, 0) + Vector3(-0.02, 0, 0), Vector3(0.05, HATCH_W, HATCH_W), lid, _mat(OAK))
	b.obox(hinge + lid * Vector3(0.03, 0.5, 0) + Vector3(-0.02, 0, 0), Vector3(0.012, HATCH_W * 0.9, 0.06), lid, iron)


# ================================================================== the hip from inside (4.1: «стены — скаты вальмы изнутри»)

func _roof_inside() -> void:
	_obj("z13_roof")
	var m := CylinderMesh.new()
	m.bottom_radius = 0.7071
	m.top_radius = 0.18
	m.height = 1.0
	m.radial_segments = 4
	m.rings = 1
	var xf := Transform3D(Basis.from_scale(Vector3(ROOF_HALF * 2.0, ROOF_H, ROOF_HALF * 2.0)) * Basis(Vector3.UP, deg_to_rad(45)),
			Vector3(C.x, FY + ROOF_H * 0.5, C.y))
	var mi: MeshInstance3D = b._mesh(m, xf, BOARD)
	var mat: StandardMaterial3D = b._mat2(BOARD, 0.9, 0.2)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED                # seen from inside
	mi.material_override = mat
	# the flat top under the ridge (the cylinder's cap is seen edge-on from inside: a board ceiling, no sky through it)
	var tw := _half(FY + ROOF_H) * 2.0 + 0.1
	_slab(C.x - tw * 0.5, C.x + tw * 0.5, FY + ROOF_H - 0.08, FY + ROOF_H, C.y - tw * 0.5, C.y + tw * 0.5, BOARD_D, false)
	# a dark backstop between this skin and zone 1's roof (a second hip a little larger, still inside the outer one: the
	# tower's outside does not change) — no sky shows through the boards anywhere
	var back := CylinderMesh.new()
	back.bottom_radius = 0.7071
	back.top_radius = 0.18
	back.height = 1.0
	back.radial_segments = 4
	back.rings = 1
	var bxf := Transform3D(Basis.from_scale(Vector3(4.92, ROOF_H + 0.05, 4.92)) * Basis(Vector3.UP, deg_to_rad(45)),
			Vector3(C.x, FY + (ROOF_H + 0.05) * 0.5, C.y))
	var bmi: MeshInstance3D = b._mesh(back, bxf, BOARD_D)
	var bmat: StandardMaterial3D = b._mat2(BOARD_D.darkened(0.4), 1.0, 0.0)
	bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bmi.material_override = bmat
	# rafters on each slope (read as boards in the lantern's light)
	for side in 4:
		for k in 5:
			_on_slope(side, -1.6 + k * 0.8, FY + 1.2, 0.07, 2.6, BOARD_D)
	# 8 glazed slits by the ridge (2 per slope, y 26.8…27.6), 4 round oculi (one per slope, y 25.3): the moon
	for side in 4:
		for s in [-0.35, 0.35]:
			_on_slope(side, s, 27.2, 0.15, 0.8 * 1.1, MOON, 0.9)
		_on_slope(side, 0.9 if side % 2 == 0 else -0.9, 25.3, 0.3, 0.3, MOON.lightened(0.1), 1.2)
	# the band under the slopes (the roof band's inside, 0.25 high)
	_slab(C.x - ROOF_HALF, C.x + ROOF_HALF, FY, FY + 0.25, C.y - ROOF_HALF, C.y - ROOF_HALF + 0.06, BOARD_D, false)
	_slab(C.x - ROOF_HALF, C.x + ROOF_HALF, FY, FY + 0.25, C.y + ROOF_HALF - 0.06, C.y + ROOF_HALF, BOARD_D, false)
	_slab(C.x - ROOF_HALF, C.x - ROOF_HALF + 0.06, FY, FY + 0.25, C.y - ROOF_HALF, C.y + ROOF_HALF, BOARD_D, false)
	_slab(C.x + ROOF_HALF - 0.06, C.x + ROOF_HALF, FY, FY + 0.25, C.y - ROOF_HALF, C.y + ROOF_HALF, BOARD_D, false)


# ================================================================== the telescope (OBS-01, OBS-02)

func _telescope() -> void:
	_obj("z13_telescope")
	var brass: StandardMaterial3D = b._mat2(BRASS, 0.35, 0.8, 0.04)
	var iron: StandardMaterial3D = b._mat2(IRON, 0.55, 0.6)
	# the pier: a tripod foot, a column
	b.cyl(PIER, 0.28, 0.06, IRON, true, 12)
	b.cyl(PIER + Vector3(0, 0.06, 0), 0.1, PIER_H - 0.06, IRON.lightened(0.1), true, 12)
	# the azimuth circle on the pier (the rings of OBS-02: sides, altitude, moon — the engine draws their marks)
	var ring_y := PIER.y + PIER_H
	for k in 3:
		var r: MeshInstance3D = b.cyl(Vector3(PIER.x, ring_y + k * 0.05, PIER.z), 0.3 - k * 0.06, 0.035, BRASS, false, 32)
		r.material_override = brass
	for k in 8:
		var a := k * TAU / 8.0
		b.obox(Vector3(PIER.x + sin(a) * 0.29, ring_y + 0.02, PIER.z - cos(a) * 0.29), Vector3(0.02, 0.045, 0.02), Basis.IDENTITY, iron)
	# the fork and the altitude arc
	for s in [-1.0, 1.0]:
		b.obox(Vector3(PIVOT.x + s * 0.13, (ring_y + PIVOT.y) * 0.5 + 0.08, PIVOT.z), Vector3(0.03, PIVOT.y - ring_y, 0.06), Basis.IDENTITY, iron)
	for k in 7:
		var a := deg_to_rad(-10.0 + k * 12.0)
		b.obox(PIVOT + Vector3(0.16, sin(a) * 0.32 - 0.05, -cos(a) * 0.32), Vector3(0.015, 0.06, 0.06), Basis(Vector3.RIGHT, a), brass)
	# the tube: north, 30° up; its south end by the eye, the eyepiece socket on its west side (empty — OBS-01)
	var d := Vector3(0, sin(deg_to_rad(TUBE_EL)), -cos(deg_to_rad(TUBE_EL)))
	var tb := Basis(Vector3.RIGHT, deg_to_rad(TUBE_EL - 90.0))   # the cylinder's y along d
	var tube := CylinderMesh.new()
	tube.top_radius = 0.1
	tube.bottom_radius = 0.085
	tube.height = TUBE_L
	tube.radial_segments = 20
	tube.rings = 1
	var mid := PIVOT + d * (TUBE_L * 0.5 - 0.5)
	b._mesh(tube, Transform3D(tb, mid), BRASS.darkened(0.25)).material_override = b._mat2(BRASS.darkened(0.25), 0.4, 0.7)
	var lens := PIVOT + d * (TUBE_L - 0.5)
	var lm: MeshInstance3D = b.disc(lens + d * 0.01, 0.1, 0.01, 0.0, GLASS)
	lm.transform.basis = tb * Basis(Vector3.RIGHT, deg_to_rad(90))
	var back := PIVOT - d * 0.5
	b.ellipsoid(back, Vector3(0.09, 0.09, 0.09), BRASS.darkened(0.3))
	_obj("z13_eyepiece")
	var sock := CylinderMesh.new()
	sock.top_radius = 0.035
	sock.bottom_radius = 0.045
	sock.height = 0.16
	sock.radial_segments = 14
	sock.rings = 1
	var sb := Basis(Vector3.BACK, deg_to_rad(-60.0))
	b._mesh(sock, Transform3D(sb, EYEPIECE + Vector3(0.05, 0.03, 0)), BRASS).material_override = brass
	b.ellipsoid(EYEPIECE + Vector3(-0.02, 0.07, 0), Vector3(0.03, 0.012, 0.03), DARK)   # the empty seat of the lens
	_obj("z13_filters")
	var wheel: MeshInstance3D = b.disc(back + Vector3(0.14, -0.02, 0.02), 0.075, 0.015, 90.0, IRON)
	wheel.material_override = iron
	for k in 6:
		var a := k * TAU / 6.0
		var fc := [MOON, Color("#A8342A"), Color("#D8B040"), Color("#4A7A3A"), Color("#3A5A9A"), Color("#8A8A8A")][k] as Color
		b.disc(back + Vector3(0.15, -0.02 + sin(a) * 0.045, 0.02 + cos(a) * 0.045), 0.016, 0.004, 90.0, fc, 0.2)


# ================================================================== the screen table of the camera obscura (OBS-03)

func _table() -> void:
	_obj("z13_table")
	b.cyl(TABLE, 0.2, 0.05, OAK.darkened(0.2), true, 12)
	b.cyl(TABLE + Vector3(0, 0.05, 0), 0.07, TABLE_H - 0.09, OAK, true, 10)
	b.cyl(TABLE + Vector3(0, TABLE_H - 0.04, 0), TABLE_R, 0.04, OAK.darkened(0.1), true, 32)
	b.cyl(TABLE + Vector3(0, TABLE_H, 0), TABLE_R - 0.04, 0.006, SCREEN, false, 32)    # the white screen (the engine draws the map)
	b.box(TABLE + Vector3(-TABLE_R + 0.02, TABLE_H - 0.15, 0), Vector3(0.04, 0.2, 0.08), IRON, 0.0, false)   # the mirror's lever
	b.box(TABLE + Vector3(-TABLE_R - 0.02, TABLE_H - 0.06, 0), Vector3(0.04, 0.03, 0.03), BRASS, 0.0, false)
	# the diagonal mirror over it on a rod from the telescope's pier, the shutter under it
	_obj("z13_mirror")
	var iron: StandardMaterial3D = b._mat2(IRON, 0.55, 0.6)
	var a := Vector3(PIER.x + 0.1, PIER.y + PIER_H + 0.55, PIER.z)
	var e := TABLE + Vector3(0, TABLE_H + 0.75, 0)
	var rod := e - a
	b.obox((a + e) * 0.5, Vector3(rod.length(), 0.025, 0.025), Basis(Vector3.BACK, atan2(rod.y, rod.x)), iron)
	var mb := Basis(Vector3.BACK, deg_to_rad(45.0))
	b.obox(e + Vector3(0, -0.08, 0), Vector3(0.32, 0.015, 0.32), mb, b._mat2(GLASS.lightened(0.2), 0.08, 1.0, 0.05))
	b.obox(e + Vector3(0, -0.24, 0), Vector3(0.26, 0.01, 0.26), Basis.IDENTITY, _mat(DARK))   # the shutter (closed)


# ================================================================== the celestial globe and its crown (OBS-04, OBS-05)

func _globe() -> void:
	_obj("z13_globe")
	b.cyl(GLOBE, 0.24, 0.05, OAK.darkened(0.2), true, 12)
	for k in 3:
		var a := k * TAU / 3.0
		b.obox(GLOBE + Vector3(sin(a) * 0.16, 0.45, cos(a) * 0.16), Vector3(0.04, 0.85, 0.04), Basis(Vector3(cos(a), 0, -sin(a)), 0.18), _mat(OAK))
	b.cyl(GLOBE + Vector3(0, 0.86, 0), 0.4, 0.04, OAK.darkened(0.1), false, 32)        # the horizon ring
	var gc := GLOBE + Vector3(0, 0.9 + GLOBE_R, 0)
	b.ellipsoid(gc, Vector3(GLOBE_R, GLOBE_R, GLOBE_R), Color("#2A3448"))           # the dark sphere (the engine draws the pins)
	# the brass meridian (north–south, vertical), its engraving is the screen's
	var brass: StandardMaterial3D = b._mat2(BRASS, 0.35, 0.8, 0.04)
	var tor: MeshInstance3D = b.torus_at(gc, GLOBE_R + 0.02, GLOBE_R + 0.05, brass)
	tor.rotation_degrees = Vector3(0, 0, 90)
	_obj("z13_crown")
	# the crown on top: the wind rose of 8 sockets (empty silhouettes — the engine draws the parts)
	var top := gc + Vector3(0, GLOBE_R + 0.06, 0)
	var rose: MeshInstance3D = b.cyl(top, 0.17, 0.025, BRASS, false, 24)
	rose.material_override = brass
	for k in 8:
		var a := k * TAU / 8.0
		b.box(top + Vector3(sin(a) * 0.13, 0.03, -cos(a) * 0.13), Vector3(0.035, 0.012, 0.05), DARK, -rad_to_deg(a), false)


# ================================================================== Tarn's desk (the documents after OBS-05)

func _desk() -> void:
	_obj("z13_desk")
	var w := 1.2
	var dp := 0.6
	_slab(DESK.x - w * 0.5, DESK.x + w * 0.5, DESK.y + 0.72, DESK.y + 0.76, DESK.z - dp * 0.5, DESK.z + dp * 0.5, OAK)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_slab(DESK.x + sx * (w * 0.5 - 0.06) - 0.025, DESK.x + sx * (w * 0.5 - 0.06) + 0.025, DESK.y, DESK.y + 0.72,
					DESK.z + sz * (dp * 0.5 - 0.06) - 0.025, DESK.z + sz * (dp * 0.5 - 0.06) + 0.025, OAK.darkened(0.2))
	# drawings rolled and flat (blank: no stars, no names — 5.3), the lamp (cold)
	b.box(DESK + Vector3(-0.2, 0.765, 0.02), Vector3(0.5, 0.004, 0.36), PAPER, 8.0, false)
	b.box(DESK + Vector3(0.2, 0.767, -0.05), Vector3(0.36, 0.004, 0.26), PAPER.darkened(0.08), -12.0, false)
	for k in 2:
		var r: MeshInstance3D = b.cyl(DESK + Vector3(0.42, 0.8, -0.18 + k * 0.1), 0.035, 0.5, PAPER.darkened(0.05), false, 10)
		r.rotation_degrees = Vector3(0, 0, 90)
		r.position = DESK + Vector3(0.3, 0.8, -0.18 + k * 0.1)
	b.cyl(DESK + Vector3(-0.45, 0.76, -0.18), 0.06, 0.02, IRON, false, 10)
	b.cyl(DESK + Vector3(-0.45, 0.78, -0.18), 0.012, 0.3, IRON, false, 8)
	b.cyl(DESK + Vector3(-0.45, 1.06, -0.18), 0.09, 0.09, BRASS.darkened(0.3), false, 12, 0.04)
	# the chair
	_slab(DESK.x - 0.2, DESK.x + 0.2, DESK.y + 0.42, DESK.y + 0.46, DESK.z + 0.35, DESK.z + 0.75, OAK.darkened(0.1))
	_slab(DESK.x - 0.2, DESK.x + 0.2, DESK.y + 0.46, DESK.y + 0.95, DESK.z + 0.73, DESK.z + 0.77, OAK.darkened(0.1))


# ================================================================== light (4.4: night — the moon and Clara's lantern)

func _lights() -> void:
	var a := deg_to_rad(0.0)
	var p := Vector3(VP_OBS.x + sin(a) * 0.25, FY + 1.15, VP_OBS.y - cos(a) * 0.25)
	var l: OmniLight3D = b._omni(p, LANTERN, 3.0, 6.0, true)
	l.omni_attenuation = 2.0
	var f: OmniLight3D = b._omni(p + Vector3(0, 0.4, 0), LANTERN, 0.3, 8.0, false)
	f.omni_attenuation = 1.0
	# the moon through the oculi and the slits: cold, from above, onto the telescope and the globe
	var mo: SpotLight3D = b._spot(Vector3(C.x + 0.6, FY + 2.6, C.y + 0.8), Vector3(C.x - 0.5, FY, C.y - 0.4), MOON, 1.0, 50.0, true, 7.0)
	mo.light_energy = 0.9
	var m2: OmniLight3D = b._omni(Vector3(C.x, FY + 1.7, C.y), MOON, 0.18, 3.5, false)   # low: the ridge stays dark
	m2.omni_attenuation = 1.6


# ================================================================== the viewpoint, the anchors, the way down (5.1, 4.3)

func _viewpoint() -> void:
	b.vp("VP-OBS-1", VP_OBS.x, VP_OBS.y, 0.0, true, FY)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["z13obs"])
	m.set_meta("exposure", 0.32)
	m.set_meta("panorama", "pan_obs_1")
	var vs := ["VP-OBS-1"]
	b.anchor("HS-OBS-EYEPIECE", EYEPIECE + Vector3(0, 0.05, 0), vs, _r_at(VP_OBS, EYEPIECE, 10.0))
	var p := Vector3(PIER.x + 0.2, PIER.y + PIER_H + 0.05, PIER.z)
	b.anchor("HS-OBS-SCOPE", p, vs, _r_at(VP_OBS, p, 22.0))
	p = TABLE + Vector3(0, TABLE_H + 0.02, 0)
	b.anchor("HS-OBS-TABLE", p, vs, _r_at(VP_OBS, p, 26.0))
	p = GLOBE + Vector3(0, 0.9 + GLOBE_R, 0)
	b.anchor("HS-OBS-GLOBE", p, vs, _r_at(VP_OBS, p, 22.0))
	p = DESK + Vector3(0, 0.78, 0)
	b.anchor("HS-OBS-DESK", p, vs, _r_at(VP_OBS, p, 14.0))
	p = Vector3(HATCH.x, FY + 0.02, HATCH.y)
	b.anchor("HS-OBS-HATCH", p, vs, 0.42)
	# the way down after EV-FELIX-RUNS (4.3): the mark over the hatch
	b.anchor("exit:VP-OBS-1>VP-MECH-1", Vector3(HATCH.x, FY + 1.1, HATCH.y), vs, 0.6)


# ================================================================== close-ups (14.4 п. 4)

func _cu(id: String, pos: Vector3, look: Vector3, fov: float, light: Dictionary) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), light, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", ["z13obs"])
	m.set_meta("vp", "VP-OBS-1")


func _closeups() -> void:
	var lantern := {"color": LANTERN, "energy": 0.6, "angle": 40.0, "ambient": 0.22}
	var ey := EYEPIECE + Vector3(0, 0.05, 0)
	_cu("cu_obs_eyepiece", ey + Vector3(0.45, 0.2, 0.4), ey, 40.0, lantern.merged({"pos": ey + Vector3(0.5, 0.5, 0.5), "target": ey}))
	var sc := Vector3(PIER.x, PIER.y + PIER_H + 0.1, PIER.z)
	_cu("cu_obs_scope", sc + Vector3(0.55, 0.45, 0.75), sc, 46.0, lantern.merged({"pos": sc + Vector3(0.6, 0.7, 0.6), "target": sc}))
	var tb := TABLE + Vector3(0, TABLE_H, 0)
	_cu("cu_obs_table", tb + Vector3(-0.3, 1.05, 0.75), tb, 52.0, lantern.merged({"pos": tb + Vector3(-0.4, 1.0, 0.6), "target": tb}))
	var gl := GLOBE + Vector3(0, 0.9 + GLOBE_R, 0)
	_cu("cu_obs_globe_pins", gl + Vector3(0.95, 0.25, 0.55), gl, 44.0, lantern.merged({"pos": gl + Vector3(0.9, 0.6, 0.6), "target": gl}))
	var dk := DESK + Vector3(0, 0.76, 0)
	_cu("cu_obs_desk", dk + Vector3(0.35, 0.75, 0.85), dk, 50.0, lantern.merged({"pos": dk + Vector3(0.4, 0.8, 0.7), "target": dk}))
	var ht := Vector3(HATCH.x, FY, HATCH.y)
	_cu("cu_obs_hatch", ht + Vector3(0.9, 1.25, 0.15), ht + Vector3(0, -0.3, 0), 56.0, lantern.merged({"pos": ht + Vector3(0.8, 1.2, 0.2), "target": ht}))


# ================================================================== the bag icon (items.yaml inspect asset)

## IT-TARN-LOUPE: Tarn's loupe spectacles (the gift, 15.3): a brass frame, two round lenses and a folding loupe on the
## right side.
func _icon_models13() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var n := Node3D.new()
	n.name = "item_tarn_loupe"
	n.position = Vector3(500.0 + root.get_child_count() * 3.0, 0, 0)
	root.add_child(n)
	b._geo = n
	var bm: StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.12)
	var gm: StandardMaterial3D = b._mat2(GLASS.lightened(0.25), 0.05, 1.0, 0.04, 0.55)
	for sx in [-0.034, 0.034]:
		var t: MeshInstance3D = b.torus_at(Vector3(sx, 0, 0), 0.026, 0.03, bm)
		t.rotation_degrees = Vector3(90, 0, 0)
		var l: MeshInstance3D = b.disc(Vector3(sx, 0, 0), 0.026, 0.002, 0.0, GLASS)
		l.material_override = gm
		b.obox(Vector3(sx * 1.95, 0.008, -0.03), Vector3(0.003, 0.004, 0.065), Basis.IDENTITY, bm)   # the temples
	b.obox(Vector3(0, 0.012, 0), Vector3(0.014, 0.004, 0.004), Basis.IDENTITY, bm)                    # the bridge
	# the loupe on its hinge, folded out over the right lens
	var lt: MeshInstance3D = b.torus_at(Vector3(0.05, 0.03, 0.012), 0.012, 0.015, bm)
	lt.rotation_degrees = Vector3(90, 0, 0)
	var ll: MeshInstance3D = b.disc(Vector3(0.05, 0.03, 0.012), 0.012, 0.002, 0.0, GLASS)
	ll.material_override = gm
	b.obox(Vector3(0.062, 0.018, 0.006), Vector3(0.003, 0.022, 0.003), Basis(Vector3.BACK, -0.6), bm)
	b._geo = prev
