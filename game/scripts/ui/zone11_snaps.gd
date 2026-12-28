class_name Zone11Snaps
extends RefCounted
## Snapshots drawn from the values (no picture files; slice-11-spec v0.2 8.2, 14.2 п. 1 / decision 80 п. 1):
##   SNAP-DIN-SEATING  — the place cards of the 14th (zone 2): the table seen from above, the north row (facing the
##                       doors of the billiard room and the pantry) and the south row, a card with a name at each
##                       place (PZ-DIN-02.all.seats — test ≠ release; the painted cu_din_cards has blank cards);
##   SNAP-PASS-PLAN    — the plan of the maze (PZ-PASS-05.<level>.rows) without a route; the hidden part behind the
##                       grate only with CL-HIDDEN-FORK;
##   SNAP-PASS-PERISCOPE — the niches of the periscope seen from above (PZ-PASS-03.<level>), the mirrors not set.

const IDS := ["SNAP-DIN-SEATING", "SNAP-PASS-PLAN", "SNAP-PASS-PERISCOPE"]
const PAPER := Color(0.88, 0.84, 0.74)
const INK := Color(0.25, 0.22, 0.2)
const CLOTH := Color(0.93, 0.91, 0.85)
const CARD := Color(0.98, 0.96, 0.9)
const WOOD := Color(0.42, 0.28, 0.16)
const DARK := Color(0.12, 0.1, 0.09)
const BRICK := Color(0.5, 0.3, 0.22)
const LAMP := Color(1.0, 0.85, 0.45)


static func guest_name(g: String) -> String:
	return Game.t("pz.din02.name." + g.to_lower())


static func handles(id: String) -> bool:
	return id in IDS


static func draw(ci: CanvasItem, data: GameData, id: String, level: String, r: Rect2, hidden_shown: bool = true) -> void:
	match id:
		"SNAP-DIN-SEATING":
			seating(ci, data.values("PZ-DIN-02", level), r)
		"SNAP-PASS-PLAN":
			plan(ci, Zone11Puzzles.maze_plan(data, level), r, hidden_shown, [])
		"SNAP-PASS-PERISCOPE":
			periscope(ci, data.values("PZ-PASS-03", level), r, [], {})


# ------------------------------------------------------------ the place cards (6.7)

## The place `seat` (N1…S3) on the table drawn into r: the centre of its card.
static func seat_pos(r: Rect2, seat: String) -> Vector2:
	var table := table_rect(r)
	var i := int(seat.substr(1)) - 1
	var x := table.position.x + table.size.x * (0.2 + 0.3 * i)
	var off := card_size(r).y * 0.5 + 6.0
	return Vector2(x, table.position.y - off if seat.begins_with("N") else table.end.y + off)


## A place card's size in r: as before on a big plan, smaller on the small snapshot (QA r1 С-2: cards overlapped).
static func card_size(r: Rect2) -> Vector2:
	return Vector2(minf(124.0, table_rect(r).size.x * 0.28), minf(36.0, r.size.y * 0.15))


static func table_rect(r: Rect2) -> Rect2:
	return Rect2(r.position + Vector2(r.size.x * 0.12, r.size.y * 0.36), Vector2(r.size.x * 0.76, r.size.y * 0.28))


