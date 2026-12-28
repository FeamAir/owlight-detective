class_name Zone4PuzzleScreen
extends PuzzleScreen
## Blockout screens of the zone-4 puzzles (slice-04-spec v0.4, 6.1–6.8; playable without art). One class, a mode per
## node.screen: door_oil, torn_notes, dose_journal, balance_lock, cuckoo, valves, maze_plan, scales (the doctor's
## scales — an action, not a puzzle: it gives one weight and never «solves»), board (CASE-02 «Юлиан и доктор»,
## Clara's report with blanks and chips). Left — the sources drawn by the engine from values (the value layers of
## slice_04.yaml: the journal rows, the prescriptions, the stamps of the weights, the plates of the plants, the plan of
## the maze — numbers and shapes, words only where the texts have them); right — the input; bottom right — the check.
## Rules and answers: Zone4Puzzles (the same as the solvers of tools/zone4_data.py). Tests drive it with
## set_answer(Zone4Puzzles.solution(...)) + check().

const BG := {"door_oil": "cu_liv_orangery", "torn_notes": "cu_cons_palm", "dose_journal": "cu_doc_desk",
	"balance_lock": "cu_doc_kit", "cuckoo": "cu_gal_cuckoo", "valves": "cu_cons_pipes", "maze_plan": "cu_gard_plan",
	"scales": "cu_doc_scales", "board": ""}
## The board of another zone over its own painted close-up (QA zone 8 paint r1 С-6: SEC-03 by the office telephone).
const BG_PZ := {"PZ-SEC-03": "cu_sec_phone"}
const TITLE := {"door_oil": "goal.s14", "torn_notes": "pz.cons02.assemble", "dose_journal": "doc.cord.journal.title",
	"balance_lock": "doc.kit.table.title", "cuckoo": "pz.gal02.hang", "valves": "cons.pipes.title",
	"maze_plan": "doc.maze.plan.title", "scales": "pz.gal02.take", "board": "pz.case02.report.title"}
const PAPER_A := Color(0.78, 0.86, 0.95)
const PAPER_B := Color(0.95, 0.9, 0.78)
const KRAFT := Color(0.62, 0.42, 0.22)
const BRASS := Color(0.69, 0.54, 0.24)

## The modes whose left side is text (the journal, the prescriptions, the watering chart, the report): it scrolls.
const SCROLL_MODES := ["dose_journal", "balance_lock", "valves", "board"]
## Text on the puzzle screens: 16 sp (QA zone 4 r1 С4).
const TXT := UiKit.FONT_UI

var mode := ""
var input: Dictionary = {}
var board: Control
var side: VBoxContainer
var title_label: Label
var info_label: Label
var _font: Font
var _selected := ""                  # torn_notes: the piece in hand; board: the blank chosen


func _build() -> void:
	mode = str(node().get("screen", ""))
	_font = ThemeDB.fallback_font
	add_child(UiKit.dim_layer(0.9))
	var bg := TextureRect.new()
	UiKit.full_rect(bg)
	var bgn := str(BG_PZ.get(pz, BG.get(mode, "")))
	if bgn != "":
		bg.texture = Game.data.texture("cu", bgn)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.3, 0.3, 0.3)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# QA zone4-blockout-r1 Н11 (slice-04-texts 13.1): a puzzle's screen is titled pz.title.<id>, as in zones 1–2;
	#   the screens without a puzzle of their own (the case board) keep their key
	var tkey := "pz.title." + pz if pz != "" and Game.data.raw.get("strings", {}).has("pz.title." + pz) else str(TITLE.get(mode, ""))
	title_label = UiKit.label(Game.t(tkey), UiKit.FONT_SUB, UiKit.LAMP)
	title_label.anchor_right = 1.0
	title_label.offset_left = 260; title_label.offset_right = -260; title_label.offset_top = 18; title_label.offset_bottom = 80
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_label)
	board = Control.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	if mode == "torn_notes":                       # the pieces are taken and laid by a tap on the board (К2)
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_board_input)
	elif mode == "maze_plan":                      # the way is laid by taps on the forks (К3)
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_plan_input)
		board.add_child(MazePlanDraw.picture(Game.data, level()))   # the drawn plan (tools/maze_plan.py)
		_plan_marks = Control.new()                                  # the way walked, over the picture
		_plan_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
		_plan_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_plan_marks.draw.connect(_draw_maze_plan)
		board.add_child(_plan_marks)
	var holder: Control = board
	if mode in SCROLL_MODES:                       # text sources at ≥ 16 sp scroll instead of being cut (QA С4)
		var bs := TouchScroll.new()
		bs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bs.add_child(board)
		holder = bs
	holder.anchor_right = 0.6; holder.anchor_bottom = 1.0
	holder.offset_left = 24; holder.offset_top = 96; holder.offset_bottom = -36 - UiKit.BIG_TAP
	add_child(holder)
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
	input = (saved as Dictionary).duplicate(true) if mode != "scales" and typeof(saved) == TYPE_DICTIONARY \
		and not saved.is_empty() else _fresh()
	var key := _action_key()
	if key != "":
		var act := add_action_button(Game.t(key), 340)
		act.pressed.connect(check)
	_refresh()


func _action_key() -> String:
	return {"torn_notes": "pz.cons02.assemble", "dose_journal": "pz.doc01.write", "balance_lock": "pz.doc02.close",
		"cuckoo": "pz.gal02.hang", "valves": "pz.cons03.pump", "maze_plan": "pz.maze01.go",
		"board": "pz.case01.check"}.get(mode, "")


func _save_progress() -> void:
	if mode != "scales":
		Game.state.puzzle_progress[pz] = input.duplicate(true)


