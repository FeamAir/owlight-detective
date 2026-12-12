@tool
extends RefCounted
## Zone 5 blockout (docs/levels/slice-05-spec.md v0.3, 14.3 A1–A6): the morning of day 2.
##   A1 the workshop — a one-storey annex on the east wall of the east wing, x 17…22.5, z −68…−74.8, a mono-pitch
##      roof (ROOF_W at the wing wall → ROOF_E outside, two glazed roof lights), the door in the south wall, one
##      window east over the bench; its furniture (5.2);
##   A2 the yard VP-WORK-0 and the gravel path round the annex on the east (x ≈ 24);
##   A3 VP-WORK-1 inside;
##   A4 the chapel inside (the zone 4 chapel is a solid block: its body is rebuilt hollow, the outside unchanged);
##   A5 the morning light (sun from the SE, shadows to the NW) — day twins of VP-GARD-1 / VP-MAZE-C over the same
##      geometry (markers VP-GARD-1-DAY / VP-MAZE-C-DAY with meta panorama: pan_gard_n1_day, pan_maze_c_day);
##   A6 the annex visibility check: build_annex() alone is also called by blockout_zone5_check.gd (the zone 1 street)
##      — art_src/render_zone4_check.gd draws it in its own mask colour (meta z4_mask "annex").
##
## Not a scene script: blockout_house.gd build() calls build_house() (one line). Methods of the builder `b`
## (blockout.gd / blockout_house.gd) are used directly. build_annex() uses only blockout.gd methods (street scene).
##
## Heights: the spec gives the roof «над землёй» (4.0 / 2.8 m) and everything inside from the floor (cabinet 1.8, bench
## 0.95, window 1.3–2.3, roof lights 3.3–3.8). With the floor at F = 0.85 the window would be above the east eave;
## the annex floor is one step above the ground (FLW) — see the report (spec 4.1 says F = 0.85).

const BO := preload("res://art_src/blockout.gd")

const EYE := 1.55
# --- the workshop (spec 4.1, 5.2)
const WX0 := 17.04          # the wing's east face (blockout_zone4.gd _secretary_window: stone facing at 17.02 ± 0.02)
const WX1 := 22.5
const WZ_S := -68.0         # south wall (the door)
const WZ_N := -74.8
const WT := 0.3             # wall thickness
const FLW := 0.15           # workshop floor: one step above the ground (see the header)
const ROOF_W := 4.0         # roof top at the wing wall, above the ground (A6: 3.5 if seen from VP-MAZE-C)
const ROOF_E := 2.8         # at the east wall
const ROOF_T := 0.18
const RL_X := Vector2(17.9, 20.2)                       # roof lights between roof heights 3.8 and 3.3 (5.2)
const RL_Z := [Vector2(-70.4, -69.0), Vector2(-74.0, -72.6)]
const DOOR_X := 19.75
const DOOR_W := 1.0
const DOOR_H := 2.1
const WIN_Z := -72.5
const WIN_W := 0.9
const WIN_Y := Vector2(1.3, 2.3)                        # above the floor
# --- the chapel (zone 4: x 5…13, z −132…−123, walls 4.5, ridge 7.0)
const CX0 := 5.0
const CX1 := 13.0
const CZ_N := -132.0
const CZ_S := -123.0
const CWALL := 4.5
const CRIDGE := 7.0
const CT := 0.4
const FLC := 0.5            # chapel floor = the top of the two door steps of blockout_zone4.gd _chapel
const STONE_CH := Color("#8E897E")
const LIME := Color("#D6CFBF")          # whitewash (5.4)
const BEAM := Color("#3A2C22")
const GRAVEL_DAY := Color("#8C867A")
const WOOD_WARM := Color("#7A5A3E")
const FLOOR_W := Color("#5E4632")

const VP5 := {
	"VP-WORK-0": Vector2(19.5, -62.5), "VP-WORK-1": Vector2(19.8, -71.4), "VP-CHAP-1": Vector2(9.0, -125.0),
	"VP-GARD-1": Vector2(9.0, -94.0), "VP-MAZE-C": Vector2(9.0, -108.0),
}
const PANO := {
	"VP-WORK-0": "pan_work_yard_day", "VP-WORK-1": "pan_work_n1_day", "VP-CHAP-1": "pan_chap_n1_day",
	"VP-GARD-1-DAY": "pan_gard_n1_day", "VP-MAZE-C-DAY": "pan_maze_c_day",
}
## The morning (A5): these view keys get the day sun from the SE instead of the house sun / the zone 4 dusk.
const DAY_KEYS := ["VP-WORK-0", "VP-WORK-1", "VP-CHAP-1", "VP-GARD-1-DAY", "VP-MAZE-C-DAY", "state:maze_top",
	"state:work_door", "state:chap_slabs", "state:morning2", "state:lunch", "Z5DAY"]

var b      # the builder: blockout_house.gd (house scene) or blockout_zone5_check.gd (zone 1 street + garden)
var _slope := 0.0


func _init(builder) -> void:
	b = builder
	_slope = atan((ROOF_W - ROOF_E) / (WX1 - WX0))


# ================================================================== entry points

func build_house() -> void:
	build_annex()
	_day()
	_workshop()
	_chapel_inside()
	_chapel_lock_and_noon_line()
	_viewpoints()
	_closeups()
	_poker_orangery()
	_morning_frame()
	_lunch_frame()
	_ida_maze()
	_ida_window_out()
	_archive_skylight_out()
	# bag icons (render_icons.gd reads IconModels, built by blockout_house.gd after this call): add ours when it is there
	b.set_meta("z5_module", self)                      # keeps this RefCounted alive until the signal
	b.ready.connect(_icon_models5, CONNECT_ONE_SHOT)


## The annex outside (walls, roof, roof lights, door, step) and the path round it — also in the zone 1 street scene
## (A6 check). Every mesh carries meta z4_mask "annex".
func build_annex() -> void:
	var prev: Node3D = b._geo
	b._geo = b.get_node("Geometry")
	var first: int = b._geo.get_child_count()
	_annex_shell()
	for i in range(first, b._geo.get_child_count()):
		var c: Node = b._geo.get_child(i)
		if c is GeometryInstance3D:
			c.set_meta("z4_mask", "annex")
	first = b._geo.get_child_count()
	_bypass_path()
	for i in range(first, b._geo.get_child_count()):
		if b._geo.get_child(i) is GeometryInstance3D:
			b._geo.get_child(i).set_meta("z4_mask", "path")
	b._geo = prev


# ================================================================== helpers

func _mat(c: Color, e: float = 0.0) -> StandardMaterial3D:
	return b._mat(c, e)


func roof_y(x: float) -> float:
	return ROOF_W - (ROOF_W - ROOF_E) * (x - WX0) / (WX1 - WX0)


## A rectangle of the roof slab (x xa…xb, z za…zb), its top on the roof plane.
func _roof_rect(xa: float, xb: float, za: float, zb: float, col: Color, lift: float = 0.0, thick: float = ROOF_T) -> MeshInstance3D:
	var xc := (xa + xb) * 0.5
	var c := Vector3(xc, roof_y(xc) + lift - thick * 0.5 / cos(_slope), (za + zb) * 0.5)
	return b.obox(c, Vector3((xb - xa) / cos(_slope), thick, absf(zb - za)), Basis(Vector3(0, 0, 1), -_slope), _mat(col))


## A box wall slab from (x0, y0, z0) to (x1, y1, z1) with an optional rectangular hole (axis-aligned, same corners).
func _slab(a: Vector3, c: Vector3, col: Color, solid: bool = true) -> void:
	var lo := Vector3(minf(a.x, c.x), minf(a.y, c.y), minf(a.z, c.z))
	var hi := Vector3(maxf(a.x, c.x), maxf(a.y, c.y), maxf(a.z, c.z))
	if (hi - lo).x < 0.001 or (hi - lo).y < 0.001 or (hi - lo).z < 0.001:
		return
	b.box((lo + hi) * 0.5, hi - lo, col, 0.0, solid)


func _slab_hole(a: Vector3, c: Vector3, hole_lo: Vector3, hole_hi: Vector3, col: Color, solid: bool = true) -> void:
	var lo := Vector3(minf(a.x, c.x), minf(a.y, c.y), minf(a.z, c.z))
	var hi := Vector3(maxf(a.x, c.x), maxf(a.y, c.y), maxf(a.z, c.z))
	var along_x := (hi.x - lo.x) > (hi.z - lo.z)
	if along_x:
		_slab(lo, Vector3(hole_lo.x, hi.y, hi.z), col, solid)
		_slab(Vector3(hole_hi.x, lo.y, lo.z), hi, col, solid)
		_slab(Vector3(hole_lo.x, lo.y, lo.z), Vector3(hole_hi.x, hole_lo.y, hi.z), col, solid)
		_slab(Vector3(hole_lo.x, hole_hi.y, lo.z), Vector3(hole_hi.x, hi.y, hi.z), col, solid)
	else:
		_slab(lo, Vector3(hi.x, hi.y, hole_lo.z), col, solid)
		_slab(Vector3(lo.x, lo.y, hole_hi.z), hi, col, solid)
		_slab(Vector3(lo.x, lo.y, hole_lo.z), Vector3(hi.x, hole_lo.y, hole_hi.z), col, solid)
		_slab(Vector3(lo.x, hole_hi.y, hole_lo.z), Vector3(hi.x, hi.y, hole_hi.z), col, solid)


## The sloped top of a south/north wall: a right triangle, high (h) at x0, nothing at x1, from y0 up.
func _wall_tri(x0: float, x1: float, y0: float, h: float, z: float, t: float, col: Color) -> MeshInstance3D:
	var pm := PrismMesh.new()
	pm.left_to_right = 0.0
	pm.size = Vector3(x1 - x0, h, t)
	return b._mesh(pm, Transform3D(Basis(), Vector3((x0 + x1) * 0.5, y0 + h * 0.5, z)), col)


func _gravel(a: Vector2, c: Vector2, w: float) -> void:
	var d := c - a
	var mid := (a + c) * 0.5
	b.box(Vector3(mid.x, b.h(mid.x, mid.y) + 0.025, mid.y), Vector3(w, 0.05, d.length() + w), GRAVEL_DAY,
		rad_to_deg(atan2(d.x, -d.y)), false)


func _show_node(keys: Array, parent: Node3D) -> Node3D:
	var n := Node3D.new()
	n.set_meta("show_for", keys)
	parent.add_child(n)
	return n


func _add_list_meta(n: Node, key: String, vals: Array) -> void:
	var cur: Array = n.get_meta(key, [])
	for v in vals:
		if not (v in cur):
			cur.append(v)
	n.set_meta(key, cur)


func _all_nodes(n: Node, acc: Array) -> Array:
	for c in n.get_children():
		acc.append(c)
		_all_nodes(c, acc)
	return acc


## Transition mark like blockout_zone4.gd _mark (floor mark ≤ 3.45 m away, else raised in the doorway).
func _mark(from_vp: String, to_vp: String, door: Vector2, floor_y: float) -> void:
	var eye: Vector2 = VP5[from_vp]
	var d := eye.distance_to(door)
	var p: Vector3
	if d >= 3.45:
		var q := eye + (door - eye).normalized() * 3.45
		p = Vector3(q.x, floor_y, q.y)
	else:
		p = Vector3(door.x, floor_y + maxf(0.0, EYE + tan(deg_to_rad(-24.0)) * d), door.y)
	b.anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


## Anchor radius for an angular size (spec 5.2 / 5.4 «размер») at the distance from the viewpoint.
func _r_for(vp: String, p: Vector3, size_deg: float) -> float:
	var e: Vector2 = VP5[vp]
	var d := Vector2(p.x, p.z).distance_to(e)
	return d * tan(deg_to_rad(size_deg * 0.5))


# ================================================================== A1: the annex outside

