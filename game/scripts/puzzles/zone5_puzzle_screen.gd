class_name Zone5PuzzleScreen
extends PuzzleScreen
## Blockout screens of the zone-5 puzzles (slice-05-spec v0.6, 6.1–6.10; playable without art). One class, a mode per
## node.screen: sign_discs (WORK-01), crank (WORK-02), cipher_wheels (WORK-03), vice (WORK-06), guardians (MAZE-02),
## sundial (MAZE-03), chapel_rings (CHAP-01), chapel_mirror (CHAP-02), chapel_slabs (CHAP-03), memorial (CHAP-04).
## Left — what the world shows, drawn by the engine from values (signs by SignDraw, the strip of dials, the statues from
## above, the sundial, the window with its stars, the 1901 photograph); right — the input; bottom right — the check.
## Rules and answers: Zone5Puzzles (the same as the solvers of tools/zone5_data.py). Tests drive it with
## set_answer(Zone5Puzzles.solution(...)) + check().

const BG := {"sign_discs": "cu_work_door", "crank": "cu_work_cipher", "cipher_wheels": "cu_work_cipher",
	"vice": "cu_work_vice", "guardians": "cu_maze_top", "sundial": "cu_maze_dial_day", "chapel_rings": "cu_maze_chapel_day",
	"chapel_mirror": "cu_chap_altar_glass", "chapel_slabs": "cu_chap_slabs", "memorial": "cu_chap_board"}
const ACTION := {"sign_discs": "pz.work01.open", "cipher_wheels": "pz.work03.punch", "sundial": "pz.maze03.fix",
	"chapel_rings": "pz.work01.open", "memorial": "pz.chap04.compare"}
const BRASS := Color(0.69, 0.54, 0.24)
const BRASS_DARK := Color(0.42, 0.32, 0.14)
const STONE := Color(0.55, 0.55, 0.52)
const GLASS := Color(0.16, 0.2, 0.36)
const TXT := UiKit.FONT_UI
## The pedestals' places on the top view (north — the chapel — up, spec 6.5).
const STATUE_DIR := {"N": Vector2(0, -1), "E": Vector2(1, 0), "S": Vector2(0, 1), "W": Vector2(-1, 0)}

var mode := ""
var input: Dictionary = {}
var board: Control
var side: VBoxContainer
var title_label: Label
var info_label: Label
var _font: Font


func _build() -> void:
	mode = str(node().get("screen", ""))
	_font = ThemeDB.fallback_font
	add_child(UiKit.dim_layer(0.9))
	var bg := TextureRect.new()
	UiKit.full_rect(bg)
	bg.texture = Game.data.texture("cu", str(BG.get(mode, "")))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.3, 0.3, 0.3)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	title_label = UiKit.label(Game.t("pz.title." + pz), UiKit.FONT_SUB, UiKit.LAMP)
	title_label.anchor_right = 1.0
	title_label.offset_left = 260; title_label.offset_right = -260; title_label.offset_top = 18; title_label.offset_bottom = 80
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_label)
	board = Control.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	if mode == "sundial":                     # the plugs go into the holes by a tap on the dial
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_dial_input)
	board.anchor_right = 0.6; board.anchor_bottom = 1.0
	board.offset_left = 24; board.offset_top = 96; board.offset_bottom = -36 - UiKit.BIG_TAP
	add_child(board)
	var scroll := TouchScroll.new()
	scroll.anchor_left = 0.62; scroll.anchor_right = 1.0; scroll.anchor_bottom = 1.0
	scroll.offset_right = -24; scroll.offset_top = 140; scroll.offset_bottom = -32 - UiKit.BIG_TAP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	side = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 6)
	scroll.add_child(side)
	info_label = UiKit.label("", UiKit.FONT_UI, UiKit.FOG)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	var saved: Variant = Game.state.puzzle_progress.get(pz)
	input = (saved as Dictionary).duplicate(true) if typeof(saved) == TYPE_DICTIONARY and not saved.is_empty() else _fresh()
	if str(ACTION.get(mode, "")) != "":
		var act := add_action_button(Game.t(str(ACTION[mode])), 340)
		act.pressed.connect(check)
	_on_open()
	_refresh()


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = input.duplicate(true)


func _fresh() -> Dictionary:
	match mode:
		"sign_discs":
			return {"discs": ["owl", "owl", "owl", "owl"]}
		"cipher_wheels":
			var w: Array = []
			for i in int(_v.get("wheels", 4)):
				w.append("owl")
			return {"wheels": w}
		"guardians":
			return {"pos": Zone5Puzzles.maze02_start(_v)}
		"sundial":
			return {"board": {}, "sel": ""}
		"chapel_rings":
			return {"rings": Zone5Puzzles.chap01_start(Game.data, level()).duplicate()}
		"chapel_mirror":
			var g: Array = _v.get("mirror_grid", [4, 3])
			return {"cell": [0, int(g[1]) - 1], "marked": [], "eye": false}
		"chapel_slabs":
			return {"pressed": []}
		"memorial":
			return {"tarn": "", "weld": "", "mark": ""}
	return {}


