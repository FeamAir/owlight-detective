class_name LedgerScreen
extends Zone2PuzzleScreen
## PZ-KIT-02 (T15, bonus) «Счета Марты» (slice-02-spec 5.2): three columns — the page of Martha's book (her hand,
## ≥ 20 sp, text layer of the engine), the purse and the receipts, the price list and the postal fees. A tap on a row
## carries its sum into Clara's margin (the column adds up by itself). Three statements: pick one, then the evidence
## for it (a row, a receipt / price / fee, the purse). «Готово» when all three are filled. The mark «pendulum in a
## square» is drawn (⧈), never a word. Logic — LedgerLogic.

var claims := {"line": "", "explain": "", "till": ""}
var active := "line"
var tapped_rows: Array = []
var _claim_btns := {}
var _ev_btns := {}
var _margin: Label
var _done_btn: Button


func _setup_puzzle() -> void:
	set_background("cu_kit_ledger")
	set_title(Game.t("pz.kit02.question"))
	title_label.add_theme_font_size_override("font_size", UiKit.FONT_UI)     # EN fits one line (QA m3)
	title_label.clip_text = true
	var pr := progress({"claims": claims.duplicate(), "rows": []})
	claims = pr["claims"]
	tapped_rows = pr["rows"]
	var cols := HBoxContainer.new()
	cols.anchor_left = 0.02; cols.anchor_right = 0.98; cols.anchor_top = 0.14; cols.anchor_bottom = 0.75
	cols.add_theme_constant_override("separation", 16)
	add_child(cols)
	cols.add_child(_column(_book_entries(), 1.3))
	cols.add_child(_column(_purse_entries(), 1.0))
	cols.add_child(_column(_tariff_entries(), 1.0))
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(180, 0)
	right.size_flags_stretch_ratio = 0.5
	right.add_child(UiKit.label(Game.t("pz.kit02.margin"), UiKit.FONT_UI - 4, UiKit.LAMP))
	_margin = UiKit.label("", UiKit.FONT_UI, UiKit.IVORY)
	right.add_child(_margin)
	cols.add_child(right)
	var row := HBoxContainer.new()
	row.anchor_left = 0.16; row.anchor_right = 0.79; row.anchor_top = 0.77; row.anchor_bottom = 0.97
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	for c in ["line", "explain", "till"]:
		var b := UiKit.button("", 0.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, UiKit.BIG_TAP)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
		b.pressed.connect(choose_claim.bind(c))
		row.add_child(b)
		_claim_btns[c] = b
	_done_btn = add_action_button(Game.t("pz.kit02.done"), 300)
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
			v.add_child(UiKit.label(str(e["text"]), UiKit.FONT_UI - 6, UiKit.FOG))
			continue
		var b := UiKit.button(str(e["text"]))
		b.custom_minimum_size = Vector2(0, 64)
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
	var lines := Game.t("doc.ledger." + level()).split("\n")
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
		out.append({"id": "purse", "text": "%s — %d" % [Game.t("doc.purse"), LedgerLogic.purse_cash(_v)]})
	var keys := {"shop_12oct": "doc.receipt.shop", "post_318": "doc.receipt.post", "tarn_note": "doc.receipt.note",
		"shop_old_kerosene": "doc.receipt.old"}
	for r in _v.get("receipts", []):
		out.append({"id": "rc:" + str(r), "text": Game.t(str(keys.get(str(r), "doc.receipt.note"))),
			"key": bool(_v.get("key_rows_marked", false)) and str(r) == "post_318"})
	return out


func _tariff_entries() -> Array:
	var out: Array = []
	var pl := Game.t("doc.pricelist").split("\n")
	var items: Array = Dictionary(_v.get("prices", {})).keys()
	for i in items.size():
		if i < pl.size():
			out.append({"id": "price:" + str(items[i]), "text": pl[i]})
	if _v.has("price_note") and pl.size() > items.size():
		out.append({"id": "", "text": "✎ " + pl[pl.size() - 1]})       # pencilled at the bottom (the trap of normal)
	var fees := Game.t("doc.postal").split(". ")
	var kinds: Array = Dictionary(_v.get("post_fees", {})).keys()
	for i in kinds.size():
		if i + 1 < fees.size():
			out.append({"id": "fee:" + str(kinds[i]), "text": fees[i + 1].trim_suffix(".")})
	return out


func choose_claim(c: String) -> void:
	if _done:
		return
	active = c
	_refresh()


## Evidence for the active statement (tests call it directly). A book row also goes into Clara's margin.
func pick(ev: String) -> void:
	if _done:
		return
	if ev.begins_with("row:") and not tapped_rows.has(ev):
		tapped_rows.append(ev)
	claims[active] = ev
	hide_card()
	var order := ["line", "explain", "till"]
	for c in order:
		if str(claims[c]) == "":
			active = c
			break
	Game.state.puzzle_progress[pz] = {"claims": claims, "rows": tapped_rows}
	_refresh()


func check() -> void:
	if _done:
		return
	for c in claims:
		if str(claims[c]) == "":
			return
	var r := LedgerLogic.classify(_v, claims)
	if r["rule"] == "correct":
		finish()
		return
	wrong(r["rule"], r["n"], r["m"])


func _refresh() -> void:
	for c in _claim_btns:
		var ev := str(claims[c])
		var txt := Game.t("pz.kit02.claim." + c)
		if ev != "" and _ev_btns.has(ev):
			var short := (_ev_btns[ev] as Button).text
			txt += "\n← " + (short.substr(0, 26) + "…" if short.length() > 27 else short)
		(_claim_btns[c] as Button).text = txt
		(_claim_btns[c] as Button).modulate = Color(1, 1, 1) if c == active else Color(0.75, 0.75, 0.75)
	var m := LedgerLogic.margin(_v, tapped_rows)
	var lines: Array = []
	for s in m["sums"]:
		lines.append(str(s))
	lines.append("———")
	lines.append(Game.t("pz.kit02.sum", {"n": m["total"]}))
	_margin.text = "\n".join(lines)
	var full := true
	for c in claims:
		full = full and str(claims[c]) != ""
	if _done_btn:
		_done_btn.disabled = not full
