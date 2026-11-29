class_name Zone2PuzzleScreen
extends PuzzleScreen
## Common frame of the zone-2 puzzle screens (slice-02-spec 5.0): the question row at the top (the result and
## «Неверно…» appear there, the scene stays open), «источник рядом» — the snapshots this puzzle needs, on the left,
## enlarged by a tap (on easy / normal the needed one lies on top, on hard the player picks), stage dots on the object
## itself (pz.stage), «Сброс» where the spec has it. The puzzle is drawn by the engine on `board` (_draw_board) over
## the close-up background (a placeholder until programmer A's render). Subclasses: _setup_puzzle, _draw_board,
## _board_input; progress in Game.state.puzzle_progress[pz].

const TRAY_W := 300.0

var board: Control
var title_label: Label
var tray: Array = []               # snapshot / clue IDs shown on the left
var _tray_sel := 0
var _tray_box: Control
var _bg_asset := ""
var _bg: TextureRect


func _build() -> void:
	_card_at_top = true                # the result and «Неверно…» sit in the question row (spec 5.0)
	_card_top = 8.0
	_card_max_frac = 0.17
	# an opaque base: nothing of the explore HUD (≡, «Мысли», the goal plate) shows through (QA M8, m10)
	var base := ColorRect.new()
	base.color = UiKit.LAKE_DUSK
	UiKit.full_rect(base)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	var bg := TextureRect.new()
	_bg = bg
	UiKit.full_rect(bg)
	bg.texture = Game.data.texture("cu", _bg_asset) if _bg_asset != "" else null
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.modulate = Color(0.55, 0.55, 0.55)
	add_child(bg)
	title_label = UiKit.label("", UiKit.FONT_SUB, UiKit.LAMP)
	title_label.anchor_left = 0.0; title_label.anchor_right = 1.0
	title_label.offset_left = 260; title_label.offset_right = -260; title_label.offset_top = 20; title_label.offset_bottom = 90
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_color_override("font_outline_color", UiKit.INK)
	title_label.add_theme_constant_override("outline_size", 8)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_label)
	board = Control.new()
	UiKit.full_rect(board)
	board.mouse_filter = Control.MOUSE_FILTER_STOP
	board.draw.connect(func() -> void: _draw_board())
	board.gui_input.connect(_on_board_input)
	add_child(board)
	move_child(title_label, -1)  # the question row stays readable over whatever the board draws (QA pass 2, N5 ears)
	_setup_puzzle()
	_build_tray()


## Subclass hooks.
func _setup_puzzle() -> void:
	pass


## The background close-up is chosen by the subclass in _setup_puzzle (called after the background is made).
func set_background(asset: String) -> void:
	_bg_asset = asset
	if _bg:
		_bg.texture = Game.data.texture("cu", asset) if asset != "" else null


func _draw_board() -> void:
	pass


func _board_input(_ev: InputEvent) -> void:
	pass


func _on_board_input(ev: InputEvent) -> void:
	if _done:
		return
	_board_input(ev)


func set_title(text: String) -> void:
	title_label.text = text


## The result line replaces the question row while it is shown (no two texts on top of each other — QA M8).
func show_card(title: String, body: String, body_color: Color = UiKit.IVORY) -> void:
	super.show_card(title, body, body_color)
	if title_label:
		title_label.visible = not card_visible()


func hide_card() -> void:
	super.hide_card()
	if title_label:
		title_label.visible = true


func redraw() -> void:
	if board:
		board.queue_redraw()
	if _tray_box:
		_tray_box.queue_redraw()


## Progress of this puzzle in the save (puzzle_progress[pz]); `fresh` — the initial one.
func progress(fresh: Dictionary) -> Dictionary:
	var pr: Variant = Game.state.puzzle_progress.get(pz)
	if typeof(pr) != TYPE_DICTIONARY or pr.is_empty():
		pr = fresh
		Game.state.puzzle_progress[pz] = pr
	return pr


func _save_progress() -> void:
	pass                                   # progress lives in puzzle_progress already


