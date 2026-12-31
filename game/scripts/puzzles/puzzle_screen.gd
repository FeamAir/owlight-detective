class_name PuzzleScreen
extends Overlay
## Base for puzzle screens: values of the level, "Back", a message card for tutorial prompts and reactions,
## the action button (bottom right) and, after solving, the solve card (spec 5.7, 13.2): Clara's portrait chip
## and reaction (voiced when there is a file), «Почему» + the logic line, «Открылось: …»; «Дальше ›» or a tap
## anywhere closes it and emits solved. The cards are fitted to their text (font shrinks, card grows) so
## everything is readable at 1600×720 and on other aspect ratios; they re-fit when the window size changes.

signal solved(pz: String)

const CARD_LEFT := 0.165
const CARD_RIGHT := 0.765         # action buttons (≤ 320 wide) start at 1600 − 344 = 0.785
const CARD_PAD := Vector2(26, 14)
const SOLVED_MAX_FRAC := 0.84     # the solve card may take most of the screen height (it is the whole moment)
const PORTRAIT := 112.0           # Clara's chip on the solve card
const ROW_SEP := 6.0
## Decision 92: no button on a puzzle screen of any zone is smaller than 96 × 96 px (48 dp) — set here for every
## button that enters the screen, whatever its screen asked for (and again if a screen lowers it later).
const MIN_TAP := 96.0

var pz := ""
var _v: Dictionary = {}
var _done := false
var _card: PanelContainer
var _card_title: Label
var _card_body: Label
var _card_bottom := -24.0          # offset of the card's bottom edge from the screen bottom
var _card_max_frac := 0.46         # max card height as a share of the screen height
var _card_top := 16.0             # offset of the card's top edge when it hangs from the top
var _card_at_top := false          # true: the card hangs from the top edge (search scene: keep the floor visible)
var _action: Button
var _back: Button
var _react_row: HBoxContainer
var _portrait: TextureRect
var _react: Label
var _why: Label
var _opened: Label
var _solved_mode := false
var reviewing := false             # a solved puzzle opened again, to read (begin_review): nothing counts or reports
var _continue: Callable               # after solving: what «Дальше ›» does (Android Back does the same)
var reaction: Dictionary = {}      # {line, tag} chosen on solving ({} when the puzzle has no reactions)
var _conf_label: Label             # v2.0-C.2: «Уверенность ●●●○○» (normal / hard deduction screens)
var _reset_btn: Button             # v2.0-C.5: «Сбросить» (multi-step puzzles)
var _undo_bar: Control
var _undo_snap: Variant = null
var _lock: Control                 # the pause after a wrong mechanism (v2.0-C.2)
var _lock_left := 0.0
var multi_stage := false           # LIV-02, HALL-01, CASE-01: «Этап сброшен»; others «Сброшено» (QA pass 3 N4)
var logic_ctx: Dictionary = {}     # zone 2: context of the logic line (CASE-01: the card in S1, the owned cards)
var fb_params: Dictionary = {}     # zone 3: params of the feedback line (FB-LIB04-E1 «не совпадает {part}»)


func setup(puzzle_id: String) -> PuzzleScreen:
	pz = puzzle_id
	return self


func _ready() -> void:
	Game.current_puzzle = pz
	get_tree().node_added.connect(_on_node_added)
	_v = Game.data.values(pz, Game.state.difficulty)
	_build()
	_back = add_back_button()
	_build_card()
	_build_confidence()
	get_viewport().size_changed.connect(_fit_card)
	if Game.state.is_solved(pz) and not reviewing:
		_review_solved()


## QA full-run r2 С-6: a solved puzzle opened again whose screen has no review of its own (zones 1–4 and the
## item-gate screens) — the key box of GATE-03 came up fresh and gave a second study key. Now every such screen
## comes up as a review: «Решено» with the logic and what it opened, nothing on the board takes a touch, no check,
## no reward, no attempt counted. Zones 5–13 show their solved board (their own _review, called from _build).
func _review_solved() -> void:
	begin_review()
	if _reset_btn:
		_reset_btn.visible = false
	if _conf_label:
		_conf_label.visible = false
	var shield := Control.new()
	UiKit.full_rect(shield)
	shield.mouse_filter = Control.MOUSE_FILTER_STOP
	shield.name = "ReviewShield"
	add_child(shield)
	var ctx := logic_ctx.duplicate()
	if not ctx.has("owned"):
		ctx["owned"] = Game.state.clues
	var logic := PuzzleRules.logic_text(pz, level(), Game.lang(), Game.data, ctx)
	var opened := SolveFlow.opened_text(pz, Game.state, Game.lang())
	show_card(Game.t("pz.solved_generic"), logic + ("\n" + opened if opened != "" else ""), UiKit.IVORY)
	move_child(_card, -1)
	if _back:
		move_child(_back, -1)              # «Назад» over the shield