func _fresh() -> Dictionary:
	match mode:
		"door_oil":
			return {"steps": []}
		"torn_notes":
			return {"placed": {}, "rot": _initial_rot()}
		"dose_journal":
			return {"shortfall": 0, "dose": ""}
		"balance_lock":
			return {"left": [], "right": []}
		"valves":
			return {"open": []}
		"maze_plan":
			return {"route": ["G"]}
		"scales":
			return {"right": []}
		"board":
			return {"placed": {}}
	return {}


## Normal / hard: the pieces lie turned (a fixed shuffle per puzzle, so a reload shows the same field).
func _initial_rot() -> Dictionary:
	var out := {}
	if not bool(_v.get("rotate", false)):
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(pz + level())
	for p in Zone4Puzzles.cons02_pieces(_v):
		out[p] = {"rot": rng.randi_range(1, 3), "flip": bool(_v.get("flip", false)) and rng.randi_range(0, 1) == 1}
	return out


# ------------------------------------------------------------ refresh / widgets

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


func _refresh() -> void:
	_clear_side()
	call("_side_" + mode)
	if info_label.get_parent() == null:
		side.add_child(info_label)
	board.queue_redraw()


func _txt(pos: Vector2, s: String, size: int = TXT, col: Color = UiKit.IVORY) -> void:
	board.draw_string(_font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Text lines from pos (the baseline of the first), each wrapped to the board width; returns the y under the last.
func _lines(pos: Vector2, text: String, size: int = TXT, col: Color = UiKit.IVORY, _step: float = 0.0) -> float:
	var y := pos.y
	var w := maxf(board.size.x - pos.x - 8.0, 100.0)
	var lh := _font.get_height(size) + 4.0
	for ln in text.split("\n"):
		var h := _font.get_multiline_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, w, size).y
		board.draw_multiline_string(_font, Vector2(pos.x, y), ln, HORIZONTAL_ALIGNMENT_LEFT, w, size, -1, col)
		y += maxf(h, lh) + 2.0
	return y


var _content_h := 0.0                 # SCROLL_MODES: the height the last draw needed


var _plan_marks: Control               # maze_plan: the marks over the plan picture


func _draw_board() -> void:
	var bottom := 0.0
	if mode == "maze_plan":
		if _plan_marks != null:
			_plan_marks.queue_redraw()
		return
	if mode == "board":
		bottom = _lines(Vector2(10, 40), report_text())        # the report itself (CASE-02)
	elif has_method("_draw_" + mode):
		var r: Variant = call("_draw_" + mode)
		if typeof(r) == TYPE_FLOAT:
			bottom = float(r)
	if mode in SCROLL_MODES and absf(bottom + 30.0 - _content_h) > 1.0:
		_content_h = bottom + 30.0
		board.set_deferred("custom_minimum_size", Vector2(0, _content_h))


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"door_oil":
			res = Zone4Puzzles.cons01_check(_v, input["steps"])
		"torn_notes":
			res = Zone4Puzzles.cons02_check(_v, input["placed"])
		"dose_journal":
			res = Zone4Puzzles.doc01_check(_v, int(input["shortfall"]), str(input["dose"]))
		"balance_lock":
			res = Zone4Puzzles.doc02_check(_v, input["left"], input["right"])
		"cuckoo":
			res = Zone4Puzzles.gal02_check(_v, Zone4.held_weight(Game.state))
		"valves":
			res = Zone4Puzzles.cons03_check(_v, input["open"])
		"maze_plan":
			res = Zone4Puzzles.maze01_check(_v, input["route"])
		"board":
			res = Zone4Puzzles.case02_check(_v, level(), Zone4.owned_fn(Game.state), input["placed"])
		_:
			return
	if res["ok"]:
		finish("pz.solved" if mode in ["door_oil", "balance_lock", "valves", "cuckoo"] else "pz.solved_generic")
		return
	_wrong(res)


func _wrong(res: Dictionary) -> void:
	wrong(str(res["rule"]))
	match mode:
		"door_oil", "balance_lock", "cuckoo", "valves":
			if mode == "door_oil":
				input["steps"] = []           # the items go back to the bag (6.1)
			lock_pause()
		"torn_notes":
			for p in res["params"].get("wrong", []):
				input["placed"].erase(p)       # the wrong pieces fly back into the field (6.2)
			if level() != "easy":
				input["placed"].clear()
		"maze_plan":
			input["route"] = ["G"]
			lock_pause()
		"board":
			var wrong_blanks: Array = res["params"].get("wrong", [])
			if level() == "easy":
				for b in wrong_blanks:
					input["placed"].erase(b)
			else:
				# normal / hard: the sheet is checked whole (QA zone8-blockout-r1 В-1, «никакого перебора»): nothing
				#   tells which line was wrong — the whole sheet goes back to the tray, a pause 3 → 6 → 10 s
				if AntiBrute.wrong_resets_input(Game.data, level()):
					input["placed"].clear()
				lock_pause()
	_save_progress()
	_refresh()


func _on_confidence_reset() -> void:
	input = _fresh()
	_refresh()


## Tests / smoke: the whole input in the form of Zone4Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"door_oil":
			input = {"steps": []}
			for s in ans:
				apply_item(str(s[0]), str(s[1]))
				if _done or locked():
					return
			return
		"torn_notes":
			input = {"placed": Dictionary(ans).duplicate(true), "rot": {}}
		"dose_journal":
			input = {"shortfall": int(ans[0]), "dose": str(ans[1])}
		"balance_lock":
			input = {"left": Array(ans[0]).duplicate(), "right": Array(ans[1]).duplicate()}
		"cuckoo":
			Zone4.take_weight(Game.state, int(ans))
		"valves":
			input = {"open": Array(ans).map(func(x: Variant) -> String: return str(x))}
		"maze_plan":
			input = {"route": Array(ans).duplicate()}
		"board":
			input = {"placed": Dictionary(ans).duplicate()}
	_refresh()


