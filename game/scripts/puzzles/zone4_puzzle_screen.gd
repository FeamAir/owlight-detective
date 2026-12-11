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
const TITLE := {"door_oil": "item.oil_can", "torn_notes": "pz.cons02.assemble", "dose_journal": "doc.cord.journal.title",
	"balance_lock": "doc.kit.table.title", "cuckoo": "pz.gal02.hang", "valves": "cons.pipes.title",
	"maze_plan": "doc.maze.plan.title", "scales": "pz.gal02.take", "board": "pz.case02.report.title"}
const PAPER_A := Color(0.78, 0.86, 0.95)
const PAPER_B := Color(0.95, 0.9, 0.78)
const KRAFT := Color(0.62, 0.42, 0.22)
const BRASS := Color(0.69, 0.54, 0.24)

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
	if str(BG.get(mode, "")) != "":
		bg.texture = Game.data.texture("cu", str(BG[mode]))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.3, 0.3, 0.3)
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
	board.offset_left = 24; board.offset_top = 96; board.offset_bottom = -36 - UiKit.BIG_TAP
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	add_child(board)
	var scroll := TouchScroll.new()
	scroll.anchor_left = 0.62; scroll.anchor_right = 1.0; scroll.anchor_bottom = 1.0
	scroll.offset_right = -24; scroll.offset_top = 88; scroll.offset_bottom = -32 - UiKit.BIG_TAP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	side = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 6)
	scroll.add_child(side)
	info_label = UiKit.label("", UiKit.FONT_UI - 6, UiKit.FOG)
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


func _txt(pos: Vector2, s: String, size: int = 22, col: Color = UiKit.IVORY) -> void:
	board.draw_string(_font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _lines(pos: Vector2, text: String, size: int = 22, col: Color = UiKit.IVORY, step: float = 30.0) -> float:
	var y := pos.y
	for ln in text.split("\n"):
		_txt(Vector2(pos.x, y), ln, size, col)
		y += step
	return y


func _draw_board() -> void:
	if mode == "board":
		_lines(Vector2(10, 30), report_text(), 22)          # the report itself (CASE-02)
	elif has_method("_draw_" + mode):
		call("_draw_" + mode)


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
				var para := str(res["rule"])
				for row in Zone4Puzzles.case02_blanks(_v, Zone4.owned_fn(Game.state)):
					if str(row[0]) == para:
						input["placed"].erase(row[1])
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
		side.add_child(UiKit.label(Game.t("cu.cons_door." + part), UiKit.FONT_UI - 4, UiKit.LAMP))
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

func _side_torn_notes() -> void:
	var pieces := Zone4Puzzles.cons02_pieces(_v)
	var free: Array = []
	for p in pieces:
		if not input["placed"].has(p):
			free.append(p)
	side.add_child(UiKit.label("%d" % free.size(), UiKit.FONT_UI - 4, UiKit.FOG))
	var row: Array = []
	for i in pieces.size():
		var p: String = pieces[i]
		row.append(_btn(str(i + 1), p == _selected, func() -> void: _selected = "" if _selected == p else p, 88))
		if row.size() == 5:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))
	if _selected == "":
		return
	if bool(_v.get("rotate", false)):
		var tools: Array = [_btn(Game.t("pz.cons02.rotate"), false, func() -> void: _turn(_selected, 1, false), 220)]
		if bool(_v.get("flip", false)):
			tools.append(_btn(Game.t("pz.cons02.flip"), false, func() -> void: _turn(_selected, 0, true), 220))
		side.add_child(_row(tools))
	var g := Zone4Puzzles.cons02_grid(int(_v.get("pieces_a", 4)))
	for sheet in ["a", "b"]:
		var bs: Array = []
		for s in g.x * g.y:
			var taken := _piece_at(sheet, s)
			bs.append(_btn("%s%d" % ["I" if sheet == "a" else "II", s + 1], taken == _selected, func() -> void: _place(_selected, sheet, s), 96))
		side.add_child(_row(bs))
	side.add_child(_btn("↩", false, func() -> void:
		input["placed"].erase(_selected)
		_save_progress(), 96))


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
			pts.append(a.lerp(b, float(j + 1) / (prof.size() + 1)) + n * float(prof[j]) * sz * 0.04)
		pts.append(b)
		board.draw_polyline(pts, UiKit.INK, 3.0)


