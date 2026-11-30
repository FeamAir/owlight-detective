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
var _portraits := {}              # speaker → Control (TextureRect or VectorPortrait)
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
		_door_portrait(left)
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


func _door_portrait(left: Array) -> void:
	for sp in left:
		if _portraits.has(sp):
			(_portraits[sp] as Control).visible = false
	var tex := Game.data.texture("cu", "cu_corr_felixdoor")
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


func _add_portrait(sp: String, right: bool, i: int, n: int) -> void:
	var tex := DialogueBox.portrait_texture(sp, "")
	var c: Control
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.flip_h = right
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c = tr
	else:
		c = VectorPortrait.new(sp)
	c.anchor_top = 1.0; c.anchor_bottom = 1.0
	if right:
		c.anchor_left = 1.0; c.anchor_right = 1.0
		c.offset_left = -440; c.offset_right = -60
		c.offset_top = -560; c.offset_bottom = -40
	else:
		var x := 30.0 + i * (300.0 if n > 1 else 0.0)
		c.offset_left = x; c.offset_right = x + 400.0
		c.offset_top = -600; c.offset_bottom = -40
	add_child(c)
	_portraits[sp] = c


## The speaker is brighter and a little higher, the others dimmed 40 % (дизайн 3.9).
func _light(sp: String) -> void:
	for k in _portraits:
		var c: Control = _portraits[k]
		var on: bool = sp == "" or k == sp
		c.modulate = Color(1, 1, 1) if on else Color(0.6, 0.6, 0.6)
		if c is VectorPortrait:
			c.lit = on
			c.queue_redraw()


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
	_list.add_theme_constant_override("separation", 10)
	sc.add_child(_list)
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
		b.custom_minimum_size.y = UiKit.BIG_TAP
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
	_play(Array(t.get("lines", [])), func() -> void:
		given.append_array(NpcLogic.finish_topic(Game.state, dialog_id, tid))
		Game.state_changed.emit()
		_show_menu())


func say_farewell() -> void:
	if state != "menu":
		return
	state = "farewell"
	_menu.visible = false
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
