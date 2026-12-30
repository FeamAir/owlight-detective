class_name Zone12PuzzleScreen
extends Zone11PuzzleScreen
## Blockout screens of the zone-12 puzzles (slice-12-spec v0.2, 6.1–6.8; playable without art). The widgets of the
## zone-5 … zone-11 screens, a mode per node.screen:
##   quiet_door (QUIET-01) — the owl on the plate, four discs round it; easy — a disc clicks when right; normal / hard —
##                           «Повернуть кольцо» checks the whole; the base of the owl beside it (easy from above, normal
##                           from below, hard — only in the bag);
##   quiet_wall (QUIET-02) — the charcoal dials line by line (crossed, ticked, the erased marks); the sockets of the
##                           list (sign + action); easy — a socket checks itself; «Записать» on normal / hard;
##   mech_frame (MECH-01)  — the couplings «прямо / через шестерню» and the wheel from the tray; «Пустить»;
##   mech_lever (MECH-02)  — the hook pole from the bag (item gate: a wrong thing — a pause, no mistake);
##   mech_clock (MECH-04)  — the setting dial, «Вперёд» / «Назад» (the hour hand follows), «Пустить бой»; hard — the
##                           great dial from inside, the numerals mirrored;
##   mech_panel (MECH-03)  — levers (a ratchet), wheels (clicks 0–3), the links push at once, «Взвести» / «Сброс»;
##   mech_bells (MECH-05)  — five handles, the ring of bells overhead (the stair's bell first); easy, normal — the
##                           wires; hard — the casing with the wiring plate; «Звонить» (easy — note by note).
## Rules 29 / C.4 (sources), 70a / 76 (the pause 3 → 6 → 10 s; normal and hard check the whole and clear it after a
## mistake) as in zones 8–11. Rules and answers: Zone12Puzzles. Tests drive it with set_answer(solution) + check().

const ACT12 := {"quiet_door": "pz.quiet01.turn", "quiet_wall": "pz.quiet02.write", "mech_frame": "pz.mech01.start",
	"mech_clock": "pz.mech04.strike", "mech_panel": "pz.mech03.arm", "mech_bells": "pz.mech05.ring"}
const SOURCES12 := {
	"PZ-QUIET-01": [["SNAP-OWL-BASE"]],
	"PZ-QUIET-02": [["CL-HALL-DIAL", "SNAP-HALL-DIAL"]],
	"PZ-MECH-03": [["CL-LOCK-MODE"]],
	"PZ-MECH-04": [["DOC-CLIP-001"]],
	"PZ-MECH-05": [["CODE-HALL-MELODY"]],     # QA С-3 (6.8): easy — beside, normal — «Приложить», hard — the notebook only
}
const ACTIONS := ["up", "down", "right", "left"]
const ACT_SIGN := {"up": "↑", "down": "↓", "right": "→", "left": "←"}
const SHAPE_SIGN := {"circle": "●", "square": "■", "triangle": "▲", "diamond": "◆", "hexagon": "⬢"}
const CHARCOAL := Color(0.1, 0.09, 0.08)
const STONE12 := Color(0.5, 0.47, 0.42)
const BELL_COL := {"red": Color(0.66, 0.2, 0.16), "yellow": Color(0.85, 0.69, 0.25), "green": Color(0.29, 0.48, 0.23),
	"blue": Color(0.23, 0.35, 0.6), "white": Color(0.91, 0.89, 0.85)}

var plate_font := 0                  # MECH-05 hard: the «лестница» mark's font size as drawn (smoke12: ≥ 24 px)
var plate_rect := Rect2()            # MECH-05 hard: the wiring plate as drawn (smoke12: inside the board)
var _sock := 0                       # quiet_wall: the socket being written
var _touched := {}                   # easy: the discs / couplings the player has set (QA Н-1: no ✓ before a touch)


func sources_table() -> Dictionary:
	return SOURCES12


## QA Н-7 + the director's 48 dp: on the screens with long side lists (QUIET-01, MECH-01, MECH-03) the board is
## narrower and the column wider (zone 10's _rack_layout, from under the title), every button at least 96 × 96 px.
func _sbtn(text: String, on: bool, cb: Callable, w: float = 0.0) -> Button:
	var b := _btn(text, on, cb, maxf(w, UiKit.TAP))
	b.custom_minimum_size.y = UiKit.TAP
	return b


## A grid cell of a fixed width: the text a little smaller and never wider than the cell (four in the column's row).
func _cell_btn(b: Button) -> Button:
	b.add_theme_font_size_override("font_size", TXT - 9)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD   # EN-6: «Pendulum 0» was cut to «Pendulu…» — two lines instead
	return b


func _wide_column() -> void:
	_rack_layout(96.0)
	side.add_theme_constant_override("separation", 6)
	if src_attach_offered():
		side.add_child(_sbtn(Game.t("pz.attach"), false, _src_picker, 300))


## Buttons in rows of `per` (a grid: the cells line up).
func _grid(items: Array, per: int) -> void:
	var g := GridContainer.new()
	g.columns = per
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for it in items:
		g.add_child(it)
	side.add_child(g)


func _bg_name() -> String:
	return ""                         # cu_quiet_* / cu_mech_* — the blockout of zone 12; the screens are drawn by code


## MECH-05 on hard: the tune only from the notebook (6.8) — nothing to put beside.
func src_attach_offered() -> bool:
	if pz == "PZ-MECH-05" and level() == "hard":
		return false
	return super.src_attach_offered()


# ------------------------------------------------------------ open / fresh / review

