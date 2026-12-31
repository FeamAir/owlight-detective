@tool
extends "res://art_src/blockout.gd"
## Zone 2 blockout: the ground floor of the house (act I) in the same world coordinates as the zone 1 facade
## (art_src/blockout.gd `_house()`): the front door, the ground-floor windows, the terrace glass door and the tower
## stand exactly where zone 1 shows them from outside, so the views out of the windows are the real alley.
## Not part of the game (art_src/ is excluded from export). Rendered by the same scripts as zone 1 with
## `--scene=res://art_src/house_blockout.tscn` (game/tools/render_*.sh render both scenes).
##
## Sources: docs/round-tables/2026-11-30-zone2.md (decisions 1, 3, 6), level-designer.md 2.2 / 2.3 (8 viewpoints,
## objects), designer.md 1.1–1.5 (interior light, palettes, object scale), 3.2 (floor plan), story-bible 7.1 / 7.4.
##
## Floor plan (decided here — level designer's scheme is topological; geometry follows the zone 1 facade):
##   main block x −15…15, z −84…−72: living room (NW, fireplace under the west chimney), dining room (SW),
##     hall (centre, front door S, clock N on the door axis, stairs along the E wall), library (closed, behind the
##     hall and NE), east corridor strip along the facade;
##   west (service) wing x −15…−5.5, z −72…−53: billiard (closed), servery passage, kitchen, pantry (closed);
##   east wing x 9…17, z −84…−44: corridor running south, secretary's office (closed), Tarn's study (S end, terrace
##     door on the W wall, alcove SE, the tower wall intrudes 1 m — the bookcase stands there);
##   annex north of the living room (not seen from zone 1): music salon (closed), orangery (glass).
## Ground floor level F = 0.85 (the porch top in zone 1), ceiling 3.2 m. Rooms are nodes Geometry/Room_<id>; a
## viewpoint renders with its meta `rooms` visible (others hidden: lights of hidden rooms do not count).
## Nodes with meta `show_for` / `hide_for` (viewpoint lists) are toggled per viewpoint (the study door is closed
## from the corridor, open from inside).
## Root meta: interior_lighting (render scripts keep the scene's own ambient/fog), floorplan (rooms, doors,
## windows → tools/pano_bake.py writes data/world/floorplan_f1.json and the pencil map assets/map/map_floor1.png).

const F := 0.85             # ground floor
const CH := 3.2             # ceiling height
const C := F + CH
const TX := 0.35            # exterior wall thickness (inward from the facade plane)
const TI := 0.18            # partition
# zone 3 (slice-03-spec 4.1, 4.4): the second floor over the main body — floor F2 = the hall ceiling, height 3.5 m
# (facade windows 5.8…7.4 m above the ground: with 3.0 m the window head would go into the ceiling); eave at 9.0
const F2 := F + CH
const CH2 := 3.5
const C2 := F2 + CH2
const LIB_WALL := Color("#3B2B21")
const LIB_FLOOR := Color("#3E3024")
const BAIZE := Color("#2F5A3A")
const GAL_WALL := Color("#5B4A3E")
const GAL_PANEL := Color("#3A2C22")
const JUL_WALL := Color("#6A6456")
const BIL_WALL := Color("#3A4A3C")
const UPPER_VPS := ["VP-GAL-1", "VP-JUL-1"]

# palette (designer.md 1.2): four signs per room — wall tone, floor, light temperature, landmark
const HALL_WALL := Color("#8C877C")
const HALL_PANEL := Color("#4B3A2C")
const HALL_TILE_A := Color("#B9B2A3")
const HALL_TILE_B := Color("#4A4540")
const LIV_WALL := Color("#5E6450")
const LIV_FLOOR := Color("#6B5440")
const LIV_RUG := Color("#6E3B2C")
const DIN_WALL := Color("#4E3634")
const DIN_FLOOR := Color("#4A3828")
const KIT_WALL := Color("#CFC6B4")
const KIT_PANEL := Color("#7F8E8F")
const KIT_FLOOR := Color("#8E8578")
const STUDY_WALL := Color("#3A2A20")
const STUDY_FLOOR := Color("#3E3024")
const STUDY_RUG := Color("#5A2C24")             # 06.12: deep madder-red carpet (was green)
const CORR_WALL := Color("#7A7266")
const CORR_RUNNER := Color("#4A3A2C")
const CORE := Color("#5A5048")
const GLASS := Color("#AFC0C4")
const FRAME := Color("#A9A293")          # window frames: IVORY darkened — not the «active» ivory
const FURN := Color("#3B2E24")           # background furniture: matte, darker, less saturated
const FURN_LIGHT := Color("#54443A")
const LEATHER := Color("#5A2E26")
const PAPER := Color("#EDE5CF")          # fresh paper — only on active things
const NEWSPRINT := Color("#BDB6A4")
const COLD := Color("#DDE6EA")
const VELVET := Color("#4A1F24")           # reveal cloth (designer 2.1: dark wine, ≥ 40 % darker than the brass)
const WARM := Color("#F2C98A")

# windows that are real openings: [axis, plane, centre, inward (+1/−1 along the axis), y0, y1, width, room]
const WINDOWS := [
	["z", -72.0, -3.3, -1, 1.89, 3.31, 0.82, "hall"],
	["z", -72.0, 3.3, -1, 1.89, 3.31, 0.82, "hall"],
	["z", -72.0, 5.9, -1, 1.89, 3.31, 0.82, "corr"],
	["z", -72.0, 8.5, -1, 1.89, 3.31, 0.82, "corr"],
	["x", 9.0, -67.83, 1, 1.79, 3.21, 0.82, "corr"],
	["x", 9.0, -63.5, 1, 1.79, 3.21, 0.82, "corr"],
	["x", 9.0, -59.17, 1, 1.79, 3.21, 0.82, "corr"],
	["z", -53.0, -10.25, -1, 1.69, 3.11, 0.82, "kit"],
	["z", -53.0, -7.42, -1, 1.69, 3.11, 0.82, "kit"],
	["z", -53.0, -13.08, -1, 1.69, 3.11, 0.82, "pantry"],
	["x", -15.0, -82.4, 1, 1.8, 3.3, 0.9, "liv"],
	["x", -15.0, -79.6, 1, 1.8, 3.3, 0.9, "liv"],
	["x", -15.0, -75.0, 1, 1.8, 3.3, 0.9, "din"],
	["x", 17.0, -51.5, -1, 1.35, 3.45, 0.75, "study"],
	["z", -84.0, 8.1, 1, 1.89, 3.31, 0.9, "lib"],
	["z", -84.0, 13.9, 1, 1.89, 3.31, 0.9, "lib"],
]

# zone 3, second floor (slice-03 4.1 / 4.4): facade windows = the zone 1 row (x −5.45 / −2.73 / 0 / 2.73), 1.0 × 1.6,
# sill 1.75 above F2 (5.8 m above the ground), head 3.35 (7.4 m); doors of the gallery
const WINDOWS2 := [
	["z", -72.0, -5.45, -1, F2 + 1.75, F2 + 3.35, 1.0, "jul"],
	["z", -72.0, -2.73, -1, F2 + 1.75, F2 + 3.35, 1.0, "gal"],
	["z", -72.0, 0.0, -1, F2 + 1.75, F2 + 3.35, 1.0, "gal"],
	["z", -72.0, 2.73, -1, F2 + 1.75, F2 + 3.35, 1.0, "gal"],
]
const DOORS2 := [
	["x", -4.5, -83.0, 1.0, 2.2, "boundary", "gal", "doc"],
	["x", -4.5, -73.4, 1.0, 2.2, "key", "gal", "jul"],
	["x", 4.5, -83.0, 1.0, 2.2, "boundary", "gal", "ida"],
	["x", 4.5, -74.4, 1.0, 2.2, "boundary", "gal", "nurs"],
]
const ROOMS2 := {
	"gal": [[[-4.5, -84.0], [4.5, -84.0], [4.5, -72.0], [-4.5, -72.0]], "room.gal", "zone"],
	"jul": [[[-15.0, -78.0], [-4.5, -78.0], [-4.5, -72.0], [-15.0, -72.0]], "room.jul", "zone"],
	"doc": [[[-15.0, -84.0], [-4.5, -84.0], [-4.5, -78.0], [-15.0, -78.0]], "room.doc", "zone"],
	"ida": [[[4.5, -84.0], [15.0, -84.0], [15.0, -78.0], [4.5, -78.0]], "room.ida", "closed"],
	"nurs": [[[4.5, -78.0], [15.0, -78.0], [15.0, -72.0], [4.5, -72.0]], "room.nurs", "closed"],
}

# doors: [axis, plane, centre, width, height above F, kind, room a, room b]
# kind (floor plan + map): open / arch / key (needs a key) / event (needs permission) / boundary (closed for the zone)
const DOORS := [
	["z", -72.0, 0.0, 1.6, 2.6, "front", "hall", "outside"],
	["x", -4.5, -80.2, 1.1, 2.25, "open", "hall", "liv"],
	["x", -4.5, -74.9, 1.1, 2.25, "open", "hall", "din"],
	["z", -81.5, -2.9, 1.1, 2.3, "key", "hall", "lib"],
	["x", 4.5, -73.8, 2.0, 2.5, "arch", "hall", "corr"],
	["z", -72.0, -12.4, 1.0, 2.2, "boundary", "din", "bil"],
	["z", -72.0, -7.5, 1.0, 2.2, "open", "din", "pass"],
	["z", -63.0, -7.4, 1.0, 2.2, "open", "pass", "kit"],
	["z", -63.0, -10.9, 0.9, 2.0, "key", "kit", "cellar"],
	["x", -12.0, -58.0, 0.9, 1.8, "key", "kit", "pantry"],
	["x", 11.0, -61.6, 0.95, 2.2, "key", "corr", "sec"],
	["z", -57.0, 10.0, 1.0, 2.25, "key", "corr", "study"],
	["z", -57.0, 15.6, 0.9, 2.2, "key", "study", "sec"],
	["z", -84.0, -12.3, 1.5, 2.4, "boundary", "liv", "salon"],
	["z", -84.0, -7.6, 1.1, 2.3, "event", "liv", "orangery"],
	["x", 9.0, -47.3, 1.6, 1.95, "terrace", "study", "outside"],
]

# rooms: id → [polygon (x, z), name key, state] ; state: zone (walkable) / closed (behind a locked or boundary door)
const ROOMS := {
	"hall": [[[-4.5, -81.5], [4.5, -81.5], [4.5, -72.0], [-4.5, -72.0]], "room.hall", "zone"],
	"liv": [[[-15.0, -84.0], [-4.5, -84.0], [-4.5, -78.0], [-15.0, -78.0]], "room.liv", "zone"],
	"din": [[[-15.0, -78.0], [-4.5, -78.0], [-4.5, -72.0], [-15.0, -72.0]], "room.din", "zone"],
	"pass": [[[-9.5, -72.0], [-5.5, -72.0], [-5.5, -63.0], [-9.5, -63.0]], "room.pass", "zone"],
	"kit": [[[-12.0, -63.0], [-5.5, -63.0], [-5.5, -53.0], [-12.0, -53.0]], "room.kit", "zone"],
	"corr": [[[4.5, -75.0], [11.0, -75.0], [11.0, -57.0], [9.0, -57.0], [9.0, -72.0], [4.5, -72.0]], "room.corr", "zone"],
	"study": [[[9.0, -57.0], [17.0, -57.0], [17.0, -44.0], [9.0, -44.0], [9.0, -51.5], [10.0, -51.5], [10.0, -56.0], [9.0, -56.0]], "room.study", "zone"],
	"lib": [[[-4.5, -84.0], [17.0, -84.0], [17.0, -75.0], [4.5, -75.0], [4.5, -81.5], [-4.5, -81.5]], "room.lib", "closed"],
	"bil": [[[-15.0, -72.0], [-9.5, -72.0], [-9.5, -63.0], [-15.0, -63.0]], "room.bil", "closed"],
	"pantry": [[[-15.0, -63.0], [-12.0, -63.0], [-12.0, -53.0], [-15.0, -53.0]], "room.pantry", "closed"],
	"sec": [[[11.0, -75.0], [17.0, -75.0], [17.0, -57.0], [11.0, -57.0]], "room.sec", "closed"],
	"salon": [[[-15.0, -90.0], [-9.5, -90.0], [-9.5, -84.0], [-15.0, -84.0]], "room.salon", "closed"],
	"orangery": [[[-9.5, -89.0], [-4.5, -89.0], [-4.5, -84.0], [-9.5, -84.0]], "room.orangery", "zone"],
}

# viewpoints: position (x, z) on the floor — the eye is EYE above F (hvp) and the transition marks are placed from it
const VP_POS := {
	"VP-HALL-1": Vector2(0.0, -74.6), "VP-CORR-1": Vector2(10.0, -59.4), "VP-LIV-1": Vector2(-8.4, -81.2),   # spec v2.1 B.1: middle of the room, a step towards the fireplace axis
	"VP-DIN-1": Vector2(-6.2, -75.2), "VP-KIT-1": Vector2(-7.4, -61.3),
	"VP-STUDY-1": Vector2(12.8, -51.0), "VP-STUDY-2": Vector2(15.1, -49.45),
	# zone 3 (slice-03 4.2)
	"VP-LIB-1": Vector2(10.6, -79.6), "VP-GAL-1": Vector2(-0.6, -78.6), "VP-JUL-1": Vector2(-9.8, -75.0),
	"VP-BIL-1": Vector2(-12.3, -64.4),
}
const MARK_PITCH := -24.0       # QA 30.11 M9: a mark and its label are on screen at pitch 0 when facing it
const MARK_FLOOR_DIST := 3.45    # a floor mark this far is at ≈ −24°

var _geo_root: Node3D
var _rooms := {}
var _ops: Array = []
var _plan := {}
var _plan2 := {}


func build() -> void:
	for c in get_children():
		c.free()
	_mats.clear()
	_rooms.clear()
	_ops.clear()
	_plan = {"floor": "f1", "level_y": F, "rooms": [], "doors": [], "windows": [], "stairs": [], "landmarks": []}
	_plan2 = {"floor": "f2", "level_y": F2, "rooms": [], "doors": [], "windows": [], "stairs": [], "landmarks": []}
	_geo = _node("Geometry")
	_geo_root = _geo
	_anchors = _node("Anchors")
	_vps = _node("Viewpoints")
	_people = _node("People")
	_people.visible = false
	_closeups = _node("Closeups")
	_takeables = _node("Takeables")
	_takeables.visible = false
	set_meta("interior_lighting", true)
	_house_environment()
	# the world outside the windows: the zone 1 builders, same coordinates (their anchors name zone 1 viewpoints
	# only, so nothing of them reaches the house data)
	_terrain()
	_ground_paths()
	_gate_and_fence()
	_alley_trees()
	_forecourt_and_fountain()
	_garden_gate()
	_lake_and_pier()
	_trees_around()
	_hills()
	_plan_openings()
	_shell()
	_partitions()
	_hall()
	_corridor()
	_living()
	_dining()
	_kitchen()
	_study()
	_closed_rooms()
	_library()
	_billiard()
	_upper_floor()
	_gallery()
	_julian_room()
	_zone3_patches()
	_annex()
	preload("res://art_src/blockout_zone4.gd").new(self).build_house()   # zone 4 (slice-04 v0.4): own file
	preload("res://art_src/blockout_zone5.gd").new(self).build_house()   # zone 5 (slice-05 v0.3): own file
	preload("res://art_src/blockout_zone6.gd").new(self).build_house()   # zone 6 (slice-06 v0.3): own file
	preload("res://art_src/blockout_zone7.gd").new(self).build_house()   # zone 7 (slice-07 v0.2): own file
	preload("res://art_src/blockout_zone8.gd").new(self).build_house()   # zone 8 (slice-08 v0.2): own file
	preload("res://art_src/blockout_zone9.gd").new(self).build_house()   # zone 9 (slice-09 v0.2): own file
	preload("res://art_src/blockout_zone10.gd").new(self).build_house()   # zone 10 (slice-10 v0.3): own file
	preload("res://art_src/blockout_zone11.gd").new(self).build_house()   # zone 11 (slice-11 v0.2): own file
	preload("res://art_src/blockout_zone12.gd").new(self).build_house()   # zone 12 (slice-12 v0.2): own file
	preload("res://art_src/blockout_zone13.gd").new(self).build_house()   # zone 13 (slice-13 v0.4): own file
	_house_people()
	_workshop_photo()
	_icon_models()
	_house_viewpoints()
	_house_closeups()
	for rid in ROOMS:
		var r: Array = ROOMS[rid]
		_plan["rooms"].append({"id": rid, "name_key": r[1], "state": r[2], "poly": r[0]})
	set_meta("floorplan", _plan)
	for rid in ROOMS2:
		var r: Array = ROOMS2[rid]
		_plan2["rooms"].append({"id": rid, "name_key": r[1], "state": r[2], "poly": r[0]})
	set_meta("floorplan_f2", _plan2)


# ------------------------------------------------------------------ environment (designer.md 1.1)

func _house_environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#8D9CA4")
	sm.sky_horizon_color = Color("#C9CFCD")
	sm.ground_horizon_color = Color("#B8BDB8")
	sm.ground_bottom_color = Color("#6B6F66")
	sm.sky_curve = 0.12
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# interior: a low warm-grey ambient COLOR instead of the sky light (else flat grey rooms), no fog —
	# the misty outside comes from the veils behind the window glass. SSAO is not available in the Compatibility
	# renderer: the ambient occlusion is computed from a depth pass by tools/pano_bake.py (render_panos.gd --ao).
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8A8070")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.fog_enabled = false
	env.fog_density = 0.0
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color("#FFF4E6")
	sun.light_energy = 0.55
	sun.shadow_enabled = true
	sun.shadow_blur = 2.5
	sun.directional_shadow_max_distance = 120.0
	sun.rotation_degrees = Vector3(-38, 150, 0)
	add_child(sun)


# ------------------------------------------------------------------ building blocks

func _room(id: String) -> Node3D:
	if not _rooms.has(id):
		var n := Node3D.new()
		n.name = "Room_" + id
		_geo_root.add_child(n)
		_rooms[id] = n
	_geo = _rooms[id]
	return _geo


func _shell_node() -> Node3D:
	return _room("shell")


func _op(ax: String, at: float, c: float, w: float, y0: float, y1: float) -> void:
	_ops.append({"ax": ax, "at": at, "c": c, "w": w, "y0": y0, "y1": y1})


func _plan_openings() -> void:
	for w in WINDOWS:
		_op(w[0], w[1], w[2], w[6], w[4], w[5])
		_plan["windows"].append({"ax": w[0], "at": w[1], "c": w[2], "w": w[6], "room": w[7]})
	for d in DOORS:
		_op(d[0], d[1], d[2], d[3], F - 0.02, F + float(d[4]))
		_plan["doors"].append({"ax": d[0], "at": d[1], "c": d[2], "w": d[3], "kind": d[5], "a": d[6], "b": d[7]})
	for w in WINDOWS2:
		_op(w[0], w[1], w[2], w[6], w[4], w[5])
		_plan2["windows"].append({"ax": w[0], "at": w[1], "c": w[2], "w": w[6], "room": w[7]})
	for d in DOORS2:
		_op(d[0], d[1], d[2], d[3], F2 + 0.01, F2 + float(d[4]))
		_plan2["doors"].append({"ax": d[0], "at": d[1], "c": d[2], "w": d[3], "kind": d[5], "a": d[6], "b": d[7]})


## Wall in the plane `ax` = at + off (ax "x": runs along z from a0 to a1; "z": along x), thickness t, y0…y1,
## with every opening registered on that plane (within 0.45 m: the faces of a wall see the openings of its line).
func wall(ax: String, at: float, a0: float, a1: float, y0: float, y1: float, t: float, col: Color, off: float = 0.0,
		solid: bool = true, emission: float = 0.0) -> void:
	var lo := minf(a0, a1)
	var hi := maxf(a0, a1)
	var holes: Array = []
	for o in _ops:
		if o["ax"] != ax or absf(float(o["at"]) - at) > 0.45:
			continue
		var h0 := float(o["c"]) - float(o["w"]) * 0.5
		var h1 := float(o["c"]) + float(o["w"]) * 0.5
		if h1 <= lo or h0 >= hi or float(o["y1"]) <= y0 or float(o["y0"]) >= y1:
			continue
		holes.append([maxf(h0, lo), minf(h1, hi), float(o["y0"]), float(o["y1"])])
	holes.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	var cur := lo
	for hle in holes:
		if hle[0] > cur:
			_wall_piece(ax, at + off, cur, hle[0], y0, y1, t, col, solid, emission)
		if hle[2] > y0:
			_wall_piece(ax, at + off, hle[0], hle[1], y0, minf(hle[2], y1), t, col, solid, emission)
		if hle[3] < y1:
			_wall_piece(ax, at + off, hle[0], hle[1], maxf(hle[3], y0), y1, t, col, solid, emission)
		cur = maxf(cur, hle[1])
	if cur < hi:
		_wall_piece(ax, at + off, cur, hi, y0, y1, t, col, solid, emission)


func _wall_piece(ax: String, at: float, a: float, b: float, ya: float, yb: float, t: float, col: Color, solid: bool, emission: float) -> void:
	if b - a < 0.005 or yb - ya < 0.005:
		return
	if ax == "x":
		box(Vector3(at, (ya + yb) * 0.5, (a + b) * 0.5), Vector3(t, yb - ya, b - a), col, 0.0, solid, emission)
	else:
		box(Vector3((a + b) * 0.5, (ya + yb) * 0.5, at), Vector3(b - a, yb - ya, t), col, 0.0, solid, emission)


## Inner faces of a room: walls = [[axis, plane, a0, a1, side (+1/−1: the room's side), exterior?], …]
func _faces(walls: Array, col: Color, y0: float = F, y1: float = C, panel: Color = Color(0, 0, 0, 0), panel_h: float = 0.0) -> void:
	for w in walls:
		var ext: bool = w.size() > 5 and bool(w[5])
		var off := float(w[4]) * ((TX if ext else TI * 0.5) + 0.012)
		wall(w[0], w[1], w[2], w[3], y0, y1, 0.02, col, off, false)
		if panel_h > 0.0:
			wall(w[0], w[1], w[2], w[3], y0, y0 + panel_h, 0.03, panel, off + float(w[4]) * 0.012, false)
			wall(w[0], w[1], w[2], w[3], y0 + panel_h, y0 + panel_h + 0.05, 0.05, panel.darkened(0.25), off + float(w[4]) * 0.02, false)
		# skirting: a dark line where the wall meets the floor (reads as contact shadow too)
		wall(w[0], w[1], w[2], w[3], y0, y0 + 0.12, 0.035, col.darkened(0.45), off + float(w[4]) * 0.014, false)


