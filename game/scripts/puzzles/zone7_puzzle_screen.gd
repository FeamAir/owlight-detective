class_name Zone7PuzzleScreen
extends Zone6PuzzleScreen
## Blockout screens of the zone-7 puzzles (slice-07-spec v0.2, 6.1–6.9, 14.3 B1–B9; playable without art). The widgets
## of the zone-5/6 screens, a mode per node.screen: drive (WORK-04, the gears of the tray on the axles), hoist (PIER-02,
## the weights on the counterweight hook), shed_search (PIER-03, T08 in the corner by the door), depth_chart (PIER-04,
## the route of Tarn's caption on the chart), hatch (ARCH-01, an item from the bag), patent_chest (ARCH-02, five
## wheels), skylight (ARCH-03, the fragment on the patent by its pinholes), stove (ARCH-04, the scraps, then the
## comparison with the folder), tower_door (ARCH-05 v0.3, the old photograph(s) ↔ the tower from the fountain).
## Rules and answers: Zone7Puzzles (the same as the solvers of tools/zone7_data.py). Tests drive it with
## set_answer(Zone7Puzzles.solution(...)) + check().

const WOOD := Color(0.42, 0.3, 0.18)
const WATER := Color(0.2, 0.32, 0.4)
const IRON := Color(0.3, 0.3, 0.32)
const ACT7 := {"drive": "pz.work04.wind", "hoist": "pz.pier02.release", "depth_chart": "pz.pier04.mark",
	"patent_chest": "pz.arch02.open", "skylight": "pz.arch03.check", "stove": "pz.arch04.compare"}
const TAP_MODES := ["shed_search", "depth_chart", "tower_door"]
## QA zone 7 paint r1 С-5: the painted close-ups behind the screens (dimmed); the parts of a puzzle (the wheels of the
## lock, the fragment, the scraps) stay drawn by code over them. The search shows its picture itself, undimmed, and
## nothing behind it (Б-1: a dim copy beside it doubled the scene).
## Not here, on purpose: cu_shed_hoist (its notches are the hard set — 6, 9, 11, 12, 13 and the plain one; easy and
## normal have 3 and 5 weights) and cu_shed_map (the release piles; the test values differ) — a dimmed painting that
## shows other numbers than the puzzle would contradict it; those two keep the drawn screen.
const BG7 := {"shed_search": "", "hatch": "cu_gal_hatch", "patent_chest": "cu_arch_chest",
	"skylight": "cu_arch_skylight", "stove": "cu_arch_stove", "drive": "cu_work_automaton"}


func _build() -> void:
	super._build()
	if mode in TAP_MODES:
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_board_tap)
	if mode == "tower_door":
		_tower_layout()
	elif mode == "shed_search":
		_search_layout()


func _bg_name() -> String:
	return str(BG7.get(mode, super._bg_name()))


func _fresh() -> Dictionary:
	match mode:
		"drive":
			var ax: Array = []
			for i in int(_v.get("axles", 3)):
				ax.append(-1)
			return {"axles": ax, "stop": -1}
		"hoist":
			return {"hung": [], "needle": 0, "pole": "rest"}
		"shed_search":
			return {"found": [], "guess": {"run": 0, "step": 0}}
		"tower_door":
			return {"found": [], "mark": [], "tab": "old"}
		"depth_chart":
			return {"path": []}
		"patent_chest":
			return {"wheels": Array(_v.get("wheels_start", [0, 0, 0, 0, 0])).duplicate()}
		"skylight":
			return {"pos": Zone6Puzzles._pos(_v.get("start", {}))}
		"stove":
			var rot := {}
			for s in Zone7Puzzles.arch04_scraps(_v):
				rot[str(s["id"])] = int(s["rot"])
			return {"stage": 1, "rot": rot, "aside": [], "marked": []}
	return {}


func _on_open() -> void:
	match mode:
		"hoist":
			_say_once("DLG-SHED-020")
		"skylight":
			_say_once("DLG-ARCH-030")
		"tower_door":
			_say_once("DLG-ARCH-051")
			if Zone7Puzzles.arch05_answer_one(_v):
				var ans := add_action_button(Game.t("pz.arch05.answer"), 340)
				ans.pressed.connect(check)
		"patent_chest":
			_say("DLG-ARCH-021" if Game.state.clues.has("CL-PATENT-NO") else "DLG-ARCH-020")
	var key := str(ACT7.get(mode, ""))
	if key != "" and not (mode == "skylight" and str(_v.get("check", "button")) == "snap_auto"):
		var act := add_action_button(Game.t(key), 340)
		act.pressed.connect(check)
	_stage_ui()


func _stage_ui() -> void:
	if mode == "stove" and _action:
		_action.visible = not _done and int(input.get("stage", 1)) == 2


func _review() -> void:
	begin_review()
	if mode != "hatch":
		set_answer(Zone7Puzzles.solution(Game.data, pz, level()))
	_refresh()


func _refresh() -> void:
	_clear_side()
	call("_side_" + mode)
	if info_label.get_parent() == null:
		side.add_child(info_label)
	board.queue_redraw()
	_stage_ui()


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"drive":
			res = Zone7Puzzles.work04_check(_v, input["axles"])
			input["stop"] = -1 if res["ok"] else int(res["params"].get("n", 1)) - 1
		"hoist":
			res = Zone7Puzzles.pier02_check(_v, input["hung"])
			input["pole"] = "down" if res["ok"] else ("stop" if res["rule"] == "lighter" else "stuck")
			input["needle"] = 0 if res["ok"] else int(res["params"].get("diff", 0)) * (-1 if res["rule"] == "lighter" else 1)
		"shed_search":
			if Zone7Puzzles.pier03_done(_v, input["found"]):
				finish("pz.solved_generic")
			return
		"tower_door":
			if not Zone7Puzzles.arch05_answer_one(_v):
				if Zone7Puzzles.arch05_done(_v, input["found"]):
					finish("pz.solved_generic")
				return
			if Array(input["mark"]).size() != 2:
				return                                     # «Ответить» without a mark: nothing to answer
			# the difference the mark was put on, resolved on the screen at the tap (≥ 48 dp — tap_board)
			res = Zone7Puzzles.arch05_check_spot(_v, str(input.get("mark_spot", "")))
		"depth_chart":
			if Zone7Puzzles.pier04_check(_v, input["path"])["ok"]:
				finish("pz.solved_generic")
			else:
				input["path"] = []                 # a bonus: the marks come off, no price (6.10)
				_save_progress()
				_refresh()
			return
		"patent_chest":
			res = Zone7Puzzles.arch02_check(_v, input["wheels"])
		"skylight":
			res = Zone7Puzzles.arch03_check(_v, input["pos"])
		"stove":
			if int(input["stage"]) == 1:
				if Zone7Puzzles.arch04_assembled(_v, input["rot"], input["aside"]):
					input["stage"] = 2
					_say("DLG-ARCH-041")
					_save_progress()
					_refresh()
				return
			res = Zone7Puzzles.arch04_check(_v, input["marked"])
		_:
			return
	if res["ok"]:
		_save_progress()
		finish("pz.solved_generic")
		return
	_wrong(res)


