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
## The hall clock's legend (CL-HALL-DIAL): the windows by 10 / 11 / 12 — class A, no words.
const LEGEND := "10 → 0    11 → =    12 → ■"
const CARBON := Color(0.12, 0.12, 0.16)
const WOOD8 := Color(0.36, 0.25, 0.16)

var _pose_timer: Timer
var _ring_sel := 0                      # safe_rings: the ring the turns act on
var _pose_i := -1                       # midnight_card: the pose shown now (-1 — the wings folded)


## The painted close-up behind the board, dimmed (as zones 5–7, 9; QA zone 8 paint r1 С-6), with its layers: the
## patches of the state (the safe open, the crank, the cylinder, the drawer, the ring up) and the values of the level
## (ValueLayers8: the rings of the safe, the hammers of the pianola) — CloseupLayers over it.
const BG8 := {"midnight_card": "cu_midnight_reading", "carbon": "cu_sec_carbon", "safe_rings": "cu_sec_safe",
	"phonograph": "cu_mus_phono", "cylinder_year": "cu_mus_phono", "pianola": "cu_mus_pianola"}

var _layers: CloseupLayers


func _bg_name() -> String:
	return str(BG8.get(mode, ""))


func _build() -> void:
	super._build()
	var tex := Game.data.texture("cu", _bg_name()) if _bg_name() != "" else null
	for ch in get_children():
		if tex != null and ch is TextureRect and (ch as TextureRect).texture == tex:
			_layers = CloseupLayers.new().setup(_bg_name(), ch)
			add_child(_layers)
			move_child(_layers, ch.get_index() + 1)
			break


## The backdrop's layers (tests): null on a screen without a painted close-up.
func backdrop_layers() -> CloseupLayers:
	return _layers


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
			# «Повторить» at the top right of the board (QA r1 М-1: the line card at the bottom covered it)
			var rep := UiKit.button(Game.t("pz.study05.repeat"), 240, false)
			rep.anchor_left = 1.0; rep.anchor_right = 1.0
			rep.offset_left = -250; rep.offset_right = -10; rep.offset_top = 6; rep.offset_bottom = 6 + UiKit.TAP
			rep.pressed.connect(func() -> void:
				if not locked():
					replay())
			board.add_child(rep)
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
	if _layers:
		_layers.refresh()                # a step changed the state (the crank put in, the cylinder on, the safe open)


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
	_attach_button()
	var tray := _tray()
	# the sockets two to a row: five rows did not fit above the bottom bar on hard (QA r1 М-1)
	var sg := GridContainer.new()
	sg.columns = 2
	sg.add_theme_constant_override("h_separation", 10)
	sg.add_theme_constant_override("v_separation", 6)
	for i in input["sockets"].size():
		var idx: int = i
		var s: Variant = input["sockets"][i]
		var items: Array = [_row_label("%d." % (i + 1), TXT - 4)]
		if s == null:
			items.append(_row_label("—", TXT, UiKit.FOG))
		else:
			items.append(_sign_icon(str(tray[int(s[0])]), Vector2(52, 52)))
			items.append(_btn(str(ARROW[str(s[1])]), false, func() -> void: turn_insert(idx), 60))
			items.append(_btn("×", false, func() -> void:
				input["sockets"][idx] = null
				_save_progress(), 52))
		sg.add_child(_row(items))
	side.add_child(sg)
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
	var rad := clampf(board.size.y * 0.32, 110.0, 160.0)
	var c := Vector2(rad + 20, rad + 20)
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
	_study05_sources(Rect2(Vector2(c.x + rad + 30, 160), Vector2(board.size.x - c.x - rad - 40, c.y + rad - 150)))
	# the key plate's frame with its sockets
	var tray := _tray()
	var n: int = input["sockets"].size()
	var w := minf(110.0, (board.size.x - 40) / n)
	var y := c.y + rad + 30
	w = minf(w, board.size.y - y - 20)
	board.draw_rect(Rect2(Vector2(20, y - 10), Vector2(w * n + 20, w + 20)), BRASS_DARK)
	for i in n:
		var cc := Vector2(30 + w * i + w * 0.5, y + w * 0.5)
		board.draw_rect(Rect2(cc - Vector2(w, w) * 0.42, Vector2(w, w) * 0.84), Color(0.08, 0.07, 0.05))
		var s: Variant = input["sockets"][i]
		if s != null:
			_insert(cc, w * 0.38, str(tray[int(s[0])]), str(s[1]))


