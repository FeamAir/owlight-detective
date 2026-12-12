class_name CloseupScreen
extends Overlay
## Close-up of an object (дизайн 3.6). Background = art (placeholder now); puzzle-relevant details
## (signs, water levels, scale numbers, tape marks) are a separate engine layer driven by values/<profile>.yaml,
## so the real backgrounds can arrive later without touching this logic (brief №18).

signal open_puzzle(pz: String)
signal child_tapped(child_id: String)      # zone 2: a child zone of the close-up (Tarn's desk, the spice shelf)

var asset := ""
var puzzle := ""
var hotspot := ""                          # zone 2: the zone this close-up belongs to (child zones live in its data)
var _layer: Control
var _bowl_zoom := ""          # sign of the zoomed bowl ("" = overview, "birdbath" on hard)


func setup(asset_name: String, puzzle_id: String = "", hs_id: String = "") -> CloseupScreen:
	asset = asset_name
	puzzle = puzzle_id
	hotspot = hs_id
	return self


## Child zones visible now: [{id, x, y, size}] (shares of the frame — slice-02-spec 3.4).
func children() -> Array:
	return Interactions.children_of(Game.state, hotspot) if hotspot != "" else []


## Screen centre and radius of a child zone (≥ 48 dp).
func child_circle(ch: Dictionary) -> Array:
	var r := maxf(float(ch["size"]) * size.x * 0.5, UiKit.TAP * 0.5)
	return [Vector2(float(ch["x"]) * size.x, float(ch["y"]) * size.y), r]


var _bg: TextureRect
var _things: Control
var _relief: ReliefLayer       # signs carved in the painted stone (pillars, bowls); only on the close-ups that have them


## A taken thing is gone from the close-up at once.
func refresh_layers() -> void:
	if _things:
		_place_things()


## The things still lying here — TextureRects over the picture (draw_texture_rect drew mipmapped PNG layers white on
## the software GL renderer, see RewardView).
func _place_things() -> void:
	for ch in _things.get_children():
		ch.queue_free()
	if _bg == null or _bg.texture == null or size.x <= 0.0:
		return
	var ts := _bg.texture.get_size()
	var ss := size
	var k := maxf(ss.x / ts.x, ss.y / ts.y)        # STRETCH_KEEP_ASPECT_COVERED
	var pic := Rect2((ss - ts * k) * 0.5, ts * k)
	# zone 3 (slice-03 5.5): a later state of the painted close-up (the hall clock at six / seven) under the things
	for P in PatchLayers.for_closeup(Game.state, asset):
		var ppath := "res://assets/patches/%s.png" % str(P.get("image", ""))
		if not ResourceLoader.exists(ppath):
			continue
		var pr: Array = P.get("rect", [0, 0, 0, 0])
		var ptr := TextureRect.new()
		ptr.texture = load(ppath) as Texture2D
		ptr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ptr.stretch_mode = TextureRect.STRETCH_SCALE
		ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ptr.position = pic.position + Vector2(float(pr[0]), float(pr[1])) * pic.size
		ptr.size = Vector2(float(pr[2]), float(pr[3])) * pic.size
		_things.add_child(ptr)
	for L in ItemLayers.for_closeup(Game.state, asset):
		var path := "res://assets/layers/%s.png" % str(L.get("image", ""))
		if not ResourceLoader.exists(path):
			continue
		var r: Array = L.get("rect", [0, 0, 0, 0])
		var tr := TextureRect.new()
		tr.texture = load(path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.position = pic.position + Vector2(float(r[0]), float(r[1])) * pic.size
		tr.size = Vector2(float(r[2]), float(r[3])) * pic.size
		_things.add_child(tr)


func _ready() -> void:
	var bg := TextureRect.new()
	UiKit.full_rect(bg)
	bg.texture = Game.data.texture("cu", asset)
	if bg.texture == null:
		bg.texture = Game.data.texture("cu", "cu_generic")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_bg = bg
	_things = Control.new()                 # v2.0-C.1: the things still lying here (item_layers.yaml)
	UiKit.full_rect(_things)
	_things.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_things)
	_things.resized.connect(_place_things)
	_place_things.call_deferred()             # owner notes v3 3: the jar stands on the shelf from the first frame
	resized.connect(_place_things)
	if asset == "cu_gard_plan":
		# zone 4: the plan of the maze on the plate (QA zone 4 r1 К3) — the same drawing as the puzzle screen
		# (MazePlanDraw, tools/maze_plan.py), laid into the plate's rect of cu_zones.yaml
		_plan = TextureRect.new()
		_plan.texture = MazePlanDraw.texture(Game.data, Game.state.difficulty)
		_plan.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_plan.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_plan)
		resized.connect(_place_plan)
		_place_plan.call_deferred()
	_layer = Control.new()
	UiKit.full_rect(_layer)
	_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	_layer.draw.connect(_draw_layer)
	_layer.gui_input.connect(_layer_input)
	add_child(_layer)
	if asset in ["cu_gate_pillars", "cu_alley_fountain"]:
		# over the engine layer: a bowl seen close (drawn on _layer) gets its scale and sign cut into its stone too
		_relief = ReliefLayer.add_to(self)
		_relief.draw.connect(_draw_relief)
		_layer.draw.connect(_relief.queue_redraw)
		resized.connect(_relief.queue_redraw)
	match asset:
		"cu_gate_pillars":
			add_title(Game.t("cu.pillars.title"))
		"cu_alley_fountain":
			add_title(Game.t("cu.fountain.title"))
	if Game.debug_overlay_on():
		# owner build, debug overlay: which picture this is and its placeholder notes (never in a normal run)
		var dbg := UiKit.label(Game.data.debug_caption("cu", asset), UiKit.FONT_UI - 8, Color(1, 1, 0.7))
		dbg.position = Vector2(24, 100)
		dbg.size = Vector2(1100, 40)
		dbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dbg.add_theme_color_override("font_outline_color", Color.BLACK)
		dbg.add_theme_constant_override("outline_size", 6)
		add_child(dbg)
	add_back_button()
	if puzzle != "":
		# the label names this puzzle (zone 2: cu.open.<PZ>); zone 1's weather tape keeps «Сравнить документы»
		var key := "cu.open." + puzzle
		var b := UiKit.button("› " + Game.t(key if Game.data.raw.get("strings", {}).has(key) else "cu.open_puzzle"), 420, true)
		b.anchor_left = 1.0; b.anchor_right = 1.0; b.anchor_top = 1.0; b.anchor_bottom = 1.0
		b.offset_left = -460; b.offset_right = -24; b.offset_top = -24 - UiKit.BIG_TAP; b.offset_bottom = -24
		b.pressed.connect(func() -> void: open_puzzle.emit(puzzle))
		add_child(b)


