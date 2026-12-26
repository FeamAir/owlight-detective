class_name CompareScreen
extends PuzzleScreen
## T15 "compare" mode (PZ-GATE-02, spec 5.4 v1.4, 14.9 п. 9; designer.md п. 2; prototype slice01-fixes.html п. 1).
## The weather tape is a printed METEOGRAPH form across the top 60 % of the screen: red-brown hour grid and header,
## big dates at every midnight with a day flag, moon / sun on the scale, the night shaded, the pen in blue ink,
## the brass pen nib at the end («now»), Tarn's pencil ticks «copied» at the evening of every day of his log. The
## legend sits on the fixed left margin (cloud with drops = rain, 1–2–3 drops = the heights of the teeth; flag =
## wind with boat / roof / gate lanes): the tape scrolls under it. Under the tape — day chips (jump to a date).
## Below: tabs (weather log first, notes from the pier, on hard the gate tape), the open document, «Conclusion ▾»
## and «Done». Tap a fragment to mark it with the pen (two at most), pick a conclusion (texts by time, by level;
## letters in display order), «Done» checks. A mistake costs nothing: the selection resets on normal / hard, on
## easy the right parts stay. Easy: the tape from the 12th with the rain of the 12th joined to the log line by an
## ink bracket «образец» (sample — neither end selectable); the log is shown as a legend, not selectable. Easy and
## normal: a sketch of the pen trace next to every log entry (journal_sketches). Everything is drawn by code.

const PX_PER_H := 72.0          # designer 62; 72 keeps the three night fragments of hard ≥ 48 dp (5.4)
const TAPE_PAD := 140.0           # paper before the first hour (the fixed legend covers the first 110 px)
const LEGEND_W := 110.0
const INK_PEN := Color("#1d3a7a")
const PRINT := Color("#9C4A3E")   # typographic red-brown of the form
const PAPER := Color("#F1E8D2")
const PENCIL := Color("#6b6b6b")
const CHIP_H := 96.0               # decision 92: every button ≥ 96 × 96 (was 48)
const ROW_X := 340.0               # decision 92: dates and tabs share the one row under the tape

# vertical layout of the form (tape control coordinates; the tape is `_tape_h` high)
const Y_HEAD := 6.0
const Y_DATE := 74.0
const Y_GRID0 := 96.0
const RAIN_TOP := 124.0
const RAIN_BASE := 262.0
const WIND_TOP := 292.0
const WIND_H := 102.0

var selected: Array = []
var conclusion := ""
var _zones: Array = []
var _snap_v: Dictionary
var _tape_scroll: ScrollContainer
var _tape: Control
var _legend: Control
var _tape_h := 420.0
var _rows: VBoxContainer
var _doc := "notes"
var _frag_buttons := {}
var _picked: Label
var _done_btn: Button
var _concl_box: Button
var _picker: Control
var _t0 := 0.0
var _t1 := 0.0
var _tabs := {}
var _press_x := -1.0
var _tape_ready := false
var _sheet: Control                  # decision 92: the weather log on its own sheet (all entries whole, no scroll)