# ============================================================ CONS-01 «Разбухшая дверь» (6.1)

func apply_item(part: String, item: String) -> void:
	if _done or locked():
		return
	input["steps"].append([part, item])
	var res := Zone4Puzzles.cons01_check(_v, input["steps"])
	if res["ok"]:
		check()
	elif Array(input["steps"]).size() >= 1 and not _prefix_ok():
		_wrong(res)
	else:
		_save_progress()
		_refresh()


func _prefix_ok() -> bool:
	var order: Array = _v.get("order", ["hinges", "gap"])
	var items: Dictionary = _v.get("items", {})
	for i in Array(input["steps"]).size():
		var s: Array = input["steps"][i]
		if i >= order.size() or str(s[0]) != str(order[i]) or str(s[1]) != str(items.get(s[0], "")):
			return false
	return true


func _side_door_oil() -> void:
	var items: Array = []
	for it in ["IT-OIL-CAN", "IT-POKER"]:
		if Game.state.has("has." + it):
			items.append(it)
	for part in ["hinges", "gap"]:
		side.add_child(UiKit.label(Game.t("cu.cons_door." + part), UiKit.FONT_UI, UiKit.LAMP))
		var bs: Array = []
		for it in items:
			var hl := level() == "easy"                          # easy: the tray «Рядом» lights both things
			bs.append(_btn(Game.t(str(Game.data.item(it).get("name_key", it))), hl, func() -> void: apply_item(part, it), 220))
		side.add_child(_row(bs))


func _draw_door_oil() -> void:
	var r := Rect2(Vector2(80, 40), Vector2(300, 560))
	board.draw_rect(r, Color(0.35, 0.3, 0.22))
	board.draw_rect(Rect2(r.position + Vector2(30, 30), Vector2(240, 500)), Color(0.55, 0.62, 0.6, 0.6))
	var oiled := false
	for s in input["steps"]:
		if str(s[0]) == "hinges":
			oiled = true
	for y in [110.0, 480.0]:                                     # the hinges: rust-dry, dark after the oil
		board.draw_rect(Rect2(Vector2(70, y), Vector2(24, 60)), Color(0.25, 0.2, 0.15) if oiled else Color(0.72, 0.38, 0.16))
	board.draw_line(Vector2(380, 300), Vector2(380, 360), UiKit.INK, 6.0)   # the gap by the latch, at the handle
	board.draw_circle(Vector2(360, 330), 10, BRASS)


# ============================================================ CONS-02 «Записки в горшке» (6.2)

## The field and the two backing sheets are on the board: a tap on a piece takes it in hand (again — puts it down), a
## tap on a place of a sheet lays the piece in hand there (QA zone 4 r1 К2: no numbers on the pieces, no named places —
## the pieces are told apart only by their paper, ink and torn edges). Right — turn / flip / back to the field.
func _side_torn_notes() -> void:
	var free := 0
	for p in Zone4Puzzles.cons02_pieces(_v):
		if not input["placed"].has(p):
			free += 1
	side.add_child(UiKit.label("%d" % free, UiKit.FONT_UI, UiKit.FOG))
	if _selected == "":
		return
	if bool(_v.get("rotate", false)):
		var tools: Array = [_btn(Game.t("pz.cons02.rotate"), false, func() -> void: _turn(_selected, 1, false), 220)]
		if bool(_v.get("flip", false)):
			tools.append(_btn(Game.t("pz.cons02.flip"), false, func() -> void: _turn(_selected, 0, true), 220))
		side.add_child(_row(tools))
	if input["placed"].has(_selected):
		side.add_child(_btn("↩", false, func() -> void:
			input["placed"].erase(_selected)
			_selected = ""
			_save_progress(), 120))


## The field order (Zone4Puzzles.cons02_field, a fixed seed per puzzle and level).
func field_order() -> Array:
	return Zone4Puzzles.cons02_field(_v, hash(pz + level()))


var _hits: Array = []                # torn_notes: [[Rect2, piece or "", sheet, slot]] of the last draw


## A tap on the board (torn_notes).
func _on_board_input(ev: InputEvent) -> void:
	if mode != "torn_notes" or locked() or _done:
		return
	var tap: bool = ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT
	if not tap and not (ev is InputEventScreenTouch and ev.pressed):
		return
	tap_board(ev.position)


## Tests / input: what lies under a board point — a piece (in the field or on a sheet) or an empty place of a sheet.
func tap_board(at: Vector2) -> void:
	for h in _hits:
		if not Rect2(h[0]).has_point(at):
			continue
		var p := str(h[1])
		if p != "" and (_selected == "" or p == _selected or str(h[2]) == ""):
			_selected = "" if _selected == p else p
		elif str(h[2]) != "" and _selected != "":
			_place(_selected, str(h[2]), int(h[3]))
			_selected = ""
		_refresh()
		return


func _piece_at(sheet: String, slot: int) -> String:
	for p in input["placed"]:
		var pl: Dictionary = input["placed"][p]
		if str(pl["sheet"]) == sheet and int(pl["slot"]) == slot:
			return str(p)
	return ""


func _turn(p: String, drot: int, flip: bool) -> void:
	var r: Dictionary = input["rot"].get(p, {"rot": 0, "flip": false})
	r = {"rot": (int(r.get("rot", 0)) + drot) % 4, "flip": bool(r.get("flip", false)) != flip}
	input["rot"][p] = r
	if input["placed"].has(p):
		input["placed"][p]["rot"] = r["rot"]
		input["placed"][p]["flip"] = r["flip"]
	_save_progress()


