class_name SignDraw
extends RefCounted
## «Знаки мастерской» drawn by the engine (detail layer over the background art, brief №18):
## exact and identical on RU/EN. Shapes are placeholders for the artist's final vector icons.


static func draw(ci: CanvasItem, sign_id: String, c: Vector2, r: float, ink: Color, bg: Color = Color(0, 0, 0, 0)) -> void:
	if bg.a > 0.0:
		ci.draw_circle(c, r, bg)
	var w := maxf(2.0, r * 0.12)
	match sign_id:
		"moon":
			if bg.a > 0.0:
				ci.draw_circle(c, r * 0.62, ink)
				ci.draw_circle(c + Vector2(r * 0.3, -r * 0.12), r * 0.52, bg)
			else:                                   # on a painted stone: a clean crescent, not a dark disc (QA zone 5 paint r1 Н-6)
				ci.draw_colored_polygon(crescent(c, r * 0.62, c + Vector2(r * 0.3, -r * 0.12), r * 0.52), ink)
		"owl":
			ci.draw_circle(c + Vector2(0, r * 0.1), r * 0.62, ink)
			for s in [-1.0, 1.0]:
				ci.draw_circle(c + Vector2(s * r * 0.25, -r * 0.05), r * 0.2, bg if bg.a > 0.0 else Color.WHITE)
				ci.draw_circle(c + Vector2(s * r * 0.25, -r * 0.05), r * 0.08, ink)
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s * r * 0.15, -r * 0.4), c + Vector2(s * r * 0.5, -r * 0.75), c + Vector2(s * r * 0.5, -r * 0.3)]), ink)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.08, r * 0.1), c + Vector2(r * 0.08, r * 0.1), c + Vector2(0, r * 0.3)]), bg if bg.a > 0.0 else Color.WHITE)
		"gear":
			var teeth := 8
			var pts := PackedVector2Array()
			for i in teeth * 2:
				var a := TAU * i / (teeth * 2)
				var rr := r * (0.68 if i % 2 == 0 else 0.5)
				pts.append(c + Vector2(cos(a - 0.15), sin(a - 0.15)) * rr)
				pts.append(c + Vector2(cos(a + 0.15), sin(a + 0.15)) * rr)
			ci.draw_colored_polygon(pts, ink)
			ci.draw_circle(c, r * 0.2, bg if bg.a > 0.0 else Color(0.2, 0.2, 0.2))
		"key":
			ci.draw_arc(c + Vector2(-r * 0.35, 0), r * 0.25, 0, TAU, 24, ink, w * 1.4)
			ci.draw_line(c + Vector2(-r * 0.1, 0), c + Vector2(r * 0.65, 0), ink, w * 1.4)
			ci.draw_line(c + Vector2(r * 0.45, 0), c + Vector2(r * 0.45, r * 0.3), ink, w * 1.4)
			ci.draw_line(c + Vector2(r * 0.62, 0), c + Vector2(r * 0.62, r * 0.25), ink, w * 1.4)
		"wave":
			for k in 2:
				var pts := PackedVector2Array()
				for i in 17:
					var x := -0.65 + 1.3 * i / 16.0
					pts.append(c + Vector2(x * r, (sin(x * 9.0) * 0.14 + (k * 0.35 - 0.17)) * r))
				ci.draw_polyline(pts, ink, w * 1.3)
		"feather":
			ci.draw_line(c + Vector2(-r * 0.5, r * 0.5), c + Vector2(r * 0.5, -r * 0.5), ink, w)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.5, -r * 0.5), c + Vector2(-r * 0.05, -r * 0.25), c + Vector2(-r * 0.3, r * 0.3), c + Vector2(r * 0.25, r * 0.05)]), ink)
		"pendulum":
			ci.draw_line(c + Vector2(0, -r * 0.6), c + Vector2(0, r * 0.25), ink, w)
			ci.draw_circle(c + Vector2(0, r * 0.4), r * 0.2, ink)
		"star":
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI / 2 + TAU * i / 10
				pts.append(c + Vector2(cos(a), sin(a)) * (r * (0.65 if i % 2 == 0 else 0.28)))
			ci.draw_colored_polygon(pts, ink)
		"lantern":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.3, -r * 0.4), Vector2(r * 0.6, r * 0.8)), ink, false, w)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.18, -r * 0.25), Vector2(r * 0.36, r * 0.5)), Color("#F2C98A"))
			ci.draw_line(c + Vector2(0, -r * 0.4), c + Vector2(0, -r * 0.62), ink, w)
		_:
			ci.draw_arc(c, r * 0.5, 0, TAU, 24, ink, w)


# ------------------------------------------------------------ signs carved in stone (owner notes art v1 п. 3, brief 41)
# A sign of the world is not a badge: it is drawn by a ReliefLayer, whose shader does not paint colours but relights
# the picture under the shapes. A colour here is a light code: r × 2 = brightness factor, g = warm light added.
# Shadow (shifted down-right) → light (shifted up-left) → face (in place): the face covers the middle, the two shifted
# copies stay as a dark and a lit edge — the sign is raised from whatever stone the artist painted there.

