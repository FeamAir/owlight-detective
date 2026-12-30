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
var _tabs: HBoxContainer


## The label key of a tab (texts 13.1: the chronicle is nb.timeline).
static func tab_key(t: String) -> String:
	return {"chronicle": "nb.timeline", "materials": "nb.tab.materials", "people": "nb.tab.people"}.get(t, "nb.tab." + t)


func _tab_list() -> Array:
	return ["case", "people", "clues", "chronicle", "materials", "bag"]


func _ready() -> void:
	# owner notes v3 15 (designer 6.2): bookmarks along the top — all six sections visible at once; the page below
	add_child(UiKit.dim_layer(0.55))
	var book := PanelContainer.new()
	book.add_theme_stylebox_override("panel", UiKit.paper_box())
	book.anchor_left = 0.02; book.anchor_right = 0.98; book.anchor_top = 0.03; book.anchor_bottom = 0.97
	add_child(book)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	book.add_child(vbox)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 6)
	vbox.add_child(_tabs)
	var close_b := UiKit.button(Game.t("btn.back"), 150)
	close_b.custom_minimum_size.y = UiKit.TAP
	close_b.pressed.connect(close)
	_tabs.add_child(close_b)
	for t in _tab_list():
		var b := UiKit.button(Game.t(tab_key(t)), 0.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = UiKit.TAP
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 6)
		b.set_meta("tab", t)
		b.pressed.connect(_select.bind(t))
		_tabs.add_child(b)
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	_scroll = scroll
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_content)
	Game.state.news["notebook"] = 0
	Game.state.set_flag("seen.notebook")
	_select("case")


## One viewer at a time (owner notes v3 16): a repeated tap does not stack windows.
func _open_once(ov: Control) -> void:
	for c in get_children():
		if (c is SnapshotView or c is DocumentView) and not c.is_queued_for_deletion():
			ov.queue_free()
			return
	add_child(ov)


func _select(t: String) -> void:
	if _tab != "" and _tab != t:
		Audio.play("page_turn")
	_tab = t
	for b in _tabs.get_children():
		if b.has_meta("tab"):
			(b as Button).modulate = Color(1, 1, 0.7) if str(b.get_meta("tab")) == t else Color(1, 1, 1)
	for c in _content.get_children():
		c.queue_free()
	_content.add_child(UiKit.label(Game.t(tab_key(t)), UiKit.FONT_SUB + 6, UiKit.WALNUT))
	match t:
		"case": _case()
		"people": _people()
		"materials": _materials()
		"map": _map()
		"clues": _clues()
		"chronicle": _chronicle()
		"case_questions": _case_questions()
		"bag": _bag()
		"chapter": _chapter()
		"docs": _docs()
		"snaps": _snaps()
		"codes": _codes()
		"questions": _questions()
		"signs": _signs()
		"thoughts": _list(Game.state.thoughts_log.map(func(e: Dictionary) -> String:
			return "%s — %s" % [Game.line(e["line"]), Game.t("vp." + str(e.get("vp", "")))]))
		"solved": _solved()
		"log": _list(Game.state.line_log.map(func(id: String) -> String: return "%s: %s" % [Game.speaker_name(id), Game.line(id)]))


# ------------------------------------------------------------ v2.0: the case diary

var _clue_sel := ""


## «Улики»: the list on the left, the card of the picked clue on the right (designer 6.2): where, what I saw, Clara's
## thought (pencil), what it proves (ink, only after the player's own deduction), links, status.
func _clues() -> void:
	if Game.state.clues.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
		return
	if _clue_sel == "" or not Game.state.clues.has(_clue_sel):
		_clue_sel = str(Game.state.clues[Game.state.clues.size() - 1])
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(h)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.9
	h.add_child(left)
	for id in Game.state.clues:
		var cid := str(id)
		var b := UiKit.button(("▸ " if cid == _clue_sel else "• ") + _clue_text(cid), 0.0, false)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			_clue_sel = cid
			_select("clues"))
		left.add_child(b)
	var card := VBoxContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.1
	h.add_child(card)
	for row in clue_card(_clue_sel):
		var l := UiKit.label(str(row[1]), int(row[2]), row[3])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_child(l)
	if _clue_sel == "CL-MAZE-LEGEND":           # zone 4: Tarn's drawing and its text on the card (QA zone 4 r1 К1)
		card.add_child(MazeLegendView.new().setup(Game.state.difficulty))