func _build() -> void:
	_snap_v = Game.data.values("SNAP-GATE-TAPE", level())
	_zones = CompareLogic.tape_zones(_v)
	var tape: Dictionary = _v.get("tape", {})
	_t0 = CompareLogic.tape_hour(str(tape.get("from", "14 Oct 00:00")))
	_t1 = CompareLogic.tape_hour(str(tape.get("to", "15 Oct 10:00")))
	var saved: Dictionary = Game.state.puzzle_progress.get(pz, {})
	selected = Array(saved.get("selected", []))
	conclusion = str(saved.get("conclusion", ""))
	if not (conclusion in CompareLogic.conclusions(_v)):
		conclusion = ""
	add_child(UiKit.dim_layer(0.92))
	var vs := get_viewport_rect().size if is_inside_tree() else Vector2(1600, 720)
	vs = Vector2(maxf(vs.x, 1600.0), 720.0)
	var share := float(_v.get("tape_screen_share", 0.6))
	_tape_h = floorf(720.0 * share) - 12.0
	# --- the tape (form) — scrolls sideways under the fixed legend
	_tape_scroll = ScrollContainer.new()
	_tape_scroll.anchor_right = 1.0
	_tape_scroll.offset_left = 0; _tape_scroll.offset_right = 0; _tape_scroll.offset_top = 6; _tape_scroll.offset_bottom = 6 + _tape_h
	_tape_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tape_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_tape_scroll)
	_tape_scroll.get_h_scroll_bar().value_changed.connect(_on_tape_scrolled)
	_tape = Control.new()
	_tape.custom_minimum_size = Vector2((_t1 - _t0) * PX_PER_H + TAPE_PAD + 200.0, _tape_h)
	_tape.mouse_filter = Control.MOUSE_FILTER_PASS
	_tape.draw.connect(_draw_tape)
	_tape.gui_input.connect(_tape_input)
	_tape_scroll.add_child(_tape)
	_legend = Control.new()
	_legend.position = Vector2(0, 6)
	_legend.size = Vector2(LEGEND_W, _tape_h)
	_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_legend.draw.connect(_draw_legend)
	add_child(_legend)
	var drum := ColorRect.new()                       # the drum edge on the right: the tape comes off a drum
	drum.color = Color(0, 0, 0, 0.2)
	drum.anchor_left = 1.0; drum.anchor_right = 1.0; drum.offset_left = -14; drum.offset_top = 6; drum.offset_bottom = 6 + _tape_h
	drum.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(drum)
	# --- day chips: jump to a date
	var chips := HBoxContainer.new()
	chips.offset_left = ROW_X
	chips.offset_top = 12 + _tape_h; chips.offset_bottom = 12 + _tape_h + CHIP_H
	chips.add_theme_constant_override("separation", 6)
	add_child(chips)
	if bool(_v.get("date_jump", true)):
		for d in CompareLogic.tape_days(_v):
			var b := Button.new()
			b.text = Game.t("pz.gate02.month", {"d": d})
			b.custom_minimum_size = Vector2(96, CHIP_H)
			b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
			b.add_theme_stylebox_override("normal", _compact(UiKit.INK, UiKit.BRASS, 2))
			b.add_theme_stylebox_override("hover", _compact(UiKit.INK, UiKit.LAMP, 3))
			b.add_theme_stylebox_override("pressed", _compact(UiKit.INK, UiKit.LAMP, 3))
			b.pressed.connect(jump_to_day.bind(int(d)))
			chips.add_child(b)
	# --- lower panel: tabs, document, conclusion, done
	var top := 18.0 + _tape_h + CHIP_H
	var panel := ColorRect.new()
	panel.color = UiKit.LAKE_DUSK
	panel.anchor_right = 1.0; panel.anchor_bottom = 1.0; panel.offset_top = top
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var line := ColorRect.new()
	line.color = UiKit.BRASS
	line.anchor_right = 1.0; line.offset_top = top; line.offset_bottom = top + 3
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	# the tabs go on in the row of the dates (one row of 96 px under the 60 % tape — decision 92)
	var tab_row := chips
	if not CompareLogic.tape_days(_v).is_empty() and bool(_v.get("date_jump", true)):
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(10, 0)
		chips.add_child(gap)
	for d in CompareLogic.docs(_v, _snap_v):
		if d == "tape":
			continue
		var tb := Button.new()
		tb.text = _tab_icon(d) + " " + _tab_title(d)
		tb.custom_minimum_size = Vector2(160, CHIP_H)
		tb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tb.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)
		tb.pressed.connect(_show_doc.bind(d))
		tab_row.add_child(tb)
		_tabs[d] = tb
	var sc := TouchScroll.new()
	sc.offset_left = 264; sc.offset_right = 744
	# decision 92: the list starts under Clara's line strip (it stands over the bottom row, to -24 - BIG_TAP - 8, and
	# takes the touch while a line plays) — not under it, else its top rows and its scroll bar cannot be grabbed
	sc.anchor_top = 1.0; sc.offset_top = maxf(top + 8 - get_viewport_rect().size.y, -24 - UiKit.BIG_TAP - 8); sc.anchor_bottom = 1.0; sc.offset_bottom = -6
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 4)
	sc.add_child(_rows)
	_picked = UiKit.label("", UiKit.FONT_UI - 6, UiKit.FOG)
	_picked.offset_left = 24; _picked.offset_right = 250; _picked.offset_top = top + 6; _picked.offset_bottom = top + 44
	_picked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_picked)
	_concl_box = Button.new()
	_concl_box.anchor_left = 1.0; _concl_box.anchor_right = 1.0
	# decision 92: «Вывод» beside «Готово» (no room over it for 96 px under a 60 % tape)
	_concl_box.offset_left = -24 - 320 - 16 - 330; _concl_box.offset_right = -24 - 320 - 16; _concl_box.offset_top = top + 8
	_concl_box.anchor_bottom = 1.0; _concl_box.offset_bottom = -24
	_concl_box.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_concl_box.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_concl_box.clip_text = true
	_concl_box.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)
	_concl_box.pressed.connect(open_picker)
	add_child(_concl_box)
	_done_btn = add_action_button(Game.t("pz.done"), 320)
	_done_btn.pressed.connect(_check)
	var docs := CompareLogic.docs(_v, _snap_v)
	# decision 92: the weather log opens as a sheet by its tab; the list under the tape starts on the notes
	_show_doc(str(docs.filter(func(d: String) -> bool: return d != "tape" and d != "journal")[0]) if docs.size() > 1 else "notes")
	_refresh()
	_scroll_to_end.call_deferred()


