class_name NotebookPanel
extends Overlay
## Clara's notebook (дизайн 3.8, spec 7.2): tabs on the left, content on the right.
## Map page = the zone map (MapView), for orientation only (no travel, owner 29.11 п. 21).
## Not in slice build yet: "my notes", highlighting into Codes on normal/hard, compare mode.

signal open_puzzle(pz: String)           # zone 2: the case board CASE-01 lives in the notebook

var _tab := "case"
var _content: VBoxContainer
var _scroll: ScrollContainer
var map_view: MapView
var _tabs: VBoxContainer


func _tab_list() -> Array:
	var t: Array = ["case", "map", "clues", "docs", "snaps", "codes", "questions"]
	if Game.state.difficulty == "easy" or Game.state.clues.has("CL-SIGNS-1"):   # zone 2: Н и С — с CL-SIGNS-1
		t.append("signs")
	if Game.state.difficulty != "hard":
		t.append("thoughts")
	t.append_array(["solved", "log"])
	return t


func _ready() -> void:
	add_child(UiKit.dim_layer(0.55))
	var book := PanelContainer.new()
	book.add_theme_stylebox_override("panel", UiKit.paper_box())
	book.anchor_left = 0.03; book.anchor_right = 0.97; book.anchor_top = 0.04; book.anchor_bottom = 0.96
	add_child(book)
	var h := HBoxContainer.new()
	book.add_child(h)
	var tab_scroll := TouchScroll.new()
	tab_scroll.custom_minimum_size = Vector2(330, 0)
	tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(tab_scroll)
	_tabs = VBoxContainer.new()
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_scroll.add_child(_tabs)
	var close_b := UiKit.button(Game.t("btn.back"))
	close_b.pressed.connect(close)
	_tabs.add_child(close_b)
	for t in _tab_list():
		var b := UiKit.button(Game.t("nb.tab." + t))
		b.pressed.connect(_select.bind(t))
		_tabs.add_child(b)
	var scroll := TouchScroll.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(scroll)
	_scroll = scroll
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_content)
	Game.state.news["notebook"] = 0
	Game.state.set_flag("seen.notebook")
	_select("case")


func _select(t: String) -> void:
	if _tab != "" and _tab != t:
		Audio.play("page_turn")
	_tab = t
	for c in _content.get_children():
		c.queue_free()
	_content.add_child(UiKit.label(Game.t("nb.tab." + t), UiKit.FONT_SUB + 6, UiKit.WALNUT))
	match t:
		"case": _case()
		"map": _map()
		"clues": _list(Game.state.clues.map(func(id: String) -> String: return _clue_text(id)))
		"docs": _docs()
		"snaps": _snaps()
		"codes": _codes()
		"questions": _questions()
		"signs": _signs()
		"thoughts": _list(Game.state.thoughts_log.map(func(e: Dictionary) -> String:
			return "%s — %s" % [Game.line(e["line"]), Game.t("vp." + str(e.get("vp", "")))]))
		"solved": _solved()
		"log": _list(Game.state.line_log.map(func(id: String) -> String: return "%s: %s" % [Game.speaker_name(id), Game.line(id)]))


func _map() -> void:
	map_view = MapView.new()
	map_view.custom_minimum_size = Vector2(0, maxf(360.0, _scroll.size.y - 80.0))
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(map_view)
	_text(Game.t("map.hint"), UiKit.INK.lightened(0.15), UiKit.FONT_UI - 4)