## What the screen says or gives when it opens (spec 6.5: the guardians' words; 6.6: the empty socket).
func _on_open() -> void:
	match mode:
		"guardians":
			if Game.state.give("DOC-MAZE-GUARDS") != "":
				pass                                         # the words round the column are read at once (v0.3)
			_say_once("DLG-MAZE-102")
		"sundial":
			if not Game.state.has(Zone5.GNOMON_SET) and _gnomons().is_empty():
				_say("DLG-MAZE-110")
		"chapel_slabs":
			if Game.state.give("DOC-CHAP-ALTAR") != "":
				pass                                         # the words on the altar step above the arc of slabs


func _say(line: String) -> void:
	if not Game.data.has_line(line):
		return
	Game.state.note_line(line)
	info_label.text = Game.line(line)
	Audio.play_line(line)


func _say_once(line: String) -> void:
	if not Game.state.has("line." + line):
		_say(line)


# ------------------------------------------------------------ widgets

func _clear_side() -> void:
	for c in side.get_children():
		side.remove_child(c)
		if c != info_label:
			c.queue_free()


func _btn(text: String, on: bool, cb: Callable, w: float = 0.0) -> Button:
	var b := UiKit.button(text, w, on)
	b.custom_minimum_size.y = 88
	b.pressed.connect(func() -> void:
		if locked() or _done:
			return
		cb.call()
		_refresh())
	return b


func _row(items: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 6)
	for it in items:
		r.add_child(it)
	return r


func _refresh() -> void:
	_clear_side()
	call("_side_" + mode)
	if info_label.get_parent() == null:
		side.add_child(info_label)
	board.queue_redraw()


func _draw_board() -> void:
	call("_draw_" + mode)


func _txt(pos: Vector2, s: String, size: int = TXT, col: Color = UiKit.IVORY) -> void:
	board.draw_string(_font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _lines(pos: Vector2, text: String, size: int = TXT, col: Color = UiKit.IVORY) -> float:
	var y := pos.y
	var w := maxf(board.size.x - pos.x - 8.0, 100.0)
	for ln in text.split("\n"):
		var h := _font.get_multiline_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, w, size).y
		board.draw_multiline_string(_font, Vector2(pos.x, y), ln, HORIZONTAL_ALIGNMENT_LEFT, w, size, -1, col)
		y += maxf(h, _font.get_height(size) + 4.0) + 2.0
	return y


func _sign_name(s: String) -> String:
	return Game.t("mark." + s) if s.contains("_") else Game.t("sign." + s)    # a master's mark: mark.<sign>_circle / _square


## A sign, or a master's mark (the sign in a circle / a square), drawn by the engine.
func _mark(c: Vector2, r: float, s: String, ink: Color = UiKit.INK, bg: Color = BRASS) -> void:
	var parts := s.split("_")
	SignDraw.draw(board, parts[0], c, r, ink, bg)
	if parts.size() > 1:
		if parts[1] == "circle":
			board.draw_arc(c, r * 1.15, 0, TAU, 32, ink, 3.0)
		else:
			board.draw_rect(Rect2(c - Vector2(r, r) * 1.15, Vector2(r, r) * 2.3), ink, false, 3.0)


func _cycle(s: String, step: int) -> String:
	var i := Zone5Puzzles.SIGNS.find(s)
	return str(Zone5Puzzles.SIGNS[posmod(i + step, Zone5Puzzles.SIGNS.size())])


## A row of turning discs / wheels / rings: ▲ / ▼ beside each sign.
func _side_turners(key: String) -> void:
	var arr: Array = input[key]
	for i in arr.size():
		var idx := i
		side.add_child(_row([
			UiKit.label("%d. %s" % [i + 1, _sign_name(str(arr[i]))], TXT, UiKit.LAMP),
			_btn("▲", false, func() -> void:
				input[key][idx] = _cycle(str(input[key][idx]), -1)
				_save_progress(), 90),
			_btn("▼", false, func() -> void:
				input[key][idx] = _cycle(str(input[key][idx]), 1)
				_save_progress(), 90)]))


func _items_in_bag() -> Array:
	return Array(Game.state.inventory).duplicate()


func _gnomons() -> Array:
	return _items_in_bag().filter(func(it: Variant) -> bool: return str(it) in ["IT-GNOMON", "IT-GNOMON-SPARE"])