## Decision 92: a button entering this screen gets at least MIN_TAP × MIN_TAP; a later lower custom size is raised back.
func _on_node_added(n: Node) -> void:
	if n is BaseButton and is_ancestor_of(n):
		_min_tap(n as Control)
		if not n.has_meta("min_tap"):
			n.set_meta("min_tap", true)
			(n as Control).minimum_size_changed.connect(_min_tap.bind(n))


func _min_tap(c: Control) -> void:
	if c.custom_minimum_size.x < MIN_TAP or c.custom_minimum_size.y < MIN_TAP:
		c.custom_minimum_size = c.custom_minimum_size.max(Vector2(MIN_TAP, MIN_TAP))


## Subclasses build their puzzle here.
func _build() -> void:
	pass


func _exit_tree() -> void:
	if Game.current_puzzle == pz:
		Game.current_puzzle = ""
	if Game.state and not _done:
		_save_progress()


## Subclasses store unfinished progress in Game.state.puzzle_progress[pz].
func _save_progress() -> void:
	pass


## A solved puzzle opened again shows its solved state to read (QA zone 6 r2 Н-1): call before putting the answer in
## (set_answer), so a check it triggers stops at once — no finish() before the card exists, no second «верная
## попытка», no reward, no «решено» on Back and no Clara's conclusion again.
func begin_review() -> void:
	reviewing = true
	_done = true
	if _action:
		_action.visible = false


## Android Back on a solved puzzle continues like «Дальше ›» (the solve must not be lost); a review just closes.
func on_back() -> bool:
	if _done and not reviewing and _continue.is_valid():
		_continue.call()
		return true
	return super.on_back()


func level() -> String:
	return Game.state.difficulty


func node() -> Dictionary:
	return Game.data.node(pz)


# ------------------------------------------------------------ action button

func add_action_button(text: String, w: float = 320.0) -> Button:
	var b := UiKit.button(text, w, true)
	b.anchor_left = 1.0; b.anchor_right = 1.0; b.anchor_top = 1.0; b.anchor_bottom = 1.0
	b.offset_left = -24 - w; b.offset_right = -24; b.offset_top = -24 - UiKit.BIG_TAP; b.offset_bottom = -24
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN       # a long label grows to the left, never off the screen
	b.custom_minimum_size.y = UiKit.BIG_TAP
	add_child(b)
	_action = b
	return b


# ------------------------------------------------------------ message card

func _build_card() -> void:
	_card = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.94)
	sb.border_color = UiKit.BRASS
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = CARD_PAD.x; sb.content_margin_right = CARD_PAD.x
	sb.content_margin_top = CARD_PAD.y; sb.content_margin_bottom = CARD_PAD.y
	_card.add_theme_stylebox_override("panel", sb)
	_card.anchor_left = CARD_LEFT; _card.anchor_right = CARD_RIGHT
	_place_card()
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(ROW_SEP))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(v)
	# solve card: portrait chip + reaction
	_react_row = HBoxContainer.new()
	_react_row.add_theme_constant_override("separation", 16)
	_react_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_react_row.visible = false
	v.add_child(_react_row)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(PORTRAIT, PORTRAIT)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait.clip_contents = true
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_react_row.add_child(_portrait)
	_react = UiKit.label("", UiKit.FONT_UI + 4, UiKit.LAMP)
	_react.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_react.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_react_row.add_child(_react)
	_card_title = UiKit.label("", UiKit.FONT_UI + 4, UiKit.LAMP)
	_card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_card_title)
	_why = UiKit.label("", UiKit.FONT_UI - 6, UiKit.FOG)
	_why.visible = false
	v.add_child(_why)
	_card_body = UiKit.label("", UiKit.FONT_SUB, UiKit.IVORY)
	_card_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_card_body)
	_opened = UiKit.label("", UiKit.FONT_UI - 4, UiKit.LAMP)
	_opened.visible = false
	v.add_child(_opened)
	add_child(_card)


