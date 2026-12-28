class_name SaveCodePanel
extends Overlay
## Owner's test run (SaveCode; test builds only — SaveCode.allowed): «Код сохранения» from the pause shows the code of
## the state now with «Копировать»; «Загрузить код» in the main menu takes a code — «Вставить из буфера», «Загрузить».
## A bad code says so in words and changes nothing. Every button ≥ 96 px.

signal loaded                       # a code was loaded into the player's slot: the menu goes on with «Продолжить»

var load_mode := false
var code := ""
var field: TextEdit
var status: Label


func _ready() -> void:
	add_child(UiKit.dim_layer(0.96))                   # the menu under it does not show through the code
	add_title(Game.t("menu.load_code" if load_mode else "pause.save_code"))
	var v := VBoxContainer.new()
	v.anchor_left = 0.1; v.anchor_right = 0.9; v.anchor_bottom = 1.0
	v.offset_top = 100; v.offset_bottom = -24 - UiKit.BIG_TAP - 16
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	v.add_child(UiKit.label(Game.t("savecode.load_hint" if load_mode else "savecode.save_hint"), UiKit.FONT_UI - 4, UiKit.IVORY))
	field = TextEdit.new()
	field.name = "CodeField"
	field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field.add_theme_font_size_override("font_size", UiKit.FONT_UI - 10)
	field.editable = load_mode
	if not load_mode:
		code = Game.save_code()
		field.text = code
	v.add_child(field)
	status = UiKit.label("", UiKit.FONT_UI - 4, UiKit.LAMP)
	status.name = "Status"
	v.add_child(status)
	var row := HBoxContainer.new()
	row.anchor_left = 1.0; row.anchor_right = 1.0; row.anchor_top = 1.0; row.anchor_bottom = 1.0
	row.offset_left = -24 - 760; row.offset_right = -24; row.offset_top = -24 - UiKit.BIG_TAP; row.offset_bottom = -24
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 16)
	add_child(row)
	if load_mode:
		row.add_child(_btn(Game.t("savecode.paste"), paste))
		row.add_child(_btn(Game.t("savecode.load"), load_now, true))
	else:
		row.add_child(_btn(Game.t("savecode.copy"), copy, true))
	add_back_button()


func _btn(text: String, cb: Callable, primary: bool = false) -> Button:
	var b := UiKit.button(text, 340, primary)
	b.custom_minimum_size.y = UiKit.BIG_TAP
	b.pressed.connect(cb)
	return b


func copy() -> void:
	DisplayServer.clipboard_set(code)
	status.text = Game.t("savecode.copied") + " · %d" % code.length()


func paste() -> void:
	field.text = DisplayServer.clipboard_get()


## Returns the result of Game.load_code ({ok, err, log}); on success the menu continues the game.
func load_now() -> Dictionary:
	var res := Game.load_code(field.text)
	if not bool(res["ok"]):
		status.add_theme_color_override("font_color", UiKit.MAPLE)
		status.text = Game.t(str(res["err"]))
		return res
	var n := 0
	for ln in res["log"]:
		if str(ln).begins_with("counted"):
			n += 1
	status.add_theme_color_override("font_color", UiKit.LAMP)
	status.text = Game.t("savecode.loaded") + ("" if n == 0 else "\n" + Game.t("savecode.auto", {"n": n}))
	loaded.emit()
	return res
