class_name Zone11PuzzleScreen
extends Zone10PuzzleScreen
## Blockout screens of the zone-11 puzzles (slice-11-spec v0.3, 6.1–6.9; playable without art). The widgets of the
## zone-5 … zone-10 screens, a mode per node.screen:
##   code_lock   (PASS-04) — the padlock of the cache, four wheels; the plate «_ _ / _ _»; easy — a wheel clicks when right;
##   bell_wire   (PASS-01) — the wire by the crawl: find the twist and the peephole (no wrong answer; hard — the lantern);
##   periscope   (PASS-03) — the niches from above, one-sided mirrors 4 / 8 positions; easy — the light live; normal /
##                           hard — «Зажечь фонарь» checks it whole, after a mistake no beam is shown (decision 80 п. 3);
##   fork_marks  (PASS-02) — the plan and the frame of the fork reached, a turn per fork; easy — fork by fork;
##   maze_path   (PASS-05) — the plan with the hidden fork, the turns and «Идти»; the valve before the call: the path kept;
##   gate_tape   (GATE-04) — the gate tape and the bus timetable, three slots and the conclusion;
##   supper_grid (DIN-02)  — the dining room from above: the seats, who left at a quarter to eight, who could pass.
## BIL-03 in zone 11 is the zone-10 screen (julian_slots). Rules 29 / C.4 (sources), 70a / 76 (the pause 3 → 6 → 10 s,
## normal and hard check the whole sheet and clear it after a mistake) as in zones 8–10.
## Rules and answers: Zone11Puzzles. Tests drive it with set_answer(Zone11Puzzles.solution(...)) + check().

const ACT11 := {"code_lock": "pz.pass04.open", "periscope": "pz.pass03.light", "fork_marks": "pz.pass02.record",
	"maze_path": "pz.pass05.go", "gate_tape": "pz.gate04.check", "supper_grid": "pz.din02.check"}
## Rule 29 / C.4: what lies beside a puzzle — the registration number (the letters of «Grimm»); the legend of the hall
## clock by the marks; the route and the snapshot of the periscope by the plan; the tape and the timetable; the seating.
const SOURCES11 := {
	"PZ-PASS-04": [["CL-GRIMM-LETTERS", "SNAP-ARCH-INVOICE"]],   # Ф-IV-1 (C-4): the letters or the invoice's stamp
	"PZ-PASS-02": [["CL-HALL-DIAL", "SNAP-HALL-DIAL"]],
	"PZ-PASS-05": [["CL-FORK-ROUTE", "CL-FELIX-PLAN"]],
	"PZ-GATE-04": [["SNAP-GATE-TAPE"], ["SNAP-BUS-SCHEDULE"]],
	"PZ-DIN-02": [["SNAP-DIN-SEATING"]],
}
## DIN-02 step 2: the testimonies (fact keys of «Люди», spec 6.7).
const TESTIMONY := ["fact.felix.left", "fact.martha.supper_study", "fact.martha.supper_tray", "fact.julian.supper",
	"fact.cord.supper", "fact.ida.supper"]
const TURN_SIGN := {"L": "←", "S": "↑", "R": "→"}
const DARKNESS := Color(0.06, 0.05, 0.05)
const WIRE := Color(0.55, 0.15, 0.12)

var _lamp := Vector2(-999, -999)      # bell_wire, hard: the lantern's spot under the finger
var _walk: Dictionary = {}            # maze_path: the last walk drawn (the lantern's way)
var _dark := false                    # periscope, normal / hard: after a mistake the beam is not shown


func sources_table() -> Dictionary:
	return SOURCES11


func _bg_name() -> String:
	return ""                         # cu_pass_* / cu_gate04 / cu_din02 come with the blockout (programmer 2)


# ------------------------------------------------------------ open / fresh / review

func _fresh() -> Dictionary:
	match mode:
		"code_lock":
			var w: Array = []
			for i in int(_v.get("wheels", 4)):
				w.append(0)
			return {"wheels": w}
		"bell_wire":
			return {"found": []}
		"periscope":
			return {"angles": Zone11Puzzles.pass03_start(_v)}
		"fork_marks":
			return {"turns": []}
		"maze_path":
			return {"turns": [], "hidden": ""}
		"gate_tape":
			return {"put": {}}
		"supper_grid":
			var seats := {}
			if bool(_v.get("seats_filled", false)):
				seats = Zone11Puzzles.din02_seats(_v)
			return {"seats": seats, "left": {}, "who": ""}
	return {}


func _on_open() -> void:
	match mode:
		"bell_wire":
			board.mouse_filter = Control.MOUSE_FILTER_STOP
			board.gui_input.connect(_on_board_input)
		"fork_marks":
			_say_once("DLG-PASS-011")                      # «по сторонам света» — a fact, not the way (spec 9)
			if level() != "hard" and _has_symbols():
				_say_more_once("DLG-PASS-012")            # «Кружок. Две дуги…» — easy / normal only (6.4)
		"maze_path":
			_say_once("DLG-PASS-060")
			Game.state.give("SNAP-PASS-PLAN")              # 8.2: the plan in «Снимки» after the first look
	var key := str(ACT11.get(mode, ""))
	if key != "":
		var act := add_action_button(Game.t(key), 320)
		act.pressed.connect(check)
	_stage_ui()


func _has_symbols() -> bool:
	for m in _v.get("marks", []):
		if not str(m).contains(">"):
			return true
	return false


func _stage_ui() -> void:
	if _action == null or _done:
		return
	match mode:
		"code_lock":
			_action.visible = str(_v.get("check", "whole")) != "per_wheel"
		"periscope":
			_action.visible = str(_v.get("light", "dark")) != "live"
		"fork_marks":
			_action.visible = str(_v.get("check", "whole")) != "per_fork"
		"maze_path":
			_action.text = Game.t("pz.pass05.next" if Game.state.has(Zone11.AT_VALVE) and Zone11.valve_open(Game.state)
				else "pz.pass05.go")
		"gate_tape":
			_action.visible = str(_v.get("check", "whole")) != "per_slot" or _gate_full()


func _review() -> void:
	begin_review()
	set_answer(Zone11Puzzles.solution(Game.data, pz, level()))
	_refresh()