func _annex_shell() -> void:
	var st := BO.STONE.darkened(0.05)                 # the same stone as the wing (spec 5.1)
	var eave := ROOF_E - 0.05
	# floor slab (covers the zone 4 gravel along x = 19 under the annex)
	_slab(Vector3(WX0, 0.0, WZ_S), Vector3(WX1, FLW, WZ_N), BO.STONE_DARK)
	# south wall with the door opening
	var dx0 := DOOR_X - DOOR_W * 0.5
	var dx1 := DOOR_X + DOOR_W * 0.5
	_slab_hole(Vector3(WX0, 0.0, WZ_S - WT), Vector3(WX1, eave, WZ_S), Vector3(dx0, 0.0, 0), Vector3(dx1, FLW + DOOR_H, 0), st)
	_wall_tri(WX0, WX1, eave, roof_y(WX0) - 0.05 - eave, WZ_S - WT * 0.5, WT, st)
	# north wall
	_slab(Vector3(WX0, 0.0, WZ_N + WT), Vector3(WX1, eave, WZ_N), st)
	_wall_tri(WX0, WX1, eave, roof_y(WX0) - 0.05 - eave, WZ_N + WT * 0.5, WT, st)
	# east wall with the window over the bench
	_slab_hole(Vector3(WX1 - WT, 0.0, WZ_S), Vector3(WX1, eave, WZ_N),
		Vector3(0, FLW + WIN_Y.x, WIN_Z - WIN_W * 0.5), Vector3(0, FLW + WIN_Y.y, WIN_Z + WIN_W * 0.5), st)
	# plinth band and the window frame (outside)
	for s in [[Vector3(WX0, 0, WZ_S + 0.03), Vector3(dx0, 0.35, WZ_S - 0.02)], [Vector3(dx1, 0, WZ_S + 0.03), Vector3(WX1 + 0.03, 0.35, WZ_S - 0.02)],
			[Vector3(WX1 - 0.02, 0, WZ_S), Vector3(WX1 + 0.03, 0.35, WZ_N)], [Vector3(WX0, 0, WZ_N - 0.03), Vector3(WX1 + 0.03, 0.35, WZ_N + 0.02)]]:
		_slab(s[0], s[1], BO.STONE_DARK, false)
	var fr := BO.IVORY.darkened(0.25)
	b.box(Vector3(WX1 - 0.12, FLW + WIN_Y.x - 0.04, WIN_Z), Vector3(0.36, 0.08, WIN_W + 0.2), st.lightened(0.08), 0.0, false)
	for zz in [WIN_Z - WIN_W * 0.5, WIN_Z, WIN_Z + WIN_W * 0.5]:
		b.box(Vector3(WX1 - 0.05, FLW + (WIN_Y.x + WIN_Y.y) * 0.5, zz), Vector3(0.05, WIN_Y.y - WIN_Y.x, 0.05), fr, 0.0, false)
	b.box(Vector3(WX1 - 0.05, FLW + (WIN_Y.x + WIN_Y.y) * 0.5, WIN_Z), Vector3(0.05, 0.04, WIN_W), fr, 0.0, false)
	b.obox(Vector3(WX1 - 0.06, FLW + (WIN_Y.x + WIN_Y.y) * 0.5, WIN_Z), Vector3(0.01, WIN_Y.y - WIN_Y.x, WIN_W),
		Basis(), b._mat2(Color("#B7C6CA"), 0.05, 0.9, 0.0, 0.3))
	# roof: slab round the two roof lights, eaves 0.3 south / north, 0.35 east; fascia; the lights' curbs and glass
	var rz0 := WZ_S + 0.3
	var rz1 := WZ_N - 0.3
	var rx1 := WX1 + 0.35
	_roof_rect(WX0, RL_X.x, rz0, rz1, BO.SLATE)
	_roof_rect(RL_X.y, rx1, rz0, rz1, BO.SLATE)
	var zs := [rz0, RL_Z[0].y, RL_Z[0].x, RL_Z[1].y, RL_Z[1].x, rz1]     # south → north, gaps = the lights
	for k in 3:
		_roof_rect(RL_X.x, RL_X.y, zs[k * 2], zs[k * 2 + 1], BO.SLATE)
	var rs := BoxShape3D.new()
	rs.size = Vector3((rx1 - WX0) / cos(_slope), ROOF_T, absf(rz1 - rz0))
	b._solid(rs, Transform3D(Basis(Vector3(0, 0, 1), -_slope), Vector3((WX0 + rx1) * 0.5, roof_y((WX0 + rx1) * 0.5) - ROOF_T * 0.5, (rz0 + rz1) * 0.5)))
	b.box(Vector3(rx1, roof_y(rx1) - 0.12, (rz0 + rz1) * 0.5), Vector3(0.05, 0.22, absf(rz1 - rz0)), BO.SLATE.darkened(0.3), 0.0, false)
	var glass: StandardMaterial3D = b._mat2(Color("#AFC3C8"), 0.05, 0.9, 0.0, 0.35)
	for rz: Vector2 in RL_Z:
		for e in [[RL_X.x, RL_X.x + 0.08], [RL_X.y - 0.08, RL_X.y]]:
			_roof_rect(e[0], e[1], rz.x, rz.y, BO.IRON.lightened(0.1), 0.12, 0.3)
		_roof_rect(RL_X.x, RL_X.y, rz.x, rz.x + 0.04, BO.IRON.lightened(0.1), 0.12, 0.3)
		_roof_rect(RL_X.x, RL_X.y, rz.y - 0.04, rz.y, BO.IRON.lightened(0.1), 0.12, 0.3)
		var gm := _roof_rect(RL_X.x, RL_X.y, rz.x, rz.y, Color.WHITE, 0.13, 0.02)
		gm.material_override = glass
		gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_roof_rect((RL_X.x + RL_X.y) * 0.5 - 0.02, (RL_X.x + RL_X.y) * 0.5 + 0.02, rz.x, rz.y, BO.IRON.lightened(0.1), 0.15, 0.03)
	# the door (closed; opens inward — the open state is a patch), its stone step, the brass plate with 4 empty
	# disc seats (the signs are the values layer of WORK-01), a ring pull
	b._obj = "work_door"
	b.box(Vector3(DOOR_X, FLW + DOOR_H * 0.5, WZ_S - 0.12), Vector3(DOOR_W, DOOR_H, 0.06), Color("#5A3F28"))
	for k in 4:
		b.box(Vector3(DOOR_X - 0.375 + k * 0.25, FLW + DOOR_H * 0.5, WZ_S - 0.085), Vector3(0.02, DOOR_H - 0.1, 0.01), Color("#4A3322"), 0.0, false)
	b.box(Vector3(DOOR_X, 1.3, WZ_S - 0.08), Vector3(0.66, 0.2, 0.012), BO.BRASS.darkened(0.15), 0.0, false)
	for k in 4:
		b.disc(Vector3(DOOR_X - 0.24 + k * 0.16, 1.3, WZ_S - 0.07), 0.062, 0.012, 180.0, BO.BRASS)
	var ring: MeshInstance3D = b.torus_at(Vector3(DOOR_X + 0.38, 1.05, WZ_S - 0.07), 0.035, 0.05, _mat(BO.IRON))
	ring.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	b._obj = ""
	_slab(Vector3(DOOR_X - 0.75, 0.0, WZ_S), Vector3(DOOR_X + 0.75, FLW, WZ_S + 0.5), BO.STONE)
	b.box(Vector3(DOOR_X, FLW + DOOR_H + 0.06, WZ_S - 0.02), Vector3(DOOR_W + 0.3, 0.12, 0.1), st.lightened(0.08), 0.0, false)
	# downpipe at the SE corner
	b.cyl(Vector3(WX1 + 0.12, 0.0, WZ_S + 0.12), 0.045, ROOF_E - 0.1, BO.IRON, false, 8)


## The path round the annex on the east (A2: x ≈ 24, z −67…−76), joining the zone 4 path x = 19 south and north.
## A6: from the painted VP-GARD-1 the lawn east of the wing corner is open (x ≤ 9 + 0.8 (z + 94) is behind the wing)
## — a square north-east corner at x 24 showed 271 px of gravel there, so the north leg runs back diagonally.
func _bypass_path() -> void:
	_gravel(Vector2(19.0, -66.4), Vector2(23.4, -66.4), 1.4)
	_gravel(Vector2(23.4, -66.4), Vector2(23.4, -74.0), 1.4)
	_gravel(Vector2(23.4, -74.0), Vector2(19.0, -77.8), 1.4)


# ================================================================== A5: the morning light

func _day() -> void:
	var sun: Node3D = b.get_node_or_null("Sun")
	if sun:
		_add_list_meta(sun, "hide_for", DAY_KEYS)
	var root := _show_node(DAY_KEYS, b.get_node("Geometry"))
	root.name = "Z5Day"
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
	float se = clamp(dot(normalize(vec2(d.x, d.z)), normalize(vec2(1.0, 1.0))) * 0.5 + 0.5, 0.0, 1.0);
	vec3 hor = mix(vec3(0.78, 0.82, 0.84), vec3(0.97, 0.88, 0.72), pow(se, 4.0));
	vec3 top = vec3(0.45, 0.60, 0.78);
	vec3 c = mix(hor, top, pow(e, 0.5));
	if (d.y < 0.0) { c = hor * 0.7; }
	ALBEDO = c;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	dome.material_override = m
	root.add_child(dome)
	# the morning sun: azimuth 135° (SE), 22° high — through the chapel's east window onto the altar (5.4), shadows
	# of the statues, hedges and the gnomon to the NW (6.6, values PZ-MAZE-03.all.shadow = NW)
	var dl := DirectionalLight3D.new()
	dl.name = "MorningSun"
	dl.light_color = Color("#FFE6C4")
	dl.light_energy = 1.05
	dl.shadow_enabled = true
	dl.shadow_blur = 1.6
	dl.directional_shadow_max_distance = 90.0
	dl.rotation_degrees = Vector3(-22, 45, 0)
	root.add_child(dl)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("#B8C8DC")
	fill.light_energy = 0.22
	fill.rotation_degrees = Vector3(-65, -150, 0)
	root.add_child(fill)
	# the house lamps that light the facade through the windows (evening) are out for the day outdoor views
	for rid in ["lib", "salon", "orangery", "liv", "doc"]:
		var rn: Node = b.get_node("Geometry").get_node_or_null("Room_" + rid)
		if rn:
			for c in _all_nodes(rn, []):
				if c is Light3D:
					_add_list_meta(c, "hide_for", ["VP-GARD-1-DAY", "VP-MAZE-C-DAY", "state:maze_top"])
	# zone 4 lanterns and lamps are out in the morning; the compass rose of the zone 4 plaza paving is not in the
	# painting (5.3: «розы ветров на плитах нет») — hidden for the day views
	var garden: Node = b.get_node("Geometry").get_node_or_null("Room_garden")
	if garden:
		for c in _all_nodes(garden, []):
			if c is Light3D:
				_add_list_meta(c, "hide_for", DAY_KEYS)
			elif c is GeometryInstance3D:
				var mm = (c as GeometryInstance3D).material_override
				if mm is BaseMaterial3D and (mm as BaseMaterial3D).emission_enabled:
					_add_list_meta(c, "hide_for", DAY_KEYS)
	for c in _all_nodes(b.get_node("Geometry"), []):
		if c is Node3D and c.has_meta("hide_for") and "FACADE" in c.get_meta("hide_for"):
			_add_list_meta(c, "hide_for", ["VP-GARD-1-DAY", "VP-MAZE-C-DAY", "VP-WORK-0", "Z5DAY"])
	for c in _all_nodes(b.get_node("Geometry"), []):
		if c is MeshInstance3D and c.mesh is BoxMesh:
			var s: Vector3 = (c.mesh as BoxMesh).size
			if absf(s.x - 0.22) < 0.001 and absf(s.y - 0.01) < 0.001 and Vector2(c.position.x, c.position.z).distance_to(Vector2(9, -109)) < 2.0:
				_add_list_meta(c, "hide_for", DAY_KEYS)


# ================================================================== A1/A3: the workshop inside (5.2)

func _workshop() -> void:
	b._room("workshop")
	var y0 := FLW
	var ix0 := WX0
	var ix1 := WX1 - WT
	var iz0 := WZ_S - WT        # −68.3
	var iz1 := WZ_N + WT        # −74.5
	# planked floor, limewashed west wall (the wing), rafters under the slope
	b.box(Vector3((ix0 + ix1) * 0.5, y0 + 0.005, (iz0 + iz1) * 0.5), Vector3(ix1 - ix0, 0.01, iz0 - iz1), FLOOR_W, 0.0, false)
	for k in 9:
		b.box(Vector3(ix0 + 0.28 + k * 0.57, y0 + 0.011, (iz0 + iz1) * 0.5), Vector3(0.01, 0.002, iz0 - iz1), FLOOR_W.darkened(0.3), 0.0, false)
	b.box(Vector3(ix0 + 0.02, (y0 + roof_y(ix0) - ROOF_T) * 0.5, (iz0 + iz1) * 0.5), Vector3(0.02, roof_y(ix0) - ROOF_T - y0, iz0 - iz1), Color("#B8A888"), 0.0, false)
	for rz in [-68.6, -71.5, -74.3]:
		_roof_rect(ix0, ix1, rz - 0.07, rz + 0.07, BEAM, -ROOF_T, 0.16)
	_roof_rect(ix0, ix0 + 0.18, iz0, iz1, BEAM, -ROOF_T, 0.2)          # wall plate on the wing
	# shavings on the floor by the bench, a few curls
	var rng := RandomNumberGenerator.new()
	rng.seed = 55
	for k in 26:
		var p := Vector3(rng.randf_range(20.4, 21.3), y0 + 0.012, rng.randf_range(-73.9, -70.6))
		b.box(p, Vector3(rng.randf_range(0.04, 0.1), 0.008, rng.randf_range(0.02, 0.05)), Color("#C9A877"), rng.randf() * 180.0, false)
	_cabinet(y0)
	_bench(y0)
	_cipher(y0)
	_light_table(y0)
	_drive_drawing(y0)
	_automaton(y0)
	_shelves_and_hooks(y0)
	# inside the door: plain boards, an iron bolt (no discs inside, 5.6)
	var dz := WZ_S - WT - 0.01
	b.box(Vector3(DOOR_X, y0 + DOOR_H * 0.5, WZ_S - WT * 0.5), Vector3(DOOR_W, DOOR_H, 0.04), Color("#5A3F28"), 0.0, false)
	b.box(Vector3(DOOR_X + 0.15, y0 + 1.1, dz - 0.02), Vector3(0.5, 0.04, 0.03), BO.IRON, 0.0, false)
	b.box(Vector3(DOOR_X + 0.42, y0 + 1.1, dz - 0.015), Vector3(0.06, 0.1, 0.03), BO.IRON, 0.0, false)
	# light: no lamps (DOC-PATH-002) — the morning sun through the roof lights and the window, a soft sky fill under
	# the lights
	b._omni(Vector3(19.0, 3.0, -69.7), Color("#DCE4EC"), 0.5, 5.0, false)
	b._omni(Vector3(19.0, 3.0, -73.3), Color("#DCE4EC"), 0.5, 5.0, false)
	b._omni(Vector3(21.6, 2.0, -72.5), Color("#E8E0D0"), 0.35, 3.5, false)


## Plan cabinet (19.9; −74.4), 2.4 × 1.8: 24 flat drawers 6 × 4 without labels, a column of code rings at the side
## (the rings are a values layer: only the housing), a dead light box on top under the roof light.
func _cabinet(y0: float) -> void:
	var c := Vector3(19.9, y0, -74.22)
	b._obj = "work_cabinet"
	b.box(c + Vector3(0, 0.9, 0), Vector3(2.4, 1.8, 0.55), Color("#4A3526"))
	for i in 6:
		for j in 4:
			var p := c + Vector3(-1.05 + i * 0.355 + 0.17, 0.42 + j * 0.3, 0.285)
			b.box(p, Vector3(0.33, 0.26, 0.02), Color("#5E4532"), 0.0, false)
			b.box(p + Vector3(0, 0.0, 0.015), Vector3(0.09, 0.025, 0.02), BO.IRON.lightened(0.2), 0.0, false)
	b.box(c + Vector3(1.05, 0.95, 0.29), Vector3(0.16, 1.1, 0.03), Color("#2E241C"), 0.0, false)          # ring column housing
	b.box(c + Vector3(1.05, 0.95, 0.31), Vector3(0.1, 1.0, 0.01), BO.BRASS.darkened(0.5), 0.0, false)
	b.box(c + Vector3(0, 1.93, 0), Vector3(1.7, 0.26, 0.45), Color("#3A2C22"), 0.0, false)                 # light box
	b.box(c + Vector3(0, 2.065, 0), Vector3(1.6, 0.01, 0.38), Color("#D8D8D0"), 0.0, false)
	b._obj = ""
	b.anchor("HS-WORK-CABINET", c + Vector3(0, 1.05, 0.3), ["VP-WORK-1"], _r_for("VP-WORK-1", c, 40.0))


## The bench along the east wall: the vice at its north end (no tommy bar, a key with a long bit and a tag in the
## jaws), the spare gnomon on a cloth with a file, the drawer (HS-WORK-DRAWER, on cu_work_bench), the card rack on
## the wall above, the cup on the window sill.
func _bench(y0: float) -> void:
	var top := y0 + 0.95
	var bx := 21.72
	b.box(Vector3(bx, top - 0.03, -72.3), Vector3(0.9, 0.06, 4.2), WOOD_WARM)
	for zz in [-70.35, -74.25]:
		for xx in [bx - 0.38, bx + 0.38]:
			b.box(Vector3(xx, y0 + (top - 0.06 - y0) * 0.5, zz), Vector3(0.07, top - 0.06 - y0, 0.07), WOOD_WARM.darkened(0.2), 0.0, false)
	b.box(Vector3(bx, y0 + 0.25, -72.3), Vector3(0.8, 0.03, 4.0), WOOD_WARM.darkened(0.15), 0.0, false)
	b._obj = "work_drawer"
	b.box(Vector3(bx - 0.44, top - 0.16, -71.6), Vector3(0.03, 0.16, 0.6), WOOD_WARM.darkened(0.1), 0.0, false)
	b.box(Vector3(bx - 0.46, top - 0.16, -71.6), Vector3(0.02, 0.03, 0.12), BO.IRON.lightened(0.2), 0.0, false)
	b._obj = ""
	# vice (21.9; −73.6)
	var v := Vector3(21.9, top, -73.6)
	b._obj = "work_vice"
	b.box(v + Vector3(0, 0.05, 0), Vector3(0.16, 0.1, 0.24), BO.IRON)
	b.box(v + Vector3(0, 0.16, -0.07), Vector3(0.2, 0.14, 0.06), BO.IRON.lightened(0.05), 0.0, false)        # fixed jaw
	b.box(v + Vector3(0, 0.16, 0.05), Vector3(0.2, 0.14, 0.06), BO.IRON.lightened(0.05), 0.0, false)         # moving jaw
	# the screw: a short stub and its boss with the empty cross hole (no tommy bar, nothing long nearby — 5.7, 14.3a п. 3)
	var scr: MeshInstance3D = b.capsule(v + Vector3(0, 0.13, 0.08), v + Vector3(0, 0.13, 0.13), 0.012, _mat(BO.IRON.lightened(0.3)))
	scr.name = "vice_screw"
	b.box(v + Vector3(0, 0.13, 0.145), Vector3(0.05, 0.05, 0.03), BO.IRON.lightened(0.2), 0.0, false)
	b.box(v + Vector3(0, 0.13, 0.161), Vector3(0.014, 0.014, 0.004), Color("#0E0E10"), 0.0, false)
	b._obj = "work_vice_key"
	b.box(v + Vector3(0, 0.27, -0.01), Vector3(0.012, 0.16, 0.012), BO.IRON.lightened(0.45), 0.0, false)     # the key's long shank
	b.box(v + Vector3(0.025, 0.33, -0.01), Vector3(0.05, 0.03, 0.008), BO.IRON.lightened(0.45), 0.0, false)  # its bit
	var bow: MeshInstance3D = b.torus_at(v + Vector3(0, 0.37, -0.01), 0.015, 0.025, _mat(BO.IRON.lightened(0.45)))
	bow.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	b.box(v + Vector3(0.05, 0.31, 0.0), Vector3(0.05, 0.035, 0.003), BO.IVORY.darkened(0.08), 0.0, false)  # the tag
	b._obj = ""
	b.anchor("HS-WORK-VICE", v + Vector3(0, 0.18, 0), ["VP-WORK-1"], _r_for("VP-WORK-1", v, 15.0))
	# spare gnomon (21.9; −71.6): a brass triangle with a square heel on a cloth, a file beside it
	var g := Vector3(21.9, top, -71.6)
	b.box(g + Vector3(0, 0.003, 0), Vector3(0.32, 0.006, 0.28), Color("#CFC4AE"), 12.0, false)
	b._obj = "work_gnomon"
	var pm := PrismMesh.new()
	pm.left_to_right = 0.0
	pm.size = Vector3(0.2, 0.11, 0.008)
	var gm: MeshInstance3D = b._mesh(pm, Transform3D(Basis(Vector3.UP, deg_to_rad(-20.0)) * Basis(Vector3.RIGHT, deg_to_rad(-90.0)), g + Vector3(0.0, 0.012, 0.0)), BO.BRASS)
	gm.material_override = b._mat2(BO.BRASS, 0.3, 0.8, 0.1)
	b.box(g + Vector3(-0.11, 0.025, 0.035), Vector3(0.04, 0.04, 0.04), BO.BRASS, -20.0, false).material_override = b._mat2(BO.BRASS, 0.3, 0.8, 0.1)
	b._obj = ""
	b.box(g + Vector3(0.02, 0.008, 0.13), Vector3(0.18, 0.008, 0.02), BO.IRON.lightened(0.15), 5.0, false)    # the file
	b.anchor("HS-WORK-GNOMON", g + Vector3(0, 0.03, 0), ["VP-WORK-1"], _r_for("VP-WORK-1", g, 14.0))
	# card rack on the wall over the bench (22.4; −70.6), 1.5 m: 12 slots (4 × 3), one empty with a tag
	var cr := Vector3(WX1 - WT - 0.03, y0 + 1.5, -70.6)
	b._obj = "work_cards"
	b.box(cr, Vector3(0.04, 0.5, 0.72), Color("#4A3526"), 0.0, false)
	for i in 4:
		for j in 3:
			var p := cr + Vector3(-0.03, 0.14 - j * 0.15, -0.255 + i * 0.17)
			b.box(p, Vector3(0.02, 0.12, 0.14), Color("#2A1F18"), 0.0, false)
			if not (i == 2 and j == 1):
				b.box(p + Vector3(-0.01, 0.03, 0), Vector3(0.008, 0.1, 0.12), BO.IVORY.darkened(0.05), 0.0, false)
			else:
				b.box(p + Vector3(-0.015, -0.085, 0), Vector3(0.006, 0.035, 0.06), BO.IVORY.darkened(0.12), 0.0, false)
	b._obj = ""
	b.anchor("HS-WORK-CARDS", cr, ["VP-WORK-1"], _r_for("VP-WORK-1", cr, 14.0))
	# window sill: the cup with dried tea
	b.cyl(Vector3(WX1 - WT * 0.5, y0 + WIN_Y.x + 0.0, WIN_Z + 0.25), 0.04, 0.08, BO.IVORY.darkened(0.15), false, 12)