func _auto_check() -> void:
	if _done:
		return
	if mode == "skylight" and str(_v.get("check", "button")) == "snap_auto":
		if Zone7Puzzles.arch03_fits(_v, input["pos"]):
			finish("pz.solved_generic")


func _wrong(res: Dictionary) -> void:
	fb_params = res.get("params", {})
	wrong(str(res["rule"]))
	match mode:
		"drive", "hoist", "patent_chest", "hatch":
			lock_pause()                               # the mechanism settles back: 3 → 6 → 10 s
		"skylight":
			lock_pause()
			input["pos"] = Zone6Puzzles._pos(_v.get("start", {}))
		"tower_door":
			lock_pause()                               # hard: «Ответить» on a wrong mark — 3 → 6 → 10 s (6.9)
			input["mark"] = []
			input["mark_spot"] = ""
		"stove":
			if res["rule"] == "same_field":
				input["marked"].erase(str(res["params"].get("field", "")))
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of Zone7Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"drive":
			input["axles"] = Array(ans).duplicate()
		"hoist":
			input["hung"] = Array(ans).duplicate()
		"shed_search":
			input["found"] = Array(ans).duplicate()
		"tower_door":
			if ans is Vector2:
				input["mark"] = [(ans as Vector2).x, (ans as Vector2).y]
				input["mark_spot"] = Zone7Puzzles.arch05_spot_at(_v, ans)
			else:
				input["found"] = Array(ans).duplicate()
		"depth_chart":
			input["path"] = Array(ans).duplicate(true)
		"hatch":
			if not _done:
				apply_item(str(ans))
			return
		"patent_chest":
			input["wheels"] = Array(ans).duplicate()
		"skylight":
			input["pos"] = Dictionary(ans).duplicate(true)
		"stove":
			for s in Zone7Puzzles.arch04_scraps(_v):
				input["rot"][str(s["id"])] = 0
				if bool(s["foreign"]) and not input["aside"].has(str(s["id"])):
					input["aside"].append(str(s["id"]))
			input["stage"] = 2
			input["marked"] = Array(ans).duplicate()
	_refresh()


func _on_confidence_reset() -> void:
	if mode == "stove":
		input["marked"] = []                           # the scraps stay assembled — only the comparison starts again
	else:
		input = _fresh()
	_refresh()


func _on_board_tap(ev: InputEvent) -> void:
	if mode == "tower_door" and _gui_zoom(ev):
		return                                         # the zoom works on a solved screen too
	if _done or locked():
		return
	var pos := Vector2.ZERO
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
	elif ev is InputEventScreenTouch and ev.pressed:
		pos = ev.position
	else:
		return
	tap_board(pos)


## A tap on the left picture (tests call it with a board position).
func tap_board(pos: Vector2) -> void:
	match mode:
		"shed_search":
			# QA zone 7 paint r1 Б-1: the painted corner; a target is found by a tap on its thing (radius never below
			# 48 dp); anything else finds nothing (spec 6.3: no penalty)
			if locked():
				return
			var sr := _search_rect()
			var s := Zone7Puzzles.pier03_spot_near(_v, _frac(sr, pos), sr.size, UiKit.TAP * 0.5)
			if s == "":
				# decision 70a: N / H — empty taps in a row → a growing pause (no mistake counted) and Clara's thought
				# on the card in the bottom row (QA r2: the narrow side column needed scrolling)
				var pause := Zone7Puzzles.pier03_guess(_v, _guess_st())
				_save_progress()
				if pause > 0.0:
					lock_pause(pause)
					show_feedback({"line": "FB-PIER03-GUESS"})
					Audio.play_line("FB-PIER03-GUESS")
				return
			if s != "" and not input["found"].has(s):
				Zone7Puzzles.pier03_guess(_v, _guess_st(), true)
				input["found"].append(s)
				_say(str(_v.get("spots", {}).get(s, {}).get("line", "")))
				_save_progress()
				_refresh()
				check()
		"tower_door":
			var rs := _photo_rects()
			if not (rs[1] as Rect2).has_point(pos):
				return                                     # the marks go on the right picture («сейчас»)
			var f := _zoom_frac(rs[1], pos)
			# QA z7 r1: the hit radius in screen px — never below 48 dp, whatever the picture's size and zoom
			var s2 := Zone7Puzzles.arch05_spot_near(_v, f, (rs[1] as Rect2).size * _zoom, UiKit.TAP * 0.5)
			if Zone7Puzzles.arch05_answer_one(_v):
				input["mark"] = [f.x, f.y]                 # one mark; «Ответить» checks it
				input["mark_spot"] = s2
				_save_progress()
				_refresh()
				return
			if s2 != "" and not input["found"].has(s2):
				input["found"].append(s2)
				_save_progress()
				_refresh()
				check()
		"depth_chart":
			var c := _chart_cell(pos)
			if c.x >= 0:
				input["path"].append([c.x, c.y])
				_save_progress()
				_refresh()


## PIER-03: the run of empty taps and the step of the pause (decision 70a), in the progress (a reopened screen keeps it).
func _guess_st() -> Dictionary:
	if typeof(input.get("guess")) != TYPE_DICTIONARY:
		input["guess"] = {"run": 0, "step": 0}
	return input["guess"]


func _on_lock_end() -> void:
	super._on_lock_end()
	if mode == "shed_search":
		hide_card()


func _frac(r: Rect2, p: Vector2) -> Vector2:
	return Vector2((p.x - r.position.x) / maxf(r.size.x, 1.0), (p.y - r.position.y) / maxf(r.size.y, 1.0))


