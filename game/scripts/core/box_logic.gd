class_name BoxLogic
extends RefCounted
## PZ-LIV-02 (T21: T11 → T01 → T16) «Шкатулка» (slice-02-spec v2.0 5.4; values PZ-LIV-02).
##   Stage 1: slide the panels in ascending order of their dots (s1_dots), each in the direction of the inlaid arrow
##            (s1_dirs). Easy — every slide is checked (s1_check_at: each); normal / hard — after the last panel
##            (end). Wrong → the panels snap back (the screen adds the pause, lock_delay_s).
##   Stage 2: wheels 0–9; the arrow engraved on the lid over each wheel → the wall → the sign under it → its number
##            (signs.yaml). Two arrows may look at one wall (a repeated digit). Checked by «Открыть» (the lid catch);
##            wrong → the wheels back to 0 (normal / hard) and the pause.
##   Stage 3: the flowers on the base (s3_grid n×n, cells rRcC) as the fingers on the album photo (s3_photo), which
##            shows the box turned s3_rotation°. A pair is pressed at once (s3_pair). Wrong → the base locks, the box
##            turns lid up — the stage starts again from the flip (+ the pause); after s3_hint_after wrong pairs on
##            easy / normal the screen says DLG-LIV-016.
## Progress {stage: 1…4, s1: [[wall, dir]…], wheels: [digits], s3_wrong: n, flipped: bool} is saved per stage.

static func new_progress(v: Dictionary) -> Dictionary:
	var wheels: Array = []
	for i in Array(v.get("s2_arrows", [])).size():
		wheels.append(0)
	return {"stage": 1, "s1": [], "wheels": wheels, "s3_wrong": 0, "flipped": false}


# ------------------------------------------------------------ stage 1

static func s1_order(v: Dictionary) -> Array:
	var dots: Dictionary = v.get("s1_dots", {})
	var walls: Array = dots.keys()
	walls.sort_custom(func(a: String, b: String) -> bool: return int(dots[a]) < int(dots[b]))
	return walls


static func s1_each(v: Dictionary) -> bool:
	return str(v.get("s1_check_at", "end")) == "each"


static func slid(pr: Dictionary, wall: String) -> bool:
	for e in pr["s1"]:
		if str(e[0]) == wall:
			return true
	return false


## A swipe along a panel in a direction: {ok, done, checked, rule}. Easy: checked at once; normal / hard: the panel
## moves either way, the whole order is checked when the last one moved. Wrong → s1 cleared, rule s1_order / s1_dir.
static func slide(v: Dictionary, pr: Dictionary, wall: String, dir: String) -> Dictionary:
	if slid(pr, wall) or not v.get("s1_dots", {}).has(wall):
		return {"ok": true, "done": false, "checked": false, "rule": ""}
	var order := s1_order(v)
	var i: int = pr["s1"].size()
	if s1_each(v):
		if order[i] != wall:
			pr["s1"] = []
			return {"ok": false, "done": false, "checked": true, "rule": "s1_order"}
		if str(v.get("s1_dirs", {}).get(wall, dir)) != dir:
			pr["s1"] = []
			return {"ok": false, "done": false, "checked": true, "rule": "s1_dir"}
	pr["s1"].append([wall, dir])
	if pr["s1"].size() < order.size():
		return {"ok": true, "done": false, "checked": false, "rule": ""}
	var rule := s1_rule(v, pr["s1"])
	if rule != "":
		pr["s1"] = []
		return {"ok": false, "done": false, "checked": true, "rule": rule}
	pr["stage"] = 2
	return {"ok": true, "done": true, "checked": true, "rule": ""}


## "" when the slides are right: order by the dots, each in its arrow's direction.
static func s1_rule(v: Dictionary, slides: Array) -> String:
	var order := s1_order(v)
	for i in order.size():
		if i >= slides.size() or str(slides[i][0]) != str(order[i]):
			return "s1_order"
	for e in slides:
		if str(v.get("s1_dirs", {}).get(str(e[0]), "")) != str(e[1]):
			return "s1_dir"
	return ""


# ------------------------------------------------------------ stage 2

static func code(v: Dictionary, data: GameData) -> String:
	var signs: Dictionary = v.get("s2_signs", {})
	var s := ""
	for a in v.get("s2_arrows", []):
		s += str(int(data.sign_def(str(signs.get(a, ""))).get("number", 0)))
	return s