## Rule 29 (QA r1 В-3): the hall's legend (CL-HALL-DIAL) and the «Знаки» page (CL-SIGNS-1 / -2) beside the owl —
## easy at once, normal / hard once attached; normal: a dashed «?» where a source is missing.
func _study05_sources(r: Rect2) -> void:
	var y := r.position.y
	if src_shown("CL-HALL-DIAL"):
		_txt(Vector2(r.position.x, y + 24), LEGEND, TXT - 4, UiKit.IVORY)
	elif level() == "normal":
		_dashed(Rect2(r.position, Vector2(r.size.x, 40)))
	y += 60
	if src_shown("CL-SIGNS-1"):
		var signs: Array = []
		for sid in Game.data.ids("signs"):
			var nb := int(Game.data.sign_def(str(sid)).get("number", 0))
			# the «Знаки» page: 1–4 (tiles, CL-SIGNS-1), 5–7 (the plate, CL-SIGNS-2); 8 is not known before the nursery
			if (nb >= 1 and nb <= 4 and Zone2PuzzleScreen.owns("CL-SIGNS-1")) \
					or (nb >= 5 and nb <= 7 and Zone2PuzzleScreen.owns("CL-SIGNS-2")):
				signs.append([nb, str(sid)])
		signs.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
		var cw := minf(60.0, r.size.x / 7.0)         # one row of seven: clear of the key plate below
		for i in signs.size():
			var cc := Vector2(r.position.x + cw * i + cw * 0.5, y + 26)
			SignDraw.draw(board, str(signs[i][1]), cc, cw * 0.36, UiKit.INK, BRASS)
			_txt(cc + Vector2(-6, cw * 0.36 + 20), str(signs[i][0]), TXT - 6, UiKit.LAMP)
	elif level() == "normal":
		_dashed(Rect2(Vector2(r.position.x, y), Vector2(r.size.x, maxf(r.end.y - y, 60.0))))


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
		_str(Vector2.ZERO, note_txt, TXT - 6, now.has("note"))
		board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_lines_col(Vector2(sheet.position.x + 20, y + 4), note_txt, now.has("note"), sheet.size.x - 40)
	var texts := Zone8Puzzles._strs(_v.get("texts", []))
	if texts.has("B") or texts.has("B_faint"):
		board.draw_set_transform(sheet.position + Vector2(sheet.size.x * 0.55, 30), PI / 2.0, Vector2.ONE)
		var b_lines: Array = (str(tr.call("doc.sec.carbon.b")) + "\n" + str(tr.call("doc.sec.carbon.b_note"))).split("\n")
		for i in b_lines.size():
			_str(Vector2(0, -i * 30), str(b_lines[i]), TXT - 8, texts.has("B") and now.has("B"))
		board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if texts.has("C"):
		board.draw_set_transform(sheet.position + Vector2(30, sheet.size.y - 30), -PI / 4.0, Vector2.ONE)
		_str(Vector2.ZERO, str(tr.call("doc.sec.carbon.c")).split("\n")[0], TXT - 10, now.has("C"))
		board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the lamp: round the sheet; the lower, the closer to the edge
	var ang := deg_to_rad(float(AZ_ANGLE.get(str(input["az"]), 0.0)))
	var dist := {"high": 0.25, "mid": 0.45, "low": 0.62}.get(str(input["h"]), 0.4) as float
	var lc := sheet.get_center() + Vector2(cos(ang), sin(ang)) * sheet.size * dist
	if str(input["h"]) == "high":
		# spec 6.2 (QA r1 В-2): from above everything drowns in the glare of the carbon — a sheen over the whole sheet
		board.draw_rect(sheet, Color(1, 0.97, 0.88, 0.32))
		for k in 4:
			board.draw_circle(sheet.get_center(), sheet.size.y * (0.45 - k * 0.1), Color(1, 0.98, 0.9, 0.12))
	board.draw_circle(lc, 26, UiKit.LAMP)
	board.draw_arc(lc, 30, 0, TAU, 24, BRASS_DARK, 3.0)