func _item_name(it: String) -> String:
	return Game.t(str(Game.data.item(it).get("name_key", it)))


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"sign_discs":
			res = Zone5Puzzles.work01_check(Game.data, level(), input["discs"])
		"cipher_wheels":
			res = Zone5Puzzles.work03_check(_v, input["wheels"])
		"sundial":
			if not Game.state.has(Zone5.GNOMON_SET):
				return
			res = Zone5Puzzles.maze03_check(Game.data, _v, _dial_board())
		"chapel_rings":
			res = Zone5Puzzles.chap01_check(Game.data, level(), input["rings"])
		"chapel_slabs":
			res = Zone5Puzzles.chap03_check(_v, input["pressed"])
		"memorial":
			res = Zone5Puzzles.chap04_check(_v, [input["tarn"], input["weld"], input["mark"]])
		"guardians":
			if Zone5Puzzles.maze02_done(Game.data, _v, input["pos"]):
				finish("pz.solved")
			return
		"chapel_mirror":
			if Zone5Puzzles.chap02_done(_v, input["marked"]):
				finish("pz.solved_generic")
			return
		_:
			return
	if res["ok"]:
		if mode == "sundial":
			input["open"] = true                 # the outer ring locks, the lid goes under the rim (6.6 stage 3)
			_say("DLG-MAZE-112")
		finish("pz.solved" if mode in ["sign_discs", "chapel_rings", "sundial"] else "pz.solved_generic")
		return
	_wrong(res)


func _wrong(res: Dictionary) -> void:
	fb_params = res.get("params", {})
	wrong(str(res["rule"]))
	match mode:
		"sign_discs", "cipher_wheels", "chapel_rings":
			lock_pause()
		"sundial":
			input["board"] = {}                  # the plugs jump out (FB-MAZE03-N1)
			lock_pause()
		"chapel_slabs":
			input["pressed"] = []                # the slabs come back up with a dull knock
			lock_pause()
		"crank", "vice":
			lock_pause()
	_save_progress()
	_refresh()


func _on_confidence_reset() -> void:
	input = _fresh()
	_refresh()


## Tests / smoke: the whole input in the form of Zone5Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"sign_discs":
			input = {"discs": Array(ans).duplicate()}
		"cipher_wheels":
			input = {"wheels": Array(ans).duplicate()}
		"crank", "vice":
			apply_item(str(ans))
			return
		"guardians":
			input = {"pos": Dictionary(ans).duplicate()}
		"sundial":
			if not Game.state.has(Zone5.GNOMON_SET) and not _gnomons().is_empty():
				set_gnomon(str(_gnomons()[0]))
			var b := {}
			var seated := Zone5Puzzles.maze03_seated(Game.data, _v)
			for h in Dictionary(ans):
				if not seated.has(int(h)):
					b[str(int(h))] = str(ans[h])
			input = {"board": b, "sel": ""}
		"chapel_rings":
			input = {"rings": Array(ans).duplicate()}
		"chapel_mirror":
			input["eye"] = true
			Game.state.set_flag("seen.z5_glass_eye")
			input["marked"] = Array(ans).duplicate()
		"chapel_slabs":
			input = {"pressed": Array(ans).duplicate()}
		"memorial":
			input = {"tarn": str(ans[0]), "weld": str(ans[1]), "mark": str(ans[2])}
	_refresh()


# ============================================================ WORK-01 «Дверь флигеля» (6.1)

func _side_sign_discs() -> void:
	_side_turners("discs")


func _draw_sign_discs() -> void:
	var y := 120.0
	board.draw_rect(Rect2(Vector2(40, 40), Vector2(640, 320)), BRASS_DARK)
	_mark(Vector2(360, 90), 26, "owl_circle", BRASS, BRASS_DARK)      # Tarn's mark over the discs
	for i in 4:
		var c := Vector2(120 + i * 160, y + 120)
		board.draw_circle(c, 64, BRASS)
		board.draw_rect(Rect2(c + Vector2(-34, -78), Vector2(68, 68)), Color(0.1, 0.08, 0.05))
		_mark(c + Vector2(0, -44), 26, str(input["discs"][i]), BRASS, Color(0.1, 0.08, 0.05))


# ============================================================ WORK-02 / WORK-06: an item from the bag (6.2, 6.4)

func apply_item(item: String) -> void:
	if _done or locked():
		return
	var res := Zone5Puzzles.work02_check(_v, item) if mode == "crank" else Zone5Puzzles.work06_check(_v, item)
	if res["ok"]:
		finish("pz.solved_generic")
	else:
		_wrong(res)


func _side_items() -> void:
	for it in _items_in_bag():
		var item := str(it)
		side.add_child(_btn(_item_name(item), false, func() -> void: apply_item(item), 420))


func _side_crank() -> void:
	_side_items()


func _side_vice() -> void:
	_side_items()


func _draw_crank() -> void:
	board.draw_rect(Rect2(Vector2(60, 160), Vector2(420, 120)), BRASS_DARK)            # the machine's shaft
	board.draw_rect(Rect2(Vector2(480, 200), Vector2(60, 40)), STONE)                    # the square tail, no crank
	if _done:
		board.draw_rect(Rect2(Vector2(540, 190), Vector2(30, 60)), BRASS)


