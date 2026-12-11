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

var arg := ""                       # the wall of the library close-up (HS-LIB-CASES-N/E/S, CASE-12)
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
	board.offset_left = 24; board.offset_top = 96; board.offset_bottom = -24
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	add_child(board)
	var scroll := TouchScroll.new()
	scroll.anchor_left = 0.62; scroll.anchor_right = 1.0; scroll.anchor_bottom = 1.0
	scroll.offset_right = -24; scroll.offset_top = 96; scroll.offset_bottom = -32 - UiKit.BIG_TAP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	side = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 8)
	scroll.add_child(side)
	var saved: Variant = Game.state.puzzle_progress.get(pz)
	input = (saved as Dictionary).duplicate(true) if typeof(saved) == TYPE_DICTIONARY and not saved.is_empty() else _fresh()
	call("_build_" + mode)
	if mode == "metallophone":
		var again := add_action_button(Game.t("pz3.reset"), 320)       # start the phrase again (no check)
		again.pressed.connect(func() -> void:
			if not locked() and not _done:
				input["played"] = []
				_refresh())
	elif mode != "volumes":                # the volumes check themselves when the series is out (spec 6.5)
		var act := add_action_button(Game.t(_action_key()), 320)
		act.pressed.connect(check)
	_refresh()


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = input.duplicate(true)


func _action_key() -> String:
	return {"lib_cipher": "pz3.take_book", "lib_shelf": "pz.lib01.write", "stencil": "pz.lib02.press",
		"portraits": "pz.gal01.fix", "scoreboard": "pz.bil01.check", "safe_dial": "pz.study04.open",
		"violin_lock": "pz.jul01.open", "cue_rack": "pz.bil02.check"}.get(mode, "pz.solved_generic")


func _fresh() -> Dictionary:
	match mode:
		"lib_cipher":
			return {"case": 1, "shelf": 1, "book": 1}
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

## A row «label ‹ value ›» changing input[key] within lo…hi (step; big — a second pair ««» »» by big).
func _stepper(text: String, key: String, lo: int, hi: int, big: int = 0, getter: Callable = Callable(), setter: Callable = Callable()) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_child(UiKit.label(text, UiKit.FONT_UI - 4, UiKit.IVORY))
	var val := UiKit.label("", UiKit.FONT_UI, UiKit.LAMP)
	val.custom_minimum_size.x = 90
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var get_v := getter if getter.is_valid() else func() -> int: return int(input[key])
	var set_v := setter if setter.is_valid() else func(x: int) -> void: input[key] = x
	var steps: Array = [-1, 1] if big == 0 else [-big, -1, 1, big]
	for st in steps:
		var b := UiKit.button(("‹" if st < 0 else "›") if absi(st) == 1 else ("«" if st < 0 else "»"), 64)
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
	return row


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

func _build_lib_cipher() -> void:
	var lib: Dictionary = _v.get("library", {})
	side.add_child(_stepper(Game.t("pz3.case"), "case", 1, int(lib.get("cabinets", 12))))
	side.add_child(_stepper(Game.t("pz3.shelf"), "shelf", 1, int(lib.get("shelves", 7))))
	side.add_child(_stepper(Game.t("pz3.book"), "book", 1, int(lib.get("books_per_shelf", 22)), 5))
	var lab := UiKit.label("", UiKit.FONT_SUB, UiKit.LAMP)
	side.add_child(lab)
	_lists["label"] = lab


func _refresh_lib_cipher() -> void:
	var cur := "%d.%d.%02d" % [int(input["case"]), int(input["shelf"]), int(input["book"])]
	var target := cur == str(_v.get("answer", ""))
	if target and bool(_v.get("target_label_faded", false)):
		cur = "%d.%d.··" % [int(input["case"]), int(input["shelf"])]     # hard: the lever's label has faded
	(_lists["label"] as Label).text = cur + ("   ◎" if target and bool(_v.get("lever_mark", false)) else "")