func _draw_torn_notes() -> void:
	var g := Zone4Puzzles.cons02_grid(int(_v.get("pieces_a", 4)))
	var sz := 96.0
	for si in 2:
		var sheet := "a" if si == 0 else "b"
		var o := Vector2(20 + si * (g.x * sz + 60), 30)
		_txt(o + Vector2(0, -6), "I" if si == 0 else "II", 24, UiKit.LAMP)
		for s in g.x * g.y:
			var at := o + Vector2((s % g.x) * sz, (s / g.x) * sz)
			if bool(_v.get("outline", false)):
				board.draw_rect(Rect2(at, Vector2(sz, sz)), Color(1, 1, 1, 0.25), false, 2.0)
			var p := _piece_at(sheet, s)
			if p != "":
				var pl: Dictionary = input["placed"][p]
				_draw_piece(p, at, sz, int(pl.get("rot", 0)), bool(pl.get("flip", false)))
	var pieces := Zone4Puzzles.cons02_pieces(_v)
	var fy := 60 + g.y * sz
	var x := 20.0
	for i in pieces.size():
		var p: String = pieces[i]
		if input["placed"].has(p):
			continue
		var r: Dictionary = input["rot"].get(p, {"rot": 0, "flip": false})
		var at := Vector2(x, fy)
		_draw_piece(p, at, 72, int(r.get("rot", 0)), bool(r.get("flip", false)))
		_txt(at + Vector2(4, 22), str(i + 1), 20, UiKit.MAPLE if p == _selected else UiKit.INK)
		x += 84
		if x > board.size.x - 80:
			x = 20.0
			fy += 84


# ============================================================ DOC-01 «Журнал дозировок» (6.3)

func _side_dose_journal() -> void:
	side.add_child(UiKit.label(Game.t("pz.doc01.step1"), UiKit.FONT_UI - 4, UiKit.LAMP))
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
	side.add_child(UiKit.label(Game.t("pz.doc01.step2"), UiKit.FONT_UI - 4, UiKit.LAMP))
	for row in Zone4.dose_rows(Game.data, level(), func(k: String, p: Dictionary) -> String: return Game.t(k, p)):
		var k := str(row[0])
		side.add_child(_btn(str(row[1]), str(input["dose"]) == k, func() -> void: input["dose"] = k))


func _draw_dose_journal() -> void:
	_lines(Vector2(10, 30), Zone4.journal_text(Game.data, level(), func(k: String, p: Dictionary) -> String: return Game.t(k, p)), 22)


# ============================================================ DOC-02 «Аптечка на пропорции» (6.4)

func _side_balance_lock() -> void:
	for w in _v.get("weights", []):
		var where := "box"
		if Array(input["left"]).has(w):
			where = "left"
		elif Array(input["right"]).has(w):
			where = "right"
		var lbl := "%s г · %s" % [str(int(w)), Game.t("pz.doc02." + where)]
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


func _draw_balance_lock() -> void:
	var y := _lines(Vector2(10, 30), Zone4.kit_table_text(Game.data, level(), func(k: String, p: Dictionary) -> String: return Game.t(k, p)), 22)
	var arms: Array = _v.get("arms", [3, 1])
	var pivot := Vector2(300, y + 120)
	var unit := 50.0
	var lsum := 0.0
	var rsum := 0.0
	for w in input["left"]:
		lsum += float(w)
	for w in input["right"]:
		rsum += float(w)
	var tilt := clampf((rsum * float(arms[1]) - lsum * float(arms[0])) * 0.02, -0.3, 0.3)
	var a := pivot + Vector2(-float(arms[0]) * unit, 0).rotated(tilt)
	var b := pivot + Vector2(float(arms[1]) * unit, 0).rotated(tilt)
	board.draw_line(a, b, BRASS, 6.0)
	board.draw_circle(pivot, 8, UiKit.INK)
	if bool(_v.get("ribbon", false)):                            # easy: the ribbon marks the long arm «1»
		_txt(a + Vector2(-10, -14), "1", 22, UiKit.MAPLE)
		_txt(b + Vector2(-6, -14), "3", 22, UiKit.MAPLE)
	_txt(a + Vector2(-30, 40), ", ".join(Array(input["left"]).map(func(x: Variant) -> String: return str(int(x)))), 22)
	_txt(b + Vector2(-10, 40), ", ".join(Array(input["right"]).map(func(x: Variant) -> String: return str(int(x)))), 22)


# ============================================================ GAL-02 «Часы-кукушка» (6.5)

func _side_cuckoo() -> void:
	var held := Zone4.held_weight(Game.state)
	side.add_child(UiKit.label(Game.t("item.doc_weight") + (": %d" % held if held > 0 else ""), UiKit.FONT_UI - 4, UiKit.LAMP))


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
		_txt(c + Vector2(-w / 2, h + 24), str(mass), 20, UiKit.LAMP)


# ============================================================ the doctor's scales (ACT-DOC-SCALES)

func _side_scales() -> void:
	var held := Zone4.held_weight(Game.state)
	for m in Zone4.doctor_set(Game.data, level()):
		var mm := int(m)
		side.add_child(_btn("%d" % mm, held == mm, func() -> void: Zone4.take_weight(Game.state, mm)))
	if held > 0:
		side.add_child(_btn(Game.t("pz.gal02.put_back"), false, func() -> void: Zone4.put_weight_back(Game.state)))
	if Game.state.has("has.IT-CUCKOO-WEIGHT"):                    # hard: weigh the cuckoo's weight here
		side.add_child(UiKit.label(Game.t("pz.gal02.weigh"), UiKit.FONT_UI - 4, UiKit.LAMP))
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


