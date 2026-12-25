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
var tray: Array = []               # the sources lying in the tray now (v2.0-C.4)
var sources: Array = []            # what this stage needs (any one of them serves)
var _attach_btn: Button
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


# ------------------------------------------------------------ «Рядом» (v2.0-C.4, designer 8)
## The source of the solution must be found in the world first. The tray (left column) by level:
##   not found — easy, normal: an empty dashed cell «?» + «Чего-то не хватает» (pz.tray.missing); hard: no tray;
##   found — easy: it lies there by itself; normal: the player attaches it («Приложить из блокнота», a wrong one —
##   «Нет, это не про это»); hard: the player picks among everything found (a wrong one — nothing).
## The screen never draws the source itself. source_ready() — the puzzle may be solved with it (subclasses gate on it).

## Sets the sources of the current stage (snapshot / document / clue IDs, any of them serves).
func set_tray(ids: Array) -> void:
	sources = ids.duplicate()
	_refresh_tray()


func set_sources(ids: Array) -> void:
	set_tray(ids)


static func owns(id: String) -> bool:
	# zone 12 MECH-05: a code of «Коды и числа» (the hall's tune, CODE-HALL-MELODY) is a source too
	return Game.state.snapshots.has(id) or Game.state.clues.has(id) or Game.state.documents.has(id) \
		or Game.state.codes.has(id)


func attached(id: String) -> bool:
	return Game.state.has("attached.%s.%s" % [pz, id])


## The tray holds this source now (easy: found; normal / hard: attached).
func in_tray(id: String) -> bool:
	if not owns(id):
		return false
	# owner notes v3 13 / 17: on normal a source the player opened in the notebook is at hand too
	return level() == "easy" or attached(id) or (level() == "normal" and Game.state.has("viewed." + id))


## The line when the source is not at hand (no confidence cost): not found — what is missing (easy, normal; a
## puzzle's own pz.tray.missing.<PZ> if there is one); found, not attached — «Сначала сверюсь со снимком».
func missing_source_text() -> String:
	for id in sources:
		if owns(str(id)):
			return Game.t("pz.tray.check_first")
	var own := "pz.tray.missing." + pz
	return Game.t(own) if Game.data.raw.get("strings", {}).has(own) else Game.t("pz.tray.missing")


func source_ready() -> bool:
	if sources.is_empty():
		return true
	for id in sources:
		if in_tray(str(id)):
			return true
	return false


func _refresh_tray() -> void:
	tray = []
	for id in sources:
		if in_tray(str(id)):
			tray.append(id)
	if _tray_box:
		_tray_box.visible = tray_visible()
		_tray_box.queue_redraw()
	if _attach_btn:
		_attach_btn.visible = attach_offered()


func tray_visible() -> bool:
	if sources.is_empty():
		return false
	if level() == "hard":
		return not tray.is_empty() or attach_offered()
	return true


## «Приложить из блокнота»: normal — once the source is found; hard — whenever anything at all is found.
func attach_offered() -> bool:
	if sources.is_empty() or level() == "easy" or source_ready():
		return false
	if level() == "normal":
		for id in sources:
			if owns(str(id)):
				return true
		return false
	return not attach_candidates().is_empty()


## Everything found that could be put beside the puzzle (snapshots, documents, clue cards).
func attach_candidates() -> Array:
	var out: Array = []
	for id in Game.state.snapshots:
		out.append(id)
	for id in Game.state.documents:
		out.append(id)
	for id in Game.state.clues:
		out.append(id)
	return out


## The player puts `id` beside the puzzle: {ok, line}. Normal — a wrong one gets «Нет, это не про это».
func attach(id: String) -> Dictionary:
	if id in sources and owns(id):
		Game.state.set_flag("attached.%s.%s" % [pz, id])
		hide_wrong_source_card()
		_refresh_tray()
		_on_source_attached(id)
		redraw()
		return {"ok": true, "line": ""}
	if level() == "normal":
		show_card("", Game.t("pz.tray.wrong"), UiKit.LAMP)
	return {"ok": false, "line": "pz.tray.wrong" if level() == "normal" else ""}


## Subclasses: a source was attached (recognition line).
func _on_source_attached(_id: String) -> void:
	pass


func _build_tray() -> void:
	_tray_box = Control.new()
	_tray_box.position = Vector2(24, 110)
	_tray_box.size = Vector2(TRAY_W, 290)
	_tray_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_tray_box.draw.connect(_draw_tray)
	_tray_box.gui_input.connect(func(ev: InputEvent) -> void:
		if TapCatcher.is_tap(ev) and not tray.is_empty():
			accept_event()
			open_source())
	add_child(_tray_box)
	_attach_btn = UiKit.button(Game.t("pz.attach"), TRAY_W, false)
	_attach_btn.position = Vector2(24, 110 + 210)        # inside the cell, clear of the puzzle's own rows (QA pass 3 N3)
	_attach_btn.custom_minimum_size = Vector2(TRAY_W, UiKit.TAP)
	_attach_btn.pressed.connect(open_attach)
	add_child(_attach_btn)
	_refresh_tray()