func _ink(clear: bool) -> Color:
	return Color(0.92, 0.9, 0.82) if clear else Color(1, 1, 1, 0.06)


func _lines_col(pos: Vector2, text: String, clear: bool, w: float) -> float:
	var y := pos.y
	for ln in text.split("\n"):
		_str(Vector2(pos.x, y), ln, TXT - 8, clear, w)
		y += 32.0
	return y


## A line of the carbon: clear — the letters; not under this lamp — only the pressed strokes, one dash a word, so
## nothing can be read before the lamp finds the angle (QA zone8-blockout-r1 В-2).
func _str(pos: Vector2, ln: String, size: int, clear: bool, w: float = -1.0) -> void:
	if clear:
		board.draw_string(_font, pos, ln, HORIZONTAL_ALIGNMENT_LEFT, w, size, _ink(true))
		return
	var x := pos.x
	var gap := _font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	for word in ln.split(" ", false):
		var ww := _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if w > 0.0 and x + ww > pos.x + w:
			break
		board.draw_line(Vector2(x, pos.y - size * 0.3), Vector2(x + ww, pos.y - size * 0.3), Color(1, 1, 1, 0.07), 2.0)
		x += ww + gap


# ============================================================ SEC-02 «Сейф Феликса» (6.3)

## Rule 29 / C.4 (decision 73; QA zone8-blockout-r1 В-3): the sources beside a puzzle — easy: at once (found);
## normal: after «Приложить из блокнота» (the picker offers the matching ones); hard: after a pick among everything
## found (a wrong pick — «Не то»). A source is a group of notebook entries, any of which serves (the «Знаки» page —
## either half). The attachment is a state flag attached.<PZ>.<ID> (kept in the save).
##   SEC-02 — the calendar and the memo; STUDY-05 — the hall's legend and the «Знаки» page; MUS-02 — the showcase plate
##   and the snapshot of Tarn's portrait (the year).
const SOURCES8 := {
	"PZ-SEC-02": [["DOC-SEC-CALENDAR"], ["DOC-SEC-DIARY"]],
	"PZ-STUDY-05": [["CL-HALL-DIAL"], ["CL-SIGNS-1", "CL-SIGNS-2"]],
	"PZ-MUS-02": [["DOC-MUS-PLATE"], ["SNAP-GAL-TARN"]],
}
const SEC02_SOURCES := ["DOC-SEC-CALENDAR", "DOC-SEC-DIARY"]


## The source groups by puzzle (zone 9 overrides it with its own table).
func sources_table() -> Dictionary:
	return SOURCES8


## The sources of this puzzle: the first id of each group.
func src_keys() -> Array:
	return Array(sources_table().get(pz, [])).map(func(g: Array) -> String: return str(g[0]))


func _group(id: String) -> Array:
	for g in sources_table().get(pz, []):
		if Array(g).has(id):
			return g
	return []


## The source (any id of its group) lies beside the puzzle now.
func src_shown(id: String) -> bool:
	for m in _group(id):
		if Zone2PuzzleScreen.owns(str(m)) and (level() == "easy" or Game.state.has("attached.%s.%s" % [pz, m])):
			return true
	return false


func src_attach_offered() -> bool:
	# only what has been found can be put beside it (MUS-02 without the portrait's snapshot: «?» stays)
	if level() == "easy" or src_candidates().is_empty():
		return false
	for k in src_keys():
		if not src_shown(str(k)) and src_owned(str(k)) != "":
			return true
	return false


## The found id of the source's group ("" — nothing of it found yet).
func src_owned(key: String) -> String:
	for m in _group(key):
		if Zone2PuzzleScreen.owns(str(m)):
			return str(m)
	return ""