func _draw_vice() -> void:
	board.draw_rect(Rect2(Vector2(60, 220), Vector2(520, 60)), BRASS_DARK)              # the bench edge
	board.draw_rect(Rect2(Vector2(160, 120), Vector2(60, 100)), STONE)                  # the jaws
	board.draw_rect(Rect2(Vector2(260, 120), Vector2(60, 100)), STONE)
	board.draw_circle(Vector2(420, 170), 30, STONE)                                     # the screw head, the hole across
	board.draw_circle(Vector2(420, 170), 8, Color(0.05, 0.05, 0.05))
	if not _done:
		board.draw_rect(Rect2(Vector2(225, 100), Vector2(30, 140)), Color(0.75, 0.75, 0.78))   # the key between the jaws


# ============================================================ WORK-03 «Станок-шифратор» (6.3)

func _side_cipher_wheels() -> void:
	_side_turners("wheels")


## The printed strip: a row of small dials with one hand each (Tarn's cipher 9.2); the face by level (dial_face).
func _draw_cipher_wheels() -> void:
	var strip: Array = _v.get("strip", [])
	var face := str(_v.get("dial_face", "numerals_all"))
	var r := 34.0
	var x0 := 30.0
	board.draw_rect(Rect2(Vector2(10, 40), Vector2(minf(board.size.x - 20, 20 + strip.size() * (r * 2 + 12)), r * 2 + 40)),
		Color(0.93, 0.9, 0.82))
	for i in strip.size():
		var c := Vector2(x0 + r + i * (r * 2 + 12), 60 + r)
		board.draw_arc(c, r, 0, TAU, 32, UiKit.INK, 2.0)
		for h in range(1, 13):
			var a := TAU * h / 12.0 - PI / 2
			var p := c + Vector2(cos(a), sin(a)) * (r - 8)
			match face:
				"numerals_all":
					_txt(p + Vector2(-5, 5), str(h), 10, UiKit.INK)
				"marks_quarters":
					if h % 3 == 0:
						_txt(p + Vector2(-6, 5), str(h), 10, UiKit.INK)
				_:
					board.draw_line(c + Vector2(cos(a), sin(a)) * (r - 2), c + Vector2(cos(a), sin(a)) * (r - (8 if h % 3 == 0 else 4)),
						UiKit.INK, 3.0 if h % 3 == 0 else 1.0)
		var n := int(strip[i])
		var ha := TAU * n / 12.0 - PI / 2
		board.draw_line(c, c + Vector2(cos(ha), sin(ha)) * (r - 6), UiKit.INK, 3.0)
		board.draw_circle(c, 3, UiKit.INK)
	# the wheels in front of the machine
	var wheels: Array = input["wheels"]
	for i in wheels.size():
		var c := Vector2(70 + i * 90, 300)
		board.draw_rect(Rect2(c - Vector2(36, 50), Vector2(72, 100)), BRASS_DARK)
		_mark(c, 26, str(wheels[i]), UiKit.INK, BRASS)


# ============================================================ MAZE-02 «Статуи-стражи» (6.5)

func turn(statue: String, step: int) -> void:
	if _done or locked():
		return
	input["pos"] = Zone5Puzzles.maze02_turn(_v, input["pos"], statue, step)
	_save_progress()
	check()                                  # automatic: when all four look right — a click, the column opens


func _side_guardians() -> void:
	var ped: Array = _v.get("pedestals", [])
	for i in Zone5Puzzles.STATUES.size():
		var s := str(Zone5Puzzles.STATUES[i])
		var nm := _sign_name(str(ped[i])) if i < ped.size() else s
		side.add_child(_row([UiKit.label(nm, TXT, UiKit.LAMP),
			_btn("↺", false, func() -> void: turn(s, -1), 100),
			_btn("↻", false, func() -> void: turn(s, 1), 100)]))


## The part of cu_maze_top under the board: the chapel (top) to below the plaza (fractions of the picture).
const TOP_CROP := Rect2(0.28, 0.0, 0.44, 1.0)


## The top view itself (cu_maze_top, its crop) fitted into the board; the statues stand on their pedestals of the
## picture (ValueLayers.TOP_PED), the column at ValueLayers.TOP_COL. Returns the rect of the whole picture on the board.
func _guardians_pic() -> Rect2:
	var tex: Texture2D = Game.data.texture("cu", "cu_maze_top")
	var full := Vector2(1600, 720) if tex == null else Vector2(tex.get_size())
	var crop := Rect2(TOP_CROP.position * full, TOP_CROP.size * full)
	var k := minf(board.size.x / crop.size.x, board.size.y / crop.size.y)
	var shown := Rect2((board.size - crop.size * k) / 2.0, crop.size * k)
	if tex != null:
		board.draw_texture_rect_region(tex, shown, crop)
	return Rect2(shown.position - crop.position * k, full * k)


