class_name Zone9PuzzleScreen
extends Zone8PuzzleScreen
## Blockout screens of the zone-9 puzzles (slice-09-spec v0.2, 6.1–6.6; playable without art). The widgets of the
## zone-5 / zone-8 screens, a mode per node.screen: cubes (NURS-01, the blocks on the chest; the crayon drawing and the
## sign rose beside), dollhouse (NURS-02, the doll's house seen from its back and Clara's plan of the ground floor),
## train (NURS-03, the rails of the box into the gaps, the switches), secretaire (BOUD-01, three stages on one thing:
## the drawers, the tray on its axis, the date lock — saved after each), ballerina (BOUD-02, the poses round the lid),
## leaks_grid (BOUD-03, the notebook grid «Две утечки»). CASE-04 is the board of zone 4 (Zone4PuzzleScreen).
## Rules and answers: Zone9Puzzles (the same as the solvers of tools/zone9_data.py). Tests drive it with
## set_answer(Zone9Puzzles.solution(...)) + check() (the secretaire: once per stage).

const ACT9 := {"cubes": "pz.nurs01.open", "dollhouse": "pz.nurs02.mark", "train": "pz.nurs03.wind",
	"secretaire": "pz.boud01.lock", "ballerina": "pz.boud02.dance", "leaks_grid": "pz.boud03.check"}
## Rule 29 / C.4: the sources beside a puzzle (Zone8PuzzleScreen.src_*): the rose and the drawing by the chest; the
## doctor's note (zone 4) by the date lock of the secretaire.
const SOURCES9 := {
	"PZ-NURS-01": [["CL-SIGNS-3"], ["DOC-NURS-DRAWING"]],
	"PZ-BOUD-01": [["DOC-CONS-NOTE-A"]],
}
const WALL_DIR := {"N": Vector2(0, -1), "E": Vector2(1, 0), "S": Vector2(0, 1), "W": Vector2(-1, 0)}
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]
const WOOD9 := Color(0.42, 0.29, 0.18)
const PAPER := Color(0.88, 0.84, 0.74)
const PLAN_INK := Color(0.25, 0.22, 0.2)
const CELLAR_RECT := [[0.1286, 0.82], [0.3143, 0.82], [0.3143, 0.97], [0.1286, 0.97]]   # the inset under the kitchen

var _rooms: Array = []               # dollhouse: [{id, poly}] of floorplan_f1.json + the cellar inset
var _plan_r := Rect2()               # dollhouse: where the plan is drawn on the board
var _plan_off := 0.0                 # dollhouse: the plan scrolled up by this much (QA z9 r1 В-3: it is taller than the board)
var _plan_drag := false
var _plan_moved := false
var _plan_down := Vector2.ZERO
var _rail_sel := -1                  # train: the box rail in hand


func sources_table() -> Dictionary:
	return SOURCES9


## The painted close-up behind the board, dimmed (as zones 5–7): artist 2 painted the nursery and boudoir close-ups.
const BG9 := {"cubes": "cu_nurs_chest", "dollhouse": "cu_nurs_dollhouse_open", "train": "cu_nurs_train",
	"secretaire": "cu_boud_secretaire", "ballerina": "cu_boud_ballerina"}


func _bg_name() -> String:
	return str(BG9.get(mode, ""))


# ------------------------------------------------------------ open / fresh / review

func _fresh() -> Dictionary:
	match mode:
		"cubes":
			var t: Array = []
			for i in Array(_v.get("cubes", [])).size():
				t.append(0)
			return {"tops": t}
		"dollhouse":
			return {"stage": 0, "marks": []}
		"train":
			var r: Array = []
			for i in Array(_v.get("gaps", [])).size():
				r.append(-1)
			var ctl := {}
			for c in Zone9Puzzles.nurs03_controls(_v):
				ctl[c] = "left"
			return {"rails": r, "ctl": ctl, "at": ""}
		"secretaire":
			var st: Array = Array(_v.get("date_lock", {}).get("start", [1, 1])).duplicate()
			return {"seq": [], "pens": [], "lock": st, "diff": -1}
		"ballerina":
			var p: Array = []
			for i in Array(_v.get("poses", [])).size():
				p.append(["front", "down"])
			return {"poses": p, "sel": 0}
		"leaks_grid":
			var g := {}
			for r in Zone9Puzzles._strs(_v.get("rows_used", [])):
				g[r] = [0, ""]
			return {"grid": g}
	return {}


func _on_open() -> void:
	match mode:
		"cubes":
			_say_once("DLG-NURS-012")
			if not Array(_v.get("links", [])).is_empty():
				_say_more_once("DLG-NURS-013")              # the brass coupling between two blocks (6.1)
		"dollhouse":
			_load_rooms()
			board.mouse_filter = Control.MOUSE_FILTER_STOP
			board.clip_contents = true
			board.gui_input.connect(_on_plan_input)
			_say_once("DLG-NURS-020")
		"train":
			_say_once("DLG-NURS-032")
		"secretaire":
			_stage_lines()
		"ballerina":
			_say_once("DLG-BOUD-020")
		"leaks_grid":
			_say_once("DLG-BOUD-040")
	var key := str(ACT9.get(mode, ""))
	if key != "":
		var act := add_action_button(Game.t(key), 300)
		act.pressed.connect(check)
	_stage_ui()


func _stage_ui() -> void:
	if _action == null or _done:
		return
	match mode:
		"dollhouse":
			_action.visible = int(input.get("stage", 0)) >= 2
		"secretaire":
			var s := sec_stage()
			_action.visible = s >= 2
			_action.text = Game.t("pz.boud01.release" if s == 2 else "pz.boud01.lock")


func _review() -> void:
	begin_review()
	set_answer(Zone9Puzzles.solution(Game.data, pz, level()))
	if mode == "dollhouse":
		input["stage"] = 2
	_refresh()


func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"cubes":
			res = Zone9Puzzles.nurs01_check(_v, input["tops"])
		"dollhouse":
			if int(input["stage"]) < 2:
				return
			res = Zone9Puzzles.nurs02_check(_v, input["marks"])
		"train":
			res = Zone9Puzzles.nurs03_check(_v, rail_kinds(), input["ctl"])
			input["at"] = "" if res["ok"] else str(res["params"].get("at", ""))
		"secretaire":
			_sec_check()
			return
		"ballerina":
			res = Zone9Puzzles.boud02_check(_v, input["poses"])
		"leaks_grid":
			res = Zone9Puzzles.boud03_check(_v, input["grid"])
		_:
			return
	if res["ok"]:
		_save_progress()
		finish("pz.solved_generic")
		return
	_wrong(res)


func _wrong(res: Dictionary) -> void:
	fb_params = res.get("params", {})
	var wrong_i: Array = res.get("params", {}).get("wrong", [])
	var easy := level() == "easy"
	match mode:
		"cubes":
			wrong(str(res["rule"]))
			if not easy:                                   # N, H: the blocks go back to the start, a pause (6.1)
				input = _fresh()
				lock_pause()
		"dollhouse":
			wrong(str(res["rule"]))
			input["marks"] = []                            # N, H: the marks come off, a pause (6.2)
			lock_pause()
		"train":
			wrong(str(res["rule"]))
			if not easy:                                   # N, H: the rails go back into the box (6.3)
				var keep_ctl: Dictionary = input["ctl"]
				input = _fresh()
				input["ctl"] = keep_ctl
			lock_pause()
		"ballerina":
			wrong(str(res["rule"]))
			for i in input["poses"].size():
				if not easy or wrong_i.has(i):
					input["poses"][i] = ["front", "down"]
			lock_pause()
		"leaks_grid":
			var p: Dictionary = res.get("params", {})
			fb_params = {"row": Game.t("pz.boud03.row_" + str(p.get("row_id", "")).to_lower()),
				"n": int(p.get("n", 0)), "m": int(p.get("m", 0))}
			wrong(str(res["rule"]), int(p.get("n", 0)), int(p.get("m", 0)))
			# QA zone9-blockout r1 В-1: like the other screens — a pause 3 → 6 → 10 s; N, H: the grid back to empty
			#   (no «верных строк: N из M» either — the count let the grid be found by trying)
			if not easy:
				input = _fresh()
			lock_pause()
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of Zone9Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"cubes":
			input["tops"] = Array(ans).duplicate()
		"dollhouse":
			input["stage"] = 2
			input["marks"] = Array(ans).duplicate(true)
		"train":
			var a: Dictionary = ans
			input = _fresh()
			var kinds: Array = a.get("rails", [])
			for gi in kinds.size():
				var b := _free_rail(str(kinds[gi]))
				if b >= 0:
					input["rails"][gi] = b
			for c in Dictionary(a.get("ctl", {})):
				input["ctl"][c] = str(a["ctl"][c])
		"secretaire":
			var d: Dictionary = ans
			input["seq"] = Array(d.get("drawers", [])).duplicate()
			input["pens"] = Array(d.get("pens", [])).duplicate()
			input["lock"] = Array(d.get("lock", [1, 1])).duplicate()
		"ballerina":
			input["poses"] = Array(ans).duplicate(true)
		"leaks_grid":
			input["grid"] = Dictionary(ans).duplicate(true)
	_refresh()