## Light code for a ReliefLayer: `mul` — brightness factor (0…2), `add` — warm light added (0…1).
static func light(mul: float, add: float = 0.0, a: float = 1.0) -> Color:
	return Color(clampf(mul * 0.5, 0.0, 1.0), clampf(add, 0.0, 1.0), 0.0, a)


## Relief look by level (values `medallions`): prominent — the easy and normal levels («заметнее стилем, не
## размером»: the face worn a little lighter, deeper and sharper edges); standard — hard: a low, weathered relief.
## Never a disc or a ring of its own — the medallion is the painter's.
static func relief_style(style: String) -> Dictionary:
	if style == "prominent":
		return {"face": light(1.26, 0.03), "lit": light(1.75, 0.09), "shadow": light(0.36), "cut": light(0.45),
			"rim": Color(0, 0, 0, 0), "depth": 0.085}
	return {"face": light(1.12, 0.035), "lit": light(1.45, 0.07), "shadow": light(0.55), "cut": light(0.62),
		"rim": Color(0, 0, 0, 0), "depth": 0.06}


## A sign raised in relief at c, size r (the same r as `draw`); `ci` must be a ReliefLayer (or any item with its
## material). `rim` — a worn ring round the medallion of radius r (prominent style only).
## `stone` — draw on an ordinary canvas item over a stone the engine paints itself (the bowl seen close): the light
## codes become real colours of that stone.
static func relief(ci: CanvasItem, sign_id: String, c: Vector2, r: float, style: String = "standard", rim: bool = true,
		stone: Color = Color(0, 0, 0, 0)) -> void:
	var painted := relief_texture(sign_id, style)
	if painted != null and stone.a <= 0.0:
		# art round 3: the sign as a painted carving (tools/sign_paint.py) — light codes over the square c ± r
		ci.draw_texture_rect(painted, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false)
		return
	var st := relief_style(style)
	if stone.a > 0.0:
		for k in st:
			if st[k] is Color:
				st[k] = on_stone(st[k], stone)
	var d := maxf(1.2, r * float(st["depth"]))
	if rim and (st["rim"] as Color).a > 0.0:
		ci.draw_arc(c + Vector2(d, d) * 0.6, r * 0.9, 0, TAU, 48, st["shadow"], maxf(1.5, r * 0.07), true)
		ci.draw_arc(c, r * 0.9, 0, TAU, 48, st["rim"], maxf(1.5, r * 0.07), true)
	glyph(ci, sign_id, c + Vector2(d, d), r, st["shadow"], st["shadow"])
	glyph(ci, sign_id, c - Vector2(d, d) * 0.7, r, st["lit"], st["lit"])
	glyph(ci, sign_id, c, r, st["face"], st["cut"])


## The painted carving of a sign (assets/signs/relief_<sign>_<style>.png, light codes as relief.gdshader reads them),
## or null when there is none (the sign is then drawn as vector shapes).
## Kept loaded here: a canvas draw holds only the texture's RID, a texture freed after the draw shows white.
static var _relief_tex := {}


