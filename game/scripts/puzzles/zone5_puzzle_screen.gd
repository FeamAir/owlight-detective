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
	bg.texture = Game.data.texture("cu", _bg_name())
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
	elif mode == "memorial":                  # a tap on a figure of the photograph: its chest and hands up close (6.10)
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_memorial_input)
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
	# the scroll bar keeps its own strip — never over the right column of buttons (QA zone 5 r2 О-3)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", int(TouchScroll.BAR) + 8)
	scroll.add_child(pad)
	pad.add_child(side)
	info_label = UiKit.label("", UiKit.FONT_UI, UiKit.FOG)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	var saved: Variant = Game.state.puzzle_progress.get(pz)
	input = (saved as Dictionary).duplicate(true) if typeof(saved) == TYPE_DICTIONARY and not saved.is_empty() else _fresh()
	if str(ACTION.get(mode, "")) != "":
		var act := add_action_button(Game.t(str(ACTION[mode])), 340)
		act.pressed.connect(check)
	_on_open()
	_refresh()
	if Game.state.is_solved(pz) and not mode in ["crank", "vice"]:
		_review()


## The painted close-up behind the board (dimmed): BG by mode; the zone 6 / 7 screens add theirs.
func _bg_name() -> String:
	return str(BG.get(mode, ""))


## QA zone 5 r1 Б-1, М-3, Н-4: a solved screen opened again (the altar after CHAP-02, the sundial after MAZE-03) shows
## its solved state to read — the marks «star → slab», the open dial with the code; nothing to press.
func _review() -> void:
	begin_review()
	set_answer(Zone5Puzzles.solution(Game.data, pz, level()))
	if mode == "sundial":
		input["open"] = true
	_refresh()


func _save_progress() -> void:
	if reviewing:
		return                                     # the solved answer shown to read is not progress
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
			return {"tarn": "", "weld": "", "mark": "", "zoom": ""}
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
	b.custom_minimum_size.y = UiKit.TAP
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


## A label in a row of buttons: one line that takes the free width (QA zone 5 r1 М-1: a wrapping label squeezed to one
## letter and stretched the row to ~480 px).
func _row_label(text: String, size: int = TXT, col: Color = UiKit.LAMP) -> Label:
	var l := UiKit.label(text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 60
	return l


## A sign (or a master's mark) drawn in a small box — the icon of a row or a button.
func _sign_icon(s: String, size: Vector2 = Vector2(72, 72), bg: Color = BRASS) -> Control:
	var c := Control.new()
	c.custom_minimum_size = size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void: _mark_on(c, c.size * 0.5, minf(c.size.x, c.size.y) * 0.34, s, UiKit.INK, bg))
	return c


## A button that shows a sign as it is on the board (QA zone 5 r1 М-7, Н-5: words for the plugs and slabs did not fit and
## the board shows pictures; a decoy's frame is seen as on the field). The name stays as its tooltip.
func _sign_btn(s: String, on: bool, cb: Callable, size: Vector2 = Vector2(88, 80)) -> Button:
	var b := _btn("", on, cb, size.x)
	b.custom_minimum_size = size
	b.tooltip_text = _sign_name(s)
	var icon := _sign_icon(s, size, Color(1.0, 0.85, 0.5) if on else BRASS)
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(icon)
	return b


## A grid of sign buttons.
func _sign_grid(signs: Array, cols: int, is_on: Callable, cb: Callable, size: Vector2 = Vector2(88, 80)) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for sg in signs:
		var s := str(sg)
		g.add_child(_sign_btn(s, bool(is_on.call(s)), func() -> void: cb.call(s), size))
	return g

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


func _lines(pos: Vector2, text: String, size: int = TXT, col: Color = UiKit.IVORY, width: float = 0.0) -> float:
	var y := pos.y
	var w := maxf((width if width > 0.0 else board.size.x) - pos.x - 8.0, 100.0)
	for ln in text.split("\n"):
		var h := _font.get_multiline_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, w, size).y
		board.draw_multiline_string(_font, Vector2(pos.x, y), ln, HORIZONTAL_ALIGNMENT_LEFT, w, size, -1, col)
		y += maxf(h, _font.get_height(size) + 4.0) + 2.0
	return y


