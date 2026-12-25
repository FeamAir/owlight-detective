class_name ItemInspect
extends Overlay
## Examining an item (дизайн 3.7): picture, name, description. «Донце» turns the owl over: its wooden base with the
## 4 signs carved in it (OwlBaseView, values IT-OWL.owl_base_signs — LL-1 source); the ticket shows its level text.

var item_id := ""
var _base := false
var _pic: TextureRect
var _owl: OwlBaseView
var _name_l: Label
var _desc_l: Label
var _front_name := ""
var _front_desc := ""
var _dial: Control                     # zone 13: the feather's back — the dial and its hand drawn by the engine
var back_on := false


func setup(id: String) -> ItemInspect:
	item_id = id
	return self


func _ready() -> void:
	add_child(UiKit.dim_layer(0.85))
	var it := Game.data.item(item_id)
	var pic := TextureRect.new()
	_pic = pic
	pic.texture = Game.data.item_texture(item_id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.anchor_left = 0.08; pic.anchor_right = 0.42; pic.anchor_top = 0.12; pic.anchor_bottom = 0.8
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pic)
	# the base seen from below: the wooden disc picture with the 4 signs carved in it (hidden until «Донце»)
	_owl = OwlBaseView.new().setup(Game.data.values(item_id, Game.state.difficulty).get("owl_base_signs", []))
	_owl.anchor_left = 0.08; _owl.anchor_right = 0.42; _owl.anchor_top = 0.12; _owl.anchor_bottom = 0.8
	_owl.visible = false
	add_child(_owl)
	var v := VBoxContainer.new()
	v.anchor_left = 0.46; v.anchor_right = 0.94; v.anchor_top = 0.12; v.anchor_bottom = 0.85
	add_child(v)
	_name_l = UiKit.label(Game.t(it.get("name_key", item_id)), UiKit.FONT_UI + 8, UiKit.LAMP)
	v.add_child(_name_l)
	# zone 2: the sample's description follows the branch (cup / teapot); F1 names the count of feathers
	var desc_key := Zone2.sediment_desc(Game.state) if it.has("desc_by") else Game.data.item_desc_key(item_id)
	var params: Dictionary = it.get("desc_params", {})
	if item_id == "IT-OWLPATH":
		# the pouch: the count of feathers, and their places — a gap where one is not found yet (F1, F2, —, F4)
		var op := Zone5.owl_path(Game.state)
		params = {"n": op["n"]}
		var row: Array = []
		for i in op["slots"].size():
			row.append(str(i + 1) if str(op["slots"][i]) != "" else "—")
		_desc_l = UiKit.label(Game.t(desc_key, params), UiKit.FONT_UI)
		v.add_child(_desc_l)
		v.add_child(UiKit.label("  ·  ".join(row), UiKit.FONT_UI + 4, UiKit.LAMP))
	else:
		_desc_l = UiKit.label(Game.t(desc_key, params))
		v.add_child(_desc_l)
	_front_name = _name_l.text
	_front_desc = _desc_l.text
	if item_id == "IT-TICKET":
		# v1.4: the ticket drawn by code, the fields of the level (TicketView) instead of a text and a picture
		pic.visible = false
		var tv := TicketView.new().setup(Game.state.difficulty)
		tv.anchor_left = 0.03; tv.anchor_right = 0.97; tv.anchor_top = 0.2; tv.anchor_bottom = 0.84
		tv.tapped.connect(func() -> void: add_child(TicketView.full_view(Game.state.difficulty)))
		add_child(tv)
		v.anchor_left = 0.08; v.anchor_top = 0.03; v.anchor_bottom = 0.2
		var eff: Dictionary = it.get("on_inspect", {})
		var res := {"lines": [], "given": [], "tutorial": ""}
		Interactions.apply_effects(Game.state, eff, res)
		Game.state_changed.emit()
	if not back().is_empty():
		# zone 13 (decision 90, slice-13-spec 6.5): «Перевернуть» — the back of a feather, the hand by back_mark
		var fb := UiKit.button(Game.t("doc.flip"), 360)
		fb.name = "Flip"
		fb.pressed.connect(flip)
		v.add_child(fb)
		_dial = Control.new()
		_dial.anchor_left = 0.08; _dial.anchor_right = 0.42; _dial.anchor_top = 0.12; _dial.anchor_bottom = 0.8
		_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dial.visible = false
		_dial.draw.connect(func() -> void:
			Zone13PuzzleScreen.draw_back_dial(_dial, _dial.size * 0.5, minf(_dial.size.x, _dial.size.y) * 0.2, back_mark()))
		add_child(_dial)
	if not it.get("details", []).is_empty():
		var b := UiKit.button(Game.t("bag.owl_base"), 360)
		b.pressed.connect(_show_base)
		v.add_child(b)
	add_back_button()


func _show_base() -> void:
	_base = true
	for d in Game.data.item(item_id).get("details", []):
		if d.get("autosnap") != null:
			Game.state.give(d["autosnap"])
		if d.get("question") != null:
			Game.state.give_question(d["question"])
	Game.state_changed.emit()
	_pic.visible = false
	_owl.visible = true
	_owl.redraw()



## The item's back (items.yaml inspect.back: asset, mark — the feather whose values hold back_mark; F1 its own name).
func back() -> Dictionary:
	return Game.data.item(item_id).get("inspect", {}).get("back", {})


func back_mark() -> int:
	return int(Game.data.values(str(back().get("mark", "")), Game.state.difficulty).get("back_mark", 0))


func flip() -> void:
	var b := back()
	if b.is_empty():
		return
	back_on = not back_on
	if back_on:
		var tx: Texture2D = Game.data.texture("items", str(b.get("asset", "")))
		_pic.texture = tx if tx != null else Game.data.item_texture(item_id)
		_name_l.text = Game.t(str(b["name_key"])) if b.has("name_key") else _front_name
		var d := Game.t("item.feather.back")
		if b.has("desc_key"):
			d = Game.t(str(b["desc_key"])) + "\n" + d
		_desc_l.text = d
	else:
		_pic.texture = Game.data.item_texture(item_id)
		_name_l.text = _front_name
		_desc_l.text = _front_desc
	_pic.visible = true
	_owl.visible = false
	_dial.visible = back_on
	_dial.queue_redraw()
