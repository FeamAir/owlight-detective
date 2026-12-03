class_name DifficultyScreen
extends Control
## New game: difficulty (дизайн 3.3; brief №4 — fixed for the whole game).
## Round 7: laid out by containers (1600×720, 16:9, 20:9 alike), the manor photo panorama dimmed behind like the main
## menu, the card texts fitted to their cards, the emblems drawn (lamp with a wide beam / candle / moon in a cloud —
## shape, not colour) instead of font glyphs.

signal start(level: String)
signal back

const CARD_PAD := Vector2(22, 16)
const ICON := 56.0

var _level := ""
var _cards: Dictionary = {}       # level → Button
var _texts: Dictionary = {}       # level → {"name", "sub", "desc", "head"}
var _start_btn: Button
var _back_btn: Button
var _note: Label
var _common: Label
var _fitting := false
var fitted := Vector2i.ZERO        # (sub, description) font sizes the last fit chose


func _ready() -> void:
	UiKit.full_rect(self)
	var bg := PanoramaView.new()
	UiKit.full_rect(bg)
	bg.interactive = false
	add_child(bg)
	bg.set_texture(Game.data.texture("pano", "pan_alley_n1_day"))
	bg.look_at_angles(0, 6)
	bg.dim = 0.62
	var m := MarginContainer.new()
	UiKit.full_rect(m)
	m.add_theme_constant_override("margin_left", 60)
	m.add_theme_constant_override("margin_right", 60)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 24)
	add_child(m)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)
	var t := _outlined(UiKit.label(Game.t("diff.title"), UiKit.FONT_TITLE - 8, UiKit.LAMP), 10)
	col.add_child(t)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 30)
	col.add_child(row)
	for lvl in GameData.LEVELS:
		row.add_child(_card(lvl))
	var common := _outlined(UiKit.label(Game.t("diff.common"), UiKit.FONT_UI - 4, UiKit.IVORY), 6)
	col.add_child(common)
	_common = common
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 24)
	col.add_child(bottom)
	var b := UiKit.button(Game.t("btn.back"), 220)
	b.custom_minimum_size.y = UiKit.BIG_TAP
	b.size_flags_vertical = Control.SIZE_SHRINK_END
	b.pressed.connect(func() -> void: back.emit())
	bottom.add_child(b)
	_back_btn = b
	# brief №4: the line over «Начать дело» — next to it, never under the buttons
	var note := _outlined(UiKit.label(Game.t("diff.locked_note"), UiKit.FONT_UI - 6, UiKit.LAMP), 6)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bottom.add_child(note)
	_note = note
	_start_btn = UiKit.button(Game.t("diff.start"), 380, true)
	_start_btn.custom_minimum_size.y = UiKit.BIG_TAP
	_start_btn.size_flags_vertical = Control.SIZE_SHRINK_END
	_start_btn.disabled = true
	_start_btn.pressed.connect(_on_start)
	bottom.add_child(_start_btn)
	resized.connect(_fit.call_deferred)
	_fit.call_deferred()


static func _outlined(l: Label, w: int) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", w)
	return l


func _card(lvl: String) -> Button:
	var card := Button.new()
	card.focus_mode = Control.FOCUS_NONE
	card.toggle_mode = true
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.0
	card.clip_contents = true
	card.add_theme_stylebox_override("normal", _card_box(false))
	card.add_theme_stylebox_override("hover", _card_box(false))
	card.add_theme_stylebox_override("pressed", _card_box(true))
	card.add_theme_stylebox_override("hover_pressed", _card_box(true))
	card.pressed.connect(_pick.bind(lvl))
	var v := VBoxContainer.new()
	UiKit.full_rect(v)
	v.offset_left = CARD_PAD.x; v.offset_right = -CARD_PAD.x; v.offset_top = CARD_PAD.y; v.offset_bottom = -CARD_PAD.y
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := LevelEmblem.new()
	icon.kind = lvl
	icon.custom_minimum_size = Vector2(ICON, ICON)
	head.add_child(icon)
	var name_l := UiKit.label(Game.t("diff." + lvl), UiKit.FONT_SUB + 8, UiKit.LAMP)
	name_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(name_l)
	var tick := SelectTick.new()
	tick.custom_minimum_size = Vector2(40, 40)
	tick.size_flags_horizontal = Control.SIZE_EXPAND_FILL | Control.SIZE_SHRINK_END
	tick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tick.visible = false
	head.add_child(tick)
	v.add_child(head)
	var s := UiKit.label(Game.t("diff.%s.sub" % lvl), UiKit.FONT_UI, UiKit.IVORY)
	v.add_child(s)
	var d := UiKit.label(Game.t("diff.%s.desc" % lvl), UiKit.FONT_UI - 4, UiKit.FOG.lightened(0.25))
	v.add_child(d)
	for c in [name_l, s, d, tick, icon]:
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	_cards[lvl] = card
	card.resized.connect(_fit.call_deferred)          # fitted to the size the row gave this card
	_texts[lvl] = {"name": name_l, "sub": s, "desc": d, "head": head, "tick": tick}
	return card


