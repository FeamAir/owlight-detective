class_name Zone8PuzzleScreen
extends Zone5PuzzleScreen
## Blockout screens of the zone-8 puzzles (slice-08-spec v0.2, 6.1–6.7; playable without art). The widgets of the
## zone-5 screen, a mode per node.screen: midnight_card (STUDY-05, Midnight reads the punched card: the ring and the
## wings, the inserts of the tray into the key plate), carbon (SEC-01, the lamp round the carbon and its height),
## safe_rings (SEC-02, the rings of Felix's safe; the calendar, the schedule and the memo beside), phonograph (MUS-01,
## the crank, then the speed regulator), cylinder_year (MUS-02, the four rings of the drum's selector), pianola
## (MUS-03, the roll with its cut places and the five hammer keys). SEC-03 is the board of zone 4 (Zone4PuzzleScreen).
## Rules and answers: Zone8Puzzles (the same as the solvers of tools/zone8_data.py). Tests drive it with
## set_answer(Zone8Puzzles.solution(...)) + check().

const ACT8 := {"midnight_card": "pz.study05.check", "safe_rings": "pz.sec02.open", "phonograph": "pz.mus01.wind",
	"cylinder_year": "pz.mus02.load", "pianola": "pz.mus03.play"}
const ARROW := {"up": "↑", "right": "→", "down": "↓", "left": "←"}
const AZ_ARROW := {"N": "↑", "NE": "↗", "E": "→", "SE": "↘", "S": "↓", "SW": "↙", "W": "←", "NW": "↖"}
const AZ_ANGLE := {"N": -90.0, "NE": -45.0, "E": 0.0, "SE": 45.0, "S": 90.0, "SW": 135.0, "W": 180.0, "NW": -135.0}
const POSE_SECONDS := 2.0
const CARBON := Color(0.12, 0.12, 0.16)
const WOOD8 := Color(0.36, 0.25, 0.16)

var _pose_timer: Timer
var _pose_i := -1                       # midnight_card: the pose shown now (-1 — the wings folded)


func _bg_name() -> String:
	return ""                            # the close-ups come with the painting (cu_midnight_reading, cu_sec_*, cu_mus_*)


func _fresh() -> Dictionary:
	match mode:
		"midnight_card":
			var s: Array = []
			for i in int(_v.get("sockets", 3)):
				s.append(null)
			return {"sockets": s}
		"carbon":
			var lamp: Dictionary = _v.get("lamp", {})
			return {"az": str(Array(lamp.get("az", ["N"]))[0]), "h": str(Array(lamp.get("h", ["high"]))[0]), "read": []}
		"safe_rings":
			var r: Array = []
			for i in int(_v.get("rings", 3)):
				r.append(int(_v.get("rings_start", 31)))
			return {"rings": r}
		"phonograph":
			return {"crank": false, "pos": float(Array(_v.get("scale", [0]))[0]), "needle": 0}
		"cylinder_year":
			return {"rings": Array(_v.get("rings_start", [12, 12, 12, 12])).duplicate()}
		"pianola":
			return {"filled": [], "cur": []}
	return {}


func _on_open() -> void:
	match mode:
		"midnight_card":
			_pose_timer = Timer.new()
			_pose_timer.wait_time = POSE_SECONDS
			_pose_timer.timeout.connect(_next_pose)
			add_child(_pose_timer)
			var rep := add_action_button(Game.t("pz.study05.repeat"), 300)
			rep.offset_left -= 360; rep.offset_right -= 360      # left of «Проверить»
			rep.pressed.connect(replay)
			_say_once("DLG-STUDY-Z8-002")
			_say_more_once("DLG-STUDY-Z8-003")                  # the card goes in, the ring rises
			if not Game.state.is_solved(pz):
				replay()
		"carbon":
			if level() != "hard":
				_say_once("DLG-SEC-021")                         # «вдавленный след читают боковым светом» (6.2 риски)
			_lamp_changed()
		"cylinder_year":
			_say_once("DLG-MUS-020" if Game.state.is_solved("PZ-MUS-01") else "DLG-MUS-020B")
			if level() != "hard" and not Game.state.snapshots.has("SNAP-GAL-TARN"):
				_say("DLG-MUS-022")                              # «в год её рождения… где-то я видела эту дату»
		"phonograph":
			_say_once("DLG-MUS-011")                             # the cylinder's box with its speed mark
			if bool(input.get("crank", false)):
				_say_more_once("DLG-MUS-012")
	var key := str(ACT8.get(mode, ""))
	if key != "":
		var act := add_action_button(Game.t(key), 300)
		act.pressed.connect(check)
	_stage_ui()