func _sign_name(s: String) -> String:
	return Game.t("mark." + s) if s.contains("_") else Game.t("sign." + s)    # a master's mark: mark.<sign>_circle / _square


## A sign, or a master's mark (the sign in a circle / a square), drawn by the engine.
func _mark(c: Vector2, r: float, s: String, ink: Color = UiKit.INK, bg: Color = BRASS) -> void:
	_mark_on(board, c, r, s, ink, bg)


## A master's mark is a tile of its own shape — a round disc in a thick light ring, or a square tile in a thick light
## frame — so «в круге» / «в квадрате» and the decoys of the sundial read at a glance on a phone (QA zone 5 r2 О-1, О-2).
func _mark_on(ci: CanvasItem, c: Vector2, r: float, s: String, ink: Color = UiKit.INK, bg: Color = BRASS) -> void:
	var parts := s.split("_")
	if parts.size() < 2:
		SignDraw.draw(ci, parts[0], c, r, ink, bg)
		return
	var big := r * 1.22
	var fw := maxf(3.0, r * 0.22)
	var frame := Color(0.97, 0.95, 0.88)
	if parts[1] == "circle":
		ci.draw_circle(c, big, bg)
		ci.draw_arc(c, big - fw * 0.5, 0, TAU, 40, frame, fw)
		ci.draw_arc(c, big, 0, TAU, 40, ink, 2.0)
	else:
		var sq := Rect2(c - Vector2(big, big), Vector2(big, big) * 2.0)
		ci.draw_rect(sq, bg)
		ci.draw_rect(sq.grow(-fw * 0.5), frame, false, fw)
		ci.draw_rect(sq, ink, false, 2.0)
	SignDraw.draw(ci, parts[0], c, r * 0.72, ink, bg)


func _cycle(s: String, step: int) -> String:
	var i := Zone5Puzzles.SIGNS.find(s)
	return str(Zone5Puzzles.SIGNS[posmod(i + step, Zone5Puzzles.SIGNS.size())])


## A row of turning discs / wheels / rings: the sign as on the board, its name, ▲ / ▼ (QA zone 5 r1 М-1: one row each,
## all rows on the screen).
func _side_turners(key: String) -> void:
	var arr: Array = input[key]
	for i in arr.size():
		var idx := i
		side.add_child(_row([
			_row_label("%d." % (i + 1)),
			_sign_icon(str(arr[i]), Vector2(64, 64)),
			_row_label(_sign_name(str(arr[i]))),
			_btn("▲", false, func() -> void:
				input[key][idx] = _cycle(str(input[key][idx]), -1)
				_save_progress(), 84),
			_btn("▼", false, func() -> void:
				input[key][idx] = _cycle(str(input[key][idx]), 1)
				_save_progress(), 84)]))
	var h := clampf(400.0 / maxf(arr.size(), 1) - 6.0, 54.0, 72.0)    # 6 wheels of the hard level fit without scrolling
	for r in side.get_children():
		if r is HBoxContainer:
			(r.get_child(0) as Control).custom_minimum_size.x = 44
			(r.get_child(0) as Control).size_flags_horizontal = Control.SIZE_FILL
			(r.get_child(1) as Control).custom_minimum_size = Vector2(h - 8, h - 8)
			for b in r.get_children():
				if b is Button:
					b.custom_minimum_size.y = h
					if h < 72.0:                             # the button's own text/margins must not keep it taller
						b.add_theme_font_size_override("font_size", 24)
						for st in ["normal", "hover", "pressed", "disabled"]:
							var sb: StyleBox = b.get_theme_stylebox(st).duplicate()
							sb.content_margin_top = 4
							sb.content_margin_bottom = 4
							b.add_theme_stylebox_override(st, sb)
				elif b is Label:
					b.add_theme_font_size_override("font_size", TXT - 4)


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
		if mode == "sundial" and not bool(input.get("open", false)):
			# the outer ring locks, the lid goes under the rim (6.6 stage 3); QA zone 5 r1 М-3: the open dial stays on
			# the screen to be read — the card «Почему» comes on «Дальше ›»
			input["open"] = true
			hide_card()                          # a card of an earlier mistake must not cover the open rings
			_say("DLG-MAZE-112")
			_save_progress()
			if _action:
				_action.text = Game.t("ui.next") + " ›"
			_refresh()
			return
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
			input = {"tarn": str(ans[0]), "weld": str(ans[1]), "mark": str(ans[2]), "zoom": str(ans[1])}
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