static func _card_box(on: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK.lerp(UiKit.BRASS, 0.16), 0.94) if on else Color(UiKit.LAKE_DUSK.darkened(0.25), 0.9)
	sb.border_color = UiKit.LAMP if on else UiKit.BRASS
	sb.set_border_width_all(5 if on else 2)
	sb.set_corner_radius_all(14)
	if on:                                           # дизайн 3.3: double outline — a lamp line outside the border
		sb.shadow_color = Color(UiKit.LAMP, 0.55)
		sb.shadow_size = 6
	return sb


## The card texts are fitted to the card the layout gave (sub and description share one size on all three cards).
func _fit() -> void:
	if _fitting or _cards.is_empty():
		return
	_fitting = true
	var card0: Button = _cards[GameData.LEVELS[0]]
	var w := card0.size.x - CARD_PAD.x * 2.0
	var h := card0.size.y - CARD_PAD.y * 2.0
	if w > 10.0 and h > 10.0:
		# from a large size down: a tall screen (16:9) gets bigger text instead of empty cards
		var sub_size := UiKit.FONT_UI + 4
		var desc_size := UiKit.FONT_UI
		for attempt in 16:
			var ok := true
			for lvl in _cards:
				var tx: Dictionary = _texts[lvl]
				var head_h := maxf(ICON, (tx["head"] as Control).get_combined_minimum_size().y)
				var need := head_h + 16.0 + UiKit.text_height(Game.t("diff.%s.sub" % lvl), w, sub_size) \
					+ UiKit.text_height(Game.t("diff.%s.desc" % lvl), w, desc_size)
				if need + 14.0 > h:                          # keep a line's breath above the card's bottom
					ok = false
			if ok:
				break
			if sub_size > desc_size + 4 and sub_size > 24:   # keep the sub one step above the description
				sub_size -= 2
			elif desc_size > 20:
				desc_size -= 2
			elif sub_size > 24:
				sub_size -= 2
		fitted = Vector2i(sub_size, desc_size)
		for lvl in _texts:
			(_texts[lvl]["sub"] as Label).add_theme_font_size_override("font_size", sub_size)
			(_texts[lvl]["desc"] as Label).add_theme_font_size_override("font_size", desc_size)
	_fitting = false


## Screen rects the layout settled on (smoke test: no text spills out of its card or runs under the buttons).
func layout_report() -> Dictionary:
	var out := {"fitted": fitted, "screen": get_global_rect(), "common": _common.get_global_rect(), "note": _note.get_global_rect(),
		"back": _back_btn.get_global_rect(), "start": _start_btn.get_global_rect(), "cards": {}}
	for lvl in _cards:
		out["cards"][lvl] = {"card": (_cards[lvl] as Button).get_global_rect(), "desc": (_texts[lvl]["desc"] as Label).get_global_rect()}
	return out


func _pick(lvl: String) -> void:
	_level = lvl
	for k in _cards:
		(_cards[k] as Button).button_pressed = k == lvl
		(_cards[k] as Button).modulate = Color(1, 1, 1) if k == lvl else Color(0.72, 0.72, 0.72)
		(_texts[k]["tick"] as Control).visible = k == lvl
	_start_btn.disabled = false


func _on_start() -> void:
	if not Game.has_save():
		start.emit(_level)
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.7))
	var card := PanelContainer.new()
	card.anchor_left = 0.25; card.anchor_right = 0.75; card.anchor_top = 0.3
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("diff.overwrite"), UiKit.FONT_SUB))
	var row := HBoxContainer.new()
	var c := UiKit.button(Game.t("btn.cancel"), 260)
	c.pressed.connect(ov.close)
	row.add_child(c)
	var ok := UiKit.button("⚠ " + Game.t("btn.restart"), 340, true)
	ok.pressed.connect(func() -> void:
		Game.delete_save()
		start.emit(_level))
	row.add_child(ok)
	v.add_child(row)
	add_child(ov)


func on_back() -> void:
	for c in get_children():
		if c is Overlay:
			c.on_back()
			return
	back.emit()