var _plan: TextureRect                # cu_gard_plan: the plan on the plate


## The plan in the plate's rect (cu_zones.yaml cu_gard_plan.plan_plaque, fractions of the picture).
func _place_plan() -> void:
	if _plan == null:
		return
	var z: Dictionary = Game.data.raw.get("cu_zones", {}).get(asset, {}).get("zones", {}).get("plan_plaque", {})
	if z.is_empty():
		_plan.visible = false
		return
	var a := pic_point(Vector2(float(z["x"]), float(z["y"])))
	var b := pic_point(Vector2(float(z["x"]) + float(z["w"]), float(z["y"]) + float(z["h"])))
	_plan.position = a
	_plan.size = b - a


func on_back() -> bool:
	if _bowl_zoom != "":
		_bowl_zoom = ""
		_layer.queue_redraw()
		return true
	return super.on_back()


# ------------------------------------------------------------ detail layer

func _v() -> Dictionary:
	return Game.data.values("PZ-GATE-01", Game.state.difficulty)


# ------------------------------------------------------------ the painted pictures (owner notes art v1 п. 3, brief 41)
# Where the painting put the puzzle's places — fractions of the 1600×720 picture (measured on assets/cu/*.jpg; when
# the artist repaints the close-up, these move with it). The engine draws only the puzzle's marks there, as relief
# in the painted stone: no grey pillars, no discs, no circles.

## cu_gate_pillars: the iron medallions of the four pillars, left to right; radius as a share of the picture height.
const PILLAR_MEDALLIONS := [Vector2(0.1731, 0.3944), Vector2(0.3812, 0.3944), Vector2(0.6088, 0.3931), Vector2(0.8075, 0.3931)]
const MEDALLION_R := 0.068
## cu_alley_fountain: the four bowls clockwise from the alley side (the camera stands on the alley): front left, back
## left, back right, front right. tap — the bowl's centre and touch radius; sign — on the part of its stone wall the
## camera sees (the front bowls: their outer side, the low ring wall covers their front).
const BOWLS := [
	{"tap": Vector2(0.300, 0.665), "r": 0.165, "sign": Vector2(0.255, 0.728), "sign_r": 0.058},
	{"tap": Vector2(0.339, 0.370), "r": 0.125, "sign": Vector2(0.339, 0.425), "sign_r": 0.054},
	{"tap": Vector2(0.666, 0.378), "r": 0.125, "sign": Vector2(0.666, 0.430), "sign_r": 0.054},
	{"tap": Vector2(0.709, 0.670), "r": 0.165, "sign": Vector2(0.754, 0.728), "sign_r": 0.058}]
const PLINTH_FRONT := Vector2(0.500, 0.580)       # the owl's plinth, front face (hard: the year cut into it)
const BIRDBATH := Vector2(0.900, 0.280)           # hard: the small birdbath on the gravel (decoy); art r8: back right, clear of the water


## The picture's rect on screen (STRETCH_KEEP_ASPECT_COVERED, as the background is shown).
func pic_rect() -> Rect2:
	if _bg == null or _bg.texture == null:
		return Rect2(Vector2.ZERO, size)
	var ts := _bg.texture.get_size()
	var k := maxf(size.x / ts.x, size.y / ts.y)
	return Rect2((size - ts * k) * 0.5, ts * k)


## A point of the picture (fractions) on screen.
func pic_point(f: Vector2) -> Vector2:
	var r := pic_rect()
	return r.position + f * r.size


## Bowls on screen: {sign: {tap, r, sign_at, sign_r}} in the order of `fountain_order` (clockwise from the alley).
func bowls() -> Dictionary:
	var order: Array = _v().get("fountain_order", ["gear", "owl", "moon", "key"])
	var h := pic_rect().size.y
	var out := {}
	for i in mini(order.size(), BOWLS.size()):
		var b: Dictionary = BOWLS[i]
		out[order[i]] = {"tap": pic_point(b["tap"]), "r": maxf(float(b["r"]) * h, UiKit.TAP * 0.5),
			"sign_at": pic_point(b["sign"]), "sign_r": float(b["sign_r"]) * h}
	return out


func _bowl_positions() -> Dictionary:
	var out := {}
	var bw := bowls()
	for s in bw:
		out[s] = bw[s]["tap"]
	return out


## QA pass 3 K4 (owner notes 2, 7): a sheet on the wall opens in the readable viewer (≥ 18 sp, title and table) —
## the close-up's subviews (hotspots action.subviews; places from world/cu_zones.yaml).
const SUBVIEW_DOCS := {"bus_schedule": {"snap": "SNAP-BUS-SCHEDULE"},
	"price_list": {"title": "doc.pricelist.title", "text": "doc.pricelist"},
	"postal_fees": {"title": "doc.postal.title", "text": "doc.postal", "split": ". "}}


func subviews() -> Array:
	var out: Array = []
	var act: Dictionary = Game.data.hotspot(hotspot).get("action", {}) if hotspot != "" else {}
	var zones: Dictionary = Game.data.raw.get("cu_zones", {}).get(asset, {}).get("zones", {})
	for sv in act.get("subviews", []):
		if SUBVIEW_DOCS.has(str(sv)) and zones.has(str(sv)):
			var z: Dictionary = zones[str(sv)]
			out.append({"id": str(sv), "rect": Rect2(Vector2(float(z["x"]), float(z["y"])) * size, Vector2(float(z["w"]), float(z["h"])) * size)})
	return out


