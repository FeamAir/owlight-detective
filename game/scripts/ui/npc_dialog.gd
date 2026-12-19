class_name NpcDialog
extends Overlay
## Talk with a person in the world (spec 14.3, designer.md 7.3, writer.md 3.2): portraits (the person or the pair on
## the left, Clara on the right; the speaker is lit, the listener dimmed), the intro once, then the topic menu —
## cards ≥ 56 dp, heard ones dimmed with a tick (can be asked again), new ones marked «новое», the farewell button
## always there. Lines play in the dialogue plate (DialogueBox, frame mode — portraits are this screen's).
## Back closes the talk without the farewell (the person stays). Logic — NpcLogic.

signal ended(dialog_id: String, farewell: bool, on_end: Dictionary, given: Array)

var dialog_id := ""
var state := "intro"              # intro / menu / topic / farewell — for tests
var given: Array = []             # IDs given during the talk (toasts after it closes)
var _menu: PanelContainer
var _list: VBoxContainer
var _bye: Button                  # the farewell: always on screen, under the scrolling list
var _tut: Label
var _more: Control                # r5 (QA №27): «there is more below» — a fade and an arrow over the list's lower edge
var _topics_sc: ScrollContainer
var _portraits := {}              # speaker → PortraitView (the painting, or the vector draft without one)
var _box: DialogueBox
var _farewell_done := false
var _on_end: Dictionary = {}


func setup(did: String) -> NpcDialog:
	dialog_id = did
	return self


func _ready() -> void:
	add_child(UiKit.dim_layer(0.25))
	var dl := NpcLogic.dialog(Game.data, dialog_id)
	var parts: Array = dl.get("participants", [])
	var left: Array = parts.filter(func(p: String) -> bool: return p != "CLARA")
	for i in left.size():
		_add_portrait(str(left[i]), false, i, left.size())
	if "CLARA" in parts:
		_add_portrait("CLARA", true, 0, 1)
	_build_menu()
	_light("")
	# v2.0 (owner note 1, designer 7): through a closed door — the door with a strip of light instead of the portrait,
	# «Голос за дверью»; Felix's door opens a crack after his first line (voice_first), Julian's stays shut (voice_only)
	var voice: Array = []
	if bool(dl.get("voice_only", false)):
		voice.append_array(Array(dl.get("intro", [])) + Array(dl.get("intro_again", [])))   # zone 3: Ida's door
		for t in dl.get("topics", []):
			for ln in t.get("lines", []):
				if NpcLogic.speaker_of(Game.data, str(ln)) != "CLARA":
					voice.append(str(ln))
	elif not Game.state.has("met." + dialog_id):
		voice = Array(dl.get("voice_first", []))
	Game.voice_lines.clear()
	for ln in voice:
		if NpcLogic.speaker_of(Game.data, str(ln)) != "CLARA":     # Clara's own «Господин Ром?» keeps her name
			Game.voice_lines[ln] = true
	if not voice.is_empty():
		_door_portrait(left, str(dl.get("door_image", "cu_corr_felixdoor")))
	var intro := NpcLogic.open_dialog(Game.state, dialog_id)
	if intro.is_empty():
		_show_menu()
	else:
		state = "intro"
		_play(intro, func() -> void:
			if not bool(dl.get("voice_only", false)) and not voice.is_empty():
				Game.voice_lines.clear()
				_restore_portraits(left)
			_show_menu())


var _door: Control


## The closed door instead of the portrait: Felix's (cu_corr_felixdoor) or the dialog's own door_image (zone 3: Ida).
func _door_portrait(left: Array, image: String = "cu_corr_felixdoor") -> void:
	for sp in left:
		if _portraits.has(sp):
			(_portraits[sp] as Control).visible = false
	var tex := Game.data.texture("cu", image)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.clip_contents = true
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.anchor_top = 1.0; tr.anchor_bottom = 1.0
	tr.offset_left = 30; tr.offset_right = 430; tr.offset_top = -600; tr.offset_bottom = -40
	add_child(tr)
	move_child(tr, 1)
	_door = tr