## Where a spot of the search / the comparison lies on the board (tests tap there).
func spot_pos(key: String) -> Vector2:
	if mode == "shed_search":
		var at: Array = _v.get("spots", {}).get(key, {}).get("at", [0, 0])
		var r := _search_rect()
		return r.position + Vector2(float(at[0]) * r.size.x, float(at[1]) * r.size.y)
	if mode == "tower_door":
		return _zoom_pos(_photo_rects()[1], Zone7Puzzles.spot_frac(_v, key))
	return Vector2.ZERO


## The centre of a chart cell on the board (tests).
func cell_pos(c: Array) -> Vector2:
	var cs := _chart_cs()
	return _chart_org() + Vector2((int(c[0]) + 0.5) * cs, (int(c[1]) + 0.5) * cs)


# ============================================================ WORK-04 «Автомат-привратник» (6.1)

func _tray() -> Array:
	return Zone7Puzzles._ints(_v.get("tray", []))


func _side_drive() -> void:
	var dr: Dictionary = _v.get("drawing", {})
	# what the drawing on the wall says (SNAP-WORK-DRIVE); on hard the bottom is torn — Ida's gear cards when read
	var txt := ""
	if dr.has("teeth"):
		txt = "  ".join(Zone7Puzzles._ints(dr["teeth"]).map(func(x: int) -> String: return str(x)))
	else:
		var sums := Zone7Puzzles._ints(dr.get("sums", dr.get("wall", [])))
		if dr.has("ida_cards") and Game.state.documents.has("DOC-IDA-GEARCARDS"):
			sums += Zone7Puzzles._ints(dr["ida_cards"])
		txt = "S " + "  ".join(sums.map(func(x: int) -> String: return "· %d ·" % x))
		if dr.has("ida_cards") and not Game.state.documents.has("DOC-IDA-GEARCARDS"):
			txt += "  …"
	side.add_child(_row_label(txt, TXT - 2, UiKit.LAMP))
	var used: Array = input["axles"]
	var bs: Array = []
	var tray := _tray()
	for i in tray.size():
		var idx := i
		var b := _btn(str(tray[i]), used.has(idx), func() -> void:
			if used.has(idx):
				input["axles"][used.find(idx)] = -1
			else:
				var free := Array(input["axles"]).find(-1)
				if free >= 0:
					input["axles"][free] = idx
			input["stop"] = -1
			_save_progress(), 96)
		b.name = "gear_%d" % i
		bs.append(b)
		if bs.size() == 4:
			side.add_child(_row(bs))
			bs = []
	if not bs.is_empty():
		side.add_child(_row(bs))


func _draw_drive() -> void:
	var n := int(_v.get("axles", 3))
	var y := board.size.y * 0.45
	var step := minf(140.0, (board.size.x - 160.0) / maxf(n, 1))
	var drum := Vector2(70, y)
	board.draw_circle(drum, 46, BRASS_DARK)
	_txt(drum + Vector2(-18, 10), str(int(_v.get("drum", 0))), TXT, UiKit.IVORY)
	var tray := _tray()
	var stop := int(input.get("stop", -1))
	for i in n:
		var c := Vector2(160 + i * step, y + (36 if i % 2 == 1 else -36))
		var g := int(input["axles"][i])
		board.draw_circle(c, 8, IRON)
		_txt(c + Vector2(-10, 70), char(65 + i), TXT - 6, UiKit.FOG)
		if g >= 0 and g < tray.size():
			board.draw_arc(c, 18 + int(tray[g]) * 0.9, 0, TAU, 40, BRASS, 6.0)
			_txt(c + Vector2(-14, 8), str(tray[g]), TXT - 4, UiKit.IVORY)
		if stop == i:
			board.draw_arc(c, 60, 0, TAU, 40, UiKit.MAPLE, 4.0)      # easy: where the drive stops (break_point)
	var arm := Vector2(160 + n * step, y - 120)
	board.draw_rect(Rect2(arm, Vector2(24, 120 if not _done else 60)), IRON)


# ============================================================ PIER-02 «Подъёмник в сарае» (6.2)

func _weights() -> Array:
	return Zone7Puzzles._ints(_v.get("weights", []))


func _notches(w: int) -> String:
	if _v.get("unmarked") != null and w == int(_v["unmarked"]):
		return "—"
	return str(w)


func _side_hoist() -> void:
	side.add_child(_row_label(Game.t("pz.hoist.hook"), TXT - 4, UiKit.FOG))
	var ws := _weights()
	var bs: Array = []
	for i in ws.size():
		var idx := i
		var b := _btn(_notches(int(ws[i])), input["hung"].has(idx), func() -> void:
			if input["hung"].has(idx):
				input["hung"].erase(idx)
			else:
				input["hung"].append(idx)
			input["pole"] = "rest"
			input["needle"] = 0
			_save_progress(), 110)
		b.name = "weight_%d" % i
		bs.append(b)
		if bs.size() == 3:
			side.add_child(_row(bs))
			bs = []
	if not bs.is_empty():
		side.add_child(_row(bs))


## Notches in fives (four strokes and a slash); `per_row` groups in a row, then the next row — a weight's notches stay
## on its own plate (QA zone 7 r1: 11, 12 and 13 ran into each other on the shelf).
func _tally(pos: Vector2, n: int, col: Color, per_row: int = 99) -> void:
	for k in n:
		var g := k / 5
		var gx := pos.x + (g % per_row) * TALLY_GROUP
		var y := pos.y + (g / per_row) * TALLY_ROW
		if k % 5 == 4:
			board.draw_line(Vector2(gx - 3, y + 15), Vector2(gx + 3 * TALLY_STROKE + 3, y + 1), col, 2.0)
		else:
			board.draw_line(Vector2(gx + (k % 5) * TALLY_STROKE, y), Vector2(gx + (k % 5) * TALLY_STROKE, y + 16), col, 2.0)


const TALLY_STROKE := 6.0
const TALLY_GROUP := 34.0               # a group of five and the gap after it
const TALLY_ROW := 22.0


## Rows of notches of the heaviest marked weight on a plate of the shelf (two groups of five in a row).
func _tally_rows(ws: Array) -> int:
	var rows := 1
	for w in ws:
		if _notches(int(w)) != "—":
			rows = maxi(rows, int(ceil(ceil(int(w) / 5.0) / 2.0)))
	return rows


