class_name BoxLogic
extends RefCounted
## PZ-LIV-02 (T21: T11 → T01 → T16) «Шкатулка с секретным дном» (slice-02-spec 5.4; values PZ-LIV-02).
##   Stage 1: slide the sides in ascending order of their mother-of-pearl dots (s1_dots); a wrong side → all back.
##   Stage 2: wheels 0–9; the arrow over each wheel → the side it points at → the sign under that side → its number
##            (signs.yaml). Checked on the click of the last wheel.
##   Stage 3: press the rosettes of the base as on the album photo (s3_photo), which shows the box turned s3_rotation°
##            clockwise; order does not matter, a wrong pair resets.
## Progress {stage: 1…4, s1: [walls], wheels: [digits], s3: [cells]} is saved per stage. Pure logic.

const GRID23 := [["t_left", "t_mid", "t_right"], ["b_left", "b_mid", "b_right"]]
const WALL_CW := ["front", "right", "back", "left"]


static func new_progress(v: Dictionary) -> Dictionary:
	var wheels: Array = []
	for i in Array(v.get("s2_arrows", [])).size():
		wheels.append(0)
	return {"stage": 1, "s1": [], "wheels": wheels, "s3": []}


# ------------------------------------------------------------ stage 1

static func s1_order(v: Dictionary) -> Array:
	var dots: Dictionary = v.get("s1_dots", {})
	var walls: Array = dots.keys()
	walls.sort_custom(func(a: String, b: String) -> bool: return int(dots[a]) < int(dots[b]))
	return walls


## A swipe along a side: {ok, done, rule}. Wrong → the slid sides return (progress s1 cleared), rule s1_order.
static func slide(v: Dictionary, pr: Dictionary, wall: String) -> Dictionary:
	var order := s1_order(v)
	var i: int = pr["s1"].size()
	if pr["s1"].has(wall):
		return {"ok": true, "done": false, "rule": ""}
	if i < order.size() and order[i] == wall:
		pr["s1"].append(wall)
		var done: bool = pr["s1"].size() == order.size()
		if done:
			pr["stage"] = 2
		return {"ok": true, "done": done, "rule": ""}
	pr["s1"] = []
	return {"ok": false, "done": false, "rule": "s1_order"}


# ------------------------------------------------------------ stage 2

static func code(v: Dictionary, data: GameData) -> String:
	var signs: Dictionary = v.get("s2_signs", {})
	var s := ""
	for a in v.get("s2_arrows", []):
		s += str(int(data.sign_def(str(signs.get(a, ""))).get("number", 0)))
	return s


## Codes a player may set by mistake: the order of stage 1, round the walls from any wall either way, the dots.
static func decoy_codes(v: Dictionary, data: GameData) -> Dictionary:
	var signs: Dictionary = v.get("s2_signs", {})
	var n: int = Array(v.get("s2_arrows", [])).size()
	var num := func(w: String) -> String: return str(int(data.sign_def(str(signs.get(w, ""))).get("number", 0)))
	var shift := ""
	for w in s1_order(v):
		if signs.has(w):
			shift += num.call(w)
	var walls: Array = []
	for w in WALL_CW:
		if signs.has(w):
			walls.append(w)
	var dots := ""
	for a in v.get("s2_arrows", []):
		dots += str(int(v.get("s1_dots", {}).get(a, 0)))
	var out := {"shift": shift.substr(0, n), "dots": dots}
	# spec 11.4: a walk round the walls from every wall, clockwise and counter-clockwise
	for i in walls.size():
		var cw := ""
		var ccw := ""
		for k in walls.size():
			cw += num.call(walls[(i + k) % walls.size()])
			ccw += num.call(walls[posmod(i - k, walls.size())])
		out["circle_cw_" + str(walls[i])] = cw.substr(0, n)
		out["circle_ccw_" + str(walls[i])] = ccw.substr(0, n)
	return out


static func wheels_code(pr: Dictionary) -> String:
	var s := ""
	for d in pr["wheels"]:
		s += str(int(d))
	return s