func _draw_tray() -> void:
	var font := ThemeDB.fallback_font
	var r := Rect2(Vector2(0, 70), Vector2(TRAY_W, 210))
	if tray.is_empty():
		if level() == "hard":
			return
		# the empty dashed cell: navigation (something is out there), never the source itself
		_tray_box.draw_rect(r, Color(UiKit.LAKE_DUSK, 0.75))
		var dash := 14.0
		for side in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end],
				[r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
			var a: Vector2 = side[0]
			var b: Vector2 = side[1]
			var n := int(a.distance_to(b) / dash)
			for k in range(0, n, 2):
				_tray_box.draw_line(a.lerp(b, float(k) / n), a.lerp(b, float(k + 1) / n), UiKit.BRASS, 3.0)
		_tray_box.draw_string(font, r.get_center() + Vector2(-30, 30), "?", HORIZONTAL_ALIGNMENT_CENTER, 60, 84, UiKit.LAMP)
		_tray_box.draw_multiline_string(font, Vector2(0, 22), Game.t("pz.tray.missing"), HORIZONTAL_ALIGNMENT_LEFT,
			TRAY_W, 22, 2, UiKit.LAMP)
		return
	var id := str(tray[_tray_sel % tray.size()])
	_tray_box.draw_rect(r.grow(6), Color(UiKit.LAKE_DUSK, 0.9))
	_draw_source(_tray_box, id, r)
	# the caption wraps to two lines above the picture (QA N2: it was cut at the tray width)
	_tray_box.draw_multiline_string(font, Vector2(0, 22), Game.t("pz.source", {"source": source_name(id)}), HORIZONTAL_ALIGNMENT_LEFT,
		TRAY_W, 20, 2, UiKit.LAMP)


static func source_name(id: String) -> String:
	if id.begins_with("SNAP-"):
		return Game.t(str(Game.data.snapshot(id).get("title", id)))
	if id.begins_with("DOC-"):
		return Game.t(str(Game.data.document(id).get("title", id)))
	if id.begins_with("CODE-"):
		return Game.t(str(Game.data.code(id).get("title", id)))
	return Game.t(str(Game.data.clue(id).get("text", id)))


func _draw_source(ci: CanvasItem, id: String, r: Rect2) -> void:
	if id == "CL-SIGNS-1":
		ci.draw_rect(r, UiKit.IVORY)
		Zone2Draw.sign_table(ci, Game.data, Game.lang(), r.grow(-10))
	elif id.begins_with("SNAP-"):
		Zone2Draw.snapshot_draw(ci, Game.data, id, level(), Game.lang(), r)
	else:
		ci.draw_rect(r, UiKit.IVORY)
		ci.draw_multiline_string(ThemeDB.fallback_font, r.position + Vector2(10, 34), source_name(id), HORIZONTAL_ALIGNMENT_LEFT,
			r.size.x - 20, 22, 6, UiKit.INK)


## A tap on the tray: the snapshot large (with «Повернуть снимок»); with several — the next one comes on top first.
## One viewer at a time (owner notes v3 16).
func _viewer_open() -> bool:
	for c in get_children():
		if (c is SnapshotView or c is DocumentView or c is ReadView) and not c.is_queued_for_deletion():
			return true
	return is_instance_valid(_attach_panel) and not _attach_panel.is_queued_for_deletion()


func open_source() -> void:
	if tray.is_empty() or _viewer_open():
		return
	var id := str(tray[_tray_sel % tray.size()])
	if id.begins_with("SNAP-"):
		add_child(SnapshotView.new().setup(id))
	elif id.begins_with("DOC-"):
		add_child(DocumentView.new().setup(id))
	_tray_sel += 1
	_tray_box.queue_redraw()


## «Приложить из блокнота»: a list of everything found; the player chooses.
var _attach_panel: Control


func open_attach() -> void:
	if _viewer_open():
		return                                  # owner notes v3 16: never a second picker
	var panel := PanelContainer.new()
	_attach_panel = panel
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.97)
	sb.border_color = UiKit.BRASS
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 14; sb.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", sb)
	# owner notes v3 18: the list scrolls and ends above «Назад» (any screen height / aspect)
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
	var cands := attach_candidates()
	if level() == "normal":
		# the found sources of this puzzle first (owner notes v3 18)
		var first: Array = cands.filter(func(x: String) -> bool: return x in sources)
		var rest: Array = cands.filter(func(x: String) -> bool: return not (x in sources))
		cands = first + rest
	for id in cands:
		var b := UiKit.button(source_name(str(id)), 600, false)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = UiKit.TAP
		b.pressed.connect(func() -> void:
			attach(str(id))
			panel.queue_free())
		list.add_child(b)
	var close_b := UiKit.button(Game.t("btn.back"), 260, false)
	close_b.custom_minimum_size.y = UiKit.TAP
	close_b.pressed.connect(panel.queue_free)
	v.add_child(close_b)
	add_child(panel)
