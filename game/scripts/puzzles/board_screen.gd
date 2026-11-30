class_name BoardScreen
extends Zone2PuzzleScreen
## PZ-CASE-01 (T20) «Ушёл ли Тарн сам?» v2.0 (slice-02-spec 5.11 v2, designer 6.5) — the case page of the notebook,
## built from the player's own clues; no «N of M», no short list of answers:
##   stage 1 «Версии дома» — portraits of the versions that were heard (an unasked one: «Ещё не спрашивала»); tap a
##     phrase, then a clue on the right → «Возразить». Julian (hard): first «Свести» two clues into the inference;
##   stage 2 «Отчёт Клары» — «Отчёт для "Атласа". Ночь на 15 октября»: tap a blank, then a chip of its type on the
##     right (only what was found); «Заверить» a paragraph (easy, normal) or «Проверить отчёт» (hard).
## Easy — no price, Clara names the phrase / paragraph (FB-CASE01-T*, -P*); normal / hard — «Неверно» + FB-CASE01-N /
## -R, −1 «уверенности» (5 / 3), at zero the current stage starts over. The certified report becomes chapter 1 of the
## notebook (nb.chapter1.title). Logic — BoardLogic.

var pr: Dictionary = {}
var sel_who := ""                  # stage 1: the version and the phrase picked
var sel_phrase := ""
var sel_clue := ""
var combine_pick: Array = []       # Julian: the two clues to put together
var sel_blank := ""                # stage 2: the blank picked ("p1.dry")
var _left: VBoxContainer
var _right: VBoxContainer
var _right_title: Label
var _go: Button


func _setup_puzzle() -> void:
	set_background("")
	set_title(Game.t("pz.case01.title"))
	pr = progress(BoardLogic.new_progress())
	if not pr.has("refuted"):              # an old save (v1.0 slots): start over
		pr = BoardLogic.new_progress()
		Game.state.puzzle_progress[pz] = pr
	var paper := Panel.new()
	paper.anchor_left = 0.01; paper.anchor_right = 0.70; paper.anchor_top = 0.19; paper.anchor_bottom = 0.84
	paper.add_theme_stylebox_override("panel", UiKit.paper_box())
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	var sc := TouchScroll.new()
	sc.anchor_left = 0.02; sc.anchor_right = 0.69; sc.anchor_top = 0.2; sc.anchor_bottom = 0.83
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	_left = VBoxContainer.new()
	_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left.add_theme_constant_override("separation", 10)
	sc.add_child(_left)
	var rv := VBoxContainer.new()
	rv.anchor_left = 0.71; rv.anchor_right = 0.99; rv.anchor_top = 0.19; rv.anchor_bottom = 0.84
	add_child(rv)
	_right_title = UiKit.label("", UiKit.FONT_UI - 6, UiKit.LAMP)
	rv.add_child(_right_title)
	var rsc := TouchScroll.new()
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(rsc)
	var pad := MarginContainer.new()          # the scroll bar beside the cards, not on their text
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 30)
	rsc.add_child(pad)
	_right = VBoxContainer.new()
	_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right.add_theme_constant_override("separation", 8)
	pad.add_child(_right)
	_go = add_action_button(Game.t("pz.case01.object"), 300)
	_go.pressed.connect(go)


func _ready() -> void:
	multi_stage = true
	super._ready()
	add_reset_button()
	rebuild()


func stage() -> int:
	return int(pr["stage"])


static func chip_label(type: String, chip: String) -> String:
	if type == "clue":
		var c := Game.data.clue(chip)
		return Game.t(str(c.get("text", chip)), c.get("params", {}))
	if type == "time":
		return chip
	return Game.t("pz.case01.chip." + chip)


func _clear(box: Container) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _btn(text: String, on: bool, cb: Callable, size: int = UiKit.FONT_UI - 8) -> Button:
	var b := UiKit.button(text, 0.0, false)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 64)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", size)
	b.modulate = Color(1, 1, 0.7) if on else Color(1, 1, 1)
	b.pressed.connect(cb)
	return b


func rebuild() -> void:
	_clear(_left)
	_clear(_right)
	if stage() == 1:
		_build_versions()
	else:
		_build_report()
	refresh_reset()


# ------------------------------------------------------------ stage 1: the versions

