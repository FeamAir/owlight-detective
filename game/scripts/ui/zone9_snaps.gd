class_name Zone9Snaps
extends RefCounted
## Zone-9 snapshots drawn from the values (no picture files): SNAP-DOLL-PLAN — Clara's plan of the ground floor with
## the exits of the passages found in the doll's house (PZ-NURS-02.answer) joined by a pencil line; SNAP-DOLL-CELLAR —
## the rack of the doll's cellar with its scheme of handles (PZ-CEL-03.scheme / scheme_turn, slice-10-spec 6.9: the
## bottles bottoms out, numbered left to right as the doll's house shows them — the player mirrors them; CEL-03, act V).

const IDS := ["SNAP-DOLL-PLAN", "SNAP-DOLL-CELLAR"]
const PAPER := Color(0.88, 0.84, 0.74)
const INK := Color(0.25, 0.22, 0.2)
const PENCIL := Color(0.35, 0.35, 0.4)
const CELLAR := [[0.1286, 0.82], [0.3143, 0.82], [0.3143, 0.97], [0.1286, 0.97]]
const DIR := {"N": Vector2(0, -1), "E": Vector2(1, 0), "S": Vector2(0, 1), "W": Vector2(-1, 0)}


static func handles(id: String) -> bool:
	return id in IDS


## `north` — the letter on the cellar's rose («С» / «N»), from the caller's language.
static func draw(ci: CanvasItem, data: GameData, id: String, level: String, r: Rect2, north: String = "N") -> void:
	match id:
		"SNAP-DOLL-PLAN":
			_plan(ci, data.values("PZ-NURS-02", level), r)
		"SNAP-DOLL-CELLAR":
			_cellar(ci, data.values("PZ-CEL-03", level), r, level != "hard", north)


static func rooms() -> Array:
	var out: Array = []
	var f := FileAccess.open("res://data/world/floorplan_f1.json", FileAccess.READ)
	if f != null:
		var d: Variant = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			for rm in d.get("rooms", []):
				out.append({"id": str(rm["id"]), "poly": rm["poly"]})
	out.append({"id": "cellar", "poly": CELLAR})
	return out


static func _bbox(poly: Array) -> Rect2:
	var b := Rect2(Vector2(float(poly[0][0]), float(poly[0][1])), Vector2.ZERO)
	for p in poly:
		b = b.expand(Vector2(float(p[0]), float(p[1])))
	return b


static func _plan(ci: CanvasItem, v: Dictionary, r: Rect2) -> void:
	var h := r.size.y
	var w := h * 840.0 / 1176.0
	var pr := Rect2(r.position + Vector2((r.size.x - w) * 0.5, 0), Vector2(w, h))
	ci.draw_rect(pr, PAPER)
	var rs := rooms()
	var exits: Array = []
	for rm in rs:
		var pts := PackedVector2Array()
		for p in rm["poly"]:
			pts.append(pr.position + Vector2(float(p[0]), float(p[1])) * pr.size)
		pts.append(pts[0])
		ci.draw_polyline(pts, INK, 2.0)
	for a in v.get("answer", []):
		for rm in rs:
			if str(rm["id"]) == str(a[0]):
				var bb := _bbox(rm["poly"])
				var p: Vector2 = pr.position + (bb.get_center() + DIR[str(a[1])] * bb.size * 0.5) * pr.size
				ci.draw_circle(p, 8, Color(0.7, 0.15, 0.1))
				exits.append(p)
	for i in exits.size() - 1:                       # the passages in the walls, pencilled between the exits
		ci.draw_dashed_line(exits[i], exits[i + 1], PENCIL, 3.0, 12.0)


