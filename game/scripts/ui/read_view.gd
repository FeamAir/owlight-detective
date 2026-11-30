class_name ReadView
extends Overlay
## A found text is read first (slice-02-spec v2.0-C.3, designer 4): the full-screen reader, ≥ 18 sp, no timer;
## «Дальше» (ui.next) appears after 1.5 s, then the sheet goes to the notebook — «Добавлено в блокнот: …»
## (ui.added_notebook) — and only then Clara's conclusion. A document with a back side (DOC-PATH-000) shows
## «Перевернуть» (doc.flip) first; «Дальше» after the back was read. `read` when done; the text is given then.

signal read

const NEXT_DELAY := 1.5

var doc_id := ""
var _back_side := false
var _body: Label
var _title: Label
var _next: Button
var _flip: Button
var _toast: Label


func setup(id: String) -> ReadView:
	doc_id = id
	return self


func has_back() -> bool:
	return doc_id == "DOC-PATH-000"


static func title_of(id: String) -> String:
	if id.begins_with("CL-"):
		var c := Game.data.clue(id)
		return Game.t(str(c.get("text", id)), c.get("params", {}))
	return Game.t(str(Game.data.document(id).get("title", id)))


## The found text itself (QA pass 3 C1), not the card's title: the imprint of the notary letter, the table of signs.
const CLUE_TEXTS := {"CL-NOTARY-NOTE": "doc.notary.main"}


func text_now() -> String:
	if doc_id == "CL-SIGNS-1":
		# QA pass 4 С-5: only the four signs of the tiles (values PZ-LIV-01.layout), with their number, colour and side
		var rows: Array = []
		var lay: Dictionary = Game.data.values("PZ-LIV-01", Game.state.difficulty).get("layout", {})
		for side in lay:
			var sg := str(lay[side])
			rows.append("%s — %d · %s · %s" % [Game.t("sign." + sg), int(Game.data.sign_def(sg).get("number", 0)),
				Game.t("colour." + sg), Game.t("compass." + str(side))])
		return "\n".join(rows)
	if CLUE_TEXTS.has(doc_id):
		return Game.t(str(CLUE_TEXTS[doc_id]))
	if doc_id.begins_with("CL-"):
		return title_of(doc_id)
	if _back_side:
		return back_text(Game.state.difficulty)
	return DocumentView.doc_text(doc_id)


## The back of Midnight's note (doc.path000.back.*): easy / normal three numbered drawings, hard four (no words).
static func back_text(level: String) -> String:
	if level == "hard":
		return Game.t("doc.path000.back.hard", DocumentView.clock_params())
	var out: Array = []
	for i in 3:
		out.append("%d — %s" % [i + 1, Game.t("doc.path000.back.%d" % (i + 1))])
	return "\n".join(out)


func _ready() -> void:
	add_child(UiKit.dim_layer(0.8))
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", UiKit.paper_box())
	paper.anchor_left = 0.14; paper.anchor_right = 0.86; paper.anchor_top = 0.05; paper.anchor_bottom = 0.8
	add_child(paper)
	var scroll := TouchScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	paper.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	_title = UiKit.label("", UiKit.FONT_SUB + 4, UiKit.WALNUT)
	v.add_child(_title)
	_body = UiKit.label("", UiKit.FONT_SUB + 2, UiKit.INK)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(_body)
	# the back of Midnight's note: Tarn's numbered drawings (values PZ-STUDY-02.all.note_back_pictures, QA pass 3 B2)
	_pics = Control.new()
	_pics.custom_minimum_size = Vector2(0, 170)
	_pics.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pics.draw.connect(_draw_pics)
	_pics.visible = false
	v.add_child(_pics)
	_next = UiKit.button(Game.t("ui.next"), 260, true)
	_next.anchor_left = 1.0; _next.anchor_right = 1.0; _next.anchor_top = 1.0; _next.anchor_bottom = 1.0
	_next.offset_left = -284; _next.offset_right = -24; _next.offset_top = -24 - UiKit.BIG_TAP; _next.offset_bottom = -24
	_next.pressed.connect(next)
	_next.visible = false
	add_child(_next)
	if has_back():
		_flip = UiKit.button(Game.t("doc.flip"), 300, true)
		_flip.anchor_left = 1.0; _flip.anchor_right = 1.0; _flip.anchor_top = 1.0; _flip.anchor_bottom = 1.0
		_flip.offset_left = -324; _flip.offset_right = -24; _flip.offset_top = -24 - UiKit.BIG_TAP; _flip.offset_bottom = -24
		_flip.pressed.connect(flip)
		_flip.visible = false
		add_child(_flip)
	_toast = UiKit.label("", UiKit.FONT_UI - 2, UiKit.LAMP)
	_toast.anchor_left = 0.14; _toast.anchor_right = 0.7; _toast.anchor_top = 1.0; _toast.anchor_bottom = 1.0
	_toast.offset_top = -24 - UiKit.BIG_TAP; _toast.offset_bottom = -24
	_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast)
	_show()