func _ready() -> void:
	super._ready()
	# r5 (QA №7): «Сбросить» and «Уверенность» sit in the day-chip row under the tape, not on it; the card hangs
	# from the very top (over the form header), so the rain and wind lines stay visible
	var rb := add_reset_button(12.0 + _tape_h, CHIP_H, 140.0)
	# decision 92: «Сбросить» in the lower row, between the list and «Вывод» (the upper row holds dates and tabs)
	rb.offset_left = -24 - 320 - 16 - 330 - 16 - 140; rb.offset_right = -24 - 320 - 16 - 330 - 16
	rb.offset_top = 26.0 + _tape_h + CHIP_H; rb.offset_bottom = rb.offset_top + CHIP_H
	rb.add_theme_font_size_override("font_size", UiKit.FONT_UI - 8)
	for st in ["normal", "hover", "pressed", "disabled"]:
		rb.add_theme_stylebox_override(st, _compact(UiKit.INK, UiKit.BRASS, 2))
	if _conf_label != null:
		_conf_label.anchor_left = 0.0; _conf_label.anchor_right = 0.0
		_conf_label.offset_left = 24; _conf_label.offset_right = 24 + 300    # short of the 6 day chips on hard
		_conf_label.offset_top = 12.0 + _tape_h + 6.0; _conf_label.offset_bottom = 12.0 + _tape_h + CHIP_H - 6.0
		_conf_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_conf_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_card_at_top = true
	_card_top = 10.0
	_place_card()
	tutorial_once("UI-TUT-09")


func _tab_title(d: String) -> String:
	var k := "pz.gate02.tab." + d
	var t := Game.t(k)
	return t if not t.begins_with("[") and t != k else Game.t("pz.gate02.doc." + d)


func _tab_icon(d: String) -> String:
	return {"journal": "▤", "notes": "✎", "gate": "◎"}.get(d, "")


func _scroll_to_end() -> void:
	_tape_scroll.scroll_horizontal = int(_tape.custom_minimum_size.x)
	get_tree().create_timer(0.3).timeout.connect(func() -> void: _tape_ready = true)


## Day chip: scrolls so that the day's midnight sits right of the legend.
func jump_to_day(day: int) -> void:
	var h := (day - CompareLogic.TAPE_EPOCH_DAY) * 24.0
	_tape_scroll.scroll_horizontal = int(maxf(0.0, _x(h) - LEGEND_W - 40.0))
	Audio.play("tape_scroll")


func tape_scroll_x() -> int:
	return _tape_scroll.scroll_horizontal


## The paper tape rustles while the player scrolls it (not on the initial scroll to the end).
func _on_tape_scrolled(_v2: float) -> void:
	if _tape_ready and not _done:
		Audio.play("tape_scroll")


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = {"selected": selected, "conclusion": conclusion}


static func _compact(bg: Color, border: Color, bw: int) -> StyleBoxFlat:
	var sb := UiKit._box(bg, border, bw, 8)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	return sb


# ------------------------------------------------------------ documents

func frag_text(id: String) -> String:
	if id.begins_with("gate_"):
		for m in CompareLogic.gate_marks(_snap_v):
			if m["id"] == id:
				return Game.t("pz.gate02.gate_mark", {"d": m["day"], "t": m["time"]})
	return Game.t("frag." + id)


## Rows of a document: [{id, selectable}] (the log on easy is a legend: shown, not selectable).
func doc_rows(d: String) -> Array:
	var out: Array = []
	if d == "journal" and not CompareLogic.journal_selectable(_v):
		for j in _v.get("journal", []):
			out.append({"id": str(j), "selectable": false})
		return out
	for f in CompareLogic.fragments(_v, _snap_v):
		if f["doc"] == d:
			out.append({"id": str(f["id"]), "selectable": true})
	return out


func _show_doc(d: String) -> void:
	if d == "journal":
		open_journal()
		return
	_close_journal()
	_doc = d
	for c in _rows.get_children():
		c.queue_free()
	_frag_buttons.clear()
	for row in doc_rows(d):
		_rows.add_child(_doc_row(row, d))
	_refresh()


## Decision 92 (the director on GATE-02): the 60 % tape stays; the weather log opens on its own sheet — every entry
## whole, in one or two columns, no scroll, «Закрыть» below. A picked entry is marked on the tape (its day).
func open_journal() -> void:
	if _sheet != null:
		return
	hide_card()
	Audio.play("paper")
	_sheet = Control.new()
	UiKit.full_rect(_sheet)
	_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_sheet.add_child(UiKit.dim_layer(0.55))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.paper_box())
	# from the top, «Закрыть» in the header row: the sheet ends above Clara's line strip (it takes the touch)
	panel.anchor_left = 0.12; panel.anchor_right = 0.88; panel.offset_top = 16
	panel.name = "JournalSheet"
	_sheet.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var ttl := UiKit.label(_tab_icon("journal") + " " + _tab_title("journal"), UiKit.FONT_SUB, UiKit.WALNUT)
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(ttl)
	var close := UiKit.button(Game.t("btn.close"), 260)
	close.custom_minimum_size.y = UiKit.TAP
	close.pressed.connect(_close_journal)
	head.add_child(close)
	var rows := doc_rows("journal")
	var ncol := 1 if rows.size() <= 3 else 2          # three rows of 96 keep the sheet above the strip; more — two columns
	var per := int(ceil(rows.size() / float(ncol)))
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	v.add_child(cols)
	for ci in ncol:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 6)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(col)
		for i in range(ci * per, mini((ci + 1) * per, rows.size())):
			col.add_child(_doc_row(rows[i], "journal", UiKit.FONT_UI - 6))
	add_child(_sheet)
	_refresh()


func _close_journal() -> void:
	if _sheet == null:
		return
	for id in _frag_buttons.keys():
		if not is_instance_valid(_frag_buttons[id]) or _sheet.is_ancestor_of(_frag_buttons[id]):
			_frag_buttons.erase(id)
	_sheet.queue_free()
	_sheet = null
	_refresh()