func _build_versions() -> void:
	set_title(Game.t("pz.case01.title") + " · " + Game.t("pz.case01.versions"))
	for who in BoardLogic.versions(_v):
		var w := str(who)
		var head := UiKit.label(Game.t("pz.case01.ver.%s.title" % w.to_lower()), UiKit.FONT_UI - 2, UiKit.WALNUT)
		_left.add_child(head)
		if not BoardLogic.heard(Game.state, _v, w):
			_left.add_child(UiKit.label("— " + Game.t("pz.case01.not_asked"), UiKit.FONT_UI - 8, UiKit.INK))
			continue
		if pr["refuted"].has(w):
			head.text += "  ✓ " + Game.t("pz.case01.refuted")
		for ph in Array(BoardLogic.vdef(_v, w).get("phrases", [])):
			var p := str(ph)
			var q: Array = ["«", "»"] if Game.lang() == "ru" else ["\u201c", "\u201d"]   # EN quotes (QA pass 3 N5)
			var t: String = str(q[0]) + Game.t("pz.case01.ver.%s.%s" % [w.to_lower(), p]) + str(q[1])
			var done: bool = pr["refuted"].has(w)
			var b := _btn(t, w == sel_who and p == sel_phrase, pick_phrase.bind(w, p))
			b.disabled = done
			if done and p == str(BoardLogic.vdef(_v, w).get("wrong", "")):
				b.text = "✗ " + t
			_left.add_child(b)
	_right_title.text = Game.t("nb.tab.clues")
	var pool := BoardLogic.pool(Game.state, pr)
	if pool.is_empty():
		_right.add_child(UiKit.label(Game.t("pz.case01.empty_pool"), UiKit.FONT_UI - 8, UiKit.IVORY))
	for c in pool:
		var cid := str(c)
		var on := cid == sel_clue or combine_pick.has(cid)
		_right.add_child(_btn(chip_label("clue", cid), on, pick_clue.bind(cid), UiKit.FONT_UI - 10))
	if _needs_combine() and Array(pr["inferred"]).is_empty():
		_right.add_child(_btn("⊕ " + Game.t("pz.case01.combine"), false, do_combine))
	_go.text = Game.t("pz.case01.object")
	_go.disabled = sel_phrase == "" or sel_clue == ""


func _needs_combine() -> bool:
	for who in BoardLogic.versions(_v):
		if BoardLogic.vdef(_v, str(who)).has("two_step") and BoardLogic.heard(Game.state, _v, str(who)):
			return true
	return false


func pick_phrase(who: String, phrase: String) -> void:
	if _done or locked():
		return
	sel_who = who
	sel_phrase = phrase
	hide_card()
	rebuild()


## A clue on the right: the clue of the objection; with «Свести» on hard, also one of the two to put together.
func pick_clue(cid: String) -> void:
	if _done or locked():
		return
	sel_clue = cid
	if _needs_combine():
		if combine_pick.has(cid):
			combine_pick.erase(cid)
		else:
			combine_pick.append(cid)
			if combine_pick.size() > 2:
				combine_pick.pop_front()
	rebuild()


## Julian (hard): put the two picked clues together.
func do_combine() -> void:
	if combine_pick.size() != 2:
		show_card("", Game.t("pz.case01.combine"), UiKit.LAMP)
		return
	var r := BoardLogic.combine(_v, pr, str(combine_pick[0]), str(combine_pick[1]))
	combine_pick = []
	if r["ok"]:
		Game.state.give(str(r["infer"]))
		Audio.play("pen_mark")
		show_card("", Game.t(str(Game.data.clue(str(r["infer"])).get("text", r["infer"]))), UiKit.LAMP)
		sel_clue = str(r["infer"])
	else:
		_wrong_case(r["rule"])
	rebuild()


## «Возразить» / «Заверить» / «Проверить отчёт».
func go() -> void:
	if _done or locked():
		return
	if stage() == 1:
		object(sel_who, sel_phrase, sel_clue)
	elif str(_v.get("check", "per_paragraph")) == "whole_report":
		check_report()
	else:
		certify(_open_para())


