class_name SearchLogic
extends RefCounted
## Scene zones of PZ-PIER-01 (screen deduce, spec 5.2 and 13.1): which object is under a tap.
## Layout: data/puzzles/layouts.yaml → PZ-PIER-01.objects (rect in scene fractions, levels, background).


## Objects present at the level (levels: […] filter).
static func objects(layout: Dictionary, level: String) -> Array:
	var out: Array = []
	for o in layout.get("objects", []):
		if o.has("levels") and not (level in o["levels"]):
			continue
		out.append(o)
	return out


static func _rect(o: Dictionary) -> Rect2:
	var r: Array = o.get("rect", [0, 0, 0, 0])
	return Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))


## Touch zone of an object: its rect, grown around the centre to at least min_frac (48 dp in scene fractions).
static func touch_rect(o: Dictionary, min_frac: Vector2 = Vector2.ZERO) -> Rect2:
	var r := _rect(o)
	var grow := Vector2(maxf(0.0, min_frac.x - r.size.x), maxf(0.0, min_frac.y - r.size.y)) * 0.5
	return Rect2(r.position - grow, r.size + grow * 2.0)


## Object under a point (scene fractions). One rule for every screen and panorama (spec 14.1 п. 5, 14.9 п. 1):
## the higher `priority` wins (default 1; figures of people 0), then the smaller drawn zone; background last.
## {} if none. min_frac — the smallest touch zone (thin things like a lamp post still get 48 dp).
static func hit(layout: Dictionary, level: String, p: Vector2, min_frac: Vector2 = Vector2.ZERO) -> Dictionary:
	var best: Dictionary = {}
	var best_pr := -INF
	var best_area := INF
	var bg: Dictionary = {}
	for o in objects(layout, level):
		if not touch_rect(o, min_frac).has_point(p):
			continue
		if o.get("background", false):
			bg = o
			continue
		var pr := float(o.get("priority", 1))
		var a := _rect(o).get_area()
		if pr > best_pr or (pr == best_pr and a < best_area):
			best_pr = pr
			best_area = a
			best = o
	return best if not best.is_empty() else bg