## A source on the desk opens as its snapshot (one viewer at a time).
func open_snapshot(snap: String) -> void:
	for c in get_children():
		if (c is SnapshotView or c is DocumentView) and not c.is_queued_for_deletion():
			return
	add_child(SnapshotView.new().setup(snap))


func open_subview(id: String) -> void:
	for c in get_children():
		if (c is SnapshotView or c is DocumentView) and not c.is_queued_for_deletion():
			return                                  # owner notes v3 16: one viewer at a time
	var d: Dictionary = SUBVIEW_DOCS.get(id, {})
	if d.has("snap"):
		add_child(SnapshotView.new().setup(str(d["snap"])))
		return
	var txt := Game.t(str(d.get("text", "")))
	var kv := DocumentView.kit02_values()               # the shop and the post: numbers from values (13.4 v2.1)
	if str(d.get("text", "")) == "doc.pricelist":
		txt = LedgerText.pricelist(kv, Game.t)
	elif str(d.get("text", "")) == "doc.postal":
		txt = LedgerText.postal(kv, Game.t)
	if d.has("split"):
		txt = txt.replace(str(d["split"]), ".\n").replace("\\n", "\n")
	var dv := DocumentView.new().setup("", DocumentView.money(txt))
	dv.title_text = Game.t(str(d.get("title", "")))
	add_child(dv)


func _layer_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		for sv in subviews():
			if (sv["rect"] as Rect2).has_point(ev.position):
				accept_event()
				open_subview(str(sv["id"]))
				return
	if not children().is_empty() and ev is InputEventScreenTouch and ev.pressed:
		var best := ""
		var best_r := 1e9
		for ch in children():
			var cr := child_circle(ch)
			var d: float = ev.position.distance_to(cr[0])
			if d <= float(cr[1]) and float(cr[1]) < best_r:     # the smaller zone wins (as in the panorama)
				best = str(ch["id"])
				best_r = float(cr[1])
		if best != "":
			accept_event()
			child_tapped.emit(best)
			_layer.queue_redraw()
		return
	if asset != "cu_alley_fountain" or not (ev is InputEventScreenTouch) or not ev.pressed:
		return
	if _bowl_zoom != "":
		_bowl_zoom = ""
		_layer.queue_redraw()
		return
	var pos: Vector2 = ev.position
	var bw := bowls()
	for s in bw:
		if pos.distance_to(bw[s]["tap"]) < float(bw[s]["r"]):
			_bowl_zoom = s
			_layer.queue_redraw()
			return
	var v := _v()
	if v.has("decoys") and pos.distance_to(pic_point(BIRDBATH)) < maxf(80.0, pic_rect().size.y * 0.09):
		_bowl_zoom = "birdbath"
		_layer.queue_redraw()


const DESK_LABELS := {"cup": "desk.label.cup", "diary": "desk.label.diary", "clips": "desk.label.clips",
	"blotter": "desk.label.blotter", "tile_sketch": "desk.label.tiles", "photo": "desk.label.photo",
	"sketch": "desk.label.drawer", "drawer": "desk.label.drawer", "midnight": "desk.label.midnight"}


## The family album (QA pass 3 K5, designer 9.1): a photo in each of A's slots, its caption under it; the box
## photo is drawn by the engine from the values (the same picture the player takes); easy — a ribbon on that sheet.
const ALBUM_PICS := {"photo_wedding": "photo_album_house", "photo_workshop": "photo_workshop_orig"}
var _album_pics := {}


## The child's own entry in hotspots.yaml (children_of keeps only its place).
func _child_def(id: String) -> Dictionary:
	for c in Game.data.hotspot(hotspot).get("action", {}).get("children", []):
		if str(c.get("id", "")) == id:
			return c
	return {}


## Library cabinets (zone 3, director 11.12): every brass number plate a close-up shows whole (world/cu_zones.yaml
## plate_<n>, from the ID pass) gets its number written by the engine over the baked one — digits, the same in RU and
## EN, at least PLATE_MIN_PX high on the screen (2340×1080: ≥ 28 px). [{n, rect (plate on screen), fs}]
const PLATE_MIN_PX := 28


func plate_labels() -> Array:
	var out := []
	var zones: Dictionary = Game.data.raw.get("cu_zones", {}).get(asset, {}).get("zones", {})
	var pic := pic_rect()
	for zid in zones:
		if not str(zid).begins_with("plate_"):
			continue
		var z: Dictionary = zones[zid]
		var x := float(z["x"])
		var w := float(z["w"])
		if x <= 0.002 or x + w >= 0.998 or float(z["y"]) <= 0.002:
			continue                               # cut by the frame: a part of a plate carries no number
		var r := Rect2(pic.position + Vector2(x, float(z["y"])) * pic.size, Vector2(w, float(z["h"])) * pic.size)
		if r.position.x < 0.0 or r.end.x > size.x:
			continue                               # outside the phone's crop
		# the floor is in the screen's real pixels (the canvas is stretched to the phone: final transform)
		var px_k := maxf(get_viewport().get_final_transform().get_scale().x, 0.01) if is_inside_tree() else 1.0
		out.append({"n": str(zid).substr(6), "rect": r, "fs": maxi(int(r.size.y * 0.8), ceili(PLATE_MIN_PX / px_k))})
	return out


func _draw_plate(pl: Dictionary) -> void:
	var font := ThemeDB.fallback_font
	var fs: int = pl["fs"]
	var txt := str(pl["n"])
	var r: Rect2 = pl["rect"]
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pr := Rect2(r.get_center() - Vector2(maxf(r.size.x, tw + fs * 0.5), maxf(r.size.y, fs * 1.15)) * 0.5,
		Vector2(maxf(r.size.x, tw + fs * 0.5), maxf(r.size.y, fs * 1.15)))
	_layer.draw_rect(pr, Color("#B08A3E"))
	_layer.draw_rect(pr, Color("#5A4420"), false, maxf(1.0, fs * 0.06))
	var base := pr.get_center().y + font.get_ascent(fs) * 0.5 - font.get_descent(fs) * 0.25
	_layer.draw_string(font, Vector2(pr.position.x, base), txt, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, fs, Color("#2A1E14"))


