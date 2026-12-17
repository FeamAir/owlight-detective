@tool
extends RefCounted
## Zone 6 blockout (docs/levels/slice-06-spec.md v0.3, 14.3 A1–A6; brief 60): day 2 after lunch.
##   A1 Ida's window — outside it is blockout_zone5.gd _ida_window_out (the face of the north wall, unchanged here: the
##      painted day GARD-1 / MAZE-C must not move). Inside it is built on the inner face of the same wall: frame, the
##      daylight «glass» (a pale panel — the garden is not drawn from inside, spec 4.4), curtains drawn aside;
##   A2 Ida's room — the closed zone 3 volume x 4.5…15 goes, the room x 4.5…15, z −84…−78 is the doctor's guest room
##      (blockout_zone4.gd _doc_room) mirrored in x; the nursery z −78…−72 stays a closed volume;
##   A3 the furniture of 5.1 (mirror of the doctor's with the things of Ida); the NW corner x 4.5…6.5 stays empty;
##   A4 VP-IDA-1 (9.8; −81.0), heading 45°, panorama pan_ida_1_day;
##   A5 the old points: patches clock_13 (HALL-1), idadoor_open (GAL-1), ida_table_filled (IDA-1), lighttable_sheets
##      (WORK-1) — built only when world/patches.yaml has them (data_build: a layer needs its condition) or
##      OWLIGHT_Z6_ALL is set (preview); the figures martha_hall_keys, martha_gal, martha_ida, ida_lib with their
##      anchors NPC-*; the value-layer anchors: ida_sheet_1…3 (Ida's sheets on her window, 6.4) and work_drawer_rRcC
##      (the 24 drawers of the cabinet of drawings, row R from the top, column C from the left — 6.3);
##   A6 the close-ups cu_ida_desk, cu_ida_bedside, cu_ida_chest, cu_ida_sewing, cu_ida_window; the screens cu_ida_table
##      (IDA-01), cu_work_cabinet (WORK-05 stages 1–2), cu_work_lighttable (stage 3); the frame scene_ida_conf (the
##      confession in the library, key state:ida_conf).
##
## Not a scene script: blockout_house.gd build() calls build_house() (one line), after zones 4 and 5.

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const CH := 3.2
const F2 := F + CH
const CH2 := 3.5
const C2 := F2 + CH2
const TX := 0.35
const TI := 0.18
const FLW := 0.15           # the workshop floor (blockout_zone5.gd)

const IDA_WALL := Color("#6E6252")      # warm faded paper, darker than the doctor's (decision 53: warm, dark, lived-in)
const IDA_FLOOR := Color("#4A3A2C")
const IDA_RUG := Color("#5A4A3A")
const FRAME := Color("#A9A293")
const PAPER := Color("#E6DCC4")
const WARM := Color("#FFD8A8")
const DAY := Color("#DCE4EA")
const LEATHER := Color("#4A3426")
const CARDIGAN := Color("#6A5A48")

const VP6 := {
	"VP-IDA-1": Vector2(9.8, -81.0), "VP-GAL-1": Vector2(-0.6, -78.6), "VP-LIB-1": Vector2(10.6, -79.6),
	"VP-WORK-1": Vector2(19.8, -71.4),
}
const WIN_X := 8.1
const WIN_Y := Vector2(F2 + 0.9, F2 + 2.6)
const WIN_W := 1.1

var b      # the builder: blockout_house.gd
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z6_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


func build_house() -> void:
	# the 2nd floor map (spec 4.3): Ida's room hatched «closed» on the sheet, in its own tint after GT-P25 — an overlay
	# drawn by tools/pano_bake.py (floorplan_f2.json overlays), shown by map_view.gd when `when` holds
	b._plan2["overlays"] = [{"room": "ida", "image": "map_floor2_ida_open", "when": "gate.GT-P25"}]
	_ida_room()
	_old_points()
	_people()
	_viewpoints()
	_closeups()
	_conf_frame()
	# bag icons (render_icons.gd reads IconModels, built by blockout_house.gd after this call): add ours when it is there
	b.set_meta("z6_module", self)                      # keeps this RefCounted alive until the signal
	b.ready.connect(_icon_models6, CONNECT_ONE_SHOT)


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _brass(e: float = 0.12) -> StandardMaterial3D:
	return b._mat2(BO.BRASS, 0.3, 0.8, e)


func _approx(a: Vector3, c: Vector3) -> bool:
	return a.distance_to(c) < 0.02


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
		push_warning("blockout_zone6: box %s %s not found under %s" % [center, size, parent.name])
	return n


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


## Touch radius for an angular size seen from a viewpoint (eye 1.55 above `floor_y`).
func _r_for(vp: String, p: Vector3, size_deg: float) -> float:
	var e: Vector2 = VP6[vp]
	return Vector2(p.x - e.x, p.z - e.y).length() * tan(deg_to_rad(size_deg * 0.5))


## Transition mark like blockout_house.gd _mark (floor mark ≤ 3.45 m away, else raised in the doorway).
func _mark(from_vp: String, to_vp: String, door: Vector2, floor_y: float) -> void:
	var eye: Vector2 = VP6[from_vp]
	var d := eye.distance_to(door)
	var p: Vector3
	if d >= 3.45:
		var q := eye + (door - eye).normalized() * 3.45
		p = Vector3(q.x, floor_y, q.y)
	else:
		p = Vector3(door.x, floor_y + maxf(0.0, 1.55 + tan(deg_to_rad(-24.0)) * d), door.y)
	b.anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