func _floor(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	box(Vector3((x0 + x1) * 0.5, F - 0.03, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.06, z1 - z0), col)


func _ceiling(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	box(Vector3((x0 + x1) * 0.5, C - 0.03, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.06, z1 - z0), col, 0.0, false)


func _rug(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	box(Vector3((x0 + x1) * 0.5, F + 0.008, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.016, z1 - z0), col, 0.0, false)
	# border one tone darker (no patterns — owner 27.11)
	var b := 0.12
	box(Vector3((x0 + x1) * 0.5, F + 0.012, z0 + b * 0.5), Vector3(x1 - x0, 0.012, b), col.darkened(0.3), 0.0, false)
	box(Vector3((x0 + x1) * 0.5, F + 0.012, z1 - b * 0.5), Vector3(x1 - x0, 0.012, b), col.darkened(0.3), 0.0, false)
	box(Vector3(x0 + b * 0.5, F + 0.012, (z0 + z1) * 0.5), Vector3(b, 0.012, z1 - z0), col.darkened(0.3), 0.0, false)
	box(Vector3(x1 - b * 0.5, F + 0.012, (z0 + z1) * 0.5), Vector3(b, 0.012, z1 - z0), col.darkened(0.3), 0.0, false)


func _spot(pos: Vector3, target: Vector3, col: Color, energy: float, angle: float, shadow: bool = true, rng: float = -1.0) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.spot_angle = angle
	l.spot_angle_attenuation = 0.7
	l.spot_range = pos.distance_to(target) * 1.7 if rng < 0.0 else rng
	l.shadow_enabled = shadow
	var d := (target - pos).normalized()
	l.transform = Transform3D(Basis.looking_at(d, Vector3.FORWARD if absf(d.y) > 0.97 else Vector3.UP), pos)
	_geo.add_child(l)
	return l


func _omni(pos: Vector3, col: Color, energy: float, rng: float, shadow: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = shadow
	_geo.add_child(l)
	return l


## Accent (designer 1.1 п. 3, QA 30.11 M10): a narrow warm spot on an active object, its pool ≈ the object, so the
## object is the brightest thing of its touch zone; aimed from `from` (the side of the viewpoint, above).
func _accent(target: Vector3, r: float, from: Vector3, energy: float = 3.2) -> void:
	var dist := from.distance_to(target)
	_spot(from, target, WARM, energy, rad_to_deg(atan(r * 1.15 / dist)), false, dist * 1.6)


## The point `back` metres from `target` towards the viewpoint and `up` above it (where an accent hangs).
func _toward(target: Vector3, vp_id: String, back: float = 1.5, up: float = 0.9) -> Vector3:
	var e: Vector2 = VP_POS[vp_id]
	var d := Vector2(e.x - target.x, e.y - target.z).normalized() * back
	return Vector3(target.x + d.x, minf(target.y + up, C - 0.1), target.z + d.y)


## A sheet lying flat (drawer of the desk): «Полночь» sketch (owl in profile, numbered circles, the brown cup stain),
## bills (columns of figures), a letter (lines of handwriting), the doorkeeper sketch (an automaton in profile).
func _sketch_sheet(c: Vector3, kind: String) -> void:
	var paper := PAPER.darkened(0.03) if kind != "bills" else Color("#D8D2B8")
	_obj = "drawer_" + kind
	box(c, Vector3(0.21, 0.003, 0.29), paper, 0.0, false, 0.08)
	var ink := Color("#2A2A3A")
	match kind:
		"midnight":
			ellipsoid(c + Vector3(0, 0.003, 0.0), Vector3(0.05, 0.001, 0.07), Color("#3A3A4A"))              # body outline
			ellipsoid(c + Vector3(0, 0.0035, 0.0), Vector3(0.042, 0.001, 0.062), paper)
			box(c + Vector3(0.06, 0.004, -0.02), Vector3(0.03, 0.002, 0.03), ink, 0.0, false)                # square winding head
			for k in 4:
				cyl(c + Vector3(-0.07 + k * 0.045, 0.004, 0.1), 0.012, 0.001, ink, false, 12)                    # numbers in circles
			torus_at(c + Vector3(0.05, 0.004, 0.07), 0.025, 0.033, _mat(Color("#7A5232")))                   # brown cup stain
		"bills":
			for k in 8:
				box(c + Vector3(-0.09 + k * 0.024, 0.003, 0.03), Vector3(0.008, 0.001, 0.18), ink, 0.0, false)
		"letter":
			for k in 7:
				box(c + Vector3(-0.08 + k * 0.026, 0.003, -0.02 + (k % 2) * 0.01), Vector3(0.006, 0.001, 0.2), Color("#2E3F6E"), 0.0, false)
		"doorkeeper":
			box(c + Vector3(0, 0.003, 0.0), Vector3(0.12, 0.001, 0.05), ink, 0.0, false)
			box(c + Vector3(0.07, 0.003, 0.0), Vector3(0.04, 0.001, 0.04), ink, 0.0, false)
			for k in 3:
				cyl(c + Vector3(-0.06 + k * 0.05, 0.004, 0.09), 0.01, 0.001, ink, false, 10)
	_obj = ""


## The winding key of the hall clock (DIN-01): a «butterfly» grip on a square socket shaft.
func _clock_key(c: Vector3, yaw: float = 0.0) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(yaw))
	var bm := _mat2(BRASS, 0.28, 0.85, 0.15)
	obox(c + b * Vector3(0, 0.008, 0.0), Vector3(0.016, 0.016, 0.09), b, bm)                      # shaft
	obox(c + b * Vector3(0, 0.008, 0.05), Vector3(0.026, 0.026, 0.02), b, bm)                     # square socket
	for sx in [-1.0, 1.0]:
		obox(c + b * Vector3(sx * 0.028, 0.008, -0.055), Vector3(0.05, 0.008, 0.04), b * Basis(Vector3.UP, sx * 0.3), bm)   # wings


## The library key (HALL-01): a ring bow with a little book cut out, short bit.
func _lib_key(c: Vector3) -> void:
	var bm := _mat2(BRASS, 0.3, 0.8, 0.15)
	torus_at(c + Vector3(0, 0.006, -0.04), 0.018, 0.03, bm)
	box(c + Vector3(0, 0.007, -0.04), Vector3(0.016, 0.006, 0.012), Color("#2A2620"), 0.0, false)     # the book cut-out
	box(c + Vector3(0, 0.006, 0.01), Vector3(0.012, 0.01, 0.06), BRASS, 0.0, false)
	box(c + Vector3(0.012, 0.006, 0.035), Vector3(0.016, 0.01, 0.016), BRASS, 0.0, false)


## The card from the clock: a card with Tarn's pen drawing of a feather (no text in the picture).
func _clock_card(c: Vector3) -> void:
	box(c, Vector3(0.08, 0.004, 0.12), IVORY.darkened(0.05), 0.0, false, 0.06)
	box(c + Vector3(0, 0.003, 0), Vector3(0.006, 0.002, 0.08), Color("#2A2A3A"), 0.0, false)
	for k in 5:
		box(c + Vector3(0.012, 0.003, -0.03 + k * 0.015), Vector3(0.018, 0.002, 0.004), Color("#2A2A3A"), 30.0, false)


## The feather of the owl's way (F1): a barred owl feather with a brass tag on the quill.
func _feather(c: Vector3) -> void:
	ellipsoid(c + Vector3(0, 0.004, 0), Vector3(0.025, 0.003, 0.08), Color("#8A7458"))
	for k in 4:
		box(c + Vector3(0, 0.007, -0.05 + k * 0.03), Vector3(0.045, 0.001, 0.008), Color("#4A3A2A"), 0.0, false)
	box(c + Vector3(0, 0.004, 0.1), Vector3(0.004, 0.004, 0.05), IVORY.darkened(0.2), 0.0, false)
	box(c + Vector3(0, 0.006, 0.09), Vector3(0.014, 0.006, 0.014), BRASS, 0.0, false, 0.15)


## A plate on a wall (documents): centre c, outward normal n; u right / v up in the plane (as the viewer sees it).
func _plate(c: Vector3, n: Vector3, u: float, v: float, w: float, h: float, off: float, col: Color, emission: float = 0.0) -> void:
	var right := (-n).cross(Vector3.UP).normalized()
	obox(c + right * u + Vector3.UP * v + n * off, Vector3(w, h, 0.004), Basis(right, Vector3.UP, n), _mat(col, emission))


## Bus timetable (designer 1.3): horizontal sheet in a narrow dark frame, a dark header band with a white bus, the grid
## of 4 columns visible as columns. 0.9 × 0.6 m so it reads from the hall entry.
func _timetable(c: Vector3, n: Vector3) -> void:
	_plate(c, n, 0, 0, 0.92, 0.62, 0.0, WALNUT.darkened(0.2))
	_plate(c, n, 0, 0, 0.86, 0.56, 0.006, PAPER, 0.1)
	_plate(c, n, 0, 0.21, 0.86, 0.13, 0.01, Color("#26303A"))                       # header band
	_plate(c, n, -0.2, 0.21, 0.2, 0.06, 0.014, IVORY, 0.2)                          # the bus body
	for k in 3:
		_plate(c, n, -0.26 + k * 0.05, 0.225, 0.03, 0.022, 0.016, Color("#26303A"))   # windows
	for wx in [-0.26, -0.14]:
		_plate(c, n, wx, 0.175, 0.03, 0.03, 0.016, IVORY, 0.2)                        # wheels
	_plate(c, n, 0.15, 0.21, 0.3, 0.03, 0.014, IVORY, 0.15)                         # the title (engine text in the viewer)
	for k in 5:
		_plate(c, n, -0.43 + 0.86 * (k / 4.0), -0.07, 0.006, 0.42, 0.012, INK)          # columns
	for k in 6:
		_plate(c, n, 0, 0.13 - k * 0.07, 0.86, 0.004, 0.012, INK)                     # rows


## Shop price list (designer 1.3): tall sheet on a nail, folded corner, scales pictogram and the shop name in the
## header, dotted leaders between the goods and the prices.
func _price_list(c: Vector3, n: Vector3) -> void:
	_plate(c, n, 0, 0, 0.36, 0.62, 0.0, PAPER, 0.08)
	_plate(c, n, 0, 0.33, 0.02, 0.02, 0.008, IRON)                                  # the nail
	_plate(c, n, 0.15, -0.28, 0.06, 0.06, 0.004, PAPER.darkened(0.25))              # folded corner
	_plate(c, n, 0, 0.255, 0.12, 0.012, 0.006, INK)                                 # scales: beam
	_plate(c, n, 0, 0.23, 0.01, 0.05, 0.006, INK)                                   # post
	for sx in [-0.05, 0.05]:
		_plate(c, n, sx, 0.235, 0.04, 0.012, 0.006, INK)                              # pans
	_plate(c, n, 0, 0.18, 0.28, 0.035, 0.006, INK)                                  # shop name
	for k in 9:
		var y := 0.11 - k * 0.042
		_plate(c, n, -0.09, y, 0.12, 0.012, 0.006, INK)                               # goods
		for d in 6:
			_plate(c, n, 0.0 + d * 0.016, y, 0.005, 0.005, 0.006, INK)                  # dotted leader
		_plate(c, n, 0.13, y, 0.05, 0.012, 0.006, INK)                                # price


## Art pilot 01 (vision designer 4.1): «Лавка. Цены» as a THING — a cork board in a thin wooden frame, the price list
## pinned to it with two pins (paper texture, a slight tilt, a curled lower corner), a shop receipt and an empty pin
## beside it. The sheet carries no fake ink bars: the engine writes the real text of doc.pricelist on it in the close-up
## (obj price_list_sheet → cu_zones.yaml sheets), RU and EN alike; only the printed scales emblem is part of the paper.
func _price_board(c: Vector3, n: Vector3) -> void:
	var right := (-n).cross(Vector3.UP).normalized()
	var face := Basis(right, Vector3.UP, n)
	_plate(c, n, 0, 0, 0.56, 0.84, 0.0, WALNUT.darkened(0.1))                          # frame
	tquad(c + n * 0.006, 0.5, 0.78, face, _tex_mat("tex_cork.png", Color("#E2D2BA"), Vector2(1.0, 1.55)))
	var keep := _obj
	_obj = "price_list_sheet"
	var tilt := Basis(n, deg_to_rad(-2.0)) * face
	var sc := c + n * 0.012 + Vector3.UP * 0.03 + right * -0.02
	tquad(sc, 0.34, 0.6, tilt, _tex_mat("tex_paper.png", Color("#F4ECD8"), Vector2.ONE, 0.12))
	_obj = keep
	var tu := tilt * Vector3.RIGHT
	var tv := tilt * Vector3.UP
	# the printed emblem: scales (the shop's sign) at the top of the sheet
	for e in [[0.0, 0.245, 0.11, 0.01], [0.0, 0.222, 0.008, 0.045]]:
		obox(sc + tu * float(e[0]) + tv * float(e[1]) + n * 0.002, Vector3(float(e[2]), float(e[3]), 0.002), tilt, _mat(INK))
	for sx in [-0.05, 0.05]:
		obox(sc + tu * sx + tv * 0.228 + n * 0.002, Vector3(0.036, 0.01, 0.002), tilt, _mat(INK))
	# curled lower right corner: a small lighter triangle-ish fold lifted off the cork
	obox(sc + tu * 0.15 + tv * -0.282 + n * 0.008, Vector3(0.05, 0.05, 0.002), Basis(tu, deg_to_rad(-25.0)) * tilt, _mat(PAPER.darkened(0.12)))
	# pins: red and brass heads with a short shadowed stem
	for pin in [[-0.13, 0.27, Color("#A8322A")], [0.13, 0.272, Color("#B08A3A")]]:
		var pp: Vector3 = sc + tu * float(pin[0]) + tv * float(pin[1])
		cyl(pp + n * 0.004, 0.002, 0.012, IRON, false, 8).basis = face * Basis(Vector3.RIGHT, PI / 2)
		var hd := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.011
		sm.height = 0.018
		hd.mesh = sm
		hd.position = pp + n * 0.014
		hd.material_override = _mat2(pin[2], 0.35, 0.3 if pin[2] == Color("#B08A3A") else 0.0)
		_geo.add_child(hd)
	# a shop receipt pinned beside (narrow strip, greyer paper) and an empty pin
	var rc := c + n * 0.011 + right * 0.19 + Vector3.UP * -0.24
	var rb := Basis(n, deg_to_rad(4.0)) * face
	tquad(rc, 0.08, 0.2, rb, _tex_mat("tex_paper.png", Color("#D9D2C2")))
	for k in 5:
		obox(rc + rb * Vector3(-0.005, 0.06 - k * 0.025, 0.002), Vector3(0.05, 0.004, 0.002), rb, _mat(Color("#6A6A70")))
	var ep := c + n * 0.016 + right * 0.2 + Vector3.UP * 0.3
	var eh := MeshInstance3D.new()
	var esm := SphereMesh.new()
	esm.radius = 0.01
	esm.height = 0.016
	eh.mesh = esm
	eh.position = ep
	eh.material_override = _mat2(Color("#2E5A7A"), 0.35, 0.0)
	_geo.add_child(eh)


## Postal rates (designer 1.3): square sheet with the toothed edge of a stamp, a post horn, two real stamps.
func _postal(c: Vector3, n: Vector3, wall: Color) -> void:
	_plate(c, n, 0, 0, 0.42, 0.42, 0.0, PAPER, 0.08)
	for k in 14:                                                                  # teeth: wall-coloured notches
		var t := -0.195 + k * 0.03
		for e in [[t, 0.21], [t, -0.21], [0.21, t], [-0.21, t]]:
			_plate(c, n, float(e[0]), float(e[1]), 0.014, 0.014, 0.003, wall)
	torus_at(c + (-n).cross(Vector3.UP).normalized() * -0.08 + Vector3.UP * 0.12 + n * 0.008, 0.03, 0.042, _mat(INK))   # post horn
	_plate(c, n, -0.035, 0.12, 0.05, 0.012, 0.008, INK)
	for k in 2:                                                                   # two stamps in the corner
		_plate(c, n, 0.11 + k * 0.05, 0.13, 0.045, 0.055, 0.008, IVORY)
		_plate(c, n, 0.11 + k * 0.05, 0.13, 0.033, 0.042, 0.01, Color("#8A3A30") if k == 0 else Color("#2E5A7A"))
	for k in 5:
		_plate(c, n, 0, 0.04 - k * 0.045, 0.32, 0.004, 0.006, INK)                   # table rows
	_plate(c, n, 0.02, -0.05, 0.004, 0.2, 0.006, INK)


## The pendulum bob (LIV-02 reward, the same form as the empty hook of the hall clock).
func _bob(base: Vector3) -> void:
	var bm := _mat2(BRASS, 0.28, 0.85, 0.15)
	var d := cyl(base, 0.045, 0.016, BRASS, false, 24)
	d.material_override = bm
	box(base + Vector3(0, 0.02, -0.045), Vector3(0.01, 0.008, 0.03), BRASS, 0.0, false)
	torus_at(base + Vector3(0, 0.022, -0.065), 0.006, 0.013, bm)


## The hand mirror (IT-HAND-MIRROR): oval glass in a brass rim, ivory handle — standing on its rim.
func _mirror(mr: Vector3) -> void:
	disc(mr + Vector3(0, 0.12, 0), 0.075, 0.012, 200.0, Color("#C9D4D6"), 0.25)
	var rim := torus_at(mr + Vector3(0, 0.12, 0), 0.072, 0.082, _mat2(BRASS, 0.3, 0.8, 0.1))
	rim.transform.basis = Basis(Vector3.UP, deg_to_rad(-200.0)) * Basis(Vector3.RIGHT, deg_to_rad(-90.0))
	capsule(mr + Vector3(0, 0.0, 0.0), mr + Vector3(0, 0.05, 0.0), 0.014, _mat(IVORY.darkened(0.1)))


## A photograph rendered from the workshop / album scenes (assets/cu/<name>.jpg) as a material; null until rendered.
func _photo_mat(name: String, rot_deg: float = 0.0) -> StandardMaterial3D:
	var path := "res://assets/cu/%s.jpg" % name
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null or img.is_empty():
		return null
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.6
	m.uv1_scale = Vector3(1, 1, 1)
	return m


## A lamp: emissive shade (warm) + its light. Emissive LAMP boxes are the lamps of the fx masks (flicker).
func _lamp_shade(pos: Vector3, sz: Vector3, energy: float = 2.2) -> void:
	box(pos, sz, LAMP, 0.0, false, energy)


## Door leaf in an opening: state closed / open (swung 100° into `side`) / ajar (25°). hinge −1/+1 along the wall.
func _leaf(ax: String, at: float, c: float, w: float, h: float, state: String, side: int, hinge: int, col: Color, glass: bool = false) -> Node3D:
	var root := Node3D.new()
	_geo.add_child(root)
	var ang := 0.0
	match state:
		"open":
			ang = 100.0
		"ajar":
			ang = 28.0
	var lw := w - 0.04
	var hinge_pt := Vector3(at, F, c + hinge * w * 0.5) if ax == "x" else Vector3(c + hinge * w * 0.5, F, at)
	root.position = hinge_pt
	# local frame: leaf extends from the hinge along −hinge of the wall direction, turns towards `side`
	var along := Vector3(0, 0, 1) if ax == "x" else Vector3(1, 0, 0)
	var normal := Vector3(1, 0, 0) if ax == "x" else Vector3(0, 0, 1)
	var dir := -along * float(hinge)
	var turn := deg_to_rad(ang) * (-1.0 if ax == "x" else 1.0) * float(hinge * side)
	dir = dir.rotated(Vector3.UP, turn)
	var nrm := normal.rotated(Vector3.UP, turn)
	var bas := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var prev := _geo
	_geo = root
	var leaf_c := dir * lw * 0.5 + Vector3(0, h * 0.5, 0)
	obox(leaf_c, Vector3(lw, h - 0.02, 0.05), bas, _mat(col))
	if glass:
		for k in 2:
			obox(leaf_c + Vector3(0, -h * 0.22 + k * h * 0.5, 0), Vector3(lw - 0.2, h * 0.38, 0.06), bas, _mat2(GLASS, 0.05, 0.9, 0.15, 0.4))
	else:
		obox(leaf_c + Vector3(0, h * 0.22, 0), Vector3(lw - 0.24, h * 0.34, 0.06), bas, _mat(col.darkened(0.12)))
		obox(leaf_c - Vector3(0, h * 0.2, 0), Vector3(lw - 0.24, h * 0.34, 0.06), bas, _mat(col.darkened(0.12)))
	_geo = prev
	root.set_meta("normal", nrm)
	return root


## Door casing (walnut trim) on both faces of an opening.
func _casing(ax: String, at: float, c: float, w: float, h: float, half_t: float, col: Color) -> void:
	for s in [-1.0, 1.0]:
		var o: float = at + s * (half_t + 0.025)
		if ax == "x":
			box(Vector3(o, F + h + 0.06, c), Vector3(0.04, 0.12, w + 0.24), col, 0.0, false)
			box(Vector3(o, F + h * 0.5, c - w * 0.5 - 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
			box(Vector3(o, F + h * 0.5, c + w * 0.5 + 0.06), Vector3(0.04, h, 0.12), col, 0.0, false)
		else:
			box(Vector3(c, F + h + 0.06, o), Vector3(w + 0.24, 0.12, 0.04), col, 0.0, false)
			box(Vector3(c - w * 0.5 - 0.06, F + h * 0.5, o), Vector3(0.12, h, 0.04), col, 0.0, false)
			box(Vector3(c + w * 0.5 + 0.06, F + h * 0.5, o), Vector3(0.12, h, 0.04), col, 0.0, false)


## Brass lock plate with a dark keyhole on a closed door (visible on the light: a key is needed).
func _keyhole(pos: Vector3, facing: float) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(-facing))
	var fwd := b * Vector3(0, 0, -1)
	obox(pos, Vector3(0.07, 0.17, 0.015), b, _mat2(BRASS, 0.3, 0.8, 0.12))
	obox(pos + fwd * 0.009 + Vector3(0, 0.012, 0), Vector3(0.016, 0.03, 0.01), b, _mat(Color("#111111")))
	obox(pos + fwd * 0.009 - Vector3(0, 0.012, 0), Vector3(0.008, 0.035, 0.01), b, _mat(Color("#111111")))
	obox(pos + fwd * 0.012 + Vector3(0, 0.1, 0), Vector3(0.05, 0.03, 0.03), b, _mat2(BRASS, 0.3, 0.8, 0.1))   # knob above


## Pictogram of the room of bell k on the board (plate facing east, +x): 0 hall — clock, 1 drawing room — fireplace,
## 2 dining room — cup, 3 study — owl, 4 library — book, 5 billiard — ball, 6 music room — note, 7 upstairs — steps.
func _bell_pictogram(c: Vector3, k: int) -> void:
	box(c, Vector3(0.006, 0.07, 0.17), IVORY.darkened(0.1), 0.0, false, 0.05)
	var g := c + Vector3(0.006, 0, 0)
	var ink := Color("#1E1915")
	match k:
		0:
			box(g + Vector3(0, -0.01, 0), Vector3(0.004, 0.04, 0.014), ink, 0.0, false)
			disc(g + Vector3(0, 0.017, 0), 0.012, 0.004, 90.0, ink)
		1:
			box(g + Vector3(0, 0.018, 0), Vector3(0.004, 0.008, 0.06), ink, 0.0, false)
			for zz in [-0.024, 0.024]:
				box(g + Vector3(0, -0.006, zz), Vector3(0.004, 0.04, 0.01), ink, 0.0, false)
		2:
			box(g + Vector3(0, -0.004, 0), Vector3(0.004, 0.03, 0.028), ink, 0.0, false)
			box(g + Vector3(0, 0.0, 0.022), Vector3(0.004, 0.012, 0.01), ink, 0.0, false)
		3:
			for zz in [-0.013, 0.013]:
				disc(g + Vector3(0, 0.01, zz), 0.01, 0.004, 90.0, ink)
			box(g + Vector3(0, -0.015, 0), Vector3(0.004, 0.02, 0.026), ink, 0.0, false)
		4:
			box(g, Vector3(0.004, 0.04, 0.012), ink, 0.0, false)
			box(g + Vector3(0, 0, 0.018), Vector3(0.004, 0.034, 0.01), ink, 0.0, false)
		5:
			disc(g, 0.016, 0.004, 90.0, ink)
		6:
			disc(g + Vector3(0, -0.014, -0.006), 0.009, 0.004, 90.0, ink)
			box(g + Vector3(0, 0.006, 0.002), Vector3(0.004, 0.036, 0.004), ink, 0.0, false)
		7:
			for st in 3:
				box(g + Vector3(0, -0.015 + st * 0.012, -0.02 + st * 0.014), Vector3(0.004, 0.01, 0.03), ink, 0.0, false)


func _chair(pos: Vector3, facing: float, col: Color = FURN) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(-facing))
	obox(pos + Vector3(0, 0.45, 0), Vector3(0.44, 0.05, 0.44), b, _mat(col))
	obox(pos + b * Vector3(0, 0.75, 0.2), Vector3(0.44, 0.6, 0.05), b, _mat(col))
	for sx in [-0.19, 0.19]:
		for sz in [-0.19, 0.19]:
			obox(pos + b * Vector3(sx, 0.22, sz), Vector3(0.04, 0.44, 0.04), b, _mat(col.darkened(0.2)))


func _table(c: Vector3, sx: float, sz: float, h: float, col: Color, top: Color = Color(0, 0, 0, 0)) -> void:
	box(c + Vector3(0, h - 0.03, 0), Vector3(sx, 0.06, sz), col if top.a == 0.0 else top, 0.0, true)
	for lx in [-1.0, 1.0]:
		for lz in [-1.0, 1.0]:
			box(c + Vector3(lx * (sx * 0.5 - 0.07), (h - 0.06) * 0.5, lz * (sz * 0.5 - 0.07)), Vector3(0.06, h - 0.06, 0.06), col.darkened(0.15), 0.0, false)


## Books as blocks (not single spines): a bookcase against a wall facing `facing`.
func _bookcase(c: Vector3, width: float, height: float, facing: float, rng_seed: int) -> void:
	# 06.12 v2: a real piece of furniture — sides, plinth, cornice, back board, shelf boards 0.36 deep, single books
	# of different heights and colours with gaps, now and then a leaning one or a short lying stack
	var b := Basis(Vector3.UP, deg_to_rad(-facing))
	var fwd := b * Vector3(0, 0, -1)
	var wood := _mat(WALNUT.darkened(0.12))
	var D := 0.38
	obox(c + b * Vector3(0, height * 0.5, 0.17), Vector3(width, height, 0.03), b, wood)                          # back
	for sx in [-1.0, 1.0]:
		obox(c + b * Vector3(sx * (width * 0.5 - 0.025), height * 0.5, 0), Vector3(0.05, height, D), b, wood)   # sides
	obox(c + b * Vector3(0, 0.05, -0.01), Vector3(width, 0.1, D + 0.02), b, wood)                              # plinth
	obox(c + b * Vector3(0, height + 0.05, -0.03), Vector3(width + 0.12, 0.1, D + 0.08), b, wood)             # cornice
	obox(c + b * Vector3(0, height - 0.04, 0), Vector3(width, 0.08, D), b, wood)
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var shelves := int((height - 0.15) / 0.4)
	var tones := [Color("#5A2A22"), Color("#3E4A36"), Color("#2E3A4A"), Color("#6A4A2A"), Color("#4A3B30"), Color("#7A5A3A"), Color("#3A2A2A")]
	for s_ in shelves:
		var y := 0.1 + s_ * 0.4
		obox(c + b * Vector3(0, y, 0), Vector3(width - 0.1, 0.025, D - 0.02), b, wood)                     # shelf board
		var x := -width * 0.5 + 0.06
		while x < width * 0.5 - 0.1:
			if rng.randf() < 0.08:
				x += rng.randf_range(0.08, 0.2)                                                          # a gap
				continue
			var bw := rng.randf_range(0.025, 0.06)
			var bh := rng.randf_range(0.2, 0.34)
			var bd := rng.randf_range(0.17, 0.25)
			var tone: Color = tones[rng.randi() % tones.size()].lightened(rng.randf_range(-0.05, 0.12))
			if rng.randf() < 0.04 and x < width * 0.5 - 0.4:                                            # leaning book
				var lb := b * Basis(Vector3.FORWARD, deg_to_rad(-18.0))
				obox(c + b * Vector3(x + 0.05, y + 0.0125 + bh * 0.48, 0.02), Vector3(bw, bh, bd), lb, _mat(tone))
				x += 0.12
				continue
			if rng.randf() < 0.03 and x < width * 0.5 - 0.35:                                           # lying stack
				for k_ in 3:
					obox(c + b * Vector3(x + 0.13, y + 0.0125 + 0.025 + k_ * 0.045, 0.02), Vector3(0.24, 0.04, bd), b, _mat(tones[(k_ + s_) % tones.size()]))
				x += 0.3
				continue
			obox(c + b * Vector3(x + bw * 0.5, y + 0.0125 + bh * 0.5, 0.17 - 0.015 - bd * 0.5), Vector3(bw - 0.003, bh, bd), b, _mat(tone))
			x += bw


# ------------------------------------------------------------------ shell (exterior, same planes as zone 1)

func _shell() -> void:
	_shell_node()
	var ext := [
		["z", -72.0, -5.5, 9.0, -1],
		["z", -84.0, -15.0, 17.0, 1],
		["x", -15.0, -84.0, -53.0, 1],
		["z", -53.0, -15.0, -5.5, -1],
		["x", -5.5, -72.0, -53.0, -1],
		["x", 9.0, -72.0, -56.0, 1],
		["x", 9.0, -51.5, -44.0, 1],
		["z", -44.0, 9.0, 17.0, -1],
		["x", 17.0, -84.0, -44.0, -1],
	]
	for e in ext:
		wall(e[0], e[1], e[2], e[3], 0.0, C + 0.05, TX, PLASTER, float(e[4]) * TX * 0.5)
	# floor slabs (plinth) and the upper floors as solid volumes (no interior above the ceiling)
	box(Vector3(0, F * 0.5 - 0.03, -78), Vector3(30, F - 0.06, 12), STONE_DARK)
	box(Vector3(-10.25, F * 0.5 - 0.03, -62.5), Vector3(9.5, F - 0.06, 19), STONE_DARK)
	box(Vector3(13, F * 0.5 - 0.03, -64), Vector3(8, F - 0.06, 40), STONE_DARK)
	# zone 3: the main body above the ground floor is built by _upper_floor() (gallery, Julian's room, closed rooms)
	box(Vector3(-10.25, (C + 7.0) * 0.5, -62.5), Vector3(9.5, 7.0 - C, 19), PLASTER.darkened(0.05))
	box(Vector3(13, (C + 7.5) * 0.5, -64), Vector3(8, 7.5 - C, 40), PLASTER)
	# zone 1 exterior details (copied from blockout.gd _house: roofs, chimneys, upper windows, porch, tower)
	box(Vector3(0, 0.4, -71.9), Vector3(30.4, 0.8, 0.2), STONE_DARK, 0.0, false)
	hip(Vector3(0, 9.0, -78), 31.0, 13.0, 4.0, SLATE)
	box(Vector3(-6, 13.6, -78), Vector3(0.9, 2.0, 0.9), BRICK.darkened(0.1))
	box(Vector3(7, 13.6, -79), Vector3(0.9, 2.0, 0.9), BRICK.darkened(0.1))
	# the zone 1 row of 11 upper windows (blockout.gd _house): the four over the gallery and Julian's room are real
	# openings now (WINDOWS2, _upper_floor); the rest stay painted-on panels in front of the closed rooms
	for i in 11:
		if i in [3, 4, 5, 6]:
			continue
		var wx := -15.0 + (i + 0.5) * 30.0 / 11.0
		var lit := i == 8
		box(Vector3(wx, 6.6, -72.0 + 0.06), Vector3(1.0, 1.6, 0.06), IVORY.darkened(0.15), 0.0, false)
		box(Vector3(wx, 6.6, -72.0 + 0.096), Vector3(0.82, 1.42, 0.04), LAMP if lit else Color("#3B4650"), 0.0, false, 1.6 if lit else 0.0)
	for k in 3:
		box(Vector3(0, 0.15 + k * 0.3, -70.2 + k * 0.5 - 0.5), Vector3(4.0 - k * 0.3, 0.3, 1.0), STONE)
	box(Vector3(0, 0.85, -71.3), Vector3(3.6, 0.1, 1.6), STONE_DARK, 0.0, false)
	for sx in [-1.6, 1.6]:
		cyl(Vector3(sx, 0.9, -70.6), 0.16, 2.9, IVORY.darkened(0.1), true, 10)
	box(Vector3(0, 3.9, -71.1), Vector3(4.0, 0.25, 2.0), SLATE)
	box(Vector3(0, 3.6, -71.7), Vector3(0.24, 0.34, 0.24), LAMP, 0.0, false, 2.2)
	gable(Vector3(-10.25, 7.0, -62.5), 19.6, 10.1, 3.0, SLATE, 0.0)
	# r25 (D2/D3): wing roof ridge 12.2 m, hipped south end = gable to the ridge end + square pyramid there
	gable(Vector3(13, 7.5, -66.175), 36.25, 8.6, 4.7, SLATE, 0.0)
	var wing_hip := CylinderMesh.new()
	wing_hip.bottom_radius = 0.7071
	wing_hip.top_radius = 0.0
	wing_hip.height = 1.0
	wing_hip.radial_segments = 4
	wing_hip.rings = 1
	_mesh(wing_hip, Transform3D(Basis.from_scale(Vector3(8.6, 4.7, 8.6)) * Basis(Vector3.UP, deg_to_rad(45)), Vector3(13, 9.85, -48.05)), SLATE)
	_window_col(9.0, -70, -57, 5.8, 3, [])
	cyl(Vector3(-5.35, 0.9, -53.15), 0.06, 6.1, STONE_DARK.darkened(0.2), false, 8)
	var bar := Vector3(-4.95, 0, -52.55)
	cyl(bar, 0.4, 0.92, PLANK.darkened(0.1), true, 14)
	cyl(bar + Vector3(0, 0.915, 0), 0.4, 0.012, WATER.lightened(0.25), false, 18)
	# terrace of the study (seen through its glass door)
	box(Vector3(7.8, 0.2, -47.3), Vector3(2.4, 0.4, 3.2), STONE)
	for zz in [-48.85, -45.75]:
		box(Vector3(7.8, 0.85, zz), Vector3(2.4, 0.06, 0.06), IRON, 0.0, false)
	# clock tower attached to the east wing — intrudes 1 m into the study (x 9…10): the bookcase wall
	box(Vector3(7.75, 12.0, -53.75), Vector3(4.5, 24.0, 4.5), STONE.darkened(0.05))
	box(Vector3(7.75, 24.3, -53.75), Vector3(5.0, 0.6, 5.0), STONE_DARK)
	hip(Vector3(7.75, 24.6, -53.75), 5.0, 5.0, 4.0, SLATE.darkened(0.1))
	disc(Vector3(7.75, 19.5, -51.45), 1.4, 0.08, 180.0, Color("#5A5245"))
	disc(Vector3(7.75, 19.5, -51.4), 1.2, 0.04, 180.0, Color("#6E6556"))
	box(Vector3(7.75, 1.2, -51.47), Vector3(1.1, 2.4, 0.08), WALNUT.darkened(0.1))
	# front door, outer face (closed walnut double door, as in zone 1)
	box(Vector3(0, 2.15, -71.95), Vector3(1.6, 2.6, 0.08), WALNUT, 0.0, false)
	# windows: frame ring outside and inside, glass, a misty veil outside (no fog inside), sill
	for w in WINDOWS:
		_window(w)


func _window(w: Array) -> void:
	var ax: String = w[0]
	var at := float(w[1])
	var c := float(w[2])
	var inward := float(w[3])
	var y0 := float(w[4])
	var y1 := float(w[5])
	var wd := float(w[6])
	var yc := (y0 + y1) * 0.5
	var hh := y1 - y0
	_shell_node()
	var glass_at := at + inward * TX * 0.5
	var fr := _mat(FRAME)
	var pane := _mat2(GLASS, 0.05, 0.9, 0.18, 0.26)
	var veil := _mat2(Color("#CDD3D1"), 1.0, 0.0, 0.35, 0.42)
	for side in [-1.0, 1.0]:
		var o: float = at + inward * (TX * 0.5) + side * (TX * 0.5 + 0.03)
		var bw := 0.09
		if ax == "z":
			obox(Vector3(c, y1 + bw * 0.5, o), Vector3(wd + 2 * bw, bw, 0.05), Basis(), fr)
			obox(Vector3(c, y0 - bw * 0.5, o), Vector3(wd + 2 * bw, bw, 0.05), Basis(), fr)
			obox(Vector3(c - wd * 0.5 - bw * 0.5, yc, o), Vector3(bw, hh, 0.05), Basis(), fr)
			obox(Vector3(c + wd * 0.5 + bw * 0.5, yc, o), Vector3(bw, hh, 0.05), Basis(), fr)
		else:
			obox(Vector3(o, y1 + bw * 0.5, c), Vector3(0.05, bw, wd + 2 * bw), Basis(), fr)
			obox(Vector3(o, y0 - bw * 0.5, c), Vector3(0.05, bw, wd + 2 * bw), Basis(), fr)
			obox(Vector3(o, yc, c - wd * 0.5 - bw * 0.5), Vector3(0.05, hh, bw), Basis(), fr)
			obox(Vector3(o, yc, c + wd * 0.5 + bw * 0.5), Vector3(0.05, hh, bw), Basis(), fr)
	if ax == "z":
		obox(Vector3(c, yc, glass_at), Vector3(wd, hh, 0.02), Basis(), pane)
		obox(Vector3(c, yc, glass_at), Vector3(0.04, hh, 0.04), Basis(), fr)
		obox(Vector3(c, yc + hh * 0.12, glass_at), Vector3(wd, 0.04, 0.04), Basis(), fr)
		obox(Vector3(c, yc, at - inward * 0.45), Vector3(wd + 0.3, hh + 0.3, 0.01), Basis(), veil).set_meta("hide_for", ["FACADE"])
		obox(Vector3(c, y0 - 0.02, at + inward * (TX + 0.08)), Vector3(wd + 0.3, 0.04, 0.18), Basis(), _mat(FRAME.darkened(0.2)))
	else:
		obox(Vector3(glass_at, yc, c), Vector3(0.02, hh, wd), Basis(), pane)
		obox(Vector3(glass_at, yc, c), Vector3(0.04, hh, 0.04), Basis(), fr)
		obox(Vector3(glass_at, yc + hh * 0.12, c), Vector3(0.04, 0.04, wd), Basis(), fr)
		obox(Vector3(at - inward * 0.45, yc, c), Vector3(0.01, hh + 0.3, wd + 0.3), Basis(), veil).set_meta("hide_for", ["FACADE"])
		obox(Vector3(at + inward * (TX + 0.08), y0 - 0.02, c), Vector3(0.18, 0.04, wd + 0.3), Basis(), _mat(FRAME.darkened(0.2)))
	# cold key light through the window: a spot outside, aimed in and down (pool of light on the floor)
	var room: String = w[7]
	if room == "pantry":
		return
	_room(room)
	var inv := Vector3(0, 0, inward) if ax == "z" else Vector3(inward, 0, 0)
	var center := Vector3(c, yc, at) if ax == "z" else Vector3(at, yc, c)
	_spot(center - inv * 2.2 + Vector3(0, 1.3, 0), center + inv * 2.6 + Vector3(0, -yc + F, 0), COLD, 3.2, 38.0, true, 9.0)


func _partitions() -> void:
	_shell_node()
	var lines := [
		["x", -4.5, -84.0, -72.0],
		["z", -81.5, -4.5, 4.5],
		["x", 4.5, -81.5, -72.0],
		["z", -78.0, -15.0, -4.5],
		["z", -75.0, 4.5, 17.0],
		["x", 11.0, -75.0, -57.0],
		["z", -57.0, 9.0, 17.0],
		["z", -72.0, -15.0, -5.5],
		["x", -9.5, -72.0, -63.0],
		["z", -63.0, -15.0, -5.5],
		["x", -12.0, -63.0, -53.0],
	]
	for l in lines:
		wall(l[0], l[1], l[2], l[3], F, C, TI, CORE)


# ------------------------------------------------------------------ hall (room 3): clock on the axis of the door

func _hall() -> void:
	_room("hall")
	_floor(-4.5, 4.5, -81.5, -72.0, HALL_TILE_A)
	# stone checker, 0.6 m flags, two tones (the one allowed «pattern», designer.md 1.1 п. 4)
	var nx := 15
	var nz := 16
	for i in nx:
		for j in nz:
			if (i + j) % 2 == 0:
				continue
			var x := -4.5 + (i + 0.5) * 0.6
			var z := -72.0 - (j + 0.5) * (9.5 / nz)
			box(Vector3(x, F + 0.004, z), Vector3(0.6, 0.008, 9.5 / nz), HALL_TILE_B, 0.0, false)
	_ceiling(-4.5, 4.5, -81.5, -72.0, HALL_WALL.darkened(0.25))
	_geo.get_child(_geo.get_child_count() - 1).set_meta("hide_for", ["VP-GAL-1"])
	_faces([
		["z", -72.0, -4.5, 4.5, -1, true],
		["z", -81.5, -4.5, 4.5, 1],
		["x", -4.5, -81.5, -72.0, 1],
		["x", 4.5, -81.5, -72.0, -1],
	], HALL_WALL, F, C, HALL_PANEL, 1.2)
	# inner face of the front door (closed), door casings
	box(Vector3(0, F + 1.3, -72.38), Vector3(1.6, 2.6, 0.06), WALNUT.darkened(0.05), 0.0, false)
	box(Vector3(0, F + 1.3, -72.42), Vector3(0.03, 2.5, 0.03), Color("#2A1E17"), 0.0, false)
	for sx in [-0.12, 0.12]:
		box(Vector3(sx, F + 1.1, -72.45), Vector3(0.03, 0.14, 0.04), BRASS, 0.0, false)
	_casing("z", -72.0 - TX, 0.0, 1.6, 2.6, 0.02, HALL_PANEL.darkened(0.2))
	_casing("x", -4.5, -80.2, 1.1, 2.25, TI * 0.5, HALL_PANEL.darkened(0.2))
	_casing("x", -4.5, -74.9, 1.1, 2.25, TI * 0.5, HALL_PANEL.darkened(0.2))
	_casing("z", -81.5, -2.9, 1.1, 2.3, TI * 0.5, HALL_PANEL.darkened(0.2))
	# library door (П20): closed walnut, brass plate with the keyhole on the light
	patch_hide_begin(["libdoor_ajar"])
	box(Vector3(-2.9, F + 1.15, -81.38), Vector3(1.08, 2.28, 0.05), WALNUT, 0.0, false)
	box(Vector3(-2.9, F + 1.7, -81.35), Vector3(0.84, 0.7, 0.02), WALNUT.darkened(0.12), 0.0, false)
	box(Vector3(-2.9, F + 0.6, -81.35), Vector3(0.84, 0.8, 0.02), WALNUT.darkened(0.12), 0.0, false)
	_obj = "libdoor_keyhole"
	_keyhole(Vector3(-2.52, F + 1.08, -81.33), 180.0)
	_obj = ""
	patch_end()
	# zone 3 patch libdoor_ajar (slice-03 5.5, after П20): the closed leaf gone, the library shown — its own leaf,
	# ajar 28° on the east hinge (_library: the same leaf VP-LIB-1 sees, decision 42), and in the gap a strip of the
	# library. The patch node has no meshes of its own: the change is the hidden leaf plus the library room.
	patch_begin("libdoor_ajar", ["VP-HALL-1"], [], ["lib"])
	patch_end()
	anchor("HS-HALL-LIBDOOR", Vector3(-2.9, F + 1.15, -81.35), ["VP-HALL-1"], 0.62)
	# corridor arch (E wall, south): an open arch, the corridor beyond in its own light
	box(Vector3(4.5, F + 2.56, -73.8), Vector3(TI + 0.06, 0.12, 2.24), HALL_PANEL.darkened(0.2), 0.0, false)
	# --- the clock (HALL-01): tall dark case on the light wall, ivory dial with a brass ring; glass trunk door —
	# the pendulum rod hangs WITHOUT its bob (the empty hook on the light). Hands stopped at 3:50.
	var ck := Vector3(0, F, -81.25)
	_obj = "clock_case"
	box(ck + Vector3(0, 0.12, 0), Vector3(0.72, 0.24, 0.46), WALNUT.darkened(0.1), 0.0, true)          # plinth
	box(ck + Vector3(0, 0.95, 0), Vector3(0.56, 1.42, 0.36), WALNUT)                                    # trunk
	box(ck + Vector3(0, 1.98, 0), Vector3(0.68, 0.66, 0.42), WALNUT)                                    # hood
	box(ck + Vector3(0, 2.36, 0), Vector3(0.74, 0.1, 0.46), WALNUT.darkened(0.15), 0.0, false)          # cornice
	ellipsoid(ck + Vector3(0, 2.46, 0.02), Vector3(0.12, 0.08, 0.08), WALNUT.darkened(0.15))
	_obj = "clock_dial"
	disc(ck + Vector3(0, 1.98, 0.215), 0.25, 0.02, 180.0, BRASS)
	disc(ck + Vector3(0, 1.98, 0.225), 0.22, 0.02, 180.0, IVORY, 0.12)
	for k in 12:
		var a := TAU * k / 12.0
		box(ck + Vector3(sin(a) * 0.185, 1.98 + cos(a) * 0.185, 0.237), Vector3(0.016, 0.03 if k % 3 else 0.05, 0.004), INK, -rad_to_deg(a), false)
	patch_hide_begin(["clock_18", "clock_19"])
	for hand in [[115.0, 0.11, 0.022], [300.0, 0.17, 0.014]]:            # 3:50 (hour near 4, minute on 10)
		var ha := deg_to_rad(float(hand[0]))
		var hl := float(hand[1])
		obox(ck + Vector3(sin(ha) * hl * 0.5, 1.98 + cos(ha) * hl * 0.5, 0.242), Vector3(float(hand[2]), hl, 0.005),
			Basis(Vector3.FORWARD, -ha), _mat(INK))
	patch_end()
	# zone 3 patches (slice-03 5.5; values EV-EVENING-1.clock 18:00, EV-SUPPER-BELL.clock 19:00): the clock goes
	# again — six, then seven
	for pt in [["clock_18", 180.0], ["clock_19", 210.0]]:
		patch_begin(str(pt[0]), ["VP-HALL-1"], ["cu_hall_clock"])
		for hand in [[float(pt[1]), 0.11, 0.022], [0.0, 0.17, 0.014]]:
			var ha2 := deg_to_rad(float(hand[0]))
			var hl2 := float(hand[1])
			obox(ck + Vector3(sin(ha2) * hl2 * 0.5, 1.98 + cos(ha2) * hl2 * 0.5, 0.242), Vector3(float(hand[2]), hl2, 0.005),
				Basis(Vector3.FORWARD, -ha2), _mat(INK))
		patch_end()
	for wx in [-0.075, 0.075]:                                       # two winding holes
		disc(ck + Vector3(wx, 1.91, 0.238), 0.016, 0.004, 180.0, Color("#1A1A1A"))
	_obj = "clock_trunk_glass"
	box(ck + Vector3(0, 0.98, 0.19), Vector3(0.36, 1.12, 0.012), Color.WHITE, 0.0, false).material_override = _mat2(Color("#C9D4D6"), 0.05, 0.9, 0.0, 0.22)
	_obj = "clock_rod"
	box(ck + Vector3(0, 1.08, 0.08), Vector3(0.012, 0.9, 0.012), BRASS, 0.0, false)                    # pendulum rod
	box(ck + Vector3(0, 0.6, 0.08), Vector3(0.05, 0.04, 0.03), BRASS, 0.0, false, 0.25)                # the empty hook
	torus_at(ck + Vector3(0, 0.56, 0.08), 0.012, 0.024, _mat2(BRASS, 0.3, 0.8, 0.2))
	_obj = ""
	box(ck + Vector3(0, 0.3, 0.17), Vector3(0.3, 0.02, 0.06), WALNUT.darkened(0.3), 0.0, false)        # dark bottom of the trunk
	anchor("HS-HALL-CLOCK", ck + Vector3(0, 1.25, 0.2), ["VP-HALL-1"], 1.15)
	# the bob, once HALL-01 is solved, hangs on the rod (item_layers: show when consumed by PZ-HALL-01)
	take_begin("IT-PENDULUM-BOB", "clock", ["VP-HALL-1"], ["cu_hall_clock"])
	var bob_c := ck + Vector3(0, 0.5, 0.08)
	disc(bob_c, 0.07, 0.022, 180.0, BRASS).material_override = _mat2(BRASS, 0.28, 0.85, 0.2)
	take_end()
	# HALL-01 reveal (state:clock_tray): a tray slides out of the plinth — cloth, the library key, the card, the feather
	var tray := Node3D.new()
	tray.set_meta("show_for", ["state:clock_tray"])
	_geo.add_child(tray)
	var gc := _geo
	_geo = tray
	var tc_ := ck + Vector3(0, 0.2, 0.42)
	_obj = "clock_tray"
	box(tc_ + Vector3(0, -0.02, 0), Vector3(0.54, 0.04, 0.34), WALNUT.lightened(0.05), 0.0, false)
	box(tc_ + Vector3(0, 0.002, 0), Vector3(0.48, 0.008, 0.28), VELVET, 0.0, false)
	for dx in [-0.15, 0.0, 0.15]:
		box(tc_ + Vector3(dx, 0.007, 0), Vector3(0.1, 0.003, 0.16), VELVET.darkened(0.4), 0.0, false)      # the dents
	_geo = gc
	_obj = ""
	take_begin("IT-LIB-KEY", "clock_tray", [], ["cu_hall_clock_tray"])
	_lib_key(tc_ + Vector3(-0.15, 0.008, 0.0))
	take_end()
	take_begin("IT-CLOCK-CARD", "clock_tray", [], ["cu_hall_clock_tray"])
	_clock_card(tc_ + Vector3(0.0, 0.008, 0.0))
	take_end()
	take_begin("IT-OWLPATH", "clock_tray", [], ["cu_hall_clock_tray"])
	_feather(tc_ + Vector3(0.15, 0.008, 0.0))
	take_end()
	_plan["landmarks"].append({"room": "hall", "icon": "clock", "x": 0.0, "z": -81.0})
	# warm lamp on the clock (the attention zone), from the ceiling in front of it
	_spot(Vector3(0, C - 0.15, -78.6), ck + Vector3(0, 1.4, 0), WARM, 5.0, 26.0, true, 6.0)
	# --- painting «Сова над озером» (LL-2) on the W wall: brass frame, dark lake, pale moon, owl silhouette
	var pc := Vector3(-4.5 + TI * 0.5 + 0.04, F + 1.95, -77.55)
	_obj = "painting"
	box(pc, Vector3(0.05, 1.04, 1.34), BRASS, 0.0, false).material_override = _mat2(BRASS, 0.4, 0.7, 0.05)
	box(pc + Vector3(0.02, 0.18, 0), Vector3(0.02, 0.5, 1.18), Color("#5E6B72"), 0.0, false)          # sky (dusk)
	box(pc + Vector3(0.02, -0.24, 0), Vector3(0.02, 0.38, 1.18), LAKE_DUSK, 0.0, false)                  # lake
	box(pc + Vector3(0.025, -0.05, 0), Vector3(0.02, 0.05, 1.18), Color("#2E3A33"), 0.0, false)          # far shore
	disc(pc + Vector3(0.03, 0.3, 0.32), 0.09, 0.01, 90.0, IVORY.darkened(0.08), 0.15)                    # moon
	ellipsoid(pc + Vector3(0.035, 0.08, -0.2), Vector3(0.01, 0.13, 0.08), Color("#17191C"))              # owl body
	ellipsoid(pc + Vector3(0.035, 0.24, -0.2), Vector3(0.01, 0.065, 0.07), Color("#17191C"))
	for tz in [-0.245, -0.155]:
		box(pc + Vector3(0.036, 0.31, tz), Vector3(0.01, 0.05, 0.025), Color("#17191C"), 0.0, false)
	box(pc + Vector3(0.03, -0.12, -0.2), Vector3(0.012, 0.02, 0.3), Color("#2B2420"), 0.0, false)        # branch
	box(pc + Vector3(0.03, -0.56, 0), Vector3(0.015, 0.05, 0.3), IVORY.darkened(0.1), 0.0, false)         # caption plate [LOC-IMG]
	_obj = ""
	anchor("HS-HALL-PAINTING", pc, ["VP-HALL-1"], 0.72)
	_spot(Vector3(-2.2, C - 0.15, -77.55), pc, WARM, 2.4, 24.0, false, 5.0)
	# --- telephone of the shared line and the bus timetable in a frame beside it (one zone, spec 3.2; source of
	# GATE-04) on the N wall between the clock and the stairs
	var ph := Vector3(1.95, F + 1.42, -81.5 + TI * 0.5 + 0.08)
	_obj = "phone"
	box(ph, Vector3(0.24, 0.34, 0.12), WALNUT.darkened(0.05), 0.0, false)
	for bx in [-0.055, 0.055]:
		ellipsoid(ph + Vector3(bx, 0.13, 0.07), Vector3(0.035, 0.035, 0.02), BRASS)
	capsule(ph + Vector3(-0.15, 0.02, 0.06), ph + Vector3(-0.15, -0.14, 0.06), 0.022, _mat(IRON))         # receiver
	box(ph + Vector3(0, -0.24, 0.02), Vector3(0.3, 0.03, 0.18), WALNUT.darkened(0.1), 0.0, false)        # shelf
	var tt := Vector3(1.0, F + 1.6, -81.5 + TI * 0.5 + 0.02)
	_obj = "bus_schedule"
	_timetable(tt, Vector3(0, 0, 1))
	_obj = ""
	anchor("HS-HALL-PHONE", (ph + tt) * 0.5, ["VP-HALL-1"], 0.6)
	_accent((ph + tt) * 0.5, 0.55, _toward((ph + tt) * 0.5, "VP-HALL-1", 1.6, 1.2), 5.0)
	# --- mirror by the coat rack (S wall, between the window and the door)
	var mi_ := Vector3(-2.05, F + 1.65, -72.0 - TX - 0.03)
	_obj = "hall_mirror"
	box(mi_, Vector3(0.6, 0.86, 0.04), WALNUT.darkened(0.1), 0.0, false)
	box(mi_ + Vector3(0, 0, -0.022), Vector3(0.5, 0.76, 0.006), Color("#8E9A9C"), 0.0, false).material_override = _mat2(Color("#8E9A9C"), 0.06, 1.0, 0.05)
	_obj = ""
	anchor("HS-HALL-MIRROR", mi_, ["VP-HALL-1"], 0.4)
	_accent(mi_, 0.38, _toward(mi_, "VP-HALL-1", 1.4, 0.9), 3.0)
	# --- Clara's suitcase by the stairs («пусть постоит у лестницы»)
	var su := Vector3(1.55, F, -77.0)
	_obj = "suitcase"
	obox(su + Vector3(0, 0.2, 0), Vector3(0.62, 0.4, 0.2), Basis(Vector3.UP, 0.35), _mat(Color("#5E4632")))
	obox(su + Vector3(0, 0.43, 0), Vector3(0.14, 0.04, 0.03), Basis(Vector3.UP, 0.35), _mat(Color("#3A2A20")))
	_obj = ""
	anchor("HS-HALL-SUITCASE", su + Vector3(0, 0.22, 0), ["VP-HALL-1"], 0.36)
	# --- coat rack in the SW corner: two coats, one EMPTY hook («саквояж доктора висел здесь», act II)
	var cr := Vector3(-3.85, F, -72.85)
	_obj = "coatrack"
	cyl(cr, 0.04, 1.85, FURN_LIGHT, true, 8)
	cyl(cr, 0.22, 0.04, FURN_LIGHT.darkened(0.2), false, 12)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		capsule(cr + Vector3(0, 1.75, 0), cr + Vector3(cos(a) * 0.2, 1.82, sin(a) * 0.2), 0.012, _mat(FURN_LIGHT))
	capsule(cr + Vector3(0.18, 1.72, 0.06), cr + Vector3(0.2, 0.75, 0.08), 0.13, _mat(Color("#3D4247")))    # grey coat
	capsule(cr + Vector3(-0.12, 1.72, 0.15), cr + Vector3(-0.14, 0.9, 0.17), 0.11, _mat(Color("#4A3F33")))   # brown coat
	_obj = ""
	anchor("HS-HALL-COATRACK", cr + Vector3(0, 1.3, 0), ["VP-HALL-1"], 0.5)
	# --- stairs along the E wall rising north (П21: Veronica keeps the way up; the «palm» mark)
	var sx0 := 3.0
	var sx1 := 4.5 - TI * 0.5
	var z_bot := -75.6
	var z_top := -81.4
	var n_steps := 17
	var run := (z_bot - z_top) / n_steps
	var rise := 3.2 / n_steps
	_obj = "stairs"
	for k in n_steps:
		var z := z_bot - (k + 0.5) * run
		var top := F + (k + 1) * rise
		box(Vector3((sx0 + sx1) * 0.5, (F + top) * 0.5, z), Vector3(sx1 - sx0, top - F, run), WALNUT.darkened(0.1))
		box(Vector3((sx0 + sx1) * 0.5 + 0.05, top + 0.006, z), Vector3(0.8, 0.012, run), LIV_RUG.darkened(0.1), 0.0, false)   # runner
	for k in range(0, n_steps + 1, 3):                                         # balusters
		var z := z_bot - k * run
		cyl(Vector3(sx0 + 0.05, F + k * rise, z), 0.025, 0.9, WALNUT.darkened(0.2), false, 6)
	capsule(Vector3(sx0 + 0.05, F + 0.95, z_bot), Vector3(sx0 + 0.05, F + 0.95 + 3.2, z_top), 0.035, _mat(WALNUT.darkened(0.25)))
	cyl(Vector3(sx0 + 0.05, F, z_bot + 0.1), 0.07, 1.15, WALNUT.darkened(0.25), true, 8)                   # newel post
	_obj = ""
	box(Vector3((sx0 + sx1) * 0.5, C - 0.02, -80.2), Vector3(sx1 - sx0 + 0.1, 0.02, 2.4), Color("#1E1A16"), 0.0, false).set_meta("hide_for", ["VP-GAL-1"])   # stairwell
	# the zone is the upper flight (hit box in hotspots.yaml): Veronica stands at the foot, clear of it (QA M1)
	anchor("HS-HALL-STAIRS", Vector3((sx0 + sx1) * 0.5, F + 2.2, -79.2), ["VP-HALL-1"], 0.9)
	_plan["stairs"].append({"room": "hall", "x0": sx0, "x1": sx1, "z0": z_top, "z1": z_bot, "up": "north", "kind": "event"})
	# chandelier (out of reach, above +40°): the one decorative brass exception
	var ch := Vector3(0, C - 0.7, -76.8)
	capsule(ch, Vector3(0, C, -76.8), 0.012, _mat(IRON))
	torus_at(ch, 0.32, 0.36, _mat(IRON.lightened(0.1)))
	for k in 6:
		var a := TAU * k / 6.0
		_lamp_shade(ch + Vector3(cos(a) * 0.34, 0.08, sin(a) * 0.34), Vector3(0.06, 0.1, 0.06), 2.5)
	_omni(ch + Vector3(0, -0.1, 0), WARM, 0.9, 7.0, false)
	_omni(Vector3(0, F + 2.0, -74.0), Color("#E9E3D8"), 0.35, 8.0, false)              # fill
	_plan["landmarks"].append({"room": "hall", "icon": "stairs", "x": 3.75, "z": -78.5})
	# transition marks on the floor (2.5–3.5 m in front of the eye: below the doors' own zones)
	_mark("VP-HALL-1", "VP-ALLEY-1", Vector2(0, -72.45))
	_mark("VP-HALL-1", "VP-LIB-1", Vector2(-2.9, -81.4))          # zone 3: after П20
	_mark("VP-HALL-1", "VP-GAL-1", Vector2(3.7, -76.0))           # zone 3: the foot of the stairs (П21)
	_mark("VP-HALL-1", "VP-LIV-1", Vector2(-4.5, -80.2))
	_mark("VP-HALL-1", "VP-DIN-1", Vector2(-4.5, -74.9))
	_mark("VP-HALL-1", "VP-CORR-1", Vector2(4.5, -73.8))


## Transition mark (id "exit:<from>><to>") towards `door` (x, z — the doorway or the target): on the floor
## MARK_FLOOR_DIST along the way when the door is farther; else in the doorway, raised so that the mark is at
## MARK_PITCH (QA 30.11 M9: marks at −38° were under the screen edge at the default pitch).
func _mark(from_vp: String, to_vp: String, door: Vector2) -> void:
	var eye: Vector2 = VP_POS[from_vp]
	var d := eye.distance_to(door)
	var p: Vector3
	if d >= MARK_FLOOR_DIST:
		var q := eye + (door - eye).normalized() * MARK_FLOOR_DIST
		p = Vector3(q.x, F2 if from_vp in UPPER_VPS else F, q.y)
	else:
		var gy := F2 if from_vp in UPPER_VPS else F
		p = Vector3(door.x, gy + maxf(0.0, EYE + tan(deg_to_rad(MARK_PITCH)) * d), door.y)
	anchor("exit:%s>%s" % [from_vp, to_vp], p, [from_vp], 0.6)


# ------------------------------------------------------------------ east corridor

func _corridor() -> void:
	_room("corr")
	_floor(4.5, 11.0, -75.0, -72.0, Color("#5C5046"))
	_floor(9.0, 11.0, -72.0, -57.0, Color("#5C5046"))
	_ceiling(4.5, 11.0, -75.0, -72.0, CORR_WALL.darkened(0.25))
	_ceiling(9.0, 11.0, -72.0, -57.0, CORR_WALL.darkened(0.25))
	_faces([
		["z", -75.0, 4.5, 11.0, 1],
		["z", -72.0, 4.5, 9.0, -1, true],
		["x", 4.5, -75.0, -72.0, 1],
		["x", 11.0, -75.0, -57.0, -1],
		["x", 9.0, -72.0, -57.0, 1, true],
		["z", -57.0, 9.0, 11.0, -1],
	], CORR_WALL, F, C, CORR_WALL.darkened(0.3), 0.9)
	box(Vector3(7.6, F + 0.01, -73.5), Vector3(5.6, 0.012, 0.9), CORR_RUNNER, 0.0, false)
	box(Vector3(10.0, F + 0.01, -65.5), Vector3(0.9, 0.012, 16.0), CORR_RUNNER, 0.0, false)
	# the study door (П18): walnut, a brass plate with the keyhole (English lock), under its sconce.
	# Closed from the corridor; open in the study panoramas (hide_for / show_for).
	var sd := Vector3(10.0, F, -57.0 - TI * 0.5 - 0.03)
	_casing("z", -57.0, 10.0, 1.0, 2.25, TI * 0.5, WALNUT.darkened(0.2))
	var closed := Node3D.new()
	closed.set_meta("hide_for", ["VP-STUDY-1", "VP-STUDY-2"])
	_geo.add_child(closed)
	var prev := _geo
	_geo = closed
	_obj = "study_door"
	box(sd + Vector3(0, 1.125, 0), Vector3(0.98, 2.24, 0.05), WALNUT, 0.0, false)
	box(sd + Vector3(0, 1.65, -0.03), Vector3(0.76, 0.75, 0.02), WALNUT.darkened(0.12), 0.0, false)
	box(sd + Vector3(0, 0.55, -0.03), Vector3(0.76, 0.75, 0.02), WALNUT.darkened(0.12), 0.0, false)
	_obj = "study_door_lock"
	_keyhole(sd + Vector3(0.36, 1.05, -0.04), 0.0)
	box(sd + Vector3(0, 1.62, -0.045), Vector3(0.22, 0.07, 0.01), BRASS, 0.0, false, 0.1)                 # name plate
	_obj = ""
	_geo = prev
	var opened := Node3D.new()
	opened.set_meta("show_for", ["VP-STUDY-1", "VP-STUDY-2"])
	_geo.add_child(opened)
	_geo = opened
	_leaf("z", -57.0, 10.0, 1.0, 2.25, "open", -1, -1, WALNUT)
	_geo = prev
	anchor("HS-CORR-STUDYDOOR", sd + Vector3(0, 1.12, -0.05), ["VP-CORR-1"], 0.6)
	_lamp_shade(Vector3(10.0, F + 2.55, -57.0 + TI * 0.5 + 0.1), Vector3(0.16, 0.12, 0.1), 2.4)
	_spot(Vector3(10.0, F + 2.5, -57.6), sd + Vector3(0, 1.0, 0), WARM, 4.5, 26.0, true, 4.0)
	# Felix's door (secretary's office, П27 — locked for the whole zone): its own brass plate
	var fd := Vector3(11.0 - TI * 0.5 - 0.03, F, -61.6)
	_casing("x", 11.0, -61.6, 0.95, 2.2, TI * 0.5, WALNUT.darkened(0.2))
	_obj = "felix_door"
	box(fd + Vector3(0, 1.12, 0), Vector3(0.05, 2.14, 0.93), WALNUT.darkened(0.05), 0.0, false)   # 3 cm gap under it
	_keyhole(fd + Vector3(-0.04, 1.05, 0.34), 270.0)
	# owner note 1 (designer 7): somebody is behind the door — warm light in the gap and on the floor in front of it
	# (a shadow passes along it: fx anchor FX-FELIX-STRIP for the engine), a brass name plate at eye level
	_obj = "felix_light"
	box(fd + Vector3(0.0, 0.02, 0), Vector3(0.05, 0.03, 0.9), LAMP, 0.0, false, 3.0)
	box(fd + Vector3(-0.1, 0.004, 0), Vector3(0.18, 0.004, 0.84), Color("#C89850"), 0.0, false, 0.6)
	_obj = "felix_plate"
	box(fd + Vector3(-0.035, 1.5, 0), Vector3(0.01, 0.07, 0.2), BRASS, 0.0, false, 0.15)
	box(fd + Vector3(-0.041, 1.5, 0), Vector3(0.004, 0.015, 0.14), Color("#3A2A1E"), 0.0, false)    # engraved name (engine text)
	_obj = ""
	_omni(fd + Vector3(-0.25, 0.08, 0), WARM, 0.6, 1.2, false)
	anchor("FX-FELIX-STRIP", fd + Vector3(-0.05, 0.02, 0), ["VP-CORR-1"], 0.45)
	anchor("HS-CORR-SECRDOOR", fd + Vector3(-0.05, 1.1, 0), ["VP-CORR-1"], 0.55)
	# window onto the tower (Q-TOWER): the west window next to the study end
	anchor("HS-CORR-WINDOW", Vector3(9.0 + 0.1, 2.5, -59.17), ["VP-CORR-1"], 0.3)
	_omni(Vector3(10.0, F + 2.4, -66.0), Color("#D8D2C6"), 0.45, 7.0, false)
	_omni(Vector3(7.5, F + 2.4, -73.5), Color("#D8D2C6"), 0.35, 5.0, false)
	_mark("VP-CORR-1", "VP-HALL-1", Vector2(10.0, -72.0))
	_mark("VP-CORR-1", "VP-STUDY-1", Vector2(10.0, -57.2))
	_plan["landmarks"].append({"room": "corr", "icon": "door", "x": 10.0, "z": -58.0})


# ------------------------------------------------------------------ living room (room 4): fireplace

func _living() -> void:
	_room("liv")
	_floor(-15.0, -4.5, -84.0, -78.0, LIV_FLOOR)
	_ceiling(-15.0, -4.5, -84.0, -78.0, LIV_WALL.darkened(0.25))
	_faces([
		["z", -84.0, -15.0, -4.5, 1, true],
		["z", -78.0, -15.0, -4.5, -1],
		["x", -15.0, -84.0, -78.0, 1, true],
		["x", -4.5, -84.0, -78.0, -1],
	], LIV_WALL)
	_rug(-11.6, -5.4, -83.2, -79.6, LIV_RUG)
	_casing("x", -4.5, -80.2, 1.1, 2.25, TI * 0.5, WALNUT.darkened(0.2))
	# --- fireplace on the S wall under the west chimney (spec 3.6): the portal, above it a 3×3 tile panel with the
	# wind rose in the centre (N up, E to the viewer's right = world west), 4 EMPTY sockets N / NE / E / SE (dark,
	# rough plaster); mantel shelf at ~1.95 m with the box (left) and the hand mirror (right); poker on its stand;
	# tiles on the hearth stone and in the firewood basket, wrapped in newspaper (7 October)
	var fx := -6.5
	var fz := -78.0 - TI * 0.5
	box(Vector3(fx, (F + C) * 0.5, fz - 0.45), Vector3(2.6, CH, 0.9), LIV_WALL.darkened(0.18))            # breast
	var face := fz - 0.9
	_obj = "fireplace"
	box(Vector3(fx, F + 0.03, face - 0.4), Vector3(2.2, 0.06, 0.8), STONE)                                 # hearth
	box(Vector3(fx, F + 0.44, face - 0.006), Vector3(1.2, 0.86, 0.012), Color("#141210"), 0.0, false)     # firebox (opening)
	box(Vector3(fx, F + 0.88, face - 0.02), Vector3(1.4, 0.06, 0.04), IRON, 0.0, false)
	box(Vector3(fx, F + 0.12, face - 0.1), Vector3(0.9, 0.12, 0.2), IRON, 0.0, false)                    # grate
	_obj = "tile_frame"
	box(Vector3(fx, F + 1.39, face - 0.004), Vector3(0.9, 0.9, 0.008), Color("#B8AE98"), 0.0, false)       # panel bed
	var cells := {"NW": [1, 1], "N": [0, 1], "NE": [-1, 1], "W": [1, 0], "E": [-1, 0], "SW": [1, -1], "S": [0, -1], "SE": [-1, -1]}
	for dir_ in cells:
		var cx := fx + float(cells[dir_][0]) * 0.27
		var cy := F + 1.39 + float(cells[dir_][1]) * 0.27
		if dir_ in ["N", "NE", "E", "SE"]:
			_obj = "tile_socket_" + dir_
			box(Vector3(cx, cy, face - 0.01), Vector3(0.25, 0.25, 0.012), Color("#5B524A"), 0.0, false)  # rough plaster
			box(Vector3(cx, cy, face - 0.018), Vector3(0.19, 0.19, 0.006), Color("#3A332D"), 0.0, false)
		else:
			_obj = "tile_frame"
			box(Vector3(cx, cy, face - 0.025), Vector3(0.24, 0.24, 0.04), IVORY.darkened(0.04), 0.0, false, 0.05)
			box(Vector3(cx, cy, face - 0.047), Vector3(0.12, 0.022, 0.005), Color("#6E7A86"), 45.0, false)   # ornament stroke
	_obj = "wind_rose"
	box(Vector3(fx, F + 1.39, face - 0.02), Vector3(0.24, 0.24, 0.03), IVORY.darkened(0.12), 0.0, false)
	for k in 4:
		obox(Vector3(fx, F + 1.39, face - 0.04) + Vector3(sin(TAU * k / 4.0), cos(TAU * k / 4.0), 0) * 0.06, Vector3(0.03, 0.1, 0.01),
			Basis(Vector3.FORWARD, -TAU * k / 4.0), _mat(BRASS if k == 0 else Color("#7D7466")))
	_obj = ""
	box(Vector3(fx, F + 1.92, face - 0.14), Vector3(2.1, 0.07, 0.36), WALNUT.darkened(0.05))              # mantel shelf
	box(Vector3(fx, F + 1.84, face - 0.06), Vector3(2.0, 0.1, 0.14), WALNUT.darkened(0.15), 0.0, false)
	anchor("HS-LIV-FIREPLACE", Vector3(fx, F + 0.85, face - 0.1), ["VP-LIV-1"], 1.0)
	_plan["landmarks"].append({"room": "liv", "icon": "fireplace", "x": fx, "z": -79.0})
	# mantel box (LIV-02): walnut with brass inlay points, on the light — viewer's left (world east)
	var mb := Vector3(fx + 0.68, F + 1.955, face - 0.16)
	_obj = "mantel_box"
	box(mb + Vector3(0, 0.07, 0), Vector3(0.3, 0.14, 0.2), WALNUT.lightened(0.08), 0.0, false)
	box(mb + Vector3(0, 0.145, 0), Vector3(0.31, 0.012, 0.21), BRASS, 0.0, false, 0.08)
	for k in 4:
		ellipsoid(mb + Vector3(-0.1 + k * 0.066, 0.155, 0.0), Vector3(0.012, 0.006, 0.012), IVORY)
	# LIV-02 reveal (state:box_open): the secret bottom slid out towards Clara — a velvet nest with the bob's dent
	var nest := Node3D.new()
	nest.set_meta("show_for", ["state:box_open"])
	_geo.add_child(nest)
	var g0 := _geo
	_geo = nest
	_obj = "box_nest"
	box(mb + Vector3(0, 0.012, -0.17), Vector3(0.28, 0.024, 0.16), WALNUT.lightened(0.05), 0.0, false)
	box(mb + Vector3(0, 0.026, -0.17), Vector3(0.24, 0.006, 0.13), VELVET, 0.0, false)
	cyl(mb + Vector3(0, 0.027, -0.17), 0.05, 0.004, VELVET.darkened(0.45), false, 20)        # the dent of the bob
	_geo = g0
	_obj = ""
	take_begin("IT-PENDULUM-BOB", "box", [], ["cu_liv_box_open"])
	_bob(mb + Vector3(0, 0.031, -0.17))
	take_end()
	anchor("HS-LIV-BOX", mb + Vector3(0, 0.08, 0), ["VP-LIV-1"], 0.26)
	# hand mirror (IT-HAND-MIRROR) standing on the shelf, viewer's right
	var mr := Vector3(fx - 0.72, F + 1.955, face - 0.2)
	take_begin("IT-HAND-MIRROR", "mantel", ["VP-LIV-1"], ["cu_liv_mirror", "cu_liv_box", "cu_liv_fireplace", "cu_liv_box_open"])
	_mirror(mr)
	take_end()
	_obj = "mantel_dust"                         # where it stood: a clean oval in the dust (seen once it is taken)
	cyl(mr + Vector3(0, 0.001, 0), 0.05, 0.002, WALNUT.darkened(0.25), false, 16)
	_obj = ""
	anchor("HS-LIV-MIRROR", mr + Vector3(0, 0.1, 0), ["VP-LIV-1"], 0.22)
	# newspaper bundle with a tile corner on the hearth stone
	_obj = "hearth_tiles"
	obox(Vector3(fx + 0.75, F + 0.09, face - 0.45), Vector3(0.26, 0.05, 0.26), Basis(Vector3.UP, 0.4), _mat(NEWSPRINT, 0.05))
	obox(Vector3(fx + 0.68, F + 0.12, face - 0.38), Vector3(0.1, 0.02, 0.1), Basis(Vector3.UP, 0.8), _mat(IVORY.darkened(0.04), 0.05))
	_obj = ""
	# poker on its stand beside the firewood basket, left of the hearth (IT-POKER): from VP-LIV-1 in the middle of the
	# room the right side falls into the fireplace zone and the hall door mark
	var pk := Vector3(fx - 1.75, F, face - 0.3)
	_obj = "poker_stand"
	cyl(pk, 0.09, 0.03, IRON, false, 10)
	cyl(pk, 0.015, 0.78, IRON, false, 6)
	_obj = ""
	take_begin("IT-POKER", "hearth", ["VP-LIV-1"], ["cu_liv_fireplace", "cu_liv_basket"])
	capsule(pk + Vector3(0.04, 0.05, 0), pk + Vector3(0.06, 0.74, 0.02), 0.012, _mat(IRON.lightened(0.15)))
	capsule(pk + Vector3(0.04, 0.05, 0), pk + Vector3(0.1, 0.1, 0.0), 0.01, _mat(IRON.lightened(0.15)))   # the hook
	ellipsoid(pk + Vector3(0.06, 0.78, 0.02), Vector3(0.025, 0.035, 0.025), BRASS)
	take_end()
	anchor("HS-LIV-POKER", pk + Vector3(0.04, 0.45, 0), ["VP-LIV-1"], 0.5)
	# firewood basket left of the hearth: logs, and 4 tiles wrapped in newspaper (date visible in the close-up)
	var bk := Vector3(fx - 1.25, F, face - 0.35)
	_obj = "basket"
	cyl(bk, 0.3, 0.38, Color("#6A5638"), false, 14, 0.34)
	for k in 3:
		capsule(bk + Vector3(-0.2, 0.3 + k * 0.05, -0.1 + k * 0.1), bk + Vector3(0.2, 0.33 + k * 0.05, -0.12 + k * 0.1), 0.05, _mat(BARK))
	_obj = "basket_tiles"
	for k in 2:
		obox(bk + Vector3(-0.06 + k * 0.14, 0.45, 0.06), Vector3(0.24, 0.05, 0.24), Basis(Vector3.UP, 0.3 + k * 0.5) * Basis(Vector3.RIGHT, 0.25),
			_mat(NEWSPRINT, 0.05))
	obox(bk + Vector3(0.0, 0.5, -0.06), Vector3(0.24, 0.05, 0.24), Basis(Vector3.UP, 1.1) * Basis(Vector3.RIGHT, -0.2), _mat(NEWSPRINT.darkened(0.06)))
	_obj = ""
	_spot(Vector3(fx, C - 0.12, -81.0), Vector3(fx, F + 1.0, face), WARM, 5.5, 25.0, true, 5.5)
	_accent(mb + Vector3(0, 0.08, 0), 0.24, _toward(mb, "VP-LIV-1", 1.3, 0.8), 5.5)
	_accent(mr + Vector3(0, 0.1, 0), 0.2, _toward(mr, "VP-LIV-1", 1.3, 0.8), 4.0)
	# bell cord (silent; KIT-01): maple — the only vertical of that colour, on the S wall west of the fireplace
	var bc := Vector3(-9.3, 0, -78.0 - TI * 0.5 - 0.05)
	_obj = "bell_cord"
	box(Vector3(bc.x, C - 0.1, bc.z), Vector3(0.12, 0.08, 0.06), BRASS, 0.0, false)
	box(Vector3(bc.x, C - 0.9, bc.z), Vector3(0.07, 1.6, 0.02), MAPLE, 0.0, false)
	cyl(Vector3(bc.x, C - 1.95, bc.z - 0.02), 0.05, 0.24, MAPLE.darkened(0.15), false, 10, 0.02)
	_obj = ""
	anchor("HS-LIV-BELLCORD", Vector3(bc.x, C - 1.2, bc.z), ["VP-LIV-1"], 0.55)
	_accent(Vector3(bc.x, C - 1.3, bc.z), 0.5, _toward(Vector3(bc.x, C - 1.3, bc.z), "VP-LIV-1", 1.5, 0.6), 4.0)
	# --- the window end (seen from VP-LIV-1): small table with the family album, the framed copy of «Мастерская, 1901» above
	var at_ := Vector3(-14.25, F, -81.0)
	cyl(at_, 0.05, 0.72, FURN, true, 8)
	cyl(at_ + Vector3(0, 0.0, 0), 0.22, 0.04, FURN, false, 12)
	cyl(at_ + Vector3(0, 0.72, 0), 0.42, 0.04, FURN_LIGHT)
	# the family album (spec v2.0-D, designer 9.1): a book in leather with brass corners, 1898–1905 on the cover
	# (engine layer); closed in the panorama, open in its own close-up (state:album_open, 4 photo corners per spread)
	var ab := at_ + Vector3(0.02, 0.76, 0)
	var closed_alb := Node3D.new()
	closed_alb.set_meta("hide_for", ["state:album_open"])
	_geo.add_child(closed_alb)
	var g1 := _geo
	_geo = closed_alb
	_obj = "album"
	box(ab + Vector3(0, 0.035, 0), Vector3(0.28, 0.07, 0.36), LEATHER.lightened(0.08), 0.0, false)
	box(ab + Vector3(0.0, 0.035, 0), Vector3(0.27, 0.06, 0.352), IVORY.darkened(0.2), 0.0, false)      # page block edge
	box(ab + Vector3(0, 0.0715, 0), Vector3(0.28, 0.004, 0.36), LEATHER.lightened(0.08), 0.0, false)
	for cx in [-0.12, 0.12]:
		for cz in [-0.16, 0.16]:
			box(ab + Vector3(cx, 0.074, cz), Vector3(0.04, 0.004, 0.04), BRASS, 0.0, false, 0.1)
	box(ab + Vector3(0, 0.075, 0), Vector3(0.11, 0.003, 0.16), BRASS.darkened(0.2), 0.0, false, 0.05)  # tooled cartouche
	_geo = g1
	var open_alb := Node3D.new()
	open_alb.set_meta("show_for", ["state:album_open"])
	_geo.add_child(open_alb)
	_geo = open_alb
	_obj = "album_spread"
	box(ab + Vector3(0, 0.012, 0), Vector3(0.3, 0.024, 0.72), LEATHER.lightened(0.08), 0.0, false)
	for sz_ in [-1.0, 1.0]:
		obox(ab + Vector3(0, 0.03, sz_ * 0.175), Vector3(0.28, 0.012, 0.34), Basis(Vector3.RIGHT, deg_to_rad(sz_ * 4.0)), _mat(Color("#3B3430")))  # dark album card
		for k in 2:
			_obj = "album_photo_%d" % (int(sz_ + 1.0) + k + 1)
			var pc_ := ab + Vector3(-0.065 + k * 0.13, 0.04, sz_ * 0.175)
			obox(pc_, Vector3(0.1, 0.004, 0.13), Basis(Vector3.RIGHT, deg_to_rad(sz_ * 4.0)), _mat(Color("#B8A688")))   # photo slot (engine draws the print)
			for cc in [Vector3(-0.05, 0.003, -0.065), Vector3(0.05, 0.003, 0.065)]:
				box(pc_ + cc, Vector3(0.018, 0.004, 0.018), Color("#1E1A16"), 0.0, false)   # photo corners
			_obj = "album_photo_%d_caption" % (int(sz_ + 1.0) + k + 1)
			box(pc_ + Vector3(-0.07, 0.0, 0), Vector3(0.02, 0.003, 0.11), Color("#3B3430"), 0.0, false)   # caption strip (engine text)
	_obj = ""
	_geo = g1
	anchor("HS-LIV-ALBUM", at_ + Vector3(0, 0.8, 0), ["VP-LIV-1"], 0.36)
	var pf := Vector3(-15.0 + TX + 0.04, F + 1.75, -81.0)
	_obj = "photo_copy"
	box(pf, Vector3(0.04, 0.5, 0.64), WALNUT.darkened(0.1), 0.0, false)
	var print_ := box(pf + Vector3(0.022, 0, 0), Vector3(0.01, 0.39, 0.52), Color("#9A8462"), 0.0, false)   # the retouched copy
	var pm_ := _photo_mat("photo_workshop_copy_normal", 90.0)
	if pm_:
		print_.material_override = pm_
	_obj = ""
	anchor("HS-LIV-FRAME", pf, ["VP-LIV-1"], 0.4)
	_accent(at_ + Vector3(0, 0.8, 0), 0.34, _toward(at_ + Vector3(0, 0.8, 0), "VP-LIV-1", 1.3, 1.0), 5.5)
	_accent(pf, 0.38, _toward(pf, "VP-LIV-1", 1.5, 0.6), 3.6)
	# floor lamp (торшер) — the warm light of the room
	var fl := Vector3(-13.9, F, -83.2)
	cyl(fl, 0.15, 0.03, FURN, false, 10)
	cyl(fl, 0.02, 1.5, FURN, false, 6)
	cyl(fl + Vector3(0, 1.45, 0), 0.22, 0.28, LAMP, false, 14, 0.14).material_override = _mat(LAMP, 2.2)
	_omni(fl + Vector3(0, 1.4, 0.2), WARM, 1.0, 5.0, false)
	# sofa and armchairs facing the fireplace (background: matte, darker)
	box(Vector3(-6.6, F + 0.22, -83.3), Vector3(2.0, 0.44, 0.7), Color("#4B3A30"))
	box(Vector3(-6.6, F + 0.6, -83.55), Vector3(2.0, 0.5, 0.16), Color("#4B3A30"), 0.0, false)
	for ac_ in [Vector2(-9.7, -80.0), Vector2(-9.9, -82.7)]:   # armchairs west of VP-LIV-1 (it stands in the middle)
		box(Vector3(ac_.x, F + 0.22, ac_.y), Vector3(0.75, 0.44, 0.75), Color("#45382E"))
	# salon double door (boundary) and the orangery glass door (swollen, П11) on the N wall
	_casing("z", -84.0 + TX, -12.3, 1.5, 2.4, 0.01, WALNUT.darkened(0.2))
	_obj = "salon_door"
	box(Vector3(-12.3, F + 1.2, -84.0 + TX + 0.03), Vector3(1.48, 2.38, 0.05), WALNUT, 0.0, false)
	box(Vector3(-12.3, F + 1.2, -84.0 + TX + 0.06), Vector3(0.02, 2.3, 0.02), Color("#2A1E17"), 0.0, false)
	for hx in [-12.42, -12.18]:
		box(Vector3(hx, F + 1.05, -84.0 + TX + 0.08), Vector3(0.03, 0.12, 0.03), BRASS, 0.0, false)
	_obj = ""
	anchor("HS-LIV-SALON", Vector3(-12.3, F + 1.2, -84.0 + TX + 0.06), ["VP-LIV-1"], 0.85)
	_casing("z", -84.0 + TX, -7.6, 1.1, 2.3, 0.01, WALNUT.darkened(0.2))
	_obj = "orangery_door"
	var og := _leaf("z", -84.0 + TX * 0.5, -7.6, 1.1, 2.3, "closed", 1, -1, WALNUT.lightened(0.05), true)
	_obj = ""
	og.name = "OrangeryDoor"
	anchor("HS-LIV-ORANGERY", Vector3(-7.6, F + 1.15, -84.0 + TX + 0.04), ["VP-LIV-1"], 0.62)
	_omni(Vector3(-9.5, F + 2.2, -81.0), Color("#E9DFCF"), 0.75, 9.0, false)            # fill
	_mark("VP-LIV-1", "VP-HALL-1", Vector2(-4.6, -80.1))


# ------------------------------------------------------------------ dining room (room 5): buffet

func _dining() -> void:
	_room("din")
	_floor(-15.0, -4.5, -78.0, -72.0, DIN_FLOOR)
	_ceiling(-15.0, -4.5, -78.0, -72.0, DIN_WALL.darkened(0.25))
	_faces([
		["z", -78.0, -15.0, -4.5, 1],
		["z", -72.0, -15.0, -5.5, -1],
		["z", -72.0, -5.5, -4.5, -1, true],
		["x", -15.0, -78.0, -72.0, 1, true],
		["x", -4.5, -78.0, -72.0, -1],
	], DIN_WALL, F, C, DIN_WALL.darkened(0.3), 0.95)
	_casing("x", -4.5, -74.9, 1.1, 2.25, TI * 0.5, WALNUT.darkened(0.2))
	_casing("z", -72.0, -7.5, 1.0, 2.2, TI * 0.5, WALNUT.darkened(0.2))
	_casing("z", -72.0, -12.4, 1.0, 2.2, TI * 0.5, WALNUT.darkened(0.2))
	# --- the buffet on the N wall: walnut, glazed top, a row of 6 light cups with ONE empty place (the gap on the
	# light, shadows of the neighbours), the brass three-ring lock below
	var bz := -78.0 + TI * 0.5 + 0.25
	var bx := -9.0
	_obj = "buffet"
	box(Vector3(bx, F + 0.45, bz), Vector3(2.0, 0.9, 0.5), WALNUT)
	box(Vector3(bx, F + 0.93, bz + 0.02), Vector3(2.06, 0.06, 0.56), WALNUT.darkened(0.1))
	box(Vector3(bx, F + 1.52, bz - 0.22), Vector3(1.9, 1.12, 0.04), WALNUT.darkened(0.25))                # back (inside darker)
	for sx_ in [-0.93, 0.93]:
		box(Vector3(bx + sx_, F + 1.52, bz - 0.06), Vector3(0.04, 1.12, 0.36), WALNUT.darkened(0.05))
	box(Vector3(bx, F + 1.86, bz - 0.06), Vector3(1.9, 0.025, 0.34), WALNUT.darkened(0.15), 0.0, false)   # upper shelf
	box(Vector3(bx, F + 2.12, bz - 0.04), Vector3(2.04, 0.08, 0.44), WALNUT.darkened(0.15))
	box(Vector3(bx, F + 1.52, bz + 0.13), Vector3(1.78, 1.0, 0.01), Color.WHITE, 0.0, false).material_override = _mat2(Color("#C9D4D6"), 0.05, 0.9, 0.0, 0.18)
	box(Vector3(bx, F + 1.3, bz), Vector3(1.8, 0.025, 0.3), WALNUT.lightened(0.1), 0.0, false)         # cup shelf
	_obj = ""
	for k in 6:
		var cx := bx - 0.75 + k * 0.3
		if k == 3:
			_obj = "cup_gap"
			disc(Vector3(cx, F + 1.315, bz + 0.02), 0.07, 0.004, 0.0, WALNUT.lightened(0.18))          # clean ring where it stood
			_obj = ""
			continue
		_obj = "cup_%d" % (k + 1)
		cyl(Vector3(cx, F + 1.312, bz + 0.02), 0.085, 0.012, IVORY.darkened(0.05), false, 18)           # saucer
		cyl(Vector3(cx, F + 1.324, bz + 0.02), 0.045, 0.085, IVORY, false, 18, 0.06)                   # cup
		box(Vector3(cx, F + 1.395, bz + 0.07), Vector3(0.11, 0.012, 0.01), Color("#6E5A40"), 0.0, false)   # rim band
		_obj = ""
	_obj = "ring_lock"
	var rl := Vector3(bx, F + 0.5, bz + 0.26)
	for r in [[0.13, 0.11], [0.1, 0.075], [0.065, 0.04]]:
		torus_at(rl, float(r[1]), float(r[0]), _mat2(BRASS, 0.32, 0.8, 0.1))
	disc(rl + Vector3(0, 0, -0.005), 0.03, 0.02, 180.0, Color("#2A2620"))
	box(rl + Vector3(0, 0.16, 0.01), Vector3(0.04, 0.05, 0.02), BRASS, 0.0, false)                     # sight window
	_obj = ""
	# DIN-01 reveal (state:din_open): the compartment under the lock pulled out, dark wine cloth, the key on it with its
	# dent; on hard the folded clock passport under the key (layers IT-CLOCK-KEY / DOC-CLOCK-PASSPORT)
	var comp := Node3D.new()
	comp.set_meta("show_for", ["state:din_open"])
	_geo.add_child(comp)
	var gb := _geo
	_geo = comp
	var tr := Vector3(bx, F + 0.24, bz + 0.45)
	_obj = "buffet_compartment"
	box(tr + Vector3(0, -0.03, 0), Vector3(0.6, 0.06, 0.4), WALNUT.lightened(0.05), 0.0, false)
	box(tr + Vector3(0, 0.002, 0), Vector3(0.54, 0.01, 0.34), VELVET, 0.0, false)
	box(tr + Vector3(0.06, 0.008, 0.0), Vector3(0.05, 0.003, 0.13), VELVET.darkened(0.45), 0.0, false)      # dent of the key
	box(tr + Vector3(-0.12, 0.008, 0.0), Vector3(0.14, 0.003, 0.2), VELVET.darkened(0.3), 0.0, false)       # dent of the passport
	_geo = gb
	_obj = ""
	take_begin("DOC-CLOCK-PASSPORT", "buffet", [], ["cu_din_reveal"])
	box(tr + Vector3(-0.12, 0.012, 0.0), Vector3(0.14, 0.006, 0.2), Color("#D6C8A2"), 0.0, false, 0.06)
	box(tr + Vector3(-0.12, 0.016, -0.04), Vector3(0.1, 0.002, 0.04), INK, 0.0, false)                     # «Паспорт» title band
	box(tr + Vector3(-0.12, 0.016, 0.03), Vector3(0.05, 0.002, 0.08), Color("#5A4A3A"), 0.0, false)        # drawing of the case
	take_end()
	take_begin("IT-CLOCK-KEY", "buffet", [], ["cu_din_reveal"])
	_clock_key(tr + Vector3(0.06, 0.012, 0.0))
	take_end()
	anchor("HS-DIN-BUFFET", Vector3(bx, F + 1.15, bz + 0.2), ["VP-DIN-1"], 1.0)
	_plan["landmarks"].append({"room": "din", "icon": "buffet", "x": bx, "z": -77.4})
	_spot(Vector3(bx, C - 0.12, -75.6), Vector3(bx, F + 1.1, bz), WARM, 5.0, 30.0, true, 5.0)
	# --- table along the room with six chairs and the place cards (LL-6)
	var tc := Vector3(-9.8, F, -75.1)
	_table(tc, 4.2, 1.1, 0.76, FURN, Color("#57402F"))
	box(tc + Vector3(0, 0.765, 0), Vector3(3.6, 0.006, 0.4), Color("#8C8274"), 0.0, false)               # runner (linen, muted)
	var seats := [[-1.45, -0.72, 180.0], [0.0, -0.72, 180.0], [1.45, -0.72, 180.0], [-1.45, 0.72, 0.0], [0.0, 0.72, 0.0], [1.45, 0.72, 0.0]]
	for i in seats.size():
		var s: Array = seats[i]
		_chair(tc + Vector3(float(s[0]), 0, float(s[1])), float(s[2]))
		_obj = "place_card_%d" % (i + 1)
		var cp := tc + Vector3(float(s[0]), 0.79, float(s[1]) * 0.55)
		obox(cp, Vector3(0.11, 0.06, 0.004), Basis(Vector3.RIGHT, deg_to_rad(18.0 if float(s[1]) > 0 else -18.0)), _mat(PAPER, 0.06))
		obox(cp + Vector3(0, 0, 0.012 * signf(float(s[1]))), Vector3(0.11, 0.06, 0.004), Basis(Vector3.RIGHT, deg_to_rad(-18.0 if float(s[1]) > 0 else 18.0)), _mat(PAPER, 0.06))
		_obj = ""
	anchor("HS-DIN-PLACECARDS", tc + Vector3(0, 0.8, 0), ["VP-DIN-1"], 0.7)
	# low chandelier over the table
	var lc := tc + Vector3(0, 2.15, 0)
	capsule(lc, Vector3(lc.x, C, lc.z), 0.01, _mat(IRON))
	box(lc, Vector3(1.0, 0.04, 0.12), IRON.lightened(0.1), 0.0, false)
	for k in 3:
		_lamp_shade(lc + Vector3(-0.42 + k * 0.42, -0.06, 0), Vector3(0.08, 0.1, 0.08), 2.4)
	_omni(lc + Vector3(0, -0.2, 0), WARM, 1.1, 5.0, false)
	_omni(Vector3(-6.0, F + 2.2, -75.0), Color("#E4D8CC"), 0.3, 6.0, false)
	# the billiard door, ajar: Julian's warm light beyond (boundary of the zone, one line)
	_obj = "billiard_door"
	_leaf("z", -72.0 + TI * 0.5, -12.4, 1.0, 2.2, "ajar", 1, 1, WALNUT)
	_obj = ""
	anchor("HS-DIN-BILLIARDDOOR", Vector3(-12.4, F + 1.1, -72.0), ["VP-DIN-1"], 0.6)
	# the servery passage door: open
	_leaf("z", -72.0 + TI * 0.5, -7.5, 1.0, 2.2, "open", 1, 1, WALNUT)
	_mark("VP-DIN-1", "VP-HALL-1", Vector2(-4.6, -74.9))
	_mark("VP-DIN-1", "VP-BIL-1", Vector2(-12.4, -72.1))          # zone 3 (GT-P16 open at EV-EVENING-1)
	_mark("VP-DIN-1", "VP-KIT-1", Vector2(-7.5, -72.1))


# ------------------------------------------------------------------ kitchen (room 6): bell board

func _kitchen() -> void:
	# servery passage (буфетная) between the dining room and the kitchen
	_room("pass")
	_floor(-9.5, -5.5, -72.0, -63.0, KIT_FLOOR.darkened(0.1))
	_ceiling(-9.5, -5.5, -72.0, -63.0, KIT_WALL.darkened(0.3))
	_faces([
		["z", -72.0, -9.5, -5.5, 1],
		["z", -63.0, -9.5, -5.5, -1],
		["x", -9.5, -72.0, -63.0, 1],
		["x", -5.5, -72.0, -63.0, -1, true],
	], KIT_WALL.darkened(0.12), F, C, KIT_PANEL.darkened(0.1), 1.2)
	box(Vector3(-6.0, F + 0.9, -67.5), Vector3(0.5, 1.8, 3.0), FURN_LIGHT)                                   # dresser
	_omni(Vector3(-7.5, F + 2.4, -67.5), Color("#E8E1D2"), 0.6, 6.0, false)
	_room("kit")
	_floor(-12.0, -5.5, -63.0, -53.0, KIT_FLOOR)
	# stone flags: a second tone in big squares
	for i in 6:
		for j in 9:
			if (i + j) % 2 == 0:
				box(Vector3(-12.0 + (i + 0.5) * (6.5 / 6.0), F + 0.004, -63.0 + (j + 0.5) * (10.0 / 9.0)), Vector3(6.5 / 6.0 - 0.02, 0.008, 10.0 / 9.0 - 0.02), KIT_FLOOR.darkened(0.08), 0.0, false)
	_ceiling(-12.0, -5.5, -63.0, -53.0, KIT_WALL.darkened(0.2))
	_faces([
		["z", -63.0, -12.0, -5.5, 1],
		["z", -53.0, -12.0, -5.5, -1, true],
		["x", -12.0, -63.0, -53.0, 1],
		["x", -5.5, -63.0, -53.0, -1, true],
	], KIT_WALL, F, C, KIT_PANEL, 1.2)
	_casing("z", -63.0, -7.4, 1.0, 2.2, TI * 0.5, FURN_LIGHT)
	_leaf("z", -63.0 + TI * 0.5, -7.4, 1.0, 2.2, "open", -1, 1, FURN_LIGHT)
	# --- the bell board over the door to the servants' pantry (W wall): dark wood, 8 windows with light flags,
	# ONE flag down (the striped tag shows), brass bell on top; low edge 1.95 m above the floor
	var bb := Vector3(-12.0 + TI * 0.5 + 0.06, F + 2.25, -58.0)
	_obj = "bell_board"
	box(bb, Vector3(0.08, 0.62, 1.32), Color("#8A6A48"))                          # light oak: the active thing of the wall
	box(bb + Vector3(0.042, 0, 0), Vector3(0.004, 0.64, 1.34), BRASS, 0.0, false, 0.1)
	for k in 8:
		var row := k / 4
		var col := k % 4
		var wc := bb + Vector3(0.045, 0.13 - row * 0.27, -0.48 + col * 0.32)
		box(wc, Vector3(0.01, 0.2, 0.22), Color("#1E1915"), 0.0, false)
		if k == 1:                                            # «Гостиная»: dropped
			_obj = "bell_flag_dropped"
			box(wc + Vector3(0.01, -0.07, 0), Vector3(0.012, 0.06, 0.18), IVORY, 0.0, false, 0.15)
			for s in 3:
				box(wc + Vector3(0.016, 0.03 - s * 0.045, 0), Vector3(0.006, 0.02, 0.16), MAPLE if s % 2 == 0 else IVORY, 0.0, false, 0.1)
			_obj = "bell_board"
		else:
			box(wc + Vector3(0.01, 0.03, 0), Vector3(0.012, 0.12, 0.18), IVORY.darkened(0.04), 0.0, false, 0.12)
		_bell_pictogram(wc + Vector3(0.012, 0.135, 0), k)          # room pictogram (spec 3.9; shape, not colour)
	ellipsoid(bb + Vector3(0.06, 0.42, 0), Vector3(0.06, 0.07, 0.06), BRASS)
	_obj = ""
	anchor("HS-KIT-BELLBOARD", bb + Vector3(0.05, 0, 0), ["VP-KIT-1"], 0.72)
	_plan["landmarks"].append({"room": "kit", "icon": "bell", "x": -11.7, "z": -58.0})
	_spot(Vector3(-9.6, C - 0.1, -58.0), bb, WARM, 5.0, 15.0, true, 5.0)
	# pantry door under the board (locked) and the cellar door on the N wall (locked)
	_casing("x", -12.0, -58.0, 0.9, 1.8, TI * 0.5, FURN_LIGHT)
	_obj = "pantry_door"
	box(Vector3(-12.0 + TI * 0.5 + 0.03, F + 0.9, -58.0), Vector3(0.05, 1.78, 0.88), FURN_LIGHT.darkened(0.1), 0.0, false)
	_keyhole(Vector3(-12.0 + TI * 0.5 + 0.06, F + 0.95, -57.66), 90.0)
	_obj = ""
	anchor("HS-KIT-PANTRY", Vector3(-12.0 + TI * 0.5 + 0.05, F + 0.8, -58.0), ["VP-KIT-1"], 0.5)
	_casing("z", -63.0, -10.9, 0.9, 2.0, TI * 0.5, FURN_LIGHT)
	_obj = "cellar_door"
	box(Vector3(-10.9, F + 1.0, -63.0 + TI * 0.5 + 0.03), Vector3(0.88, 1.98, 0.05), Color("#3E3A33"), 0.0, false)
	for yy in [0.4, 1.0, 1.6]:
		box(Vector3(-10.9, F + yy, -63.0 + TI * 0.5 + 0.06), Vector3(0.84, 0.05, 0.02), IRON, 0.0, false)
	_keyhole(Vector3(-10.58, F + 1.0, -63.0 + TI * 0.5 + 0.07), 180.0)
	_obj = ""
	anchor("HS-KIT-CELLAR", Vector3(-10.9, F + 1.0, -63.0 + TI * 0.5 + 0.06), ["VP-KIT-1"], 0.55)
	# --- table under the lamp: Marta's book (open), the purse, a fan of receipts (KIT-02, LL-4)
	var tc := Vector3(-8.75, F, -58.5)
	_rug(tc.x - 1.1, tc.x + 1.1, tc.z - 1.25, tc.z + 1.25, Color("#4A443C"))          # dark mat: the open book reads on it
	_table(tc, 1.5, 0.95, 0.78, FURN_LIGHT, Color("#3F3A35"))
	_obj = "marta_book"
	var bk := tc + Vector3(-0.15, 0.79, 0.05)
	box(bk, Vector3(0.52, 0.012, 0.37), Color("#3A2620"), 0.0, false)
	for sxx in [-1.0, 1.0]:
		var pm: StandardMaterial3D = _page_material().duplicate()     # fresh paper on the light (active, KIT-02)
		pm.emission_enabled = true
		pm.emission = PAPER
		pm.emission_energy_multiplier = 0.12
		obox(bk + Vector3(sxx * 0.125, 0.012, 0), Vector3(0.245, 0.012, 0.34), Basis(Vector3.FORWARD, deg_to_rad(sxx * 5.0)), pm)
	_obj = "drawer"                                   # the purse lies in the half-open drawer (spec 3.9)
	box(tc + Vector3(0.35, 0.66, -0.62), Vector3(0.5, 0.12, 0.3), FURN_LIGHT.darkened(0.1), 0.0, false)
	_obj = "marta_purse"
	ellipsoid(tc + Vector3(0.35, 0.73, -0.64), Vector3(0.09, 0.04, 0.06), Color("#5B3A2A"))
	box(tc + Vector3(0.35, 0.77, -0.64), Vector3(0.1, 0.01, 0.012), BRASS, 0.0, false)
	_obj = "receipts"
	for k in 4:
		obox(tc + Vector3(0.42, 0.792 + k * 0.002, 0.18), Vector3(0.1, 0.002, 0.16), Basis(Vector3.UP, -0.5 + k * 0.3), _mat(PAPER.darkened(0.04 * k), 0.05))
	_obj = ""
	anchor("HS-KIT-LEDGER", tc + Vector3(-0.1, 0.82, 0.0), ["VP-KIT-1"], 0.38)
	_accent(tc + Vector3(-0.15, 0.8, 0.05), 0.3, _toward(tc + Vector3(0, 0.8, 0), "VP-KIT-1", 1.2, 1.1), 5.0)
	_chair(tc + Vector3(-0.3, 0, 0.75), 0.0, FURN_LIGHT)
	_chair(tc + Vector3(-1.0, 0, 0.1), 90.0, FURN_LIGHT)     # not between Clara and the book
	_lamp_shade(tc + Vector3(0, 2.25, 0), Vector3(0.36, 0.14, 0.36), 2.4)
	capsule(tc + Vector3(0, 2.3, 0), Vector3(tc.x, C, tc.z), 0.01, _mat(IRON))
	_spot(tc + Vector3(0, 2.18, 0), tc + Vector3(0, 0.8, 0), WARM, 3.0, 34.0, true, 3.5)
	# --- E wall: price list and postal rates (KIT-02), the range with the kettle (sediment; STUDY-01), the spice
	# shelf with the ONE empty clear jar (IT-JAR) among filled, opaque ones
	var plst := Vector3(-5.5 - TX - 0.025, F + 1.6, -61.4)
	# two sheets of different silhouettes (designer 1.3): the tall price list on a nail, the square postal rates
	_obj = "price_list"
	_price_board(plst + Vector3(0, 0.02, -0.26), Vector3(-1, 0, 0))
	_obj = "postal_fees"
	_postal(plst + Vector3(0, 0.05, 0.27), Vector3(-1, 0, 0), KIT_WALL)
	_obj = ""
	anchor("HS-KIT-NOTICES", plst, ["VP-KIT-1"], 0.5)
	var rg := Vector3(-5.5 - TX - 0.4, F, -59.1)
	box(rg + Vector3(0, 0.42, 0), Vector3(0.78, 0.84, 1.3), IRON.lightened(0.04))                               # range
	box(rg + Vector3(0, 0.86, 0), Vector3(0.8, 0.04, 1.32), IRON.lightened(0.12), 0.0, false)
	box(rg + Vector3(0.15, 2.0, 0), Vector3(0.5, 0.5, 1.4), IRON.lightened(0.06), 0.0, false)                     # hood
	_obj = "teapot"
	var kt := rg + Vector3(-0.08, 0.88, 0.25)
	cyl(kt, 0.12, 0.16, Color("#C89058"), false, 16, 0.09)
	ellipsoid(kt + Vector3(0, 0.17, 0), Vector3(0.09, 0.05, 0.09), Color("#C89058"))
	capsule(kt + Vector3(-0.08, 0.08, 0), kt + Vector3(-0.2, 0.16, 0), 0.016, _mat(Color("#C89058")))           # spout
	torus_at(kt + Vector3(0, 0.25, 0), 0.07, 0.085, _mat(Color("#5A4A3A")))
	_obj = ""
	anchor("HS-KIT-TEAPOT", kt + Vector3(0, 0.12, 0), ["VP-KIT-1"], 0.3)
	var sp := Vector3(-5.5 - TX - 0.12, F + 1.45, -56.3)
	box(sp, Vector3(0.22, 0.03, 0.95), FURN_LIGHT, 0.0, false)
	box(sp + Vector3(0, 0.36, 0), Vector3(0.22, 0.03, 0.95), FURN_LIGHT, 0.0, false)
	var jar_cols := [Color("#7A4E2A"), Color("#8B7A3A"), Color("#5E3A2A"), Color("#6B6B4A"), Color("#4A3A2A"), Color("#7E5A3A")]
	for k in 7:
		var jz := sp.z - 0.39 + k * 0.13
		if k == 4:
			# the only EMPTY CLEAR jar — a layer (taken → the gap in the row with a dust ring stays)
			take_begin("IT-JAR", "spices", ["VP-KIT-1"], ["cu_kit_spices"])
			cyl(Vector3(sp.x, sp.y + 0.015, jz), 0.045, 0.14, Color.WHITE, false, 16).material_override = _mat2(Color("#DCE6E8"), 0.03, 1.0, 0.25, 0.45)
			cyl(Vector3(sp.x, sp.y + 0.155, jz), 0.047, 0.02, BRASS, false, 16)
			take_end()
			_obj = "jar_gap"
			cyl(Vector3(sp.x, sp.y + 0.016, jz), 0.045, 0.002, FURN_LIGHT.darkened(0.3), false, 16)
			_obj = ""
			continue
		_obj = "jars"
		cyl(Vector3(sp.x, sp.y + 0.015, jz), 0.045, 0.12 + (k % 3) * 0.015, jar_cols[k % jar_cols.size()], false, 12)
		cyl(Vector3(sp.x, sp.y + 0.38, jz), 0.04, 0.1, jar_cols[(k + 2) % jar_cols.size()].darkened(0.1), false, 12)
		_obj = ""
	anchor("HS-KIT-SPICES", sp + Vector3(0, 0.2, 0), ["VP-KIT-1"], 0.5)
	_accent(sp + Vector3(0, 0.2, 0), 0.45, _toward(sp + Vector3(0, 0.2, 0), "VP-KIT-1", 1.5, 0.7), 7.5)
	_accent(kt + Vector3(0, 0.12, 0), 0.26, _toward(kt, "VP-KIT-1", 1.3, 0.9), 8.0)
	# sink under the window, a dresser by the pantry door
	box(Vector3(-8.8, F + 0.42, -53.0 - TX - 0.3), Vector3(1.6, 0.84, 0.6), Color("#8E8A80"))
	box(Vector3(-11.55, F + 0.9, -55.0), Vector3(0.6, 1.8, 1.6), FURN_LIGHT)
	_omni(Vector3(-8.8, F + 2.3, -58.0), Color("#EFE9DC"), 0.55, 9.0, false)      # fill (lightest room by its walls)
	_mark("VP-KIT-1", "VP-DIN-1", Vector2(-7.4, -62.95))


# ------------------------------------------------------------------ Tarn's study (room 7): «Полночь»

func _study() -> void:
	_room("study")
	_floor(9.0, 17.0, -57.0, -44.0, STUDY_FLOOR)
	_ceiling(9.0, 17.0, -57.0, -44.0, STUDY_WALL.darkened(0.25))
	_faces([
		["z", -57.0, 9.0, 17.0, 1],
		["z", -44.0, 9.0, 17.0, -1, true],
		["x", 17.0, -57.0, -44.0, -1, true],
		["x", 9.0, -57.0, -56.0, 1, true],
		["x", 9.0, -51.5, -44.0, 1, true],
	], STUDY_WALL)
	wall("x", 10.0, -56.0, -51.5, F, C, 0.02, STUDY_WALL, 0.012, false)          # the tower's face
	wall("z", -56.0, 9.0, 10.0, F, C, 0.02, STUDY_WALL, 0.012, false)
	wall("z", -51.5, 9.0, 10.0, F, C, 0.02, STUDY_WALL, -0.012, false)
	_rug(11.0, 16.3, -55.6, -48.6, STUDY_RUG)
	_casing("z", -57.0, 10.0, 1.0, 2.25, TI * 0.5, WALNUT.darkened(0.25))
	# --- the desk at the E window (rework 30.11, owner note 18): every object separate, its own silhouette, on the light.
	# Desk axes: x — depth (Clara's side west), z — length; in the close-up north is left, south right.
	# «Полночь» stands ON the blotter (STUDY-03 needs her awake and moved, spec v2.0-E 5.9); the drawer (front on
	# Clara's side) holds the sketch of «Полночь» (state:drawer_open, decoys by level — layers, values drawer_decoys).
	var dk := Vector3(15.2, F, -51.5)
	var top := 0.77
	_obj = "desk"
	box(dk + Vector3(0, 0.735, 0), Vector3(0.95, 0.05, 1.9), WALNUT.darkened(0.15))                     # v2: top
	box(dk + Vector3(0, 0.63, 0), Vector3(0.86, 0.16, 1.8), WALNUT.darkened(0.18))                      # apron (one drawer)
	for lx_ in [-0.42, 0.42]:
		for lz_ in [-0.88, 0.88]:
			box(dk + Vector3(lx_, 0.28, lz_), Vector3(0.07, 0.56, 0.07), WALNUT.darkened(0.2))              # legs
	box(dk + Vector3(0, 0.765, 0), Vector3(0.9, 0.012, 1.84), Color("#6A3A2E"), 0.0, false)            # oxblood leather, lit
	_obj = "drawer"
	var drw_closed := Node3D.new()
	drw_closed.set_meta("hide_for", ["state:drawer_open"])
	_geo.add_child(drw_closed)
	var g0 := _geo
	_geo = drw_closed
	box(dk + Vector3(-0.482, 0.62, 0.15), Vector3(0.02, 0.13, 0.56), WALNUT.lightened(0.06), 0.0, false)
	ellipsoid(dk + Vector3(-0.5, 0.62, 0.15), Vector3(0.02, 0.02, 0.02), BRASS).material_override = _mat2(BRASS, 0.3, 0.8, 0.2)
	_geo = g0
	var drw_open := Node3D.new()
	drw_open.set_meta("show_for", ["state:drawer_open"])
	_geo.add_child(drw_open)
	_geo = drw_open
	var dw := dk + Vector3(-0.72, 0.58, 0.15)
	box(dw + Vector3(0, -0.04, 0), Vector3(0.46, 0.012, 0.54), Color("#C8A878"), 0.0, false)       # light wood bottom
	box(dw + Vector3(-0.24, 0.0, 0), Vector3(0.02, 0.13, 0.56), WALNUT.lightened(0.06), 0.0, false)  # front
	for sz_ in [-0.27, 0.27]:
		box(dw + Vector3(0, -0.01, sz_), Vector3(0.46, 0.08, 0.012), WALNUT.lightened(0.02), 0.0, false)
	ellipsoid(dw + Vector3(-0.26, 0.0, 0), Vector3(0.02, 0.02, 0.02), BRASS).material_override = _mat2(BRASS, 0.3, 0.8, 0.2)
	_geo = g0
	_obj = ""
	# the sketch of «Полночь» and the decoys — layers in the open drawer (the player takes the sketch into the notebook)
	var dbot := dw + Vector3(0, -0.032, 0)
	take_begin("SNAP-MIDNIGHT-SKETCH", "drawer", [], ["cu_study_drawer"])
	_sketch_sheet(dbot + Vector3(0.02, 0.0, 0.06), "midnight")
	take_end()
	take_begin("DECOY-BILLS", "drawer", [], ["cu_study_drawer"])
	_sketch_sheet(dbot + Vector3(0.12, 0.004, -0.15), "bills")
	take_end()
	take_begin("DECOY-LETTER", "drawer", [], ["cu_study_drawer"])
	_sketch_sheet(dbot + Vector3(-0.1, 0.006, -0.12), "letter")
	take_end()
	take_begin("DECOY-DOORKEEPER", "drawer", [], ["cu_study_drawer"])
	_sketch_sheet(dbot + Vector3(-0.08, 0.008, 0.16), "doorkeeper")
	take_end()
	# blotter: green leather pad with brass corners, pale blotting paper, mirrored blue strokes (near half free)
	var bl := dk + Vector3(-0.06, top, -0.05)
	_obj = "blotter"
	box(bl + Vector3(0, 0.008, 0), Vector3(0.5, 0.016, 0.66), Color("#2F4A36"), 0.0, false)
	box(bl + Vector3(0, 0.018, 0), Vector3(0.42, 0.006, 0.56), Color("#E4E7EA"), 0.0, false, 0.08)
	for cx in [-0.23, 0.23]:
		for cz in [-0.31, 0.31]:
			box(bl + Vector3(cx, 0.02, cz), Vector3(0.06, 0.006, 0.06), BRASS, 0.0, false, 0.1)
	for k in 5:
		box(bl + Vector3(-0.17 + k * 0.035, 0.022, 0.02 + (k % 2) * 0.03), Vector3(0.008, 0.002, 0.3 - (k % 3) * 0.06), Color("#3E5A92"), 0.0, false)
	_obj = ""
	# folder with clippings (DOC-CLIP-*): buff card folder, a newspaper clipping sticking out (headline, photo block)
	var fo := dk + Vector3(-0.1, top, -0.64)
	_obj = "clips"
	obox(fo + Vector3(0, 0.012, 0), Vector3(0.3, 0.024, 0.38), Basis(Vector3.UP, 0.1), _mat(Color("#C8A66C"), 0.05))
	obox(fo + Vector3(0.05, 0.03, 0.12), Vector3(0.24, 0.004, 0.2), Basis(Vector3.UP, -0.25), _mat(Color("#CFCABE"), 0.04))
	obox(fo + Vector3(0.12, 0.033, 0.12), Vector3(0.05, 0.003, 0.18), Basis(Vector3.UP, -0.25), _mat(Color("#2A2622")))   # headline
	obox(fo + Vector3(0.03, 0.033, 0.06), Vector3(0.08, 0.003, 0.07), Basis(Vector3.UP, -0.25), _mat(Color("#5A564E")))   # photo
	obox(fo + Vector3(-0.08, 0.026, -0.05), Vector3(0.1, 0.004, 0.06), Basis(Vector3.UP, 0.1), _mat(Color("#7A5A30")))    # string tie
	# diary: red leather, a ribbon and a brass clasp
	var di := dk + Vector3(0.22, top, -0.56)
	_obj = "diary"
	obox(di + Vector3(0, 0.022, 0), Vector3(0.17, 0.044, 0.24), Basis(Vector3.UP, -0.2), _mat(Color("#7A2A30")))
	obox(di + Vector3(-0.02, 0.023, 0.0), Vector3(0.16, 0.036, 0.232), Basis(Vector3.UP, -0.2), _mat(IVORY.darkened(0.15)))   # page block
	obox(di + Vector3(0.0, 0.046, 0.0), Vector3(0.17, 0.002, 0.24), Basis(Vector3.UP, -0.2), _mat(Color("#7A2A30")))
	obox(di + Vector3(-0.09, 0.025, 0.02), Vector3(0.02, 0.03, 0.04), Basis(Vector3.UP, -0.2), _mat2(BRASS, 0.3, 0.8, 0.15))   # clasp
	obox(di + Vector3(0.0, 0.03, 0.13), Vector3(0.012, 0.002, 0.08), Basis(Vector3.UP, -0.2), _mat(MAPLE))                     # ribbon
	# Tarn's cup on its saucer: ivory, the rim band, the dark ring of sediment
	var cp := dk + Vector3(-0.12, top, 0.44)
	_obj = "cup"
	cyl(cp, 0.09, 0.012, IVORY.darkened(0.05), false, 20)
	cyl(cp + Vector3(0, 0.012, 0), 0.055, 0.095, IVORY, false, 20, 0.07)
	cyl(cp + Vector3(0, 0.1, 0), 0.05, 0.004, Color("#3B2A1E"), false, 16)              # dark sediment ring
	box(cp + Vector3(0, 0.095, 0.06), Vector3(0.13, 0.012, 0.01), Color("#6E5A40"), 0.0, false)
	torus_at(cp + Vector3(0, 0.06, 0.072), 0.012, 0.022, _mat(IVORY)).rotation_degrees = Vector3(0, 0, 90)   # handle
	# the sketch of the tiles (Ф-I-2): a loose sheet with the 3×3 panel drawn
	var ts := dk + Vector3(0.26, top, 0.24)
	_obj = "tile_sketch"
	obox(ts + Vector3(0, 0.004, 0), Vector3(0.22, 0.004, 0.28), Basis(Vector3.UP, 0.2), _mat(PAPER.darkened(0.02), 0.06))
	for k in 3:
		for j in 3:
			obox(ts + Vector3(-0.06 + k * 0.06, 0.007, -0.06 + j * 0.06), Vector3(0.045, 0.002, 0.045), Basis(Vector3.UP, 0.2),
				_mat(Color("#3A3A3A") if (k == 1 and j == 1) else (INK if (k + j) % 2 else Color("#6E7A86"))))
	# photo of Tarn in a standing frame at the far edge, south end
	var pt := dk + Vector3(0.38, top, 0.6)
	_obj = "photo"
	obox(pt + Vector3(0, 0.1, 0), Vector3(0.03, 0.2, 0.16), Basis(Vector3.FORWARD, 0.18), _mat(WALNUT.lightened(0.1)))
	obox(pt + Vector3(-0.018, 0.1, 0), Vector3(0.008, 0.15, 0.11), Basis(Vector3.FORWARD, 0.18), _mat(Color("#A8946E"), 0.05))
	obox(pt + Vector3(-0.022, 0.11, 0), Vector3(0.004, 0.07, 0.04), Basis(Vector3.FORWARD, 0.18), _mat(Color("#3A2E22")))   # the figure
	_obj = ""
	anchor("HS-STUDY-DESK", dk + Vector3(-0.1, 0.8, 0.15), ["VP-STUDY-1"], 1.0)
	_chair(dk + Vector3(0.85, 0, 0), 270.0, LEATHER.darkened(0.2))
	# «Полночь» ON the blotter, its far half, turned towards the entrance: brass and ivory, dark glass eyes
	var ow := bl + Vector3(0.12, 0.02, 0.0)
	_obj = "midnight"
	cyl(ow, 0.12, 0.04, WALNUT.lightened(0.05), false, 16)
	var owl_b := Basis(Vector3.UP, deg_to_rad(-285.0))
	var bm := _mat2(BRASS, 0.28, 0.85, 0.12)
	var body := ellipsoid(ow + Vector3(0, 0.2, 0), Vector3(0.1, 0.15, 0.09), BRASS)
	body.material_override = bm
	ellipsoid(ow + Vector3(0, 0.39, 0), Vector3(0.095, 0.08, 0.09), BRASS).material_override = bm
	ellipsoid(ow + owl_b * Vector3(0, 0.2, -0.06), Vector3(0.07, 0.11, 0.04), IVORY)                         # breast
	for s_ in [-1.0, 1.0]:
		# wings: three overlapping brass plates each side (06.12: «крылья из пластин» readable from the viewpoint)
		for k_ in 3:
			obox(ow + owl_b * Vector3(s_ * (0.1 + k_ * 0.006), 0.26 - k_ * 0.055, 0.015 + k_ * 0.008), Vector3(0.016, 0.1, 0.12 - k_ * 0.015),
				owl_b * Basis(Vector3.FORWARD, s_ * (0.12 + k_ * 0.05)), _mat2(BRASS.darkened(k_ * 0.08), 0.28, 0.85, 0.12))
		obox(ow + owl_b * Vector3(s_ * 0.055, 0.475, 0), Vector3(0.025, 0.07, 0.025), owl_b * Basis(Vector3.FORWARD, s_ * 0.3), bm)   # ear tufts
		box(ow + owl_b * Vector3(s_ * 0.035, 0.045, -0.05), Vector3(0.03, 0.02, 0.04), BRASS, 0.0, false)        # feet
		var eye := ow + owl_b * Vector3(s_ * 0.038, 0.4, -0.075)
		ellipsoid(eye, Vector3(0.026, 0.026, 0.012), IVORY)
		ellipsoid(eye + owl_b * Vector3(0, 0, -0.008), Vector3(0.016, 0.016, 0.008), Color("#101418")).material_override = _mat2(Color("#101418"), 0.05, 1.0, 0.0)
	box(ow + owl_b * Vector3(0, 0.36, -0.09), Vector3(0.02, 0.035, 0.02), IVORY.darkened(0.2), 0.0, false)   # beak
	box(ow + owl_b * Vector3(0, 0.28, 0.1), Vector3(0.03, 0.03, 0.03), IRON, 0.0, false)                     # square winding head
	_obj = ""
	anchor("HS-STUDY-MIDNIGHT", ow + Vector3(0, 0.26, 0), ["VP-STUDY-1"], 0.28)
	_plan["landmarks"].append({"room": "study", "icon": "owl", "x": 15.2, "z": -51.5})
	# each object on its own light (note 18): small warm accents from Clara's side
	for tgt in [[bl + Vector3(-0.12, 0.02, 0.18), 0.22], [fo + Vector3(0, 0.03, 0), 0.2], [di + Vector3(0, 0.04, 0), 0.15],
			[cp + Vector3(0, 0.06, 0), 0.1], [ts + Vector3(0, 0.01, 0), 0.15], [pt + Vector3(0, 0.1, 0), 0.1],
			[dk + Vector3(-0.48, 0.62, 0.15), 0.2]]:
		var tp: Vector3 = tgt[0]
		_accent(tp, float(tgt[1]), tp + Vector3(-1.1, 1.0, 0.0), 1.0 if tp.y < F + 0.7 else 2.4)
	# the hand mirror stays at the blotter after STUDY-03 (values PZ-STUDY-03.all.mirror_left_on): layer, shown after
	take_begin("IT-HAND-MIRROR", "desk", ["VP-STUDY-1"], ["cu_study_desk", "cu_study_blotter"])
	_mirror(bl + Vector3(-0.18, 0.02, -0.38))
	take_end()
	# desk lamp (green banker's lamp) and its light — the warm centre of the study
	var lp := dk + Vector3(0.25, 0.77, 0.75)
	cyl(lp, 0.07, 0.02, BRASS.darkened(0.3), false, 10)
	cyl(lp, 0.01, 0.34, BRASS.darkened(0.3), false, 6)
	box(lp + Vector3(-0.08, 0.36, 0), Vector3(0.18, 0.08, 0.3), Color("#2E4A36"), 0.0, false, 0.3)
	_lamp_shade(lp + Vector3(-0.08, 0.31, 0), Vector3(0.14, 0.02, 0.26), 2.6)
	_spot(lp + Vector3(-0.1, 0.32, 0), dk + Vector3(-0.2, 0.77, -0.1), WARM, 3.0, 62.0, true, 2.5)
	_spot(Vector3(13.6, C - 0.15, -51.6), ow + Vector3(0, 0.25, 0), WARM, 2.2, 14.0, false, 4.0)       # the owl's own light
	_omni(Vector3(13.0, F + 2.3, -51.0), Color("#F0CFA0"), 1.2, 9.0, false)                            # fill (darkest room)
	_omni(Vector3(12.0, F + 2.2, -55.0), Color("#F0CFA0"), 0.7, 5.0, false)
	# bookcases: N wall and the tower wall (the future cabinet-door), books as blocks
	# spec v2.1-B (one viewpoint): N wall from W to E — corridor door, safe, bookcase, adjoining door
	_bookcase(Vector3(13.45, F, -57.0 + TI * 0.5 + 0.2), 2.6, 2.4, 180.0, 11)
	_bookcase(Vector3(10.0 + 0.21, F, -53.75), 3.0, 2.35, 90.0, 12)          # v2: plaster of the tower face shows around it
	anchor("HS-STUDY-BOOKCASE", Vector3(10.25, F + 1.4, -53.75), ["VP-STUDY-1", "VP-STUDY-2"], 0.9)
	# the adjoining door to the secretary (П26): its own brass plate, locked
	_casing("z", -57.0, 15.6, 0.9, 2.2, TI * 0.5, WALNUT.darkened(0.25))
	_obj = "secretary_door"
	box(Vector3(15.6, F + 1.1, -57.0 + TI * 0.5 + 0.03), Vector3(0.88, 2.18, 0.05), WALNUT.darkened(0.05), 0.0, false)
	_keyhole(Vector3(15.9, F + 1.05, -57.0 + TI * 0.5 + 0.06), 180.0)
	_obj = ""
	anchor("HS-STUDY-ADJDOOR", Vector3(15.6, F + 1.1, -57.0 + TI * 0.5 + 0.05), ["VP-STUDY-1", "VP-STUDY-2"], 0.55)
	# safe (code — act II): iron box with a brass dial on the N wall between the corridor door and the bookcase
	# (spec v2.1-B: north side of VP-STUDY-1), its door facing south into the room
	var sf := Vector3(11.35, F, -57.0 + TI * 0.5 + 0.32)
	_obj = "safe"
	box(sf + Vector3(0, 0.45, 0), Vector3(0.62, 0.9, 0.58), IRON.lightened(0.06)).set_meta("hide_for", ["state:safe_open"])
	disc(sf + Vector3(0, 0.55, 0.3), 0.07, 0.02, 0.0, BRASS).set_meta("hide_for", ["state:safe_open"])
	box(sf + Vector3(-0.15, 0.35, 0.3), Vector3(0.1, 0.04, 0.02), BRASS, 0.0, false).set_meta("hide_for", ["state:safe_open"])
	_obj = ""
	anchor("HS-STUDY-SAFE", sf + Vector3(0, 0.5, 0.31), ["VP-STUDY-1", "VP-STUDY-2"], 0.45)
	# the alcove SE: arch with curtains, the untouched bed, a coat on the hook (new world fact, writer.md)
	var al_x := 13.4
	var al_z := -48.7                                   # v2 (06.12): the niche wall faces north, the arch in it
	box(Vector3(al_x + 0.07, (F + C) * 0.5, -46.35), Vector3(0.14, C - F, 4.7), STUDY_WALL)                   # W wall of the niche
	box(Vector3(al_x + 0.15, (F + C) * 0.5, al_z), Vector3(0.3, C - F, 0.14), STUDY_WALL)                     # arch jamb W
	box(Vector3(16.85, (F + C) * 0.5, al_z), Vector3(0.3, C - F, 0.14), STUDY_WALL)                          # arch jamb E
	box(Vector3(15.1, F + 2.75 + (C - F - 2.75) * 0.5, al_z), Vector3(3.2, C - F - 2.75, 0.14), STUDY_WALL)  # lintel
	for k_ in 6:                                                                                              # arch haunches
		var t_ := (k_ + 0.5) / 6.0
		var hw := 1.5 * (1.0 - sqrt(1.0 - t_ * t_))
		box(Vector3(13.7 + hw * 0.5, F + 2.45 + t_ * 0.3, al_z), Vector3(hw + 0.01, 0.06, 0.14), STUDY_WALL)
		box(Vector3(16.7 - hw * 0.5, F + 2.45 + t_ * 0.3, al_z), Vector3(hw + 0.01, 0.06, 0.14), STUDY_WALL)
	box(Vector3(15.2, F + 2.82, al_z - 0.09), Vector3(3.3, 0.06, 0.06), WALNUT.darkened(0.2), 0.0, false)  # curtain rod
	for cz in [[13.9, 0.42], [16.45, 0.55]]:                                                                   # portieres, gathered
		box(Vector3(cz[0], F + 1.4, al_z - 0.12), Vector3(cz[1], 2.8, 0.12), Color("#5A2420"), 0.0, false)
	_obj = "alcove_bed"
	box(Vector3(15.6, F + 0.25, -45.6), Vector3(2.0, 0.5, 1.6), FURN)
	box(Vector3(15.6, F + 0.52, -45.6), Vector3(1.96, 0.08, 1.56), Color("#A89E8A"), 0.0, false)              # smooth cover
	box(Vector3(16.45, F + 0.62, -45.6), Vector3(0.3, 0.14, 1.0), Color("#A39A88"), 0.0, false)                # pillow
	box(Vector3(16.75, F + 0.7, -45.6), Vector3(0.1, 1.4, 1.7), FURN, 0.0, false)                              # headboard
	_obj = "alcove_hooks"                            # two EMPTY hooks by the headboard (spec 3.5, DLG-STUDY-010): coat and hat are on the pier
	box(Vector3(17.0 - TX - 0.02, F + 1.75, -46.95), Vector3(0.03, 0.08, 0.5), WALNUT.darkened(0.1), 0.0, false)
	for hz in [-47.1, -46.8]:
		box(Vector3(17.0 - TX - 0.07, F + 1.73, hz), Vector3(0.1, 0.03, 0.03), BRASS, 0.0, false, 0.1)
	_obj = ""
	anchor("HS-STUDY-ALCOVE", Vector3(15.3, F + 0.9, -45.6), ["VP-STUDY-1", "VP-STUDY-2"], 1.0)
	_lamp_shade(Vector3(16.55, F + 1.3, -44.75), Vector3(0.14, 0.16, 0.14), 2.2)
	_omni(Vector3(16.2, F + 1.45, -45.0), WARM, 1.0, 3.5, false)
	_spot(Vector3(14.6, C - 0.15, -48.2), Vector3(15.6, F + 0.5, -45.6), WARM, 3.5, 40.0, true, 5.5)   # the bed on the light
	# terrace glass door (П19 — opens from inside, the short way to the drive)
	_obj = "terrace_door"
	var td := _leaf("x", 9.0 + TX * 0.5, -47.3 - 0.4, 0.8, 1.95, "closed", 1, -1, WALNUT.lightened(0.05), true)
	var td2 := _leaf("x", 9.0 + TX * 0.5, -47.3 + 0.4, 0.8, 1.95, "closed", 1, 1, WALNUT.lightened(0.05), true)
	_obj = ""
	td.name = "TerraceDoorA"
	td2.name = "TerraceDoorB"
	_spot(Vector3(6.2, 3.2, -47.3), Vector3(11.0, F, -47.3), COLD, 2.6, 34.0, true, 8.0)
	_mark("VP-STUDY-1", "VP-CORR-1", Vector2(10.0, -57.0))
	_mark("VP-STUDY-1", "VP-STUDY-2", VP_POS["VP-STUDY-2"])
	_mark("VP-STUDY-2", "VP-STUDY-1", VP_POS["VP-STUDY-1"])
	anchor("HS-STUDY-TERRACE", Vector3(9.0 + TX + 0.05, F + 1.0, -47.3), ["VP-STUDY-1", "VP-STUDY-2"], 0.8)
	_study_living()


## The «lived-in» study (owner 06.12, designer.md 2.2): things of plain life around the puzzle objects, all of them
## more than 10° from the touch zones of VP-STUDY-1 and none from the v2.1-D list (no clocks, no owls, no dates,
## no letters, the plaid only folded on the armrest).
func _study_living() -> void:
	# reading corner on the W wall between the tower and the terrace door: wing armchair, side table, floor lamp
	var ac := Vector3(9.0 + TX + 0.55, F, -50.0)
	var ab := Basis(Vector3.UP, deg_to_rad(-90.0))
	var lth := LEATHER.darkened(0.1)
	obox(ac + Vector3(0, 0.25, 0), Vector3(0.78, 0.5, 0.78), ab, _mat(lth))                                  # seat block
	obox(ac + ab * Vector3(0, 0.75, 0.34), Vector3(0.78, 0.95, 0.14), ab, _mat(lth))                          # back
	for s_ in [-1.0, 1.0]:
		obox(ac + ab * Vector3(s_ * 0.36, 0.6, 0.0), Vector3(0.12, 0.3, 0.76), ab, _mat(lth))              # arms
	obox(ac + ab * Vector3(0.36, 0.77, 0.0), Vector3(0.18, 0.06, 0.5), ab, _mat(Color("#6B5A3E")))         # folded plaid
	var st := Vector3(9.0 + TX + 0.45, F, -51.0)
	cyl(st, 0.03, 0.6, WALNUT, false, 8)
	cyl(st + Vector3(0, 0.6, 0), 0.24, 0.03, WALNUT.lightened(0.05), false, 20)
	obox(st + Vector3(0.02, 0.66, 0.02), Vector3(0.16, 0.05, 0.22), Basis.IDENTITY, _mat(Color("#3E4A5A")))  # a book
	var fl := Vector3(9.0 + TX + 0.35, F, -49.2)
	cyl(fl, 0.13, 0.03, BRASS.darkened(0.35), false, 12)
	cyl(fl, 0.015, 1.45, BRASS.darkened(0.35), false, 6)
	cyl(fl + Vector3(0, 1.42, 0), 0.2, 0.26, Color("#E8C89A"), false, 16, 0.12)
	_lamp_shade(fl + Vector3(0, 1.5, 0), Vector3(0.18, 0.1, 0.18), 1.6)
	_omni(fl + Vector3(0.1, 1.45, 0), WARM, 0.9, 3.5, false)
	# E wall north of the desk: a landscape in a heavy gilt frame; the window gets heavy curtains
	box(Vector3(17.0 - TX - 0.03, F + 1.85, -54.6), Vector3(0.05, 0.75, 1.0), BRASS.darkened(0.25), 0.0, false)
	box(Vector3(17.0 - TX - 0.06, F + 1.85, -54.6), Vector3(0.02, 0.6, 0.85), Color("#4E5A3E"), 0.0, false)
	for cz in [-52.25, -50.75]:
		box(Vector3(17.0 - TX - 0.08, F + 1.65, cz), Vector3(0.08, 2.9, 0.42), Color("#4A2622"), 0.0, false)
	box(Vector3(17.0 - TX - 0.1, F + 3.12, -51.5), Vector3(0.06, 0.12, 2.0), WALNUT, 0.0, false)              # pelmet
	# S wall west of the alcove: chest of drawers with a decanter on a tray and two framed prints above
	var ch := Vector3(11.2, F, -44.0 - TX - 0.25)
	box(ch + Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 0.48), WALNUT.lightened(0.04))
	for k in 3:
		box(ch + Vector3(0, 0.18 + k * 0.26, -0.245), Vector3(1.1, 0.2, 0.01), WALNUT.lightened(0.1), 0.0, false)
	box(ch + Vector3(-0.2, 0.91, 0), Vector3(0.45, 0.015, 0.3), BRASS.darkened(0.2), 0.0, false)
	cyl(ch + Vector3(-0.25, 0.92, 0), 0.06, 0.22, Color("#8A5A3A"), false, 12, 0.03)                          # decanter
	cyl(ch + Vector3(-0.08, 0.92, 0.02), 0.03, 0.08, Color("#C8C8C0"), false, 10)                            # glass
	for cx_ in [0.25, 0.45]:
		cyl(ch + Vector3(cx_, 0.9, 0), 0.045, 0.03, BRASS.darkened(0.2), false, 10)
		cyl(ch + Vector3(cx_, 0.9, 0), 0.015, 0.22, BRASS.darkened(0.2), false, 8)
		cyl(ch + Vector3(cx_, 1.12, 0), 0.012, 0.14, Color("#E8E0C8"), false, 8)                            # candles
	cyl(Vector3(14.35, F, -52.75), 0.15, 0.32, Color("#8A6A42"), false, 14, 0.18)                          # wastepaper basket
	box(st + Vector3(-0.05, 0.7, -0.08), Vector3(0.22, 0.03, 0.3), Color("#D8D0BC"), 0.0, false)            # papers
	cyl(Vector3(16.25, F, -49.55), 0.14, 0.75, WALNUT.darkened(0.1), false, 10, 0.1)                       # plant stand
	ellipsoid(Vector3(16.25, F + 1.0, -49.55), Vector3(0.38, 0.3, 0.38), HEDGE.lightened(0.05))           # fern
	for px_ in [10.75, 11.65]:
		box(Vector3(px_, F + 1.75, -44.0 - TX - 0.03), Vector3(0.5, 0.62, 0.04), WALNUT.darkened(0.1), 0.0, false)
		box(Vector3(px_, F + 1.75, -44.0 - TX - 0.055), Vector3(0.4, 0.5, 0.01), Color("#C9BB98"), 0.0, false)
	# two sconces by the bookcase (no pendant: from the centre of the room it filled the sky of the panorama)
	for sx_ in [11.95, 14.95]:
		var sc := Vector3(sx_, F + 2.0, -57.0 + TI * 0.5 + 0.1)
		box(sc, Vector3(0.08, 0.14, 0.05), BRASS.darkened(0.2), 0.0, false)
		_lamp_shade(sc + Vector3(0, 0.12, 0.1), Vector3(0.12, 0.12, 0.12), 1.8)
		_omni(sc + Vector3(0, 0.12, 0.2), WARM, 0.5, 2.5, false)


# ------------------------------------------------------------------ closed rooms (their floors for door views)

func _closed_rooms() -> void:
	# billiard and library: zone 3 rooms (_billiard, _library); secretary's office (dark): floor only
	_room("sec")
	_floor(11.0, 17.0, -75.0, -57.0, Color("#3E3024"))


## Annex north of the living room (house-only: zone 1 never sees the north side): salon (closed), orangery (glass).
func _annex() -> void:
	_room("orangery")
	box(Vector3(-7.0, F * 0.5, -86.5), Vector3(5.0, F, 5.0), STONE_DARK)
	box(Vector3(-7.0, F - 0.02, -86.5), Vector3(4.9, 0.04, 4.9), Color("#7A7268"))
	var gm := _mat2(Color("#B9C8C6"), 0.05, 0.9, 0.12, 0.3)
	obox(Vector3(-4.5, F + 1.6, -86.5), Vector3(0.02, 3.2, 5.0), Basis(), gm)
	obox(Vector3(-9.5, F + 1.6, -86.5), Vector3(0.02, 3.2, 5.0), Basis(), gm)
	obox(Vector3(-7.0, F + 1.6, -89.0), Vector3(5.0, 3.2, 0.02), Basis(), gm)
	obox(Vector3(-7.0, F + 3.25, -86.5), Vector3(5.0, 0.02, 5.0), Basis(), gm)
	for k in 5:
		box(Vector3(-9.5 + k * 1.25, F + 1.6, -89.0), Vector3(0.05, 3.2, 0.05), IRON, 0.0, false)
	for p in [Vector2(-8.4, -86.0), Vector2(-6.0, -87.6), Vector2(-5.4, -85.4), Vector2(-7.6, -88.2)]:
		cyl(Vector3(p.x, F, p.y), 0.22, 0.4, Color("#7A4A32"), false, 10)
		ellipsoid(Vector3(p.x, F + 0.95, p.y), Vector3(0.45, 0.6, 0.45), HEDGE.lightened(0.1))
	_room("salon")
	box(Vector3(-12.25, (F + C) * 0.5 + 0.4, -87.0), Vector3(5.5, C + 0.8, 6.0), PLASTER)
	hip(Vector3(-12.25, C + 0.8, -87.0), 6.0, 6.5, 1.6, SLATE)


# ------------------------------------------------------------------ photographs (album, LIV-03)

## «Мастерская, 1901» (spec v2.0-E 5.5, designer 9.2): a real scene, not a placeholder — two masters, the workbench
## with a vice, the sign over the door, the wall clock, the window with a cat, the lamp, two aprons on hooks, two mugs,
## a crate with marks. Built far away (Room_workshop, seen only by the photo cameras). States: state:photo_orig — the
## original in the album; state:copy_easy / copy_normal / copy_hard — the retouched copy in the frame, with the
## differences of the level (values PZ-LIV-03 diffs). obj_id = the ID of the difference → its zone (cu_zones.py →
## puzzles/layouts.yaml PZ-LIV-03). Logical differences are the retoucher's traces of the removed man.
const WS := Vector3(300.0, 40.0, 0.0)
const PHOTO_ALL := ["state:photo_orig", "state:copy_easy", "state:copy_normal", "state:copy_hard"]
const PHOTO_COPIES := ["state:copy_easy", "state:copy_normal", "state:copy_hard"]


func _only(states: Array) -> Node3D:
	var n := Node3D.new()
	n.set_meta("show_for", states)
	_geo.add_child(n)
	_geo = n
	return n


func _workshop_photo() -> void:
	var room := _room("workshop")
	var w := WS
	var plank := Color("#7A5E44")
	var wall := Color("#B8AA90")
	# room: floor of boards, back wall (north), side walls, ceiling
	box(w + Vector3(0, -0.03, 0), Vector3(7.0, 0.06, 6.0), plank, 0.0, false)
	for k in 14:
		box(w + Vector3(-3.5 + k * 0.5, 0.002, 0), Vector3(0.01, 0.004, 6.0), plank.darkened(0.35), 0.0, false)
	box(w + Vector3(0, 1.6, -2.5), Vector3(7.0, 3.2, 0.1), wall, 0.0, false)
	box(w + Vector3(-3.4, 1.6, 0), Vector3(0.1, 3.2, 6.0), wall.darkened(0.1), 0.0, false)
	box(w + Vector3(3.4, 1.6, 0), Vector3(0.1, 3.2, 6.0), wall.darkened(0.1), 0.0, false)
	box(w + Vector3(0, 3.2, 0), Vector3(7.0, 0.1, 6.0), wall.darkened(0.3), 0.0, false)
	# window (left): bright panes, a figure's reflection in the glass (window_reflection), the cat on the sill (cat)
	_obj = "window_reflection"
	box(w + Vector3(-2.2, 1.7, -2.44), Vector3(1.2, 1.2, 0.02), Color("#E8E4D8"), 0.0, false, 0.6)
	_obj = ""
	for k in 3:
		box(w + Vector3(-2.2, 1.1 + k * 0.6, -2.43), Vector3(1.24, 0.04, 0.03), Color("#3A2E22"), 0.0, false)
	box(w + Vector3(-2.2, 1.7, -2.43), Vector3(0.04, 1.24, 0.03), Color("#3A2E22"), 0.0, false)
	_obj = "window_reflection"
	box(w + Vector3(-1.95, 1.6, -2.425), Vector3(0.14, 0.5, 0.005), Color("#8A8478"), 0.0, false, 0.2)    # the ghost figure
	ellipsoid(w + Vector3(-1.95, 1.93, -2.425), Vector3(0.06, 0.07, 0.004), Color("#8A8478"))
	_obj = ""
	box(w + Vector3(-2.2, 1.06, -2.35), Vector3(1.3, 0.05, 0.25), Color("#5A4632"), 0.0, false)            # sill
	var cat := _only(["state:photo_orig"])
	_obj = "cat"
	ellipsoid(w + Vector3(-2.55, 1.2, -2.33), Vector3(0.14, 0.1, 0.08), Color("#2A2420"))
	ellipsoid(w + Vector3(-2.4, 1.3, -2.33), Vector3(0.06, 0.06, 0.06), Color("#2A2420"))
	for e in [-0.025, 0.025]:
		box(w + Vector3(-2.4 + e, 1.37, -2.33), Vector3(0.02, 0.04, 0.02), Color("#2A2420"), 0.0, false)
	capsule(w + Vector3(-2.68, 1.15, -2.3), w + Vector3(-2.75, 1.1, -2.2), 0.015, _mat(Color("#2A2420")))
	_obj = ""
	_geo = room
	# door (right) with the sign over it (sign_board: an owl in the original, a gear on the copy)
	box(w + Vector3(2.2, 1.05, -2.44), Vector3(0.9, 2.1, 0.04), Color("#4A3424"), 0.0, false)
	_obj = "sign_board"
	box(w + Vector3(2.2, 2.5, -2.42), Vector3(0.9, 0.36, 0.04), Color("#E2D6BE"), 0.0, false)
	_only(["state:photo_orig"])
	for e in [-0.1, 0.1]:
		disc(w + Vector3(2.2 + e, 2.52, -2.39), 0.07, 0.01, 180.0, Color("#2A2420"))
		disc(w + Vector3(2.2 + e, 2.52, -2.385), 0.03, 0.01, 180.0, Color("#E2D6BE"))
	box(w + Vector3(2.2, 2.42, -2.39), Vector3(0.05, 0.05, 0.01), Color("#2A2420"), 45.0, false)
	_geo = room
	_only(PHOTO_COPIES)
	disc(w + Vector3(2.2, 2.5, -2.39), 0.11, 0.01, 180.0, Color("#2A2420"))
	disc(w + Vector3(2.2, 2.5, -2.385), 0.05, 0.01, 180.0, Color("#E2D6BE"))
	for k in 8:
		var a := TAU * k / 8.0
		box(w + Vector3(2.2 + cos(a) * 0.13, 2.5 + sin(a) * 0.13, -2.39), Vector3(0.04, 0.04, 0.01), Color("#2A2420"), 0.0, false)
	_geo = room
	_obj = ""
	# wall clock (wall_clock): 3:10 on the original, 4:40 on the copy
	_obj = "wall_clock"
	disc(w + Vector3(0.9, 2.45, -2.42), 0.24, 0.04, 180.0, Color("#3A2E22"))
	disc(w + Vector3(0.9, 2.45, -2.395), 0.2, 0.01, 180.0, Color("#EDE5CF"))
	for st_ in [["state:photo_orig", 95.0, 60.0], ["copies", 140.0, 240.0]]:      # 3:10 / 4:40
		_only(["state:photo_orig"] if st_[0] == "state:photo_orig" else PHOTO_COPIES)
		for hand in [[float(st_[1]), 0.11, 0.038], [float(st_[2]), 0.17, 0.026]]:   # thick: readable on a phone (LIV-03 check)
			var ha := deg_to_rad(float(hand[0]))
			obox(w + Vector3(0.9 + sin(ha) * float(hand[1]) * 0.5, 2.45 + cos(ha) * float(hand[1]) * 0.5, -2.385),
				Vector3(float(hand[2]), float(hand[1]), 0.006), Basis(Vector3.FORWARD, -ha), _mat(Color("#1A1A1A")))
		_geo = room
	_obj = ""
	# hooks with two aprons (two_aprons_one_man — logical on the copy: two aprons, one master)
	_obj = "two_aprons_one_man"
	for k in 2:
		box(w + Vector3(-0.6 + k * 0.35, 2.1, -2.43), Vector3(0.05, 0.05, 0.06), Color("#2A2420"), 0.0, false)
		box(w + Vector3(-0.6 + k * 0.35, 1.7, -2.42), Vector3(0.28, 0.75, 0.02), Color("#8A7A62"), 0.0, false)
	_obj = ""
	# the lamp over the bench; its shadow on the back wall (lamp_shadow: on the hard copy a painted shadow the wrong way)
	capsule(w + Vector3(0.0, 3.15, -0.8), w + Vector3(0.0, 2.5, -0.8), 0.01, _mat(Color("#2A2420")))
	cyl(w + Vector3(0.0, 2.35, -0.8), 0.25, 0.16, Color("#3A3A34"), false, 16, 0.08)
	_obj = "lamp_shadow"
	box(w + Vector3(0.35, 2.75, -2.44), Vector3(0.5, 0.3, 0.01), wall.darkened(0.35), 0.0, false)
	_only(["state:copy_hard"])
	box(w + Vector3(-0.35, 2.75, -2.435), Vector3(0.5, 0.3, 0.01), wall.darkened(0.4), 0.0, false)
	box(w + Vector3(0.35, 2.75, -2.435), Vector3(0.5, 0.3, 0.01), wall, 0.0, false)                        # painted over
	_geo = room
	_obj = ""
	# the workbench, the vice (vice_handle), tools, two mugs (two_mugs_one_man), the crate with marks (crate_year)
	box(w + Vector3(0, 0.45, -1.2), Vector3(2.6, 0.9, 0.8), Color("#5A4232"), 0.0, false)
	box(w + Vector3(0, 0.92, -1.2), Vector3(2.7, 0.06, 0.85), Color("#6E5440"), 0.0, false)
	for k in 4:
		box(w + Vector3(-0.6 + k * 0.25, 1.0, -1.45), Vector3(0.04, 0.12, 0.3), Color("#3A3A3A"), 20.0 * k, false)   # tools
	_obj = "vice_handle"
	box(w + Vector3(1.05, 1.05, -0.9), Vector3(0.25, 0.2, 0.2), Color("#3A3E44"), 0.0, false)
	_only(["state:photo_orig", "state:copy_easy", "state:copy_normal"])
	box(w + Vector3(1.05, 1.05, -0.75), Vector3(0.045, 0.42, 0.045), Color("#1E1E1E"), 0.0, false)        # handle vertical
	for e in [-0.21, 0.21]:
		ellipsoid(w + Vector3(1.05, 1.05 + e, -0.75), Vector3(0.045, 0.045, 0.045), Color("#1E1E1E"))     # knobs
	_geo = room                                     # the hard copy: no handle (DLG-LIV-051)
	_obj = "two_mugs_one_man"
	for mx in [-0.15, 0.03]:
		cyl(w + Vector3(mx, 0.95, -0.9), 0.05, 0.11, Color("#D8D0BE"), false, 14)
	_obj = ""
	box(w + Vector3(1.5, 0.3, -0.4), Vector3(0.6, 0.6, 0.5), Color("#8A6A48"), 0.0, false)
	_obj = "crate_year"                              # the zone = the plate with the figures, not the whole crate
	box(w + Vector3(1.5, 0.36, -0.145), Vector3(0.5, 0.2, 0.01), Color("#D8C8A8"), 0.0, false)
	_only(["state:photo_orig"])
	_digits("1896", w + Vector3(1.5, 0.36, -0.138), 0.0, 0.17, Color("#1A1410"))
	_geo = room
	_only(PHOTO_COPIES)
	_digits("1872", w + Vector3(1.5, 0.36, -0.138), 0.0, 0.17, Color("#1A1410"))
	_geo = room
	_obj = ""
	# floor seam behind the bench, past its left end (floorboard_seam, DLG-LIV-049 «за верстаком»): on the hard copy a
	# retouched patch whose boards do not line up with the floor around it, cut by two straight seams
	_obj = "floorboard_seam"
	box(w + Vector3(-2.4, 0.001, -2.05), Vector3(1.0, 0.002, 0.7), plank, 0.0, false)                  # zone, under the board lines
	_only(["state:copy_hard"])
	box(w + Vector3(-2.4, 0.006, -2.05), Vector3(1.0, 0.004, 0.7), plank.lightened(0.3), 0.0, false)
	for bx in [-2.75, -2.25]:                                                                            # board lines, off by 0.25
		box(w + Vector3(bx, 0.009, -2.05), Vector3(0.02, 0.004, 0.7), plank.darkened(0.4), 0.0, false)
	for e in [-0.35, 0.35]:
		box(w + Vector3(-2.4, 0.009, -2.05 + e), Vector3(1.0, 0.004, 0.03), plank.darkened(0.6), 0.0, false)   # the seams
	_geo = room
	_obj = ""
	# the two masters: Tarn (right, cap) stays; the second master at the bench (worker) is gone on the copy — on normal
	# and hard his shadow stays on the floor (worker_shadow_left: a retoucher's miss)
	var tarn := person("fig_felix", w + Vector3(0.55, 0, -0.55), 200.0)
	tarn.get_parent().remove_child(tarn)
	room.add_child(tarn)
	box(w + Vector3(0.55, 1.75, -0.55), Vector3(0.24, 0.06, 0.24), Color("#2A2420"), 0.0, false)          # cap
	box(w + Vector3(0.55, 1.0, -0.38), Vector3(0.36, 0.7, 0.02), Color("#8A7A62"), 0.0, false)            # apron
	_only(["state:photo_orig"])
	_obj = "worker"
	var vel := person("fig_felix", w + Vector3(-0.75, 0, -0.62), 170.0)
	vel.get_parent().remove_child(vel)
	_geo.add_child(vel)
	for c in vel.get_children():
		if c is GeometryInstance3D:
			c.set_meta("obj_id", "worker")
			c.set_meta("id_keep", true)              # his floor shadow too (transparent; render_closeups keeps it)
	box(w + Vector3(-0.75, 1.0, -0.45), Vector3(0.36, 0.7, 0.02), Color("#8A7A62"), 0.0, false)
	_obj = ""
	_geo = room
	_only(["state:copy_normal", "state:copy_hard"])
	var ghost := person("fig_felix", w + Vector3(-0.75, 0, -0.62), 170.0)
	ghost.get_parent().remove_child(ghost)
	_geo.add_child(ghost)
	for c in ghost.get_children():
		var is_disc: bool = c is MeshInstance3D and (c as MeshInstance3D).mesh is CylinderMesh and ((c as MeshInstance3D).mesh as CylinderMesh).height < 0.01
		if c is GeometryInstance3D and not is_disc:        # the man is gone, his shadow on the floor stays
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_geo = room
	_obj = "worker_shadow_left"
	box(w + Vector3(-0.75, 0.004, -0.55), Vector3(0.8, 0.004, 0.5), plank, 0.0, false)                   # the shadow's patch (zone)
	_obj = ""
	# light: a low sun through the window (long shadows to the right), soft fill, the lamp
	_spot(w + Vector3(-2.4, 2.6, -3.5), w + Vector3(0.2, 0.0, 0.3), Color("#FFF0D8"), 9.0, 50.0, true, 9.0)
	_omni(w + Vector3(0, 2.6, 1.5), Color("#E8E0D0"), 1.4, 9.0, false)
	_omni(w + Vector3(0, 2.2, -0.8), WARM, 0.8, 3.0, false)
	_geo = _geo_root
	# an album page: the house from the drive («Дом, 1899» — caption by the engine)
	cu_camera("photo_album_house", Vector3(-2.0, 1.7, -50.5), Vector3(0.5, 4.5, -72.0), 50.0, Vector2i(1600, 1200), {}, false)
	_closeups.get_child(_closeups.get_child_count() - 1).set_meta("rooms", ["shell"])
	# cameras: the photograph 4:3 (1600 × 1200), the same for all four states
	for st_ in PHOTO_ALL:
		var name := "photo_workshop_orig" if st_ == "state:photo_orig" else "photo_workshop_%s" % str(st_).replace("state:copy_", "copy_")
		cu_camera(name, w + Vector3(0.1, 1.6, 2.6), w + Vector3(0.1, 1.25, -1.2), 52.0, Vector2i(1600, 1200), {}, true)
		var m: Node3D = _closeups.get_child(_closeups.get_child_count() - 1)
		m.set_meta("rooms", ["workshop"])
		m.set_meta("vp", st_)
		m.set_meta("id_states", PHOTO_ALL)          # the same ID colours in all four states (render_closeups.gd)


# ------------------------------------------------------------------ item icons (designer 3, rework 30.11)

## Models of every bag item for the 256×256 icons (art_src/render_icons.gd): node IconModels (hidden in every other
## render), one child per inspect asset of data/world/items.yaml, built at the child's origin. Same material code as
## the world (brass, ivory, dark wood, glass); similar items differ by silhouette (three keys, two jars).
func _icon_models() -> void:
	var root := Node3D.new()
	root.name = "IconModels"
	root.visible = false
	add_child(root)
	var prev := _geo
	var models := ["item_owl", "item_glasses", "doc_ticket", "item_study_key", "item_jar", "item_sediment_jar",
		"item_hand_mirror", "item_poker", "item_pendulum_bob", "item_clock_key", "item_lib_key", "item_clock_card", "item_owlpath",
		# zone 3 (slice-03 8.1): Julian's IOU, his room key, the banded bundle, the second brass feather (F2)
		"item_iou", "item_jul_key", "item_money", "item_feather2"]
	for i in models.size():
		var n := Node3D.new()
		n.name = models[i]
		n.position = Vector3(500.0 + i * 3.0, 0, 0)
		root.add_child(n)
		_geo = n
		_icon_model(models[i])
	_geo = prev


func _icon_model(asset: String) -> void:
	var o := Vector3.ZERO
	var bm := _mat2(BRASS, 0.28, 0.85, 0.12)
	match asset:
		"item_owl":                                   # Clara's small wind-up owl, the signed base visible
			cyl(o, 0.05, 0.02, WALNUT.lightened(0.1), false, 20)
			for k in 4:
				box(o + Vector3(cos(TAU * k / 4.0) * 0.035, 0.012, sin(TAU * k / 4.0) * 0.035), Vector3(0.012, 0.004, 0.012), IVORY, 0.0, false)
			ellipsoid(o + Vector3(0, 0.07, 0), Vector3(0.04, 0.055, 0.035), BRASS).material_override = bm
			ellipsoid(o + Vector3(0, 0.14, 0), Vector3(0.037, 0.032, 0.035), BRASS).material_override = bm
			for sx in [-1.0, 1.0]:
				ellipsoid(o + Vector3(sx * 0.015, 0.145, -0.03), Vector3(0.011, 0.011, 0.005), IVORY)
				box(o + Vector3(sx * 0.02, 0.175, 0), Vector3(0.012, 0.022, 0.012), BRASS, 0.0, false)
		"item_glasses":
			for sx in [-1.0, 1.0]:
				torus_at(o + Vector3(sx * 0.035, 0, 0), 0.024, 0.028, _mat(IRON.lightened(0.2))).rotation_degrees = Vector3(90, 0, 0)
				disc(o + Vector3(sx * 0.035, 0, 0), 0.025, 0.002, 0.0, Color("#C9D4D6"), 0.1)
				capsule(o + Vector3(sx * 0.062, 0.005, 0), o + Vector3(sx * 0.07, 0.0, 0.1), 0.003, _mat(IRON.lightened(0.2)))
			capsule(o + Vector3(-0.01, 0.008, 0), o + Vector3(0.01, 0.008, 0), 0.003, _mat(IRON.lightened(0.2)))
		"doc_ticket":                                 # card ticket with punch holes and big figures
			box(o, Vector3(0.12, 0.004, 0.06), Color("#D8C49A"), 0.0, false)
			for k in 3:
				cyl(o + Vector3(-0.04 + k * 0.02, -0.003, 0.018), 0.005, 0.008, Color("#1A1A1A"), false, 10)
			for k in 4:
				box(o + Vector3(0.02 + k * 0.012, 0.003, -0.008), Vector3(0.006, 0.002, 0.018), INK, 0.0, false)
		"item_study_key":                             # long key, the bow is an owl head (two ear tufts)
			torus_at(o + Vector3(0, 0, -0.05), 0.014, 0.026, bm)
			for sx in [-1.0, 1.0]:
				box(o + Vector3(sx * 0.016, 0, -0.078), Vector3(0.01, 0.008, 0.016), BRASS, 0.0, false)
			box(o + Vector3(0, 0, 0.02), Vector3(0.01, 0.01, 0.12), BRASS, 0.0, false)
			box(o + Vector3(0.012, 0, 0.07), Vector3(0.02, 0.01, 0.02), BRASS, 0.0, false)
			box(o + Vector3(0.012, 0, 0.05), Vector3(0.014, 0.01, 0.01), BRASS, 0.0, false)
		"item_jar", "item_sediment_jar":
			cyl(o, 0.045, 0.14, Color.WHITE, false, 20).material_override = _mat2(Color("#DCE6E8"), 0.03, 1.0, 0.25, 0.55)
			cyl(o + Vector3(0, 0.14, 0), 0.047, 0.025, BRASS, false, 20).material_override = bm
			if asset == "item_sediment_jar":
				cyl(o + Vector3(0, 0.004, 0), 0.042, 0.035, Color("#4A3020"), false, 20)
				obox(o + Vector3(-0.02, 0.08, 0.041), Vector3(0.05, 0.045, 0.004), Basis(Vector3.UP, deg_to_rad(-30.0)), _mat(PAPER, 0.1))   # label
				obox(o + Vector3(-0.021, 0.08, 0.044), Vector3(0.026, 0.007, 0.003), Basis(Vector3.UP, deg_to_rad(-30.0)) * Basis(Vector3.FORWARD, 0.7), _mat(Color("#2E5A2E")))
		"item_hand_mirror":
			_mirror(o)
		"item_poker":
			capsule(o + Vector3(-0.15, 0, 0), o + Vector3(0.15, 0, 0), 0.008, _mat(IRON.lightened(0.15)))
			capsule(o + Vector3(0.15, 0, 0), o + Vector3(0.18, 0.0, 0.04), 0.008, _mat(IRON.lightened(0.15)))   # the hook
			ellipsoid(o + Vector3(-0.17, 0, 0), Vector3(0.025, 0.018, 0.018), BRASS)
		"item_pendulum_bob":
			_bob(o)
		"item_clock_key":
			_clock_key(o)
		"item_lib_key":
			_lib_key(o)
		"item_clock_card":
			_clock_card(o)
		"item_owlpath":
			_feather(o)
		"item_iou":                                   # a folded sheet: three ink lines and a signature flourish
			box(o, Vector3(0.09, 0.004, 0.13), PAPER, 0.0, false)
			obox(o + Vector3(0, 0.006, -0.035), Vector3(0.09, 0.003, 0.06), Basis(Vector3.RIGHT, deg_to_rad(-18.0)), _mat(PAPER.darkened(0.08)))
			for k in 3:
				box(o + Vector3(-0.005, 0.003, 0.0 + k * 0.016), Vector3(0.06 - k * 0.012, 0.002, 0.004), INK, 0.0, false)
			box(o + Vector3(0.022, 0.003, 0.05), Vector3(0.03, 0.002, 0.006), INK, 25.0, false)
		"item_jul_key":                               # a small steel key, the bow a spade (♠ — the card player)
			var sm := _mat(IRON.lightened(0.35))
			ellipsoid(o + Vector3(0, 0.005, -0.035), Vector3(0.018, 0.005, 0.02), IRON.lightened(0.35)).material_override = sm
			box(o + Vector3(0, 0.005, -0.012), Vector3(0.006, 0.006, 0.012), IRON.lightened(0.35), 0.0, false)
			box(o + Vector3(0, 0.005, 0.02), Vector3(0.008, 0.008, 0.05), IRON.lightened(0.35), 0.0, false)
			box(o + Vector3(0.008, 0.005, 0.04), Vector3(0.012, 0.008, 0.01), IRON.lightened(0.35), 0.0, false)
		"item_money":                                 # a stack of notes, a paper bank band with Tarn's seal (owl in a circle)
			box(o, Vector3(0.14, 0.03, 0.07), Color("#B8C4A0"), 0.0, false)
			box(o + Vector3(0, 0.001, 0), Vector3(0.035, 0.034, 0.074), IVORY, 0.0, false)
			cyl(o + Vector3(0, 0.017, 0), 0.012, 0.002, Color("#8A2A20"), false, 16)
		"item_feather2":                              # F2: a brass feather, a clock-face mark on the back
			ellipsoid(o + Vector3(0, 0.004, 0), Vector3(0.025, 0.004, 0.08), BRASS).material_override = bm
			for k in 4:
				box(o + Vector3(0, 0.008, -0.05 + k * 0.03), Vector3(0.042, 0.001, 0.006), BRASS.darkened(0.35), 0.0, false)
			box(o + Vector3(0, 0.004, 0.1), Vector3(0.004, 0.004, 0.05), BRASS.darkened(0.1), 0.0, false)


# ------------------------------------------------------------------ people (sprites; render_people.gd)

func _house_people() -> void:
	var spots := [
		# sprite, figure, position, heading, anchor, viewpoints
		["veronica_stairs", "fig_veronica", Vector3(2.5, F, -75.45), 235.0, "NPC-HALL-VER", ["VP-HALL-1"]],
		["veronica_phone", "fig_veronica", Vector3(2.6, F, -80.6), 200.0, "NPC-HALL-PHONE", ["VP-HALL-1"]],
		["martha_hall", "fig_martha", Vector3(-2.6, F, -75.6), 110.0, "NPC-HALL-MARTHA", ["VP-HALL-1"]],
		["felix_corr", "fig_felix", Vector3(10.45, F, -62.4), 330.0, "NPC-CORR-FELIX", ["VP-CORR-1"]],
		["martha_corr", "fig_martha", Vector3(10.55, F, -58.2), 340.0, "NPC-CORR-MARTA", ["VP-CORR-1"]],
		["martha_kit", "fig_martha", Vector3(-6.9, F, -54.4), 340.0, "NPC-KIT-MARTHA", ["VP-KIT-1"]],
		# zone 3 (slice-03 5.2 / 5.4 / 7.1): Julian on the bench under the middle facade window; after П22 in the
		# billiard room at the NW corner of the table — the same spot in the DIN-1 door gap (spec 11.3 п. 13)
		["julian_gal", "fig_julian", Vector3(0.0, F2, -72.9), 354.0, "NPC-GAL-JULIAN", ["VP-GAL-1"]],
		# (not seen from DIN-1: the door gap shows x ≤ −14.75 at z −70.4 — see the zone 3 report, question to the LD)
		["julian_bil", "fig_julian", Vector3(-14.0, F, -70.4), 150.0, "NPC-BIL-JULIAN", ["VP-BIL-1"]],
	]
	for sp in spots:
		var pos: Vector3 = sp[2]
		var fig := person(str(sp[1]), pos, float(sp[3]))
		fig.name = str(sp[0])
		fig.set_meta("sprite", str(sp[0]))
		fig.set_meta("figure", str(sp[1]))
		fig.set_meta("anchor", str(sp[4]))
		fig.set_meta("vps", sp[5])
		fig.set_meta("tap", str(sp[0]) != "felix_corr")   # Felix stands in his doorway only under the modal FELIX_OUT
		anchor(str(sp[4]), pos + Vector3(0, 0.85, 0), sp[5], 0.85)


# ------------------------------------------------------------------ viewpoints and close-up cameras

## Viewpoint inside: eye 1.55 above the floor; rooms rendered with it (its own + those seen through doorways);
## exposure — per-room tone mapping (the window must not burn out, designer.md 1.1 п. 3).
func hvp(id: String, x: float, z: float, heading: float, rooms: Array, exposure: float = 1.0) -> void:
	vp(id, x, z, heading, true, F)
	var m: Node3D = _vps.get_child(_vps.get_child_count() - 1)
	m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("exposure", exposure)


func _house_viewpoints() -> void:
	hvp("VP-HALL-1", VP_POS["VP-HALL-1"].x, VP_POS["VP-HALL-1"].y, 0.0, ["hall", "liv", "din", "corr"], 1.0)
	hvp("VP-CORR-1", VP_POS["VP-CORR-1"].x, VP_POS["VP-CORR-1"].y, 180.0, ["corr", "hall"], 1.15)
	hvp("VP-LIV-1", VP_POS["VP-LIV-1"].x, VP_POS["VP-LIV-1"].y, 180.0, ["liv", "hall", "orangery"], 1.05)
	hvp("VP-DIN-1", VP_POS["VP-DIN-1"].x, VP_POS["VP-DIN-1"].y, 270.0, ["din", "hall", "pass", "bil"], 1.1)
	hvp("VP-KIT-1", VP_POS["VP-KIT-1"].x, VP_POS["VP-KIT-1"].y, 235.0, ["kit", "pass"], 0.95)
	hvp("VP-STUDY-1", VP_POS["VP-STUDY-1"].x, VP_POS["VP-STUDY-1"].y, 90.0, ["study", "corr"], 1.15)
	hvp("VP-STUDY-2", VP_POS["VP-STUDY-2"].x, VP_POS["VP-STUDY-2"].y, 110.0, ["study", "corr"], 1.15)
	# zone 3 (slice-03 4.2): the gallery and Julian's room — eye 1.55 above F2; the gallery sees the hall through the
	# stair opening
	hvp("VP-LIB-1", VP_POS["VP-LIB-1"].x, VP_POS["VP-LIB-1"].y, 270.0, ["lib"], 1.1)
	hvp("VP-BIL-1", VP_POS["VP-BIL-1"].x, VP_POS["VP-BIL-1"].y, 0.0, ["bil", "din"], 1.15)
	for up in [["VP-GAL-1", 270.0, ["gal", "hall"]], ["VP-JUL-1", 270.0, ["jul"]]]:
		vp(up[0], VP_POS[up[0]].x, VP_POS[up[0]].y, up[1], true, F2)
		var m: Node3D = _vps.get_child(_vps.get_child_count() - 1)
		m.set_meta("rooms", up[2] + ["shell"])
		m.set_meta("exposure", 1.1)


## Close-up camera with an ID pass (every puzzle object / inspection: tools/cu_zones.py → zones of the parts).
func hcu(id: String, pos: Vector3, look: Vector3, fov: float, rooms: Array, vp_id: String) -> void:
	cu_camera(id, pos, look, fov, Vector2i(1600, 720), {}, true)
	var m: Node3D = _closeups.get_child(_closeups.get_child_count() - 1)
	m.set_meta("rooms", rooms + ["shell"])
	m.set_meta("vp", vp_id)


func _house_closeups() -> void:
	var ck := Vector3(0, F, -81.25)
	hcu("cu_hall_clock", Vector3(0.0, F + 1.45, -78.4), ck + Vector3(0, 1.3, 0), 52.0, ["hall"], "VP-HALL-1")
	var pc := Vector3(-4.5 + TI * 0.5 + 0.04, F + 1.95, -77.55)
	hcu("cu_hall_painting", pc + Vector3(1.75, -0.1, 0), pc, 40.0, ["hall"], "VP-HALL-1")
	var ph := Vector3(1.6, F + 1.45, -81.5 + TI * 0.5 + 0.08)
	hcu("cu_hall_phone", Vector3(1.45, F + 1.55, -79.6), Vector3(1.4, F + 1.5, -81.4), 42.0, ["hall"], "VP-HALL-1")
	hcu("cu_hall_clock_tray", ck + Vector3(0.0, 1.15, 1.25), ck + Vector3(0, 0.2, 0.42), 40.0, ["hall"], "state:clock_tray")
	hcu("cu_hall_libdoor", Vector3(-2.6, F + 1.3, -78.8), Vector3(-2.75, F + 1.15, -81.35), 50.0, ["hall"], "VP-HALL-1")
	var face := -78.0 - TI * 0.5 - 0.9
	hcu("cu_liv_fireplace", Vector3(-6.5, F + 1.25, face - 2.7), Vector3(-6.6, F + 0.95, face), 50.0, ["liv"], "VP-LIV-1")
	hcu("cu_liv_box", Vector3(-5.82, F + 2.45, face - 0.85), Vector3(-5.82, F + 2.0, face - 0.16), 34.0, ["liv"], "VP-LIV-1")
	hcu("cu_liv_mirror", Vector3(-7.22, F + 2.35, face - 0.8), Vector3(-7.22, F + 2.05, face - 0.2), 30.0, ["liv"], "VP-LIV-1")
	hcu("cu_liv_basket", Vector3(-7.4, F + 1.3, face - 1.45), Vector3(-7.75, F + 0.45, face - 0.35), 40.0, ["liv"], "VP-LIV-1")
	hcu("cu_liv_album", Vector3(-13.6, F + 1.45, -81.0), Vector3(-14.23, F + 0.8, -81.0), 36.0, ["liv"], "state:album_open")
	hcu("cu_liv_box_open", Vector3(-5.82, F + 2.55, face - 0.95), Vector3(-5.82, F + 2.0, face - 0.3), 34.0, ["liv"], "state:box_open")
	hcu("cu_liv_frame", Vector3(-13.8, F + 1.75, -81.0), Vector3(-15.0 + TX + 0.04, F + 1.75, -81.0), 34.0, ["liv"], "VP-LIV-1")
	hcu("cu_liv_bellcord", Vector3(-9.0, F + 1.6, -80.6), Vector3(-9.3, F + 1.8, -78.2), 52.0, ["liv"], "VP-LIV-1")
	var bz := -78.0 + TI * 0.5 + 0.25
	hcu("cu_din_buffet", Vector3(-9.0, F + 1.25, bz + 2.3), Vector3(-9.0, F + 1.05, bz), 50.0, ["din"], "VP-DIN-1")
	hcu("cu_din_lock", Vector3(-9.0, F + 0.75, bz + 0.95), Vector3(-9.0, F + 0.55, bz + 0.26), 34.0, ["din"], "VP-DIN-1")
	hcu("cu_din_reveal", Vector3(-9.0, F + 1.05, bz + 1.15), Vector3(-9.0, F + 0.24, bz + 0.45), 40.0, ["din"], "state:din_open")
	hcu("cu_din_cards", Vector3(-7.4, F + 1.75, -75.1), Vector3(-9.9, F + 0.78, -75.1), 48.0, ["din"], "VP-DIN-1")
	var bb := Vector3(-12.0 + TI * 0.5 + 0.06, F + 2.25, -58.0)
	hcu("cu_kit_bellboard", bb + Vector3(1.5, -0.25, 0), bb, 44.0, ["kit"], "VP-KIT-1")
	var tc := Vector3(-8.75, F, -58.5)
	hcu("cu_kit_ledger", tc + Vector3(0.05, 1.65, -0.55), tc + Vector3(0.05, 0.8, 0.0), 44.0, ["kit"], "VP-KIT-1")
	var plst := Vector3(-5.5 - TX - 0.025, F + 1.6, -61.4)
	hcu("cu_kit_notices", plst + Vector3(-1.4, 0.0, 0), plst, 42.0, ["kit"], "VP-KIT-1")
	var kt := Vector3(-5.5 - TX - 0.48, F + 0.88, -58.85)
	hcu("cu_kit_teapot", kt + Vector3(-0.75, 0.55, -0.2), kt + Vector3(0, 0.12, 0), 40.0, ["kit"], "VP-KIT-1")
	var sp := Vector3(-5.5 - TX - 0.12, F + 1.45, -56.3)
	hcu("cu_kit_spices", sp + Vector3(-1.15, 0.2, 0), sp + Vector3(0, 0.2, 0), 42.0, ["kit"], "VP-KIT-1")
	var dk := Vector3(15.2, F, -51.5)
	hcu("cu_study_desk", dk + Vector3(-1.25, 1.55, 0.0), dk + Vector3(0.0, 0.77, 0.0), 58.0, ["study"], "VP-STUDY-1")
	var ow := dk + Vector3(0.06, 0.79, -0.05)
	hcu("cu_study_midnight", ow + Vector3(-0.66, 0.36, 0.3), ow + Vector3(0, 0.25, 0), 38.0, ["study"], "VP-STUDY-1")
	# second level of the desk (spec 3.4: nesting ≤ 2): blotter, cup, the open drawer; folder and diary are documents
	hcu("cu_study_blotter", dk + Vector3(-0.6, 1.15, 0.05), dk + Vector3(-0.12, 0.79, 0.05), 46.0, ["study"], "VP-STUDY-1")
	hcu("cu_study_cup", dk + Vector3(-0.55, 1.05, 0.44), dk + Vector3(-0.12, 0.82, 0.44), 34.0, ["study"], "VP-STUDY-1")
	hcu("cu_study_drawer", dk + Vector3(-1.05, 1.25, 0.15), dk + Vector3(-0.72, 0.55, 0.15), 44.0, ["study"], "state:drawer_open")
	hcu("cu_study_alcove", Vector3(14.6, F + 1.6, -50.4), Vector3(15.4, F + 0.8, -45.6), 56.0, ["study"], "VP-STUDY-2")
	hcu("cu_study_safe", Vector3(11.55, F + 1.05, -55.05), Vector3(11.35, F + 0.5, -56.6), 44.0, ["study"], "VP-STUDY-1")
	hcu("cu_corr_studydoor", Vector3(10.0, F + 1.4, -59.2), Vector3(10.0, F + 1.15, -57.1), 50.0, ["corr"], "VP-CORR-1")
	hcu("cu_corr_felixdoor", Vector3(9.55, F + 1.25, -61.6), Vector3(10.86, F + 0.9, -61.6), 56.0, ["corr"], "VP-CORR-1")
	_zone3_closeups()


## Zone 3 close-ups (slice-03 5.x): one per touch zone and state (cabinet 11 open, the safe open).
func _zone3_closeups() -> void:
	var zn := -84.0 + TX + 0.03
	var zs := -75.0 - TI * 0.5 - 0.02
	var xw := 4.5 + TI * 0.5 + 0.02
	hcu("cu_lib_cases_n", Vector3(10.8, F + 1.5, -78.4), Vector3(10.8, F + 1.5, zn), 54.0, ["lib"], "VP-LIB-1")
	hcu("cu_lib_cases_e", Vector3(12.2, F + 1.5, -79.6), Vector3(16.6, F + 1.5, -79.6), 44.0, ["lib"], "VP-LIB-1")
	hcu("cu_lib_cases_s", Vector3(11.65, F + 1.5, -80.2), Vector3(11.65, F + 1.5, zs), 48.0, ["lib"], "VP-LIB-1")
	hcu("cu_lib_case12", Vector3(7.6, F + 1.5, -78.2), Vector3(xw, F + 1.6, -78.2), 62.0, ["lib"], "VP-LIB-1")
	var dk := Vector3(7.6, F, -80.4)
	hcu("cu_lib_desk", dk + Vector3(1.0, 1.5, 0.3), dk + Vector3(0.0, 0.8, 0.0), 46.0, ["lib"], "VP-LIB-1")
	var lc := Vector3(12.6, F, -77.9)
	hcu("cu_lib_lectern", lc + Vector3(-0.9, 1.6, -0.4), lc + Vector3(0, 1.12, 0), 34.0, ["lib"], "VP-LIB-1")
	var c11 := Vector3(7.9, F, zs - 0.42)
	hcu("cu_lib_cab11", c11 + Vector3(0, 1.0, -1.5), c11 + Vector3(0, 0.38, 0), 40.0, ["lib"], "VP-LIB-1")
	hcu("cu_lib_cab11_open", c11 + Vector3(0, 1.0, -1.5), c11 + Vector3(0, 0.38, 0), 40.0, ["lib"], "state:lib_cab11_open")
	hcu("cu_gal_wall", Vector3(0.6, F2 + 1.9, -78.6), Vector3(-4.4, F2 + 1.9, -78.6), 46.0, ["gal"], "VP-GAL-1")
	var bn := Vector3(-3.7, F2, -78.6)
	hcu("cu_gal_box", bn + Vector3(0.9, 1.3, 0.1), bn + Vector3(0, 0.55, 0.1), 34.0, ["gal"], "VP-GAL-1")
	hcu("cu_gal_tarn", Vector3(0, F2 + 1.7, -80.2), Vector3(0, F2 + 1.6, -83.9), 40.0, ["gal"], "VP-GAL-1")
	hcu("cu_gal_hatch", Vector3(-1.0, F2 + 1.55, -81.0), Vector3(-1.0, C2, -83.2), 40.0, ["gal"], "VP-GAL-1")
	hcu("cu_gal_cuckoo", Vector3(2.3, F2 + 1.6, -77.4), Vector3(4.3, F2 + 1.6, -77.4), 50.0, ["gal"], "VP-GAL-1")
	hcu("cu_gal_docdoor", Vector3(-2.5, F2 + 1.3, -83.0), Vector3(-4.4, F2 + 1.1, -83.0), 56.0, ["gal"], "VP-GAL-1")
	hcu("cu_gal_idadoor", Vector3(2.4, F2 + 1.3, -82.7), Vector3(4.4, F2 + 1.1, -83.0), 56.0, ["gal"], "VP-GAL-1")
	hcu("cu_gal_nursdoor", Vector3(2.4, F2 + 1.3, -74.4), Vector3(4.4, F2 + 1.1, -74.4), 56.0, ["gal"], "VP-GAL-1")
	var ct := Vector3(-12.6, F2, -76.0)
	hcu("cu_jul_case", ct + Vector3(0.9, 1.5, 0.3), ct + Vector3(0, 0.82, 0), 34.0, ["jul"], "VP-JUL-1")
	var st := Vector3(-12.2, F2, -73.4)
	hcu("cu_jul_stand", st + Vector3(0.75, 1.3, -0.5), st + Vector3(0, 1.18, 0), 40.0, ["jul"], "VP-JUL-1")
	var mb := Vector3(-11.0, F2, -77.0)
	hcu("cu_jul_metal", mb + Vector3(0.7, 1.1, 0.4), mb + Vector3(0, 0.5, 0), 34.0, ["jul"], "VP-JUL-1")
	var jd := Vector3(-7.0, F2, -77.5)
	hcu("cu_jul_desk", jd + Vector3(0, 1.45, 0.7), jd + Vector3(0, 0.78, 0), 44.0, ["jul"], "VP-JUL-1")
	hcu("cu_bil_table", Vector3(-12.3, F + 1.6, -69.8), Vector3(-12.3, F + 0.82, -67.5), 50.0, ["bil"], "VP-BIL-1")
	hcu("cu_bil_table_s", Vector3(-12.3, F + 1.6, -65.6), Vector3(-12.3, F + 0.82, -67.9), 50.0, ["bil"], "VP-BIL-1")
	var bx := -9.5 - TI * 0.5 - 0.03
	hcu("cu_bil_board", Vector3(-11.4, F + 1.6, -66.6), Vector3(bx, F + 1.6, -66.6), 44.0, ["bil"], "VP-BIL-1")
	var rx := -15.0 + TX + 0.05
	hcu("cu_bil_rack", Vector3(-13.0, F + 1.0, -66.6), Vector3(rx, F + 0.8, -66.6), 56.0, ["bil"], "VP-BIL-1")
	hcu("cu_study_safe_open", Vector3(11.55, F + 1.05, -55.05), Vector3(11.35, F + 0.5, -56.6), 44.0, ["study"], "state:safe_open")


# ================================================================== zone 3 (slice-03-spec v0.3, 4–5)
# Library, billiard room (ground floor), the second floor over the main body: gallery over the hall with the stair
# opening, Julian's room over the dining room; the doctor's room, Ida's room and the nursery are closed volumes.
# Puzzle details that change by level (labels, spines, plaques, canvas dates, beads, balls, ring numbers, notes) are
# engine layers by values (spec 10.2), not geometry: the blockout gives the carriers (cabinets, frames, board…).

## Box in a local frame: origin o, turned by rot (degrees about Y; local +z = the front of the thing).
func _lb(o: Vector3, rot: float, lc: Vector3, sz: Vector3, col: Color, emission: float = 0.0) -> MeshInstance3D:
	var b := Basis(Vector3.UP, deg_to_rad(rot))
	return obox(o + b * lc, sz, b, _mat(col, emission))


## Digits on a brass plate (class A: numbers only) — Label3D, flat on the face.
func _digits(text: String, pos: Vector3, rot: float, size: float, col: Color = Color("#2A1E14")) -> void:
	var l := Label3D.new()
	l.text = text
	l.pixel_size = size / 64.0
	l.font_size = 64
	l.modulate = col
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(rot)), pos)
	if _obj != "":
		l.set_meta("obj_id", _obj)
	_geo.add_child(l)


