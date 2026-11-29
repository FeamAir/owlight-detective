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
var _continue: Callable               # after solving: what «Дальше ›» does (Android Back does the same)
var reaction: Dictionary = {}      # {line, tag} chosen on solving ({} when the puzzle has no reactions)
var logic_ctx: Dictionary = {}     # zone 2: context of the logic line (CASE-01: the card in S1, the owned cards)


func setup(puzzle_id: String) -> PuzzleScreen:
	pz = puzzle_id
	return self


func _ready() -> void:
	Game.current_puzzle = pz
	_v = Game.data.values(pz, Game.state.difficulty)
	_build()
	_back = add_back_button()
	_build_card()
	get_viewport().size_changed.connect(_fit_card)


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


## Android Back on a solved puzzle continues like «Дальше ›» (the solve must not be lost).
func on_back() -> bool:
	if _done and _continue.is_valid():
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


func hide_card() -> void:
	_card.visible = false


func card_visible() -> bool:
	return _card != null and _card.visible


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
		body = Game.line(fb["line"])
	if title == "" and body == "":
		return
	show_card(title, body, UiKit.LAMP)


## Wrong answer: stats + reaction.
func wrong(rule: String, n: int = 0, m: int = 0) -> void:
	Game.state.record_attempt(pz, false)
	show_feedback(PuzzleRules.feedback(rule, level(), node(), n, m))


## Solved: stats, the solve card (reaction, «Почему», «Открылось»), then «Дальше ›» / a tap emits solved.
func finish(title_key: String = "pz.solved_generic") -> void:
	if _done:
		return
	_done = true
	var errors := int(Game.state.stats_for(pz)["errors"])
	Game.state.record_attempt(pz, true)
	Game.state.puzzle_progress.erase(pz)
	var ln: String = str(node().get("logic_line", ""))
	if ln != "":
		Game.state.note_line(ln)
	reaction = SolveFlow.pick_reaction(node(), errors, Game.state.last_reaction_tag)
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
	var cont := add_action_button(Game.t("btn.next"), 280)
	cont.pressed.connect(go)
	if _back:
		_back.visible = false          # solved: only «Дальше ›»
	move_child(_card, -1)


func _show_solved(react_line: String, logic: String) -> void:
	_solved_mode = true
	_place_card()
	var ln := Game.data.line(react_line)
	_portrait.texture = DialogueBox.portrait_texture(str(ln.get("speaker_id", "CLARA")), str(ln.get("emotion", "")))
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