func _fresh() -> Dictionary:
	match mode:
		"quiet_door":
			return {"discs": ["owl", "owl", "owl", "owl"]}
		"quiet_wall":
			var s: Array = []
			for i in Zone12Puzzles.quiet02_answer(Game.data, level()).size():
				s.append(["owl", ""])
			return {"sockets": s}
		"mech_frame":
			var c: Array = []
			for i in Array(_v.get("pawls", [])).size():
				c.append("D")
			return {"couplings": c, "wheel": 0}
		"mech_lever":
			return {}
		"mech_clock":
			return {"minutes": 0}
		"mech_panel":
			return {"state": Zone12Puzzles.panel_start(Zone12Puzzles.panel(Game.data, level()))}
		"mech_bells":
			return {"pulls": []}
	return {}


func _on_open() -> void:
	match mode:
		"quiet_wall":
			if level() != "hard":
				_say_once("DLG-QUIET-040")             # «Тарн зачёркивал строки…» — a fact, easy / normal (texts 2.3)
		"mech_frame":
			if level() == "hard":
				_say_once("DLG-MECH-012")
	var key := str(ACT12.get(mode, ""))
	if key != "":
		var act := add_action_button(Game.t(key), 320)
		act.pressed.connect(check)
	_stage_ui()


func _stage_ui() -> void:
	if _action == null or _done:
		return
	match mode:
		"quiet_door":
			_action.visible = str(_v.get("check", "whole")) != "per_disc"
		"quiet_wall":
			_action.visible = str(_v.get("check", "whole")) != "per_socket"
		"mech_panel":
			_action.visible = true
		"mech_bells":
			_action.visible = str(_v.get("check", "whole")) != "per_note"


func _review() -> void:
	begin_review()
	set_answer(solution(Game.data, pz, level()))
	_refresh()


## The whole answer / a wrong one in the form of set_answer — Zone12Puzzles.solution / mistake (tests and smoke call
## those: a SceneTree script compiles before the autoloads, so they must not depend on this screen).
static func solution(data: GameData, id: String, lvl: String) -> Variant:
	return Zone12Puzzles.solution(data, id, lvl)


static func mistake(data: GameData, id: String, lvl: String) -> Variant:
	return Zone12Puzzles.mistake(data, id, lvl)


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"quiet_door":
			res = Zone12Puzzles.quiet01_check(Game.data, level(), input["discs"])
		"quiet_wall":
			res = Zone12Puzzles.quiet02_check(Game.data, level(), input["sockets"])
		"mech_frame":
			res = Zone12Puzzles.mech01_check(Game.data, level(), input["couplings"], int(input["wheel"]))
		"mech_clock":
			res = Zone12Puzzles.mech04_check(Game.data, level(), int(input["minutes"]))
		"mech_panel":
			res = Zone12Puzzles.mech03_check(Game.data, level(), input["state"])
		"mech_bells":
			res = Zone12Puzzles.mech05_check(Game.data, level(), input["pulls"])
		_:
			return
	if res["ok"]:
		_save_progress()
		finish("pz.solved_generic")
		return
	_wrong(res)


func _wrong(res: Dictionary) -> void:
	var easy := level() == "easy"
	wrong("wrong")
	match mode:
		"quiet_door":
			if not easy:
				input = _fresh()
		"quiet_wall":
			if easy:
				for i in Array(res.get("right", [])).size():
					if not res["right"][i]:
						input["sockets"][i] = ["owl", ""]
			else:
				input = _fresh()
		"mech_frame", "mech_clock", "mech_panel":
			if not easy or mode == "mech_panel":
				input = _fresh()                           # «Сброс» after a mistake (6.7); N, H — all back (decision 76)
		"mech_bells":
			input = _fresh()
	if not easy:
		lock_pause()                                       # decision 83 / rule 70: no pause on easy; N, H 3 → 6 → 10 s
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"quiet_door":
			input["discs"] = Array(ans).duplicate()
		"quiet_wall":
			input["sockets"] = Array(ans).duplicate(true)
		"mech_frame":
			input["couplings"] = Array(ans["couplings"]).duplicate()
			input["wheel"] = int(ans["wheel"])
		"mech_lever":
			use_item(str(ans))
			return
		"mech_clock":
			input["minutes"] = int(ans)
		"mech_panel":
			input["state"] = Dictionary(ans).duplicate()
		"mech_bells":
			input["pulls"] = Array(ans).duplicate()
	_refresh()


# ============================================================ QUIET-01 «Дверь Тихой камеры» (6.1)

func turn_disc(i: int, step: int) -> void:
	if _done or locked():
		return
	input["discs"][i] = _cycle(str(input["discs"][i]), step)
	_touched["d%d" % i] = true
	_save_progress()
	_refresh()
	if str(_v.get("check", "whole")) == "per_disc":
		if Zone12Puzzles.quiet01_check(Game.data, level(), input["discs"])["ok"]:
			check()


func disc_clicked(i: int) -> bool:
	return str(_v.get("check", "whole")) == "per_disc" and _touched.has("d%d" % i) \
		and Zone12Puzzles.quiet01_check(Game.data, level(), input["discs"])["right"][i]


func _side_quiet_door() -> void:
	_wide_column()
	var names := ["▲", "▶", "▼", "◀"]                  # P1 beak, P2 right, P3 tail, P4 left
	var cells: Array = []
	for i in 4:
		var ii: int = i
		var cell := _row([_row_label("%s %s%s" % [names[i], _sign_name(str(input["discs"][i])), " ✓" if disc_clicked(i) else ""], TXT - 4),
			_sbtn("◀", false, func() -> void: turn_disc(ii, -1)),
			_sbtn("▶", false, func() -> void: turn_disc(ii, 1))])
		cell.custom_minimum_size.x = 370
		cells.append(cell)
	_grid(cells, 2)