func _place_card() -> void:
	if _solved_mode:
		_card.anchor_top = 0.5; _card.anchor_bottom = 0.5
		_card.offset_top = 0; _card.offset_bottom = 0
		_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	elif _card_at_top:
		_card.anchor_top = 0.0; _card.anchor_bottom = 0.0
		_card.offset_top = _card_top; _card.offset_bottom = _card_top
		_card.grow_vertical = Control.GROW_DIRECTION_END
	else:
		_card.anchor_top = 1.0; _card.anchor_bottom = 1.0
		_card.offset_top = _card_bottom; _card.offset_bottom = _card_bottom
		_card.grow_vertical = Control.GROW_DIRECTION_BEGIN


## Shows a card: title (may be "") and body text. Empty both → hides the card.
func show_card(title: String, body: String, body_color: Color = UiKit.IVORY) -> void:
	if _solved_mode:
		return
	_card_title.text = title
	_card_title.visible = title != ""
	_card_body.text = body
	_card_body.visible = body != ""
	_card_body.add_theme_color_override("font_color", body_color)
	_card.visible = title != "" or body != ""
	_fit_card()


## The «Не то» card of a wrong source pick goes once a right one is put beside (QA zone8 r2 М-r2-4, decision 76).
func hide_wrong_source_card() -> void:
	if _card.visible and _card_body.text == Game.t("pz.tray.wrong"):
		hide_card()


func hide_card() -> void:
	_card.visible = false


func card_visible() -> bool:
	return _card != null and _card.visible


## The solve card (reaction, «Почему», «Открылось») is on screen.
func solve_card_visible() -> bool:
	return _solved_mode and card_visible()


## Fits the body font so the card stays within _card_max_frac of the screen height (solve card: SOLVED_MAX_FRAC).
func _fit_card() -> void:
	if _card == null or not _card.visible:
		return
	var vs := get_viewport_rect().size
	if _solved_mode:
		var mt := solved_card_metrics(_react.text, _why.text, _card_body.text, _opened.text, vs)
		_react.add_theme_font_size_override("font_size", int(mt["react_size"]))
		_card_body.add_theme_font_size_override("font_size", int(mt["logic_size"]))
		_card.offset_top = 0; _card.offset_bottom = 0     # height back to the content (centred, grows both ways)
		return
	var width := vs.x * (CARD_RIGHT - CARD_LEFT) - CARD_PAD.x * 2.0 - 6.0
	var max_h := vs.y * _card_max_frac - CARD_PAD.y * 2.0 - 6.0
	if _card_title.visible:
		max_h -= UiKit.text_height(_card_title.text, width, UiKit.FONT_UI + 4) + 6.0
	var sz := UiKit.fit_font_size(_card_body.text, width, max_h, UiKit.FONT_SUB, 22)
	_card_body.add_theme_font_size_override("font_size", sz)


## Font sizes and height of the solve card for a screen size (also used by test_solved_card_fits):
## {react_size, logic_size, height, max_h, fits}.
static func solved_card_metrics(react: String, why: String, logic: String, opened: String, vs: Vector2) -> Dictionary:
	var width := vs.x * (CARD_RIGHT - CARD_LEFT) - CARD_PAD.x * 2.0 - 6.0
	var max_h := vs.y * SOLVED_MAX_FRAC - CARD_PAD.y * 2.0 - 6.0
	var react_w := width - PORTRAIT - 16.0
	var react_size := UiKit.fit_font_size(react, react_w, PORTRAIT * 1.6, UiKit.FONT_UI + 4, 24) if react != "" else UiKit.FONT_UI + 4
	var react_h := maxf(PORTRAIT, UiKit.text_height(react, react_w, react_size)) + ROW_SEP if react != "" else 0.0
	var why_h := UiKit.text_height(why, width, UiKit.FONT_UI - 6) + ROW_SEP if why != "" else 0.0
	var opened_h := UiKit.text_height(opened, width, UiKit.FONT_UI - 4) + ROW_SEP if opened != "" else 0.0
	var rest := max_h - react_h - why_h - opened_h
	var logic_size := UiKit.fit_font_size(logic, width, rest, UiKit.FONT_SUB, 22)
	var h := react_h + why_h + opened_h + UiKit.text_height(logic, width, logic_size)
	return {"react_size": react_size, "logic_size": logic_size, "height": h, "max_h": max_h, "fits": h <= max_h}