## The printed strip: a row of dials with one hand each (Tarn's cipher 9.2); the face by level (dial_face). QA zone 5
## r1 М-4: the dials fill the board (two rows of the band when there are more than 4), numerals and hands readable on a
## phone — 11 / 12 / 1 apart; the wheels themselves are the rows on the right (sign and name).
func _draw_cipher_wheels() -> void:
	var strip: Array = _v.get("strip", [])
	var face := str(_v.get("dial_face", "numerals_all"))
	var n := strip.size()
	if n == 0:
		return
	var cols := n if n <= 4 else ceili(n / 2.0)
	var rows := ceili(n / float(cols))
	var cw := (board.size.x - 30) / cols
	var rh := (board.size.y - 40) / rows
	var r := clampf(minf(cw, rh) * 0.5 - 12, 34.0, 110.0)
	var paper := Color(0.93, 0.9, 0.82)
	for row in rows:
		var k0 := row * cols
		var k1 := mini(n, k0 + cols)
		board.draw_rect(Rect2(Vector2(10, 20 + row * rh), Vector2(cw * (k1 - k0) + 10, rh - 8)), paper)
	var fs := int(clampf(r * 0.24, 12.0, 28.0))
	for i in n:
		var c := Vector2(15 + cw * (i % cols) + cw / 2.0, 20 + rh * floori(i / float(cols)) + (rh - 8) / 2.0)
		board.draw_arc(c, r, 0, TAU, 48, UiKit.INK, 2.5)
		for h in range(1, 13):
			var a := TAU * h / 12.0 - PI / 2
			var d := Vector2(cos(a), sin(a))
			var show_num := face == "numerals_all" or (face == "marks_quarters" and h % 3 == 0)
			if show_num:
				var t := str(h)
				var tw := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				_txt(c + d * (r - fs * 0.9) + Vector2(-tw / 2.0, fs * 0.36), t, fs, UiKit.INK)
			elif face != "marks_quarters":                              # ticks only (the marks of the hard level)
				board.draw_line(c + d * (r - 3), c + d * (r - (r * 0.2 if h % 3 == 0 else r * 0.1)), UiKit.INK,
					4.0 if h % 3 == 0 else 2.0)
		var ha := TAU * int(strip[i]) / 12.0 - PI / 2
		board.draw_line(c, c + Vector2(cos(ha), sin(ha)) * (r - fs * 1.7), UiKit.INK, maxf(3.0, r * 0.06))
		board.draw_circle(c, maxf(3.0, r * 0.06), UiKit.INK)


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
		side.add_child(_row([_sign_icon(str(ped[i]) if i < ped.size() else "owl", Vector2(64, 64)), _row_label(nm),
			_btn("↺", false, func() -> void: turn(s, -1), 100),
			_btn("↻", false, func() -> void: turn(s, 1), 100)]))
	for r in side.get_children():                          # four rows and the guardians' words fit (QA r1 М-1)
		if r is HBoxContainer:
			for b in r.get_children():
				if b is Button:
					b.custom_minimum_size.y = 64
	# QA zone 5 paint r1 Н-7: the words round the column shrink to fit the ring (hard: ~1.5 mm) and their meaning is
	#   given nowhere else — the same words, readable (≥ 4 mm: 42 px of the 720 px screen ≈ 61 px on 2340 × 1080)
	var words := UiKit.label("«%s»" % Game.t("doc.maze.guards"), GUARD_WORDS_PX, UiKit.LAMP)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.name = "GuardWords"
	side.add_child(words)


const GUARD_WORDS_PX := 42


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