func _stage_ui() -> void:
	if mode == "phonograph" and _action:
		_action.visible = not _done and bool(input.get("crank", false))


func _review() -> void:
	begin_review()
	set_answer(Zone8Puzzles.solution(Game.data, pz, level()))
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
		"midnight_card":
			res = Zone8Puzzles.study05_check(_v, _plate())
		"carbon":
			if Zone8Puzzles.sec01_done(input["read"]):
				finish("pz.solved_generic")
			return
		"safe_rings":
			res = Zone8Puzzles.sec02_check(_v, input["rings"])
		"phonograph":
			if not bool(input.get("crank", false)):
				return
			res = Zone8Puzzles.mus01_check(_v, float(input["pos"]))
			input["needle"] = 0 if res["ok"] else (-1 if res["rule"] == "slower" else 1)
		"cylinder_year":
			res = Zone8Puzzles.mus02_check(_v, input["rings"])
			if not res["ok"] and str(res["rule"]) == "":
				_say("DLG-MUS-016")                     # 1901 again: the same cylinder, no mistake (6.6)
				return
		"pianola":
			if Array(input["filled"]).size() < Zone8Puzzles.mus03_gaps(_v).size():
				return                                  # the roll stops at a cut place: play it first
			res = Zone8Puzzles.mus03_check(_v, input["filled"])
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
	match mode:
		"midnight_card":
			wrong(str(res["rule"]))
			if level() == "easy":
				for i in wrong_i:
					input["sockets"][int(i)] = null          # the insert that did not click comes back to the tray
			else:
				input = _fresh()                           # N, H: the inserts back into the tray (6.1)
			lock_pause()
		"safe_rings":
			wrong(str(res["rule"]))
			for i in input["rings"].size():
				if level() != "easy" or wrong_i.has(i):
					input["rings"][i] = int(_v.get("rings_start", 31))
			lock_pause()
		"phonograph":
			wrong(str(res["rule"]))
			lock_pause()
		"cylinder_year":
			wrong(str(res["rule"]))
			var start: Array = _v.get("rings_start", [12, 12, 12, 12])
			for i in input["rings"].size():
				if level() != "easy" or wrong_i.has(i):
					input["rings"][i] = int(start[i])
			lock_pause()
		"pianola":
			wrong(str(res["rule"]))
			input["filled"] = []                           # what was played is wiped (6.7)
			input["cur"] = []
			lock_pause()
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of Zone8Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"midnight_card":
			input = _fresh()
			for i in Array(ans).size():
				var t := _free_tray(str(ans[i][0]))
				if t >= 0 and i < input["sockets"].size():
					input["sockets"][i] = [t, str(ans[i][1])]
		"carbon":
			for pos in ans:
				if Array(pos).size() == 2:
					set_lamp(str(pos[0]), str(pos[1]))
					if _done:
						return
		"safe_rings":
			input["rings"] = Array(ans).duplicate()
		"phonograph":
			if not bool(input.get("crank", false)):
				apply_item(str(_v.get("item", "IT-PHONO-CRANK")))
			input["pos"] = float(ans)
		"cylinder_year":
			input["rings"] = Array(ans).duplicate()
		"pianola":
			input["filled"] = Array(ans).duplicate(true)
			input["cur"] = []
	_refresh()


## One more line under the one shown (the screen says several things in a row: the ring rises, the wings open).
func _say_more(line: String) -> void:
	if not Game.data.has_line(line):
		return
	var before := info_label.text
	_say(line)
	if before != "":
		info_label.text = before + "\n" + info_label.text


func _say_more_once(line: String) -> void:
	if not Game.state.has("line." + line):
		_say_more(line)


