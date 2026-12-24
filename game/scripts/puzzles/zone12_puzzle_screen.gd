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
##   mech_bells (MECH-05)  — five handles, the bells above them; «Звонить» (easy — note by note).
## Rules 29 / C.4 (sources), 70a / 76 (the pause 3 → 6 → 10 s; normal and hard check the whole and clear it after a
## mistake) as in zones 8–11. Rules and answers: Zone12Puzzles. Tests drive it with set_answer(solution) + check().

const ACT12 := {"quiet_door": "pz.quiet01.turn", "quiet_wall": "pz.quiet02.write", "mech_frame": "pz.mech01.start",
	"mech_clock": "pz.mech04.strike", "mech_panel": "pz.mech03.arm", "mech_bells": "pz.mech05.ring"}
const SOURCES12 := {
	"PZ-QUIET-01": [["SNAP-OWL-BASE"]],
	"PZ-QUIET-02": [["CL-HALL-DIAL", "SNAP-HALL-DIAL"]],
	"PZ-MECH-03": [["CL-LOCK-MODE"]],
	"PZ-MECH-04": [["DOC-CLIP-001"]],
}
const ACTIONS := ["up", "down", "right", "left"]
const ACT_SIGN := {"up": "↑", "down": "↓", "right": "→", "left": "←"}
const SHAPE_SIGN := {"circle": "●", "square": "■", "triangle": "▲", "diamond": "◆", "hexagon": "⬢"}
const CHARCOAL := Color(0.1, 0.09, 0.08)
const STONE12 := Color(0.5, 0.47, 0.42)
const BELL_COL := {"red": Color(0.66, 0.2, 0.16), "yellow": Color(0.85, 0.69, 0.25), "green": Color(0.29, 0.48, 0.23),
	"blue": Color(0.23, 0.35, 0.6), "white": Color(0.91, 0.89, 0.85)}

var _sock := 0                       # quiet_wall: the socket being written


func sources_table() -> Dictionary:
	return SOURCES12


func _bg_name() -> String:
	return ""                         # cu_quiet_* / cu_mech_* — the blockout of zone 12; the screens are drawn by code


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


## The whole answer in the form of set_answer (tests, smoke, the review of a solved screen).
static func solution(data: GameData, id: String, lvl: String) -> Variant:
	match id:
		"PZ-QUIET-01":
			return Zone12Puzzles.quiet01_answer(data, lvl)
		"PZ-QUIET-02":
			return Zone12Puzzles.quiet02_answer(data, lvl)
		"PZ-MECH-01":
			return {"couplings": Zone12Puzzles.mech01_answer(data, lvl), "wheel": Zone12Puzzles.mech01_wheel(data, lvl)}
		"PZ-MECH-02":
			return "IT-HOOK-POLE"
		"PZ-MECH-04":
			var a := Zone12Puzzles.mech04_answer(data, lvl)
			var f := Zone12Puzzles.mech04_face(data, lvl, 0)
			return (int(a[0]) % 12 * 60 + int(a[1])) - (int(f[0]) % 12 * 60 + int(f[1]))
		"PZ-MECH-03":
			return Zone12Puzzles.panel_target(data, lvl)
		"PZ-MECH-05":
			return Zone12Puzzles.mech05_answer(data, lvl)
	return null


## A wrong whole answer of the same form (tests: the pause and the clearing).
static func mistake(data: GameData, id: String, lvl: String) -> Variant:
	var s: Variant = solution(data, id, lvl)
	match id:
		"PZ-QUIET-01":
			return [s[1], s[0], s[2], s[3]]
		"PZ-QUIET-02":
			var m: Array = Array(s).duplicate(true)
			m[0] = [m[0][0], "left" if str(m[0][1]) != "left" else "right"]
			return m
		"PZ-MECH-01":
			var c: Array = Array(s["couplings"]).duplicate()
			c[0] = "I" if str(c[0]) == "D" else "D"
			return {"couplings": c, "wheel": s["wheel"]}
		"PZ-MECH-02":
			return "IT-OWL"
		"PZ-MECH-04":
			return int(s) + 60
		"PZ-MECH-03":
			return Zone12Puzzles.panel_start(Zone12Puzzles.panel(data, lvl))
		"PZ-MECH-05":
			var p: Array = Array(s).duplicate()
			p[0] = posmod(int(p[0]), 5) + 1
			return p
	return null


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
	_save_progress()
	_refresh()
	if str(_v.get("check", "whole")) == "per_disc":
		if Zone12Puzzles.quiet01_check(Game.data, level(), input["discs"])["ok"]:
			check()


func disc_clicked(i: int) -> bool:
	return str(_v.get("check", "whole")) == "per_disc" \
		and Zone12Puzzles.quiet01_check(Game.data, level(), input["discs"])["right"][i]