## The table seen from above with names on the cards (`names` — {seat: guest}; the values' seats by default).
## West is left, north is up: the doors of the pantry and the billiard room are in the south wall (6.7).
static func seating(ci: CanvasItem, v: Dictionary, r: Rect2, names: Dictionary = {}) -> void:
	ci.draw_rect(r, PAPER)
	var font := ThemeDB.fallback_font
	var table := table_rect(r)
	ci.draw_rect(table, CLOTH)
	ci.draw_rect(table, WOOD, false, 3.0)
	var seats: Dictionary = names if not names.is_empty() else Zone11Puzzles.din02_seats(v)
	var cs := card_size(r)
	for k in Zone11Puzzles.SEATS:
		var c := seat_pos(r, k)
		var card := Rect2(c - cs * 0.5, cs)
		ci.draw_rect(card, CARD)
		ci.draw_rect(card, INK, false, 1.5)
		var g := str(seats.get(k, ""))
		var txt := guest_name(g) if g != "" else "…"
		var fs := name_size(txt, cs)
		ci.draw_string(font, Vector2(card.position.x + 4, c.y + fs * 0.36), txt, HORIZONTAL_ALIGNMENT_CENTER, card.size.x - 8, fs, INK)
	# the doors: the hall (east), the pantry (south, x −7.5) and the billiard room (south, x −12.4 — further west)
	var doors := [["pz.din02.door.billiard", Vector2(0.18, 1.0)], ["pz.din02.door.pantry", Vector2(0.55, 1.0)],
		["pz.din02.door.hall", Vector2(1.0, 0.5)]]
	for d in doors:
		var at: Vector2 = d[1]
		var p := r.position + Vector2(r.size.x * at.x, r.size.y * at.y)
		if at.y >= 1.0:
			ci.draw_rect(Rect2(p - Vector2(40, 8), Vector2(80, 8)), WOOD)
			ci.draw_string(font, p + Vector2(-100, -12), Game.t(str(d[0])), HORIZONTAL_ALIGNMENT_CENTER, 200, 14, INK)   # EN-11: «to the billiard room» whole
		else:
			ci.draw_rect(Rect2(p - Vector2(8, 40), Vector2(8, 80)), WOOD)
			# above the door, against the wall — clear of the table's end on the small snapshot (QA r1 С-2)
			ci.draw_string(font, p + Vector2(-130, -46), Game.t(str(d[0])), HORIZONTAL_ALIGNMENT_RIGHT, 122, 14, INK)


## The size of a name that fits its card whole (from 18 down to 10).
static func name_size(txt: String, cs: Vector2) -> int:
	var font := ThemeDB.fallback_font
	var fs := mini(18, int(cs.y * 0.62))
	while fs > 10 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > cs.x - 8:
		fs -= 1
	return fs


# ------------------------------------------------------------ the plan of the maze (6.4, 6.9)

static func plan_cell(v: Dictionary, r: Rect2) -> float:
	var mz := Zone11Puzzles.maze_parse(v)
	return minf((r.size.x - 20.0) / maxf(int(mz["w"]), 1), (r.size.y - 20.0) / maxf(int(mz["h"]), 1))


## The centre of the plan cell p (y — north).
static func plan_pos(v: Dictionary, r: Rect2, p: Vector2i) -> Vector2:
	var mz := Zone11Puzzles.maze_parse(v)
	var c := plan_cell(v, r)
	var org := r.get_center() - Vector2(int(mz["w"]), int(mz["h"])) * c * 0.5
	return org + Vector2((p.x + 0.5) * c, (int(mz["h"]) - 1 - p.y + 0.5) * c)


## The passages; `hidden_shown` — the part past the valve (the grate) only after the periscope; `path` — cells of a
## walk to draw over (the lantern's way).
static func plan(ci: CanvasItem, v: Dictionary, r: Rect2, hidden_shown: bool, path: Array, labels: bool = true) -> void:
	ci.draw_rect(r, DARK)
	var mz := Zone11Puzzles.maze_parse(v)
	var c := plan_cell(v, r)
	var cells: Dictionary = mz["cells"]
	var past := {}
	if not hidden_shown:
		var vv: Array = mz["marks"].get("V", [])
		if not vv.is_empty():
			past = _beyond(cells, vv[0])
	var font := ThemeDB.fallback_font
	for p in cells:
		if past.has(p):
			continue
		var q := plan_pos(v, r, p)
		ci.draw_rect(Rect2(q - Vector2(c, c) * 0.42, Vector2(c, c) * 0.84), BRICK)
		for d in ["E", "N"]:
			var n: Vector2i = p + Zone11Puzzles.VEC[d]
			if cells.has(n) and not past.has(n):
				ci.draw_line(q, plan_pos(v, r, n), BRICK, c * 0.5)
	for i in range(1, path.size()):
		ci.draw_line(plan_pos(v, r, path[i - 1]), plan_pos(v, r, path[i]), LAMP, maxf(c * 0.18, 3.0))
	if not labels:
		return
	var tags := {"E": "↓", "V": "⊗", "H": "?", "P": "▲"}      # QA r1 Н-1: from the entry one goes south (6.4)
	for ch in tags:
		for p in mz["marks"].get(ch, []):
			if past.has(p):
				continue
			ci.draw_string(font, plan_pos(v, r, p) + Vector2(-c * 0.3, c * 0.25), str(tags[ch]),
				HORIZONTAL_ALIGNMENT_LEFT, -1, int(c * 0.6), PAPER)


