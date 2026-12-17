class_name TracingDraw
extends RefCounted
## Zone 6 tracings (slice-06-spec 6.3–6.4): the features of a drawing on a 7 × 7 sheet — wheels, the lever, the wing and
## the masters' marks — drawn the same on the IDA-03 screen, the WORK-05 light table and Ida's sheets on her window
## (ValueLayers cu_ida_window). QA r1 М-8: thick lines, the marks as large as the cell.

const PAPER := Color(0.95, 0.92, 0.84)
const MARK_FRAME := Color(0.97, 0.95, 0.88)


## A feature in its cell r: lines of width w in col; a master's mark is a tile (circle / square) the size of the cell.
static func feature(ci: CanvasItem, r: Rect2, f: String, col: Color, w: float = 4.0, bg: Color = Color(0, 0, 0, 0)) -> void:
	var c := r.get_center()
	var rad := r.size.x * 0.44
	match f:
		"wheel_big":
			ci.draw_arc(c, rad, 0, TAU, 40, col, w)
			for k in 6:
				ci.draw_line(c, c + Vector2.from_angle(TAU * k / 6.0) * rad, col, maxf(1.5, w * 0.5))
		"wheel_small":
			ci.draw_arc(c, rad * 0.55, 0, TAU, 28, col, w)
			ci.draw_circle(c, maxf(2.0, w * 0.6), col)
		"lever":
			ci.draw_line(c - Vector2(rad, -rad), c + Vector2(rad, -rad), col, w * 1.3)
			ci.draw_circle(c - Vector2(rad, -rad), w, col)
		"wing":
			ci.draw_arc(c, rad, PI, TAU, 20, col, w)
			ci.draw_arc(c + Vector2(0, rad * 0.3), rad * 0.7, PI, TAU, 16, col, maxf(1.5, w * 0.6))
		"pendulum_square", "owl_circle":
			mark(ci, c, rad * 0.78, f, col, bg)


## A master's mark (sign_circle / sign_square) as a tile: the frame and the sign inside.
static func mark(ci: CanvasItem, c: Vector2, r: float, s: String, ink: Color, bg: Color = Color(0, 0, 0, 0)) -> void:
	var parts := s.split("_")
	if parts.size() < 2:
		SignDraw.draw(ci, parts[0], c, r, ink, bg)
		return
	var big := r * 1.22
	var fw := maxf(3.0, r * 0.2)
	if parts[1] == "circle":
		if bg.a > 0:
			ci.draw_circle(c, big, bg)
		ci.draw_arc(c, big, 0, TAU, 40, ink, fw)
	else:
		var sq := Rect2(c - Vector2(big, big), Vector2(big, big) * 2.0)
		if bg.a > 0:
			ci.draw_rect(sq, bg)
		ci.draw_rect(sq, ink, false, fw)
	SignDraw.draw(ci, parts[0], c, r * 0.8, ink, bg)


## A sheet of paper with its features (values markup: [{at: [x, y], f}]) on a grid g (cells x, y), in rect r.
static func sheet(ci: CanvasItem, r: Rect2, markup: Array, g: Array, ink: Color, paper: Color = PAPER, w: float = 4.0) -> void:
	ci.draw_rect(r, paper)
	ci.draw_rect(r, ink.darkened(0.2), false, 2.0)
	var cs := Vector2(r.size.x / int(g[0]), r.size.y / int(g[1]))
	for p in markup:
		var cell := Rect2(r.position + Vector2(int(p["at"][0]) * cs.x, int(p["at"][1]) * cs.y), cs)
		feature(ci, cell, str(p["f"]), ink, w)