func journal_open() -> bool:
	return _sheet != null


## One entry of a document: its button (picked by a tap; on easy the log is a legend — read only), the sketch beside.
func _doc_row(row: Dictionary, d: String, font: int = UiKit.FONT_UI - 10) -> HBoxContainer:
	var sketches := d == "journal" and bool(_v.get("journal_sketches", false))
	var smp := CompareLogic.sample(_v)
	var id := str(row["id"])
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var text := frag_text(id)
	if str(smp.get("journal", "")) == id:
		text = "⌐ " + Game.t("pz.gate02.sample") + " ·  " + text
	var b := UiKit.button(text)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", font)
	b.custom_minimum_size.y = UiKit.TAP          # decision 92 (was 46)
	if bool(row["selectable"]):
		b.pressed.connect(toggle.bind(id))
		b.set_meta("sfx", "")            # toggle sounds itself (pen_mark)
		_frag_buttons[id] = b
	else:
		b.disabled = true                # the legend: read, not picked
		b.add_theme_stylebox_override("disabled", _compact(PAPER.darkened(0.08), PRINT if str(smp.get("journal", "")) == id else UiKit.WALNUT, 2))
		b.add_theme_color_override("font_disabled_color", UiKit.INK)
	h.add_child(b)
	if sketches:
		var sk := Control.new()
		sk.custom_minimum_size = Vector2(120, UiKit.TAP)
		sk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sk.draw.connect(_draw_sketch.bind(sk, id))
		h.add_child(sk)
	return h


## Tarn's sketch of the pen trace next to a log entry: teeth for «Дождь», a flat line for «Сухо».
func _draw_sketch(c: Control, id: String) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	var base := c.size.y - 14.0
	var pts := PackedVector2Array()
	if id.contains("rain"):
		pts.append(Vector2(6, base))
		pts.append(Vector2(34, base))
		var x := 34.0
		var up := true
		while x < 86.0:
			x += 5.0
			pts.append(Vector2(x, base - (22.0 if up else 10.0)))
			up = not up
		pts.append(Vector2(90, base))
		pts.append(Vector2(c.size.x - 6, base))
	elif id.contains("dry"):
		pts.append(Vector2(6, base))
		pts.append(Vector2(c.size.x - 6, base))
	else:
		return
	c.draw_polyline(pts, UiKit.INK, 2.5)


# ------------------------------------------------------------ selection

## Marks / unmarks a fragment (at most two). Also used by the smoke test.
func toggle(id: String) -> void:
	if _done:
		return
	if id in selected:
		selected.erase(id)
	elif selected.size() < 2:
		selected.append(id)
	Audio.play("pen_mark")
	hide_card()
	_refresh()


func conclusion_label(c: String) -> String:
	var i := CompareLogic.conclusions(_v).find(c)
	var letters := Game.t("pz.pier01.letters")
	var letter := letters.substr(i, 1) if i >= 0 and i < letters.length() else str(i + 1)
	return "%s. %s" % [letter, Game.t(CompareLogic.conclusion_key(_v, c), CompareLogic.conclusion_params(_v))]


func open_picker() -> void:
	if _done or _picker != null:
		return
	hide_card()
	Audio.play("paper")
	_picker = Control.new()
	UiKit.full_rect(_picker)
	_picker.mouse_filter = Control.MOUSE_FILTER_STOP
	_picker.gui_input.connect(func(ev: InputEvent) -> void:
		if TapCatcher.is_tap(ev):
			_close_picker())
	_picker.add_child(UiKit.dim_layer(0.55))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.paper_box())
	panel.anchor_left = 0.14; panel.anchor_right = 0.86; panel.anchor_top = 0.5; panel.anchor_bottom = 0.5
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_picker.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	v.add_child(UiKit.label(Game.t("pz.pier01.conclusion"), UiKit.FONT_SUB, UiKit.WALNUT))
	for c in CompareLogic.conclusions(_v):
		var b := UiKit.button(conclusion_label(c))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 6)
		if c == conclusion:
			b.add_theme_stylebox_override("normal", UiKit._box(UiKit.BRASS.darkened(0.15), UiKit.LAMP, 4, 14))
			b.add_theme_color_override("font_color", UiKit.INK)
		b.set_meta("sfx", "pen_mark")
		b.pressed.connect(pick_conclusion.bind(c))
		v.add_child(b)
	add_child(_picker)


func _close_picker() -> void:
	if _picker != null:
		_picker.queue_free()
		_picker = null


func on_back() -> bool:
	if _sheet != null:
		_close_journal()
		return true
	if _picker != null:
		_close_picker()
		return true
	return super.on_back()


func pick_conclusion(c: String) -> void:
	if _done:
		return
	conclusion = c
	_close_picker()
	hide_card()
	_refresh()


## Old name kept for the tests and the smoke run: picks (or, again, clears) a conclusion.
func _pick_conclusion(c: String) -> void:
	if c == conclusion:
		conclusion = ""
		_refresh()
		return
	pick_conclusion(c)