## Normal: the found sources not yet beside; hard: everything found, mixed (rule 29).
func src_candidates() -> Array:
	var out: Array = []
	if level() == "normal":
		for k in src_keys():
			if not src_shown(k):
				for m in _group(k):
					if Zone2PuzzleScreen.owns(str(m)):
						out.append(str(m))
		return out
	for id in Game.state.documents:
		out.append(id)
	for id in Game.state.snapshots:
		out.append(id)
	for id in Game.state.clues:
		out.append(id)
	out.sort()
	return out


## The player puts `id` beside the puzzle: true when it is one of its sources (hard: a wrong one — «Не то»).
func src_attach(id: String) -> bool:
	if not _group(id).is_empty() and Zone2PuzzleScreen.owns(id):
		Game.state.set_flag("attached.%s.%s" % [pz, id])
		hide_wrong_source_card()
		_refresh()
		return true
	show_card("", Game.t("pz.tray.wrong"), UiKit.LAMP)
	return false


# SEC-02 names (smoke_zone8, decision 73)
func sec02_shown(id: String) -> bool:
	return src_shown(id)


func sec02_attach_offered() -> bool:
	return src_attach_offered()


func sec02_candidates() -> Array:
	return src_candidates()


func sec02_attach(id: String) -> bool:
	return src_attach(id)


## «Приложить из блокнота» at the top of the right column when something can be put beside.
func _attach_button() -> void:
	if src_attach_offered():
		side.add_child(_btn(Game.t("pz.attach"), false, _src_picker))


func _src_picker() -> void:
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
	for id in src_candidates():
		var bt := UiKit.button(Zone2PuzzleScreen.source_name(str(id)), 600, false)
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bt.custom_minimum_size.y = UiKit.TAP
		bt.pressed.connect(func() -> void:
			src_attach(str(id))
			panel.queue_free())
		list.add_child(bt)
	var close := UiKit.button(Game.t("btn.back"), 300, false)
	close.pressed.connect(panel.queue_free)
	v.add_child(close)
	add_child(panel)


