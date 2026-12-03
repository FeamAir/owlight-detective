class_name ClockLockScreen
extends PuzzleScreen
## T19 key box (PZ-GATE-03, test-set GATE-03 + spec 5.5): oak box with a glass door, brass dial 1–12
## without minute marks, two hands (the minute hand ends in a little owl), tag "For the guest off the train".
## Drag a hand round the dial (snaps to snap_minutes: Л 10, Н 5, С 1) or use the −/+ buttons; the latch
## checks the time. A wrong time: the latch does not give, the hands stay. Reactions by level (4.4).
## v1.4 (spec 5.5 п. 8, 14.9 п. 9): the ticket (TicketView, drawn by code from values ticket.<level>) lies left of
## the dial, so the data and the lock are seen together; a tap on it opens it on the whole screen.

var t := 0                      # dial time, minutes 0…719 (0 = 12:00, where the hands start)
var _dial: Control
var _drag_hand := ""            # "hour" | "minute" | ""
var _shake := 0.0
var _open := 0.0                # door animation 0…1 after solving
var _readout: Label
var ticket: TicketView
var _tex := {}                  # textures kept alive while drawn (a freed texture renders white)


func _build() -> void:
	var saved: Variant = Game.state.puzzle_progress.get(pz, {}).get("t")
	t = ClockLockLogic.snap(int(saved), _v) if saved != null else 0
	add_child(UiKit.dim_layer(0.88))
	_dial = Control.new()
	UiKit.full_rect(_dial)
	_dial.mouse_filter = Control.MOUSE_FILTER_STOP
	_dial.draw.connect(_draw_box)
	_dial.gui_input.connect(_dial_input)
	add_child(_dial)
	# −/+ for hour and minutes (fine control and accessibility; dragging works as well)
	var col := VBoxContainer.new()
	col.anchor_left = 1.0; col.anchor_right = 1.0
	col.offset_left = -330; col.offset_right = -20; col.offset_top = 150
	col.add_theme_constant_override("separation", 14)
	add_child(col)
	_readout = UiKit.label("", UiKit.FONT_TITLE, UiKit.LAMP)
	_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_readout)
	for row in [["hour", 60], ["minute", ClockLockLogic.snap_step(_v)]]:
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		var minus := UiKit.button("−", UiKit.TAP)
		minus.pressed.connect(_step.bind(-int(row[1])))
		h.add_child(minus)
		var l := UiKit.label(Game.t("pz.gate03." + str(row[0])), UiKit.FONT_UI, UiKit.IVORY)
		l.custom_minimum_size.x = 100
		l.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(l)
		var plus := UiKit.button("+", UiKit.TAP)
		plus.pressed.connect(_step.bind(int(row[1])))
		h.add_child(plus)
		col.add_child(h)
	if true:                         # the ticket is given at the start (intro) on every level
		ticket = TicketView.new().setup(level())
		ticket.anchor_top = 0.0; ticket.anchor_bottom = 0.0
		ticket.offset_left = 8; ticket.offset_right = 712; ticket.offset_top = 120; ticket.offset_bottom = 120 + 320
		ticket.tapped.connect(func() -> void: add_child(TicketView.full_view(level())))
		add_child(ticket)
	var latch := add_action_button(Game.t("pz.gate03.latch"), 320)
	latch.pressed.connect(_check)
	_update_readout()


func _ready() -> void:
	super._ready()
	show_card("", Game.t("pz.gate03.hint_drag"), UiKit.FOG)


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = {"t": t}


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		_dial.queue_redraw()
	if _done and _open < 1.0:
		_open = minf(1.0, _open + delta * 1.5)
		_dial.queue_redraw()


func _centre() -> Vector2:
	var vs := get_viewport_rect().size
	return Vector2(vs.x - 600.0, vs.y * 0.44)       # right of the ticket (v1.4)


func _radius() -> float:
	return get_viewport_rect().size.y * 0.27


func set_time(minutes: int) -> void:
	var was := t
	t = ClockLockLogic.snap(minutes, _v)
	if t != was:
		Audio.play("clock_step")
	_update_readout()
	_dial.queue_redraw()


func _step(d: int) -> void:
	if _done:
		return
	set_time(t + d)


func _update_readout() -> void:
	_readout.text = ClockLockLogic.fmt(t)


func _dial_input(ev: InputEvent) -> void:
	if _done:
		return
	var pos: Vector2
	if ev is InputEventScreenTouch:
		pos = ev.position
		if ev.pressed:
			var d := pos.distance_to(_centre())
			if d > _radius() * 1.1:
				return
			_drag_hand = "hour" if d < _radius() * 0.5 else "minute"
			_drag_to(pos)
		else:
			_drag_hand = ""
		accept_event()
	elif ev is InputEventScreenDrag and _drag_hand != "":
		_drag_to(ev.position)
		accept_event()


