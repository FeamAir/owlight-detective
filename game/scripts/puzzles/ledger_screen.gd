class_name LedgerScreen
extends Zone2PuzzleScreen
## PZ-KIT-02 (T15, bonus) «Счета Марты» (slice-02-spec v2.0 5.2): three columns — the page of Martha's book (her
## hand, ≥ 20 sp), the purse and the receipts, the price list and the postal fees; a tap on a row carries its sum into
## Clara's margin. Three checks, each with its goal and a visible result ✓ / ✗ (owner note 4):
##   1 «Касса» (pz.kit02.step.till) — normal / hard: count the purse and type the sum (keypad); easy: «Сходится?».
##     A wrong sum — «Пересчитаю» (FB-KIT02-N2), no price: a slip of counting, not of reasoning;
##   2 «Цены» (step.line) — a row of the book; 3 «Куда» (step.explain) — a receipt. Easy: each checked alone
##     (FB-KIT02-E*); normal / hard: 2 + 3 in one batch, −1 «уверенности», at zero both picks clear.
## The mark «pendulum in a square» is drawn (⧈), never a word. Logic — LedgerLogic.

var picks := {"line": "", "explain": ""}
var done_steps: Array = []           # steps already ✓ (till, line, explain)
var typed := ""                      # the sum typed on step 1 (normal / hard)
var active := "till"
var tapped_rows: Array = []
var _step_btns := {}
var _ev_btns := {}
var _margin: Label
var _done_btn: Button
var _keypad: Control


func _setup_puzzle() -> void:
	set_background("cu_kit_ledger")
	set_title(Game.t("pz.kit02.question"))
	title_label.add_theme_font_size_override("font_size", UiKit.FONT_UI)     # EN fits one line (QA m3)
	title_label.clip_text = true
	var pr := progress({"picks": picks.duplicate(), "done": [], "typed": "", "rows": []})
	if not pr.has("picks"):                    # an old save (v1.0 claims): start over
		pr = {"picks": picks.duplicate(), "done": [], "typed": "", "rows": []}
		Game.state.puzzle_progress[pz] = pr
	picks = pr["picks"]
	done_steps = pr["done"]
	typed = str(pr.get("typed", ""))
	tapped_rows = pr["rows"]
	active = _first_open()
	var cols := HBoxContainer.new()
	# owner notes v3 6–10: the lists end above the step panel (they scroll), the fees have their own block
	cols.anchor_left = 0.02; cols.anchor_right = 0.98; cols.anchor_top = 0.14; cols.anchor_bottom = 0.69   # EN-4: the step row below gets its room
	cols.add_theme_constant_override("separation", 16)
	add_child(cols)
	cols.add_child(_column(_book_entries(), 1.3))
	cols.add_child(_column(_purse_entries(), 1.0))
	var tariffs := VBoxContainer.new()
	tariffs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tariffs.add_theme_constant_override("separation", 4)
	tariffs.add_child(UiKit.label(Game.t("doc.pricelist.title"), UiKit.FONT_UI - 8, UiKit.LAMP))
	var prices := _column(_price_entries(), 1.0)
	prices.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tariffs.add_child(prices)
	# EN-4: the fees' title apart from the price list above it (it read as lying on the list's last row)
	var postal := UiKit.label(Game.t("doc.postal.title"), UiKit.FONT_UI - 8, UiKit.LAMP)
	postal.custom_minimum_size.y = 40
	postal.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	tariffs.add_child(postal)
	var fees := _column(_fee_entries(), 1.0)
	fees.custom_minimum_size.y = 2 * UiKit.TAP + 4          # decision 92: rows of 96 px — two show, the rest scroll
	tariffs.add_child(fees)
	cols.add_child(tariffs)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(180, 0)
	right.size_flags_stretch_ratio = 0.5
	right.add_child(UiKit.label(Game.t("pz.kit02.margin"), UiKit.FONT_UI - 4, UiKit.LAMP))
	_margin = UiKit.label("", UiKit.FONT_UI, UiKit.IVORY)
	right.add_child(_margin)
	cols.add_child(right)
	var row := HBoxContainer.new()
	# decision 92: the step buttons (two lines of text, 96 px at least) get the room between the lists and the bottom
	row.anchor_left = 0.16; row.anchor_right = 0.79; row.anchor_top = 0.705; row.anchor_bottom = 0.97
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	var row_steps := LedgerLogic.steps(_v).duplicate()
	if LedgerLogic.diff_typed(_v, level()):
		row_steps.append("diff")                    # v2.0.1: «Разница: [__] крон» in the batch of steps 2 + 3
	for c in row_steps:
		var b := UiKit.button("", 0.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, UiKit.BIG_TAP)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)    # EN-4: four lines of EN read whole
		b.pressed.connect(choose_step.bind(c))
		row.add_child(b)
		_step_btns[c] = b
	_done_btn = add_action_button(Game.t("pz.kit01.check"), 300)
	_done_btn.pressed.connect(check)
	_refresh()