func _text(s: String, color: Color = UiKit.INK, size: int = UiKit.FONT_UI) -> void:
	var l := UiKit.label(s, size, color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(l)


func _list(rows: Array) -> void:
	if rows.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
	for r in rows:
		_text("• " + str(r))


func _clue_text(id: String) -> String:
	var c := Game.data.clue(id)
	var params: Dictionary = c.get("params", {})
	return Game.t(c.get("text", id), params)


func _case() -> void:
	for k in ["UI-CASE-01", "UI-CASE-02", "UI-CASE-03"]:
		_text(Game.t(k), UiKit.WALNUT)
	_board_button()
	var goals := Game.state.active_goals()
	if not goals.is_empty():
		# the current text of a goal (text_when: «what and where» on easy / normal — spec 2.3, 13.2 п. 6)
		_text(Game.t("nb.goal") + ": " + Game.t(SolveFlow.goal_text_key(Game.state, goals[0])), UiKit.INK, UiKit.FONT_SUB)
		for g in goals.slice(1):
			_text("   " + Game.t("nb.side_goals") + ": " + Game.t(SolveFlow.goal_text_key(Game.state, g)), UiKit.INK.lightened(0.2), UiKit.FONT_UI - 4)
	_text(Game.t("nb.people"), UiKit.WALNUT, UiKit.FONT_SUB)
	for pid in Game.data.ids("people"):
		var p := Game.data.people_entry(pid)
		var facts: Array = []
		for ln in p.get("facts", []):
			if Game.state.has("line." + ln):
				if Game.data.line(ln).get("style") == "letter":
					facts.append(Game.t("doc.letter.title"))
				else:
					facts.append(Game.line(ln))
		for fk in p.get("fact_keys", []):          # zone 2: facts as strings (fact.*) once their line sounded
			if Game.state.cond_ok(fk.get("when")):
				facts.append(Game.t(str(fk["key"])))
		if facts.is_empty():
			continue
		_text("%s:" % Game.t(p["name_key"]), UiKit.INK, UiKit.FONT_UI)
		for f in facts:
			_text("   — " + f.get_slice("\n", 0), UiKit.INK.lightened(0.15), UiKit.FONT_UI - 4)


func _docs() -> void:
	if Game.state.documents.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
	for id in Game.state.documents:
		var b := UiKit.button(Game.t(Game.data.document(id).get("title", id)))
		b.pressed.connect(func() -> void: add_child(DocumentView.new().setup(id)))
		_content.add_child(b)


func _codes() -> void:
	var rows: Array = []
	for id in Game.state.codes:
		var c := Game.data.code(id)
		var src: Variant = Game.data.value_path(str(c.get("from", "")).trim_prefix("values."), Game.state.difficulty)
		var txt := ""
		match c.get("kind", ""):
			"signs":
				txt = ", ".join(Array(src).map(func(s: String) -> String: return Game.t("sign." + s)))
			"sign_levels":
				var parts: Array = []
				for s in Dictionary(src):
					parts.append("%s %d" % [Game.t("sign." + s), int(src[s])])
				txt = ", ".join(parts)
			"melody":                          # zone 2: LL-3 — the notes are shapes and colours (drawn), here counted
				txt = Game.t("code.melody.fmt", {"n": Array(src).size()}) if typeof(src) == TYPE_ARRAY else ""
			"text":
				txt = str(src)
			"ticket":
				var v := Game.data.values("PZ-GATE-03", Game.state.difficulty)
				var dm := ClockLockLogic.duration(v)
				var dur := "%d:%02d" % [dm / 60, dm % 60]
				txt = Game.t("code.ticket.fmt", {"departure": v.get("departure", ""), "duration": dur})
		rows.append("%s: %s" % [Game.t(c.get("title", id)), txt])
	_list(rows)


func _questions() -> void:
	var rows: Array = []
	for q in Game.state.open_questions():
		var qd := Game.data.question(q)
		var mark := ""
		if Game.state.difficulty == "easy" and qd.get("easy_mark") == "may_be_useful":
			mark = " " + Game.t("nb.may_be_useful")
		var row := Game.t(qd["text"]) + mark
		for nt in qd.get("notes", []):            # zone 2: pencilled notes under a question (q.barrel.line2, q.prints.note)
			if Game.state.difficulty != "hard" and Game.state.cond_ok(nt.get("when")):
				row += "\n   " + Game.t(str(nt["text"]))
		rows.append(row)
	_list(rows)


func _signs() -> void:
	for s in Game.data.ids("signs"):
		var d := Game.data.sign_def(s)
		_text("%s — %d" % [Game.t("sign." + s), int(d["number"])])


func _solved() -> void:
	var rows: Array = []
	for pz in Game.state.solved_order:
		var text := PuzzleRules.logic_text(pz, Game.state.difficulty, Game.lang(), Game.data,
			{"owned": Game.state.clues, "s1_card": str(Game.state.puzzle_stats.get(pz, {}).get("s1_card", ""))})
		rows.append("%s: %s" % [Game.t("pz.title." + pz), text])
	_list(rows)


## Zone 2: the case board (CASE-01, spec 5.11) opens from «Дело» once S-08 is there or the board can be played.
func _board_button() -> void:
	var node := Game.data.node("PZ-CASE-01")
	if node.is_empty() or Game.state.is_solved("PZ-CASE-01"):
		return
	var ready := Game.state.requirements_met(node)
	if not ready and not Game.state.has("seen.board_cards3"):
		return
	var b := UiKit.button(Game.t("pz.board.open") if ready else Game.t("pz.board.locked"), 0.0, ready)
	b.custom_minimum_size.y = UiKit.BIG_TAP
	b.disabled = not ready
	b.pressed.connect(func() -> void:
		open_puzzle.emit("PZ-CASE-01")
		close())
	_content.add_child(b)


## Snapshots: a tap opens the picture; every snapshot can be turned (snaps.rotate — spec 7.2).
func _snaps() -> void:
	if Game.state.snapshots.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
	for id in Game.state.snapshots:
		var b := UiKit.button(Game.t(Game.data.snapshot(id).get("title", id)))
		b.pressed.connect(func() -> void: add_child(SnapshotView.new().setup(id)))
		_content.add_child(b)
