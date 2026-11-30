class_name AntiBrute
extends RefCounted
## Against brute force (slice-02-spec v2.0-C.2, slice-01-spec 16; both zones). Pure logic on GameState.anti:
##   • «уверенность Клары» on the deduction screens (feedback_mode: confidence): easy — no price; normal 5, hard 3
##     (values GAME-RULES.all.confidence); −1 per wrong check; at zero the current stage resets, FB-CONF-RESET
##     (FB-CONF-RESET-2 from the second time on), the scale is full again; what was found is never lost;
##   • mechanisms: after a wrong check a pause in the world (GAME-RULES.lock_delay_s 3 → 6 → 10 s in a row), the streak
##     is cleared by a right action; inputs go back to the start on normal / hard (wrong_resets_input).
## «Сбросить» (C.5) changes none of this: it neither lifts the pause nor refills the confidence.


static func rules(data: GameData) -> Dictionary:
	return data.values("GAME-RULES", "normal")


static func uses_confidence(node: Dictionary, level: String) -> bool:
	return str(node.get("feedback_mode", {}).get(level, "")) == "confidence"


## The full scale on a level (0 — no price, easy).
static func conf_max(data: GameData, level: String) -> int:
	var c: Variant = rules(data).get("confidence", {}).get(level)
	return int(c) if c != null else 0


static func _entry(st: GameState, pz: String) -> Dictionary:
	if not st.anti.has(pz):
		st.anti[pz] = {"conf": conf_max(st.data, st.difficulty), "resets": 0, "streak": 0}
	return st.anti[pz]


static func confidence(st: GameState, pz: String) -> int:
	return int(_entry(st, pz)["conf"])


## −1 for a wrong check. Returns {reset: bool, line: FB-CONF-RESET / -2 or ""}. At zero the scale is full again and
## the caller resets the current stage.
static func spend(st: GameState, pz: String) -> Dictionary:
	var mx := conf_max(st.data, st.difficulty)
	if mx <= 0:
		return {"reset": false, "line": ""}
	var e := _entry(st, pz)
	e["conf"] = int(e["conf"]) - 1
	if int(e["conf"]) > 0:
		return {"reset": false, "line": ""}
	e["resets"] = int(e["resets"]) + 1
	e["conf"] = mx
	return {"reset": true, "line": "FB-CONF-RESET" if int(e["resets"]) == 1 else "FB-CONF-RESET-2"}


## A mechanism was set wrong: the pause in seconds (3 → 6 → 10, then 10) and the streak grows.
static func lock_delay(st: GameState, pz: String) -> float:
	var steps: Array = rules(st.data).get("lock_delay_s", [3, 6, 10])
	var e := _entry(st, pz)
	var i := mini(int(e["streak"]), steps.size() - 1)
	e["streak"] = int(e["streak"]) + 1
	return float(steps[i]) if steps.size() > 0 else 0.0


## A right action clears the streak of pauses.
static func right_action(st: GameState, pz: String) -> void:
	_entry(st, pz)["streak"] = 0


## Inputs go back to the start after a wrong check (normal, hard).
static func wrong_resets_input(data: GameData, level: String) -> bool:
	return bool(rules(data).get("wrong_resets_input", {}).get(level, false))


static func undo_seconds(data: GameData) -> float:
	return float(rules(data).get("reset_undo_s", 4))


## The puzzle is solved: forget its scale (a replay is not a thing, but keep the save small).
static func clear(st: GameState, pz: String) -> void:
	st.anti.erase(pz)