## A library cabinet (slice-03 5.1): 2.9 m, 7 open shelves of 22 books, a closed cupboard below, a brass number
## plate on the cornice. o — the floor point under the middle of the front, rot — the front's facing.
func _lib_case(n: int, o: Vector3, rot: float, open_cab: bool = false) -> void:
	var w := 1.3
	var d := 0.42
	var rng := RandomNumberGenerator.new()
	rng.seed = 3100 + n
	var wood := WALNUT.darkened(0.05)
	_lb(o, rot, Vector3(-w * 0.5 + 0.02, 1.45, -d * 0.5), Vector3(0.04, 2.9, d), wood)
	_lb(o, rot, Vector3(w * 0.5 - 0.02, 1.45, -d * 0.5), Vector3(0.04, 2.9, d), wood)
	_lb(o, rot, Vector3(0, 1.45, -d + 0.01), Vector3(w, 2.9, 0.02), wood.darkened(0.3))
	_lb(o, rot, Vector3(0, 2.86, -d * 0.5 + 0.02), Vector3(w + 0.08, 0.1, d + 0.06), wood.darkened(0.1))
	# cupboard: two doors (cabinet 11: they open after LIB-04 — state:lib_cab11_open, close-up and patch)
	var hide_open := ["state:lib_cab11_open"] if n == 11 else []
	_lb(o, rot, Vector3(0, 0.31, -d * 0.5), Vector3(w - 0.04, 0.62, d - 0.02), wood.darkened(0.15)).set_meta("hide_for", hide_open)
	if not open_cab:
		for sx in [-0.31, 0.31]:
			_lb(o, rot, Vector3(sx, 0.32, 0.005), Vector3(0.58, 0.52, 0.02), wood.lightened(0.05)).set_meta("hide_for", hide_open)
	# shelves and books (spines: matte leathers; labels and stamps are the shelf screen's layer)
	var pal := [Color("#5A2E26"), Color("#3E4A36"), Color("#2E3442"), Color("#6B5440"), Color("#4A3A2C"), Color("#5E5040")]
	for k in 8:
		_lb(o, rot, Vector3(0, 0.63 + k * 0.31, -d * 0.5), Vector3(w - 0.06, 0.025, d - 0.04), wood)
	for k in 7:
		var y0 := 0.645 + k * 0.31
		var x := -w * 0.5 + 0.06
		for b_ in 22:
			var bw := 0.051
			var bh := rng.randf_range(0.2, 0.27)
			_lb(o, rot, Vector3(x + bw * 0.5, y0 + bh * 0.5, -d * 0.5 + 0.02), Vector3(bw - 0.004, bh, d - 0.12), pal[rng.randi() % pal.size()])
			x += bw
	# brass number plate on the cornice (digits — every cabinet, acceptance item 6.1). Director 11.12: 0.5 × 0.2 m so the
	# number reads on a phone; in the close-ups the engine writes the number over the plate (cu_zones plate_<n>,
	# CloseupScreen, ≥ 28 px at 2340×1080) — the baked digits are for the panorama only
	var keep_obj := _obj
	_obj = "plate_%d" % n
	var plate := Basis(Vector3.UP, deg_to_rad(rot)) * Vector3(0, 2.84, 0.083)                # in front of the cornice (0.05)
	_lb(o, rot, Vector3(0, 2.84, 0.07), Vector3(0.5, 0.2, 0.012), BRASS)
	_digits(str(n), o + plate, rot, 0.16)
	_obj = keep_obj


