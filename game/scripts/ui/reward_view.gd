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
var _item_rects: Dictionary = {}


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
	add_child(UiKit.dim_layer(0.45))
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
	_cloth.gui_input.connect(_cloth_input)
	add_child(_cloth)
	_take_btn = UiKit.button(Game.t("ui.take"), 260, true)
	_take_btn.anchor_left = 1.0; _take_btn.anchor_right = 1.0; _take_btn.anchor_top = 1.0; _take_btn.anchor_bottom = 1.0
	_take_btn.offset_left = -284; _take_btn.offset_right = -24; _take_btn.offset_top = -24 - UiKit.BIG_TAP; _take_btn.offset_bottom = -24
	_take_btn.pressed.connect(take_next)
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
	Game.state.give(item)
	Game.state.set_flag("taken." + str(item))
	Audio.play("key_taken")
	_toast.text = Game.t("ui.added_bag", {"item": Game.t(str(Game.data.item(item).get("name_key", item)))})
	_cloth.queue_redraw()
	if remaining().is_empty():
		_take_btn.visible = false
		if _all_btn:
			_all_btn.visible = false
		get_tree().create_timer(0.6).timeout.connect(_after_taken)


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
	if reads.is_empty():
		done.emit()
		close()
		return
	var id := str(reads.pop_front())
	var rv := ReadView.new().setup(id)
	rv.read.connect(func() -> void:
		if is_inside_tree():
			_read_next())
	add_child(rv)


func _cloth_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	for it in _item_rects:
		if (_item_rects[it] as Rect2).has_point(ev.position):
			accept_event()
			take(str(it))
			return


func _draw_cloth() -> void:
	var r := Rect2(Vector2.ZERO, _cloth.size)
	_cloth.draw_rect(r, VELVET)
	_cloth.draw_rect(r, UiKit.BRASS, false, 4.0)
	var n := maxi(1, items.size())
	var cell := minf(r.size.x / n, r.size.y) * 0.8
	_item_rects.clear()
	var font := ThemeDB.fallback_font
	for i in items.size():
		var it := str(items[i])
		var c := Vector2(r.size.x * (i + 0.5) / n, r.size.y * 0.45)
		var ir := Rect2(c - Vector2(cell, cell) * 0.5, Vector2(cell, cell))
		_item_rects[it] = ir
		if _taken.has(it):
			# the empty dent in the velvet where it lay
			_cloth.draw_rect(ir.grow(-cell * 0.12), VELVET.darkened(0.35))
			_cloth.draw_rect(ir.grow(-cell * 0.12), Color(0, 0, 0, 0.5), false, 3.0)
			continue
		var tex := Game.data.texture("items", str(Game.data.item(it).get("inspect", {}).get("asset", "")))
		if tex:
			_cloth.draw_texture_rect(tex, ir, false)
		_cloth.draw_arc(ir.get_center() + Vector2(cell * 0.25, -cell * 0.25), cell * 0.06, 0, TAU, 12, Color(1, 0.95, 0.8, 0.9), 3.0)
		_cloth.draw_string(font, Vector2(ir.position.x - 40, ir.end.y + 34), Game.t(str(Game.data.item(it).get("name_key", it))),
			HORIZONTAL_ALIGNMENT_CENTER, ir.size.x + 80, 24, UiKit.IVORY)


## For checks: is the take still waiting.
func waiting() -> bool:
	return not remaining().is_empty()