func _on_confidence_reset() -> void:
	input = _fresh()
	_refresh()


# ============================================================ STUDY-05 «„Полночь“ читает перфокарту» (6.1)

func _tray() -> Array:
	return Array(_v.get("tray", []))


func _used() -> Array:
	var out: Array = []
	for s in input["sockets"]:
		if s != null:
			out.append(int(s[0]))
	return out


func _free_tray(sign: String) -> int:
	var used := _used()
	var tray := _tray()
	for i in tray.size():
		if str(tray[i]) == sign and not used.has(i):
			return i
	return -1


func _plate() -> Array:
	var out: Array = []
	var tray := _tray()
	for s in input["sockets"]:
		out.append(null if s == null else [str(tray[int(s[0])]), str(s[1])])
	return out


## «Повторить»: Midnight reads the card again from the first pose (free, as often as wanted).
func replay() -> void:
	if _pose_timer == null:
		return
	_pose_i = 0
	_pose_timer.start()
	board.queue_redraw()


func _next_pose() -> void:
	if _pose_i == 0:
		_say_more_once("DLG-STUDY-Z8-004")                 # the wings spread — two hands on the ring
	_pose_i += 1
	if _pose_i >= Array(_v.get("poses", [])).size():
		_pose_i = -1
		_pose_timer.stop()
		poses_read()
	board.queue_redraw()


## After the first full reading Clara sketches the poses in the notebook (every level — memory is not tested).
func poses_read() -> void:
	_say_more_once("DLG-STUDY-Z8-005")                     # the lid: the owl's right wing up, an insert teeth up
	_say_more_once("DLG-STUDY-Z8-006")
	if Game.state.give("SNAP-MIDNIGHT-POSES") != "":
		_say_more("DLG-STUDY-Z8-007")


## A tray insert into the first empty socket, teeth up.
func put_insert(t: int) -> void:
	if _done or locked() or _used().has(t):
		return
	for i in input["sockets"].size():
		if input["sockets"][i] == null:
			input["sockets"][i] = [t, "up"]
			_save_progress()
			return


## A tap on an insert in its socket turns it by 90°.
func turn_insert(i: int) -> void:
	var s: Variant = input["sockets"][i]
	if s == null:
		return
	input["sockets"][i] = [int(s[0]), str(Zone8Puzzles.DIRS[posmod(Zone8Puzzles.DIRS.find(str(s[1])) + 1, 4)])]
	_save_progress()


func _side_midnight_card() -> void:
	var tray := _tray()
	for i in input["sockets"].size():
		var idx: int = i
		var s: Variant = input["sockets"][i]
		var items: Array = [_row_label("%d." % (i + 1))]
		if s == null:
			items.append(_row_label("—", TXT, UiKit.FOG))
		else:
			items.append(_sign_icon(str(tray[int(s[0])]), Vector2(64, 64)))
			items.append(_btn(str(ARROW[str(s[1])]), false, func() -> void: turn_insert(idx), 96))
			items.append(_btn("×", false, func() -> void:
				input["sockets"][idx] = null
				_save_progress(), 84))
		side.add_child(_row(items))
	var free: Array = []
	var used := _used()
	for i in tray.size():
		if not used.has(i):
			free.append(i)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for i in free:
		var t := int(i)
		g.add_child(_sign_btn(str(tray[t]), false, func() -> void: put_insert(t), Vector2(88, 80)))
	side.add_child(g)


