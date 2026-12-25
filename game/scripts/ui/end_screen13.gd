class_name EndScreen13
extends Control
## The final screen of the game (slice-13-spec 15.2, texts UI-END13-*): «Дело закрыто», puzzles N of M and optional
## finds N of M of the whole game, the mistakes of the accusation on every level (decision 88 — no score), the final
## case page (nb.casepage.final / .nogift); «Титры» → the credits → the main menu; «В главное меню». No way back into
## the house (decision 87 п. 5).

signal credits
signal main_menu


func _ready() -> void:
	UiKit.full_rect(self)
	var bg := ColorRect.new()
	bg.color = UiKit.LAKE_DUSK
	UiKit.full_rect(bg)
	add_child(bg)
	var sc := TouchScroll.new()
	sc.anchor_left = 0.1; sc.anchor_right = 0.9; sc.anchor_top = 0.04; sc.anchor_bottom = 0.96
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	var fs: Dictionary = Zone13.slice13(Game.data).get("final_screen", {})
	v.add_child(UiKit.label(Game.t(str(fs.get("title", "UI-END13-01"))), 72, UiKit.LAMP))
	v.add_child(UiKit.label(Game.t(str(fs.get("sub", "UI-END13-02"))), UiKit.FONT_SUB))
	var st := Zone13.final_stats(Game.state)
	v.add_child(UiKit.label(Game.t(str(fs.get("puzzles", "UI-END13-03")), {"n": st["puzzles"], "m": st["puzzles_total"]}), UiKit.FONT_UI, UiKit.IVORY))
	v.add_child(UiKit.label(Game.t(str(fs.get("optional", "UI-END13-04")), {"n": st["optional"], "m": st["optional_total"]}), UiKit.FONT_UI, UiKit.IVORY))
	var m := int(st["mistakes"])
	var ml := UiKit.label(Game.t(str(fs.get("mistakes", "UI-END13-05")), {"n": m}) if m > 0 else Game.t(str(fs.get("no_mistakes", "UI-END13-06"))),
		UiKit.FONT_UI, UiKit.IVORY)
	ml.name = "Mistakes"
	v.add_child(ml)
	var cp := UiKit.label(Game.t(Zone13.final_casepage(Game.state)), UiKit.FONT_UI - 6, UiKit.FOG)
	cp.name = "CasePage"
	cp.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(cp)
	v.add_child(UiKit.label(Game.t("end2.stats.time", {"time": Game.format_time(Game.state.play_time)}), UiKit.FONT_UI, UiKit.FOG))
	var row := HBoxContainer.new()
	var b1 := UiKit.button(Game.t(str(fs.get("credits", "UI-END13-07"))), 0, true)
	b1.pressed.connect(func() -> void: credits.emit())
	row.add_child(b1)
	var b2 := UiKit.button(Game.t(str(fs.get("menu", "UI-END13-08"))))
	b2.pressed.connect(func() -> void: main_menu.emit())
	row.add_child(b2)
	v.add_child(row)
	if Game.debug_build:
		var b4 := UiKit.button(Game.t("debug.protocol"))
		var out := UiKit.label("", UiKit.FONT_UI - 8, UiKit.FOG)
		b4.pressed.connect(func() -> void: out.text = Game.protocol_text() + "\n→ " + Game.export_protocol())
		row.add_child(b4)
		v.add_child(out)


func on_back() -> void:
	main_menu.emit()