func _tape_input(ev: InputEvent) -> void:
	if _done:
		return
	if ev is InputEventScreenDrag:
		# finger drag scrolls the tape (the scroll container does not get the drag through the tape control)
		_tape_scroll.scroll_horizontal = int(_tape_scroll.scroll_horizontal - ev.relative.x)
		accept_event()
		return
	if not (ev is InputEventScreenTouch):
		return
	# select on release without movement, so that dragging the tape sideways does not select
	if ev.pressed:
		_press_x = ev.position.x
		return
	if _press_x < 0.0 or absf(ev.position.x - _press_x) > 24.0:
		_press_x = -1.0
		return
	_press_x = -1.0
	tap_tape_hour(_t0 + (ev.position.x - TAPE_PAD) / PX_PER_H)


## Tap on the tape at an hour (since 10 Oct 00:00). Returns the zone id or "".
func tap_tape_hour(h: float) -> String:
	var id := CompareLogic.tape_hit(_zones, h)
	if id != "":
		toggle(id)
	return id


func _refresh() -> void:
	refresh_reset()
	var sel_style := _compact(UiKit.BRASS.darkened(0.35), UiKit.LAMP, 5)
	var norm := _compact(UiKit.LAKE_DUSK.lerp(UiKit.INK, 0.3), UiKit.BRASS, 2)
	var hov := _compact(UiKit.LAKE_DUSK.lerp(UiKit.BRASS, 0.25), UiKit.LAMP, 2)
	for id in _frag_buttons:
		var b: Button = _frag_buttons[id]
		if not is_instance_valid(b):
			continue
		b.add_theme_stylebox_override("normal", sel_style if id in selected else norm)
		b.add_theme_stylebox_override("hover", sel_style if id in selected else hov)
	for d in _tabs:
		var tb: Button = _tabs[d]
		tb.add_theme_stylebox_override("normal", _compact(UiKit.INK, UiKit.LAMP if d == _doc else UiKit.BRASS, 4 if d == _doc else 2))
		tb.add_theme_color_override("font_color", UiKit.LAMP if d == _doc else UiKit.IVORY)
	_picked.text = Game.t("pz.gate02.picked", {"n": selected.size()})
	_concl_box.text = Game.t("pz.pier01.conclusion") + " ▾\n" + (conclusion_label(conclusion) if conclusion != "" else "—")
	_concl_box.add_theme_stylebox_override("normal", _compact(Color(UiKit.BRASS.darkened(0.6), 1.0), UiKit.LAMP if conclusion != "" else UiKit.BRASS, 3))
	_done_btn.disabled = not CompareLogic.can_submit(selected, conclusion) or _done
	_tape.queue_redraw()


func _check() -> void:
	if _done or not CompareLogic.can_submit(selected, conclusion):
		return
	var r := CompareLogic.check(selected, conclusion, _v)
	if r["ok"]:
		finish()
		_refresh()
		return
	wrong(r["rule"], r["n"], r["m"])
	if level() == "easy":
		selected = Array(r["keep"])
		if not r["keep_conclusion"]:
			conclusion = ""
	else:
		selected = []
		conclusion = ""
	_refresh()


# ------------------------------------------------------------ the tape (printed form)

func _x(hour: float) -> float:
	return TAPE_PAD + (hour - _t0) * PX_PER_H


func _font() -> Font:
	return ThemeDB.fallback_font


func _amp(height: String) -> float:
	# teeth reach the 1 / 2 / 3-drop levels of the printed scale
	return {"low": RAIN_BASE - 232.0, "medium": RAIN_BASE - 192.0, "high": RAIN_BASE - 150.0}.get(height, RAIN_BASE - 150.0)


