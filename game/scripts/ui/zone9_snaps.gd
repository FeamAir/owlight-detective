class_name Zone9Snaps
extends RefCounted
## Zone-9 snapshots drawn from the values (no picture files): SNAP-DOLL-PLAN — Clara's plan of the ground floor with
## the exits of the passages found in the doll's house (PZ-NURS-02.answer) joined by a pencil line; SNAP-DOLL-CELLAR —
## the rack of the doll's cellar with its scheme of handles (PZ-CEL-03.scheme: bottles numbered left to right, as the
## doll's house shows them — mirrored, the source of CEL-03, act V).

const IDS := ["SNAP-DOLL-PLAN", "SNAP-DOLL-CELLAR"]
const PAPER := Color(0.88, 0.84, 0.74)
const INK := Color(0.25, 0.22, 0.2)
const PENCIL := Color(0.35, 0.35, 0.4)
const CELLAR := [[0.1286, 0.82], [0.3143, 0.82], [0.3143, 0.97], [0.1286, 0.97]]
const DIR := {"N": Vector2(0, -1), "E": Vector2(1, 0), "S": Vector2(0, 1), "W": Vector2(-1, 0)}


static func handles(id: String) -> bool:
	return id in IDS


static func draw(ci: CanvasItem, data: GameData, id: String, level: String, r: Rect2) -> void:
	match id:
		"SNAP-DOLL-PLAN":
			_plan(ci, data.values("PZ-NURS-02", level), r)
		"SNAP-DOLL-CELLAR":
			_cellar(ci, data.values("PZ-CEL-03", level), r)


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


static func _cellar(ci: CanvasItem, v: Dictionary, r: Rect2) -> void:
	ci.draw_rect(r, Color(0.3, 0.22, 0.15))
	var sch: Array = v.get("scheme", [])
	var n := maxi(sch.size(), 1)
	var cw := r.size.x / n
	var f := ThemeDB.fallback_font
	for i in sch.size():
		var c := r.position + Vector2(cw * (i + 0.5), r.size.y * 0.45)
		ci.draw_rect(Rect2(c - Vector2(cw * 0.15, r.size.y * 0.25), Vector2(cw * 0.3, r.size.y * 0.5)), Color(0.2, 0.35, 0.2))
		ci.draw_string(f, c + Vector2(-10, r.size.y * 0.4), str(sch[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, PAPER)