func _side_quiet_door() -> void:
	_attach_button()
	var names := ["▲", "▶", "▼", "◀"]                  # P1 beak, P2 right, P3 tail, P4 left
	for i in 4:
		var ii: int = i
		side.add_child(_row([_row_label("%s %s%s" % [names[i], _sign_name(str(input["discs"][i])), "  ✓" if disc_clicked(i) else ""]),
			_btn("◀", false, func() -> void: turn_disc(ii, -1), 90),
			_btn("▶", false, func() -> void: turn_disc(ii, 1), 90)]))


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
	var rr := minf(34.0, (board.size.y - 60.0) / maxf(1.0, lines.size()) * 0.42)
	for i in lines.size():
		var ln := Zone12Puzzles.parse_line(lines[i])
		var y := 40.0 + rr + i * (rr * 2.3)
		var faded := erased.has(i)
		var ink := Color(CHARCOAL, 0.35 if faded else 1.0)
		var hands := [int(ln["l"])] if int(ln["r"]) == -1 else [int(ln["l"]), int(ln["r"])]
		for k in hands.size():
			var c := Vector2(70 + k * (rr * 2.6), y)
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
		if ln["x"]:
			board.draw_line(Vector2(40, y), Vector2(70 + rr * 4.0, y - 4), CHARCOAL, 4.0)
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
	_save_progress()
	_refresh()


func pick_wheel(z: int) -> void:
	if _done or locked():
		return
	input["wheel"] = z
	_save_progress()
	_refresh()


func coupling_clicked(i: int) -> bool:
	return str(_v.get("check", "whole")) == "per_step" \
		and Zone12Puzzles.mech01_check(Game.data, level(), input["couplings"], int(input["wheel"]))["right"][i]


func _side_mech_frame() -> void:
	var c: Array = input["couplings"]
	for i in c.size():
		var ii: int = i
		var word := Game.t("pz.mech01.direct" if str(c[i]) == "D" else "pz.mech01.gear")
		side.add_child(_btn("%d. %s%s" % [i + 1, word, "  ✓" if coupling_clicked(i) else ""], false,
			func() -> void: toggle_coupling(ii), 420))
	var tray: Array = []
	for z in _v.get("tray", []):
		var zz := int(z)
		tray.append(_btn(str(zz), int(input["wheel"]) == zz, func() -> void: pick_wheel(zz), 80))
	side.add_child(_row(tray))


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
	var c := Vector2(board.size.x * 0.5, board.size.y * 0.3)
	board.draw_arc(c, 90, 0, TAU, 32, IRON, 14.0)
	board.draw_line(c, c + Vector2(60, 150), IRON, 12.0)
	board.draw_arc(c + Vector2(66, 160), 10, 0, TAU, 12, UiKit.IVORY, 3.0)
	_txt(c + Vector2(-140, -110), Game.t("pz.mech02.mode.clock"), TXT - 6, UiKit.LAMP)
	_txt(c + Vector2(80, -110), Game.t("pz.mech02.mode.lock"), TXT - 6, UiKit.IVORY)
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
	side.add_child(_row([_btn("◀◀", false, func() -> void: move_hands(-60), 100),
		_btn(Game.t("pz.mech04.back"), false, func() -> void: move_hands(-5), 200),
		_btn(Game.t("pz.mech04.forward"), false, func() -> void: move_hands(5), 200),
		_btn("▶▶", false, func() -> void: move_hands(60), 100)]))
	var hc := hands_clicked()
	if bool(hc["hour_ok"]) or bool(hc["minute_ok"]):
		side.add_child(_row_label("✓"))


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
	var src := Rect2(Vector2(board.size.x * 0.66, 30), Vector2(board.size.x * 0.3, board.size.y * 0.5))
	if src_shown("DOC-CLIP-001"):
		board.draw_rect(src, UiKit.IVORY)
		_lines(src.position + Vector2(10, 34), Zone2PuzzleScreen.source_name("DOC-CLIP-001"), TXT - 10, UiKit.INK, src.end.x)
	elif level() == "normal":
		_dashed(src)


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
	_attach_button()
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
		row.append(_btn(lab, false, func() -> void: move_control(ss), 200))
		if row.size() == 2:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))
	side.add_child(_btn(Game.t("pz.mech03.reset"), false, reset_panel, 300))