func _library() -> void:
	_room("lib")
	_floor(-4.5, 4.5, -84.0, -81.5, LIB_FLOOR)
	_floor(4.5, 17.0, -84.0, -75.0, LIB_FLOOR)
	_ceiling(-4.5, 4.5, -84.0, -81.5, LIB_WALL.darkened(0.2))
	_ceiling(4.5, 17.0, -84.0, -75.0, LIB_WALL.darkened(0.2))
	_faces([
		["z", -84.0, -4.5, 17.0, 1, true],
		["z", -81.5, -4.5, 4.5, -1],
		["x", -4.5, -84.0, -81.5, 1],
		["x", 17.0, -84.0, -75.0, -1, true],
		["z", -75.0, 4.5, 17.0, -1],
		["x", 4.5, -81.5, -75.0, 1],
	], LIB_WALL, F, C, LIB_WALL.darkened(0.35), 0.9)
	_rug(6.2, 15.4, -82.6, -76.6, Color("#4A2A24"))
	_rug(-4.2, 4.2, -83.6, -81.9, Color("#4A2A24"))
	# the library door from inside (П20 open: ajar into the strip)
	_casing("z", -81.5, -2.9, 1.1, 2.3, TI * 0.5, WALNUT.darkened(0.2))
	_leaf("z", -81.5 - TI * 0.5, -2.9, 1.08, 2.28, "ajar", -1, 1, WALNUT)
	# twelve cabinets (5.1): N 1–4, E 5–7, S 8–11, W 12
	var zn := -84.0 + TX + 0.03
	var xe := 17.0 - TX - 0.03
	var zs := -75.0 - TI * 0.5 - 0.02
	var xw := 4.5 + TI * 0.5 + 0.02
	var cases := [
		[1, Vector3(6.1, F, zn + 0.42), 0.0], [2, Vector3(9.9, F, zn + 0.42), 0.0],
		[3, Vector3(12.2, F, zn + 0.42), 0.0], [4, Vector3(15.5, F, zn + 0.42), 0.0],
		[5, Vector3(xe - 0.42, F, -82.3), -90.0], [6, Vector3(xe - 0.42, F, -79.6), -90.0], [7, Vector3(xe - 0.42, F, -76.9), -90.0],
		[8, Vector3(15.4, F, zs - 0.42), 180.0], [9, Vector3(12.9, F, zs - 0.42), 180.0],
		[10, Vector3(10.4, F, zs - 0.42), 180.0], [11, Vector3(7.9, F, zs - 0.42), 180.0],
		[12, Vector3(xw + 0.42, F, -78.2), 90.0],
	]
	for cs in cases:
		var wall_id := "cases_n" if cs[0] <= 4 else ("cases_e" if cs[0] <= 7 else ("cases_s" if cs[0] <= 11 else "case_12"))
		_obj = wall_id
		_lib_case(cs[0], cs[1], cs[2])
		_obj = ""
	# cabinet 11 opened (state:lib_cab11_open, close-up cu_lib_cab11_open): doors swung, the top row of 22 thin
	# notebooks («Хроника мастерской»), the bottom row of volumes with silhouettes under a brass bar
	var o11: Vector3 = cases[10][1]
	var cab := Node3D.new()
	cab.name = "lib_cab11_open"
	cab.set_meta("show_for", ["state:lib_cab11_open"])
	_geo.add_child(cab)
	var keep := _geo
	_geo = cab
	_lb(o11, 180.0, Vector3(0, 0.02, -0.2), Vector3(1.24, 0.04, 0.4), Color("#2A1E16"))
	_obj = "cab11_inside"
	_lb(o11, 180.0, Vector3(0, 0.31, -0.2), Vector3(1.24, 0.58, 0.02), Color("#2A1E16"))
	for k in 22:
		_lb(o11, 180.0, Vector3(-0.58 + k * 0.055, 0.47, -0.12), Vector3(0.045, 0.24, 0.16), Color("#6E5A44"))
	for k in 10:
		_lb(o11, 180.0, Vector3(-0.5 + k * 0.11, 0.17, -0.12), Vector3(0.09, 0.26, 0.18), Color("#2E4A34") if k % 3 != 1 else Color("#5A3E2A"))
	_lb(o11, 180.0, Vector3(0, 0.33, 0.0), Vector3(1.2, 0.03, 0.03), BRASS)          # the bar over the volumes
	for sx in [-1.0, 1.0]:                                                            # the doors, swung open
		_lb(o11, 180.0 + sx * 70.0, Vector3(sx * 0.62, 0.32, 0.3), Vector3(0.02, 0.52, 0.58), WALNUT.lightened(0.05))
	_obj = ""
	_geo = keep
	# the issue desk (green baize, the open loan book, the framed rules, a lamp with a green shade)
	var dk := Vector3(7.6, F, -80.4)
	_obj = "desk"
	_table(dk, 0.7, 1.4, 0.78, WALNUT, BAIZE)
	box(dk + Vector3(0.05, 0.8, 0.1), Vector3(0.36, 0.02, 0.5), PAPER, 0.0, false)                  # loan book, open
	box(dk + Vector3(0.05, 0.81, 0.1), Vector3(0.36, 0.005, 0.01), NEWSPRINT, 0.0, false)
	box(dk + Vector3(-0.12, 0.92, -0.45), Vector3(0.03, 0.26, 0.2), WALNUT.darkened(0.2), 0.0, false)  # framed rules
	box(dk + Vector3(-0.1, 0.92, -0.45), Vector3(0.005, 0.2, 0.15), PAPER.darkened(0.08), 0.0, false)
	_obj = ""
	cyl(dk + Vector3(-0.1, 0.78, 0.5), 0.06, 0.32, BRASS.darkened(0.3), false, 8)
	_lamp_shade(dk + Vector3(-0.05, 1.14, 0.5), Vector3(0.22, 0.1, 0.22), 1.6)
	box(dk + Vector3(-0.05, 1.16, 0.5), Vector3(0.24, 0.06, 0.24), Color("#2F5A3A"), 0.0, false)
	_omni(dk + Vector3(0, 1.3, 0.3), WARM, 0.8, 4.0, false)
	_chair(dk + Vector3(-0.75, 0, 0.0), 90.0)
	anchor("HS-LIB-DESK", dk + Vector3(0.1, 0.95, 0.0), ["VP-LIB-1"], 0.7)
	# the lectern with the telegraph directory (seed for SEC-03)
	var lc := Vector3(12.6, F, -77.9)
	_obj = "lectern"
	cyl(lc, 0.05, 1.05, WALNUT, true, 8)
	box(lc + Vector3(0, 1.1, 0), Vector3(0.5, 0.04, 0.38), WALNUT.darkened(0.1), -20.0, false)
	box(lc + Vector3(0, 1.14, 0), Vector3(0.42, 0.05, 0.3), Color("#5A4A3C"), -20.0, false)
	_obj = ""
	anchor("HS-LIB-LECTERN", lc + Vector3(0, 1.15, 0), ["VP-LIB-1"], 0.35)
	# rolling ladder on a rail along the north wall (paint, no touch)
	box(Vector3(10.8, F + 2.75, zn + 0.5), Vector3(10.8, 0.03, 0.03), BRASS.darkened(0.35), 0.0, false)
	for sx in [-0.22, 0.22]:
		box(Vector3(11.1 + sx, F + 1.4, zn + 0.85), Vector3(0.04, 2.8, 0.04), WALNUT.lightened(0.1), 0.0, false)
	for k in 8:
		box(Vector3(11.1, F + 0.3 + k * 0.33, zn + 0.85), Vector3(0.44, 0.03, 0.05), WALNUT.lightened(0.1), 0.0, false)
	# curtains, half drawn (5.1: windows of the north wall)
	for wx in [8.1, 13.9]:
		for sx in [-0.62, 0.62]:
			box(Vector3(wx + sx, F + 1.7, zn + 0.12), Vector3(0.42, 2.9, 0.05), Color("#3E4A36"), 0.0, false)
	# lamps: pendants with green shades over the hall, a lamp in the strip
	for p in [Vector3(8.2, C - 0.6, -79.6), Vector3(13.0, C - 0.6, -79.6)]:
		capsule(p, Vector3(p.x, C, p.z), 0.01, _mat(IRON))
		_lamp_shade(p, Vector3(0.36, 0.14, 0.36), 2.0)
		_omni(p + Vector3(0, -0.2, 0), WARM, 0.9, 6.0, false)
	_omni(Vector3(0.0, C - 0.5, -82.8), WARM, 0.55, 5.0, false)
	_lamp_shade(Vector3(0.0, C - 0.3, -82.8), Vector3(0.2, 0.1, 0.2), 1.6)
	_omni(Vector3(10.6, F + 2.0, -79.6), Color("#E4D8CC"), 0.3, 8.0, false)            # fill
	# touch zones: the walls of cabinets (close-up of the wall → shelf → shelf screen) and cabinet 12
	anchor("HS-LIB-CASES-N", Vector3(10.8, F + 1.5, zn + 0.5), ["VP-LIB-1"], 2.4)
	anchor("HS-LIB-CASES-E", Vector3(xe - 0.5, F + 1.5, -79.6), ["VP-LIB-1"], 1.9)
	anchor("HS-LIB-CASES-S", Vector3(11.65, F + 1.5, zs - 0.5), ["VP-LIB-1"], 2.4)
	anchor("HS-LIB-CASE-12", Vector3(xw + 0.5, F + 1.5, -78.2), ["VP-LIB-1"], 0.75)
	_plan["landmarks"].append({"room": "lib", "icon": "book", "x": 10.6, "z": -78.2})
	_mark("VP-LIB-1", "VP-HALL-1", Vector2(5.2, -82.7))


