class_name EndScreen9
extends Control
## «Конец зоны 9» (slice-09-spec 7.2, texts UI-END9-*): puzzles N of M, clues of the zone (UI-END9-03/04),
## «Вернуться в дом» / «Новая игра» / «Главное меню» (UI-END-04…06); owner build — export of the play protocol.

signal back_to_house
signal next_zone                       # «Дальше» — zone 10 is in the build (slice-10-spec 2.1, decision 55)
signal new_game
signal main_menu


func _ready() -> void:
	UiKit.full_rect(self)
	var bg := ColorRect.new()
	bg.color = UiKit.LAKE_DUSK
	UiKit.full_rect(bg)
	add_child(bg)
	var v := VBoxContainer.new()
	v.anchor_left = 0.1; v.anchor_right = 0.9; v.anchor_top = 0.05; v.anchor_bottom = 0.95
	add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END9-01"), 72, UiKit.LAMP))
	v.add_child(UiKit.label(Game.t("UI-END9-02"), UiKit.FONT_SUB))
	var stats := Zone9.end_stats(Game.state)
	v.add_child(UiKit.label(Game.t("UI-END9-03", {"n": stats["puzzles"], "m": stats["puzzles_total"]}), UiKit.FONT_UI, UiKit.IVORY))
	v.add_child(UiKit.label(Game.t("UI-END9-04", {"n": stats["clues"]}), UiKit.FONT_UI, UiKit.IVORY))
	v.add_child(UiKit.label(Game.t("end2.stats.time", {"time": Game.format_time(Game.state.play_time)}), UiKit.FONT_UI, UiKit.FOG))
	var row := HBoxContainer.new()
	if Zone10.available(Game.data):
		var bn := UiKit.button(Game.t("ui.next"), 0, true)
		bn.pressed.connect(func() -> void: next_zone.emit())
		row.add_child(bn)
	else:
		var b1 := UiKit.button(Game.t("end2.back_house"), 0, true)
		b1.pressed.connect(func() -> void: back_to_house.emit())
		row.add_child(b1)
	var b2 := UiKit.button(Game.t("UI-END-05"))
	b2.pressed.connect(func() -> void: new_game.emit())
	row.add_child(b2)
	var b3 := UiKit.button(Game.t("UI-END-06"))
	b3.pressed.connect(func() -> void: main_menu.emit())
	row.add_child(b3)
	v.add_child(row)
	if Game.debug_build:
		var b4 := UiKit.button(Game.t("debug.protocol"))
		var out := UiKit.label("", UiKit.FONT_UI - 8, UiKit.FOG)
		b4.pressed.connect(func() -> void: out.text = Game.protocol_text() + "\n→ " + Game.export_protocol())
		row.add_child(b4)
		v.add_child(out)


func on_back() -> void:
	main_menu.emit()
