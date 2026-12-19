@tool
extends RefCounted
## Zone 9 blockout (docs/levels/slice-09-spec.md v0.2, 4.1–4.4, 5.1–5.5, 7.1–7.2, 14.3 A1–A5, 14.4; decisions 74, 75):
## day 2, late evening.
##   A1 the nursery (VP-NURS-1) in the closed volume `nurs` x 4.5…15, z −78…−72 (zone 6 kept it as a solid box): the
##      faded blue paper and the ochre dado, the two facade windows (x 5.45 / 8.18) with wooden shutters closed inside
##      (the wall is not cut — outside the zone 1 glass stays dark), the door from the gallery open into the gallery,
##      the adjoining door П29 (12.0; −72.0) cut through the facade wall into the wing (no handle on this side, the toy
##      tunnel's arch at its foot), the hook in the middle of the ceiling with the storm lantern: the only light
##      (pan_nurs_1_lantern — a warm circle, the walls darker);
##   A2 the boudoir (VP-BOUD-1) at the north end of the wing's upper floor x 9…17, z −72…−65 (decision 75): the wing's
##      solid upper volume (blockout_zone6.gd) cut there; the window of the zone 1 column (x 9, z −67.83, centre 5.8)
##      with the curtain drawn inside (the wall is not cut); Veronica's door (15.0; −65.0) closed; the east wall blank;
##      the lamps lit (pan_boud_1_eve);
##   A3 the floor-2 sheet: the boudoir and a hatched piece of the wing south of it, П29, overlays (the nursery after
##      GT-NURS, the boudoir after GT-P29) — tools/pano_bake.py, map_view.gd;
##   A4 the things of 5.1–5.2 with their touch anchors (HS-NURS-*, HS-BOUD-*); values and signs are layers on value
##      anchors (nurs_drawing_car_N, nurs_cube_N, nurs_tower_N, nurs_rose_<sign>, boud_drawer_N, boud_flower_N,
##      boud_decoy_flower, boud_pen_N, boud_counterweight, boud_lock_day / _month, boud_card, boud_pose_N,
##      doll_label_<room>, doll_cellar_scheme) — not geometry;
##   A5 the layers of 5.3 (patch_begin; built when world/patches.yaml has them or OWLIGHT_Z9_ALL is set): chest_open,
##      dollhouse_open, train_in_tunnel, p29_open (NURS-1), secretaire_open, ballerina_open (BOUD-1), nursdoor_open,
##      ida_light_strip (GAL-1), clock_23 (HALL-1); by level: dollhouse_rose (easy, normal), dollhouse_labels (easy),
##      dollhouse_decoys (normal, hard);
##   the close-ups of 14.4 (cu_nurs_*, cu_boud_*, cu_gal_idadoor_lantern), the frames night2_gallery / night2_ida_desk,
##   the bag icons item_lantern and item_feather5, the figures ida_door_lantern (GAL-1), veronica_liv (LIV-1), ver_boud (BOUD-1).
##
## Not a scene script: blockout_house.gd build() calls build_house() (one line), after zone 8.

const BO := preload("res://art_src/blockout.gd")

const F := 0.85
const CH := 3.2
const C := F + CH
const F2 := F + CH
const CH2 := 3.5
const C2 := F2 + CH2
const TX := 0.35
const TI := 0.18
const WING_TOP := 7.5
const BOUD_CEIL := 7.3

# --- the nursery (spec 4.1, 5.1)
const NURS_VP := Vector2(9.75, -75.0)
const N_X0 := 4.5 + TI * 0.5           # inner faces
const N_X1 := 15.0 - TX
const N_Z0 := -78.0 + TI * 0.5
const N_Z1 := -72.0 - TX
const P29 := Vector2(12.0, -72.0)
const P29_W := 0.9
const P29_H := 2.1
const GAL_DOOR := Vector2(4.5, -74.4)
const HOOK := Vector3(9.75, C2, -75.0)
const LANTERN_Y := F2 + 2.15            # the lantern's glass, 0.6 m over the eye
const DRAWING := Vector3(10.8, 1.3, -77.9)
const CHEST := Vector2(13.6, -77.0)     # the chest's front
const DOLL := Vector2(14.4, -74.2)
const TRAIN := Vector2(9.4, -72.6)
const TOWER := Vector3(6.6, 0.9, -77.6)
const ROSE := Vector3(8.2, 1.6, -77.9)
const NURS_WINDOWS := [5.4545, 8.1818]  # the zone 1 row: −15 + (i + 0.5) · 30 / 11, i = 7, 8
# the doll's house (6.2): 1:25, the real house turned so that its facade (south) faces the east wall and its back
# (north) the room — real +z → +x, real +x → −z; the real point (1; −67) at DOLL_C
const DS := 1.0 / 25.0
const DOLL_C := Vector2(13.66, -74.2)
const DOLL_TABLE := 0.7
const DOLL_PLINTH := 0.1
# --- the boudoir (spec 4.1, 5.2)
const BOUD_VP := Vector2(13.0, -68.5)
const B_X0 := 9.0 + TX
const B_X1 := 17.0 - TX
const B_Z0 := -72.0
const B_Z1 := -65.0 - TI * 0.5
const B_WIN_Z := -67.8333
const VER_DOOR := Vector2(15.0, -65.0)
const SEC := Vector2(16.4, -69.5)       # the secretaire's middle (its front at x 16.15)
const VANITY := Vector2(16.4, -66.0)

const WALLPAPER := Color("#5E6C78")     # faded blue
const DADO := Color("#6E5634")          # ochre
const N_FLOOR := Color("#4E3E2E")
const N_CEIL := Color("#6A6A66")
const SHEET := Color("#D8D2C4")         # the dust covers
const CREAM := Color("#D8CCB2")
const B_FLOOR := Color("#4A3426")
const VELVET := Color("#3A3C40")        # graphite
const CURTAIN := Color("#5A3A3A")
const PAPER := Color("#EDE5CF")
const LANTERN_WARM := Color("#FFB868")
const LAMP_WARM := Color("#FFD29A")
const MOON := Color("#7C8CB8")
const OAK := Color("#4A3424")
const SATIN := Color("#7A5A3A")         # the secretaire's satinwood
const TOY_RED := Color("#8A3A30")
const DOLL_FLOOR := Color("#7A5A3A")
const DOLL_WALL := Color("#C8BBA2")
const DOLL_ROOF := Color("#4A4E56")

const SIGNS := [["owl", "#F4F1E8", 0.0], ["key", "#D9B740", 45.0], ["gear", "#8C8C8C", 90.0], ["moon", "#3F5FA8", 135.0],
	["feather", "#4E8A4A", 180.0], ["pendulum", "#A83A32", 225.0], ["star", "#7A4C9E", 270.0], ["wave", "#6FB2D6", 315.0]]

var b      # the builder: blockout_house.gd
var _patch_ids := ""
var _all := false


func _init(builder) -> void:
	b = builder
	_all = OS.get_environment("OWLIGHT_Z9_ALL") != ""
	var p := ProjectSettings.globalize_path("res://data/world/patches.yaml")
	if FileAccess.file_exists(p):
		_patch_ids = FileAccess.get_file_as_string(p)


func _want_patch(id: String) -> bool:
	return _all or _patch_ids.contains("\n  %s:" % id)


# ================================================================== entry point

func build_house() -> void:
	_shell9()
	_nursery()
	_boudoir()
	_viewpoints()
	_old_points()
	_people()
	_closeups()
	_frames()
	b.set_meta("z9_module", self)
	b.ready.connect(_plan9, CONNECT_ONE_SHOT)
	b.ready.connect(_icon_models9, CONNECT_ONE_SHOT)


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func _brass(e: float = 0.12) -> StandardMaterial3D:
	return b._mat2(BO.BRASS, 0.3, 0.8, e)


func _glass(e: float = 0.0) -> StandardMaterial3D:
	return b._mat2(Color("#E8D8B8"), 0.05, 0.9, e, 0.45)


func _approx(a: Vector3, c: Vector3) -> bool:
	return a.distance_to(c) < 0.02


## Frees the box (mesh and its static body) with this centre and size anywhere under `parent`.
func _remove_box(parent: Node, center: Vector3, size: Vector3) -> int:
	var n := 0
	for c in _all_nodes(parent, []):
		if not is_instance_valid(c):
			continue
		if c is MeshInstance3D and c.mesh is BoxMesh and _approx(c.position, center) and _approx((c.mesh as BoxMesh).size, size):
			c.free()
			n += 1
		elif c is StaticBody3D and _approx(c.position, center) and c.get_child_count() > 0:
			var sh = c.get_child(0).shape
			if sh is BoxShape3D and _approx(sh.size, size):
				c.free()
				n += 1
	if n == 0:
		push_warning("blockout_zone9: box %s %s not found under %s" % [center, size, parent.name])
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


## Basis facing a heading (0 = north −z, 90 = east +x): local −z points along the heading.
func _face(heading: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(-heading))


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


## A door leaf turned `ang` degrees from its closed direction `along` (from the hinge) towards `into`; returns its root.
func _leaf(hinge: Vector3, along: Vector3, into: Vector3, ang: float, w: float, h: float, col: Color) -> Node3D:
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
	root.set_meta("dir", dir)
	root.set_meta("normal", dir.cross(Vector3.UP))
	return root


