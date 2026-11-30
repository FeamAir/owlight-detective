class_name ClockworkScreen
extends Zone2PuzzleScreen
## PZ-HALL-01 (T04, 2 stages) «Сердце часов» (slice-02-spec 5.10): the door of the case open to the left with Tarn's
## wordless scheme on its inside (the left third), the movement in the centre. Parts differ by silhouette.
##   Stage 1 (pz.hall01.stage1): the bob on its mark of the rod, the wheel and the anchor on their axles (a tap turns
##   the anchor), on hard the spring; the lever «Пустить» (UI-TUT-19/20).
##   Stage 2 (pz.hall01.stage2): the winding key into the holes at 4 and 8 (winding first), a swing of the pendulum,
##   the minute hand (with the owl) on 12.
## On normal and hard the reactions are the behaviour of the movement («Не идёт», «Тикает и останавливается», «Идут, но
## молчат», «Не бьют») — the same lines, not hints. Solved: 5 strikes, the melody LL-3 into «Коды и числа», the windows
## 10–12, the key, the card and the feather F1 fall out of the tray. Logic — ClockworkLogic.

var pr: Dictionary = {}


func _setup_puzzle() -> void:
	set_background("cu_hall_clock")
	set_title(Game.t("pz.hall01.title"))
	pr = progress(ClockworkLogic.new_progress(_v))
	_stage_ui()


func _ready() -> void:
	multi_stage = true
	super._ready()
	tutorial_once("UI-TUT-19")
	add_reset_button()


# v2.0-C.5: «Сбросить» — the current stage (the mounted parts / the wound holes and the hands), the done one stays
func _stage_dirty() -> bool:
	if int(pr["stage"]) == 1:
		return int(pr["bob"]) != 0 or pr["wheel"] != null or pr["anchor"] != null or pr["spring"] != null or pr.get("fork") != null
	return not Array(pr.get("wound", [])).is_empty() or bool(pr.get("pushed", false)) or bool(pr.get("minute12", false))


func _reset_snapshot() -> Variant:
	return pr.duplicate(true)


func _reset_restore(snap: Variant) -> void:
	for k in Dictionary(snap):
		pr[k] = snap[k]
	_stage_ui()
	redraw()


func _reset_stage() -> void:
	if int(pr["stage"]) == 1:
		var sl := ClockworkLogic.slots(_v, pr)     # only the current parts stage; a done one stays
		if sl.has("bob"):
			pr["bob"] = 0
		if sl.has("wheel"):
			pr["wheel"] = null
		if sl.has("anchor"):
			pr["anchor"] = null
			pr["dir"] = "up"
		if sl.has("spring"):
			pr["spring"] = null
		if sl.has("fork"):
			pr["fork"] = null
	else:
		pr["wound"] = []; pr["pushed"] = false; pr["minute12"] = false; pr["seq"] = []
	refresh_reset()
	redraw()


var _lever: Button


const STAGE_KEYS := {"mechanism": "pz.hall01.stage1", "suspension": "pz.hall01.stage_hang", "going": "pz.hall01.stage_train"}
var _release: Button


## The stages of this level (v2.0 5.10): easy / normal «Механизм», «Голос»; hard «Подвес», «Ход», «Голос».
func node_stages() -> Array:
	var by: Variant = node().get("stages_by_level", {}).get(level())
	return Array(by) if typeof(by) == TYPE_ARRAY else Array(node().get("stages", []))


func _stage_ui() -> void:
	if not pr.has("part"):                   # an old save: the parts stage counter
		pr["part"] = 0
		pr["seq"] = []
	if int(pr["stage"]) == 1:
		var st := ClockworkLogic.part_stage(_v, pr)
		set_title(Game.t("pz.hall01.title") + " · " + Game.t(str(STAGE_KEYS.get(st, "pz.hall01.stage1"))))
		if _lever == null:
			_lever = add_action_button(Game.t("pz.hall01.start"), 300)
			_lever.pressed.connect(start)
	else:
		set_title(Game.t("pz.hall01.title") + " · " + Game.t("pz.hall01.stage2"))
		if _lever:
			_lever.visible = false
		if ClockworkLogic.voice_strict(_v) and _release == null and not _done:
			# hard: the lever behind the dial — «отпустить стопор боя» (the back of the note, ③)
			_release = add_action_button(Game.t("pz.hall01.release"), 340)
			_release.pressed.connect(release)
	redraw()


