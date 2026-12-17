class_name VectorPortrait
extends Control
## Draft vector portrait (designer.md 6.2 «Портреты сейчас»): flat shapes, 4–6 tones, an INK outline, no facial
## detail beyond brows and eye strokes. One style for everybody, so the final paintings replace it without touching
## the screens. Used by the intro slides and by the dialog screen when a speaker has no portrait picture yet.

const SKIN := Color("#D9B79A")

var speaker := "CLARA"
var lit := true          # the speaker talks: full colour; the listener is dimmed (дизайн 3.9)


func _init(sp: String = "CLARA") -> void:
	speaker = sp
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Look of a speaker: coat, accent, hair, hat ("" — none), extras.
static func look(sp: String) -> Dictionary:
	match sp:
		"CLARA":
			return {"coat": Color("#C9962E"), "inner": Color("#3A2A20"), "hair": Color("#7A3A22"), "hair_style": "bun",
				"hat": Color("#4A3A52"), "hat_style": "beret", "accent": UiKit.BRASS, "glasses": true, "freckles": true}
		"MARTHA":
			return {"coat": Color("#5E6B47"), "inner": Color("#EEE4CF"), "hair": Color("#B9B2A6"), "hair_style": "bun",
				"shawl": Color("#6E3A2E"), "accent": UiKit.BRASS}
		"VERONICA":
			return {"coat": Color("#7A3324"), "inner": Color("#4A1F16"), "hair": Color("#2E211C"), "hair_style": "bob",
				"hat": Color("#3B2B30"), "hat_style": "cloche", "accent": UiKit.BRASS}
		"FELIX":
			return {"coat": Color("#3E4248"), "inner": Color("#EEE4CF"), "hair": Color("#2B2622"), "hair_style": "short",
				"accent": UiKit.BRASS, "tie": Color("#5A2A2A")}
		"IDA":       # zone 6 (QA r1 М-9): the draft until her portrait is painted — the brown dress of her figure
			return {"coat": Color("#5A3F2E"), "inner": Color("#EEE4CF"), "hair": Color("#2E211C"), "hair_style": "bun",
				"accent": UiKit.BRASS}
		"TARN":
			return {"coat": Color("#44403A"), "inner": Color("#EEE4CF"), "hair": Color("#D8D2C6"), "hair_style": "short",
				"accent": UiKit.BRASS}
	return {"coat": UiKit.FOG, "inner": UiKit.IVORY, "hair": UiKit.WALNUT, "hair_style": "short", "accent": UiKit.BRASS}


func _draw() -> void:
	draw_bust(self, speaker, Rect2(Vector2.ZERO, size), 1.0 if lit else 0.6)


