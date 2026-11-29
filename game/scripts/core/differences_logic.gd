class_name DifferencesLogic
extends RefCounted
## PZ-LIV-03 (T09, bonus) «Две фотографии мастерской» (slice-02-spec 5.5; values PZ-LIV-03; places of the
## differences on the photo — puzzles/layouts.yaml PZ-LIV-03, shares of the photo). A tap on either photo at a
## difference rings it in ink on both and says its line; the main one (key: worker) solves the puzzle — the others are
## optional, the screen stays open. A miss — FB-LIV03-E1; 3 misses within 10 s → a 2 s pause and pz.liv03.slow.
## Pure logic.


static func new_progress() -> Dictionary:
	return {"found": [], "misses": [], "paused_until": -1.0}


static func diffs(v: Dictionary) -> Array:
	return v.get("diffs", [])


## Where the difference is: {x, y, r} (shares of the photo) from the layout; {} if unknown.
static func zone(layout: Dictionary, id: String) -> Dictionary:
	return layout.get("diffs", {}).get(id, {})


## A tap at `p` (shares of the photo) at time `t` (s): {kind: found / again / miss / paused, id, solved, slow}.
static func tap(v: Dictionary, layout: Dictionary, pr: Dictionary, p: Vector2, t: float) -> Dictionary:
	if t < float(pr["paused_until"]):
		return {"kind": "paused", "id": "", "solved": false, "slow": true}
	for id in diffs(v):
		var z := zone(layout, str(id))
		if z.is_empty():
			continue
		if p.distance_to(Vector2(float(z["x"]), float(z["y"]))) <= float(z["r"]):
			if pr["found"].has(id):
				return {"kind": "again", "id": id, "solved": false, "slow": false}
			pr["found"].append(id)
			return {"kind": "found", "id": id, "solved": id == str(v.get("key", "worker")), "slow": false}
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


static func is_solved(v: Dictionary, pr: Dictionary) -> bool:
	return Array(pr["found"]).has(str(v.get("key", "worker")))
