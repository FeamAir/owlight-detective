class_name SettingsPanel
extends Overlay
## Settings: language RU/EN, text speed, «Озвучка», «Анимация окружения» (left column); volume sliders Music /
## Ambience / Sounds / Voice (right column). Everything is saved in user://settings.json right away.

signal changed

const SLIDERS := ["vol_music", "vol_ambience", "vol_sfx", "vol_voice"]

var _v: VBoxContainer
var sliders := {}                  # key → HSlider (tests)
## The screen's own controls under the panel (main menu / pause buttons, titles): hidden while it is open, so they
## do not show through the dim (round 7: «Новая игра», «Совиный Холм» ghosting behind the settings).
var hide_while_open: Array = []
var _back: Button


func _ready() -> void:
	add_child(UiKit.dim_layer(0.85))
	for c in hide_while_open:
		if is_instance_valid(c):
			(c as CanvasItem).visible = false
	# round 7: the settings sit on a card, centred in the space above the «Назад» button (never next to it)
	var area := CenterContainer.new()
	UiKit.full_rect(area)
	area.offset_top = 12
	area.offset_bottom = -(24 + UiKit.BIG_TAP + 12)
	add_child(area)
	var card := PanelContainer.new()
	area.add_child(card)
	_v = VBoxContainer.new()
	_v.add_theme_constant_override("separation", 10)
	card.add_child(_v)
	_back = add_back_button()
	_build()


func _exit_tree() -> void:
	for c in hide_while_open:
		if is_instance_valid(c):
			(c as CanvasItem).visible = true


func close() -> void:
	Game.save_settings()
	super.close()


func _onoff(key: String) -> String:
	return Game.t("settings.on") if bool(Game.settings.get(key, true)) else Game.t("settings.off")


func _build() -> void:
	for c in _v.get_children():
		c.queue_free()
	sliders.clear()
	if _back != null:
		_back.text = Game.t("btn.back")          # owner notes art-v3 №2: re-labelled after a language switch
	var title := UiKit.label(Game.t("settings.title"), UiKit.FONT_TITLE - 8, UiKit.LAMP)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_v.add_child(title)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 48)
	cols.alignment = BoxContainer.ALIGNMENT_CENTER
	_v.add_child(cols)
	var left := VBoxContainer.new()
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 620
	cols.add_child(right)

	var lang := UiKit.button(Game.t("settings.language"), 640)
	lang.pressed.connect(func() -> void:
		Game.set_language("en" if Game.lang() == "ru" else "ru")
		changed.emit()
		_build())
	left.add_child(lang)
	var speed := UiKit.button(Game.t("settings.text_speed", {"v": Game.t("settings.speed." + Game.settings["text_speed"])}), 640)
	speed.pressed.connect(func() -> void:
		var order := ["fast", "normal", "instant"]
		Game.settings["text_speed"] = order[(order.find(Game.settings["text_speed"]) + 1) % order.size()]
		Game.save_settings()
		_build())
	left.add_child(speed)
	for key in ["voice_on", "ambient_fx"]:
		var b := UiKit.button(Game.t("settings." + key, {"v": _onoff(key)}), 640)
		b.pressed.connect(func() -> void:
			Game.settings[key] = not bool(Game.settings.get(key, true))
			Game.save_settings()
			Audio.apply_volumes()
			changed.emit()
			_build())
		left.add_child(b)

	for key in SLIDERS:
		var row := HBoxContainer.new()
		var l := UiKit.label(Game.t("settings." + key), UiKit.FONT_UI, UiKit.IVORY)
		l.custom_minimum_size.x = 200
		row.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = float(Game.settings.get(key, 1.0))
		s.custom_minimum_size = Vector2(400, UiKit.TAP)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.focus_mode = Control.FOCUS_NONE
		s.add_theme_icon_override("grabber", _grabber())
		s.add_theme_icon_override("grabber_highlight", _grabber())
		var track := StyleBoxFlat.new()
		track.bg_color = Color(UiKit.FOG, 0.5)
		track.content_margin_top = 6; track.content_margin_bottom = 6
		track.set_corner_radius_all(6)
		s.add_theme_stylebox_override("slider", track)
		var fill := StyleBoxFlat.new()
		fill.bg_color = UiKit.BRASS
		fill.content_margin_top = 6; fill.content_margin_bottom = 6
		fill.set_corner_radius_all(6)
		s.add_theme_stylebox_override("grabber_area", fill)
		s.add_theme_stylebox_override("grabber_area_highlight", fill)
		s.value_changed.connect(func(v: float) -> void:
			Audio.set_volume(key, v)
			if key == "vol_sfx":
				Audio.play("ui_tap"))           # hear the new level
		s.drag_ended.connect(func(_c: bool) -> void: Game.save_settings())
		row.add_child(s)
		sliders[key] = s
		right.add_child(row)


static func _grabber() -> Texture2D:
	var img := Image.create(44, 44, false, Image.FORMAT_RGBA8)
	for y in 44:
		for x in 44:
			var d := Vector2(x - 21.5, y - 21.5).length()
			if d <= 20.0:
				img.set_pixel(x, y, UiKit.LAMP if d < 17.0 else UiKit.BRASS.darkened(0.3))
	return ImageTexture.create_from_image(img)
