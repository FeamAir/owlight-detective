class_name MirrorScreen
extends Zone2PuzzleScreen
## PZ-STUDY-03 (T06, class C) «Отпечаток на промокашке» (slice-02-spec 5.9): blue mirrored imprints on the blotter —
## the engine text doc.notary.* turned by a transform, so RU and EN work the same. The hand mirror is a lens
## (360×240, narrow on hard) moved by the finger (UI-TUT-18); inside it the text reads straight. Held over the fresher,
## darker key line for 1 s (hard: along all three parts of it; a blot covers «как условились») → CL-NOTARY-NOTE, the
## mirror is used up. The key line's rect comes from the layout of the language (spec 9 п. 9). Logic — MirrorLogic.

var pr: Dictionary = {}
var lens_pos := Vector2(-1000, -1000)
var _lens: Control
var _lines: Array = []              # [{key, label (mirrored), lens_label}]
var _blotter: Rect2


func _setup_puzzle() -> void:
	set_background("cu_study_blotter")
	set_title(Game.t("pz.study03.title"))
	pr = MirrorLogic.new_progress(_v)
	_blotter = Rect2(Vector2(360, 150), Vector2(1100, 440))
	_lens = Control.new()
	_lens.clip_contents = true
	_lens.size = MirrorLogic.lens_size(_v)
	_lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lens.position = lens_pos
	var paper := ColorRect.new()                  # the mirror shows the paper straight
	paper.color = Color(0.93, 0.95, 0.97)
	paper.size = _lens.size
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lens.add_child(paper)
	var strings: Dictionary = _v.get("strings", {})
	var y := _blotter.position.y + 50
	for k in _v.get("imprints", []):
		var key := str(strings.get(k, ""))
		var txt := Game.t(key)
		var fresh: bool = str(k) == str(_v.get("key", "notary"))
		if fresh:
			txt = _blotted(txt)
		var col := Color(0.12, 0.2, 0.55, 0.95) if fresh else Color(0.3, 0.4, 0.7, 0.45)
		var lb := UiKit.label(txt, UiKit.FONT_SUB, col)
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.size = Vector2(_blotter.size.x - 80, 0)
		lb.position = Vector2(_blotter.position.x + 40, y)
		lb.pivot_offset = Vector2((_blotter.size.x - 80) * 0.5, 0)
		lb.scale = Vector2(-1, 1)                        # the imprint reads backwards
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lb)
		var straight := UiKit.label(txt, UiKit.FONT_SUB, Color(0.1, 0.15, 0.4) if fresh else Color(0.3, 0.35, 0.55, 0.6))
		straight.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		straight.size = lb.size
		straight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lens.add_child(straight)
		_lines.append({"key": key, "fresh": fresh, "label": lb, "lens_label": straight, "y": y})
		# the next imprint starts below this one as laid out in this language (QA m4: RU wraps to 3 lines)
		y += UiKit.text_height(txt, _blotter.size.x - 80, UiKit.FONT_SUB) + 28
	add_child(_lens)


func _ready() -> void:
	super._ready()
	tutorial_once("UI-TUT-18")


## Hard: an ink blot covers «как условились» / "as agreed" in the key line — the same words in both languages (spec 5.9,
## data_build checks the words are in the line). The blot is part of the text layer, so it sits on the words exactly.
func _blotted(txt: String) -> String:
	var blot: Variant = _v.get("blot")
	if typeof(blot) != TYPE_DICTIONARY:
		return txt
	for words in ["как условились", "as agreed"]:
		if txt.contains(words):
			return txt.replace(words, "█".repeat(words.length()))
	return txt


## Rect of the key (fresh) line on the blotter, from the text layout of the language.
func key_rect() -> Rect2:
	for ln in _lines:
		if ln["fresh"]:
			var lb: Label = ln["label"]
			var h := maxf(UiKit.text_height(lb.text, lb.size.x, UiKit.FONT_SUB), float(UiKit.FONT_SUB) * 1.4)
			return Rect2(lb.position, Vector2(lb.size.x, h))
	return Rect2()


## Move the lens so that its centre is at `p` (tests call it directly).
func move_lens(p: Vector2) -> void:
	lens_pos = p - _lens.size * 0.5
	_lens.position = lens_pos
	for ln in _lines:
		var st: Label = ln["lens_label"]
		st.position = (ln["label"] as Label).position - lens_pos
	redraw()


## Holding the lens still for dt seconds (the screen calls it every frame; tests call it directly).
func hold(dt: float) -> void:
	if _done:
		return
	var lens := Rect2(lens_pos, _lens.size)
	if MirrorLogic.hold(_v, pr, lens, key_rect(), dt):
		Game.state.note_line("DLG-STUDY-006")
		finish()


func _process(delta: float) -> void:
	if lens_pos.x > -500:
		hold(delta)


func _board_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		move_lens(ev.position)
		accept_event()
	elif ev is InputEventScreenDrag:
		move_lens(ev.position)
		accept_event()


func _draw_board() -> void:
	board.draw_rect(_blotter, Color(0.86, 0.84, 0.8))
	board.draw_rect(_blotter, Color(0.35, 0.22, 0.12), false, 8.0)
	if lens_pos.x > -500:
		var lr := Rect2(lens_pos, _lens.size)
		board.draw_rect(lr.grow(6), UiKit.BRASS, false, 6.0)
		var segs := MirrorLogic.segments(_v, key_rect())
		for i in segs.size():
			if float(pr["segments"][i]) > 0.0:
				var sr: Rect2 = segs[i]
				board.draw_line(Vector2(sr.position.x, sr.end.y + 4), Vector2(sr.position.x + sr.size.x * minf(1.0, float(pr["segments"][i]) / maxf(0.01, float(_v.get("hold_s", 1.0)) / segs.size())), sr.end.y + 4), UiKit.LAMP, 4.0)
