class_name Zone9Puzzles
extends RefCounted
## Checks of the zone-9 puzzles (slice-09-spec v0.2, 6.1–6.7) on values; the same rules as the solvers of
## tools/zone9_data.py (data_build proves the answers unique and derivable). Every check returns
## {ok: bool, rule: String, params: {}} — rule is the feedback rule of the node (progression.yaml feedback_rules.when):
##   wrong_cube (NURS-01; params.wrong — the cubes), wrong_mark (NURS-02; params.wrong — the marks), stopped (NURS-03;
##   params.at — where the engine stopped), drawers / lighter / heavier / scale_diff / lock (BOUD-01 by stage),
##   wrong_pose (BOUD-02), wrong_rows (BOUD-03; params row / n / m). CASE-04 is the board of zone 4. Pure functions —
##   tests/test_zone9.gd.

const WALLS := ["N", "E", "S", "W"]
const FACINGS := ["front", "right", "back", "left"]
const ARMS := ["down", "side", "up"]
const STOPS := ["end", "loop", "derail"]


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


static func _ints(a: Variant) -> Array:
	return Zone8Puzzles._ints(a)


static func _strs(a: Variant) -> Array:
	return Zone8Puzzles._strs(a)


# ------------------------------------------------------------ NURS-01 (6.1): the cubes on the chest

## The sign on top of every cube for the faces `tops` (index into the cube's ring, 0 — at the start).
static func nurs01_signs(v: Dictionary, tops: Array) -> Array:
	var out: Array = []
	var cubes: Array = v.get("cubes", [])
	for i in cubes.size():
		var faces: Array = cubes[i]
		out.append(str(faces[posmod(int(tops[i]) if i < tops.size() else 0, faces.size())]))
	return out


## A turn of cube i (0-based) by `step` faces: a coupling [i+1, i+2] (1 = left) takes the right one along.
static func nurs01_turn(v: Dictionary, tops: Array, i: int, step: int) -> Array:
	var out: Array = tops.duplicate()
	out[i] = posmod(int(out[i]) + step, 4)
	for l in v.get("links", []):
		if int(l[0]) == i + 1 and int(l[1]) - 1 < out.size():
			var j := int(l[1]) - 1
			out[j] = posmod(int(out[j]) + step, 4)
	return out


static func nurs01_check(v: Dictionary, tops: Array) -> Dictionary:
	var got := nurs01_signs(v, tops)
	var ans := _strs(v.get("answer", []))
	var wrong: Array = []
	for i in ans.size():
		if i >= got.size() or got[i] != ans[i]:
			wrong.append(i)
	return _ok() if wrong.is_empty() else _bad("wrong_cube", {"wrong": wrong})


## The faces (indices) that put the answer on top.
static func nurs01_solution(v: Dictionary) -> Array:
	var out: Array = []
	var cubes: Array = v.get("cubes", [])
	var ans := _strs(v.get("answer", []))
	for i in cubes.size():
		out.append(_strs(cubes[i]).find(ans[i]))
	return out


# ------------------------------------------------------------ NURS-02 (6.2): the doll's house

static func nurs02_check(v: Dictionary, marks: Array) -> Dictionary:
	var ans: Array = []
	for a in v.get("answer", []):
		ans.append("%s:%s" % [a[0], a[1]])
	var wrong: Array = []
	var have: Array = []
	for m in marks:
		var k := "%s:%s" % [m[0], m[1]]
		have.append(k)
		if not ans.has(k):
			wrong.append(k)
	if wrong.is_empty() and have.size() == ans.size():
		return _ok()
	return _bad("wrong_mark", {"wrong": wrong})


static func nurs02_solution(v: Dictionary) -> Array:
	var out: Array = []
	for a in v.get("answer", []):
		out.append([str(a[0]), str(a[1])])
	return out


# ------------------------------------------------------------ NURS-03 (6.3): the clockwork train

## A rail stands in a gap only when its kind is the gap's (the hump `r` nowhere).
static func nurs03_fits(gap_kind: String, rail: String) -> bool:
	return rail != "r" and rail == gap_kind


## The controls of the layout: the levers, then the switches no lever moves.
static func nurs03_controls(v: Dictionary) -> Array:
	var levers: Dictionary = v.get("levers", {})
	var coupled: Array = []
	for lv in levers:
		coupled.append_array(_strs(levers[lv]))
	var out: Array = []
	for lv in levers:
		out.append(str(lv))
	var lay: Dictionary = v.get("layout", {})
	for n in lay:
		if typeof(lay[n]) == TYPE_DICTIONARY and not coupled.has(str(n)):
			out.append(str(n))
	return out