# ============================================================ NURS-01 «Кубики» (6.1)

## A tap on a block: one face forward (+1) or back (−1); a coupling turns its right neighbour along.
func turn_cube(i: int, step: int) -> void:
	if _done or locked():
		return
	input["tops"] = Zone9Puzzles.nurs01_turn(_v, input["tops"], i, step)
	_save_progress()


func _side_cubes() -> void:
	_attach_button()
	var cubes: Array = _v.get("cubes", [])
	var signs := Zone9Puzzles.nurs01_signs(_v, input["tops"])
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 6)
	for i in cubes.size():
		var idx: int = i
		# decision 92: ◀ ▶ of 96 px — the cube's number goes over its sign (not beside it), so two rows fit across
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		var num := UiKit.label("%d." % (i + 1), TXT - 8, UiKit.LAMP)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(num)
		cell.add_child(_sign_icon(str(signs[i]), Vector2(56, 56)))
		g.add_child(_row([cell,
			_btn("◀", false, func() -> void: turn_cube(idx, -1), UiKit.TAP),
			_btn("▶", false, func() -> void: turn_cube(idx, 1), UiKit.TAP)]))
	side.add_child(g)


func _draw_cubes() -> void:
	var cubes: Array = _v.get("cubes", [])
	var n := cubes.size()
	var signs := Zone9Puzzles.nurs01_signs(_v, input["tops"])
	var w := minf(110.0, (board.size.x - 60) / maxf(n, 1) - 14)
	var y := 30.0
	# the brass axis on the lid of the chest, the blocks on it
	board.draw_rect(Rect2(Vector2(10, y + w * 0.5 - 4), Vector2(n * (w + 14) + 30, 8)), BRASS_DARK)
	var right := Zone9Puzzles.nurs01_check(_v, input["tops"])
	var wrong_i: Array = right.get("params", {}).get("wrong", [])
	for i in n:
		var x := 24 + i * (w + 14)
		var r := Rect2(Vector2(x, y), Vector2(w, w))
		board.draw_rect(r, Color(0.8, 0.7, 0.5))
		board.draw_rect(r, WOOD9, false, 3.0)
		_mark(r.get_center(), w * 0.3, str(signs[i]))
		# the front face under the top one (what a forward turn brings up)
		var faces: Array = cubes[i]
		var nxt := str(faces[posmod(int(input["tops"][i]) + 1, faces.size())])
		board.draw_rect(Rect2(Vector2(x, y + w + 4), Vector2(w, w * 0.4)), Color(0.6, 0.52, 0.38))
		_mark(Vector2(x + w * 0.5, y + w + 4 + w * 0.2), w * 0.14, nxt)
		_txt(Vector2(x + 4, y - 6), "%d" % (i + 1), TXT - 8, UiKit.LAMP)
		# easy: a block with the right sign clicks quietly (the check by block, 6.1)
		if level() == "easy" and not wrong_i.has(i):
			_txt(Vector2(x + w - 26, y + 24), "✓", TXT, UiKit.LAMP)
	for l in _v.get("links", []):                       # the brass coupling between two blocks
		var a := int(l[0]) - 1
		var cx := 24 + a * (w + 14) + w + 7
		board.draw_rect(Rect2(Vector2(cx - 8, y + w * 0.5 - 12), Vector2(16, 24)), BRASS)
	var y2 := y + w * 1.4 + 30
	# the crayon drawing: the engine and its carriages, each in its colour (rule 29: beside it — easy at once)
	if src_shown("DOC-NURS-DRAWING"):
		var cars := Zone9.drawing_signs(Game.data, level())
		var cw := minf(70.0, (board.size.x * 0.55) / maxf(cars.size() + 1, 1) - 8)
		board.draw_rect(Rect2(Vector2(10, y2), Vector2((cars.size() + 1) * (cw + 8) + 20, cw + 50)), PAPER)
		_engine(Rect2(Vector2(20, y2 + 8), Vector2(cw, cw * 0.95)))       # the engine: its own shape, not a carriage (QA r1 М-5)
		for i in cars.size():
			var col := Color(str(Game.data.sign_def(str(cars[i])).get("color", "#888888")))
			var cr := Rect2(Vector2(20 + (i + 1) * (cw + 8), y2 + 14 + cw * 0.2), Vector2(cw, cw * 0.6))
			board.draw_rect(cr, col)
			board.draw_rect(cr, PLAN_INK, false, 2.0)
		_txt(Vector2(30 + (cars.size() + 1) * (cw + 8) - 30, y2 + cw + 40), Game.t("doc.nurs.drawing.sign"), TXT - 6, PLAN_INK)
	elif level() == "normal":
		_dashed(Rect2(Vector2(10, y2), Vector2(board.size.x * 0.5, 110)))
	# the sign rose of the nursery wall: every sign with its colour (the 8th, the Wave, only here)
	var rc := Vector2(board.size.x - 120, y2 + 80)
	if src_shown("CL-SIGNS-3"):
		board.draw_circle(rc, 108, PAPER)
		for sid in Game.data.ids("signs"):
			var sd := Game.data.sign_def(str(sid))
			var ang := deg_to_rad(float(Zone8PuzzleScreen.AZ_ANGLE.get(str(sd.get("side", "N")), 0.0)))
			var p := rc + Vector2(cos(ang), sin(ang)) * 78
			board.draw_circle(p, 24, Color(str(sd.get("color", "#888888"))))
			SignDraw.draw(board, str(sid), p, 14, UiKit.INK, Color(str(sd.get("color", "#888888"))))
	elif level() == "normal":
		_dashed(Rect2(rc - Vector2(100, 90), Vector2(200, 180)))


## The crayon engine: a boiler with a chimney, a cab and big wheels — no carriage looks like it.
func _engine(r: Rect2) -> void:
	var ink := Color(0.15, 0.15, 0.18)
	var wy := r.end.y - r.size.y * 0.18
	board.draw_rect(Rect2(Vector2(r.position.x, r.position.y + r.size.y * 0.42), Vector2(r.size.x * 0.62, r.size.y * 0.36)), ink)
	board.draw_rect(Rect2(Vector2(r.position.x + r.size.x * 0.58, r.position.y + r.size.y * 0.12), Vector2(r.size.x * 0.42, r.size.y * 0.66)), ink)
	board.draw_rect(Rect2(Vector2(r.position.x + r.size.x * 0.66, r.position.y + r.size.y * 0.2), Vector2(r.size.x * 0.24, r.size.y * 0.2)), PAPER)
	board.draw_rect(Rect2(Vector2(r.position.x + r.size.x * 0.1, r.position.y + r.size.y * 0.12), Vector2(r.size.x * 0.14, r.size.y * 0.32)), ink)
	board.draw_circle(Vector2(r.position.x + r.size.x * 0.17, r.position.y + r.size.y * 0.06), r.size.x * 0.12, Color(0.6, 0.6, 0.62))
	for k in 2:
		board.draw_circle(Vector2(r.position.x + r.size.x * (0.22 + k * 0.5), wy), r.size.y * 0.17, Color(0.7, 0.15, 0.1))