func _draw_guardians() -> void:
	var pic := _guardians_pic()
	var at := func(f: Vector2) -> Vector2: return pic.position + f * pic.size
	var ped_at := {}
	for s in STATUE_DIR:
		ped_at[s] = at.call(ValueLayers.TOP_PED[s])
	var r := maxf(14.0, (Vector2(ped_at["E"]) - Vector2(ped_at["W"])).length() * 0.16)
	var north := -PI / 2                                                    # the top view: the chapel is straight up
	var col: Vector2 = at.call(ValueLayers.TOP_COL)
	var words := Game.t("doc.maze.guards")
	var fs := TXT - 6
	var w := _font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	board.draw_string(_font, col + Vector2(-w / 2.0 + 1, r * 0.9 + 1), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.7))
	board.draw_string(_font, col + Vector2(-w / 2.0, r * 0.9), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.LAMP)
	var ped: Array = _v.get("pedestals", [])
	var warm := Zone5Puzzles.maze02_warm(Game.data, _v, input["pos"])
	if bool(_v.get("links_visible", false)):
		for l in _v.get("links", []):                                       # the gears between linked pedestals
			var a: Vector2 = ped_at[str(l[0])]
			var b: Vector2 = ped_at[str(l[1])]
			board.draw_line(a, b, BRASS, 3.0)
			board.draw_arc((a + b) / 2.0, r * 0.35, 0, TAU, 12, BRASS, 4.0)
	for i in Zone5Puzzles.STATUES.size():
		var s := str(Zone5Puzzles.STATUES[i])
		var p: Vector2 = ped_at[s]
		board.draw_circle(p, r, Color(STONE, 0.85))
		var look := int(input["pos"].get(s, 0))
		var ang := north + TAU * look / 8.0                                  # 0 — the chapel, clockwise
		board.draw_line(p, p + Vector2(cos(ang), sin(ang)) * r * 1.35, UiKit.INK, maxf(3.0, r * 0.18))
		board.draw_circle(p, r * 0.42, UiKit.WALNUT)
		if i < ped.size():
			_mark(p, r * 0.33, str(ped[i]), UiKit.INK, Color(1.0, 0.8, 0.4) if warm.has(s) else BRASS)


# ============================================================ MAZE-03 «Солнечные часы» (6.6)

func set_gnomon(item: String) -> void:
	if Zone5.set_gnomon(Game.state, item):
		_say("DLG-MAZE-111")
		if bool(_v.get("owl_mark_at_noon", false)):
			info_label.text += "\n" + Game.line("DLG-MAZE-113")
			Game.state.note_line("DLG-MAZE-113")
	_refresh()


func _dial_board() -> Dictionary:
	var b := {}
	var seated := Zone5Puzzles.maze03_seated(Game.data, _v)
	for h in seated:
		b[int(h)] = str(seated[h])
	for k in input["board"]:
		b[int(k)] = str(input["board"][k])
	return b


func _dial_geo() -> Array:
	var c := Vector2(minf(board.size.x, 640) / 2.0, minf(board.size.y, 600) / 2.0 + 10)
	return [c, minf(c.x, c.y) * 0.85]


func _hole_pos(h: int) -> Vector2:
	var g := _dial_geo()
	var a := TAU * h / 8.0 - PI / 2
	return Vector2(g[0]) + Vector2(cos(a), sin(a)) * float(g[1]) * 0.88


## A tap on a hole: the plug in hand goes in (easy: only the right one seats — 6.6 «по пробке»); a tap on a plug
## that is not fixed takes it back to the drawer.
func place(hole: int) -> void:
	if _done or locked() or not Game.state.has(Zone5.GNOMON_SET):
		return
	if Zone5Puzzles.maze03_seated(Game.data, _v).has(hole):
		return
	var key := str(hole)
	var sel := str(input.get("sel", ""))
	if sel == "":
		if input["board"].has(key):
			input["board"].erase(key)
	else:
		if str(_v.get("check_plugs", "end")) == "each" and not Zone5Puzzles.maze03_plug_ok(Game.data, sel, hole):
			fb_params = {"index": hole}
			wrong("wrong_plug")
			input["sel"] = ""
			_save_progress()
			_refresh()
			return
		input["board"][key] = sel
		input["sel"] = ""
	_save_progress()
	_refresh()


func _on_dial_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	for h in 8:
		if (ev as InputEventMouseButton).position.distance_to(_hole_pos(h)) < 40.0:
			place(h)
			return


func _side_sundial() -> void:
	if not Game.state.has(Zone5.GNOMON_SET):
		for it in _gnomons():
			var item := str(it)
			side.add_child(_btn(_item_name(item), false, func() -> void: set_gnomon(item), 420))
		return
	var used: Array = Dictionary(input["board"]).values()
	var row: Array = []
	for p in Zone5Puzzles.maze03_drawer(_v):
		var plug := str(p)
		if used.has(plug):
			continue
		row.append(_btn(_sign_name(plug), str(input.get("sel", "")) == plug, func() -> void:
			input["sel"] = "" if str(input.get("sel", "")) == plug else plug, 200))
		if row.size() == 2:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))


