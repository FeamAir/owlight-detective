@tool
extends RefCounted
## Zone 8 blockout (docs/levels/slice-08-spec.md v0.2, 4.1–4.5, 5.1–5.4, 14.3 A1–A5, 14.4): day 2, evening, the
## curtains drawn, every lamp lit.
##   A1 the secretary's office (VP-SEC-1) in the east wing room `sec`: the office proper x 11…17, z −69…−57; a new
##      partition at z −69 (full height) with the built-in filing cabinet along it (dark oak drawers, depth 0.6) and a
##      niche for the service-line telephone (x 12.2…13.0); the strip z −75…−69 behind it is no room. The window of
##      the east facade (x 17, z −66, blockout_zone4.gd _secretary_window, 1.2 × 1.5) has its dark green curtain drawn
##      inside — nothing is seen through it, as outside on the painted GARD-1. The wall of the shell is not cut (the
##      drawn curtain covers the whole opening: the same picture from both sides; spec 4.1 «прорезать» — report).
##      The adjoining door to Tarn's study (П26) open (its closed leaf on the study side hidden for this point), the
##      corridor door (П27) closed with its plate on this side.
##   A2 the music salon (VP-MUS-1) inside the annex box (blockout_house.gd _annex): its own walls in fabric, carpet,
##      no window (spec 4.1); the solid box of Room_salon stays for the outside views (GARD-1, MAZE-C, PIER-1). The
##      double door to the drawing room (П17) open: the closed leaves on the drawing-room side hidden here.
##   A3 the things of 5.1–5.2 with their touch anchors (HS-SEC-*, HS-MUS-*, obj_id for the close-up ID passes) and the
##      transitions STUDY-1 ↔ SEC-1, LIV-1 ↔ MUS-1;
##   A4 the layers of 5.3 (patch_begin; built when world/patches.yaml has them or OWLIGHT_Z8_ALL is set, as zone 7):
##      on the new points carbon_on_desk, sec_safe_open (spec «safe_open» — that id is the study safe of zone 2),
##      secret_plate_in_door, phono_crank, cyl_1893_on, pianola_drawer_open; on the old points secdoor_open
##      (STUDY-1/2), terrace_shutters (STUDY-1/2), midnight_ring_up (STUDY-1/2), salon_door_open (LIV-1),
##      nursdoor_unlocked (GAL-1);
##   A5 the close-ups of 14.4: cu_midnight_reading, cu_sec_desk, cu_sec_carbon, cu_sec_schedule, cu_sec_phone,
##      cu_sec_safe, cu_mus_phono, cu_mus_pianola, cu_mus_boxes (+ cu_mus_box_bottom: the underside of one box).
## Values (calendar dots, the subscriber number and the meter, the cylinder label, the box bottoms, the roll's holes)
## are layers by values (5.4), not geometry: their places are value anchors (sec_cal_grid, sec_phone_plate,
## sec_phone_meter, mus_cyl_label, mus_box_mark, mus_roll_window).
##
## Not a scene script: blockout_house.gd build() calls build_house() (one line).

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const CH := 3.2
const C := F + CH
const F2 := F + CH
const TX := 0.35
const TI := 0.18
# --- the secretary's office (spec 4.1, 5.1)
const SEC_VP := Vector2(14.0, -63.0)
const SEC_X0 := 11.0
const SEC_X1 := 17.0
const SEC_Z0 := -69.0          # the partition
const SEC_Z1 := -57.0
const SEC_IN_E := 17.0 - TX     # the inner face of the east facade
const SEC_DESK := Vector2(15.9, -65.2)
const SEC_BASKET := Vector2(16.2, -63.6)
const SEC_SCHED := Vector3(16.95, 1.6, -60.0)
const SEC_SAFE := Vector2(11.6, -58.2)
const SEC_PHONE := Vector3(12.6, 1.5, -68.9)
const SEC_WIN_Z := -66.0
const SEC_DOOR_STUDY := Vector2(15.6, -57.0)
const SEC_DOOR_CORR := Vector2(11.0, -61.6)
# --- the music salon (spec 4.1, 5.2)
const MUS_VP := Vector2(-12.25, -87.0)
const MUS_X0 := -15.0
const MUS_X1 := -9.5
const MUS_Z0 := -90.0
const MUS_Z1 := -84.0
const MUS_PHONO := Vector2(-12.25, -89.55)
const MUS_PIANOLA := Vector2(-9.85, -87.3)
const MUS_BOXES := Vector2(-14.8, -87.2)
const MUS_DOOR := Vector2(-12.3, -84.0)
const WALL_T := 0.25            # the salon's own walls inside the annex box

const OAK := Color("#3A2A1E")
const OAK_LIGHT := Color("#5A4430")
const SEC_PLASTER := Color("#4E4A3E")
const SEC_FLOOR := Color("#3E3024")
const SEC_RUG := Color("#3E4A36")
const BAIZE := Color("#2F5A3A")
const CURTAIN := Color("#1F3A2C")
const SHADE_GREEN := Color("#2F7A4A")
const PURPLE_INK := Color("#5A3A7A")
const FABRIC := Color("#5A2E36")       # the salon's wall cloth: dark wine
const FABRIC_DARK := Color("#3E1E24")
const MUS_RUG := Color("#4A3A2A")
const MUS_CEIL := Color("#4A3A32")
const PAPER := Color("#EDE5CF")
const LAMP_WARM := Color("#FFC98A")
const ENAMEL := Color("#E8E4D8")
const STEEL := Color("#3A3E44")
const CARBON := Color("#1E2440")

var b      # the builder: blockout_house.gd
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z8_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry point

func build_house() -> void:
	_secretary()
	_salon()
	_viewpoints()
	_old_points()
	_closeups()
	b.set_meta("z8_module", self)
	b.ready.connect(_plan8, CONNECT_ONE_SHOT)
	b.ready.connect(_icon_models8, CONNECT_ONE_SHOT)


## Zone 8 bag icons (items.yaml inspect assets): the key plate — a flat brass plate with a notched bit that goes into
## the flat keyhole of П26 (spec 5.4); the nursery key — an old iron key with a ring bow.
func _icon_models8() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	for asset in ["item_key_plate", "item_nursery_key"]:
		var n := Node3D.new()
		n.name = asset
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		b._geo = n
		i += 1
		var o := Vector3.ZERO
		match asset:
			"item_key_plate":
				b.obox(o + Vector3(0, 0.04, 0), Vector3(0.05, 0.08, 0.006), Basis(), _brass(0.1))
				b.obox(o + Vector3(0, 0.1, 0), Vector3(0.022, 0.04, 0.005), Basis(), _brass(0.1))
				for k in 3:
					b.obox(o + Vector3(-0.008 + k * 0.008, 0.123 + (k % 2) * 0.004, 0), Vector3(0.005, 0.008, 0.005), Basis(), _brass(0.1))
				var hole: MeshInstance3D = b.cyl(o + Vector3(0, 0.03, -0.004), 0.008, 0.008, Color("#1A1A1A"), false, 16)
				hole.rotation_degrees = Vector3(90, 0, 0)
			"item_nursery_key":
				var iron := _mat(BO.IRON.lightened(0.3))
				var bow: MeshInstance3D = b.torus_at(o + Vector3(0, 0.03, 0), 0.006, 0.022, iron)
				bow.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
				b.capsule(o + Vector3(0, 0.055, 0), o + Vector3(0, 0.15, 0), 0.006, iron)
				b.obox(o + Vector3(0.012, 0.14, 0), Vector3(0.018, 0.02, 0.005), Basis(), iron)
				b.obox(o + Vector3(0.016, 0.125, 0), Vector3(0.01, 0.008, 0.005), Basis(), iron)
	b._geo = prev


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _brass(e: float = 0.12) -> StandardMaterial3D:
	return b._mat2(BO.BRASS, 0.3, 0.8, e)


func _glass() -> StandardMaterial3D:
	return b._mat2(Color("#C8D4D8"), 0.05, 0.9, 0.0, 0.08)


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


## Basis facing a heading (0 = north −z, 90 = east +x): local −z points along the heading.
func _face(heading: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(-heading))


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


func _obj(id: String) -> void:
	b._obj = id