func _restore_portraits(left: Array) -> void:
	if _door:
		_door.queue_free()
		_door = null
	for sp in left:
		if _portraits.has(sp):
			(_portraits[sp] as Control).visible = true


func _exit_tree() -> void:
	Game.voice_lines.clear()


## Portrait slots of the same size as in DialogueBox (painted busts of one scale): Clara on the right, the person
## (or the pair, the second one a little further in) on the left; the text plate covers only the lower part.
func _add_portrait(sp: String, right: bool, i: int, n: int) -> void:
	var c := PortraitView.new(sp)
	c.anchor_top = 1.0; c.anchor_bottom = 1.0
	if right:
		c.anchor_left = 1.0; c.anchor_right = 1.0
		c.offset_left = -DialogueBox.SLOT_X - DialogueBox.SLOT_W; c.offset_right = -DialogueBox.SLOT_X
	else:
		var x := DialogueBox.SLOT_X + i * (280.0 if n > 1 else 0.0)
		c.offset_left = x; c.offset_right = x + DialogueBox.SLOT_W
	c.offset_top = DialogueBox.SLOT_BOTTOM - DialogueBox.SLOT_H
	c.offset_bottom = DialogueBox.SLOT_BOTTOM
	add_child(c)
	_portraits[sp] = c


## The speaker is brighter, a little higher and in front of the other person; the others dimmed 40 % (дизайн 3.9).
func _light(sp: String) -> void:
	for k in _portraits:
		var c: PortraitView = _portraits[k]
		var on: bool = sp == "" or k == sp
		c.set_lit(on)
		var drop := 0.0 if on or sp == "" else DialogueBox.LISTENER_DROP
		c.offset_top = DialogueBox.SLOT_BOTTOM - DialogueBox.SLOT_H + drop
		c.offset_bottom = DialogueBox.SLOT_BOTTOM + drop
		if k == sp:
			move_child(c, _portraits.values().map(func(p: Control) -> int: return p.get_index()).max())


func _build_menu() -> void:
	_menu = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.94)
	sb.border_color = UiKit.BRASS
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 24; sb.content_margin_right = 24; sb.content_margin_top = 18; sb.content_margin_bottom = 18
	_menu.add_theme_stylebox_override("panel", sb)
	_menu.anchor_left = 0.32; _menu.anchor_right = 0.70; _menu.anchor_top = 0.04; _menu.anchor_bottom = 0.96
	add_child(_menu)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_menu.add_child(v)
	_tut = UiKit.label("", UiKit.FONT_UI, UiKit.LAMP)
	_tut.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tut.visible = false
	v.add_child(_tut)
	var sc := TouchScroll.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	sc.add_child(_list)
	_topics_sc = sc
	_more = Control.new()
	_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_more.draw.connect(func() -> void:
		var w := _more.size.x
		var h := _more.size.y
		var clear := Color(UiKit.LAKE_DUSK, 0.0)
		var solid := Color(UiKit.LAKE_DUSK, 0.96)
		_more.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
			PackedColorArray([clear, clear, solid, solid]))
		var c := Vector2(w * 0.5, h - 18)
		_more.draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -8), c + Vector2(16, -8), c + Vector2(0, 8)]), UiKit.LAMP))
	_more.visible = false
	add_child(_more)
	sc.resized.connect(_update_more)
	sc.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: _update_more())
	sc.get_v_scroll_bar().changed.connect(_update_more)
	_bye = UiKit.button("", 0.0, true)
	_bye.custom_minimum_size.y = UiKit.BIG_TAP
	_bye.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bye.pressed.connect(say_farewell)
	v.add_child(_bye)
	_menu.visible = false