## Cipher machine (21.8; −69.0), frame 1.1: a cast-iron stand, the drum with punched tape, the shaft with a square
## tail (no crank), the printing head with its paper strip, the row of sign wheels in front (the wheels are a values
## layer: only the window), the «Punch» lever, the clamp with a blank form, Tarn's note on the frame. Front: west.
func _cipher(y0: float) -> void:
	var c := Vector3(21.8, y0, -69.0)
	b._obj = "work_cipher"
	var ci := Color("#262A2E")
	for zz in [-0.42, 0.42]:
		for xx in [-0.28, 0.28]:
			b.box(c + Vector3(xx, 0.42, zz), Vector3(0.07, 0.84, 0.07), ci, 0.0, false)
	b.box(c + Vector3(0, 0.86, 0), Vector3(0.66, 0.06, 0.94), ci)
	var dr: MeshInstance3D = b.cyl(c + Vector3(0.08, 0.98, -0.32), 0.12, 0.6, Color("#3A3E42"), false, 20)
	dr.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	dr.position = c + Vector3(0.08, 1.0, 0.0)
	var tp: MeshInstance3D = b.cyl(Vector3.ZERO, 0.123, 0.5, Color("#D8CFB8"), false, 20)
	tp.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), c + Vector3(0.08, 1.0, 0.0))
	var sh: MeshInstance3D = b.cyl(Vector3.ZERO, 0.02, 0.86, BO.IRON.lightened(0.3), false, 10)
	sh.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), c + Vector3(0.08, 1.0, 0.0))
	b.box(c + Vector3(0.08, 1.0, 0.47), Vector3(0.035, 0.035, 0.06), BO.IRON.lightened(0.35), 0.0, false)   # square tail (south end)
	b.box(c + Vector3(-0.12, 1.08, -0.3), Vector3(0.22, 0.2, 0.22), ci.lightened(0.08), 0.0, false)        # printing head
	b.box(c + Vector3(-0.24, 1.0, -0.3), Vector3(0.12, 0.004, 0.05), BO.IVORY, 0.0, false)                  # paper strip out
	b.box(c + Vector3(-0.34, 0.94, 0.05), Vector3(0.03, 0.09, 0.5), ci.lightened(0.1), 0.0, false)          # the wheel window (wheels: layer)
	b.box(c + Vector3(-0.355, 0.94, 0.05), Vector3(0.005, 0.05, 0.44), Color("#121416"), 0.0, false)
	var lv: MeshInstance3D = b.capsule(c + Vector3(-0.3, 0.9, 0.38), c + Vector3(-0.38, 1.18, 0.38), 0.015, _mat(BO.IRON.lightened(0.2)))
	lv.name = "punch_lever"
	b.ellipsoid(c + Vector3(-0.38, 1.2, 0.38), Vector3(0.03, 0.03, 0.03), BO.BRASS)
	b.box(c + Vector3(-0.36, 0.78, 0.05), Vector3(0.04, 0.02, 0.3), BO.IRON.lightened(0.2), 0.0, false)     # the clamp
	b.box(c + Vector3(-0.375, 0.7, 0.05), Vector3(0.005, 0.14, 0.24), BO.IVORY, 0.0, false)                # the blank form
	b._obj = "work_note"
	b.box(c + Vector3(-0.1, 0.894, 0.3), Vector3(0.14, 0.003, 0.1), BO.IVORY.darkened(0.04), 18.0, false)
	b._obj = ""
	b.anchor("HS-WORK-CIPHER", c + Vector3(-0.1, 0.95, 0), ["VP-WORK-1"], _r_for("VP-WORK-1", c, 22.0))


## Light table (18.0; −69.2), 0.9: a tilted frosted glass in a frame on legs, clips, under the south roof light.
func _light_table(y0: float) -> void:
	var c := Vector3(18.0, y0, -69.2)
	b._obj = "work_lighttable"
	for xx in [-0.4, 0.4]:
		for zz in [-0.25, 0.25]:
			b.box(c + Vector3(xx, 0.38, zz), Vector3(0.05, 0.76, 0.05), WOOD_WARM.darkened(0.2), 0.0, false)
	var bas := Basis(Vector3.RIGHT, deg_to_rad(-18.0))
	b.obox(c + Vector3(0, 0.84, 0), Vector3(0.92, 0.06, 0.66), bas, _mat(WOOD_WARM))
	b.obox(c + Vector3(0, 0.875, 0), Vector3(0.8, 0.01, 0.54), bas, b._mat2(Color("#E6EAE6"), 0.6, 0.3))
	for xx in [-0.3, 0.3]:
		b.obox(c + Vector3(xx, 0.9, -0.24), Vector3(0.05, 0.02, 0.04), bas, _mat(BO.IRON.lightened(0.3)))
	b._obj = ""
	b.anchor("HS-WORK-LIGHTTABLE", c + Vector3(0, 0.86, 0), ["VP-WORK-1"], _r_for("VP-WORK-1", c, 18.0))


## The automaton's drive drawing pinned to the west wall (17.05; −71.8), 1.5 m: gears as circles (no numbers — the
## teeth counts are a values layer of zone 7), and the ruling pen on a ledge under it (v0.3: two steel cheeks and a
## screw — the only one in the workshop).
func _drive_drawing(y0: float) -> void:
	var c := Vector3(WX0 + 0.05, y0 + 1.5, -71.8)
	b._obj = "work_drive"
	b.box(c, Vector3(0.006, 0.7, 1.0), Color("#E4DCC6"), 0.0, false)
	var ink := Color("#3A3A44")
	for g in [[Vector2(-0.22, 0.08), 0.16], [Vector2(0.05, -0.08), 0.11], [Vector2(0.26, 0.1), 0.08], [Vector2(0.02, 0.2), 0.06]]:
		var gp: Vector2 = g[0]
		var r: float = g[1]
		var t: MeshInstance3D = b.torus_at(c + Vector3(0.006, gp.y, gp.x), r - 0.006, r, _mat(ink))
		t.transform.basis = Basis(Vector3.FORWARD, deg_to_rad(90.0))
	for k in 4:
		b.box(c + Vector3(0.006, 0.33 * (1 if k < 2 else -1), 0.47 * (1 if k % 2 == 0 else -1)), Vector3(0.01, 0.02, 0.02), BO.IRON, 0.0, false)
	b._obj = "work_pen"
	b.box(c + Vector3(0.06, -0.47, 0), Vector3(0.1, 0.02, 0.5), WOOD_WARM, 0.0, false)
	b.box(c + Vector3(0.07, -0.452, 0.05), Vector3(0.012, 0.012, 0.13), Color("#B8BCC0"), 8.0, false)
	b.box(c + Vector3(0.07, -0.452, -0.04), Vector3(0.009, 0.009, 0.07), Color("#2A2A2A"), 8.0, false)
	b._obj = ""
	b.anchor("HS-WORK-DRIVE", c, ["VP-WORK-1"], _r_for("VP-WORK-1", c, 16.0))


## The gatekeeper automaton (17.9; −74.0), 1.7 m: a figure in livery, one arm held out bent, the chest door open
## and the drive empty; the shelf beside it with a clean square in the dust (the tray taken). No loose gears.
func _automaton(y0: float) -> void:
	var c := Vector3(17.9, y0, -74.0)
	var face := Basis(Vector3.UP, deg_to_rad(-160.0))           # turned to the room (towards the door)
	b._obj = "work_automaton"
	b.box(c + Vector3(0, 0.06, 0), Vector3(0.5, 0.12, 0.5), Color("#3A2C22"))
	var livery := _mat(Color("#2C3A52"))
	b.capsule(c + Vector3(-0.09, 0.15, 0), c + Vector3(-0.09, 0.82, 0), 0.07, _mat(Color("#2A2A2A")))
	b.capsule(c + Vector3(0.09, 0.15, 0), c + Vector3(0.09, 0.82, 0), 0.07, _mat(Color("#2A2A2A")))
	b.obox(c + Vector3(0, 1.12, 0), Vector3(0.42, 0.62, 0.26), face, livery)
	b.ellipsoid(c + Vector3(0, 1.58, 0), Vector3(0.11, 0.13, 0.11), Color("#C8B89A"))
	var fwd: Vector3 = face * Vector3(0, 0, -1)
	var rt: Vector3 = face * Vector3(1, 0, 0)
	# chest door open (hinged on the figure's left), the drive bay dark and empty
	b.obox(c + Vector3(0, 1.15, 0) + fwd * 0.135, Vector3(0.2, 0.24, 0.01), face, _mat(Color("#0E0E10")))
	b.obox(c + Vector3(0, 1.15, 0) + fwd * 0.2 - rt * 0.17, Vector3(0.01, 0.24, 0.2), face, livery)
	# arms: the left down, the right held out and bent at the elbow (palm up — the tray once)
	b.capsule(c + Vector3(0, 1.38, 0) - rt * 0.24, c + Vector3(0, 0.95, 0) - rt * 0.27, 0.05, livery)
	var el := c + Vector3(0, 1.08, 0) + rt * 0.3 + fwd * 0.12
	b.capsule(c + Vector3(0, 1.38, 0) + rt * 0.24, el, 0.05, livery)
	b.capsule(el, el + fwd * 0.32 + Vector3(0, 0.03, 0), 0.045, livery)
	b._obj = ""
	b.anchor("HS-WORK-AUTOMATON", c + Vector3(0, 1.1, 0), ["VP-WORK-1"], _r_for("VP-WORK-1", c, 20.0))
	# the shelf beside it on the wing wall: dust, a clean square where the tray stood
	var s := Vector3(WX0 + 0.2, y0 + 1.1, -72.9)
	b.box(s, Vector3(0.36, 0.03, 0.6), WOOD_WARM, 0.0, false)
	b.box(s + Vector3(0, 0.017, 0), Vector3(0.34, 0.002, 0.58), Color("#9A9284"), 0.0, false)
	b.box(s + Vector3(0.02, 0.019, 0.02), Vector3(0.2, 0.002, 0.24), WOOD_WARM.lightened(0.1), 0.0, false)


## Shelves of half-built automatons (a featherless bird, a headless musician), springs and chains on hooks under the
## roof, the apron on a nail. No dials, no gnomons, no signs, no loose gears (5.7).
func _shelves_and_hooks(y0: float) -> void:
	var s := Vector3(WX0 + 0.2, y0 + 1.75, -70.3)
	for k in 2:
		b.box(s + Vector3(0, -k * 0.5, 0), Vector3(0.36, 0.03, 1.0), WOOD_WARM, 0.0, false)
	b.ellipsoid(s + Vector3(0.02, 0.1, -0.25), Vector3(0.06, 0.07, 0.1), Color("#8A7A64"))             # the bird
	b.capsule(s + Vector3(0.02, 0.1, -0.16), s + Vector3(0.02, 0.16, -0.12), 0.012, _mat(BO.IRON.lightened(0.3)))
	b.capsule(s + Vector3(0.0, -0.48, 0.25), s + Vector3(0.0, -0.28, 0.25), 0.05, _mat(Color("#6A3A2A")))  # the musician, no head
	b.box(s + Vector3(0.06, -0.4, 0.33), Vector3(0.02, 0.12, 0.05), Color("#8A6A40"), 0.0, false)
	for p in [Vector3(19.0, 0, -70.9), Vector3(20.6, 0, -71.2), Vector3(18.4, 0, -72.1)]:
		var top := roof_y(p.x) - ROOF_T - 0.2
		b.capsule(Vector3(p.x, top, p.z), Vector3(p.x, top - 0.08, p.z), 0.006, _mat(BO.IRON))
		var t: MeshInstance3D = b.cyl(Vector3(p.x, top - 0.36, p.z), 0.04, 0.26, BO.IRON.lightened(0.25), false, 10)
		t.name = "spring"
		for k in 5:
			var lk: MeshInstance3D = b.torus_at(Vector3(p.x + 0.12, top - 0.1 - k * 0.04, p.z), 0.008, 0.015, _mat(BO.IRON.lightened(0.2)))
			lk.transform.basis = Basis(Vector3.RIGHT if k % 2 == 0 else Vector3.FORWARD, deg_to_rad(90.0))
	b.box(Vector3(18.6, y0 + 1.35, WZ_S - WT - 0.03), Vector3(0.4, 0.7, 0.02), Color("#6E6450"), 0.0, false)   # apron


# ================================================================== A4: the chapel inside (5.4)

