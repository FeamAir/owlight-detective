class_name RingsScreen
extends Zone2PuzzleScreen
## PZ-DIN-01 (T05) «Буфет с кольцами» (slice-02-spec 5.6): the brass lock of three rings of 8 segments under the row of
## cups (the third place empty — Tarn's cup is in the study). The window on top shows one segment of each ring; motifs
## differ by FORM. A swipe along a ring (or a tap on its left / right half) turns it one segment with a click (UI-TUT-16;
## ring band ≥ 64 dp); the pins drag the driven ring (links). «Сброс» (pz.reset). On the left the snapshot of the cup
## border from the study (SNAP-STUDY-CUP, «Рядом» by level, v2.0-C.4). v2.0 5.6: the lock never opens by itself —
## the latch «Потянуть» checks; wrong → the rings back to the start (normal, hard) + a pause; easy — a flag drops at a
## ring that is right. «Сбросить» — the rings to the start. Logic — RingsLogic.

var pos: Array = [0, 0, 0]
var _drag_ring := -1
var _drag_ang := 0.0


func _setup_puzzle() -> void:
	set_background("cu_din_lock")
	set_title(Game.t("pz.din01.title"))
	var pr := progress({"pos": [0, 0, 0]})
	pos = pr["pos"]
	set_sources(Array(_v.get("sources", ["SNAP-STUDY-CUP"])))
	add_action_button(Game.t("pz.din01.pull"), 260).pressed.connect(pull)


func _ready() -> void:
	super._ready()
	add_reset_button()
	tutorial_once("UI-TUT-16")


## «Потянуть» (check: latch): the only check.
func pull() -> void:
	if _done or locked():
		return
	if not source_ready():
		show_card("", Game.t("pz.tray.missing"), UiKit.LAMP)
		return
	if RingsLogic.is_open(_v, pos):
		right_action()
		Audio.play("lock_open")
		finish()
		redraw()
		return
	Audio.play("lock_wrong")
	wrong("shelf_cup" if RingsLogic.shelf_cup(_v, pos) >= 0 else "other")
	if AntiBrute.wrong_resets_input(Game.data, level()):
		_reset_stage()
	lock_pause()
	redraw()


func _stage_dirty() -> bool:
	return pos != [0, 0, 0]


func _reset_snapshot() -> Variant:
	return pos.duplicate()


func _reset_restore(snap: Variant) -> void:
	pos = Array(snap)
	Game.state.puzzle_progress[pz] = {"pos": pos}
	redraw()


func _reset_stage() -> void:
	reset()


func centre() -> Vector2:
	return Vector2(board.size.x * 0.6, board.size.y * 0.57)


func ring_radius(i: int) -> Vector2:
	# [inner, outer] radius of ring i (0 outer); bands of 84 units (the spec's 64 dp would not fit three rings in
	# 720 — designer 11.3: the ring is turned by a swipe anywhere on its band, the band is the whole touch target)
	var outer := minf(board.size.y * 0.42, 300.0)
	var band := 84.0
	return Vector2(outer - band * (i + 1), outer - band * i)


## Turn a ring (tests call it directly). Opens by itself on the target; feedback by rule (spec 5.6).
func turn(ring: int, step: int) -> void:
	if _done:
		return
	if locked():
		return
	RingsLogic.turn(_v, pos, ring, step)
	Audio.play("lock_drum")
	Game.state.puzzle_progress[pz] = {"pos": pos}
	hide_card()
	refresh_reset()
	redraw()


func reset() -> void:
	if _done:
		return
	pos = [0, 0, 0]
	Game.state.puzzle_progress[pz] = {"pos": pos}
	hide_card()
	refresh_reset()
	redraw()


func ring_at(p: Vector2) -> int:
	var d := p.distance_to(centre())
	for i in 3:
		var rr := ring_radius(i)
		if d >= rr.x and d <= rr.y:
			return i
	return -1


func _board_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_drag_ring = ring_at(ev.position)
			_drag_ang = (ev.position - centre()).angle()
			if _drag_ring >= 0:
				accept_event()
		elif _drag_ring >= 0:
			var da := wrapf((ev.position - centre()).angle() - _drag_ang, -PI, PI)
			var ring := _drag_ring
			_drag_ring = -1
			if absf(da) < 0.08:
				turn(ring, 1 if ev.position.x >= centre().x else -1)       # a tap: right half forward, left back
			else:
				turn(ring, 1 if da > 0 else -1)
	elif ev is InputEventScreenDrag and _drag_ring >= 0:
		var da2 := wrapf((ev.position - centre()).angle() - _drag_ang, -PI, PI)
		if absf(da2) >= TAU / 8.0:
			turn(_drag_ring, 1 if da2 > 0 else -1)
			_drag_ang = (ev.position - centre()).angle()


func _draw_board() -> void:
	var c := centre()
	var n := RingsLogic.size(_v)
	# the row of cups on top (the third place empty)
	var cups: Array = _v.get("cups", [])
	for i in cups.size():
		# the row of the dresser on the left, under the snapshot: 2 rows of 3, the third place empty
		var cr := Rect2(Vector2(28 + (i % 3) * 100, 410 + (i / 3) * 92), Vector2(90, 80))
		if cups[i] == null:
			board.draw_rect(cr, Color(0, 0, 0, 0.35), false, 2.0)
			continue
		Zone2Draw.cup_border(board, Array(cups[i]), cr)
	for i in 3:
		var rr := ring_radius(i)
		var ring: Array = _v["rings"][RingsLogic.RINGS[i]]
		board.draw_arc(c, (rr.x + rr.y) * 0.5, 0, TAU, 64, Color(0.6, 0.45, 0.2), rr.y - rr.x)
		board.draw_arc(c, rr.y, 0, TAU, 64, UiKit.INK, 2.0)
		for k in n:
			# segment k sits at angle (k − pos) from the window at the top, clockwise
			var a := -PI / 2 + TAU * (k - int(pos[i])) / n
			var m := c + Vector2(cos(a), sin(a)) * (rr.x + rr.y) * 0.5
			var sz := (rr.y - rr.x) * 0.7
			Zone2Draw.motif(board, str(ring[k]), Rect2(m - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), Color(0.15, 0.1, 0.05))
		if bool(_v.get("flags", false)) and RingsLogic.ring_right(_v, pos, i):
			var f := c + Vector2(rr.y + 18, -rr.y * 0.15 - i * 30)
			board.draw_line(f, f + Vector2(0, 34), UiKit.INK, 3.0)
			board.draw_colored_polygon(PackedVector2Array([f, f + Vector2(26, 9), f + Vector2(0, 18)]), UiKit.MAPLE)
	# the window over the top of the rings
	var top := ring_radius(0).y
	board.draw_rect(Rect2(c + Vector2(-40, -top - 6), Vector2(80, top - ring_radius(2).x + 12)), Color(UiKit.LAMP, 0.9), false, 5.0)
	board.draw_circle(c, ring_radius(2).x - 6, Color(0.45, 0.32, 0.14))
	if _done:
		board.draw_string(ThemeDB.fallback_font, c + Vector2(-60, 8), Game.t("item.clock_key"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.LAMP)
