class_name DifferencesLogic
extends RefCounted
## PZ-LIV-03 (T09, bonus) «Две фотографии мастерской» (slice-02-spec 5.5; values PZ-LIV-03; places of the
## differences on the photo — puzzles/layouts.yaml PZ-LIV-03, shares of the photo). A tap on either photo at a
## difference rings it in ink on both and says its line; the main one (key: worker) solves the puzzle — the others are
## v2.0 5.5: 5 / 8 / 12 differences, some logical (traces of retouching); easy — the main + 2, normal / hard — all.
## A miss — FB-LIV03-E1; 3 misses within 5 s → a 3 s pause (values spam) and pz.liv03.slow.
## Pure logic.


static func new_progress() -> Dictionary:
	return {"found": [], "misses": [], "paused_until": -1.0}


static func diffs(v: Dictionary) -> Array:
	return v.get("diffs", [])


## Where the difference is: {x, y, r} (shares of the photo) from the layout; {} if unknown.
static func zone(layout: Dictionary, id: String) -> Dictionary:
	return layout.get("diffs", {}).get(id, {})


## A tap at `p` (shares of the photo) at time `t` (s): {kind: found / again / miss / paused, id, solved, slow}.
## Owner notes v3 21: the tap zone is the difference's own rectangle (data_build: liv03_rects from the ID passes).
static func tap_rects(v: Dictionary, rects: Dictionary, pr: Dictionary, p: Vector2) -> Dictionary:
	var best := ""
	var best_a := 1e9
	for id in diffs(v):
		var r: Array = rects.get(str(id), [])
		if r.size() < 4:
			continue
		var rc := Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
		if rc.has_point(p) and rc.get_area() < best_a:
			best = str(id)
			best_a = rc.get_area()
	if best == "":
		return {"kind": "miss", "id": "", "solved": false, "slow": false}
	if pr["found"].has(best):
		return {"kind": "again", "id": best, "solved": false, "slow": false}
	pr["found"].append(best)
	return {"kind": "found", "id": best, "solved": is_solved(v, pr), "slow": false}


static func tap(v: Dictionary, layout: Dictionary, pr: Dictionary, p: Vector2, t: float) -> Dictionary:
	if t < float(pr["paused_until"]):
		return {"kind": "paused", "id": "", "solved": false, "slow": true}
	# zones may overlap (the master is large): the tap belongs to the zone whose centre is nearest, relative to its size
	var best := ""
	var best_k := 1e9
	for id in diffs(v):
		var z := zone(layout, str(id))
		if z.is_empty():
			continue
		var k := p.distance_to(Vector2(float(z["x"]), float(z["y"]))) / maxf(float(z["r"]), 0.001)
		if k <= 1.0 and k < best_k:
			best = str(id)
			best_k = k
	if best != "":
		if pr["found"].has(best):
			return {"kind": "again", "id": best, "solved": false, "slow": false}
		pr["found"].append(best)
		return {"kind": "found", "id": best, "solved": is_solved(v, pr, layout), "slow": false}
	var spam: Dictionary = v.get("spam", {"misses": 3, "window_s": 10, "pause_s": 2})
	var recent: Array = []
	for m in pr["misses"]:
		if t - float(m) <= float(spam.get("window_s", 10)):
			recent.append(m)
	recent.append(t)
	pr["misses"] = recent
	if recent.size() >= int(spam.get("misses", 3)):
		pr["paused_until"] = t + float(spam.get("pause_s", 2))
		pr["misses"] = []
		return {"kind": "miss", "id": "", "solved": false, "slow": true}
	return {"kind": "miss", "id": "", "solved": false, "slow": false}


## v2.0 5.5: easy — the main one + any two more (solved_when {key, plus_any}); normal / hard — all of them.
## `layout` given: a difference that has no place on the photo yet (programmer A's art) is not required.
static func is_solved(v: Dictionary, pr: Dictionary, layout: Dictionary = {}) -> bool:
	var found: Array = pr["found"]
	var sw: Variant = v.get("solved_when", {"key": true, "plus_any": 0})
	if typeof(sw) == TYPE_STRING and sw == "all":
		for d in diffs(v):
			if not found.has(d) and (layout.is_empty() or not zone(layout, str(d)).is_empty()):
				return false
		return true
	if typeof(sw) != TYPE_DICTIONARY:
		return found.has(str(v.get("key", "worker")))
	if bool(sw.get("key", true)) and not found.has(str(v.get("key", "worker"))):
		return false
	var others := found.size() - (1 if found.has(str(v.get("key", "worker"))) else 0)
	return others >= int(sw.get("plus_any", 0))