## Card geometry for checks (tests, screenshots): {rect, fits}.
func card_layout() -> Dictionary:
	var r := _card.get_global_rect()
	var vs := get_viewport_rect().size
	var width := vs.x * (CARD_RIGHT - CARD_LEFT) - CARD_PAD.x * 2.0 - 6.0
	var need := UiKit.text_height(_card_body.text, width, _card_body.get_theme_font_size("font_size"))
	return {"rect": r, "fits": r.position.y >= 0.0 and r.end.y <= vs.y + 0.5 and _card_body.size.y + 1.0 >= need * 0.9}


## Tutorial prompt once per game (UI-TUT-…).
func tutorial_once(key: String) -> void:
	if not Game.state.has("tut." + key):
		Game.state.set_flag("tut." + key)
		show_card("", Game.t(key), UiKit.LAMP)


## Reaction to a wrong answer ({ui, ui_params, line} from PuzzleRules.feedback).
func show_feedback(fb: Dictionary) -> void:
	var title := ""
	if str(fb.get("ui", "")) != "":
		title = Game.t(fb["ui"], fb.get("ui_params", {}))
	var body := ""
	if str(fb.get("line", "")) != "":
		Game.state.note_line(fb["line"])
		body = Game.line(fb["line"], fb_params)
	if title == "" and body == "":
		return
	if body != "" and _bare(body) == _bare(title):              # «Неверно / Неверно.» — one word once (QA zone6 r2 Н-2)
		body = ""
	show_card(title, body, UiKit.LAMP)


static func _bare(s: String) -> String:
	var out := ""
	for ch in s.strip_edges().to_lower():
		if not ch in ".,!?…:;«»\"' ":
			out += ch
	return out


## Wrong answer: stats + reaction; on the «уверенность» screens −1 and, at zero, the current stage resets.
func wrong(rule: String, n: int = 0, m: int = 0) -> void:
	Game.state.record_attempt(pz, false)
	var fb := PuzzleRules.feedback(rule, level(), node(), n, m)
	show_feedback(fb)
	if fb.get("confidence", false):
		var sp := AntiBrute.spend(Game.state, pz)
		_update_confidence()
		if sp["reset"]:
			_on_confidence_reset()
			show_feedback({"ui": "UI-FB-WRONG", "line": sp["line"]})


# ------------------------------------------------------------ v2.0 anti brute force: confidence, pause, «Сбросить»

func _build_confidence() -> void:
	if not AntiBrute.uses_confidence(node(), level()) or AntiBrute.conf_max(Game.data, level()) <= 0:
		return
	_conf_label = UiKit.label("", UiKit.FONT_UI - 6, UiKit.LAMP)
	_conf_label.anchor_left = 1.0; _conf_label.anchor_right = 1.0
	_conf_label.offset_left = -560; _conf_label.offset_right = -24; _conf_label.offset_top = 98; _conf_label.offset_bottom = 134
	_conf_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_conf_label.add_theme_color_override("font_outline_color", UiKit.INK)
	_conf_label.add_theme_constant_override("outline_size", 6)
	var bg := StyleBoxFlat.new()                              # readable on a light scene too (QA pass 3 N1)
	bg.bg_color = Color(UiKit.INK, 0.8)
	bg.set_corner_radius_all(8)
	bg.content_margin_left = 10; bg.content_margin_right = 10
	_conf_label.add_theme_stylebox_override("normal", bg)
	_conf_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_conf_label)
	_update_confidence()


func _update_confidence() -> void:
	if _conf_label == null:
		return
	var mx := AntiBrute.conf_max(Game.data, level())
	var c := AntiBrute.confidence(Game.state, pz)
	_conf_label.text = "%s  %s%s" % [Game.t("pz.confidence"), "●".repeat(c), "○".repeat(maxi(0, mx - c))]


## The scale of «уверенность» for checks: [now, max] ([0, 0] — no price on this level).
func confidence_now() -> Array:
	if _conf_label == null:
		return [0, 0]
	return [AntiBrute.confidence(Game.state, pz), AntiBrute.conf_max(Game.data, level())]


