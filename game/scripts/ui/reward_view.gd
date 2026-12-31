class_name RewardView
extends Overlay
## A reward is never given off-screen (slice-02-spec v2.0-C.1, designer 2.1): the container opens in the same scene,
## the things lie on dark velvet; «Взять» (or a tap on the thing; «Взять всё» from three) → the thing flies to the bag,
## «Добавлено в сумку: …» (ui.added_bag); an empty dent stays where it lay. Then the found texts are read (C.3,
## ReadView): «Дальше» → «Добавлено в блокнот». No timer anywhere. `done` when everything is taken and read.
## Also used for a pick-up in the world (jar, mirror, poker): one thing, «Взять» / «Оставить» (`left` signal).

signal done
signal left

const VELVET := Color("#4A1F24")

var items: Array = []              # IT-… to take
var reads: Array = []              # DOC-… / CL-… to read after taking
var caption := ""
var pickup := false                # a thing of the world: «Оставить» on the left
var _taken: Array = []
var _cloth: Control
var _take_btn: Button
var _all_btn: Button
var _toast: Label
var _item_btns: Dictionary = {}


func setup(give_items: Array, read_ids: Array = [], caption_text: String = "", is_pickup: bool = false) -> RewardView:
	items = give_items.duplicate()
	reads = read_ids.duplicate()
	caption = caption_text
	pickup = is_pickup
	return self


## What a puzzle hands over by hand (reward.take: manual): the items it unlocks on this level.
static func puzzle_items(pz: String, level: String) -> Array:
	var n := Game.data.node(pz)
	var out: Array = []
	if str(n.get("reward", {}).get("take", "")) != "manual":
		return out
	var lst: Array = Array(n.get("unlocks", [])).duplicate()
	for u in Array(n.get("unlocks_by_level", {}).get(level, [])):
		if not lst.has(u):
			lst.append(u)
	for u in lst:
		if str(u).begins_with("IT-"):
			out.append(u)
	return out


## The documents a puzzle's reward is read as (reward.read: doc keys or IDs), and the level's extra documents.
static func puzzle_reads(pz: String, level: String) -> Array:
	var n := Game.data.node(pz)
	var out: Array = []
	for u in Array(n.get("unlocks_by_level", {}).get(level, [])):
		if str(u).begins_with("DOC-"):
			out.append(u)
	for r in Array(n.get("reward", {}).get("read", [])):
		if str(r).begins_with("DOC-") or str(r).begins_with("CL-"):
			if not out.has(r):
				out.append(r)
	return out