func _draw_sundial() -> void:
	var g := _dial_geo()
	var c: Vector2 = g[0]
	var r: float = g[1]
	board.draw_circle(c, r, BRASS)
	board.draw_line(c, c + Vector2(0, -r * 0.8), BRASS_DARK, 3.0)                       # the noon line, to the chapel
	_txt(c + Vector2(-r * 0.95, r + 28), Game.t("doc.maze.engraving.noon"), TXT - 4, UiKit.LAMP)   # the rim engraving
	if bool(_v.get("owl_mark_at_noon", false)):
		_mark(c + Vector2(0, -r * 0.62), 10, "owl", BRASS_DARK, BRASS)
	var in_socket := Game.state.has(Zone5.GNOMON_SET)
	var open := bool(input.get("open", false)) or _done
	var rings: Dictionary = _v.get("rings", {})
	var shadow := Zone5Puzzles.SIDES.find(str(_v.get("shadow", "NW")))
	if open:                                                                            # the lid is gone: two rings of signs
		for ri in 2:
			var arr: Array = rings.get("inner" if ri == 0 else "middle", [])
			var rr := r * (0.32 if ri == 0 else 0.56)
			board.draw_arc(c, rr + r * 0.12, 0, TAU, 48, BRASS_DARK, 2.0)
			for k in mini(arr.size(), 8):
				var a := TAU * k / 8.0 - PI / 2
				var lit := k == shadow and bool(_v.get("glint_on_shadow", false))
				_mark(c + Vector2(cos(a), sin(a)) * rr, 12, str(arr[k]), UiKit.INK, Color(1.0, 0.85, 0.5) if lit else BRASS)
	else:
		board.draw_circle(c, r * 0.7, BRASS.lightened(0.1))                             # the smooth lid
	if in_socket:
		var a := TAU * shadow / 8.0 - PI / 2                                            # the gnomon's shadow (morning, NW)
		board.draw_line(c, c + Vector2(cos(a), sin(a)) * r, Color(0.1, 0.08, 0.05, 0.55), 14.0)
		board.draw_rect(Rect2(c - Vector2(8, 8), Vector2(16, 16)), BRASS_DARK)
	else:
		board.draw_rect(Rect2(c - Vector2(8, 8), Vector2(16, 16)), Color(0.05, 0.05, 0.05))   # the empty square socket
	var b := _dial_board()
	for h in 8:
		var p := _hole_pos(h)
		board.draw_circle(p, 26, Color(0.12, 0.1, 0.06))
		if b.has(h):
			_mark(p, 20, str(b[h]), UiKit.INK, BRASS.lightened(0.25))


# ============================================================ CHAP-01 «Дверь часовни» (6.7)

func _side_chapel_rings() -> void:
	_side_turners("rings")


func _draw_chapel_rings() -> void:
	var c := Vector2(minf(board.size.x, 640) / 2.0, minf(board.size.y, 600) / 2.0 + 10)
	var r := minf(c.x, c.y) * 0.85
	board.draw_circle(c, r, BRASS)
	for ri in 3:
		board.draw_arc(c, r * (0.36 + ri * 0.24) + r * 0.12, 0, TAU, 48, BRASS_DARK, 2.0)
	board.draw_rect(Rect2(c - Vector2(6, 6), Vector2(12, 12)), BRASS_DARK)                # the engraved gnomon
	board.draw_line(c, c + Vector2(0, -r), Color(0.1, 0.08, 0.05, 0.6), 4.0)              # the engraved «shadow» line
	var rings: Array = input["rings"]
	for ri in mini(rings.size(), 3):
		var top := str(rings[ri])                                                         # the sign under the line
		var i0 := Zone5Puzzles.SIGNS.find(top)
		var rr := r * (0.36 + ri * 0.24)
		for k in 8:
			var a := TAU * k / 8.0 - PI / 2
			_mark(c + Vector2(cos(a), sin(a)) * rr, 13 if k == 0 else 10,
				str(Zone5Puzzles.SIGNS[posmod(i0 + k, 8)]), UiKit.INK, BRASS.lightened(0.2) if k == 0 else BRASS)


# ============================================================ CHAP-02 «Витраж» (6.8)

func move_mirror(dx: int, dy: int) -> void:
	if _done or locked():
		return
	var g: Array = _v.get("mirror_grid", [4, 3])
	var cell: Array = input["cell"]
	input["cell"] = [clampi(int(cell[0]) + dx, 0, int(g[0]) - 1), clampi(int(cell[1]) + dy, 0, int(g[1]) - 1)]
	var hit := Zone5Puzzles.chap02_target(Zone5Puzzles.chap02_cells(Game.data, level()), Vector2i(input["cell"][0], input["cell"][1]))
	if hit == "eye":
		Game.state.set_flag("seen.z5_glass_eye")     # the lead line shows on the glass everywhere now (ValueLayers)
		if not bool(input.get("eye", false)):
			input["eye"] = true
			_say("DLG-CHAP-020")                 # the lead line flashes: «like a gaze»
	elif hit != "" and not Array(input["marked"]).has(hit):
		var line: Array = _v.get("line", [])
		var numbered := bool(_v.get("numbered_marks", false))
		var along := Array(input["marked"]).filter(func(s: Variant) -> bool: return line.has(s))
		# easy: the marks are numbered along the line — a star of the line out of turn only glints
		if not numbered or not line.has(hit) or (along.size() < line.size() and str(line[along.size()]) == hit):
			input["marked"].append(hit)
	_save_progress()
	check()
	_refresh()