# ============================================================ NURS-02 «Кукольный домик» (6.2)

func _load_rooms() -> void:
	_rooms = []
	var f := FileAccess.open("res://data/world/floorplan_f1.json", FileAccess.READ)
	if f != null:
		var d: Variant = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			for r in d.get("rooms", []):
				_rooms.append({"id": str(r["id"]), "poly": r["poly"]})
	_rooms.append({"id": "cellar", "poly": CELLAR_RECT})


func _bbox(poly: Array) -> Rect2:
	var r := Rect2(Vector2(float(poly[0][0]), float(poly[0][1])), Vector2.ZERO)
	for p in poly:
		r = r.expand(Vector2(float(p[0]), float(p[1])))
	return r


## Stage 1: the back wall and the roof come off (taps, no check); stage 2: the floor lifts — the cellar.
func next_stage() -> void:
	if _done or locked():
		return
	var s := int(input["stage"])
	if s == 0:
		input["stage"] = 1
		_say("DLG-NURS-022")                              # the hollows with tiny ladders in the thick walls
		if not Array(_v.get("decoy_cupboards", [])).is_empty():
			_say_more("DLG-NURS-023")                     # a little door with a solid back — a cupboard
		_say_more("DLG-NURS-024")                         # the east wing is glued on
	elif s == 1:
		input["stage"] = 2
		if Game.state.give("SNAP-DOLL-CELLAR") != "":
			pass
		_say("DLG-NURS-026")                              # the cellar under the floor, the scheme on the rack
	_save_progress()
	_stage_ui()


## A mark «выход» on a wall of a room of the plan (a second tap takes it off). Easy checks each mark (6.2).
func toggle_mark(room: String, wall: String) -> void:
	if _done or locked() or int(input["stage"]) < 2:
		return
	var m: Array = input["marks"]
	for i in m.size():
		if str(m[i][0]) == room and str(m[i][1]) == wall:
			m.remove_at(i)
			_save_progress()
			_refresh()
			return
	m.append([room, wall])
	if str(_v.get("check", "")) == "per_mark":
		var res := Zone9Puzzles.nurs02_check(_v, m)
		if Array(res["params"].get("wrong", [])).has("%s:%s" % [room, wall]):
			m.pop_back()                                  # the wrong mark is wiped at once; Clara names the side
			wrong("wrong_mark")
		elif res["ok"]:
			_save_progress()
			finish("pz.solved_generic")
			return
	_save_progress()
	_refresh()