func _draw_quiet_door() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.28, 0.2, 0.13))
	var c := Vector2(board.size.x * 0.32, board.size.y * 0.5)
	var r := minf(board.size.x, board.size.y) * 0.3
	board.draw_circle(c, r * 1.25, BRASS_DARK)
	SignDraw.draw(board, "owl", c, r * 0.45, BRASS, BRASS_DARK)
	board.draw_line(c + Vector2(0, -r * 0.45), c + Vector2(0, -r * 0.62), UiKit.INK, 4.0)     # the beak up
	for i in 4:
		var a := i * PI * 0.5
		var dc := c + Vector2(sin(a), -cos(a)) * r * 0.92
		_mark(dc, r * 0.2, str(input["discs"][i]), UiKit.INK, UiKit.LAMP if disc_clicked(i) else BRASS)
	# the base of the owl beside (rule 29): easy — as seen from above (the door's way), normal — as on the base
	var src := Rect2(Vector2(board.size.x * 0.64, 30), Vector2(board.size.x * 0.32, board.size.y * 0.6))
	if not src_shown("SNAP-OWL-BASE"):
		if level() == "normal":
			_dashed(src)
		return
	board.draw_rect(src, UiKit.IVORY)
	var base := Zone12Puzzles._strs(Game.data.values("IT-OWL", level()).get("owl_base_signs", []))
	if base.size() != 4:
		return
	var order: Array = Zone12Puzzles.quiet01_answer(Game.data, level()) if str(_v.get("source_view", "")) == "top" else base
	var bc := src.get_center()
	var br := minf(src.size.x, src.size.y) * 0.33
	board.draw_arc(bc, br, 0, TAU, 32, UiKit.INK, 2.0)
	board.draw_rect(Rect2(bc + Vector2(-6, -br - 8), Vector2(12, 14)), UiKit.INK)                # the notch by the beak
	for i in 4:
		var a := i * PI * 0.5
		_mark(bc + Vector2(sin(a), -cos(a)) * br, br * 0.28, str(order[i]))


# ============================================================ QUIET-02 «Записки на стене» (6.3)

func select_socket(i: int) -> void:
	_sock = i
	_refresh()


func set_socket(i: int, sign: String, act: String) -> void:
	if _done or locked():
		return
	input["sockets"][i] = [sign, act]
	_save_progress()
	if str(_v.get("check", "whole")) == "per_socket" and act != "":
		var res := Zone12Puzzles.quiet02_check(Game.data, level(), input["sockets"])
		if res["ok"]:
			check()
			return
		if not res["right"][i]:
			_wrong(res)
			return
	_refresh()


func _side_quiet_wall() -> void:
	_attach_button()
	var s: Array = input["sockets"]
	for i in s.size():
		var ii: int = i
		var cur: Array = s[i]
		var txt := "%d. %s %s" % [i + 1, _sign_name(str(cur[0])), ACT_SIGN.get(str(cur[1]), "…")]
		side.add_child(_btn(txt, i == _sock, func() -> void: select_socket(ii), 420))
	var cs: Array = s[_sock] if _sock < s.size() else ["owl", ""]
	var si: int = _sock
	side.add_child(_row([_btn("◀", false, func() -> void: set_socket(si, _cycle(str(cs[0]), -1), str(cs[1])), 90),
		_row_label(_sign_name(str(cs[0]))),
		_btn("▶", false, func() -> void: set_socket(si, _cycle(str(cs[0]), 1), str(cs[1])), 90)]))
	var acts: Array = []
	for a in ACTIONS:
		var aa: String = a
		acts.append(_btn(str(ACT_SIGN[a]), str(cs[1]) == a, func() -> void: set_socket(si, str(cs[0]), aa), 90))
	side.add_child(_row(acts))


func _draw_quiet_wall() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), STONE12)
	var lines: Array = _v.get("lines", [])
	var erased: Array = _v.get("erased", [])
	var marks := str(_v.get("dial", "marks"))
	# QA С-6: the lines fill the free space left of the source (two columns when there are more than five), the dials
	#   as large as the room allows — on hard both hands are read by the ticks only
	var ncol := 2 if lines.size() > 5 else 1
	var rows := ceili(lines.size() / float(ncol))
	var colw := (board.size.x * 0.58 - 40.0) / ncol
	var rr := minf(minf(64.0, (board.size.y - 60.0) / maxf(1.0, rows) * 0.42), colw / 6.2)
	for i in lines.size():
		var ln := Zone12Puzzles.parse_line(lines[i])
		var x0 := 40.0 + (i / rows) * colw
		var y := 40.0 + rr + (i % rows) * (rr * 2.3)
		var faded := erased.has(i)
		var ink := Color(CHARCOAL, 0.35 if faded else 1.0)
		var hands := [int(ln["l"])] if int(ln["r"]) == -1 else [int(ln["l"]), int(ln["r"])]
		for k in hands.size():
			var c := Vector2(x0 + rr + 10 + k * (rr * 2.6), y)
			board.draw_arc(c, rr, 0, TAU, 28, ink, 2.0)
			for h in 12:
				var show := marks == "numerals" or (marks == "marks_3_6_9_12" and h % 3 == 0) or marks == "marks"
				if show:
					var ha := h * TAU / 12.0
					board.draw_line(c + Vector2(sin(ha), -cos(ha)) * rr * 0.82, c + Vector2(sin(ha), -cos(ha)) * rr, ink, 2.0)
			var a := int(hands[k]) * TAU / 12.0
			board.draw_line(c, c + Vector2(sin(a), -cos(a)) * rr * 0.75, ink, 3.0)
			if marks == "numerals":
				_txt(c + Vector2(rr + 4, 6), str(int(hands[k])), TXT - 12, ink)
		if ln["x"]:                                      # the strike: across, a little slanted, the hands still seen
			board.draw_line(Vector2(x0, y + rr * 0.55), Vector2(x0 + rr * 5.4, y - rr * 0.55), Color(CHARCOAL, 0.7), 3.0)
	# the rule of Tarn under the first line, in signs: a crossed dial, then [11, 11] — «считать»
	if src_shown("CL-HALL-DIAL"):
		var lg := Rect2(Vector2(board.size.x * 0.6, 30), Vector2(board.size.x * 0.36, board.size.y * 0.55))
		board.draw_rect(lg, UiKit.IVORY)
		_lines(lg.position + Vector2(10, 34), Zone2PuzzleScreen.source_name("CL-HALL-DIAL"), TXT - 10, UiKit.INK, lg.end.x)
		for k in 8:
			var cc := lg.position + Vector2(30 + (k % 4) * 60, lg.size.y * 0.5 + (k / 4) * 60)
			_txt(cc + Vector2(-8, -20), str(k + 1), TXT - 14, UiKit.INK)
			_mark(cc + Vector2(16, 0), 16, str(Zone12Puzzles.SIGNS[k]))