func _draw_lib_cipher() -> void:
	_txt(board, Vector2(0, 30), Game.t("pz3.card_back"), 24, UiKit.LAMP)
	var x := 0.0
	var parts := ["lib.part.case", "lib.part.shelf", "lib.part.book"]
	var groups: Array = _v.get("card_back", [])
	for gi in groups.size():
		if bool(_v.get("group_icons", false)):
			_txt(board, Vector2(x, 70), Game.t(parts[gi]) if gi < 3 else "", 18, UiKit.FOG)
		for h in groups[gi]:
			_clock(Vector2(x + 34, 112), 28, int(h))
			x += 68
		x += 40
	if Game.state.clues.has("CL-HALL-DIAL"):
		_txt(board, Vector2(0, 200), Game.t("pz3.hall_dial"), 20, UiKit.FOG)
		for i in 3:
			_clock(Vector2(34 + i * 90, 250), 26, 10 + i)
			_txt(board, Vector2(68 + i * 90, 258), ["0", "↻", "|"][i], 22, UiKit.LAMP)


# ============================================================ LIB-01 «Пустое место на полке» (6.2)

func _build_lib_shelf() -> void:
	side.add_child(_stepper(Game.t("pz.lib01.step1"), "number", 0, 99, 10))
	side.add_child(UiKit.label(Game.t("pz.lib01.step2"), UiKit.FONT_UI - 4, UiKit.LAMP))
	var list := VBoxContainer.new()
	side.add_child(list)
	_lists["entries"] = list
	for e in _v.get("loan_entries", []):
		var b := UiKit.button(Game.t("doc.lib.loanbook.row", {"label": str(e["label"]), "title": Game.t(str(e["title_key"])),
			"date": str(e["date"]), "who": Game.t("who." + str(e["who"])), "returned": "✓" if bool(e["returned"]) else "—"}))
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.set_meta("entry", str(e["id"]))
		b.pressed.connect(func() -> void:
			if not locked() and not _done:
				input["entry"] = str(e["id"])
				_refresh())
		list.add_child(b)


func _refresh_lib_shelf() -> void:
	for b in (_lists["entries"] as Control).get_children():
		(b as Button).button_pressed = str(b.get_meta("entry")) == str(input["entry"])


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
				_txt(board, r.position + Vector2(6, 40), Game.t("pz3.standin"), 14, UiKit.IVORY)
				_txt(board, r.position + Vector2(6, 64), sec + "." + num, 16, UiKit.LAMP)
			elif Array(_v.get("on_desk", [])).has(num):
				_txt(board, r.position + Vector2(4, 40), Game.t("pz3.on_desk"), 13, UiKit.FOG)
				_txt(board, r.position + Vector2(6, 64), sec + "." + num, 16, UiKit.LAMP)
			continue
		board.draw_rect(r, Color(0.35, 0.18, 0.14))
		_txt(board, r.position + Vector2(6, 190), sec + "." + num, 16, UiKit.LAMP)


# ============================================================ LIB-02 «Трафарет из часов» (6.3)

func _build_stencil() -> void:
	var spines: Array = _v.get("spines", [])
	side.add_child(_stepper(Game.t("pz3.spine"), "spine", 1, spines.size(), 5))
	side.add_child(_stepper(Game.t("pz3.cell"), "top", 1, 8))
	var flip := UiKit.button(Game.t("pz.lib02.flip"))
	flip.pressed.connect(func() -> void:
		if not locked() and not _done:
			input["face"] = "back" if str(input["face"]) == "front" else "front"
			_refresh())
	side.add_child(flip)
	var face := UiKit.label("", UiKit.FONT_UI - 4, UiKit.LAMP)
	side.add_child(face)
	_lists["face"] = face


func _refresh_stencil() -> void:
	(_lists["face"] as Label).text = Game.t("pz3.face_front" if str(input["face"]) == "front" else "pz3.face_back")