## Wrong answer with line parameters (FB-STUDY02-E1 «…на шаге {step}»).
func wrong_with(rule: String, params: Dictionary, n: int = 0, m: int = 0) -> void:
	Game.state.record_attempt(pz, false)
	var fb := PuzzleRules.feedback(rule, level(), node(), n, m)
	var title := Game.t(fb["ui"], fb.get("ui_params", {})) if str(fb.get("ui", "")) != "" else ""
	var body := ""
	if str(fb.get("line", "")) != "":
		Game.state.note_line(fb["line"])
		body = Game.line(fb["line"], params)
	if title != "" or body != "":
		show_card(title, body, UiKit.LAMP)


## A stage of a multi-stage puzzle is done: its «Почему» line (spec 5.4, 5.10), the brass dot lights; autosave.
func stage_done(logic_line: String, params: Dictionary = {}) -> void:
	if logic_line != "":
		Game.state.note_line(logic_line)
		show_card(Game.t("pz.card.why"), Game.line(logic_line, params), UiKit.IVORY)
	Game.autosave()
	redraw()


## Brass stage dots on the object: n of m lit.
func draw_stage_dots(ci: CanvasItem, at: Vector2, n: int, m: int) -> void:
	for i in m:
		var c := at + Vector2(i * 34.0, 0)
		ci.draw_circle(c, 11.0, UiKit.BRASS if i < n else Color(0.25, 0.2, 0.15))
		ci.draw_arc(c, 11.0, 0, TAU, 16, UiKit.INK, 2.0)
	var font := ThemeDB.fallback_font
	ci.draw_string(font, at + Vector2(m * 34.0 + 8, 9), Game.t("pz.stage", {"n": mini(n + 1, m), "m": m}),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.LAMP)


# ------------------------------------------------------------ «источник рядом»

## The snapshots of the tray (only those the player has; spec 9 п. 17). On hard the needed one is not put on top.
func set_tray(ids: Array) -> void:
	tray = []
	for id in ids:
		if Game.state.snapshots.has(id) or Game.state.clues.has(id):
			tray.append(id)
	if level() == "hard" and tray.size() > 1:
		tray.reverse()
	if _tray_box:
		_tray_box.visible = not tray.is_empty()
		_tray_box.queue_redraw()


func _build_tray() -> void:
	_tray_box = Control.new()
	_tray_box.position = Vector2(24, 110)
	_tray_box.size = Vector2(TRAY_W, 290)
	_tray_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_tray_box.visible = not tray.is_empty()
	_tray_box.draw.connect(_draw_tray)
	_tray_box.gui_input.connect(func(ev: InputEvent) -> void:
		if TapCatcher.is_tap(ev) and not tray.is_empty():
			accept_event()
			open_source())
	add_child(_tray_box)


func _draw_tray() -> void:
	if tray.is_empty():
		return
	var id := str(tray[_tray_sel % tray.size()])
	var r := Rect2(Vector2(0, 70), Vector2(TRAY_W, 210))
	_tray_box.draw_rect(r.grow(6), Color(UiKit.LAKE_DUSK, 0.9))
	_draw_source(_tray_box, id, r)
	var font := ThemeDB.fallback_font
	var name := Game.t(Game.data.snapshot(id).get("title", id)) if id.begins_with("SNAP-") else Game.t(Game.data.clue(id).get("text", id))
	# the caption wraps to two lines above the picture (QA N2: it was cut at the tray width)
	_tray_box.draw_multiline_string(font, Vector2(0, 22), Game.t("pz.source", {"source": name}), HORIZONTAL_ALIGNMENT_LEFT,
		TRAY_W, 20, 2, UiKit.LAMP)


func _draw_source(ci: CanvasItem, id: String, r: Rect2) -> void:
	if id == "CL-SIGNS-1":
		ci.draw_rect(r, UiKit.IVORY)
		Zone2Draw.sign_table(ci, Game.data, Game.lang(), r.grow(-10))
	else:
		Zone2Draw.snapshot_draw(ci, Game.data, id, level(), Game.lang(), r)


## A tap on the tray: the snapshot large (with «Повернуть снимок»); with several — the next one comes on top first.
func open_source() -> void:
	if tray.is_empty():
		return
	var id := str(tray[_tray_sel % tray.size()])
	if id.begins_with("SNAP-"):
		add_child(SnapshotView.new().setup(id))
	_tray_sel += 1
	_tray_box.queue_redraw()