func _draw_mech_panel() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.27, 0.2, 0.14))
	var p := panel_p()
	var st: Dictionary = input["state"]
	var order := Zone12Puzzles.panel_order(p)
	var pos := {}
	var w := (board.size.x - 80.0) / maxf(1.0, order.size())
	for i in order.size():
		var s := str(order[i])
		var c := Vector2(60 + w * (i + 0.5), board.size.y * 0.35)
		pos[s] = c
		_mark(c, 28, s)
		if p["levers"].has(s):
			var up := str(p["levers"][s]) == "up"
			var moved := int(st[s]) == 1
			var dy := (-1.0 if up else 1.0) * (60.0 if moved else 0.0)
			board.draw_line(c + Vector2(0, 50), c + Vector2(0, 110 + dy), IRON, 8.0)
			board.draw_circle(c + Vector2(0, 110 + dy), 12, BRASS)
			if str(_v.get("show", "arrows")) == "arrows":
				_txt(c + Vector2(-10, 190), str(ACT_SIGN[p["levers"][s]]), TXT - 6, UiKit.IVORY)
		else:
			board.draw_arc(c + Vector2(0, 110), 36, 0, TAU, 24, IRON, 6.0)
			_txt(c + Vector2(-8, 120), str(int(st[s])), TXT - 6, UiKit.LAMP)
			if str(_v.get("show", "arrows")) == "arrows":
				_txt(c + Vector2(-10, 190), str(ACT_SIGN[p["wheels"][s]]), TXT - 6, UiKit.IVORY)
	# the links behind the glass (hard: the cased ones are hidden), the stops as small brass pins
	var cased: Array = _v.get("cased", []) if str(_v.get("show", "")) == "casing" else []
	for k in p["links"].size():
		var ln: Dictionary = p["links"][k]
		var a: Vector2 = pos.get(str(ln["by"][0]), Vector2.ZERO)
		var b2: Vector2 = pos.get(str(ln["moves"][0]), Vector2.ZERO)
		if cased.has(k):
			board.draw_rect(Rect2(Vector2(minf(a.x, b2.x), a.y + 140), Vector2(absf(b2.x - a.x), 24)), Color(0.15, 0.11, 0.08))
			continue
		board.draw_line(a + Vector2(0, 150), b2 + Vector2(0, 150), IRON.lightened(0.3), 3.0)
		board.draw_circle(b2 + Vector2(0, 150), 6, IRON.lightened(0.3))
	for s in p["stops"]:
		var t: Vector2 = pos.get(str(s["sign"]), Vector2.ZERO)
		var by: Vector2 = pos.get(str(s["when"].get("sign", "")), Vector2.ZERO)
		board.draw_line(by + Vector2(0, 175), t + Vector2(0, 175), BRASS_DARK, 2.0)
		board.draw_circle(t + Vector2(0, 175), 5, BRASS)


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
	var row: Array = []
	for i in 5:
		var ii: int = i + 1
		var sh := Zone12Puzzles.handle_shape(Game.data, level(), ii)
		row.append(_btn(str(SHAPE_SIGN.get(sh, str(ii))), false, func() -> void: pull(ii), 80))
	side.add_child(_row(row))
	side.add_child(_row_label(" ".join(Array(input["pulls"]).map(func(x: Variant) -> String: return str(x)))))
	side.add_child(_btn(Game.t("pz.mech03.reset"), false, clear_pulls, 300))


func _draw_mech_bells() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.2, 0.19, 0.2))
	var above := Zone12Puzzles.bells_above(Game.data, level())
	var keys := Zone12Puzzles._strs(_v.get("keys", []))
	var un := Zone12Puzzles.unmarked(Game.data, level())
	var hard := str(_v.get("handles", "")) == "shape_shuffled"
	var w := (board.size.x - 80.0) / 5.0
	for i in 5:
		var x := 40 + w * (i + 0.5)
		var col := str(above[i]) if i < above.size() else ""
		var bell_idx := keys.find(col) + 1
		var marked := not un.has(bell_idx)
		board.draw_circle(Vector2(x, 90), 40, BRASS)
		if marked:
			board.draw_circle(Vector2(x, 130), 14, BELL_COL.get(col, UiKit.IVORY))
			_txt(Vector2(x - 10, 180), str(SHAPE_SIGN.get(Zone12Puzzles.COLOR_SHAPE.get(col, ""), "")), TXT - 8, UiKit.IVORY)
		# the wires: normal — from each handle up to its own bell (they cross); hard — into the casing
		var hx := x
		var target_i := above.find(keys[i]) if i < keys.size() else i
		var tx := 40 + w * (target_i + 0.5)
		if hard:
			board.draw_rect(Rect2(Vector2(40, 210), Vector2(board.size.x - 80, 60)), Color(0.12, 0.1, 0.08))
		else:
			board.draw_line(Vector2(hx, board.size.y - 90), Vector2(tx, 140), IRON.lightened(0.25), 2.0)
		board.draw_rect(Rect2(Vector2(hx - 14, board.size.y - 90), Vector2(28, 60)), Color(0.45, 0.35, 0.25))