func _draw_stencil() -> void:
	var spines: Array = _v.get("spines", [])
	var w := minf(42.0, board.size.x / maxf(1, spines.size()))
	var h := minf(44.0, (board.size.y - 40) / 12.0)
	for si in spines.size():
		var x := si * w
		board.draw_rect(Rect2(x + 2, 0, w - 4, h * 12 + 8), Color(0.3, 0.2, 0.15))
		_txt(board, Vector2(x + 6, h * 12 + 34), str(si + 1), 14, UiKit.FOG)
		for ci in Array(spines[si]).size():
			var c := Vector2(x + w / 2, 4 + h * ci + h / 2)
			var s := str(spines[si][ci])
			if s == "rosette":
				board.draw_arc(c, h * 0.22, 0, TAU, 12, Color(0.75, 0.62, 0.35), 2.0)
			else:
				SignDraw.draw(board, s, c, h * 0.4, Color(0.9, 0.78, 0.45))
	# the card: five slots over cells top…top+4 of the chosen spine; the dot (easy: the owl) at the top slot when the
	# front is towards Clara, at the bottom when turned over; Tarn's mark only on the front
	var sx := (int(input["spine"]) - 1) * w
	var top := int(input["top"]) - 1
	var card := Rect2(sx - 6, 4 + h * top - 4, w + 12, h * 5 + 8)
	board.draw_rect(card, Color(0.95, 0.92, 0.82, 0.9), false, 4.0)
	var dot_i := 0 if str(input["face"]) == "front" else 4
	var dc := Vector2(sx + w + 14, 4 + h * (top + dot_i) + h / 2)
	if str(_v.get("check_mark", "")) == "owl_picture":
		SignDraw.draw(board, "owl", dc, 10, UiKit.LAMP)
	else:
		board.draw_circle(dc, 5, UiKit.LAMP)
	if str(input["face"]) == "front":
		board.draw_arc(Vector2(sx - 12, card.position.y + 6), 7, 0, TAU, 16, UiKit.LAMP, 2.0)     # «Сова в круге»


# ============================================================ GAL-01 «Чей портрет?» (6.4)

func _frame_ids() -> Array:
	var f: Array = _v.get("frames", {}).keys()
	f.sort()
	return f


func _build_portraits() -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.anchor_right = 0.6; grid.anchor_bottom = 1.0
	grid.offset_left = 24; grid.offset_top = 96; grid.offset_bottom = -24
	add_child(grid)
	_lists["frames"] = grid
	for f in _frame_ids():
		var b := UiKit.button("", 220)
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 12)
		b.custom_minimum_size = Vector2(220, 250)
		b.set_meta("frame", f)
		b.pressed.connect(func() -> void: _tap_frame(str(f)))
		grid.add_child(b)
	side.add_child(UiKit.label(Game.t("pz.gal01.tray"), UiKit.FONT_UI - 4, UiKit.LAMP))
	var tray := VBoxContainer.new()
	side.add_child(tray)
	_lists["tray"] = tray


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
	var anc: Dictionary = _v.get("ancestors", {})
	for b in (_lists["frames"] as Control).get_children():
		var f := str(b.get_meta("frame"))
		var fr: Dictionary = _v["frames"][f]
		var who := Zone3Puzzles.gal01_answer(_v, f)
		var lines := ["%s · %d" % [f, int(fr["date"])],
			Game.t("pz3.man" if str(fr["sex"]) == "m" else "pz3.woman") + ", " + Game.t("pz3.young" if str(fr["band"]) == "young" else "pz3.older"),
			Game.t("sil." + str(anc[who].get("silhouette", ""))) if who != "" else ""]
		var plq := who if Array(_v.get("in_place", [])).has(f) else str(placed.get(f, ""))
		lines.append("— " + (_plaque_text(plq).replace("\n", " ") if plq != "" else "[    ]") + " —")
		(b as Button).text = "\n".join(lines)
	var tray: Control = _lists["tray"]
	for c in tray.get_children():
		c.queue_free()
	for id in Zone3Puzzles.gal01_tray(_v):
		if placed.values().has(id):
			continue
		var b := UiKit.button(_plaque_text(id).replace("\n", " "))
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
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
	row.anchor_right = 0.6
	row.offset_left = 24; row.offset_top = 150; row.offset_bottom = 520
	add_child(row)
	_lists["vols"] = row
	var vols: Array = _v.get("volumes", [])
	var anc: Dictionary = Game.data.values("PZ-GAL-01", level()).get("ancestors", {})
	for i in vols.size():
		var a := str(vols[i])
		var sil := str(anc[a].get("silhouette", "")) if anc.has(a) else a
		var b := UiKit.button("%d\n%s" % [i + 1, Game.t("sil." + sil)], 0)
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 14)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(90, 300)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("pos", i + 1)
		b.pressed.connect(func() -> void: pull(i + 1))
		row.add_child(b)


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
	side.add_child(UiKit.label(Game.t("pz.bil01.pick"), UiKit.FONT_UI - 4, UiKit.LAMP))
	var list := VBoxContainer.new()
	side.add_child(list)
	_lists["rails"] = list
	var rails: Array = _v.get("rails", [])
	for i in rails.size():
		var b := UiKit.button("%02d" % int(rails[i]))
		b.toggle_mode = true
		b.set_meta("i", i)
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