func _draw_midnight_card() -> void:
	var c := Vector2(minf(board.size.x * 0.3, 260.0), 230)
	var rad := 180.0
	var p: Array = []
	var poses: Array = _v.get("poses", [])
	if _pose_i >= 0 and _pose_i < poses.size():
		p = poses[_pose_i]
	var left := int(p[0]) if p.size() > 0 else 0
	var right := int(Zone8Puzzles.WING.get(str(p[1]), 0)) if p.size() > 1 else 0
	Zone8Snaps.ring(board, c, rad, str(_v.get("ring", "digits")), left, right, UiKit.INK, BRASS)
	if _pose_i >= 0:
		_txt(c + Vector2(-rad, -rad - 10), "%d / %d" % [_pose_i + 1, poses.size()], TXT - 4, UiKit.LAMP)
	# the engraving on the lid (class A): the owl's right wing up and an insert with its teeth up
	var e := Vector2(c.x + rad + 90, 90)
	Zone8Snaps.ring(board, e, 44, "blank_thick", 0, 12, UiKit.INK, Color(0.55, 0.45, 0.25))
	_insert(e + Vector2(110, 0), 34, "owl", "up")
	# the key plate's frame with its sockets
	var tray := _tray()
	var n: int = input["sockets"].size()
	var w := minf(110.0, (board.size.x - 40) / n)
	var y := c.y + rad + 40
	board.draw_rect(Rect2(Vector2(20, y - 10), Vector2(w * n + 20, w + 20)), BRASS_DARK)
	for i in n:
		var cc := Vector2(30 + w * i + w * 0.5, y + w * 0.5)
		board.draw_rect(Rect2(cc - Vector2(w, w) * 0.42, Vector2(w, w) * 0.84), Color(0.08, 0.07, 0.05))
		var s: Variant = input["sockets"][i]
		if s != null:
			_insert(cc, w * 0.38, str(tray[int(s[0])]), str(s[1]))


## An insert: the sign on a square tile, the comb of teeth on one side.
func _insert(c: Vector2, r: float, sign: String, dir: String) -> void:
	board.draw_rect(Rect2(c - Vector2(r, r), Vector2(r, r) * 2), BRASS)
	var d := {"up": Vector2(0, -1), "right": Vector2(1, 0), "down": Vector2(0, 1), "left": Vector2(-1, 0)}[dir] as Vector2
	var n := d.orthogonal()
	for k in 5:
		var base := c + d * r + n * r * (-0.8 + k * 0.4)
		board.draw_line(base, base + d * r * 0.3, UiKit.INK, 3.0)
	SignDraw.draw(board, sign, c, r * 0.6, UiKit.INK, BRASS)


# ============================================================ SEC-01 «Копирка» (6.2)

## The lamp moved: what reads now is read (Clara reads it aloud); done when the telegram and its note are read.
func set_lamp(az: String, h: String) -> void:
	if _done:
		return
	input["az"] = az
	input["h"] = h
	_lamp_changed()


func _lamp_changed() -> void:
	var now := Zone8Puzzles.sec01_readable(_v, str(input["az"]), str(input["h"]))
	var new: Array = []
	for p in now:
		if not Array(input["read"]).has(p):
			input["read"].append(p)
			new.append(p)
	if new.has("note"):
		_say("DLG-SEC-024")
	elif new.has("A"):
		_say("DLG-SEC-022")
		if level() == "hard" and not Array(input["read"]).has("note"):
			_say("DLG-SEC-024-H")                       # the signature is there — where is the receipt mark?
	elif new.has("B"):
		_say("DLG-SEC-023")
	elif new.has("C"):
		_say("DLG-SEC-025")
	_save_progress()
	board.queue_redraw()
	if Zone8Puzzles.sec01_done(input["read"]) and not _done and not reviewing:
		check()


func _side_carbon() -> void:
	var lamp: Dictionary = _v.get("lamp", {})
	side.add_child(_row_label(Game.t("pz.sec01.lamp_around")))
	var azs: Array = lamp.get("az", [])
	var row: Array = []
	for a in azs:
		var az := str(a)
		row.append(_btn(str(AZ_ARROW.get(az, az)), str(input["az"]) == az, func() -> void: set_lamp(az, str(input["h"])), 64))
		if row.size() == 4:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))
	side.add_child(_row_label(Game.t("pz.sec01.lamp_height")))
	var hs: Array = []
	for hh in lamp.get("h", []):
		var h := str(hh)
		hs.append(_btn(Game.t("pz.sec01." + h), str(input["h"]) == h, func() -> void: set_lamp(str(input["az"]), h), 0))
	side.add_child(_row(hs))