## The fields of a clue card: [[field, text, size, colour]…] (tests read it too).
static func clue_card(id: String) -> Array:
	var out: Array = []
	var c := Game.data.clue(id)
	out.append(["title", Game.t(Zone3.clue_text_key(Game.state, id), c.get("params", {})), UiKit.FONT_SUB, UiKit.WALNUT])
	var key := "nb.clue." + id.to_lower().replace("-", "_").replace("cl_", "cl_")
	var params: Dictionary = {}
	for k in ["rain_start", "rain_end", "gate_night"]:
		var v: Variant = Game.data.values("PZ-GATE-02", Game.state.difficulty).get(k)
		if v != null:
			params[k] = str(v)
	if id == "CL-SEDIMENT" and Game.state.has("sample.teapot"):
		params["where_key"] = "pot"
	var fields := [["where", "nb.card.where"], ["seen", "nb.card.seen"], ["thought", "nb.card.thought"]]
	for f in fields:
		var k: String = key + "." + str(f[0])
		if f[0] == "where" and params.get("where_key", "") == "pot" and Game.data.raw.get("strings", {}).has(k + "_pot"):
			k += "_pot"
		# zone 3: the thought changes with a later text (CL-WORKSHOP-SIGNS after DOC-PATH-002 — .thought2)
		if f[0] == "thought" and Zone3.clue_text_key(Game.state, id) != str(c.get("text", id)) \
				and Game.data.raw.get("strings", {}).has(k + "2"):
			k += "2"
		if Game.data.raw.get("strings", {}).has(k):
			out.append([f[0], "%s: %s" % [Game.t(str(f[1])), Game.t(k, params)], UiKit.FONT_UI - 6,
				UiKit.INK.lightened(0.25) if f[0] == "thought" else UiKit.INK])
	var after: Variant = Game.data.raw.get("diary", {}).get("clue_proves_after", {}).get(id)
	var pk := key + ".proves"
	if after != null and Game.state.has(str(after)) and Game.data.raw.get("strings", {}).has(pk) and Game.t(pk, params) != "—":
		out.append(["proves", "%s: %s" % [Game.t("nb.card.proves"), Game.t(pk, params)], UiKit.FONT_UI - 4, UiKit.WALNUT])
		out.append(["status", "%s: %s" % [Game.t("nb.card.status"), Game.t("nb.status.proves")], UiKit.FONT_UI - 8, UiKit.INK])
	else:
		out.append(["status", "%s: %s" % [Game.t("nb.card.status"), Game.t("nb.status.fact")], UiKit.FONT_UI - 8, UiKit.INK])
	var links: Array = []
	var pr: Dictionary = Game.state.puzzle_progress.get("PZ-CASE-01", {})
	var v := Game.data.values("PZ-CASE-01", Game.state.difficulty)
	for who in Array(pr.get("refuted", [])):
		if id in Array(v.get("versions_def", {}).get(who, {}).get("refute", [])):
			links.append(Game.t("nb.link.refuted", {"who": Game.t("speaker." + str(who))}))
	if not links.is_empty():
		out.append(["links", "%s: %s" % [Game.t("nb.card.links"), "; ".join(links)], UiKit.FONT_UI - 8, UiKit.INK])
	return out


## «Хроника ночи» 19:00 → 10:00: hours as rows; a found event stands at its hour, the empty hours are «?».
func _chronicle() -> void:
	_text(Game.t("chron.title"), UiKit.WALNUT, UiKit.FONT_SUB)
	for row in chronicle_rows():
		var known: bool = str(row[1]) != ""
		_text("%s   %s" % [row[0], row[1] if known else Game.t("chron.gap")], UiKit.INK if known else UiKit.FOG.darkened(0.2),
			UiKit.FONT_UI - 4 if known else UiKit.FONT_UI - 8)