func _side_chapel_mirror() -> void:
	side.add_child(UiKit.label(Game.t("pz.chap02.left_right"), TXT, UiKit.LAMP))
	side.add_child(_row([_btn("←", false, func() -> void: move_mirror(-1, 0), 120),
		_btn("→", false, func() -> void: move_mirror(1, 0), 120)]))
	side.add_child(UiKit.label(Game.t("pz.chap02.up_down"), TXT, UiKit.LAMP))
	side.add_child(_row([_btn("↑", false, func() -> void: move_mirror(0, -1), 120),
		_btn("↓", false, func() -> void: move_mirror(0, 1), 120)]))


func _draw_chapel_mirror() -> void:
	var src := Game.data.values(str(_v.get("stars_from", "")), level())
	var win := Rect2(Vector2(40, 20), Vector2(minf(board.size.x - 80, 560), minf(board.size.x - 80, 560) / 1.4))
	board.draw_rect(win, GLASS)
	var to := func(p: Array) -> Vector2: return win.position + Vector2(float(p[0]) * win.size.x, float(p[1]) * win.size.y)
	var sky := Rect2(to.call([Zone5Puzzles.SKY[0], Zone5Puzzles.SKY[1]]),
		to.call([Zone5Puzzles.SKY[2], Zone5Puzzles.SKY[3]]) - to.call([Zone5Puzzles.SKY[0], Zone5Puzzles.SKY[1]]))
	var g: Array = _v.get("mirror_grid", [4, 3])
	var cw := sky.size.x / int(g[0])
	var ch := sky.size.y / int(g[1])
	board.draw_circle(to.call([0.22, 0.14]), 26, Color(0.95, 0.92, 0.75))                   # the moon (upper left)
	board.draw_rect(Rect2(to.call([0.58, 0.24]), Vector2(0.06 * win.size.x, 0.3 * win.size.y)), Color(0.3, 0.25, 0.2))
	var eye: Vector2 = to.call(Array(src.get("eye", [0.61, 0.31])))
	board.draw_circle(eye, 6, Color(1.0, 0.8, 0.3))                                         # the owl's eye
	var stars: Dictionary = src.get("star_pos", {})
	var line: Array = _v.get("line", [])
	var show_line := str(_v.get("line_visible", "after_eye")) == "from_start" or bool(input.get("eye", false))
	if show_line:
		var prev := eye
		for i in line.size():
			var p: Vector2 = to.call(Array(stars.get(line[i], [0, 0])))
			board.draw_line(prev, p, Color(0.15, 0.15, 0.15), 2.0)
			if bool(_v.get("numbered_marks", false)):
				_txt(p + Vector2(8, -8), str(i + 1), TXT - 6, UiKit.LAMP)
			prev = p
	for sid in stars:
		board.draw_circle(to.call(Array(stars[sid])), 7, Color(0.75, 0.85, 1.0))
	var cell: Array = input["cell"]
	var spot := sky.position + Vector2((int(cell[0]) + 0.5) * cw, (int(cell[1]) + 0.5) * ch)
	board.draw_circle(spot, 18, Color(1, 1, 0.8, 0.45))                                     # the reflected spot
	# the slabs on the floor below: lit by the glints of the marked stars
	var slabs: Array = _v.get("slabs", [])
	var glint: Dictionary = _v.get("glint", {})
	var lit: Array = Array(input["marked"]).map(func(s: Variant) -> String: return str(glint.get(s, "")))
	var y := win.end.y + 50
	for i in slabs.size():
		var p := Vector2(70 + i * 66, y)
		_mark(p, 22, str(slabs[i]), UiKit.INK, Color(1.0, 0.85, 0.5) if lit.has(str(slabs[i])) else STONE)


# ============================================================ CHAP-03 «Плиты пола» (6.9)

func press(slab: String) -> void:
	if _done or locked() or Array(input["pressed"]).has(slab):
		return
	input["pressed"].append(slab)
	var ans: Array = _v.get("answer", [])
	var n: int = Array(input["pressed"]).size()
	if str(_v.get("check", "end")) == "each" and str(input["pressed"][n - 1]) != str(ans[n - 1]):
		check()                                 # easy: the wrong slab comes up at once
		return
	if n >= ans.size():
		check()
		return
	_save_progress()
	_refresh()


func _slabs() -> Array:
	return Game.data.values("PZ-CHAP-02", level()).get("slabs", [])


