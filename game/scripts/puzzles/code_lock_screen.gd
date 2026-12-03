class_name CodeLockScreen
extends PuzzleScreen
## T01 code lock (PZ-GATE-01) on data (дизайн 5.3 T01, 3.12): brass plate, engraving "pillars with bowls"
## (one per drum), N drums 0–9 (swipe up/down or tap the upper/lower half), handle checks the code.
## Round 5 (QA r4 №3): the plate is a photo of old brass (assets/puzzles/lock_brass) with a bevelled edge and four
## screws; the engraving is cut into it by the relief shader (ReliefLayer — easy: the painted carved signs); the
## drums are brass cylinders turning in dark windows, their digits cut and filled with black enamel.
## Reactions by level: easy — what is wrong; normal — "Wrong" + line; hard — only "Wrong".

var _digits: Array = []
var _drums: Array = []
var _plate: Control
var _drag_start := {}
var _shake := 0.0
var _handle: Button
var _rel: ReliefLayer
var _brass: Texture2D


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
	_brass = Game.data.texture("puzzles", "lock_brass")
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
	_rel = ReliefLayer.add_to(_plate)          # the engraving, cut into the plate over everything drawn on it
	_rel.draw.connect(_draw_engraving)
	_plate.draw.connect(_rel.queue_redraw)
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
	# the plate's shadow on the gate post, the brass, a bevel (lit top-left, dark bottom-right)
	_plate.draw_rect(Rect2(r.position + Vector2(12, 16), r.size), Color(0, 0, 0, 0.5))
	if _brass:
		var ts := _brass.get_size()
		_plate.draw_texture_rect_region(_brass, r, Rect2(Vector2.ZERO, Vector2(ts.x, minf(ts.y, ts.x * r.size.y / r.size.x))))
	else:
		_plate.draw_rect(r, UiKit.BRASS.darkened(0.15))
	var b := 10.0
	_plate.draw_colored_polygon(PackedVector2Array([r.position, Vector2(r.end.x, 0), Vector2(r.end.x - b, b), Vector2(b, b)]), Color(1, 0.95, 0.8, 0.22))
	_plate.draw_colored_polygon(PackedVector2Array([r.position, Vector2(b, b), Vector2(b, r.end.y - b), Vector2(0, r.end.y)]), Color(1, 0.95, 0.8, 0.14))
	_plate.draw_colored_polygon(PackedVector2Array([Vector2(0, r.end.y), Vector2(b, r.end.y - b), Vector2(r.end.x - b, r.end.y - b), r.end]), Color(0, 0, 0, 0.35))
	_plate.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x, 0), r.end, Vector2(r.end.x - b, r.end.y - b), Vector2(r.end.x - b, b)]), Color(0, 0, 0, 0.28))
	for cp in [Vector2(30, 30), Vector2(r.end.x - 30, 30), Vector2(30, r.end.y - 30), r.end - Vector2(30, 30)]:
		_screw(cp)
	# the drum windows: dark slots the cylinders turn in
	for i in _digits.size():
		var w := Rect2(Vector2(80 + i * 180 + 14, 162), Vector2(152, 236))
		_plate.draw_rect(w.grow(3), Color(1, 0.95, 0.8, 0.18))
		_plate.draw_rect(w, Color(0.06, 0.05, 0.04))
	if _done:
		_plate.draw_rect(Rect2(Vector2(r.size.x - 70, r.size.y * 0.5 - 20), Vector2(50, 40)), Color(0.06, 0.05, 0.04))


func _screw(c: Vector2) -> void:
	_plate.draw_circle(c + Vector2(1.5, 2), 11, Color(0, 0, 0, 0.45))
	_plate.draw_circle(c, 11, Color(0.55, 0.46, 0.3))
	_plate.draw_circle(c - Vector2(2, 2), 8, Color(0.72, 0.62, 0.42))
	_plate.draw_line(c + Vector2(-8, 3), c + Vector2(8, -3), Color(0.18, 0.14, 0.1), 3.0)


## The engraving (slice-01-spec 5.1, values `engraving`): a little pillar with a medallion and a bowl on top over each
## drum, cut into the brass. signs (easy) — the pillar's own sign in its medallion, as on the gate; blank_medallions
## (normal, hard) — the gate in profile (low, high, high, low pillar), the medallions empty: «put the sign from the
## gate here».
func _draw_engraving() -> void:
	var n := _digits.size()
	var signs := str(_v.get("engraving", "blank_medallions")) == "signs"
	var pillars: Array = _v.get("pillars", [])
	var profile := [0.8, 1.0, 1.0, 0.8] if n == 4 and not signs else []
	for i in n:
		var x := 80.0 + i * 180.0 + 90.0
		var hh := 96.0 * (float(profile[i]) if i < profile.size() else 1.0)
		var base := 150.0
		var top := base - hh
		_engrave_line(Vector2(x - 22, top), Vector2(x - 22, base))
		_engrave_line(Vector2(x + 22, top), Vector2(x + 22, base))
		_engrave_line(Vector2(x - 28, top), Vector2(x + 28, top))          # the cap
		_engrave_line(Vector2(x - 30, base), Vector2(x + 30, base))        # the plinth
		_engrave_arc(Vector2(x, top - 18), 24.0, 0.0, PI)                   # the bowl on the cap
		_engrave_line(Vector2(x - 24, top - 18), Vector2(x + 24, top - 18))
		var mc := Vector2(x, top + 30)
		_engrave_arc(mc, 16.0, 0.0, TAU)                                    # the medallion
		if signs:
			var sign_id: String = str(pillars[i]) if i < pillars.size() else "lantern"
			SignDraw.relief(_rel, sign_id, mc, 15.0, "prominent", false)