## Text set round a circle, clockwise from the top, the letters upright to the centre; the size fits the circle.
func _ring_text(c: Vector2, rad: float, text: String) -> void:
	var fs := TXT - 6
	while fs > 12 and _font.get_string_size(text + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > TAU * rad * 0.96:
		fs -= 1
	var total := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var a := -PI / 2 - total / rad * 0.5
	for ch in text:
		var w := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var mid := a + w / rad * 0.5
		var p := c + Vector2(cos(mid), sin(mid)) * rad
		board.draw_set_transform(p, mid + PI / 2, Vector2.ONE)
		board.draw_string(_font, Vector2(-w / 2.0 + 1, fs * 0.35 + 1), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.7))
		board.draw_string(_font, Vector2(-w / 2.0, fs * 0.35), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.LAMP)
		a += w / rad
	board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_guardians() -> void:
	var pic := _guardians_pic()
	var at := func(f: Vector2) -> Vector2: return pic.position + f * pic.size
	var ped_at := {}
	for s in STATUE_DIR:
		ped_at[s] = at.call(ValueLayers.TOP_PED[s])
	var r := maxf(14.0, (Vector2(ped_at["E"]) - Vector2(ped_at["W"])).length() * 0.16)
	var north := -PI / 2                                                    # the top view: the chapel is straight up
	var col: Vector2 = at.call(ValueLayers.TOP_COL)
	# the words round the base of the column (spec 6.5; QA zone 5 r1 Н-2: a straight line crossed the E and W statues)
	var ring := ((Vector2(ped_at["E"]) - Vector2(ped_at["W"])).length() * 0.5 - r) * 0.82
	_ring_text(col, ring, Game.t("doc.maze.guards"))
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
		board.draw_circle(p, r * 0.56, UiKit.WALNUT)
		if i < ped.size():
			_mark(p, r * 0.48, str(ped[i]), UiKit.INK, Color(1.0, 0.8, 0.4) if warm.has(s) else BRASS)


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
	var c := Vector2(minf(board.size.x, 640) / 2.0, minf(board.size.y, 600) / 2.0 + 14)
	return [c, minf(c.x, c.y) * 0.76]                 # room above for the chapel (north) and below for the engraving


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
	if _done or bool(input.get("open", false)):
		return
	var used: Array = Dictionary(input["board"]).values()
	var left: Array = Zone5Puzzles.maze03_drawer(_v).filter(func(p: Variant) -> bool: return not used.has(p))
	# the drawer of plugs as pictures, 5 in a row (QA zone 5 r1 М-7: the words of the hard level's decoys ran off)
	side.add_child(_sign_grid(left, 5, func(p: String) -> bool: return str(input.get("sel", "")) == p,
		func(p: String) -> void:
			input["sel"] = "" if str(input.get("sel", "")) == p else p, Vector2(100, 84)))
	if str(input.get("sel", "")) != "":
		side.add_child(_row_label(_sign_name(str(input["sel"]))))