func _draw_tape() -> void:
	var w := _tape.size.x
	var h := _tape_h
	var font := _font()
	_tape.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), PAPER)
	var g0 := Y_GRID0
	var g1 := h - 20.0
	# night shading 20:00 → 06:00 (printed zone of the form)
	var day0 := floorf(_t0 / 24.0)
	var d := day0 - 1.0
	while d * 24.0 < _t1 + 24.0:
		var n0 := maxf(_x(d * 24.0 + 20.0), _x(_t0))
		var n1 := minf(_x(d * 24.0 + 30.0), _x(_t1))
		if n1 > n0:
			_tape.draw_rect(Rect2(Vector2(n0, g0), Vector2(n1 - n0, g1 - g0)), Color(UiKit.INK, 0.07))
			var k := n0 - fmod(n0, 14.0)
			while k < n1 + (g1 - g0):
				var a := Vector2(k, g1)
				var b := Vector2(k + (g1 - g0), g0)
				# clip the hatch line to the night rectangle
				if a.x < n0:
					a = Vector2(n0, g1 - (n0 - k))
				if b.x > n1:
					b = Vector2(n1, g0 + (b.x - n1))
				if a.x <= b.x and a.y >= b.y:
					_tape.draw_line(a, b, Color(UiKit.INK, 0.16), 2.0)
				k += 14.0
		d += 1.0
	# band frames and the rain scale (1 / 2 / 3 drops)
	_tape.draw_rect(Rect2(Vector2(_x(_t0), RAIN_TOP), Vector2(_x(_t1) - _x(_t0), RAIN_BASE + 12.0 - RAIN_TOP)), Color(PRINT, 0.6), false, 1.5)
	_tape.draw_rect(Rect2(Vector2(_x(_t0), WIND_TOP), Vector2(_x(_t1) - _x(_t0), WIND_H)), Color(PRINT, 0.6), false, 1.5)
	for k in 2:
		var ly := WIND_TOP + WIND_H * (k + 1) / 3.0
		_tape.draw_line(Vector2(_x(_t0), ly), Vector2(_x(_t1), ly), Color(PRINT, 0.3), 1.0)
	for lvl in ["low", "medium", "high"]:
		var yy := RAIN_BASE - _amp(lvl)
		_tape.draw_dashed_line(Vector2(_x(_t0), yy), Vector2(_x(_t1), yy), Color(PRINT, 0.25), 1.0, 6.0)
	# hour grid: every hour thin, every 3 h medium, midnight bold with the day flag; hour numbers on top (per level), HH:00 every hour at the bottom
	var every := int(_v.get("tape", {}).get("hour_labels_every", 3))
	var hr := ceilf(_t0)
	while hr <= _t1 + 0.001:
		var x := _x(hr)
		var hod := int(hr) % 24
		if hod == 0:
			_tape.draw_line(Vector2(x, Y_DATE - 16.0), Vector2(x, g1 + 8.0), PRINT, 4.0)
		elif hod % 3 == 0:
			_tape.draw_line(Vector2(x, g0), Vector2(x, g1), Color(PRINT, 0.6), 1.5)
		else:
			_tape.draw_line(Vector2(x, g0), Vector2(x, g1), Color(PRINT, 0.25), 1.0)
		if hod % every == 0:
			var lbl := str(hod)
			var fs := 20 if hod == 0 else 18
			var sw := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			_tape.draw_string(font, Vector2(x - sw * 0.5, g0 + 20.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PRINT)
		# owner 29.11: hourly time scale along the bottom edge on every level ("00:00", "01:00", "02:00" …)
		var blbl := "%02d:00" % hod
		var bfs := 18 if hod == 0 else 16
		var bsw := font.get_string_size(blbl, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs).x
		_tape.draw_string(font, Vector2(x - bsw * 0.5, g1 + 20.0), blbl, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs, PRINT)
		hr += 1.0
	# per day: header of the form, big date at noon, flag at midnight, moon at midnight, sun at noon
	var day := floorf(_t0 / 24.0)
	while day * 24.0 <= _t1:
		var mid := day * 24.0
		var dn := CompareLogic.TAPE_EPOCH_DAY + int(day)
		if mid >= _t0 - 0.01:
			var mx := _x(mid)
			_tape.draw_rect(Rect2(Vector2(mx - 28.0, Y_DATE - 46.0), Vector2(56, 30)), PRINT)
			var ds := str(dn)
			var dw := font.get_string_size(ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			_tape.draw_string(font, Vector2(mx - dw * 0.5, Y_DATE - 23.0), ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, PAPER)
			_moon(Vector2(mx + 40.0, Y_DATE - 10.0))
		var noon := mid + 12.0
		if noon > _t0 and noon < _t1:
			var date := Game.t("pz.gate02.month", {"d": dn}).to_upper()
			var dw2 := font.get_string_size(date, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
			_tape.draw_string(font, Vector2(_x(noon) - dw2 * 0.5, Y_DATE + 2.0), date, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, PRINT)
			_sun(Vector2(_x(noon) - dw2 * 0.5 - 26.0, Y_DATE - 8.0))
		# header of the form repeated at the start of every day on the roll
		var hx := maxf(_x(mid), _x(_t0)) + 14.0
		if hx < _x(_t1) - 200.0:
			var title := Game.t("pz.gate02.sheet.title")
			var sname := str(_v.get("sheet_station", ""))
			if sname == Game.data.ui("pz.gate02.sheet.station_owl_hill", "ru", {}):   # r5 (QA №8): values hold the RU name
				sname = Game.t("pz.gate02.sheet.station_owl_hill")
			var station := Game.t("pz.gate02.sheet.station", {"station": sname})
			var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			var sw2 := font.get_string_size(station, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			_tape.draw_rect(Rect2(Vector2(hx - 6.0, Y_HEAD), Vector2(tw + sw2 + 44.0, 30)), Color(PRINT, 0.8), false, 1.5)
			_tape.draw_string(font, Vector2(hx + 4.0, Y_HEAD + 21.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, PRINT)
			_tape.draw_string(font, Vector2(hx + tw + 30.0, Y_HEAD + 21.0), station, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UiKit.INK)
		day += 1.0
	# Tarn's pencil ticks «copied into the log» at the evening of every day he copied (none after the last one)
	for cm in CompareLogic.copy_marks(_v):
		if cm >= _t0 and cm <= _t1:
			var cx := _x(cm)
			_tape.draw_polyline(PackedVector2Array([Vector2(cx - 12, Y_DATE - 12), Vector2(cx - 4, Y_DATE - 3), Vector2(cx + 14, Y_DATE - 26)]), PENCIL, 3.0)
	# sample (easy): an ink bracket over the rain of the 12th, «образец», not selectable
	var smp := CompareLogic.sample(_v)
	if not smp.is_empty():
		for s in CompareLogic.rain_spans(_v):
			if s["id"] == str(smp.get("tape", "")):
				var a := _x(s["from"]) - 10.0
				var b := _x(s["to"]) + 10.0
				var by := RAIN_TOP - 6.0
				_tape.draw_polyline(PackedVector2Array([Vector2(a, by + 12), Vector2(a, by), Vector2(b, by), Vector2(b, by + 12)]), UiKit.INK, 3.0)
				var st := Game.t("pz.gate02.sample")
				_tape.draw_string(font, Vector2((a + b) * 0.5 - font.get_string_size(st, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x * 0.5, by - 6.0), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UiKit.INK)
	# upper pen: flat line at the bottom of its band, saw-tooth up to the drop level of the rain
	var pts := PackedVector2Array([Vector2(_x(_t0), RAIN_BASE)])
	var spans := CompareLogic.rain_spans(_v)
	spans.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["from"] < b["from"])
	for s in spans:
		var amp := _amp(str(s["height"]))
		pts.append(Vector2(_x(s["from"]), RAIN_BASE))
		var x := _x(s["from"])
		var up_tooth := true
		while x < _x(s["to"]) - 6.0:
			x += 6.0
			pts.append(Vector2(x, RAIN_BASE - (amp if up_tooth else amp * 0.55)))
			up_tooth = not up_tooth
		pts.append(Vector2(_x(s["to"]), RAIN_BASE))
	pts.append(Vector2(_x(_t1), RAIN_BASE))
	_tape.draw_polyline(pts, INK_PEN, 3.5)
	var ink2 := PackedVector2Array()
	for p in pts:
		ink2.append(p + Vector2(0.5, 1.0))
	_tape.draw_polyline(ink2, Color(INK_PEN, 0.5), 1.0)
	# lower pen (wind): wavy line moving between the lanes
	var wp := PackedVector2Array()
	var hh := _t0
	var wind_end := Vector2.ZERO
	while hh <= _t1 + 0.001:
		var lane := 1.0 + sin(hh / 9.0) * 0.9 + sin(hh / 3.1) * 0.15
		wind_end = Vector2(_x(hh), WIND_TOP + (lane + 0.5) * WIND_H / 3.0 - WIND_H / 6.0)
		wp.append(wind_end)
		hh += 0.5
	_tape.draw_polyline(wp, INK_PEN, 3.0)
	# the pen nibs at the end of the tape: the instrument is still writing — this is «now»
	for tip in [Vector2(_x(_t1), RAIN_BASE), wind_end]:
		_tape.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(40, -22), tip + Vector2(130, -22), tip + Vector2(130, -10), tip + Vector2(40, -10)]), UiKit.BRASS)
		_tape.draw_polyline(PackedVector2Array([tip, tip + Vector2(40, -22), tip + Vector2(130, -22)]), UiKit.WALNUT, 1.5)
	if str(_v.get("tape", {}).get("legend", "")) == "drop_icon":
		_drop(Vector2(_x(_t1) + 86.0, RAIN_BASE - 42.0), 12.0, INK_PEN)     # the drop engraved on the upper pen (easy)
	# zones: underlined on easy («what can be picked»); picked — brass wash, pen underline and a paper clip
	for z in _zones:
		var x0 := _x(z["from"])
		var x1 := _x(z["to"])
		if bool(_v.get("fragments_marked", false)):
			_tape.draw_line(Vector2(x0, RAIN_BASE + 8), Vector2(x1, RAIN_BASE + 8), Color(UiKit.INK, 0.45), 2.0)
		if z["id"] in selected:
			_tape.draw_rect(Rect2(Vector2(x0, RAIN_TOP), Vector2(x1 - x0, RAIN_BASE + 12.0 - RAIN_TOP)), Color(UiKit.BRASS, 0.28))
			_tape.draw_line(Vector2(x0, RAIN_BASE + 10), Vector2(x1, RAIN_BASE + 10), UiKit.MAPLE, 6.0)
			_clip(Vector2(x0, RAIN_TOP - 4))
	# a picked entry of the weather log (decision 92: the log is on its sheet) — its day marked on the tape: a brass
	# wash over the day's date band, a pen line under it, a clip at its start (only the day — nothing the entry hides)
	for id in selected:
		if CompareLogic.doc_of(str(id), _v) != "journal":
			continue
		var m := RegEx.create_from_string("^j(\\d+)_").search(str(id))
		if m == null:
			continue
		var dh := CompareLogic.tape_hour("%s Oct 00:00" % m.get_string(1))
		var jx0 := maxf(_x(dh), _x(_t0))
		var jx1 := minf(_x(dh + 24.0), _x(_t1))
		if jx1 > jx0:
			_tape.draw_rect(Rect2(Vector2(jx0, Y_DATE - 22.0), Vector2(jx1 - jx0, Y_GRID0 - Y_DATE + 18.0)), Color(UiKit.BRASS, 0.3))
			_tape.draw_line(Vector2(jx0, Y_GRID0 - 3.0), Vector2(jx1, Y_GRID0 - 3.0), UiKit.MAPLE, 6.0)
			_clip(Vector2(jx0, Y_DATE - 26.0))


func _moon(c: Vector2) -> void:
	_tape.draw_circle(c, 9.0, PRINT)
	_tape.draw_circle(c + Vector2(5, -3), 8.0, PAPER)


func _sun(c: Vector2) -> void:
	_tape.draw_arc(c, 6.0, 0, TAU, 16, PRINT, 2.0)
	for k in 8:
		var a := TAU * k / 8.0
		_tape.draw_line(c + Vector2.from_angle(a) * 9.0, c + Vector2.from_angle(a) * 13.0, PRINT, 2.0)


func _clip(p: Vector2) -> void:
	_tape.draw_polyline(PackedVector2Array([p + Vector2(4, 30), p + Vector2(4, 4), p + Vector2(14, 4), p + Vector2(14, 34), p + Vector2(8, 34), p + Vector2(8, 10)]), UiKit.WALNUT, 2.5)


func _drop(c: Vector2, r: float, col: Color, ci: CanvasItem = null) -> void:
	var cv: CanvasItem = ci if ci != null else _tape
	cv.draw_circle(c + Vector2(0, r * 0.3), r * 0.7, col)
	cv.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.62, r * 0.05), c + Vector2(0, -r), c + Vector2(r * 0.62, r * 0.05)]), col)