func _chapel_inside() -> void:
	# the zone 4 block stands in Room_garden (build_garden: _garden_room() before _chapel) — the new shell goes there too
	var g: Node3D = b.get_node("Geometry").get_node_or_null("Room_garden")
	if g == null:
		g = b.get_node("Geometry")
	var cc := Vector3((CX0 + CX1) * 0.5, 0.0, (CZ_N + CZ_S) * 0.5)
	if _remove_box(g, cc + Vector3(0, CWALL * 0.5, 0), Vector3(CX1 - CX0, CWALL, CZ_S - CZ_N)) == 0:
		return
	var prev: Node3D = b._geo
	b._geo = g
	b._obj = "chapel"
	var first := g.get_child_count()
	# the hollow shell: the same outer faces as the zone 4 block; the round window in the east wall
	var wy := FLC + 3.3
	_slab(Vector3(CX0, 0, CZ_N), Vector3(CX1, CWALL, CZ_N + CT), STONE_CH)
	_slab(Vector3(CX0, 0, CZ_S - CT), Vector3(CX1, CWALL, CZ_S), STONE_CH)
	_slab(Vector3(CX0, 0, CZ_N + CT), Vector3(CX0 + CT, CWALL, CZ_S - CT), STONE_CH)
	_slab_hole(Vector3(CX1 - CT, 0, CZ_N + CT), Vector3(CX1, CWALL, CZ_S - CT), Vector3(0, wy - 0.3, -126.3), Vector3(0, wy + 0.3, -125.7), STONE_CH)
	for i in range(first, g.get_child_count()):
		if g.get_child(i) is GeometryInstance3D:
			g.get_child(i).set_meta("z4_mask", "chapel")
	b._obj = ""
	b._geo = prev
	b._room("chapel")
	# inside: whitewash, the roof seen from below (its inner faces), tie beams, a stone floor
	_slab(Vector3(CX0 + CT, 0, CZ_N + CT), Vector3(CX1 - CT, FLC, CZ_S - CT), Color("#8A857A"))
	var lime := LIME
	_slab(Vector3(CX0 + CT, FLC, CZ_N + CT), Vector3(CX1 - CT, CWALL, CZ_N + CT + 0.02), lime, false)
	_slab(Vector3(CX0 + CT, FLC, CZ_S - CT - 0.02), Vector3(CX1 - CT, CWALL, CZ_S - CT), lime, false)
	_slab(Vector3(CX0 + CT, FLC, CZ_N + CT), Vector3(CX0 + CT + 0.02, CWALL, CZ_S - CT), lime, false)
	_slab_hole(Vector3(CX1 - CT - 0.02, FLC, CZ_N + CT), Vector3(CX1 - CT, CWALL, CZ_S - CT), Vector3(0, wy - 0.3, -126.3), Vector3(0, wy + 0.3, -125.7), lime, false)
	var pm := PrismMesh.new()
	pm.size = Vector3(CX1 - CX0 - 2 * CT, CRIDGE - CWALL - 0.25, CZ_S - CZ_N - 2 * CT)
	var lin := StandardMaterial3D.new()
	lin.albedo_color = lime.darkened(0.12)
	lin.roughness = 0.95
	lin.cull_mode = BaseMaterial3D.CULL_FRONT
	var pmi := MeshInstance3D.new()
	pmi.mesh = pm
	pmi.material_override = lin
	pmi.position = Vector3(cc.x, CWALL + (CRIDGE - CWALL - 0.25) * 0.5, cc.z)
	b._geo.add_child(pmi)
	for bz in [-125.0, -127.5, -130.0]:
		b.box(Vector3(cc.x, CWALL - 0.1, bz), Vector3(CX1 - CX0 - 2 * CT, 0.2, 0.18), BEAM, 0.0, false)
	b.box(Vector3(cc.x, CRIDGE - 0.4, cc.z), Vector3(0.16, 0.18, CZ_S - CZ_N - 2 * CT), BEAM, 0.0, false)
	# round window (13; −126) at 3.3 m: a stone ring, clear glass
	var rw: MeshInstance3D = b.torus_at(Vector3(CX1 - CT - 0.03, wy, -126.0), 0.3, 0.38, _mat(STONE_CH.darkened(0.1)))
	rw.transform.basis = Basis(Vector3.FORWARD, deg_to_rad(90.0))
	# the door inside (9; −123): plain boards, a ring handle
	b.box(Vector3(9.0, FLC + 1.35, CZ_S - CT - 0.04), Vector3(1.2, 2.7, 0.05), Color("#4A3424"), 0.0, false)
	var dh: MeshInstance3D = b.torus_at(Vector3(9.4, FLC + 1.2, CZ_S - CT - 0.08), 0.04, 0.055, _mat(BO.IRON))
	dh.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	_altar()
	_glass()
	_slabs()
	_board()
	_bell_and_benches()
	var o1: Node = b._omni(Vector3(9.0, FLC + 2.6, -127.0), Color("#E4E6EA"), 0.55, 8.0, false)
	var o2: Node = b._omni(Vector3(9.0, FLC + 3.2, -130.6), Color("#D8DCEC"), 0.45, 4.0, false)
	# the CHAP-03 screen (slabs from above): the room light low, the morning light from the round east window falls
	# across the arc of slabs — light slabs, dark joints, the corners in shade (a real picture, not a flat floor)
	for o in [o1, o2]:
		_add_list_meta(o, "hide_for", ["state:chap_slabs"])
	var sl := _show_node(["state:chap_slabs"], b._geo)
	var pv: Node3D = b._geo
	b._geo = sl
	b._omni(Vector3(9.0, FLC + 2.4, -128.0), Color("#C8CCD8"), 0.18, 6.0, false)
	b._spot(Vector3(CX1 - CT - 0.1, wy, -126.0), Vector3(8.6, FLC, -129.3), Color("#FFE2B8"), 4.2, 24.0, true, 9.0)
	b._geo = pv


## 14.3a п. 4, 5 (6.6, 6.7): the chapel door's lock is a round one of three concentric rings in place of the middle
## plate (the zone 4 blockout had three dots; the painted zone 4 dusk already has the rings — the signs are a layer);
## the dial's noon line from the centre to the north hole (towards the chapel) and the thin seam of the smooth lid.
func _chapel_lock_and_noon_line() -> void:
	var g: Node3D = b.get_node("Geometry").get_node_or_null("Room_garden")
	if g == null:
		return
	for c in _all_nodes(g, []):
		if c is MeshInstance3D and c.mesh is CylinderMesh and absf((c.mesh as CylinderMesh).top_radius - 0.07) < 0.001 \
				and absf(c.position.y - 1.65) < 0.02 and absf(c.position.z - (CZ_S + 0.11)) < 0.02:
			c.free()
	var prev: Node3D = b._geo
	b._geo = g
	var br: StandardMaterial3D = b._mat2(BO.BRASS.darkened(0.15), 0.35, 0.8)
	var lc := Vector3(9.0, 1.65, CZ_S + 0.1)
	b._obj = "chapel_lock"
	b.disc(lc, 0.21, 0.02, 180.0, Color("#2A2620"))
	for r in [0.2, 0.145, 0.09]:
		var t: MeshInstance3D = b.torus_at(lc + Vector3(0, 0, 0.012), r - 0.045, r, br)
		t.transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	b.cyl(lc + Vector3(0, 0, 0.012), 0.04, 0.01, BO.BRASS, false, 16).transform.basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	b.box(lc + Vector3(0, 0.15, 0.03), Vector3(0.008, 0.11, 0.004), Color("#1A1612"), 0.0, false)        # the engraved shadow line, top
	b._obj = "dial"
	var dc := Vector3(9.0, 1.006, -109.3)
	b.box(dc + Vector3(0, 0, -0.11), Vector3(0.012, 0.002, 0.2), Color("#1A1612"), 0.0, false)          # noon line → the north hole
	var seam: MeshInstance3D = b.torus_at(dc, 0.192, 0.198, _mat(Color("#3A3020")))
	seam.scale = Vector3(1, 0.1, 1)
	b._obj = ""
	b._geo = prev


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
		push_warning("blockout_zone5: box %s %s not found under %s" % [center, size, parent.name])
	return n


## Altar (9; −130.8), 1.0 m, with the swivel mirror on two graduated limbs (1.3 m); the step in front (v0.3,
## (9; −130.2), 0.15 — the carved line is a layer).
func _altar() -> void:
	var a := Vector3(9.0, FLC, -130.8)
	b._obj = "chap_altar"
	b.box(a + Vector3(0, 0.47, 0), Vector3(1.5, 0.94, 0.75), Color("#A49E92"))
	b.box(a + Vector3(0, 0.97, 0), Vector3(1.66, 0.06, 0.86), Color("#B2AC9F"), 0.0, false)
	b.box(Vector3(9.0, FLC + 0.075, -130.2), Vector3(1.6, 0.15, 0.4), Color("#9A958A"), 0.0, false)
	var br: StandardMaterial3D = b._mat2(BO.BRASS, 0.3, 0.8, 0.1)
	b.cyl(a + Vector3(0, 1.0, 0), 0.12, 0.03, BO.BRASS, false, 24).material_override = br
	var hl: MeshInstance3D = b.torus_at(a + Vector3(0, 1.04, 0), 0.1, 0.125, br)           # azimuth limb
	hl.name = "limb_az"
	for sx in [-0.2, 0.2]:
		b.box(a + Vector3(sx, 1.17, 0), Vector3(0.02, 0.26, 0.03), BO.BRASS, 0.0, false).material_override = br
	var vl: MeshInstance3D = b.torus_at(a + Vector3(0, 1.3, 0), 0.19, 0.21, br)              # altitude limb
	vl.transform.basis = Basis(Vector3.FORWARD, deg_to_rad(90.0))
	vl.name = "limb_alt"
	var mm: MeshInstance3D = b.disc(a + Vector3(0, 1.3, 0.0), 0.17, 0.015, 200.0, Color("#C9D3D8"))
	mm.material_override = b._mat2(Color("#C9D3D8"), 0.05, 1.0, 0.15)
	mm.transform.basis = mm.transform.basis * Basis(Vector3.RIGHT, deg_to_rad(15.0))
	b._obj = ""
	b.anchor("HS-CHAP-ALTAR", a + Vector3(0, 0.9, 0.3), ["VP-CHAP-1"], _r_for("VP-CHAP-1", a, 16.0))


## Stained glass in the north wall (9; −132), 2.0–4.2 m, 1.4 wide — the hall painting «Сова над озером» (6.8a, 14.3a
## п. 1): its composition fills the top 1.0 m of the window (1.4 × 1.0, the canvas's proportions): the full moon upper
## left (canvas 0.22 / 0.14), the owl on a post right of the middle (eye 0.61 / 0.31), the horizon at 0.58; below it the
## post and the grass go on in lead lines. The mirror grid and the 7 stars (values LL-2, by level) and the lead line are
## layers — only the composition's frame is drawn here.
const GLASS_W := 1.4
const GLASS_COMP_H := 1.0


## Canvas fractions (u from the left, v from the top) of the composition → the window's local x, y (centre = 0).
func glass_uv(u: float, v: float) -> Vector2:
	return Vector2(-GLASS_W * 0.5 + u * GLASS_W, 1.1 - v * GLASS_COMP_H)


func _glass() -> void:
	var gz := CZ_N + CT + 0.03
	var c := Vector3(9.0, FLC + 3.1, gz)
	var lead := Color("#2A2A2E")
	b._obj = "chap_glass"
	b.box(c + Vector3(0, 0, -0.005), Vector3(1.56, 2.36, 0.03), STONE_CH.darkened(0.05), 0.0, false)
	var hz := glass_uv(0.5, 0.58).y
	b.box(c + Vector3(0, (1.1 + hz) * 0.5, 0), Vector3(GLASS_W, 1.1 - hz, 0.01), Color("#5A6E8E"), 0.0, false, 0.7)    # night sky
	b.box(c + Vector3(0, (hz - 1.1) * 0.5, 0), Vector3(GLASS_W, hz + 1.1, 0.01), Color("#8EA07A"), 0.0, false, 0.6)    # grass
	# lead: the window frame, the composition's lower edge, the horizon, a few landscape lines below
	var cb := glass_uv(0.5, 1.0).y
	for y in [1.1, cb, hz, -1.1]:
		b.box(c + Vector3(0, y, 0.008), Vector3(GLASS_W, 0.02, 0.004), lead, 0.0, false)
	for x in [-0.7, 0.7]:
		b.box(c + Vector3(x, 0, 0.008), Vector3(0.02, 2.2, 0.004), lead, 0.0, false)
	for k in 3:
		b.box(c + Vector3(-0.45 + k * 0.45, (cb - 1.1) * 0.5 - 0.1 * k, 0.008), Vector3(0.6, 0.012, 0.004), lead, 0.0, false)
	# the moon (full) upper left, the owl on its post right of the middle
	var mo := glass_uv(0.22, 0.14)
	b.disc(c + Vector3(mo.x, mo.y, 0.014), 0.12, 0.005, 180.0, Color("#EEE6C4"), 0.9)
	var eye := glass_uv(0.61, 0.31)
	b.ellipsoid(c + Vector3(eye.x + 0.02, eye.y - 0.13, 0.012), Vector3(0.1, 0.16, 0.01), Color("#5A4A38"))     # body
	b.ellipsoid(c + Vector3(eye.x + 0.02, eye.y + 0.01, 0.013), Vector3(0.08, 0.07, 0.01), Color("#6A5A44"))    # head
	b.disc(c + Vector3(eye.x, eye.y, 0.02), 0.014, 0.004, 180.0, Color("#F0D890"), 0.6)                       # the eye
	var post_top := eye.y - 0.28
	b.box(c + Vector3(eye.x + 0.02, (post_top - 1.1) * 0.5, 0.01), Vector3(0.05, post_top + 1.1, 0.006), Color("#4A3E30"), 0.0, false)
	b._obj = ""
	b.anchor("HS-CHAP-GLASS", c + Vector3(0, 0, 0.05), ["VP-CHAP-1"], _r_for("VP-CHAP-1", c, 14.0))