func _billiard() -> void:
	_room("bil")
	_floor(-15.0, -9.5, -72.0, -63.0, DIN_FLOOR.darkened(0.1))
	_ceiling(-15.0, -9.5, -72.0, -63.0, Color("#2E3A30"))
	_faces([["z", -72.0, -15.0, -9.5, 1], ["x", -9.5, -72.0, -63.0, -1], ["x", -15.0, -72.0, -63.0, 1, true]], BIL_WALL,
		F, C, WALNUT.darkened(0.1), 1.0)
	# the south wall in solid panels to the ceiling (5.4: the act V hidden door — no seam, no handle, no zone)
	_faces([["z", -63.0, -15.0, -9.5, -1]], WALNUT.darkened(0.1))
	for k in 6:
		box(Vector3(-14.55 + k * 0.92, F + 1.6, -63.0 - TI * 0.5 - 0.03), Vector3(0.8, 2.9, 0.02), WALNUT.darkened(0.18), 0.0, false)
	_casing("z", -72.0, -12.4, 1.0, 2.2, TI * 0.5, WALNUT.darkened(0.2))
	# the table (spec 5.4, director 11.12): centre (−12.3; −67.7), 1.45 × 2.6 m
	var tz := -67.7
	_obj = "table"
	box(Vector3(-12.3, F + 0.4, tz), Vector3(1.45, 0.8, 2.6), BAIZE)
	for sx in [-1.0, 1.0]:                                                                             # rails (the cloth stays green)
		box(Vector3(-12.3 + sx * 0.765, F + 0.83, tz), Vector3(0.08, 0.06, 2.76), WALNUT, 0.0, false)
		box(Vector3(-12.3, F + 0.83, tz + sx * 1.34), Vector3(1.61, 0.06, 0.08), WALNUT, 0.0, false)
	for p in [Vector2(-13.075, -1.35), Vector2(-11.525, -1.35), Vector2(-13.075, 0.0), Vector2(-11.525, 0.0),
			Vector2(-13.075, 1.35), Vector2(-11.525, 1.35)]:
		cyl(Vector3(p.x, F + 0.78, tz + p.y), 0.06, 0.06, Color("#151515"), false, 10)             # pockets
	# the balls (their numbers are the layer by values; 6 on the cloth, hard: one more in a pocket's jaws)
	for p in [Vector2(-12.0, -0.9), Vector2(-12.6, -0.5), Vector2(-12.2, 0.3), Vector2(-11.8, 0.8),
			Vector2(-12.7, 1.0), Vector2(-12.4, 0.6)]:
		ellipsoid(Vector3(p.x, F + 0.835, tz + p.y), Vector3(0.03, 0.03, 0.03), IVORY)
	box(Vector3(-11.5, F + 0.86, tz - 0.7), Vector3(0.1, 0.005, 0.14), PAPER, 0.0, false)            # Julian's note
	_obj = ""
	_lamp_shade(Vector3(-12.3, F + 1.9, tz), Vector3(0.5, 0.12, 0.9), 2.4)
	_omni(Vector3(-12.3, F + 1.8, tz - 2.0), WARM, 1.2, 5.0, false)
	_omni(Vector3(-12.3, F + 1.6, tz + 2.0), WARM, 0.7, 5.0, false)
	_spot(Vector3(-12.3, F + 1.84, tz), Vector3(-12.3, F + 0.8, tz), WARM, 4.0, 60.0, true, 3.0)   # the lamp on the cloth
	anchor("HS-BIL-TABLE", Vector3(-12.3, F + 0.9, tz), ["VP-BIL-1"], 1.2)
	# the west wall (director 11.12): two windows as on the zone-1 painting, closed from inside by wooden shutters —
	# no daylight, no touch (the wing stays one storey; the outside is zone 1's)
	var wx := -15.0 + TX + 0.02
	for wz in [-70.2, -64.6]:
		box(Vector3(wx + 0.03, F + 1.7, wz), Vector3(0.06, 1.75, 1.2), WALNUT.darkened(0.25), 0.0, false)   # casing
		for sz in [-1.0, 1.0]:
			box(Vector3(wx + 0.07, F + 1.7, wz + sz * 0.26), Vector3(0.03, 1.6, 0.5), WALNUT.lightened(0.05), 0.0, false)
			for k in 3:                                                                                     # panels
				box(Vector3(wx + 0.09, F + 1.2 + k * 0.5, wz + sz * 0.26), Vector3(0.01, 0.38, 0.38), WALNUT.darkened(0.1), 0.0, false)
		box(Vector3(wx + 0.11, F + 1.7, wz), Vector3(0.03, 0.05, 1.1), IRON, 0.0, false)                   # the bar across
		box(Vector3(wx + 0.06, F + 0.8, wz), Vector3(0.14, 0.05, 1.3), WALNUT.darkened(0.2), 0.0, false)   # sill
	# the score board (E wall): frame, 6 brass strings with beads (the beads are the layer), the rules plaque
	var bx := -9.5 - TI * 0.5 - 0.03
	_obj = "board"
	box(Vector3(bx - 0.03, F + 1.55, -67.0), Vector3(0.05, 1.0, 1.1), WALNUT.darkened(0.1), 0.0, false)
	for k in 6:
		box(Vector3(bx - 0.06, F + 1.95 - k * 0.16, -67.0), Vector3(0.01, 0.01, 1.0), BRASS, 0.0, false)
		for j in 4:
			ellipsoid(Vector3(bx - 0.07, F + 1.95 - k * 0.16, -67.35 + j * 0.06), Vector3(0.02, 0.02, 0.02), IVORY.darkened(0.2))
	_obj = "rules"
	box(Vector3(bx - 0.02, F + 1.5, -65.5), Vector3(0.02, 0.4, 0.3), PAPER.darkened(0.1), 0.0, false)
	_obj = ""
	_lamp_shade(Vector3(bx - 0.15, F + 2.3, -66.25), Vector3(0.16, 0.12, 0.16), 1.8)
	_omni(Vector3(bx - 0.4, F + 2.1, -66.25), WARM, 0.5, 3.5, false)
	anchor("HS-BIL-BOARD", Vector3(bx - 0.08, F + 1.55, -66.6), ["VP-BIL-1"], 0.85)
	# the cue rack (W wall): cues, at its foot a drum of three numbered rings (numbers — layer)
	var rx := -15.0 + TX + 0.05
	_obj = "rack"
	box(Vector3(rx + 0.05, F + 0.8, -66.6), Vector3(0.08, 1.6, 0.8), WALNUT, 0.0, false)
	for k in 6:
		capsule(Vector3(rx + 0.16, F + 0.3, -66.9 + k * 0.12), Vector3(rx + 0.12, F + 1.55, -66.9 + k * 0.12), 0.014, _mat(Color("#B08A5A")))
	for k in 3:
		cyl(Vector3(rx + 0.2, F + 0.08 + k * 0.08, -66.6), 0.2, 0.07, BRASS.darkened(0.25 + k * 0.05), false, 18)
	_obj = ""
	anchor("HS-BIL-RACK", Vector3(rx + 0.2, F + 0.8, -66.6), ["VP-BIL-1"], 0.8)
	_spot(Vector3(rx + 1.4, F + 2.4, -66.6), Vector3(rx + 0.1, F + 0.7, -66.6), WARM, 3.0, 35.0, false, 3.5)
	# side table with a deck and an ashtray («life», no touch)
	_table(Vector3(-10.2, F, -63.6), 0.5, 0.5, 0.7, WALNUT)
	box(Vector3(-10.2, F + 0.72, -63.6), Vector3(0.09, 0.03, 0.06), Color("#7A2E2A"), 0.0, false)
	cyl(Vector3(-10.05, F + 0.7, -63.5), 0.05, 0.02, IRON, false, 10)
	_chair(Vector3(-14.2, F, -64.0), 45.0)
	_plan["landmarks"].append({"room": "bil", "icon": "ball", "x": -12.3, "z": -67.7})
	# the door is behind the table: the mark stands in the doorway, over the table (the floor at 3.45 m is under it)
	anchor("exit:VP-BIL-1>VP-DIN-1", Vector3(-12.4, F + 1.0, -71.9), ["VP-BIL-1"], 0.6)