## Tarn's portrait (slice-03-spec 5.2, QA zone3-paint-r1 С4): the date in the lower right corner of the canvas — a value
## layer (values PZ-MUS-02.all.veronica_year, digits ≥ 18 sp) — and the fixed plaque under the frame, gal.plaque.tarn
## (a text layer per language, no years). Places measured on assets/cu/cu_gal_tarn.jpg (fractions of 1600×720; when the
## artist repaints the close-up they move with it).
const TARN_DATE_AT := Vector2(0.612, 0.668)       # the baseline end of the date, inside the canvas corner
const TARN_PLAQUE := Rect2(0.4675, 0.775, 0.0725, 0.0486)


func _draw_tarn_portrait(font: Font) -> void:
	draw_tarn_layers(_layer, pic_rect(), font, tarn_year(), Game.t("gal.plaque.tarn"))


## The canvas date: Veronica's birth year (values PZ-MUS-02, slice-03 texts 9).
static func tarn_year() -> String:
	var g: Node = Engine.get_main_loop().root.get_node("Game")
	var y: Variant = g.data.values("PZ-MUS-02", g.state.difficulty).get("veronica_year", "")
	return str(int(y)) if y is float or y is int else str(y)      # values come as floats from JSON: «1893», not «1893.0»


## cu_jul_stand: the open score on the stand (slice_03.yaml value_layers score_marks / metal_marks; texts DLG-JULR-003
## «часть тактов обведена, рядом пиковая масть», DLG-JULR-006 «над нотами цветные точки»). The pages are quads in
## picture fractions (the painted frame of 2026-12-12); a bar b sits on staff (b − 1) % 8 of the right page. Julian's
## pencil rings with ♠ — the spade bars; on hard the teacher's red rings too; the coloured dots of the phrase above the
## first staff of the left page (coffee on the smudged ones). The full score with numbers is on the puzzle screen.
const STAND_RIGHT := [Vector2(0.503, 0.215), Vector2(0.678, 0.208), Vector2(0.466, 0.722), Vector2(0.644, 0.764)]
const STAND_LEFT := [Vector2(0.375, 0.222), Vector2(0.494, 0.215), Vector2(0.325, 0.715), Vector2(0.459, 0.722)]
const STAND_STAVES := [0.16, 0.28, 0.37, 0.46, 0.59, 0.67, 0.74, 0.87]


static func _quad(q: Array, u: float, v: float) -> Vector2:
	return (q[0] as Vector2).lerp(q[1], u).lerp((q[2] as Vector2).lerp(q[3], u), v)


static func draw_score_marks(ci: CanvasItem, pic: Rect2, v1: Dictionary, v2: Dictionary) -> void:
	var at := func(q: Array, u: float, v: float) -> Vector2: return pic.position + _quad(q, u, v) * pic.size
	var r := pic.size.y * 0.03
	var pencil := Color(0.22, 0.2, 0.2, 0.9)
	for b in Array(v1.get("spades", [])):
		var c: Vector2 = at.call(STAND_RIGHT, 0.5, STAND_STAVES[(int(b) - 1) % 8])
		ci.draw_arc(c, r * 1.6, 0, TAU, 28, pencil, maxf(2.0, r * 0.18))
		_spade_at(ci, c + Vector2(r * 2.6, 0), r * 0.7, pencil)
	for b in Array(v1.get("teacher_circles", [])):
		var c2: Vector2 = at.call(STAND_RIGHT, 0.3, STAND_STAVES[(int(b) - 1) % 8])
		ci.draw_arc(c2, r * 1.6, 0, TAU, 28, Color(0.75, 0.15, 0.12), maxf(2.0, r * 0.18))
	var phrase: Array = v2.get("phrase", [])
	var smudged: Array = Array(v2.get("smudged", [])).map(func(x: Variant) -> int: return int(x))
	for i in phrase.size():
		var d: Vector2 = at.call(STAND_LEFT, 0.12 + 0.8 * (i + 0.5) / phrase.size(), 0.07)
		if smudged.has(i + 1):
			ci.draw_circle(d, r * 0.9, Color(0.4, 0.25, 0.12, 0.85))        # coffee
		else:
			ci.draw_circle(d, r * 0.5, Zone3PuzzleScreen.METAL_COLOR.get(str(phrase[i]), Color.WHITE))
			ci.draw_arc(d, r * 0.5, 0, TAU, 16, pencil, 1.5)


static func _spade_at(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(c + Vector2(-r * 0.45, r * 0.1), r * 0.5, col)
	ci.draw_circle(c + Vector2(r * 0.45, r * 0.1), r * 0.5, col)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.95, 0), c + Vector2(0, -r * 1.1), c + Vector2(r * 0.95, 0)]), col)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, r * 0.2), c + Vector2(-r * 0.4, r * 1.0), c + Vector2(r * 0.4, r * 1.0)]), col)