func _drag_to(pos: Vector2) -> void:
	var v := pos - _centre()
	if v.length() < 8.0:
		return
	var ang := atan2(v.x, -v.y)        # 0 at 12 o'clock, clockwise
	if _drag_hand == "minute":
		set_time(ClockLockLogic.drag_minute(t, ang, _v))
	else:
		set_time(ClockLockLogic.drag_hour(t, ang))


func _check() -> void:
	if _done:
		return
	if ClockLockLogic.is_correct(t, _v):
		finish("pz.solved")
		return
	wrong(ClockLockLogic.classify(t, _v))
	_shake = 0.4
	# v2.0-C.2 (slice-01-spec 16.2): normal / hard — the hands go back to the start, a pause
	if AntiBrute.wrong_resets_input(Game.data, level()):
		set_time(0)
	lock_pause()


func _draw_box() -> void:
	var c := _centre()
	var r := _radius()
	var sx := sin(_shake * 60.0) * 10.0 * (_shake / 0.4)
	c.x += sx
	var font := ThemeDB.fallback_font
	# round 5: a real oak box (assets/puzzles/box_oak), enamel dial in a brass bezel (clock_dial), paper tags
	var box := Rect2(c - Vector2(r * 1.35, r * 1.12), Vector2(r * 2.7, r * 2.2))
	for k in 4:                                                     # soft drop shadow on the wall
		_dial.draw_rect(box.grow(4.0 + k * 6.0), Color(0, 0, 0, 0.16))
	_wood(box, Color(1, 1, 1))
	var door := box.grow(-r * 0.1)
	_bevel(box, door, 0.16, 0.45)
	_wood(door, Color(0.5, 0.46, 0.42))                             # the back of the box, in shadow
	for k in 6:                                                     # inner shadow under the top and left edges
		var w := 3.0 + k * 4.0
		_dial.draw_rect(Rect2(door.position, Vector2(door.size.x, w)), Color(0, 0, 0, 0.09))
		_dial.draw_rect(Rect2(door.position, Vector2(w, door.size.y)), Color(0, 0, 0, 0.07))
	# behind the glass: hooks, faded empty tags, the key "Study"
	for i in 5:
		var hx := door.position.x + door.size.x * (0.14 + 0.18 * i)
		var hy := door.position.y + door.size.y * 0.12
		if i != 2:
			var et := Rect2(Vector2(hx - 13, hy + 10), Vector2(26, 36))
			_dial.draw_rect(et.grow(1.5), Color(0, 0, 0, 0.25))
			_paper(et, Color(0.55, 0.5, 0.42))
			_dial.draw_line(Vector2(hx, hy), et.position + Vector2(13, 0), Color(0.6, 0.55, 0.45, 0.7), 1.5)
		_brass_dot(Vector2(hx, hy), 6.0)
	var key_p := Vector2(door.get_center().x, door.position.y + door.size.y * 0.12)
	var steel := Color(0.62, 0.5, 0.3)
	_dial.draw_line(key_p + Vector2(3, 3), key_p + Vector2(3, 73), Color(0, 0, 0, 0.4), 6.0)
	_dial.draw_line(key_p, key_p + Vector2(0, 70), steel.darkened(0.25), 6.0)
	_dial.draw_line(key_p + Vector2(-1.5, 0), key_p + Vector2(-1.5, 70), steel.lightened(0.25), 1.5)
	_dial.draw_rect(Rect2(key_p + Vector2(0, 56), Vector2(12, 6)), steel.darkened(0.25))
	_dial.draw_rect(Rect2(key_p + Vector2(0, 64), Vector2(9, 5)), steel.darkened(0.25))
	_dial.draw_arc(key_p + Vector2(0, 12), 10, 0, TAU, 24, steel.darkened(0.25), 5.0)
	_dial.draw_arc(key_p + Vector2(-1, 11), 11, PI * 0.9, PI * 1.6, 8, steel.lightened(0.3), 1.5)
	var kt := Game.t("pz.gate03.key_tag")
	var kfs := 18
	var tag_w := font.get_string_size(kt, HORIZONTAL_ALIGNMENT_LEFT, -1, kfs).x + 16
	var krect := Rect2(key_p + Vector2(12, 40), Vector2(tag_w, 30))
	_dial.draw_rect(krect.grow(1.5), Color(0, 0, 0, 0.3))
	_paper(krect, Color(0.95, 0.92, 0.85))
	_dial.draw_string(font, krect.position + Vector2(8, 22), kt, HORIZONTAL_ALIGNMENT_LEFT, -1, kfs, INK_PEN)
	# glass door (swings open after solving): a faint sheen and two diagonal reflections, brass frame
	var glass := door
	glass.size.x *= (1.0 - _open * 0.85)
	_dial.draw_rect(glass, Color(0.75, 0.85, 0.9, 0.07))
	var gp := glass.position
	var gs := glass.size
	_dial.draw_colored_polygon(PackedVector2Array([gp + Vector2(gs.x * 0.55, 0), gp + Vector2(gs.x * 0.75, 0),
			gp + Vector2(gs.x * 0.35, gs.y), gp + Vector2(gs.x * 0.15, gs.y)]), Color(1, 1, 1, 0.045))
	_dial.draw_colored_polygon(PackedVector2Array([gp + Vector2(gs.x * 0.8, 0), gp + Vector2(gs.x * 0.85, 0),
			gp + Vector2(gs.x * 0.45, gs.y), gp + Vector2(gs.x * 0.4, gs.y)]), Color(1, 1, 1, 0.05))
	_dial.draw_rect(glass, Color(0.36, 0.27, 0.13), false, 5.0)
	_dial.draw_rect(glass.grow(-1.5), Color(0.78, 0.62, 0.34, 0.8), false, 1.5)
	# the dial: white enamel in a brass bezel, ink numbers 1–12, no minute marks
	if _open < 0.5:
		var rb := r * 0.88                                          # outer edge of the bezel
		for k in 4:
			_dial.draw_circle(c + Vector2(4, 6), rb + 2.0 + k * 4.0, Color(0, 0, 0, 0.12))
		var dt := _t("puzzles", "clock_dial")
		if dt != null:
			_dial.draw_texture_rect(dt, Rect2(c - Vector2(rb, rb) * 1.0, Vector2(rb, rb) * 2.0), false)
		else:
			_dial.draw_circle(c, rb, UiKit.BRASS.darkened(0.1))
			_dial.draw_circle(c, rb * 0.9, UiKit.IVORY)
		var nfs := int(r * 0.14)
		for h in range(1, 13):
			var a := TAU * h / 12.0
			var p := c + Vector2(sin(a), -cos(a)) * r * 0.6
			_dial.draw_string(font, p + Vector2(-30, nfs * 0.36), str(h), HORIZONTAL_ALIGNMENT_CENTER, 60, nfs, INK_PEN)
		_draw_hand(c, ClockLockLogic.hour_angle(t), r * 0.36, 12.0, false)
		_draw_hand(c, ClockLockLogic.minute_angle(t), r * 0.60, 7.0, true)
		_brass_dot(c, 11.0)
		# latch under the dial
		var lr := Rect2(c + Vector2(-22, r * 0.89), Vector2(44, 16 + (0 if not _done else 6)))
		_dial.draw_rect(lr.grow(2.0), Color(0, 0, 0, 0.35))
		_dial.draw_rect(lr, Color(0.55, 0.42, 0.2))
		_dial.draw_rect(Rect2(lr.position, Vector2(lr.size.x, 4)), Color(0.85, 0.7, 0.4))
		_dial.draw_rect(Rect2(lr.position + Vector2(0, lr.size.y - 4), Vector2(lr.size.x, 4)), Color(0.3, 0.22, 0.1))
	# tag "For the guest off the train" tied to the handle: aged paper, a string, handwriting in ink
	var tag := Rect2(box.position + Vector2(r * 0.12, box.size.y - r * 0.5), Vector2(r * 0.86, r * 0.42))
	var knot := tag.position + Vector2(tag.size.x * 0.5, -r * 0.18)
	_dial.draw_line(knot, tag.position + Vector2(tag.size.x * 0.5, 8), Color(0.75, 0.68, 0.55), 2.0)
	_brass_dot(knot, 4.0)
	_dial.draw_set_transform(tag.get_center(), -0.04, Vector2.ONE)
	var lt := Rect2(-tag.size * 0.5, tag.size)
	_dial.draw_rect(Rect2(lt.position + Vector2(4, 5), lt.size), Color(0, 0, 0, 0.35))
	_paper(lt, Color(0.97, 0.94, 0.86))
	_dial.draw_circle(Vector2(0, lt.position.y + 8), 4.0, Color(0.25, 0.2, 0.15))
	var txt := Game.t("pz.gate03.tag")
	var tw := lt.size.x - 16
	var tfs := UiKit.fit_font_size(txt, tw, lt.size.y - 18, 22, 13, font)
	var th := UiKit.text_height(txt, tw, tfs, font) / 1.08
	_dial.draw_multiline_string(font, Vector2(lt.position.x + 8, 8 + (lt.size.y - 8 - th) * 0.5 + lt.position.y + tfs * 0.95),
			txt, HORIZONTAL_ALIGNMENT_CENTER, tw, tfs, -1, INK_PEN)
	_dial.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


