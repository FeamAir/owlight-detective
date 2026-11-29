class_name BoardScreen
extends Zone2PuzzleScreen
## PZ-CASE-01 (T20) «Ушёл ли Тарн сам?» — the case board in the notebook (slice-02-spec 5.11): the ribbon of cards on
## the left (scrolled with a finger; each card names where it is from), the slots «…доказывает, что» in the centre, the
## conclusions on the right; a thread from a card to the conclusion. A tap on a card, then on a slot puts it there (a
## tap on a filled slot takes it back). «Готово» (pz.case01.done) checks: easy — a wrong slot is marked (dotted with a
## cross) + FB-CASE01-E1…E4; normal — «Верно N из M» + FB-CASE01-N1; hard — «Неверно». «Почему» by the card in S1.
## Logic — BoardLogic.

var placed: Dictionary = {}
var conclusion := ""
var selected := ""
var wrong_slots: Array = []
var _pool_box: VBoxContainer
var _concl_btns := {}


func _setup_puzzle() -> void:
	set_background("")
	set_title(Game.t("pz.case01.title"))
	var pr := progress({"placed": {}, "conclusion": ""})
	placed = pr["placed"]
	conclusion = str(pr["conclusion"])
	var sc := TouchScroll.new()
	sc.anchor_left = 0.01; sc.anchor_right = 0.27; sc.anchor_top = 0.14; sc.anchor_bottom = 0.79
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	_pool_box = VBoxContainer.new()
	_pool_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pad := MarginContainer.new()          # the scroll bar beside the cards, not on their text
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 26)
	sc.add_child(pad)
	pad.add_child(_pool_box)
	var cv := VBoxContainer.new()
	cv.anchor_left = 0.74; cv.anchor_right = 0.99; cv.anchor_top = 0.13; cv.anchor_bottom = 0.98   # «Готово» sits under the slots (QA M3)
	cv.add_theme_constant_override("separation", 10)
	add_child(cv)
	cv.add_child(UiKit.label(Game.t("pz.case01.conclusion"), UiKit.FONT_UI - 4, UiKit.LAMP))
	for c in BoardLogic.CONCLUSIONS:
		var b := UiKit.button(Game.t(BoardLogic.conclusion_key(c)))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 96)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 12)
		b.pressed.connect(choose_conclusion.bind(c))
		cv.add_child(b)
		_concl_btns[c] = b
	var done_b := add_action_button(Game.t("pz.case01.done"), 280)
	done_b.pressed.connect(check)
	# under the slots, between «Назад» and the conclusions — never over conclusion Г (QA M3)
	done_b.anchor_left = 0.5; done_b.anchor_right = 0.5
	done_b.offset_left = -140; done_b.offset_right = 140
	logic_ctx = {"owned": Game.state.clues}
	_fill_pool()


func pool() -> Array:
	return BoardLogic.pool(_v, Game.state.clues, Game.data.ids("clues"))


func _fill_pool() -> void:
	for c in _pool_box.get_children():
		c.queue_free()
	_pool_box.add_child(UiKit.label(Game.t("pz.case01.pool"), UiKit.FONT_UI - 4, UiKit.LAMP))
	var used := placed.values()
	var any := false
	for cid in pool():
		if used.has(cid):
			continue
		any = true
		var b := UiKit.button(Game.t(Game.data.clue(cid).get("text", cid), Game.data.clue(cid).get("params", {})))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 120)
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.modulate = Color(1, 1, 0.75) if cid == selected else Color(1, 1, 1)
		b.pressed.connect(select_card.bind(cid))
		_pool_box.add_child(b)
	if not any:
		_pool_box.add_child(UiKit.label(Game.t("pz.case01.empty_pool"), UiKit.FONT_UI - 8, UiKit.FOG))
	for c in _concl_btns:
		(_concl_btns[c] as Button).modulate = Color(1, 1, 0.7) if c == conclusion else Color(1, 1, 1)


func _store() -> void:
	Game.state.puzzle_progress[pz] = {"placed": placed, "conclusion": conclusion}


# ------------------------------------------------------------ actions (tests call them directly)

func select_card(cid: String) -> void:
	if _done:
		return
	selected = "" if selected == cid else cid
	_fill_pool()
	redraw()


func put(slot: String, cid: String) -> void:
	if _done or not BoardLogic.slots(_v).has(slot):
		return
	for s in placed.keys():
		if placed[s] == cid:
			placed.erase(s)
	placed[slot] = cid
	if slot == "S4" and cid == BoardLogic.card_id(_v, "K8"):
		Game.state.set_flag("tried.K8_in_S4")          # FB-CASE01-N2 after the solve on normal
	selected = ""
	wrong_slots.erase(slot)
	hide_card()
	_store()
	_fill_pool()
	redraw()