## The date and the plaque over the picture shown in pic (screen rect of the whole 1600×720 picture) — the close-up and
## the snapshot SNAP-GAL-TARN in the notebook draw the same.
static func draw_tarn_layers(ci: CanvasItem, pic: Rect2, font: Font, year: String, txt: String) -> void:
	var fs := maxi(UiKit.FONT_UI, int(pic.size.y * 0.04))      # ≥16sp (QA C4)
	var end := pic.position + TARN_DATE_AT * pic.size
	var w := font.get_string_size(year, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	ci.draw_string(font, Vector2(end.x - w, end.y), year, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#C9A86A"))
	# the plaque: grown round its text when the painted plate is too small to hold it at a readable size
	var pfs := UiKit.FONT_UI
	var tsz := font.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, pfs)
	var r := Rect2(pic.position + TARN_PLAQUE.position * pic.size, TARN_PLAQUE.size * pic.size)
	var sz := Vector2(maxf(r.size.x, tsz.x + pfs), maxf(r.size.y, tsz.y + pfs * 0.4))
	var pr := Rect2(Vector2(r.get_center().x - sz.x * 0.5, r.position.y), sz)   # grows down, off the canvas
	ci.draw_rect(pr, Color("#B08A3E"))
	ci.draw_rect(pr, Color("#5A4420"), false, 2.0)
	ci.draw_multiline_string(font, Vector2(pr.position.x, pr.position.y + pfs * 0.2 + font.get_ascent(pfs)), txt,
		HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, pfs, -1, Color("#2A1E14"))


func _zone_rect(zone: String) -> Rect2:
	var z: Dictionary = Game.data.raw.get("cu_zones", {}).get(asset, {}).get("zones", {}).get(zone, {})
	if z.is_empty():
		return Rect2()
	return Rect2(Vector2(float(z["x"]), float(z["y"])) * size, Vector2(float(z["w"]), float(z["h"])) * size)


func _album_slot(ch: Dictionary) -> Rect2:
	var zone := str(_child_def(str(ch["id"])).get("zone", ""))
	var z: Dictionary = Game.data.raw.get("cu_zones", {}).get(asset, {}).get("zones", {}).get(zone, {})
	if z.is_empty():
		var cr := child_circle(ch)
		return Rect2(cr[0] - Vector2(cr[1], cr[1]), Vector2(cr[1], cr[1]) * 2.0)
	return Rect2(Vector2(float(z["x"]), float(z["y"])) * size, Vector2(float(z["w"]), float(z["h"])) * size)


func _draw_album() -> void:
	var font := ThemeDB.fallback_font
	for ch in children():
		var r := _album_slot(ch)
		var id := str(ch["id"])
		if ALBUM_PICS.has(id):
			if not _album_pics.has(id):
				var tr := TextureRect.new()
				tr.texture = Game.data.texture("cu", str(ALBUM_PICS[id]))
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				tr.clip_contents = true
				tr.modulate = Color(1.0, 0.92, 0.78)            # an old print
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tr.show_behind_parent = true
				_layer.add_child(tr)
				_album_pics[id] = tr
			var t: TextureRect = _album_pics[id]
			t.position = r.position
			t.size = r.size
		elif id == "photo_box":
			Zone2Draw.box_photo(_layer, Game.data.values("PZ-LIV-02", Game.state.difficulty), r)
			if Game.state.difficulty == "easy":
				_layer.draw_rect(Rect2(r.position + Vector2(r.size.x * 0.8, -14), Vector2(14, r.size.y * 0.5)), Color(0.7, 0.15, 0.15))
		else:
			_layer.draw_rect(r, Color(0.74, 0.62, 0.45))
			_layer.draw_rect(r.grow(-6), Color(0.55, 0.45, 0.32), false, 2.0)
		_layer.draw_string(font, r.position + Vector2(-20, r.size.y + 24), Game.t(str(_child_def(id).get("caption", ""))),
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 40, 18, UiKit.INK)


func _draw_layer() -> void:
	var font := ThemeDB.fallback_font
	# the sheets on the wall: a thin frame says «this can be read» (QA pass 3 K4)
	for sv in subviews():
		_layer.draw_rect(sv["rect"], Color(UiKit.LAMP, 0.8), false, 3.0)
	for sh in SheetText.sheets_of(asset):          # art pilot 01: the real text on the paper (world/cu_zones.yaml sheets)
		SheetText.draw(_layer, _zone_rect(str(sh.get("zone", ""))), sh)
	for pl in plate_labels():                      # library cabinets: the numbers on the brass plates (director 11.12)
		_draw_plate(pl)
	if asset == "cu_liv_album":
		_draw_album()
	if asset == "cu_gal_tarn":
		_draw_tarn_portrait(font)
	if asset == "cu_jul_stand":
		draw_score_marks(_layer, pic_rect(), Game.data.values("PZ-JUL-01", Game.state.difficulty),
			Game.data.values("PZ-JUL-02", Game.state.difficulty))
	# Tarn's desk, first look (owner note 18, QA C7): every thing has its name until it was looked at
	if asset == "cu_study_desk":
		for ch in children():
			var key := str(DESK_LABELS.get(str(ch["id"]), ""))
			if key == "" or Game.state.has("seen.hs.%s.%s" % [hotspot, ch["id"]]):
				continue
			# anchored to the thing's rect of the render (world/cu_zones.yaml), under it — or above it at the bottom edge
			var zr := _zone_rect(str(_child_def(str(ch["id"])).get("zone", ch["id"])))
			if zr.size == Vector2.ZERO:
				var cr := child_circle(ch)
				zr = Rect2(cr[0] - Vector2(cr[1], cr[1]), Vector2(cr[1], cr[1]) * 2.0)
			var p := Vector2(zr.get_center().x - 110, zr.end.y + 26)
			if p.y > size.y - 110:
				p.y = zr.get_center().y + 10          # near the bottom edge: on the thing itself (the drawer front)
			p.x = clampf(p.x, 8.0, size.x - 240.0)
			var txt := Game.t(key)
			_layer.draw_rect(Rect2(p + Vector2(-6, -24), Vector2(232, 32)), Color(UiKit.INK, 0.75))
			_layer.draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_CENTER, 220, 22, UiKit.IVORY)
	# owner notes v3 3: touch circles only on easy (difficulty_profile highlight); normal / hard — no outlines
	if Game.data.difficulty_profile(Game.state.difficulty).get("highlight") == "shimmer" or Game.debug_overlay_on():
		for ch in children():
			var cr := child_circle(ch)
			var seen := Game.state.has("seen.hs.%s.%s" % [hotspot, ch["id"]])
			_layer.draw_arc(cr[0], cr[1], 0, TAU, 40, Color(UiKit.LAMP, 0.35 if seen else 0.8), 3.0)
	match asset:
		"cu_alley_fountain":
			if _bowl_zoom == "":
				_draw_fountain()
			else:
				_draw_bowl_zoom()
		"cu_gate_recorder":
			_draw_gate_tape()