const INK_PEN := Color(0.13, 0.11, 0.1)


func _t(kind: String, n: String) -> Texture2D:
	if not _tex.has(n):
		_tex[n] = Game.data.texture(kind, n)
	return _tex[n]


func _wood(r: Rect2, mod: Color) -> void:
	var tex := _t("puzzles", "box_oak")
	if tex == null:
		_dial.draw_rect(r, UiKit.WALNUT * mod)
		return
	var ts := tex.get_size()
	var src := Rect2(Vector2(fmod(r.position.x, ts.x - r.size.x * 0.8), fmod(r.position.y * 0.5, ts.y * 0.3)),
			Vector2(minf(r.size.x * 0.8, ts.x), minf(r.size.y * 0.8, ts.y * 0.7)))
	_dial.draw_texture_rect_region(tex, r, src, mod)


func _paper(r: Rect2, mod: Color) -> void:
	var tex := _t("items", "ticket_paper")
	if tex == null:
		_dial.draw_rect(r, UiKit.IVORY * mod)
		return
	var ts := tex.get_size()
	var src := Rect2(Vector2(ts.x * 0.3, ts.y * 0.3), Vector2(minf(r.size.x * 1.5, ts.x * 0.5), minf(r.size.y * 1.5, ts.y * 0.5)))
	_dial.draw_texture_rect_region(tex, r, src, mod)