func _draw_hoist() -> void:
	board.draw_rect(Rect2(Vector2(20, 30), Vector2(board.size.x - 40, 22)), WOOD)          # the beam
	_tally(Vector2(40, 60), int(_v.get("pole", 0)), UiKit.IVORY)                           # the pole's weight, cut in
	var py := 150.0 if str(input.get("pole", "rest")) == "rest" else (230.0 if input["pole"] != "stuck" else 140.0)
	if _done:
		py = 300.0
	board.draw_rect(Rect2(Vector2(60, py), Vector2(420, 12)), WOOD)                         # the pole on its slings
	board.draw_rect(Rect2(Vector2(470, py - 8), Vector2(16, 28)), IRON)                     # the hook
	var hx := board.size.x - 160.0
	board.draw_line(Vector2(hx, 52), Vector2(hx, 200), IRON, 2.0)                           # the counterweight rope
	var ws := _weights()
	var y := 210.0
	for i in input["hung"]:
		board.draw_rect(Rect2(Vector2(hx - 30, y), Vector2(60, 22)), IRON)
		y += 24
	if level() == "easy" and int(input.get("needle", 0)) != 0:
		_txt(Vector2(hx - 60, 120), ("%+d" % int(input["needle"])), TXT, UiKit.LAMP)        # the needle of the hoist
	var ph := 14.0 + _tally_rows(ws) * TALLY_ROW
	for i in ws.size():                                                                      # the shelf
		var p := Vector2(40 + i * 100, board.size.y - 34 - ph)
		if not input["hung"].has(i):
			board.draw_rect(Rect2(p, Vector2(80, ph)), IRON)
			if _notches(int(ws[i])) != "—":
				_tally(p + Vector2(8, 8), int(ws[i]), UiKit.IVORY, 2)


# ============================================================ PIER-03 «Где ночевало пальто» (6.3)

## The painted corner by the door (cu_shed_search, spec 6.3) as large as the board allows, its own aspect.
func _search_rect() -> Rect2:
	var tex := Game.data.texture("cu", "cu_shed_search")
	var asp := 1600.0 / 720.0
	if tex != null and tex.get_height() > 0:
		asp = float(tex.get_width()) / tex.get_height()
	var w := board.size.x - 20.0
	var h := minf(w / asp, board.size.y - 20.0)
	w = h * asp
	return Rect2(Vector2(10.0 + maxf(0.0, (board.size.x - 20.0 - w) * 0.5), 10.0), Vector2(w, h))


## A wider board for the picture; the side column has the silhouettes of what to find (and the counter on Л / Н).
func _search_layout() -> void:
	board.anchor_right = 0.78
	var scroll := side.get_parent().get_parent() as Control
	if scroll:
		scroll.anchor_left = 0.8


func _side_shed_search() -> void:
	if bool(_v.get("counter", false)):
		side.add_child(_row_label(Game.t("pz.shed.found", {"n": input["found"].size(),
			"m": Zone7Puzzles.pier03_targets(_v).size()}), TXT - 2, UiKit.LAMP))
	side.add_child(SearchSilhouettes.new().setup(Zone7Puzzles.pier03_targets(_v), input["found"]))


var _search_tex: Texture2D                     # held: a texture only drawn (not in a node) is freed before it shows


func _draw_shed_search() -> void:
	var r := _search_rect()
	if _search_tex == null:
		_search_tex = Game.data.texture("cu", "cu_shed_search")
	var tex := _search_tex
	if tex != null:
		board.draw_texture_rect(tex, r, false)
	else:
		board.draw_rect(r, Color(0.24, 0.2, 0.15))
	board.draw_rect(r, Color(0.3, 0.26, 0.2), false, 2.0)
	var spots: Dictionary = _v.get("spots", {})
	for f in input["found"]:                                                                 # only what was found
		var at2: Array = spots.get(str(f), {}).get("at", [0, 0])
		var c := r.position + Vector2(float(at2[0]) * r.size.x, float(at2[1]) * r.size.y)
		board.draw_arc(c, maxf(26.0, UiKit.TAP * 0.4), 0, TAU, 40, UiKit.LAMP, 4.0)


## The list of what to find (spec 6.3 «список-силуэты», class A — no words): one drawn sign per target, dim until
## found. The signs are simple shapes of the things (a hook, a tuft of wool, the ring of a hat, the bolt of the gate,
## a drop, a footprint, the net, a bit of string).
class SearchSilhouettes extends Control:
	const CELL := 76.0
	const PER_ROW := 3
	var targets: Array = []
	var found: Array = []

	func setup(t: Array, f: Array) -> SearchSilhouettes:
		targets = t
		found = f
		var rows := int(ceil(t.size() / float(PER_ROW)))
		custom_minimum_size = Vector2(PER_ROW * CELL, rows * CELL)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		return self

	func _draw() -> void:
		for i in targets.size():
			var k := str(targets[i])
			var c := Vector2((i % PER_ROW + 0.5) * CELL, (i / PER_ROW + 0.5) * CELL)
			var on := found.has(k)
			draw_rect(Rect2(c - Vector2(CELL, CELL) * 0.45, Vector2(CELL, CELL) * 0.9), Color(0.1, 0.09, 0.08, 0.8))
			draw_rect(Rect2(c - Vector2(CELL, CELL) * 0.45, Vector2(CELL, CELL) * 0.9),
				UiKit.LAMP if on else Color(0.45, 0.4, 0.33), false, 2.0)
			_sign(k, c, UiKit.LAMP if on else Color(0.62, 0.58, 0.5))

	func _sign(k: String, c: Vector2, col: Color) -> void:
		match k:
			"hook_dry":                                   # a hook
				draw_line(c + Vector2(0, -22), c + Vector2(0, 6), col, 4.0)
				draw_arc(c + Vector2(-8, 6), 8, 0, PI, 16, col, 4.0)
			"fibres":                                     # a tuft of wool on a nail
				draw_line(c + Vector2(-16, -10), c + Vector2(16, -10), col, 3.0)
				for j in 5:
					draw_line(c + Vector2(-10 + j * 5, -8), c + Vector2(-14 + j * 7, 14), col, 2.0)
			"hat_circle":                                 # the dry ring of a hat in the dust
				draw_arc(c, 18, 0, TAU, 32, col, 4.0)
				draw_arc(c, 9, 0, TAU, 24, col, 2.0)
			"water_gate":                                 # the bolt and the web from it to the frame
				draw_rect(Rect2(c + Vector2(-18, -6), Vector2(36, 12)), col, false, 3.0)
				draw_line(c + Vector2(6, -6), c + Vector2(22, -22), col, 1.5)
				draw_line(c + Vector2(10, -6), c + Vector2(22, -14), col, 1.5)
				draw_line(c + Vector2(14, -20), c + Vector2(20, -10), col, 1.5)
			"no_drips":                                   # a drop, struck through: no drips
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -20), c + Vector2(10, 4), c + Vector2(0, 12),
					c + Vector2(-10, 4)]), col)
				draw_line(c + Vector2(-18, 16), c + Vector2(18, -18), Color(0.1, 0.09, 0.08), 4.0)
				draw_line(c + Vector2(-18, 16), c + Vector2(18, -18), col, 2.0)
			"threshold":                                  # a footprint on the sill
				draw_line(c + Vector2(-24, 18), c + Vector2(24, 18), col, 3.0)
				draw_circle(c + Vector2(0, 0), 9, col)
				for j in 3:
					draw_circle(c + Vector2(-7 + j * 7, -14), 3, col)
			"net_pressed":                                # the net with a dent
				for j in 4:
					draw_line(c + Vector2(-20 + j * 13, -20), c + Vector2(-20 + j * 13, 20), col, 1.5)
					draw_line(c + Vector2(-20, -20 + j * 13), c + Vector2(20, -20 + j * 13), col, 1.5)
				draw_arc(c + Vector2(4, 4), 10, PI * 0.2, PI * 1.2, 16, col, 4.0)
			"string":                                     # a bit of string, tied on the hook
				var pts := PackedVector2Array()
				for j in 9:
					pts.append(c + Vector2(-20 + j * 5, sin(j * 1.3) * 8))
				draw_polyline(pts, col, 3.0)
			_:
				draw_circle(c, 10, col)