# ============================================================ MECH-01 «Передача от котельной» (6.4)

func toggle_coupling(i: int) -> void:
	if _done or locked():
		return
	input["couplings"][i] = "I" if str(input["couplings"][i]) == "D" else "D"
	_touched["c%d" % i] = true
	_save_progress()
	_refresh()


func pick_wheel(z: int) -> void:
	if _done or locked():
		return
	input["wheel"] = z
	_save_progress()
	_refresh()


func coupling_clicked(i: int) -> bool:
	return str(_v.get("check", "whole")) == "per_step" and _touched.has("c%d" % i) \
		and Zone12Puzzles.mech01_check(Game.data, level(), input["couplings"], int(input["wheel"]))["right"][i]


func _side_mech_frame() -> void:
	# QA Н-7: the couplings in a grid, the tray in one row — all in view on hard (7 + 7). QA full-run r1 С-2: four
	# cells of 168 a row (as MECH-03), the text wraps inside — three rows of 246 left no room for the EN thought on hard
	_wide_column()
	var c: Array = input["couplings"]
	var row: Array = []
	for i in c.size():
		var ii: int = i
		var word := Game.t("pz.mech01.direct" if str(c[i]) == "D" else "pz.mech01.gear")
		row.append(_cell_btn(_sbtn("%d. %s%s" % [i + 1, word, " ✓" if coupling_clicked(i) else ""], false,
			func() -> void: toggle_coupling(ii), 168)))
	_grid(row, 4)
	var tray: Array = []
	for z in _v.get("tray", []):
		var zz := int(z)
		tray.append(_sbtn(str(zz), int(input["wheel"]) == zz, func() -> void: pick_wheel(zz)))
	_grid(tray, maxi(tray.size(), 1))


func _draw_mech_frame() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.24, 0.19, 0.14))
	var pawls: Array = _v.get("pawls", [])
	var n := pawls.size()
	var x := board.size.x * 0.3
	var y0 := board.size.y - 50.0
	var y1 := 50.0
	var step := (y0 - y1) / float(n + 1)
	var hidden := int(_v.get("hidden", -1))
	# D at the bottom: the drive's arrow (as on the boiler panel), hard — no arrow
	_txt(Vector2(x - 120, y0 + 8), "D", TXT, UiKit.IVORY)
	if bool(_v.get("drive_arrow", true)):
		_txt(Vector2(x - 80, y0 + 8), "↻" if Zone12Puzzles.mech01_drive(Game.data, level()) == "cw" else "↺", TXT, UiKit.LAMP)
	for i in n:
		var y := y0 - step * (i + 1)
		board.draw_circle(Vector2(x, y), 22, IRON)
		_txt(Vector2(x + 34, y + 8), "%d" % (i + 1), TXT - 8, UiKit.IVORY)
		var pw := str(pawls[i])
		if hidden != i + 1:
			_txt(Vector2(x + 80, y + 8), "↻" if pw == "cw" else "↺", TXT - 4, UiKit.IVORY)     # the pawl's arrow
		_txt(Vector2(x - 70, y + 8), "=" if str(input["couplings"][i]) == "D" else "⚙", TXT - 6, UiKit.LAMP)
	_txt(Vector2(x - 120, y1 + 8), "M", TXT, UiKit.IVORY)
	_txt(Vector2(x - 80, y1 + 8), "↻" if str(_v.get("main", "cw")) == "cw" else "↺", TXT, UiKit.LAMP)
	# the gap: the wheel z1 and the distance d (the rule plate)
	var gap: Dictionary = _v.get("gap", {})
	var gx := board.size.x * 0.62
	_txt(Vector2(gx, 80), Game.t("pz.mech01.rule"), TXT - 6, UiKit.IVORY)
	_txt(Vector2(gx, 130), "z₁ = %d   d = %d" % [int(gap.get("z1", 0)), int(gap.get("d", 0))], TXT - 6, UiKit.IVORY)
	_txt(Vector2(gx, 180), "z₂ = %s" % (str(int(input["wheel"])) if int(input["wheel"]) > 0 else "?"), TXT - 6, UiKit.LAMP)


