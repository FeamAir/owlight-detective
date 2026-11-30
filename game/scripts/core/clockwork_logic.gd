class_name ClockworkLogic
extends RefCounted
## PZ-HALL-01 (T04, 2 stages) «Сердце часов» (slice-02-spec 5.10; values PZ-HALL-01).
##   Stage 1 (pz.hall01.stage1): the bob on its mark (bob_target of bob_marks, counted from the bottom), the wheel
##     (wheels — spokes; wheel_target), the anchor (anchors; anchor_target {id, dir}; a tap turns it), on hard the
##     spring (springs; spring_target). The lever «Пустить» checks: a wrong anchor / wheel / spring — the clock does not
##     go (rule anchor), the bob off its mark — ticks and stops (rule bob).
##   Stage 2: wind both holes (wind_holes) first, then swing the pendulum and set the minute hand (the owl) on 12, in
##     any order. Swinging with one hole wound — goes but does not strike (one_hole); with none — does not go (anchor);
##     the hour hand on 12 — does not strike (hour_hand). Solved: 5 strikes, the windows 10–12 open.
## Progress {stage, bob, wheel, anchor, dir, spring, wound: [holes], pushed, minute12}. Pure logic.


static func new_progress(_v: Dictionary) -> Dictionary:
	return {"stage": 1, "part": 0, "bob": 0, "wheel": null, "anchor": null, "dir": "up", "spring": null, "fork": null,
		"wound": [], "pushed": false, "minute12": false, "seq": []}


# ------------------------------------------------------------ v2.0 5.10: stages by level
## values stages: easy / normal [mechanism, voice]; hard [suspension, going, voice]. pr.stage stays 1 (parts) → 2
## (voice) → 3 (solved); pr.part — the index of the parts stage (hard: 0 «Подвес», 1 «Ход»).

static func stages(v: Dictionary) -> Array:
	return Array(v.get("stages", ["mechanism", "voice"]))


static func part_stages(v: Dictionary) -> Array:
	return stages(v).filter(func(s: String) -> bool: return s != "voice")


static func part_stage(v: Dictionary, pr: Dictionary) -> String:
	var ps := part_stages(v)
	return str(ps[mini(int(pr.get("part", 0)), ps.size() - 1)]) if not ps.is_empty() else "mechanism"


## The slots of the current parts stage (values stage_slots); bob / wheel / anchor / fork / spring.
static func slots(v: Dictionary, pr: Dictionary) -> Array:
	var all: Dictionary = v.get("stage_slots", {})
	var st := part_stage(v, pr)
	if all.has(st):
		return Array(all[st])
	return ["bob", "wheel", "anchor", "fork", "spring"]


## The number of the stage now (1-based) and the total, for the brass dots.
static func stage_no(v: Dictionary, pr: Dictionary) -> int:
	if int(pr["stage"]) >= 2:
		return stages(v).size() if int(pr["stage"]) >= 3 else stages(v).size()
	return int(pr.get("part", 0)) + 1


## Hard «Голос»: the strict order of the back of Midnight's note (start_hard).
static func voice_strict(v: Dictionary) -> bool:
	return (v.has("voice_answer_hard") or v.has("start_hard")) and stages(v).has("suspension")


## The action name of winding a hole on hard (values voice_actions_hard: wind_hole_4 / wind_hole_8).
static func wind_action(v: Dictionary, hole: int) -> String:
	if v.has("voice_answer_hard"):
		return "wind_hole_%d" % hole
	var hs := holes(v)
	return "wind_going" if hs.size() > 0 and hole == int(hs[0]) else "wind_strike"


static func needs_wheel(v: Dictionary) -> bool:
	return v.get("wheel_target") != null


## v2.0 5.10: the fork (pin / no pin) on normal and hard.
static func needs_fork(v: Dictionary) -> bool:
	return v.get("fork_target") != null


## The spokes of a wheel ID (spokes5_straight → 5).
static func spokes(id: String) -> int:
	var digits := ""
	for ch in id:
		if ch >= "0" and ch <= "9":
			digits += ch
	return int(digits) if digits != "" else 5


static func needs_spring(v: Dictionary) -> bool:
	return v.get("spring_target") != null