func _column(entries: Array, ratio: float) -> Control:
	var sc := TouchScroll.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_stretch_ratio = ratio
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var pad := MarginContainer.new()          # room for the scroll bar: it never lies on the text (QA m3)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 40)
	sc.add_child(pad)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(v)
	for e in entries:
		if str(e["id"]) == "":
			v.add_child(UiKit.label(DocumentView.money(str(e["text"])), UiKit.FONT_UI - 6, UiKit.FOG))
			continue
		var b := UiKit.button(DocumentView.money(str(e["text"])))
		b.custom_minimum_size = Vector2(0, UiKit.TAP)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART     # the columns keep their share of the width
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 6)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(pick.bind(str(e["id"])))
		if bool(e.get("key", false)):
			# easy (spec 5.2): the key rows are marked in Martha's book
			b.add_theme_color_override("font_color", UiKit.LAMP)
			b.text = "▸ " + b.text
		v.add_child(b)
		_ev_btns[str(e["id"])] = b
	return sc


func _mark(s: String) -> String:
	return s.replace("[знак]", "⧈").replace("[mark]", "⧈")


## Book rows: the page text of the level (doc.ledger.<lvl>), each row matched to its values row by day and sum.
func _book_entries() -> Array:
	var lines := LedgerText.book_page(_v, level(), Game.t).split("\n")
	var out: Array = [{"id": "", "text": _mark(lines[0]) if lines.size() > 0 else ""}]
	var rows := LedgerLogic.rows(_v)
	var used := {}
	for i in range(1, lines.size()):
		var ln := lines[i]
		var hit := -1
		for j in rows.size():
			if used.has(j):
				continue
			var day := str(rows[j][0]).split(" ")[0]
			if ln.begins_with(day + " ") or not ln.substr(0, 2).strip_edges().is_valid_int():
				if ln.ends_with("— %d" % int(rows[j][3])):
					hit = j
					break
		if hit >= 0:
			used[hit] = true
			out.append({"id": "row:%d" % hit, "text": _mark(ln),
				"key": bool(_v.get("key_rows_marked", false)) and str(rows[hit][1]) == "post_letter_mark"})
		elif ln.contains("Итого") or ln.contains("Total"):
			out.append({"id": "total" if typeof(_v.get("totals_written")) == TYPE_DICTIONARY else "", "text": ln})
		else:
			out.append({"id": "", "text": _mark(ln)})
	# rows the page text did not name (should not happen; data_build checks the page) — from the values
	for j in rows.size():
		if not used.has(j):
			out.append({"id": "row:%d" % j, "text": "%s — %d" % [rows[j][0], int(rows[j][3])]})
	return out


func _purse_entries() -> Array:
	var out: Array = []
	if _v.has("purse"):
		# v2.0: the purse is counted by the player — notes and coins, no total (hard: a button among them)
		var p: Dictionary = _v.get("purse", {})
		var txt := "%s: %d × 10, %d × 1" % [Game.t("doc.purse"), int(p.get("notes10", 0)), int(p.get("coins1", 0))]
		if "button" in Array(_v.get("decoys_in_purse", {}).get(level(), [])):
			txt += ", " + Game.t("pz.kit02.button")
		out.append({"id": "purse", "text": txt})
	for r in _v.get("receipts", []):
		out.append({"id": "rc:" + str(r), "text": LedgerText.receipt(str(r), _v, Game.t),
			"key": bool(_v.get("key_rows_marked", false)) and str(r) == "post_318"})
	return out


func _price_entries() -> Array:
	var out: Array = []
	var pl := LedgerText.pricelist(_v, Game.t).split("\n")
	var items: Array = Dictionary(_v.get("prices", {})).keys()
	for i in items.size():
		if i < pl.size():
			out.append({"id": "price:" + str(items[i]), "text": pl[i]})
	if _v.has("price_note") and pl.size() > items.size():
		out.append({"id": "", "text": "✎ " + pl[pl.size() - 1]})       # pencilled at the bottom (the trap of normal)
	return out