# ============================================================ MECH-02 «Высокий рычаг» (6.5)

func use_item(item: String) -> void:
	if _done or locked():
		return
	if item == str(_v.get("item", "IT-HOOK-POLE")):
		Game.state.puzzle_progress.erase(pz)
		finish("pz.solved_generic")
		return
	lock_pause(3.0)                                    # item_gate: a wrong thing — a pause, no mistake
	_refresh()


func _side_mech_lever() -> void:
	for it in _items_in_bag():
		var item := str(it)
		side.add_child(_btn(_item_name(item), false, func() -> void: use_item(item), 420))


func _draw_mech_lever() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.22, 0.2, 0.2))
	# QA Н-3: the wheel low enough for the two captions above it to sit inside the field
	var c := Vector2(board.size.x * 0.5, maxf(board.size.y * 0.3, 170.0))
	board.draw_arc(c, 90, 0, TAU, 32, IRON, 14.0)
	board.draw_line(c, c + Vector2(60, 150), IRON, 12.0)
	board.draw_arc(c + Vector2(66, 160), 10, 0, TAU, 12, UiKit.IVORY, 3.0)
	_txt(c + Vector2(-220, -100), Game.t("pz.mech02.mode.clock"), TXT - 6, UiKit.LAMP)
	_txt(c + Vector2(80, -100), Game.t("pz.mech02.mode.lock"), TXT - 6, UiKit.IVORY)
	board.draw_line(Vector2(c.x - 200, board.size.y - 30), Vector2(c.x + 200, board.size.y - 30), UiKit.IVORY, 2.0)  # the floor; out of reach


# ============================================================ MECH-04 «Башенные часы» (6.6)

func move_hands(minutes: int) -> void:
	if _done or locked():
		return
	input["minutes"] = int(input["minutes"]) + minutes
	_save_progress()
	_refresh()


func hands_clicked() -> Dictionary:
	if str(_v.get("check", "whole")) != "per_hands":
		return {"hour_ok": false, "minute_ok": false}
	return Zone12Puzzles.mech04_check(Game.data, level(), int(input["minutes"]))


func _side_mech_clock() -> void:
	_attach_button()
	# two rows (the side column is narrow): an hour back / forward, five minutes back / forward
	side.add_child(_row([_btn("◀◀", false, func() -> void: move_hands(-60), 200),
		_btn("▶▶", false, func() -> void: move_hands(60), 200)]))
	side.add_child(_row([_btn(Game.t("pz.mech04.back"), false, func() -> void: move_hands(-5), 200),
		_btn(Game.t("pz.mech04.forward"), false, func() -> void: move_hands(5), 200)]))
	# QA Н-8: no lone «✓» here — on easy a hand in place is lit on the dial itself


func _draw_mech_clock() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.18, 0.17, 0.16))
	var dial := str(_v.get("dial", "setting_numerals"))
	var mirrored := dial == "back_mirrored"
	var c := Vector2(board.size.x * 0.34, board.size.y * 0.5)
	var r := minf(board.size.x, board.size.y) * 0.36
	board.draw_circle(c, r, Color(0.55, 0.58, 0.56) if mirrored else UiKit.IVORY)
	board.draw_arc(c, r, 0, TAU, 48, IRON, 6.0)
	var sx := -1.0 if mirrored else 1.0
	for h in 12:
		var a := h * TAU / 12.0
		var p := c + Vector2(sx * sin(a), -cos(a)) * r * 0.82
		if dial == "setting_marks":
			board.draw_line(c + Vector2(sx * sin(a), -cos(a)) * r * 0.86, c + Vector2(sx * sin(a), -cos(a)) * r * 0.97, UiKit.INK, 4.0 if h % 3 == 0 else 2.0)
		else:
			_txt(p + Vector2(-12, 10), str(12 if h == 0 else h), TXT - 8, UiKit.INK)
	var f := Zone12Puzzles.mech04_face(Game.data, level(), int(input["minutes"]))
	var ma := int(f[1]) * TAU / 60.0
	var ha := (int(f[0]) % 12 + int(f[1]) / 60.0) * TAU / 12.0
	var hc := hands_clicked()
	board.draw_line(c, c + Vector2(sx * sin(ha), -cos(ha)) * r * 0.5, UiKit.LAMP if bool(hc["hour_ok"]) else UiKit.INK, 8.0)
	board.draw_line(c, c + Vector2(sx * sin(ma), -cos(ma)) * r * 0.78, UiKit.LAMP if bool(hc["minute_ok"]) else UiKit.INK, 4.0)
	board.draw_circle(c, 8, IRON)
	var src := Rect2(Vector2(board.size.x * 0.66, 30), Vector2(board.size.x * 0.32, board.size.y * 0.8))
	if src_shown("DOC-CLIP-001"):
		# QA r2 С-3: beside the clock the cutting itself, its time in it (rule 29 «источник рядом»), under the folder's name
		board.draw_rect(src, UiKit.IVORY)
		var y := _lines(src.position + Vector2(10, 30), Zone2PuzzleScreen.source_name("DOC-CLIP-001"), TXT - 14, UiKit.WALNUT, src.end.x)
		_lines(Vector2(src.position.x + 10, y + 6), clip_text(), TXT - 12, UiKit.INK, src.end.x)
	elif level() == "normal":
		_dashed(src)


## The cutting's text as the notebook reads it (doc.clip001, its {found_at} from values).
func clip_text() -> String:
	return Game.t(str(Game.data.document("DOC-CLIP-001").get("text", "doc.clip001")))


