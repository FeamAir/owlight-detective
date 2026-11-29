class_name MapPanel
extends Overlay
## «Карта» button on the game screen: the zone map full screen with a short legend. v1.4: a tap on a place —
## its card and the dashed route there (MapView); the side repeats the directions, «Закрыть маршрут» clears it.

var view: MapView
var route_label: Label
var close_route: Button


func _ready() -> void:
	add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.03; card.anchor_right = 0.97; card.anchor_top = 0.04; card.anchor_bottom = 0.96
	add_child(card)
	var h := HBoxContainer.new()
	card.add_child(h)
	view = MapView.new()
	view.show_card = false
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view.size_flags_stretch_ratio = 2.0
	h.add_child(view)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.custom_minimum_size = Vector2(420, 0)
	h.add_child(side)
	side.add_child(UiKit.label(Game.t("map.title"), UiKit.FONT_SUB + 4, UiKit.WALNUT))
	side.add_child(UiKit.label("● " + Game.t("vp." + Game.state.vp) + " — " + Game.t("map.you_are_here"), UiKit.FONT_UI, UiKit.INK))
	side.add_child(UiKit.label(Game.t("map.hint"), UiKit.FONT_UI - 2, UiKit.INK.lightened(0.15)))
	side.add_child(UiKit.label("?  " + Game.t("map.not_visited"), UiKit.FONT_UI - 2, UiKit.INK.lightened(0.25)))
	route_label = UiKit.label("", UiKit.FONT_UI, UiKit.MAPLE.darkened(0.2))
	side.add_child(route_label)
	close_route = UiKit.button(Game.t("map.route.close"), 260)
	close_route.custom_minimum_size.y = UiKit.TAP
	close_route.pressed.connect(func() -> void: view.clear_route())
	side.add_child(close_route)
	view.place_selected.connect(func(_vp: String) -> void: _refresh_route())
	_refresh_route.call_deferred()
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(spacer)
	var back := UiKit.button(Game.t("btn.back"), 260)
	back.custom_minimum_size.y = UiKit.BIG_TAP
	back.pressed.connect(close)
	side.add_child(back)


func _refresh_route() -> void:
	var lines := view.card_lines()
	route_label.text = "\n".join(lines)
	close_route.visible = view.selected != ""