func take(slot: String) -> void:
	if _done:
		return
	placed.erase(slot)
	_store()
	_fill_pool()
	redraw()


func choose_conclusion(c: String) -> void:
	if _done:
		return
	conclusion = c
	hide_card()
	_store()
	_fill_pool()
	redraw()


func check() -> void:
	if _done:
		return
	var r := BoardLogic.check(_v, placed, conclusion)
	if r["rule"] == "correct":
		logic_ctx = {"owned": Game.state.clues, "s1_card": BoardLogic.s1_card(_v, placed)}
		Game.state.stats_for(pz)["s1_card"] = BoardLogic.s1_card(_v, placed)
		finish()
		return
	wrong_slots = r["wrong_slots"] if bool(_v.get("mark_wrong_slot", false)) else []
	wrong(r["rule"], r["n"], r["m"])
	redraw()


# ------------------------------------------------------------ slots

func slot_rect(i: int) -> Rect2:
	var n := BoardLogic.slots(_v).size()
	var top := 126.0
	var h := minf(150.0, (board.size.y - top - 150) / n - 8)
	return Rect2(Vector2(board.size.x * 0.29, top + i * (h + 8)), Vector2(board.size.x * 0.43, h))


func _board_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	var slots := BoardLogic.slots(_v)
	for i in slots.size():
		if slot_rect(i).has_point(ev.position):
			accept_event()
			var s := str(slots[i])
			if selected != "":
				put(s, selected)
			elif placed.has(s):
				take(s)
			return


func _draw_board() -> void:
	board.draw_rect(Rect2(Vector2(0, 96), board.size - Vector2(0, 96)), Color(0.62, 0.48, 0.32))        # cork, under the question row
	var font := ThemeDB.fallback_font
	var slots := BoardLogic.slots(_v)
	board.draw_string(font, Vector2(board.size.x * 0.29, 116), Game.t("pz.case01.claim"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UiKit.IVORY)
	for i in slots.size():
		var s := str(slots[i])
		var r := slot_rect(i)
		var bad := wrong_slots.has(s)
		board.draw_rect(r, Color(0.93, 0.9, 0.82))
		if bad:
			for k in int(r.size.x / 24):
				board.draw_line(r.position + Vector2(k * 24, 0), r.position + Vector2(k * 24 + 12, 0), UiKit.MAPLE, 3.0)
				board.draw_line(r.position + Vector2(k * 24, r.size.y), r.position + Vector2(k * 24 + 12, r.size.y), UiKit.MAPLE, 3.0)
			board.draw_line(r.end - Vector2(40, 40), r.end - Vector2(12, 12), UiKit.MAPLE, 4.0)
			board.draw_line(r.end - Vector2(12, 40), r.end - Vector2(40, 12), UiKit.MAPLE, 4.0)
		else:
			board.draw_rect(r, UiKit.WALNUT, false, 2.0)
		# the statement on the left (wrapped), the card put on it on the right — never on top of each other (QA M3)
		var lw := r.size.x * 0.54 - 20
		# the font fits the statement (and the card) inside the frame — EN hard slot 6 needs 3 lines (QA N3)
		var fs := 22
		var ctext := ""
		if placed.has(s):
			var pc := str(placed[s])
			ctext = "▣ " + Game.t(Game.data.clue(pc).get("text", pc), Game.data.clue(pc).get("params", {}))
		while fs > 15 and (UiKit.text_height(Game.t(BoardLogic.slot_key(s)), lw, fs) > r.size.y - 8
				or (ctext != "" and UiKit.text_height(ctext, r.size.x * 0.42 - 12, fs) > r.size.y - 8)):
			fs -= 1
		board.draw_multiline_string(font, r.position + Vector2(12, fs + 4), Game.t(BoardLogic.slot_key(s)), HORIZONTAL_ALIGNMENT_LEFT, lw, fs, 4, UiKit.INK)
		board.draw_line(r.position + Vector2(r.size.x * 0.56, 8), r.position + Vector2(r.size.x * 0.56, r.size.y - 8), Color(UiKit.WALNUT, 0.4), 2.0)
		if placed.has(s):
			var cid := str(placed[s])
			var ct := Game.t(Game.data.clue(cid).get("text", cid), Game.data.clue(cid).get("params", {}))
			board.draw_multiline_string(font, r.position + Vector2(r.size.x * 0.58, fs + 4), "▣ " + ct, HORIZONTAL_ALIGNMENT_LEFT, r.size.x * 0.42 - 12, fs, 4, Color("#1d3a7a"))
			if conclusion != "":
				board.draw_line(r.end - Vector2(0, r.size.y * 0.5), Vector2(board.size.x * 0.74, 200 + BoardLogic.CONCLUSIONS.find(conclusion) * 120), Color(0.6, 0.1, 0.1, 0.7), 2.0)