static func relief_texture(sign_id: String, style: String) -> Texture2D:
	var path := "res://assets/signs/relief_%s_%s.png" % [sign_id, "prominent" if style == "prominent" else "standard"]
	if not _relief_tex.has(path):
		_relief_tex[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _relief_tex[path]


## The colour a light code gives on a known stone colour (same formula as relief.gdshader).
static func on_stone(code: Color, stone: Color) -> Color:
	var m := code.r * 2.0
	var a := code.g * 0.5
	return Color(clampf(stone.r * m + a, 0, 1), clampf(stone.g * m + a * 0.92, 0, 1), clampf(stone.b * m + a * 0.78, 0, 1), code.a)


## Text cut into stone (a year on a plinth, the numbers of a scale): a lit lower lip, the cut itself darker.
## `stone` — as in `relief`.
static func relief_text(ci: CanvasItem, pos: Vector2, text: String, fs: int, width: float = -1.0,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, stone: Color = Color(0, 0, 0, 0)) -> void:
	var font := ThemeDB.fallback_font
	var d := maxf(1.0, fs * 0.05)
	var lip := light(1.6, 0.1)
	var cut := light(0.4)
	if stone.a > 0.0:
		lip = on_stone(lip, stone)
		cut = on_stone(cut, stone)
	ci.draw_string(font, pos + Vector2(d, d), text, align, width, fs, lip)
	ci.draw_string(font, pos, text, align, width, fs, cut)


## A line cut into stone (a mark of a scale): the groove and its lit lower edge.
static func relief_line(ci: CanvasItem, a: Vector2, b: Vector2, w: float, stone: Color = Color(0, 0, 0, 0)) -> void:
	var lip := light(1.6, 0.1)
	var cut := light(0.4)
	if stone.a > 0.0:
		lip = on_stone(lip, stone)
		cut = on_stone(cut, stone)
	ci.draw_line(a + Vector2(0, w * 0.6), b + Vector2(0, w * 0.6), lip, w, true)
	ci.draw_line(a, b, cut, w, true)


## The shape of a sign in one colour (`cut` — the holes: eyes, the gear's axle, the lantern's glass); unlike `draw`
## it never paints a background, so it works over any picture.
static func glyph(ci: CanvasItem, sign_id: String, c: Vector2, r: float, ink: Color, cut: Color) -> void:
	var w := maxf(2.0, r * 0.12)
	match sign_id:
		"moon":
			ci.draw_colored_polygon(crescent(c, r * 0.62, c + Vector2(r * 0.3, -r * 0.12), r * 0.52), ink)
		"owl":
			var body := PackedVector2Array()                # an owl sitting: taller than wide, not a disc
			for i in 32:
				var a := TAU * i / 32.0
				body.append(c + Vector2(cos(a) * r * 0.48, r * 0.08 + sin(a) * r * 0.64))
			ci.draw_colored_polygon(body, ink)
			for s in [-1.0, 1.0]:
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s * r * 0.12, -r * 0.45), c + Vector2(s * r * 0.42, -r * 0.78), c + Vector2(s * r * 0.44, -r * 0.3)]), ink)
				ci.draw_circle(c + Vector2(s * r * 0.2, -r * 0.12), r * 0.15, cut, true, -1.0, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.08, r * 0.12), c + Vector2(r * 0.08, r * 0.12), c + Vector2(0, r * 0.3)]), cut)
		"gear":
			var teeth := 8
			var pts := PackedVector2Array()
			for i in teeth * 2:
				var a := TAU * i / (teeth * 2)
				var rr := r * (0.68 if i % 2 == 0 else 0.5)
				pts.append(c + Vector2(cos(a - 0.15), sin(a - 0.15)) * rr)
				pts.append(c + Vector2(cos(a + 0.15), sin(a + 0.15)) * rr)
			ci.draw_colored_polygon(pts, ink)
			ci.draw_circle(c, r * 0.2, cut, true, -1.0, true)
		"key":
			ci.draw_arc(c + Vector2(-r * 0.35, 0), r * 0.25, 0, TAU, 24, ink, w * 1.4, true)
			ci.draw_line(c + Vector2(-r * 0.1, 0), c + Vector2(r * 0.65, 0), ink, w * 1.4, true)
			ci.draw_line(c + Vector2(r * 0.45, 0), c + Vector2(r * 0.45, r * 0.3), ink, w * 1.4, true)
			ci.draw_line(c + Vector2(r * 0.62, 0), c + Vector2(r * 0.62, r * 0.25), ink, w * 1.4, true)
		"lantern":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.32, -r * 0.42), Vector2(r * 0.64, r * 0.84)), ink)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.18, -r * 0.27), Vector2(r * 0.36, r * 0.54)), cut)
			ci.draw_line(c + Vector2(0, -r * 0.42), c + Vector2(0, -r * 0.64), ink, w, true)
			ci.draw_arc(c + Vector2(0, -r * 0.7), r * 0.09, 0, TAU, 12, ink, w * 0.8, true)
		_:
			draw(ci, sign_id, c, r, ink)


## Crescent = disc (c1, r1) minus disc (c2, r2), as one polygon (no painting over with a background colour):
## the outer arc between the two crossing points that lies outside disc 2, back along the arc of disc 2 inside disc 1.
static func crescent(c1: Vector2, r1: float, c2: Vector2, r2: float, n: int = 40) -> PackedVector2Array:
	var dv := c2 - c1
	var d := dv.length()
	var pts := PackedVector2Array()
	if d <= 0.0001 or d >= r1 + r2 or d <= absf(r1 - r2):
		for i in n:                                   # no crossing: the plain disc
			pts.append(c1 + Vector2.from_angle(TAU * i / n) * r1)
		return pts
	var a := (r1 * r1 - r2 * r2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(r1 * r1 - a * a, 0.0))
	var m := c1 + dv / d * a
	var perp := Vector2(-dv.y, dv.x) / d
	var i1 := m + perp * h
	var i2 := m - perp * h
	pts.append_array(_arc(c1, r1, i1, i2, c2, r2, false, n))
	pts.append_array(_arc(c2, r2, i2, i1, c1, r1, true, n).slice(1, -1))
	return pts


## Points of the arc of circle (c, r) from p to q (both ends included), going the way whose middle is outside
## (inside = false) or inside (inside = true) the other circle (oc, orad).
static func _arc(c: Vector2, r: float, p: Vector2, q: Vector2, oc: Vector2, orad: float, inside: bool, n: int) -> PackedVector2Array:
	var a0 := (p - c).angle()
	var span := fposmod((q - c).angle() - a0, TAU)
	var mid_in := (c + Vector2.from_angle(a0 + span * 0.5) * r).distance_to(oc) < orad
	if mid_in != inside:
		span -= TAU
	var out := PackedVector2Array()
	var k := maxi(4, int(n * absf(span) / TAU))
	for i in k + 1:
		out.append(c + Vector2.from_angle(a0 + span * i / k) * r)
	return out