## The lever «Пустить»: checks the slots of the current parts stage. {ok, rule, next}: ok → the next parts stage
## (hard: «Подвес» → «Ход») or the voice (pr.stage 2).
static func start(v: Dictionary, pr: Dictionary) -> Dictionary:
	var sl := slots(v, pr)
	var at: Dictionary = v.get("anchor_target", {})
	if sl.has("anchor") and (str(pr.get("anchor", "")) != str(at.get("id", "")) or str(pr.get("dir", "")) != str(at.get("dir", "down"))):
		return {"ok": false, "rule": "anchor"}
	if sl.has("wheel") and needs_wheel(v) and (pr.get("wheel") == null or str(pr["wheel"]) != str(v["wheel_target"])):
		return {"ok": false, "rule": "anchor"}
	if sl.has("fork") and needs_fork(v) and str(pr.get("fork", "")) != str(v["fork_target"]):
		return {"ok": false, "rule": "anchor"}
	if sl.has("spring") and needs_spring(v) and str(pr.get("spring", "")) != str(v["spring_target"]):
		return {"ok": false, "rule": "anchor"}
	if sl.has("bob") and int(pr.get("bob", 0)) != int(v.get("bob_target", 0)):
		return {"ok": false, "rule": "bob"}
	if int(pr.get("part", 0)) + 1 < part_stages(v).size():
		pr["part"] = int(pr.get("part", 0)) + 1
		return {"ok": true, "rule": "", "next": "parts"}
	pr["stage"] = 2
	return {"ok": true, "rule": "", "next": "voice"}


## Hard «Голос»: an action of the strict sequence (wind_strike, wind_going, release_strike_stop, minute_to_12).
## {ok, rule, done}: checked when the minute hand goes to 12; wrong → the sequence starts over.
static func voice_action(v: Dictionary, pr: Dictionary, action: String) -> Dictionary:
	if int(pr["stage"]) != 2:
		return {"ok": false, "rule": "", "done": false}
	if not Array(pr.get("seq", [])).has(action):
		pr["seq"].append(action)
	if action != "minute_to_12":
		return {"ok": true, "rule": "", "done": false}
	# v2.0.1: the order from the note's back, the holes from the passport (voice_answer_hard: wind_hole_8 …)
	var want: Array = Array(v.get("voice_answer_hard", v.get("start_hard", [])))
	var got: Array = Array(pr["seq"])
	if got == want:
		pr["stage"] = 3
		return {"ok": true, "rule": "", "done": true}
	var rule := "hour_hand"
	if not got.has("release_strike_stop"):
		rule = "strike_stop"
	elif got.filter(func(a: String) -> bool: return a.begins_with("wind")).size() < 2:
		rule = "one_hole"
	pr["seq"] = []
	return {"ok": false, "rule": rule, "done": false}


static func holes(v: Dictionary) -> Array:
	var out: Array = []
	for h in v.get("wind_holes", [4, 8]):
		out.append(int(h))
	return out


static func wind(v: Dictionary, pr: Dictionary, hole: int) -> void:
	if int(pr["stage"]) == 2 and holes(v).has(hole) and not pr["wound"].has(hole):
		pr["wound"].append(hole)


static func both_wound(v: Dictionary, pr: Dictionary) -> bool:
	return Array(pr["wound"]).size() >= holes(v).size()


## Swing the pendulum: {ok, rule, done}.
static func push(v: Dictionary, pr: Dictionary) -> Dictionary:
	if int(pr["stage"]) != 2:
		return {"ok": false, "rule": "", "done": false}
	var n: int = Array(pr["wound"]).size()
	if n == 0:
		return {"ok": false, "rule": "anchor", "done": false}
	if not both_wound(v, pr):
		return {"ok": false, "rule": "one_hole", "done": false}
	pr["pushed"] = true
	return {"ok": true, "rule": "", "done": _check_done(pr)}


## A hand dragged to 12: {ok, rule, done}. The hour hand — hour_hand.
static func set_hand(v: Dictionary, pr: Dictionary, hand: String) -> Dictionary:
	if int(pr["stage"]) != 2:
		return {"ok": false, "rule": "", "done": false}
	if hand != "minute":
		return {"ok": false, "rule": "hour_hand", "done": false}
	pr["minute12"] = true
	return {"ok": true, "rule": "", "done": _check_done(pr)}


static func _check_done(pr: Dictionary) -> bool:
	if bool(pr["pushed"]) and bool(pr["minute12"]):
		pr["stage"] = 3
		return true
	return false


static func solved(pr: Dictionary) -> bool:
	return int(pr.get("stage", 1)) >= 3


## Time on the dial: stopped_at before, shown_after_start after the start (never 05:20, 17:20, 09:40 — spec 9 п. 12).
static func dial_time(v: Dictionary, pr: Dictionary) -> String:
	return str(v.get("shown_after_start", "04:00")) if solved(pr) else str(v.get("stopped_at", "03:50"))


static func strikes(v: Dictionary) -> int:
	return Array(v.get("melody", [])).size()