## Second floor shell (4.1 / 4.4): floor slab, ceiling 3.5 m, exterior walls with the four real facade windows,
## partitions, the closed rooms as solid volumes, the attic volume up to the eave.
func _upper_floor() -> void:
	_shell_node()
	# exterior walls of the second floor (gallery and Julian's room)
	wall("z", -72.0, -15.0, 4.5, C, C2 + 0.05, TX, PLASTER, -TX * 0.5)
	wall("z", -84.0, -4.5, 4.5, C, C2 + 0.05, TX, PLASTER, TX * 0.5)
	wall("x", -15.0, -78.0, -72.0, C, C2 + 0.05, TX, PLASTER, TX * 0.5)
	# partitions
	wall("x", -4.5, -84.0, -72.0, F2, C2, TI, CORE)
	wall("x", 4.5, -84.0, -72.0, F2, C2, TI, CORE)
	wall("z", -78.0, -15.0, -4.5, F2, C2, TI, CORE)
	# closed rooms (doctor; Ida and the nursery to the east) and the attic: solid volumes
	box(Vector3(-9.75, (F2 + C2) * 0.5, -81.0), Vector3(10.5 - TI, CH2, 6.0 - TX), PLASTER.darkened(0.1))
	box(Vector3(9.75, (F2 + C2) * 0.5, -78.0), Vector3(10.5 - TI, CH2, 12.0 - TX), PLASTER.darkened(0.1))
	box(Vector3(0, (C2 + 9.0) * 0.5, -78), Vector3(30, 9.0 - C2, 12), PLASTER)
	# facade outside between the second floor and the wing roof (x 4.5…15: the closed rooms' face)
	wall("z", -72.0, 4.5, 15.0, C, C2 + 0.05, TX, PLASTER, -TX * 0.5)
	wall("x", -15.0, -84.0, -78.0, C, C2 + 0.05, TX, PLASTER, TX * 0.5)
	wall("x", 15.0, -84.0, -72.0, C, C2 + 0.05, TX, PLASTER, -TX * 0.5)
	wall("z", -84.0, -15.0, -4.5, C, C2 + 0.05, TX, PLASTER, TX * 0.5)
	wall("z", -84.0, 4.5, 15.0, C, C2 + 0.05, TX, PLASTER, TX * 0.5)
	for w in WINDOWS2:
		_window2(w)