func _draw_carbon() -> void:
	var sheet := Rect2(Vector2(90, 70), Vector2(minf(board.size.x - 180, 560), minf(board.size.y - 140, 420)))
	board.draw_rect(sheet, CARBON)
	var now := Zone8Puzzles.sec01_readable(_v, str(input["az"]), str(input["h"]))
	# the strokes of every part, faint; the parts that read under this lamp — clear
	var tr := func(k: String) -> String: return Game.t(k)
	var a_text: String = tr.call("doc.sec.carbon.a")
	var y := _lines_col(sheet.position + Vector2(20, 40), a_text, now.has("A"), sheet.size.x - 40)
	var note_txt: String = tr.call("doc.sec.carbon.a_note")
	if str(_v.get("note_orient", "")) == "across":
		board.draw_set_transform(sheet.position + Vector2(sheet.size.x - 30, sheet.size.y - 20), -PI / 2.0, Vector2.ONE)
		board.draw_string(_font, Vector2.ZERO, note_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, TXT - 6, _ink(now.has("note")))
		board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_lines_col(Vector2(sheet.position.x + 20, y + 4), note_txt, now.has("note"), sheet.size.x - 40)
	var texts := Zone8Puzzles._strs(_v.get("texts", []))
	if texts.has("B") or texts.has("B_faint"):
		board.draw_set_transform(sheet.position + Vector2(sheet.size.x * 0.55, 30), PI / 2.0, Vector2.ONE)
		var b_lines: Array = (str(tr.call("doc.sec.carbon.b")) + "\n" + str(tr.call("doc.sec.carbon.b_note"))).split("\n")
		for i in b_lines.size():
			board.draw_string(_font, Vector2(0, -i * 30), str(b_lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, TXT - 8,
				_ink(now.has("B")) if texts.has("B") else Color(1, 1, 1, 0.05))
		board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if texts.has("C"):
		board.draw_set_transform(sheet.position + Vector2(30, sheet.size.y - 30), -PI / 4.0, Vector2.ONE)
		board.draw_string(_font, Vector2.ZERO, str(tr.call("doc.sec.carbon.c")).split("\n")[0], HORIZONTAL_ALIGNMENT_LEFT,
			-1, TXT - 10, _ink(now.has("C")))
		board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the lamp: round the sheet; the lower, the closer to the edge
	var ang := deg_to_rad(float(AZ_ANGLE.get(str(input["az"]), 0.0)))
	var dist := {"high": 0.25, "mid": 0.45, "low": 0.62}.get(str(input["h"]), 0.4) as float
	var lc := sheet.get_center() + Vector2(cos(ang), sin(ang)) * sheet.size * dist
	board.draw_circle(lc, 26, UiKit.LAMP)
	board.draw_arc(lc, 30, 0, TAU, 24, BRASS_DARK, 3.0)


func _ink(clear: bool) -> Color:
	return Color(0.92, 0.9, 0.82) if clear else Color(1, 1, 1, 0.06)


func _lines_col(pos: Vector2, text: String, clear: bool, w: float) -> float:
	var y := pos.y
	for ln in text.split("\n"):
		board.draw_string(_font, Vector2(pos.x, y), ln, HORIZONTAL_ALIGNMENT_LEFT, w, TXT - 8, _ink(clear))
		y += 32.0
	return y


# ============================================================ SEC-02 «Сейф Феликса» (6.3)

## Decision 73 (rule 29 / C.4): the calendar and the memo beside the rings — easy: at once (found); normal: after
## «Приложить из блокнота» (the picker offers the matching ones first); hard: after a pick among everything found (a
## wrong pick — «Не то»). The attachment is a state flag attached.PZ-SEC-02.<DOC> (kept in the save).
const SEC02_SOURCES := ["DOC-SEC-CALENDAR", "DOC-SEC-DIARY"]


func sec02_shown(id: String) -> bool:
	if not Zone2PuzzleScreen.owns(id):
		return false
	return level() == "easy" or Game.state.has("attached.%s.%s" % [pz, id])


func sec02_attach_offered() -> bool:
	if level() == "easy":
		return false
	for id in SEC02_SOURCES:
		if not sec02_shown(id):
			return not sec02_candidates().is_empty()
	return false


## Normal: the found sources of the safe not yet attached; hard: everything found, mixed (rule 29).
func sec02_candidates() -> Array:
	var out: Array = []
	if level() == "normal":
		for id in SEC02_SOURCES:
			if Zone2PuzzleScreen.owns(id) and not sec02_shown(id):
				out.append(id)
		return out
	for id in Game.state.documents:
		out.append(id)
	for id in Game.state.snapshots:
		out.append(id)
	for id in Game.state.clues:
		out.append(id)
	out.sort()
	return out


## The player puts `id` beside the safe: true when it is one of its sources (hard: a wrong one — «Не то»).
func sec02_attach(id: String) -> bool:
	if id in SEC02_SOURCES and Zone2PuzzleScreen.owns(id):
		Game.state.set_flag("attached.%s.%s" % [pz, id])
		_refresh()
		return true
	show_card("", Game.t("pz.tray.wrong"), UiKit.LAMP)
	return false


func _sec02_picker() -> void:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.97)
	sb.border_color = UiKit.BRASS
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 14; sb.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", sb)
	panel.anchor_left = 0.2; panel.anchor_right = 0.8; panel.anchor_top = 0.0; panel.anchor_bottom = 1.0
	panel.offset_top = 12; panel.offset_bottom = -24 - UiKit.BIG_TAP - 12
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	v.add_child(UiKit.label(Game.t("pz.attach"), UiKit.FONT_UI, UiKit.LAMP))
	var sc := TouchScroll.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	sc.add_child(list)
	for id in sec02_candidates():
		var bt := UiKit.button(Zone2PuzzleScreen.source_name(str(id)), 600, false)
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bt.custom_minimum_size.y = UiKit.TAP
		bt.pressed.connect(func() -> void:
			sec02_attach(str(id))
			panel.queue_free())
		list.add_child(bt)
	var close := UiKit.button(Game.t("btn.back"), 300, false)
	close.pressed.connect(panel.queue_free)
	v.add_child(close)
	add_child(panel)