## Topic buttons in the order of the data; heard — dimmed with a tick; new — «новое»; the farewell at the end.
func _show_menu() -> void:
	state = "menu"
	_light("")
	for c in _list.get_children():
		c.queue_free()
	var tut_on := not Game.state.has("tut.UI-TUT-11")
	_tut.text = Game.t("UI-TUT-11")
	_tut.visible = tut_on
	Game.state.set_flag("tut.UI-TUT-11")
	for t in NpcLogic.topics(Game.state, dialog_id):
		var tid := str(t["id"])
		var heard := NpcLogic.heard(Game.state, tid)
		var text := Game.t(str(t["label"]))
		if heard:
			text = "✓  " + text
		elif NpcLogic.is_new(Game.state, tid):
			text += "   • " + Game.t("UI-TOPIC-NEW")
		var b := UiKit.button(text)
		b.custom_minimum_size.y = UiKit.TAP          # r5 (QA №27): four topics fit above «Спасибо» without a cut
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if heard:
			b.modulate = Color(1, 1, 1, 0.6)
		b.set_meta("topic", tid)
		b.pressed.connect(choose.bind(tid))
		_list.add_child(b)
	var fw := NpcLogic.farewell(Game.data, dialog_id)
	_bye.text = Game.t(str(fw.get("label", "btn.back")))
	NpcLogic.mark_shown(Game.state, dialog_id)
	_menu.visible = true
	_update_more.call_deferred()


## The «more below» fade sits over the lower 56 px of the topic list while the list can still scroll down.
func _update_more() -> void:
	if _more == null or _topics_sc == null:
		return
	var bar := _topics_sc.get_v_scroll_bar()
	var r := _topics_sc.get_global_rect()
	_more.position = Vector2(r.position.x, r.end.y - 56.0) - get_global_rect().position
	_more.size = Vector2(r.size.x - 24.0, 56.0)
	_more.visible = _menu.visible and bar.max_value - bar.page - bar.value > 8.0
	_more.queue_redraw()


## Topic IDs on the menu now (tests).
func menu_topics() -> Array:
	var out: Array = []
	for b in _list.get_children():
		if not b.is_queued_for_deletion() and str(b.get_meta("topic", "")) != "":
			out.append(str(b.get_meta("topic")))
	return out


func topic_button(tid: String) -> Button:
	if tid == "":
		return _bye
	for b in _list.get_children():
		if not b.is_queued_for_deletion() and str(b.get_meta("topic", "-")) == tid:
			return b
	return null


func choose(tid: String) -> void:
	if state != "menu":
		return
	var t := NpcLogic.topic(Game.state, dialog_id, tid)
	if t.is_empty():
		return
	state = "topic"
	_menu.visible = false
	_more.visible = false
	_play(Array(t.get("lines", [])), func() -> void:
		given.append_array(NpcLogic.finish_topic(Game.state, dialog_id, tid))
		Game.state_changed.emit()
		# zone 10 (BIL-03): the topic leads onto a puzzle screen — the talk closes, explore opens the puzzle
		var opz := str(t.get("opens_puzzle", ""))
		if opz != "" and not Game.state.is_solved(opz):
			_on_end = {"puzzle": opz}
			close()
			return
		_show_menu())


func say_farewell() -> void:
	if state != "menu":
		return
	state = "farewell"
	_menu.visible = false
	_more.visible = false
	var lines := NpcLogic.farewell_lines(Game.state, dialog_id)
	_play(lines, func() -> void:
		_on_end = NpcLogic.finish_farewell(Game.state, dialog_id)
		_farewell_done = true
		Game.state_changed.emit()
		close())


func _play(lines: Array, done: Callable) -> void:
	if lines.is_empty():
		done.call()
		return
	_box = DialogueBox.new()
	add_child(_box)
	_box.line_shown.connect(func(id: String) -> void: _light(NpcLogic.speaker_of(Game.data, id)))
	_box.finished.connect(func() -> void:
		_box = null
		done.call())
	_box.play(lines, "frame")


## The line box on screen (tests advance it).
func box() -> DialogueBox:
	return _box


func on_back() -> bool:
	if state == "menu":
		close()
	return true


func close() -> void:
	ended.emit(dialog_id, _farewell_done, _on_end, given)
	super.close()