# ------------------------------------------------------------ actions (tests call them directly)

func set_bob(mark: int) -> void:
	if _done or int(pr["stage"]) != 1:
		return
	pr["bob"] = mark
	redraw()


func set_wheel(id: Variant) -> void:
	if _done or int(pr["stage"]) != 1:
		return
	pr["wheel"] = str(id)
	redraw()


func set_fork(id: String) -> void:
	if _done or int(pr["stage"]) != 1:
		return
	pr["fork"] = id
	redraw()


func mount_anchor(id: String) -> void:
	if _done or int(pr["stage"]) != 1:
		return
	if str(pr["anchor"]) == id:
		pr["dir"] = "down" if str(pr["dir"]) == "up" else "up"      # a tap on the mounted anchor turns it
		tutorial_once("UI-TUT-20")
	else:
		pr["anchor"] = id
	redraw()


func set_spring(id: String) -> void:
	if _done or int(pr["stage"]) != 1:
		return
	pr["spring"] = id
	redraw()


func start() -> void:
	if _done or int(pr["stage"]) != 1 or locked():
		return
	var done_idx := int(pr.get("part", 0))
	var r := ClockworkLogic.start(_v, pr)
	if r["ok"]:
		right_action()
		Audio.play("clock_step")
		var ns := node_stages()
		stage_done(str(ns[mini(done_idx, ns.size() - 1)].get("logic_line", "")))
		_stage_ui()
	else:
		Audio.play("clock_wrong")
		wrong(r["rule"])
		if level() != "easy":
			# v2.0 5.10: the mechanism's behaviour + a pause; hard — the parts of the stage fall back into the tray
			if bool(_v.get("wrong_returns_parts", false)):
				_reset_stage()
			lock_pause()
	redraw()


func wind(hole: int) -> void:
	if _done or locked():
		return
	if ClockworkLogic.voice_strict(_v):
		# hard: the hole of the going train (the first) and of the strike (the second) — the order matters
		var hs := ClockworkLogic.holes(_v)
		if int(pr["stage"]) == 2 and hs.has(hole):
			if not pr["wound"].has(hole):
				pr["wound"].append(hole)
			ClockworkLogic.voice_action(_v, pr, ClockworkLogic.wind_action(_v, hole))
	else:
		ClockworkLogic.wind(_v, pr, hole)
	Audio.play("lock_drum")
	refresh_reset()
	redraw()


func push() -> void:
	if _done or locked():
		return
	if ClockworkLogic.voice_strict(_v):
		ClockworkLogic.voice_action(_v, pr, "push_pendulum")   # hard: not in the note's order — a decoy action
		redraw()
		return
	var r := ClockworkLogic.push(_v, pr)
	_after(r)


func set_hand(hand: String) -> void:
	if _done or locked():
		return
	if ClockworkLogic.voice_strict(_v):
		if hand == "minute":
			_after(ClockworkLogic.voice_action(_v, pr, "minute_to_12"))
		else:
			ClockworkLogic.voice_action(_v, pr, "hour_to_12")
			redraw()
		return
	var r := ClockworkLogic.set_hand(_v, pr, hand)
	_after(r)


## Hard «Голос», ③: release the strike stop behind the dial.
func release() -> void:
	if _done or locked() or int(pr["stage"]) != 2:
		return
	ClockworkLogic.voice_action(_v, pr, "release_strike_stop")
	Audio.play("clock_step")
	refresh_reset()
	redraw()