func _show() -> void:
	_title.text = Game.t("doc.path000.back.title") if _back_side else title_of(doc_id)
	_body.text = text_now()
	if _pics:
		_pics.visible = _back_side
		_pics.queue_redraw()
	if _flip:
		_flip.visible = false
	_next.visible = false
	get_tree().create_timer(NEXT_DELAY).timeout.connect(_show_button)


func _show_button() -> void:
	var btn := _flip if (has_back() and not _back_side) else _next
	if btn:
		btn.visible = true


var _pics: Control


func pictures() -> Array:
	return Array(Game.data.values("PZ-STUDY-02", Game.state.difficulty).get("note_back_pictures", {}).get(Game.state.difficulty, []))


## Pencil drawings, no words: a key in both holes / a key with a hammer (strike) / a key with a pendulum (going), a hand
## at the pendulum, a lever behind the dial with an arrow, the owl hand on 12.
func _draw_pics() -> void:
	var ink := Color(0.2, 0.16, 0.12)
	var pics := pictures()
	var w := _pics.size.x / maxf(1.0, pics.size())
	var font := ThemeDB.fallback_font
	for i in pics.size():
		var c := Vector2(w * (i + 0.5), 95)
		_pics.draw_rect(Rect2(c - Vector2(w * 0.42, 80), Vector2(w * 0.84, 160)), ink, false, 2.0)
		_pics.draw_string(font, c + Vector2(-w * 0.4, -54), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, ink)
		var id := str(pics[i])
		if id.begins_with("key"):
			_pics.draw_circle(c + Vector2(-20, 0), 10, ink)
			_pics.draw_line(c + Vector2(-10, 0), c + Vector2(26, 0), ink, 4.0)
			_pics.draw_line(c + Vector2(18, 0), c + Vector2(18, 10), ink, 3.0)
			if id == "key_both_holes":
				_pics.draw_circle(c + Vector2(-30, 36), 6, ink)
				_pics.draw_circle(c + Vector2(30, 36), 6, ink)
			elif id == "key_hammer":
				_pics.draw_line(c + Vector2(0, 30), c + Vector2(30, 50), ink, 4.0)
				_pics.draw_rect(Rect2(c + Vector2(26, 44), Vector2(16, 10)), ink)
			elif id == "key_pendulum":
				_pics.draw_line(c + Vector2(10, 24), c + Vector2(10, 56), ink, 2.0)
				_pics.draw_circle(c + Vector2(10, 60), 8, ink)
		elif id == "hand_pendulum":
			_pics.draw_line(c + Vector2(0, -30), c + Vector2(0, 30), ink, 2.0)
			_pics.draw_circle(c + Vector2(0, 36), 10, ink)
			_pics.draw_arc(c + Vector2(-26, 36), 12, 0, TAU, 12, ink, 2.0)
		elif id.begins_with("lever"):
			_pics.draw_arc(c, 34, 0, TAU, 24, ink, 2.0)
			_pics.draw_line(c + Vector2(0, 0), c + Vector2(0, 40), ink, 4.0)
			var dir := 1.0 if id.ends_with("right") else -1.0
			_pics.draw_line(c + Vector2(0, 50), c + Vector2(36 * dir, 50), ink, 3.0)
			_pics.draw_line(c + Vector2(36 * dir, 50), c + Vector2(28 * dir, 44), ink, 3.0)
			_pics.draw_line(c + Vector2(36 * dir, 50), c + Vector2(28 * dir, 56), ink, 3.0)
		elif id.begins_with("owl_hand"):
			_pics.draw_arc(c, 40, 0, TAU, 24, ink, 2.0)
			_pics.draw_line(c, c + Vector2(0, -34), ink, 3.0)
			_pics.draw_string(font, c + Vector2(-12, -42), "12", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)


## «Перевернуть»: the back side (DLG-STUDY-018 / -H is Clara's thought on it).
func flip() -> void:
	if not has_back() or _back_side:
		return
	_back_side = true
	var ln := "DLG-STUDY-018-H" if Game.state.difficulty == "hard" else "DLG-STUDY-018"
	Game.state.note_line(ln)
	_show()


## «Дальше»: the sheet goes to the notebook.
func next() -> void:
	if _leaving:
		return
	if has_back() and not _back_side:
		flip()
		return
	_leaving = true
	Game.state.give(doc_id)
	_toast.text = Game.t("ui.added_notebook", {"item": title_of(doc_id)})
	_next.visible = false
	Audio.play("page_turn")
	get_tree().create_timer(0.8).timeout.connect(_leave)


var _leaving := false


func _leave() -> void:
	read.emit()
	close()


## Android Back: reading is never skipped by accident — Back works like «Дальше» once it is shown.
func on_back() -> bool:
	if _next and _next.visible:
		next()
	return true