## [[time, text]…]: every hour of the night (empty — not known) and the found events at their time.
static func chronicle_rows() -> Array:
	var ch: Dictionary = Game.data.raw.get("diary", {}).get("chronicle", {})
	var found: Array = []
	var untimed: Array = []
	for e in ch.get("events", []):
		if not Game.state.cond_ok(e.get("when")):
			continue
		var at := _chron_time(str(e.get("at", "")))
		var txt := Game.t(str(e.get("text", "")))
		if e.has("until"):
			txt = "%s %s–%s" % [txt, at, _chron_time(str(e["until"]))]
		if at == "":
			untimed.append(["…", txt])
		else:
			found.append([at, txt])
	var out: Array = []
	var h := int(str(ch.get("from", "19:00")).split(":")[0])
	var end_h := int(str(ch.get("to", "10:00")).split(":")[0])
	while true:
		var hh := "%02d" % h
		# QA full-run r1 Н-1: inside an hour by the minutes («22:00 Ида…» before «22:15 доктор…»), ties in data order
		var hour: Array = []
		for i in found.size():
			if str(found[i][0]).begins_with(hh + ":"):
				hour.append([str(found[i][0]), i])
		hour.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
		for k in hour:
			out.append(found[k[1]])
		var any := not hour.is_empty()
		if not any:
			out.append([hh + ":00", ""])
		if h == end_h:
			break
		h = (h + 1) % 24
	out.append_array(untimed)
	return out


static func _chron_time(at: String) -> String:
	if at.begins_with("values."):
		var parts := at.substr(7).split(".", false, 1)
		return str(Game.data.values(parts[0], Game.state.difficulty).get(parts[1], ""))
	return at


## «Вопросы дела»: what the case asks now; the player's report closes them (struck through).
func _case_questions() -> void:
	var rows := 0
	for q in Game.data.raw.get("diary", {}).get("case_questions", []):
		if not Game.state.cond_ok(q.get("when")):
			continue
		rows += 1
		var closed := q.get("closed_by") != null and Game.state.has(str(q["closed_by"]))
		_text(("✓ " if closed else "? ") + Game.t(str(q["id"])), UiKit.INK.lightened(0.35) if closed else UiKit.INK)
	for q in Game.state.open_questions():
		rows += 1
		_text("? " + Game.t(str(Game.data.question(q).get("text", q))), UiKit.INK)
	if rows == 0:
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))


## «Сумка» inside the notebook (designer 6.4): what Clara carries; used things stay, marked.
func _bag() -> void:
	if Game.state.inventory.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
	var g := GridContainer.new()
	g.columns = 4
	_content.add_child(g)
	for it in Game.state.inventory:
		var d := Game.data.item(str(it))
		var v := VBoxContainer.new()
		v.custom_minimum_size = Vector2(170, 150)
		var tr := TextureRect.new()
		tr.texture = Game.data.item_texture(str(it))
		tr.custom_minimum_size = Vector2(96, 96)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(tr)
		v.add_child(UiKit.label(Game.t(str(d.get("name_key", it))), UiKit.FONT_UI - 10, UiKit.INK))
		g.add_child(v)


## «Глава 1. Ночь на 15 октября» — the certified report in ink.
func _chapter() -> void:
	_text(Game.t("nb.chapter1.title"), UiKit.WALNUT, UiKit.FONT_SUB)
	var v := Game.data.values("PZ-CASE-01", Game.state.difficulty)
	var fills: Dictionary = Game.state.chapter
	for para in BoardLogic.paragraphs(v):
		var p := str(para)
		if p != "verdict":
			_text(Game.t("pz.case01.%s.title" % p), UiKit.WALNUT, UiKit.FONT_UI - 2)
		for b in BoardLogic.blanks(v, p, Game.state.difficulty, Game.state.clues):
			var tpl := Game.t("pz.case01.s." + str(b["sentence"]))
			var got := str(fills.get(b["key"], ""))
			if got == "" and not Array(b["answer"]).is_empty():
				got = str(b["answer"][0])
			_text(tpl.replace("{gap}", BoardScreen.chip_label(str(b["type"]), got) if got != "" else "—"), UiKit.INK, UiKit.FONT_UI - 6)
	_text(Game.t("pz.case01.s.verdict_after"), UiKit.INK, UiKit.FONT_UI - 4)
	_text(Game.t("nb.chapter1.sign"), UiKit.INK.lightened(0.3), UiKit.FONT_UI - 8)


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
	var txt := Game.t(Zone3.clue_text_key(Game.state, id), params)
	# zone 5 (QA r1 М-3, Н-6): a code card names its signs, in order, from the values (params_from: values.<PZ>.<key>)
	var pf := str(c.get("params_from", ""))
	if pf.begins_with("values."):
		var arr: Variant = Game.data.value_path(pf.trim_prefix("values."), Game.state.difficulty)
		if arr is Array and not (arr as Array).is_empty():
			var names: Array = (arr as Array).map(func(sg: Variant) -> String: return Game.t("sign." + str(sg)))
			txt += ": " + " · ".join(PackedStringArray(names))
	return txt