func _on_lock_end() -> void:
	_refresh()


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"code_lock":
			res = Zone11Puzzles.pass04_check(Zone11Puzzles.pass04_answer(Game.data, level()), input["wheels"])
		"bell_wire":
			if Zone11Puzzles.pass01_done(_v, input["found"]):
				_save_progress()
				finish("pz.solved_generic")
			return
		"periscope":
			res = Zone11Puzzles.pass03_check(_v, input["angles"])
			if not res["ok"] and str(_v.get("light", "dark")) == "live":
				return                                     # easy: the light is seen at once; no «Неверно»
		"fork_marks":
			res = Zone11Puzzles.pass02_check(_v, input["turns"])
		"maze_path":
			_maze_go()
			return
		"gate_tape":
			res = Zone11Puzzles.gate04_check(Game.data, level(), input["put"])
		"supper_grid":
			res = Zone11Puzzles.din02_check(_v, input["seats"], _left_list(), str(input["who"]))
		_:
			return
	if res["ok"]:
		_save_progress()
		finish("pz.solved_generic")
		return
	_wrong(res)


func _wrong(res: Dictionary) -> void:
	fb_params = res.get("params", {})
	var easy := level() == "easy"
	wrong("wrong")
	match mode:
		"code_lock":
			if easy:
				for i in res.get("params", {}).get("wrong", []):
					input["wheels"][int(i)] = 0
			else:
				input = _fresh()                           # N, H: the wheels back to zero (decision 76)
		"periscope":
			input = _fresh()                               # the mirrors back; no beam where it was lost (decision 80 п. 3)
			_dark = true
		"fork_marks":
			if easy:
				input["turns"].pop_back()                  # the wrong turn off; the fork stays lit
			else:
				input = _fresh()
		"gate_tape":
			if easy:
				for s in res.get("params", {}).get("wrong", []):
					input["put"].erase(str(s))
			else:
				input = _fresh()
		"supper_grid":
			if easy:
				var step := int(res.get("params", {}).get("step", 0))
				if step == 2:
					input["left"] = {}
				elif step == 3:
					input["who"] = ""
			else:
				input = _fresh()
	lock_pause()
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of Zone11Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"code_lock":
			input["wheels"] = Array(ans).duplicate()
		"bell_wire":
			for s in ans:
				find_spot(str(s))
				if _done:
					return
		"periscope":
			input["angles"] = Array(ans).duplicate()
		"fork_marks":
			input["turns"] = Array(ans).duplicate()
		"maze_path":
			var d: Dictionary = ans
			input["turns"] = Array(d.get("turns", [])).duplicate()
			input["hidden"] = str(d.get("hidden", ""))
		"gate_tape":
			input["put"] = Dictionary(ans).duplicate()
		"supper_grid":
			var g: Dictionary = ans
			input["seats"] = Dictionary(g.get("seats", {})).duplicate()
			input["left"] = {}
			for k in Zone11Puzzles.GUESTS:
				input["left"][k] = Array(g.get("left", [])).has(k)
			input["who"] = str(g.get("who", ""))
	_refresh()


func _on_board_input(ev: InputEvent) -> void:
	if _done or locked():
		return
	if mode != "bell_wire":
		super._on_board_input(ev)
		return
	var pos := Vector2.ZERO
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
	elif ev is InputEventScreenTouch and ev.pressed:
		pos = ev.position
	elif ev is InputEventMouseMotion and bool(_v.get("torch", false)):
		_lamp = ev.position                                # hard: the lantern follows the finger
		board.queue_redraw()
		return
	else:
		return
	tap_board(pos)


func tap_board(pos: Vector2) -> void:
	if mode == "bell_wire":
		_lamp = pos
		for s in Zone11Puzzles.pass01_spots(_v):
			if wire_spot_pos(str(s)).distance_to(pos) <= UiKit.TAP * 0.6:
				find_spot(str(s))
				return
		board.queue_redraw()
		return
	super.tap_board(pos)


# ============================================================ PASS-04 «Тайник» (6.1)

func turn_wheel(i: int, step: int) -> void:
	if _done or locked():
		return
	input["wheels"][i] = posmod(int(input["wheels"][i]) + step, 10)
	_save_progress()
	_refresh()
	if str(_v.get("check", "whole")) == "per_wheel":
		# easy: the right digit clicks; all four — the shackle springs
		if Zone11Puzzles.pass04_check(Zone11Puzzles.pass04_answer(Game.data, level()), input["wheels"])["ok"]:
			check()


func wheel_clicked(i: int) -> bool:
	var ans := Zone11Puzzles.pass04_answer(Game.data, level())
	return str(_v.get("check", "whole")) == "per_wheel" and i < ans.size() and int(input["wheels"][i]) == int(ans[i])


func _side_code_lock() -> void:
	_attach_button()
	for i in int(_v.get("wheels", 4)):
		var ii: int = i
		side.add_child(_row([_row_label("%d%s" % [int(input["wheels"][i]), "  ✓" if wheel_clicked(i) else ""]),
			_btn("▲", false, func() -> void: turn_wheel(ii, 1), 90),
			_btn("▼", false, func() -> void: turn_wheel(ii, -1), 90)]))


func _draw_code_lock() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.22, 0.16, 0.12))
	# the little door of the niche and the padlock on its hasp
	var door := Rect2(Vector2(board.size.x * 0.08, 30), Vector2(board.size.x * 0.5, board.size.y * 0.62))
	board.draw_rect(door, WOOD9)
	board.draw_rect(door, Color(0.1, 0.07, 0.05), false, 4.0)
	var lock := Rect2(door.get_center() - Vector2(110, 40), Vector2(220, 150))
	board.draw_arc(lock.position + Vector2(110, 0), 60, PI, TAU, 24, IRON, 12.0)
	board.draw_rect(lock, BRASS)
	var n := int(_v.get("wheels", 4))
	for i in n:
		var wr := Rect2(lock.position + Vector2(14 + i * 50, 24), Vector2(40, 60))
		board.draw_rect(wr, Color(0.15, 0.12, 0.08))
		_txt(wr.position + Vector2(10, 44), str(int(input["wheels"][i])), TXT, UiKit.IVORY if not wheel_clicked(i) else UiKit.LAMP)
	# the brass plate: «_ _ / _ _» (the format of the registration number, 5.4)
	_txt(lock.position + Vector2(36, 128), "_ _ / _ _", TXT - 2, UiKit.INK)
	# the source beside (rule 29): the card with the number — easy at once, normal after «Приложить»
	var sr := Rect2(Vector2(board.size.x * 0.62, 30), Vector2(board.size.x * 0.34, board.size.y * 0.5))
	if src_shown("CL-GRIMM-LETTERS"):
		board.draw_rect(sr, UiKit.IVORY)
		var by := pass04_source()
		_lines(sr.position + Vector2(10, 34), Zone2PuzzleScreen.source_name(by), TXT - 10, UiKit.INK, sr.end.x)
		if by == "SNAP-ARCH-INVOICE":
			Zone7Snaps.invoice_stamp(board, sr, Zone7.felix_reg_no(Game.data), TXT - 10)   # the stamp: «Рег. № …»
	elif level() == "normal":
		_dashed(sr)