func _side_safe_rings() -> void:
	if sec02_attach_offered():
		side.add_child(_btn(Game.t("pz.attach"), false, _sec02_picker))
	var r: Array = input["rings"]
	for i in r.size():
		var idx: int = i
		side.add_child(_row([_row_label("%d." % (i + 1)), _row_label(str(int(r[i])), TXT, UiKit.LAMP),
			_btn("▲", false, func() -> void: _ring_step(idx, 1), 72),
			_btn("▼", false, func() -> void: _ring_step(idx, -1), 72),
			_btn("+10", false, func() -> void: _ring_step(idx, 10), 84),
			_btn("−10", false, func() -> void: _ring_step(idx, -10), 84)]))


func _ring_step(i: int, d: int) -> void:
	input["rings"][i] = posmod(int(input["rings"][i]) - 1 + d, 31) + 1
	_save_progress()


func _draw_safe_rings() -> void:
	var w := board.size.x - 20
	var h := 0.0
	if sec02_shown("DOC-SEC-CALENDAR"):
		h = Zone8Snaps.calendar(board, Game.data, level(), Rect2(Vector2(10, 10), Vector2(w * 0.62, 0)))
	elif level() == "normal":                            # the empty dashed cell: something is missing (rule 29)
		_dashed(Rect2(Vector2(10, 10), Vector2(w * 0.62, board.size.y * 0.5)))
		h = board.size.y * 0.5
	var x2 := 10 + w * 0.65
	var y := _lines(Vector2(x2, 40), Game.t("doc.sec.schedule.title"), TXT - 6, UiKit.LAMP, board.size.x)
	for wd in _v.get("schedule", []):
		y = _lines(Vector2(x2, y), Game.t("doc.sec.schedule." + str(wd)), TXT - 10, UiKit.IVORY, board.size.x)
	if sec02_shown("DOC-SEC-DIARY"):
		_lines(Vector2(10, h + 40), Game.t("doc.sec.diary.memo"), TXT - 6, Zone8Snaps.VIOLET.lightened(0.4))
	elif level() == "normal":
		_dashed(Rect2(Vector2(10, h + 24), Vector2(w * 0.62, 90)))