func _casing2(ax: String, o: float, c: float, w: float, h: float, col: Color) -> void:
	if ax == "x":
		b.box(Vector3(o, F2 + h + 0.06, c), Vector3(0.04, 0.12, w + 0.24), col, 0.0, false)
		b.box(Vector3(o, F2 + h * 0.5, c - w * 0.5 - 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
		b.box(Vector3(o, F2 + h * 0.5, c + w * 0.5 + 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
	else:
		b.box(Vector3(c, F2 + h + 0.06, o), Vector3(w + 0.24, 0.12, 0.04), col, 0.0, false)
		b.box(Vector3(c - w * 0.5 - 0.06, F2 + h * 0.5, o), Vector3(0.12, h, 0.04), col, 0.0, false)
		b.box(Vector3(c + w * 0.5 + 0.06, F2 + h * 0.5, o), Vector3(0.12, h, 0.04), col, 0.0, false)


func _no_shadow(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_no_shadow(c)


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


## A drape: vertical folds on a plane x = at (ax "x") or z = at, from a0 to a1.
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


# ================================================================== the shell: the closed volumes opened

## The nursery's closed box (zone 6) and the wing's upper volume (zone 6: x 9…17, z −78…−44) go; the wing keeps its
## solid volume east of the nursery (x 15…17, z −78…−72) and south of the boudoir (z −65…−44). The facade wall
## z −72 (x 4.5…15, zone 3) is built again with the opening of П29; the two painted window panels of the zone 1 row
## that stood inside the wing (x 10.9 / 13.6, z −71.94) would hang on the boudoir's north wall — removed.
func _shell9() -> void:
	var shell: Node3D = b._room("shell")
	var nz0 := -78.0 + TI * 0.5
	var nz1 := -72.0 - TX
	_remove_box(shell, Vector3(9.75, (F2 + C2) * 0.5, (nz0 + nz1) * 0.5), Vector3(10.5 - TI, CH2, nz1 - nz0))
	_remove_box(shell, Vector3(13.0, (F2 + WING_TOP) * 0.5, -61.0), Vector3(8.0, WING_TOP - F2, 34.0))
	_remove_box(shell, Vector3(9.75, (C + C2 + 0.05) * 0.5, -72.0 - TX * 0.5), Vector3(10.5, C2 + 0.05 - C, TX))
	for i: int in [9, 10]:
		var wx := -15.0 + (i + 0.5) * 30.0 / 11.0
		_remove_box(b._geo_root, Vector3(wx, 6.6, -72.0 + 0.06), Vector3(1.0, 1.6, 0.06))
		_remove_box(b._geo_root, Vector3(wx, 6.6, -72.0 + 0.096), Vector3(0.82, 1.42, 0.04))
	var prev := _with(shell)
	var hh := WING_TOP - F2
	b.box(Vector3(16.0, F2 + hh * 0.5, -75.0), Vector3(2.0, hh, 6.0), BO.PLASTER)
	b.box(Vector3(13.0, F2 + hh * 0.5, -54.5), Vector3(8.0, hh, 21.0), BO.PLASTER)
	b._op("z", -72.0, P29.x, P29_W, F2 + 0.01, F2 + P29_H)
	b.wall("z", -72.0, 4.5, 15.0, C, C2 + 0.05, TX, BO.PLASTER, -TX * 0.5)
	# the boudoir's shell: the wing's outer walls above F2, the partition to Veronica's bedroom, floor, ceiling slab
	b.wall("x", 9.0, -72.0, -65.0, F2, WING_TOP, TX, BO.PLASTER, TX * 0.5)
	b.wall("x", 17.0, -72.0, -65.0, F2, WING_TOP, TX, BO.PLASTER, -TX * 0.5)
	b.wall("z", -65.0, 9.0, 17.0, F2, WING_TOP, TI, Color("#5A5048"))
	b.box(Vector3(13.0, F2 - 0.05, -68.5), Vector3(8.0, 0.1, 7.0), BO.PLASTER.darkened(0.2))
	b.box(Vector3(13.0, (BOUD_CEIL + WING_TOP) * 0.5, -68.5), Vector3(8.0, WING_TOP - BOUD_CEIL, 7.0), BO.PLASTER)
	b._geo = prev


# ================================================================== A1: the nursery

func _nursery() -> void:
	b._room("nurs")
	b._floor2(4.5, 15.0, -78.0, -72.0, N_FLOOR)
	b._ceiling2(4.5, 15.0, -78.0, -72.0, N_CEIL)
	b._faces([
		["z", -78.0, 4.5, 15.0, 1],
		["z", -72.0, 4.5, 15.0, -1, true],
		["x", 15.0, -78.0, -72.0, -1, true],
		["x", 4.5, -78.0, -72.0, 1],
	], WALLPAPER, F2, C2, DADO, 0.95)
	# the wallpaper's small pattern: rows of faded ochre dots above the dado (no signs, no colour bands)
	for k in 26:
		var x := N_X0 + 0.3 + k * 0.38
		if x > N_X1 - 0.2:
			break
		for r in 5:
			b.box(Vector3(x + (r % 2) * 0.19, F2 + 1.3 + r * 0.42, N_Z0 + 0.025), Vector3(0.03, 0.03, 0.004), WALLPAPER.lightened(0.18), 0.0, false)
	b.box(Vector3(9.75, F2 + 0.02, -75.2), Vector3(4.6, 0.012, 2.8), Color("#5A4A5A"), 0.0, false)   # the faded rug
	_shutters()
	_gal_door_inside()
	_p29_nursery()
	_lantern()
	_drawing()
	_chest()
	_dollhouse()
	_train()
	_tower()
	_rose()
	_nursery_life()
	b._geo = b._geo_root


## The two facade windows from inside: deep reveals, the wooden shutters closed (two leaves, boards, a cross bar,
## an iron hook). The glass is not cut (zone 1 paints it dark).
func _shutters() -> void:
	var z := N_Z1 + 0.012           # the inner face; the room is towards −z
	for wx: float in NURS_WINDOWS:
		_obj("nurs_shutters")
		var y0 := F2 + 1.75
		var y1 := F2 + 3.35
		b.box(Vector3(wx, (y0 + y1) * 0.5, z - 0.03), Vector3(1.16, 1.76, 0.04), Color("#6A5A48"), 0.0, false)   # frame
		for s in [-1.0, 1.0]:
			var c := Vector3(wx + s * 0.25, (y0 + y1) * 0.5, z - 0.06)
			b.box(c, Vector3(0.48, 1.58, 0.03), Color("#5A4632"), 0.0, false)
			for k in 4:
				b.box(c + Vector3(-0.18 + k * 0.12, 0, -0.018), Vector3(0.008, 1.56, 0.006), Color("#3E3024"), 0.0, false)
			b.box(c + Vector3(0, 0.45, -0.02), Vector3(0.44, 0.06, 0.012), Color("#4A3A2A"), 0.0, false)
			b.box(c + Vector3(0, -0.45, -0.02), Vector3(0.44, 0.06, 0.012), Color("#4A3A2A"), 0.0, false)
		b.box(Vector3(wx, (y0 + y1) * 0.5, z - 0.09), Vector3(0.9, 0.05, 0.03), BO.IRON, 0.0, false)          # the bar
		b.box(Vector3(wx, y0 - 0.05, z - 0.1), Vector3(1.2, 0.05, 0.16), Color("#6A5A48"), 0.0, false)        # the sill
	_obj("")


## The door from the gallery seen from inside: the casing, the leaf open out into the gallery (hinged at the north
## jamb, as nursdoor_unlocked of zone 8), the nursery key in its lock on the gallery face. The closed leaf of the
## gallery (door_nurs) is hidden for this point and for nursdoor_open.
func _gal_door_inside() -> void:
	_casing2("x", N_X0 + 0.025, GAL_DOOR.y, 1.0, 2.2, BO.WALNUT.darkened(0.2))
	var gal: Node = b._geo_root.get_node_or_null("Room_gal")
	if gal:
		for n in _by_obj(gal, "door_nurs", []):
			_add_list_meta(n, "hide_for", ["VP-NURS-1", "state:nursdoor_open"])
	_obj("nurs_galdoor")
	var leaf := _leaf(Vector3(4.5 - TI * 0.5, F2, GAL_DOOR.y - 0.5), Vector3(0, 0, 1), Vector3(-1, 0, 0), 96.0, 0.98, 2.18, BO.WALNUT)
	var dir: Vector3 = leaf.get_meta("dir")
	b.box(Vector3(4.5 - TI * 0.5, F2, GAL_DOOR.y - 0.5) + dir * 0.86 + Vector3(0, 1.05, 0) + Vector3(0, 0, 0.04), Vector3(0.03, 0.05, 0.03), BO.BRASS, 0.0, false)
	_obj("")


## П29 in the facade wall (12.0; −72.0), seen from the nursery: casing, the leaf closed on the boudoir face of the
## wall (it opens into the boudoir), no handle on this side; the bolt is in the frame (6.3). At its foot the toy
## tunnel's arch 0.25 × 0.2 over the end of the rails. Hidden for p29_open and for VP-BOUD-1 (open there).
func _p29_nursery() -> void:
	_casing2("z", N_Z1 - 0.025, P29.x, P29_W, P29_H, BO.WALNUT.darkened(0.2))
	var closed := _hide_node(["state:p29_open", "VP-BOUD-1"])
	var pv := _with(closed)
	_obj("nurs_p29")
	b.box(Vector3(P29.x, F2 + P29_H * 0.5, -72.0 + 0.04), Vector3(P29_W - 0.02, P29_H - 0.02, 0.05), BO.WALNUT)
	for k in 2:
		b.box(Vector3(P29.x, F2 + 0.55 + k * 0.95, -72.0 + 0.01), Vector3(P29_W - 0.24, 0.7, 0.01), BO.WALNUT.darkened(0.12), 0.0, false)
	_obj("")
	b._geo = pv
	b.anchor("HS-NURS-P29", Vector3(P29.x, F2 + 1.05, N_Z1 - 0.05), ["VP-NURS-1"], 0.5)
	# p29_open (5.3, after NURS-03): the closed leaf goes (hide_for above), the boudoir's open leaf and its lamps show
	# through the doorway; on the nursery floor a pale band of their light
	if _want_patch("p29_open"):
		b.patch_begin("p29_open", ["VP-NURS-1"], [], ["boud"])
		b.box(Vector3(P29.x, F2 + 0.023, N_Z1 - 0.45), Vector3(P29_W - 0.1, 0.004, 0.8), LAMP_WARM.darkened(0.35), 0.0, false, 0.35)
		b.patch_end()
	# the tunnel: a painted papier-mâché hill over the rails' end at the threshold, its dark mouth to the west
	_obj("nurs_tunnel")
	var tz := N_Z1 - 0.2
	var hill: MeshInstance3D = b.cyl(Vector3(P29.x - 0.05, F2, tz), 0.22, 0.24, Color("#5A6A3A"), false, 14, 0.12)
	hill.scale = Vector3(1.4, 1.0, 1.0)
	b.box(Vector3(P29.x - 0.36, F2 + 0.1, tz), Vector3(0.05, 0.2, 0.3), Color("#7A6A5A"), 0.0, false)        # the portal
	b.box(Vector3(P29.x - 0.39, F2 + 0.08, tz), Vector3(0.012, 0.16, 0.2), Color("#0C0A08"), 0.0, false)     # the mouth
	_obj("")


## The storm lantern («летучая мышь», the same as on pan_ida_1) on a chain from the hook in the ceiling's middle:
## the only light — a warm omni with shadows; its own parts cast none (the eye stands under it).
func _lantern() -> void:
	_obj("nurs_hook")
	var hook: MeshInstance3D = b.torus_at(HOOK + Vector3(0, -0.06, 0), 0.01, 0.035, _mat(BO.IRON))
	hook.rotation_degrees = Vector3(90, 0, 0)
	b.cyl(HOOK + Vector3(0, -0.03, 0), 0.05, 0.03, BO.IRON, false, 10)
	_obj("nurs_lantern")
	var lp := Vector3(HOOK.x, LANTERN_Y, HOOK.z)
	var parts := Node3D.new()
	b._geo.add_child(parts)
	var pv := _with(parts)
	b.capsule(HOOK + Vector3(0, -0.09, 0), lp + Vector3(0, 0.3, 0), 0.006, _mat(BO.IRON))
	_lantern_model(lp)
	b._geo = pv
	_no_shadow(parts)
	_obj("")
	var l: OmniLight3D = b._omni(lp, LANTERN_WARM, 1.6, 7.5, true)
	l.omni_attenuation = 1.6


## The lantern itself (also the bag icon and Ida's hand): tin base and cap, glass globe, wire guards, the bail.
func _lantern_model(lp: Vector3, lit: bool = true) -> void:
	var tin := _mat(Color("#7A7A70"))
	b.cyl(lp + Vector3(0, -0.13, 0), 0.075, 0.06, Color("#6E6E66"), false, 14)
	var gl: MeshInstance3D = b.ellipsoid(lp, Vector3(0.06, 0.085, 0.06), Color("#FFE0A8"))
	gl.material_override = b._mat2(Color("#FFD890"), 0.05, 0.9, 1.6 if lit else 0.0, 0.7)
	if lit:
		b.ellipsoid(lp + Vector3(0, -0.02, 0), Vector3(0.012, 0.028, 0.012), Color("#FFF0C0")).material_override = _mat(Color("#FFE8A0"), 4.0)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		b.capsule(lp + Vector3(cos(a) * 0.07, -0.1, sin(a) * 0.07), lp + Vector3(cos(a) * 0.07, 0.1, sin(a) * 0.07), 0.004, tin)
	b.cyl(lp + Vector3(0, 0.09, 0), 0.065, 0.05, Color("#6E6E66"), false, 14, 0.035)
	b.cyl(lp + Vector3(0, 0.14, 0), 0.02, 0.05, Color("#5A5A52"), false, 8)
	var bail: MeshInstance3D = b.torus_at(lp + Vector3(0, 0.2, 0), 0.004, 0.09, tin)
	bail.rotation_degrees = Vector3(0, 0, 0)
	bail.scale = Vector3(1.0, 1.0, 0.2)


## HS-NURS-DRAWING: the child's crayon drawing pinned to the paper (10.8; −77.9), 1.3: a black engine on the left and up
## to six wagons in a row (their colours — values layer on nurs_drawing_car_1…6; the number by level).
func _drawing() -> void:
	var p := Vector3(DRAWING.x, F2 + DRAWING.y, N_Z0 + 0.03)
	_obj("nurs_drawing")
	b.box(p, Vector3(0.46, 0.32, 0.004), PAPER, 0.0, false)
	b.box(p + Vector3(-0.17, 0.13, 0.004), Vector3(0.012, 0.012, 0.006), Color("#B83A3A"), 0.0, false)     # the pins
	b.box(p + Vector3(0.17, 0.13, 0.004), Vector3(0.012, 0.012, 0.006), Color("#B83A3A"), 0.0, false)
	var ink := Color("#2A2A2A")
	b.box(p + Vector3(-0.17, -0.02, 0.003), Vector3(0.07, 0.05, 0.002), ink, 0.0, false)                   # the engine
	b.box(p + Vector3(-0.19, 0.03, 0.003), Vector3(0.015, 0.04, 0.002), ink, 0.0, false)                   # chimney
	b.box(p + Vector3(0.0, -0.075, 0.003), Vector3(0.42, 0.004, 0.002), ink, 0.0, false)                   # the line
	for k in 6:
		var c := p + Vector3(-0.105 + k * 0.058, -0.03, 0.003)
		b.box(c + Vector3(0, 0.022, 0), Vector3(0.048, 0.003, 0.002), ink, 0.0, false)                    # wagon outline
		b.box(c + Vector3(0, -0.022, 0), Vector3(0.048, 0.003, 0.002), ink, 0.0, false)
		b.anchor("nurs_drawing_car_%d" % (k + 1), c + Vector3(0, 0, 0.004), ["VP-NURS-1"], 0.025)
	_obj("")
	b.anchor("HS-NURS-DRAWING", p + Vector3(0, 0, 0.02), ["VP-NURS-1"], _r_at(NURS_VP, p, 14.0))


## HS-NURS-CHEST: the toy chest under the drawing's wall (front at z −77.0): on its lid the brass axle on two brackets
## for up to six cubes (the cubes with their signs and the couplings — values layer on nurs_cube_1…6, the count by
## level), under the axle the chest's latch. A plain cube fallen on the floor beside it (5.1, no signs seen).
func _chest() -> void:
	var c := Vector3(CHEST.x, F2, CHEST.y - 0.3)
	_obj("nurs_chest")
	b.box(c + Vector3(0, 0.23, 0), Vector3(1.2, 0.46, 0.6), Color("#6A4A32"))
	for sx in [-0.55, 0.55]:
		b.box(c + Vector3(sx, 0.23, 0.302), Vector3(0.05, 0.46, 0.01), BO.BRASS.darkened(0.3), 0.0, false)  # corner bands
	var lid := _hide_node(["state:chest_open"])
	var pv := _with(lid)
	b.box(c + Vector3(0, 0.485, 0), Vector3(1.24, 0.05, 0.64), Color("#7A5A3A"), 0.0, false)
	_obj("nurs_axle")
	_axle(c + Vector3(0, 0.51, 0), Basis())
	b._geo = pv
	_obj("nurs_latch")
	b.box(c + Vector3(0, 0.4, 0.305), Vector3(0.08, 0.1, 0.012), BO.BRASS, 0.0, false)
	b.box(c + Vector3(0, 0.37, 0.31), Vector3(0.03, 0.03, 0.01), Color("#1A1A1A"), 0.0, false)
	_obj("")
	b.anchor("HS-NURS-CHEST", c + Vector3(0, 0.5, 0.2), ["VP-NURS-1"], _r_at(NURS_VP, c, 18.0))
	var fc: MeshInstance3D = b.box(Vector3(CHEST.x - 0.75, F2 + 0.05, CHEST.y + 0.35), Vector3(0.1, 0.1, 0.1), Color("#C8B48A"), 23.0, false)
	fc.set_meta("obj_id", "nurs_fallen_cube")
	if _want_patch("chest_open"):
		b.patch_begin("chest_open", ["VP-NURS-1"], ["cu_nurs_chest"])
		b.box(c + Vector3(0, 0.43, 0), Vector3(1.1, 0.04, 0.5), Color("#1A120C"), 0.0, false)                # the dark inside
		var hb := Basis(Vector3.RIGHT, deg_to_rad(-100.0))
		var hinge := c + Vector3(0, 0.46, -0.3)
		b.obox(hinge + hb * Vector3(0, 0.025, 0.32), Vector3(1.24, 0.05, 0.64), hb, _mat(Color("#7A5A3A")))
		_axle(hinge + hb * Vector3(0, 0.05, 0.32), hb)
		b.box(c + Vector3(0.3, 0.45, 0.05), Vector3(0.3, 0.02, 0.2), Color("#3A3A5A"), 0.0, false)          # the empty velvet bed
		b.patch_end()


## The brass axle on its brackets and the six cube places (anchors), in the lid's frame `bas` from `o` (lid top).
func _axle(o: Vector3, bas: Basis) -> void:
	for sx in [-0.5, 0.5]:
		b.obox(o + bas * Vector3(sx, 0.07, 0), Vector3(0.03, 0.14, 0.05), bas, _brass())
	var ax: MeshInstance3D = b.capsule(o + bas * Vector3(-0.5, 0.12, 0), o + bas * Vector3(0.5, 0.12, 0), 0.008, _brass(0.15))
	ax.set_meta("obj_id", "nurs_axle")
	for k in 6:
		var p: Vector3 = o + bas * Vector3(-0.375 + k * 0.15, 0.12, 0)
		if bas == Basis():
			b.anchor("nurs_cube_%d" % (k + 1), p + Vector3(0, 0.055, 0), ["VP-NURS-1"], 0.05)


## HS-NURS-DOLLHOUSE (6.2): the 1:25 copy of the house on a table at the east wall, its facade to the wall and its open
## back (the north) to the room. Ground floor rooms by blockout_house.gd ROOMS with their furniture, the cellar pocket
## under the kitchen (the floor lifts: state doll_floor_up), the passages: hollows with ladders and little hinged doors
## at billiard S, drawing room E (by the fireplace, a peephole), cellar W (the shelf); the east wing (study,
## secretary, tower) glued on as solid blocks. Closed: the back walls, the upper floors and the roofs on (taken off and
## laid beside the table in dollhouse_open).
func _dollhouse() -> void:
	var top := F2 + DOLL_TABLE
	_obj("nurs_doll_table")
	b.box(Vector3(13.64, top - 0.025, DOLL.y), Vector3(2.0, 0.05, 1.5), OAK)
	for p in [Vector2(12.7, -74.85), Vector2(14.55, -74.85), Vector2(12.7, -73.55), Vector2(14.55, -73.55)]:
		b.box(Vector3(p.x, F2 + (DOLL_TABLE - 0.05) * 0.5, p.y), Vector3(0.06, DOLL_TABLE - 0.05, 0.06), OAK.darkened(0.2), 0.0, false)
	_obj("nurs_doll_base")
	b.box(Vector3(13.64, top + 0.015, DOLL.y), Vector3(1.96, 0.03, 1.42), Color("#3A2A1E"), 0.0, false)
	# the plinth with the cellar pocket under the kitchen (real x −12…−5.5, z −63…−53)
	var pz := [[-15.0, 17.0, -90.0, -63.0], [-15.0, -12.0, -63.0, -53.0], [-5.5, 17.0, -63.0, -44.0], [-12.0, -5.5, -53.0, -44.0]]
	for q in pz:
		_dbox_raw(q[0], q[1], q[2], q[3], -DOLL_PLINTH / DS, 0.0, Color("#5A4632"))
	_obj("")
	_doll_rooms()
	_doll_cellar()
	_doll_glued()
	_doll_lid()
	_doll_passages()
	b.anchor("HS-NURS-DOLLHOUSE", _dp(1.0, -70.0, 4.0), ["VP-NURS-1"], _r_at(NURS_VP, Vector3(DOLL_C.x, 0, DOLL.y), 22.0))
	_doll_level_patches()
	if _want_patch("dollhouse_open"):
		b.patch_begin("dollhouse_open", ["VP-NURS-1"], ["cu_nurs_dollhouse"])
		_doll_lid_laid()
		b.patch_end()


## Real (x, z, y above the ground floor) → world.
func _dp(rx: float, rz: float, ry: float) -> Vector3:
	return Vector3(DOLL_C.x + (rz + 67.0) * DS, F2 + DOLL_TABLE + 0.03 + DOLL_PLINTH + ry * DS, DOLL_C.y - (rx - 1.0) * DS)


## A box of the doll's house by its real extents (x, z, y in metres of the real house).
func _dbox_raw(rx0: float, rx1: float, rz0: float, rz1: float, ry0: float, ry1: float, col: Color, e: float = 0.0) -> MeshInstance3D:
	var c := _dp((rx0 + rx1) * 0.5, (rz0 + rz1) * 0.5, (ry0 + ry1) * 0.5)
	return b.box(c, Vector3(absf(rz1 - rz0) * DS, absf(ry1 - ry0) * DS, absf(rx1 - rx0) * DS), col, 0.0, false, e)


func _rooms_const() -> Dictionary:
	return b.get_script().get_script_constant_map().get("ROOMS", {})


## Is the edge on the back (north) of the removable part: the library's north wall, the salon's and the orangery's.
func _back_edge(a: Array, c: Array) -> bool:
	if absf(float(a[1]) - float(c[1])) > 0.01:
		return false
	var z := float(a[1])
	if absf(z + 90.0) < 0.01 or absf(z + 89.0) < 0.01:
		return true
	return absf(z + 84.0) < 0.01 and minf(float(a[0]), float(c[0])) >= -4.6
## The ground floor of the doll: one floor per block (the kitchen's part is the cellar lid), every room edge a wall
## 3.2 high (shared edges once), the front door's inner face on the hall's south wall, the furniture of 6.2.
func _doll_rooms() -> void:
	var fl := Color("#8A6A4A")
	_obj("doll_floor")
	for q in [[-15.0, 15.0, -84.0, -72.0], [-15.0, -5.5, -72.0, -63.0], [-15.0, -12.0, -63.0, -53.0], [-15.0, -9.5, -90.0, -84.0],
			[-9.5, -4.5, -89.0, -84.0], [9.0, 17.0, -84.0, -72.0]]:
		_dbox_raw(q[0], q[1], q[2], q[3], -0.15, 0.0, fl)
	var lid := _hide_node(["state:doll_floor_up"])
	var pv := _with(lid)
	_obj("doll_cellar_lid")
	_dbox_raw(-12.0, -5.5, -63.0, -53.0, -0.15, 0.0, fl.darkened(0.08))
	_obj("doll_room_kit")
	_dbox_raw(-11.9, -10.4, -56.0, -54.6, 0.0, 0.9, Color("#2A2A2A"))               # the stove
	_dbox_raw(-9.4, -7.4, -59.5, -58.3, 0.0, 0.8, OAK)                              # the kitchen table
	b._geo = pv
	var seen := {}
	var rooms := _rooms_const()
	for rid in rooms:
		if rid in ["study", "sec"]:
			continue
		var poly: Array = rooms[rid][0]
		for i in poly.size():
			var a: Array = poly[i]
			var c: Array = poly[(i + 1) % poly.size()]
			var key := "%.1f,%.1f-%.1f,%.1f" % [minf(a[0], c[0]), minf(a[1], c[1]), maxf(a[0], c[0]), maxf(a[1], c[1])]
			if seen.has(key):
				continue
			seen[key] = true
			if _back_edge(a, c):
				continue                                    # the back: part of the lid
			_obj("doll_wall")
			_doll_wall(a, c, 0.0, 3.2, DOLL_WALL)
	_obj("doll_room_hall")
	_dbox_raw(-0.8, 0.8, -72.35, -72.2, 0.0, 2.6, BO.WALNUT)                         # the front door, inner face
	_dbox_raw(-0.3, 0.3, -81.45, -81.0, 0.0, 2.4, BO.WALNUT.darkened(0.1))          # the clock
	_dbox_raw(-0.2, 0.2, -81.0, -80.96, 1.7, 2.1, BO.IVORY)
	_obj("doll_room_bil")
	_dbox_raw(-12.95, -11.55, -68.8, -66.2, 0.0, 0.85, Color("#2F6A3A"))            # the billiard table
	_obj("doll_room_din")
	_dbox_raw(-12.0, -7.6, -75.6, -74.6, 0.0, 0.78, OAK)                            # the long table
	for k in 5:
		for s in [-1.0, 1.0]:
			_dbox_raw(-11.6 + k * 0.9, -11.2 + k * 0.9, -75.1 + s * 0.75 - 0.2, -75.1 + s * 0.75 + 0.2, 0.0, 0.9, OAK.lightened(0.1))
	_obj("doll_room_liv")
	_dbox_raw(-7.4, -5.8, -79.0, -78.1, 0.0, 1.3, Color("#8A8078"))                 # the fireplace
	_dbox_raw(-6.9, -6.3, -78.95, -78.6, 0.1, 0.7, Color("#1A1410"))                # its mouth
	for p in [Vector2(-8.4, -80.2), Vector2(-5.6, -80.6), Vector2(-11.0, -79.6)]:
		_dbox_raw(p.x - 0.4, p.x + 0.4, p.y - 0.4, p.y + 0.4, 0.0, 0.9, Color("#5A3A2A"))   # armchairs
	_obj("doll_room_lib")
	for k in 5:
		_dbox_raw(-4.0 + k * 4.2, -1.0 + k * 4.2, -83.9, -83.4, 0.0, 2.4, Color("#3A2A1E"))   # cases along the back
	_dbox_raw(16.4, 16.9, -82.5, -76.0, 0.0, 2.4, Color("#3A2A1E"))
	_obj("doll_room_pass")
	_dbox_raw(-9.4, -8.9, -70.0, -65.0, 0.0, 2.0, OAK.lightened(0.15))
	_obj("doll_room_pantry")
	_dbox_raw(-14.9, -14.4, -61.5, -55.0, 0.0, 2.0, OAK.lightened(0.15))
	_obj("doll_room_salon")
	_dbox_raw(-14.6, -13.2, -89.6, -88.9, 0.0, 1.3, Color("#2A1A12"))               # the pianola
	_obj("doll_room_orangery")
	for p in [Vector2(-8.5, -88.0), Vector2(-6.0, -87.5), Vector2(-7.2, -85.6)]:
		var pc := _dp(p.x, p.y, 1.0)
		b.ellipsoid(pc, Vector3(0.025, 0.04, 0.025), Color("#4E7A3A"))
	_obj("")
	# the label places (6.2, easy only — dollhouse_labels draws the plates; the words are values text on these)
	for rid in ["hall", "liv", "din", "pass", "kit", "pantry", "bil", "lib", "salon", "orangery", "corr"]:
		var rp: Vector2 = _label_spot(rid)
		b.anchor("doll_label_%s" % rid, _dp(rp.x, rp.y, 0.1), ["VP-NURS-1"], 0.03)


func _label_spot(rid: String) -> Vector2:
	match rid:
		"hall": return Vector2(1.5, -76.0)
		"liv": return Vector2(-10.0, -82.5)
		"din": return Vector2(-13.5, -73.5)
		"pass": return Vector2(-7.5, -66.0)
		"kit": return Vector2(-8.5, -61.5)
		"pantry": return Vector2(-13.5, -58.0)
		"bil": return Vector2(-13.5, -64.5)
		"lib": return Vector2(6.0, -79.5)
		"salon": return Vector2(-12.0, -87.0)
		"orangery": return Vector2(-7.0, -86.5)
		"corr": return Vector2(6.5, -73.5)
		"cellar": return Vector2(-9.0, -60.0)
	return Vector2.ZERO


func _doll_wall(a: Array, c: Array, y0: float, y1: float, col: Color) -> void:
	var t := 0.3
	if absf(float(a[1]) - float(c[1])) < 0.01:
		_dbox_raw(minf(a[0], c[0]), maxf(a[0], c[0]), float(a[1]) - t * 0.5, float(a[1]) + t * 0.5, y0, y1, col)
	else:
		_dbox_raw(float(a[0]) - t * 0.5, float(a[0]) + t * 0.5, minf(a[1], c[1]), maxf(a[1], c[1]), y0, y1, col)


## The cellar pocket under the kitchen (seen when the floor is lifted): its dark walls, barrels, the shelf on its west
## wall (the handles' scheme — values of PZ-CEL-03 on doll_cellar_scheme), behind the shelf the hollow with a ladder.
func _doll_cellar() -> void:
	var d := -DOLL_PLINTH / DS
	_obj("doll_cellar")
	_dbox_raw(-12.0, -5.5, -63.0, -53.0, d, d + 0.2, Color("#2A2420"))
	for k in 3:
		var bc := _dp(-7.5, -61.0 + k * 1.6, d + 0.8)
		b.cyl(bc - Vector3(0, 0.03, 0), 0.022, 0.05, Color("#5A3A22"), false, 10)
	_obj("doll_exit_cellar")                                     # the shelf-door on the west wall, a step off the wall
	_dbox_raw(-11.85, -11.5, -59.5, -56.5, d, -0.2, OAK.lightened(0.1))
	for k in 3:
		_dbox_raw(-11.85, -11.3, -59.5, -56.5, d + 0.6 + k * 0.6, d + 0.7 + k * 0.6, OAK.lightened(0.2))
	_dbox_raw(-12.2, -11.9, -59.0, -57.0, d, -0.2, Color("#0C0A08"))                  # the hollow behind
	_doll_ladder(-12.05, -58.0, d, -0.2, "x")
	b.anchor("doll_cellar_scheme", _dp(-11.3, -58.0, d + 1.3), ["VP-NURS-1"], 0.04)
	b.anchor("doll_label_cellar", _dp(-9.0, -60.0, d + 0.1), ["VP-NURS-1"], 0.03)
	_obj("")


## A tiny ladder in a hollow: two rails and rungs (real metres), across x ("x": rails along z) or across z.
func _doll_ladder(rx: float, rz: float, y0: float, y1: float, ax: String) -> void:
	for s in [-0.25, 0.25]:
		if ax == "x":
			_dbox_raw(rx - 0.05, rx + 0.05, rz + s - 0.05, rz + s + 0.05, y0, y1, Color("#B89A6A"))
		else:
			_dbox_raw(rx + s - 0.05, rx + s + 0.05, rz - 0.05, rz + 0.05, y0, y1, Color("#B89A6A"))
	var n := int((y1 - y0) / 0.35)
	for k in n:
		var y := y0 + 0.2 + k * 0.35
		if ax == "x":
			_dbox_raw(rx - 0.04, rx + 0.04, rz - 0.25, rz + 0.25, y, y + 0.06, Color("#C8AA7A"))
		else:
			_dbox_raw(rx - 0.25, rx + 0.25, rz - 0.04, rz + 0.04, y, y + 0.06, Color("#C8AA7A"))


## The passages of 6.2 «Ответ»: billiard S (the hidden door П34 at (−14.0; −63.0)), drawing room E by the fireplace
## (with the peephole), cellar W (the shelf, _doll_cellar). A hollow in a thickened wall with a ladder, the little
## door on brass hinges ajar into the room.
func _doll_passages() -> void:
	_obj("doll_exit_bil")
	_dbox_raw(-14.6, -13.4, -63.45, -62.55, 0.0, 3.2, DOLL_WALL.darkened(0.1))     # the thick wall
	_dbox_raw(-14.4, -13.6, -63.2, -62.8, -0.6, 3.0, Color("#0C0A08"))             # the hollow
	_doll_ladder(-14.0, -63.0, -0.6, 3.0, "z")
	_doll_door(Vector2(-14.0, -63.45), "z", -1.0)
	_obj("doll_exit_liv")
	_dbox_raw(-4.95, -4.05, -79.6, -78.4, 0.0, 3.2, DOLL_WALL.darkened(0.1))
	_dbox_raw(-4.7, -4.3, -79.4, -78.6, -0.6, 3.0, Color("#0C0A08"))
	_doll_ladder(-4.5, -79.0, -0.6, 3.0, "x")
	_doll_door(Vector2(-4.95, -79.0), "x", -1.0)
	_dbox_raw(-4.97, -4.94, -78.55, -78.45, 1.55, 1.65, Color("#000000"))           # the peephole by the fireplace
	_obj("")


## A little door 0.9 × 2.0 (real) on a wall face, ajar 35° into the room, two brass hinge dots on its jamb.
func _doll_door(at: Vector2, ax: String, into: float) -> void:
	var hinge: Vector3
	var along: Vector3
	var inw: Vector3
	if ax == "z":           # the wall runs along x; the room is at -z (into = −1) of real z
		hinge = _dp(at.x - 0.45, at.y, 0.0)
		along = Vector3(0, 0, -1)                       # real +x → world −z
		inw = Vector3(into, 0, 0)                       # real ±z → world ±x
	else:
		hinge = _dp(at.x, at.y - 0.45, 0.0)
		along = Vector3(1, 0, 0)                        # real +z → world +x
		inw = Vector3(0, 0, -into)                      # real ±x → world ∓z
	var a := deg_to_rad(35.0)
	var dir := (along * cos(a) + inw * sin(a)).normalized()
	var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	b.obox(hinge + dir * 0.018 + Vector3(0, 0.04, 0), Vector3(0.036, 0.08, 0.003), bas, _mat(Color("#7A5A3A")))
	for k in 2:
		b.obox(hinge + Vector3(0, 0.015 + k * 0.05, 0), Vector3(0.004, 0.006, 0.004), Basis(), _brass(0.2))


## The glued east wing (6.2: not removable): x 9…17 from z −72 south, and the secretary's office's north part x 11…17,
## z −75…−72 — solid, its own roof; the tower.
func _doll_glued() -> void:
	_obj("doll_wing")
	_dbox_raw(9.0, 17.0, -72.0, -44.0, 0.0, 7.5, DOLL_WALL.darkened(0.05))
	_dbox_raw(11.0, 17.0, -75.0, -72.0, 0.0, 7.5, DOLL_WALL.darkened(0.05))
	var rp := _dp(13.0, -58.0, 7.5)
	var roof: MeshInstance3D = b.box(rp + Vector3(0, 0.02, 0), Vector3(28.0 * DS, 0.04, 8.6 * DS), DOLL_ROOF, 0.0, false)
	roof.set_meta("obj_id", "doll_wing")
	_obj("doll_tower")
	_dbox_raw(5.5, 10.0, -56.0, -51.5, 0.0, 24.0, Color("#9A9284"))
	var tp := _dp(7.75, -53.75, 24.0)
	b.cyl(tp, 0.12, 0.16, DOLL_ROOF, false, 4, 0.0).rotation_degrees = Vector3(0, 45, 0)
	b.disc(_dp(7.75, -51.45, 19.5), 0.05, 0.004, 90.0, Color("#E8E0CC"))            # the dial (to the wall)
	_obj("")


## The removable part, on in the closed state: the back walls (north), the upper floors (main block, west wing, annex
## roof), the roofs.
func _doll_lid() -> void:
	var lid := _hide_node(["state:dollhouse_open", "state:doll_floor_up"])
	var pv := _with(lid)
	_obj("doll_lid")
	_doll_wall([-4.5, -84.0], [17.0, -84.0], 0.0, 3.2, DOLL_WALL)
	_doll_wall([-15.0, -90.0], [-9.5, -90.0], 0.0, 3.2, DOLL_WALL)
	_doll_wall([-9.5, -89.0], [-4.5, -89.0], 0.0, 3.2, Color("#B8C8C0"))
	_dbox_raw(-15.0, 15.0, -84.0, -72.0, 3.2, 9.0, DOLL_WALL)
	_dbox_raw(15.0, 17.0, -84.0, -75.0, 3.2, 7.5, DOLL_WALL)
	_dbox_raw(-15.0, -5.5, -72.0, -53.0, 3.2, 7.0, DOLL_WALL)
	_dbox_raw(-15.0, -4.5, -90.0, -84.0, 3.2, 3.6, DOLL_ROOF)
	var hp := _dp(0.0, -78.0, 9.0)
	var hr: MeshInstance3D = b.cyl(hp, 0.37, 0.16, DOLL_ROOF, false, 4, 0.08)
	hr.rotation_degrees = Vector3(0, 45, 0)
	hr.scale = Vector3(1.0, 1.0, 2.4)
	var gp := _dp(-10.25, -62.5, 7.0)
	b.box(gp + Vector3(0, 0.05, 0), Vector3(19.0 * DS, 0.1, 9.5 * DS * 0.7), DOLL_ROOF, 0.0, false)
	for k in 6:                                        # the upper windows on the back (dark)
		_dbox_raw(-13.0 + k * 5.0, -12.0 + k * 5.0, -84.2, -84.1, 5.0, 6.6, Color("#2A3440"))
	_obj("")
	b._geo = pv


## dollhouse_open: the lid laid beside the table — the roof block on the floor, the back panel leant on the table leg.
func _doll_lid_laid() -> void:
	_obj("doll_lid_laid")
	b.box(Vector3(12.25, F2 + 0.12, -75.35), Vector3(0.5, 0.24, 1.25), DOLL_WALL.darkened(0.05), 0.0, false)
	b.box(Vector3(12.25, F2 + 0.27, -75.35), Vector3(0.46, 0.06, 1.2), DOLL_ROOF, 0.0, false)
	b.obox(Vector3(12.62, F2 + 0.3, -73.3), Vector3(0.02, 0.6, 0.9), Basis(Vector3.FORWARD, deg_to_rad(-12.0)), _mat(DOLL_WALL))
	_obj("")


## The level layers of the doll's house: the wind rose on the base (easy, normal; hard — none: 6.2), the brass room
## labels (easy), the decoy cupboards (normal, hard) — same little doors, a solid back, no ladder.
func _doll_level_patches() -> void:
	if _want_patch("dollhouse_rose"):
		b.patch_begin("dollhouse_rose", ["VP-NURS-1"], ["cu_nurs_dollhouse", "cu_nurs_dollhouse_open"])
		var rc := Vector3(12.82, F2 + DOLL_TABLE + 0.032, -74.55)
		_obj("doll_windrose")
		b.cyl(rc, 0.075, 0.004, Color("#D8C8A0"), false, 24)
		for k in 4:
			var a := k * PI * 0.5
			var l := 0.07 if k == 0 else 0.05
			b.obox(rc + Vector3(-cos(a) * l * 0.5, 0.006, sin(a) * l * 0.5), Vector3(l, 0.003, 0.012), Basis(Vector3.UP, a), _mat(Color("#3A3A3A") if k > 0 else Color("#8A2A2A")))
		_obj("")
		b.anchor("doll_windrose_n", rc + Vector3(-0.08, 0.01, 0), ["VP-NURS-1"], 0.02)
		b.patch_end()
	if _want_patch("dollhouse_labels"):
		b.patch_begin("dollhouse_labels", [], ["cu_nurs_dollhouse_open", "cu_nurs_dollhouse_floor"])
		_obj("doll_labels")
		for rid in ["hall", "liv", "din", "pass", "kit", "pantry", "bil", "lib", "salon", "orangery", "corr"]:
			var rp: Vector2 = _label_spot(rid)
			_dbox_raw(rp.x - 0.7, rp.x + 0.7, rp.y - 0.25, rp.y + 0.25, 0.0, 0.08, BO.BRASS)
		_obj("")
		b.patch_end()
	if _want_patch("dollhouse_decoys"):
		b.patch_begin("dollhouse_decoys", [], ["cu_nurs_dollhouse_open", "cu_nurs_dollhouse_floor"])
		_obj("doll_decoy")
		_dbox_raw(-13.6, -12.4, -78.3, -77.7, 0.0, 2.2, DOLL_WALL.darkened(0.1))       # dining room N wall
		_doll_door(Vector2(-13.0, -77.7), "z", 1.0)
		_dbox_raw(-5.8, -5.2, -58.6, -57.4, 0.0, 2.2, DOLL_WALL.darkened(0.1))         # kitchen E wall
		_doll_door(Vector2(-5.8, -58.0), "x", -1.0)
		_obj("")
		b.patch_end()


## HS-NURS-TRAIN (6.3): the board along the south wall (x 8.3…11.7) with the drawn track marks, the depot with the
## clockwork engine (its key), the rails (the gaps, points and spare pieces by level — the screen, values), the box
## of spare rails, the tunnel at П29 (_p29_nursery). No coloured wagons (5.5).
func _train() -> void:
	var z := TRAIN.y
	_obj("nurs_train_board")
	b.box(Vector3(10.0, F2 + 0.012, z - 0.05), Vector3(3.4, 0.024, 0.62), Color("#7A6A52"), 0.0, false)
	for k in 9:                                                               # the drawn grid
		b.box(Vector3(8.5 + k * 0.38, F2 + 0.025, z - 0.05), Vector3(0.004, 0.002, 0.6), Color("#5A4E3E"), 0.0, false)
	_obj("nurs_rails")
	for seg in [[8.95, 9.6], [9.95, 10.55], [10.9, 11.65]]:                    # straight runs with gaps between
		for s in [-0.035, 0.035]:
			b.box(Vector3((seg[0] + seg[1]) * 0.5, F2 + 0.034, z + s), Vector3(seg[1] - seg[0], 0.01, 0.008), Color("#8A8A88"), 0.0, false)
		var n := int((seg[1] - seg[0]) / 0.06)
		for k in n:
			b.box(Vector3(seg[0] + 0.03 + k * 0.06, F2 + 0.028, z), Vector3(0.02, 0.006, 0.11), Color("#4A3A2A"), 0.0, false)
	_obj("nurs_depot")
	var dp := Vector3(8.6, F2 + 0.024, z)
	b.box(dp + Vector3(0, 0.1, -0.13), Vector3(0.5, 0.2, 0.02), TOY_RED, 0.0, false)
	b.box(dp + Vector3(0, 0.1, 0.13), Vector3(0.5, 0.2, 0.02), TOY_RED, 0.0, false)
	b.box(dp + Vector3(-0.24, 0.1, 0), Vector3(0.02, 0.2, 0.28), TOY_RED, 0.0, false)
	b.box(dp + Vector3(0, 0.215, 0), Vector3(0.56, 0.03, 0.34), Color("#4A4E56"), 0.0, false)
	var loco := _hide_node(["state:train_in_tunnel"])
	var pv := _with(loco)
	_obj("nurs_engine")
	_engine(dp + Vector3(0.05, 0.0, 0))
	b._geo = pv
	_obj("nurs_rail_box")
	var bx := Vector3(10.2, F2, z - 0.62)
	b.box(bx + Vector3(0, 0.06, 0), Vector3(0.36, 0.12, 0.22), Color("#8A7A5A"), 0.0, false)
	b.box(bx + Vector3(0, 0.115, 0), Vector3(0.32, 0.01, 0.18), Color("#2A2018"), 0.0, false)
	for k in 3:
		b.box(bx + Vector3(-0.08 + k * 0.08, 0.125, 0.0), Vector3(0.012, 0.01, 0.15), Color("#8A8A88"), 15.0 * k, false)
	_obj("")
	b.anchor("HS-NURS-TRAIN", Vector3(TRAIN.x, F2 + 0.05, z), ["VP-NURS-1"], _r_at(NURS_VP, Vector3(TRAIN.x, 0, z), 20.0))
	if _want_patch("train_in_tunnel"):
		b.patch_begin("train_in_tunnel", ["VP-NURS-1"], ["cu_nurs_train"])
		b.box(Vector3(P29.x - 0.5, F2 + 0.034, N_Z1 - 0.2), Vector3(0.24, 0.01, 0.1), Color("#8A8A88"), 0.0, false)
		b.box(Vector3(P29.x - 0.52, F2 + 0.06, N_Z1 - 0.2), Vector3(0.12, 0.06, 0.08), Color("#1E1E22"), 0.0, false)   # the engine's tail
		b.patch_end()


func _engine(p: Vector3) -> void:
	b.box(p + Vector3(0, 0.05, 0), Vector3(0.2, 0.05, 0.07), Color("#1E1E22"), 0.0, false)
	var boiler: MeshInstance3D = b.cyl(p + Vector3(-0.03, 0.09, 0), 0.03, 0.14, Color("#2A2A30"), false, 12)
	boiler.rotation_degrees = Vector3(0, 0, 90)
	b.box(p + Vector3(0.07, 0.1, 0), Vector3(0.06, 0.07, 0.07), Color("#2A2A30"), 0.0, false)
	b.cyl(p + Vector3(-0.08, 0.1, 0), 0.01, 0.05, Color("#1A1A1A"), false, 8)
	for wx in [-0.06, 0.02, 0.07]:
		for s in [-0.04, 0.04]:
			b.disc(p + Vector3(wx, 0.025, s), 0.022, 0.008, 0.0, TOY_RED.darkened(0.2))
	b.box(p + Vector3(0.11, 0.1, 0), Vector3(0.01, 0.03, 0.03), BO.BRASS, 0.0, false)       # the winding key


## HS-NURS-TOWER: the low shelf by the north wall (the spec's «подоконник-полка»; there is no window on that wall)
## with the tower of four cubes (their signs — the owl's base, values layer on nurs_tower_1 top … _4).
func _tower() -> void:
	var p := Vector3(TOWER.x, F2, N_Z0 + 0.2)
	_obj("nurs_shelf")
	b.box(p + Vector3(0, TOWER.y * 0.5 - 0.03, 0), Vector3(1.3, TOWER.y - 0.06, 0.36), Color("#8A7A5A"))
	b.box(p + Vector3(0, TOWER.y - 0.02, 0.01), Vector3(1.36, 0.04, 0.4), Color("#9A8A6A"), 0.0, false)
	_obj("nurs_tower")
	for k in 4:
		var c := Vector3(TOWER.x, F2 + TOWER.y + 0.04 + k * 0.08, TOWER.z)
		b.box(c, Vector3(0.078, 0.078, 0.078), Color("#D8C8A0"), 6.0 * (k % 2), false)
		b.anchor("nurs_tower_%d" % (4 - k), c + Vector3(0, 0, 0.042), ["VP-NURS-1"], 0.035)
	_obj("")
	b.anchor("HS-NURS-TOWER", Vector3(TOWER.x, F2 + TOWER.y + 0.16, TOWER.z), ["VP-NURS-1"], _r_at(NURS_VP, Vector3(TOWER.x, 0, TOWER.z), 14.0))


## HS-NURS-FRIEZE: Tarn's rose of signs painted on the wall (8.2; −77.9), centre 1.6, ⌀ 1.0: a dial ring, the eight
## places on their sides (N up, E right), each with its coloured dot (signs.yaml colours); the signs and their numbers
## are drawn by the engine on nurs_rose_<sign>.
func _rose() -> void:
	var c := Vector3(ROSE.x, F2 + ROSE.y, N_Z0 + 0.016)
	_obj("nurs_rose")
	b.disc(c, 0.5, 0.006, 180.0, Color("#C8B48A"))
	b.disc(c + Vector3(0, 0, 0.004), 0.47, 0.004, 180.0, Color("#8A6E44"))
	b.disc(c + Vector3(0, 0, 0.006), 0.44, 0.004, 180.0, Color("#D8C8A0"))
	b.disc(c + Vector3(0, 0, 0.008), 0.09, 0.004, 180.0, Color("#8A6E44"))
	for s in SIGNS:
		var a := deg_to_rad(float(s[2]))
		var dir := Vector3(sin(a), cos(a), 0)
		b.obox(c + dir * 0.17 + Vector3(0, 0, 0.009), Vector3(0.012, 0.16, 0.002), Basis(Vector3.FORWARD, -a), _mat(Color("#8A6E44")))
		b.disc(c + dir * 0.4 + Vector3(0, 0, 0.01), 0.032, 0.004, 180.0, Color(str(s[1])))
		b.anchor("nurs_rose_%s" % s[0], c + dir * 0.3 + Vector3(0, 0, 0.012), ["VP-NURS-1"], 0.05)
	_obj("")
	b.anchor("HS-NURS-FRIEZE", c + Vector3(0, 0, 0.02), ["VP-NURS-1"], _r_at(NURS_VP, c, 16.0))


## Life (5.1, no touch): the crib and the little armchair under dust covers, the rocking horse, the shelf of dolls and
## Tarn's automata (a bird in a cage, a drummer — no coloured hammers), a dried posy; faded blue and ochre.
func _nursery_life() -> void:
	_obj("nurs_life")
	var cr := Vector3(5.5, F2, -76.7)                                  # the crib under its sheet
	b.box(cr + Vector3(0, 0.45, 0), Vector3(0.75, 0.9, 1.3), SHEET)
	b.box(cr + Vector3(0.38, 0.35, 0), Vector3(0.02, 0.7, 1.32), SHEET.darkened(0.08), 0.0, false)
	var ac := Vector3(7.5, F2, -72.95)                                 # the little armchair under its cover
	b.box(ac + Vector3(0, 0.22, 0), Vector3(0.6, 0.44, 0.55), SHEET)
	b.box(ac + Vector3(0, 0.55, 0.22), Vector3(0.6, 0.4, 0.12), SHEET.darkened(0.05))
	var rh := Vector3(6.2, F2, -74.0)                                  # the rocking horse
	for s in [-0.12, 0.12]:
		var rk: MeshInstance3D = b.torus_at(rh + Vector3(0, 0.6, s), 0.012, 0.62, _mat(OAK))
		rk.rotation_degrees = Vector3(90, 0, 0)
		rk.scale = Vector3(1.0, 1.0, 0.6)
	b.ellipsoid(rh + Vector3(0, 0.45, 0), Vector3(0.32, 0.13, 0.1), Color("#C8B8A0"))
	b.ellipsoid(rh + Vector3(-0.3, 0.62, 0), Vector3(0.08, 0.14, 0.07), Color("#C8B8A0"))
	b.box(rh + Vector3(-0.22, 0.62, 0), Vector3(0.12, 0.18, 0.03), Color("#5A3A2A"), 0.0, false)          # mane
	var sh := Vector3(N_X0 + 0.15, F2 + 1.55, -76.4)                   # the shelf of dolls and automata (west wall)
	b.box(sh, Vector3(0.28, 0.03, 1.6), OAK)
	for k in 3:
		var d := sh + Vector3(0.02, 0.13, -0.6 + k * 0.4)
		b.ellipsoid(d, Vector3(0.05, 0.1, 0.05), [Color("#C8A08A"), Color("#8A9AAA"), Color("#B8A890")][k])
		b.ellipsoid(d + Vector3(0, 0.13, 0), Vector3(0.04, 0.04, 0.04), Color("#E0C8B0"))
	var cg := sh + Vector3(0.02, 0.015, 0.55)                          # the bird in a brass cage
	b.cyl(cg, 0.08, 0.02, BO.BRASS, false, 12)
	for k in 8:
		var a := TAU * k / 8.0
		b.capsule(cg + Vector3(cos(a) * 0.075, 0.02, sin(a) * 0.075), cg + Vector3(cos(a) * 0.04, 0.24, sin(a) * 0.04), 0.003, _brass())
	b.ellipsoid(cg + Vector3(0, 0.1, 0), Vector3(0.025, 0.02, 0.035), Color("#8A7A5A"))
	var dr := sh + Vector3(0.02, 0.015, -0.2)                          # the drummer (plain drum, no coloured hammers)
	b.cyl(dr, 0.05, 0.06, Color("#8A8070"), false, 12)
	b.ellipsoid(dr + Vector3(0, 0.15, 0), Vector3(0.035, 0.08, 0.035), Color("#5A4A3A"))
	var ps := sh + Vector3(0.02, 0.015, 0.75)                          # the dried posy in a cup
	b.cyl(ps, 0.03, 0.06, Color("#B8B0A0"), false, 10)
	for k in 5:
		b.capsule(ps + Vector3(0, 0.05, 0), ps + Vector3(cos(k * 1.3) * 0.05, 0.16, sin(k * 1.3) * 0.05), 0.003, _mat(Color("#7A6A4A")))
	_obj("")


# ================================================================== A2: the boudoir

func _boudoir() -> void:
	b._room("boud")
	b._floor2(9.0, 17.0, -72.0, -65.0, B_FLOOR)
	b.box(Vector3(13.0, BOUD_CEIL - 0.03, -68.5), Vector3(8.0, 0.06, 7.0), CREAM.darkened(0.15), 0.0, false)
	b._faces([
		["z", -72.0, 9.0, 17.0, 1, true],
		["z", -65.0, 9.0, 17.0, -1],
		["x", 9.0, -72.0, -65.0, 1, true],
		["x", 17.0, -72.0, -65.0, -1, true],
	], CREAM, F2, BOUD_CEIL, CREAM.darkened(0.25), 0.9)
	b.box(Vector3(12.8, F2 + 0.02, -68.6), Vector3(4.2, 0.012, 3.2), Color("#5A4A44"), 0.0, false)        # the rug
	_window_curtain()
	_p29_boudoir()
	_ver_door()
	_secretaire()
	_vanity()
	_boudoir_life()
	# light: the sconce by the vanity, the desk lamp on the secretaire, a low warm fill (Clara turned them on)
	b._omni(Vector3(16.25, F2 + 1.8, -66.85), LAMP_WARM, 0.7, 5.0, false)
	b._omni(Vector3(15.9, F2 + 1.85, -69.8), LAMP_WARM, 0.8, 5.5, false)
	b._omni(Vector3(12.6, F2 + 2.3, -68.5), Color("#E8D0B0"), 0.3, 8.0, false)
	b._geo = b._geo_root


## The west window (x 9, z −67.83, centre 5.8) behind the drawn curtain — the same opening as the zone 1 column.
func _window_curtain() -> void:
	var x := B_X0 + 0.08
	_obj("boud_curtain")
	_drape("x", x, B_WIN_Z - 0.85, B_WIN_Z + 0.85, F2 + 0.5, F2 + 2.85, CURTAIN, 1.0)
	b.box(Vector3(x + 0.02, F2 + 2.9, B_WIN_Z), Vector3(0.03, 0.03, 2.0), BO.BRASS, 0.0, false)
	_obj("")


## П29 from the boudoir: open (the player came through it), the leaf swung into the room on its west hinge; on this
## face the brass handle and the bolt in the frame; through the doorway the nursery under the lantern.
func _p29_boudoir() -> void:
	_casing2("z", -72.0 + 0.025, P29.x, P29_W, P29_H, BO.WALNUT.darkened(0.2))
	_obj("boud_p29")
	var hinge := Vector3(P29.x - P29_W * 0.5 + 0.02, F2, -72.0 + 0.03)
	var leaf := _leaf(hinge, Vector3(1, 0, 0), Vector3(0, 0, 1), 100.0, P29_W - 0.04, P29_H - 0.02, BO.WALNUT)
	var dir: Vector3 = leaf.get_meta("dir")
	var nrm: Vector3 = leaf.get_meta("normal")
	b.box(hinge + dir * 0.75 + Vector3(0, 1.0, 0) - nrm * 0.045, Vector3(0.03, 0.03, 0.03), BO.BRASS, 0.0, false)   # handle
	b.box(Vector3(P29.x + P29_W * 0.5 + 0.08, F2 + 1.0, -72.0 + 0.05), Vector3(0.05, 0.16, 0.04), BO.BRASS, 0.0, false)   # the bolt
	b.box(Vector3(P29.x + P29_W * 0.5 + 0.08, F2 + 0.15, -72.0 + 0.05), Vector3(0.02, 0.3, 0.02), BO.BRASS.darkened(0.2), 0.0, false)   # its rod
	_obj("")


## Veronica's door on the south wall (15.0; −65.0): closed, locked (DLG-BOUD-030), brass knob and keyhole plate.
func _ver_door() -> void:
	var z := B_Z1 - 0.03
	_casing2("z", B_Z1 - 0.012, VER_DOOR.x, 0.9, P29_H, BO.WALNUT.darkened(0.2))
	_obj("boud_verdoor")
	b.box(Vector3(VER_DOOR.x, F2 + P29_H * 0.5, z), Vector3(0.9, P29_H, 0.05), BO.WALNUT, 0.0, false)
	for k in 2:
		b.box(Vector3(VER_DOOR.x, F2 + 0.55 + k * 0.95, z - 0.03), Vector3(0.66, 0.7, 0.01), BO.WALNUT.darkened(0.12), 0.0, false)
	b.box(Vector3(VER_DOOR.x - 0.35, F2 + 1.0, z - 0.05), Vector3(0.05, 0.05, 0.04), BO.BRASS, 0.0, false)
	b.box(Vector3(VER_DOOR.x - 0.35, F2 + 0.92, z - 0.035), Vector3(0.05, 0.1, 0.01), BO.BRASS.darkened(0.1), 0.0, false)
	_obj("")
	b.anchor("HS-BOUD-VERDOOR", Vector3(VER_DOOR.x, F2 + 1.05, z - 0.05), ["VP-BOUD-1"], 0.5)


## HS-BOUD-SECRETAIRE (6.4): satinwood fall-front secretaire at the east wall (front x 16.15, z −70…−69): the cabinet,
## the fall-front closed, over it the row of small drawers (count by level — values on boud_drawer_1…7) and the inlay
## band of the vine (its flowers by level on boud_flower_1…7; the 8-petal decoy of hard on the south side,
## boud_decoy_flower), the cornice, the desk lamp on top. Lowered board: state secretaire_board (the tray-balance on its
## axle, the pens on the board — boud_pen_1…6, boud_counterweight), secretaire_lock (the tray lifted: the calendar lock
## — boud_lock_day / _month — and the card and the orange flower in the tray, boud_card); secretaire_open — the patch.
func _secretaire() -> void:
	var fx := SEC.x - 0.25            # the front
	var c := Vector3(SEC.x, F2, SEC.y)
	_obj("boud_secretaire")
	b.box(c + Vector3(0, 0.36, 0), Vector3(0.5, 0.72, 1.0), SATIN)
	for s in [-0.25, 0.25]:
		b.box(Vector3(fx - 0.006, F2 + 0.37, SEC.y + s), Vector3(0.01, 0.6, 0.44), SATIN.darkened(0.15), 0.0, false)
	b.box(c + Vector3(0.05, 1.2, 0), Vector3(0.4, 0.96, 1.0), SATIN)                                      # the upper body
	var closed := _hide_node(["state:secretaire_board", "state:secretaire_lock", "state:secretaire_open"])
	var pv := _with(closed)
	_obj("boud_fallfront")
	b.box(Vector3(fx + 0.11, F2 + 0.97, SEC.y), Vector3(0.02, 0.48, 0.98), SATIN.lightened(0.08), 0.0, false)
	b._geo = pv
	_obj("boud_drawers")
	b.box(Vector3(fx + 0.1, F2 + 1.3, SEC.y), Vector3(0.02, 0.12, 0.98), SATIN.darkened(0.1), 0.0, false)
	for k in 7:
		var z := SEC.y - 0.42 + k * 0.14
		b.anchor("boud_drawer_%d" % (k + 1), Vector3(fx + 0.085, F2 + 1.3, z), ["VP-BOUD-1"], 0.05)
		b.anchor("boud_flower_%d" % (k + 1), Vector3(fx + 0.085, F2 + 1.46, z), ["VP-BOUD-1"], 0.05)
	_obj("boud_inlay")
	b.box(Vector3(fx + 0.1, F2 + 1.46, SEC.y), Vector3(0.02, 0.17, 0.98), Color("#C8A878"), 0.0, false)
	for k in 14:                                                             # the vine: a wavy dark line
		var z := SEC.y - 0.46 + k * 0.07
		b.box(Vector3(fx + 0.088, F2 + 1.46 + 0.03 * sin(k * 1.4), z), Vector3(0.004, 0.012, 0.07), Color("#5A3A22"), 0.0, false)
	b.box(c + Vector3(-0.02, 1.64, 0), Vector3(0.5, 0.06, 1.06), SATIN.darkened(0.2), 0.0, false)        # the cornice
	b.anchor("boud_decoy_flower", Vector3(SEC.x, F2 + 1.46, SEC.y + 0.505), ["VP-BOUD-1"], 0.05)
	_obj("boud_lamp")
	var lp := Vector3(SEC.x, F2 + 1.67, SEC.y - 0.3)
	b.cyl(lp, 0.06, 0.02, BO.BRASS, false, 12)
	b.cyl(lp + Vector3(0, 0.02, 0), 0.01, 0.26, BO.BRASS, false, 8)
	var shade: MeshInstance3D = b.cyl(lp + Vector3(0, 0.22, 0), 0.13, 0.12, Color("#E8C890"), false, 14, 0.07)
	shade.material_override = _mat(Color("#E8C890"), 0.9)
	_obj("")
	b.anchor("HS-BOUD-SECRETAIRE", Vector3(fx, F2 + 1.15, SEC.y), ["VP-BOUD-1"], _r_at(BOUD_VP, c, 24.0))
	# the lowered board and what it shows (close-up states and the solved state)
	var open := _show_node(["state:secretaire_board", "state:secretaire_lock", "state:secretaire_open"])
	pv = _with(open)
	_obj("boud_board")
	b.box(Vector3(fx - 0.2, F2 + 0.74, SEC.y), Vector3(0.44, 0.025, 0.98), SATIN.lightened(0.08), 0.0, false)
	b.box(Vector3(fx - 0.2, F2 + 0.755, SEC.y), Vector3(0.4, 0.006, 0.9), Color("#3A4A3A"), 0.0, false)   # baize
	b.box(Vector3(fx + 0.12, F2 + 0.97, SEC.y), Vector3(0.02, 0.46, 0.96), Color("#2A1E14"), 0.0, false)  # the dark inside
	for k in 5:                                                              # pigeonholes at the back
		b.box(Vector3(fx + 0.2, F2 + 1.08, SEC.y - 0.4 + k * 0.2), Vector3(0.12, 0.24, 0.012), SATIN.darkened(0.1), 0.0, false)
	for k in 6:
		b.anchor("boud_pen_%d" % (k + 1), Vector3(fx - 0.3, F2 + 0.765, SEC.y - 0.38 + k * 0.15), ["VP-BOUD-1"], 0.04)
	b._geo = pv
	var tray := _show_node(["state:secretaire_board"], open)
	pv = _with(tray)
	_obj("boud_tray")
	_tray(Vector3(fx + 0.02, F2 + 0.84, SEC.y), false)
	b._geo = pv
	var lock := _show_node(["state:secretaire_lock", "state:secretaire_open"], open)
	pv = _with(lock)
	_obj("boud_lock")
	var lk := Vector3(fx + 0.1, F2 + 0.86, SEC.y)
	b.box(lk, Vector3(0.012, 0.12, 0.3), BO.BRASS, 0.0, false)
	for s in [-0.07, 0.07]:
		b.disc(lk + Vector3(-0.012, 0, s), 0.045, 0.012, 270.0, BO.BRASS.lightened(0.15))
	b.anchor("boud_lock_day", lk + Vector3(-0.02, 0, -0.07), ["VP-BOUD-1"], 0.04)
	b.anchor("boud_lock_month", lk + Vector3(-0.02, 0, 0.07), ["VP-BOUD-1"], 0.04)
	_obj("boud_tray")
	_tray(Vector3(fx - 0.22, F2 + 0.77, SEC.y + 0.25), true)
	b._geo = pv
	if _want_patch("secretaire_open"):
		var pn: Node3D = b.patch_begin("secretaire_open", ["VP-BOUD-1"], ["cu_boud_secretaire"])
		_obj("boud_secret")
		b.box(Vector3(fx + 0.08, F2 + 1.13, SEC.y + 0.3), Vector3(0.1, 0.12, 0.2), Color("#0E0A08"), 0.0, false)   # the compartment
		b.obox(Vector3(fx - 0.02, F2 + 1.13, SEC.y + 0.4), Vector3(0.12, 0.12, 0.01), Basis(), _mat(SATIN))         # its little door
		_obj("")
		b.patch_end()
		pn.set_meta("show_for", ["state:secretaire_open"])


## The tray-balance: the beam on its pivot, the counterweight on the left (boud_counterweight — its grams by level),
## the groove for the pens on the right; `with_card` — lifted off and laid on the board with the card and the dried
## orange flower in it (boud_card).
func _tray(p: Vector3, with_card: bool) -> void:
	b.box(p, Vector3(0.12, 0.012, 0.6), BO.BRASS.darkened(0.1), 0.0, false)
	if not with_card:
		b.box(p + Vector3(0, -0.05, 0), Vector3(0.03, 0.09, 0.03), BO.BRASS.darkened(0.2), 0.0, false)        # the pivot
		b.cyl(p + Vector3(0, 0.006, -0.22), 0.035, 0.06, BO.BRASS, false, 14)                                  # counterweight
		b.anchor("boud_counterweight", p + Vector3(-0.04, 0.04, -0.22), ["VP-BOUD-1"], 0.04)
		b.box(p + Vector3(0, 0.012, 0.15), Vector3(0.05, 0.012, 0.26), Color("#2A2018"), 0.0, false)          # the groove
	else:
		b.box(p + Vector3(0, 0.009, -0.08), Vector3(0.05, 0.003, 0.09), PAPER, 0.0, false)                    # the card
		b.anchor("boud_card", p + Vector3(0, 0.012, -0.08), ["VP-BOUD-1"], 0.04)
		b.ellipsoid(p + Vector3(0, 0.012, 0.12), Vector3(0.02, 0.006, 0.02), Color("#E8DCC0"))                 # the flower


## The vanity at the east wall (z −66.6…−65.4): mirror, the sconce, the pearl string, scent bottles, the ballerina box
## (HS-BOUD-BOX) — closed; its lid open with the dancer for the close-up (state ballerina_lid) and ballerina_open.
func _vanity() -> void:
	var c := Vector3(VANITY.x, F2, VANITY.y)
	_obj("boud_vanity")
	b.box(c + Vector3(0, 0.37, 0), Vector3(0.48, 0.74, 1.2), SATIN.darkened(0.05))
	b.box(Vector3(B_X1 - 0.035, F2 + 1.45, VANITY.y), Vector3(0.02, 0.7, 0.6), Color("#A8B0B4"), 0.0, false)   # the mirror
	b.box(Vector3(B_X1 - 0.015, F2 + 1.45, VANITY.y), Vector3(0.02, 0.76, 0.66), BO.BRASS.darkened(0.3), 0.0, false)
	_obj("boud_sconce")
	var sc := Vector3(B_X1 - 0.05, F2 + 1.75, VANITY.y - 0.85)
	b.box(sc, Vector3(0.04, 0.16, 0.08), BO.BRASS, 0.0, false)
	var sh: MeshInstance3D = b.cyl(sc + Vector3(-0.1, 0.02, 0), 0.07, 0.1, Color("#F0D8A8"), false, 12, 0.04)
	sh.material_override = _mat(Color("#F0D8A8"), 1.0)
	_obj("boud_pearls")
	for k in 12:
		var a := TAU * k / 12.0
		b.ellipsoid(c + Vector3(-0.05 + cos(a) * 0.06, 0.75, 0.3 + sin(a) * 0.09), Vector3(0.008, 0.008, 0.008), Color("#F0ECE0"))
	for k in 3:
		b.cyl(c + Vector3(0.1, 0.74, -0.4 + k * 0.07), 0.02, 0.07 + k * 0.02, Color("#B8C8C8"), false, 10)
	_obj("boud_box")
	var bx := c + Vector3(-0.08, 0.74, 0.0)
	b.box(bx + Vector3(0, 0.04, 0), Vector3(0.14, 0.08, 0.2), Color("#E0D0D8"), 0.0, false)
	var shut := _hide_node(["state:ballerina_lid", "state:ballerina_open"])
	var pv := _with(shut)
	b.box(bx + Vector3(0, 0.088, 0), Vector3(0.15, 0.016, 0.21), Color("#C8B0C0"), 0.0, false)
	b._geo = pv
	var lid := _show_node(["state:ballerina_lid", "state:ballerina_open"])
	pv = _with(lid)
	b.obox(bx + Vector3(0.075, 0.18, 0), Vector3(0.016, 0.2, 0.21), Basis(Vector3.FORWARD, deg_to_rad(-8.0)), _mat(Color("#C8B0C0")))
	b.box(bx + Vector3(0.066, 0.18, 0), Vector3(0.004, 0.18, 0.19), Color("#F0E8DC"), 0.0, false)          # the lid's inside
	for k in 5:                                                               # the drawings round from the key mark
		var a := TAU * k / 5.0
		b.anchor("boud_pose_%d" % (k + 1), bx + Vector3(0.06, 0.18 + cos(a) * 0.06, sin(a) * 0.06), ["VP-BOUD-1"], 0.02)
	b.box(bx + Vector3(0.062, 0.26, 0), Vector3(0.003, 0.012, 0.012), BO.BRASS, 0.0, false)                 # the key mark
	b.cyl(bx + Vector3(0, 0.08, 0), 0.003, 0.03, BO.BRASS, false, 6)                                       # the pin
	b.capsule(bx + Vector3(0, 0.11, 0), bx + Vector3(0, 0.15, 0), 0.006, _mat(Color("#F0D8D8")))          # the dancer
	b.cyl(bx + Vector3(0, 0.115, 0), 0.02, 0.01, Color("#F0E0E8"), false, 10, 0.008)
	b.ellipsoid(bx + Vector3(0, 0.162, 0), Vector3(0.006, 0.006, 0.006), Color("#E0C0A8"))
	b._geo = pv
	_obj("")
	b.anchor("HS-BOUD-BOX", bx + Vector3(0, 0.08, 0), ["VP-BOUD-1"], _r_at(BOUD_VP, bx, 14.0))
	if _want_patch("ballerina_open"):
		var pn: Node3D = b.patch_begin("ballerina_open", ["VP-BOUD-1"], ["cu_boud_ballerina"])
		b.box(bx + Vector3(-0.09, 0.012, 0), Vector3(0.12, 0.02, 0.18), Color("#E0D0D8"), 0.0, false)          # the false bottom out
		b.box(bx + Vector3(-0.09, 0.025, 0), Vector3(0.08, 0.004, 0.12), PAPER, 0.0, false)                  # the letter
		b.patch_end()
		pn.set_meta("show_for", ["state:ballerina_open"])


## Life (5.2): the graphite velvet armchair, the side table with factory folders (numbers only), plain pens, the vase
## with rowan branches — berry clusters and leaves, no flowers (v0.2, 5.5: in the boudoir petals are counted only on the
## secretaire's inlay), a low bookcase of ledgers without lettering.
func _boudoir_life() -> void:
	_obj("boud_life")
	var ac := Vector3(10.5, F2, -70.4)
	b.box(ac + Vector3(0, 0.22, 0), Vector3(0.75, 0.44, 0.75), VELVET)
	b.obox(ac + Vector3(-0.25, 0.65, -0.25), Vector3(0.7, 0.55, 0.14), Basis(Vector3.UP, deg_to_rad(45.0)), _mat(VELVET))
	var st := Vector3(11.35, F2, -71.25)
	b.cyl(st, 0.25, 0.62, OAK, true, 14)
	for k in 3:
		b.box(st + Vector3(-0.05, 0.64 + k * 0.025, 0.02 * k), Vector3(0.22, 0.022, 0.3), [Color("#8A7A5A"), Color("#6A7A8A"), Color("#8A6A5A")][k], 7.0 * k, false)
	for k in 2:
		b.capsule(st + Vector3(0.1, 0.645, -0.1 + k * 0.05), st + Vector3(0.24, 0.645, -0.12 + k * 0.05), 0.006, _mat(Color("#1A1A1A")))
	var vs := Vector3(11.4, F2 + 0.62, -71.05)
	b.cyl(vs + Vector3(0.0, 0.0, 0.25), 0.05, 0.2, Color("#B8C0C8"), false, 12)
	var twig := _mat(Color("#5A4232"))
	var leaf := Color("#5E7A3A")
	var berry := Color("#C8401E")
	for k in 4:                                                             # four branches, splayed
		var a := TAU * k / 4.0 + 0.4
		var tip := vs + Vector3(cos(a) * 0.16, 0.42 + 0.04 * (k % 2), 0.25 + sin(a) * 0.16)
		var root := vs + Vector3(0, 0.15, 0.25)
		b.capsule(root, tip, 0.005, twig)
		for j in 3:                                                         # leaves (pinnate, as flat sprigs) along it
			var q := root.lerp(tip, 0.45 + j * 0.2)
			var lf: MeshInstance3D = b.ellipsoid(q + Vector3(sin(a) * 0.03, -0.01, -cos(a) * 0.03), Vector3(0.035, 0.006, 0.014), leaf)
			lf.rotation_degrees = Vector3(0, -rad_to_deg(a), 20.0)
		var bc0 := tip + Vector3(0, -0.035, 0)                               # the berry cluster hanging at the tip
		for m in 7:
			var o := Vector3(cos(m * 2.4) * 0.018, -0.008 * (m % 3), sin(m * 2.4) * 0.018)
			b.ellipsoid(bc0 + o, Vector3(0.009, 0.009, 0.009), berry)
	var bc := Vector3(B_X0 + 0.2, F2, -70.9)                                # the low bookcase by the west wall
	b.box(bc + Vector3(0, 0.45, 0), Vector3(0.36, 0.9, 1.4), OAK)
	for k in 14:
		b.box(bc + Vector3(0.17, 0.25, -0.62 + k * 0.09), Vector3(0.02, 0.32, 0.07), [Color("#4A3A3A"), Color("#3A4A4A")][k % 2], 0.0, false)
	_obj("")


# ================================================================== A3: viewpoints, transitions, the map

func _viewpoints() -> void:
	b.vp("VP-NURS-1", NURS_VP.x, NURS_VP.y, 62.0, true, F2)
	var m: Node3D = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["nurs", "gal", "shell"])
	m.set_meta("exposure", 0.8)
	m.set_meta("panorama", "pan_nurs_1_lantern")
	m.set_meta("light", "lantern")
	b.vp("VP-BOUD-1", BOUD_VP.x, BOUD_VP.y, 74.0, true, F2)
	m = b._vps.get_child(b._vps.get_child_count() - 1)
	m.set_meta("rooms", ["boud", "nurs", "shell"])
	m.set_meta("exposure", 0.95)
	m.set_meta("panorama", "pan_boud_1_eve")
	m.set_meta("light", "evening")
	_mark("VP-NURS-1", NURS_VP, "VP-GAL-1", GAL_DOOR, F2)
	_mark("VP-GAL-1", Vector2(-0.6, -78.6), "VP-NURS-1", GAL_DOOR, F2)
	_mark("VP-NURS-1", NURS_VP, "VP-BOUD-1", P29, F2)
	_mark("VP-BOUD-1", BOUD_VP, "VP-NURS-1", P29, F2)


## The floor-2 sheet (spec 4.3): the boudoir and the hatched piece of the wing south of it (Veronica's bedroom and the
## rest are not built; the wing's staircase is not shown), П29 and Veronica's door, the windows; overlays — the nursery
## after GT-NURS, the boudoir after GT-P29 (tools/pano_bake.py; the gates' flags are not checked by data_build).
## name_key null: the sheet's rooms are not labelled (map_view.gd) and room.boudoir comes with the zone 9 texts.
func _plan9() -> void:
	var plan: Dictionary = b.get_meta("floorplan_f2", {})
	if plan.is_empty():
		return
	plan["rooms"].append({"id": "boudoir", "name_key": null, "state": "closed", "poly": [[9.0, -72.0], [17.0, -72.0], [17.0, -65.0], [9.0, -65.0]]})
	plan["rooms"].append({"id": "wing9", "name_key": null, "state": "closed", "poly": [[9.0, -65.0], [17.0, -65.0], [17.0, -61.0], [9.0, -61.0]]})
	plan["doors"].append({"ax": "z", "at": -72.0, "c": P29.x, "w": P29_W, "kind": "key", "a": "nurs", "b": "boudoir"})
	plan["doors"].append({"ax": "z", "at": -65.0, "c": VER_DOOR.x, "w": 0.9, "kind": "boundary", "a": "boudoir", "b": "wing9"})
	plan["windows"].append({"ax": "x", "at": 9.0, "c": B_WIN_Z, "w": 1.0, "room": "boudoir"})
	for wx: float in NURS_WINDOWS:
		plan["windows"].append({"ax": "z", "at": -72.0, "c": wx, "w": 1.0, "room": "nurs"})
	var ovs: Array = plan.get("overlays", [])
	ovs.append({"room": "nurs", "image": "map_floor2_nurs_open", "when": "gate.GT-NURS"})
	ovs.append({"room": "boudoir", "image": "map_floor2_boud_open", "when": "gate.GT-P29"})
	plan["overlays"] = ovs
	b.set_meta("floorplan_f2", plan)


# ================================================================== A5: the old points (5.3)

func _old_points() -> void:
	# --- VP-GAL-1: the strip of light under Ida's door (until EV-LANTERN); the nursery door wide open with the
	# lantern's glow inside (after the first visit)
	b._room("gal")
	if _want_patch("ida_light_strip"):
		b.patch_begin("ida_light_strip", ["VP-GAL-1"], [])
		b.box(Vector3(4.5 - TI * 0.5 - 0.1, F2 + 0.026, -83.0), Vector3(0.1, 0.008, 0.9), LAMP_WARM, 0.0, false, 2.4)
		b.box(Vector3(4.5 - TI * 0.5 - 0.3, F2 + 0.023, -83.0), Vector3(0.36, 0.004, 0.9), LAMP_WARM.darkened(0.3), 0.0, false, 0.6)
		b.patch_end()
	if _want_patch("nursdoor_open"):
		b.patch_begin("nursdoor_open", ["VP-GAL-1"], ["cu_gal_nursdoor"], ["nurs"])
		b.patch_end()
	# --- VP-HALL-1: the clock at eleven (EV-NIGHT2-CALL; values: EV-NIGHT2-CALL.clock — programmer 1)
	var hall: Node3D = b._room("hall")
	var before: Node = hall.find_child("before_clock_18_clock_19", false, false)
	if before:
		_add_list_meta(before, "hide_for", ["state:clock_23"])
	if _want_patch("clock_23"):
		var ck := Vector3(0, F, -81.25)
		b.patch_begin("clock_23", ["VP-HALL-1"], ["cu_hall_clock"])
		for hand in [[330.0, 0.11, 0.022], [0.0, 0.17, 0.014]]:
			var ha := deg_to_rad(float(hand[0]))
			var hl := float(hand[1])
			b.obox(ck + Vector3(sin(ha) * hl * 0.5, 1.98 + cos(ha) * hl * 0.5, 0.242), Vector3(float(hand[2]), hl, 0.005),
				Basis(Vector3.FORWARD, -ha), _mat(BO.INK))
		b.patch_end()
	b._geo = b._geo_root


# ================================================================== people (sprites: render_people.gd)

func _figure(sprite: String, fig_id: String, pos: Vector3, heading: float, anchor: String, vps: Array, tap: bool = true) -> Node3D:
	var fig: Node3D = b.person(fig_id, pos, heading)
	fig.name = sprite
	fig.set_meta("sprite", sprite)
	fig.set_meta("figure", fig_id)
	fig.set_meta("anchor", anchor)
	fig.set_meta("vps", vps)
	fig.set_meta("tap", tap)
	b.anchor(anchor, pos + Vector3(0, 0.85, 0), vps, 0.85)
	return fig


## Ida standing (bible 4: small, short dark hair, cardigan, midi skirt, round collar, dust sleeves, the brooch), the
## lit lantern held out in her right hand.
func _ida_standing(fig: Node3D, lantern: bool) -> void:
	var skin := _mat(Color("#E2C4AC"))
	var hair := _mat(Color("#2A2220"))
	var cardigan := _mat(Color("#6A5A48"))
	var skirt := _mat(Color("#3A3E4A"))
	b._part_capsule(fig, Vector3(-0.07, 0.05, 0), Vector3(-0.07, 0.42, 0), 0.045, _mat(Color("#2A2624")))
	b._part_capsule(fig, Vector3(0.07, 0.05, 0), Vector3(0.07, 0.42, 0), 0.045, _mat(Color("#2A2624")))
	b._part_cone(fig, Vector3(0, 0.36, 0), 0.24, 0.15, 0.56, skirt)
	b._part_capsule(fig, Vector3(0, 0.92, 0), Vector3(0, 1.24, 0), 0.155, cardigan)
	b._part_box(fig, Vector3(0, 1.27, -0.13), Vector3(0.11, 0.05, 0.03), _mat(BO.IVORY), 0.0)
	b._part_sphere(fig, Vector3(0.07, 1.16, -0.15), Vector3(0.018, 0.018, 0.008), _brass())
	b._part_capsule(fig, Vector3(-0.19, 1.24, 0), Vector3(-0.21, 0.92, -0.02), 0.05, cardigan)
	b._part_capsule(fig, Vector3(0.19, 1.24, 0), Vector3(0.24, 1.0, -0.18), 0.05, cardigan)
	b._part_capsule(fig, Vector3(0.24, 1.0, -0.18), Vector3(0.24, 0.98, -0.3), 0.042, _mat(Color("#C9C4B6")))
	b._part_sphere(fig, Vector3(0, 1.42, 0), Vector3(0.095, 0.115, 0.095), skin)
	b._part_sphere(fig, Vector3(0, 1.47, 0.015), Vector3(0.105, 0.08, 0.105), hair)
	b._part_sphere(fig, Vector3(0, 1.41, 0.04), Vector3(0.1, 0.07, 0.08), hair)
	if lantern:
		var lp := Vector3(0.24, 0.82, -0.32)
		var tin := _mat(Color("#7A7A70"))
		b._part_capsule(fig, lp + Vector3(0, 0.16, 0), Vector3(0.24, 0.97, -0.31), 0.004, tin)       # the bail in the hand
		b._part_cone(fig, lp + Vector3(0, -0.12, 0), 0.07, 0.07, 0.05, tin)
		b._part_sphere(fig, lp, Vector3(0.055, 0.08, 0.055), b._mat2(Color("#FFD890"), 0.05, 0.9, 2.2, 0.85))
		b._part_cone(fig, lp + Vector3(0, 0.08, 0), 0.06, 0.03, 0.06, tin)


## Veronica in the evening (supper colours: dark wine dress, hair up), standing or seated in the armchair (the chair
## is part of the sprite — the painted drawing room has no second chair there).
func _veronica(fig: Node3D, seated: bool) -> void:
	var dress := _mat(Color("#5A2430"))
	var skin := _mat(Color("#E3C6AE"))
	var hair := _mat(Color("#3A2A20"))
	if seated:
		var lc := _mat(Color("#5A3A2A"))
		b._part_box(fig, Vector3(0, 0.22, 0.05), Vector3(0.78, 0.44, 0.76), lc, 0.0)
		b._part_box(fig, Vector3(0, 0.75, 0.37), Vector3(0.78, 0.72, 0.16), lc, -8.0)
		for sx in [-0.37, 0.37]:
			b._part_box(fig, Vector3(sx, 0.56, 0.05), Vector3(0.1, 0.26, 0.72), lc, 0.0)
		for sx in [-0.08, 0.08]:
			b._part_capsule(fig, Vector3(sx, 0.5, 0.05), Vector3(sx, 0.5, -0.3), 0.08, dress)
			b._part_capsule(fig, Vector3(sx, 0.47, -0.32), Vector3(sx, 0.06, -0.36), 0.06, dress)
		b._part_capsule(fig, Vector3(0, 0.62, 0.1), Vector3(0, 1.02, 0.06), 0.15, dress)
		b._part_capsule(fig, Vector3(-0.19, 1.0, 0.06), Vector3(-0.2, 0.7, -0.15), 0.05, dress)
		b._part_capsule(fig, Vector3(0.19, 1.0, 0.06), Vector3(0.2, 0.7, -0.15), 0.05, dress)
		b._part_sphere(fig, Vector3(0, 1.2, 0.03), Vector3(0.095, 0.12, 0.095), skin)
		b._part_sphere(fig, Vector3(0, 1.26, 0.05), Vector3(0.105, 0.075, 0.105), hair)
		b._part_sphere(fig, Vector3(0, 1.28, 0.14), Vector3(0.06, 0.055, 0.06), hair)
	else:
		b._part_cone(fig, Vector3(0, 0.0, 0), 0.3, 0.17, 1.0, dress)
		b._part_capsule(fig, Vector3(0, 1.0, 0), Vector3(0, 1.32, 0), 0.15, dress)
		b._part_capsule(fig, Vector3(-0.2, 1.32, 0), Vector3(-0.24, 0.92, -0.04), 0.05, dress)
		b._part_capsule(fig, Vector3(0.2, 1.32, 0), Vector3(0.24, 0.92, -0.04), 0.05, dress)
		b._part_sphere(fig, Vector3(0, 1.52, 0), Vector3(0.1, 0.125, 0.1), skin)
		b._part_sphere(fig, Vector3(0, 1.58, 0.02), Vector3(0.11, 0.08, 0.11), hair)
		b._part_sphere(fig, Vector3(0, 1.6, 0.11), Vector3(0.065, 0.06, 0.065), hair)


func _people() -> void:
	# GAL-1: Ida on her threshold with the lantern (EV-LANTERN, scene only), turned to the gallery point
	var ida: Node3D = _figure("ida_door_lantern", "fig_ida", Vector3(4.25, F2, -83.0), 228.0, "NPC-GAL-IDA-LANTERN", ["VP-GAL-1"], false)
	_ida_standing(ida, true)
	# LIV-1: Veronica in a second armchair, across the room from the doctor, turned to the fireplace and to him: 3.0 m,
	# ~70° (yaw ~250). Not «by the fireplace» (spec 7.1): every spot by it is taken by the touch zones of LIV-1
	# (the bell cord, the poker, the fireplace) — a sprite there covered HS-LIV-BELLCORD
	var ver: Node3D = _figure("veronica_liv", "fig_veronica_eve", Vector3(-5.6, F, -82.25), 225.0, "NPC-LIV-VERONICA", ["VP-LIV-1"])
	_veronica(ver, true)
	# BOUD-1: Veronica in her doorway (EV-VER-CONF, scene only), ~149°, 3.9 m
	var vb: Node3D = _figure("ver_boud", "fig_veronica_eve", Vector3(VER_DOOR.x, F2, B_Z1 - 0.25), 328.0, "NPC-BOUD-VER", ["VP-BOUD-1"], false)
	_veronica(vb, false)


# ================================================================== close-ups and frames (14.4)

func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String, light: Dictionary = {}) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), light, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("vp", key)


func _closeups() -> void:
	var nr := ["nurs"]
	var warm := {"color": LANTERN_WARM, "energy": 0.5, "angle": 30.0, "ambient": 0.5}
	var ch := Vector3(CHEST.x, F2 + 0.55, CHEST.y - 0.3)
	_cu("cu_nurs_chest", ch + Vector3(0, 0.75, 1.15), ch + Vector3(0, 0.0, 0.0), 40.0, nr, "VP-NURS-1",
		warm.merged({"pos": ch + Vector3(0.4, 1.4, 1.2), "target": ch}))
	var rz := Vector3(ROSE.x, F2 + ROSE.y, N_Z0)
	_cu("cu_nurs_frieze", rz + Vector3(0, 0, 1.55), rz, 40.0, nr, "VP-NURS-1", warm.merged({"pos": rz + Vector3(0.3, 0.6, 1.5), "target": rz}))
	var dw := Vector3(DRAWING.x, F2 + DRAWING.y, N_Z0)
	_cu("cu_nurs_drawing", dw + Vector3(0, 0, 0.75), dw, 34.0, nr, "VP-NURS-1", warm.merged({"pos": dw + Vector3(0.2, 0.5, 0.8), "target": dw}))
	var dh := Vector3(DOLL_C.x, F2 + 1.0, DOLL.y)
	var dl := warm.merged({"pos": dh + Vector3(-1.2, 1.4, 0.4), "target": dh})
	_cu("cu_nurs_dollhouse", dh + Vector3(-1.85, 0.45, 0.0), dh + Vector3(0, -0.05, 0), 46.0, nr, "VP-NURS-1", dl)
	_cu("cu_nurs_dollhouse_open", dh + Vector3(-1.1, 1.05, 0.0), dh + Vector3(0.1, -0.2, 0), 54.0, nr, "state:dollhouse_open", dl)
	_cu("cu_nurs_dollhouse_floor", dh + Vector3(-1.1, 1.05, 0.0), dh + Vector3(0.1, -0.2, 0), 54.0, nr, "state:doll_floor_up", dl)
	var cl := _dp(-9.0, -58.0, -1.0)
	_cu("cu_nurs_dollhouse_cellar", cl + Vector3(-0.15, 0.45, -0.25), cl, 34.0, nr, "state:doll_floor_up", warm.merged({"pos": cl + Vector3(-0.3, 0.8, 0.0), "target": cl}))
	var tr := Vector3(10.1, F2, TRAIN.y - 0.1)
	_cu("cu_nurs_train", tr + Vector3(0, 2.2, 0.05), tr, 52.0, nr, "VP-NURS-1", warm.merged({"pos": tr + Vector3(0, 2.0, 0.3), "target": tr}))
	var br := ["boud"]
	var sc := Vector3(SEC.x - 0.25, F2 + 1.1, SEC.y)
	_cu("cu_boud_secretaire", sc + Vector3(-1.45, 0.15, 0.0), sc, 46.0, br, "VP-BOUD-1")
	var sb := Vector3(SEC.x - 0.3, F2 + 0.82, SEC.y)
	_cu("cu_boud_secretaire_board", sb + Vector3(-0.85, 0.55, 0.0), sb, 46.0, br, "state:secretaire_board")
	_cu("cu_boud_secretaire_lock", sb + Vector3(-0.85, 0.55, 0.0), sb, 46.0, br, "state:secretaire_lock")
	var bx := Vector3(VANITY.x - 0.08, F2 + 0.85, VANITY.y)
	_cu("cu_boud_ballerina", bx + Vector3(-0.55, 0.22, 0.0), bx + Vector3(0.02, 0.02, 0), 36.0, br, "state:ballerina_lid")


## The frames: Ida on her threshold with the lantern (cu_gal_idadoor_lantern, key state:ida_lantern; her door open);
## «Ночь 2» (7.2): night2_gallery — the gallery dark, the moon through the facade windows, Ida's door ajar, no one;
## night2_ida_desk — Ida's desk, the lamp out, nothing under it (frag_on_ida_desk is a layer: off here).
func _frames() -> void:
	var gal: Node3D = b._room("gal")
	var ida_room: Node = b._geo_root.get_node_or_null("Room_ida")
	var keys := ["state:ida_lantern", "state:night2_gallery"]
	for n in _by_obj(gal, "door_ida", []):
		_add_list_meta(n, "hide_for", keys)
	# the zone 6 leaf of Ida's door (open into her room, root at its hinge) — shut for the night frame
	if ida_room:
		for c in ida_room.get_children():
			if c is Node3D and not (c is MeshInstance3D) and _approx((c as Node3D).position, Vector3(4.5 + TI * 0.5, F2, -83.5)):
				_add_list_meta(c, "hide_for", ["state:night2_gallery"])
	var sn := _show_node(["state:ida_lantern"], gal)
	var pv := _with(sn)
	var fig: Node3D = b.person("fig_ida", Vector3(4.25, F2, -83.0), 228.0)
	_ida_standing(fig, true)
	fig.get_parent().remove_child(fig)
	sn.add_child(fig)
	b._omni(Vector3(4.0, F2 + 0.9, -83.3), LANTERN_WARM, 1.4, 4.0, false)
	b._geo = pv
	_cu("cu_gal_idadoor_lantern", Vector3(1.6, F2 + 1.5, -81.2), Vector3(4.3, F2 + 1.05, -83.0), 50.0, ["gal", "ida"], "state:ida_lantern")
	# «Ночь 2»: every light of the gallery, the hall below, Ida's room off; the moon through the three facade windows
	var night := ["state:night2_gallery", "state:night2_ida_desk"]
	for rid in ["gal", "hall", "ida", "jul", "nurs"]:
		var r: Node = b._geo_root.get_node_or_null("Room_" + rid)
		if r == null:
			continue
		for n in _lights_and_lamps(r, []):
			_add_list_meta(n, "hide_for", night)
	var mn := _show_node(["state:night2_gallery"], gal)
	pv = _with(mn)
	for wx in [-2.73, 0.0, 2.73]:
		b._spot(Vector3(wx, F2 + 2.6, -71.0), Vector3(wx + 0.6, F2, -76.2), MOON, 2.2, 22.0, true, 9.0)
	b._omni(Vector3(0.0, F2 + 2.5, -78.0), MOON, 0.25, 9.0, false)
	_obj("night_idadoor")
	_leaf(Vector3(4.5 + TI * 0.5, F2, -83.5), Vector3(0, 0, 1), Vector3(1, 0, 0), 18.0, 0.96, 2.18, BO.WALNUT)
	b.box(Vector3(4.5 + 0.2, F2 + 1.1, -83.0), Vector3(0.06, 2.2, 0.98), Color("#06070A"), 0.0, false)   # the dark beyond
	_obj("")
	b._geo = pv
	var md := _show_node(["state:night2_ida_desk"], ida_room as Node3D if ida_room else gal)
	pv = _with(md)
	b._spot(Vector3(8.1, F2 + 2.4, -83.3), Vector3(12.0, F2 + 0.6, -82.0), MOON, 1.6, 30.0, true, 8.0)
	b._omni(Vector3(12.0, F2 + 2.0, -81.0), MOON, 0.2, 6.0, false)
	b._geo = pv
	var nl := {"ambient": 0.16, "color": MOON, "energy": 0.3, "angle": 40.0}
	_cu("night2_gallery", Vector3(-2.6, F2 + 1.5, -74.2), Vector3(4.4, F2 + 1.0, -82.6), 60.0, ["gal"], "state:night2_gallery",
		nl.merged({"pos": Vector3(0, F2 + 3.0, -72.5), "target": Vector3(3.0, F2 + 0.5, -80.0)}))
	_cu("night2_ida_desk", Vector3(12.95, F2 + 1.5, -81.85), Vector3(13.85, F2 + 0.8, -82.65), 50.0, ["ida"], "state:night2_ida_desk",
		nl.merged({"pos": Vector3(9.0, F2 + 2.4, -83.0), "target": Vector3(13.8, F2 + 0.8, -82.6)}))


# ================================================================== the bag icon (items.yaml inspect asset)

## IT-LANTERN: the same storm lantern as on the hook and in Ida's hand, unlit.
func _icon_models9() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	var n := Node3D.new()
	n.name = "item_lantern"
	n.position = Vector3(500.0 + i * 3.0, 0, 0)
	root.add_child(n)
	b._geo = n
	_lantern_model(Vector3(0, 0.16, 0), false)
	# IT-FEATHER-5 (spec 4.2, NURS-01): as F2–F4 — a brass feather, five notches by the quill, a wave on the vane
	n = Node3D.new()
	n.name = "item_feather5"
	n.position = Vector3(500.0 + (i + 1) * 3.0, 0, 0)
	root.add_child(n)
	b._geo = n
	var o := Vector3.ZERO
	var bm: StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.12)
	b.ellipsoid(o + Vector3(0, 0.004, 0), Vector3(0.025, 0.004, 0.08), BO.BRASS).material_override = bm
	for k in 5:
		b.box(o + Vector3(0, 0.008, -0.055 + k * 0.024), Vector3(0.042, 0.001, 0.005), BO.BRASS.darkened(0.35), 0.0, false)
	for k in 4:                                                                  # the wave: a zig-zag of short strokes
		b.box(o + Vector3(0.0, 0.0095, -0.03 + k * 0.016), Vector3(0.016, 0.001, 0.003), BO.INK, 35.0 if k % 2 == 0 else -35.0, false)
	b.box(o + Vector3(0, 0.004, 0.1), Vector3(0.004, 0.004, 0.05), BO.BRASS.darkened(0.1), 0.0, false)
	for k in 5:
		b.box(o + Vector3(0.004, 0.006, 0.08 + k * 0.008), Vector3(0.006, 0.003, 0.003), BO.INK, 0.0, false)
	b._geo = prev