## 8 floor slabs in an arc before the altar (x 6…12, z −128.6…−129.6; the signs are a values layer).
func _slabs() -> void:
	var o := Vector2(9.0, -133.6)            # the arc's centre: middle slab at −128.6, ends at x 6 / 12, z −129.6
	var r := 5.0
	var a0 := asin(3.0 / r)
	b._obj = "chap_slabs"
	for k in 8:
		var a := -a0 + 2.0 * a0 * k / 7.0
		var p := Vector2(o.x + sin(a) * r, o.y + cos(a) * r)
		b.box(Vector3(p.x, FLC + 0.003, p.y), Vector3(0.8, 0.008, 0.8), Color("#3A3632"), rad_to_deg(a), false)    # dark joint
		b.box(Vector3(p.x, FLC + 0.006, p.y), Vector3(0.72, 0.01, 0.72), Color("#D2CBBB"), rad_to_deg(a), false)
	b._obj = ""
	b.anchor("HS-CHAP-SLABS", Vector3(9.0, FLC, -129.1), ["VP-CHAP-1"], 1.5)


## Memorial board on the west wall (5; −127), 1.6 m: the brass plate and the photo «Мастерская, 1901» under glass,
## a jar of flowers under it.
func _board() -> void:
	var c := Vector3(CX0 + CT + 0.03, FLC + 1.6, -127.0)
	b._obj = "chap_board"
	b.box(c + Vector3(0, 0, 0), Vector3(0.03, 0.9, 0.62), Color("#4A3A2C"), 0.0, false)
	b.box(c + Vector3(0.02, 0.2, 0), Vector3(0.01, 0.34, 0.5), BO.BRASS.darkened(0.1), 0.0, false)
	b.box(c + Vector3(0.02, -0.2, 0), Vector3(0.01, 0.3, 0.46), Color("#5A5650"), 0.0, false)          # photo
	b._obj = ""
	b.cyl(Vector3(c.x + 0.15, FLC, -127.0), 0.07, 0.22, Color("#B8C8C8"), false, 12)
	for k in 5:
		b.ellipsoid(Vector3(c.x + 0.15 + 0.04 * cos(k * 1.3), FLC + 0.36 + 0.03 * (k % 2), -127.0 + 0.04 * sin(k * 1.3)), Vector3(0.04, 0.04, 0.04), [Color("#C8A040"), Color("#A04050"), Color("#E0D8C8")][k % 3])
	b.anchor("HS-CHAP-BOARD", c, ["VP-CHAP-1"], _r_for("VP-CHAP-1", c, 16.0))


## The bell by the door (12.4; −123.6) at 2.5 m on a bracket, its rope; two short benches (7.0 / 11.0; −127).
func _bell_and_benches() -> void:
	var bl := Vector3(12.4, FLC + 2.5, -123.6)
	b._obj = "chap_bell"
	b.box(Vector3((bl.x + CX1 - CT) * 0.5, bl.y + 0.22, bl.z), Vector3(CX1 - CT - bl.x + 0.05, 0.05, 0.05), BO.IRON, 0.0, false)
	b.cyl(bl + Vector3(0, -0.12, 0), 0.17, 0.3, Color("#8A6A38"), false, 16, 0.08)
	b.capsule(bl + Vector3(0, 0.18, 0), bl + Vector3(0, -1.3, 0), 0.01, _mat(Color("#B0A080")))
	b._obj = ""
	b.anchor("HS-CHAP-BELL", bl, ["VP-CHAP-1"], 0.35)
	for bx in [7.0, 11.0]:
		b.box(Vector3(bx, FLC + 0.44, -127.0), Vector3(1.6, 0.06, 0.4), WOOD_WARM.darkened(0.15))
		for sx in [-0.65, 0.65]:
			b.box(Vector3(bx + sx, FLC + 0.21, -127.0), Vector3(0.06, 0.42, 0.34), WOOD_WARM.darkened(0.3), 0.0, false)


# ================================================================== viewpoints, marks, close-ups

func _viewpoints() -> void:
	var vps: Node3D = b._vps
	b.vp("VP-WORK-0", VP5["VP-WORK-0"].x, VP5["VP-WORK-0"].y, 0.0, false)
	var m: Node3D = vps.get_child(vps.get_child_count() - 1)
	m.set_meta("rooms", ["garden", "shell"])
	m.set_meta("exposure", 1.0)
	m.set_meta("panorama", PANO["VP-WORK-0"])
	b.vp("VP-WORK-1", VP5["VP-WORK-1"].x, VP5["VP-WORK-1"].y, 0.0, true, FLW)
	m = vps.get_child(vps.get_child_count() - 1)
	m.set_meta("rooms", ["workshop", "garden", "shell"])
	m.set_meta("exposure", 1.15)
	m.set_meta("panorama", PANO["VP-WORK-1"])
	b.vp("VP-CHAP-1", VP5["VP-CHAP-1"].x, VP5["VP-CHAP-1"].y, 0.0, true, FLC)
	m = vps.get_child(vps.get_child_count() - 1)
	m.set_meta("rooms", ["chapel", "garden"])
	m.set_meta("exposure", 1.15)
	m.set_meta("panorama", PANO["VP-CHAP-1"])
	# A5: the day twins of the zone 4 dusk viewpoints — same place, same rooms, the morning light
	for id in ["VP-GARD-1", "VP-MAZE-C"]:
		b.vp(id + "-DAY", VP5[id].x, VP5[id].y, 0.0, false)
		m = vps.get_child(vps.get_child_count() - 1)
		m.set_meta("rooms", ["garden", "lib", "orangery", "salon", "shell"])
		m.set_meta("exposure", 1.0)
		m.set_meta("panorama", PANO[id + "-DAY"])
		m.set_meta("variant_of", id)
	# VP-WORK-0 hot spots (5.1)
	b.anchor("HS-WORK0-DOOR", Vector3(DOOR_X, 1.25, WZ_S - 0.1), ["VP-WORK-0"], _r_for("VP-WORK-0", Vector3(DOOR_X, 0, WZ_S), 16.0))
	b.anchor("HS-WORK0-SECWIN", Vector3(17.06, 2.5, -66.0), ["VP-WORK-0"], 0.7)
	# marks: WORK-0 → GARD-1 north round the annex (~35°), → ALLEY-1 south (~180°), → WORK-1 the door
	b.anchor("exit:VP-WORK-0>VP-GARD-1", Vector3(21.5, 0.0, -65.4), ["VP-WORK-0"], 0.6)
	b.anchor("exit:VP-WORK-0>VP-ALLEY-1", Vector3(19.3, 0.0, -59.0), ["VP-WORK-0"], 0.6)
	b.anchor("exit:VP-WORK-0>VP-WORK-1", Vector3(DOOR_X, 0.0, -66.9), ["VP-WORK-0"], 0.6)
	_mark("VP-WORK-1", "VP-WORK-0", Vector2(DOOR_X, WZ_S - WT), FLW)
	# GARD-1: the old 96° mark round the wing corner now leads to WORK-0 (4.3); the same spot as the zone 4 one
	var to_corner := (Vector2(19.0, -93.0) - VP5["VP-GARD-1"]).normalized() * 3.45 + VP5["VP-GARD-1"]
	b.anchor("exit:VP-GARD-1>VP-WORK-0", Vector3(to_corner.x, 0.0, to_corner.y), ["VP-GARD-1", "VP-GARD-1-DAY"], 0.6)
	b.anchor("exit:VP-MAZE-C>VP-CHAP-1", Vector3(9.0, 0.0, -119.0), ["VP-MAZE-C", "VP-MAZE-C-DAY"], 0.6)
	_mark("VP-CHAP-1", "VP-MAZE-C", Vector2(9.0, CZ_S - CT), FLC)
	# values seen right on the panoramas (programmer 1): the brass medallions of the four pedestals on VP-MAZE-C (the
	# dusk and the day twin share the point; statues of blockout_zone4.gd: medallion r 0.12 at 0.75 m, facing the
	# centre) and the 8 slabs on VP-CHAP-1, west to east (_slabs)
	var mz := Vector2(9.0, -109.0)
	var sts := {"n": Vector2(11.0, -114.5), "e": Vector2(14.5, -109.0), "s": Vector2(7.0, -103.5), "w": Vector2(3.5, -109.0)}
	for k in sts:
		var st: Vector2 = sts[k]
		var toc := (mz - st).normalized()
		b.anchor("maze_medal_" + str(k), Vector3(st.x + toc.x * 0.36, 0.75, st.y + toc.y * 0.36), ["VP-MAZE-C"], 0.12)
	var a0 := asin(3.0 / 5.0)
	for k in 8:
		var a := -a0 + 2.0 * a0 * k / 7.0
		b.anchor("chap_slab_%d" % (k + 1), Vector3(9.0 + sin(a) * 5.0, FLC + 0.006, -133.6 + cos(a) * 5.0), ["VP-CHAP-1"], 0.36)