func _draw_sundial() -> void:
	var g := _dial_geo()
	var c: Vector2 = g[0]
	var r: float = g[1]
	_chapel_cue(c + Vector2(0, -r - 4))                # north: the chapel, where the noon line points (6.6; QA r1 М-2)
	board.draw_circle(c, r, BRASS)
	_txt(c + Vector2(-r * 1.1, r + 30), Game.t("doc.maze.engraving.noon"), TXT - 4, UiKit.LAMP)   # the rim engraving
	var in_socket := Game.state.has(Zone5.GNOMON_SET)
	var open := bool(input.get("open", false)) or _done
	var rings: Dictionary = _v.get("rings", {})
	var shadow := Zone5Puzzles.SIDES.find(str(_v.get("shadow", "NW")))
	if open:
		for ri in 2:
			board.draw_arc(c, r * (0.32 if ri == 0 else 0.56) + r * 0.12, 0, TAU, 48, BRASS_DARK, 2.0)
	else:
		board.draw_circle(c, r * 0.7, BRASS.lightened(0.1))                             # the smooth lid
	if in_socket:
		# the gnomon's shadow (morning, NW): a see-through band — the signs under it stay readable (QA r1 М-3)
		var a := TAU * shadow / 8.0 - PI / 2
		var d := Vector2(cos(a), sin(a))
		var n := Vector2(-d.y, d.x) * r * 0.07
		board.draw_colored_polygon(PackedVector2Array([c + n * 0.4, c + d * r + n, c + d * r - n, c - n * 0.4]),
			Color(0.08, 0.06, 0.03, 0.3))
	# the noon line from the socket to the top hole and, easy, the owl engraved by it — over the lid (QA r1 М-2)
	board.draw_line(c, c + Vector2(0, -r * 0.76), BRASS_DARK, 4.0)
	if bool(_v.get("owl_mark_at_noon", false)):
		_mark(c + Vector2(r * 0.2, -r * 0.62), 13, "owl", BRASS_DARK, BRASS.lightened(0.15))
	if open:                                                                            # the lid is gone: two rings of signs
		for ri in 2:
			var arr: Array = rings.get("inner" if ri == 0 else "middle", [])
			var rr := r * (0.32 if ri == 0 else 0.56)
			for k in mini(arr.size(), 8):
				var a2 := TAU * k / 8.0 - PI / 2
				var p := c + Vector2(cos(a2), sin(a2)) * rr
				var lit := k == shadow and bool(_v.get("glint_on_shadow", false))
				var sz := clampf(rr * 0.3, 16.0, 24.0)
				if lit and in_socket:                                 # easy only (6.6; QA r2 О-5): the signs under the shadow
					board.draw_arc(p, sz * 1.3, 0, TAU, 24, Color(0.1, 0.07, 0.03), 3.0)
				_mark(p, sz, str(arr[k]), UiKit.INK, Color(1.0, 0.85, 0.5) if lit else BRASS)
	if in_socket:
		board.draw_rect(Rect2(c - Vector2(8, 8), Vector2(16, 16)), BRASS_DARK)
	else:
		board.draw_rect(Rect2(c - Vector2(8, 8), Vector2(16, 16)), Color(0.05, 0.05, 0.05))   # the empty square socket
	var b := _dial_board()
	for h in 8:
		var p := _hole_pos(h)
		board.draw_circle(p, 26, Color(0.12, 0.1, 0.06))
		if b.has(h):
			_mark(p, 21, str(b[h]), UiKit.INK, BRASS.lightened(0.25))


## The chapel seen beyond the dial (the top of the screen is north — 6.6: the noon line looks at it): a small gable.
func _chapel_cue(base: Vector2) -> void:
	var w := 26.0
	var h := 18.0
	board.draw_rect(Rect2(base + Vector2(-w / 2, -h), Vector2(w, h)), STONE)
	board.draw_colored_polygon(PackedVector2Array([base + Vector2(-w / 2 - 4, -h), base + Vector2(0, -h - 16),
		base + Vector2(w / 2 + 4, -h)]), STONE.darkened(0.3))
	board.draw_rect(Rect2(base + Vector2(-4, -10), Vector2(8, 10)), Color(0.2, 0.15, 0.1))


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
		var sz := clampf(rr * 0.27, 16.0, 23.0)       # QA zone 5 r1 М-4: ≥ 4 mm on a 6.5″ phone (was 10 / 13)
		for k in 8:
			var a := TAU * k / 8.0 - PI / 2
			_mark(c + Vector2(cos(a), sin(a)) * rr, sz * 1.2 if k == 0 else sz,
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
				_txt(p + Vector2(-26, 24), str(i + 1), TXT - 2, UiKit.LAMP)
			prev = p
	for sid in stars:
		board.draw_circle(to.call(Array(stars[sid])), 9, Color(0.75, 0.85, 1.0))
	# the marks «star → slab» of the stars lit, large, kept when the screen opens again (QA zone 5 r1 Б-1)
	var glint0: Dictionary = _v.get("glint", {})
	for sid in input["marked"]:
		if not stars.has(sid) or not glint0.has(sid):
			continue
		var sp: Vector2 = to.call(Array(stars[sid]))
		var mp := sp + Vector2(30, -30)
		mp.x = clampf(mp.x, win.position.x + 24, win.end.x - 24)
		mp.y = clampf(mp.y, win.position.y + 24, win.end.y - 24)
		board.draw_line(sp, mp, Color(1.0, 0.86, 0.5, 0.8), 2.0)
		_mark(mp, 21, str(glint0[sid]), Color(0.2, 0.15, 0.05), Color(1.0, 0.86, 0.5))
	var cell: Array = input["cell"]
	var spot := sky.position + Vector2((int(cell[0]) + 0.5) * cw, (int(cell[1]) + 0.5) * ch)
	board.draw_circle(spot, 18, Color(1, 1, 0.8, 0.45))                                     # the reflected spot
	# the slabs on the floor below: lit by the glints of the marked stars
	var slabs: Array = _v.get("slabs", [])
	var glint: Dictionary = _v.get("glint", {})
	var lit: Array = Array(input["marked"]).map(func(s: Variant) -> String: return str(glint.get(s, "")))
	var y := minf(win.end.y + 40, board.size.y - 26)
	var step := minf(66.0, (board.size.x - 80) / maxf(slabs.size(), 1))
	for i in slabs.size():
		var p := Vector2(60 + i * step, y)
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
	# the slabs as pictures, 4 in a row (QA zone 5 r1 Н-5: on the floor they are signs, not words)
	side.add_child(_sign_grid(_slabs(), 4, func(sl: String) -> bool: return Array(input["pressed"]).has(sl),
		func(sl: String) -> void: press(sl), Vector2(128, 88)))


func _draw_chapel_slabs() -> void:
	_txt(Vector2(40, 40), Game.t("doc.chap.altar"), TXT, UiKit.LAMP)                       # the words on the altar step
	var slabs := _slabs()
	# the arc of 8 slabs inside the board (QA zone 5 r1 Н-1: the west slab was cut by the edge)
	var c := Vector2(board.size.x / 2.0, board.size.y - 40)
	var rad := minf(board.size.x / 2.0 - 60, board.size.y - 130)
	var pressed: Array = input["pressed"]
	for i in slabs.size():
		var a := PI + PI * (i + 0.5) / slabs.size()
		var p := c + Vector2(cos(a), sin(a)) * rad
		var down := pressed.has(slabs[i])
		board.draw_rect(Rect2(p - Vector2(36, 36), Vector2(72, 72)), STONE.darkened(0.35) if down else STONE)
		_mark(p, 24, str(slabs[i]), UiKit.INK, STONE.darkened(0.35) if down else STONE)
		if down:                                                   # the order pressed so far, on the slab itself
			board.draw_circle(p + Vector2(28, -28), 15, UiKit.INK)
			_txt(p + Vector2(21, -19), str(pressed.find(slabs[i]) + 1), TXT - 8, UiKit.LAMP)


# ============================================================ CHAP-04 «Памятная доска» (6.10)

func _figures() -> Array:
	var out: Array = []
	for i in int(_v.get("figures", 4)):
		out.append("f%d" % (i + 1))
	return out


## The three answers (6.10). QA zone 5 r1 М-5: everything on the screen — the figures are picked on the photograph (a tap
## shows the figure up close, «Где Тарн?» / «Где Вельд?» take the figure shown), the 16 marks are pictures, 8 in a row.
func _side_memorial() -> void:
	var zoom := str(input.get("zoom", ""))
	var row: Array = []
	for step in [["tarn", "pz.chap04.step1"], ["weld", "pz.chap04.step2"]]:
		var key := str(step[0])
		var cur := str(input.get(key, ""))
		var b := _btn("%s %s" % [Game.t(str(step[1])), cur.substr(1) if cur != "" else "—"], cur != "" and cur == zoom,
			func() -> void:
				if str(input.get("zoom", "")) != "":
					input[key] = str(input["zoom"])
					_save_progress(), 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART    # EN pass r1: the EN questions pushed the column off screen
		b.disabled = zoom == "" and not _done
		row.append(b)
	side.add_child(_row(row))
	var mt := UiKit.label(Game.t("mark.title"), TXT - 6, UiKit.FOG)
	side.add_child(UiKit.label(Game.t("pz.chap04.step3"), TXT - 4, UiKit.LAMP))    # EN pass r1: wrapped, not past the edge
	side.add_child(mt)
	var opts := Zone5Puzzles.chap04_options(_v)
	# EN pass r1: eight marks of 96 px do not fit one row of the column — two rows of four
	side.add_child(_sign_grid(opts, 4, func(m: String) -> bool: return str(input["mark"]) == m,
		func(m: String) -> void:
			input["mark"] = m
			_save_progress(), Vector2(60, 72) if opts.size() > 4 else Vector2(120, 88)))
	if str(input["mark"]) != "":
		side.add_child(_row_label(_sign_name(str(input["mark"]))))


## The plaque (its text) and the photograph «Мастерская, 1901»: the figures numbered; Tarn's signet ring with the owl in
## a circle, Veld's drawing pen (two steel cheeks and a screw) in the breast pocket, the round pencils of the hard
## level's decoys; on Veld's lapel — his mark. Right: the figure tapped, its chest and hands up close (spec 6.10; QA zone
## 5 r1 М-4 — on the photo these are a millimetre).
var _fig_rects: Array = []                 # memorial: [[Rect2, figure]] of the photo, for taps


func _draw_memorial() -> void:
	var zoom_w := minf(340.0, board.size.x * 0.38)
	var photo_w := board.size.x - zoom_w - 24
	var y := _lines(Vector2(20, 36), Game.t("doc.chap.board"), TXT - 4, UiKit.LAMP, photo_w)
	var figs := _figures()
	var w := minf((photo_w - 30) / maxf(figs.size(), 1), 90.0)
	var top := y + 16
	var ph := clampf(board.size.y - top - 6, 150.0, 250.0)
	var k := ph / 250.0
	board.draw_rect(Rect2(Vector2(14, top - 10), Vector2(w * figs.size() + 12, ph)), Color(0.45, 0.4, 0.33))
	_txt(Vector2(20, top + ph - 18), Game.t("doc.chap.photo"), TXT - 8, UiKit.INK)
	_fig_rects = []
	var zoom := str(input.get("zoom", ""))
	for i in figs.size():
		var f := str(figs[i])
		var x := 20 + i * w + w / 2
		_fig_rects.append([Rect2(Vector2(x - w / 2, top - 10), Vector2(w, ph)), f])
		if f == zoom:
			board.draw_rect(Rect2(Vector2(x - w / 2 + 2, top - 8), Vector2(w - 4, ph - 4)), UiKit.IVORY, false, 3.0)
		board.draw_circle(Vector2(x, top + 30 * k), 18 * k, Color(0.2, 0.18, 0.15))                   # the head
		board.draw_rect(Rect2(Vector2(x - 24 * k, top + 50 * k), Vector2(48 * k, 120 * k)), Color(0.18, 0.16, 0.14))
		_txt(Vector2(x - 7, top + 200 * k), f.substr(1), TXT - 4, UiKit.IVORY)
		var tag := ("T" if f == str(input.get("tarn", "")) else "") + ("V" if f == str(input.get("weld", "")) else "")
		if tag != "":                                                   # the player's own picks, marked on the photo
			board.draw_circle(Vector2(x, top + 30 * k), 20 * k, UiKit.LAMP, false, 2.0)
		_figure_details(f, Vector2(x, top), k)
	_draw_figure_zoom(zoom, Rect2(Vector2(photo_w + 12, 10), Vector2(zoom_w, board.size.y - 16)))


## The small details of a figure on the photograph (scale k of the 250 px photo).
func _figure_details(f: String, at: Vector2, k: float) -> void:
	var x := at.x
	var top := at.y
	if f == str(_v.get("tarn", "")):
		_mark(Vector2(x + 30 * k, top + 150 * k), 7 * k, "owl_circle", UiKit.IVORY, Color(0.2, 0.18, 0.15))    # the ring
	if f == str(_v.get("weld", "")):
		board.draw_line(Vector2(x - 14 * k, top + 56 * k), Vector2(x - 14 * k, top + 90 * k), Color(0.8, 0.8, 0.85), 3.0)
		board.draw_line(Vector2(x - 10 * k, top + 56 * k), Vector2(x - 10 * k, top + 90 * k), Color(0.8, 0.8, 0.85), 3.0)
		board.draw_circle(Vector2(x - 12 * k, top + 70 * k), 3 * k, Color(0.8, 0.8, 0.85))
		_mark(Vector2(x + 12 * k, top + 66 * k), 7 * k, str(_v.get("answer_mark", "")), UiKit.IVORY, Color(0.18, 0.16, 0.14))
	if Array(_v.get("pencil_decoys", [])).has(f):
		board.draw_line(Vector2(x - 12 * k, top + 56 * k), Vector2(x - 12 * k, top + 90 * k), Color(0.75, 0.6, 0.3), 5.0)


## The close-up of one figure: the chest with the lapel and the breast pocket, the right hand (spec 6.10).
func _draw_figure_zoom(f: String, r: Rect2) -> void:
	board.draw_rect(r, Color(0.3, 0.27, 0.22))
	board.draw_rect(r, BRASS_DARK, false, 2.0)
	if f == "":
		board.draw_arc(r.get_center() + Vector2(-10, -10), 40, 0, TAU, 32, UiKit.FOG, 4.0)   # a lens: tap a figure
		board.draw_line(r.get_center() + Vector2(18, 18), r.get_center() + Vector2(50, 50), UiKit.FOG, 8.0)
		return
	var coat := Color(0.18, 0.16, 0.14)
	var cx := r.get_center().x
	var chest := Rect2(Vector2(r.position.x + 30, r.position.y + 40), Vector2(r.size.x - 60, r.size.y * 0.62))
	board.draw_rect(chest, coat)
	board.draw_colored_polygon(PackedVector2Array([Vector2(cx - 30, chest.position.y), Vector2(cx + 30, chest.position.y),
		Vector2(cx, chest.position.y + 90)]), Color(0.85, 0.83, 0.78))                       # the shirt between the lapels
	_txt(Vector2(r.position.x + 12, r.position.y + 30), f.substr(1), TXT, UiKit.IVORY)
	var pocket := Vector2(cx - chest.size.x * 0.28, chest.position.y + 70)
	board.draw_rect(Rect2(pocket + Vector2(-34, 0), Vector2(68, 10)), coat.lightened(0.15))
	var lapel := Vector2(cx + chest.size.x * 0.26, chest.position.y + 50)
	if f == str(_v.get("weld", "")):
		for dx in [-9.0, 9.0]:                                         # the drawing pen: two steel cheeks and a screw
			board.draw_line(pocket + Vector2(dx, -50), pocket + Vector2(dx * 0.4, 6), Color(0.82, 0.83, 0.88), 6.0)
		board.draw_circle(pocket + Vector2(0, -26), 7, Color(0.82, 0.83, 0.88))
		_mark(lapel, 30, str(_v.get("answer_mark", "")), UiKit.IVORY, coat)                # his mark on the lapel
	if Array(_v.get("pencil_decoys", [])).has(f):
		board.draw_line(pocket + Vector2(0, -50), pocket + Vector2(0, 6), Color(0.75, 0.6, 0.3), 14.0)   # a round pencil
		board.draw_circle(pocket + Vector2(0, -50), 7, Color(0.75, 0.6, 0.3))
	var hand := Vector2(cx + chest.size.x * 0.1, chest.end.y + 40)
	board.draw_circle(hand, 34, Color(0.78, 0.64, 0.52))                                         # the right hand
	if f == str(_v.get("tarn", "")):
		_mark(hand + Vector2(30, -20), 24, "owl_circle", UiKit.IVORY, Color(0.25, 0.2, 0.12))       # the signet ring


## A tap on the photograph: that figure up close (6.10).
func _on_memorial_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	for fr in _fig_rects:
		if (fr[0] as Rect2).has_point((ev as InputEventMouseButton).position):
			input["zoom"] = str(fr[1])
			_save_progress()
			_refresh()
			return