func _case() -> void:
	for k in ["UI-CASE-01", "UI-CASE-02", "UI-CASE-03"]:
		_text(Game.t(k), UiKit.WALNUT)
	_board_button()
	_board2_button()
	var goals := Game.state.active_goals()
	if not goals.is_empty():
		# the current text of a goal (text_when: «what and where» on easy / normal — spec 2.3, 13.2 п. 6)
		_text(Game.t("nb.goal") + ": " + Game.t(SolveFlow.goal_text_key(Game.state, goals[0])), UiKit.INK, UiKit.FONT_SUB)
		for g in goals.slice(1):
			_text("   " + Game.t("nb.side_goals") + ": " + Game.t(SolveFlow.goal_text_key(Game.state, g)), UiKit.INK.lightened(0.2), UiKit.FONT_UI - 4)
	# the case page (designer 6): questions of the case, chapter 1 once certified, the map of the house
	_text(Game.t("nb.tab.case_questions"), UiKit.WALNUT, UiKit.FONT_SUB)
	_case_questions()
	if Game.state.has("chapter.case01"):
		_chapter()
	# «Страница дела» (notebook.yaml casepage): one or two sentences in ink after each step, in the order of the list
	var entries := casepage_entries(Game.state)
	if not entries.is_empty():
		_text(Game.t("nb.tab.casepage"), UiKit.WALNUT, UiKit.FONT_SUB)
		for k in entries:
			_text(Game.t(str(k)), UiKit.INK, UiKit.FONT_UI - 6)
	# «Поля Клары» (notebook.yaml margin_notes): pencilled thoughts, in the order of the list
	var notes := margin_notes(Game.state)
	if not notes.is_empty():
		_text(Game.t("pz.kit02.margin"), UiKit.WALNUT, UiKit.FONT_SUB)
		for k in notes:
			_text("— " + Game.t(str(k)), UiKit.INK.lightened(0.25), UiKit.FONT_UI - 6)
	var mb := UiKit.button(Game.t("nb.tab.map"), 300)
	mb.pressed.connect(func() -> void: _select("map"))
	_content.add_child(mb)


## «Страница дела»: the nb.casepage.* keys whose condition holds now, in the order of notebook.yaml; service entries
## (a note for the writer, e.g. «chapter 1 — the certified report») are not shown (tests read it too).
static func casepage_entries(st: GameState) -> Array:
	var out: Array = []
	for n in st.data.raw.get("diary", {}).get("casepage", []):
		if not bool(n.get("service", false)) and st.cond_ok(n.get("when")):
			out.append(str(n.get("text", "")))
	return out


## «Поля Клары»: the nb.margin.* keys whose condition holds now, in the order of notebook.yaml (tests read it too).
static func margin_notes(st: GameState) -> Array:
	var out: Array = []
	for n in st.data.raw.get("diary", {}).get("margin_notes", []):
		if st.cond_ok(n.get("when")):
			out.append(str(n.get("text", "")))
	return out


func _docs() -> void:
	if Game.state.documents.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
	for id in Game.state.documents:
		var b := UiKit.button(Game.t(Game.data.document(id).get("title", id)))
		b.pressed.connect(func() -> void: _open_once(DocumentView.new().setup(id)))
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
		if int(d["number"]) == 8 and not Game.state.clues.has("CL-SIGNS-3"):
			continue                       # zone 9: the Wave is known only from the nursery's sign rose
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