func _after(r: Dictionary) -> void:
	if r["done"]:
		var ns := node_stages()
		Game.state.note_line(str(ns[ns.size() - 1].get("logic_line", "")))
		Audio.play("clock_melody")
		finish()
	elif r["rule"] != "":
		Audio.play("clock_wrong")
		wrong(r["rule"])
		if level() != "easy":
			if ClockworkLogic.voice_strict(_v):
				_reset_stage()                  # hard: the order starts over
			lock_pause()
	else:
		hide_card()
	redraw()


# ------------------------------------------------------------ layout, input, drawing

func _scheme() -> Rect2:
	return Rect2(Vector2(30, 110), Vector2(board.size.x * 0.3, board.size.y * 0.72))


func _rod_top() -> Vector2:
	return Vector2(board.size.x * 0.56, board.size.y * 0.3)


func mark_pos(m: int) -> Vector2:
	var n := int(_v.get("bob_marks", 3))
	return _rod_top() + Vector2(0, 120 + (n - m) * 52)


func _tray_items() -> Array:
	var out: Array = []
	var sl := ClockworkLogic.slots(_v, pr)          # hard: only the parts of «Подвес» or of «Ход»
	if not sl.has("wheel"):
		return _tray_rest(sl)
	for w in _v.get("wheels", []):
		out.append({"kind": "wheel", "id": str(w)})
	out.append_array(_tray_rest(sl))
	return out


func _tray_rest(sl: Array) -> Array:
	var out: Array = []
	if sl.has("fork"):
		for f in _v.get("forks", []):
			out.append({"kind": "fork", "id": str(f)})
	if sl.has("anchor"):
		for a in _v.get("anchors", []):
			out.append({"kind": "anchor", "id": str(a)})
	if sl.has("spring"):
		for s in _v.get("springs", []):
			out.append({"kind": "spring", "id": str(s)})
	return out


func tray_rect(i: int) -> Rect2:
	# three columns: the hard tray holds 12 parts (v2.0 5.10: 8 extra)
	return Rect2(Vector2(board.size.x * 0.7 + (i % 3) * 118, 130 + (i / 3) * 112), Vector2(108, 104))


func dial_centre() -> Vector2:
	return Vector2(board.size.x * 0.56, board.size.y * 0.3)