# ============================================================ MECH-03 «Режим „замок“» (6.7)

func panel_p() -> Dictionary:
	return Zone12Puzzles.panel(Game.data, level())


func move_control(sign: String) -> void:
	if _done or locked():
		return
	input["state"] = Zone12Puzzles.panel_move(panel_p(), input["state"], sign)["state"]
	_save_progress()
	_refresh()


func reset_panel() -> void:
	if _done or locked():
		return
	input = _fresh()
	_save_progress()
	_refresh()


func _side_mech_panel() -> void:
	_wide_column()
	var p := panel_p()
	var st: Dictionary = input["state"]
	var row: Array = []
	for s in Zone12Puzzles.panel_order(p):
		var ss := str(s)
		var lab := ""
		if p["levers"].has(ss):
			lab = "%s %s" % [_sign_name(ss), ACT_SIGN.get(str(p["levers"][ss]), "") if int(st[ss]) == 1 else "·"]
		else:
			lab = "%s %d" % [_sign_name(ss), int(st[ss])]
		row.append(_cell_btn(_sbtn(lab, false, func() -> void: move_control(ss), 168)))
	row.append(_cell_btn(_sbtn(Game.t("pz.mech03.reset"), false, reset_panel, 168)))   # EN pass r1: four of 186 went past the column   # in the grid: two rows on hard
	_grid(row, 4)


func _draw_mech_panel() -> void:
	# 6.7 (v0.4, QA К-1, С-1, С-2): every lever shows its travel (the ratchet's arrow), a lever going down starts at the
	#   top; every rod has its own lane and colour from the lever (or wheel) that drives it (a square clamp) to the lever
	#   it pushes (a pin); every stop has its own dashed brass lane from its condition (a wheel's tag of clicks, a lever's
	#   arrow) to the pawl at the lever it holds. Easy: the arrows «что сдвинет» at the pins. Hard: the casing hides the
	#   wheel's rod; its plate says it in signs: wheel · click → lever and its way.
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.27, 0.2, 0.14))
	var p := panel_p()
	var st: Dictionary = input["state"]
	var order := Zone12Puzzles.panel_order(p)
	var easy := str(_v.get("show", "arrows")) == "arrows"
	var pos := {}
	var w := (board.size.x - 80.0) / maxf(1.0, order.size())
	var y0 := 60.0
	for i in order.size():
		var s := str(order[i])
		var c := Vector2(40 + w * (i + 0.5), y0)
		pos[s] = c
		_mark(c, 24, s)
		if p["levers"].has(s):
			var up := str(p["levers"][s]) == "up"
			var top := c + Vector2(0, 44)
			var bot := c + Vector2(0, 134)
			board.draw_line(top, bot, Color(0.12, 0.09, 0.07), 16.0)                    # the slot
			_travel_arrow(c + Vector2(24, 89), up)                                      # the ratchet's way
			var at_start := int(st[s]) == 0
			var knob := (bot if up else top) if at_start else (top if up else bot)
			board.draw_circle(knob, 13, BRASS)
		else:
			var wc := c + Vector2(0, 89)
			board.draw_arc(wc, 34, 0, TAU, 24, IRON, 6.0)
			_txt(wc + Vector2(-8, 10), str(int(st[s])), TXT - 6, UiKit.LAMP)
			var cw := str(p["wheels"][s]) == "right"                                    # the click's way round
			var a1 := -PI * 0.75
			var a2 := -PI * 0.25
			board.draw_arc(wc, 44, a1, a2, 12, UiKit.IVORY, 2.0)
			var tip := wc + Vector2.from_angle(a2 if cw else a1) * 44
			board.draw_circle(tip, 5, UiKit.IVORY)
	var cased: Array = []
	if str(_v.get("show", "")) == "casing":
		for x in _v.get("cased", []):
			cased.append(int(x))                                                          # QA С-1: JSON gives 1.0
	var rod_cols := [Color(0.5, 0.68, 0.85), Color(0.86, 0.5, 0.3), Color(0.55, 0.8, 0.42), Color(0.8, 0.62, 0.9)]
	var lanes: Array = []                   # [kind, data, colour]
	for k in p["links"].size():
		if not cased.has(k):
			lanes.append(["rod", p["links"][k], rod_cols[k % rod_cols.size()]])
	for s in p["stops"]:
		lanes.append(["stop", s, BRASS])
	var ly := y0 + 180.0
	var n := lanes.size()
	for li in n:
		var y := ly + li * 26.0
		var ox := (li - (n - 1) * 0.5) * 8.0           # each lane's drops a little apart: no two routes on one line
		var kind := str(lanes[li][0])
		var col: Color = lanes[li][2]
		if kind == "rod":
			var ln: Dictionary = lanes[li][1]
			var a: Vector2 = pos.get(str(ln["by"][0]), Vector2.ZERO) + Vector2(ox, 150)
			var b2: Vector2 = pos.get(str(ln["moves"][0]), Vector2.ZERO) + Vector2(ox, 150)
			board.draw_polyline(PackedVector2Array([a, Vector2(a.x, y), Vector2(b2.x, y), b2]), col, 3.0)
			board.draw_rect(Rect2(a - Vector2(6, 6), Vector2(12, 12)), col)                   # the clamp on the driver
			board.draw_circle(b2, 6, col)                                                      # the pin on the pushed
			if easy:
				_txt(Vector2(b2.x + 8, y - 4), str(ACT_SIGN[str(ln["moves"][1])]), TXT - 10, col)
		else:
			var sp: Dictionary = lanes[li][1]
			var t: Vector2 = pos.get(str(sp["sign"]), Vector2.ZERO) + Vector2(ox, 150)
			var cs := str(sp["when"].get("sign", ""))
			var by: Vector2 = pos.get(cs, Vector2.ZERO) + Vector2(ox, 150)
			for seg in [[by, Vector2(by.x, y)], [Vector2(by.x, y), Vector2(t.x, y)], [Vector2(t.x, y), t]]:
				board.draw_dashed_line(seg[0], seg[1], col, 2.5, 8.0)
			# the pawl at the held lever
			board.draw_colored_polygon(PackedVector2Array([t + Vector2(-8, 8), t + Vector2(8, 8), t + Vector2(0, -6)]), col)
			# the condition: a wheel's tag of clicks (dots) or a lever's way
			if sp["when"].has("clicks"):
				for d in int(sp["when"]["clicks"]):
					board.draw_circle(by + Vector2(-6 + d * 10, 10), 4, col)
			else:
				_travel_arrow(by + Vector2(0, 12), str(p["levers"].get(cs, "up")) == "up", col)
	if not cased.is_empty():
		var box := Rect2(Vector2(30, ly + n * 26.0 + 4), Vector2(board.size.x - 60, 64))
		board.draw_rect(box, Color(0.14, 0.1, 0.07))
		var plate := Rect2(box.get_center() - Vector2(170, 24), Vector2(340, 48))
		board.draw_rect(plate, BRASS.darkened(0.15))
		for k in cased:
			if k < 0 or k >= p["links"].size():
				continue
			var ln: Dictionary = p["links"][k]
			var q := plate.position + Vector2(40, 24)
			_mark(q, 18, str(ln["by"][0]))
			board.draw_circle(q + Vector2(40, 0), 5, UiKit.INK)                                # · one click
			_txt(q + Vector2(70, 10), "→", TXT - 6, UiKit.INK)
			_mark(q + Vector2(150, 0), 18, str(ln["moves"][0]))
			_travel_arrow(q + Vector2(195, 0), str(ln["moves"][1]) == "up", UiKit.INK)


