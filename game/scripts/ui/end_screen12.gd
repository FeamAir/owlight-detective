class_name EndScreen12
extends Control
## «Конец зоны 12» (slice-12-spec 7.3, texts UI-END12-*): puzzles N of M, clues of the zone (UI-END12-03/04), the
## case page nb.casepage.zone12; П39 is the point of no return — no «Вернуться в дом»: «Новая игра» / «Главное меню»
## (UI-END-05/06; «Дальше» when zone 13 is there); owner build — export of the play protocol.

signal back_to_house
signal next_zone            # zone 13: «Дальше» — the observatory (main.gd)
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
	v.add_child(UiKit.label(Game.t("UI-END12-01"), 72, UiKit.LAMP))
	v.add_child(UiKit.label(Game.t("UI-END12-02"), UiKit.FONT_SUB))
	var stats := Zone12.end_stats(Game.state)
	v.add_child(UiKit.label(Game.t("UI-END12-03", {"n": stats["puzzles"], "m": stats["puzzles_total"]}), UiKit.FONT_UI, UiKit.IVORY))
	v.add_child(UiKit.label(Game.t("UI-END12-04", {"n": stats["clues"]}), UiKit.FONT_UI, UiKit.IVORY))
	var cp := str(Zone12.end_cfg(Game.data).get("casepage", ""))
	if cp != "":
		v.add_child(UiKit.label(Game.t(cp), UiKit.FONT_UI - 6, UiKit.FOG))
	v.add_child(UiKit.label(Game.t("end2.stats.time", {"time": Game.format_time(Game.state.play_time)}), UiKit.FONT_UI, UiKit.FOG))
	var row := HBoxContainer.new()
	if Zone13.available(Game.data):
		var bn := UiKit.button(Game.t("ui.next"), 0, true)     # zone 13: up through П39 into the observatory
		bn.pressed.connect(func() -> void: next_zone.emit())
		row.add_child(bn)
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