func _on_plan_input(ev: InputEvent) -> void:
	# the plan is taller than the board on a phone (QA z9 r1 В-3): drag it up and down; a tap (no drag) marks a wall
	if ev is InputEventMouseButton and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and ev.pressed:
		_scroll_plan(60.0 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -60.0)
		return
	if ev is InputEventMouseMotion and _plan_drag:
		if _plan_moved or ev.position.distance_to(_plan_down) > PLAN_SLOP:
			_plan_moved = true                         # a drag now: no mark on release
			_scroll_plan(ev.relative.y)
		return
	if not (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if ev.pressed:
		_plan_drag = true
		_plan_moved = false
		_plan_down = ev.position
		return
	_plan_drag = false
	if _plan_moved or _plan_r.size.x <= 0:
		return
	mark_at(ev.position)


const PLAN_SLOP := 14.0


## The plan's scroll range: 0 … how much of it hangs below the board.
func _plan_max_off() -> float:
	return maxf(0.0, _plan_r.size.y + 20.0 - board.size.y)


func _scroll_plan(dy: float) -> void:
	_plan_off = clampf(_plan_off - dy, 0.0, _plan_max_off())
	board.queue_redraw()


## A tap at `pos` on the board: the nearest wall of the room under it gets (or loses) a mark.
func mark_at(pos: Vector2) -> void:
	var p: Vector2 = (pos - _plan_r.position) / _plan_r.size
	for r in _rooms:
		var bb := _bbox(r["poly"])
		if bb.has_point(p):
			var d := {"N": p.y - bb.position.y, "S": bb.end.y - p.y, "W": p.x - bb.position.x, "E": bb.end.x - p.x}
			var best := "N"
			for k in d:
				if float(d[k]) < float(d[best]):
					best = k
			toggle_mark(str(r["id"]), best)
			return


func _side_dollhouse() -> void:
	var s := int(input["stage"])
	if s < 2:
		side.add_child(_btn(Game.t("pz.nurs02.walls" if s == 0 else "pz.nurs02.lift"), false, next_stage, 0))
		return
	side.add_child(_row_label(Game.t("pz.nurs02.plan.title"), TXT - 4))
	for m in input["marks"]:
		var room := str(m[0])
		var wall := str(m[1])
		var nm := Game.t("pz.nurs02.plan.cellar") if room == "cellar" else Game.t("room." + room)
		side.add_child(_row([_row_label("%s %s" % [nm, Zone8PuzzleScreen.AZ_ARROW.get(wall, wall)], TXT - 4),
			_btn("×", false, func() -> void: toggle_mark(room, wall), 60)]))


func _draw_dollhouse() -> void:
	# QA z9 r1 В-3: the plan gets most of the board's width and may be taller than the board (dragged up and down);
	# the doll's house beside it stays whole
	var ratio := 840.0 / 1176.0
	var dw := minf(board.size.x * 0.24, (board.size.y - 20.0) * ratio)
	var doll := Rect2(Vector2(10, 10), Vector2(dw, dw / ratio))
	var pw := board.size.x - doll.end.x - 40.0
	_plan_r = Rect2(Vector2(doll.end.x + 30, 10), Vector2(pw, pw / ratio))
	_plan_off = clampf(_plan_off, 0.0, _plan_max_off())
	_plan_r.position.y -= _plan_off
	var s := int(input["stage"])
	# the doll's house, seen from its back: the plan turned by 180° (north near Clara, west on her right)
	board.draw_rect(doll.grow(6), WOOD9)
	if s == 0:
		board.draw_rect(doll, Color(0.55, 0.4, 0.28))        # the back wall and the roof still on
		_txt(doll.get_center() - Vector2(40, 0), "▦", TXT + 20, PAPER)
	else:
		for r in _rooms:
			if str(r["id"]) == "cellar" and s < 2:
				continue
			_doll_room(doll, r)
		_doll_doors(doll)
	if level() != "hard" and bool(_v.get("rose", false)):
		var rc := doll.position + Vector2(36, doll.size.y - 36)
		board.draw_circle(rc, 26, PAPER)
		board.draw_line(rc, rc + Vector2(0, 22), Color(0.7, 0.1, 0.1), 4.0)       # north — towards Clara
		_txt(rc + Vector2(-6, 40), Game.t("compass.N").substr(0, 1).to_upper(), TXT - 8, UiKit.LAMP)
	# Clara's plan of the ground floor (north up, west left) with the cellar inset; the marks on its walls
	board.draw_rect(_plan_r, PAPER)
	for r in _rooms:
		var pts := PackedVector2Array()
		for p in r["poly"]:
			pts.append(_plan_r.position + Vector2(float(p[0]), float(p[1])) * _plan_r.size)
		pts.append(pts[0])
		board.draw_polyline(pts, PLAN_INK, 2.0)
		var bb := _bbox(r["poly"])
		var nm := Game.t("pz.nurs02.plan.cellar") if str(r["id"]) == "cellar" else Game.t("room." + str(r["id"]))
		_plan_label(Rect2(_plan_r.position + bb.position * _plan_r.size, bb.size * _plan_r.size), nm)
	for m in input["marks"]:
		_wall_mark(_plan_r, str(m[0]), str(m[1]), Color(0.75, 0.15, 0.1), false)
	if _plan_max_off() > 0.0:                              # the scroll bar: there is more of the plan below / above
		var track := Rect2(Vector2(board.size.x - 14, 10), Vector2(8, board.size.y - 20))
		board.draw_rect(track, Color(PLAN_INK, 0.25))
		var k := track.size.y / (_plan_r.size.y + 20.0)
		board.draw_rect(Rect2(track.position + Vector2(0, _plan_off * k), Vector2(8, board.size.y * k)), PLAN_INK)


## A room's name on the plan, whole (QA z9 r1 В-3: «Погре», «К», «Billia»): the largest size that fits across the
## room; a narrow tall room gets it along its long side; else it is split into lines.
func _plan_label(rr: Rect2, nm: String) -> void:
	var across := _fit_fs(nm, rr.size.x - 10)
	var along := _fit_fs(nm, rr.size.y - 10) if rr.size.y > rr.size.x else 0
	if along > across and along >= 16:
		board.draw_set_transform(rr.position + Vector2(rr.size.x * 0.5 - along * 0.4, 6), PI / 2.0)   # down the middle
		board.draw_string(_font, Vector2.ZERO, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, along, PLAN_INK)
		board.draw_set_transform(Vector2.ZERO)
		return
	if across >= 16 or not (" " in nm):
		var fs := maxi(across, 13)
		board.draw_string(_font, rr.position + Vector2(5, fs + 4), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PLAN_INK)
		return
	# by words, at the largest size where the longest word fits (never «Музыкаль-ный сало-н»)
	var fs2 := 18
	while fs2 > 10:                     # EN-11: «Secretary's office» in its small room — down to 11 rather than «Sec…»
		var ok := true
		for w in nm.split(" "):
			if _font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x > rr.size.x - 6:
				ok = false
		if ok:
			break
		fs2 -= 1
	board.draw_multiline_string(_font, rr.position + Vector2(3, fs2 + 4), nm, HORIZONTAL_ALIGNMENT_LEFT, rr.size.x - 4,
		fs2, -1, PLAN_INK, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)


## The largest label size (24 … 13) at which `s` is no wider than `w`; 0 — none.
func _fit_fs(s: String, w: float) -> int:
	for fs in range(TXT - 8, 12, -1):
		if _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= w:
			return fs
	return 0


func _room(id: String) -> Dictionary:
	for r in _rooms:
		if str(r["id"]) == id:
			return r
	return {}


## The doll's view of a plan point: turned by 180°.
func _doll_pt(doll: Rect2, p: Vector2) -> Vector2:
	return doll.position + (Vector2.ONE - p) * doll.size


func _doll_room(doll: Rect2, r: Dictionary) -> void:
	var id := str(r["id"])
	var bb := _bbox(r["poly"])
	var a := _doll_pt(doll, bb.end)
	var rr := Rect2(a, bb.size * doll.size)
	var glued := Zone9Puzzles._strs(_v.get("glued", [])).has(id)
	board.draw_rect(rr, Color(0.5, 0.42, 0.34) if glued else Color(0.78, 0.7, 0.58))
	board.draw_rect(rr, WOOD9, false, 4.0)
	if glued:                                              # the east wing is glued on: closed, hatched
		for k in range(0, int(rr.size.x + rr.size.y), 14):
			board.draw_line(rr.position + Vector2(minf(k, rr.size.x), maxf(0.0, k - rr.size.x)),
				rr.position + Vector2(maxf(0.0, k - rr.size.y), minf(k, rr.size.y)), WOOD9, 1.0)
		return
	_furniture(rr, id)
	if bool(_v.get("room_labels", false)):                 # easy: the brass plates of the rooms (class C)
		var key := str(Dictionary(_v.get("label_keys", {})).get(id, "doll.label." + id))
		board.draw_string(_font, rr.position + Vector2(4, rr.size.y - 6), Game.t(key), HORIZONTAL_ALIGNMENT_LEFT,
			rr.size.x - 6, TXT - 14, BRASS_DARK)


## The miniature furniture that names a room in the doll's house (6.2: the billiard table, the long table, the
## fireplace, the clock, the stove, the cases, the barrels).
func _furniture(rr: Rect2, id: String) -> void:
	var c := rr.get_center()
	var k := minf(rr.size.x, rr.size.y)
	match id:
		"bil":
			board.draw_rect(Rect2(c - Vector2(k * 0.3, k * 0.18), Vector2(k * 0.6, k * 0.36)), Color(0.15, 0.45, 0.2))
		"din":
			board.draw_rect(Rect2(c - Vector2(rr.size.x * 0.35, k * 0.1), Vector2(rr.size.x * 0.7, k * 0.2)), WOOD9)
		"liv":
			board.draw_rect(Rect2(c - Vector2(k * 0.12, k * 0.3), Vector2(k * 0.24, k * 0.16)), Color(0.2, 0.18, 0.18))
			board.draw_circle(c + Vector2(-k * 0.2, k * 0.12), k * 0.08, Color(0.5, 0.2, 0.2))
			board.draw_circle(c + Vector2(k * 0.2, k * 0.12), k * 0.08, Color(0.5, 0.2, 0.2))
		"hall":
			board.draw_rect(Rect2(c - Vector2(k * 0.06, k * 0.2), Vector2(k * 0.12, k * 0.4)), WOOD9)
			board.draw_circle(c - Vector2(0, k * 0.12), k * 0.05, PAPER)
		"kit":
			board.draw_rect(Rect2(c - Vector2(k * 0.15, k * 0.15), Vector2(k * 0.3, k * 0.3)), Color(0.15, 0.15, 0.15))
		"lib":
			for i in 4:
				board.draw_line(rr.position + Vector2(rr.size.x * (0.2 + i * 0.2), rr.size.y * 0.2),
					rr.position + Vector2(rr.size.x * (0.2 + i * 0.2), rr.size.y * 0.8), WOOD9, 4.0)
		"cellar":
			for i in 3:
				board.draw_circle(rr.position + Vector2(rr.size.x * (0.25 + i * 0.25), rr.size.y * 0.55), k * 0.12, WOOD9)


## The little doors of the passages (a ladder in the hollow) and the cupboards (a solid back), on the walls of the doll.
func _doll_doors(doll: Rect2) -> void:
	for a in _v.get("answer", []):
		if str(a[0]) == "cellar" and int(input["stage"]) < 2:
			continue
		_wall_mark(doll, str(a[0]), str(a[1]), BRASS, true, true)
	for d in _v.get("decoy_cupboards", []):
		_wall_mark(doll, str(d[0]), str(d[1]), BRASS, true, false)


## A mark on the wall `wall` of a room: on the plan (doll = false) or on the doll's house (turned by 180°).
func _wall_mark(area: Rect2, room: String, wall: String, col: Color, doll: bool, ladder: bool = false) -> void:
	var r := _room(room)
	if r.is_empty():
		return
	var bb := _bbox(r["poly"])
	var dir: Vector2 = WALL_DIR[wall]
	var mid := bb.get_center() + dir * bb.size * 0.5
	var along := Vector2(absf(dir.y), absf(dir.x)) * minf(bb.size.x, bb.size.y) * 0.18
	var p0: Vector2
	var p1: Vector2
	if doll:
		p0 = _doll_pt(area, mid - along)
		p1 = _doll_pt(area, mid + along)
	else:
		p0 = area.position + (mid - along) * area.size
		p1 = area.position + (mid + along) * area.size
	board.draw_line(p0, p1, col, 7.0)
	if doll:
		var n := (p1 - p0).orthogonal().normalized() * 10
		if ladder:                                         # the hollow behind with its tiny ladder
			for k in 4:
				var q := p0.lerp(p1, (k + 0.5) / 4.0)
				board.draw_line(q - n, q + n, UiKit.INK, 2.0)
		else:
			board.draw_rect(Rect2(p0.lerp(p1, 0.5) - Vector2(5, 5), Vector2(10, 10)), UiKit.INK)


# ============================================================ NURS-03 «Заводной поезд» (6.3)

func _box() -> Array:
	return Zone9Puzzles._strs(_v.get("box", []))


func rail_kinds() -> Array:
	var out: Array = []
	var box := _box()
	for b in input["rails"]:
		out.append("" if int(b) < 0 else str(box[int(b)]))
	return out


func _free_rail(kind: String) -> int:
	var box := _box()
	for i in box.size():
		if box[i] == kind and not Array(input["rails"]).has(i):
			return i
	return -1


## A rail of the box into a gap: it stays only when its ends meet the gap's (else it springs back — a mechanism, not a
## check). In the blockout it turns itself to fit.
func put_rail(b: int, gap: int) -> bool:
	if _done or locked() or Array(input["rails"]).has(b):
		return false
	var gaps := Zone9Puzzles._strs(_v.get("gaps", []))
	if not Zone9Puzzles.nurs03_fits(gaps[gap], str(_box()[b])):
		return false
	input["rails"][gap] = b
	input["at"] = ""
	_save_progress()
	return true


func take_rail(gap: int) -> void:
	input["rails"][gap] = -1
	_save_progress()


func flip(c: String) -> void:
	input["ctl"][c] = "right" if str(input["ctl"][c]) == "left" else "left"
	input["at"] = ""
	_save_progress()


func _side_train() -> void:
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	var box := _box()
	for i in box.size():
		if Array(input["rails"]).has(i):
			continue
		var bi: int = i
		var b := _btn("", i == _rail_sel, func() -> void: _rail_sel = bi if _rail_sel != bi else -1, 88)
		b.custom_minimum_size = Vector2(88, 80)
		b.add_child(_rail_icon(str(box[i])))
		g.add_child(b)
	side.add_child(g)
	var gaps: Array = input["rails"]
	var row: Array = []
	for gi in gaps.size():
		var gidx: int = gi
		var filled := int(gaps[gi]) >= 0
		row.append(_btn("%d%s" % [gi + 1, " ✓" if filled else ""], filled, func() -> void:
			if int(input["rails"][gidx]) >= 0:
				take_rail(gidx)
			elif _rail_sel >= 0 and put_rail(_rail_sel, gidx):
				_rail_sel = -1, 72))
		if row.size() == 5:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))
	var ctl_row: Array = []
	for c in Zone9Puzzles.nurs03_controls(_v):
		var cid := str(c)
		ctl_row.append(_btn("%s %s" % [cid, "◀" if str(input["ctl"][cid]) == "left" else "▶"], false,
			func() -> void: flip(cid), 110))
	if not ctl_row.is_empty():
		side.add_child(_row(ctl_row))