## A drape: vertical folds (thin boxes alternating in depth) on a plane x = at (ax "x") or z = at, from a0 to a1.
func _drape(ax: String, at: float, a0: float, a1: float, y0: float, y1: float, col: Color, inward: float) -> void:
	var n := int(ceil(absf(a1 - a0) / 0.14))
	var step := (a1 - a0) / n
	for k in n:
		var c := a0 + step * (k + 0.5)
		var d := (0.03 if k % 2 == 0 else 0.07) * inward
		var shade := col if k % 2 == 0 else col.darkened(0.18)
		if ax == "x":
			b.box(Vector3(at + d, (y0 + y1) * 0.5, c), Vector3(0.04, y1 - y0, absf(step) + 0.01), shade, 0.0, false)
		else:
			b.box(Vector3(c, (y0 + y1) * 0.5, at + d), Vector3(absf(step) + 0.01, y1 - y0, 0.04), shade, 0.0, false)


## A small lamp glow: an emissive shade and a warm omni under it.
func _glow(pos: Vector3, energy: float, rng: float, shadow: bool = false) -> void:
	b._omni(pos, LAMP_WARM, energy, rng, shadow)


# ================================================================== A1: the secretary's office

func _secretary() -> void:
	var room: Node3D = b._room("sec")
	# the partition z −69 (full height) and the office's inner faces; the ceiling over the office only
	b.wall("z", SEC_Z0, SEC_X0, SEC_X1, F, C, TI, Color("#5A5048"))
	b._faces([["x", SEC_X0, SEC_Z0, SEC_Z1, 1.0], ["z", SEC_Z1, SEC_X0, SEC_X1, -1.0], ["x", SEC_X1, SEC_Z0, SEC_Z1, -1.0, true],
		["z", SEC_Z0, SEC_X0, SEC_X1, 1.0]], SEC_PLASTER, F, C, OAK, 1.05)
	b._ceiling(SEC_X0, SEC_X1, SEC_Z0, SEC_Z1, Color("#5A564A"))
	b._rug(12.2, 15.4, -66.6, -59.4, SEC_RUG)
	_window_curtain()
	_filing_cabinet()
	_ledger_shelves()
	_sec_desk()
	_basket()
	_schedule()
	_safe()
	_phone()
	_sec_doors()
	_sec_life()
	# light: one switch by the door — the desk lamp (green shade) and the sconce by the cabinet; a low warm fill
	_glow(Vector3(SEC_DESK.x + 0.4, F + 1.2, SEC_DESK.y + 0.6), 1.6, 4.5, true)
	_glow(Vector3(14.4, F + 2.05, SEC_Z0 + 0.75), 0.9, 5.5)
	b._omni(Vector3(13.4, F + 2.6, -61.5), Color("#E8C9A0"), 0.45, 9.0, false)
	b._omni(Vector3(12.0, F + 1.6, -58.8), Color("#E8C9A0"), 0.3, 4.0, false)
	b._geo = b._geo_root


## The east window from inside: a dark green heavy curtain drawn over the whole opening (spec 4.1), brass rod.
func _window_curtain() -> void:
	var x := SEC_IN_E - 0.08
	_obj("sec_curtain")
	_drape("x", x, SEC_WIN_Z - 0.95, SEC_WIN_Z + 0.95, F + 0.55, F + 2.75, CURTAIN, -1.0)
	b.box(Vector3(x - 0.02, F + 2.8, SEC_WIN_Z), Vector3(0.03, 0.03, 2.2), BO.BRASS, 0.0, false)
	_obj("")


## The built-in filing cabinet along the partition (south face z −68.4): drawers in a grid up to 2.4, the niche for the
## telephone at x 12.2…13.0 (the partition shows there), a cornice; dark oak, small brass pulls (no labels with digits).
func _filing_cabinet() -> void:
	_obj("sec_cabinet")
	var zf := SEC_Z0 + TI * 0.5 + 0.6
	for seg in [[SEC_X0 + 0.02, 12.2], [13.0, SEC_IN_E - 0.02]]:
		var x0: float = seg[0]
		var x1: float = seg[1]
		b.box(Vector3((x0 + x1) * 0.5, F + 1.2, zf - 0.3), Vector3(x1 - x0, 2.4, 0.6), OAK)
		var cols := int(round((x1 - x0) / 0.45))
		for i in cols:
			for j in 6:
				var cx := x0 + (x1 - x0) * (i + 0.5) / cols
				var cy := F + 0.2 + j * 0.38
				b.box(Vector3(cx, cy, zf + 0.012), Vector3((x1 - x0) / cols - 0.04, 0.34, 0.02), OAK_LIGHT.darkened(0.2), 0.0, false)
				b.box(Vector3(cx, cy + 0.08, zf + 0.03), Vector3(0.08, 0.02, 0.02), BO.BRASS.darkened(0.25), 0.0, false)
		b.box(Vector3((x0 + x1) * 0.5, F + 2.45, zf - 0.28), Vector3(x1 - x0 + 0.04, 0.1, 0.66), OAK.darkened(0.2), 0.0, false)
	_obj("")