## The puzzle's signs raised in the painted stone. Pillars: the signs of this level on the iron medallions (values:
## pillars; style by `medallions`), a pillar without a sign (easy: the fourth) carries the lantern. Fountain: each
## bowl's sign on the front of its wall; hard — the year cut into the owl's plinth and the birdbath (decoys).
func _draw_relief() -> void:
	var v := _v()
	var h := pic_rect().size.y
	match asset:
		"cu_gate_pillars":
			var pillars: Array = v.get("pillars", [])
			for i in PILLAR_MEDALLIONS.size():
				var sign_id: String = pillars[i] if i < pillars.size() else "lantern"
				SignDraw.relief(_relief, sign_id, pic_point(PILLAR_MEDALLIONS[i]), MEDALLION_R * h, str(v.get("medallions", "standard")))
		"cu_alley_fountain":
			if _bowl_zoom != "":
				_draw_bowl_carvings()
				return
			var bw := bowls()
			for s in bw:
				# the level changes only the pillars' medallions (spec 5.1); a bowl's sign is always clearly cut
				SignDraw.relief(_relief, s, bw[s]["sign_at"], bw[s]["sign_r"], "prominent", false)
			if v.has("decoys"):
				var year := str(v["decoys"].get("plinth_year", ""))
				var fs := int(h * 0.05)
				SignDraw.relief_text(_relief, pic_point(PLINTH_FRONT) + Vector2(-fs * 2.0, fs * 0.4), year, fs, fs * 4.0)
				_draw_birdbath(pic_point(BIRDBATH), h * 0.07)


## Hard: a small stone birdbath on the gravel (a decoy with its own water level) — shaded into the picture.
func _draw_birdbath(c: Vector2, r: float) -> void:
	var painted := SignDraw.relief_texture("birdbath", "standard")     # art round 3: painted dish (tools/sign_paint.py note)
	if painted != null:
		_relief.draw_texture_rect(painted, Rect2(c - Vector2(r, r) * 1.6, Vector2(r, r) * 3.2), false)
		return
	var ell := func(cc: Vector2, rx: float, ry: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 40:
			pts.append(cc + Vector2(cos(TAU * i / 40.0) * rx, sin(TAU * i / 40.0) * ry))
		return pts
	_relief.draw_colored_polygon(ell.call(c + Vector2(r * 0.12, r * 0.3), r * 1.08, r * 0.5), SignDraw.light(0.45))   # its shadow
	_relief.draw_colored_polygon(ell.call(c + Vector2(0, r * 0.18), r, r * 0.42), SignDraw.light(1.0, 0.16))           # the bowl's side
	_relief.draw_colored_polygon(ell.call(c, r, r * 0.42), SignDraw.light(1.15, 0.22))                                  # the rim
	_relief.draw_colored_polygon(ell.call(c, r * 0.8, r * 0.31), SignDraw.light(0.55, 0.02))                            # the water


func _draw_fountain() -> void:
	var font := ThemeDB.fallback_font
	_hint_text(font, Vector2(40, 130), Game.t("cu.tap_bowl"), 28, UiKit.LAMP)    # r5 (QA №24): on the grass, clear of the bowls
	_hint_text(font, Vector2(size.x * 0.5 - 60, size.y - 24), Game.t("cu.drive_down"), 24, UiKit.FOG)


## A caption over the picture: outlined, readable on gravel and on sky alike.
func _hint_text(font: Font, pos: Vector2, text: String, fs: int, col: Color) -> void:
	_layer.draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color(UiKit.INK, 0.85))
	_layer.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## The bowl seen close: its stone wall cut open to the water, the level scale cut into the stone (numbered on easy
## and normal), the drain hole at the water line, the bowl's sign raised on the rim. The stone takes the colour of the
## painted bowls, with a granite grain.
const BOWL_RIM_TOP := 84.0


## The zoomed bowl's geometry and reading: {box, inner, step, level, water_y, sign, numbered, major}.
func bowl_zoom_info() -> Dictionary:
	var v := _v()
	var level := 0
	var sign_id := _bowl_zoom
	if _bowl_zoom == "birdbath":
		level = int(v.get("decoys", {}).get("birdbath_level", 0))
		sign_id = ""
	else:
		level = int(v.get("levels", {}).get(_bowl_zoom, 0))
	# r5 (QA №9): the camera is right at the bowl — its stone runs off the bottom of the screen and fades into the dark
	# at the sides, no framed panel over the photo
	# (the lower 190 px stay dark: Clara's line about the bowl goes there and never covers the water line)
	var box := Rect2(size.x * 0.5 - 300, size.y * 0.1, 600, size.y * 0.9 - 190)
	var inner := box.grow_individual(-56, -BOWL_RIM_TOP, -56, -24)     # a broad rim on top carries the bowl's sign
	var step := inner.size.y / 10.0
	return {"box": box, "inner": inner, "step": step, "level": level, "water_y": inner.end.y - step * level,
		"sign": sign_id, "numbered": bool(v.get("numbered", true)), "major": int(v.get("tick_major_every", 0))}