func _place(p: String, sheet: String, slot: int) -> void:
	var other := _piece_at(sheet, slot)
	if other != "":
		input["placed"].erase(other)
	var r: Dictionary = input["rot"].get(p, {"rot": 0, "flip": false})
	input["placed"][p] = {"sheet": sheet, "slot": slot, "rot": int(r.get("rot", 0)), "flip": bool(r.get("flip", false))}
	_save_progress()


## The four torn sides of a piece [top, right, bottom, left]: profiles of 6 ints (−2…2), [] — the straight sheet edge.
func _sides(p: String) -> Array:
	var paper := p.substr(0, 1)
	if paper == "d":
		return [[1, -1, 1, -1, 1, -1], [], [], []]               # the seed packet: a zigzag cut, no match anywhere
	var e: Dictionary = _v.get("edges", {}).get(paper, {})
	var g := Zone4Puzzles.cons02_grid(int(_v.get("pieces_" + paper, 4)))
	var i := int(p.substr(1))
	var r := i / g.x
	var c := i % g.x
	var h: Array = e.get("h", [])
	var v: Array = e.get("v", [])
	var top: Array = h[(r - 1) * g.x + c] if r > 0 else []
	var bottom: Array = h[r * g.x + c] if r < g.y - 1 else []
	var left: Array = v[r * (g.x - 1) + c - 1] if c > 0 else []
	var right: Array = v[r * (g.x - 1) + c] if c < g.x - 1 else []
	return [top, right, bottom, left]


func _draw_piece(p: String, at: Vector2, sz: float, rot: int, flip: bool) -> void:
	var paper := p.substr(0, 1)
	var col: Color = PAPER_A if paper == "a" else (PAPER_B if paper == "b" else KRAFT)
	if flip:
		col = col.darkened(0.15)
	board.draw_rect(Rect2(at, Vector2(sz, sz)), col)
	if paper == "a" and not flip:
		for k in range(1, 5):
			board.draw_line(at + Vector2(4, sz * k / 5.0), at + Vector2(sz - 4, sz * k / 5.0), Color(0.45, 0.55, 0.8), 1.0)
	elif paper == "b":
		board.draw_arc(at + Vector2(sz / 2, sz / 2), sz * 0.18, 0, PI if not flip else -PI, 12, Color(0.8, 0.74, 0.6), 2.0)
	var s := _sides(p)
	if flip:
		s = [Array(s[0]).duplicate(), s[3], Array(s[2]).duplicate(), s[1]]
		s[0].reverse(); s[2].reverse()
	for k in 4:
		var prof: Array = s[(k - rot + 4) % 4]
		if prof.is_empty():
			continue
		var a: Vector2 = [at, at + Vector2(sz, 0), at + Vector2(sz, sz), at + Vector2(0, sz)][k]
		var b: Vector2 = [at + Vector2(sz, 0), at + Vector2(sz, sz), at + Vector2(0, sz), at][k]
		var n := (b - a).normalized().rotated(-PI / 2)
		var pts := PackedVector2Array([a])
		for j in prof.size():
			pts.append(a.lerp(b, float(j + 1) / (prof.size() + 1)) + n * float(prof[j]) * sz * 0.07)
		pts.append(b)
		board.draw_polyline(pts, UiKit.INK, 4.0)


func _draw_torn_notes() -> void:
	_hits = []
	var g := Zone4Puzzles.cons02_grid(int(_v.get("pieces_a", 4)))
	var sz := minf(130.0, (board.size.y - 50.0) / g.y)
	var sheet_w := g.x * sz
	for si in 2:
		var sheet := "a" if si == 0 else "b"
		var o := Vector2(20 + si * (sheet_w + 40), 40)
		# QA release-v14 Н-5: the sheet — where the pieces go — stands out on every level (a light paper ground and a
		#   brass edge); the cells are drawn only where the level gives the outline (easy)
		var sheet_r := Rect2(o - Vector2(6, 6), Vector2(sheet_w + 12, g.y * sz + 12))
		board.draw_rect(sheet_r, Color(0.36, 0.31, 0.24, 0.95))
		board.draw_rect(sheet_r, UiKit.BRASS, false, 3.0)
		for s in g.x * g.y:
			var at := o + Vector2((s % g.x) * sz, (s / g.x) * sz)
			if bool(_v.get("outline", false)):
				board.draw_rect(Rect2(at, Vector2(sz, sz)), Color(1, 1, 1, 0.35), false, 2.0)
			var p := _piece_at(sheet, s)
			if p != "":
				var pl: Dictionary = input["placed"][p]
				_draw_piece(p, at, sz, int(pl.get("rot", 0)), bool(pl.get("flip", false)))
				if p == _selected:
					board.draw_rect(Rect2(at, Vector2(sz, sz)), UiKit.MAPLE, false, 5.0)
			_hits.append([Rect2(at, Vector2(sz, sz)), p, sheet, s])
	# the field: right of the sheets, the pieces in the shuffled order
	var fx0 := 20 + 2 * (sheet_w + 40) + 20
	var n_free := 0
	for p in field_order():
		if not input["placed"].has(p):
			n_free += 1
	var psz := 110.0                      # as large as the field lets every free piece lie in view
	while psz > 56.0:
		var per := maxi(1, int((board.size.x - fx0) / (psz + 16)))
		if ceili(float(maxi(n_free, 1)) / per) * (psz + 16) <= board.size.y - 40:
			break
		psz -= 4.0
	var x := fx0
	var y := 40.0
	for p in field_order():
		if input["placed"].has(p):
			continue
		var r: Dictionary = input["rot"].get(p, {"rot": 0, "flip": false})
		var at := Vector2(x, y)
		_draw_piece(p, at, psz, int(r.get("rot", 0)), bool(r.get("flip", false)))
		if p == _selected:
			board.draw_rect(Rect2(at - Vector2(4, 4), Vector2(psz + 8, psz + 8)), UiKit.MAPLE, false, 5.0)
		_hits.append([Rect2(at, Vector2(psz, psz)), p, "", -1])
		x += psz + 16
		if x + psz > board.size.x:
			x = fx0
			y += psz + 16