## Draws the bust into rect r of any canvas item (k — brightness: 1 lit, 0.6 listener).
static func draw_bust(ci: CanvasItem, sp: String, r: Rect2, k: float = 1.0) -> void:
	var L := look(sp)
	var s := minf(r.size.x / 0.8, r.size.y)
	var c := Vector2(r.get_center().x, r.end.y)
	var ink := Color(UiKit.INK.r, UiKit.INK.g, UiKit.INK.b, 1.0)
	var lw := maxf(2.0, s * 0.006)
	var dim := func(col: Color) -> Color: return Color(col.r * k, col.g * k, col.b * k, col.a)
	# shoulders and coat
	var sh := PackedVector2Array([c + Vector2(-0.4, 0) * s, c + Vector2(-0.36, -0.22) * s, c + Vector2(-0.16, -0.33) * s,
		c + Vector2(0.16, -0.33) * s, c + Vector2(0.36, -0.22) * s, c + Vector2(0.4, 0) * s])
	ci.draw_colored_polygon(sh, dim.call(L["coat"]))
	ci.draw_polyline(sh, ink, lw)
	# collar / shirt triangle
	var v := PackedVector2Array([c + Vector2(-0.09, -0.33) * s, c + Vector2(0.09, -0.33) * s, c + Vector2(0, -0.16) * s])
	ci.draw_colored_polygon(v, dim.call(L["inner"]))
	ci.draw_polyline(v + PackedVector2Array([v[0]]), ink, lw)
	if L.has("tie"):
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.018, -0.31) * s, c + Vector2(0.018, -0.31) * s, c + Vector2(0, -0.2) * s]), dim.call(L["tie"]))
	if L.has("shawl"):
		var sw := PackedVector2Array([c + Vector2(-0.34, -0.2) * s, c + Vector2(-0.14, -0.34) * s, c + Vector2(0.14, -0.34) * s,
			c + Vector2(0.34, -0.2) * s, c + Vector2(0.05, -0.12) * s, c + Vector2(-0.05, -0.12) * s])
		ci.draw_colored_polygon(sw, dim.call(L["shawl"]))
		ci.draw_polyline(sw + PackedVector2Array([sw[0]]), ink, lw)
	# brass accent (pin / keys / brooch)
	ci.draw_circle(c + Vector2(0.2, -0.2) * s, s * 0.018, dim.call(L["accent"]))
	# neck and head
	ci.draw_rect(Rect2(c + Vector2(-0.045, -0.4) * s, Vector2(0.09, 0.08) * s), dim.call(SKIN))
	var hc := c + Vector2(0, -0.53) * s
	var head := _ellipse(hc, Vector2(0.125, 0.155) * s)
	ci.draw_colored_polygon(head, dim.call(SKIN))
	ci.draw_polyline(head, ink, lw)
	# hair
	var hair: Color = dim.call(L["hair"])
	match str(L.get("hair_style", "short")):
		"bun":
			ci.draw_colored_polygon(_ellipse(hc + Vector2(0, -0.07) * s, Vector2(0.135, 0.1) * s, PI, TAU), hair)
			ci.draw_circle(hc + Vector2(0.09, -0.14) * s, s * 0.06, hair)
		"bob":
			ci.draw_colored_polygon(_ellipse(hc + Vector2(0, -0.04) * s, Vector2(0.14, 0.13) * s, PI * 0.95, TAU + PI * 0.05), hair)
			ci.draw_rect(Rect2(hc + Vector2(-0.14, -0.04) * s, Vector2(0.04, 0.12) * s), hair)
			ci.draw_rect(Rect2(hc + Vector2(0.10, -0.04) * s, Vector2(0.04, 0.12) * s), hair)
		_:
			ci.draw_colored_polygon(_ellipse(hc + Vector2(0, -0.06) * s, Vector2(0.13, 0.09) * s, PI, TAU), hair)
	if L.has("hat"):
		var hat: Color = dim.call(L["hat"])
		if L.get("hat_style") == "beret":
			var b := _ellipse(hc + Vector2(-0.03, -0.14) * s, Vector2(0.16, 0.055) * s)
			ci.draw_colored_polygon(b, hat)
			ci.draw_polyline(b, ink, lw)
		else:
			var b2 := _ellipse(hc + Vector2(0, -0.08) * s, Vector2(0.145, 0.11) * s, PI, TAU)
			ci.draw_colored_polygon(b2, hat)
			ci.draw_rect(Rect2(hc + Vector2(-0.17, -0.085) * s, Vector2(0.34, 0.025) * s), hat)
	# brows and eye strokes (no further detail)
	for sx in [-1.0, 1.0]:
		ci.draw_line(hc + Vector2(sx * 0.03, -0.035) * s, hc + Vector2(sx * 0.08, -0.04) * s, ink, lw)
		ci.draw_line(hc + Vector2(sx * 0.035, 0.0) * s, hc + Vector2(sx * 0.07, 0.0) * s, ink, lw * 1.2)
	ci.draw_line(hc + Vector2(-0.025, 0.075) * s, hc + Vector2(0.025, 0.075) * s, ink, lw)
	if L.get("glasses", false):
		for sx in [-1.0, 1.0]:
			ci.draw_arc(hc + Vector2(sx * 0.053, 0.0) * s, s * 0.032, 0, TAU, 20, ink, lw * 0.8)
		ci.draw_line(hc + Vector2(-0.021, 0) * s, hc + Vector2(0.021, 0) * s, ink, lw * 0.8)
	if L.get("freckles", false):
		for p in [Vector2(-0.06, 0.04), Vector2(-0.075, 0.05), Vector2(0.06, 0.04), Vector2(0.075, 0.05), Vector2(-0.045, 0.05), Vector2(0.045, 0.05)]:
			ci.draw_circle(hc + p * s, s * 0.004, Color("#8A4A2E"))


static func _ellipse(c: Vector2, r: Vector2, a0: float = 0.0, a1: float = TAU) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 33:
		var a := lerpf(a0, a1, i / 32.0)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts
