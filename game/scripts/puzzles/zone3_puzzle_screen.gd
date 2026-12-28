class_name Zone3PuzzleScreen
extends PuzzleScreen
## Blockout screens of the zone-3 puzzles (slice-03-spec 6.1–6.10; decision 55 step 2: playable without art). One
## class, a mode per node.screen: lib_cipher, lib_shelf, stencil, portraits, volumes, scoreboard, safe_dial,
## violin_lock, cue_rack, metallophone. Left — the sources drawn by the engine from values (the «value layers» of
## spec 10.2 / slice_03.yaml value_layers: labels, plaques, canvas dates, beads, balls, marks — language-neutral
## shapes and numbers, words only where the texts have them); right — the input (steppers, toggles, lists); bottom
## right — the check. Rules and answers: Zone3Puzzles (the same as the solvers of tools/zone3_data.py).
## Tests drive it with set_answer(Zone3Puzzles.solution(...)) + check().

const BG := {"lib_cipher": "cu_lib_case12", "lib_shelf": "cu_lib_cases_n", "stencil": "cu_lib_cab11_open",
	"portraits": "cu_gal_wall", "volumes": "cu_lib_cab11_open", "scoreboard": "cu_bil_board", "safe_dial": "cu_study_safe_open",
	"violin_lock": "cu_jul_case", "cue_rack": "cu_bil_rack", "metallophone": "cu_jul_metal"}
const TITLE := {"lib_cipher": "pz3.card_back", "lib_shelf": "pz.lib01.step1", "stencil": "lib.chronicle.spine",
	"portraits": "pz.gal01.tray", "volumes": "pz.lib03.title", "scoreboard": "pz.bil01.pick", "safe_dial": "pz3.arrows",
	"violin_lock": "pz3.wheels", "cue_rack": "pz3.ring", "metallophone": "pz3.marks"}
## Pitch order of the metallophone bars (low → high): one pitch — one colour (spec 6.10).
const METAL := ["red", "yellow", "green", "blue", "white"]
const METAL_COLOR := {"red": Color(0.78, 0.2, 0.18), "yellow": Color(0.92, 0.78, 0.2), "green": Color(0.3, 0.62, 0.3),
	"blue": Color(0.25, 0.42, 0.8), "white": Color(0.95, 0.94, 0.9)}

var arg := ""                       # LIB-04: the wall of the library (hotspots.yaml puzzle_arg N / E / S / W)
var mode := ""
var input: Dictionary = {}          # the current input of the mode (saved in puzzle_progress)
var board: Control                  # the sources
var side: VBoxContainer             # the input
var title_label: Label
var _font: Font
var _lists: Dictionary = {}         # mode widgets to refresh: name → Control
var _selected := ""                 # portraits: the plaque in hand


func _build() -> void:
	mode = str(node().get("screen", ""))
	_font = ThemeDB.fallback_font
	add_child(UiKit.dim_layer(0.9))
	var bg := TextureRect.new()
	UiKit.full_rect(bg)
	bg.texture = Game.data.texture("cu", str(BG.get(mode, "")))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.35, 0.35, 0.35)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	title_label = UiKit.label(Game.t(str(TITLE.get(mode, ""))), UiKit.FONT_SUB, UiKit.LAMP)
	title_label.anchor_right = 1.0
	title_label.offset_left = 260; title_label.offset_right = -260; title_label.offset_top = 18; title_label.offset_bottom = 80
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_label)
	board = Control.new()
	board.anchor_right = 0.6; board.anchor_bottom = 1.0
	board.offset_left = 24; board.offset_top = 96; board.offset_bottom = -36 - UiKit.BIG_TAP   # clear of «Назад»
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	add_child(board)
	# the input column (QA zone 3 r1 Р2): everything fits a 2340×1080 phone without scrolling — 506 px of the 738 of
	# the canvas between the title and the bottom row of buttons; the scroll stays only as a safety net
	var scroll := TouchScroll.new()
	scroll.anchor_left = 0.62; scroll.anchor_right = 1.0; scroll.anchor_bottom = 1.0
	scroll.offset_right = -24; scroll.offset_top = 88; scroll.offset_bottom = -32 - UiKit.BIG_TAP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.visible = not (mode in ["lib_cipher", "volumes"])
	add_child(scroll)
	_lists["scroll"] = scroll
	side = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 6)
	scroll.add_child(side)
	var saved: Variant = Game.state.puzzle_progress.get(pz)
	input = (saved as Dictionary).duplicate(true) if typeof(saved) == TYPE_DICTIONARY and not saved.is_empty() else _fresh()
	if mode == "lib_cipher" and int(input.get("case", 0)) != 0 and not lib_cases().has(int(input["case"])):
		input["case"] = 0                       # QA r2 Н-р2-2: another wall tapped — its bookcases, not the last shelf seen
		input["shelf"] = 0
		input["book"] = 0
	if mode == "lib_cipher" and lib_cases().size() == 1 and int(input.get("case", 0)) == 0:
		input["case"] = lib_cases()[0]          # bookcase 12 stands alone: it is open at once
	call("_build_" + mode)
	if mode == "metallophone":
		var again := add_action_button(Game.t("pz3.reset"), 320)       # start the phrase again (no check)
		again.pressed.connect(func() -> void:
			if not locked() and not _done:
				input["played"] = []
				_refresh())
	elif not (mode in ["volumes", "lib_cipher"]):   # the volumes check themselves (6.5); a book checks on the tap (6.1)
		var act := add_action_button(Game.t(_action_key()), 320)
		act.pressed.connect(check)
	_refresh()


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = input.duplicate(true)


## «Уверенность ●●●○○» (LIB-01, BIL-01 on normal / hard) in the top-right corner beside the title, not over the first
## row of the input column (QA zone 3 r1 Р2).
func _build_confidence() -> void:
	super._build_confidence()
	if _conf_label != null:
		_conf_label.offset_left = -330
		_conf_label.offset_top = 24
		_conf_label.offset_bottom = 62


func _action_key() -> String:
	return {"lib_cipher": "pz3.take_book", "lib_shelf": "pz.lib01.write", "stencil": "pz.lib02.press",
		"portraits": "pz.gal01.fix", "scoreboard": "pz.bil01.check", "safe_dial": "pz.study04.open",
		"violin_lock": "pz.jul01.open", "cue_rack": "pz.bil02.check"}.get(mode, "pz.solved_generic")


func _fresh() -> Dictionary:
	match mode:
		"lib_cipher":
			return {"case": 0, "shelf": 0, "book": 0}
		"lib_shelf":
			return {"number": 0, "entry": ""}
		"stencil":
			return {"spine": 1, "top": 1, "face": "front"}
		"portraits":
			return {"placed": {}}
		"volumes":
			return {"seq": []}
		"scoreboard":
			return {"pocketed": 0, "picked": [], "other_end": false}
		"safe_dial":
			var steps: Array = []
			for _a in _v.get("arrows", []):
				steps.append(["R", 0])
			return {"steps": steps}
		"violin_lock":
			var d: Array = []
			for i in int(_v.get("wheels", 3)):
				d.append(0)
			return {"digits": d}
		"cue_rack":
			return {"rot": [0, 0, 0]}
		"metallophone":
			return {"played": []}
	return {}


# ------------------------------------------------------------ input helpers

## A row «label ‹ value ›» changing input[key] within lo…hi (step; big — a second pair ««» »» by big). A short label
## (≤ 9 letters: «Шкаф», «Кольцо 1») stands in the row with a fixed width, a longer one on its own line above it, never
## wrapped letter by letter (QA zone 3 r1 Р2).
func _stepper(text: String, key: String, lo: int, hi: int, big: int = 0, getter: Callable = Callable(), setter: Callable = Callable()) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var inline := text != "" and text.length() <= 9 and big == 0   # EN-3: with « » the label goes above (the row fits the column)
	if inline:
		var l := UiKit.label(text, UiKit.FONT_UI - 6, UiKit.IVORY)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size.x = 150
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(l)
	var val := UiKit.label("", UiKit.FONT_UI, UiKit.LAMP)
	val.custom_minimum_size.x = 84
	val.autowrap_mode = TextServer.AUTOWRAP_OFF
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var get_v := getter if getter.is_valid() else func() -> int: return int(input[key])
	var set_v := setter if setter.is_valid() else func(x: int) -> void: input[key] = x
	var steps: Array = [-1, 1] if big == 0 else [-big, -1, 1, big]
	for st in steps:
		var b := UiKit.button(("‹" if st < 0 else "›") if absi(st) == 1 else ("«" if st < 0 else "»"), 72)
		b.pressed.connect(func() -> void:
			if locked() or _done:
				return
			var x: int = get_v.call() + st
			if x < lo:
				x = hi if absi(st) == 1 else lo
			elif x > hi:
				x = lo if absi(st) == 1 else hi
			set_v.call(x)
			_refresh())
		if st > 0 and val.get_parent() == null:
			row.add_child(val)
		row.add_child(b)
	_lists["val:" + text + key] = val
	val.set_meta("get", get_v)
	if text == "" or inline:
		return row
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var lab := UiKit.label(text, UiKit.FONT_UI - 6, UiKit.IVORY)
	lab.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(lab)
	box.add_child(row)
	return box


func _refresh() -> void:
	for k in _lists:
		var c: Control = _lists[k]
		if k.begins_with("val:") and c.has_meta("get"):
			(c as Label).text = _fmt_val(k, int((c.get_meta("get") as Callable).call()))
	if has_method("_refresh_" + mode):
		call("_refresh_" + mode)
	if board:
		board.queue_redraw()


func _fmt_val(key: String, x: int) -> String:
	if key.ends_with("number") or key.ends_with("pocketed") or key.contains("safe"):
		return "%02d" % x
	return str(x)


func _txt(ci: CanvasItem, pos: Vector2, s: String, size: int = 22, col: Color = UiKit.IVORY) -> void:
	ci.draw_string(_font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## A small one-hand clock (the card back of LIB-04, the hall dial legend).
func _clock(c: Vector2, r: float, hour: int, col: Color = UiKit.INK) -> void:
	board.draw_circle(c, r, UiKit.IVORY)
	board.draw_arc(c, r, 0, TAU, 32, col, 2.0)
	var a := TAU * hour / 12.0 - PI / 2
	board.draw_line(c, c + Vector2(cos(a), sin(a)) * r * 0.8, col, 3.0)


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"lib_cipher":
			res = Zone3Puzzles.lib04_check(_v, int(input["case"]), int(input["shelf"]), int(input["book"]))
		"lib_shelf":
			res = Zone3Puzzles.lib01_check(_v, "%02d" % int(input["number"]), str(input["entry"]))
		"stencil":
			res = Zone3Puzzles.lib02_check(_v, int(input["spine"]), int(input["top"]), str(input["face"]))
		"portraits":
			res = Zone3Puzzles.gal01_check(_v, input["placed"])
		"volumes":
			res = Zone3Puzzles.lib03_check(_v, input["seq"])
		"scoreboard":
			res = Zone3Puzzles.bil01_check(_v, int(input["pocketed"]), input["picked"])
		"safe_dial":
			res = Zone3Puzzles.study04_check(_v, Game.data.values("PZ-BIL-01", level()).get("code", []), input["steps"])
		"violin_lock":
			res = Zone3Puzzles.jul01_check(_v, "".join(Array(input["digits"]).map(func(x: Variant) -> String: return str(int(x)))))
		"cue_rack":
			res = Zone3Puzzles.bil02_check(_v, input["rot"])
		"metallophone":
			res = Zone3Puzzles.jul02_check(_v, input["played"])
	if res["ok"]:
		_solved_title()
		finish("pz.solved" if mode in ["safe_dial", "violin_lock", "cue_rack", "lib_cipher"] else "pz.solved_generic")
		return
	_wrong(res)


func _solved_title() -> void:
	if mode == "stencil":
		title_label.text = Game.t("pz.lib02.done")
	elif mode == "scoreboard":
		title_label.text = Game.t("pz.bil01.done")


## A wrong check: the feedback of the rule; the mechanisms pause (3 → 6 → 10 s), some put the input back (spec 6.x).
func _wrong(res: Dictionary) -> void:
	fb_params = {}
	if res["params"].has("part_key"):
		fb_params["part"] = Game.t(str(res["params"]["part_key"]))
	wrong(str(res["rule"]))
	match mode:
		"lib_cipher", "stencil", "cue_rack":
			lock_pause()
		"portraits":
			var placed: Dictionary = input["placed"]
			if level() == "easy":
				for f in res.get("wrong", []):
					placed.erase(f)
			else:
				placed.clear()              # N / H: every plaque not fixed falls back into the box
			lock_pause()
		"volumes", "metallophone":
			input[{"volumes": "seq", "metallophone": "played"}[mode]] = []
			lock_pause()
		"safe_dial", "violin_lock":
			if AntiBrute.wrong_resets_input(Game.data, level()):
				input = _fresh()
			lock_pause()
	_save_progress()
	_refresh()


## «Уверенность» at zero (LIB-01, BIL-01 on normal / hard): both steps start again.
func _on_confidence_reset() -> void:
	input = _fresh()
	_refresh()


## Tests / smoke: the whole input in the form of Zone3Puzzles.solution().
func set_answer(ans: Variant) -> void:
	match mode:
		"lib_cipher":
			input = {"case": ans[0], "shelf": ans[1], "book": ans[2]}
		"lib_shelf":
			input = {"number": int(ans[0]), "entry": str(ans[1])}
		"stencil":
			input = {"spine": ans[0], "top": ans[1], "face": ans[2]}
		"portraits":
			input = {"placed": Dictionary(ans).duplicate()}
		"volumes":
			input = {"seq": []}
			for p in ans:
				pull(int(p))
				if _done:
					return
			return
		"scoreboard":
			input = {"pocketed": ans[0], "picked": Array(ans[1]).duplicate(), "other_end": false}
		"safe_dial":
			input = {"steps": Array(ans).duplicate(true)}
		"violin_lock":
			var d: Array = []
			for ch in str(ans):
				d.append(int(ch))
			input = {"digits": d}
		"cue_rack":
			input = {"rot": Array(ans).duplicate()}
		"metallophone":
			input = {"played": []}
			for c in ans:
				strike(str(c))
				if _done:
					return
			return
	_refresh()


# ============================================================ LIB-04 «Оборот карточки» (6.1)
# QA zone 3 r1 Р4 (director): as in spec 6.1 — open a bookcase of the wall (its brass plate), a shelf, tap the book.
# The labels on the spines are «шкаф.полка.номер»; hard: the right book's label has faded (its neighbours read) and
# faded labels are scattered over every bookcase; easy: Tarn's «Сова в круге» on the right spine. The card back is on
# the left (from the bag); the legend of the dial is not here — it is in the world and the notebook.

const LIB_WALLS := {"N": [1, 2, 3, 4], "E": [5, 6, 7], "S": [8, 9, 10, 11], "W": [12]}   # hotspots.yaml puzzle_arg
const BRASS := Color(0.69, 0.54, 0.24)


func _build_lib_cipher() -> void:
	board.anchor_right = 0.28                  # decision 92: the stage wider — 11 spines of 96 px side by side
	var stage := Control.new()
	stage.anchor_left = 0.29; stage.anchor_right = 1.0; stage.anchor_bottom = 1.0
	stage.offset_right = -24; stage.offset_top = 96; stage.offset_bottom = -36 - UiKit.BIG_TAP   # the bottom row stays free
	add_child(stage)
	_lists["lib"] = stage
	stage.resized.connect(_refresh)


## The bookcases of the wall the player came from (any wall: all twelve).
func lib_cases() -> Array:
	if LIB_WALLS.has(arg):
		return LIB_WALLS[arg]
	var out: Array = []
	for i in int(_v.get("library", {}).get("cabinets", 12)):
		out.append(i + 1)
	return out


## The label on a spine as the player reads it ("" — faded).
func lib_label(c: int, s: int, b: int) -> String:
	var ans := str(_v.get("answer", ""))
	var p := ans.split(".")
	var tc := int(p[0]) if p.size() == 3 else -1
	var ts := int(p[1]) if p.size() == 3 else -1
	var tb := int(p[2]) if p.size() == 3 else -1
	if bool(_v.get("target_label_faded", false)):
		if c == tc and s == ts and b == tb:
			return ""
		var neighbour := c == tc and s == ts and absi(b - tb) == 1
		if not neighbour and (c * 31 + s * 7 + b * 13) % 9 == 0:
			return ""                                   # faded labels all over the library (spec 6.1, hard)
	return "%d.%d.%02d" % [c, s, b]


func _refresh_lib_cipher() -> void:
	var stage: Control = _lists["lib"]
	for ch in stage.get_children():
		stage.remove_child(ch)
		ch.queue_free()
	var sz := stage.size if stage.size.x > 10.0 else Vector2(1000, 600)
	var lib: Dictionary = _v.get("library", {})
	var c := int(input["case"])
	var s := int(input["shelf"])
	if c == 0:
		# the wall: its bookcases, each with its brass number plate
		var cases := lib_cases()
		# decision 92: a plate ≥ 96 px wide — the twelve of the whole wall in two rows (in their order)
		var per := cases.size()
		if (sz.x - 16.0 * (per - 1)) / per < UiKit.TAP:
			per = int(ceil(cases.size() / 2.0))
		var rows := int(ceil(cases.size() / float(per)))
		var row := GridContainer.new()
		row.columns = per
		row.add_theme_constant_override("h_separation", 16)
		row.add_theme_constant_override("v_separation", 16)
		row.size = sz
		stage.add_child(row)
		var w := minf(240.0, (sz.x - 16.0 * (per - 1)) / per)
		var h := (sz.y - 16.0 * (rows - 1)) / rows
		row.position.x = (sz.x - (w * per + 16.0 * (per - 1))) * 0.5
		for n in cases:
			var b := _lib_button(str(n), Vector2(w, h), UiKit.FONT_TITLE)
			b.set_meta("case", n)
			b.pressed.connect(func() -> void:
				if not locked() and not _done:
					input["case"] = n
					input["shelf"] = 0
					_save_progress()
					_refresh())
			row.add_child(b)
		return
	var plate := _lib_plate(str(c))
	stage.add_child(plate)
	if s == 0:
		# the bookcase open: its seven shelves, top to bottom — decision 92: a shelf ≥ 96 px high, so in two numbered
		# columns (1–4 on the left, 5–7 on the right) when one column would be lower
		var n := int(lib.get("shelves", 7))
		var ncol := 1 if (sz.y - 70 - 6.0 * (n - 1)) / n >= UiKit.TAP else 2
		var per := int(ceil(n / float(ncol)))
		var h := (sz.y - 70 - 6.0 * (per - 1)) / per
		var cw := (sz.x - 16.0 * (ncol - 1)) / ncol
		var cols: Array = []
		for ci in ncol:
			var col := VBoxContainer.new()
			col.add_theme_constant_override("separation", 6)
			col.position = Vector2(ci * (cw + 16.0), 70)
			col.size = Vector2(cw, sz.y - 70)
			stage.add_child(col)
			cols.append(col)
		for k in n:
			var col: VBoxContainer = cols[k / per]
			var b := _lib_button("", Vector2(cw, h), UiKit.FONT_UI)
			b.set_meta("shelf", k + 1)
			b.draw.connect(func() -> void: _draw_shelf_row(b))
			b.pressed.connect(func() -> void:
				if not locked() and not _done:
					input["shelf"] = k + 1
					_save_progress()
					_refresh())
			col.add_child(b)
		return
	# the shelf: its books, every spine with its label (tap — pull it)
	# decision 92: a spine ≥ 96 px wide — the shelf in two rows of 11, left to right, the second row going on
	var nb := int(lib.get("books_per_shelf", 22))
	var per := nb
	if (sz.x - 3.0 * (per - 1)) / per < UiKit.TAP:
		per = int(ceil(nb / 2.0))
	var nrows := int(ceil(nb / float(per)))
	var row2 := GridContainer.new()
	row2.columns = per
	row2.add_theme_constant_override("h_separation", 3)
	row2.add_theme_constant_override("v_separation", 8)
	row2.anchor_right = 1.0; row2.anchor_bottom = 1.0; row2.offset_top = 70   # follows the stage, not a stale size
	stage.add_child(row2)
	var bw := (sz.x - 3.0 * (per - 1)) / per
	for k in nb:
		var lab := lib_label(c, s, k + 1)
		var txt := "\n".join(lab.split(".")) if lab != "" else "··\n··\n··"
		var target := "%d.%d.%02d" % [c, s, k + 1] == str(_v.get("answer", ""))
		if target and bool(_v.get("lever_mark", false)):
			txt = "◎\n" + txt
		var b := _lib_button(txt, Vector2(bw, (sz.y - 70 - 8.0 * (nrows - 1)) / nrows), UiKit.FONT_UI - 12)
		b.clip_text = true                     # 22 spines must fit the stage width (QA r1 re-check: the last one ran off)
		b.custom_minimum_size.x = UiKit.TAP
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for side in [SIDE_LEFT, SIDE_RIGHT]:
			for st in ["normal", "hover", "pressed"]:
				(b.get_theme_stylebox(st) as StyleBoxFlat).set_content_margin(side, 0)
		b.set_meta("book", k + 1)
		if lab == "":
			b.modulate = Color(0.75, 0.72, 0.66)
		b.pressed.connect(func() -> void:
			if not locked() and not _done:
				input["book"] = k + 1
				check())
		row2.add_child(b)


func _lib_button(text: String, sz: Vector2, font: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = sz
	b.size = sz
	b.add_theme_font_size_override("font_size", font)
	b.add_theme_color_override("font_color", UiKit.IVORY)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.32, 0.2, 0.14)
	sb.border_color = Color(0.18, 0.11, 0.08)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	b.add_theme_stylebox_override("normal", sb)
	var sh := sb.duplicate() as StyleBoxFlat
	sh.bg_color = Color(0.42, 0.28, 0.18)
	b.add_theme_stylebox_override("hover", sh)
	b.add_theme_stylebox_override("pressed", sh)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.clip_text = true
	return b


## The brass number plate of the open bookcase (as on its cornice).
func _lib_plate(n: String) -> Control:
	var l := UiKit.label(n, UiKit.FONT_TITLE - 12, UiKit.INK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	var sb := StyleBoxFlat.new()
	sb.bg_color = BRASS
	sb.set_corner_radius_all(4)
	l.add_theme_stylebox_override("normal", sb)
	l.size = Vector2(140, 58)
	l.position = Vector2(0, 0)
	return l


## A shelf seen from the open bookcase: a row of spines, no labels (they read when the shelf is opened).
func _draw_shelf_row(b: Button) -> void:
	var r := Rect2(Vector2.ZERO, b.size).grow(-6)
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + int(b.get_meta("shelf")) * 13 + int(input["case"])
	# the shelf's number on its edge (decision 92: the shelves may stand in two columns — count them by the number)
	b.draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 4, r.get_center().y + 12), str(b.get_meta("shelf")),
		HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.FONT_UI, BRASS)
	var x := r.position.x + 40
	var pal := [Color("#5A2E26"), Color("#3E4A36"), Color("#2E3442"), Color("#6B5440"), Color("#4A3A2C")]
	while x < r.end.x - 8:
		var w := rng.randf_range(14, 24)
		var h := r.size.y * rng.randf_range(0.7, 1.0)
		b.draw_rect(Rect2(x, r.end.y - h, w - 2, h), pal[rng.randi() % pal.size()])
		x += w


func _draw_lib_cipher() -> void:
	# the back of the clock card: the groups one under another; easy / normal — a pictogram before each group
	# (bookcase, shelf, book), hard — none
	var groups: Array = _v.get("card_back", [])
	board.draw_rect(Rect2(0, 0, board.size.x, 70 + groups.size() * 110), Color(0.93, 0.89, 0.8, 0.95))
	_txt(board, Vector2(16, 44), Game.t("pz3.card_back"), 26, UiKit.INK)
	for gi in groups.size():
		var y := 70.0 + gi * 110 + 55
		var x := 16.0
		if bool(_v.get("group_icons", false)) and gi < 3:
			_lib_icon(gi, Vector2(x + 30, y))
			x += 76
		for h in groups[gi]:
			_clock(Vector2(x + 40, y), 36, int(h))
			x += 90


## Pictograms of the card (easy / normal): 0 — a bookcase, 1 — a shelf with books, 2 — one book.
func _lib_icon(kind: int, c: Vector2) -> void:
	var ink := UiKit.INK
	match kind:
		0:
			board.draw_rect(Rect2(c + Vector2(-22, -34), Vector2(44, 68)), ink, false, 3.0)
			for k in 3:
				board.draw_line(c + Vector2(-22, -14 + k * 16), c + Vector2(22, -14 + k * 16), ink, 2.0)
		1:
			board.draw_line(c + Vector2(-26, 18), c + Vector2(26, 18), ink, 4.0)
			for k in 5:
				board.draw_rect(Rect2(c + Vector2(-24 + k * 10, -10), Vector2(7, 28)), ink)
		2:
			board.draw_rect(Rect2(c + Vector2(-9, -30), Vector2(18, 60)), ink, false, 3.0)
			board.draw_line(c + Vector2(-9, -16), c + Vector2(9, -16), ink, 2.0)


## Android Back / «Назад» on the library screen: the shelf → the bookcase → the wall → close.
func on_back() -> bool:
	if mode == "lib_cipher" and not _done:
		if int(input["shelf"]) > 0:
			input["shelf"] = 0
			_refresh()
			return true
		if int(input["case"]) > 0 and lib_cases().size() > 1:
			input["case"] = 0
			_refresh()
			return true
	return super.on_back()


# ============================================================ LIB-01 «Пустое место на полке» (6.2)

func _build_lib_shelf() -> void:
	# the number (the title asks «Какого тома нет?»), then the loan book, three rows a page (QA r1 Р2: no scrolling)
	side.add_child(_stepper("", "number", 0, 99, 10))
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	var q := UiKit.label(Game.t("pz.lib01.step2"), UiKit.FONT_UI - 6, UiKit.LAMP)
	q.autowrap_mode = TextServer.AUTOWRAP_OFF
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nav.add_child(q)
	var pages := maxi(1, ceili(Array(_v.get("loan_entries", [])).size() / float(LOAN_PER_PAGE)))
	var prev := UiKit.button("‹", 72)
	var page := UiKit.label("", UiKit.FONT_UI - 6, UiKit.FOG)
	page.custom_minimum_size.x = 76
	page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var next := UiKit.button("›", 72)
	prev.pressed.connect(func() -> void:
		input["page"] = (int(input.get("page", 0)) + pages - 1) % pages
		_refresh())
	next.pressed.connect(func() -> void:
		input["page"] = (int(input.get("page", 0)) + 1) % pages
		_refresh())
	nav.add_child(prev)
	nav.add_child(page)
	nav.add_child(next)
	side.add_child(nav)
	_lists["page"] = page
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	side.add_child(list)
	_lists["entries"] = list
	for e in _v.get("loan_entries", []):
		var b := UiKit.button(Game.t("doc.lib.loanbook.row", {"label": str(e["label"]), "title": Game.t(str(e["title_key"])),
			"date": str(e["date"]), "who": Game.t("who." + str(e["who"])), "returned": "✓" if bool(e["returned"]) else "—"}))
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y = UiKit.TAP
		b.set_meta("entry", str(e["id"]))
		b.pressed.connect(func() -> void:
			if not locked() and not _done:
				input["entry"] = str(e["id"])
				_refresh())
		list.add_child(b)


const LOAN_PER_PAGE := 3


func _refresh_lib_shelf() -> void:
	var kids := (_lists["entries"] as Control).get_children()
	var pages := maxi(1, ceili(kids.size() / float(LOAN_PER_PAGE)))
	var pg := clampi(int(input.get("page", 0)), 0, pages - 1)
	(_lists["page"] as Label).text = "%d/%d" % [pg + 1, pages]
	for i in kids.size():
		var b := kids[i] as Button
		b.visible = i / LOAN_PER_PAGE == pg
		b.button_pressed = str(b.get_meta("entry")) == str(input["entry"])


func _draw_lib_shelf() -> void:
	_txt(board, Vector2(0, 26), Game.t("pz3.shelf_row") + " · " + Game.t("lib.section.estate") + " · " + str(_v.get("section", "")), 22, UiKit.LAMP)
	var n := int(_v.get("books", 22))
	var sec := str(_v.get("section", ""))
	for i in n:
		var num := "%02d" % (i + 1)
		var r := Rect2(Vector2((i % 11) * 82, 50 + (i / 11) * 230), Vector2(74, 210))
		if Array(_v.get("absent", [])).has(num):
			board.draw_rect(r, Color(0.55, 0.5, 0.42, 0.35))                     # the clean trace in the dust
			if Array(_v.get("placeholders", [])).has(num):
				board.draw_rect(r.grow(-8), Color(0.45, 0.3, 0.18))
				_txt_up(r, Game.t("pz3.standin"), UiKit.IVORY)
				_txt(board, r.position + Vector2(5, 200), sec + "." + num, 18, UiKit.LAMP)
			elif Array(_v.get("on_desk", [])).has(num):
				_txt_up(r, Game.t("pz3.on_desk"), UiKit.IVORY)
				_txt(board, r.position + Vector2(5, 200), sec + "." + num, 18, UiKit.LAMP)
			continue
		board.draw_rect(r, Color(0.35, 0.18, 0.14))
		_txt(board, r.position + Vector2(5, 200), sec + "." + num, 18, UiKit.LAMP)


## A note written up the spine (QA r1: «заместитель» / «на столе выдачи» do not fit across a 74 px spine).
func _txt_up(r: Rect2, s: String, col: Color) -> void:
	var fs := 20
	while fs > 12 and _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.y - 50:
		fs -= 1
	board.draw_set_transform(r.position + Vector2(r.size.x * 0.5 + fs * 0.35, r.size.y - 40), -PI / 2)
	board.draw_string(_font, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	board.draw_set_transform(Vector2.ZERO)


# ============================================================ LIB-02 «Трафарет из часов» (6.3)

func _build_stencil() -> void:
	var spines: Array = _v.get("spines", [])
	side.add_child(_stepper(Game.t("pz3.spine"), "spine", 1, spines.size(), 5))
	side.add_child(_stepper(Game.t("pz3.cell"), "top", 1, 8))
	# QA r1 Р7: no «side 1 / side 2» caption — which side faces Clara reads only by the card's dot (top / bottom)
	var flip := UiKit.button(Game.t("pz.lib02.flip"))
	flip.pressed.connect(func() -> void:
		if not locked() and not _done:
			input["face"] = "back" if str(input["face"]) == "front" else "front"
			_refresh())
	side.add_child(flip)


func _draw_stencil() -> void:
	var spines: Array = _v.get("spines", [])
	var w := minf(42.0, board.size.x / maxf(1, spines.size()))
	var h := minf(44.0, (board.size.y - 70) / 12.0)
	var y0 := 22.0                                  # room above the cells for the card's top margin (the dot)
	for si in spines.size():
		var x := si * w
		board.draw_rect(Rect2(x + 2, y0, w - 4, h * 12 + 8), Color(0.3, 0.2, 0.15))
		_txt(board, Vector2(x + 6, y0 + h * 12 + 40), str(si + 1), 18, UiKit.FOG)
		for ci in Array(spines[si]).size():
			var c := Vector2(x + w / 2, y0 + 4 + h * ci + h / 2)
			var s := str(spines[si][ci])
			if s == "rosette":
				board.draw_arc(c, h * 0.26, 0, TAU, 12, Color(0.75, 0.62, 0.35), 2.0)
			else:
				SignDraw.draw(board, s, c, minf(w * 0.5, h * 0.5), Color(0.9, 0.78, 0.45))    # ≥ 28 px on the phone (Н3)
	# the card: five slots over cells top…top+4 of the chosen spine, inside the spine's own column; its margins carry
	# the dot (easy: the owl) and the pierced «Сова в круге»: above the top slot when the front faces Clara, below the
	# bottom slot when turned over — on every level, both sides (the outline is cut through)
	var sx := (int(input["spine"]) - 1) * w
	var top := int(input["top"]) - 1
	var card := Rect2(sx + 1, y0 + 4 + h * top - 20, w - 2, h * 5 + 40)
	board.draw_rect(card, Color(0.95, 0.92, 0.82, 0.9), false, 4.0)
	var front := str(input["face"]) == "front"
	var my := card.position.y + 10 if front else card.end.y - 10
	var dc := Vector2(sx + w * 0.3, my)
	if str(_v.get("check_mark", "")) == "owl_picture":
		SignDraw.draw(board, "owl", dc, 9, UiKit.LAMP)
	else:
		board.draw_circle(dc, 5, UiKit.LAMP)
	board.draw_arc(Vector2(sx + w * 0.72, my), 6, 0, TAU, 16, UiKit.LAMP, 2.0)      # «Сова в круге», cut through


# ============================================================ GAL-01 «Чей портрет?» (6.4)

func _frame_ids() -> Array:
	var f: Array = _v.get("frames", {}).keys()
	f.sort()
	return f


func _build_portraits() -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.offset_left = 24; grid.offset_top = 96
	add_child(grid)
	_lists["frames"] = grid
	for f in _frame_ids():
		var b := UiKit.button("", 220)
		b.custom_minimum_size = Vector2(222, 238)        # two rows end above «Назад» (decision 92 check)
		b.clip_text = true
		b.set_meta("frame", f)
		b.pressed.connect(func() -> void: _tap_frame(str(f)))
		b.draw.connect(func() -> void: _draw_frame(b, str(f)))
		grid.add_child(b)
	# the box of nameplates: two columns, the full name and the years on each (QA r1 Р1, Р2)
	var tray := GridContainer.new()
	tray.columns = 2
	tray.add_theme_constant_override("h_separation", 6)
	tray.add_theme_constant_override("v_separation", 6)
	side.add_child(tray)
	_lists["tray"] = tray


## A portrait on the blockout (QA zone 3 r1 Р1): the sitter's sex and age read from the picture itself — the head and
## shoulders of a man (short hair, broad coat) or a woman (long hair, a gown's neckline), dark hair young, grey hair
## older; the date painted in the corner of the canvas (value layer canvas_dates); the dress detail of the volumes
## (sil.*) under it; at the bottom the plaque fixed on the frame.
func _draw_frame(b: Button, f: String) -> void:
	var fr: Dictionary = _v["frames"][f]
	var r := Rect2(Vector2.ZERO, b.size)
	var canvas := Rect2(r.position + Vector2(12, 10), Vector2(r.size.x - 24, r.size.y - 74))
	b.draw_rect(canvas, Color(0.24, 0.2, 0.16))
	var man := str(fr["sex"]) == "m"
	var young := str(fr["band"]) == "young"
	var hair := Color(0.2, 0.13, 0.08) if young else Color(0.8, 0.8, 0.78)
	var skin := Color(0.86, 0.74, 0.62)
	var c := canvas.get_center() + Vector2(0, 6)
	var hr := canvas.size.y * 0.16
	if man:
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-hr * 2.3, canvas.end.y - c.y), c + Vector2(-hr * 1.9, hr * 1.25),
			c + Vector2(hr * 1.9, hr * 1.25), c + Vector2(hr * 2.3, canvas.end.y - c.y)]), Color(0.12, 0.14, 0.2))
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-hr * 0.5, hr * 1.1), c + Vector2(0, hr * 2.0), c + Vector2(hr * 0.5, hr * 1.1)]),
			Color(0.92, 0.9, 0.85))                                                  # the shirt in the coat's V
		b.draw_circle(c, hr, skin)
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-hr * 1.05, -hr * 0.1), c + Vector2(-hr * 0.9, -hr * 0.85),
			c + Vector2(0, -hr * 1.15), c + Vector2(hr * 0.9, -hr * 0.85), c + Vector2(hr * 1.05, -hr * 0.1),
			c + Vector2(hr * 0.7, -hr * 0.55), c + Vector2(-hr * 0.7, -hr * 0.55)]), hair)   # short hair
	else:
		b.draw_rect(Rect2(c + Vector2(-hr * 1.25, -hr * 0.6), Vector2(hr * 2.5, hr * 2.3)), hair)   # long hair behind
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-hr * 1.9, canvas.end.y - c.y), c + Vector2(-hr * 1.4, hr * 1.35),
			c + Vector2(hr * 1.4, hr * 1.35), c + Vector2(hr * 1.9, canvas.end.y - c.y)]), Color(0.45, 0.16, 0.2))
		b.draw_arc(c + Vector2(0, hr * 1.3), hr * 0.7, 0, PI, 16, skin, hr * 0.35)                  # the gown's neckline
		b.draw_circle(c, hr * 0.92, skin)
		b.draw_arc(c, hr * 0.98, PI * 1.05, PI * 1.95, 20, hair, hr * 0.42)                         # hair over the brow
	if not young:
		for k in 2:                                                                                     # lines of age
			b.draw_line(c + Vector2(-hr * 0.4, -hr * 0.45 + k * 9), c + Vector2(hr * 0.4, -hr * 0.45 + k * 9), Color(0.6, 0.48, 0.4), 2.0)
	_txt_on(b, canvas.position + Vector2(8, 26), str(int(fr["date"])), 22, Color(0.85, 0.72, 0.45))   # the canvas date
	_txt_on(b, canvas.end + Vector2(-44, -8), f, 18, Color(0.6, 0.55, 0.48))
	var who := Zone3Puzzles.gal01_answer(_v, f)
	var anc: Dictionary = _v.get("ancestors", {})
	if who != "":
		_txt_on(b, Vector2(12, canvas.end.y + 22), Game.t("sil." + str(anc[who].get("silhouette", ""))), 15, UiKit.FOG, r.size.x - 24)
	var placed: Dictionary = input["placed"]
	var plq := who if Array(_v.get("in_place", [])).has(f) else str(placed.get(f, ""))
	b.draw_rect(Rect2(Vector2(20, r.size.y - 36), Vector2(r.size.x - 40, 30)), BRASS if plq != "" else Color(0.15, 0.12, 0.1))
	if plq != "":
		_txt_on(b, Vector2(24, r.size.y - 14), _plaque_text(plq).replace("\n", " "), 15, UiKit.INK, r.size.x - 48)


func _txt_on(ci: CanvasItem, pos: Vector2, s: String, size: int, col: Color, width: float = -1.0) -> void:
	var fs := size
	if width > 0.0:
		var tw := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if tw > width:
			fs = maxi(10, int(fs * width / tw))
	ci.draw_string(_font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, width, fs, col)


## A tap on a frame: puts the plaque in hand there, or takes its plaque back to the box. Easy checks every plaque.
func _tap_frame(f: String) -> void:
	if locked() or _done or Array(_v.get("in_place", [])).has(f):
		return
	var placed: Dictionary = input["placed"]
	if _selected == "":
		placed.erase(f)
	else:
		place(f, _selected)
		return
	_refresh()


func place(f: String, plaque: String) -> void:
	var placed: Dictionary = input["placed"]
	for k in placed.keys():
		if placed[k] == plaque:
			placed.erase(k)
	placed[f] = plaque
	_selected = ""
	if level() == "easy":
		var r := Zone3Puzzles.gal01_fit(_v, f, plaque)
		if r != "":
			_wrong({"ok": false, "rule": r, "params": {}, "wrong": [f]})
			return
		if Zone3Puzzles.gal01_check(_v, placed)["ok"]:
			check()
			return
	_refresh()


func _plaque_text(id: String) -> String:
	var p := Zone3Puzzles.gal01_plaque(_v, id)
	return Game.t("gal.plaque", {"name": Game.t("gal.name." + id), "born": str(int(p.get("born", 0))), "died": str(int(p.get("died", 0)))})


func _refresh_portraits() -> void:
	var placed: Dictionary = input["placed"]
	for b in (_lists["frames"] as Control).get_children():
		(b as Button).queue_redraw()
	var tray: Control = _lists["tray"]
	for c in tray.get_children():
		tray.remove_child(c)
		c.queue_free()
	for id in Zone3Puzzles.gal01_tray(_v):
		if placed.values().has(id):
			continue
		var b := UiKit.button(_plaque_text(id), 256)
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)
		b.custom_minimum_size = Vector2(256, UiKit.TAP)      # EN pass r1: two of 280 went under the scroll bar
		b.toggle_mode = true
		b.button_pressed = _selected == id
		b.pressed.connect(func() -> void:
			_selected = "" if _selected == id else id
			_refresh())
		tray.add_child(b)


func _draw_portraits() -> void:
	pass


# ============================================================ LIB-03 «Тайная полка» (6.5)

func _build_volumes() -> void:
	var row := HBoxContainer.new()
	row.anchor_right = 1.0                          # the whole width: no input column on this screen
	row.offset_left = 24; row.offset_right = -24; row.offset_top = 150; row.offset_bottom = 520
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	_lists["vols"] = row
	var vols: Array = _v.get("volumes", [])
	var anc: Dictionary = Game.data.values("PZ-GAL-01", level()).get("ancestors", {})
	for i in vols.size():
		var a := str(vols[i])
		var sil := str(anc[a].get("silhouette", "")) if anc.has(a) else a
		var b := UiKit.button("%d\n%s" % [i + 1, Game.t("sil." + sil)], 0)
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 12)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD            # whole words only (QA r1 Н2: no «мужч / ина»)
		b.custom_minimum_size = Vector2(120, 300)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("pos", i + 1)
		b.pressed.connect(func() -> void: pull(i + 1))
		row.add_child(b)
	# QA r1 re-check: the longest word must fit a volume whole («коричневый», «подбородка») — narrow margins and,
	# if needed, a smaller type, the same for every volume
	if vols.size() > 0:
		var w := (get_viewport_rect().size.x - 48.0 - 8.0 * (vols.size() - 1)) / vols.size() - 12.0
		var font := (row.get_child(0) as Button).get_theme_font("font")
		var fs := UiKit.FONT_UI - 12
		var longest := 0.0
		for b in row.get_children():
			for word in (b as Button).text.replace("\n", " ").split(" "):
				longest = maxf(longest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / fs)
		fs = clampi(int(floor(w / maxf(longest, 0.01))), 14, UiKit.FONT_UI - 12)
		for b in row.get_children():
			(b as Button).add_theme_font_size_override("font_size", fs)
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				var sb := (b as Button).get_theme_stylebox(st).duplicate() as StyleBox
				sb.content_margin_left = 6; sb.content_margin_right = 6
				(b as Button).add_theme_stylebox_override(st, sb)


## A volume pulled out a finger's breadth (no way back until the series is checked; easy checks each one).
func pull(pos: int) -> void:
	if locked() or _done or Array(input["seq"]).has(pos):
		return
	(input["seq"] as Array).append(pos)
	var need := Array(_v.get("answer", [])).size()
	if level() == "easy" or str(_v.get("check_at", "")) == "each":
		var r := Zone3Puzzles.lib03_check(_v, input["seq"], true)
		if not r["ok"]:
			_wrong(r)
			return
	if Array(input["seq"]).size() >= need:
		check()
		return
	_refresh()


func _refresh_volumes() -> void:
	for b in (_lists["vols"] as Control).get_children():
		var k: int = Array(input["seq"]).find(int(b.get_meta("pos")))
		(b as Button).modulate = Color(1, 0.85, 0.5) if k >= 0 else Color.WHITE


func _draw_volumes() -> void:
	_txt(board, Vector2(0, 26), Game.t("lib.bar.inscription"), 24, UiKit.LAMP)
	var seq: Array = input["seq"]
	_txt(board, Vector2(0, 470), " · ".join(seq.map(func(x: Variant) -> String: return str(x))), 26, UiKit.LAMP)


# ============================================================ BIL-01 «Счёт, который не счёт» (6.6)

func _build_scoreboard() -> void:
	side.add_child(_stepper(Game.t("pz.bil01.pocketed"), "pocketed", 0, 120, 10))
	# spec 6.6: the strings have no captions — the player reads each number off its beads and taps the string itself
	# (QA zone 3 r2 Н-р2-1: no number on a button); a tap zone the width of the board along each string
	var list := Control.new()
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	list.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.add_child(list)
	_lists["rails"] = list
	var rails: Array = _v.get("rails", [])
	for i in rails.size():
		var b := Button.new()
		b.flat = true
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = rail_at(i, rails.size()) - Vector2(0, RAIL_STEP * 0.5)
		b.size = Vector2(RAIL_W, RAIL_STEP)
		b.set_meta("i", i)
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.pressed.connect(func() -> void:
			if locked() or _done:
				return
			var p: Array = input["picked"]
			if p.has(i):
				p.erase(i)
			else:
				p.append(i)
			_refresh())
		list.add_child(b)
	if not Array(_v.get("face_down", [])).is_empty():
		var other := UiKit.button(Game.t("pz.bil01.flip_view"))
		other.pressed.connect(func() -> void:
			input["other_end"] = not bool(input.get("other_end", false))
			_refresh())
		side.add_child(other)


const RAIL_Y0 := 50.0
const RAIL_STEP := 96.0              # decision 92: a string's tap zone ≥ 96 px high (was 56)
const RAIL_W := 440.0
const RAIL_COL := 470.0              # the second column of strings starts here


## The left end of string i: strings in two columns (1…3 | 4…6) — six zones of 96 px do not fit one column.
func rail_at(i: int, n: int) -> Vector2:
	var per := int(ceil(n / 2.0))
	return Vector2(RAIL_COL * (i / per), RAIL_Y0 + (i % per) * RAIL_STEP)


func _refresh_scoreboard() -> void:
	for b in (_lists["rails"] as Control).get_children():
		(b as Button).button_pressed = Array(input["picked"]).has(int(b.get_meta("i")))
	board.queue_redraw()


func _draw_scoreboard() -> void:
	var rails: Array = _v.get("rails", [])
	var game := Zone3Puzzles.bil01_game(_v)
	var picked: Array = input.get("picked", [])
	for i in rails.size():
		var o := rail_at(i, rails.size())
		var x0 := o.x
		var y := o.y
		if picked.has(i):                                   # the string chosen: a lamp band behind it
			board.draw_rect(Rect2(x0, y - RAIL_STEP * 0.5 + 3, RAIL_W, RAIL_STEP - 6), Color(UiKit.LAMP, 0.28))
			board.draw_rect(Rect2(x0, y - RAIL_STEP * 0.5 + 3, RAIL_W, RAIL_STEP - 6), UiKit.LAMP, false, 2.0)
		board.draw_line(Vector2(x0, y), Vector2(x0 + 410, y), UiKit.FOG, 2.0)
		var n := int(rails[i])
		for k in n / 10:
			board.draw_circle(Vector2(x0 + 16 + k * 20, y), 9, Color(0.85, 0.75, 0.5))
		board.draw_line(Vector2(x0 + 196, y - 14), Vector2(x0 + 196, y + 14), UiKit.IVORY, 3.0)
		for k in n % 10:
			board.draw_circle(Vector2(x0 + 216 + k * 20, y), 9, Color(0.85, 0.75, 0.5))
		if bool(_v.get("chalk", false)) and game.has(i):
			board.draw_circle(Vector2(x0 + 424, y), 8, Color(0.55, 0.75, 1.0))     # easy: Julian's blue chalk
	var by := RAIL_Y0 + int(ceil(rails.size() / 2.0)) * RAIL_STEP - RAIL_STEP * 0.5
	_txt(board, Vector2(0, by + 16), Game.t("pz3.balls"), 22, UiKit.LAMP)
	var balls: Array = _v.get("balls_on_cloth", [])
	var down: Array = _v.get("face_down", [])
	for i in balls.size():
		var c := Vector2(30 + i * 70, by + 62)
		board.draw_circle(c, 26, UiKit.IVORY)
		var shown := not down.has(balls[i]) or bool(input.get("other_end", false))
		_txt(board, c + Vector2(-14, 9), str(int(balls[i])) if shown else "?", 24, UiKit.INK)
	if _v.has("ball_in_jaw"):
		var c2 := Vector2(30 + balls.size() * 70 + 40, by + 62)
		board.draw_arc(c2, 34, PI, TAU, 16, UiKit.FOG, 6.0)
		board.draw_circle(c2, 22, UiKit.IVORY)
		_txt(board, c2 + Vector2(-8, 8), str(int(_v["ball_in_jaw"])), 22, UiKit.INK)
		_txt(board, c2 + Vector2(44, 8), Game.t("pz3.in_jaw"), 18, UiKit.FOG)


# ============================================================ STUDY-04 «Сейф Тарна» (6.7)

func _build_safe_dial() -> void:
	var steps: Array = input["steps"]
	for i in steps.size():
		var row := HBoxContainer.new()
		var dir := UiKit.button("→", 80)
		dir.set_meta("i", i)
		dir.pressed.connect(func() -> void:
			if locked() or _done:
				return
			var s: Array = input["steps"][i]
			s[0] = "L" if str(s[0]) == "R" else "R"
			_refresh())
		row.add_child(dir)
		_lists["dir%d" % i] = dir
		row.add_child(_stepper("", "safe%d" % i, 0, 99, 10,
			func() -> int: return int(input["steps"][i][1]),
			func(x: int) -> void: input["steps"][i][1] = x))
		side.add_child(row)


func _refresh_safe_dial() -> void:
	for i in Array(input["steps"]).size():
		(_lists["dir%d" % i] as Button).text = "→" if str(input["steps"][i][0]) == "R" else "←"


func _draw_safe_dial() -> void:
	_txt(board, Vector2(0, 30), Game.t("pz3.arrows"), 22, UiKit.LAMP)
	var arrows: Array = _v.get("arrows", [])
	for i in arrows.size():
		# QA r1 Р3: 180 px apart, each 72 long — a gap of 108 px (1.5 lengths) between neighbours, «→ ←» never merge into one
		var c := Vector2(60 + i * 180, 90)
		var d := 1.0 if str(arrows[i]) == "R" else -1.0
		board.draw_line(c - Vector2(36 * d, 0), c + Vector2(16 * d, 0), UiKit.LAMP, 5.0)
		board.draw_colored_polygon(PackedVector2Array([c + Vector2(14 * d, -13), c + Vector2(36 * d, 0), c + Vector2(14 * d, 13)]), UiKit.LAMP)
	if Game.state.clues.has("CL-SAFE-CODE"):
		_txt(board, Vector2(0, 190), Game.t("card.cl_safe_code"), 20, UiKit.FOG)


# ============================================================ JUL-01 «Футляр скрипки» (6.8)

func _build_violin_lock() -> void:
	# the wheels side by side, each «›» over its digit over «‹», its number on top (QA r1 Р2: five fit on hard)
	var d: Array = input["digits"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	side.add_child(row)
	for i in d.size():
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		var num := UiKit.label("%d" % (i + 1), UiKit.FONT_UI - 8, UiKit.FOG)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.autowrap_mode = TextServer.AUTOWRAP_OFF
		col.add_child(num)
		var up := UiKit.button("▲", 100)
		var val := UiKit.label("", UiKit.FONT_TITLE - 8, UiKit.LAMP)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.autowrap_mode = TextServer.AUTOWRAP_OFF
		var dn := UiKit.button("▼", 100)
		for pair in [[up, 1], [dn, -1]]:
			var st: int = pair[1]
			(pair[0] as Button).pressed.connect(func() -> void:
				if locked() or _done:
					return
				input["digits"][i] = (int(input["digits"][i]) + st + 10) % 10
				_refresh())
		col.add_child(up)
		col.add_child(val)
		col.add_child(dn)
		_lists["val:w%d" % i] = val
		val.set_meta("get", func() -> int: return int(input["digits"][i]))
		row.add_child(col)


func _spade(c: Vector2, r: float, col: Color) -> void:
	board.draw_circle(c + Vector2(-r * 0.45, r * 0.1), r * 0.5, col)
	board.draw_circle(c + Vector2(r * 0.45, r * 0.1), r * 0.5, col)
	board.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.95, 0), c + Vector2(0, -r * 1.1), c + Vector2(r * 0.95, 0)]), col)
	board.draw_colored_polygon(PackedVector2Array([c + Vector2(0, r * 0.2), c + Vector2(-r * 0.4, r * 1.0), c + Vector2(r * 0.4, r * 1.0)]), col)


func _draw_violin_lock() -> void:
	var n := int(_v.get("bars", 0))
	var rep: Array = _v.get("repeat", [1, 1])
	var spades: Array = Array(_v.get("spades", [])).map(func(x: Variant) -> int: return int(x))
	var circles: Array = Array(_v.get("teacher_circles", [])).map(func(x: Variant) -> int: return int(x))
	var voltas: Dictionary = _v.get("voltas", {})
	var per := 5
	var w := 160.0
	for i in n:
		var bar := i + 1
		var x := (i % per) * w
		var y := 80.0 + (i / per) * 220
		for l in 5:
			board.draw_line(Vector2(x, y + l * 14), Vector2(x + w, y + l * 14), UiKit.FOG, 1.0)
		board.draw_line(Vector2(x + w, y), Vector2(x + w, y + 56), UiKit.IVORY, 2.0)
		_txt(board, Vector2(x + 6, y - 10), str(bar), 18, UiKit.IVORY)
		board.draw_circle(Vector2(x + 50, y + 28 - (bar % 4) * 7), 7, UiKit.IVORY)
		board.draw_circle(Vector2(x + 100, y + 14 + (bar % 3) * 7), 7, UiKit.IVORY)
		if spades.has(bar):
			_spade(Vector2(x + 80, y + 100), 12, UiKit.IVORY)
			board.draw_arc(Vector2(x + 80, y + 100), 22, 0, TAU, 24, UiKit.FOG, 2.0)      # Julian's pencil ring
		if circles.has(bar):
			board.draw_arc(Vector2(x + 80, y + 28), 40, 0, TAU, 24, Color(0.85, 0.2, 0.2), 3.0)   # the teacher's red rings
		if bar == int(rep[0]):
			board.draw_line(Vector2(x + 4, y), Vector2(x + 4, y + 56), UiKit.LAMP, 5.0)
			board.draw_circle(Vector2(x + 14, y + 21), 3, UiKit.LAMP)
			board.draw_circle(Vector2(x + 14, y + 35), 3, UiKit.LAMP)
		var close_at := int(voltas.get("1", rep[1])) if not voltas.is_empty() else int(rep[1])
		if bar == close_at:
			board.draw_line(Vector2(x + w - 6, y), Vector2(x + w - 6, y + 56), UiKit.LAMP, 5.0)
			board.draw_circle(Vector2(x + w - 16, y + 21), 3, UiKit.LAMP)
			board.draw_circle(Vector2(x + w - 16, y + 35), 3, UiKit.LAMP)
			if bool(_v.get("repeat_arrow", false)):
				_txt(board, Vector2(x + w - 60, y + 80), "↶ " + str(int(rep[0])), 18, UiKit.LAMP)   # Julian's arrow back
		for k in ["1", "2"]:
			if not voltas.is_empty() and int(voltas.get(k, 0)) == bar:
				board.draw_line(Vector2(x + 4, y - 30), Vector2(x + w - 8, y - 30), UiKit.LAMP, 2.0)
				_txt(board, Vector2(x + 30, y - 36), k + ".", 18, UiKit.LAMP)
				if bool(_v.get("volta_marks", false)):
					_txt(board, Vector2(x + 70, y - 36), k + "×", 16, UiKit.FOG)        # the teacher's pencil marks


# ============================================================ BIL-02 «Стойка для киёв» (6.9)

func _build_cue_rack() -> void:
	for i in Array(_v.get("rings", [])).size():
		side.add_child(_stepper(Game.t("pz3.ring") + " %d" % (i + 1), "r%d" % i, 0, 14, 0,
			func() -> int: return int(input["rot"][i]),
			func(x: int) -> void: input["rot"][i] = x))


func _draw_cue_rack() -> void:
	var rings: Array = _v.get("rings", [])
	var slots: Array = _v.get("slots", [0, 7])
	for i in rings.size():
		var ring: Array = rings[i]
		var y := 60.0 + i * 110
		for k in ring.size():
			var num := int(ring[(k + int(input["rot"][i])) % ring.size()])
			var c := Vector2(30 + k * 58, y)
			var slot := slots.map(func(s: Variant) -> int: return int(s)).has(k)
			board.draw_circle(c, 24, UiKit.LAMP if slot else Color(0.4, 0.3, 0.2))
			_txt(board, c + Vector2(-12, 8), str(num), 20, UiKit.INK if slot else UiKit.IVORY)
			if slot and bool(_v.get("chalk", false)):
				board.draw_circle(c + Vector2(0, -34), 5, Color(0.55, 0.75, 1.0))
	var bil := Game.data.values("PZ-BIL-01", level())
	_txt(board, Vector2(0, 60 + rings.size() * 110), Game.t("pz3.balls") + ": " + ", ".join(Array(bil.get("balls_on_cloth", [])).map(func(x: Variant) -> String: return str(int(x)))), 22, UiKit.FOG)


# ============================================================ JUL-02 «Мелодия на полях» (6.10)

func _build_metallophone() -> void:
	var row := HBoxContainer.new()
	for c in METAL:
		var b := UiKit.button("", 90)
		b.custom_minimum_size = Vector2(90, 160)
		b.self_modulate = METAL_COLOR[c]
		b.set_meta("color", c)
		b.pressed.connect(func() -> void: strike(c))
		row.add_child(b)
	side.add_child(UiKit.label(Game.t("pz3.bars_metal"), UiKit.FONT_UI - 4, UiKit.LAMP))
	side.add_child(row)


## A bar struck; the check after the last note of the phrase.
func strike(c: String) -> void:
	if locked() or _done:
		return
	(input["played"] as Array).append(c)
	Audio.play("lock_drum")
	if Array(input["played"]).size() >= Array(_v.get("phrase", [])).size():
		check()
		return
	_refresh()


func _draw_metallophone() -> void:
	var phrase: Array = _v.get("phrase", [])
	var smudged: Array = Array(_v.get("smudged", [])).map(func(x: Variant) -> int: return int(x))
	_txt(board, Vector2(0, 26), Game.t("pz3.marks"), 22, UiKit.LAMP)
	for l in 5:
		board.draw_line(Vector2(0, 100 + l * 16), Vector2(800, 100 + l * 16), UiKit.FOG, 1.0)
	for i in phrase.size():
		var c := str(phrase[i])
		var x := 40.0 + i * 100
		var y := 164.0 - METAL.find(c) * 16
		board.draw_circle(Vector2(x, y), 9, UiKit.IVORY)
		if smudged.has(i + 1):
			board.draw_circle(Vector2(x, 70), 18, Color(0.4, 0.25, 0.12, 0.9))          # coffee
		else:
			board.draw_circle(Vector2(x, 70), 10, METAL_COLOR[c])
	var other: Array = _v.get("marks_elsewhere", [])
	if not other.is_empty():
		_txt(board, Vector2(0, 260), Game.t("pz3.marks_elsewhere"), 18, UiKit.FOG)
		for l in 5:
			board.draw_line(Vector2(0, 300 + l * 16), Vector2(400, 300 + l * 16), UiKit.FOG, 1.0)
		for i in other.size():
			var c2 := str(other[i])
			board.draw_circle(Vector2(40 + i * 100, 364 - METAL.find(c2) * 16), 9, UiKit.IVORY)
			board.draw_circle(Vector2(40 + i * 100, 280), 10, METAL_COLOR[c2])
	var played: Array = input["played"]
	for i in played.size():
		board.draw_rect(Rect2(40 + i * 60, 460, 44, 24), METAL_COLOR[str(played[i])])


# ------------------------------------------------------------ dispatch

func _draw_board() -> void:
	if has_method("_draw_" + mode):
		call("_draw_" + mode)