## The postal fees: every «X — n» part of doc.postal (the letter first — owner note v3 10).
func _fee_entries() -> Array:
	var out: Array = []
	var parts: Array = []
	for f in LedgerText.postal(_v, Game.t).replace("\n", ". ").split(". "):
		if str(f).contains("—"):
			parts.append(str(f).strip_edges().trim_suffix("."))
	var kinds: Array = Dictionary(_v.get("post_fees", {})).keys()
	for i in kinds.size():
		if i < parts.size():
			out.append({"id": "fee:" + str(kinds[i]), "text": parts[i]})
	return out


func _ready() -> void:
	super._ready()
	add_reset_button()                    # owner note v3 8: «Сбросить» was missing here
	if _conf_label:
		# QA pass 3 C5 / owner v3: top left of the question row — over no list, no panel
		_conf_label.anchor_left = 0.0; _conf_label.anchor_right = 0.0
		_conf_label.offset_left = 8; _conf_label.offset_right = 262; _conf_label.offset_top = 30; _conf_label.offset_bottom = 66
		_conf_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_conf_label.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)


func _first_open() -> String:
	for st in LedgerLogic.steps(_v):
		if not done_steps.has(st):
			return st
	return ""


func _save() -> void:
	Game.state.puzzle_progress[pz] = {"picks": picks, "done": done_steps, "typed": typed, "rows": tapped_rows}


## A step row tapped: it becomes the active one (step 1 first; on normal / hard steps 2 and 3 go together).
func choose_step(st: String) -> void:
	if _done or done_steps.has(st):
		return
	if st != "till" and st != "diff" and not done_steps.has("till"):
		show_card("", Game.t("pz.kit02.step.till"), UiKit.LAMP)
		return
	active = st
	if st == "till" and LedgerLogic.till_typed(_v):
		open_keypad()
	elif st == "diff":
		open_keypad("diff")
	_refresh()


## Evidence for the active step (tests call it directly). A book row also goes into Clara's margin.
func pick(ev: String) -> void:
	if _done:
		return
	if ev.begins_with("row:") and not tapped_rows.has(ev):
		tapped_rows.append(ev)
	if active == "till" or active == "":
		_save()
		_refresh()
		return
	picks[active] = ev
	hide_card()
	# the other step of the batch becomes active if it is still empty
	for st in LedgerLogic.batch_of(_v, level(), active):
		if str(picks.get(st, "")) == "" and not done_steps.has(st):
			active = st
			break
	_save()
	_refresh()


## Step 1, normal / hard: the sum typed on the keypad.
func type_sum(s: String) -> void:
	typed = s
	_save()
	_refresh()


var _kp_target := "till"


func _kp_value() -> String:
	return typed if _kp_target == "till" else str(picks.get("diff", ""))


func _kp_set(val: String) -> void:
	if _kp_target == "till":
		type_sum(val)
	else:
		picks["diff"] = val
		_save()
		_refresh()


func open_keypad(target: String = "till") -> void:
	_kp_target = target
	if _keypad:
		_keypad.queue_free()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiKit.paper_box())
	p.anchor_left = 0.62; p.anchor_right = 0.98; p.anchor_top = 0.12; p.anchor_bottom = 0.76
	var v := VBoxContainer.new()
	p.add_child(v)
	var cap := Game.t("pz.kit02.sum") if target == "till" else Game.t("pz.kit02.diff")
	var lbl := UiKit.label(cap + " " + _kp_value(), UiKit.FONT_UI, UiKit.INK)
	v.add_child(lbl)
	var g := GridContainer.new()
	g.columns = 3
	g.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(g)
	for k in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "⌫", "0", "✓"]:
		var b := UiKit.button(k, 96, k == "✓")
		b.custom_minimum_size = Vector2(96, 72)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			var cur := _kp_value()
			if k == "⌫":
				_kp_set(cur.substr(0, maxi(0, cur.length() - 1)))
			elif k == "✓":
				p.queue_free()
				_keypad = null
				if _kp_target == "till":
					check()
				return
			elif cur.length() < (4 if _kp_target == "till" else int(_v.get("diff_input", {}).get("digits", 2))):
				_kp_set(cur + k)
			lbl.text = cap + " " + _kp_value())
		g.add_child(b)
	add_child(p)
	_keypad = p