## Subclasses: the confidence hit zero — put the current stage back (what was found stays).
func _on_confidence_reset() -> void:
	_reset_stage()


## A mechanism was set wrong (v2.0-C.2): a pause-event in the world — the screen takes no input for 3 → 6 → 10 s.
## Decision 89 (decision 83 made general): on easy no puzzle of any zone pauses after a mistake; normal / hard 3 → 6 → 10 s.
func lock_pause(sec_given: float = -1.0) -> float:
	if not pause_on_level(level()):
		return 0.0
	# sec_given: a pause of its own length (zone 7 PIER-03, decision 70: guessing taps), not the mistake's delay
	var sec := sec_given if sec_given > 0.0 else AntiBrute.lock_delay(Game.state, pz)
	if sec <= 0.0:
		return 0.0
	if _lock == null:
		_lock = Control.new()
		UiKit.full_rect(_lock)
		_lock.mouse_filter = Control.MOUSE_FILTER_STOP
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.25)
		UiKit.full_rect(dim)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lock.add_child(dim)
		add_child(_lock)
	_lock.visible = true
	move_child(_lock, -1)
	if _back:
		move_child(_back, -1)              # «Назад» always works
	_lock_left = sec
	_lock_serial += 1
	get_tree().create_timer(sec).timeout.connect(_lock_over.bind(_lock_serial))
	return sec


var _lock_serial := 0


func _lock_over(serial: int) -> void:
	if serial != _lock_serial or _lock == null:
		return
	_lock.visible = false
	_on_lock_end()


## Subclasses: the pause is over (the mechanism settled back).
func _on_lock_end() -> void:
	pass


## Decision 89: is there a pause after a mistake on this level at all (easy — never, in every zone).
static func pause_on_level(lvl: String) -> bool:
	return lvl != "easy"


func locked() -> bool:
	return _lock != null and _lock.visible


func right_action() -> void:
	AntiBrute.right_action(Game.state, pz)


## «Сбросить» in the question row, top right (designer 5): the current stage only; «Этап сброшен · Вернуть» for 4 s.
func add_reset_button(top: float = 8.0, h: float = MIN_TAP, w: float = 200.0) -> Button:
	_reset_btn = UiKit.button(Game.t("pz.reset"), w, false)
	_reset_btn.anchor_left = 1.0; _reset_btn.anchor_right = 1.0
	_reset_btn.offset_left = -24 - w; _reset_btn.offset_right = -24; _reset_btn.offset_top = top; _reset_btn.offset_bottom = top + h
	_reset_btn.custom_minimum_size = Vector2(w, h)
	_reset_btn.pressed.connect(do_reset)
	add_child(_reset_btn)
	# r5 (QA №21): the confidence badge never touches the button (it hung right under its bottom edge)
	if _conf_label != null and _conf_label.anchor_top == 0.0 and _conf_label.offset_left < -w \
			and _conf_label.offset_top < top + h + 10.0 and _conf_label.offset_bottom > top:
		var ch := _conf_label.offset_bottom - _conf_label.offset_top
		_conf_label.offset_top = top + h + 10.0
		_conf_label.offset_bottom = _conf_label.offset_top + ch
	refresh_reset()
	return _reset_btn


## Subclasses: a copy of the current stage (for «Вернуть»), put a copy back, put the stage to its start, «moved?».
func _reset_snapshot() -> Variant:
	return null


func _reset_restore(_snap: Variant) -> void:
	pass


func _reset_stage() -> void:
	pass


func _stage_dirty() -> bool:
	return true


func refresh_reset() -> void:
	if _reset_btn == null:
		return
	var on := _stage_dirty() and not _done
	_reset_btn.disabled = not on
	_reset_btn.modulate.a = 1.0 if on else 0.45


func do_reset() -> void:
	if _done or not _stage_dirty():
		return
	_undo_snap = _reset_snapshot()
	_reset_stage()
	_save_progress()
	refresh_reset()
	_show_undo()


