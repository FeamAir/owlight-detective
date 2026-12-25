class_name DocumentView
extends Overlay
## Document reading mode (дизайн 3.10): paper in the centre, ≥18 sp, scroll. Text is set by the engine
## (handwriting fonts later: Tarn — Caveat, Clara — her own hand), so RU/EN are identical in layout.

var doc_id := ""
var extra_text := ""
var title_text := ""               # a document without an entry (a sheet on the wall, QA pass 3 K4)


func setup(id: String, extra: String = "") -> DocumentView:
	doc_id = id
	extra_text = extra
	return self


var picture := ""                  # a close-up shown above the text (zone 7: the maker's plate, QA paint r1 С-5)


func with_picture(asset: String) -> DocumentView:
	picture = asset
	return self


## The parameters of the clock texts (QA pass 3 B1/B2): the passport and the back of Midnight's note, from values
## PZ-HALL-01.passport — {bob_mark_from_bottom}, {anchor_span_teeth}, {going_hole}, {strike_hole}, {spring_len},
## {stop_free_dir}.
## JSON numbers come as floats: «2», not «2.0» (QA pass 4 С-1).
static func _int_str(x: Variant) -> String:
	if x == null:
		return ""
	if typeof(x) == TYPE_FLOAT and float(x) == floorf(float(x)):
		return str(int(x))
	return str(x)


## Owner notes v3 11: every sum of money with its currency — «— 52» → «— 52 кр.» (money.unit; times, years untouched).
static func money(text: String) -> String:
	var re := RegEx.new()
	re.compile("— (\\d+)(?![\\d:.,]\\d)")
	return re.sub(text, "— $1 " + Game.t("money.unit"), true)


const MONEY_DOCS := ["DOC-MARTHA-LEDGER"]


static func clock_params() -> Dictionary:
	var v := Game.data.values("PZ-HALL-01", Game.state.difficulty if Game.state else "hard")
	var pas: Dictionary = v.get("passport", {})
	var dial: Dictionary = pas.get("dial", v.get("winding", {}))
	return {"bob_mark_from_bottom": _int_str(pas.get("bob_mark_from_bottom")), "anchor_span_teeth": _int_str(pas.get("anchor_span_teeth")),
		"going_hole": _int_str(dial.get("going_hole")), "strike_hole": _int_str(dial.get("strike_hole")),
		"spring_len": Game.t("spring." + str(pas.get("spring", "short"))),
		"stop_free_dir": Game.t("dir." + str(pas.get("strike_stop", {}).get("free", "right")))}


## Every parameter a document text may use: the clock passport (clock_params) and Martha's book — {mark_sum},
## {envelope}, {post_fee} from values PZ-KIT-02 (slice-02-texts 13.4 v2.1).
static func doc_params() -> Dictionary:
	var p := clock_params()
	p.merge(LedgerText.params(kit02_values()), true)
	return p


static func kit02_values() -> Dictionary:
	return Game.data.values("PZ-KIT-02", Game.state.difficulty if Game.state else "hard")


static func _tr(key: String, params: Dictionary = {}) -> String:
	return Game.t(key, params)


static func doc_text(id: String) -> String:
	var d := Game.data.document(id)
	var out := ""
	var lvl: String = Game.state.difficulty if Game.state else "hard"
	if str(d.get("builder", "")) == "ledger":         # zone 2: Martha's book — numbers from values (13.4 v2.1)
		out = LedgerText.book_page(kit02_values(), lvl, _tr)
	elif str(d.get("builder", "")) == "loanbook":    # zone 3: the loan book of the library — rows from values (spec 6.2)
		out = Zone3.loanbook_text(Game.data, lvl, _tr)
	elif str(d.get("builder", "")) == "journal":     # zone 4: the doctor's journal — rows from values (spec 6.3)
		out = Zone4.journal_text(Game.data, lvl, _tr)
	elif str(d.get("builder", "")) == "kit_table":   # zone 4: the prescriptions of the medicine chest (spec 6.4)
		out = Zone4.kit_table_text(Game.data, lvl, _tr)
	elif str(d.get("builder", "")) == "schedule":    # zone 4: the watering chart of the orangery (spec 6.6)
		out = Zone4.schedule_text(Game.data, lvl, _tr)
	elif str(d.get("builder", "")) == "ida_facts":   # zone 6: the entries of the catalogue where they lie (spec 6.1)
		out = Zone6.facts_text(Game.data, lvl, id, _tr)
	elif str(d.get("builder", "")) in ["shed_inventory", "maker_plate", "ida_gearcards"]:   # zone 7: from values
		out = Zone7.doc_text(Game.data, lvl, id, _tr)
	elif str(d.get("builder", "")) in ["sec_calendar", "sec_schedule", "sec_carbon", "lib_handbook", "mus_boxes"]:
		out = Zone8.doc_text(Game.data, lvl, id, _tr)   # zone 8: from values (slice-08-spec 6.2–6.7)
	elif str(d.get("builder", "")) in ["nurs_frieze", "nurs_drawing", "boud_contract", "boud_list"]:
		out = Zone9.doc_text(Game.data, lvl, id, _tr)   # zone 9: from values (slice-09-spec 6.1, 6.4, 6.6)
	elif str(d.get("builder", "")) == "maze_legend": # zone 4: Tarn's key to the garden signs — its text layer (QA К1)
		out = "\n".join(MazeLegendView.text_lines(Game.data, lvl, _tr))
	elif d.has("text_by_level_keys"):                 # zone 3: a key per level (the lid note of the gallery box)
		out = Game.t(str(d["text_by_level_keys"].get(lvl, d.get("text", ""))), doc_params())
	elif d.has("line"):
		out = Game.line(d["line"])
	elif d.has("text_by_level"):
		out = Game.t("%s.%s" % [d["text_by_level"], lvl], doc_params())
	elif d.has("text"):                               # zone 2: one text on every level
		out = Game.t(str(d["text"]), doc_params())
	if id in MONEY_DOCS:
		out = money(out)
	# the title is shown above the text — not again as its first line (QA pass 4 С-1)
	var ttl := Game.t(str(d.get("title", ""))) if d.has("title") else ""
	if ttl != "" and out.begins_with(ttl):
		out = out.substr(ttl.length()).strip_edges(true, false)
	var extra: Variant = d.get("extra_by_level", {}).get(lvl)
	if extra != null:                                 # zone 2: the earlier weeks of Martha's book (every level, v2.1)
		out += "\n\n" + Game.t(str(extra), doc_params())
	# zone 2: the «pendulum in a square» mark is a picture, never a word (spec 5.2) — the engine draws the glyph
	return out.replace("[знак]", "⧈").replace("[mark]", "⧈")


