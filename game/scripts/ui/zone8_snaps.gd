class_name Zone8Snaps
extends RefCounted
## Zone-8 pictures drawn by the engine from values (the blockout has no art for them; numbers follow the profile):
##   SNAP-MIDNIGHT-POSES — Clara's sketch of Midnight's poses after the first full reading (PZ-STUDY-05): a ring per
##                         pose, the left wing (long) and the right wing (short, with a tooth comb); the last — «конец».
##   SNAP-MUS-1893       — Tarn's order of the music boxes as Clara wrote it down (PZ-MUS-03 order: names on easy /
##                         normal, what they are on hard).
## And the two documents whose point is a picture (DocumentView, Zone8DocPicture):
##   calendar — October 1931 of the office: Felix's violet dots, Tarn's black dots, Felix's violet circles (PZ-SEC-02);
##   boxes    — the bottoms of the music boxes: a phrase of coloured hammers each (colour + shape, class A; PZ-MUS-03).
## The same ring and notes are drawn on the puzzle screens (Zone8PuzzleScreen).

const IDS := ["SNAP-MIDNIGHT-POSES", "SNAP-MUS-1893"]
const PAPER := Color(0.93, 0.9, 0.8)
const PENCIL := Color(0.22, 0.2, 0.2)
const VIOLET := Color(0.45, 0.22, 0.62)
const BLACK := Color(0.08, 0.08, 0.08)
const NOTE_COL := {"R": Color(0.78, 0.18, 0.16), "Y": Color(0.93, 0.78, 0.2), "G": Color(0.24, 0.6, 0.3),
	"B": Color(0.2, 0.36, 0.78), "W": Color(0.97, 0.97, 0.95)}
const BRASS := Color(0.69, 0.54, 0.24)


static func handles(id: String) -> bool:
	return id in IDS


static func draw(ci: CanvasItem, data: GameData, id: String, level: String, r: Rect2) -> void:
	match id:
		"SNAP-MIDNIGHT-POSES":
			_poses(ci, data.values("PZ-STUDY-05", level), r)
		"SNAP-MUS-1893":
			_song(ci, data, level, r)


static func _font() -> Font:
	return ThemeDB.fallback_font