func _show_undo() -> void:
	if _undo_bar != null:
		_undo_bar.queue_free()
	var bar := HBoxContainer.new()
	bar.anchor_left = 0.5; bar.anchor_right = 0.5; bar.anchor_top = 1.0; bar.anchor_bottom = 1.0
	bar.offset_left = -300; bar.offset_right = 300; bar.offset_top = -24 - UiKit.BIG_TAP; bar.offset_bottom = -24
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 18)
	var l := UiKit.label(Game.t("pz.reset.done" if multi_stage else "pz.reset.done_one"), UiKit.FONT_UI - 4, UiKit.IVORY)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF                 # QA pass 3 C9: it was a vertical column of letters
	l.add_theme_color_override("font_outline_color", UiKit.INK)
	l.add_theme_constant_override("outline_size", 6)
	bar.add_child(l)
	var b := UiKit.button(Game.t("pz.restore"), 200, false)
	b.pressed.connect(func() -> void:
		if _undo_snap != null:
			_reset_restore(_undo_snap)
			_save_progress()
		_undo_snap = null
		refresh_reset()
		if is_instance_valid(bar):
			bar.queue_free())
	bar.add_child(b)
	add_child(bar)
	_undo_bar = bar
	get_tree().create_timer(AntiBrute.undo_seconds(Game.data)).timeout.connect(bar.queue_free)


## Solved: stats; v2.0-C.1 / C.3 — first the reward is shown and taken (RewardView), the found text read (ReadView);
## then the solve card (reaction, «Почему», «Открылось»); «Дальше ›» / a tap emits solved. An action (kind: action,
## STUDY-01) has no card: after the take its done_line, then it closes.
func finish(title_key: String = "pz.solved_generic") -> void:
	if _done:
		return
	_done = true
	if _undo_bar != null:                  # QA full-run r2 Н-12: «Этап сброшен · Вернуть» stayed under the solve card
		_undo_bar.queue_free()
		_undo_bar = null
	_undo_snap = null
	if _reset_btn:
		_reset_btn.visible = false
	var items := RewardView.puzzle_items(pz, level())
	var reads := RewardView.puzzle_reads(pz, level())
	if items.is_empty() and reads.is_empty():
		_finish_card(title_key)
		return
	hide_card()        # QA release-v14 Н-5: the last mistake's card («Неверно…») must not show through the reading
	if _action:
		_action.visible = false
	if _back:
		_back.visible = false
	var rw: Dictionary = node().get("reward", {})
	var cap := ""
	if str(rw.get("caption_line", "")) != "":
		Game.state.note_line(str(rw["caption_line"]))
		cap = Game.line(str(rw["caption_line"]))
	if "title_label" in self and get("title_label") != null:
		(get("title_label") as Control).visible = false        # QA pass 3 C8: no two texts in the question row
	# brief 97 п. 3: the container opened — its close-up for a moment (reward.show_closeup: GATE-03 the open key box)
	var sc: Dictionary = rw.get("show_closeup", {})
	if str(sc.get("asset", "")) != "":
		await flash_closeup(str(sc["asset"]), float(sc.get("seconds", 1.5)))
		if not is_inside_tree():
			return
	reward_view = RewardView.new().setup(items, reads, cap)
	reward_view.done.connect(func() -> void:
		reward_view = null
		var after := str(rw.get("after_line_by_level", {}).get(level(), rw.get("after_line", "")))
		var aw: Dictionary = rw.get("after_line_when", {})
		if not aw.is_empty() and Game.state.cond_ok(aw.get("when")):
			after = str(aw.get("line", after))        # zone 5 CHAP-03: Clara's other conclusion after the kitchen ledger
		if after != "" and Game.data.has_line(after):
			# Clara's conclusion after the text was read (C.3), then the solve card
			Game.state.note_line(after)
			show_card("", Game.line(after), UiKit.LAMP)
			Audio.play_line(after)
			var nb := add_action_button(Game.t("ui.next") + " ›", 280)
			nb.pressed.connect(func() -> void:
				nb.queue_free()
				_action = null
				_finish_card(title_key))
			return
		_finish_card(title_key))
	add_child(reward_view)


var reward_view: RewardView         # the reward on the velvet, while it waits to be taken
var closeup_flash: Control          # the opened container's close-up while it is shown (show_closeup)
var closeup_flashed := ""           # the asset of the last such close-up (smoke tests read it)


