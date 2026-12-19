class_name Zone10Snaps
extends RefCounted
## Zone-10 snapshots drawn from the values (no picture files): SNAP-BOIL-ROUTE — the boiler-room scheme with Tarn's
## tracings laid on it: the boiler, the outlets 1–6 round the edge, the lines to the passages' valve (the ladder) and to
## the tower (PZ-BOIL-03 outlets; class A — numbers and signs, no words); SNAP-PLANS-BURNT — the burnt «Building plans»
## put together: the library stamp (= the empty place of PZ-LIB-01, section.number) and the pencil arrows at the
## forks of the passages (PZ-BOIL-04 route — preliminary, the canon is zone 11).

const IDS := ["SNAP-BOIL-ROUTE", "SNAP-PLANS-BURNT"]
const PAPER := Color(0.88, 0.84, 0.74)
const INK := Color(0.25, 0.22, 0.2)
const PENCIL := Color(0.35, 0.35, 0.4)
const STEAM := Color(0.75, 0.3, 0.15)
const BURNT := Color(0.18, 0.12, 0.08)


static func handles(id: String) -> bool:
	return id in IDS


static func draw(ci: CanvasItem, data: GameData, id: String, level: String, r: Rect2) -> void:
	match id:
		"SNAP-BOIL-ROUTE":
			route(ci, data.values("PZ-BOIL-03", level), r)
		"SNAP-PLANS-BURNT":
			plans(ci, data, level, r)


## Where outlet `num` (1–6) sits round the scheme: 1–3 along the top, 4–6 along the bottom.
static func outlet_pos(r: Rect2, num: int) -> Vector2:
	var k := (num - 1) % 3
	var x := r.position.x + r.size.x * (0.3 + 0.25 * k)
	return Vector2(x, r.position.y + 14.0 if num <= 3 else r.end.y - 14.0)


## A little sign by an outlet: the ladder (the passages), the tower, the house.
static func sign_at(ci: CanvasItem, c: Vector2, kind: String, col: Color) -> void:
	match kind:
		"valve":
			for k in 3:
				ci.draw_line(c + Vector2(-8, -12 + k * 10), c + Vector2(8, -12 + k * 10), col, 2.0)
			ci.draw_line(c + Vector2(-8, -16), c + Vector2(-8, 16), col, 2.0)
			ci.draw_line(c + Vector2(8, -16), c + Vector2(8, 16), col, 2.0)
		"tower":
			ci.draw_rect(Rect2(c + Vector2(-6, -12), Vector2(12, 26)), col, false, 2.0)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -12), c + Vector2(9, -12), c + Vector2(0, -24)]), col)
		_:
			ci.draw_rect(Rect2(c + Vector2(-10, -4), Vector2(20, 16)), col, false, 2.0)
			ci.draw_polyline(PackedVector2Array([c + Vector2(-12, -4), c + Vector2(0, -16), c + Vector2(12, -4)]), col, 2.0)


static func route(ci: CanvasItem, v: Dictionary, r: Rect2) -> void:
	ci.draw_rect(r, PAPER)
	ci.draw_rect(r.grow(-6), INK, false, 2.0)
	var font := ThemeDB.fallback_font
	var boiler := Vector2(r.position.x + r.size.x * 0.1, r.get_center().y)
	ci.draw_circle(boiler, minf(r.size.x, r.size.y) * 0.08, INK)
	var o: Dictionary = v.get("outlets", {})
	var house := Zone8Puzzles._ints(o.get("house", []))
	for num in range(1, 7):
		var p := outlet_pos(r.grow(-6), num)
		ci.draw_string(font, p + Vector2(-6, 6 if num <= 3 else -2), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
		var kind := "valve" if num == int(o.get("valve", 0)) else ("tower" if num == int(o.get("tower", 0)) else
			("house" if house.has(num) else ""))
		if kind == "":
			continue
		var mid := Vector2(p.x, r.get_center().y)
		var col := STEAM if kind != "house" else PENCIL
		ci.draw_polyline(PackedVector2Array([boiler, Vector2(boiler.x + 30, boiler.y), Vector2(mid.x, boiler.y), p]),
			col, 3.0 if kind != "house" else 1.5)
		sign_at(ci, p + Vector2(28, 26 if num <= 3 else -26), kind, col)


static func stamp(data: GameData, level: String) -> String:
	var lib := data.values("PZ-LIB-01", level)
	return "%s.%s" % [str(lib.get("section", "")), str(lib.get("answer", {}).get("number", ""))]


static func plans(ci: CanvasItem, data: GameData, level: String, r: Rect2) -> void:
	var v := data.values("PZ-BOIL-04", level)
	ci.draw_rect(r, PAPER)
	# the burnt edge
	var edge := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.position.y + 26),
		Vector2(r.end.x - r.size.x * 0.3, r.position.y + 12), Vector2(r.position.x + r.size.x * 0.2, r.position.y + 30),
		Vector2(r.position.x, r.position.y + 18)])
	ci.draw_colored_polygon(edge, BURNT)
	var font := ThemeDB.fallback_font
	# the library stamp (oval) with the label of the empty place
	var sc := Vector2(r.end.x - 110, r.end.y - 60)
	ci.draw_arc(sc, 48, 0, TAU, 32, Color(0.45, 0.2, 0.5), 3.0)
	ci.draw_string(font, sc + Vector2(-34, 8), stamp(data, level), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.45, 0.2, 0.5))
	# the passages: a trunk with forks, the pencil arrow at each fork (R / L)
	var x0 := r.position.x + 40.0
	var y0 := r.get_center().y
	var steps: Array = Zone8Puzzles._strs(v.get("route", []))
	var dx := (r.size.x - 220.0) / maxf(steps.size() + 1, 1)
	ci.draw_line(Vector2(x0, y0), Vector2(x0 + dx * (steps.size() + 1), y0), INK, 3.0)
	for i in steps.size():
		var fx := x0 + dx * (i + 1)
		ci.draw_line(Vector2(fx, y0), Vector2(fx + dx * 0.5, y0 - 50), INK, 2.0)
		ci.draw_line(Vector2(fx, y0), Vector2(fx + dx * 0.5, y0 + 50), INK, 2.0)
		var up := str(steps[i]) == "L"
		var tip := Vector2(fx + dx * 0.4, y0 + (-40.0 if up else 40.0))
		ci.draw_line(Vector2(fx + 6, y0 + (-6.0 if up else 6.0)), tip, PENCIL, 3.0)
		ci.draw_line(tip, tip + Vector2(-10, 0), PENCIL, 3.0)
		ci.draw_line(tip, tip + Vector2(0, 10.0 if up else -10.0), PENCIL, 3.0)
