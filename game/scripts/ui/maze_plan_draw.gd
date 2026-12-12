class_name MazePlanDraw
extends RefCounted
## The plan of the maze on the brass plate at the maze gate (PZ-MAZE-01, slice-04-spec 6.7; QA zone 4 r1 К3) — one
## drawing for the plate of the close-up cu_gard_plan and for the puzzle screen: the picture and the layout made by
## tools/maze_plan.py from values PZ-MAZE-01.<lvl>.graph (assets/cu/plan/maze_plan_<profile>_<level>.png,
## world/maze_plan.json → raw["maze_plan"]). Forks, paths without crossings, the workshop signs as pictures (class A,
## the same in RU / EN). Here the engine only lays the picture into a rect and, on the puzzle screen, lights the way
## walked and rings the forks one step on.

const WALKED := Color("#F2C98A")
const NEXT := Color("#A4472F")


## The drawn plan of a level for the current values profile: {size_px, forks {id: [u, v]}, paths [{a, b, ctrl, …}],
## fork_r, sign_r, image} ({} — not drawn yet).
static func plan(data: GameData, level: String) -> Dictionary:
	return data.raw.get("maze_plan", {}).get("plans", {}).get(data.values_profile, {}).get(level, {})


static func texture(data: GameData, level: String) -> Texture2D:
	var img := str(plan(data, level).get("image", ""))           # "cu/plan/maze_plan_test_hard"
	if img == "":
		return null
	return data.texture(img.get_base_dir(), img.get_file())


## The picture's rect inside rect (its aspect kept, centred).
static func pic_rect(data: GameData, level: String, rect: Rect2) -> Rect2:
	var sz: Array = plan(data, level).get("size_px", [1320, 900])
	var ts := Vector2(float(sz[0]), float(sz[1]))
	var k := minf(rect.size.x / ts.x, rect.size.y / ts.y)
	return Rect2(rect.position + (rect.size - ts * k) * 0.5, ts * k)


## A fork on screen.
static func node_pos(data: GameData, level: String, n: String, rect: Rect2) -> Vector2:
	var f: Array = plan(data, level).get("forks", {}).get(n, [0.5, 0.5])
	var pr := pic_rect(data, level, rect)
	return pr.position + Vector2(float(f[0]), float(f[1])) * pr.size


## The plan in rect; route — the forks walked (their paths lit), next — the forks one step on (ringed).
## (The picture itself is a TextureRect under ci — picture() — fitted the same way as pic_rect.)
static func draw(ci: CanvasItem, data: GameData, level: String, rect: Rect2, route: Array = [], next: Array = []) -> void:
	var pr := pic_rect(data, level, rect)
	var p := plan(data, level)
	var fr := float(p.get("fork_r", 0.02)) * pr.size.x
	for i in route.size() - 1:
		for path in p.get("paths", []):
			var ends := [str(path["a"]), str(path["b"])]
			if not (ends.has(str(route[i])) and ends.has(str(route[i + 1]))):
				continue
			var a := node_pos(data, level, str(path["a"]), rect)
			var b := node_pos(data, level, str(path["b"]), rect)
			var c: Array = path.get("ctrl", [])
			var cp := pr.position + Vector2(float(c[0]), float(c[1])) * pr.size if c.size() == 2 else (a + b) * 0.5
			var pts := PackedVector2Array()
			for k in 25:
				var t := k / 24.0
				pts.append(a * (1 - t) * (1 - t) + cp * 2.0 * (1 - t) * t + b * t * t)
			ci.draw_polyline(pts, Color(WALKED, 0.85), maxf(5.0, fr * 0.5))
	for n in route:
		ci.draw_circle(node_pos(data, level, str(n), rect), fr, WALKED)
	for n in next:
		ci.draw_arc(node_pos(data, level, str(n), rect), fr + 6.0, 0, TAU, 32, NEXT, 4.0)


## The picture of the plan as a full-rect TextureRect (aspect kept, centred — the same fit as pic_rect).
static func picture(data: GameData, level: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = texture(data, level)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	return tr