## A lever's way (the ratchet): a chevron up or down.
func _travel_arrow(c: Vector2, up: bool, col: Color = UiKit.IVORY) -> void:
	var s := -1.0 if up else 1.0
	board.draw_line(c + Vector2(0, -14 * s), c + Vector2(0, 14 * s), col, 3.0)
	board.draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 6 * s), c + Vector2(8, 6 * s), c + Vector2(0, 16 * s)]), col)


# ============================================================ MECH-05 «Колокола» (6.8)

func pull(i: int) -> void:
	if _done or locked():
		return
	input["pulls"].append(i)
	_save_progress()
	if str(_v.get("check", "whole")) == "per_note":
		var res := Zone12Puzzles.mech05_check(Game.data, level(), input["pulls"])
		var k: int = input["pulls"].size() - 1
		if k < Array(res["right"]).size() and not res["right"][k]:
			_wrong(res)
			return
		if res["ok"]:
			check()
			return
	_refresh()


func clear_pulls() -> void:
	if _done or locked():
		return
	input = _fresh()
	_save_progress()
	_refresh()


func _side_mech_bells() -> void:
	_attach_button()
	var row: Array = []
	for i in 5:
		var ii: int = i + 1
		var sh := Zone12Puzzles.handle_shape(Game.data, level(), ii)
		row.append(_btn(str(SHAPE_SIGN.get(sh, str(ii))), false, func() -> void: pull(ii), 80))
	side.add_child(_row(row))
	side.add_child(_row_label(" ".join(Array(input["pulls"]).map(func(x: Variant) -> String: return str(x)))))
	side.add_child(_btn(Game.t("pz.mech03.reset"), false, clear_pulls, 300))


func _draw_mech_bells() -> void:
	# 6.8 (v0.3): the view up — the five bells in their ring, the bell over the stair (the stair glyph) is position 0,
	#   the positions go clockwise; the handles in a row below. Easy, normal — a wire from each handle to the bell it
	#   rings; hard — the wires go into a casing, on it the brass wiring plate (its «лестница» mark at the top: the
	#   player turns it in the mind to the stair's bell overhead and reads which handle rings which bell).
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.2, 0.19, 0.2))
	var ring := Zone12Puzzles.bells_ring(Game.data, level())
	var hy := board.size.y - 90.0
	var c := Vector2(board.size.x * 0.32, board.size.y * 0.3)
	var r := minf(board.size.x, board.size.y) * 0.2
	board.draw_arc(c, r, 0, TAU, 48, IRON.lightened(0.1), 3.0)
	_stair_glyph(c + Vector2.from_angle(deg_to_rad(135.0)) * (r + 52.0), 1.0)
	for p in ring.size():
		var q := _bell_at(c, r, p)
		var col := str(ring[p])
		board.draw_circle(q, 30, BRASS)
		board.draw_circle(q, 13, BELL_COL.get(col, UiKit.IVORY))
		_txt(q + Vector2(-9, 9), str(SHAPE_SIGN.get(Zone12Puzzles.COLOR_SHAPE.get(col, ""), "")), TXT - 10, UiKit.INK)
	var w := (board.size.x * 0.62 - 40.0) / 5.0
	if Zone12Puzzles.wires_visible(Game.data, level()):
		for i in 5:
			var q := _bell_at(c, r, Zone12Puzzles.bell_of(Game.data, level(), i + 1))
			board.draw_line(Vector2(40.0 + w * (i + 0.5), hy), q, IRON.lightened(0.25), 2.0)
	else:
		# the director after QA r2: the plate large on the casing's right end (its mark ≥ 24 px), the whole free right part
		#   of the board (on hard no tune is beside); the casing runs from the handles' side to it
		var pr := minf((board.size.y - 34.0 - (board.size.y - hy) - 24.0) / 2.9, board.size.x * 0.4 / 3.2)
		var pc := Vector2(board.size.x - 24.0 - pr * 1.6, hy - 10.0 - pr * 1.45)
		var box := Rect2(Vector2(30, hy - 130), Vector2(pc.x - pr * 1.6 - 30.0, 120))
		for p in 5:                                    # the wires from the bells down into the casing (not followable)
			var q := _bell_at(c, r, p)
			board.draw_line(q, Vector2(q.x, box.position.y), IRON.lightened(0.25), 2.0)
		board.draw_rect(box, Color(0.12, 0.1, 0.08))
		_wiring_plate(pc, pr)
	for i in 5:
		var x := 40.0 + w * (i + 0.5)
		board.draw_rect(Rect2(Vector2(x - 14, hy), Vector2(28, 60)), Color(0.45, 0.35, 0.25))
		_txt(Vector2(x - 6, hy + 84), str(i + 1), TXT - 10, UiKit.IVORY)
	# the hall's tune beside (easy at once, normal once put beside; hard — the notebook only)
	var src := Rect2(Vector2(board.size.x * 0.6, 24), Vector2(board.size.x * 0.37, 110))
	if src_shown("CODE-HALL-MELODY"):
		_melody_strip(src)
	elif level() == "normal":
		_dashed(src)