func _refresh_scoreboard() -> void:
	for b in (_lists["rails"] as Control).get_children():
		(b as Button).button_pressed = Array(input["picked"]).has(int(b.get_meta("i")))


func _draw_scoreboard() -> void:
	var rails: Array = _v.get("rails", [])
	var game := Zone3Puzzles.bil01_game(_v)
	for i in rails.size():
		var y := 20.0 + i * 44
		board.draw_line(Vector2(0, y), Vector2(520, y), UiKit.FOG, 2.0)
		var n := int(rails[i])
		for k in n / 10:
			board.draw_circle(Vector2(20 + k * 22, y), 9, Color(0.85, 0.75, 0.5))
		board.draw_line(Vector2(240, y - 14), Vector2(240, y + 14), UiKit.IVORY, 3.0)
		for k in n % 10:
			board.draw_circle(Vector2(262 + k * 22, y), 9, Color(0.85, 0.75, 0.5))
		if bool(_v.get("chalk", false)) and game.has(i):
			board.draw_circle(Vector2(540, y), 8, Color(0.55, 0.75, 1.0))     # easy: Julian's blue chalk
	_txt(board, Vector2(0, rails.size() * 44 + 60), Game.t("pz3.balls"), 22, UiKit.LAMP)
	var balls: Array = _v.get("balls_on_cloth", [])
	var down: Array = _v.get("face_down", [])
	for i in balls.size():
		var c := Vector2(30 + i * 70, rails.size() * 44 + 110)
		board.draw_circle(c, 26, UiKit.IVORY)
		var shown := not down.has(balls[i]) or bool(input.get("other_end", false))
		_txt(board, c + Vector2(-14, 9), str(int(balls[i])) if shown else "?", 24, UiKit.INK)
	if _v.has("ball_in_jaw"):
		var c2 := Vector2(30 + balls.size() * 70 + 40, rails.size() * 44 + 110)
		board.draw_arc(c2, 34, PI, TAU, 16, UiKit.FOG, 6.0)
		board.draw_circle(c2, 22, UiKit.IVORY)
		_txt(board, c2 + Vector2(-8, 8), str(int(_v["ball_in_jaw"])), 22, UiKit.INK)
		_txt(board, c2 + Vector2(-40, 60), Game.t("pz3.in_jaw"), 16, UiKit.FOG)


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
		var c := Vector2(40 + i * 90, 90)
		var d := 1.0 if str(arrows[i]) == "R" else -1.0
		board.draw_line(c - Vector2(30 * d, 0), c + Vector2(30 * d, 0), UiKit.LAMP, 5.0)
		board.draw_colored_polygon(PackedVector2Array([c + Vector2(30 * d, -12), c + Vector2(48 * d, 0), c + Vector2(30 * d, 12)]), UiKit.LAMP)
	if Game.state.clues.has("CL-SAFE-CODE"):
		_txt(board, Vector2(0, 190), Game.t("card.cl_safe_code"), 20, UiKit.FOG)


# ============================================================ JUL-01 «Футляр скрипки» (6.8)

func _build_violin_lock() -> void:
	var d: Array = input["digits"]
	for i in d.size():
		side.add_child(_stepper("%d" % (i + 1), "w%d" % i, 0, 9, 0,
			func() -> int: return int(input["digits"][i]),
			func(x: int) -> void: input["digits"][i] = x))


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