# ============================================================ DOC-01 «Журнал дозировок» (6.3)

func _side_dose_journal() -> void:
	side.add_child(UiKit.label(Game.t("pz.doc01.step1"), UiKit.FONT_UI, UiKit.LAMP))
	var val := UiKit.label(str(int(input["shortfall"])), UiKit.FONT_UI, UiKit.LAMP)
	val.custom_minimum_size.x = 90
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var steps: Array = []
	for d in [-5, -1]:
		steps.append(_btn(str(d), false, func() -> void: input["shortfall"] = maxi(0, int(input["shortfall"]) + d), 80))
	steps.append(val)
	for d in [1, 5]:
		steps.append(_btn("+%d" % d, false, func() -> void: input["shortfall"] = mini(200, int(input["shortfall"]) + d), 80))
	side.add_child(_row(steps))
	side.add_child(UiKit.label(Game.t("pz.doc01.step2"), UiKit.FONT_UI, UiKit.LAMP))
	for row in Zone4.dose_rows(Game.data, level(), func(k: String, p: Dictionary) -> String: return Game.t(k, p)):
		var k := str(row[0])
		side.add_child(_btn(str(row[1]), str(input["dose"]) == k, func() -> void: input["dose"] = k))


func _draw_dose_journal() -> float:
	var text := Zone4.journal_text(Game.data, level(), func(k: String, p: Dictionary) -> String: return Game.t(k, p))
	# the moon by the heading «Снотворные капли» (DLG-DOCR-002; the support of the «sleep» row of DOC-02 on hard)
	board.draw_colored_polygon(SignDraw.crescent(Vector2(24, 30), 15, Vector2(31, 27), 13), UiKit.LAMP)
	return _lines(Vector2(50, 40), text)


# ============================================================ DOC-02 «Аптечка на пропорции» (6.4)

func _side_balance_lock() -> void:
	for w in _v.get("weights", []):
		var where := "box"
		if Array(input["left"]).has(w):
			where = "left"
		elif Array(input["right"]).has(w):
			where = "right"
		var lbl := "%s · %s" % [Game.t("unit.grams", {"n": int(w)}), Game.t("pz.doc02." + where)]   # EN-1
		side.add_child(_btn(lbl, where != "box", func() -> void: _cycle_weight(w), 0))


func _cycle_weight(w: Variant) -> void:
	if Array(input["left"]).has(w):
		input["left"].erase(w)
		input["right"].append(w)
	elif Array(input["right"]).has(w):
		input["right"].erase(w)
	else:
		input["left"].append(w)
	_save_progress()


## The prescription table under the glass (6.4): a pictogram per row (the moon — sleep, a crescent without a circle, not
## the sign Moon), the name (easy, normal; hard — the pictogram only), the parts and the dose from values. Easy: the
## «sleep» row under a ribbon. Below — the beam: the left arm 3 notches long, the right 1, pans at the ends.
func _draw_balance_lock() -> float:
	var y := 0.0
	var names := bool(_v.get("names", true))
	for r in _v.get("recipes", []):
		var nm := str(r.get("name", ""))
		var row_y := y + 40
		if bool(_v.get("ribbon", false)) and nm == "sleep":          # easy: the ribbon over the «sleep» row
			board.draw_rect(Rect2(Vector2(4, row_y - 32), Vector2(board.size.x - 20, 42)), Color(0.64, 0.28, 0.18, 0.55))
		_picto(Vector2(30, row_y - 11), nm, 15.0)
		# hard: no word — the pictogram stands for the name (values names: false)
		var t := Game.t("doc.kit.table.row", {"name": Game.t("kit.name." + nm) if names else "", "a": Zone4._num(r.get("a", "")),
			"b": Zone4._num(r.get("b", "")), "dose_g": Zone4._num(r.get("dose_g", ""))})
		if not names:
			t = t.trim_prefix(" — ").trim_prefix("— ").strip_edges()
		_txt(Vector2(60, row_y), t)
		y = row_y + 4
	var arms: Array = _v.get("arms", [3, 1])
	var pivot := Vector2(330, y + 110)
	var unit := 70.0
	var lsum := 0.0
	var rsum := 0.0
	for w in input["left"]:
		lsum += float(w)
	for w in input["right"]:
		rsum += float(w)
	var tilt := clampf((rsum * float(arms[1]) - lsum * float(arms[0])) * 0.02, -0.3, 0.3)
	var a := pivot + Vector2(-float(arms[0]) * unit, 0).rotated(tilt)
	var b := pivot + Vector2(float(arms[1]) * unit, 0).rotated(tilt)
	board.draw_line(pivot + Vector2(0, 8), pivot + Vector2(0, 90), UiKit.FOG, 6.0)     # the post
	board.draw_line(a, b, BRASS, 8.0)
	for k in range(1, int(arms[0]) + 1):                          # the notches: 3 on the left arm, 1 on the right
		var nk := pivot + Vector2(-k * unit, 0).rotated(tilt)
		board.draw_line(nk + Vector2(0, -12).rotated(tilt), nk + Vector2(0, 12).rotated(tilt), UiKit.INK, 3.0)
	for k in range(1, int(arms[1]) + 1):
		var nk := pivot + Vector2(k * unit, 0).rotated(tilt)
		board.draw_line(nk + Vector2(0, -12).rotated(tilt), nk + Vector2(0, 12).rotated(tilt), UiKit.INK, 3.0)
	_txt(pivot + Vector2(-float(arms[0]) * unit * 0.5 - 8, -22), str(int(arms[0])), TXT, UiKit.LAMP)
	_txt(pivot + Vector2(float(arms[1]) * unit * 0.5 - 8, -22), str(int(arms[1])), TXT, UiKit.LAMP)
	board.draw_circle(pivot, 9, UiKit.INK)
	for end in [[a, input["left"]], [b, input["right"]]]:          # the pans and the weights on them
		var c: Vector2 = end[0]
		board.draw_line(c, c + Vector2(0, 40), UiKit.FOG, 2.0)
		board.draw_arc(c + Vector2(0, 40), 34, 0, PI, 16, BRASS, 5.0)
		var wx := -20.0
		for w in end[1]:
			_weight_small(c + Vector2(wx, 52), int(w))
			wx += 22.0
	return pivot.y + 140