## PASS-04 (QA full-run r1 С-4, Ф-IV-1): which source lies beside — the letters of SEC-02, else the snapshot of the
## ARCH-04 invoice with Felix's stamp (both carry the number; the player has at least one of them).
func pass04_source() -> String:
	for m in ["CL-GRIMM-LETTERS", "SNAP-ARCH-INVOICE"]:
		if Zone2PuzzleScreen.owns(m) and (level() == "easy" or Game.state.has("attached.%s.%s" % [pz, m])):
			return m
	return ""


# ============================================================ PASS-01 «Провод звонка» (6.2)

func _wire_rect() -> Rect2:
	return Rect2(Vector2(10, 10), board.size - Vector2(20, 20))


func wire_spot_pos(key: String) -> Vector2:
	var at: Array = _v.get("spots", {}).get(key, {}).get("at", [0, 0])
	var r := _wire_rect()
	return r.position + Vector2(float(at[0]) * r.size.x, float(at[1]) * r.size.y)


## A place found (the twist, the peephole): its line; both — the card adds itself (no wrong answer, decision 71.4).
func find_spot(s: String) -> void:
	if _done or locked() or input["found"].has(s):
		return
	input["found"].append(s)
	_say(str(_v.get("spots", {}).get(s, {}).get("line", "")))
	_save_progress()
	_refresh()
	check()


func _side_bell_wire() -> void:
	var found: Array = input["found"]
	side.add_child(_row_label("%d / %d" % [found.size(), Zone11Puzzles.pass01_spots(_v).size()], TXT - 4, UiKit.LAMP))


func _draw_bell_wire() -> void:
	var r := _wire_rect()
	board.draw_rect(r, Color(0.28, 0.2, 0.16))
	for k in 8:                                              # the brick courses
		board.draw_line(r.position + Vector2(0, r.size.y * k / 8.0), r.position + Vector2(r.size.x, r.size.y * k / 8.0),
			Color(0.2, 0.14, 0.11), 2.0)
	# the crawl up the west wall, the wire out of it and down
	board.draw_rect(Rect2(r.position + Vector2(r.size.x * 0.62, 0), Vector2(r.size.x * 0.3, r.size.y * 0.55)), Color(0.08, 0.06, 0.05))
	var tw := wire_spot_pos("twist")
	board.draw_line(Vector2(tw.x, r.position.y), Vector2(tw.x, r.end.y), WIRE, 4.0)
	board.draw_line(tw, tw + Vector2(30, 24), WIRE, 3.0)             # the fresh twist down
	board.draw_line(tw + Vector2(0, 10), tw + Vector2(-18, 22), WIRE, 3.0)   # the end bent back by a tug
	var ph := wire_spot_pos("peephole")
	board.draw_circle(ph, 7, Color(0.95, 0.85, 0.55))                 # the peephole: the sunny drawing room beyond
	var hl := bool(_v.get("highlight", false))
	for s in Zone11Puzzles.pass01_spots(_v):
		var c := wire_spot_pos(str(s))
		if input["found"].has(s):
			board.draw_arc(c, maxf(26.0, UiKit.TAP * 0.4), 0, TAU, 40, UiKit.LAMP, 4.0)
		elif hl:
			board.draw_arc(c, maxf(26.0, UiKit.TAP * 0.4), 0, TAU, 40, Color(UiKit.LAMP, 0.45), 2.0)
	if bool(_v.get("torch", false)):
		# hard: the close-up dark, only the lantern's spot under the finger (6.2)
		var rad := minf(r.size.x, r.size.y) * 0.18
		for y in range(int(r.position.y), int(r.end.y), 16):
			for x in range(int(r.position.x), int(r.end.x), 16):
				if Vector2(x + 8, y + 8).distance_to(_lamp) > rad:
					board.draw_rect(Rect2(Vector2(x, y), Vector2(16, 16)), Color(DARKNESS, 0.96))


# ============================================================ PASS-03 «Перископ» (6.3)

func turn_mirror(i: int, step: int) -> void:
	if _done or locked():
		return
	var pos := Zone11Puzzles.positions(_v)
	var k := pos.find(int(input["angles"][i]))
	input["angles"][i] = int(pos[posmod(k + step, pos.size())])
	_dark = false
	_save_progress()
	_refresh()
	if str(_v.get("light", "dark")) == "live":
		check()


## The beam drawn now: easy — live; normal / hard — only once solved (after a mistake nothing, decision 80 п. 3).
func beam_shown() -> Dictionary:
	if str(_v.get("light", "dark")) == "live" or _done:
		return Zone11Puzzles.periscope_run(_v, input["angles"])
	return {}


func _side_periscope() -> void:
	_lines_label(Game.t("pz.pass03.plate"))
	var a: Array = input["angles"]
	for i in a.size():
		var ii: int = i
		side.add_child(_row([_row_label("M%d  %d°" % [i + 1, int(a[i])]),
			_btn("↺", false, func() -> void: turn_mirror(ii, -1), 90),
			_btn("↻", false, func() -> void: turn_mirror(ii, 1), 90)]))


func _draw_periscope() -> void:
	var r := Rect2(Vector2(10, 10), board.size - Vector2(20, 20))
	Zone11Snaps.periscope(board, _v, r, input["angles"], beam_shown())


# ============================================================ PASS-02 «Метки на развилках» (6.4)

## The forks reached by the turns written so far (the true route's numbering F1…Fn).
func reached() -> Array:
	var p5 := Zone11Puzzles.maze_plan(Game.data, level())
	var w := Zone11Puzzles.maze_walk(p5, input["turns"])
	return w["forks"] if str(w["end"]) == "more" else []


