class_name MainMenu
extends Control
## Main screen (дизайн 3.2): title on the left, button column on the right (Continue only with a save).

signal continue_game
signal new_game
signal debug_start(level: String, sp: Dictionary)

var _col: VBoxContainer
var _title: Label
var _sub: Label


func _ready() -> void:
	UiKit.full_rect(self)
	var bg := PanoramaView.new()
	UiKit.full_rect(bg)
	bg.interactive = false
	add_child(bg)
	bg.set_texture(Game.data.texture("pano", "pan_pier_n1_day"))
	bg.look_at_angles(300, 5)
	bg.dim = 0.45
	var title := UiKit.label(Game.t("menu.title"), 84, UiKit.LAMP)
	title.position = Vector2(80, 80)
	title.size = Vector2(700, 120)
	title.add_theme_color_override("font_outline_color", UiKit.INK)
	title.add_theme_constant_override("outline_size", 12)
	add_child(title)
	_title = title
	var sub := UiKit.label(Game.t("menu.subtitle"), UiKit.FONT_UI, UiKit.IVORY)
	sub.position = Vector2(84, 200)
	sub.size = Vector2(700, 50)
	add_child(sub)
	_sub = sub
	if bool(Game.settings.get("case_closed", false)):
		# zone 13 (spec 15.2, decision 87 п. 5): the mark of a finished game; a new game keeps it (a profile flag)
		var cc := UiKit.label(Game.t("save.case_closed"), UiKit.FONT_SUB, UiKit.LAMP)
		cc.name = "CaseClosed"
		cc.position = Vector2(84, 260)
		cc.size = Vector2(700, 60)
		cc.add_theme_color_override("font_outline_color", UiKit.INK)
		cc.add_theme_constant_override("outline_size", 8)
		add_child(cc)
	_col = VBoxContainer.new()
	_col.anchor_left = 1.0; _col.anchor_right = 1.0; _col.anchor_top = 0.5; _col.anchor_bottom = 0.5
	_col.offset_left = -560; _col.offset_right = -60; _col.offset_top = -260; _col.offset_bottom = 260
	_col.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_col)
	_build()
	Game.language_changed.connect(_build)


func _build() -> void:
	for c in _col.get_children():
		c.queue_free()
	if Game.has_save():
		var b := UiKit.button(Game.t("menu.continue"), 500, true)
		b.custom_minimum_size.y = UiKit.BIG_TAP
		b.pressed.connect(func() -> void: continue_game.emit())
		_col.add_child(b)
		var s := Game.save_summary()
		if not s.is_empty():
			var info := UiKit.label(Game.t("menu.save_info", {"difficulty": Game.t("diff." + str(s.get("difficulty", ""))),
				"time": Game.format_time(float(s.get("play_time", 0)))}), UiKit.FONT_UI - 6, UiKit.FOG)
			_col.add_child(info)
	var n := UiKit.button(Game.t("menu.new_game"), 500, not Game.has_save())
	n.custom_minimum_size.y = UiKit.BIG_TAP
	n.pressed.connect(func() -> void: new_game.emit())
	_col.add_child(n)
	var st := UiKit.button(Game.t("menu.settings"), 500)
	st.pressed.connect(open_settings)
	_col.add_child(st)
	# the test tools share one row (the column keeps its height on a 720 px screen)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 16)
	if SaveCode.allowed(Game.data):
		# owner's test run: a save code from another build (test builds only — values DEBUG-TOOLS.save_code)
		var lc := UiKit.button(Game.t("menu.load_code"), 242)
		lc.name = "LoadCode"
		lc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lc.add_theme_font_size_override("font_size", UiKit.FONT_UI - 6)
		lc.pressed.connect(open_load_code)
		tools.add_child(lc)
	if test_entry_allowed(Game.debug_build, Game.data.values_profile):
		# owner (hotfix v3): start from a zone checkpoint — debug / test builds only, its own save slot
		var t := UiKit.button(Game.t("menu.test_start"), 242)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_theme_font_size_override("font_size", UiKit.FONT_UI - 6)
		t.pressed.connect(open_test_starts)
		tools.add_child(t)
	if tools.get_child_count() == 1:
		(tools.get_child(0) as Control).custom_minimum_size.x = 500
	if tools.get_child_count() > 0:
		_col.add_child(tools)
	else:
		tools.free()
	if Game.debug_build:
		var d := UiKit.button(Game.t("menu.debug"), 500)
		d.pressed.connect(func() -> void:
			var dp := DebugPanel.new()
			dp.allow_start_points = true
			dp.start_point.connect(func(lvl: String, sp: Dictionary) -> void: debug_start.emit(lvl, sp))
			add_child(dp))
		_col.add_child(d)


func open_settings() -> SettingsPanel:
	var sp := SettingsPanel.new()
	sp.hide_while_open = [_title, _sub, _col]
	add_child(sp)
	return sp


func open_load_code() -> SaveCodePanel:
	var p := SaveCodePanel.new()
	p.load_mode = true
	p.loaded.connect(func() -> void:
		await get_tree().create_timer(1.2).timeout     # «Код загружен» read, then on from the code's place
		if is_instance_valid(p):
			p.close()
		continue_game.emit())
	add_child(p)
	return p


## «Тест: начать с зоны» is never in a release export: only a debug build with the test values profile.
static func test_entry_allowed(debug: bool, profile: String) -> bool:
	return GameData.test_entry_allowed(debug, profile)


var _test_panel: Control


func open_test_starts() -> void:
	if is_instance_valid(_test_panel):
		return
	var ov := Overlay.new()
	_test_panel = ov
	ov.add_child(UiKit.dim_layer(0.8))
	var sc := TouchScroll.new()
	sc.anchor_left = 0.2; sc.anchor_right = 0.8; sc.anchor_top = 0.0; sc.anchor_bottom = 1.0
	sc.offset_top = 16; sc.offset_bottom = -24 - UiKit.BIG_TAP - 12
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ov.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)
	v.add_child(UiKit.label(Game.t("menu.test_start") + " · " + Game.t("menu.test_slot"), UiKit.FONT_UI - 4, UiKit.LAMP))
	var lvl_row := HBoxContainer.new()
	v.add_child(lvl_row)
	var chosen := {"lvl": "normal"}
	var lvl_btns := {}
	for lvl in GameData.LEVELS:
		var b := UiKit.button(Game.t("diff." + lvl), 0.0, lvl == "normal")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			chosen["lvl"] = lvl
			for k in lvl_btns:
				(lvl_btns[k] as Button).modulate = Color(1, 1, 0.7) if k == lvl else Color(1, 1, 1))
		lvl_row.add_child(b)
		lvl_btns[lvl] = b
	(lvl_btns["normal"] as Button).modulate = Color(1, 1, 0.7)
	for sp in Game.data.raw.get("slice2", {}).get("debug", {}).get("test_starts", []):
		var b2 := UiKit.button(Game.t(str(sp.get("label_key", ""))), 0.0, false)
		b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b2.custom_minimum_size.y = UiKit.TAP
		b2.pressed.connect(func() -> void:
			Game.save_path = Game.SAVE_TEST
			ov.close()
			debug_start.emit(str(chosen["lvl"]), sp))
		v.add_child(b2)
	ov.add_back_button()
	add_child(ov)


func on_back() -> void:
	for c in get_children():
		if c is Overlay:
			c.on_back()
			return
	get_tree().quit()