# ============================================================ PIER-04 «Карта глубин» (6.4)

func _chart_cs() -> float:
	var g: Array = _v.get("grid", [8, 6])
	return minf((board.size.x - 40) / int(g[0]), (board.size.y - 60) / int(g[1]))


func _chart_org() -> Vector2:
	return Vector2(20, 40)


func _chart_cell(p: Vector2) -> Vector2i:
	var g: Array = _v.get("grid", [8, 6])
	var q := (p - _chart_org()) / _chart_cs()
	if q.x < 0 or q.y < 0 or q.x >= int(g[0]) or q.y >= int(g[1]):
		return Vector2i(-1, -1)
	return Vector2i(int(q.x), int(q.y))


func _side_depth_chart() -> void:
	side.add_child(_row_label(Game.t("chart.route.title"), TXT - 4, UiKit.LAMP))
	var l := UiKit.label(Zone7.route_text(Game.data, Zone7Puzzles.pier04_steps_on_chart(_v), Game.t)
		+ ("" if not Zone7Puzzles.pier04_tail(_v).is_empty() else "\n" + Game.t("map.route.end")), TXT - 6, UiKit.IVORY)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	side.add_child(l)
	side.add_child(_btn(Game.t("pz.pier04.clear"), false, func() -> void:
		input["path"] = []
		_save_progress(), 260))


func _draw_depth_chart() -> void:
	var g: Array = _v.get("grid", [8, 6])
	var cs := _chart_cs()
	var org := _chart_org()
	var shore := int(_v.get("shore_row", int(g[1]) - 1))
	for x in int(g[0]):
		for y in int(g[1]):
			board.draw_rect(_cell_rect(org, cs, x, y), Color(0.7, 0.62, 0.45) if y >= shore else WATER)
			if level() != "hard":
				board.draw_rect(_cell_rect(org, cs, x, y), Color(1, 1, 1, 0.15), false, 1.0)
	for c in _v.get("jetty", []):
		board.draw_rect(_cell_rect(org, cs, int(c[0]), int(c[1])).grow(-cs * 0.3), WOOD)
	var isl: Array = _v.get("islet", [0, 0])
	board.draw_circle(_cell_rect(org, cs, int(isl[0]), int(isl[1])).get_center(), cs * 0.35, Color(0.35, 0.5, 0.3))
	var sp: Dictionary = _v.get("sign_pile", {})
	var sa: Array = sp.get("at", [0, 0])
	_mark(_cell_rect(org, cs, int(sa[0]), int(sa[1])).get_center(), cs * 0.25, str(sp.get("sign", "owl")), UiKit.INK, BRASS)
	var piles: Dictionary = _v.get("piles", {})
	for n in piles:
		var c2: Vector2 = _cell_rect(org, cs, int(piles[n][0]), int(piles[n][1])).get_center()
		board.draw_circle(c2, cs * 0.16, WOOD)
		_txt(c2 + Vector2(cs * 0.18, -cs * 0.12), str(n), TXT - 8, UiKit.IVORY)
	var dep: Dictionary = _v.get("depths", {})
	for k in dep:
		var xy := str(k).split(",")
		_txt(_cell_rect(org, cs, int(xy[0]), int(xy[1])).position + Vector2(4, cs - 6), str(dep[k]), TXT - 10, UiKit.FOG)
	var end: Array = Array(_v.get("jetty", [[0, 0]])).back()
	_txt(_cell_rect(org, cs, int(end[0]), int(end[1])).position + Vector2(4, 18), str(_v.get("depth_at_pier", "")) \
		+ " " + Game.t("map.depth_unit"), TXT - 10, UiKit.IVORY)
	var prev := Vector2(-1, -1)
	for p in input["path"]:
		var c3: Vector2 = _cell_rect(org, cs, int(p[0]), int(p[1])).get_center()
		board.draw_circle(c3, 8, UiKit.MAPLE)
		if prev.x >= 0:
			board.draw_line(prev, c3, UiKit.MAPLE, 3.0)
		prev = c3
	var oy := org.y + int(g[1]) * cs + 6
	for i in Array(_v.get("oars", [])).size():                                              # the board of oars
		_txt(Vector2(org.x + i * 60, oy + 14), "%s ||" % str(_v["oars"][i]), TXT - 8, UiKit.FOG)


# ============================================================ ARCH-01 «Люк в потолке» (6.5)