## The fork whose frame is shown: the next one to decide (-1 — the turns lead away from the marks).
func current_fork() -> int:
	var n := Array(input["turns"]).size()
	var forks := Zone11Puzzles.maze_forks(Game.data, level())
	if n >= forks.size():
		return -1
	var r := reached()
	return n if not r.is_empty() and Vector2i(r[-1]) == Vector2i(forks[n]) else -1


func put_turn(t: String) -> void:
	if _done or locked():
		return
	var n := int(Zone11Puzzles.FORKS[level()])
	if Array(input["turns"]).size() >= n:
		return
	input["turns"].append(t)
	_save_progress()
	if str(_v.get("check", "whole")) == "per_fork":
		var ans := Zone11Puzzles.pass02_answer(_v)
		var i := Array(input["turns"]).size() - 1
		if str(ans[i]) != t:
			_wrong({"ok": false, "rule": "wrong", "params": {"wrong": [i]}})
			return
		if Array(input["turns"]).size() == ans.size():
			_refresh()
			check()
			return
	_refresh()


func undo_turn() -> void:
	if _done or locked() or Array(input["turns"]).is_empty():
		return
	input["turns"].pop_back()
	_save_progress()
	_refresh()


func _side_fork_marks() -> void:
	_attach_button()
	_tall_buttons()
	var words: Array = []
	for t in input["turns"]:
		words.append(TURN_SIGN.get(str(t), "?"))
	side.add_child(_row_label("%s  %s" % [Game.t("pz.title.PZ-PASS-02"), " ".join(words)], TXT - 4, UiKit.LAMP))
	var row := _row([_btn(TURN_SIGN["L"], false, func() -> void: put_turn("L"), 110),
		_btn(TURN_SIGN["S"], false, func() -> void: put_turn("S"), 110),
		_btn(TURN_SIGN["R"], false, func() -> void: put_turn("R"), 110),
		_btn("⌫", false, undo_turn, 100)])
	for b in row.get_children():
		if b is Button:
			b.custom_minimum_size.y = UiKit.TAP
	side.add_child(row)
	# QA r2 Н-5: Clara's two thoughts at the forks fit under the buttons without scrolling (normal: with «Приложить»)
	info_label.add_theme_font_size_override("font_size", TXT - 8)


## The plan on the left, the frame of the fork reached on the right — side by side, never over each other (QA r1 К-1).
## Under the frame — the plaque of that fork large (decision 92, QA paint r1 С-1: in the frame it is ~20 px and the
## north ray is lost); drawn from the same mark, so it reads on every level.
func fork_rects() -> Array:
	var x := board.size.x * 0.6
	var w := board.size.x * 0.38
	var ph := (board.size.y - 50) * 0.46
	return [Rect2(Vector2(10, 10), Vector2(board.size.x * 0.56, board.size.y - 20)),
		Rect2(Vector2(x, 20), Vector2(w, ph)),
		Rect2(Vector2(x, 30 + ph), Vector2(w, board.size.y - 40 - ph))]


func _draw_fork_marks() -> void:
	var p5 := Zone11Puzzles.maze_plan(Game.data, level())
	var pr: Rect2 = fork_rects()[0]
	var path: Array = Zone11Puzzles.maze_walk(p5, input["turns"])["path"]
	Zone11Snaps.plan(board, p5, pr, false, path)
	var forks := Zone11Puzzles.maze_forks(Game.data, level())
	var courses: Array = Zone11Puzzles.pass02_route(_v.get("marks", []), Zone11Puzzles.entry_heading(Game.data, level()))["courses"]
	var c := Zone11Snaps.plan_cell(p5, pr)
	for i in forks.size():
		var q := Zone11Snaps.plan_pos(p5, pr, forks[i])
		_txt(q + Vector2(c * 0.3, -c * 0.3), "F%d" % (i + 1), int(maxf(c * 0.35, 12)), UiKit.IVORY)
		if bool(_v.get("course_on_plan", false)) and i < courses.size():
			_compass_arrow(q + Vector2(-c * 0.5, -c * 0.5), str(courses[i]), c * 0.3, UiKit.LAMP)   # easy: the course
	# the frame of the fork reached: the mark on the wall
	var fr: Rect2 = fork_rects()[1]
	board.draw_rect(fr, Color(0.25, 0.18, 0.14))
	var k := current_fork()
	var marks: Array = _v.get("marks", [])
	var pic := frame_picture()
	_draw_plaque(fork_rects()[2], k, marks, forks.size())
	if pic != "" and _picture(fr, pic):
		if k >= 0:
			_txt(fr.position + Vector2(10, 30), "F%d" % (k + 1), TXT - 6, UiKit.LAMP)
	elif Array(input["turns"]).size() >= forks.size() and str(_v.get("end", "")) == "dash":
		board.draw_line(fr.get_center() - Vector2(40, 0), fr.get_center() + Vector2(40, 0), UiKit.IVORY, 8.0)   # «конец»
	elif k >= 0 and k < marks.size():
		_mark_frame(fr, Zone11Puzzles.parse_mark(marks[k]), k == 0)
		_txt(fr.position + Vector2(10, 30), "F%d" % (k + 1), TXT - 6, UiKit.LAMP)
	else:
		_txt(fr.get_center() - Vector2(20, 0), "…", TXT + 10, UiKit.FOG)


## The plaque of fork k cut out large, as painted on the wall: the pale stone, the north sign on the left (its north
## ray solid black, the others outlined) and the arrow on its right; the arcs, the ring; the dash «конец» at the valve.
func _draw_plaque(r: Rect2, k: int, marks: Array, n_forks: int) -> void:
	board.draw_rect(r, Color(0.2, 0.16, 0.13))
	var plate := r.grow(-10)
	board.draw_rect(plate, Color(0.84, 0.81, 0.73))
	board.draw_rect(plate, Color(0.45, 0.4, 0.34), false, 3.0)
	if k >= 0 and k < marks.size():
		_mark_frame(plate, Zone11Puzzles.parse_mark(marks[k]), k == 0, true)
		_txt(plate.position + Vector2(10, 30), "F%d" % (k + 1), TXT - 8, UiKit.INK)
	elif Array(input["turns"]).size() >= n_forks and str(_v.get("end", "")) == "dash":
		var c := plate.get_center()
		board.draw_line(c - Vector2(plate.size.x * 0.2, 0), c + Vector2(plate.size.x * 0.2, 0), UiKit.INK, 10.0)