## The cells past the valve cell (away from the entry): the hidden part behind the grate.
static func _beyond(cells: Dictionary, valve: Vector2i) -> Dictionary:
	var out := {}
	var start: Array = []
	for d in Zone11Puzzles.COMPASS:
		var n: Vector2i = valve + Zone11Puzzles.VEC[d]
		if cells.has(n):
			start.append(n)
	# the side nearer the hidden fork H — the one with no path back to the entry but through the valve
	for s in start:
		var seen := {valve: true, s: true}
		var stack: Array = [s]
		var has_entry := false
		while not stack.is_empty():
			var p: Vector2i = stack.pop_back()
			if str(cells[p]) == "E":
				has_entry = true
			for d in Zone11Puzzles.COMPASS:
				var n: Vector2i = p + Zone11Puzzles.VEC[d]
				if cells.has(n) and not seen.has(n):
					seen[n] = true
					stack.append(n)
		if not has_entry:
			for p in seen:
				if p != valve:
					out[p] = true
	return out


# ------------------------------------------------------------ the periscope (6.3)

static func peri_pos(v: Dictionary, r: Rect2, p: Vector2i) -> Vector2:
	var lay := Zone11Puzzles.periscope_layout(v)
	var lo := Vector2i(999, 999)
	var hi := Vector2i(-999, -999)
	for n in lay["pos"]:
		var q: Vector2i = lay["pos"][n]
		lo = Vector2i(mini(lo.x, q.x), mini(lo.y, q.y))
		hi = Vector2i(maxi(hi.x, q.x), maxi(hi.y, q.y))
	var span := Vector2(hi.x - lo.x + 1, hi.y - lo.y + 1)
	var c := minf((r.size.x - 40.0) / span.x, (r.size.y - 40.0) / span.y)
	var org := r.get_center() - span * c * 0.5
	return org + Vector2((p.x - lo.x + 0.5) * c, (hi.y - p.y + 0.5) * c)


static func peri_cell(v: Dictionary, r: Rect2) -> float:
	var lay := Zone11Puzzles.periscope_layout(v)
	var xs: Array = []
	var ys: Array = []
	for n in lay["pos"]:
		xs.append(lay["pos"][n].x)
		ys.append(lay["pos"][n].y)
	return minf((r.size.x - 40.0) / (xs.max() - xs.min() + 1), (r.size.y - 40.0) / (ys.max() - ys.min() + 1))


## The niches with their windows; `angles` — the mirrors as set (empty — not drawn); `run` — the lit way (live light).
static func periscope(ci: CanvasItem, v: Dictionary, r: Rect2, angles: Array, run: Dictionary) -> void:
	ci.draw_rect(r, DARK)
	var lay := Zone11Puzzles.periscope_layout(v)
	var c := peri_cell(v, r)
	var font := ThemeDB.fallback_font
	for n in lay["names"]:
		var q := peri_pos(v, r, lay["pos"][n])
		var box := Rect2(q - Vector2(c, c) * 0.38, Vector2(c, c) * 0.76)
		ci.draw_rect(box, BRICK, false, 4.0)
		for side in lay["win"][n]:
			var dv: Vector2 = Vector2(Zone11Puzzles.VEC[side]) * Vector2(1, -1)
			var mid := q + dv * c * 0.38
			ci.draw_line(mid - dv.orthogonal() * c * 0.12, mid + dv.orthogonal() * c * 0.12, DARK, 6.0)
		var label := str(n)
		if label == "T":
			for k in 4:
				var x := box.position.x + box.size.x * (0.2 + 0.2 * k)
				ci.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y), Color(0.4, 0.4, 0.42), 2.0)
		ci.draw_string(font, q + Vector2(-c * 0.3, -c * 0.2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, int(c * 0.22), PAPER)
		if label.begins_with("M"):
			var i := int(label.substr(1)) - 1
			if i < angles.size():
				var nv := Vector2(Zone11Puzzles.ANG[int(angles[i]) % 360]).normalized() * Vector2(1, -1)
				var along := nv.orthogonal() * c * 0.3
				ci.draw_line(q - along, q + along, Color(0.85, 0.88, 0.92), 5.0)          # the silver face
				ci.draw_line(q - along - nv * 4.0, q + along - nv * 4.0, DARK, 3.0)        # the dark back
	var path: Array = run.get("path", [])
	for i in range(1, path.size()):
		ci.draw_line(peri_pos(v, r, lay["pos"][path[i - 1]]), peri_pos(v, r, lay["pos"][path[i]]), LAMP, 3.0)
