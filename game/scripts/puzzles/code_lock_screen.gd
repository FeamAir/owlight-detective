class_name CodeLockScreen
extends PuzzleScreen
## T01 code lock (PZ-GATE-01) on data (дизайн 5.3 T01, 3.12): brass plate, engraving "pillars with bowls"
## (one per drum), N drums 0–9 (swipe up/down or tap the upper/lower half), handle checks the code.
## Reactions by level: easy — what is wrong; normal — "Wrong" + line; hard — only "Wrong".

var _digits: Array = []
var _drums: Array = []
var _plate: Control
var _drag_start := {}
var _shake := 0.0
var _handle: Button


func _build() -> void:
	var n := CodeLockLogic.code_length(_v)
	var saved: Variant = Game.state.puzzle_progress.get(pz, {}).get("drums")
	_digits = saved if typeof(saved) == TYPE_ARRAY and saved.size() == n else []
	if _digits.is_empty():
		for i in n:
			_digits.append(0)
	add_child(UiKit.dim_layer(0.85))
	_plate = Control.new()
	_plate.anchor_left = 0.5; _plate.anchor_right = 0.5; _plate.anchor_top = 0.5; _plate.anchor_bottom = 0.5
	var w := 180.0 * n + 160.0
	_plate.offset_left = -w / 2; _plate.offset_right = w / 2; _plate.offset_top = -330; _plate.offset_bottom = 110
	_plate.draw.connect(_draw_plate)
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_plate)
	for i in n:
		var d := Control.new()
		d.custom_minimum_size = Vector2(140, 220)
		d.position = Vector2(80 + i * 180 + 20, 170)
		d.size = Vector2(140, 220)
		d.mouse_filter = Control.MOUSE_FILTER_STOP
		d.gui_input.connect(_drum_input.bind(i))
		d.draw.connect(_draw_drum.bind(d, i))
		_plate.add_child(d)
		_drums.append(d)
	_handle = add_action_button(Game.t("pz.handle"), 320)
	_handle.pressed.connect(_check)


func _ready() -> void:
	super._ready()
	tutorial_once("UI-TUT-05")
	add_reset_button()                  # v2.0-C.5 (slice-01-spec 16.2)


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = {"drums": _digits}


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		_plate.position.x = (get_rect().size.x - _plate.size.x) * 0.5 + sin(_shake * 60.0) * 14.0 * (_shake / 0.4)


func _drum_input(ev: InputEvent, i: int) -> void:
	if _done:
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_drag_start[i] = ev.position
		elif _drag_start.has(i):
			var dy: float = ev.position.y - _drag_start[i].y
			if absf(dy) > 30.0:
				_turn(i, -1 if dy > 0 else 1)     # swipe up → next digit
			else:
				_turn(i, 1 if ev.position.y < 110 else -1)
			_drag_start.erase(i)
		accept_event()


func _turn(i: int, step: int) -> void:
	if locked():
		return
	_digits[i] = (int(_digits[i]) + step + 10) % 10
	refresh_reset()
	Audio.play("lock_drum")
	(_drums[i] as Control).queue_redraw()


func _answer() -> String:
	var s := ""
	for d in _digits:
		s += str(int(d))
	return s


func _check() -> void:
	if _done:
		return
	var ans := _answer()
	if CodeLockLogic.is_correct(ans, _v):
		_plate.queue_redraw()
		finish("pz.solved")
		return
	var rule := CodeLockLogic.classify(ans, _v, Game.data.values("IT-OWL", level()).get("owl_base_signs", []), Game.data)
	wrong(rule)
	_shake = 0.4
	# v2.0-C.2 (slice-01-spec 16.2): normal / hard — the drums fall back to 0 and the lock stays shut for a while
	if AntiBrute.wrong_resets_input(Game.data, level()):
		_reset_stage()
	lock_pause()


func _stage_dirty() -> bool:
	for d in _digits:
		if int(d) != 0:
			return true
	return false


func _reset_snapshot() -> Variant:
	return _digits.duplicate()


func _reset_restore(snap: Variant) -> void:
	_digits = Array(snap)
	for d in _drums:
		(d as Control).queue_redraw()