## The close-up of the fork now in the frame (blockout 14.4: one fork, the mark as a variant): an arrow by its side of
## the world — cu_pass_fork_<n|e|s|w>, the first fork with the sign of the north — cu_pass_fork_first_<n|e|w>, the
## symbols — cu_pass_fork_ring / _arcs; all turns written on normal / hard — the valve with the dash «конец»
## (cu_pass_valve_dash). "" — nothing to show (the turns lead away from the marks).
func frame_picture() -> String:
	var forks := Zone11Puzzles.maze_forks(Game.data, level())
	var marks: Array = _v.get("marks", [])
	if Array(input["turns"]).size() >= forks.size():
		return "cu_pass_valve_dash" if str(_v.get("end", "")) == "dash" else ""
	var k := current_fork()
	if k < 0 or k >= marks.size():
		return ""
	return Zone11Puzzles.fork_picture(marks[k], k == 0)


var _pics := {}                       # asset → Texture2D (null — no picture: the code draws the mark)


## The close-up `asset` fitted into r (aspect kept, centred); false — no picture yet.
func _picture(r: Rect2, asset: String) -> bool:
	if not _pics.has(asset):
		_pics[asset] = Game.data.texture("cu", asset)
	var tex: Texture2D = _pics[asset]
	if tex == null:
		return false
	var sz := Vector2(tex.get_size())
	var k := minf(r.size.x / sz.x, r.size.y / sz.y)
	board.draw_texture_rect(tex, Rect2(r.get_center() - sz * k * 0.5, sz * k), false)
	return true


## A mark of the builder cut in the wall: an arrow by the side of the world (seen on the plan's north-up frame), the
## north sign by the first one (a four-point star, its north ray black — no letter, decision 81), two arcs, a ring.
func _mark_frame(fr: Rect2, pm: Dictionary, first: bool, on_plate: bool = false) -> void:
	var c := fr.get_center()
	var u := minf(fr.size.x, fr.size.y) / 160.0          # 1 on the old frame; the plaque scales it up
	var cut := Color(0.13, 0.11, 0.1) if on_plate else UiKit.IVORY   # on the pale plaque the cut is dark
	var black := Color(0.08, 0.07, 0.06)
	match str(pm["kind"]):
		"arrow":
			if not first:
				_compass_arrow(c, str(pm["arrow"]), fr.size.y * 0.25, cut)
			elif not on_plate:
				_compass_arrow(c, str(pm["arrow"]), fr.size.y * 0.25, cut)
				var s0 := c + Vector2(fr.size.x * 0.32, -fr.size.y * 0.3)
				for d in ["N", "E", "S", "W"]:
					var dv0: Vector2 = Vector2(Zone11Puzzles.VEC[d]) * Vector2(1, -1)
					board.draw_colored_polygon(PackedVector2Array([s0 + dv0 * 22, s0 + dv0.orthogonal() * 5, s0 - dv0.orthogonal() * 5]),
						UiKit.INK if d == "N" else UiKit.IVORY)
			else:
				# as cut on the wall: the north sign on the left, the arrow on its right
				_compass_arrow(c + Vector2(fr.size.x * 0.14, 0), str(pm["arrow"]), fr.size.y * 0.2, cut)
				var s := c - Vector2(fr.size.x * 0.24, 0)
				var ray := 34.0 * u
				for d in ["N", "E", "S", "W"]:
					var dv: Vector2 = Vector2(Zone11Puzzles.VEC[d]) * Vector2(1, -1)
					var tri := PackedVector2Array([s + dv * ray, s + dv.orthogonal() * ray * 0.24, s - dv.orthogonal() * ray * 0.24])
					if d == "N":
						board.draw_colored_polygon(tri, black)            # the north ray solid black (decision 81)
					else:
						tri.append(tri[0])
						board.draw_polyline(tri, black, maxf(2.0 * u, 2.0))   # the others outlined, as painted
		"arcs":
			board.draw_arc(c - Vector2(16, 0) * u, 30 * u, -PI * 0.4, PI * 0.4, 16, cut, 5.0 * u)
			board.draw_arc(c + Vector2(16, 0) * u, 30 * u, -PI * 0.4, PI * 0.4, 16, cut, 5.0 * u)
		"ring":
			board.draw_arc(c, 34 * u, 0, TAU, 32, cut, 5.0 * u)


func _compass_arrow(c: Vector2, d: String, ln: float, col: Color) -> void:
	var dv: Vector2 = Vector2(Zone11Puzzles.VEC.get(d, Vector2i(0, 1))) * Vector2(1, -1)
	board.draw_line(c - dv * ln, c + dv * ln, col, maxf(ln * 0.15, 3.0))
	board.draw_colored_polygon(PackedVector2Array([c + dv * ln * 1.4, c + dv * ln + dv.orthogonal() * ln * 0.4,
		c + dv * ln - dv.orthogonal() * ln * 0.4]), col)


# ============================================================ PASS-05 «Путь к башне» (6.9)

func valve_picture() -> String:
	return "cu_pass_valve_dash" if str(Game.data.values("PZ-PASS-02", level()).get("end", "")) == "dash" else "cu_pass_valve"


func put_path_turn(t: String) -> void:
	if _done or locked():
		return
	if Array(input["turns"]).size() >= int(Zone11Puzzles.FORKS[level()]):
		return
	input["turns"].append(t)
	Game.state.flags.erase(Zone11.AT_VALVE)
	_walk = {}
	_save_progress()
	if level() == "easy":
		# easy: fork by fork — a wrong turn is a dead end at once (FB-PASS05-E)
		var ans: Array = Zone11Puzzles.solution(Game.data, pz, level())["turns"]
		var i := Array(input["turns"]).size() - 1
		if str(ans[i]) != t:
			_walk = Zone11Puzzles.maze_walk(Zone11Puzzles.maze_plan(Game.data, level()), input["turns"])
			input["turns"].pop_back()
			fb_params = {}
			wrong("wrong")
			_save_progress()
	_refresh()


func set_hidden(t: String) -> void:
	if _done or locked():
		return
	input["hidden"] = t
	_save_progress()
	_refresh()


func undo_path() -> void:
	if _done or locked():
		return
	if str(input["hidden"]) != "":
		input["hidden"] = ""
	elif not Array(input["turns"]).is_empty():
		input["turns"].pop_back()
	Game.state.flags.erase(Zone11.AT_VALVE)
	_walk = {}
	_save_progress()
	_refresh()