## The tune of the hall clock (PZ-HALL-01 melody): its notes as the hammers' colours and shapes, in order.
func _melody_strip(r: Rect2) -> void:
	board.draw_rect(r, UiKit.IVORY)
	_lines(r.position + Vector2(10, 28), Zone2PuzzleScreen.source_name("CODE-HALL-MELODY"), TXT - 12, UiKit.INK, r.end.x)
	var notes: Array = Game.data.values("PZ-HALL-01", level()).get("melody", [])
	for k in notes.size():
		var n: Variant = notes[k]
		var col := str(n[0]) if typeof(n) == TYPE_ARRAY else str(n)
		var q := r.position + Vector2(36 + k * 56, r.size.y - 34)
		board.draw_circle(q, 18, BELL_COL.get(col, UiKit.INK))
		_txt(q + Vector2(-9, 9), str(SHAPE_SIGN.get(Zone12Puzzles.COLOR_SHAPE.get(col, ""), "")), TXT - 12, UiKit.INK)


## Ring position p (0 — the bell over the stair) on the screen: clockwise from the lower left.
func _bell_at(c: Vector2, r: float, p: int) -> Vector2:
	return c + Vector2.from_angle(deg_to_rad(135.0 + p * 72.0)) * r


## The brass wiring plate on the casing (hard): five points on a circle, the «лестница» mark (the stair glyph) at the
## top over point 0, the points clockwise; from point (k + shift) mod 5 a line down to the tick of handle k + 1.
func _wiring_plate(c: Vector2, r: float) -> void:
	plate_rect = Rect2(c - Vector2(r * 1.6, r * 1.45), Vector2(r * 3.2, r * 2.9))
	board.draw_rect(plate_rect, BRASS.darkened(0.2))
	board.draw_rect(plate_rect, IRON, false, 3.0)
	# the point over the stair (ring position 0) is marked with the word, punched in the brass ([LOC-IMG]: RU «лестница»,
	#   EN «stairs» — the same word as in DLG-MECH-051-H)
	# QA r2 Н-r2-3: a small label beside the point with a short leader to it — a mark of that point, not a heading
	#   (up-left of the point, inside the plate; the director: never under 24 px — the plate is sized for it)
	var word := Game.t("pz.mech05.plate.stair")
	var pt := c + Vector2(0, -r * 0.7)
	var room := r * 1.6 - 18.0
	var fs := TXT - 6
	while fs > 24 and _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	plate_font = fs
	var ww := _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := pt + Vector2(-14, -r * 0.4)
	board.draw_line(pt + Vector2(-6, -6), at + Vector2(0, 4), UiKit.INK, 2.5)
	_txt(at + Vector2(-ww, 0), word, fs, UiKit.INK)
	var nfs := TXT - 8
	var ticks: Array[Vector2] = []
	for k in 5:
		ticks.append(c + Vector2(-r * 1.3 + k * r * 0.65, r * 1.3))
		_txt(ticks[k] + Vector2(-7, -2), str(k + 1), nfs, UiKit.INK)
	for p in 5:
		board.draw_circle(c + Vector2.from_angle(deg_to_rad(-90.0 + p * 72.0)) * r * 0.7, 8, UiKit.INK)
	for k in 5:
		var p := Zone12Puzzles.bell_of(Game.data, level(), k + 1)
		var q := c + Vector2.from_angle(deg_to_rad(-90.0 + p * 72.0)) * r * 0.7
		board.draw_line(q, ticks[k] - Vector2(0, nfs), UiKit.INK, 2.5)


## The stair mark: three steps (the bell over the stair in the ring; the «лестница» mark on the plate).
func _stair_glyph(o: Vector2, s: float) -> void:
	var pts := PackedVector2Array()
	for k in 4:
		pts.append(o + Vector2(-24 + k * 16, 18 - k * 12) * s)
		pts.append(o + Vector2(-8 + k * 16, 18 - k * 12) * s)
	board.draw_polyline(pts, UiKit.IVORY, 3.0 * s + 1.0)