## The rack of the doll's cellar, as Clara sketched it (slice-10-spec 6.9 / 14.3 D3): the little ladder from the
## kitchen on the left (seen from behind), the bottles bottoms out with the numbers of `scheme` left to right as they
## are (the mirroring is the player's), on N/H a turn arrow over each (`scheme_turn`: cw / ccw), on E/N a rose with
## its arrow «N» pointing left, to the ladder. Everything from the values.
static func _cellar(ci: CanvasItem, v: Dictionary, r: Rect2, rose: bool, north: String) -> void:
	var frame := Color(0.3, 0.22, 0.15)
	var rack := Color(0.55, 0.4, 0.26)
	ci.draw_rect(r, frame)
	var f := ThemeDB.fallback_font
	# the ladder at the left edge: two rails and six rungs, the rack's frame colour
	var lw := r.size.x * 0.08
	var lx := r.position.x + r.size.x * 0.03
	for k in 2:
		ci.draw_line(Vector2(lx + k * lw, r.position.y + 8), Vector2(lx + k * lw, r.end.y - 8), rack, 6.0)
	for k in 6:
		var y := r.position.y + 8 + (r.size.y - 16) * (k + 0.5) / 6.0
		ci.draw_line(Vector2(lx, y), Vector2(lx + lw, y), rack, 5.0)
	# the shelf with the bottles, right of the ladder
	var area := Rect2(Vector2(lx + lw + r.size.x * 0.05, r.position.y), Vector2(r.end.x - lx - lw - r.size.x * 0.07, r.size.y))
	var sch: Array = v.get("scheme", [])
	var turns: Array = v.get("scheme_turn", [])
	var n := maxi(sch.size(), 1)
	var cw := area.size.x / n
	var cy := r.position.y + r.size.y * 0.58
	ci.draw_line(Vector2(area.position.x, cy + r.size.y * 0.2), Vector2(area.end.x, cy + r.size.y * 0.2), rack, 6.0)
	var rad := minf(cw * 0.38, r.size.y * 0.18)
	for i in sch.size():
		var c := Vector2(area.position.x + cw * (i + 0.5), cy)
		ci.draw_circle(c, rad, Color(0.2, 0.35, 0.2))                       # a bottle's bottom
		ci.draw_arc(c, rad * 0.62, 0, TAU, 32, Color(0.12, 0.22, 0.12), 3.0)   # the punt: a ring and a dot
		ci.draw_circle(c, rad * 0.12, Color(0.12, 0.22, 0.12))
		var txt := "%d" % int(sch[i])
		var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		ci.draw_string(f, c + Vector2(-tw * 0.5, 14), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, PAPER)
		if i < turns.size():
			_turn_arrow(ci, c - Vector2(0, rad + 34), 26.0, str(turns[i]) == "cw", PAPER)
	if rose:                                                                 # the rose: «N» to the left, to the ladder
		var rc := Vector2(r.end.x - 46, r.position.y + 40)
		ci.draw_circle(rc, 26, Color(PAPER, 0.9))
		ci.draw_line(rc + Vector2(16, 0), rc - Vector2(16, 0), Color(0.7, 0.1, 0.1), 4.0)
		ci.draw_colored_polygon(PackedVector2Array([rc - Vector2(22, 0), rc + Vector2(-10, -8), rc + Vector2(-10, 8)]),
			Color(0.7, 0.1, 0.1))
		ci.draw_string(f, rc + Vector2(-26 - 22, 8), north, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, PAPER)


## A small arc with an arrowhead over a bottle: clockwise or counter-clockwise (seen from the front).
static func _turn_arrow(ci: CanvasItem, c: Vector2, rad: float, clockwise: bool, col: Color) -> void:
	var a0 := deg_to_rad(-150.0)
	var a1 := deg_to_rad(-30.0)
	ci.draw_arc(c, rad, a0, a1, 16, col, 5.0)
	var tip_a := a1 if clockwise else a0
	var tip := c + Vector2(cos(tip_a), sin(tip_a)) * rad
	var along := Vector2(-sin(tip_a), cos(tip_a)) * (1.0 if clockwise else -1.0)   # the way of travel at the tip
	var side := along.orthogonal()
	ci.draw_colored_polygon(PackedVector2Array([tip + along * 14, tip - along * 4 + side * 11, tip - along * 4 - side * 11]), col)