## A door leaf turned `ang` degrees from its closed direction `along` (from the hinge) towards `into`.
func _leaf(hinge: Vector3, along: Vector3, into: Vector3, ang: float, w: float, h: float, col: Color) -> void:
	var root := Node3D.new()
	root.position = hinge
	b._geo.add_child(root)
	var a := deg_to_rad(ang)
	var dir := (along * cos(a) + into * sin(a)).normalized()
	var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var c := dir * w * 0.5 + Vector3(0, h * 0.5, 0)
	b.obox(c, Vector3(w, h, 0.05), bas, _mat(col), root)
	for k in 2:
		b.obox(c + Vector3(0, -h * 0.2 + k * h * 0.42, 0), Vector3(w - 0.24, h * 0.34, 0.06), bas, _mat(col.darkened(0.12)), root)
	b.obox(c + dir * (w * 0.4) + Vector3(0, -0.05, 0), Vector3(0.04, 0.04, 0.1), bas, _brass(), root)   # brass knob, no plate


func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), {}, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("vp", key)


# ================================================================== A2–A3: Ida's room

func _ida_room() -> void:
	var shell: Node3D = b._room("shell")
	# the closed zone 3 volume (Ida + the nursery) goes; the nursery z −78…−72 stays closed behind a partition
	_remove_box(shell, Vector3(9.75, (F2 + C2) * 0.5, -78.0), Vector3(10.5 - TI, CH2, 12.0 - TX))
	b._geo = shell
	var nz0 := -78.0 + TI * 0.5
	var nz1 := -72.0 - TX
	b.box(Vector3(9.75, (F2 + C2) * 0.5, (nz0 + nz1) * 0.5), Vector3(10.5 - TI, CH2, nz1 - nz0), BO.PLASTER.darkened(0.1))
	b.wall("z", -78.0, 4.5, 15.0, F2, C2, TI, Color("#5A5048"))   # partition (blockout_house.gd CORE)
	# the east wing's upper volume (blockout_house.gd _shell: x 9…17, z −84…−44, up to 7.5) reaches into the room at
	# x 9…15: cut it to z −78 and keep its corner x 15…17 by the north facade (the outside faces stay where they were)
	_remove_box(shell, Vector3(13.0, (F2 + 7.5) * 0.5, -64.0), Vector3(8.0, 7.5 - F2, 40.0))
	b.box(Vector3(13.0, (F2 + 7.5) * 0.5, -61.0), Vector3(8.0, 7.5 - F2, 34.0), BO.PLASTER)
	b.box(Vector3(16.0, (F2 + 7.5) * 0.5, -81.0), Vector3(2.0, 7.5 - F2, 6.0), BO.PLASTER)
	b._room("ida")
	b._floor2(4.5, 15.0, -84.0, -78.0, IDA_FLOOR)
	b._ceiling2(4.5, 15.0, -84.0, -78.0, IDA_WALL.darkened(0.3))
	b._faces([
		["z", -84.0, 4.5, 15.0, 1, true],
		["z", -78.0, 4.5, 15.0, -1],
		["x", 15.0, -84.0, -78.0, -1, true],
		["x", 4.5, -84.0, -78.0, 1],
	], IDA_WALL, F2, C2, IDA_WALL.darkened(0.35), 0.95)
	_rug(7.6, 12.6, -81.8, -79.3, IDA_RUG)
	_window_inside()
	# the door from the gallery: the leaf open into the room, hinges at the north jamb (spec 4.1); the closed leaf of
	# the gallery (door_ida) is hidden for this point and in the patch idadoor_open (decision 42: one leaf)
	_casing2(4.5 + TI * 0.5 + 0.025, -83.0, 1.0, 2.2, BO.WALNUT.darkened(0.2))
	_leaf(Vector3(4.5 + TI * 0.5, F2, -83.5), Vector3(0, 0, 1), Vector3(1, 0, 0), 88.0, 0.96, 2.18, BO.WALNUT)
	for n in _by_obj(b._room("gal"), "door_ida", []):
		_add_list_meta(n, "hide_for", ["state:idadoor_open", "VP-IDA-1"])
	b._room("ida")
	_desk()
	_bedside_and_bed()
	_chest()
	_sewing_chair()
	_life()
	# light: the even daylight of the north window, the desk lamp on (4.2), a weak pendant
	b._omni(Vector3(WIN_X, F2 + 1.8, -82.9), DAY, 1.1, 6.5, false)
	b._spot(Vector3(WIN_X, F2 + 2.2, -83.4), Vector3(WIN_X + 0.6, F2, -80.8), DAY, 1.2, 40.0, false, 6.0)
	b._omni(Vector3(9.8, F2 + 2.4, -80.6), Color("#E4DCD2"), 0.35, 8.0, false)
	_mark("VP-IDA-1", "VP-GAL-1", Vector2(4.5, -83.0), F2)


