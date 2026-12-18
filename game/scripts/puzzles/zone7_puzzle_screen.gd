class_name Zone7PuzzleScreen
extends Zone6PuzzleScreen
## Blockout screens of the zone-7 puzzles (slice-07-spec v0.2, 6.1–6.9, 14.3 B1–B9; playable without art). The widgets
## of the zone-5/6 screens, a mode per node.screen: drive (WORK-04, the gears of the tray on the axles), hoist (PIER-02,
## the weights on the counterweight hook), shed_search (PIER-03, T08 in the corner by the door), depth_chart (PIER-04,
## the route of Tarn's caption on the chart), hatch (ARCH-01, an item from the bag), patent_chest (ARCH-02, five
## wheels), skylight (ARCH-03, the fragment on the patent by its pinholes), stove (ARCH-04, the scraps, then the
## comparison with the folder), shutter (ARCH-05, the old photograph ↔ the view from the corridor window).
## Rules and answers: Zone7Puzzles (the same as the solvers of tools/zone7_data.py). Tests drive it with
## set_answer(Zone7Puzzles.solution(...)) + check().

const WOOD := Color(0.42, 0.3, 0.18)
const WATER := Color(0.2, 0.32, 0.4)
const IRON := Color(0.3, 0.3, 0.32)
const ACT7 := {"drive": "pz.work04.wind", "hoist": "pz.pier02.release", "depth_chart": "pz.pier04.mark",
	"patent_chest": "pz.arch02.open", "skylight": "pz.arch03.check", "stove": "pz.arch04.compare"}
const TAP_MODES := ["shed_search", "depth_chart", "shutter"]


func _build() -> void:
	super._build()
	if mode in TAP_MODES:
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_board_tap)


func _fresh() -> Dictionary:
	match mode:
		"drive":
			var ax: Array = []
			for i in int(_v.get("axles", 3)):
				ax.append(-1)
			return {"axles": ax, "stop": -1}
		"hoist":
			return {"hung": [], "needle": 0, "pole": "rest"}
		"shed_search", "shutter":
			return {"found": []}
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
		"shutter":
			_say_once("DLG-ARCH-051")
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
	if mode == "hatch":
		_done = true
		_refresh()
		return
	set_answer(Zone7Puzzles.solution(Game.data, pz, level()))
	_done = true
	if _action:
		_action.visible = false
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
		"shutter":
			if Zone7Puzzles.arch05_done(_v, input["found"]):
				finish("pz.solved_generic")
			return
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
		"shed_search", "shutter":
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
			var s := Zone7Puzzles.pier03_spot_at(_v, _frac(_search_rect(), pos))
			if s != "" and not input["found"].has(s):
				input["found"].append(s)
				_say(str(_v.get("spots", {}).get(s, {}).get("line", "")))
				_save_progress()
				_refresh()
				check()
		"shutter":
			var s2 := Zone7Puzzles.arch05_spot_at(_v, _frac(_photo_rects()[1], pos))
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


func _frac(r: Rect2, p: Vector2) -> Vector2:
	return Vector2((p.x - r.position.x) / maxf(r.size.x, 1.0), (p.y - r.position.y) / maxf(r.size.y, 1.0))


## Where a spot of the search / the comparison lies on the board (tests tap there).
func spot_pos(key: String) -> Vector2:
	if mode == "shed_search":
		var at: Array = _v.get("spots", {}).get(key, {}).get("at", [0, 0])
		var r := _search_rect()
		return r.position + Vector2(float(at[0]) * r.size.x, float(at[1]) * r.size.y)
	if mode == "shutter":
		var at2: Array = _v.get("spots", {}).get(key, {}).get("at", [0, 0])
		var r2: Rect2 = _photo_rects()[1]
		return r2.position + Vector2(float(at2[0]) * r2.size.x, float(at2[1]) * r2.size.y)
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