## «Идти» / «Дальше»: Clara walks the path. A dead end — FB, the pause, the path wiped to the entry (N, H; easy — the
## last turn). The valve before the call — DLG-P36-001, the path kept; after the call «Дальше» goes on past it.
func _maze_go() -> void:
	var turns: Array = input["turns"]
	var hidden := str(input["hidden"])
	var res := Zone11Puzzles.pass05_check(Game.data, level(), turns, hidden)
	var to_valve := bool(res["at_valve"])
	if to_valve and not Zone11.valve_open(Game.state):
		_walk = Zone11Puzzles.maze_walk(Zone11Puzzles.maze_plan(Game.data, level()), turns)
		Game.state.set_flag(Zone11.AT_VALVE)
		_say(Zone11.valve_blocked_line(Game.data))
		_save_progress()
		_refresh()
		return
	_walk = res["walk"]
	if res["ok"]:
		Game.state.flags.erase(Zone11.AT_VALVE)
		_save_progress()
		finish("pz.solved_generic")
		return
	if to_valve and hidden == "":
		_say("DLG-PASS-061")                                 # the valve passed: one more fork — choose it
		_refresh()
		return
	fb_params = {}
	wrong("wrong")
	if level() == "easy":
		if to_valve:
			input["hidden"] = ""
		elif not turns.is_empty():
			input["turns"].pop_back()
	else:
		input = _fresh()
	Game.state.flags.erase(Zone11.AT_VALVE)
	lock_pause()
	_save_progress()
	_refresh()


func _side_maze_path() -> void:
	_attach_button()
	var words: Array = []
	for t in input["turns"]:
		words.append(TURN_SIGN.get(str(t), "?"))
	side.add_child(_row_label(" ".join(words) + ("  ·  H " + TURN_SIGN.get(str(input["hidden"]), "") if str(input["hidden"]) != "" else ""),
		TXT - 4, UiKit.LAMP))
	if Array(input["turns"]).size() < int(Zone11Puzzles.FORKS[level()]):
		side.add_child(_row([_btn(TURN_SIGN["L"], false, func() -> void: put_path_turn("L"), 110),
			_btn(TURN_SIGN["S"], false, func() -> void: put_path_turn("S"), 110),
			_btn(TURN_SIGN["R"], false, func() -> void: put_path_turn("R"), 110)]))
	else:
		side.add_child(_row([_row_label("H"),
			_btn(TURN_SIGN["L"], str(input["hidden"]) == "L", func() -> void: set_hidden("L"), 110),
			_btn(TURN_SIGN["R"], str(input["hidden"]) == "R", func() -> void: set_hidden("R"), 110)]))
	side.add_child(_btn("⌫", false, undo_path, 100))
	if src_shown("CL-FORK-ROUTE"):
		_lines_label(Zone2PuzzleScreen.source_name("CL-FORK-ROUTE"))
	elif src_shown("CL-FELIX-PLAN"):
		_lines_label(Zone2PuzzleScreen.source_name("CL-FELIX-PLAN"))


## QA r1 К-1: the valve's close-up never lies over the plan — with it the plan keeps to the left and the picture takes
## a column of its own on the right (the plan is square, so on 20:9 it keeps its size).
func maze_rects() -> Array:
	if not Game.state.has(Zone11.AT_VALVE):
		return [Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Rect2()]
	var iw := board.size.x * 0.3
	var ir := Rect2(Vector2(board.size.x - iw - 10, 10), Vector2(iw, minf(board.size.y * 0.6, iw * 0.75)))
	return [Rect2(Vector2(10, 10), Vector2(board.size.x - iw - 30, board.size.y - 20)), ir]


func _draw_maze_path() -> void:
	var p5 := Zone11Puzzles.maze_plan(Game.data, level())
	var rects := maze_rects()
	var pr: Rect2 = rects[0]
	var path: Array = _walk.get("path", [])
	Zone11Snaps.plan(board, p5, pr, Game.state.clues.has("CL-HIDDEN-FORK"), path)
	var forks := Zone11Puzzles.maze_forks(Game.data, level())
	var c := Zone11Snaps.plan_cell(p5, pr)
	for i in forks.size():
		var q := Zone11Snaps.plan_pos(p5, pr, forks[i])
		_txt(q + Vector2(c * 0.3, -c * 0.3), "F%d" % (i + 1), int(maxf(c * 0.35, 12)), UiKit.IVORY)
		if p5.get("crumbs_at", []).has("F%d" % (i + 1)):
			for j in 4:                                       # the crumbs (CL-CRUMBS: «ходят с хлебом»)
				board.draw_circle(q + Vector2(cos(j * 1.9), sin(j * 2.7)) * c * 0.22, maxf(c * 0.05, 2.0), Color(0.85, 0.7, 0.45))
	# the hidden turn's mark by H (CL-HIDDEN-FORK): an arrow by the course
	var mz := Zone11Puzzles.maze_parse(p5)
	if Game.state.clues.has("CL-HIDDEN-FORK") and not Array(mz["marks"].get("H", [])).is_empty():
		var h: Vector2i = mz["marks"]["H"][0]
		var w := Zone11Puzzles.maze_walk(p5, Zone11Puzzles.solution(Game.data, pz, level())["turns"])
		var path_v: Array = w["path"]
		var course := "N"
		if path_v.size() >= 2:
			var dv: Vector2i = Vector2i(path_v[-1]) - Vector2i(path_v[-2])
			for k in Zone11Puzzles.VEC:
				if Zone11Puzzles.VEC[k] == dv:
					course = str(k)
		var hd := Zone11Puzzles.turn(course, Zone11Puzzles.hidden_turn(Game.data, level()))
		_compass_arrow(Zone11Snaps.plan_pos(p5, pr, h) + Vector2(c * 0.6, c * 0.6), hd, c * 0.25, UiKit.LAMP)
	if not _walk.is_empty() and not path.is_empty():
		board.draw_circle(Zone11Snaps.plan_pos(p5, pr, path[-1]), maxf(c * 0.25, 6.0), Color(1.0, 0.8, 0.4))   # the lantern
	if Game.state.has(Zone11.AT_VALVE):
		# at the valve: its close-up in the corner — on normal / hard with the dash «конец» of the marks (10.1)
		_picture(rects[1], valve_picture())