## Frame bevel between the outer box edge and the door opening: light on top/left, dark on bottom/right.
func _bevel(outer: Rect2, inner: Rect2, lit: float, dark: float) -> void:
	var o0 := outer.position
	var o1 := outer.end
	var i0 := inner.position
	var i1 := inner.end
	_dial.draw_colored_polygon(PackedVector2Array([o0, Vector2(o1.x, o0.y), Vector2(i1.x, i0.y), i0]), Color(1, 0.9, 0.75, lit))
	_dial.draw_colored_polygon(PackedVector2Array([o0, i0, Vector2(i0.x, i1.y), Vector2(o0.x, o1.y)]), Color(1, 0.9, 0.75, lit * 0.5))
	_dial.draw_colored_polygon(PackedVector2Array([Vector2(o0.x, o1.y), Vector2(i0.x, i1.y), i1, o1]), Color(0, 0, 0, dark))
	_dial.draw_colored_polygon(PackedVector2Array([Vector2(o1.x, o0.y), o1, i1, Vector2(i1.x, i0.y)]), Color(0, 0, 0, dark * 0.6))
	_dial.draw_rect(outer, Color(0, 0, 0, 0.6), false, 2.0)
	_dial.draw_rect(inner, Color(0, 0, 0, 0.5), false, 2.0)


func _brass_dot(p: Vector2, rad: float) -> void:
	_dial.draw_circle(p + Vector2(1.5, 2), rad, Color(0, 0, 0, 0.4))
	_dial.draw_circle(p, rad, Color(0.5, 0.38, 0.17))
	_dial.draw_circle(p + Vector2(-rad * 0.2, -rad * 0.2), rad * 0.7, Color(0.78, 0.62, 0.32))
	_dial.draw_circle(p + Vector2(-rad * 0.35, -rad * 0.35), rad * 0.25, Color(1, 0.92, 0.7, 0.8))


func _draw_hand(c: Vector2, ang: float, length: float, width: float, owl: bool) -> void:
	# blued steel hands with a thin highlight and a shadow on the enamel
	var dir := Vector2(sin(ang), -cos(ang))
	var nrm := Vector2(-dir.y, dir.x)
	var blue := Color(0.09, 0.11, 0.17)
	var tip := c + dir * length
	for pass_i in 2:
		var off := Vector2(3, 4) if pass_i == 0 else Vector2.ZERO
		var col := Color(0, 0, 0, 0.28) if pass_i == 0 else blue
		var tail := c - dir * 18.0 + off
		var t2 := tip + off
		_dial.draw_colored_polygon(PackedVector2Array([tail + nrm * width * 0.5, t2 + nrm * width * 0.25,
				t2 - nrm * width * 0.25, tail - nrm * width * 0.5]), col)
		if owl:
			SignDraw.draw(_dial, "owl", t2, 20, col, col)
		else:
			_dial.draw_circle(t2, width * 0.9, col)
	_dial.draw_line(c + nrm * width * 0.2, tip + nrm * width * 0.1, Color(0.45, 0.55, 0.75, 0.55), 1.5)
	if owl:
		SignDraw.draw(_dial, "owl", tip, 20, blue, Color(0.8, 0.66, 0.36))