func object(who: String, phrase: String, clue: String) -> void:
	if who == "" or phrase == "" or clue == "":
		return
	var r := BoardLogic.object(_v, pr, who, phrase, clue)
	if r["ok"]:
		Audio.play("pen_mark")
		show_card("", Game.t("pz.case01.refuted") + ": " + Game.t("pz.case01.ver.%s.title" % who.to_lower()), UiKit.LAMP)
		sel_who = ""; sel_phrase = ""; sel_clue = ""
		Game.autosave()
		if stage() == 2:
			stage_done("")
	else:
		_wrong_case(r["rule"])
	rebuild()


func _wrong_case(rule: String) -> void:
	# Julian's first wrong at the second step only (FB-CASE01-T6 — spec: on the first error of that step)
	if rule == "julian_step" and Game.state.has("seen.case01_t6"):
		rule = "version_wrong_clue"
	if rule == "julian_step":
		Game.state.set_flag("seen.case01_t6")
	wrong(rule)


func _on_confidence_reset() -> void:
	BoardLogic.reset_stage(pr)
	sel_who = ""; sel_phrase = ""; sel_clue = ""; sel_blank = ""; combine_pick = []
	rebuild()


# ------------------------------------------------------------ stage 2: the report

func _open_para() -> String:
	for p in BoardLogic.paragraphs(_v):
		if not pr["stamped"].has(p):
			return str(p)
	return ""


func _build_report() -> void:
	set_title(Game.t("pz.case01.title") + " · " + Game.t("pz.case01.report"))
	_left.add_child(UiKit.label(Game.t("pz.case01.report.title"), UiKit.FONT_UI - 2, UiKit.WALNUT))
	var owned: Array = Game.state.clues
	for para in BoardLogic.paragraphs(_v):
		var p := str(para)
		if p != "verdict":
			var head := UiKit.label(Game.t("pz.case01.%s.title" % p), UiKit.FONT_UI - 6, UiKit.WALNUT)
			if pr["stamped"].has(p):
				head.text += "   ▣ " + Game.t("pz.case01.stamp")
			_left.add_child(head)
		for b in BoardLogic.blanks(_v, p, level(), owned):
			_left.add_child(_sentence(b, pr["stamped"].has(p)))
		if p == "verdict" and pr["stamped"].has(p):
			_left.add_child(UiKit.label(Game.t("pz.case01.s.verdict_after"), UiKit.FONT_UI - 6, UiKit.INK))
	# the chips of the picked blank
	var bdef := _blank_def(sel_blank)
	_right_title.text = Game.t("pz.case01.report")
	if not bdef.is_empty():
		for c in BoardLogic.chips(_v, str(bdef["type"]), Game.state, pr):
			_right.add_child(_btn(chip_label(str(bdef["type"]), str(c)), str(pr["fills"].get(sel_blank, "")) == str(c),
				fill.bind(sel_blank, str(c)), UiKit.FONT_UI - 10))
	var whole := str(_v.get("check", "per_paragraph")) == "whole_report"
	_go.text = Game.t("pz.case01.check") if whole else Game.t("pz.case01.certify")
	_go.disabled = _open_para() == "" or not _para_full(_open_para() if not whole else "")


func _blank_def(key: String) -> Dictionary:
	if key == "":
		return {}
	var para := key.split(".")[0]
	for b in BoardLogic.blanks(_v, para, level(), Game.state.clues):
		if str(b["key"]) == key:
			return b
	return {}


## Every blank of a paragraph ("" — of the whole report) is filled.
func _para_full(para: String) -> bool:
	for p in BoardLogic.paragraphs(_v):
		if para != "" and str(p) != para:
			continue
		for b in BoardLogic.blanks(_v, str(p), level(), Game.state.clues):
			if str(b["key"]) != "" and str(pr["fills"].get(b["key"], "")) == "":
				return false
	return true