## Account books on two shelves along the west wall between the partition and the corridor door (spines in a row —
## the years 1924–1931 are a painting matter; nothing else written).
func _ledger_shelves() -> void:
	_obj("sec_ledgers")
	var x := SEC_X0 + TI * 0.5 + 0.18
	var z0 := SEC_Z0 + TI * 0.5 + 0.7
	var z1 := -62.4
	b.box(Vector3(x, F + 0.9, (z0 + z1) * 0.5), Vector3(0.34, 1.8, z1 - z0), OAK.darkened(0.1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	for sh in 3:
		var y := F + 0.12 + sh * 0.56
		var z := z0 + 0.06
		while z < z1 - 0.1:
			var w := rng.randf_range(0.06, 0.09)
			var h := rng.randf_range(0.34, 0.42)
			var c := Color("#4A2E22").lerp(Color("#2E3A2A"), rng.randf())
			b.box(Vector3(x + 0.18, y + h * 0.5, z + w * 0.5), Vector3(0.03, h, w - 0.006), c, 0.0, false)
			z += w
	_obj("")


## The desk under the window (spec 5.1): green baize top, the flip calendar (October 1931 — dots by values), Felix's
## open diary, the lamp with the green shade; the chair with sleeve protectors on its back.
func _sec_desk() -> void:
	var c := Vector3(SEC_DESK.x, F, SEC_DESK.y)
	var top := F + 0.78
	_obj("sec_desk")
	b.box(c + Vector3(0, 0.38, 0), Vector3(0.75, 0.76, 1.5), OAK)
	b.box(Vector3(c.x, top - 0.01, c.z), Vector3(0.71, 0.02, 1.44), BAIZE, 0.0, false)
	_obj("sec_calendar")             # the flip desk calendar: two leaves in an A, the front one with the month grid
	var cal := Vector3(c.x + 0.1, top, c.z - 0.42)
	var cb := _face(270.0) * Basis(Vector3.RIGHT, deg_to_rad(-18.0))
	b.obox(cal + Vector3(0, 0.12, 0), Vector3(0.26, 0.24, 0.01), cb, _mat(PAPER))
	b.obox(cal + Vector3(0.05, 0.12, 0), Vector3(0.26, 0.24, 0.01), _face(270.0) * Basis(Vector3.RIGHT, deg_to_rad(18.0)), _mat(PAPER.darkened(0.1)))
	b.obox(cal + Vector3(0.02, 0.245, 0), Vector3(0.05, 0.01, 0.27), Basis(), _brass())
	for r in 6:                                                     # the grid lines (the digits and dots — values layer)
		b.obox(cal + Vector3(-0.012, 0.05 + r * 0.03, 0), Vector3(0.002, 0.002, 0.22), cb, _mat(Color("#7A7266")))
	b.anchor("sec_cal_grid", cal + Vector3(-0.015, 0.12, 0), ["VP-SEC-1"], 0.13)
	_obj("sec_diary")                # the open diary: two pages on the baize, a ribbon
	var di := Vector3(c.x - 0.12, top + 0.012, c.z + 0.05)
	b.box(di, Vector3(0.24, 0.02, 0.36), PAPER.darkened(0.04), 0.0, false)
	b.box(di + Vector3(0, 0.012, 0), Vector3(0.006, 0.004, 0.36), Color("#5A4A3A"), 0.0, false)
	b.box(di + Vector3(0.0, 0.006, 0.19), Vector3(0.012, 0.004, 0.1), Color("#7A2A2A"), 0.0, false)
	for r in 7:
		b.box(di + Vector3(-0.06, 0.012, -0.14 + r * 0.045), Vector3(0.09, 0.002, 0.004), PURPLE_INK, 0.0, false)
	_obj("sec_lamp")                 # the lamp: brass stem, the green glass shade lit
	var lp := Vector3(c.x + 0.18, top, c.z + 0.55)
	b.cyl(lp, 0.07, 0.03, BO.BRASS, false, 12)
	b.cyl(lp + Vector3(0, 0.03, 0), 0.012, 0.34, BO.BRASS, false, 8)
	b.obox(lp + Vector3(-0.05, 0.38, 0), Vector3(0.16, 0.08, 0.34), Basis(Vector3.FORWARD, deg_to_rad(-12.0)), _mat(SHADE_GREEN, 0.55))
	b.box(lp + Vector3(-0.05, 0.335, 0), Vector3(0.12, 0.01, 0.3), Color("#FFE8B8"), 0.0, false, 2.0)
	_obj("")
	# the blotter, the inkwell, the pencil glass, the paperweight on a stack, the tea glass in its holder (life)
	b.box(Vector3(c.x - 0.1, top + 0.004, c.z - 0.06), Vector3(0.34, 0.006, 0.5), Color("#3A4A5A"), 0.0, false)
	b.cyl(Vector3(c.x + 0.22, top, c.z - 0.12), 0.035, 0.06, Color("#1A1A22"), false, 10)
	b.cyl(Vector3(c.x + 0.24, top, c.z + 0.16), 0.03, 0.11, Color("#8A9AA0"), false, 10)
	for k in 4:
		b.capsule(Vector3(c.x + 0.24 + (k - 1.5) * 0.008, top + 0.1, c.z + 0.16), Vector3(c.x + 0.24 + (k - 1.5) * 0.014, top + 0.2, c.z + 0.17), 0.004, _mat(Color("#B88A3A")))
	b.box(Vector3(c.x + 0.05, top + 0.03, c.z + 0.3), Vector3(0.22, 0.06, 0.3), PAPER.darkened(0.12), 0.0, false)
	b.ellipsoid(Vector3(c.x + 0.05, top + 0.08, c.z + 0.3), Vector3(0.05, 0.025, 0.05), Color("#4A5A6A"))
	b.cyl(Vector3(c.x - 0.25, top, c.z + 0.6), 0.035, 0.1, BO.BRASS.darkened(0.2), false, 10)
	b.cyl(Vector3(c.x - 0.25, top + 0.01, c.z + 0.6), 0.03, 0.08, Color("#7A4A2A"), false, 10)
	# the chair (west of the desk, facing east) with the sleeve protectors on its back
	var ch := Vector3(c.x - 0.75, F, c.z - 0.05)
	b.box(ch + Vector3(0, 0.45, 0), Vector3(0.45, 0.05, 0.45), OAK_LIGHT)
	for sx in [-0.2, 0.2]:
		for sz in [-0.2, 0.2]:
			b.box(ch + Vector3(sx, 0.22, sz), Vector3(0.04, 0.45, 0.04), OAK_LIGHT.darkened(0.2), 0.0, false)
	b.box(ch + Vector3(-0.21, 0.8, 0), Vector3(0.04, 0.65, 0.42), OAK_LIGHT)
	b.box(ch + Vector3(-0.25, 0.92, -0.1), Vector3(0.05, 0.2, 0.09), Color("#2A2A30"), 0.0, false)
	b.box(ch + Vector3(-0.25, 0.92, 0.1), Vector3(0.05, 0.2, 0.09), Color("#2A2A30"), 0.0, false)
	b.anchor("HS-SEC-DESK", Vector3(c.x, top + 0.12, c.z - 0.1), ["VP-SEC-1"], _r_at(SEC_VP, c, 27.0))


## The waste-paper basket by the desk with the crumpled carbon sheet on top (SEC-01).
func _basket() -> void:
	var p := Vector3(SEC_BASKET.x, F, SEC_BASKET.y)
	_obj("sec_basket")
	b.cyl(p, 0.17, 0.36, Color("#8A6A42"), false, 14, 0.2)
	for k in 5:
		b.cyl(p + Vector3(0, 0.06 + k * 0.07, 0), 0.172 + k * 0.006, 0.012, Color("#6A4E30"), false, 14)
	_obj("sec_carbon")
	b.ellipsoid(p + Vector3(0.02, 0.37, -0.02), Vector3(0.12, 0.05, 0.1), CARBON)
	b.ellipsoid(p + Vector3(-0.05, 0.36, 0.06), Vector3(0.07, 0.03, 0.06), PAPER.darkened(0.3))
	_obj("")
	b.anchor("HS-SEC-BASKET", p + Vector3(0, 0.36, 0), ["VP-SEC-1"], _r_at(SEC_VP, p, 14.0))


## Felix's weekly schedule in a frame on the east wall: seven rows ruled, his purple ink (the words and the days —
## the document; the frame has no digits).
func _schedule() -> void:
	var p := Vector3(SEC_IN_E - 0.03, F + SEC_SCHED.y, SEC_SCHED.z)
	_obj("sec_schedule")
	b.box(p, Vector3(0.03, 0.62, 0.48), OAK_LIGHT.darkened(0.1), 0.0, false)
	b.box(p + Vector3(-0.017, 0, 0), Vector3(0.006, 0.54, 0.4), PAPER, 0.0, false)
	for r in 8:
		b.box(p + Vector3(-0.022, 0.24 - r * 0.07, 0), Vector3(0.002, 0.003, 0.36), Color("#8A8070"), 0.0, false)
	for r in 7:
		b.box(p + Vector3(-0.023, 0.205 - r * 0.07, -0.06), Vector3(0.002, 0.012, 0.18), PURPLE_INK, 0.0, false)
	_obj("")
	b.anchor("HS-SEC-SCHEDULE", p + Vector3(-0.03, 0, 0), ["VP-SEC-1"], _r_at(SEC_VP, p, 14.0))


## The steel safe on a stand by the west wall (SEC-02): rings with the days 1–31 (layer), a brass plate without a name.
func _safe() -> void:
	var p := Vector3(SEC_SAFE.x, F, SEC_SAFE.y)
	_obj("sec_stand")
	b.box(p + Vector3(0, 0.25, 0), Vector3(0.6, 0.5, 0.6), OAK)
	_obj("sec_safe")
	var body: MeshInstance3D = b.box(p + Vector3(0, 0.78, 0), Vector3(0.52, 0.56, 0.52), STEEL)
	body.set_meta("hide_for", ["state:sec_safe_open"])
	var front := p + Vector3(0.265, 0.78, 0)
	var rings: Array = []
	for k in 5:                                              # SEC-02: up to five rings (values) — one dial per ring
		var r: MeshInstance3D = b.disc(front + Vector3(0.012, 0.06, -0.16 + k * 0.08), 0.032, 0.018, 90.0, BO.BRASS.darkened(0.1))
		rings.append(r)
	b.box(front + Vector3(0.012, -0.12, 0), Vector3(0.006, 0.05, 0.16), BO.BRASS, 0.0, false)          # the plate, no name
	b.box(front + Vector3(0.016, -0.04, 0.18), Vector3(0.02, 0.1, 0.03), BO.BRASS.darkened(0.2), 0.0, false)   # the handle
	for n in rings:
		n.set_meta("hide_for", ["state:sec_safe_open"])
	_obj("")
	b.anchor("HS-SEC-SAFE", front + Vector3(0.02, 0, 0), ["VP-SEC-1"], _r_at(SEC_VP, front, 14.0))
	b.anchor("sec_safe_rings", front + Vector3(0.02, 0.06, 0), ["VP-SEC-1"], 0.22)
	if _want_patch("sec_safe_open"):
		b.patch_begin("sec_safe_open", ["VP-SEC-1"], ["cu_sec_safe"])
		b.box(p + Vector3(-0.02, 0.78, 0), Vector3(0.48, 0.56, 0.52), STEEL)
		b.box(p + Vector3(0.2, 0.78, 0), Vector3(0.1, 0.5, 0.46), Color("#0E0E10"), 0.0, false)      # the dark inside
		b.box(p + Vector3(0.18, 0.66, 0), Vector3(0.12, 0.02, 0.44), STEEL.lightened(0.1), 0.0, false)  # the shelf
		b.box(p + Vector3(0.18, 0.69, 0.02), Vector3(0.1, 0.03, 0.3), Color("#7A6A4A"), 0.0, false)   # the folder
		var hinge := p + Vector3(0.265, 0.78, 0.26)
		b.obox(hinge + Vector3(0.18, 0, 0.1), Vector3(0.04, 0.54, 0.5), Basis(Vector3.UP, deg_to_rad(-55.0)), _mat(STEEL))
		b.patch_end()


## The wall telephone of the service line in the cabinet's niche (SEC-03): oak box, bell cups, the earpiece on its
## hook, the enamel plate with the subscriber number (layer) and the meter window under it (layer).
func _phone() -> void:
	var p := Vector3(SEC_PHONE.x, F + SEC_PHONE.y, SEC_Z0 + TI * 0.5 + 0.09)
	_obj("sec_phone")
	b.box(p, Vector3(0.22, 0.34, 0.16), OAK_LIGHT)
	for sx in [-0.05, 0.05]:
		b.ellipsoid(p + Vector3(sx, 0.2, 0.05), Vector3(0.04, 0.04, 0.03), BO.BRASS)
	b.capsule(p + Vector3(0.0, 0.0, 0.1), p + Vector3(0.0, 0.08, 0.16), 0.022, _mat(Color("#1A1A1A")))     # mouthpiece
	b.capsule(p + Vector3(-0.14, 0.02, 0.06), p + Vector3(-0.14, 0.16, 0.06), 0.025, _mat(Color("#1A1A1A")))  # earpiece
	b.box(p + Vector3(0.14, 0.0, 0.0), Vector3(0.04, 0.02, 0.06), Color("#1A1A1A"), 0.0, false)          # crank
	b.box(p + Vector3(0, -0.12, 0.082), Vector3(0.14, 0.05, 0.004), ENAMEL, 0.0, false)                  # the plate
	b.box(p + Vector3(0, -0.2, 0.082), Vector3(0.09, 0.035, 0.004), Color("#101010"), 0.0, false)        # the meter window
	_obj("")
	b.anchor("HS-SEC-PHONE", p + Vector3(0, 0, 0.1), ["VP-SEC-1"], _r_at(SEC_VP, p, 14.0))
	b.anchor("sec_phone_plate", p + Vector3(0, -0.12, 0.085), ["VP-SEC-1"], 0.07)
	b.anchor("sec_phone_meter", p + Vector3(0, -0.2, 0.085), ["VP-SEC-1"], 0.05)


## П26 open (the study's closed leaf is hidden for this point; this leaf swung into the office); П27 closed with its
## brass plate and keyhole on this side (DLG-SEC-060).
func _sec_doors() -> void:
	var study: Node = b.get_node("Geometry").get_node_or_null("Room_study")
	if study:
		for n in _by_obj(study, "secretary_door", []):
			_add_list_meta(n, "hide_for", ["VP-SEC-1", "state:secdoor_open"])
		for n in _all_nodes(study, []):       # the plate and knob of _keyhole on the study face of П26
			if n is MeshInstance3D and str(n.get_meta("obj_id", "")) == "":
				var q: Vector3 = (n as Node3D).position
				if absf(q.x - 15.9) < 0.06 and absf(q.z - (-57.0 + TI * 0.5 + 0.06)) < 0.04 and q.y > F + 0.9 and q.y < F + 1.3:
					_add_list_meta(n, "hide_for", ["VP-SEC-1", "state:secdoor_open"])
	_obj("sec_studydoor")
	# П26 opens into Tarn's study, hinged on the west jamb (director, 19.12): from here the leaf stands ajar away
	# from us — the same leaf as secdoor_open on STUDY-1/2
	var leaf: Node3D = b._leaf("z", SEC_DOOR_STUDY.y, SEC_DOOR_STUDY.x, 0.9, 2.2, "ajar", 1, -1, BO.WALNUT.darkened(0.05))
	b._casing("z", SEC_DOOR_STUDY.y, SEC_DOOR_STUDY.x, 0.9, 2.2, TI * 0.5, OAK.darkened(0.2))
	_obj("sec_corrdoor")
	var dx := SEC_DOOR_CORR.x + TI * 0.5 + 0.03
	b.box(Vector3(dx, F + 1.1, SEC_DOOR_CORR.y), Vector3(0.05, 2.18, 0.93), BO.WALNUT.darkened(0.1), 0.0, false)
	b._keyhole(Vector3(dx + 0.03, F + 1.05, SEC_DOOR_CORR.y + 0.33), 90.0)
	b._casing("x", SEC_DOOR_CORR.x, SEC_DOOR_CORR.y, 0.95, 2.2, TI * 0.5, OAK.darkened(0.2))
	_obj("")
	b.anchor("HS-SEC-CORRDOOR", Vector3(dx + 0.03, F + 1.1, SEC_DOOR_CORR.y), ["VP-SEC-1"], 0.5)
	if _want_patch("secret_plate_in_door"):     # the brass plate in the keyhole of П26 (after GT-P26; spec 5.3)
		b.patch_begin("secret_plate_in_door", ["VP-SEC-1"], [])
		_plate_on_leaf(leaf, -1, -1.0, ["VP-STUDY-1", "VP-STUDY-2"])    # its office face (the study face: _old_points)
		b.patch_end()


## The key plate (item_key_plate) in the keyhole of a leaf of П26: 0.75 m from the hinge (x 15.9 when shut), 1.05 m
## up, on the face `face` (+1 the study side, −1 the office side); hidden for the views of the other side.
func _plate_on_leaf(leaf: Node3D, hinge: int, face: float, hide_for: Array) -> void:
	var nrm: Vector3 = leaf.get_meta("normal")
	var dir := -float(hinge) * Vector3.UP.cross(nrm)
	var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var c := leaf.position + dir * 0.75 + Vector3(0, 1.05, 0) + nrm * face * 0.04
	var plate: MeshInstance3D = b.obox(c, Vector3(0.05, 0.08, 0.02), bas, _brass(0.3))
	var bow: MeshInstance3D = b.obox(c + Vector3(0, 0.055, 0) + nrm * face * 0.01, Vector3(0.035, 0.03, 0.02), bas, _brass(0.3))
	for n in [plate, bow]:
		n.set_meta("hide_for", hide_for)


## Life (spec 5.1, no touch): the newspaper on the spare chair, the handkerchief folded, the coat stand by П27,
## a second chair by the safe.
func _sec_life() -> void:
	_obj("sec_life")
	var ch := Vector3(12.0, F, -64.8)
	b.box(ch + Vector3(0, 0.45, 0), Vector3(0.42, 0.05, 0.42), OAK_LIGHT.darkened(0.1))
	for sx in [-0.18, 0.18]:
		for sz in [-0.18, 0.18]:
			b.box(ch + Vector3(sx, 0.22, sz), Vector3(0.04, 0.45, 0.04), OAK, 0.0, false)
	b.box(ch + Vector3(-0.2, 0.78, 0), Vector3(0.04, 0.6, 0.4), OAK_LIGHT.darkened(0.1))
	b.box(ch + Vector3(0.02, 0.485, 0.02), Vector3(0.3, 0.02, 0.36), Color("#BDB6A4"), 0.0, false)        # newspaper
	var cs := Vector3(11.45, F, -60.6)
	b.cyl(cs, 0.18, 0.03, OAK, false, 10)
	b.cyl(cs, 0.025, 1.85, OAK, false, 8)
	b.ellipsoid(cs + Vector3(0.05, 1.45, 0), Vector3(0.16, 0.35, 0.12), Color("#2A2A32"))
	b.box(Vector3(SEC_DESK.x + 0.15, F + 0.79, SEC_DESK.y - 0.66), Vector3(0.08, 0.012, 0.08), Color("#E8E2D2"), 0.0, false)
	_obj("")


# ================================================================== A2: the music salon

func _salon() -> void:
	var room: Node3D = b._room("mus")
	b.box(Vector3((MUS_X0 + MUS_X1) * 0.5, F - 0.03, (MUS_Z0 + MUS_Z1) * 0.5), Vector3(MUS_X1 - MUS_X0, 0.06, MUS_Z1 - MUS_Z0), Color("#3E3024"))
	b.box(Vector3((MUS_X0 + MUS_X1) * 0.5, C - 0.03, (MUS_Z0 + MUS_Z1) * 0.5), Vector3(MUS_X1 - MUS_X0, 0.06, MUS_Z1 - MUS_Z0), MUS_CEIL, 0.0, false)
	# the walls (N, W, E inside the annex box; S is the house wall with the door П17) covered in cloth — no window
	b.wall("z", MUS_Z0 + WALL_T * 0.5, MUS_X0, MUS_X1, F, C, WALL_T, FABRIC_DARK)
	b.wall("x", MUS_X0 + WALL_T * 0.5, MUS_Z0, MUS_Z1, F, C, WALL_T, FABRIC_DARK)
	b.wall("x", MUS_X1 - WALL_T * 0.5, MUS_Z0, MUS_Z1, F, C, WALL_T, FABRIC_DARK)
	_drape("z", MUS_Z0 + WALL_T + 0.01, MUS_X0 + WALL_T, MUS_X1 - WALL_T, F + 0.12, C - 0.2, FABRIC, 1.0)
	_drape("x", MUS_X0 + WALL_T + 0.01, MUS_Z0 + WALL_T, MUS_Z1, F + 0.12, C - 0.2, FABRIC, 1.0)
	_drape("x", MUS_X1 - WALL_T - 0.01, MUS_Z0 + WALL_T, MUS_Z1, F + 0.12, C - 0.2, FABRIC, -1.0)
	var sz := MUS_Z1 - 0.02                                       # the house wall (facade plane z −84) from the salon
	for seg in [[MUS_X0 + WALL_T, MUS_DOOR.x - 0.9], [MUS_DOOR.x + 0.9, MUS_X1 - WALL_T]]:
		_drape("z", sz, seg[0], seg[1], F + 0.12, C - 0.2, FABRIC, -1.0)
	b.box(Vector3(MUS_DOOR.x, F + 2.9, sz - 0.02), Vector3(1.8, C - F - 2.9 - 0.1, 0.04), FABRIC, 0.0, false)
	b.box(Vector3((MUS_X0 + MUS_X1) * 0.5, C - 0.12, MUS_Z0 + WALL_T + 0.05), Vector3(MUS_X1 - MUS_X0 - 0.5, 0.12, 0.08), OAK, 0.0, false)
	b._rug(-14.3, -10.2, -89.2, -84.8, MUS_RUG)
	_phonograph()
	_pianola()
	_boxes_case()
	_salon_door()
	_salon_life()
	# light: two fringed floor lamps, the sconce by the pianola (candles), a low warm fill; the horn's brass shines
	_glow(Vector3(-14.2, F + 1.55, -89.1), 1.3, 5.0, true)
	_glow(Vector3(-10.3, F + 1.55, -84.9), 1.1, 5.0, false)
	_glow(Vector3(-9.85 + -0.15, F + 2.0, -88.4), 0.7, 3.5, false)
	b._omni(Vector3(-12.25, C - 0.5, -87.0), Color("#E8C09A"), 0.4, 7.0, false)
	b._spot(Vector3(-12.25, C - 0.2, -87.6), Vector3(MUS_PHONO.x, F + 1.4, MUS_PHONO.y), LAMP_WARM, 1.2, 30.0, false, 4.5)
	b._geo = b._geo_root


## The phonograph on its cylinder cabinet (MUS-01, MUS-02): behind the glass window the drum with the cylinder boxes,
## in front the selector of four rings (12 positions each) and the lever «Подать»; on top the machine with the mandrel
## and the cylinder (its label — values layer), the brass horn up to 1.9, the crank socket and the speed regulator on
## the side; the box of this cylinder with its speed mark beside it.
func _phonograph() -> void:
	var c := Vector3(MUS_PHONO.x, F, MUS_Z0 + WALL_T + 0.27)
	_obj("mus_cabinet")
	b.box(c + Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 0.5), OAK)
	b.box(c + Vector3(0, 1.005, 0), Vector3(0.94, 0.03, 0.54), OAK.darkened(0.2), 0.0, false)
	var fz := c.z + 0.25
	b.obox(Vector3(c.x, F + 0.7, fz + 0.01), Vector3(0.5, 0.36, 0.01), Basis(), _glass())
	b.box(Vector3(c.x, F + 0.7, fz - 0.05), Vector3(0.48, 0.34, 0.02), Color("#1A140E"), 0.0, false)
	_obj("mus_drum")
	var drum: MeshInstance3D = b.cyl(Vector3(c.x - 0.22, F + 0.7, fz - 0.12), 0.14, 0.44, OAK_LIGHT, false, 14)
	drum.rotation_degrees = Vector3(0, 0, -90)
	for k in 3:                                                 # the ends of two-three cylinder boxes in the drum
		b.disc(Vector3(c.x - 0.12 + k * 0.12, F + 0.74, fz - 0.03), 0.045, 0.01, 180.0, Color("#B8A888"))
	_obj("mus_selector")
	for k in 4:
		var rp := Vector3(c.x - 0.27 + k * 0.18, F + 0.32, fz + 0.012)
		b.disc(rp, 0.06, 0.02, 180.0, BO.BRASS)
		b.disc(rp + Vector3(0, 0, 0.012), 0.045, 0.01, 180.0, Color("#2A2218"))
		b.box(rp + Vector3(0, 0.035, 0.02), Vector3(0.008, 0.03, 0.006), BO.BRASS.lightened(0.2), 0.0, false)
	_obj("mus_lever")
	b.capsule(Vector3(c.x + 0.4, F + 0.45, fz + 0.03), Vector3(c.x + 0.4, F + 0.62, fz + 0.08), 0.015, _brass())
	b.ellipsoid(Vector3(c.x + 0.4, F + 0.63, fz + 0.085), Vector3(0.025, 0.025, 0.025), Color("#1A1A1A"))
	_obj("mus_phono")
	var top := F + 1.02
	b.box(Vector3(c.x, top + 0.06, c.z), Vector3(0.42, 0.12, 0.3), OAK_LIGHT)
	var cyl: MeshInstance3D = b.cyl(Vector3(c.x - 0.1, top + 0.2, c.z + 0.02), 0.045, 0.2, Color("#5A4A3A"), false, 14)
	cyl.rotation_degrees = Vector3(0, 0, -90)
	cyl.set_meta("hide_for", ["state:cyl_1893_on"])
	b.disc(Vector3(c.x + 0.105, top + 0.2, c.z + 0.02), 0.046, 0.004, 90.0, PAPER)              # the label on the end
	b.anchor("mus_cyl_label", Vector3(c.x + 0.11, top + 0.2, c.z + 0.02), ["VP-MUS-1"], 0.05)
	_obj("mus_horn")                 # the brass horn: from the reproducer up and forward to 1.9
	var hb := Vector3(c.x + 0.02, top + 0.26, c.z + 0.04)
	var horn: MeshInstance3D = b.cyl(hb, 0.02, 0.62, BO.BRASS, false, 18, 0.26)
	horn.material_override = _brass(0.18)
	horn.rotation_degrees = Vector3(34, 0, 0)
	_obj("mus_speed")                # the speed regulator with marks on the right side, the crank socket below it
	b.disc(Vector3(c.x + 0.215, top + 0.08, c.z), 0.05, 0.01, 90.0, PAPER.darkened(0.15))
	b.box(Vector3(c.x + 0.225, top + 0.08, c.z), Vector3(0.006, 0.006, 0.05), Color("#1A1A1A"), 0.0, false)
	b.disc(Vector3(c.x + 0.215, top + 0.02, c.z - 0.09), 0.018, 0.012, 90.0, Color("#101010"))
	b.anchor("mus_speed_scale", Vector3(c.x + 0.225, top + 0.08, c.z), ["VP-MUS-1"], 0.05)
	_obj("mus_cylbox")               # the box of this cylinder, its speed mark on the lid
	var bx := Vector3(c.x - 0.34, top, c.z + 0.05)
	b.cyl(bx, 0.06, 0.13, Color("#B8A888"), false, 14)
	b.cyl(bx + Vector3(0, 0.13, 0), 0.058, 0.004, PAPER, false, 14)
	b.anchor("mus_box_mark", bx + Vector3(0, 0.135, 0), ["VP-MUS-1"], 0.06)
	_obj("")
	b.anchor("HS-MUS-PHONO", Vector3(c.x, F + 1.05, c.z + 0.2), ["VP-MUS-1"], _r_at(MUS_VP, c, 17.0))
	if _want_patch("phono_crank"):
		b.patch_begin("phono_crank", ["VP-MUS-1"], ["cu_mus_phono"])
		var s := Vector3(c.x + 0.23, top + 0.02, c.z - 0.09)
		b.capsule(s, s + Vector3(0.1, 0, 0), 0.008, _mat(Color("#2A2A2A")))
		b.capsule(s + Vector3(0.1, 0, 0), s + Vector3(0.1, -0.12, 0), 0.008, _mat(Color("#2A2A2A")))
		b.capsule(s + Vector3(0.1, -0.12, 0), s + Vector3(0.16, -0.12, 0), 0.016, _mat(Color("#5A3A22")))
		b.patch_end()
	if _want_patch("cyl_1893_on"):
		b.patch_begin("cyl_1893_on", ["VP-MUS-1"], ["cu_mus_phono"])
		var c2: MeshInstance3D = b.cyl(Vector3(c.x - 0.1, top + 0.2, c.z + 0.02), 0.045, 0.2, Color("#3A4A5A"), false, 14)
		c2.rotation_degrees = Vector3(0, 0, -90)
		b.disc(Vector3(c.x - 0.1, F + 0.74, fz - 0.03), 0.045, 0.01, 180.0, Color("#1A140E"))   # the drum turned: a gap
		b.patch_end()


## The pianola by the east wall, facing west (MUS-03): the paper roll in the window over the keys (coloured holes —
## values layer; a part cut out), the keys with coloured hammers, the little drawer under the keys without a keyhole.
func _pianola() -> void:
	var c := Vector3(MUS_X1 - WALL_T - 0.35, F, MUS_PIANOLA.y)
	_obj("mus_pianola")
	b.box(c + Vector3(0, 0.65, 0), Vector3(0.6, 1.3, 1.5), Color("#2A1A12"))
	b.box(c + Vector3(-0.32, 0.74, 0), Vector3(0.12, 0.04, 1.3), PAPER.darkened(0.05), 0.0, false)       # keys
	for k in 26:
		b.box(c + Vector3(-0.33, 0.765, -0.62 + k * 0.05), Vector3(0.07, 0.012, 0.022), Color("#151515"), 0.0, false)
	var cols := [Color("#B83A3A"), Color("#3A6AB8"), Color("#D8B03A"), Color("#3A9A5A"), Color("#8A4AA8")]
	for k in 5:                                                         # coloured hammers over the keys (5 colours)
		b.box(c + Vector3(-0.31, 0.9, -0.5 + k * 0.25), Vector3(0.03, 0.06, 0.05), cols[k], 0.0, false)
	_obj("mus_roll")
	var rw := c + Vector3(-0.305, 1.06, 0)
	b.box(rw, Vector3(0.01, 0.24, 0.6), Color("#1A120C"), 0.0, false)
	b.box(rw + Vector3(-0.006, 0, 0), Vector3(0.004, 0.2, 0.54), PAPER.darkened(0.08), 0.0, false)
	b.anchor("mus_roll_window", rw + Vector3(-0.01, 0, 0), ["VP-MUS-1"], 0.3)
	_obj("mus_drawer")
	var dr: MeshInstance3D = b.box(c + Vector3(-0.3, 0.6, 0), Vector3(0.04, 0.12, 0.5), Color("#3A2418"), 0.0, false)
	dr.set_meta("hide_for", ["state:pianola_drawer_open"])
	_obj("")
	b.box(c + Vector3(-0.55, 0.25, 0), Vector3(0.35, 0.5, 0.7), FABRIC_DARK)                           # the bench
	b.anchor("HS-MUS-PIANOLA", c + Vector3(-0.32, 0.85, 0), ["VP-MUS-1"], _r_at(MUS_VP, c, 34.0))
	if _want_patch("pianola_drawer_open"):
		b.patch_begin("pianola_drawer_open", ["VP-MUS-1"], ["cu_mus_pianola"])
		b.box(c + Vector3(-0.5, 0.6, 0), Vector3(0.4, 0.12, 0.5), Color("#3A2418"))
		b.box(c + Vector3(-0.5, 0.665, 0), Vector3(0.34, 0.01, 0.44), Color("#4A1F24"), 0.0, false)   # empty velvet
		b.patch_end()


## The glass case with the music boxes on the west wall (MUS-03): two shelves 0.9 and 1.25, six boxes with figures on
## the lids — the owl sitting with folded wings, a bird flying with open wings, a carousel of horses, a ship on waves,
## a mill (sails not like a sail), a dancer — and Tarn's brass plate on the lower shelf (spec 13.2 п. 6).
func _boxes_case() -> void:
	var c := Vector3(MUS_X0 + WALL_T + 0.22, F, MUS_BOXES.y)
	_obj("mus_case")
	b.box(c + Vector3(0, 0.45, 0), Vector3(0.42, 0.9, 1.4), OAK)
	b.obox(c + Vector3(0.21, 1.25, 0), Vector3(0.01, 0.7, 1.36), Basis(), _glass())
	b.box(c + Vector3(-0.19, 1.25, 0), Vector3(0.02, 0.7, 1.36), Color("#2A1A14"), 0.0, false)          # the back
	b.box(c + Vector3(0, 1.62, 0), Vector3(0.44, 0.04, 1.42), OAK.darkened(0.2), 0.0, false)
	b.box(c + Vector3(0, 1.22, 0), Vector3(0.38, 0.02, 1.34), OAK_LIGHT, 0.0, false)
	var figs := ["owl", "bird", "carousel", "ship", "mill", "dancer"]
	for k in 6:
		var y := F + 0.91 if k < 3 else F + 1.24
		var z := c.z - 0.42 + (k % 3) * 0.42
		var bp := Vector3(c.x + 0.02, y, z)
		_obj("mus_box_%s" % figs[k])
		b.box(bp + Vector3(0, 0.05, 0), Vector3(0.16, 0.1, 0.22), [Color("#6A3A22"), Color("#3A4A6A"), Color("#5A5A3A")][k % 3])
		_figure(figs[k], bp + Vector3(0, 0.1, 0))
	_obj("mus_plate")
	b.box(Vector3(c.x + 0.2, F + 0.98, c.z + 0.55), Vector3(0.01, 0.05, 0.16), BO.BRASS, 0.0, false)
	_obj("")
	b.anchor("HS-MUS-BOXES", c + Vector3(0.2, 1.2, 0), ["VP-MUS-1"], _r_at(MUS_VP, c, 22.0))


## The lid figures, silhouettes distinct at 1600×720 (spec 13.2 п. 6).
func _figure(kind: String, p: Vector3) -> void:
	var gold := BO.BRASS.lightened(0.05)
	match kind:
		"owl":                       # sitting, wings folded: one egg body, the head, ear tufts
			b.ellipsoid(p + Vector3(0, 0.05, 0), Vector3(0.03, 0.05, 0.03), gold)
			b.ellipsoid(p + Vector3(0, 0.11, 0), Vector3(0.025, 0.022, 0.025), gold)
			b.box(p + Vector3(0, 0.135, -0.012), Vector3(0.006, 0.014, 0.006), gold, 0.0, false)
			b.box(p + Vector3(0, 0.135, 0.012), Vector3(0.006, 0.014, 0.006), gold, 0.0, false)
		"bird":                      # flying, wings spread wide on a stem
			b.cyl(p, 0.004, 0.07, gold, false, 6)
			b.ellipsoid(p + Vector3(0, 0.08, 0), Vector3(0.02, 0.014, 0.035), gold)
			b.obox(p + Vector3(0, 0.09, 0), Vector3(0.012, 0.006, 0.17), Basis(Vector3.RIGHT, deg_to_rad(12.0)), _mat(gold))
		"carousel":                  # a canopy on a pole and three little horses round it
			b.cyl(p, 0.004, 0.1, gold, false, 6)
			b.cyl(p + Vector3(0, 0.1, 0), 0.06, 0.02, gold, false, 12, 0.0)
			for k in 3:
				var a := TAU * k / 3.0
				b.box(p + Vector3(cos(a) * 0.045, 0.04, sin(a) * 0.045), Vector3(0.012, 0.025, 0.03), gold, 0.0, false)
		"ship":                      # a hull and a mast with a square sail over waves
			b.box(p + Vector3(0, 0.005, 0), Vector3(0.08, 0.01, 0.16), Color("#3A5A7A"), 0.0, false)
			b.box(p + Vector3(0, 0.025, 0), Vector3(0.03, 0.03, 0.11), gold, 0.0, false)
			b.box(p + Vector3(0, 0.08, 0), Vector3(0.004, 0.08, 0.004), gold, 0.0, false)
			b.box(p + Vector3(0, 0.08, 0), Vector3(0.004, 0.05, 0.06), PAPER, 0.0, false)
		"mill":                      # a tower and four thin lattice arms in an X (no sail)
			b.cyl(p, 0.025, 0.09, gold, false, 8, 0.018)
			for k in 4:
				b.obox(p + Vector3(0.026, 0.09, 0), Vector3(0.004, 0.08, 0.008), Basis(Vector3.RIGHT, deg_to_rad(45.0 + k * 90.0)), _mat(gold))
		"dancer":                    # a thin figure on one leg, arms up
			b.capsule(p, p + Vector3(0, 0.08, 0), 0.006, _mat(gold))
			b.ellipsoid(p + Vector3(0, 0.095, 0), Vector3(0.01, 0.01, 0.01), gold)
			b.cyl(p + Vector3(0, 0.035, 0), 0.03, 0.012, gold, false, 10, 0.005)


## П17 from the salon: open (zone 8). The two closed leaves on the drawing-room side (obj salon_door) hidden here and in
## salon_door_open; the open leaves swung against the salon wall.
func _salon_door() -> void:
	var liv: Node = b.get_node("Geometry").get_node_or_null("Room_liv")
	if liv:
		for n in _by_obj(liv, "salon_door", []):
			_add_list_meta(n, "hide_for", ["VP-MUS-1", "state:salon_door_open"])
	_obj("mus_door")
	var zf := MUS_Z1 - 0.01
	for side in [-1.0, 1.0]:
		var hinge := Vector3(MUS_DOOR.x + side * 0.75, F, zf - 0.03)
		var dir := Vector3(-side, 0, 0).rotated(Vector3.UP, deg_to_rad(-100.0 * side))
		var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
		b.obox(hinge + dir * 0.37 + Vector3(0, 1.19, 0), Vector3(0.74, 2.36, 0.05), bas, _mat(BO.WALNUT))
	b._casing("z", zf, MUS_DOOR.x, 1.5, 2.4, 0.01, BO.WALNUT.darkened(0.2))
	_obj("")


## Life (spec 5.2, no touch): the sofa with the shawl, the music stand with plain notes, dried flowers in a vase,
## a stack of cylinder boxes, a metronome on the pianola, the two fringed floor lamps, the sconce with candles.
func _salon_life() -> void:
	_obj("mus_life")
	var so := Vector3(-10.6, F, -85.0)                           # the sofa along the south wall, east of the door
	b.box(so + Vector3(0, 0.22, 0), Vector3(1.3, 0.44, 0.6), FABRIC_DARK.lightened(0.1))
	b.box(so + Vector3(0, 0.6, 0.24), Vector3(1.3, 0.5, 0.14), FABRIC_DARK.lightened(0.1))
	b.box(so + Vector3(0.3, 0.46, -0.05), Vector3(0.5, 0.03, 0.42), Color("#C8A86A"), 0.0, false)        # the shawl
	var ms := Vector3(-11.3, F, -88.6)                           # the music stand with plain notes
	b.cyl(ms, 0.14, 0.02, BO.IRON, false, 8)
	b.cyl(ms, 0.012, 1.1, BO.IRON, false, 6)
	b.obox(ms + Vector3(0, 1.15, 0), Vector3(0.36, 0.26, 0.01), Basis(Vector3.RIGHT, deg_to_rad(-20.0)), _mat(PAPER.darkened(0.05)))
	var vs := Vector3(-14.55, F + 0.9, -86.3)                    # a vase on the case end with dried flowers
	b.cyl(vs, 0.05, 0.18, Color("#4A5A6A"), false, 10)
	for k in 5:
		b.capsule(vs + Vector3(0, 0.15, 0), vs + Vector3(cos(k) * 0.08, 0.38 + k * 0.02, sin(k) * 0.08), 0.004, _mat(Color("#8A6A3A")))
	for k in 3:                                                  # the boxes of cylinders in a stack by the cabinet
		b.cyl(Vector3(-13.0, F + k * 0.13, -89.55), 0.06, 0.125, Color("#B8A888"), false, 12)
	var mt := Vector3(-9.95 - WALL_T, F + 1.3, -86.8)            # the metronome on the pianola
	b.cyl(mt, 0.05, 0.16, Color("#2A1A12"), false, 4, 0.02)
	for lp in [Vector3(-14.2, F, -89.1), Vector3(-10.3, F, -84.9)]:   # the two fringed floor lamps
		b.cyl(lp, 0.16, 0.03, OAK, false, 10)
		b.cyl(lp, 0.02, 1.45, OAK, false, 8)
		var shade: MeshInstance3D = b.cyl(lp + Vector3(0, 1.4, 0), 0.24, 0.24, Color("#E8B878"), false, 14, 0.14)
		shade.material_override = _mat(Color("#E8B878"), 0.8)
		for k in 16:
			var a := TAU * k / 16.0
			b.box(lp + Vector3(cos(a) * 0.235, 1.36, sin(a) * 0.235), Vector3(0.012, 0.08, 0.012), Color("#8A5A2A"), 0.0, false)
	var sc := Vector3(MUS_X1 - WALL_T - 0.05, F + 2.0, -88.4)    # the sconce with two candles by the pianola
	b.box(sc, Vector3(0.04, 0.2, 0.1), BO.BRASS, 0.0, false)
	for dz in [-0.08, 0.08]:
		b.cyl(sc + Vector3(-0.08, 0.04, dz), 0.012, 0.12, PAPER, false, 8)
		b.ellipsoid(sc + Vector3(-0.08, 0.18, dz), Vector3(0.008, 0.016, 0.008), Color("#FFD890"))
	_obj("")


# ================================================================== A3: viewpoints, transitions, the map

func _viewpoints() -> void:
	b.hvp("VP-SEC-1", SEC_VP.x, SEC_VP.y, 41.0, ["sec", "study"], 1.25)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("panorama", "pan_sec_1_eve")
	m.set_meta("light", "evening")
	b.hvp("VP-MUS-1", MUS_VP.x, MUS_VP.y, 0.0, ["mus", "liv"], 1.25)
	m = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("panorama", "pan_mus_1_eve")
	m.set_meta("light", "evening")
	_mark("VP-SEC-1", SEC_VP, "VP-STUDY-1", SEC_DOOR_STUDY, F)
	_mark("VP-STUDY-1", Vector2(12.8, -51.0), "VP-SEC-1", SEC_DOOR_STUDY, F)
	_mark("VP-MUS-1", MUS_VP, "VP-LIV-1", MUS_DOOR, F)
	_mark("VP-LIV-1", Vector2(-8.4, -81.2), "VP-MUS-1", MUS_DOOR, F)


## The map (spec 4.3): the office is z −69…−57 (the strip z −75…−69 behind the partition is no room); the salon a room.
## The «zone»/«closed» state per zone is the slice's map data (map_overlays), not the plan.
func _plan8() -> void:
	var plan: Dictionary = b.get_meta("floorplan", {})
	for r in plan.get("rooms", []):
		if str(r.get("id", "")) == "sec":
			r["poly"] = [[SEC_X0, SEC_Z0], [SEC_X1, SEC_Z0], [SEC_X1, SEC_Z1], [SEC_X0, SEC_Z1]]
	b.set_meta("floorplan", plan)


# ================================================================== A4: the old points (5.3)

func _old_points() -> void:
	var study: Node = b.get_node("Geometry").get_node_or_null("Room_study")
	if study and _want_patch("secdoor_open"):
		var prev: Node3D = b._geo
		b._geo = study
		b.patch_begin("secdoor_open", ["VP-STUDY-1", "VP-STUDY-2"], [], ["sec"])
		# hinged on the west jamb (x 15.15) like the closed door of zone 2 — its keyhole (x 15.9) at the free edge
		var ajar: Node3D = b._leaf("z", SEC_DOOR_STUDY.y, SEC_DOOR_STUDY.x, 0.9, 2.2, "ajar", 1, -1, BO.WALNUT.darkened(0.05))
		b.patch_end()
		# the key plate stays in the keyhole of П26 after GT-P26 (spec 5.3, 5.4): on the study face of the ajar leaf
		if _want_patch("secret_plate_in_door"):
			b.patch_begin("secret_plate_in_door", ["VP-STUDY-1", "VP-STUDY-2"], [])
			_plate_on_leaf(ajar, -1, 1.0, ["VP-SEC-1"])
			b.patch_end()
		b._geo = prev
	if study and _want_patch("terrace_shutters"):
		var prev2: Node3D = b._geo
		b._geo = study
		b.patch_begin("terrace_shutters", ["VP-STUDY-1", "VP-STUDY-2"], [])
		for sz in [-0.4, 0.4]:                                 # two wooden shutters closed outside the glass door
			b.box(Vector3(9.0 - TX - 0.06, F + 0.98, -47.3 + sz), Vector3(0.04, 1.95, 0.78), Color("#4A3A2A"), 0.0, false)
			for k in 6:
				b.box(Vector3(9.0 - TX - 0.035, F + 0.2 + k * 0.32, -47.3 + sz), Vector3(0.02, 0.03, 0.74), Color("#3A2A1E"), 0.0, false)
		b.patch_end()
		b._geo = prev2
	if study and _want_patch("midnight_ring_up"):
		var prev3: Node3D = b._geo
		b._geo = study
		var ow := Vector3(15.2, F, -51.5) + Vector3(0.06, 0.79, -0.05)
		b.patch_begin("midnight_ring_up", ["VP-STUDY-1", "VP-STUDY-2"], ["cu_midnight_reading"])
		var ring: MeshInstance3D = b.cyl(ow + Vector3(0.08, 0.3, 0), 0.16, 0.012, BO.BRASS, false, 24)
		ring.rotation_degrees = Vector3(0, 0, 90)
		ring.material_override = _brass(0.15)
		b.disc(ow + Vector3(0.075, 0.3, 0), 0.13, 0.004, 270.0, Color("#E8DCC0"))
		b.box(ow + Vector3(-0.02, 0.03, 0.06), Vector3(0.1, 0.02, 0.02), Color("#0E0E0E"), 0.0, false)        # the open bay
		b.box(ow + Vector3(-0.06, 0.04, 0.08), Vector3(0.08, 0.005, 0.05), PAPER.darkened(0.1), 0.0, false)   # the card
		b.patch_end()
		b._geo = prev3
	var gal: Node = b.get_node("Geometry").get_node_or_null("Room_gal")
	if gal and _want_patch("nursdoor_unlocked"):
		for n in _by_obj(gal, "door_nurs", []):
			_add_list_meta(n, "hide_for", ["state:nursdoor_unlocked"])
		var prev4: Node3D = b._geo
		b._geo = gal
		b.patch_begin("nursdoor_unlocked", ["VP-GAL-1"], ["cu_gal_nursdoor"])
		var hinge := Vector3(4.5 - TI * 0.5, F2, -74.4 - 0.5)
		var ang := deg_to_rad(-18.0)
		var dir := (Vector3(0, 0, 1) * cos(ang) + Vector3(1, 0, 0) * sin(ang)).normalized()
		var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
		b.box(Vector3(4.5 + 0.05, F2 + 1.1, -74.4), Vector3(0.06, 2.2, 0.98), Color("#050505"), 0.0, false)  # dark inside
		b.obox(hinge + dir * 0.49 + Vector3(0, 1.1, 0) + Vector3(-0.08, 0, 0), Vector3(0.98, 2.2, 0.05), bas, _mat(BO.WALNUT))
		b.box(Vector3(4.5 - TI * 0.5 - 0.06, F2 + 1.05, -74.4 + 0.36), Vector3(0.04, 0.03, 0.03), BO.BRASS, 0.0, false)   # the key
		b.box(Vector3(4.5 - TI * 0.5 - 0.09, F2 + 1.05, -74.4 + 0.36), Vector3(0.02, 0.05, 0.04), BO.BRASS.darkened(0.1), 0.0, false)
		b.patch_end()
		b._geo = prev4
	if _want_patch("salon_door_open"):
		var liv: Node = b.get_node("Geometry").get_node_or_null("Room_liv")
		if liv:
			var prev5: Node3D = b._geo
			b._geo = liv
			b.patch_begin("salon_door_open", ["VP-LIV-1"], [], ["mus"])
			var zf := MUS_Z1 + TX + 0.03
			for side in [-1.0, 1.0]:                            # the leaves ajar into the drawing room
				var hinge := Vector3(MUS_DOOR.x + side * 0.75, F, zf)
				var dir := Vector3(-side, 0, 0).rotated(Vector3.UP, deg_to_rad(30.0 * side))
				var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
				b.obox(hinge + dir * 0.37 + Vector3(0, 1.19, 0), Vector3(0.74, 2.36, 0.05), bas, _mat(BO.WALNUT))
			b.patch_end()
			b._geo = prev5


# ================================================================== A5: the close-ups (14.4)

func _closeups() -> void:
	var dk := Vector3(SEC_DESK.x, F + 0.78, SEC_DESK.y)
	b.hcu("cu_sec_desk", dk + Vector3(-1.0, 0.75, 0.15), dk + Vector3(0.05, 0.05, -0.1), 48.0, ["sec"], "VP-SEC-1")
	b.hcu("cu_sec_carbon", dk + Vector3(-0.45, 0.55, 0.2), dk + Vector3(0.0, 0.0, 0.2), 34.0, ["sec"], "VP-SEC-1")   # base without the sheet: the layer carbon_on_desk / the screen draws it
	var sp := Vector3(SEC_IN_E - 0.05, F + SEC_SCHED.y, SEC_SCHED.z)
	b.hcu("cu_sec_schedule", sp + Vector3(-1.0, 0.05, 0.05), sp, 36.0, ["sec"], "VP-SEC-1")
	var ph := Vector3(SEC_PHONE.x, F + SEC_PHONE.y, SEC_Z0 + TI * 0.5 + 0.1)
	b.hcu("cu_sec_phone", ph + Vector3(0.1, 0.05, 0.85), ph + Vector3(0, -0.05, 0), 36.0, ["sec"], "VP-SEC-1")
	var sf := Vector3(SEC_SAFE.x + 0.27, F + 0.78, SEC_SAFE.y)
	b.hcu("cu_sec_safe", sf + Vector3(0.95, 0.3, 0.1), sf, 40.0, ["sec"], "VP-SEC-1")
	var pc := Vector3(MUS_PHONO.x, F + 1.0, MUS_Z0 + WALL_T + 0.27)
	b.hcu("cu_mus_phono", pc + Vector3(0.3, 0.05, 1.7), pc + Vector3(0, -0.2, 0.2), 50.0, ["mus"], "VP-MUS-1")
	var pn := Vector3(MUS_X1 - WALL_T - 0.65, F + 0.95, MUS_PIANOLA.y)
	b.hcu("cu_mus_pianola", pn + Vector3(-1.2, 0.25, 0.1), pn, 46.0, ["mus"], "VP-MUS-1")
	var bx := Vector3(MUS_X0 + WALL_T + 0.24, F + 1.15, MUS_BOXES.y)
	b.hcu("cu_mus_boxes", bx + Vector3(1.2, 0.15, 0.05), bx, 44.0, ["mus"], "VP-MUS-1")
	var bb := Vector3(MUS_X0 + WALL_T + 0.24, F + 0.96, MUS_BOXES.y - 0.42)
	b.hcu("cu_mus_box_bottom", bb + Vector3(0.45, 0.35, 0.0), bb + Vector3(0, 0.05, 0), 30.0, ["mus"], "VP-MUS-1")
	var ow := Vector3(15.2, F, -51.5) + Vector3(0.06, 0.79, -0.05)
	b.hcu("cu_midnight_reading", ow + Vector3(-0.7, 0.4, 0.35), ow + Vector3(0.05, 0.28, 0), 40.0, ["study"], "VP-STUDY-1")   # base: the ring down; midnight_ring_up is the layer
	if _want_patch("carbon_on_desk"):
		b._geo = b._room("sec")
		b.patch_begin("carbon_on_desk", ["VP-SEC-1"], ["cu_sec_desk"])
		b.obox(dk + Vector3(0.05, 0.016, 0.3), Vector3(0.21, 0.004, 0.3), Basis(Vector3.UP, deg_to_rad(8.0)), _mat(CARBON))
		b.patch_end()
		b._geo = b._geo_root
