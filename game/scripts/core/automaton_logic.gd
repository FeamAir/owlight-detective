class_name AutomatonLogic
extends RefCounted
## PZ-STUDY-02 (T11) «Пробуждение «Полночи»» (slice-02-spec 5.8; values PZ-STUDY-02): the parts of the owl wake in the
## order of Tarn's sketch (sequence). A right step stays and the sketch gets a pencil tick; a wrong one — the spring
## runs down, the parts roll back, the ticks are erased (rule step; FB-STUDY02-E1 «…на шаге {step}» on easy).
## Sketch: numbers that are visible (visible), drawings and the margin (rules «a<b», «claws=6»), on hard a crossed
## out false rule. Pure logic.

const PARTS := ["wind", "ears", "eyes", "wings", "tail", "claws", "beak"]


static func parts(v: Dictionary) -> Array:
	var out: Array = []
	for p in PARTS:
		if Array(v.get("sequence", [])).has(p):
			out.append(p)
	return out


## Tap on a part: {ok, done, rule, step}. step — 1-based number of the step that went wrong.
static func tap(v: Dictionary, done_steps: Array, part: String) -> Dictionary:
	var seq: Array = v.get("sequence", [])
	var i := done_steps.size()
	if done_steps.has(part):
		return {"ok": true, "done": false, "rule": "", "step": i}
	if i < seq.size() and seq[i] == part:
		done_steps.append(part)
		return {"ok": true, "done": done_steps.size() == seq.size(), "rule": "", "step": i + 1}
	done_steps.clear()
	return {"ok": false, "done": false, "rule": "step", "step": i + 1}


## Does an order agree with the sketch (visible numbers and the drawn rules)? — the uniqueness check of data_build.
static func fits_sketch(v: Dictionary, order: Array) -> bool:
	var seq: Array = v.get("sequence", [])
	for pos in v.get("visible", []):
		if order[int(pos) - 1] != seq[int(pos) - 1]:
			return false
	for r in v.get("rules", []):
		if not rule_holds(str(r), order):
			return false
	return true


static func rule_holds(rule: String, order: Array) -> bool:
	if rule.contains("<"):
		var ab := rule.split("<")
		return order.find(ab[0]) < order.find(ab[1])
	var kn := rule.split("=")
	return order.find(kn[0]) == int(kn[1]) - 1


# ------------------------------------------------------------ v2.0 5.8: normal / hard check at the beak

## Easy checks every step (check_at each_step); normal / hard — the owl takes every action, the beak checks.
static func check_each(v: Dictionary, level: String) -> bool:
	return str(v.get("check_at", {}).get(level, "end")).begins_with("each")


## Normal / hard: a part is moved (no answer yet). The beak is not a part to set — it checks.
static func place(done_steps: Array, part: String) -> void:
	if part != "beak" and not done_steps.has(part):
		done_steps.append(part)


## Normal / hard: the beak pressed — {ok, rule}. Wrong → everything rolls back (done_steps cleared).
static func press_beak(v: Dictionary, done_steps: Array) -> Dictionary:
	var seq: Array = v.get("sequence", [])
	var got := done_steps.duplicate()
	got.append("beak")
	if got == seq:
		done_steps.append("beak")
		return {"ok": true, "rule": ""}
	done_steps.clear()
	return {"ok": false, "rule": "step"}