func _tally(pos: Vector2, n: int, col: Color) -> void:
	for k in n:
		var x := pos.x + (k % 5) * 8 + (k / 5) * 52
		if k % 5 == 4:
			board.draw_line(Vector2(pos.x + (k / 5) * 52 - 4, pos.y + 14), Vector2(x + 2, pos.y - 2), col, 2.0)
		else:
			board.draw_line(Vector2(x, pos.y), Vector2(x, pos.y + 18), col, 2.0)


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
	for i in ws.size():                                                                      # the shelf
		var p := Vector2(40 + i * 100, board.size.y - 70)
		if not input["hung"].has(i):
			board.draw_rect(Rect2(p, Vector2(80, 36)), IRON)
			if _notches(int(ws[i])) != "—":
				_tally(p + Vector2(6, 8), int(ws[i]), UiKit.IVORY)


# ============================================================ PIER-03 «Где ночевало пальто» (6.3)

func _search_rect() -> Rect2:
	return Rect2(Vector2(10, 10), board.size - Vector2(20, 20))


func _side_shed_search() -> void:
	if bool(_v.get("counter", false)):
		side.add_child(_row_label(Game.t("pz.shed.found", {"n": input["found"].size(),
			"m": Zone7Puzzles.pier03_targets(_v).size()}), TXT - 2, UiKit.LAMP))


func _draw_shed_search() -> void:
	var r := _search_rect()
	board.draw_rect(r, Color(0.24, 0.2, 0.15))
	board.draw_rect(Rect2(r.position + Vector2(r.size.x * 0.72, r.size.y * 0.3), Vector2(r.size.x * 0.22, r.size.y * 0.5)),
		Color(0.35, 0.3, 0.25))                                                              # the water gate
	var spots: Dictionary = _v.get("spots", {})
	var pts: Array = []
	for k in spots:
		pts.append(spots[k].get("at", [0, 0]))
	pts.append_array(_v.get("decoys", []))
	for at in pts:                                                                           # every thing looks alike
		var c := r.position + Vector2(float(at[0]) * r.size.x, float(at[1]) * r.size.y)
		board.draw_circle(c, 14, Color(0.5, 0.44, 0.36))
		board.draw_line(c + Vector2(0, -14), c + Vector2(0, -26), IRON, 3.0)
	for f in input["found"]:
		var at2: Array = spots.get(str(f), {}).get("at", [0, 0])
		board.draw_arc(r.position + Vector2(float(at2[0]) * r.size.x, float(at2[1]) * r.size.y), 26, 0, TAU, 32,
			UiKit.LAMP, 3.0)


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


func _draw_hatch() -> void:
	board.draw_rect(Rect2(Vector2(40, 40), Vector2(board.size.x - 80, 40)), WOOD)             # the ceiling, 3.5 m
	board.draw_arc(Vector2(board.size.x * 0.5, 96), 16, 0, TAU, 24, IRON, 5.0)                # the ring of the hatch
	if _done:
		board.draw_rect(Rect2(Vector2(board.size.x * 0.5 - 30, 80), Vector2(60, board.size.y - 120)), WOOD)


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
	var cs := minf((board.size.x - 40) / int(g[0]), (board.size.y - 40) / int(g[1]))
	var org := Vector2(20, 20)
	board.draw_rect(Rect2(org, Vector2(int(g[0]), int(g[1])) * cs), PAPER)
	for x in int(g[0]):
		for y in int(g[1]):
			board.draw_rect(_cell_rect(org, cs, x, y), Color(0.3, 0.28, 0.22, 0.2), false, 1.0)
	for p in Zone7Puzzles.arch03_pins(_v):                                                   # fine pinholes
		board.draw_circle(_cell_rect(org, cs, p.x, p.y).get_center(), 3.0, UiKit.INK)
	var marks := Zone7Puzzles.arch03_marks(_v)
	if marks.has("owl_circle"):
		_mark(_cell_rect(org, cs, marks["owl_circle"].x, marks["owl_circle"].y).get_center(), cs * 0.28, "owl_circle",
			UiKit.INK, PAPER)
	if marks.has("scraped"):                                                                 # a pale rough patch
		board.draw_rect(_cell_rect(org, cs, marks["scraped"].x, marks["scraped"].y).grow(-cs * 0.2), Color(1, 1, 1, 0.5))
	var pos: Dictionary = input["pos"]
	for p in _v.get("fragment", []):
		var t := Zone7Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		var cx := t.x + int(pos["cell"][0])
		var cy := t.y + int(pos["cell"][1])
		if cx < 0 or cy < 0 or cx >= int(g[0]) or cy >= int(g[1]):
			continue
		var c := _cell_rect(org, cs, cx, cy).get_center()
		match str(p["f"]):
			"hole":
				board.draw_arc(c, cs * 0.18, 0, TAU, 24, TRACE_B, 4.0)
			"owl_circle", "pendulum_square":
				_mark(c, cs * 0.22, str(p["f"]), TRACE_B, Color(0, 0, 0, 0))
	board.draw_rect(_cell_rect(org, cs, int(pos["cell"][0]), int(pos["cell"][1])), TRACE_B, false, 3.0)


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