func _board_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	var p: Vector2 = ev.position
	if int(pr["stage"]) == 1:
		for m in range(1, int(_v.get("bob_marks", 3)) + 1):
			if p.distance_to(mark_pos(m)) < 40:
				accept_event()
				set_bob(m)
				return
		var items := _tray_items()
		for i in items.size():
			if tray_rect(i).has_point(p):
				accept_event()
				match str(items[i]["kind"]):
					"wheel": set_wheel(str(items[i]["id"]))
					"fork": set_fork(str(items[i]["id"]))
					"anchor": mount_anchor(str(items[i]["id"]))
					"spring": set_spring(str(items[i]["id"]))
				return
		if pr["anchor"] != null and p.distance_to(_rod_top() + Vector2(0, 40)) < 60:
			accept_event()
			mount_anchor(str(pr["anchor"]))
	else:
		var c := dial_centre()
		for hole in ClockworkLogic.holes(_v):
			var a: float = -PI / 2 + TAU * hole / 12.0
			if p.distance_to(c + Vector2(cos(a), sin(a)) * 80) < 40:
				accept_event()
				wind(hole)
				return
		if p.distance_to(c + Vector2(0, -60)) < 46:
			accept_event()
			set_hand("minute")
			return
		if p.distance_to(c + Vector2(50, 20)) < 46:
			accept_event()
			set_hand("hour")
			return
		if p.y > c.y + 160 and absf(p.x - c.x) < 140:
			accept_event()
			push()


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	var sc := _scheme()
	board.draw_rect(sc, Color(0.36, 0.25, 0.15))
	board.draw_rect(sc.grow(-12), Color(0.86, 0.8, 0.66))
	# Tarn's scheme (no words): the mark of the bob, the spokes of the wheel, the anchor with its claws, the spring
	var at: Dictionary = _v.get("anchor_target", {})
	var y := sc.position.y + 50
	board.draw_line(Vector2(sc.position.x + 60, y), Vector2(sc.position.x + 60, y + 170), UiKit.INK, 3.0)
	var n := int(_v.get("bob_marks", 3))
	for m in range(1, n + 1):
		var yy := y + 30 + (n - m) * 30
		board.draw_line(Vector2(sc.position.x + 50, yy), Vector2(sc.position.x + 70, yy), UiKit.INK, 2.0)
		# hard: the bob's mark on the door is smudged by damp — the clock passport tells it (v2.0 5.10)
		if m == int(_v.get("bob_target", 1)) and not ("bob_target" in Array(_v.get("door_smudged", []))):
			board.draw_circle(Vector2(sc.position.x + 60, yy), 12, UiKit.INK)
	if "bob_target" in Array(_v.get("door_smudged", [])):
		board.draw_rect(Rect2(Vector2(sc.position.x + 40, y + 20), Vector2(44, n * 30 + 10)), Color(0.55, 0.5, 0.42, 0.85))
	if _v.get("wheel_target") != null:
		_wheel(Vector2(sc.position.x + 180, y + 60), 48, str(_v["wheel_target"]), UiKit.INK)
	if _v.get("fork_target") != null:
		_fork(Vector2(sc.position.x + 300, y + 40), str(_v["fork_target"]), UiKit.INK)
	_anchor(Vector2(sc.position.x + 180, y + 180), str(at.get("id", "claws")), str(at.get("dir", "down")), UiKit.INK)
	if _v.get("spring_target") != null:
		_spring(Vector2(sc.position.x + 300, y + 120), str(_v["spring_target"]), UiKit.INK)
	board.draw_string(font, Vector2(sc.position.x + 20, sc.end.y - 20), Game.t("pz.hall01.scheme"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiKit.WALNUT)
	var n_st := ClockworkLogic.stages(_v).size()
	var done_st := n_st if _done else (int(pr.get("part", 0)) if int(pr["stage"]) == 1 else n_st - 1)
	draw_stage_dots(board, Vector2(sc.end.x + 30, 104), done_st, n_st)
	if int(pr["stage"]) == 1:
		var top := _rod_top()
		board.draw_line(top, top + Vector2(0, 120 + n * 52), Color(0.7, 0.6, 0.35), 6.0)
		for m in range(1, n + 1):
			var mp := mark_pos(m)
			board.draw_line(mp - Vector2(18, 0), mp + Vector2(18, 0), UiKit.IVORY, 3.0)
			if int(pr["bob"]) == m:
				board.draw_circle(mp, 30, UiKit.BRASS)
		if pr["wheel"] != null:
			_wheel(top + Vector2(-110, 40), 50, str(pr["wheel"]), UiKit.BRASS)
		if pr.get("fork") != null:
			_fork(top + Vector2(0, 100), str(pr["fork"]), UiKit.BRASS)
		if pr["anchor"] != null:
			_anchor(top + Vector2(0, 40), str(pr["anchor"]), str(pr["dir"]), UiKit.BRASS)
		if pr["spring"] != null:
			_spring(top + Vector2(110, 40), str(pr["spring"]), UiKit.BRASS)
		var items := _tray_items()
		board.draw_string(font, Vector2(board.size.x * 0.72, 118), Game.t("pz.hall01.tray"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.LAMP)
		for i in items.size():
			var r := tray_rect(i)
			board.draw_rect(r, Color(0.2, 0.16, 0.12, 0.85))
			match str(items[i]["kind"]):
				"wheel": _wheel(r.get_center(), 44, str(items[i]["id"]), UiKit.BRASS)
				"fork": _fork(r.get_center(), str(items[i]["id"]), UiKit.BRASS)
				"anchor": _anchor(r.get_center(), str(items[i]["id"]), "down", UiKit.BRASS)
				"spring": _spring(r.get_center(), str(items[i]["id"]), UiKit.BRASS)
	else:
		var c := dial_centre()
		board.draw_circle(c, 110, UiKit.IVORY)
		board.draw_arc(c, 110, 0, TAU, 48, UiKit.INK, 4.0)
		for hole in ClockworkLogic.holes(_v):
			var a: float = -PI / 2 + TAU * hole / 12.0
			var hp := c + Vector2(cos(a), sin(a)) * 80
			board.draw_circle(hp, 14, UiKit.BRASS if pr["wound"].has(hole) else UiKit.INK)
		var minute_at_12 := bool(pr["minute12"])
		board.draw_line(c, c + (Vector2(0, -90) if minute_at_12 else Vector2(-55, 60)), UiKit.INK, 4.0)       # minute: 3:50
		SignDraw.draw(board, "owl", c + (Vector2(0, -60) if minute_at_12 else Vector2(-38, 40)), 12, UiKit.INK, UiKit.IVORY)
		board.draw_line(c, c + Vector2(50, 20), UiKit.INK, 7.0)                                                   # hour
		var sw := sin(Time.get_ticks_msec() / 400.0) * 0.3 if bool(pr["pushed"]) else 0.0
		var bob := c + Vector2(sin(sw) * 200, 130 + cos(sw) * 70)
		board.draw_line(c + Vector2(0, 130), bob, Color(0.7, 0.6, 0.35), 5.0)
		board.draw_circle(bob, 28, UiKit.BRASS)
		board.draw_string(font, c + Vector2(-140, 260), Game.t("pz.hall01.push"), HORIZONTAL_ALIGNMENT_CENTER, 280, 22, UiKit.LAMP)
	if _done:
		for i in 3:
			board.draw_string(font, dial_centre() + Vector2(-100 + i * 70, -140), ["○", "◠◡", "—"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UiKit.LAMP)


func _process(_d: float) -> void:
	if bool(pr.get("pushed", false)) and not _done:
		redraw()


func _wheel(c: Vector2, r: float, id: String, col: Color) -> void:
	board.draw_arc(c, r, 0, TAU, 32, col, 5.0)
	var n := ClockworkLogic.spokes(id)
	var curved := id.contains("curved")
	for k in n:
		var a := TAU * k / n
		if curved:
			board.draw_arc(c + Vector2(cos(a + 0.4), sin(a + 0.4)) * r * 0.5, r * 0.5, a + PI - 0.6, a + PI + 1.2, 10, col, 3.0)
		else:
			board.draw_line(c, c + Vector2(cos(a), sin(a)) * r, col, 3.0)


## The fork of the pendulum: two prongs; «pin» — a pin across them (the visible property, v2.0 5.10).
func _fork(c: Vector2, id: String, col: Color) -> void:
	board.draw_line(c + Vector2(0, -30), c, col, 5.0)
	board.draw_line(c, c + Vector2(-14, 26), col, 4.0)
	board.draw_line(c, c + Vector2(14, 26), col, 4.0)
	if id == "pin":
		board.draw_line(c + Vector2(-18, 16), c + Vector2(18, 16), col, 4.0)
		board.draw_circle(c + Vector2(0, 16), 4, col)


func _anchor(c: Vector2, id: String, dir: String, col: Color) -> void:
	var s := 1.0 if dir == "down" else -1.0
	var w := 60.0 if id.contains("wide") else (36.0 if id.contains("narrow") else 48.0)
	board.draw_line(c + Vector2(-w, 0), c + Vector2(w, 0), col, 6.0)
	if id.begins_with("claws"):
		board.draw_line(c + Vector2(-w, 0), c + Vector2(-w + 10, 26 * s), col, 5.0)
		board.draw_line(c + Vector2(w, 0), c + Vector2(w - 10, 26 * s), col, 5.0)
	board.draw_circle(c, 7, col)


func _spring(c: Vector2, id: String, col: Color) -> void:
	var turns := 5 if id == "long" else 3
	var pts := PackedVector2Array()
	for k in turns * 8 + 1:
		var t := k / 8.0
		pts.append(c + Vector2(sin(t * TAU) * 16, -turns * 10 + t * 20))
	board.draw_polyline(pts, col, 3.0)