func _reset_stage() -> void:
	for i in _digits.size():
		_digits[i] = 0
	for d in _drums:
		(d as Control).queue_redraw()
	refresh_reset()


func _draw_plate() -> void:
	var r := Rect2(Vector2.ZERO, _plate.size)
	_plate.draw_rect(r, UiKit.BRASS.darkened(0.15))
	_plate.draw_rect(r, UiKit.INK, false, 6.0)
	_plate.draw_rect(r.grow(-14), UiKit.LAMP.darkened(0.25), false, 2.0)
	# engraving (slice-01-spec 5.1, values `engraving`): a little pillar with a medallion and a bowl on top over each
	# drum. signs (easy) — the pillar's own sign in its medallion, as on the gate; blank_medallions (normal, hard) —
	# the gate in profile (low, high, high, low pillar), the medallions empty: «put the sign from the gate here».
	var n := _digits.size()
	var signs := str(_v.get("engraving", "blank_medallions")) == "signs"
	var pillars: Array = _v.get("pillars", [])
	var profile := [0.8, 1.0, 1.0, 0.8] if n == 4 and not signs else []
	for i in n:
		var x := 80.0 + i * 180.0 + 90.0
		var hh := 96.0 * (float(profile[i]) if i < profile.size() else 1.0)
		var base := 158.0
		var top := base - hh
		_engrave_line(Vector2(x - 22, top), Vector2(x - 22, base))
		_engrave_line(Vector2(x + 22, top), Vector2(x + 22, base))
		_engrave_line(Vector2(x - 28, top), Vector2(x + 28, top))          # the cap
		_engrave_line(Vector2(x - 30, base), Vector2(x + 30, base))        # the plinth
		# the bowl on the cap
		_engrave_arc(Vector2(x, top - 18), 24.0, 0.0, PI)
		_engrave_line(Vector2(x - 24, top - 18), Vector2(x + 24, top - 18))
		# the medallion
		var mc := Vector2(x, top + 30)
		_engrave_arc(mc, 16.0, 0.0, TAU)
		if signs:
			var sign_id: String = str(pillars[i]) if i < pillars.size() else "lantern"
			SignDraw.glyph(_plate, sign_id, mc, 21.0, UiKit.INK, UiKit.BRASS.darkened(0.15))
	if _done:
		_plate.draw_rect(Rect2(Vector2(r.size.x - 70, r.size.y * 0.5 - 20), Vector2(50, 40)), UiKit.INK)


## A line cut into the brass: the dark groove and its lit lower lip.
func _engrave_line(a: Vector2, b: Vector2) -> void:
	_plate.draw_line(a + Vector2(1.2, 1.6), b + Vector2(1.2, 1.6), UiKit.BRASS.lightened(0.3), 3.0, true)
	_plate.draw_line(a, b, UiKit.INK, 3.0, true)


func _engrave_arc(c: Vector2, r: float, a0: float, a1: float) -> void:
	_plate.draw_arc(c + Vector2(1.2, 1.6), r, a0, a1, 24, UiKit.BRASS.lightened(0.3), 3.0, true)
	_plate.draw_arc(c, r, a0, a1, 24, UiKit.INK, 3.0, true)


func _draw_drum(d: Control, i: int) -> void:
	var r := Rect2(Vector2.ZERO, d.size)
	d.draw_rect(r, UiKit.IVORY)
	d.draw_rect(r, UiKit.INK, false, 4.0)
	var font := ThemeDB.fallback_font
	var v := int(_digits[i])
	d.draw_string(font, Vector2(0, 50), str((v + 1) % 10), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 36, Color(UiKit.INK, 0.35))
	d.draw_string(font, Vector2(0, 138), str(v), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 84, UiKit.INK)
	d.draw_string(font, Vector2(0, 205), str((v + 9) % 10), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 36, Color(UiKit.INK, 0.35))
	d.draw_line(Vector2(0, 72), Vector2(r.size.x, 72), Color(UiKit.INK, 0.4), 2.0)
	d.draw_line(Vector2(0, 156), Vector2(r.size.x, 156), Color(UiKit.INK, 0.4), 2.0)