# ============================================================ GATE-04 «Лента ворот, ещё раз» (6.6)

const GATE_SLOTS := ["s1", "s2", "s3", "concl"]


func select_slot(s: String) -> void:
	_sel = s
	_refresh()


func _gate_full() -> bool:
	for s in GATE_SLOTS:
		if not input["put"].has(s):
			return false
	return true


## What a slot takes: s1 / s2 — the times of the timetable and the tape; s3 — a card; concl — A…D.
func gate_pool(slot: String) -> Array:
	if slot == "concl":
		return ["A", "B", "C", "D"]
	var want := Zone11Puzzles.gate04_slots(Game.data, level())
	if str(_v.get("pool", "chips")) == "slots":
		return [str(want[slot])]                             # easy: the right ones in the tray «Рядом»
	var out: Array = []
	if slot == "s3":
		out = Game.state.clues.duplicate()
		out.sort()
	else:
		out = Zone11Puzzles.gate04_chips(Game.data, level())
	if bool(_v.get("shuffle", false)):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(slot + ",".join(out))
		for i in range(out.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t: Variant = out[i]
			out[i] = out[j]
			out[j] = t
	return out


func put_chip(v: String) -> void:
	if _done or locked() or _sel == "":
		return
	input["put"][_sel] = v
	var slot := _sel
	_sel = ""
	_save_progress()
	if str(_v.get("check", "whole")) == "per_slot":
		if str(Zone11Puzzles.gate04_slots(Game.data, level())[slot]) != v:
			_wrong({"ok": false, "rule": "wrong", "params": {"wrong": [slot]}})
			return
		if Zone11Puzzles.gate04_check(Game.data, level(), input["put"])["ok"]:
			_refresh()
			check()
			return
	_refresh()


func _gate_word(slot: String, v: String) -> String:
	if v == "":
		return "…"
	if slot == "s3":
		return Zone2PuzzleScreen.source_name(v)
	if slot == "concl":
		return v
	return v


func _side_gate_tape() -> void:
	_attach_button()
	_tall_buttons()
	# the four slots two by two: «Приложить» and the slots fit the column without scrolling on every level (QA r2)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for s in GATE_SLOTS:
		var k: String = s
		var b := _small(_wrap_btn(Game.t("pz.gate04.slot." + k) + ": " + _gate_word(k, str(input["put"].get(k, ""))), _sel == k,
			func() -> void: select_slot(k)))
		b.custom_minimum_size.y = UiKit.TAP
		g.add_child(b)
	side.add_child(g)
	if _sel == "":
		return
	for c in gate_pool(_sel):
		var id := str(c)
		side.add_child(_small(_wrap_btn(_gate_word(_sel, id), false, func() -> void: put_chip(id))))


## QA r2: the buttons already in the column (here «Приложить») at least 96 px high (48 dp).
func _tall_buttons() -> void:
	for c in side.get_children():
		if c is Button:
			c.custom_minimum_size.y = maxf(c.custom_minimum_size.y, UiKit.TAP)


## QA r1 К-2: a long card name wraps inside the button (Zone10 _wrap_btn) in smaller type instead of pushing it past
## the screen's edge.
func _small(b: Button) -> Button:
	b.add_theme_font_size_override("font_size", TXT - 8)
	return b


## QA r1 К-2: the sources in a column on the left (the tape over the timetable, both whole), the sentences and the
## four conclusions on the right in a size that fits the board — nothing under «Назад» or the line strip.
func gate_rects() -> Array:
	var w := (board.size.x - 30) * 0.44
	var h := board.size.y - 20
	return [Rect2(Vector2(10, 10), Vector2(w, h * 0.38)), Rect2(Vector2(10, 18 + h * 0.38), Vector2(w, h * 0.62 - 8)),
		Rect2(Vector2(20 + w, 10), Vector2(board.size.x - 30 - w, h))]


## The text of the right column: [text, indent, colour, size step] — sentences, «Значит:», A…D.
func _gate_text() -> Array:
	var out: Array = []
	for s in ["s1", "s2", "s3"]:
		var gap := _gate_word(s, str(input["put"].get(s, "")))
		out.append([Game.t("pz.gate04." + s, {"gap": gap}), 0.0, UiKit.IVORY if _sel != s else UiKit.LAMP, 0])
	out.append([Game.t("pz.gate04.concl.title"), 0.0, UiKit.LAMP, 0])
	for c in ["A", "B", "C", "D"]:
		var on: bool = str(input["put"].get("concl", "")) == c
		out.append([c + ". " + Game.t("pz.gate04.concl." + c), 12.0,
			UiKit.LAMP if on else (UiKit.IVORY if _sel != "concl" else UiKit.FOG), -4])
	return out


## The size of the right column's text that fits its rect (from TXT − 6 down).
func gate_text_size() -> int:
	var tr: Rect2 = gate_rects()[2]
	var size := TXT - 6
	while size > 14 and _gate_text_h(tr, size) > tr.size.y:
		size -= 1
	return size


func _gate_text_h(tr: Rect2, size: int) -> float:
	var h := 0.0
	for it in _gate_text():
		var sz := size + int(it[3])
		h += maxf(_font.get_multiline_string_size(str(it[0]), HORIZONTAL_ALIGNMENT_LEFT, tr.size.x - float(it[1]) - 8.0, sz).y,
			_font.get_height(sz) + 4.0) + 8.0                                   # as _lines (+ 2) and the gap (+ 6)
	return h


func _draw_gate_tape() -> void:
	board.draw_rect(Rect2(Vector2(4, 4), board.size - Vector2(8, 8)), Color(0.18, 0.2, 0.17))
	var rects := gate_rects()
	for pair in [["SNAP-GATE-TAPE", rects[0]], ["SNAP-BUS-SCHEDULE", rects[1]]]:
		if src_shown(str(pair[0])):
			Zone2Draw.snapshot_draw(board, Game.data, str(pair[0]), level(), Game.lang(), pair[1])
		elif level() == "normal":
			_dashed(pair[1])
	var tr: Rect2 = rects[2]
	var size := gate_text_size()
	var y := tr.position.y + _font.get_ascent(size)
	for it in _gate_text():
		var sz := size + int(it[3])
		var x := tr.position.x + float(it[1])
		y = _lines(Vector2(x, y), str(it[0]), sz, it[2], tr.end.x) + 6


# ============================================================ DIN-02 «Ужин четырнадцатого» (6.7)

func _left_list() -> Array:
	var out: Array = []
	for k in input["left"]:
		if bool(input["left"][k]):
			out.append(str(k))
	return out


func select_seat(s: String) -> void:
	if bool(_v.get("seats_filled", false)):
		return                                               # easy: the places are filled by the snapshot
	_sel = s
	_refresh()


func put_guest(g: String) -> void:
	if _done or locked() or _sel == "":
		return
	for k in input["seats"].keys():
		if str(input["seats"][k]) == g:
			input["seats"].erase(k)                          # one guest, one place
	input["seats"][_sel] = g
	_sel = ""
	_save_progress()
	_refresh()


func set_left(g: String, gone: bool) -> void:
	if _done or locked():
		return
	input["left"][g] = gone
	_save_progress()
	_refresh()


func choose_who(g: String) -> void:
	if _done or locked():
		return
	input["who"] = g
	_save_progress()
	_refresh()


## The testimonies beside the names: easy — every one heard; normal — the ones put beside («Приложить»); hard — none.
func testimony_shown(key: String) -> bool:
	if not Zone11.fact_known(Game.state, key):
		return false
	match str(_v.get("sources_tray", "attach")):
		"all":
			return true
		"attach":
			return Game.state.has("attached.%s.%s" % [pz, key])
	return false


func testimony_candidates() -> Array:
	var out: Array = []
	if str(_v.get("sources_tray", "attach")) != "attach":
		return out
	for k in TESTIMONY:
		if Zone11.fact_known(Game.state, k) and not testimony_shown(k):
			out.append(k)
	return out


func attach_testimony(key: String) -> bool:
	if not TESTIMONY.has(key) or not Zone11.fact_known(Game.state, key):
		return false
	Game.state.set_flag("attached.%s.%s" % [pz, key])
	_refresh()
	return true


func _testimony_picker() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.paper_box())
	panel.anchor_left = 0.2; panel.anchor_right = 0.8; panel.anchor_top = 0.0; panel.anchor_bottom = 1.0
	panel.offset_top = 12; panel.offset_bottom = -24 - UiKit.BIG_TAP - 12
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	for k in testimony_candidates():
		var key := str(k)
		var bt := UiKit.button(Game.t(key), 600, false)
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bt.custom_minimum_size.y = UiKit.TAP
		bt.pressed.connect(func() -> void:
			attach_testimony(key)
			panel.queue_free())
		v.add_child(bt)
	var close := UiKit.button(Game.t("btn.back"), 300, false)
	close.pressed.connect(panel.queue_free)
	v.add_child(close)
	add_child(panel)