func apply_item(item: String) -> void:
	if mode != "hatch":
		super.apply_item(item)
		return
	if _done or locked():
		return
	if item == str(_v.get("item", "IT-HOOK-POLE")):
		finish("pz.solved_generic")
	else:
		_wrong({"ok": false, "rule": "wrong_item", "params": {}})


func _side_hatch() -> void:
	if not _done:
		_side_items()


## QA zone 7 paint r2 (2): the hatch and its ring are on the painted cu_gal_hatch behind the board — the drawn ceiling
## and ring stood elsewhere and showed the hatch twice; the board draws nothing here, the screen is the items to try.
func _draw_hatch() -> void:
	pass


# ============================================================ ARCH-02 «Сундук с патентами» (6.6)

func _side_patent_chest() -> void:
	var w: Array = input["wheels"]
	for i in w.size():
		var idx := i
		side.add_child(_row([_row_label("%d." % (i + 1)), _row_label(str(int(w[i])), TXT, UiKit.LAMP),
			_btn("▲", false, func() -> void:
				input["wheels"][idx] = posmod(int(input["wheels"][idx]) + 1, 10)
				_save_progress(), 84),
			_btn("▼", false, func() -> void:
				input["wheels"][idx] = posmod(int(input["wheels"][idx]) - 1, 10)
				_save_progress(), 84)]))


func _draw_patent_chest() -> void:
	board.draw_rect(Rect2(Vector2(40, 60), Vector2(board.size.x - 80, 300)), WOOD)
	_lines(Vector2(80, 110), Game.t("plate.chest"), TXT - 4, UiKit.IVORY)
	_mark(Vector2(board.size.x - 140, 120), 30, "owl_circle", UiKit.INK, BRASS)
	var w: Array = input["wheels"]
	for i in w.size():
		var r := Rect2(Vector2(80 + i * 90, 240), Vector2(70, 90))
		board.draw_rect(r, BRASS)
		_txt(r.position + Vector2(24, 58), str(int(w[i])), TXT + 4, UiKit.INK)


# ============================================================ ARCH-03 «Патент на просвет» (6.7)

func _side_skylight() -> void:
	if not _done:
		_side_mover("pos", true)


func _draw_skylight() -> void:
	var g: Array = _v.get("grid", [7, 7])
	var gx := int(g[0])
	var gy := int(g[1])
	# QA zone 7 r1 Б-3: the board as tall as the screen allows, the pinholes and the fragment's signs large enough to
	# see on a phone; the fragment is a tracing sheet with all its signs, also where it hangs past the grid
	var cs := minf((board.size.x - 20) / gx, (board.size.y - 20) / gy)
	var org := Vector2(10, 10) + Vector2(maxf(0.0, (board.size.x - 20 - gx * cs) * 0.5), 0)
	board.draw_rect(Rect2(org, Vector2(gx, gy) * cs), PAPER)
	for x in gx:
		for y in gy:
			board.draw_rect(_cell_rect(org, cs, x, y), Color(0.3, 0.28, 0.22, 0.25), false, 1.0)
	var pin_r := maxf(6.0, cs * 0.09)
	for p in Zone7Puzzles.arch03_pins(_v):                                                   # fine pinholes
		var pc := _cell_rect(org, cs, p.x, p.y).get_center()
		board.draw_circle(pc, pin_r + 2.0, Color(1, 1, 1, 0.7))
		board.draw_circle(pc, pin_r, UiKit.INK)
	var marks := Zone7Puzzles.arch03_marks(_v)
	if marks.has("owl_circle"):
		_mark(_cell_rect(org, cs, marks["owl_circle"].x, marks["owl_circle"].y).get_center(), cs * 0.3, "owl_circle",
			UiKit.INK, PAPER)
	if marks.has("scraped"):                                                                 # a pale rough patch
		var sr := _cell_rect(org, cs, marks["scraped"].x, marks["scraped"].y).grow(-cs * 0.14)
		board.draw_rect(sr, Color(1, 1, 1, 0.75))
		board.draw_rect(sr, Color(0.3, 0.28, 0.22, 0.35), false, 1.5)
	var pos: Dictionary = input["pos"]
	var pts: Array = []
	for p in _v.get("fragment", []):
		var t := Zone7Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		pts.append([_cell_rect(org, cs, t.x + int(pos["cell"][0]), t.y + int(pos["cell"][1])).get_center(), str(p["f"])])
	if pts.is_empty():
		return
	var box := Rect2(pts[0][0], Vector2.ZERO)
	for q in pts:
		box = box.expand(q[0])
	box = box.grow(cs * 0.5)
	board.draw_rect(box, Color(TRACE_B, 0.16))                                              # the tracing sheet
	board.draw_rect(box, TRACE_B, false, 2.0)
	for q in pts:
		var c: Vector2 = q[0]
		match str(q[1]):
			"hole":
				board.draw_arc(c, cs * 0.22, 0, TAU, 32, TRACE_B, 5.0)
			"owl_circle", "pendulum_square":
				_mark(c, cs * 0.3, str(q[1]), TRACE_B, Color(1, 1, 1, 0.35))
	board.draw_rect(_cell_rect(org, cs, int(pos["cell"][0]), int(pos["cell"][1])), Color(TRACE_B, 0.6), false, 2.0)


# ============================================================ ARCH-04 «Счета в печке» (6.8)

func _side_stove() -> void:
	if int(input["stage"]) == 1:
		side.add_child(_row_label(Game.t("pz.arch04.scraps"), TXT - 4, UiKit.FOG))
		for s in Zone7Puzzles.arch04_scraps(_v):
			var k := str(s["id"])
			var items: Array = [_row_label("№%d" % (int(s["id"]) + 1))]
			if bool(_v.get("rotate", false)):
				items.append(_btn("↻", false, func() -> void:
					input["rot"][k] = posmod(int(input["rot"][k]) + 90, 360)
					_save_progress()
					check.call_deferred(), 84))
			items.append(_btn("✕" if not input["aside"].has(k) else "↩", input["aside"].has(k), func() -> void:
				if input["aside"].has(k):
					input["aside"].erase(k)
				else:
					input["aside"].append(k)
				_save_progress()
				check.call_deferred(), 84))
			side.add_child(_row(items))
		return
	for f in _v.get("fields", []):
		var key := str(f)
		side.add_child(_btn(Game.t("pz.arch04.field." + key), input["marked"].has(key), func() -> void:
			if input["marked"].has(key):
				input["marked"].erase(key)
			else:
				input["marked"].append(key)
			_save_progress(), 380))