# ============================================================ ARCH-05 «Ставень обсерватории» (6.9)

func _photo_rects() -> Array:
	var w := board.size.x * 0.5 - 20
	return [Rect2(Vector2(10, 40), Vector2(w, board.size.y - 60)), Rect2(Vector2(w + 30, 40), Vector2(w, board.size.y - 60))]


func _side_shutter() -> void:
	if bool(_v.get("counter", false)):
		side.add_child(_row_label(Game.t("pz.shed.found", {"n": input["found"].size(),
			"m": Zone7Puzzles.arch05_needed(_v).size()}), TXT - 2, UiKit.LAMP))


func _tower(r: Rect2, now: bool) -> void:
	board.draw_rect(r, Color(0.55, 0.6, 0.65) if now else Color(0.6, 0.55, 0.45))
	board.draw_rect(Rect2(r.position + Vector2(r.size.x * 0.4, r.size.y * 0.15), Vector2(r.size.x * 0.2, r.size.y * 0.85)),
		Color(0.35, 0.32, 0.3))
	var spots: Dictionary = _v.get("spots", {})
	var shutter: Array = spots.get("shutter", {}).get("at", [0.55, 0.3])
	var sc := r.position + Vector2(float(shutter[0]) * r.size.x, float(shutter[1]) * r.size.y)
	board.draw_rect(Rect2(sc - Vector2(16, 12), Vector2(32, 24)), IRON)
	if not now:
		return
	for s in _v.get("differences", []):                                                     # what is different now
		var at: Array = spots.get(str(s), {}).get("at", [0, 0])
		var c := r.position + Vector2(float(at[0]) * r.size.x, float(at[1]) * r.size.y)
		if str(s) == "shutter":
			board.draw_rect(Rect2(sc - Vector2(16, 12), Vector2(10, 24)), Color(0.1, 0.1, 0.1))   # ajar
		else:
			board.draw_circle(c, 9, Color(0.2, 0.2, 0.2))


func _draw_shutter() -> void:
	var rs := _photo_rects()
	_tower(rs[0], false)
	_tower(rs[1], true)
	_txt(rs[0].position + Vector2(8, -8), Game.t("doc.arch.photo.back", {"photo_year": Zone7.num(_v.get("photo_year", ""))}),
		TXT - 8, UiKit.FOG)
	var spots: Dictionary = _v.get("spots", {})
	for f in input["found"]:
		var at: Array = spots.get(str(f), {}).get("at", [0, 0])
		board.draw_arc(rs[1].position + Vector2(float(at[0]) * rs[1].size.x, float(at[1]) * rs[1].size.y), 22, 0, TAU, 32,
			UiKit.LAMP, 3.0)