## The close-up of the opened container with what lies in it (CloseupScreen: patch and item layers), taps swallowed,
## for `seconds`; then it is gone.
func flash_closeup(asset_name: String, seconds: float) -> void:
	var box := Control.new()
	box.name = "CloseupFlash"
	UiKit.full_rect(box)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var cu := CloseupScreen.new().setup(asset_name)
	cu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(cu)
	var shield := Control.new()            # over the close-up: its own buttons do not take taps
	UiKit.full_rect(shield)
	shield.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_child(shield)
	add_child(box)
	closeup_flash = box
	closeup_flashed = asset_name
	await get_tree().create_timer(seconds).timeout
	closeup_flash = null
	if is_instance_valid(box):
		box.queue_free()


func _finish_card(title_key: String) -> void:
	if reviewing:
		return
	if node().get("kind") == "action":
		_finish_action()
		return
	var errors := int(Game.state.stats_for(pz)["errors"])
	AntiBrute.clear(Game.state, pz)
	if _conf_label:
		_conf_label.visible = false
	Game.state.record_attempt(pz, true)
	Game.state.puzzle_progress.erase(pz)
	var ln: String = str(node().get("logic_line", ""))
	if ln != "":
		Game.state.note_line(ln)
	reaction = SolveFlow.pick_reaction(node(), errors, Game.state.last_reaction_tag, level())
	var ctx := logic_ctx.duplicate()
	if not ctx.has("owned"):
		ctx["owned"] = Game.state.clues
	var logic := PuzzleRules.logic_text(pz, level(), Game.lang(), Game.data, ctx)
	if reaction.is_empty():
		show_card(Game.t(title_key), logic, UiKit.IVORY)
	else:
		Game.state.last_reaction_tag = str(reaction["tag"])
		Game.state.note_line(reaction["line"])
		_show_solved(reaction["line"], logic)
	if _action:
		_action.visible = false
	# a tap anywhere continues, same as «Дальше ›» (owner 28.11); the buttons stay above the catcher
	var catcher := TapCatcher.new()
	catcher.show_hint = false          # the «Дальше ›» button is the visible cue here
	add_child(catcher)
	var go := func() -> void:
		if is_queued_for_deletion():
			return
		if not reaction.is_empty():
			Audio.stop_voice()
		solved.emit(pz)
		close()
	catcher.tapped.connect(go)
	_continue = go
	var cont := add_action_button(Game.t("ui.next") + " ›", 280)
	cont.pressed.connect(go)
	if _back:
		_back.visible = false          # solved: only «Дальше ›»
	move_child(_card, -1)


## kind: action (STUDY-01): no «Почему», no «Решено», no REACT-3 — Clara's line, then the screen closes.
func _finish_action() -> void:
	Game.state.record_attempt(pz, true)
	Game.state.puzzle_progress.erase(pz)
	var ln := str(node().get("done_line", ""))
	if ln != "":
		Game.state.note_line(ln)
		show_card("", Game.line(ln), UiKit.LAMP)
	if _action:
		_action.visible = false
	var go := func() -> void:
		if is_queued_for_deletion():
			return
		solved.emit(pz)
		close()
	_continue = go
	var catcher := TapCatcher.new()
	catcher.show_hint = false
	add_child(catcher)
	catcher.tapped.connect(go)
	var cont := add_action_button(Game.t("ui.next") + " ›", 280)
	cont.pressed.connect(go)
	if _back:
		_back.visible = false
	move_child(_card, -1)


func _show_solved(react_line: String, logic: String) -> void:
	_solved_mode = true
	_place_card()
	var ln := Game.data.line(react_line)
	_portrait.texture = DialogueBox.portrait_face(str(ln.get("speaker_id", "CLARA")), str(ln.get("emotion", "")))
	_portrait.visible = _portrait.texture != null
	_react.text = SolveFlow.reaction_text(react_line, pz, level(), Game.lang(), Game.data)
	_react_row.visible = true
	_card_title.visible = false
	_why.text = Game.t("pz.card.why") if logic != "" else ""
	_why.visible = logic != ""
	_card_body.text = logic
	_card_body.visible = logic != ""
	_card_body.add_theme_color_override("font_color", UiKit.IVORY)
	_card_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_opened.text = SolveFlow.opened_text(pz, Game.state, Game.lang())
	_opened.visible = _opened.text != ""
	_card.visible = true
	_fit_card()
	Audio.play_line(react_line)        # voiced when there is a file (voice/<lang>/<id>)


## Text of the solve card for checks: reaction, why, logic, opened.
func solved_texts() -> Dictionary:
	return {"reaction": _react.text, "why": _why.text, "logic": _card_body.text, "opened": _opened.text}