func _side_safe_rings() -> void:
	_attach_button()
	# the rings as one row of tabs (the day on each), one set of turns for the chosen ring: five rows of turns went
	#   under the bottom bar on normal / hard (QA r1 М-1)
	var r: Array = input["rings"]
	_ring_sel = clampi(_ring_sel, 0, r.size() - 1)
	var tabs: Array = []
	for i in r.size():
		var idx: int = i
		tabs.append(_btn("%d: %d" % [i + 1, int(r[i])], i == _ring_sel, func() -> void: _ring_sel = idx, 0))
	var turns: Array = [_btn("▲", false, func() -> void: _ring_step(_ring_sel, 1), 96),
		_btn("▼", false, func() -> void: _ring_step(_ring_sel, -1), 96),
		_btn("+10", false, func() -> void: _ring_step(_ring_sel, 10), 96),
		_btn("−10", false, func() -> void: _ring_step(_ring_sel, -10), 96)]
	for b: Button in tabs + turns:             # QA zone 8–9 paint r2: every button of the safe at least 96 × 96 px
		b.custom_minimum_size = Vector2(maxf(b.custom_minimum_size.x, UiKit.TAP), maxf(b.custom_minimum_size.y, UiKit.TAP))
	# EN pass r1: six ring tabs of 96 px do not fit one row of the column (they ran past the screen's edge) — the tabs
	# three to a row and the turns two to a row, side by side: two rows in all, the schedule still above the bottom row
	var block := HBoxContainer.new()
	block.add_theme_constant_override("separation", 12)
	var tg := GridContainer.new()
	tg.columns = 3
	tg.add_theme_constant_override("h_separation", 4)
	tg.add_theme_constant_override("v_separation", 6)
	for b: Button in tabs:
		tg.add_child(b)
	block.add_child(tg)
	var ug := GridContainer.new()
	ug.columns = 2
	ug.add_theme_constant_override("h_separation", 4)
	ug.add_theme_constant_override("v_separation", 6)
	for b: Button in turns:
		ug.add_child(b)
	block.add_child(ug)
	side.add_child(block)
	# the schedule on a dark card of its own, in this free column under the turns (QA zone 8–9 paint r2 Н-r2-2)
	var card := PanelContainer.new()
	card.name = "ScheduleCard"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.04, 0.03, 0.85)
	sb.border_color = UiKit.BRASS.darkened(0.3)
	sb.set_border_width_all(2)
	sb.content_margin_left = 12; sb.content_margin_right = 12; sb.content_margin_top = 4; sb.content_margin_bottom = 4
	card.add_theme_stylebox_override("panel", sb)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	card.add_child(col)
	# six rows on hard fit above the bottom row at 1600 × 720 without the column scrolling
	var rows: Array = [UiKit.label(Game.t("doc.sec.schedule.title"), TXT - 8, UiKit.LAMP)]
	for wd in _v.get("schedule", []):
		rows.append(UiKit.label(Game.t("doc.sec.schedule." + str(wd)), TXT - 10, UiKit.IVORY))
	for l: Label in rows:
		l.add_theme_constant_override("line_spacing", -4)
		col.add_child(l)
	side.add_child(card)
	_schedule_card = card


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
	# QA zone 8–9 paint r2 Н-r2-2: the schedule is in the side column (_side_safe_rings) — on the board its five or six
	#   rows ran straight over the rings of the painted safe behind it
	if sec02_shown("DOC-SEC-DIARY"):
		var memo: Array = [[Game.t("doc.sec.diary.memo"), TXT - 6, Zone8Snaps.VIOLET.lightened(0.4)]]
		_backing(Vector2(10, h + 40), memo, 0.0)
		_lines(Vector2(10, h + 40), str(memo[0][0]), int(memo[0][1]), memo[0][2])
	elif level() == "normal":
		_dashed(Rect2(Vector2(10, h + 24), Vector2(w * 0.62, 90)))


## The dark card under a block of text lines on the board (rows: [text, size, colour], laid as _lines lays them from
## pos; width as _lines). Returns the card's rect (tests).
func _backing(pos: Vector2, rows: Array, width: float) -> Rect2:
	var w := maxf((width if width > 0.0 else board.size.x) - pos.x - 8.0, 100.0)
	var y := pos.y
	var wide := 0.0
	for row in rows:
		for ln in str(row[0]).split("\n"):
			var sz := _font.get_multiline_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, w, int(row[1]))
			wide = maxf(wide, minf(sz.x, w))
			y += maxf(sz.y, _font.get_height(int(row[1])) + 4.0) + 2.0
	var top := pos.y - _font.get_ascent(int(rows[0][1])) - 10.0
	var r := Rect2(Vector2(pos.x - 12.0, top), Vector2(wide + 24.0, y - top - _font.get_ascent(int(rows[-1][1])) + 6.0))
	board.draw_rect(r, Color(0.05, 0.04, 0.03, 0.82))
	board.draw_rect(r, UiKit.BRASS.darkened(0.3), false, 1.5)
	return r


var _schedule_card: Control             # safe_rings: the schedule's card in the side column


## The schedule's card in the board's coordinates (tests: clear of the rings); empty when not shown.
func schedule_rect() -> Rect2:
	if _schedule_card == null or not is_instance_valid(_schedule_card) or not _schedule_card.is_inside_tree():
		return Rect2()
	return Rect2(_schedule_card.global_position - board.global_position, _schedule_card.size)