## Where the engine stops: "tunnel", "end", "loop", "derail" or "G<n>" (a gap without its rail).
static func nurs03_run(v: Dictionary, rails: Array, ctl: Dictionary) -> String:
	var lay: Dictionary = v.get("layout", {})
	var pos := {}
	var levers: Dictionary = v.get("levers", {})
	for lv in levers:
		for s in levers[lv]:
			pos[str(s)] = str(ctl.get(str(lv), "left"))
	for c in ctl:
		if not levers.has(c):
			pos[str(c)] = str(ctl[c])
	var gaps := _strs(v.get("gaps", []))
	var node: Variant = lay.get("depot")
	var seen: Array = []
	while node != null:
		var n := str(node)
		if n == "tunnel" or STOPS.has(n):
			return n
		if seen.has(n):
			return "loop"
		seen.append(n)
		if n.begins_with("G"):
			var gi := int(n.substr(1)) - 1
			if gi >= 0 and gi < gaps.size() and (gi >= rails.size() or not nurs03_fits(gaps[gi], str(rails[gi]))):
				return n
		var nxt: Variant = lay.get(n)
		if typeof(nxt) == TYPE_DICTIONARY:
			nxt = nxt.get(str(pos.get(n, "left")))
		node = nxt
	return "derail"


static func nurs03_check(v: Dictionary, rails: Array, ctl: Dictionary) -> Dictionary:
	var at := nurs03_run(v, rails, ctl)
	return _ok() if at == "tunnel" else _bad("stopped", {"at": at})


## {rails, ctl}: the rail of every gap (its own kind) and the switches of values.
static func nurs03_solution(v: Dictionary) -> Dictionary:
	var ctl := {}
	var sw: Dictionary = v.get("switches", {})
	for c in sw:
		ctl[str(c)] = str(sw[c])
	for c in nurs03_controls(v):
		if not ctl.has(c):
			ctl[c] = "left"
	return {"rails": _strs(v.get("gaps", [])), "ctl": ctl}


# ------------------------------------------------------------ BOUD-01 (6.4): the secretaire

## Stage 1: the drawers pulled in order (1 = left) — «from bud to flower», petals 1…N.
static func boud01_drawers(v: Dictionary) -> Array:
	return _ints(v.get("drawer_answer", []))


static func boud01_drawer_check(v: Dictionary, seq: Array) -> Dictionary:
	return _ok() if _ints(seq) == boud01_drawers(v) else _bad("drawers")


## Stage 2: the pens in the groove; the scale of the level says how it failed.
static func boud01_scale_check(v: Dictionary, pens: Array) -> Dictionary:
	var sum := 0
	for p in pens:
		sum += int(p)
	var cw := int(v.get("counterweight", 0))
	if sum == cw:
		return _ok()
	match str(v.get("scale", "stuck_only")):
		"diff_number":
			return _bad("scale_diff", {"diff": absi(cw - sum)})
		"lighter_heavier":
			return _bad("lighter" if sum < cw else "heavier")
	return _bad("scale_diff")


## Stage 3: the date lock — day and month of the doctor's note.
static func boud01_lock_check(v: Dictionary, wheels: Array) -> Dictionary:
	var ans := _ints(v.get("date_lock", {}).get("answer", []))
	var wrong: Array = []
	for i in ans.size():
		if i >= wheels.size() or int(wheels[i]) != ans[i]:
			wrong.append(i)
	return _ok() if wrong.is_empty() else _bad("lock", {"wrong": wrong})


# ------------------------------------------------------------ BOUD-02 (6.5): the ballerina

static func boud02_check(v: Dictionary, poses: Array) -> Dictionary:
	var ans: Array = v.get("poses", [])
	var wrong: Array = []
	for i in ans.size():
		if i >= poses.size() or _strs(poses[i]) != _strs(ans[i]):
			wrong.append(i)
	return _ok() if wrong.is_empty() else _bad("wrong_pose", {"wrong": wrong})


## The drawings inside the lid, round from the key: the answer with the crossed one after `after` (hard).
static func boud02_lid(v: Dictionary) -> Array:
	var out: Array = []
	var cr: Dictionary = v.get("crossed", {})
	var poses: Array = v.get("poses", [])
	for i in poses.size():
		out.append({"pose": _strs(poses[i]), "crossed": false})
		if not cr.is_empty() and i + 1 == int(cr.get("after", 0)):
			out.append({"pose": _strs(cr.get("pose", [])), "crossed": true})
	return out