## «Проверка»: the active step (or its batch on normal / hard).
func check() -> void:
	if _done or locked():
		return
	if active == "till":
		if LedgerLogic.till_typed(_v) and typed == "":
			open_keypad()
			return
		if not LedgerLogic.check_till(_v, level(), int(typed)):
			# a slip of counting: «Пересчитаю», no price (spec 5.2 v2)
			var ln := "FB-KIT02-N2" if level() != "easy" else "FB-KIT02-E3"
			Game.state.note_line(ln)
			show_card("", Game.line(ln), UiKit.LAMP)
			type_sum("")
			return
		done_steps.append("till")
		if _keypad:
			_keypad.queue_free()
			_keypad = null
		Audio.play("pen_mark")
		show_card("", Game.t("pz.kit02.step.till") + "  " + Game.t("pz.kit02.ok") + " ✓", UiKit.LAMP)
		active = _first_open()
		_save()
		_refresh()
		return
	var batch: Array = []
	for st in LedgerLogic.batch_of(_v, level(), active):
		if not done_steps.has(st) and (st != "diff" or LedgerLogic.diff_typed(_v, level())):
			batch.append(st)
	for st in batch:
		if str(picks.get(st, "")) == "":
			active = st
			_refresh()
			return
	var r := LedgerLogic.check_steps(_v, picks, batch)
	if not r["ok"]:
		if level() == "easy":
			# easy: the step alone; its picks go back
			for st in batch:
				if not r["results"][st]:
					picks[st] = ""
		wrong(r["rule"])
		_save()
		_refresh()
		return
	for st in batch:
		done_steps.append(st)
	Audio.play("pen_mark")
	active = _first_open()
	_save()
	if active == "":
		finish()
	else:
		show_card("", _step_result_text(str(batch[0])), UiKit.LAMP)
	_refresh()


func _on_confidence_reset() -> void:
	if LedgerLogic.reset_all(_v, level()):
		done_steps.clear()                 # v2.0.1: at zero all steps start over, the till too
		typed = ""
		picks["diff"] = ""
	_reset_stage()


func _stage_dirty() -> bool:
	return str(picks.get("line", "")) != "" or str(picks.get("explain", "")) != "" or (typed != "" and not done_steps.has("till"))


func _reset_snapshot() -> Variant:
	return {"picks": picks.duplicate(), "typed": typed}


func _reset_restore(snap: Variant) -> void:
	picks = Dictionary(snap["picks"])
	typed = str(snap["typed"])
	_save()
	_refresh()


func _reset_stage() -> void:
	for st in ["line", "explain", "diff"]:
		if not done_steps.has(st):
			picks[st] = ""
	if not done_steps.has("till"):
		typed = ""
	active = _first_open()
	_save()
	_refresh()


## The result shown under a step: «Касса сходится ✓», «Не сходится ✗: письмо — 2, записано 52», «… ✓».
func _step_result_text(st: String) -> String:
	match st:
		"till":
			return Game.t("pz.kit02.ok") + " ✓"
		"line":
			var row := str(picks.get("line", ""))
			var sum := LedgerLogic.row_sum(_v, row)
			var fee := int(_v.get("post_fees", {}).get("letter", 0))
			return "%s ✗: %d / %d" % [Game.t("pz.kit02.bad"), fee, sum]
		"explain":
			return Game.t("pz.kit02.ok") + " ✓"
	return ""


func _refresh() -> void:
	for c in _step_btns:
		var txt := Game.t("pz.kit02.step." + c)
		if done_steps.has(c):
			txt += "\n" + _step_result_text(c)
		elif c == "till" and LedgerLogic.till_typed(_v):
			txt += "\n" + Game.t("pz.kit02.sum") + " " + (typed if typed != "" else "…")
		elif c == "diff":
			txt = "%s %s %s" % [Game.t("pz.kit02.diff"), str(picks.get("diff", "")) if str(picks.get("diff", "")) != "" else "__", Game.t("pz.kit02.crowns")]
		elif c != "till":
			var ev := str(picks.get(c, ""))
			if ev != "" and _ev_btns.has(ev):
				var short := (_ev_btns[ev] as Button).text
				txt += "\n← " + (short.substr(0, 26) + "…" if short.length() > 27 else short)
		(_step_btns[c] as Button).text = txt
		(_step_btns[c] as Button).modulate = Color(1, 1, 1) if (c == active or done_steps.has(c)) else Color(0.7, 0.7, 0.7)
	var m := LedgerLogic.margin(_v, tapped_rows)
	var lines: Array = [Game.t("pz.kit02.total_row", {"n": m["total"]}), "———"]   # the total always on top (owner v3 7)
	for s in m["sums"]:
		lines.append(str(s))
	# owner notes v3 20: the margin shows only what the player marked — no ready «200 − 163 = 37»
	_margin.text = "\n".join(lines)
	if _done_btn:
		_done_btn.text = Game.t("pz.kit02.check_till") if active == "till" else Game.t("pz.kit01.check")
		_done_btn.disabled = active == ""
	refresh_reset()