## A struck brass medallion with the level's sign raised on it: easy — a lamp with a wide beam, normal — a candle,
## hard — the moon in a cloud (дизайн 3.3: shape, not colour). Drawn, so it scales with the screen.
class LevelEmblem extends Control:
	var kind := "easy"

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 1.0
		draw_circle(c + Vector2(1.5, 2.5), r, Color(0, 0, 0, 0.45))                 # drop shadow
		draw_circle(c, r, UiKit.BRASS.darkened(0.45))                               # rim
		var n := 10
		for i in n:                                                                  # brass face, lit from top-left
			var k := float(i) / n
			draw_circle(c - Vector2(r, r) * 0.12 * k, r * (0.9 - 0.06 * k), UiKit.BRASS.darkened(0.25).lerp(UiKit.LAMP, k * 0.55))
		draw_arc(c, r * 0.9, PI * 1.05, PI * 1.6, 16, Color(1, 0.95, 0.8, 0.55), 1.5, true)   # rim highlight
		var u := r / 30.0                                                            # sign units: the face is ±27
		_sign(c + Vector2(u, u) * 1.1, u, Color(1, 0.93, 0.75, 0.55))               # raised: light edge
		_sign(c, u, UiKit.WALNUT.darkened(0.2))

	func _sign(c: Vector2, u: float, col: Color) -> void:
		match kind:
			"easy":
				# lamp: shade, bulb, and a wide beam fanning down
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -17) * u, c + Vector2(7, -17) * u,
					c + Vector2(12, -7) * u, c + Vector2(-12, -7) * u]), col)
				draw_rect(Rect2(c + Vector2(-2, -22) * u, Vector2(4, 5) * u), col)
				draw_circle(c + Vector2(0, -5) * u, 3.0 * u, col)
				for a in [-1.0, -0.5, 0.0, 0.5, 1.0]:
					var d := Vector2(a * 0.75, 1.0).normalized()
					draw_line(c + Vector2(0, -2) * u + d * 5.0 * u, c + Vector2(0, -2) * u + d * 22.0 * u, col, 2.6 * u, true)
			"normal":
				# candle on a dish, its flame
				draw_rect(Rect2(c + Vector2(-5, -6) * u, Vector2(10, 22) * u), col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 16) * u, c + Vector2(14, 16) * u,
					c + Vector2(10, 21) * u, c + Vector2(-10, 21) * u]), col)
				var fl := PackedVector2Array()
				for i in 16:
					var t := TAU * i / 16.0
					var rr := 5.6 * u
					var p := Vector2(sin(t) * rr * (0.6 + 0.4 * cos(t * 0.5) * cos(t * 0.5)), -cos(t) * rr * 1.6)
					fl.append(c + Vector2(0, -15) * u + p)
				draw_colored_polygon(fl, col)
				draw_line(c + Vector2(0, -6) * u, c + Vector2(0, -9) * u, col, 1.6 * u)
			_:
				# crescent moon (the disc minus an offset disc), a cloud over its lower half
				draw_colored_polygon(crescent(c + Vector2(-3, -5) * u, 15.0 * u, c + Vector2(3, -7) * u, 12.0 * u), col)
				for b in [[Vector2(-6, 11), 7.0], [Vector2(3, 7), 8.0], [Vector2(11, 12), 5.5], [Vector2(-13, 14), 4.5]]:
					draw_circle(c + (b[0] as Vector2) * u, float(b[1]) * u, col)
				draw_rect(Rect2(c + Vector2(-13, 12) * u, Vector2(24, 6.5) * u), col)


	## A simple polygon of the disc (c1, r1) minus the disc (c2, r2): the outer arc outside c2, then the inner arc
	## inside c1 back to the start. Empty if the discs do not cut each other.
	static func crescent(c1: Vector2, r1: float, c2: Vector2, r2: float, steps: int = 48) -> PackedVector2Array:
		var d := c2 - c1
		var dl := d.length()
		if dl <= absf(r1 - r2) or dl >= r1 + r2:
			return PackedVector2Array()
		var base := d.angle()
		var a1 := acos(clampf((r1 * r1 + dl * dl - r2 * r2) / (2.0 * r1 * dl), -1.0, 1.0))   # at c1, to the cut points
		var a2 := acos(clampf((r2 * r2 + dl * dl - r1 * r1) / (2.0 * r2 * dl), -1.0, 1.0))   # at c2
		var pts := PackedVector2Array()
		for i in steps + 1:                                  # outer: the far side of c1, from one cut point to the other
			var t := base + a1 + (TAU - 2.0 * a1) * i / steps
			pts.append(c1 + Vector2(cos(t), sin(t)) * r1)
		# the outer arc ended at the cut point at c1's angle base − a1, which c2 sees at base + π + a2: the inner arc runs
		# from there back to base + π − a2 (the start); the cut points themselves are not repeated
		for i in range(1, steps):
			var t := base + PI + a2 - 2.0 * a2 * i / steps
			pts.append(c2 + Vector2(cos(t), sin(t)) * r2)
		return pts


## The check mark of the picked card (дизайн 3.3: double outline plus a tick).
class SelectTick extends Control:
	func _draw() -> void:
		var s := minf(size.x, size.y)
		var o := Vector2(size.x - s, (size.y - s) * 0.5)
		draw_circle(o + Vector2(s, s) * 0.5, s * 0.5, UiKit.LAMP)
		draw_polyline(PackedVector2Array([o + Vector2(0.26, 0.52) * s, o + Vector2(0.43, 0.7) * s, o + Vector2(0.75, 0.32) * s]),
			UiKit.INK, s * 0.12, true)