## A bowl seen close (round 4): the bowls' granite as a photo (assets/cu/bowl_granite) — the rim and, in its own
## shade, the inside of the wall, rounded by light (darker towards the sides); the water clear and dark, deeper
## downwards, with a bright surface line and the drain hole. The scale and the sign are cut into the stone by the
## relief layer (_draw_bowl_carvings), so they belong to the picture. Without the photo — the engine granite.
func _draw_bowl_zoom() -> void:
	var z := bowl_zoom_info()
	var box: Rect2 = z["box"]
	var inner: Rect2 = z["inner"]
	var water_y: float = z["water_y"]
	_layer.draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.028, 0.025, 0.86))
	var stone := STONE
	var gran := _granite_tex()
	if gran:
		_layer.draw_texture_rect(gran, box, false)
		var ts := gran.get_size()
		_layer.draw_texture_rect_region(gran, inner, Rect2(ts * 0.1, ts * 0.8), Color(0.74, 0.73, 0.71))
		# the curve of the bowl: the wall turns away at both sides, the rim is lit from above
		_shade_h(inner, Color(0, 0, 0, 0.42), Color(0, 0, 0, 0.0), 0.32)
		_shade_h(Rect2(box.position, Vector2(box.size.x, inner.position.y - box.position.y)), Color(0, 0, 0, 0.25), Color(1, 0.97, 0.9, 0.06), 0.4)
		_shade_h(Rect2(Vector2(box.position.x, inner.end.y), Vector2(box.size.x, box.end.y - inner.end.y)), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.05), 0.4)
		_shade_h(Rect2(box.position, Vector2(inner.position.x - box.position.x, box.size.y)), Color(0, 0, 0, 0.22), Color(0, 0, 0, 0.22), 0.5)
		_shade_h(Rect2(Vector2(inner.end.x, box.position.y), Vector2(box.end.x - inner.end.x, box.size.y)), Color(0, 0, 0, 0.22), Color(0, 0, 0, 0.22), 0.5)
	else:
		_layer.draw_rect(box, stone)
		_granite(box, stone)
		_layer.draw_rect(inner, stone.darkened(0.28))
		_granite(inner, stone.darkened(0.28))
	# the cut: a shadow under the rim and down the left side, a lit lip at the top and at the bottom edge
	_layer.draw_rect(Rect2(inner.position, Vector2(inner.size.x, 14)), Color(0, 0, 0, 0.38))
	_layer.draw_rect(Rect2(inner.position, Vector2(8, inner.size.y)), Color(0, 0, 0, 0.2))
	_layer.draw_line(Vector2(inner.position.x, inner.end.y), inner.end, stone.lightened(0.12), 2.0)
	if gran == null:
		_draw_bowl_scale(_layer, z, stone.darkened(0.28))
	# the water: a wet dark band above it, the water itself clear and darker downwards, a bright surface line
	_layer.draw_rect(Rect2(Vector2(inner.position.x, water_y - 12), Vector2(inner.size.x, 12)), Color(0.05, 0.045, 0.04, 0.25))
	var wr := Rect2(Vector2(inner.position.x, water_y), Vector2(inner.size.x, inner.end.y - water_y))
	if wr.size.y > 0.5:
		var top := Color(0.16, 0.27, 0.28, 0.5)
		var bottom := Color(0.06, 0.13, 0.15, 0.78)
		_layer.draw_polygon(PackedVector2Array([wr.position, Vector2(wr.end.x, wr.position.y), wr.end, Vector2(wr.position.x, wr.end.y)]),
			PackedColorArray([top, top, bottom, bottom]))
	_layer.draw_line(Vector2(inner.position.x, water_y), Vector2(inner.end.x, water_y), Color(0.86, 0.93, 0.9, 0.95), 3.0)
	_layer.draw_line(Vector2(inner.position.x, water_y + 4), Vector2(inner.end.x, water_y + 4), Color(0.86, 0.93, 0.9, 0.22), 3.0)
	# drain hole at the water level (сливное отверстие): a dark hole with a lit lower lip
	var hole := Vector2(inner.end.x - 30, water_y)
	_layer.draw_circle(hole + Vector2(1.5, 2.5), 11, stone.lightened(0.2), true, -1.0, true)
	_layer.draw_circle(hole, 10, Color(0.05, 0.045, 0.04), true, -1.0, true)
	if gran == null and str(z["sign"]) != "":
		SignDraw.relief(_layer, str(z["sign"]), Vector2(box.get_center().x, box.position.y + BOWL_RIM_TOP * 0.5), BOWL_RIM_TOP * 0.42, "prominent", false, stone)
	# the stone turns away into the dark at the sides and above the rim (no hard frame edge)
	var dark := Color(0.03, 0.028, 0.025, 0.86)
	var clear := Color(dark, 0.0)
	var fw := 70.0
	for side in 2:
		var x0 := box.position.x if side == 0 else box.end.x
		var x1 := x0 + (fw if side == 0 else -fw)
		_layer.draw_polygon(PackedVector2Array([Vector2(x0, box.position.y), Vector2(x1, box.position.y), Vector2(x1, box.end.y), Vector2(x0, box.end.y)]),
			PackedColorArray([dark, clear, clear, dark]))
	var top_band := Rect2(box.position, Vector2(box.size.x, 26))
	_layer.draw_polygon(PackedVector2Array([top_band.position, Vector2(top_band.end.x, top_band.position.y), top_band.end, Vector2(top_band.position.x, top_band.end.y)]),
		PackedColorArray([dark, dark, clear, clear]))
	var bot_band := Rect2(Vector2(box.position.x, box.end.y - 22), Vector2(box.size.x, 22))
	_layer.draw_polygon(PackedVector2Array([bot_band.position, Vector2(bot_band.end.x, bot_band.position.y), bot_band.end, Vector2(bot_band.position.x, bot_band.end.y)]),
		PackedColorArray([clear, clear, dark, dark]))


## The scale marks 1…9 (every `major`-th longer on hard) and their numbers, cut in the wall.
func _draw_bowl_scale(ci: CanvasItem, z: Dictionary, stone: Color = Color(0, 0, 0, 0)) -> void:
	var inner: Rect2 = z["inner"]
	var major: int = z["major"]
	for k in range(1, 10):
		var y: float = inner.end.y - float(z["step"]) * k
		var tick_len := 104.0 if major > 0 and k % major == 0 else 60.0
		SignDraw.relief_line(ci, Vector2(inner.position.x + 6, y), Vector2(inner.position.x + 6 + tick_len, y), 5.0, stone)
		if z["numbered"]:
			SignDraw.relief_text(ci, Vector2(inner.position.x + 78, y + 10), str(k), 28, -1.0, HORIZONTAL_ALIGNMENT_LEFT, stone)


## Carvings of the zoomed bowl on the relief layer (over the granite photo): the scale and the bowl's sign on its rim.
func _draw_bowl_carvings() -> void:
	if _granite_tex() == null:
		return
	var z := bowl_zoom_info()
	_draw_bowl_scale(_relief, z)
	if str(z["sign"]) != "":
		var box: Rect2 = z["box"]
		SignDraw.relief(_relief, str(z["sign"]), Vector2(box.get_center().x, box.position.y + BOWL_RIM_TOP * 0.5), BOWL_RIM_TOP * 0.42, "prominent", false)