func _draw_stove() -> void:
	if int(input["stage"]) == 1:
		var i := 0
		for s in Zone7Puzzles.arch04_scraps(_v):
			var k := str(s["id"])
			if input["aside"].has(k):
				i += 1
				continue
			var r := Rect2(Vector2(30 + (i % 4) * 150, 40 + (i / 4) * 130), Vector2(120, 100))
			board.draw_rect(r, Color(0.8, 0.74, 0.6) if not bool(s["foreign"]) else Color(0.7, 0.75, 0.8))
			var a := deg_to_rad(float(input["rot"][k]))
			var c := r.get_center()
			board.draw_line(c, c + Vector2(sin(a), -cos(a)) * 36, UiKit.INK, 4.0)         # «up» of the scrap
			_txt(r.position + Vector2(6, 22), "№%d" % (int(s["id"]) + 1), TXT - 8, UiKit.INK)
			i += 1
		return
	var p := {"invoice_no": str(_v.get("invoice_no", "")), "sum_true": Zone7.num(_v.get("sum_true", 0)),
		"sum_altered": Zone7.num(_v.get("sum_altered", 0))}
	var w := board.size.x * 0.5 - 20
	board.draw_rect(Rect2(Vector2(10, 20), Vector2(w, board.size.y - 40)), Color(0.8, 0.74, 0.6))
	board.draw_rect(Rect2(Vector2(w + 30, 20), Vector2(w, board.size.y - 40)), PAPER)
	_lines(Vector2(20, 54), Game.t("doc.arch.invoice", p), TXT - 8, UiKit.INK, w)
	_lines(Vector2(w + 40, 54), Game.t("doc.arch.invoice_folder", p), TXT - 8, UiKit.INK, w * 2 + 30)
	board.draw_polyline(PackedVector2Array([Vector2(60, 300), Vector2(90, 280), Vector2(120, 310), Vector2(150, 285)]),
		UiKit.INK, 2.0)                                                                       # the two signatures differ
	board.draw_polyline(PackedVector2Array([Vector2(w + 80, 290), Vector2(w + 140, 310), Vector2(w + 170, 280)]),
		UiKit.INK, 2.0)
	# decision 71 п. 6: Felix's stamp on the folder's copy (PZ-SEC-02.all.felix_reg_no, = the safe letters, PASS-04); the
	# burnt copy's corner is burned off there. Not a field of the comparison — the answer stays values `differ`.
	Zone7Snaps.burnt_corner(board, Rect2(Vector2(10, 20), Vector2(w, board.size.y - 40)))
	Zone7Snaps.invoice_stamp(board, Rect2(Vector2(w + 30, 20), Vector2(w, board.size.y - 40)),
		Zone7.felix_reg_no(Game.data), TXT - 8)


# ============================================================ ARCH-05 «Дверь башни» (6.9 v0.3)
## Left: the photograph (hard — two tabs with the years: photo_tower_old with the layers of the level, photo_tower_late);
## right: «сейчас» — cu_alley_tower (tools/make_tower_photos.py, a flat crop of the painted pan_alley_n1_day). The marks
## go on the right picture. One zoom for both halves: pinch / the wheel / «+» «−», a drag pans (the ring on the door).

const ARCH05_LAYER := {"door": 1, "terrace": 2, "ivy": 3, "bed": 4, "shutters": 5, "bench": 6}   # photo_tower_d<N>
const ARCH05_ASPECT := 1600.0 / 720.0
const ZOOM_MAX := 3.0
var _zoom := 1.0
var _zc := Vector2(0.5, 0.5)                   # the centre of the view, fractions of the picture (both halves)
var _halves: Array = []                        # [clip Control, [TextureRect…]] × 2
var _touches := {}
var _pinch0 := 0.0


## A wider board for the two halves (the side column has only the counter / the tabs and the zoom).
## QA z7 r1: the two pictures across the whole width (≈ 770 × 340 each, ~45 % of the screen); the task, the counter,
## the tabs and the zoom in a strip below them, between «Назад» and «Ответить».
func _tower_layout() -> void:
	board.anchor_right = 1.0
	board.anchor_bottom = 0.0
	board.offset_left = 16
	board.offset_right = -16
	board.offset_top = 78
	board.offset_bottom = 78 + 376
	var scroll := side.get_parent().get_parent() as Control
	if scroll:
		scroll.anchor_left = 0.18
		scroll.anchor_right = 0.76
		scroll.anchor_top = 0.0
		scroll.anchor_bottom = 1.0
		scroll.offset_left = 0
		scroll.offset_right = 0
		scroll.offset_top = 78 + 382
		scroll.offset_bottom = -6


func _photo_rects() -> Array:
	var w := (board.size.x - 30.0) * 0.5
	var h := minf(w / ARCH05_ASPECT, board.size.y - 34.0)
	w = h * ARCH05_ASPECT
	var x := 10.0 + maxf(0.0, (board.size.x - 30.0 - 2.0 * w) * 0.5)
	return [Rect2(Vector2(x, 30), Vector2(w, h)), Rect2(Vector2(x + w + 10, 30), Vector2(w, h))]


func _tab() -> String:
	return str(input.get("tab", "old")) if Zone7Puzzles.arch05_answer_one(_v) else "old"


func _side_tower_door() -> void:
	var hard := Zone7Puzzles.arch05_answer_one(_v)
	var task := UiKit.label(Game.t("pz.arch05.task.hard" if hard else "pz.arch05.task"), TXT - 2, UiKit.IVORY)
	task.autowrap_mode = TextServer.AUTOWRAP_WORD
	side.add_child(task)
	if bool(_v.get("counter", false)):
		side.add_child(_row_label(Game.t("pz.shed.found", {"n": input["found"].size(),
			"m": Zone7Puzzles.arch05_needed(_v).size()}), TXT - 2, UiKit.LAMP))
	var row: Array = []
	if hard:                                   # the tabs: the years of the two photographs
		for t in ["old", "late"]:
			var year := Zone7.num(_v.get("photo_year" if t == "old" else "photo_year_late", ""))
			row.append(_view_btn(year, _tab() == t, func() -> void: set_tab(t), 150))
	row.append(_view_btn("−", false, func() -> void: zoom_by(1.0 / 1.5), 100))
	row.append(_view_btn("+", false, func() -> void: zoom_by(1.5), 100))
	side.add_child(_row(row))