func _dashed(r: Rect2) -> void:
	var dash := 14.0
	for sd in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end],
			[r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
		var a: Vector2 = sd[0]
		var e: Vector2 = sd[1]
		var n := int(a.distance_to(e) / dash)
		for k in range(0, n, 2):
			board.draw_line(a.lerp(e, float(k) / n), a.lerp(e, float(k + 1) / n), UiKit.BRASS, 2.0)
	board.draw_string(ThemeDB.fallback_font, r.get_center() - Vector2(8, -10), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UiKit.BRASS)


# ============================================================ MUS-01 «Фонограф без ручки» (6.5)

func apply_item(item: String) -> void:
	if mode != "phonograph":
		super.apply_item(item)
		return
	if _done or locked() or bool(input.get("crank", false)):
		return
	if item == str(_v.get("item", "IT-PHONO-CRANK")):
		input["crank"] = true                          # the crank in its socket (item_gate); it is used up on solving
		_say("DLG-MUS-012")
		if level() == "easy":
			_say_more("DLG-MUS-015")                   # easy: Clara reads the year off the label (6.5)
		_save_progress()
		_refresh()
	else:
		lock_pause(3.0)                                # item_gate: a wrong thing — a pause of 3 s, no mistake


func _side_phonograph() -> void:
	if not bool(input.get("crank", false)):
		_side_items()
		return
	var unit := Game.t("mus.scale.rps" if str(_v.get("unit", "rpm")) == "rps" else "mus.scale.rpm")
	var row: Array = []
	for x in _v.get("scale", []):
		var val := float(x)
		row.append(_btn(Zone8.num(x), absf(float(input["pos"]) - val) < 0.001, func() -> void:
			input["pos"] = val
			input["needle"] = 0
			_save_progress(), 0))
		if row.size() == 4:
			side.add_child(_row(row))
			row = []
	if not row.is_empty():
		side.add_child(_row(row))
	side.add_child(_row_label(unit, TXT - 4, UiKit.FOG))


func _draw_phonograph() -> void:
	board.draw_rect(Rect2(Vector2(40, 200), Vector2(360, 160)), WOOD8)               # the cabinet
	board.draw_circle(Vector2(220, 150), 90, BRASS)                                   # the horn's mouth
	board.draw_circle(Vector2(220, 150), 40, BRASS_DARK)
	if bool(input.get("crank", false)):
		board.draw_line(Vector2(400, 280), Vector2(460, 250), BRASS, 10.0)
		board.draw_circle(Vector2(460, 250), 12, BRASS)
	# the box of this cylinder with its speed mark (easy — the number; normal / hard — with the unit)
	var box := Rect2(Vector2(480, 60), Vector2(220, 110))
	board.draw_rect(box, Color(0.72, 0.62, 0.45))
	var m: String = Game.t("mus.box_mark" if level() == "easy" else "mus.box_mark.unit")
	_txt(box.position + Vector2(20, 70), m, TXT, UiKit.INK)
	# the label on the end of the cylinder: four little dials of Tarn's cipher (1901)
	var fc: Dictionary = _v.get("first_cylinder", {})
	var lab: Array = fc.get("label", [])
	for i in lab.size():
		Zone8Snaps.ring(board, Vector2(500 + i * 64, 240), 26, "digits" if level() == "easy" else "blank_thick",
			int(lab[i]), 0, UiKit.INK, Color(0.85, 0.8, 0.7))
	# easy: after a wrong speed the needle shows which way
	if level() == "easy" and int(input.get("needle", 0)) != 0:
		_txt(Vector2(480, 340), "◀" if int(input["needle"]) < 0 else "▶", TXT + 10, UiKit.MAPLE)


# ============================================================ MUS-02 «Валик года рождения» (6.6)

func _side_cylinder_year() -> void:
	var r: Array = input["rings"]
	for i in r.size():
		var idx: int = i
		side.add_child(_row([_row_label("%d." % (i + 1)),
			_btn("▲", false, func() -> void:
				input["rings"][idx] = posmod(int(input["rings"][idx]), 12) + 1
				_save_progress(), 96),
			_btn("▼", false, func() -> void:
				input["rings"][idx] = posmod(int(input["rings"][idx]) - 2, 12) + 1
				_save_progress(), 96)]))


func _draw_cylinder_year() -> void:
	var style := {"digits": "digits", "marks_3_6_9_12": "marks_3_6_9_12", "blank_thick": "blank_thick"}.get(
		str(_v.get("rings", "digits")), "digits") as String
	var r: Array = input["rings"]
	var rad := minf(90.0, (board.size.x - 60) / 8.0)
	for i in r.size():
		Zone8Snaps.ring(board, Vector2(40 + rad + i * (rad * 2 + 16), 40 + rad), rad, style, int(r[i]), 0, UiKit.INK, BRASS)
	var y := 40 + rad * 2 + 40
	y = _lines(Vector2(20, y), Game.t("doc.mus.plate"), TXT - 6, UiKit.IVORY)
	if level() == "easy":                       # the legend windows by 10 / 11 / 12 (the hall clock's legend)
		_lines(Vector2(20, y + 10), "10 → 0    11 → =    12 → ■", TXT - 8, UiKit.FOG)


# ============================================================ MUS-03 «Пианола и шкатулки» (6.7)

func _phrase_len() -> int:
	var a := Zone8Puzzles.mus03_answer(_v)
	return Array(a[0]).size() if not a.is_empty() else 3


## A hammer key: the note goes into the cut place the roll waits at; a full phrase is set into the roll.
func play_note(n: String) -> void:
	if _done or locked():
		return
	var gaps := Zone8Puzzles.mus03_gaps(_v)
	if Array(input["filled"]).size() >= gaps.size():
		return
	input["cur"].append(n)
	if Array(input["cur"]).size() >= _phrase_len():
		var gi: int = Array(input["filled"]).size()
		input["filled"].append(Array(input["cur"]).duplicate())
		input["cur"] = []
		if str(_v.get("check", "whole")) == "per_gap":
			# easy: the roll checks each cut place at once — a wrong phrase is wiped, no pause (6.7)
			var want: Array = Zone8Puzzles.mus03_answer(_v)[gi]
			if Array(input["filled"][gi]) != want:
				input["filled"].pop_back()
				fb_params = {"n": gi + 1}
				wrong("wrong_phrase")
			elif Array(input["filled"]).size() == gaps.size():
				_save_progress()
				check()
				return
	_save_progress()


func _side_pianola() -> void:
	var keys: Array = []
	for n in Zone8Puzzles.NOTES:
		var note := str(n)
		var b := _btn("", false, func() -> void: play_note(note), 96)
		b.custom_minimum_size = Vector2(96, 88)
		var ic := Control.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		ic.draw.connect(func() -> void: Zone8Snaps.note(ic, ic.size * 0.5, 22, note))
		b.add_child(ic)
		keys.append(b)
	side.add_child(_row(keys))
	side.add_child(_btn(Game.t("pz.mus03.reset"), false, func() -> void:
		input["filled"] = []
		input["cur"] = []
		_save_progress(), 0))


func _draw_pianola() -> void:
	var song := Zone8Puzzles.mus03_song(_v)
	var gaps := Zone8Puzzles.mus03_gaps(_v)
	var filled: Array = input["filled"]
	var plen := _phrase_len()
	var cell := minf(56.0, (board.size.y - 60) / maxf(song.size(), 1) - 10)
	var y := 20.0
	board.draw_rect(Rect2(Vector2(10, 10), Vector2(plen * (cell + 8) + 80, song.size() * (cell + 10) + 20)), Color(0.85, 0.8, 0.68))
	for i in song.size():
		_txt(Vector2(20, y + cell * 0.7), "%d" % (i + 1), TXT - 8, UiKit.INK)
		var gi := gaps.find(i + 1)
		var ph: Array = song[i] if gi < 0 else (filled[gi] if gi < filled.size() else (input["cur"] if gi == filled.size() else []))
		if gi >= 0:
			board.draw_rect(Rect2(Vector2(60, y), Vector2(plen * (cell + 8), cell)),
				Color(0.2, 0.15, 0.1, 0.9) if gi != filled.size() else Color(0.45, 0.3, 0.12, 0.95))
		for k in ph.size():
			Zone8Snaps.note(board, Vector2(60 + k * (cell + 8) + cell * 0.5, y + cell * 0.5), cell * 0.36, str(ph[k]))
		y += cell + 10