# ------------------------------------------------------------ BOUD-03 (6.6): two leaks

## grid: {row: [year, "reg" | "vt"]}. Easy names the first wrong row, normal counts the right ones, hard — «неверно».
static func boud03_check(v: Dictionary, grid: Dictionary) -> Dictionary:
	var ans: Dictionary = v.get("answer", {})
	var right := 0
	var first := ""
	for r in _strs(v.get("rows_used", [])):
		var a: Array = ans.get(r, [])
		var g: Array = grid.get(r, [])
		if g.size() == 2 and a.size() == 2 and int(g[0]) == int(a[0]) and str(g[1]) == str(a[1]):
			right += 1
		elif first == "":
			first = r
	if first == "":
		return _ok()
	return _bad("wrong_rows", {"row_id": first, "n": right, "m": _strs(v.get("rows_used", [])).size()})


static func boud03_solution(v: Dictionary) -> Dictionary:
	var out := {}
	var ans: Dictionary = v.get("answer", {})
	for r in ans:
		out[str(r)] = [int(ans[r][0]), str(ans[r][1])]
	return out


# ------------------------------------------------------------ CASE-04 (6.7): the board of zone 4

static func case04_check(v: Dictionary, level: String, owned: Callable, placed: Dictionary) -> Dictionary:
	return Zone4Puzzles.case02_check(v, level, owned, placed)


static func case04_solution(v: Dictionary, level: String, owned: Callable) -> Dictionary:
	var out := {}
	var pool := Zone4Puzzles.case02_pool(v, level, owned)
	for row in Zone4Puzzles.case02_blanks(v, owned):
		out[row[1]] = Zone4Puzzles.case02_answer(row[2], level, pool)
	return out


# ------------------------------------------------------------ the answers (tests, smoke)

static func solution(data: GameData, pz: String, level: String, owned: Callable = Callable()) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-CASE-04":
			return case04_solution(v, level, owned if owned.is_valid() else func(_s: String) -> bool: return true)
		"PZ-NURS-01":
			return nurs01_solution(v)
		"PZ-NURS-02":
			return nurs02_solution(v)
		"PZ-NURS-03":
			return nurs03_solution(v)
		"PZ-BOUD-01":
			return {"drawers": boud01_drawers(v), "pens": _ints(v.get("pens_answer", [])),
				"lock": _ints(v.get("date_lock", {}).get("answer", []))}
		"PZ-BOUD-02":
			return Array(v.get("poses", [])).duplicate(true)
		"PZ-BOUD-03":
			return boud03_solution(v)
	return null


## A wrong answer of the same form (smoke: the first try is a mistake).
static func mistake(data: GameData, pz: String, level: String, owned: Callable = Callable()) -> Variant:
	var v := data.values(pz, level)
	var ans: Variant = solution(data, pz, level, owned)
	match pz:
		"PZ-CASE-04":
			var c: Dictionary = Dictionary(ans).duplicate()
			var ks: Array = c.keys()
			for j in range(1, ks.size()):                 # the first blank gets the chip of another one
				if c[ks[j]] != c[ks[0]]:
					var t0: Variant = c[ks[0]]
					c[ks[0]] = c[ks[j]]
					c[ks[j]] = t0
					break
			return c
		"PZ-NURS-01":
			var m: Array = Array(ans).duplicate()
			m[0] = posmod(int(m[0]) + 1, 4)
			return m
		"PZ-NURS-02":
			var m2: Array = Array(ans).duplicate(true)
			var w := str(m2[0][1])
			m2[0][1] = {"N": "S", "S": "N", "E": "W", "W": "E"}[w]
			return m2
		"PZ-NURS-03":
			var s: Dictionary = Dictionary(ans).duplicate(true)
			var r: Array = s["rails"]
			r[r.size() - 1] = ""
			return s
		"PZ-BOUD-01":
			var b: Dictionary = Dictionary(ans).duplicate(true)
			var d: Array = b["drawers"]
			var t: Variant = d[0]
			d[0] = d[1]
			d[1] = t
			return b
		"PZ-BOUD-02":
			var p: Array = Array(ans).duplicate(true)
			p[0] = [str(p[0][0]), "down" if str(p[0][1]) != "down" else "up"]
			return p
		"PZ-BOUD-03":
			var g: Dictionary = Dictionary(ans).duplicate(true)
			var first := str(_strs(v.get("rows_used", []))[0])
			g[first] = [int(g[first][0]) + 2, str(g[first][1])]
			return g
	return null
