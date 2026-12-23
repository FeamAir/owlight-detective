class_name Zone10Snaps
extends RefCounted
## Zone-10 snapshots drawn from the values (no picture files): SNAP-BOIL-ROUTE — the boiler-room scheme with Tarn's
## tracings laid on it: the boiler, the outlets 1–6 round the edge, the lines to the passages' valve (the ladder) and to
## the tower (PZ-BOIL-03 outlets; class A — numbers and signs, no words); SNAP-PLANS-BURNT — the burnt «Building plans»
## put together: the library stamp (= the empty place of PZ-LIB-01, section.number) and the pencil arrows at the
## forks of the passages (PZ-BOIL-04.<level>.route, v0.6: 3 / 6 / 7 forks = PZ-PASS-02 of zone 11).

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
	# the passages (6.7 v0.6): the own scraps in two rows (their seams), the trunk on the seam of the rows, a fork per
	# step of the level's route, the pencil arrow at each — L up the branch, R down it, S straight on along the trunk.
	# Not more than two arrows on a scrap (plans_arrows). A straight chain of forks until the PASS-05 graph (zone 11).
	var steps: Array = Zone8Puzzles._strs(v.get("route", []))
	var cols := maxi(int(v.get("pieces", 6)) / 2, 1)
	var sheet := Rect2(r.position + Vector2(20, 40), Vector2(r.size.x - 40, r.size.y - 130))
	var cw := sheet.size.x / cols
	var seam := Color(0.6, 0.55, 0.45)
	for c in range(1, cols):
		ci.draw_line(Vector2(sheet.position.x + c * cw, sheet.position.y), Vector2(sheet.position.x + c * cw, sheet.end.y), seam, 1.0)
	var y0 := sheet.get_center().y
	ci.draw_line(Vector2(sheet.position.x, y0), Vector2(sheet.end.x, y0), seam, 1.0)                       # the row seam
	var fy := y0 - 14.0
	ci.draw_line(Vector2(sheet.position.x + 10, fy), Vector2(sheet.end.x - 10, fy), INK, 3.0)              # the trunk
	var per_col := {}
	for i in steps.size():
		var c := mini(i * cols / maxi(steps.size(), 1), cols - 1)
		var k := int(per_col.get(c, 0))
		per_col[c] = k + 1
		var fx := sheet.position.x + cw * (c + (0.3 if k == 0 else 0.65))
		var st := str(steps[i])
		ci.draw_line(Vector2(fx, fy), Vector2(fx + 34, fy - 44), INK, 2.0)
		ci.draw_line(Vector2(fx, fy), Vector2(fx + 34, fy + 44), INK, 2.0)
		var d := Vector2(1, 0)
		if st == "L":
			d = Vector2(1, -1.3).normalized()
		elif st == "R":
			d = Vector2(1, 1.3).normalized()
		var a0 := Vector2(fx + 4, fy - (10.0 if st == "S" else 0.0))
		var tip := a0 + d * 34.0
		ci.draw_line(a0, tip, PENCIL, 3.0)
		ci.draw_line(tip, tip + d.rotated(2.5) * 10.0, PENCIL, 3.0)
		ci.draw_line(tip, tip + d.rotated(-2.5) * 10.0, PENCIL, 3.0)


## The scrap each arrow of the route lies on (tools/zone10_data.py boil04_arrows): scraps 0…cols−1 — the top row,
## cols…2·cols−1 — the bottom; L and S on the top scrap of the fork's column, R on the bottom one.
static func plans_arrows(v: Dictionary) -> Array:
	var cols := maxi(int(v.get("pieces", 6)) / 2, 1)
	var steps: Array = Zone8Puzzles._strs(v.get("route", []))
	var out: Array = []
	for i in steps.size():
		var c := mini(i * cols / maxi(steps.size(), 1), cols - 1)
		out.append(c if str(steps[i]) in ["L", "S"] else cols + c)
	return out