## Zone 4: the board CASE-02 «Юлиан и доктор» (slice-04-spec 6.8) opens from «Дело» once it can be played (G-14);
## zone 6: the board CASE-03 «Кто такая Ида» (slice-06-spec 6.5, G-22) — the same way.
func _board2_button() -> void:
	# zone 9: the grid «Две утечки», the board; zone 13: the page «Обвинение» (CASE-05, after Felix's scene)
	for pz in ["PZ-CASE-02", "PZ-CASE-03", "PZ-BOUD-03", "PZ-CASE-04", "PZ-CASE-05"]:
		var id := str(pz)
		var node := Game.data.node(id)
		if node.is_empty() or Game.state.is_solved(id) or not Game.state.requirements_met(node):
			continue
		var tk := "pz.title." + id if id == "PZ-CASE-05" else "pz.%s.title" % id.substr(3).replace("-", "").to_lower()
		var b := UiKit.button(Game.t(tk), 0.0, true)
		b.custom_minimum_size.y = UiKit.BIG_TAP
		b.pressed.connect(func() -> void:
			open_puzzle.emit(id)
			close())
		_content.add_child(b)


## Snapshots: a tap opens the picture; every snapshot can be turned (snaps.rotate — spec 7.2).
func _snaps() -> void:
	if Game.state.snapshots.is_empty():
		_text(Game.t("nb.empty"), UiKit.FOG.darkened(0.3))
	for id in Game.state.snapshots:
		var b := UiKit.button(Game.t(Game.data.snapshot(id).get("title", id)))
		b.pressed.connect(func() -> void: _open_once(SnapshotView.new().setup(id)))
		_content.add_child(b)


# ------------------------------------------------------------ owner notes v3 15: «Люди» and «Материалы»

var _mat_filter := "docs"


## «Материалы» = documents + snapshots + codes (+ signs), one filter row of chips.
func _materials() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_content.add_child(row)
	var filters: Array = ["docs", "snaps", "codes"]
	if Game.state.difficulty == "easy" or Game.state.clues.has("CL-SIGNS-1"):
		filters.append("signs")
	for f in filters:
		var b := UiKit.button(Game.t("nb.tab." + str(f)), 0.0)
		b.modulate = Color(1, 1, 0.7) if f == _mat_filter else Color(1, 1, 1)
		b.pressed.connect(func() -> void:
			_mat_filter = str(f)
			_select("materials"))
		row.add_child(b)
	match _mat_filter:
		"docs": _docs()
		"snaps": _snaps()
		"codes": _codes()
		"signs": _signs()


## «Люди»: what each person said (facts), and the player's own mark «Подозреваю» — never evaluated by the game.
func _people() -> void:
	for pid in Game.data.ids("people"):
		var p := Game.data.people_entry(pid)
		var facts: Array = []
		for ln in p.get("facts", []):
			if Game.state.has("line." + ln):
				facts.append(Game.t("doc.letter.title") if Game.data.line(ln).get("style") == "letter" else Game.line(ln))
		for fk in p.get("fact_keys", []):
			if Game.state.cond_ok(fk.get("when")):
				facts.append(Game.t(str(fk["key"])))
		if pid == "HALD" and facts.is_empty():
			continue                                # zone 11: the inspector — only after the call (6.8)
		var head := HBoxContainer.new()            # everyone met is listed — the mark is the player's own
		head.add_theme_constant_override("separation", 24)
		var name_key := str(p["name_key"])
		for nw in p.get("name_when", []):           # zone 6: Ida's full name only after her confession (EV-IDA-CONF)
			if Game.state.cond_ok(nw.get("when")):
				name_key = str(nw["key"])
				break
		var nl := UiKit.label(Game.t(name_key), UiKit.FONT_SUB, UiKit.WALNUT)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL     # r5 (QA №6): a wrapped label in an HBox needs width
		nl.custom_minimum_size.x = 240
		nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(nl)
		if not pid in ["TARN", "HALD"]:             # zone 11: the inspector is not a suspect
			var on := Game.state.has("suspect." + pid)
			var sb := UiKit.button(("◉ " if on else "○ ") + Game.t("nb.suspect"), 0.0)
			sb.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
			sb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sb.custom_minimum_size = Vector2(260, UiKit.TAP)
			sb.pressed.connect(func() -> void:
				if Game.state.has("suspect." + pid):
					Game.state.flags.erase("suspect." + pid)
				else:
					Game.state.set_flag("suspect." + pid)
				_select("people"))
			head.add_child(sb)
		_content.add_child(head)
		for f in facts:
			_text("   — " + str(f).get_slice("\n", 0), UiKit.INK.lightened(0.15), UiKit.FONT_UI - 4)
