class_name MazePlanDraw
extends RefCounted
## The plan of the maze on the brass plate at the maze gate (PZ-MAZE-01, slice-04-spec 6.7; QA zone 4 r1 К3) — one
## drawing, made by the engine from values PZ-MAZE-01.<lvl>.graph, for the puzzle screen and for the plate of the
## close-up cu_gard_plan (the painted plate stays blank; the plan is laid over it — the same plan in RU / EN, class A).
## Forks — rings; the gate — two posts and an arch; the centre — rings of hedge; on every branch, just past its fork,
## the sign of its post (SignDraw, ≥ 28 px across), upside down where it stands upside down (hard) — only the legend
## crosses such a sign out. The paths are straight lines between neighbours of the plan grid (the generator keeps them
## from crossing).

const NODE_R := 15.0
const SIGN_R := 15.0                 # 30 px across at 720 high (≈ 45 px on a 1080 screen)
const PLATE := Color(0.2, 0.16, 0.1, 0.92)
const PATH := Color(0.42, 0.6, 0.4)
const BRASS := Color(0.69, 0.54, 0.24)


## The position of a node inside rect: the plan uses the width (a cell at most 2.8 times wider than high) so the signs of
## a horizontal and a diagonal branch of one fork stand apart; the plan is centred.
static func node_pos(g: Dictionary, n: String, rect: Rect2) -> Vector2:
	var nodes: Dictionary = g.get("nodes", {})
	var mx := 1.0
	var my := 1.0
	for k in nodes:
		mx = maxf(mx, float(nodes[k][0]))
		my = maxf(my, float(nodes[k][1]))
	var area := rect.size - Vector2(120, 90)
	var cy := area.y / my
	var cx := minf(area.x / mx, cy * 2.8)
	var x0 := rect.position.x + (rect.size.x - cx * mx) / 2.0
	var p: Array = nodes.get(n, [0, 0])
	return Vector2(x0 + float(p[0]) * cx, rect.position.y + 45 + float(p[1]) * cy)


## route — the forks walked (lit), next — the forks one step on (ringed); both empty on the close-up.
static func draw(ci: CanvasItem, g: Dictionary, rect: Rect2, route: Array = [], next: Array = []) -> void:
	ci.draw_rect(rect, PLATE)
	var edges: Array = g.get("edges", [])
	for e in edges:
		var a := node_pos(g, str(e["a"]), rect)
		var b := node_pos(g, str(e["b"]), rect)
		var on := false
		for i in route.size() - 1:
			if {str(route[i]): 1, str(route[i + 1]): 1}.has(str(e["a"])) and {str(route[i]): 1, str(route[i + 1]): 1}.has(str(e["b"])):
				on = true
		ci.draw_line(a, b, UiKit.LAMP if on else PATH, 6.0 if on else 4.0)
	for e in edges:
		var a := node_pos(g, str(e["a"]), rect)
		var b := node_pos(g, str(e["b"]), rect)
		var ln := maxf(a.distance_to(b), 1.0)
		var off := maxf(0.3 * ln, NODE_R + SIGN_R + 4.0) / ln
		if e.has("sa"):
			sign_mark(ci, a.lerp(b, off), str(e["sa"]), bool(e.get("ia", false)))
		if e.has("sb"):
			sign_mark(ci, b.lerp(a, off), str(e["sb"]), bool(e.get("ib", false)))
	for n in g.get("nodes", {}):
		var c := node_pos(g, str(n), rect)
		if str(n) == "G":
			gate_mark(ci, c)
		elif str(n) == "C":
			for k in 3:
				ci.draw_arc(c, NODE_R + 2 + k * 6, 0, TAU, 32, UiKit.LAMP, 3.0)
			ci.draw_circle(c, 6, UiKit.LAMP)
		else:
			ci.draw_circle(c, NODE_R, UiKit.LAMP if route.has(n) else UiKit.IVORY)
		if str(n) in next:
			ci.draw_arc(c, NODE_R + 6, 0, TAU, 32, UiKit.MAPLE, 3.0)


## The maze gate: two posts and an arch.
static func gate_mark(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_rect(Rect2(c + Vector2(-18, -10), Vector2(7, 24)), UiKit.LAMP)
	ci.draw_rect(Rect2(c + Vector2(11, -10), Vector2(7, 24)), UiKit.LAMP)
	ci.draw_arc(c + Vector2(0, -10), 14, PI, TAU, 16, UiKit.LAMP, 4.0)


## The sign of a post in its brass ring; upside down as it stands.
static func sign_mark(ci: CanvasItem, c: Vector2, s: String, inverted: bool) -> void:
	ci.draw_circle(c, SIGN_R, UiKit.INK)
	ci.draw_arc(c, SIGN_R, 0, TAU, 24, BRASS, 2.0)
	if inverted:
		ci.draw_set_transform(c, PI, Vector2.ONE)
		SignDraw.draw(ci, s, Vector2.ZERO, SIGN_R, UiKit.IVORY, UiKit.INK)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		SignDraw.draw(ci, s, c, SIGN_R, UiKit.IVORY, UiKit.INK)