## The brass ring of Midnight / the hall clock: 12 positions; style digits (1–12), marks_3_6_9_12 (marks at the
## quarters), blank_thick (no marks, the quarter strokes thicker). left / right: the positions of the wings (0 — none).
static func ring(ci: CanvasItem, c: Vector2, rad: float, style: String, left: int, right: int, ink: Color = PENCIL,
		bg: Color = BRASS) -> void:
	ci.draw_circle(c, rad, bg)
	ci.draw_arc(c, rad, 0, TAU, 48, ink, 2.0)
	var f := _font()
	for k in range(1, 13):
		var a := TAU * k / 12.0 - PI / 2.0
		var dir := Vector2(cos(a), sin(a))
		var quarter := k % 3 == 0
		var w := 2.0
		var inner := 0.84
		if style == "blank_thick" and quarter:
			w = 5.0
			inner = 0.74
		ci.draw_line(c + dir * rad * inner, c + dir * rad * 0.97, ink, w)
		var show := style == "digits" or (style == "marks_3_6_9_12" and quarter)
		if show:
			var fs := int(maxf(12.0, rad * 0.2))
			var s := str(k)
			var sz := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
			ci.draw_string(f, c + dir * rad * 0.62 + Vector2(-sz.x * 0.5, fs * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
	if left > 0:
		var a2 := TAU * left / 12.0 - PI / 2.0
		ci.draw_line(c, c + Vector2(cos(a2), sin(a2)) * rad * 0.9, ink, maxf(3.0, rad * 0.07))
	if right > 0:
		var a3 := TAU * right / 12.0 - PI / 2.0
		var d3 := Vector2(cos(a3), sin(a3))
		var tip := c + d3 * rad * 0.55
		ci.draw_line(c, tip, VIOLET if ink == PENCIL else ink, maxf(3.0, rad * 0.07))
		var n := d3.orthogonal()
		for t in 3:                                        # the comb at the tip of the right wing
			var p := c + d3 * rad * (0.4 + t * 0.07)
			ci.draw_line(p, p + n * rad * 0.1, VIOLET if ink == PENCIL else ink, 2.0)
	ci.draw_circle(c, maxf(3.0, rad * 0.06), ink)


static func _poses(ci: CanvasItem, v: Dictionary, r: Rect2) -> void:
	ci.draw_rect(r, PAPER)
	var poses: Array = v.get("poses", [])
	var n := maxi(1, poses.size())
	var cols := mini(n, 3)
	var rows := ceili(float(n) / cols)
	var cw := r.size.x / cols
	var rh := r.size.y / rows
	var rad := minf(cw, rh) * 0.36
	var f := _font()
	for i in poses.size():
		var p: Array = poses[i]
		var c := r.position + Vector2(cw * (i % cols + 0.5), rh * (i / cols + 0.5))
		var right := int(Zone8Puzzles.WING.get(str(p[1]), 0)) if p.size() > 1 else 0
		ring(ci, c, rad, str(v.get("ring", "digits")), int(p[0]), right, PENCIL, PAPER)
		ci.draw_string(f, c + Vector2(-rad, -rad - 8), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, PENCIL)


static func _song(ci: CanvasItem, data: GameData, level: String, r: Rect2) -> void:
	ci.draw_rect(r, PAPER)
	var v := data.values("PZ-MUS-03", level)
	var pre := "box.trait." if str(v.get("named_by", "name")) == "trait" else "box.name."
	var f := _font()
	var y := r.position.y + 60.0
	var order: Array = v.get("order", [])
	for i in order.size():
		ci.draw_string(f, Vector2(r.position.x + 40, y), "%d.  %s" % [i + 1, Game.t(pre + str(order[i]))],
			HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 80, 30, PENCIL)
		y += 48.0


# ------------------------------------------------------------ documents

## A note hammer: colour + shape (R circle, Y square, G triangle, B diamond, W hexagon).
static func note(ci: CanvasItem, c: Vector2, rad: float, n: String) -> void:
	var col: Color = NOTE_COL.get(n, Color.GRAY)
	var pts := PackedVector2Array()
	match n:
		"R":
			ci.draw_circle(c, rad, col)
			ci.draw_arc(c, rad, 0, TAU, 24, BLACK, 2.0)
			return
		"Y":
			pts = PackedVector2Array([c + Vector2(-rad, -rad), c + Vector2(rad, -rad), c + Vector2(rad, rad), c + Vector2(-rad, rad)])
		"G":
			pts = PackedVector2Array([c + Vector2(0, -rad * 1.1), c + Vector2(rad * 1.05, rad * 0.8), c + Vector2(-rad * 1.05, rad * 0.8)])
		"B":
			pts = PackedVector2Array([c + Vector2(0, -rad * 1.15), c + Vector2(rad * 1.15, 0), c + Vector2(0, rad * 1.15), c + Vector2(-rad * 1.15, 0)])
		_:
			for k in 6:
				var a := TAU * k / 6.0
				pts.append(c + Vector2(cos(a), sin(a)) * rad * 1.05)
	ci.draw_colored_polygon(pts, col)
	var closed := pts.duplicate()
	closed.append(pts[0])
	ci.draw_polyline(closed, BLACK, 2.0)


## The calendar page of October 1931 (PZ-SEC-02 values of the level); returns the height used.
static func calendar(ci: CanvasItem, data: GameData, level: String, r: Rect2) -> float:
	var v := data.values("PZ-SEC-02", level)
	var f := _font()
	var cw := r.size.x / 7.0
	var ch := minf(64.0, cw * 0.8)
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, ch * 7)), PAPER)
	for i in 7:
		ci.draw_string(f, r.position + Vector2(cw * i + 10, ch * 0.7), Game.t("wd." + str(Zone8Puzzles.WEEK[i])),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 24, BLACK)
	var rows := Zone8.calendar_rows(v)
	for ri in rows.size():
		for ci2 in 7:
			var d := int(rows[ri][ci2])
			var cell := Rect2(r.position + Vector2(cw * ci2, ch * (ri + 1)), Vector2(cw, ch))
			ci.draw_rect(cell, Color(0.5, 0.45, 0.4, 0.5), false, 1.0)
			if d == 0:
				continue
			ci.draw_string(f, cell.position + Vector2(8, ch * 0.62), str(d), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, BLACK)
			var m := Zone8.calendar_mark(v, d)
			# the mark right after its own number, at its height — not by the cell's edge next to the neighbour's
			#   number (QA zone8-blockout-r1 М-2)
			var nw := f.get_string_size(str(d), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
			var mc := cell.position + Vector2(minf(8 + nw + 14, cw - 12), ch * 0.62 - 9)
			match m:
				"dot_violet":
					ci.draw_circle(mc, 7, VIOLET)
				"dot_black":
					ci.draw_circle(mc, 7, BLACK)
				"circle_violet":
					ci.draw_arc(mc, 9, 0, TAU, 20, VIOLET, 3.0)
	return ch * (rows.size() + 1)


## The bottoms of the music boxes (PZ-MUS-03 boxes of the level; the house — the hall clock's tune); returns the height.
static func boxes(ci: CanvasItem, data: GameData, level: String, r: Rect2) -> float:
	var v := data.values("PZ-MUS-03", level)
	var f := _font()
	var y := r.position.y + 10.0
	for b in Dictionary(v.get("boxes", {})).keys():
		var ph := Zone8Puzzles.box_phrase(data, v, level, str(b))
		ci.draw_rect(Rect2(Vector2(r.position.x, y), Vector2(r.size.x, 58)), Color(0.36, 0.26, 0.18))
		ci.draw_string(f, Vector2(r.position.x + 12, y + 38), Game.t("box.name." + str(b)), HORIZONTAL_ALIGNMENT_LEFT,
			r.size.x * 0.4, 26, PAPER)
		for i in ph.size():
			note(ci, Vector2(r.position.x + r.size.x * 0.45 + i * 52, y + 29), 17, str(ph[i]))
		y += 66.0
	return y - r.position.y