## A lock weight on a pan: a small brass block with its stamp.
func _weight_small(c: Vector2, mass: int) -> void:
	board.draw_rect(Rect2(c - Vector2(9, 22), Vector2(18, 22)), BRASS)
	_txt(c + Vector2(-8, -28), str(mass), TXT - 4, UiKit.LAMP)


## The pictograms of the prescription rows (class A).
func _picto(c: Vector2, name: String, r: float) -> void:
	var col := UiKit.LAMP
	match name:
		"sleep":                                                    # a crescent, no circle round it
			board.draw_colored_polygon(SignDraw.crescent(c, r, c + Vector2(r * 0.45, -r * 0.2), r * 0.85), col)
		"heart":
			board.draw_circle(c + Vector2(-r * 0.45, -r * 0.2), r * 0.5, col)
			board.draw_circle(c + Vector2(r * 0.45, -r * 0.2), r * 0.5, col)
			board.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.92, 0), c + Vector2(r * 0.92, 0), c + Vector2(0, r)]), col)
		"cough":
			for k in 3:
				board.draw_arc(c + Vector2(-r * 0.6, 0), r * (0.4 + k * 0.3), -0.7, 0.7, 8, col, 3.0)
		"fever":
			board.draw_line(c + Vector2(0, -r), c + Vector2(0, r * 0.4), col, 5.0)
			board.draw_circle(c + Vector2(0, r * 0.6), r * 0.35, col)
		"pain":
			board.draw_polyline(PackedVector2Array([c + Vector2(-r * 0.3, -r), c + Vector2(r * 0.3, -r * 0.1),
				c + Vector2(-r * 0.2, 0), c + Vector2(r * 0.3, r)]), col, 4.0)
		"stomach":
			board.draw_arc(c, r * 0.8, 0.3, TAU - 0.3, 20, col, 5.0)
		_:
			board.draw_circle(c, r * 0.4, col)


# ============================================================ GAL-02 «Часы-кукушка» (6.5)

func _side_cuckoo() -> void:
	var held := Zone4.held_weight(Game.state)
	side.add_child(UiKit.label(Game.t("item.doc_weight") + (": %d" % held if held > 0 else ""), UiKit.FONT_UI, UiKit.LAMP))


func _draw_cuckoo() -> void:
	var stamp := str(_v.get("stamp", "bottom")) != "none"
	var cw := int(_v.get("cuckoo_weight", 0))
	for i in 3:
		var x := 120.0 + i * 140
		board.draw_line(Vector2(x, 20), Vector2(x, 300), UiKit.FOG, 2.0)
		if i < 2 or (_done):
			_weight(Vector2(x, 340), cw, stamp)
		else:
			board.draw_arc(Vector2(x, 306), 10, 0, PI, 8, BRASS, 3.0)   # the empty hook
	var held := Zone4.held_weight(Game.state)
	if held > 0:
		_weight(Vector2(520, 340), held, true)


## A brass cylinder with a ring on top; the size follows the mass (the size is the honest support on every level).
func _weight(c: Vector2, mass: int, stamp: bool) -> void:
	var h := 30.0 + pow(float(maxi(mass, 1)), 1.0 / 3.0) * 6.0
	var w := h * 0.6
	board.draw_rect(Rect2(c - Vector2(w / 2, 0), Vector2(w, h)), BRASS)
	board.draw_arc(c - Vector2(0, 6), 7, 0, TAU, 12, BRASS, 3.0)
	if stamp:
		_txt(c + Vector2(-w / 2, h + 24), str(mass), TXT - 4, UiKit.LAMP)


# ============================================================ the doctor's scales (ACT-DOC-SCALES)

func _side_scales() -> void:
	var held := Zone4.held_weight(Game.state)
	for m in Zone4.doctor_set(Game.data, level()):
		var mm := int(m)
		side.add_child(_btn("%d" % mm, held == mm, func() -> void:
			Zone4.take_weight(Game.state, mm)
			Game.autosave()))                 # the weight in hand survives closing the game (QA zone 4 r1 N10)
	if held > 0:
		side.add_child(_btn(Game.t("pz.gal02.put_back"), false, func() -> void:
			Zone4.put_weight_back(Game.state)
			Game.autosave()))
	if Game.state.has("has.IT-CUCKOO-WEIGHT"):                    # hard: weigh the cuckoo's weight here
		side.add_child(UiKit.label(Game.t("pz.gal02.weigh"), UiKit.FONT_UI, UiKit.LAMP))
		var row: Array = []
		for m in Zone4.doctor_set(Game.data, level()):
			var mm := int(m)
			row.append(_btn(str(mm), Array(input["right"]).has(mm), func() -> void:
				if Array(input["right"]).has(mm):
					input["right"].erase(mm)
				else:
					input["right"].append(mm), 110))
			if row.size() == 3:
				side.add_child(_row(row))
				row = []
		if not row.is_empty():
			side.add_child(_row(row))