func _side_chapel_slabs() -> void:
	var row: Array = []
	for s in _slabs():
		var slab := str(s)
		row.append(_btn(_sign_name(slab), Array(input["pressed"]).has(slab), func() -> void: press(slab), 200))
		if row.size() == 2:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))


func _draw_chapel_slabs() -> void:
	_txt(Vector2(40, 40), Game.t("doc.chap.altar"), TXT, UiKit.LAMP)                       # the words on the altar step
	var slabs := _slabs()
	var c := Vector2(minf(board.size.x, 640) / 2.0, 520)
	for i in slabs.size():
		var a := PI + PI * (i + 0.5) / slabs.size()
		var p := c + Vector2(cos(a), sin(a)) * 330
		var down := Array(input["pressed"]).has(slabs[i])
		board.draw_rect(Rect2(p - Vector2(34, 34), Vector2(68, 68)), STONE.darkened(0.35) if down else STONE)
		_mark(p, 22, str(slabs[i]), UiKit.INK, STONE.darkened(0.35) if down else STONE)


# ============================================================ CHAP-04 «Памятная доска» (6.10)

func _figures() -> Array:
	var out: Array = []
	for i in int(_v.get("figures", 4)):
		out.append("f%d" % (i + 1))
	return out


func _side_memorial() -> void:
	for step in [["tarn", "pz.chap04.step1"], ["weld", "pz.chap04.step2"]]:
		var key := str(step[0])
		side.add_child(UiKit.label(Game.t(str(step[1])), TXT, UiKit.LAMP))
		var row: Array = []
		for f in _figures():
			var fig := str(f)
			row.append(_btn(fig.substr(1), str(input[key]) == fig, func() -> void:
				input[key] = fig
				_save_progress(), 80))
		side.add_child(_row(row))
	side.add_child(UiKit.label(Game.t("pz.chap04.step3"), TXT, UiKit.LAMP))
	side.add_child(UiKit.label(Game.t("mark.title"), TXT - 4, UiKit.FOG))       # the plate of the options
	var row2: Array = []
	for m in Zone5Puzzles.chap04_options(_v):
		var mk := str(m)
		row2.append(_btn(_sign_name(mk), str(input["mark"]) == mk, func() -> void:
			input["mark"] = mk
			_save_progress(), 200))
		if row2.size() == 2:
			side.add_child(_row(row2))
			row2 = []
	if not row2.is_empty():
		side.add_child(_row(row2))


## The plaque (its text) and the photograph «Мастерская, 1901»: the figures numbered; Tarn's signet ring with the owl in
## a circle, Veld's drawing pen (two steel cheeks and a screw) in the breast pocket, the round pencils of the hard
## level's decoys; on Veld's lapel — his mark.
func _draw_memorial() -> void:
	var y := _lines(Vector2(20, 36), Game.t("doc.chap.board"), TXT - 2, UiKit.LAMP)
	var figs := _figures()
	var w := minf((board.size.x - 40) / maxf(figs.size(), 1), 90.0)
	var top := y + 20
	board.draw_rect(Rect2(Vector2(14, top - 10), Vector2(w * figs.size() + 12, 250)), Color(0.45, 0.4, 0.33))
	_txt(Vector2(20, top + 232), Game.t("doc.chap.photo"), TXT - 6, UiKit.INK)
	var decoys: Array = _v.get("pencil_decoys", [])
	for i in figs.size():
		var f := str(figs[i])
		var x := 20 + i * w + w / 2
		board.draw_circle(Vector2(x, top + 30), 18, Color(0.2, 0.18, 0.15))                   # the head
		board.draw_rect(Rect2(Vector2(x - 24, top + 50), Vector2(48, 120)), Color(0.18, 0.16, 0.14))   # the coat
		_txt(Vector2(x - 6, top + 200), f.substr(1), TXT - 4, UiKit.IVORY)
		if f == str(_v.get("tarn", "")):
			_mark(Vector2(x + 30, top + 150), 7, "owl_circle", UiKit.IVORY, Color(0.2, 0.18, 0.15))    # the signet ring
		if f == str(_v.get("weld", "")):
			board.draw_line(Vector2(x - 14, top + 56), Vector2(x - 14, top + 90), Color(0.8, 0.8, 0.85), 3.0)   # the pen
			board.draw_line(Vector2(x - 10, top + 56), Vector2(x - 10, top + 90), Color(0.8, 0.8, 0.85), 3.0)
			board.draw_circle(Vector2(x - 12, top + 70), 3, Color(0.8, 0.8, 0.85))
			_mark(Vector2(x + 12, top + 66), 7, str(_v.get("answer_mark", "")), UiKit.IVORY, Color(0.18, 0.16, 0.14))
		if decoys.has(f):
			board.draw_line(Vector2(x - 12, top + 56), Vector2(x - 12, top + 90), Color(0.75, 0.6, 0.3), 5.0)   # a pencil