func _draw_valves() -> void:
	var y := _lines(Vector2(10, 30), Zone4.schedule_text(Game.data, level(), func(k: String, p: Dictionary) -> String: return Game.t(k, p)), 22)
	_txt(Vector2(10, y + 10), "15", 40, UiKit.MAPLE)                    # today (story): the 15th
	var br := Zone4Puzzles.cons03_branches(_v)
	var keys: Array = br.keys()
	keys.sort()
	var x := 120.0
	for b in keys:
		var on := Array(input["open"]).has(str(b))
		board.draw_line(Vector2(60, y + 60), Vector2(x, y + 100), UiKit.LAMP if on else UiKit.FOG, 4.0)
		_txt(Vector2(x - 8, y + 96), str(b), 22, UiKit.LAMP)
		for i in Array(br[b]).size():
			var p := str(int(br[b][i]))
			var px := Vector2(x - 40 + i * 40, y + 170)
			board.draw_line(Vector2(x, y + 104), px, UiKit.LAMP if on and Array(input["open"]).has(p) else UiKit.FOG, 2.0)
			_txt(px + Vector2(-6, 26), p, 22, UiKit.IVORY)
		x += 150


# ============================================================ MAZE-01 «Путь по знакам изгороди» (6.7)

func _side_maze_plan() -> void:
	var route: Array = input["route"]
	var here := str(route[route.size() - 1])
	var adj := Zone4Puzzles.maze_adj(_v.get("graph", {}))
	var row: Array = []
	for x in adj.get(here, []):
		var to := str(x["to"])
		if route.has(to):
			continue
		row.append(_btn(to, false, func() -> void: _step(to), 110))
		if row.size() == 3:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))
	side.add_child(_btn(Game.t("pz.maze01.clear"), false, func() -> void: input["route"] = ["G"], 0))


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
	var g: Dictionary = _v.get("graph", {})
	var nodes: Dictionary = g.get("nodes", {})
	var mx := 1.0
	var my := 1.0
	for n in nodes:
		mx = maxf(mx, float(nodes[n][0]))
		my = maxf(my, float(nodes[n][1]))
	var area := board.size - Vector2(80, 80)
	var pos := func(n: String) -> Vector2:
		return Vector2(40, 40) + Vector2(float(nodes[n][0]) / mx * area.x, float(nodes[n][1]) / my * area.y)
	var route: Array = input["route"]
	for e in g.get("edges", []):
		var a: Vector2 = pos.call(str(e["a"]))
		var b: Vector2 = pos.call(str(e["b"]))
		var on := false
		for i in route.size() - 1:
			if (str(route[i]) == str(e["a"]) and str(route[i + 1]) == str(e["b"])) or (str(route[i]) == str(e["b"]) and str(route[i + 1]) == str(e["a"])):
				on = true
		board.draw_line(a, b, UiKit.LAMP if on else Color(0.3, 0.45, 0.3), 5.0 if on else 3.0)
		# the sign on the post at the start of the branch (a third of the way from each end)
		if e.has("sa"):
			_sign(a.lerp(b, 0.28), str(e["sa"]), bool(e.get("ia", false)))
		if e.has("sb"):
			_sign(b.lerp(a, 0.28), str(e["sb"]), bool(e.get("ib", false)))
	for n in nodes:
		var c: Vector2 = pos.call(str(n))
		board.draw_circle(c, 16, UiKit.IVORY if not route.has(n) else UiKit.LAMP)
		_txt(c + Vector2(-14, 6), str(n), 16, UiKit.INK)


func _sign(c: Vector2, s: String, inverted: bool) -> void:
	board.draw_circle(c, 13, UiKit.INK)
	_txt(c + Vector2(-10, 5), Game.t("sign." + s).substr(0, 2), 14, UiKit.MAPLE if inverted else UiKit.LAMP)
	if inverted:
		board.draw_line(c + Vector2(-12, -12), c + Vector2(12, 12), UiKit.MAPLE, 2.0)


# ============================================================ CASE-02 «Юлиан и доктор» (6.8)

func _chip_text(cid: String, typ: String) -> String:
	if typ == "time" or cid.contains(":"):
		return cid
	return Game.t("pz.case02.chip." + cid)


func _side_board() -> void:
	var own := Zone4.owned_fn(Game.state)
	var pool := Zone4Puzzles.case02_pool(_v, level(), own)
	var rows := Zone4Puzzles.case02_blanks(_v, own)
	for row in rows:
		var bid := str(row[1])
		var typ := str(row[2].get("type", ""))
		var chip := str(input["placed"].get(bid, ""))
		var label := Game.t("pz.case02.s." + bid, {"gap": _chip_text(chip, typ) if chip != "" else "____"})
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
	if typ != "time":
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
			if para != "verdict":
				out.append(Game.t("pz.case02.%s.title" % para))
		var bid := str(row[1])
		var chip := str(input["placed"].get(bid, ""))
		out.append("  " + Game.t("pz.case02.s." + bid, {"gap": _chip_text(chip, str(row[2].get("type", ""))) if chip != "" else "____"}))
	return "\n".join(out)