## Codes a player may set by mistake (spec v2.0 5.4): the order of stage 1 and the dots of the walls under the arrows.
static func decoy_codes(v: Dictionary, data: GameData) -> Dictionary:
	var signs: Dictionary = v.get("s2_signs", {})
	var n: int = Array(v.get("s2_arrows", [])).size()
	var shift := ""
	for w in s1_order(v):
		if signs.has(w):
			shift += str(int(data.sign_def(str(signs.get(w, ""))).get("number", 0)))
	var dots := ""
	for a in v.get("s2_arrows", []):
		dots += str(int(v.get("s1_dots", {}).get(a, 0)))
	return {"shift": shift.substr(0, n), "dots": dots}


static func wheels_code(pr: Dictionary) -> String:
	var s := ""
	for d in pr["wheels"]:
		s += str(int(d))
	return s


## A click of a wheel (no check: the lid catch checks).
static func turn_wheel(pr: Dictionary, i: int, step: int) -> void:
	pr["wheels"][i] = posmod(int(pr["wheels"][i]) + step, 10)


## «Открыть»: {ok, rule}. Right → stage 3; wrong → the rule (the screen puts the wheels back and pauses).
static func try_code(v: Dictionary, pr: Dictionary, data: GameData) -> Dictionary:
	var c := wheels_code(pr)
	if c == code(v, data):
		pr["stage"] = 3
		return {"ok": true, "rule": ""}
	return {"ok": false, "rule": classify_code(v, c, data)}


static func zero_wheels(pr: Dictionary) -> void:
	for i in pr["wheels"].size():
		pr["wheels"][i] = 0


## s2_order — the stage-1 order; s2_dots — the dots under the arrows; other.
static func classify_code(v: Dictionary, c: String, data: GameData) -> String:
	var dc := decoy_codes(v, data)
	if c == dc["shift"]:
		return "s2_order"
	if c == dc["dots"]:
		return "s2_dots"
	return "other"


# ------------------------------------------------------------ stage 3

static func grid(v: Dictionary) -> Vector2i:
	var g: Array = v.get("s3_grid", [3, 3])
	return Vector2i(int(g[0]), int(g[1]))


static func cell(r: int, c: int) -> String:
	return "r%dc%d" % [r, c]


static func parse_cell(name: String) -> Vector2i:
	var i := name.find("c")
	return Vector2i(int(name.substr(1, i - 1)), int(name.substr(i + 1)))


## A photo cell → the flower Clara presses when the photo shows the box turned `rotation`° (spec v2.0-H.3 п. 5:
## 180° → (n+1−r, n+1−c); 90° → (n+1−c, r); 270° → (c, n+1−r)).
static func rot_cell(name: String, rotation: int, n: int) -> String:
	var p := parse_cell(name)
	var r := p.x
	var c := p.y
	for k in posmod(rotation / 90, 4):
		var nr := n + 1 - c
		c = r
		r = nr
	return cell(r, c)


static func s3_target(v: Dictionary) -> Array:
	var t: Array = Array(v.get("s3_target", [])).duplicate()
	t.sort()
	return t


static func needs_pair(v: Dictionary) -> bool:
	return bool(v.get("s3_pair", false))


## The base faces Clara (after the flip on stage 3).
static func flip(pr: Dictionary) -> void:
	pr["flipped"] = true


## Press flowers at once (a pair while the first is held; easy — one): {ok, rule, hint}. Wrong → the base locks and
## the box turns lid up (flipped false), s3_wrong grows; hint true from the s3_hint_after-th wrong pair (easy, normal).
static func press(v: Dictionary, pr: Dictionary, cells: Array) -> Dictionary:
	var got: Array = cells.duplicate()
	got.sort()
	if got == s3_target(v):
		pr["stage"] = 4
		return {"ok": true, "rule": "", "hint": false}
	pr["flipped"] = false
	pr["s3_wrong"] = int(pr.get("s3_wrong", 0)) + 1
	var after: Variant = v.get("s3_hint_after")
	var hint := after != null and int(pr["s3_wrong"]) >= int(after)
	return {"ok": false, "rule": classify_s3(v, got), "hint": hint}


static func classify_s3(v: Dictionary, got: Array) -> String:
	var n := grid(v).x
	var rot := int(v.get("s3_rotation", 0))
	var unrot: Array = []
	for c in Array(v.get("s3_photo", {}).values()):
		unrot.append(str(c))
	unrot.sort()
	if rot % 360 != 0 and got == unrot:
		return "s3_unrotated"
	var mh: Array = []
	var mv: Array = []
	for c in s3_target(v):
		var p := parse_cell(str(c))
		mh.append(cell(p.x, n + 1 - p.y))
		mv.append(cell(n + 1 - p.x, p.y))
	mh.sort()
	mv.sort()
	if got == mh or got == mv:
		return "s3_mirror"
	return "other"


static func solved(pr: Dictionary) -> bool:
	return int(pr.get("stage", 1)) >= 4