func _cu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, key: String, light: Dictionary = {}) -> void:
	b.cu_camera(id, pos, look, fov, Vector2i(1600, 720), light, true)
	var m: Node3D = b._closeups.get_child(b._closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("vp", key)


func _closeups() -> void:
	# the workshop (5.1, 5.2)
	_cu("cu_work_door", Vector3(DOOR_X, 1.45, WZ_S + 1.15), Vector3(DOOR_X, 1.15, WZ_S), 50.0, ["garden"], "VP-WORK-0")
	var v := Vector3(21.9, FLW + 1.1, -73.6)
	_cu("cu_work_vice", v + Vector3(-0.75, 0.45, 0.45), v, 36.0, ["workshop"], "VP-WORK-1")
	var g := Vector3(21.85, FLW + 0.95, -71.6)
	# 14.3a п. 2: the front edge with the drawer (HS-WORK-DRAWER) under the gnomon on its cloth
	_cu("cu_work_bench", Vector3(20.55, FLW + 1.3, -71.25), Vector3(21.45, FLW + 0.84, -71.6), 50.0, ["workshop"], "VP-WORK-1")
	var c := Vector3(21.5, FLW + 0.95, -69.0)
	_cu("cu_work_cipher", c + Vector3(-1.15, 0.5, -0.35), c, 46.0, ["workshop"], "VP-WORK-1")
	var a := Vector3(17.9, FLW + 1.1, -74.0)
	_cu("cu_work_automaton", a + Vector3(0.9, 0.1, 1.3), a + Vector3(0, -0.05, 0), 50.0, ["workshop"], "VP-WORK-1")
	_cu("cu_work_drive", Vector3(18.3, FLW + 1.45, -71.8), Vector3(WX0, FLW + 1.35, -71.8), 48.0, ["workshop"], "VP-WORK-1")
	# the maze centre by day: the same cameras as zone 4, the morning light; the top view of the plaza for MAZE-02
	# (the statues are sprites turned by the game: their figures are hidden, the pedestals and medallions stay)
	_cu("cu_maze_dial_day", Vector3(9.0, 1.75, -108.2), Vector3(9.0, 0.98, -109.3), 40.0, ["garden"], "VP-MAZE-C-DAY")
	_cu("cu_maze_statues_day", Vector3(12.0, 1.6, -108.0), Vector3(14.5, 1.6, -109.0), 50.0, ["garden"], "VP-MAZE-C-DAY")
	_cu("cu_maze_chapel_day", Vector3(9.0, 1.7, -115.4), Vector3(9.0, 2.2, -123.0), 44.0, ["garden"], "VP-MAZE-C-DAY")
	# 14.3a п. 6: the passage and the chapel door at the top (north), the passage to the gate at the bottom (z −99…−125)
	_cu("cu_maze_top", Vector3(9.0, 26.0, -112.0 + 0.2), Vector3(9.0, 0.0, -112.0), 53.0, ["garden"], "state:maze_top")
	_hide_statue_figures(["state:maze_top"])
	# the chapel (5.4): the CHAP-02 screen (the altar below, the whole glass above), the glass, the slabs from above
	# (CHAP-03), the memorial board (CHAP-04)
	_cu("cu_chap_altar_glass", Vector3(9.0, FLC + 1.9, -126.6), Vector3(9.0, FLC + 2.3, -131.6), 62.0, ["chapel"], "VP-CHAP-1")
	_cu("cu_chap_glass", Vector3(9.0, FLC + 2.4, -128.6), Vector3(9.0, FLC + 3.1, -131.6), 52.0, ["chapel"], "VP-CHAP-1")
	_cu("cu_chap_slabs", Vector3(9.0, FLC + 4.0, -128.2), Vector3(9.0, FLC, -129.5), 66.0, ["chapel"], "state:chap_slabs")
	_cu("cu_chap_board", Vector3(6.4, FLC + 1.55, -127.0), Vector3(CX0 + CT, FLC + 1.55, -127.0), 46.0, ["chapel"], "VP-CHAP-1")


func _hide_statue_figures(keys: Array) -> void:
	for c in _all_nodes(b.get_node("Geometry"), []):
		if str(c.get_meta("obj_id", "")) == "statues" and c is MeshInstance3D and (c.mesh is CapsuleMesh or c.mesh is SphereMesh):
			_add_list_meta(c, "hide_for", keys)


# ================================================================== the morning frame, Ida in the maze, bag icons

const HF := 0.85            # the house's ground floor (blockout_house.gd F)


## Static frame «Утро» `scene_morning2` (2.2 п. 1, DLG-MORN-001): the kitchen by day — the morning sun through the two
## south windows onto the table, breakfast laid (Martha's book, purse and receipts put away), Martha by the range.
## The lamps are out. Key state:morning2 (in DAY_KEYS: the morning sun and the sky instead of the house night).
func _morning_frame() -> void:
	var kit: Node = b.get_node("Geometry").get_node_or_null("Room_kit")
	if kit == null:
		return
	_daylit(["kit", "pass"], "state:morning2", ["marta_book", "receipts"])
	var root := _show_node(["state:morning2"], kit as Node3D)
	var pv: Node3D = b._geo
	b._geo = root
	var tc := Vector3(-8.75, HF, -58.5)
	var top := tc.y + 0.79
	var china := BO.IVORY.lightened(0.05)
	b.box(Vector3(tc.x, top + 0.002, tc.z), Vector3(1.3, 0.004, 0.75), Color("#E8E2D4"), 0.0, false)          # cloth
	for pl in [Vector2(-0.4, 0.22), Vector2(0.35, 0.22), Vector2(-0.4, -0.22)]:
		var pp := Vector3(tc.x + pl.x, top + 0.006, tc.z + pl.y)
		b.cyl(pp, 0.12, 0.012, china, false, 20)
		b.cyl(pp + Vector3(0.17, 0, 0.0), 0.04, 0.07, china, false, 12)                                          # cup
		b.cyl(pp + Vector3(0.17, -0.002, 0.0), 0.065, 0.006, china, false, 16)                                   # saucer
	b.cyl(Vector3(tc.x - 0.4, top + 0.02, tc.z + 0.22), 0.025, 0.04, china, false, 10)                         # egg cup
	b.ellipsoid(Vector3(tc.x - 0.4, top + 0.075, tc.z + 0.22), Vector3(0.022, 0.03, 0.022), Color("#E8D8BC"))  # the egg
	b.box(Vector3(tc.x + 0.05, top + 0.012, tc.z - 0.05), Vector3(0.34, 0.02, 0.2), BO.WALNUT.lightened(0.2), 8.0, false)   # board
	b.ellipsoid(Vector3(tc.x + 0.03, top + 0.07, tc.z - 0.05), Vector3(0.13, 0.06, 0.07), Color("#B87A3C"))   # the loaf
	b.cyl(Vector3(tc.x + 0.3, top + 0.006, tc.z - 0.15), 0.06, 0.03, Color("#EDE2B0"), false, 14)            # butter
	b.cyl(Vector3(tc.x - 0.1, top + 0.006, tc.z + 0.02), 0.035, 0.08, Color("#8A2A2A"), false, 12)      # jam jar
	var tp := Vector3(tc.x + 0.05, top + 0.006, tc.z + 0.12)                                                     # teapot
	b.cyl(tp, 0.085, 0.13, china, false, 16, 0.07)
	b.capsule(tp + Vector3(0.07, 0.06, 0), tp + Vector3(0.15, 0.12, 0), 0.012, _mat(china))
	# daylight in the room: a soft fill and the two window beams onto the table and the floor
	b._omni(Vector3(-8.7, HF + 2.4, -57.0), Color("#F2ECE0"), 0.9, 10.0, false)
	for wx in [-10.25, -7.42]:
		b._spot(Vector3(wx, HF + 2.0, -53.3), Vector3(wx - 0.9, HF + 0.6, -57.5), Color("#FFE8C8"), 2.2, 32.0, true, 7.0)
	# Martha by the range, turned to the table
	var mf: Node3D = b.person("fig_martha", Vector3(-6.75, HF, -57.6), 295.0)
	mf.get_parent().remove_child(mf)
	root.add_child(mf)
	b._geo = pv
	_cu("scene_morning2", Vector3(-9.9, HF + 1.5, -62.2), Vector3(-8.4, HF + 1.05, -54.0), 60.0, ["kit", "pass"], "state:morning2")


## Patch `poker_orangery` on VP-LIV-1 (5.5, 8.1 HS-POKER-AGAIN): the poker left after CONS-01 lies on the floor at
## the orangery threshold until it is taken again (world/patches.yaml). The painted layer is
## art_src/painted/patches/poker_orangery_at_VP-LIV-1.png (the hearth poker's pixels, over the painted room);
## tools/render_patches.sh takes its frame from this blockout poker. Touch: HS-POKER-AGAIN (pano_anchors, locked).
func _poker_orangery() -> void:
	var prev: Node3D = b._geo
	b._room("liv")
	b.patch_begin("poker_orangery", ["VP-LIV-1"], [])
	b.capsule(Vector3(-8.11, HF + 0.012, -83.74), Vector3(-7.73, HF + 0.012, -83.38), 0.012, _mat(BO.IRON.lightened(0.2)))
	b.ellipsoid(Vector3(-8.13, HF + 0.02, -83.76), Vector3(0.025, 0.02, 0.025), BO.BRASS)
	b.patch_end()
	b._geo = prev


## A house room by day for a static frame `key`: its lamps out (lights and glowing shades), the parts `objs` put
## away, the misty veils behind all windows (FACADE) off so that the daylight comes in.
func _daylit(rids: Array, key: String, objs: Array) -> void:
	for rid in rids:
		var rn: Node = b.get_node("Geometry").get_node_or_null("Room_" + str(rid))
		if rn == null:
			continue
		for c in _all_nodes(rn, []):
			if c is Light3D:
				_add_list_meta(c, "hide_for", [key])
			elif c is GeometryInstance3D:
				var mm = (c as GeometryInstance3D).material_override
				if mm is BaseMaterial3D and (mm as BaseMaterial3D).emission_enabled:
					_add_list_meta(c, "hide_for", [key])
			if str(c.get_meta("obj_id", "")) in objs:
				_add_list_meta(c, "hide_for", [key])
	for c in _all_nodes(b.get_node("Geometry"), []):
		if c is Node3D and c.has_meta("hide_for") and "FACADE" in c.get_meta("hide_for"):
			_add_list_meta(c, "hide_for", [key])


## Static frame «Обед» `scene_lunch` (2.2 п. 11, DLG-LUNCH-001…003): the dining room at noon, seen from Clara's
## place at the east end (as the zone 4 supper): daylight from the west window, the lamps out, no place cards;
## one place laid for Clara, the soup tureen and bread; Martha at the far end of the table. Key state:lunch.
func _lunch_frame() -> void:
	var din: Node = b.get_node("Geometry").get_node_or_null("Room_din")
	if din == null:
		return
	var cards := []
	for i in 6:
		cards.append("place_card_%d" % (i + 1))
	_daylit(["din", "hall", "pass"], "state:lunch", cards)
	var root := _show_node(["state:lunch"], din as Node3D)
	var pv: Node3D = b._geo
	b._geo = root
	var tc := Vector3(-9.8, HF, -75.1)
	var top := tc.y + 0.77
	var china := BO.IVORY.lightened(0.05)
	var me := tc + Vector3(1.6, 0.0, 0.0)
	b.cyl(Vector3(me.x, top, me.z), 0.13, 0.012, china, false, 20)                                             # Clara's plate
	b.cyl(Vector3(me.x, top + 0.012, me.z), 0.09, 0.03, china.darkened(0.04), false, 20)                      # soup plate
	b.cyl(Vector3(me.x, top + 0.034, me.z), 0.078, 0.012, Color("#C89A5A"), false, 16)                        # the soup
	b.box(Vector3(me.x, top + 0.004, me.z - 0.2), Vector3(0.02, 0.006, 0.18), BO.IRON.lightened(0.5), 0.0, false)   # spoon
	b.cyl(Vector3(me.x - 0.05, top, me.z + 0.22), 0.03, 0.13, Color("#C9D4D6"), false, 10)                    # glass
	b.cyl(Vector3(tc.x + 0.6, top, tc.z), 0.15, 0.16, china, false, 20, 0.12)                                 # tureen
	b.ellipsoid(Vector3(tc.x + 0.6, top + 0.19, tc.z), Vector3(0.12, 0.05, 0.12), china)
	b.box(Vector3(tc.x + 0.1, top + 0.012, tc.z + 0.25), Vector3(0.3, 0.02, 0.18), BO.WALNUT.lightened(0.2), -10.0, false)
	b.ellipsoid(Vector3(tc.x + 0.1, top + 0.06, tc.z + 0.25), Vector3(0.12, 0.05, 0.06), Color("#B87A3C"))    # bread
	# noon daylight: a soft fill and the beam of the west window onto the table
	b._omni(Vector3(-9.0, HF + 2.4, -75.1), Color("#F2EEE6"), 1.4, 11.0, false)
	b._spot(Vector3(-14.6, HF + 2.2, -75.0), Vector3(-10.5, HF + 0.6, -75.4), Color("#FFF0DC"), 2.4, 30.0, true, 8.0)
	var mf: Node3D = b.person("fig_martha", Vector3(-12.2, HF, -76.2), 100.0)
	mf.get_parent().remove_child(mf)
	root.add_child(mf)
	b._geo = pv
	_cu("scene_lunch", Vector3(-6.9, HF + 1.28, -75.1), Vector3(-11.8, HF + 0.85, -75.1), 50.0, ["din", "hall", "pass"], "state:lunch")


## Ida at the maze centre (EV-IDA-MAZE, 9.5, B11): a sprite at (12,5; −104,5) between the east and south guardians,
## by the passage to the gate, 4.9 m from VP-MAZE-C, turned to the viewpoint; asters from the garden in her hands.
## Bible 4: small, short dark hair, knitted cardigan, midi skirt, blouse with a round collar, dust sleeves, the
## brooch «a pendulum in a square». Rendered with the morning light (VP-MAZE-C-DAY); the sprite's vp is VP-MAZE-C.
func _ida_maze() -> void:
	var pos := Vector3(12.5, BO.h(12.5, -104.5), -104.5)
	var fig: Node3D = b.person("fig_ida", pos, 315.0)
	fig.name = "ida_maze"
	fig.set_meta("sprite", "ida_maze")
	fig.set_meta("figure", "fig_ida")
	fig.set_meta("anchor", "NPC-MAZE-IDA")
	fig.set_meta("vps", ["VP-MAZE-C-DAY"])
	fig.set_meta("tap", false)
	var skin := _mat(Color("#E2C4AC"))
	var hair := _mat(Color("#2A2220"))
	var cardigan := _mat(Color("#6A5A48"))
	var skirt := _mat(Color("#3A3E4A"))
	b._part_capsule(fig, Vector3(-0.07, 0.05, 0), Vector3(-0.07, 0.42, 0), 0.045, _mat(Color("#2A2624")))        # stockings
	b._part_capsule(fig, Vector3(0.07, 0.05, 0), Vector3(0.07, 0.42, 0), 0.045, _mat(Color("#2A2624")))
	b._part_cone(fig, Vector3(0, 0.36, 0), 0.24, 0.15, 0.56, skirt)                                              # midi skirt
	b._part_capsule(fig, Vector3(0, 0.92, 0), Vector3(0, 1.24, 0), 0.155, cardigan)                               # cardigan
	b._part_box(fig, Vector3(0, 1.27, -0.13), Vector3(0.11, 0.05, 0.03), _mat(BO.IVORY), 0.0)                   # round collar
	b._part_sphere(fig, Vector3(0.07, 1.16, -0.15), Vector3(0.018, 0.018, 0.008), _mat2(BO.BRASS))             # the brooch
	b._part_capsule(fig, Vector3(-0.19, 1.24, 0), Vector3(-0.12, 0.96, -0.16), 0.05, cardigan)                    # arms to the flowers
	b._part_capsule(fig, Vector3(0.19, 1.24, 0), Vector3(0.1, 0.98, -0.17), 0.05, cardigan)
	b._part_capsule(fig, Vector3(-0.12, 0.98, -0.16), Vector3(-0.05, 0.98, -0.2), 0.042, _mat(Color("#C9C4B6"))) # dust sleeves
	b._part_capsule(fig, Vector3(0.1, 1.0, -0.17), Vector3(0.04, 0.99, -0.2), 0.042, _mat(Color("#C9C4B6")))
	b._part_sphere(fig, Vector3(0, 1.42, 0), Vector3(0.095, 0.115, 0.095), skin)
	b._part_sphere(fig, Vector3(0, 1.47, 0.015), Vector3(0.105, 0.08, 0.105), hair)                             # short dark hair
	b._part_sphere(fig, Vector3(0, 1.41, 0.04), Vector3(0.1, 0.07, 0.08), hair)
	# the asters: stems down from the hands, purple and white heads up to the chin
	b._part_capsule(fig, Vector3(0, 0.82, -0.22), Vector3(0, 1.12, -0.24), 0.03, _mat(Color("#4E6A34")))
	var cols := [Color("#7A4A9A"), Color("#9A6AB8"), Color("#E8E2EE"), Color("#6A3A8A"), Color("#B48AC8")]
	for k in 7:
		var a := TAU * k / 7.0
		b._part_sphere(fig, Vector3(cos(a) * 0.06, 1.15 + 0.03 * sin(a * 2.0), -0.25 + sin(a) * 0.04), Vector3(0.032, 0.028, 0.032), _mat(cols[k % cols.size()]))


func _mat2(c: Color) -> StandardMaterial3D:
	return b._mat2(c, 0.3, 0.8, 0.1)


## Zone 5 bag icons (8.1; items.yaml inspect assets), the same shapes as in the world: the boiler-room key with its
## tag (as on the vice), the sundial's own gnomon (old dark brass) and the spare (bright, new), Veld's seal
## «a pendulum in a square» (face turned to the camera), the fourth brass feather.
func _icon_models5() -> void:
	var root: Node3D = b.get_node_or_null("IconModels")
	if root == null:
		return
	var prev: Node3D = b._geo
	var i := root.get_child_count()
	for asset in ["item_valve_key", "item_gnomon", "item_gnomon_spare", "item_weld_seal", "item_feather4"]:
		var n := Node3D.new()
		n.name = asset
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		b._geo = n
		i += 1
		var o := Vector3.ZERO
		match asset:
			"item_valve_key":
				var steel := _mat(BO.IRON.lightened(0.45))
				b.box(o, Vector3(0.16, 0.012, 0.012), BO.IRON.lightened(0.45), 0.0, false).material_override = steel     # shank
				b.box(o + Vector3(0.07, 0, 0.025), Vector3(0.03, 0.012, 0.05), BO.IRON.lightened(0.45), 0.0, false).material_override = steel  # bit
				b.torus_at(o + Vector3(-0.1, 0, 0), 0.015, 0.027, steel)                                          # bow
				b.capsule(o + Vector3(-0.1, 0, 0.027), o + Vector3(-0.08, 0, 0.07), 0.002, _mat(Color("#8A7A5A")))   # string
				b.box(o + Vector3(-0.065, 0, 0.095), Vector3(0.06, 0.003, 0.04), BO.IVORY.darkened(0.08), 15.0, false)  # tag
				b.box(o + Vector3(-0.065, 0.003, 0.095), Vector3(0.026, 0.002, 0.018), BO.INK, 15.0, false)       # a boiler, drawn
			"item_gnomon", "item_gnomon_spare":
				var col: Color = BO.BRASS.darkened(0.35) if asset == "item_gnomon" else BO.BRASS.lightened(0.08)
				var bm: StandardMaterial3D = b._mat2(col, 0.45 if asset == "item_gnomon" else 0.25, 0.8, 0.1)
				var pm := PrismMesh.new()
				pm.left_to_right = 0.0
				pm.size = Vector3(0.2, 0.11, 0.008)
				var gm: MeshInstance3D = b._mesh(pm, Transform3D(Basis(), o + Vector3(0, 0.055, 0)), col)
				gm.material_override = bm
				b.box(o + Vector3(-0.11, 0.0, 0), Vector3(0.04, 0.04, 0.04), col, 0.0, false).material_override = bm   # square heel
			"item_weld_seal":
				var s := Node3D.new()
				var d := Vector3(-0.45, 0.62, 0.64).normalized()                     # render_icons.gd view direction
				# the face (+y) half-way to the camera: the engraving and the handle both read
				s.transform = Transform3D(Basis(Quaternion(Vector3.UP, (d + Vector3.UP * 0.35).normalized())), o)
				n.add_child(s)
				b._geo = s
				var bm: StandardMaterial3D = b._mat2(BO.BRASS, 0.3, 0.85, 0.1)
				b.cyl(Vector3(0, -0.075, 0), 0.012, 0.06, BO.BRASS, false, 14).material_override = bm            # handle
				b.ellipsoid(Vector3(0, -0.08, 0), Vector3(0.02, 0.016, 0.02), BO.BRASS).material_override = bm
				b.cyl(Vector3(0, -0.018, 0), 0.03, 0.018, BO.BRASS, false, 24).material_override = bm           # the face (+y)
				var ink := BO.INK
				for e in [Vector3(0, 0.0005, -0.016), Vector3(0, 0.0005, 0.016)]:
					b.box(e, Vector3(0.034, 0.002, 0.003), ink, 0.0, false)                                     # the square
				for e in [Vector3(-0.016, 0.0005, 0), Vector3(0.016, 0.0005, 0)]:
					b.box(e, Vector3(0.003, 0.002, 0.034), ink, 0.0, false)
				b.box(Vector3(0, 0.0007, -0.003), Vector3(0.002, 0.002, 0.02), ink, 0.0, false)                  # the pendulum rod
				b.cyl(Vector3(0, 0.0, 0.008), 0.004, 0.002, ink, false, 10)                                       # its bob
			"item_feather4":                                                         # as F2; four notches by the quill
				var bm: StandardMaterial3D = b._mat2(BO.BRASS, 0.28, 0.85, 0.12)
				b.ellipsoid(o + Vector3(0, 0.004, 0), Vector3(0.025, 0.004, 0.08), BO.BRASS).material_override = bm
				for k in 4:
					b.box(o + Vector3(0, 0.008, -0.05 + k * 0.03), Vector3(0.042, 0.001, 0.006), BO.BRASS.darkened(0.35), 0.0, false)
				b.box(o + Vector3(0, 0.004, 0.1), Vector3(0.004, 0.004, 0.05), BO.BRASS.darkened(0.1), 0.0, false)
				for k in 4:
					b.box(o + Vector3(0.004, 0.006, 0.083 + k * 0.009), Vector3(0.006, 0.003, 0.003), BO.INK, 0.0, false)
	b._geo = prev


## Ida's window on the north facade, seen from outside (slice-06 4.4, brief 60.1): above the left library window
## (x 8.1), the doctor's size and height (1.1 × 1.7, sill F2 + 0.9). Built on the face of the wall, not cut through
## it — the room behind stays closed until zone 6 builds it. Dark glass; in its lower half from inside the pale
## tracing sheets show as one pale band (their number is a difficulty value, not readable from the garden).
## No anchor: the window is touched from inside only (HS-IDA-WINDOW, zone 6). The painted dusk VP-GARD-1 and VP-MAZE-C
## are protected (patch ida_window_dusk later — revisit.md).
func _ida_window_out() -> void:
	b._room("shell")
	var c := 8.1
	var f2 := 0.85 + 3.2                                   # blockout_house.gd F2
	var y0 := f2 + 0.9
	var y1 := f2 + 2.6
	var wd := 1.1
	var zf := -84.0                                       # the facade plane (the wall goes inward, +z)
	var fr := _mat(Color("#A9A293"))                      # window frames as blockout_zone4.gd H_FRAME
	b.obox(Vector3(c, (y0 + y1) * 0.5, zf - 0.012), Vector3(wd, y1 - y0, 0.02), Basis(), _mat(Color("#232A33")))
	b.obox(Vector3(c, y0 + (y1 - y0) * 0.22, zf - 0.026), Vector3(wd - 0.16, (y1 - y0) * 0.34, 0.006), Basis(),
		_mat(Color("#B9B29C")))                           # the tracings behind the glass: pale, dimmed by it
	var zo := zf - 0.05
	b.obox(Vector3(c, y1 + 0.045, zo), Vector3(wd + 0.18, 0.09, 0.06), Basis(), fr)
	b.obox(Vector3(c, y0 - 0.045, zo), Vector3(wd + 0.18, 0.09, 0.06), Basis(), fr)
	b.obox(Vector3(c - wd * 0.5 - 0.045, (y0 + y1) * 0.5, zo), Vector3(0.09, y1 - y0, 0.06), Basis(), fr)
	b.obox(Vector3(c + wd * 0.5 + 0.045, (y0 + y1) * 0.5, zo), Vector3(0.09, y1 - y0, 0.06), Basis(), fr)
	b.obox(Vector3(c, (y0 + y1) * 0.5, zo), Vector3(0.04, y1 - y0, 0.04), Basis(), fr)
	b.obox(Vector3(c, y0 + (y1 - y0) * 0.6, zo), Vector3(wd, 0.04, 0.04), Basis(), fr)
	b.obox(Vector3(c, y0 - 0.11, zf - 0.09), Vector3(wd + 0.3, 0.05, 0.18), Basis(), _mat(Color("#8E8778")))   # sill


## The archive window in the north slope of the main roof, outside (slice-07 4.4 / 5.2, brief 63.4): centre (3.0; −81.75)
## on the hip of blockout_house.gd (eave 9.0 at z −84.5; blockout.gd hip() is a truncated pyramid, top 0.255 of the base:
## the slope reaches 13.0 at z −79.66 → 39.5°, 11.27 m there). A roof
## window in the slope plane: a low curb and dark glass on it (the attic behind is built in zone 7). No anchor.
func _archive_skylight_out() -> void:
	b._room("shell")
	var run := 6.5 * (1.0 - 0.18 / 0.7071)                # eave → top edge of the truncated hip
	var th := atan2(4.0, run)
	var n := Vector3(0.0, cos(th), -sin(th))              # the slope's outward normal (north and up)
	var d := Vector3(0.0, sin(th), cos(th))               # up the slope
	var basis := Basis(Vector3(1, 0, 0), n, d)
	var p := Vector3(3.0, 9.0 + 4.0 * (-81.75 + 84.5) / run, -81.75)
	b.obox(p + n * 0.06, Vector3(1.0, 0.16, 1.25), basis, _mat(Color("#5A5650")))            # curb (lead / timber)
	b.obox(p + n * 0.145, Vector3(0.82, 0.02, 1.05), basis, _mat(Color("#232A33")))           # glass
	b.obox(p + n * 0.15, Vector3(0.04, 0.02, 1.05), basis, _mat(Color("#5A5650")))            # glazing bar