## A button that only changes the view (the tab, the zoom): works on a solved screen too.
func _view_btn(text: String, on: bool, cb: Callable, w: float) -> Button:
	var b := UiKit.button(text, w, on)
	b.custom_minimum_size.y = UiKit.TAP
	b.pressed.connect(func() -> void:
		cb.call()
		_refresh())
	return b


## Hard: which photograph is on the left («old» / «late»).
func set_tab(t: String) -> void:
	input["tab"] = t
	_save_progress()
	board.queue_redraw()


## The shared zoom (tests and the «+» «−» buttons).
func zoom_by(k: float, at: Vector2 = Vector2(-1, -1)) -> void:
	var z := clampf(_zoom * k, 1.0, ZOOM_MAX)
	if at.x >= 0.0:
		_zc = at
	_zoom = z
	_clamp_view()
	board.queue_redraw()


func _clamp_view() -> void:
	var half := 0.5 / _zoom
	_zc = Vector2(clampf(_zc.x, half, 1.0 - half), clampf(_zc.y, half, 1.0 - half))


## A point of the board inside a half → the fraction of the picture under it (the zoom applied).
func _zoom_frac(r: Rect2, p: Vector2) -> Vector2:
	return _zc + (p - r.get_center()) / (r.size * _zoom)


func _zoom_pos(r: Rect2, f: Vector2) -> Vector2:
	return r.get_center() + (f - _zc) * r.size * _zoom


## Pinch (two touches, the trackpad gesture), the wheel and a drag; a single tap stays a mark (tap_board).
func _gui_zoom(ev: InputEvent) -> bool:
	var rs := _photo_rects()
	var in_pics := (rs[0] as Rect2).has_point(_ev_pos(ev)) or (rs[1] as Rect2).has_point(_ev_pos(ev))
	if ev is InputEventMagnifyGesture:
		zoom_by((ev as InputEventMagnifyGesture).factor)
		return true
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if in_pics:
			zoom_by(1.15 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15)
		return true
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_touches[ev.index] = ev.position
		else:
			_touches.erase(ev.index)
		if _touches.size() == 2:
			var ps: Array = _touches.values()
			_pinch0 = (ps[0] as Vector2).distance_to(ps[1])
		return ev.index != 0 or _touches.size() > 1
	if ev is InputEventScreenDrag:
		_touches[ev.index] = ev.position
		if _touches.size() == 2:
			var ps2: Array = _touches.values()
			var d := (ps2[0] as Vector2).distance_to(ps2[1])
			if _pinch0 > 1.0:
				zoom_by(d / _pinch0)
			_pinch0 = d
		elif _zoom > 1.0:
			_pan(ev.relative, rs[1])
		return true
	return false                               # a mouse drag comes as ScreenDrag too (emulate_touch_from_mouse)


func _ev_pos(ev: InputEvent) -> Vector2:
	return ev.position if (ev is InputEventMouse or ev is InputEventScreenTouch or ev is InputEventScreenDrag) else Vector2(-1, -1)


func _pan(d: Vector2, r: Rect2) -> void:
	_zc -= d / (r.size * _zoom)
	_clamp_view()
	board.queue_redraw()


## The pictures: TextureRects in a clipping box per half (not draw_texture_rect, see RewardView), the zoom as
## their size and offset.
func _tower_pics(rs: Array) -> void:
	var left: Array = ["photo_tower_old"]
	if _tab() == "late":
		left = ["photo_tower_late"]
	else:
		for d in _v.get("differences", []):
			left.append("photo_tower_d%d" % int(ARCH05_LAYER.get(str(d), 0)))
	var sets := [left, ["cu_alley_tower"]]
	if _halves.is_empty():
		for i in 2:
			var clip := Control.new()
			clip.clip_contents = true
			clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			clip.show_behind_parent = true
			board.add_child(clip)
			_halves.append([clip, []])
	for i in 2:
		var clip: Control = _halves[i][0]
		var trs: Array = _halves[i][1]
		var names: Array = sets[i]
		while trs.size() < names.size():
			var tr := TextureRect.new()
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_SCALE
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			clip.add_child(tr)
			trs.append(tr)
		var r: Rect2 = rs[i]
		clip.position = r.position
		clip.size = r.size
		for j in trs.size():
			var t: TextureRect = trs[j]
			t.visible = j < names.size()
			if not t.visible:
				continue
			var nm := str(names[j])
			var tex := Game.data.texture("cu" if nm == "cu_alley_tower" else "photos", nm)
			if t.texture != tex:
				t.texture = tex
			t.size = r.size * _zoom
			t.position = r.size * 0.5 - _zc * r.size * _zoom


func _draw_tower_door() -> void:
	var rs := _photo_rects()
	_tower_pics(rs)
	for r in rs:
		board.draw_rect((r as Rect2).grow(3), Color(0.3, 0.22, 0.14), false, 6.0)
	var late := _tab() == "late"
	var cap := Game.t("doc.arch.photo.back_late" if late else "doc.arch.photo.back", {
		"photo_year": Zone7.num(_v.get("photo_year", "")), "photo_year_late": Zone7.num(_v.get("photo_year_late", ""))})
	_txt(rs[0].position + Vector2(0, -10), cap, TXT - 6, UiKit.FOG)
	var r1: Rect2 = rs[1]
	var rad := float(_v.get("radius", 0.05)) * r1.size.x * _zoom * 0.45
	for f in input["found"]:
		var c := _zoom_pos(r1, Zone7Puzzles.spot_frac(_v, str(f)))
		if r1.grow(-4).has_point(c):
			board.draw_arc(c, rad, 0, TAU, 32, UiKit.LAMP, 3.0)
	var m: Array = input.get("mark", [])
	if m.size() == 2:
		var c2 := _zoom_pos(r1, Vector2(float(m[0]), float(m[1])))
		if r1.grow(-4).has_point(c2):
			board.draw_arc(c2, rad, 0, TAU, 32, UiKit.LAMP, 4.0)
			board.draw_line(c2 + Vector2(-8, 0), c2 + Vector2(8, 0), UiKit.LAMP, 2.0)
			board.draw_line(c2 + Vector2(0, -8), c2 + Vector2(0, 8), UiKit.LAMP, 2.0)