## A horizontal light falloff over a rect: `edge` at both sides fading to `mid` over `frac` of the half-width.
func _shade_h(r: Rect2, edge: Color, mid: Color, frac: float) -> void:
	var w := r.size.x * 0.5 * frac
	var pts := [r.position.x, r.position.x + w, r.end.x - w, r.end.x]
	var cols := [edge, mid, mid, edge]
	for i in 3:
		_layer.draw_polygon(PackedVector2Array([Vector2(pts[i], r.position.y), Vector2(pts[i + 1], r.position.y),
			Vector2(pts[i + 1], r.end.y), Vector2(pts[i], r.end.y)]), PackedColorArray([cols[i], cols[i + 1], cols[i + 1], cols[i]]))


var _gran: Texture2D
var _gran_done := false


func _granite_tex() -> Texture2D:
	if not _gran_done:
		_gran_done = true
		_gran = Game.data.texture("cu", "bowl_granite")
	return _gran


## Colour of the bowls' stone in the painting (warm grey granite in low sun).
const STONE := Color(0.56, 0.52, 0.45)


## Granite grain over a stone rect: fixed specks, lighter and darker (the same every frame).
func _granite(r: Rect2, stone: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1891
	var n := int(r.size.x * r.size.y / 260.0)
	for i in n:
		var p := r.position + Vector2(rng.randf() * r.size.x, rng.randf() * r.size.y)
		var t := rng.randf()
		var col := stone.lightened(0.22) if t < 0.35 else (stone.darkened(0.35) if t < 0.75 else stone.darkened(0.12))
		col.a = 0.55
		_layer.draw_circle(p, 1.0 + rng.randf() * 1.6, col)


## r5 (QA №15): the chart is a strip of paper pulled off the drum and lying on the desk in front of the device —
## aged paper (assets/items/ticket_paper), faint red hour rules printed on it, the days and hours printed in ink on the
## paper itself, the pen's strokes in violet ink with the time written beside each stroke (never under one).
func _draw_gate_tape() -> void:
	var p := Game.data.values("SNAP-GATE-TAPE", Game.state.difficulty)
	var r := Rect2(size.x * 0.1, size.y * 0.47, size.x * 0.8, 150)     # above the line strip (Clara's remark goes under it)
	var font := ThemeDB.fallback_font
	var ink := Color(0.16, 0.13, 0.11)
	var rule := Color(0.72, 0.36, 0.3, 0.55)
	var pen := Color(0.3, 0.2, 0.55)
	_layer.draw_set_transform(r.get_center(), -0.012, Vector2.ONE)
	var lr := Rect2(-r.size * 0.5, r.size)
	for k in 4:                                                     # its shadow on the desk
		_layer.draw_rect(Rect2(lr.position + Vector2(4 + k * 3, 6 + k * 3), lr.size), Color(0, 0, 0, 0.12))
	if _paper_tex == null:
		_paper_tex = Game.data.texture("items", "ticket_paper")
	if _paper_tex:
		var ts := _paper_tex.get_size()
		_layer.draw_texture_rect_region(_paper_tex, lr, Rect2(Vector2(ts.x * 0.04, ts.y * 0.1), Vector2(ts.x * 0.92, ts.y * 0.5)), Color(0.93, 0.9, 0.84))
	else:
		_layer.draw_rect(lr, UiKit.IVORY)
	# the end still curls up towards the drum: darker at the right edge, a lit lip
	var curl := 46.0
	_layer.draw_polygon(PackedVector2Array([Vector2(lr.end.x - curl, lr.position.y), Vector2(lr.end.x, lr.position.y), lr.end, Vector2(lr.end.x - curl, lr.end.y)]),
		PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0)]))
	_layer.draw_line(Vector2(lr.position.x, lr.position.y + 1), Vector2(lr.end.x, lr.position.y + 1), Color(1, 1, 1, 0.25), 1.5)
	var y_top := lr.position.y + 36.0
	var y_bot := lr.end.y - 34.0
	_layer.draw_line(Vector2(lr.position.x, y_top), Vector2(lr.end.x, y_top), rule, 1.0)
	_layer.draw_line(Vector2(lr.position.x, y_bot), Vector2(lr.end.x, y_bot), rule, 1.0)
	# two days: 14 and 15 October, one pen stroke per gate opening
	var days := [["14", p.get("marks_14", [])], ["15", p.get("marks_15", [])]]
	for di in 2:
		var x0 := lr.position.x + lr.size.x * 0.5 * di
		_layer.draw_line(Vector2(x0, lr.position.y + 4), Vector2(x0, lr.end.y - 4), Color(ink, 0.7), 2.0)
		_layer.draw_string(font, Vector2(x0 + 10, lr.position.y + 26), Game.t("cu.tape_day", {"d": days[di][0]}), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
		for h in range(0, 24, 3):
			var xh := x0 + lr.size.x * 0.5 * h / 24.0
			if h > 0:
				_layer.draw_line(Vector2(xh, y_top), Vector2(xh, y_bot), rule, 1.0)
			_layer.draw_string(font, Vector2(xh + 3, lr.end.y - 10), str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(ink, 0.8))
		var marks: Variant = days[di][1]
		if typeof(marks) == TYPE_ARRAY:
			for m in marks:
				var hm := str(m).split(":")
				var t := (float(hm[0]) + float(hm[1]) / 60.0) / 24.0
				var xm := x0 + lr.size.x * 0.5 * t
				var stroke := PackedVector2Array()
				for k in 7:                                         # a pen stroke: slightly uneven, thicker in the middle
					stroke.append(Vector2(xm + sin(k * 1.7 + xm) * 0.8, y_bot - 4 - (y_bot - y_top - 8) * k / 6.0))
				_layer.draw_polyline(stroke, Color(pen, 0.9), 3.5, true)
				_layer.draw_polyline(stroke, Color(pen.lightened(0.3), 0.4), 1.2, true)
				var tw := font.get_string_size(str(m), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
				var tx := xm + 7.0
				if tx + tw > x0 + lr.size.x * 0.5 - 4.0:              # no room before the day's end: write on the left
					tx = xm - 7.0 - tw
				_layer.draw_string(font, Vector2(tx, y_top + 26), str(m), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, pen.darkened(0.2))
	_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


var _paper_tex: Texture2D