## A click of a wheel: {checked, ok, rule}. The code is checked when the last wheel clicks.
static func turn_wheel(v: Dictionary, pr: Dictionary, i: int, step: int, data: GameData) -> Dictionary:
	pr["wheels"][i] = posmod(int(pr["wheels"][i]) + step, 10)
	if i != pr["wheels"].size() - 1:
		return {"checked": false, "ok": false, "rule": ""}
	var c := wheels_code(pr)
	if c == code(v, data):
		pr["stage"] = 3
		return {"checked": true, "ok": true, "rule": ""}
	return {"checked": true, "ok": false, "rule": classify_code(v, c, data)}


## s2_order_or_circle — the stage-1 order or a walk round the walls; s2_dots — the dots under the arrows; other.
static func classify_code(v: Dictionary, c: String, data: GameData) -> String:
	var dc := decoy_codes(v, data)
	if c == dc["shift"]:
		return "s2_order_or_circle"
	for k in dc:
		if str(k).begins_with("circle") and c == dc[k]:
			return "s2_order_or_circle"
	if c == dc["dots"]:
		return "s2_dots"
	return "other"


# ------------------------------------------------------------ stage 3

## (row, col, rows, cols) of a photo cell: t_/b_ — 2×3; rNcM — the photo standing upright, 3×2.
static func photo_cell(name: String) -> Array:
	if name.begins_with("r") and name.length() == 4:
		return [int(name.substr(1, 1)) - 1, int(name.substr(3, 1)) - 1, 3, 2]
	for r in 2:
		var c: int = GRID23[r].find(name)
		if c >= 0:
			return [r, c, 2, 3]
	return [0, 0, 2, 3]


## The rosette a photo cell points at: the photo shows the box turned `rotation`° clockwise, so its picture is turned
## back (counter-clockwise) onto the base. Cells of the base: t_left…b_right.
static func photo_to_base(name: String, rotation: int) -> String:
	var p := photo_cell(name)
	var r: int = p[0]
	var c: int = p[1]
	var rows: int = p[2]
	var cols: int = p[3]
	for k in posmod(rotation / 90, 4):
		var nr := cols - 1 - c
		var nc := r
		var t := rows
		rows = cols
		cols = t
		r = nr
		c = nc
	if rows == 2 and cols == 3:
		return GRID23[r][c]
	return "r%dc%d" % [r + 1, c + 1]


static func s3_target(v: Dictionary) -> Array:
	var t: Array = Array(v.get("s3_target", [])).duplicate()
	t.sort()
	return t


## Press a rosette: {done, ok, rule}. When as many are pressed as the answer has, the set is checked; wrong → reset.
## Rules: s3_unrotated — read the photo without turning it; s3_mirror — a mirror image; other.
static func press(v: Dictionary, pr: Dictionary, rosette: String) -> Dictionary:
	if pr["s3"].has(rosette):
		return {"done": false, "ok": false, "rule": ""}
	pr["s3"].append(rosette)
	var target := s3_target(v)
	if pr["s3"].size() < target.size():
		return {"done": false, "ok": false, "rule": ""}
	var got: Array = Array(pr["s3"]).duplicate()
	got.sort()
	pr["s3"] = []
	if got == target:
		pr["stage"] = 4
		return {"done": true, "ok": true, "rule": ""}
	return {"done": true, "ok": false, "rule": classify_s3(v, got)}


static func classify_s3(v: Dictionary, got: Array) -> String:
	var photo: Dictionary = v.get("s3_photo", {})
	var unrot: Array = []
	for c in photo.values():
		unrot.append(str(c))
	unrot.sort()
	if int(v.get("s3_rotation", 0)) % 360 != 0 and got == unrot:
		return "s3_unrotated"
	var mh: Array = []
	var mv: Array = []
	for c in s3_target(v):
		mh.append(str(c).replace("left", "@").replace("right", "left").replace("@", "right"))
		mv.append(str(c).replace("t_", "@").replace("b_", "t_").replace("@", "b_"))
	mh.sort()
	mv.sort()
	if got == mh or got == mv:
		return "s3_mirror"
	return "other"


static func solved(pr: Dictionary) -> bool:
	return int(pr.get("stage", 1)) >= 4