## A line cut into the brass (relief codes): the shadowed groove and its lit lower lip.
func _engrave_line(a: Vector2, b: Vector2) -> void:
	_rel.draw_line(a + Vector2(1.2, 1.6), b + Vector2(1.2, 1.6), SignDraw.light(1.55, 0.06), 3.0, true)
	_rel.draw_line(a, b, SignDraw.light(0.3), 3.0, true)


func _engrave_arc(c: Vector2, r: float, a0: float, a1: float) -> void:
	_rel.draw_arc(c + Vector2(1.2, 1.6), r, a0, a1, 24, SignDraw.light(1.55, 0.06), 3.0, true)
	_rel.draw_arc(c, r, a0, a1, 24, SignDraw.light(0.3), 3.0, true)


## A brass drum turning in its window: the cylinder lit across the middle, falling into shadow top and bottom; the
## digits cut and filled with black enamel — the set one large in the middle, its neighbours foreshortened on the curve.
func _draw_drum(d: Control, i: int) -> void:
	var r := Rect2(Vector2.ZERO, d.size)
	if _brass:
		var ts := _brass.get_size()
		d.draw_texture_rect_region(_brass, r, Rect2(Vector2(ts.x * (0.1 + 0.2 * i), ts.y * 0.2), r.size * 0.8), Color(1.08, 1.02, 0.92))
	else:
		d.draw_rect(r, UiKit.BRASS)
	# ribs of the cylinder between the digits, then the curve's shading
	for y in [72.0, 156.0]:
		d.draw_line(Vector2(0, y), Vector2(r.size.x, y), Color(0, 0, 0, 0.35), 3.0)
		d.draw_line(Vector2(0, y + 2), Vector2(r.size.x, y + 2), Color(1, 0.95, 0.8, 0.18), 1.0)
	var band := [[0.0, 0.8], [0.22, 0.35], [0.42, 0.0], [0.58, 0.0], [0.78, 0.35], [1.0, 0.85]]
	for k in band.size() - 1:
		var y0: float = band[k][0] * r.size.y
		var y1: float = band[k + 1][0] * r.size.y
		var c0 := Color(0.03, 0.02, 0.01, band[k][1])
		var c1 := Color(0.03, 0.02, 0.01, band[k + 1][1])
		d.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(r.size.x, y0), Vector2(r.size.x, y1), Vector2(0, y1)]), PackedColorArray([c0, c0, c1, c1]))
	d.draw_rect(Rect2(0, r.size.y * 0.43, r.size.x, 5), Color(1, 0.96, 0.82, 0.16))      # the highlight along the drum
	var v := int(_digits[i])
	_cut_digit(d, str((v + 1) % 10), Vector2(r.size.x * 0.5, 44), 40, 0.55, 0.55)
	_cut_digit(d, str(v), Vector2(r.size.x * 0.5, 140), 88, 1.0, 1.0)
	_cut_digit(d, str((v + 9) % 10), Vector2(r.size.x * 0.5, 200), 40, 0.55, 0.55)
	# the window's lip throws a shadow on the drum
	d.draw_rect(Rect2(0, 0, r.size.x, 10), Color(0, 0, 0, 0.5))
	d.draw_rect(Rect2(0, 0, 8, r.size.y), Color(0, 0, 0, 0.35))


## A digit cut into brass and filled with dark enamel: lit lower lip, the enamel; squashed by `sy` on the curve.
func _cut_digit(d: Control, txt: String, base: Vector2, fs: int, sy: float, alpha: float) -> void:
	var font := ThemeDB.fallback_font
	var w := 140.0
	d.draw_set_transform(Vector2(0, base.y), 0.0, Vector2(1.0, sy))
	d.draw_string(font, Vector2(base.x - w * 0.5 + 1.5, 2.0), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fs, Color(1, 0.94, 0.78, 0.45 * alpha))
	d.draw_string(font, Vector2(base.x - w * 0.5, 0.0), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fs, Color(0.07, 0.05, 0.04, 0.95 * alpha + 0.05))
	d.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
