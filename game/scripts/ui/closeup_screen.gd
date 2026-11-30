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
	_layer = Control.new()
	UiKit.full_rect(_layer)
	_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	_layer.draw.connect(_draw_layer)
	_layer.gui_input.connect(_layer_input)
	add_child(_layer)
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


func on_back() -> bool:
	if _bowl_zoom != "":
		_bowl_zoom = ""
		_layer.queue_redraw()
		return true
	return super.on_back()


# ------------------------------------------------------------ detail layer

func _v() -> Dictionary:
	return Game.data.values("PZ-GATE-01", Game.state.difficulty)


func _bowl_positions() -> Dictionary:
	# top-down: alley side at the bottom; bowls clockwise from the alley side (test-set GATE-01)
	var order: Array = _v().get("fountain_order", ["gear", "owl", "moon", "key"])
	var c := size * Vector2(0.5, 0.5)
	var out := {}
	for i in order.size():
		var a := PI / 2 + TAU * i / order.size()       # start at bottom, clockwise on screen
		out[order[i]] = c + Vector2(cos(a), sin(a)) * Vector2(250, 185)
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
	for s in _bowl_positions():
		if pos.distance_to(_bowl_positions()[s]) < 110:
			_bowl_zoom = s
			_layer.queue_redraw()
			return
	var v := _v()
	if v.has("decoys") and pos.distance_to(size * Vector2(0.86, 0.8)) < 80:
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
	if asset == "cu_liv_album":
		_draw_album()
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
		"cu_gate_pillars":
			_draw_pillars()
		"cu_alley_fountain":
			if _bowl_zoom == "":
				_draw_fountain()
			else:
				_draw_bowl_zoom()
		"cu_gate_recorder":
			_draw_gate_tape()


func _draw_pillars() -> void:
	var pillars: Array = _v().get("pillars", [])
	var n := 4
	for i in n:
		var x := size.x * (0.2 + 0.2 * i)
		var top := size.y * 0.25
		_layer.draw_rect(Rect2(Vector2(x - 70, top), Vector2(140, size.y * 0.62)), Color(0.48, 0.46, 0.42))
		_layer.draw_rect(Rect2(Vector2(x - 70, top), Vector2(140, size.y * 0.62)), UiKit.INK, false, 4.0)
		var c := Vector2(x, top + 110)
		_layer.draw_circle(c, 64, UiKit.BRASS.darkened(0.4))
		var sign_id: String = pillars[i] if i < pillars.size() else "lantern"
		SignDraw.draw(_layer, sign_id, c, 58, UiKit.IVORY, Color(0.18, 0.18, 0.18))