## The fixed left margin of the form: what the bands mean, printed (does not scroll).
func _draw_legend() -> void:
	var L := _legend
	L.draw_rect(Rect2(Vector2.ZERO, L.size), PAPER.darkened(0.06))
	L.draw_line(Vector2(L.size.x, 0), Vector2(L.size.x, L.size.y), PRINT, 2.0)
	# rain band: a cloud with two drops, then the scale — dash = dry, 1 / 2 / 3 drops at their heights
	var cl := Vector2(30, RAIN_TOP + 10)
	L.draw_arc(cl + Vector2(10, 8), 10, PI, TAU, 10, PRINT, 3.0)
	L.draw_arc(cl + Vector2(26, 4), 13, PI, TAU, 12, PRINT, 3.0)
	L.draw_arc(cl + Vector2(42, 10), 9, PI, TAU, 10, PRINT, 3.0)
	L.draw_line(cl + Vector2(0, 10), cl + Vector2(51, 10), PRINT, 3.0)
	_drop(cl + Vector2(14, 30), 8.0, PRINT, L)
	_drop(cl + Vector2(32, 34), 8.0, PRINT, L)
	var x0 := 70.0
	for lvl in [["low", 1], ["medium", 2], ["high", 3]]:
		var yy := RAIN_BASE - _amp(lvl[0])
		for k in int(lvl[1]):
			_drop(Vector2(L.size.x - 12.0 - k * 14.0, yy), 7.0, PRINT, L)
	L.draw_line(Vector2(x0 + 4, RAIN_BASE), Vector2(L.size.x - 6, RAIN_BASE), PRINT, 4.0)
	# wind band: a flag on a pole; lanes — boat (lake), roof (house), gate (road)
	L.draw_line(Vector2(18, WIND_TOP + 6), Vector2(18, WIND_TOP + 36), PRINT, 3.0)
	L.draw_colored_polygon(PackedVector2Array([Vector2(18, WIND_TOP + 6), Vector2(44, WIND_TOP + 12), Vector2(18, WIND_TOP + 19)]), PRINT)
	var lh := WIND_H / 3.0
	var x := 80.0
	var col := UiKit.INK
	var y0 := WIND_TOP + lh * 0.5
	L.draw_colored_polygon(PackedVector2Array([Vector2(x - 12, y0), Vector2(x + 12, y0), Vector2(x + 7, y0 + 7), Vector2(x - 7, y0 + 7)]), col)
	L.draw_line(Vector2(x, y0), Vector2(x, y0 - 9), col, 2.0)
	var y1 := WIND_TOP + lh * 1.5
	L.draw_polyline(PackedVector2Array([Vector2(x - 12, y1 + 6), Vector2(x, y1 - 6), Vector2(x + 12, y1 + 6)]), col, 3.0)
	var y2 := WIND_TOP + lh * 2.5
	for dx in [-10.0, -3.0, 4.0, 11.0]:
		L.draw_line(Vector2(x + dx, y2 - 8), Vector2(x + dx, y2 + 8), col, 2.0)
	# easy: the same drop as on the pen bracket of the instrument
	if str(_v.get("tape", {}).get("legend", "")) == "drop_icon":
		_drop(Vector2(20, RAIN_BASE - 40.0), 12.0, INK_PEN, L)


func show_card(title: String, body: String, body_color: Color = UiKit.IVORY) -> void:
	super.show_card(title, body, body_color)
	if _picked:
		_picked.visible = not card_visible()


func hide_card() -> void:
	super.hide_card()
	if _picked:
		_picked.visible = true


# ------------------------------------------------------------ v2.0: «Сбросить» (slice-01-spec 16.2)

func _stage_dirty() -> bool:
	return not selected.is_empty() or conclusion != ""


func _reset_snapshot() -> Variant:
	return {"selected": selected.duplicate(), "conclusion": conclusion}


func _reset_restore(snap: Variant) -> void:
	selected = Array(snap["selected"])
	conclusion = str(snap["conclusion"])
	_refresh()


func _reset_stage() -> void:
	selected = []
	conclusion = ""
	_refresh()