## The painted safe's rings behind the board, in the board's coordinates (their covers, ValueLayers8.RINGS);
## an empty rect when the screen has no backdrop.
func safe_rings_rect() -> Rect2:
	if _layers == null or not is_instance_valid(_layers):
		return Rect2()
	var pic := _layers.pic_rect()
	if pic.size.x <= 0.0:
		return Rect2()
	var off := _layers.global_position - board.global_position
	var out := Rect2()
	for q: Vector3 in ValueLayers8.RINGS:
		var c := off + pic.position + Vector2(q.x, q.y) * pic.size
		var r := q.z * pic.size.y * 1.3
		var one := Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0)
		out = one if out.size.x == 0.0 else out.merge(one)
	return out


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
	# the dials ~2× larger (QA r1 М-3: 27 px on 1600 × 720 — the hands hard to tell on a phone)
	var lr := clampf((board.size.x - 500.0) / maxf(lab.size(), 1) * 0.42, 26.0, 48.0)
	for i in lab.size():
		Zone8Snaps.ring(board, Vector2(500 + lr + i * (lr * 2 + 12), 200 + lr), lr, "digits" if level() == "easy" else "blank_thick",
			int(lab[i]), 0, UiKit.INK, Color(0.85, 0.8, 0.7))
	# easy: after a wrong speed the needle shows which way
	if level() == "easy" and int(input.get("needle", 0)) != 0:
		_txt(Vector2(480, 230 + lr * 2), "◀" if int(input["needle"]) < 0 else "▶", TXT + 10, UiKit.MAPLE)


# ============================================================ MUS-02 «Валик года рождения» (6.6)

func _side_cylinder_year() -> void:
	_attach_button()
	var r: Array = input["rings"]
	var g := GridContainer.new()                # two rings to a row: Clara's thought stays above the bottom bar (М-1)
	g.columns = 2
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 6)
	for i in r.size():
		var idx: int = i
		g.add_child(_row([_row_label("%d." % (i + 1)),
			_btn("▲", false, func() -> void:
				input["rings"][idx] = posmod(int(input["rings"][idx]), 12) + 1
				_save_progress(), 96),
			_btn("▼", false, func() -> void:
				input["rings"][idx] = posmod(int(input["rings"][idx]) - 2, 12) + 1
				_save_progress(), 96)]))
	side.add_child(g)


func _draw_cylinder_year() -> void:
	var style := {"digits": "digits", "marks_3_6_9_12": "marks_3_6_9_12", "blank_thick": "blank_thick"}.get(
		str(_v.get("rings", "digits")), "digits") as String
	var r: Array = input["rings"]
	var rad := minf(90.0, (board.size.x - 60) / 8.0)
	for i in r.size():
		Zone8Snaps.ring(board, Vector2(40 + rad + i * (rad * 2 + 16), 40 + rad), rad, style, int(r[i]), 0, UiKit.INK, BRASS)
	var y := 40 + rad * 2 + 30
	# rule 29 (QA r1 В-3): the showcase plate and the snapshot of Tarn's portrait (the year on the canvas) — easy at
	#   once, normal / hard once attached; a dashed «?» where a source is missing (easy without the snapshot too)
	var pw := board.size.x * 0.6
	if src_shown("DOC-MUS-PLATE"):
		var y2 := _lines(Vector2(20, y), Game.t("doc.mus.plate"), TXT - 6, UiKit.IVORY, pw)
		if level() == "easy":                   # the legend windows by 10 / 11 / 12 (the hall clock's legend)
			_lines(Vector2(20, y2 + 6), LEGEND, TXT - 8, UiKit.FOG, pw)
	elif level() == "normal":
		_dashed(Rect2(Vector2(20, y), Vector2(pw - 40, 100)))
	var sr := Rect2(Vector2(pw + 10, y - 26), Vector2(board.size.x - pw - 20, 130))
	if src_shown("SNAP-GAL-TARN"):
		board.draw_rect(sr, Color(0.85, 0.8, 0.68))
		board.draw_rect(sr, BRASS_DARK, false, 3.0)
		_lines(sr.position + Vector2(10, 26), Game.t("snap.gal_tarn"), TXT - 12, UiKit.INK, sr.end.x - 4)
		var yv: Variant = _v.get("veronica_year", "")
		_txt(sr.position + Vector2(10, sr.size.y - 14), str(int(yv)) if (yv is float or yv is int) else str(yv), TXT + 8, UiKit.INK)
	elif level() != "hard":
		_dashed(sr)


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