func _casing2(o: float, c: float, w: float, h: float, col: Color) -> void:
	b.box(Vector3(o, F2 + h + 0.06, c), Vector3(0.04, 0.12, w + 0.24), col, 0.0, false)
	b.box(Vector3(o, F2 + h * 0.5, c - w * 0.5 - 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
	b.box(Vector3(o, F2 + h * 0.5, c + w * 0.5 + 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)


func _rug(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	b.box(Vector3((x0 + x1) * 0.5, F2 + 0.018, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.016, z1 - z0), col, 0.0, false)
	var w := 0.12
	for zz in [z0 + w * 0.5, z1 - w * 0.5]:
		b.box(Vector3((x0 + x1) * 0.5, F2 + 0.022, zz), Vector3(x1 - x0, 0.012, w), col.darkened(0.3), 0.0, false)
	for xx in [x0 + w * 0.5, x1 - w * 0.5]:
		b.box(Vector3(xx, F2 + 0.022, (z0 + z1) * 0.5), Vector3(w, 0.012, z1 - z0), col.darkened(0.3), 0.0, false)


## The window from inside (HS-IDA-WINDOW, 5.1): frame and glazing as the doctor's (bar in the middle, transom at 0.6
## of the height), the «glass» a pale daylight panel; the lower half is bare here — Ida's sheets (L 1, N 2, S 3) are a
## values layer at the anchors ida_sheet_1…3. Curtains drawn aside.
func _window_inside() -> void:
	var zi := -84.0 + TX                                  # the inner face
	var y0 := WIN_Y.x
	var y1 := WIN_Y.y
	var c := WIN_X
	var fr := _mat(FRAME)
	b._obj = "ida_window"
	b.box(Vector3(c, (y0 + y1) * 0.5, zi + 0.01), Vector3(WIN_W, y1 - y0, 0.02), DAY, 0.0, false, 0.85)
	b._obj = ""
	var zo := zi + 0.04
	b.obox(Vector3(c, y1 + 0.045, zo), Vector3(WIN_W + 0.18, 0.09, 0.05), Basis(), fr)
	b.obox(Vector3(c, y0 - 0.045, zo), Vector3(WIN_W + 0.18, 0.09, 0.05), Basis(), fr)
	b.obox(Vector3(c - WIN_W * 0.5 - 0.045, (y0 + y1) * 0.5, zo), Vector3(0.09, y1 - y0, 0.05), Basis(), fr)
	b.obox(Vector3(c + WIN_W * 0.5 + 0.045, (y0 + y1) * 0.5, zo), Vector3(0.09, y1 - y0, 0.05), Basis(), fr)
	b.obox(Vector3(c, (y0 + y1) * 0.5, zo - 0.01), Vector3(0.04, y1 - y0, 0.04), Basis(), fr)
	b.obox(Vector3(c, y0 + (y1 - y0) * 0.6, zo - 0.01), Vector3(WIN_W, 0.04, 0.04), Basis(), fr)
	b.obox(Vector3(c, y0 - 0.02, zi + 0.09), Vector3(WIN_W + 0.3, 0.04, 0.18), Basis(), _mat(FRAME.darkened(0.2)))
	for sx in [-1.0, 1.0]:                                  # curtains drawn aside, faded brown
		b.box(Vector3(c + sx * (WIN_W * 0.5 + 0.2), F2 + 1.75, zi + 0.1), Vector3(0.36, 3.0, 0.05), Color("#5A4636"), 0.0, false)
	# the three places of Ida's sheets on the lower half (values layer; slot 1 is the only one on easy)
	var ym := y0 + (y1 - y0) * 0.27
	for k in 3:
		var sx := c + (k - 1) * 0.35
		b.anchor("ida_sheet_%d" % (k + 1), Vector3(sx, ym, zi + 0.03), ["VP-IDA-1"], 0.17)
	b.anchor("HS-IDA-WINDOW", Vector3(c, (y0 + y1) * 0.5, zi + 0.05), ["VP-IDA-1"], 0.62)


## HS-IDA-DESK (13.8; −82.6): the open catalog (card box, the empty «summary table» notebook, the cover with its
## pocket), the green-shaded lamp (lit), the pencil box, a cup of cold tea.
func _desk() -> void:
	var dk := Vector3(13.8, F2, -82.6)
	b._table(dk, 1.25, 0.66, 0.78, BO.WALNUT)
	b._chair(dk + Vector3(0.0, 0, 0.62), 0.0)
	var top := dk.y + 0.78
	b._obj = "catalog"
	b.box(Vector3(dk.x - 0.3, top + 0.07, dk.z - 0.1), Vector3(0.3, 0.14, 0.4), Color("#6A4A30"), 0.0, false)  # card box
	for k in 12:
		b.box(Vector3(dk.x - 0.3, top + 0.12, dk.z - 0.27 + k * 0.03), Vector3(0.26, 0.09, 0.004), PAPER.darkened(0.06), 0.0, false)
	b._obj = "summary_table"
	b.box(Vector3(dk.x + 0.1, top + 0.006, dk.z + 0.05), Vector3(0.42, 0.012, 0.3), PAPER, 6.0, false, 0.05)
	for k in 5:                                         # the empty grid (rows), the strips come with the layer
		b.box(Vector3(dk.x + 0.1, top + 0.013, dk.z - 0.07 + k * 0.06), Vector3(0.38, 0.002, 0.004), Color("#7A8290"), 6.0, false)
	b._obj = "catalog_cover"
	b.box(Vector3(dk.x + 0.42, top + 0.008, dk.z - 0.12), Vector3(0.24, 0.016, 0.32), Color("#4A3A2A"), -12.0, false)
	b.box(Vector3(dk.x + 0.42, top + 0.018, dk.z - 0.02), Vector3(0.2, 0.006, 0.1), Color("#5A4834"), -12.0, false)   # the pocket
	b._obj = ""
	b.box(Vector3(dk.x + 0.35, top + 0.02, dk.z + 0.2), Vector3(0.18, 0.04, 0.06), Color("#3A4A5A"), 20.0, false)   # pencil box
	b.cyl(Vector3(dk.x - 0.05, top, dk.z + 0.22), 0.04, 0.07, BO.IVORY.darkened(0.08), false, 12)              # the cup
	b.cyl(Vector3(dk.x - 0.05, top + 0.062, dk.z + 0.22), 0.034, 0.004, Color("#7A5A34"), false, 12)
	b.cyl(Vector3(dk.x + 0.45, top, dk.z - 0.22), 0.06, 0.02, BO.BRASS.darkened(0.35), false, 12)            # the lamp
	b.cyl(Vector3(dk.x + 0.45, top + 0.02, dk.z - 0.22), 0.012, 0.3, BO.BRASS.darkened(0.35), false, 8)
	b.box(Vector3(dk.x + 0.45, top + 0.34, dk.z - 0.18), Vector3(0.3, 0.1, 0.14), Color("#2E5A3A"), 0.0, false, 0.6)
	b._omni(Vector3(dk.x + 0.35, top + 0.25, dk.z), WARM, 0.9, 3.5, true)
	b.anchor("HS-IDA-DESK", Vector3(dk.x + 0.05, top + 0.06, dk.z), ["VP-IDA-1"], _r_for("VP-IDA-1", dk, 16.0))


## HS-IDA-BEDSIDE (9.3; −83.55), 0.6: Ida's working notebook (open, with a ribbon) and a faded framed photograph
## (a man at a bench, no face, no marks); the bed east of it (made, a plaid), the suitcase under it (no tag).
func _bedside_and_bed() -> void:
	var nt := Vector3(9.3, F2, -83.55)
	b.box(nt + Vector3(0, 0.3, 0), Vector3(0.45, 0.6, 0.38), BO.WALNUT)
	b._obj = "ida_notebook"
	b.box(nt + Vector3(-0.08, 0.607, 0.08), Vector3(0.24, 0.012, 0.17), PAPER, -10.0, false, 0.04)
	b.box(nt + Vector3(-0.08, 0.614, 0.08), Vector3(0.006, 0.004, 0.16), Color("#6A5A48"), -10.0, false)
	b.box(nt + Vector3(-0.04, 0.61, 0.17), Vector3(0.006, 0.002, 0.08), Color("#8A2A2A"), -10.0, false)     # ribbon
	b._obj = "ida_photo"
	b.obox(nt + Vector3(0.12, 0.69, 0.0), Vector3(0.14, 0.18, 0.015), Basis(Vector3.RIGHT, deg_to_rad(-12.0)), _mat(BO.WALNUT.darkened(0.25)))
	b.obox(nt + Vector3(0.12, 0.69, 0.009), Vector3(0.1, 0.14, 0.004), Basis(Vector3.RIGHT, deg_to_rad(-12.0)), _mat(Color("#B8AC94")))
	b._obj = ""
	b.anchor("HS-IDA-BEDSIDE", nt + Vector3(0, 0.65, 0), ["VP-IDA-1"], _r_for("VP-IDA-1", nt, 14.0))
	var bd := Vector3(10.45, F2, -82.95)
	b.box(bd + Vector3(0, 0.25, 0), Vector3(1.4, 0.5, 2.0), BO.WALNUT)
	b.box(bd + Vector3(0, 0.55, 0.05), Vector3(1.34, 0.12, 1.86), Color("#C9C2B2"), 0.0, false)
	b.box(bd + Vector3(0, 0.63, 0.3), Vector3(1.38, 0.06, 1.4), Color("#6A4A3A"), 0.0, false)               # the plaid
	for k in 4:
		b.box(bd + Vector3(0, 0.665, -0.3 + k * 0.4), Vector3(1.39, 0.004, 0.05), Color("#3A4A3A"), 0.0, false)
	b.box(bd + Vector3(0, 0.66, -0.75), Vector3(0.9, 0.12, 0.35), Color("#DAD4C6"), 0.0, false)
	b.box(bd + Vector3(0, 0.75, -0.98), Vector3(1.4, 1.0, 0.08), BO.WALNUT.darkened(0.1), 0.0, false)
	b.box(Vector3(10.4, F2 + 0.12, -82.6), Vector3(0.7, 0.2, 0.45), Color("#5A4030"), 0.0, false)             # suitcase
	b.box(Vector3(10.4, F2 + 0.23, -82.6), Vector3(0.12, 0.02, 0.03), BO.IRON.lightened(0.2), 0.0, false)


## HS-IDA-CHEST (14.32; −79.4): the chest of drawers; on it the wooden gear tray (0.4 × 0.4, brass gears in their
## sockets, Tarn's tag tied to it) and the inventory cards with drawings of gears; the storm lantern on the floor.
func _chest() -> void:
	var cm := Vector3(14.32, F2, -79.4)
	b.box(cm + Vector3(0, 0.45, 0), Vector3(0.55, 0.9, 1.2), BO.WALNUT.darkened(0.05))
	for k in 3:
		b.box(cm + Vector3(-0.28, 0.18 + k * 0.27, 0), Vector3(0.01, 0.2, 1.08), BO.WALNUT.darkened(0.2), 0.0, false)
		b.box(cm + Vector3(-0.29, 0.18 + k * 0.27, 0), Vector3(0.02, 0.03, 0.12), BO.BRASS.darkened(0.4), 0.0, false)
	var tr := cm + Vector3(0, 0.9, -0.2)
	b._obj = "gear_tray"
	b.box(tr + Vector3(0, 0.02, 0), Vector3(0.4, 0.04, 0.4), Color("#8A6A44"), 0.0, false)
	for i in 3:
		for j in 3:
			var g := tr + Vector3(-0.12 + i * 0.12, 0.045, -0.12 + j * 0.12)
			b.cyl(g, 0.04 - 0.008 * ((i + j) % 3), 0.012, BO.BRASS, false, 14).material_override = _brass(0.1)
	b._obj = "tray_tag"
	b.box(tr + Vector3(-0.24, 0.03, 0.12), Vector3(0.07, 0.003, 0.04), PAPER.darkened(0.05), 25.0, false, 0.04)
	b._obj = "inventory_cards"
	for k in 3:
		b.box(cm + Vector3(-0.02 + k * 0.01, 0.905 + k * 0.004, 0.3 - k * 0.02), Vector3(0.12, 0.003, 0.18), PAPER, 6.0 * k, false, 0.04)
	b._obj = ""
	b.anchor("HS-IDA-CHEST", tr + Vector3(0, 0.08, 0.15), ["VP-IDA-1"], _r_for("VP-IDA-1", cm, 14.0))
	b._spot(tr + Vector3(-1.2, 1.2, -0.3), tr + Vector3(0, 0.05, 0.1), WARM, 2.0, 20.0, false, 3.0)
	var ln := Vector3(14.5, F2, -80.3)                    # the storm lantern («летучая мышь»), no touch
	b.cyl(ln, 0.07, 0.03, BO.IRON, false, 10)
	b.cyl(ln + Vector3(0, 0.03, 0), 0.055, 0.14, Color("#8A9AA0"), false, 10)
	b.cyl(ln + Vector3(0, 0.17, 0), 0.07, 0.03, BO.IRON, false, 10)


## HS-IDA-SEWING: the armchair (11.5; −78.6), on its seat the old sewing box (worn velvet, brass clasp), lid ajar.
func _sewing_chair() -> void:
	var ac := Vector3(11.5, F2, -78.6)
	var lc := LEATHER.lightened(0.1)
	b.box(ac + Vector3(0, 0.22, 0), Vector3(0.8, 0.44, 0.75), lc)
	b.box(ac + Vector3(0, 0.7, 0.3), Vector3(0.8, 0.6, 0.16), lc)
	for sx in [-0.36, 0.36]:
		b.box(ac + Vector3(sx, 0.55, 0), Vector3(0.1, 0.25, 0.75), lc.darkened(0.1))
	b._obj = "sewing_box"
	var sb := ac + Vector3(0, 0.44, -0.08)
	b.box(sb + Vector3(0, 0.06, 0), Vector3(0.34, 0.12, 0.24), Color("#5A2A34"), 0.0, false)
	b.obox(sb + Vector3(0, 0.2, 0.15), Vector3(0.34, 0.015, 0.24), Basis(Vector3.RIGHT, deg_to_rad(-55.0)), _mat(Color("#6A3440")))   # lid ajar
	b.box(sb + Vector3(0, 0.121, 0), Vector3(0.31, 0.004, 0.21), Color("#2A1A1E"), 0.0, false)                 # the dark inside
	for k in 4:                                                                     # reels of thread, a thimble
		b.cyl(sb + Vector3(-0.1 + k * 0.06, 0.1, -0.05 + (k % 2) * 0.06), 0.018, 0.03, [Color("#B83A3A"), Color("#E0D8C0"), Color("#3A5A8A"), BO.BRASS][k], false, 10)
	b.box(sb + Vector3(0, 0.1, -0.123), Vector3(0.04, 0.03, 0.006), BO.BRASS, 0.0, false).material_override = _brass()
	b._obj = ""
	b.anchor("HS-IDA-SEWING", sb + Vector3(0, 0.1, 0), ["VP-IDA-1"], _r_for("VP-IDA-1", ac, 14.0))
	b._spot(sb + Vector3(0.0, 1.3, -0.9), sb + Vector3(0, 0.1, 0), WARM, 2.2, 18.0, false, 3.0)              # accent (the active thing)


## Coat stand (cardigan, the tool bag closed), the washstand with its mirror, the pendant lamp off the axis.
func _life() -> void:
	var cs := Vector3(9.2, F2, -78.45)
	b.cyl(cs, 0.18, 0.03, BO.WALNUT, false, 10)
	b.cyl(cs, 0.025, 1.75, BO.WALNUT, false, 8)
	b.box(cs + Vector3(0, 1.3, 0.0), Vector3(0.44, 0.7, 0.16), CARDIGAN, 0.0, false)
	b.box(cs + Vector3(0.12, 0.95, -0.1), Vector3(0.3, 0.24, 0.14), LEATHER, 0.0, false)                     # tool bag, shut
	b.box(cs + Vector3(0.12, 1.2, -0.1), Vector3(0.02, 0.3, 0.02), LEATHER.darkened(0.2), 0.0, false)          # its strap
	var ws := Vector3(4.95, F2, -80.4)
	b.box(ws + Vector3(0, 0.42, 0), Vector3(0.48, 0.84, 0.8), BO.WALNUT.darkened(0.05))
	b.cyl(ws + Vector3(0, 0.84, 0), 0.17, 0.08, Color("#D9D4C8"), false, 18)
	b.cyl(ws + Vector3(0.0, 0.84, 0.28), 0.06, 0.24, Color("#D9D4C8"), false, 12)
	b.box(ws + Vector3(-0.2, 1.55, 0), Vector3(0.03, 0.6, 0.45), Color("#9AA6A8"), 0.0, false, 0.05)
	var pend := Vector3(11.0, 0, -80.6)
	b.capsule(Vector3(pend.x, C2, pend.z), Vector3(pend.x, C2 - 0.7, pend.z), 0.008, _mat(BO.IRON))
	b._lamp_shade(Vector3(pend.x, C2 - 0.75, pend.z), Vector3(0.3, 0.12, 0.3), 0.4)


# ================================================================== A5: old points

func _old_points() -> void:
	# --- VP-HALL-1: the clock at 13 (spec 7.1; values EV-ZONE6-ENTER.clock — programmer 1)
	var hall: Node3D = b._room("hall")
	var before: Node = hall.find_child("before_clock_18_clock_19", false, false)
	if before:
		_add_list_meta(before, "hide_for", ["state:clock_13"])
	if _want_patch("clock_13"):
		var ck := Vector3(0, F, -81.25)
		b.patch_begin("clock_13", ["VP-HALL-1"], ["cu_hall_clock"])
		for hand in [[30.0, 0.11, 0.022], [0.0, 0.17, 0.014]]:
			var ha := deg_to_rad(float(hand[0]))
			var hl := float(hand[1])
			b.obox(ck + Vector3(sin(ha) * hl * 0.5, 1.98 + cos(ha) * hl * 0.5, 0.242), Vector3(float(hand[2]), hl, 0.005),
				Basis(Vector3.FORWARD, -ha), _mat(BO.INK))
		b.patch_end()
	# --- VP-GAL-1: Ida's door open (after П25) — the room through the doorway, lit by its window
	b._room("gal")
	if _want_patch("idadoor_open"):
		b.patch_begin("idadoor_open", ["VP-GAL-1"], [], ["ida"])
		b._omni(Vector3(6.0, F2 + 1.9, -82.4), DAY, 1.0, 4.5, false)
		b.patch_end()
	_mark("VP-GAL-1", "VP-IDA-1", Vector2(4.5, -83.0), F2)
	# --- VP-IDA-1: the summary table filled (after IDA-01): the strips in the cells of the notebook
	b._room("ida")
	if _want_patch("ida_table_filled"):
		b.patch_begin("ida_table_filled", ["VP-IDA-1"], ["cu_ida_desk"])
		var top := F2 + 0.78
		for r in 4:
			for k in 3:
				b.box(Vector3(13.8 + 0.1 - 0.12 + k * 0.12, top + 0.016, -82.6 + 0.05 - 0.04 + r * 0.06 - 0.06),
					Vector3(0.1, 0.002, 0.035), Color("#C8B48A"), 6.0, false, 0.05)
		b.patch_end()
	# --- VP-WORK-1: the 24 drawers of the cabinet of drawings (values layer cabinet_drawer_open: the drawer of
	# PZ-IDA-01.answer_drawer) and the two tracings clipped on the light table (lighttable_sheets)
	var cab := Vector3(19.9, FLW, -74.22)
	for i in 6:
		for j in 4:
			var p := cab + Vector3(-1.05 + i * 0.355 + 0.17, 0.42 + j * 0.3, 0.3)
			b.anchor("work_drawer_r%dc%d" % [4 - j, i + 1], p, ["VP-WORK-1"], 0.15)
	b._room("workshop")
	if _want_patch("lighttable_sheets"):
		b.patch_begin("lighttable_sheets", ["VP-WORK-1"], ["cu_work_lighttable"])
		var lt := Vector3(18.0, FLW, -69.2)
		var bas := Basis(Vector3.RIGHT, deg_to_rad(-18.0))
		var tr := StandardMaterial3D.new()
		tr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tr.albedo_color = Color(0.95, 0.93, 0.86, 0.75)
		tr.emission_enabled = true
		tr.emission = Color(0.95, 0.93, 0.86)
		tr.emission_energy_multiplier = 0.3
		b.obox(lt + Vector3(-0.03, 0.885, 0.01), Vector3(0.5, 0.004, 0.36), bas, tr)
		b.obox(lt + Vector3(0.03, 0.89, -0.01), Vector3(0.5, 0.004, 0.36), bas * Basis(Vector3.UP, deg_to_rad(3.0)), tr)
		b.obox(lt + Vector3(0.0, 0.92, -0.16), Vector3(0.12, 0.025, 0.05), bas, _brass(0.15))           # the brass clip
		b.patch_end()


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


## Martha's bucket (in the left hand) and the bunch of keys at her belt.
func _martha_things(fig: Node3D, keys: bool) -> void:
	b._part_cone(fig, Vector3(-0.32, 0.05, -0.05), 0.11, 0.13, 0.24, _mat(Color("#7A7A74")))
	b._part_capsule(fig, Vector3(-0.32, 0.29, -0.05), Vector3(-0.27, 0.62, -0.02), 0.01, _mat(BO.IRON))
	if keys:
		for k in 4:
			b._part_box(fig, Vector3(0.16 + k * 0.015, 0.72 - k * 0.02, -0.12), Vector3(0.01, 0.07, 0.004), _mat(BO.BRASS.darkened(0.3)), 0.0)
		b._part_sphere(fig, Vector3(0.17, 0.78, -0.12), Vector3(0.03, 0.03, 0.006), _mat(BO.IRON.lightened(0.2)))


## Ida seated at a small reading table (the table in front of her, towards the viewer): chair, bent legs, the
## upright torso, forearms on the table over an open book; cardigan, dust sleeves, the brooch, short dark hair.
func _ida_seated(fig: Node3D) -> void:
	var skin := _mat(Color("#E2C4AC"))
	var hair := _mat(Color("#2A2220"))
	var cardigan := _mat(CARDIGAN)
	var wood := _mat(BO.WALNUT)
	b._part_box(fig, Vector3(0, 0.43, 0.05), Vector3(0.42, 0.04, 0.42), wood, 0.0)                              # chair seat
	b._part_box(fig, Vector3(0, 0.8, 0.25), Vector3(0.42, 0.7, 0.04), wood, 0.0)                                # its back
	for sx in [-0.18, 0.18]:
		for sz in [-0.13, 0.23]:
			b._part_box(fig, Vector3(sx, 0.21, sz), Vector3(0.035, 0.42, 0.035), wood, 0.0)
	var skirt := _mat(Color("#3A3E4A"))
	for sx in [-0.08, 0.08]:
		b._part_capsule(fig, Vector3(sx, 0.5, 0.05), Vector3(sx, 0.5, -0.3), 0.075, skirt)                    # thighs (skirt)
		b._part_capsule(fig, Vector3(sx, 0.47, -0.32), Vector3(sx, 0.06, -0.34), 0.045, _mat(Color("#2A2624")))   # shins
		b._part_box(fig, Vector3(sx, 0.03, -0.4), Vector3(0.08, 0.05, 0.18), _mat(Color("#1E1A18")), 0.0)     # shoes
	b._part_capsule(fig, Vector3(0, 0.62, 0.08), Vector3(0, 0.98, 0.06), 0.15, cardigan)                       # torso
	b._part_box(fig, Vector3(0, 1.02, -0.07), Vector3(0.11, 0.05, 0.03), _mat(BO.IVORY), 0.0)                  # round collar
	b._part_sphere(fig, Vector3(0.07, 0.9, -0.09), Vector3(0.018, 0.018, 0.008), b._mat2(BO.BRASS, 0.3, 0.8, 0.1))   # brooch
	for sx in [-1.0, 1.0]:
		b._part_capsule(fig, Vector3(sx * 0.18, 0.98, 0.05), Vector3(sx * 0.2, 0.78, -0.12), 0.05, cardigan)  # upper arms
		b._part_capsule(fig, Vector3(sx * 0.2, 0.78, -0.12), Vector3(sx * 0.08, 0.8, -0.42), 0.042, _mat(Color("#C9C4B6")))   # dust sleeves on the table
	b._part_sphere(fig, Vector3(0, 1.16, 0.02), Vector3(0.095, 0.115, 0.095), skin)                            # head, bent a little
	b._part_sphere(fig, Vector3(0, 1.21, 0.04), Vector3(0.105, 0.08, 0.105), hair)
	b._part_sphere(fig, Vector3(0, 1.15, 0.06), Vector3(0.1, 0.07, 0.08), hair)
	b._part_capsule(fig, Vector3(0.09, 1.22, 0.0), Vector3(0.11, 1.14, 0.07), 0.006, _mat(Color("#C8A040")))   # pencil behind the ear
	b._part_box(fig, Vector3(0, 0.38, -0.55), Vector3(0.75, 0.76, 0.5), wood, 0.0)                              # the reading table
	b._part_box(fig, Vector3(0, 0.775, -0.45), Vector3(0.3, 0.012, 0.22), _mat(PAPER), 0.0)                   # the open book
	b._part_box(fig, Vector3(0.25, 0.79, -0.65), Vector3(0.12, 0.03, 0.16), _mat(PAPER.darkened(0.08)), 0.0)  # a card stack


func _people() -> void:
	# HALL-1: Martha by the stairs with her bucket and the bunch of keys (Veronica's stairs spot: she is in her room)
	_martha_things(_figure("martha_hall_keys", "fig_martha", Vector3(2.5, F, -75.45), 235.0, "NPC-HALL-MARTHA-KEYS", ["VP-HALL-1"]), true)
	# GAL-1: Martha beside Ida's door (spec 5.3 gives (3.6; −82.2) — in front of the door, over its touch point and the
	# exit mark; director 17.12: beside it): (4.0; −80.6), 5.0 m, 17° south of the door, turned to the viewpoint
	_martha_things(_figure("martha_gal", "fig_martha", Vector3(4.0, F2, -80.6), 246.0, "NPC-GAL-MARTHA", ["VP-GAL-1"]), true)
	# IDA-1: Martha dusting the washstand (5.6; −79.6), 4.4 m, three-quarter to the viewpoint
	_martha_things(_figure("martha_ida", "fig_martha", Vector3(5.6, F2, -79.6), 255.0, "NPC-IDA-MARTHA", ["VP-IDA-1"]), false)
	# LIB-1: Ida at a small reading table by the east window (14.0; −82.4), 4.4 m, ~51° — between HS-LIB-CASES-N and
	# -E; she sits (spec 5.3); the table and the chair are part of the sprite (no new furniture on the painted library)
	var ida: Node3D = _figure("ida_lib", "fig_ida", Vector3(14.0, F, -82.4), 230.0, "NPC-LIB-IDA", ["VP-LIB-1"])
	_ida_seated(ida)


# ================================================================== A4: viewpoint, A6: close-ups and screens

func _viewpoints() -> void:
	var vps: Node3D = b._vps
	b.vp("VP-IDA-1", VP6["VP-IDA-1"].x, VP6["VP-IDA-1"].y, 45.0, true, F2)
	var m: Node3D = vps.get_child(vps.get_child_count() - 1)
	m.set_meta("rooms", ["ida", "gal", "shell"])
	m.set_meta("exposure", 1.15)
	m.set_meta("panorama", "pan_ida_1_day")


func _closeups() -> void:
	var rooms := ["ida", "gal"]
	_cu("cu_ida_desk", Vector3(12.95, F2 + 1.5, -81.85), Vector3(13.85, F2 + 0.8, -82.65), 50.0, rooms, "VP-IDA-1")
	_cu("cu_ida_bedside", Vector3(9.3, F2 + 1.3, -82.55), Vector3(9.3, F2 + 0.62, -83.55), 44.0, rooms, "VP-IDA-1")
	_cu("cu_ida_chest", Vector3(13.25, F2 + 1.55, -79.55), Vector3(14.3, F2 + 0.95, -79.55), 48.0, rooms, "VP-IDA-1")
	_cu("cu_ida_sewing", Vector3(11.5, F2 + 1.3, -79.55), Vector3(11.5, F2 + 0.55, -78.7), 44.0, rooms, "VP-IDA-1")
	_cu("cu_ida_window", Vector3(WIN_X, F2 + 1.6, -82.0), Vector3(WIN_X, F2 + 1.62, -83.65), 60.0, rooms, "VP-IDA-1")
	# screens: IDA-01 the summary table from above; WORK-05 the cabinet front and the light table from above
	_cu("cu_ida_table", Vector3(13.9, F2 + 1.35, -82.5), Vector3(13.9, F2 + 0.78, -82.56), 40.0, rooms, "VP-IDA-1")
	_cu("cu_work_cabinet", Vector3(19.9, FLW + 1.05, -71.9), Vector3(19.9, FLW + 1.05, -74.0), 50.0, ["workshop"], "VP-WORK-1")
	_cu("cu_work_lighttable", Vector3(18.0, FLW + 1.7, -68.85), Vector3(18.0, FLW + 0.87, -69.2), 40.0, ["workshop"], "VP-WORK-1")


## The confession `scene_ida_conf` (EV-IDA-CONF, B8): the library in the afternoon, the lamps out, Ida by the east
## window with the reading table, seen from VP-LIB-1. Key state:ida_conf.
func _conf_frame() -> void:
	var lib: Node = b.get_node("Geometry").get_node_or_null("Room_lib")
	if lib == null:
		return
	for c in _all_nodes(lib, []):
		if c is Light3D:
			_add_list_meta(c, "hide_for", ["state:ida_conf"])
		elif c is GeometryInstance3D:
			var mm = (c as GeometryInstance3D).material_override
			if mm is BaseMaterial3D and (mm as BaseMaterial3D).emission_enabled:
				_add_list_meta(c, "hide_for", ["state:ida_conf"])
	for c in _all_nodes(b.get_node("Geometry"), []):
		if c is Node3D and c.has_meta("hide_for") and "FACADE" in c.get_meta("hide_for"):
			_add_list_meta(c, "hide_for", ["state:ida_conf"])
	var root := _show_node(["state:ida_conf"], lib as Node3D)
	var pv: Node3D = b._geo
	b._geo = root
	b._omni(Vector3(11.0, F + 2.4, -80.0), Color("#ECEEF0"), 1.2, 10.0, false)
	for wx in [8.1, 13.9]:
		b._spot(Vector3(wx, F + 2.4, -83.4), Vector3(wx + 0.4, F, -80.5), DAY, 1.8, 36.0, true, 7.0)
	var fig: Node3D = b.person("fig_ida", Vector3(14.0, F, -82.4), 230.0)
	_ida_seated(fig)
	fig.get_parent().remove_child(fig)
	root.add_child(fig)
	b._geo = pv
	_cu("scene_ida_conf", Vector3(10.6, F + 1.5, -79.6), Vector3(13.6, F + 1.05, -82.1), 50.0, ["lib", "hall"], "state:ida_conf")


# ================================================================== bag icons (items.yaml inspect assets, zone 6)

## The third brass feather F3 (as F2/F4, three notches), the blueprint fragment (two tracings on a brass clip), the
## punch card (a stiff card with rows of holes and a cut corner), the phonograph crank (bent steel, wooden grip).
func _icon_models6() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	for asset in ["item_feather3", "item_blueprint_frag", "item_punch_card", "item_phono_crank"]:
		var n := Node3D.new()
		n.name = asset
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		b._geo = n
		i += 1
		var o := Vector3.ZERO
		match asset:
			"item_feather3":
				var bm: StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.12)
				b.ellipsoid(o + Vector3(0, 0.004, 0), Vector3(0.025, 0.004, 0.08), BO.BRASS).material_override = bm
				for k in 4:
					b.box(o + Vector3(0, 0.008, -0.05 + k * 0.03), Vector3(0.042, 0.001, 0.006), BO.BRASS.darkened(0.35), 0.0, false)
				b.box(o + Vector3(0, 0.004, 0.1), Vector3(0.004, 0.004, 0.05), BO.BRASS.darkened(0.1), 0.0, false)
				for k in 3:
					b.box(o + Vector3(0.004, 0.006, 0.083 + k * 0.009), Vector3(0.006, 0.003, 0.003), BO.INK, 0.0, false)
			"item_blueprint_frag":
				var tr := StandardMaterial3D.new()
				tr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				tr.albedo_color = Color(0.94, 0.92, 0.84, 0.8)
				b.obox(o, Vector3(0.2, 0.002, 0.14), Basis(), tr)
				b.obox(o + Vector3(0.008, 0.003, 0.006), Vector3(0.2, 0.002, 0.14), Basis(Vector3.UP, deg_to_rad(4.0)), tr)
				for r in [0.035, 0.022]:                                                   # the wheels, drawn
					b.torus_at(o + Vector3(-0.03 + r, 0.005, 0.0), r - 0.002, r, _mat(BO.INK))
				b.box(o + Vector3(0, 0.008, -0.068), Vector3(0.05, 0.012, 0.02), BO.BRASS, 0.0, false).material_override = _brass(0.15)
			"item_punch_card":
				b.box(o, Vector3(0.18, 0.002, 0.08), Color("#D8CBA8"), 0.0, false)
				b.box(o + Vector3(-0.085, 0.0005, -0.035), Vector3(0.016, 0.003, 0.016), Color("#D8CBA8").darkened(0.6), 45.0, false)
				for r in 4:
					for c in 9:
						if (r * 5 + c * 3) % 4 == 0:
							b.box(o + Vector3(-0.07 + c * 0.017, 0.0015, -0.024 + r * 0.016), Vector3(0.006, 0.002, 0.008), Color("#2A2420"), 0.0, false)
			"item_phono_crank":
				var st := _mat(BO.IRON.lightened(0.5))
				b.capsule(o + Vector3(-0.09, 0, 0), o + Vector3(0.02, 0, 0), 0.006, st)                    # the shaft
				b.capsule(o + Vector3(0.02, 0, 0), o + Vector3(0.02, 0, 0.06), 0.006, st)                   # the arm
				b.capsule(o + Vector3(0.02, 0, 0.06), o + Vector3(0.07, 0, 0.06), 0.012, _mat(Color("#5A3A24")))   # wooden grip
				b.box(o + Vector3(-0.095, 0, 0), Vector3(0.012, 0.01, 0.01), BO.IRON.lightened(0.3), 0.0, false)   # the square end
	b._geo = prev