func _ready() -> void:
	add_child(UiKit.dim_layer(0.72))
	var cap := UiKit.label(caption if caption != "" else _default_caption(), UiKit.FONT_SUB, UiKit.LAMP)
	cap.anchor_left = 0.0; cap.anchor_right = 1.0
	cap.offset_left = 260; cap.offset_right = -260; cap.offset_top = 20; cap.offset_bottom = 90
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_theme_color_override("font_outline_color", UiKit.INK)
	cap.add_theme_constant_override("outline_size", 8)
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cap)
	_cloth = Control.new()
	_cloth.anchor_left = 0.24; _cloth.anchor_right = 0.76; _cloth.anchor_top = 0.2; _cloth.anchor_bottom = 0.74
	_cloth.mouse_filter = Control.MOUSE_FILTER_STOP
	_cloth.draw.connect(_draw_cloth)
	add_child(_cloth)
	var row := HBoxContainer.new()
	UiKit.full_rect(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 40)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cloth.add_child(row)
	for it in items:
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var b := TextureButton.new()
		b.texture_normal = Game.data.item_texture(str(it))
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		b.custom_minimum_size = Vector2(220, 220) if items.size() < 3 else Vector2(170, 170)
		b.pressed.connect(take.bind(str(it)))          # a tap on the thing — the same as «Взять»
		v.add_child(b)
		var l := UiKit.label(Game.t(str(Game.data.item(it).get("name_key", it))), UiKit.FONT_UI - 6, UiKit.IVORY)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		row.add_child(v)
		_item_btns[str(it)] = b
	_take_btn = UiKit.button(Game.t("ui.take"), 260, true)
	_take_btn.anchor_left = 1.0; _take_btn.anchor_right = 1.0; _take_btn.anchor_top = 1.0; _take_btn.anchor_bottom = 1.0
	_take_btn.offset_left = -284; _take_btn.offset_right = -24; _take_btn.offset_top = -24 - UiKit.BIG_TAP; _take_btn.offset_bottom = -24
	_take_btn.pressed.connect(take_next)
	_take_btn.visible = not items.is_empty()
	add_child(_take_btn)
	if items.size() >= 3:
		_all_btn = UiKit.button(Game.t("ui.take_all"), 260, false)
		_all_btn.anchor_left = 1.0; _all_btn.anchor_right = 1.0; _all_btn.anchor_top = 1.0; _all_btn.anchor_bottom = 1.0
		_all_btn.offset_left = -568; _all_btn.offset_right = -308; _all_btn.offset_top = -24 - UiKit.BIG_TAP; _all_btn.offset_bottom = -24
		_all_btn.pressed.connect(take_all)
		add_child(_all_btn)
	if pickup:
		var lv := UiKit.button(Game.t("ui.leave"), 240, false)
		lv.anchor_top = 1.0; lv.anchor_bottom = 1.0
		lv.offset_left = 24; lv.offset_right = 264; lv.offset_top = -24 - UiKit.BIG_TAP; lv.offset_bottom = -24
		lv.pressed.connect(func() -> void:
			left.emit()
			close())
		add_child(lv)
	_toast = UiKit.label("", UiKit.FONT_UI - 2, UiKit.IVORY)
	_toast.anchor_left = 0.2; _toast.anchor_right = 0.8; _toast.anchor_top = 0.76; _toast.anchor_bottom = 0.76
	_toast.offset_bottom = 56
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_color_override("font_outline_color", UiKit.INK)
	_toast.add_theme_constant_override("outline_size", 8)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast)
	Audio.play("discovery")
	if items.is_empty():
		_after_taken.call_deferred()


func _default_caption() -> String:
	var names: Array = []
	for it in items:
		names.append(Game.t(str(Game.data.item(it).get("name_key", it))))
	return ", ".join(names)


## Android Back: a pick-up is left lying; a puzzle reward waits to be taken (nothing is lost).
func on_back() -> bool:
	if pickup:
		left.emit()
		close()
	return true


func remaining() -> Array:
	var out: Array = []
	for it in items:
		if not _taken.has(it):
			out.append(it)
	return out


func take(item: String) -> void:
	if _taken.has(item) or not items.has(item):
		return
	_taken.append(item)
	if not Game.state.has("taken." + str(item)):   # QA full-run r2 С-6: a reward is taken once — a spent key never comes back
		Game.state.give(item)
	Game.state.set_flag("taken." + str(item))
	Audio.play("key_taken")
	_toast.text = Game.t("ui.added_bag", {"item": Game.t(str(Game.data.item(item).get("name_key", item)))})
	if _item_btns.has(item):
		var b: TextureButton = _item_btns[item]
		b.disabled = true
		b.modulate = Color(0.25, 0.12, 0.13, 0.9)       # the dent in the velvet where it lay
	_cloth.queue_redraw()
	if remaining().is_empty():
		_take_btn.visible = false
		if _all_btn:
			_all_btn.visible = false
		if not _leaving:
			_leaving = true
			get_tree().create_timer(0.6).timeout.connect(_after_taken)


var _leaving := false


func take_next() -> void:
	var r := remaining()
	if not r.is_empty():
		take(str(r[0]))


func take_all() -> void:
	for it in remaining():
		take(str(it))


func _after_taken() -> void:
	if not is_inside_tree():
		return
	_read_next()


func _read_next() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	if reads.is_empty():
		done.emit()
		close()
		return
	var id := str(reads.pop_front())
	var rv := ReadView.new().setup(id)
	rv.read.connect(_read_next)
	add_child(rv)


func _draw_cloth() -> void:
	var r := Rect2(Vector2.ZERO, _cloth.size)
	_cloth.draw_rect(r, VELVET)
	_cloth.draw_rect(r, UiKit.BRASS, false, 4.0)


## For checks: is the take still waiting.
func waiting() -> bool:
	return not remaining().is_empty()