## A second-floor window: as _window, light falls on the floor F2; Julian's lamp lights his window (zone 1 «lit»).
func _window2(w: Array) -> void:
	var c := float(w[2])
	var y0 := float(w[4])
	var y1 := float(w[5])
	var wd := float(w[6])
	var yc := (y0 + y1) * 0.5
	var hh := y1 - y0
	_shell_node()
	var fr := _mat(FRAME)
	var pane := _mat2(GLASS, 0.05, 0.9, 0.18, 0.26)
	for side in [-1.0, 1.0]:
		var o: float = -72.0 - TX * 0.5 + side * (TX * 0.5 + 0.03)
		var bw := 0.09
		obox(Vector3(c, y1 + bw * 0.5, o), Vector3(wd + 2 * bw, bw, 0.05), Basis(), fr)
		obox(Vector3(c, y0 - bw * 0.5, o), Vector3(wd + 2 * bw, bw, 0.05), Basis(), fr)
		obox(Vector3(c - wd * 0.5 - bw * 0.5, yc, o), Vector3(bw, hh, 0.05), Basis(), fr)
		obox(Vector3(c + wd * 0.5 + bw * 0.5, yc, o), Vector3(bw, hh, 0.05), Basis(), fr)
	var ga := -72.0 - TX * 0.5
	obox(Vector3(c, yc, ga), Vector3(wd, hh, 0.02), Basis(), pane)
	obox(Vector3(c, yc, ga), Vector3(0.04, hh, 0.04), Basis(), fr)
	obox(Vector3(c, yc + hh * 0.12, ga), Vector3(wd, 0.04, 0.04), Basis(), fr)
	obox(Vector3(c, y0 - 0.02, -72.0 - TX - 0.08), Vector3(wd + 0.3, 0.04, 0.18), Basis(), _mat(FRAME.darkened(0.2)))
	_room(str(w[7]))
	# curtains half drawn (5.2 / 5.3)
	for sx in [-1.0, 1.0]:
		box(Vector3(c + sx * (wd * 0.5 + 0.05), (F2 + C2) * 0.5 + 0.2, -72.0 - TX - 0.12), Vector3(0.36, CH2 - 0.6, 0.05),
			Color("#5A2E26") if w[7] == "gal" else Color("#4E5A4A"), 0.0, false)
	_spot(Vector3(c, yc + 1.3, -69.8), Vector3(c, F2, -74.6), COLD, 3.2, 38.0, true, 9.0)