func _draw_fountain() -> void:
	var v := _v()
	var c := size * Vector2(0.5, 0.5)
	_layer.draw_circle(c, 300, Color(0.35, 0.42, 0.46, 0.85))
	_layer.draw_arc(c, 300, 0, TAU, 64, UiKit.INK, 6.0)
	_layer.draw_circle(c, 60, Color(0.6, 0.6, 0.56))                 # owl on the plinth
	SignDraw.draw(_layer, "owl", c, 50, UiKit.INK, Color(0.6, 0.6, 0.56))
	var font := ThemeDB.fallback_font
	if v.has("decoys"):
		var year := str(v["decoys"].get("plinth_year", ""))
		_layer.draw_string(font, c + Vector2(-50, 100), year, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UiKit.IVORY)
		var bb := size * Vector2(0.86, 0.8)
		_layer.draw_circle(bb, 46, Color(0.55, 0.55, 0.5))
		_layer.draw_arc(bb, 46, 0, TAU, 32, UiKit.INK, 4.0)
	for s in _bowl_positions():
		var p: Vector2 = _bowl_positions()[s]
		_layer.draw_circle(p, 84, Color(0.55, 0.55, 0.5))
		_layer.draw_circle(p, 60, Color(0.3, 0.45, 0.55))
		_layer.draw_arc(p, 84, 0, TAU, 48, UiKit.INK, 4.0)
		SignDraw.draw(_layer, s, p + Vector2(0, -56), 28, UiKit.INK, Color(0.75, 0.73, 0.66))
	_layer.draw_string(font, Vector2(40, size.y - 160), Game.t("cu.tap_bowl"), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, UiKit.LAMP)
	_layer.draw_string(font, Vector2(size.x * 0.5 - 60, size.y - 24), Game.t("cu.drive_down"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.FOG)


func _draw_bowl_zoom() -> void:
	var v := _v()
	var levels: Dictionary = v.get("levels", {})
	var numbered: bool = v.get("numbered", true)
	var level := 0
	var sign_id := _bowl_zoom
	if _bowl_zoom == "birdbath":
		level = int(v.get("decoys", {}).get("birdbath_level", 0))
		sign_id = ""
	else:
		level = int(levels.get(_bowl_zoom, 0))
	_layer.draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	var box := Rect2(size.x * 0.5 - 220, size.y * 0.12, 440, size.y * 0.72)
	_layer.draw_rect(box, Color(0.62, 0.6, 0.55))
	_layer.draw_rect(box, UiKit.INK, false, 5.0)
	var inner := box.grow(-40)
	var font := ThemeDB.fallback_font
	var step := inner.size.y / 10.0
	var water_y := inner.end.y - step * level
	_layer.draw_rect(Rect2(Vector2(inner.position.x, water_y), Vector2(inner.size.x, inner.end.y - water_y)), Color(0.3, 0.5, 0.62, 0.9))
	_layer.draw_line(Vector2(inner.position.x, water_y), Vector2(inner.end.x, water_y), Color(0.85, 0.95, 1.0), 4.0)
	for k in range(1, 10):
		var y := inner.end.y - step * k
		_layer.draw_line(Vector2(inner.position.x, y), Vector2(inner.position.x + 60, y), UiKit.INK, 4.0)
		if numbered:
			_layer.draw_string(font, Vector2(inner.position.x + 72, y + 10), str(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UiKit.INK)
	# drain hole at the water level (сливное отверстие)
	_layer.draw_circle(Vector2(inner.end.x - 30, water_y), 10, UiKit.INK)
	if sign_id != "":
		SignDraw.draw(_layer, sign_id, Vector2(box.get_center().x, box.position.y - 2), 44, UiKit.IVORY, Color(0.3, 0.3, 0.3))


func _draw_gate_tape() -> void:
	var p := Game.data.values("SNAP-GATE-TAPE", Game.state.difficulty)
	var r := Rect2(size.x * 0.08, size.y * 0.42, size.x * 0.84, 140)
	_layer.draw_rect(r, UiKit.IVORY)
	_layer.draw_rect(r, UiKit.INK, false, 3.0)
	var font := ThemeDB.fallback_font
	# two days: 14 and 15 October, one pen mark per gate opening
	var days := [["14", p.get("marks_14", [])], ["15", p.get("marks_15", [])]]
	for di in 2:
		var x0 := r.position.x + r.size.x * 0.5 * di
		_layer.draw_line(Vector2(x0, r.position.y), Vector2(x0, r.end.y), UiKit.INK, 2.0)
		_layer.draw_string(font, Vector2(x0 + 8, r.position.y - 10), Game.t("cu.tape_day", {"d": days[di][0]}), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UiKit.LAMP)
		for h in range(0, 24, 3):
			var xh := x0 + r.size.x * 0.5 * h / 24.0
			_layer.draw_string(font, Vector2(xh + 2, r.end.y + 28), str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UiKit.IVORY)
		var marks: Variant = days[di][1]
		if typeof(marks) == TYPE_ARRAY:
			for m in marks:
				var hm := str(m).split(":")
				var t := (float(hm[0]) + float(hm[1]) / 60.0) / 24.0
				var xm := x0 + r.size.x * 0.5 * t
				_layer.draw_line(Vector2(xm, r.end.y - 20), Vector2(xm, r.position.y + 20), Color("#1d3a7a"), 4.0)
				_layer.draw_string(font, Vector2(xm - 34, r.position.y + 50), str(m), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiKit.INK)