func _draw_scales() -> void:
	var x := 40.0
	for m in Zone4.doctor_set(Game.data, level()):
		_weight(Vector2(x, 60), int(m), true)
		x += 80
	if Game.state.has("has.IT-CUCKOO-WEIGHT"):
		var lv := Zone4.scales_level(Game.state, input["right"])
		var pivot := Vector2(300, 380)
		var t := 0.0 if lv else -0.2
		board.draw_line(pivot + Vector2(-160, 0).rotated(t), pivot + Vector2(160, 0).rotated(t), BRASS, 6.0)
		board.draw_circle(pivot, 8, UiKit.INK)
		_weight(pivot + Vector2(-160, 20).rotated(t), int(_v.get("cuckoo_weight", 0)), false)


## Tests / smoke: take a weight from the doctor's set (as the button does).
func take(mass: int) -> void:
	Zone4.take_weight(Game.state, mass)
	_refresh()


# ============================================================ CONS-03 «Полив по табличкам» (6.6)

func _side_valves() -> void:
	var row: Array = []
	for vv in Zone4Puzzles.cons03_valves(_v):
		var name := str(vv)
		row.append(_btn(name, Array(input["open"]).has(name), func() -> void:
			if Array(input["open"]).has(name):
				input["open"].erase(name)
			else:
				input["open"].append(name)
			_save_progress(), 96))
		if row.size() == 3:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))


## The watering chart (6.6): its title «Галочка — полито», the rule of every plant (text, values), the grid of the days
## 1…15 with the pencil ticks up to the 14th (Zone4Puzzles.cons03_ticks) — today's column empty; then the pipe scheme
## with Tarn's inscription «Лишний вентиль — течь» (QA zone 4 r1 С2).
func _draw_valves() -> float:
	var tr := func(k: String, p: Dictionary) -> String: return Game.t(k, p)
	var y := _lines(Vector2(10, 40), Game.t("doc.cons.schedule.title"), TXT, UiKit.LAMP)
	y = _lines(Vector2(10, y + 4), Zone4.schedule_text(Game.data, level(), tr))
	var today := int(_v.get("today", 15))
	var ticks := Zone4Puzzles.cons03_ticks(_v)
	var cell := minf(46.0, (board.size.x - 70.0) / today)
	var gx := 60.0
	y += 20
	for d in range(1, today + 1):                                  # the day numbers
		_txt(Vector2(gx + (d - 1) * cell + 4, y + 24), str(d), TXT - 6, UiKit.FOG)
	y += 34
	var plants: Array = ticks.keys()
	plants.sort()
	for p in plants:
		_txt(Vector2(14, y + 30), str(p), TXT, UiKit.IVORY)
		for d in range(1, today + 1):
			var r := Rect2(Vector2(gx + (d - 1) * cell, y), Vector2(cell, 40))
			board.draw_rect(r, Color(1, 1, 1, 0.25), false, 1.0)
			if Array(ticks[p]).has(d):                              # a pencil tick
				var o := r.position
				board.draw_polyline(PackedVector2Array([o + Vector2(cell * 0.22, 20), o + Vector2(cell * 0.42, 31),
					o + Vector2(cell * 0.8, 8)]), Color(0.75, 0.75, 0.72), 3.0)
		y += 40
	# the pipe scheme: the pump, the branches, the plants; Tarn's inscription under it
	y += 40
	_txt(Vector2(10, y), Game.t("cons.pipes.title"), TXT, UiKit.LAMP)
	y += 20
	var br := Zone4Puzzles.cons03_branches(_v)
	var keys: Array = br.keys()
	keys.sort()
	var x := 150.0
	board.draw_rect(Rect2(Vector2(50, y + 20), Vector2(40, 40)), UiKit.FOG)
	for b in keys:
		var on := Array(input["open"]).has(str(b))
		board.draw_line(Vector2(90, y + 40), Vector2(x, y + 100), UiKit.LAMP if on else UiKit.FOG, 4.0)
		_txt(Vector2(x - 10, y + 100), str(b), TXT, UiKit.LAMP)
		for i in Array(br[b]).size():
			var pl := str(int(br[b][i]))
			var px := Vector2(x - 60 + i * 60, y + 190)
			board.draw_line(Vector2(x, y + 108), px, UiKit.LAMP if on and Array(input["open"]).has(pl) else UiKit.FOG, 3.0)
			_txt(px + Vector2(-9, 36), pl, TXT, UiKit.IVORY)
		x += 230
	y += 270
	return _lines(Vector2(10, y), Game.t("cons.pipes.inscription"), TXT, UiKit.LAMP)


# ============================================================ MAZE-01 «Путь по знакам изгороди» (6.7)

## The way is laid on the plan itself: a tap on a fork joined to the last one by a hedge path walks there, a tap on the
## last fork steps back (QA zone 4 r1 К3: no service names F0…F12 to choose from).
func _side_maze_plan() -> void:
	side.add_child(_btn(Game.t("pz.maze01.clear"), false, func() -> void: input["route"] = ["G"], 0))


## The screen position of a plan node (MazePlanDraw — the same drawing as the plate of the close-up).
func plan_pos(n: String) -> Vector2:
	return MazePlanDraw.node_pos(Game.data, level(), n, Rect2(Vector2.ZERO, board.size))