func _rail_icon(kind: String) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(func() -> void: _rail(c, c.size * 0.5, 32, kind, Color(1.0, 0.86, 0.5)))   # bright brass on the button
	return c


## A rail by its shape: short / long straight, small / big curve, crossing, buffer stop, the hump — drawn as a piece
## of track (two rails on sleepers), thick enough to tell on a phone (QA zone9-blockout r1 В-5).
func _rail(ci: CanvasItem, c: Vector2, r: float, kind: String, col: Color) -> void:
	var paths: Array = []
	match kind:
		"s1":
			paths = [[c - Vector2(r * 0.45, 0), c + Vector2(r * 0.45, 0)]]
		"s2":
			paths = [[c - Vector2(r, 0), c + Vector2(r, 0)]]
		"c1", "c2":
			var rad := r * (0.55 if kind == "c1" else 1.05)
			var o := c + Vector2(-rad * 0.5, rad * 0.5)
			var pts: Array = []
			for k in 9:
				var a := -PI / 2 + PI / 2 * k / 8.0
				pts.append(o + Vector2(cos(a), sin(a)) * rad)
			paths = [pts]
		"x":
			paths = [[c - Vector2(r * 0.7, r * 0.7), c + Vector2(r * 0.7, r * 0.7)],
				[c + Vector2(-r * 0.7, r * 0.7), c + Vector2(r * 0.7, -r * 0.7)]]
		"b":
			paths = [[c - Vector2(r * 0.6, 0), c + Vector2(r * 0.35, 0)]]
		"r":
			paths = [[c + Vector2(-r, r * 0.35), c + Vector2(-r * 0.3, -r * 0.35), c + Vector2(r * 0.3, -r * 0.35), c + Vector2(r, r * 0.35)]]
	var w := maxf(r * 0.22, 5.0)
	for pts in paths:
		_track(ci, PackedVector2Array(pts), w, col)
	if kind == "b":                                   # the buffer stop: a block across the end
		ci.draw_rect(Rect2(c + Vector2(r * 0.35, -w * 1.6), Vector2(w * 1.2, w * 3.2)), col)