## The painted close-up behind a document's paper, dimmed, with its layers (notebook.yaml `backdrop`; QA zone 8 paint
## r1 С-6: the calendar over the desk, the schedule over its frame, the plate over the glass case of the level).
static func backdrop_of(id: String) -> String:
	return str(Game.data.document(id).get("backdrop", "")) if id != "" else ""


## The close-up above the text by level (notebook.yaml `picture_by_level`; zone 8: the owl's box, where there is one).
static func picture_of(id: String, lvl: String) -> String:
	return str(Game.data.document(id).get("picture_by_level", {}).get(lvl, "")) if id != "" else ""


func _ready() -> void:
	add_child(UiKit.dim_layer(0.75))
	var bd := backdrop_of(doc_id)
	if bd != "" and Game.data.texture("cu", bd) != null:
		add_child(CloseupLayers.backdrop(bd, 0.35))
	if picture == "":
		picture = picture_of(doc_id, Game.state.difficulty if Game.state else "hard")
	if doc_id == "DOC-TICKET":
		# v1.4: the ticket is drawn by code (TicketView), fields by level from the values
		var tv := TicketView.new().setup(Game.state.difficulty)
		tv.anchor_left = 0.06; tv.anchor_right = 0.94; tv.anchor_top = 0.04; tv.anchor_bottom = 0.82
		add_child(tv)
		add_back_button()
		return
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", UiKit.paper_box())
	# the paper ends above the bottom row (Back, the line strip): no line of the text is ever under Clara's thought
	# (QA zone 7 r1: the last route line of the shed inventory went under it before any scrolling)
	paper.anchor_left = 0.15; paper.anchor_right = 0.85; paper.anchor_top = 0.05; paper.anchor_bottom = 1.0
	paper.offset_bottom = -32 - UiKit.BIG_TAP
	add_child(paper)
	var scroll := TouchScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	paper.add_child(scroll)
	# the scroll bar keeps its own strip: the text never runs under it (QA zone 7 r1: the shed inventory's route line
	# cut by the bar on the right; as zone 5 r2 О-3)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", int(TouchScroll.BAR) + 8)
	scroll.add_child(pad)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(v)
	var title := title_text
	if doc_id != "":
		title = Game.t(Game.data.document(doc_id).get("title", doc_id))
	v.add_child(UiKit.label(title, UiKit.FONT_SUB + 4, UiKit.WALNUT))
	# zone 4: Tarn's drawing of the key to the garden signs above its text; the garden notebook has the same drawing
	# (slice-04-texts doc.garden.book, QA К1)
	if doc_id != "" and (str(Game.data.document(doc_id).get("builder", "")) == "maze_legend" or doc_id == "DOC-GARDEN-BOOK"):
		v.add_child(MazeLegendView.new().setup(Game.state.difficulty if Game.state else "hard", UiKit.INK, false))
	# zone 8: the calendar's inks and the boxes' hammers are a picture (the text stays below for the calendar)
	var z8b := str(Game.data.document(doc_id).get("builder", "")) if doc_id != "" else ""
	if Zone8DocPicture.handles(z8b):
		v.add_child(Zone8DocPicture.new().setup(z8b, Game.state.difficulty if Game.state else "hard"))
	if picture != "" and Game.data.texture("cu", picture) != null:
		var pic := TextureRect.new()
		pic.name = "Picture"
		pic.texture = Game.data.texture("cu", picture)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(0, 240)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(pic)
	var body_text := doc_text(doc_id) if doc_id != "" else extra_text
	if z8b == "sec_calendar":
		body_text = ""                                 # the drawn page is the calendar; its text is for tests
	# zone 9: the eight rows of the nursery rose fit the page whole at a step smaller size (QA z9 r1 М-6: the new
	# eighth sign, the Wave, was cut by the bottom edge)
	var fs := UiKit.FONT_UI if z8b == "nurs_frieze" else UiKit.FONT_SUB + 2
	var body := UiKit.label(body_text, fs, UiKit.INK)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	# the line strip sits in the bottom row (explore_screen, QA zone 6 r2 Н-4), now below the paper: a little air
	# under the last line
	var tail := Control.new()
	tail.name = "StripRoom"
	tail.custom_minimum_size = Vector2(0, 12)
	v.add_child(tail)
	add_back_button()