func _sentence(b: Dictionary, stamped: bool) -> Control:
	var tpl := Game.t("pz.case01.s." + str(b["sentence"]))
	if str(b["key"]) == "":
		return UiKit.label(tpl, UiKit.FONT_UI - 8, UiKit.INK)
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 8)
	var parts := tpl.split("{gap}")
	_words(flow, parts[0])
	var key := str(b["key"])
	var got := str(pr["fills"].get(key, ""))
	var shape: String = {"clue": "▭", "time": "◷", "when": "↔", "place": "⌂", "person": "☺", "person_teapot": "☺",
		"date": "▦", "choice_tracks": "↺", "choice_verdict": "?"}.get(str(b["type"]), "…")
	var txt: String = chip_label(str(b["type"]), got) if got != "" else "%s ______" % shape
	var btn := UiKit.button(txt, 0.0, false)
	btn.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
	btn.custom_minimum_size = Vector2(120, 52)
	btn.modulate = Color(1, 1, 0.7) if key == sel_blank else Color(1, 1, 1)
	btn.disabled = stamped
	btn.pressed.connect(pick_blank.bind(key))
	flow.add_child(btn)
	if parts.size() > 1:
		_words(flow, parts[1])
	return flow


## A sentence of the report flows word by word around its blank (RU and EN alike).
func _words(flow: HFlowContainer, text: String) -> void:
	for w in text.split(" ", false):
		var l := UiKit.label(w, UiKit.FONT_UI - 8, UiKit.INK)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		flow.add_child(l)


func pick_blank(key: String) -> void:
	if _done or locked():
		return
	sel_blank = key
	hide_card()
	rebuild()


func fill(key: String, chip: String) -> void:
	if _done or locked() or key == "":
		return
	pr["fills"][key] = chip
	# the next empty blank of the same paragraph gets the focus
	var para := key.split(".")[0]
	sel_blank = ""
	for b in BoardLogic.blanks(_v, para, level(), Game.state.clues):
		if str(b["key"]) != "" and str(pr["fills"].get(b["key"], "")) == "":
			sel_blank = str(b["key"])
			break
	rebuild()


func certify(para: String) -> void:
	if para == "":
		return
	var r := BoardLogic.check_para(_v, pr, para, level(), Game.state.clues)
	if r["ok"]:
		Game.state.set_flag("report." + para)      # the notebook: the case question of this paragraph is closed
		Audio.play("pen_mark")
		Game.autosave()
		if BoardLogic.solved(pr):
			_finish_board()
			return
		show_card("", Game.t("pz.case01.stamp"), UiKit.LAMP)
	else:
		_wrong_report(r)
	rebuild()


func check_report() -> void:
	var r := BoardLogic.check_report(_v, pr, level(), Game.state.clues)
	if r["ok"]:
		for p in BoardLogic.paragraphs(_v):
			Game.state.set_flag("report." + str(p))
		_finish_board()
		return
	_wrong_report(r)
	rebuild()


func _wrong_report(r: Dictionary) -> void:
	# easy: the wrong chips go back, the line names the paragraph; normal / hard: «Неверно», the chips stay
	if level() == "easy":
		for k in r["wrong"]:
			pr["fills"].erase(k)
	wrong(str(r["rule"]))


func _finish_board() -> void:
	Game.state.set_flag("chapter.case01")        # the report → «Глава 1. Ночь на 15 октября» in the notebook
	Game.state.chapter = Dictionary(pr["fills"]).duplicate()
	rebuild()
	finish()


# ------------------------------------------------------------ «Сбросить»: the current version / paragraph

func _stage_dirty() -> bool:
	if stage() == 1:
		return sel_phrase != "" or sel_clue != "" or not combine_pick.is_empty()
	var para := _open_para()
	for b in BoardLogic.blanks(_v, para, level(), Game.state.clues):
		if str(b["key"]) != "" and str(pr["fills"].get(b["key"], "")) != "":
			return true
	return false


func _reset_snapshot() -> Variant:
	return {"fills": Dictionary(pr["fills"]).duplicate(), "who": sel_who, "phrase": sel_phrase, "clue": sel_clue}


func _reset_restore(snap: Variant) -> void:
	pr["fills"] = Dictionary(snap["fills"])
	sel_who = str(snap["who"]); sel_phrase = str(snap["phrase"]); sel_clue = str(snap["clue"])
	rebuild()


func _reset_stage() -> void:
	if stage() == 1:
		sel_who = ""; sel_phrase = ""; sel_clue = ""; combine_pick = []
	else:
		var para := _open_para()
		for b in BoardLogic.blanks(_v, para, level(), Game.state.clues):
			pr["fills"].erase(str(b["key"]))
		sel_blank = ""
	rebuild()