func _track(ci: CanvasItem, pts: PackedVector2Array, w: float, col: Color) -> void:
	var tie := col.darkened(0.45)
	var total := 0.0
	for k in pts.size() - 1:
		total += pts[k].distance_to(pts[k + 1])
	var step := maxf(w * 1.3, 6.0)
	var acc := 0.0
	for k in pts.size() - 1:                          # sleepers across the way
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		var d := (b - a).normalized()
		var n := d.orthogonal()
		var seg := a.distance_to(b)
		var t := fmod(step - fmod(acc, step), step)
		while t <= seg:
			var q := a + d * t
			ci.draw_line(q - n * w * 1.1, q + n * w * 1.1, tie, maxf(w * 0.45, 2.0))
			t += step
		acc += seg
	for side in [-1.0, 1.0]:                           # the two rails
		var off := PackedVector2Array()
		for k in pts.size():
			var d2: Vector2 = (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
			off.append(pts[k] + d2.orthogonal() * w * 0.6 * side)
		ci.draw_polyline(off, col, maxf(w * 0.4, 2.0))


## The main line from the depot to the tunnel, left to right; at a switch the other way is a stub below.
func _train_line() -> Array:
	var lay: Dictionary = _v.get("layout", {})
	var out: Array = []
	var node: Variant = "depot"
	var guard := 0
	while node != null and guard < 40:
		guard += 1
		var n := str(node)
		var nxt: Variant = lay.get(n)
		var stub := {}
		if typeof(nxt) == TYPE_DICTIONARY:
			var d: Dictionary = nxt
			for side_k in d:
				if Zone9Puzzles.STOPS.has(str(d[side_k])):
					stub = {"side": str(side_k), "to": str(d[side_k])}
			var main_k := "left" if str(stub.get("side", "right")) == "right" else "right"
			nxt = d.get(main_k)
		out.append({"id": n, "stub": stub})
		if n == "tunnel":
			break
		node = nxt
	return out


func _draw_train() -> void:
	board.draw_rect(Rect2(Vector2(6, 6), board.size - Vector2(12, 12)), Color(0.55, 0.62, 0.45))   # the base board
	var line := _train_line()
	var step := (board.size.x - 80) / maxf(line.size() - 1, 1)
	var y := board.size.y * 0.38
	var pos := {}
	var gaps := Zone9Puzzles._strs(_v.get("gaps", []))
	var kinds := rail_kinds()
	var lever_of := {}
	var levers: Dictionary = _v.get("levers", {})
	for lv in levers:
		for s in levers[lv]:
			lever_of[str(s)] = str(lv)
	for i in line.size():
		pos[str(line[i]["id"])] = Vector2(40 + i * step, y)
	for i in line.size() - 1:
		board.draw_line(pos[str(line[i]["id"])], pos[str(line[i + 1]["id"])], WOOD9, 4.0)
	for i in line.size():
		var e: Dictionary = line[i]
		var id := str(e["id"])
		var p: Vector2 = pos[id]
		if id == "depot":
			board.draw_rect(Rect2(p - Vector2(26, 22), Vector2(52, 44)), Color(0.3, 0.2, 0.15))
		elif id == "tunnel":
			board.draw_arc(p, 28, PI, TAU, 16, UiKit.INK, 10.0)
		elif id.begins_with("G"):
			var gi := int(id.substr(1)) - 1
			board.draw_rect(Rect2(p - Vector2(step * 0.4, 22), Vector2(step * 0.8, 44)), Color(0.45, 0.5, 0.36))
			_rail(board, p, minf(step * 0.4, 34.0), gaps[gi], Color(0.15, 0.2, 0.12, 0.45))    # the marking on the base
			if kinds[gi] != "":
				_rail(board, p, minf(step * 0.4, 34.0), kinds[gi], UiKit.INK)
			_txt(p + Vector2(-8, 44), "%d" % (gi + 1), TXT - 8, UiKit.LAMP)
		var stub: Dictionary = e["stub"]
		if not stub.is_empty():
			var ctl := str(lever_of.get(id, id))
			var on_stub := str(input["ctl"].get(ctl, "left")) == str(stub["side"])
			var sp := p + Vector2(step * 0.5, 100)
			board.draw_line(p, sp, WOOD9 if not on_stub else UiKit.LAMP, 4.0 if not on_stub else 6.0)
			_txt(sp + Vector2(6, 8), {"end": "⊣", "loop": "↺", "derail": "✕"}.get(str(stub["to"]), "?") as String, TXT, UiKit.INK)
			_txt(p + Vector2(step * 0.25 - 6, 60), "◀" if str(stub["side"]) == "left" else "▶", TXT - 8, UiKit.INK)
			board.draw_circle(p, 14, UiKit.LAMP if not on_stub else BRASS_DARK)
			_txt(p + Vector2(-14, -22), id, TXT - 10, UiKit.INK)
			pos[str(stub["to"]) + "@" + id] = sp
	for lv in levers:                                       # the rod of the lever: its switches move together
		var pts: Array = []
		for s in levers[lv]:
			if pos.has(str(s)):
				pts.append(pos[str(s)])
		for k in pts.size() - 1:
			var a: Vector2 = pts[k] - Vector2(0, 40)
			var b: Vector2 = pts[k + 1] - Vector2(0, 40)
			board.draw_dashed_line(a, b, UiKit.INK, 3.0, 10.0)
			_txt(a.lerp(b, 0.5) + Vector2(-6, -8), str(lv), TXT - 6, UiKit.INK)
	# easy: where the engine stopped (6.3 «где встал»)
	var at := str(input.get("at", ""))
	if at != "" and level() == "easy":
		var ap: Variant = pos.get(at)
		if ap == null:
			for k in pos:
				if str(k).begins_with(at + "@"):
					ap = pos[k]
		if ap != null:
			board.draw_circle(ap, 18, Color(0.8, 0.15, 0.1))


# ============================================================ BOUD-01 «Секретер» (6.4)

## The stage on the screen: 1 drawers, 2 the tray, 3 the date lock (a review shows the open lock).
func sec_stage() -> int:
	return 3 if reviewing else Zone9.boud01_stage(Game.state)


func _stage_lines() -> void:
	match sec_stage():
		1:
			_say_once("DLG-BOUD-010")
		2:
			_say_once("DLG-BOUD-011")
			if level() == "hard":
				_say_more_once("DLG-BOUD-011-H")
		3:
			_say_once("DLG-BOUD-014")
			_say_more_once({"easy": "DLG-BOUD-012", "normal": "DLG-BOUD-012-N"}.get(level(), "DLG-BOUD-013-H") as String)


## Stage 1: a drawer is pulled; the order is not confirmed before the last one (T11).
func pull(d: int) -> void:
	if _done or locked() or sec_stage() != 1 or Array(input["seq"]).has(d):
		return
	input["seq"].append(d)
	_save_progress()
	if Array(input["seq"]).size() >= Zone9Puzzles.boud01_drawers(_v).size():
		check()


func toggle_pen(g: int) -> void:
	if _done or locked() or sec_stage() != 2:
		return
	var p: Array = input["pens"]
	if p.has(g):
		p.erase(g)
	else:
		p.append(g)
	input["diff"] = -1
	_save_progress()


func wheel(i: int, step: int) -> void:
	if _done or locked() or sec_stage() != 3:
		return
	var span := 31 if i == 0 else 12
	input["lock"][i] = posmod(int(input["lock"][i]) - 1 + step, span) + 1
	_save_progress()


func _sec_check() -> void:
	var s := sec_stage()
	var res: Dictionary
	match s:
		1:
			if Array(input["seq"]).size() < Zone9Puzzles.boud01_drawers(_v).size():
				return
			res = Zone9Puzzles.boud01_drawer_check(_v, input["seq"])
		2:
			res = Zone9Puzzles.boud01_scale_check(_v, input["pens"])
		_:
			res = Zone9Puzzles.boud01_lock_check(_v, input["lock"])
	if res["ok"]:
		if s == 3:
			_save_progress()
			finish("pz.solved_generic")
			return
		right_action()
		hide_card()                                          # QA r1 М-1: the last stage's «не так» card goes
		Zone9.boud01_stage_done(Game.state, s)               # T21: saved after each stage
		_save_progress()
		Game.autosave()
		_stage_lines()
		_stage_ui()
		_refresh()
		return
	fb_params = res.get("params", {})
	wrong(str(res["rule"]))
	match s:
		1:
			input["seq"] = []                                 # all the drawers slide back
			lock_pause()
		2:
			input["diff"] = int(res["params"].get("diff", -1))
			if level() != "easy":
				input["pens"] = []                            # N, H: the pens back on the table
			lock_pause()                                      # measure_gate (decision 74.2): 3 → 6 → 10 s
		3:
			var w: Array = res["params"].get("wrong", [])
			var start: Array = _v.get("date_lock", {}).get("start", [1, 1])
			for i in input["lock"].size():
				if level() != "easy" or w.has(i):
					input["lock"][i] = int(start[i])
			if level() != "easy":
				lock_pause()
	_save_progress()
	_refresh()


func _pens() -> Array:
	return Zone9Puzzles._ints(_v.get("pens", []))


func _side_secretaire() -> void:
	match sec_stage():
		1:
			var row: Array = []
			for i in Array(_v.get("petals", [])).size():
				var d: int = i + 1
				var on := Array(input["seq"]).has(d)
				row.append(_btn("%d" % d, on, func() -> void: pull(d), 72))
				if row.size() == 4:
					side.add_child(_row(row))
					row = []
			if not row.is_empty():
				side.add_child(_row(row))
		2:
			var row2: Array = []
			var unmarked := int(_v.get("unmarked", -1))
			for g in _pens():
				var gg: int = g
				var on := Array(input["pens"]).has(gg)
				row2.append(_btn("?" if gg == unmarked else "%d" % gg, on, func() -> void: toggle_pen(gg), 80))
				if row2.size() == 3:
					side.add_child(_row(row2))
					row2 = []
			if not row2.is_empty():
				side.add_child(_row(row2))
		3:
			_attach_button()
			var l: Array = input["lock"]
			side.add_child(_row([_row_label("%d" % int(l[0])),
				_btn("▲", false, func() -> void: wheel(0, 1), 72), _btn("▼", false, func() -> void: wheel(0, -1), 72),
				_btn("+10", false, func() -> void: wheel(0, 10), 84)]))
			side.add_child(_row([_row_label(str(ROMAN[int(l[1]) - 1])),
				_btn("▲", false, func() -> void: wheel(1, 1), 72), _btn("▼", false, func() -> void: wheel(1, -1), 72)]))


func _draw_secretaire() -> void:
	var s := sec_stage()
	board.draw_rect(Rect2(Vector2(10, 10), Vector2(board.size.x - 20, board.size.y - 20)), WOOD9)
	# stage 1: the inlaid vine, a flower above every drawer; the drawers below (hard: a flower of 8 on the side panel)
	var petals := Zone9Puzzles._ints(_v.get("petals", []))
	var n := petals.size()
	var dw := minf(100.0, (board.size.x - 140) / maxf(n, 1) - 8)
	var y := 60.0
	board.draw_line(Vector2(30, y - 30), Vector2(40 + n * (dw + 8), y - 30), Color(0.3, 0.45, 0.25), 3.0)
	for i in n:
		var c := Vector2(40 + i * (dw + 8) + dw * 0.5, y)
		_flower(c, dw * 0.28, petals[i])
		var pulled := Array(input["seq"]).has(i + 1) or s > 1
		board.draw_rect(Rect2(Vector2(c.x - dw * 0.5, y + 40 + (16 if pulled else 0)), Vector2(dw, 50)),
			Color(0.62, 0.45, 0.28) if not pulled else Color(0.75, 0.58, 0.38))
		_txt(Vector2(c.x - 6, y + 74 + (16 if pulled else 0)), "%d" % (i + 1), TXT - 8, UiKit.INK)
	if _v.has("side_decoy"):
		var sx := board.size.x - 60
		board.draw_rect(Rect2(Vector2(sx - 30, 20), Vector2(50, 120)), Color(0.36, 0.25, 0.15))
		_flower(Vector2(sx - 5, 60), dw * 0.28, int(_v["side_decoy"]))
	if s < 2:
		return
	# stage 2: the tray on its axis — the counterweight on the left, the groove for the pens on the right
	var y2 := y + 150
	var cx := board.size.x * 0.35
	var sum := 0
	for g in input["pens"]:
		sum += int(g)
	var cw := int(_v.get("counterweight", 0))
	var tilt := 0.0 if s > 2 else clampf(float(sum - cw) / 40.0, -0.25, 0.25)
	var arm := Vector2(cos(tilt), sin(tilt)) * 160
	board.draw_line(Vector2(cx, y2) - arm, Vector2(cx, y2) + arm, BRASS, 8.0)
	board.draw_circle(Vector2(cx, y2), 8, BRASS_DARK)
	board.draw_rect(Rect2(Vector2(cx, y2) - arm - Vector2(26, 52), Vector2(52, 44)), BRASS_DARK)
	_txt(Vector2(cx, y2) - arm - Vector2(18, 16), "%d" % cw, TXT - 4, PAPER)
	var px := Vector2(cx, y2) + arm - Vector2(40, 20)
	var unmarked := int(_v.get("unmarked", -1))
	for k in Array(input["pens"]).size():
		board.draw_line(px + Vector2(0, -k * 8), px + Vector2(80, -k * 8), UiKit.INK, 5.0)
	# the pens on the table, the grams on their caps (hard: one with no mark; its case's label in the drawer) — below
	# the drawers' numbers (QA z9 r1 М-4: «8»/«9» went over «6»); once the tray stands they are put away (stage 3)
	var pens := _pens()
	for i in (pens.size() if s == 2 else 0):
		var p0 := Vector2(cx + 200, y2 - 10 + i * 30)
		var on := Array(input["pens"]).has(pens[i])
		board.draw_line(p0, p0 + Vector2(110, 0), Color(0.1, 0.1, 0.12, 0.35 if on else 1.0), 6.0)
		_txt(p0 + Vector2(120, 8), "?" if pens[i] == unmarked else "%d" % pens[i], TXT - 8, PAPER)
	if _v.has("case_label") and s == 2:
		board.draw_rect(Rect2(Vector2(cx + 380, y2 - 10), Vector2(90, 34)), PAPER)
		_txt(Vector2(cx + 390, y2 + 16), "%d" % int(_v["case_label"]), TXT - 6, UiKit.INK)
	# easy: after a miss the needle shows the difference (6.4 «разница числом»)
	if int(input.get("diff", -1)) > 0 and str(_v.get("scale", "")) == "diff_number":
		_txt(Vector2(cx - 20, y2 + 40), "Δ %d" % int(input["diff"]), TXT, UiKit.LAMP)
	if s < 3:
		return
	# stage 3: the date lock under the tray; the doctor's card and the orange flower in it; the note beside (rule 29)
	var y3 := y2 + 70
	var l: Array = input["lock"]
	for i in 2:
		var r := Rect2(Vector2(30 + i * 110, y3), Vector2(96, 70))
		board.draw_rect(r, BRASS)
		_txt(r.position + Vector2(18, 48), "%d" % int(l[0]) if i == 0 else str(ROMAN[int(l[1]) - 1]), TXT + 4, UiKit.INK)
	var card := Rect2(Vector2(270, y3), Vector2(220, 80))
	board.draw_rect(card, PAPER)
	_lines(card.position + Vector2(10, 28), Game.t("doc.boud.card"), TXT - 8, UiKit.INK, card.end.x)
	if level() == "easy":
		_lines(card.position + Vector2(10, 58), Game.t("doc.boud.card.back"), TXT - 12, Zone8Snaps.VIOLET, card.end.x)
	board.draw_circle(card.end + Vector2(30, -20), 14, Color(0.95, 0.92, 0.8))           # the dried orange blossom
	var nr := Rect2(Vector2(card.end.x + 60, y3 - 30), Vector2(board.size.x - card.end.x - 80, 170))   # the note whole, its «С.» too
	if src_shown("DOC-CONS-NOTE-A"):
		board.draw_rect(nr, PAPER)
		_lines(nr.position + Vector2(8, 26), Game.t("doc.cons.note_a"), TXT - 12, UiKit.INK, nr.end.x)
	elif level() == "normal":
		_dashed(nr)


func _flower(c: Vector2, r: float, petals: int) -> void:
	for k in petals:
		var a := TAU * k / maxf(petals, 1) - PI / 2
		board.draw_circle(c + Vector2(cos(a), sin(a)) * r, r * 0.42, Color(0.9, 0.78, 0.55))
	board.draw_circle(c, r * 0.38, Color(0.7, 0.45, 0.2))


# ============================================================ BOUD-02 «Шкатулка с балериной» (6.5)

func _side_ballerina() -> void:
	var poses: Array = input["poses"]
	var sel := clampi(int(input.get("sel", 0)), 0, poses.size() - 1)
	var tabs: Array = []
	for i in poses.size():
		var idx: int = i
		tabs.append(_btn("%d" % (i + 1), i == sel, func() -> void: input["sel"] = idx, 64))
	side.add_child(_row(tabs))
	var cur: Array = poses[sel]
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for f in Zone9Puzzles.FACINGS:
		var face := str(f)
		g.add_child(_btn(Game.t("pz.boud02.face." + face), str(cur[0]) == face, func() -> void: set_pose(sel, face, ""), 0))
	side.add_child(g)
	var ga := GridContainer.new()                   # two to a row: three did not fit the column (smoke 1600 × 720)
	ga.columns = 2
	ga.add_theme_constant_override("h_separation", 6)
	ga.add_theme_constant_override("v_separation", 6)
	for a in Zone9Puzzles.ARMS:
		var arm := str(a)
		ga.add_child(_btn(Game.t("pz.boud02.arms." + arm), str(cur[1]) == arm, func() -> void: set_pose(sel, "", arm), 0))
	side.add_child(ga)


func set_pose(i: int, face: String, arms: String) -> void:
	if _done or locked():
		return
	var p: Array = input["poses"][i]
	input["poses"][i] = [face if face != "" else str(p[0]), arms if arms != "" else str(p[1])]
	_save_progress()


func _draw_ballerina() -> void:
	# the inside of the lid: the drawings round from the key (easy: numbered; hard: one crossed by a child's hand)
	var lid := Zone9Puzzles.boud02_lid(_v)
	var c := Vector2(board.size.y * 0.42 + 20, board.size.y * 0.45)
	var rad := board.size.y * 0.36
	board.draw_circle(c, rad + 50, Color(0.55, 0.2, 0.25))
	board.draw_rect(Rect2(c + Vector2(-10, -rad - 46), Vector2(20, 30)), BRASS)        # the little key, at the top
	var fig := minf(rad * TAU / maxf(lid.size(), 1) * 0.55, 104.0)
	for i in lid.size():
		var a := -PI / 2 + TAU * (i + 0.5) / lid.size()
		var p := c + Vector2(cos(a), sin(a)) * rad
		var pose: Array = lid[i]["pose"]
		board.draw_circle(p, fig * 0.62, Color(0.3, 0.08, 0.12))                 # a medallion for each drawing
		_dancer(p, fig, str(pose[0]), str(pose[1]), Color(0.95, 0.9, 0.86))
		if bool(lid[i]["crossed"]):
			board.draw_line(p - Vector2(fig * 0.5, fig * 0.55), p + Vector2(fig * 0.5, fig * 0.55), Color(0.15, 0.15, 0.6), 6.0)
			board.draw_line(p + Vector2(-fig * 0.5, fig * 0.55), p + Vector2(fig * 0.5, -fig * 0.55), Color(0.15, 0.15, 0.6), 6.0)
		if bool(_v.get("numbered", false)):
			_txt(p + Vector2(fig * 0.45, -fig * 0.4), "%d" % (i + 1), TXT - 4, UiKit.LAMP)
	# the dancer on her pin: the pose being set now
	var poses: Array = input["poses"]
	var sel := clampi(int(input.get("sel", 0)), 0, poses.size() - 1)
	var cur: Array = poses[sel]
	var bc := Vector2(minf(board.size.x - 110, c.x + rad + 180), board.size.y * 0.5)
	board.draw_circle(bc + Vector2(0, 90), 60, BRASS_DARK)
	_dancer(bc, 150, str(cur[0]), str(cur[1]), Color(0.95, 0.85, 0.85))
	_txt(bc + Vector2(-10, -110), "%d" % (sel + 1), TXT, UiKit.LAMP)


## A dancer seen by a phone (QA zone9-blockout r1 В-4): where she faces reads from big shapes — the whole body leans to
## the side she turns to, her dark hair covers the head from behind (all of it — her back; half — a side; a cap —
## facing Clara, with the face light); the arms are thick, with round hands, down / out / up.
func _dancer(c: Vector2, h: float, face: String, arms: String, col: Color) -> void:
	var lean := {"left": -0.22, "right": 0.22}.get(face, 0.0) as float
	var up := Vector2(sin(lean), -cos(lean))                 # the body's axis, leaning to her side
	var side := up.orthogonal() * -1.0                       # to the right of the axis
	var hip := c + Vector2(0, h * 0.12)
	var neck := hip + up * h * 0.38
	var hr := h * 0.15
	var head := neck + up * hr * 1.1
	var ink := Color(0.12, 0.08, 0.06)
	var lw := maxf(h * 0.065, 3.0)
	# the tutu and the legs
	board.draw_colored_polygon(PackedVector2Array([hip - side * h * 0.32 + up * h * 0.02, hip + side * h * 0.32 + up * h * 0.02,
		hip + up * h * 0.16]), col)
	board.draw_line(hip, hip - up * h * 0.38 - side * h * 0.08, col, lw)
	board.draw_line(hip, hip - up * h * 0.38 + side * h * 0.08, col, lw)
	board.draw_line(hip, neck, col, lw * 1.4)
	# the head: light face, dark hair by the facing
	board.draw_circle(head, hr, col)
	match face:
		"front":
			board.draw_arc(head, hr * 0.85, PI * 1.1, PI * 1.9, 12, ink, hr * 0.45)   # the hair cap on top
			board.draw_circle(head + Vector2(-hr * 0.38, hr * 0.1), hr * 0.18, ink)
			board.draw_circle(head + Vector2(hr * 0.38, hr * 0.1), hr * 0.18, ink)
		"back":
			board.draw_circle(head, hr, ink)                                         # all hair
			board.draw_circle(head + up * hr * 0.95, hr * 0.5, ink)                  # the bun
		"left", "right":
			var back_dir := 1.0 if face == "left" else -1.0                          # the hair is on the back of her head
			var pts := PackedVector2Array()
			for k in 13:
				var a := -PI / 2 + PI * k / 12.0
				pts.append(head + Vector2(cos(a) * back_dir, sin(a)) * hr)
			board.draw_colored_polygon(pts, ink)
			board.draw_circle(head + Vector2(back_dir * hr * 0.9, -hr * 0.6), hr * 0.45, ink)   # the bun behind
			board.draw_colored_polygon(PackedVector2Array([head + Vector2(-back_dir * hr * 0.9, -hr * 0.2),
				head + Vector2(-back_dir * hr * 1.55, hr * 0.15), head + Vector2(-back_dir * hr * 0.9, hr * 0.35)]), col)
	# the arms from the shoulders
	var sh := neck - up * h * 0.03
	var dirs := {"down": [Vector2(-0.45, 0.9), Vector2(0.45, 0.9)], "side": [Vector2(-1, -0.05), Vector2(1, -0.05)],
		"up": [Vector2(-0.4, -1), Vector2(0.4, -1)]}.get(arms, [Vector2(-0.45, 0.9), Vector2(0.45, 0.9)]) as Array
	for dv in dirs:
		var d: Vector2 = (dv as Vector2).normalized()
		var hand := sh + d * h * 0.36
		board.draw_line(sh, hand, col, lw)
		board.draw_circle(hand, lw * 0.9, col)


# ============================================================ BOUD-03 «Две утечки» (6.6)

func cycle_year(row: String) -> void:
	if _done or locked():
		return
	var years := Zone9Puzzles._ints(_v.get("years", []))
	var cur := int(input["grid"][row][0])
	var i := years.find(cur)
	input["grid"][row][0] = years[0] if i < 0 else (0 if i + 1 >= years.size() else years[i + 1])
	_save_progress()


func set_supplier(row: String, sup: String) -> void:
	if _done or locked():
		return
	input["grid"][row][1] = "" if str(input["grid"][row][1]) == sup else sup
	_save_progress()


func _side_leaks_grid() -> void:
	for r in Zone9Puzzles._strs(_v.get("rows_used", [])):
		var row := str(r)
		var cell: Array = input["grid"][row]
		side.add_child(UiKit.label(Game.t("pz.boud03.row_" + row.to_lower()), TXT - 6, UiKit.LAMP))   # EN pass r1: whole, wrapped
		side.add_child(_row([
			_btn("%d" % int(cell[0]) if int(cell[0]) > 0 else "—", false, func() -> void: cycle_year(row), 120),
			_btn(Game.t("pz.boud03.sup_reg"), str(cell[1]) == "reg", func() -> void: set_supplier(row, "reg"), 0),
			_btn(Game.t("pz.boud03.sup_vt"), str(cell[1]) == "vt", func() -> void: set_supplier(row, "vt"), 0)]))


func _draw_leaks_grid() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), PAPER)
	var x1 := board.size.x * 0.55
	var x2 := board.size.x * 0.72
	_txt(Vector2(x1, 50), Game.t("pz.boud03.col_year"), TXT - 6, PLAN_INK)
	_txt(Vector2(x2, 50), Game.t("pz.boud03.col_supplier"), TXT - 6, PLAN_INK)
	var y := 100.0
	for r in Zone9Puzzles._strs(_v.get("rows_used", [])):
		var cell: Array = input["grid"][r]
		board.draw_line(Vector2(20, y - 34), Vector2(board.size.x - 20, y - 34), PLAN_INK, 1.0)
		board.draw_string(_font, Vector2(24, y), Game.t("pz.boud03.row_" + str(r).to_lower()), HORIZONTAL_ALIGNMENT_LEFT,
			x1 - 40, TXT - 8, PLAN_INK)
		if int(cell[0]) > 0:
			_txt(Vector2(x1, y), "%d" % int(cell[0]), TXT - 4, UiKit.INK)
		if str(cell[1]) != "":
			_txt(Vector2(x2, y), Game.t("pz.boud03.sup_" + str(cell[1])), TXT - 6, UiKit.INK)
		y += 64