func _side_supper_grid() -> void:
	_attach_button()
	if not testimony_candidates().is_empty():
		side.add_child(_btn(Game.t("pz.attach"), false, _testimony_picker))
	side.add_child(UiKit.label("1. " + Game.t("pz.din02.step1"), TXT - 6, UiKit.LAMP))   # EN-2: the whole question, wrapped
	if not bool(_v.get("seats_filled", false)):
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		for s in Zone11Puzzles.SEATS:
			var k: String = s
			var nm := Zone11Snaps.guest_name(str(input["seats"][k])) if input["seats"].has(k) else "…"
			g.add_child(_btn(k + " " + nm, _sel == k, func() -> void: select_seat(k), 136))
		side.add_child(g)
		if _sel != "":
			var g2 := GridContainer.new()
			g2.columns = 2
			for gu in Zone11Puzzles.GUESTS:
				var gg: String = gu
				g2.add_child(_btn(Zone11Snaps.guest_name(gg), false, func() -> void: put_guest(gg), 200))
			side.add_child(g2)
	side.add_child(UiKit.label("2. " + Game.t("pz.din02.step2"), TXT - 6, UiKit.LAMP))   # EN-2: the whole question, wrapped
	for gu in Zone11Puzzles.GUESTS:
		var gg: String = gu
		var st: Variant = input["left"].get(gg)
		side.add_child(_row([_row_label(Zone11Snaps.guest_name(gg), TXT - 8, UiKit.IVORY),
			_btn(Game.t("pz.din02.at_table"), st != null and not bool(st), func() -> void: set_left(gg, false), 150),
			_btn(Game.t("pz.din02.left"), st != null and bool(st), func() -> void: set_left(gg, true), 150)]))
	side.add_child(UiKit.label("3. " + Game.t("pz.din02.step3"), TXT - 6, UiKit.LAMP))   # EN-2: the whole question, wrapped
	var g3 := GridContainer.new()
	g3.columns = 2
	for gu in Zone11Puzzles.GUESTS:
		var gg: String = gu
		g3.add_child(_btn(Zone11Snaps.guest_name(gg), str(input["who"]) == gg, func() -> void: choose_who(gg), 200))
	side.add_child(g3)


## The snapshot of the place cards under the plan, wide enough for whole names (QA r1 С-2).
func din_snap_rect() -> Rect2:
	var y := board.size.y * 0.58 + 26
	return Rect2(Vector2(10, y), Vector2(board.size.x * 0.45, board.size.y - y - 10))


func _draw_supper_grid() -> void:
	var r := Rect2(Vector2(10, 10), Vector2(board.size.x - 20, board.size.y * 0.58))
	Zone11Snaps.seating(board, _v, r, input["seats"] if not input["seats"].is_empty() else {"_": ""})
	# the doors are labelled by Zone11Snaps.seating itself (QA r1 С-2: here they were printed a second time)
	for k in input["left"]:
		if bool(input["left"][k]):
			for s in input["seats"]:
				if str(input["seats"][s]) == str(k):
					_txt(Zone11Snaps.seat_pos(r, str(s)) + Vector2(-8, 30), "↗", TXT - 6, Color(0.6, 0.1, 0.1))
	# beside: the snapshot of the place cards (rule 29) and the testimonies
	var y := r.end.y + 16
	var sr := din_snap_rect()
	if src_shown("SNAP-DIN-SEATING"):
		Zone11Snaps.seating(board, _v, sr)
	elif level() == "normal":
		_dashed(sr)
	var ty := y + 20
	for key in TESTIMONY:
		if testimony_shown(key):
			ty = _lines(Vector2(board.size.x * 0.48, ty), "· " + Game.t(key), TXT - 12, UiKit.IVORY) + 2