## Tests / input: a tap on a plan node.
func tap_node(n: String) -> void:
	if locked() or _done:
		return
	var route: Array = input["route"]
	var here := str(route[route.size() - 1])
	if n == here and route.size() > 1:
		route.pop_back()
		_save_progress()
	elif not route.has(n):
		for x in Zone4Puzzles.maze_adj(_v.get("graph", {})).get(here, []):
			if str(x["to"]) == n:
				_step(n)
				break
	_refresh()


func _on_plan_input(ev: InputEvent) -> void:
	if mode != "maze_plan":
		return
	var tap: bool = ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT
	if not tap and not (ev is InputEventScreenTouch and ev.pressed):
		return
	var best := ""
	var bd := 40.0
	for n in _v.get("graph", {}).get("nodes", {}):
		var d := plan_pos(str(n)).distance_to(ev.position)
		if d < bd:
			bd = d
			best = str(n)
	if best != "":
		tap_node(best)


func _step(to: String) -> void:
	input["route"].append(to)
	_save_progress()
	if str(_v.get("check", "route")) == "per_fork":              # easy: a wrong fork is a dead end at once
		var ans: Array = _v.get("answer", [])
		var i: int = Array(input["route"]).size() - 1
		if i >= ans.size() or str(ans[i]) != to:
			_wrong(Zone4Puzzles._bad("dead_end", {"at": i}))
		elif to == "C":
			check()


func _draw_maze_plan() -> void:
	var route: Array = input["route"]
	var here := str(route[route.size() - 1])
	var next: Array = []
	for x in Zone4Puzzles.maze_adj(_v.get("graph", {})).get(here, []):
		if not route.has(str(x["to"])):
			next.append(str(x["to"]))
	MazePlanDraw.draw(_plan_marks, Game.data, level(), Rect2(Vector2.ZERO, board.size), route, next)


# ============================================================ CASE-02 «Юлиан и доктор» (6.8)
# zone 6: the board of CASE-03 «Кто такая Ида» on the same screen — keys from values key_prefix (pz.case03), the
#   multi-use chip types from values multi_use (the marks), the blanks any_of (brooch_proof).

## The key prefix of the board's strings (values key_prefix; CASE-02 — pz.case02).
func _kp() -> String:
	return str(_v.get("key_prefix", "pz.case02"))


func _chip_text(cid: String, typ: String) -> String:
	if cid.contains("@"):
		return cid.get_slice("@", 1)        # zone 8 (SEC-03): «t@22:40», «w@21:00» — the sheet shows the time only
	if typ == "time" or cid.contains(":"):
		return cid
	if str(_v.get("chip_keys", "")) != "":
		return Game.t(str(_v["chip_keys"]) + "." + cid)      # zone 8: chip.sec03.<chip>
	return Game.t(_kp() + ".chip." + cid)


## The sentence of a blank with the chip (or the gap) in it. Zone 8 (SEC-03): values sentence_keys give the phrase
## by the blank's id — its «…» is the gap.
func _sentence(bid: String, gap: String) -> String:
	var sk: Dictionary = _v.get("sentence_keys", {})
	if sk.has(bid):
		var s := Game.t(str(sk[bid]))
		return s.substr(0, s.length() - 1) + gap if s.ends_with("…") else s + " " + gap
	return Game.t(_kp() + ".s." + bid, {"gap": gap})


func _side_board() -> void:
	var own := Zone4.owned_fn(Game.state)
	var pool := Zone4Puzzles.case02_pool(_v, level(), own)
	var rows := Zone4Puzzles.case02_blanks(_v, own)
	for row in rows:
		var bid := str(row[1])
		var typ := str(row[2].get("type", ""))
		var chip := str(input["placed"].get(bid, ""))
		var label := _sentence(bid, _chip_text(chip, typ) if chip != "" else "____")
		var b := _btn(label, bid == _selected, func() -> void: _selected = "" if _selected == bid else bid, 0)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD
		side.add_child(b)
		if bid == _selected:
			var cs: Array = []
			for cid in pool:
				if str(pool[cid]) != typ:
					continue
				var c := str(cid)
				cs.append(_btn(_chip_text(c, typ), chip == c, func() -> void: _put_chip(bid, c), 0))
				if cs.size() == 2:
					side.add_child(_row(cs))
					cs = []
			if not cs.is_empty():
				side.add_child(_row(cs))


func _put_chip(bid: String, cid: String) -> void:
	# one chip — one place, except the time chips (6.8 v0.4)
	var typ := ""
	for t in _v.get("chips", {}):
		if Dictionary(_v["chips"][t]).has(cid):
			typ = str(t)
	if not Array(_v.get("multi_use", ["time"])).has(typ):
		for other in input["placed"].keys():
			if str(input["placed"][other]) == cid:
				input["placed"].erase(other)
	input["placed"][bid] = cid
	_selected = ""
	_save_progress()


## The report as it reads now (paragraph titles, the sentences with the chips in place).
func report_text() -> String:
	var own := Zone4.owned_fn(Game.state)
	var out: Array = []
	var para := ""
	for row in Zone4Puzzles.case02_blanks(_v, own):
		if str(row[0]) != para:
			para = str(row[0])
			if para != "verdict" and Game.data.raw.get("strings", {}).has("%s.%s.title" % [_kp(), para]):
				out.append(Game.t("%s.%s.title" % [_kp(), para]))
			# zone 9 (CASE-04 easy): a ready sentence without a blank in the paragraph (report.fixed — the gate line)
			for k in Dictionary(_v.get("report", {}).get("fixed", {})).get(para, []):
				out.append("  " + Game.t(str(k)))
		var bid := str(row[1])
		var chip := str(input["placed"].get(bid, ""))
		out.append("  " + _sentence(bid, _chip_text(chip, str(row[2].get("type", ""))) if chip != "" else "____"))
	return "\n".join(out)