func _floor2(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	box(Vector3((x0 + x1) * 0.5, F2 + 0.01, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.02, z1 - z0), col)


func _ceiling2(x0: float, x1: float, z0: float, z1: float, col: Color) -> void:
	box(Vector3((x0 + x1) * 0.5, C2 - 0.03, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.06, z1 - z0), col, 0.0, false)


## A closed door seen from its room (gallery: doctor, Ida, nursery; Julian's before П22).
func _door2(ax: String, at: float, c: float, side: float, col: Color, obj: String) -> void:
	_obj = obj
	if ax == "x":
		box(Vector3(at + side * (TI * 0.5 + 0.02), F2 + 1.1, c), Vector3(0.05, 2.2, 0.98), col, 0.0, false)
		box(Vector3(at + side * (TI * 0.5 + 0.05), F2 + 1.05, c + 0.36), Vector3(0.03, 0.06, 0.06), BRASS.darkened(0.2), 0.0, false)
	_obj = ""
	_casing(ax, at, c, 1.0, 2.2, TI * 0.5, col.darkened(0.2))


func _gallery() -> void:
	_room("gal")
	# floor around the stair opening (x 3.0…4.41, z −81.4…−79.0 — exactly the hall's stairwell, 5.2 / 13.2 п. 1)
	var ox0 := 3.0
	var ox1 := 4.5 - TI * 0.5
	_floor2(-4.5, ox0, -84.0, -72.0, Color("#4A3A2C"))
	_floor2(ox0, 4.5, -84.0, -81.4, Color("#4A3A2C"))
	_floor2(ox0, 4.5, -79.0, -72.0, Color("#4A3A2C"))
	box(Vector3((ox0 + ox1) * 0.5, F2 - 0.12, -81.4 - 0.01), Vector3(ox1 - ox0, 0.24, 0.02), WALNUT.darkened(0.2), 0.0, false)
	box(Vector3(ox0 - 0.01, F2 - 0.12, -80.2), Vector3(0.02, 0.24, 2.4), WALNUT.darkened(0.2), 0.0, false)
	box(Vector3((ox0 + ox1) * 0.5, F2 - 0.12, -79.0 + 0.01), Vector3(ox1 - ox0, 0.24, 0.02), WALNUT.darkened(0.2), 0.0, false)
	_ceiling2(-4.5, 4.5, -84.0, -72.0, GAL_WALL.darkened(0.2))
	_faces([
		["z", -72.0, -4.5, 4.5, -1, true],
		["z", -84.0, -4.5, 4.5, 1, true],
		["x", -4.5, -84.0, -72.0, 1],
		["x", 4.5, -84.0, -72.0, -1],
	], GAL_WALL, F2, C2, GAL_PANEL, 1.0)
	# runner
	box(Vector3(-0.6, F2 + 0.024, -78.0), Vector3(1.4, 0.008, 10.6), Color("#5A2C24"), 0.0, false)
	# balustrade around the opening (W and S sides; N side — the top of the flight)
	_obj = "stairhead"
	for seg in [[Vector3(ox0, 0, -81.4), Vector3(ox0, 0, -79.0)], [Vector3(ox0, 0, -79.0), Vector3(ox1, 0, -79.0)]]:
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		capsule(a + Vector3(0, F2 + 0.95, 0), b + Vector3(0, F2 + 0.95, 0), 0.035, _mat(WALNUT.darkened(0.25)))
		var n := int(a.distance_to(b) / 0.3)
		for k in n + 1:
			cyl(a.lerp(b, float(k) / maxf(1, n)) + Vector3(0, F2, 0), 0.022, 0.95, WALNUT.darkened(0.2), false, 6)
	cyl(Vector3(ox0, F2, -79.0), 0.06, 1.1, WALNUT.darkened(0.25), true, 8)
	_obj = ""
	# portraits of eight ancestors (5.2): W wall x −4.4, columns z −81.3 / −79.5 / −77.7 / −75.9, rows 2.45 / 1.35,
	# frames 0.9 × 1.1; paired frames (P1–P2, P3–P4, P5–P6, P7–P8 side by side). P1–P4 — top row, P5–P8 — bottom,
	# numbered left to right as Clara faces the wall (south → north). Plaque frames (empty) on the bottom rails;
	# the canvas dates, faces and plaques are the GAL-01 layers by values.
	var wx := -4.5 + TI * 0.5 + 0.015
	var cols := [-75.9, -77.7, -79.5, -81.3]
	var frame_col := [Color("#6E5332"), Color("#6E5332"), Color("#5A4630"), Color("#5A4630")]
	_obj = "portraits"
	for row in 2:
		var y := F2 + (2.45 if row == 0 else 1.35)
		for k in 4:
			var z: float = cols[k]
			var fc: Color = frame_col[(k + row * 2) % 4]
			box(Vector3(wx + 0.03, y, z), Vector3(0.05, 1.1, 0.9), fc, 0.0, false)
			box(Vector3(wx + 0.06, y + 0.04, z), Vector3(0.01, 0.9, 0.72), Color("#3A3228"), 0.0, false)        # canvas
			ellipsoid(Vector3(wx + 0.07, y + 0.18, z), Vector3(0.01, 0.13, 0.1), Color("#A88C70"))             # face
			box(Vector3(wx + 0.07, y - 0.16, z), Vector3(0.01, 0.26, 0.44), Color("#2A2420"), 0.0, false)      # shoulders
			box(Vector3(wx + 0.065, y - 0.49, z), Vector3(0.012, 0.06, 0.26), BRASS.darkened(0.45), 0.0, false) # empty plaque frame
	_obj = ""
	for z in [-76.8, -78.6, -80.4]:
		_lamp_shade(Vector3(wx + 0.12, F2 + 1.95, z), Vector3(0.1, 0.14, 0.1), 1.4)
		_omni(Vector3(wx + 0.5, F2 + 2.0, z), WARM, 0.45, 3.0, false)
	anchor("HS-GAL-WALL", Vector3(wx + 0.1, F2 + 1.9, -78.6), ["VP-GAL-1"], 1.9)
	# the bench with the box of plaques (lid: Tarn's note)
	var bn := Vector3(-3.7, F2, -78.6)
	box(bn + Vector3(0, 0.22, 0), Vector3(0.42, 0.44, 1.3), WALNUT, 0.0, true)
	_obj = "plaque_box"
	box(bn + Vector3(0, 0.52, 0.1), Vector3(0.3, 0.14, 0.46), WALNUT.lightened(0.1), 0.0, false)
	box(bn + Vector3(0, 0.595, 0.1), Vector3(0.28, 0.01, 0.4), PAPER.darkened(0.05), 0.0, false)
	_obj = ""
	anchor("HS-GAL-BOX", bn + Vector3(0, 0.55, 0.1), ["VP-GAL-1"], 0.3)
	# doors: doctor (W, z −83.0), Julian (W, z −73.4), Ida (E, landing, z −83.0), nursery (E, z −74.4)
	_door2("x", -4.5, -83.0, 1.0, WALNUT, "door_doc")
	_door2("x", -4.5, -73.4, 1.0, WALNUT, "door_jul")
	_door2("x", 4.5, -83.0, -1.0, WALNUT, "door_ida")
	_door2("x", 4.5, -74.4, -1.0, WALNUT, "door_nurs")
	anchor("HS-GAL-DOCDOOR", Vector3(-4.4, F2 + 1.1, -83.0), ["VP-GAL-1"], 0.55)
	anchor("HS-GAL-JULDOOR", Vector3(-4.4, F2 + 1.1, -73.4), ["VP-GAL-1"], 0.55)
	anchor("HS-GAL-IDADOOR", Vector3(4.4, F2 + 1.1, -83.0), ["VP-GAL-1"], 0.55)
	anchor("HS-GAL-NURSDOOR", Vector3(4.4, F2 + 1.1, -74.4), ["VP-GAL-1"], 0.55)
	# Tarn's portrait (N wall, centre (0; −83.95), 1.4 × 1.8, bottom at 0.9) with the fixed plaque under it
	var tz := -84.0 + TX + 0.02
	_obj = "tarn"
	box(Vector3(0, F2 + 1.8, tz + 0.03), Vector3(1.4, 1.8, 0.06), Color("#7A5E36"), 0.0, false)
	box(Vector3(0, F2 + 1.82, tz + 0.065), Vector3(1.16, 1.54, 0.01), Color("#3E3428"), 0.0, false)
	ellipsoid(Vector3(0, F2 + 2.15, tz + 0.075), Vector3(0.16, 0.2, 0.01), Color("#B09070"))
	box(Vector3(0, F2 + 1.62, tz + 0.075), Vector3(0.6, 0.6, 0.01), Color("#24201C"), 0.0, false)
	box(Vector3(0, F2 + 0.8, tz + 0.03), Vector3(0.36, 0.09, 0.015), BRASS.darkened(0.3), 0.0, false)
	_obj = ""
	_lamp_shade(Vector3(0, F2 + 2.95, tz + 0.2), Vector3(0.5, 0.05, 0.08), 1.6)
	_spot(Vector3(0, F2 + 2.9, tz + 0.5), Vector3(0, F2 + 1.8, tz), WARM, 3.5, 40.0, false, 3.0)          # the picture light
	anchor("HS-GAL-TARN", Vector3(0, F2 + 1.8, tz + 0.08), ["VP-GAL-1"], 0.8)
	# the attic hatch in the ceiling (−1.0; −83.2), 0.8 m
	_obj = "hatch"
	box(Vector3(-1.0, C2 - 0.07, -83.2), Vector3(0.8, 0.03, 0.8), WALNUT.darkened(0.1), 0.0, false)
	torus_at(Vector3(-1.0, C2 - 0.1, -83.0), 0.04, 0.05, _mat(IRON))
	_obj = ""
	anchor("HS-GAL-HATCH", Vector3(-1.0, C2 - 0.1, -83.2), ["VP-GAL-1"], 0.45)
	# the cuckoo clock in a tall case (E wall, z −77.4, 1.6 m): two weights on chains, the third hook empty
	var cx := 4.5 - TI * 0.5 - 0.15
	_obj = "cuckoo"
	box(Vector3(cx, F2 + 1.6, -77.4), Vector3(0.24, 1.6, 0.5), WALNUT.darkened(0.05), 0.0, false)
	box(Vector3(cx - 0.13, F2 + 2.15, -77.4), Vector3(0.01, 0.3, 0.3), IVORY.darkened(0.1), 0.0, false)
	for k in 3:
		var zz := -77.55 + k * 0.15
		box(Vector3(cx - 0.13, F2 + 1.65, zz), Vector3(0.005, 0.6, 0.006), IRON, 0.0, false)
		if k < 2:
			cyl(Vector3(cx - 0.14, F2 + 1.15, zz), 0.03, 0.16, IRON.lightened(0.15), false, 8)
		else:
			box(Vector3(cx - 0.14, F2 + 1.36, zz), Vector3(0.02, 0.04, 0.02), IRON, 0.0, false)   # the empty hook
	_obj = ""
	anchor("HS-GAL-CUCKOO", Vector3(cx - 0.14, F2 + 1.7, -77.4), ["VP-GAL-1"], 0.45)
	_spot(Vector3(cx - 1.2, F2 + 2.6, -77.4), Vector3(cx, F2 + 1.6, -77.4), WARM, 3.0, 35.0, false, 3.5)
	# Julian's bench under the middle facade window (5.2)
	box(Vector3(0, F2 + 0.23, -72.5), Vector3(1.4, 0.46, 0.42), WALNUT, 0.0, true)
	box(Vector3(0, F2 + 0.47, -72.5), Vector3(1.4, 0.04, 0.42), Color("#5A2C24"), 0.0, false)
	_omni(Vector3(0, C2 - 0.6, -78.0), WARM, 0.55, 8.0, false)
	_omni(Vector3(-0.6, F2 + 2.0, -76.0), Color("#E4D8CC"), 0.3, 8.0, false)
	_plan2["stairs"].append({"room": "gal", "x0": ox0, "x1": ox1, "z0": -81.4, "z1": -79.0, "up": "south", "kind": "open"})
	_plan2["landmarks"].append({"room": "gal", "icon": "stairs", "x": 3.75, "z": -80.2})
	_mark("VP-GAL-1", "VP-HALL-1", Vector2(3.75, -81.0))
	_mark("VP-GAL-1", "VP-JUL-1", Vector2(-4.5, -73.4))


func _julian_room() -> void:
	_room("jul")
	_floor2(-15.0, -4.5, -78.0, -72.0, Color("#4A3A2C"))
	_ceiling2(-15.0, -4.5, -78.0, -72.0, JUL_WALL.darkened(0.25))
	_faces([
		["z", -78.0, -15.0, -4.5, 1],
		["z", -72.0, -15.0, -4.5, -1, true],
		["x", -15.0, -78.0, -72.0, 1, true],
		["x", -4.5, -78.0, -72.0, -1],
	], JUL_WALL, F2, C2, JUL_WALL.darkened(0.3), 0.9)
	_rug(-12.0, -7.0, -76.8, -73.2, Color("#3E4A5A"))
	# the door to the gallery (from inside, closed until П22; then the exit)
	_obj = "door"
	box(Vector3(-4.5 - TI * 0.5 - 0.02, F2 + 1.1, -73.4), Vector3(0.05, 2.2, 0.98), WALNUT, 0.0, false)
	_obj = ""
	_casing("x", -4.5, -73.4, 1.0, 2.2, TI * 0.5, WALNUT.darkened(0.2))
	# the violin case on the table (lock with wheels) — JUL-01
	var ct := Vector3(-12.6, F2, -76.0)
	_table(ct, 1.0, 0.6, 0.75, WALNUT)
	_obj = "case"
	box(ct + Vector3(0, 0.82, 0), Vector3(0.78, 0.12, 0.26), Color("#2A2020"), 0.0, false)
	box(ct + Vector3(0, 0.83, 0.135), Vector3(0.12, 0.05, 0.01), BRASS, 0.0, false)
	_obj = ""
	anchor("HS-JUL-CASE", ct + Vector3(0, 0.85, 0), ["VP-JUL-1"], 0.4)
	# the music stand with the score (1.3 m)
	var st := Vector3(-12.2, F2, -73.4)
	_obj = "stand"
	cyl(st, 0.015, 1.1, IRON, false, 6)
	box(st + Vector3(0, 1.18, 0), Vector3(0.5, 0.36, 0.02), IRON, -124.0, false)                 # the score faces VP-JUL-1
	box(st + Vector3(0.013, 1.19, -0.009), Vector3(0.46, 0.32, 0.005), PAPER, -124.0, false)
	_spot(st + Vector3(1.0, 1.9, -0.7), st + Vector3(0, 1.18, 0), WARM, 2.5, 35.0, false, 2.5)
	_obj = ""
	anchor("HS-JUL-STAND", st + Vector3(0, 1.18, 0), ["VP-JUL-1"], 0.35)
	# the bed along the N wall (head to the east), the bench at its foot with the toy metallophone
	box(Vector3(-9.2, F2 + 0.25, -77.1), Vector3(2.0, 0.5, 1.4), WALNUT, 0.0, true)
	box(Vector3(-9.2, F2 + 0.55, -77.1), Vector3(1.9, 0.12, 1.3), Color("#C9C2B2"), 0.0, false)
	box(Vector3(-9.6, F2 + 0.64, -76.9), Vector3(1.1, 0.08, 1.2), Color("#5A6E7A"), 12.0, false)     # thrown blanket
	box(Vector3(-8.15, F2 + 0.7, -77.1), Vector3(0.1, 0.9, 1.4), WALNUT.darkened(0.1), 0.0, false)   # headboard
	var mb := Vector3(-11.0, F2, -77.0)
	box(mb + Vector3(0, 0.22, 0), Vector3(0.4, 0.44, 1.1), WALNUT.lightened(0.05), 0.0, true)
	_obj = "metal"
	box(mb + Vector3(0, 0.47, 0), Vector3(0.28, 0.05, 0.46), Color("#6B5440"), 0.0, false)
	var bars := [Color("#E2C34A"), Color("#4F8A4A"), Color("#E8E4DA"), Color("#B23A2E"), Color("#3A5AA0")]
	for k in 5:
		box(mb + Vector3(0, 0.505, -0.17 + k * 0.085), Vector3(0.2 - k * 0.02, 0.012, 0.06), bars[k], 0.0, false)
	_obj = ""
	anchor("HS-JUL-METAL", mb + Vector3(0, 0.5, 0), ["VP-JUL-1"], 0.3)
	# the desk with three creditors' demands (club, tailor, pawnshop — different paper)
	var dk := Vector3(-7.0, F2, -77.5)
	_table(dk, 1.2, 0.6, 0.76, WALNUT)
	_obj = "desk"
	box(dk + Vector3(-0.3, 0.775, 0.05), Vector3(0.21, 0.005, 0.28), PAPER, 10.0, false)
	box(dk + Vector3(0.05, 0.78, -0.05), Vector3(0.18, 0.005, 0.24), Color("#D8CFB0"), -8.0, false)
	box(dk + Vector3(0.35, 0.785, 0.08), Vector3(0.15, 0.005, 0.2), Color("#C9D0D0"), 20.0, false)
	_obj = ""
	_chair(dk + Vector3(0, 0, 0.6), 180.0)
	anchor("HS-JUL-DESK", dk + Vector3(0, 0.8, 0), ["VP-JUL-1"], 0.45)
	# the card table (cards, ashtray), the wardrobe, the crumpled dinner jacket on a chair, scattered sheet music
	_table(Vector3(-11.5, F2, -72.6), 0.6, 0.6, 0.7, WALNUT, BAIZE)
	box(Vector3(-11.5, F2 + 0.72, -72.6), Vector3(0.2, 0.01, 0.14), PAPER.darkened(0.1), 30.0, false)
	cyl(Vector3(-11.3, F2 + 0.7, -72.45), 0.05, 0.02, IRON, false, 10)
	box(Vector3(-14.4, F2 + 1.0, -73.6), Vector3(0.6, 2.0, 1.2), WALNUT.darkened(0.05), 0.0, true)
	_chair(Vector3(-8.0, F2, -73.0), 200.0)
	box(Vector3(-8.0, F2 + 0.55, -73.0), Vector3(0.46, 0.12, 0.5), Color("#1E1E22"), 20.0, false)
	for p in [Vector3(-10.6, F2 + 0.02, -74.2), Vector3(-8.8, F2 + 0.02, -75.6), Vector3(-13.2, F2 + 0.02, -74.8)]:
		box(p, Vector3(0.22, 0.004, 0.3), PAPER.darkened(0.06), p.x * 37.0, false)
	# Julian's lamp (zone 1: his window «lit»)
	cyl(Vector3(-6.6, F2 + 0.76, -77.6), 0.05, 0.35, BRASS.darkened(0.3), false, 8)
	_lamp_shade(Vector3(-6.6, F2 + 1.15, -77.6), Vector3(0.24, 0.12, 0.24), 2.0)
	_omni(Vector3(-6.8, F2 + 1.4, -77.0), WARM, 0.8, 5.0, false)
	_omni(Vector3(-10.0, C2 - 0.5, -75.0), WARM, 0.45, 7.0, false)
	_plan2["landmarks"].append({"room": "jul", "icon": "note", "x": -12.6, "z": -76.0})
	_mark("VP-JUL-1", "VP-GAL-1", Vector2(-4.6, -73.4))


## Patch layers in the old rooms (5.5): only state close-ups and nodes shown for their states — the zone 2
## panoramas and close-ups are not re-rendered (painted). STUDY-04: the safe open with the empty cash box.
func _zone3_patches() -> void:
	_room("study")
	# the close-up cu_study_safe_open renders this state too (its key "state:safe_open"); the panoramas get it as
	# a patch layer
	patch_begin("safe_open", ["VP-STUDY-1", "VP-STUDY-2"], [])
	_obj = "safe_inside"
	var sf := Vector3(11.35, F, -57.0 + TI * 0.5 + 0.32)
	var iron := IRON.lightened(0.06)
	box(sf + Vector3(0, 0.45, -0.27), Vector3(0.62, 0.9, 0.04), iron.darkened(0.3), 0.0, false)       # back
	for sx in [-0.29, 0.29]:
		box(sf + Vector3(sx, 0.45, 0), Vector3(0.04, 0.9, 0.58), iron, 0.0, false)
	box(sf + Vector3(0, 0.88, 0), Vector3(0.62, 0.04, 0.58), iron, 0.0, false)
	box(sf + Vector3(0, 0.02, 0), Vector3(0.62, 0.04, 0.58), iron, 0.0, false)
	box(sf + Vector3(0, 0.45, 0), Vector3(0.54, 0.02, 0.5), iron.darkened(0.2), 0.0, false)        # shelf
	box(sf + Vector3(0, 0.52, -0.02), Vector3(0.3, 0.1, 0.2), WALNUT, 0.0, false)                   # the cash box, empty
	box(sf + Vector3(0, 0.6, -0.13), Vector3(0.3, 0.14, 0.02), WALNUT, 0.0, false)                  # its lid, up
	box(sf + Vector3(-0.1, 0.47, 0.1), Vector3(0.12, 0.005, 0.08), PAPER, 0.0, false)               # the folded IOU
	box(sf + Vector3(0.6, 0.45, 0.6), Vector3(0.58, 0.86, 0.06), iron, -80.0, false)                # the door, swung
	disc(sf + Vector3(0.62, 0.55, 0.64), 0.07, 0.02, 100.0, BRASS)
	_obj = ""
	patch_end()
