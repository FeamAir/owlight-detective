class_name Zone10Puzzles
extends RefCounted
## Checks of the zone-10 puzzles (slice-10-spec v0.3, 6.1–6.11) on values; the same rules as the solvers of
## tools/zone10_data.py (data_build proves the answers unique). Every check returns {ok, rule, params} — rule is the
## feedback rule of the node (progression.yaml feedback_rules.when): guess (CEL-02, the empty taps — Zone7 PIER-03
## engine), reset (CEL-04, the safety valve), leak (BOIL-02), jam / wrong_dir / wrong / wrong_easy (BOIL-01), wrong
## (CEL-03, BIL-03, STUDY-06). BOIL-03 and BOIL-04 are assemblies (no wrong answer), CEL-01 an exploration.
## Pure functions — tests/test_zone10.gd.

const LEVELS := ["easy", "normal", "hard"]
const NAMES := ["A", "B", "C"]
const HOOKS := ["A", "B", "C"]
## BOIL-02 sides: N 1, E 2, S 4, W 8 (as tools/zone10_data.py).
const N := 1
const E := 2
const S := 4
const W := 8
const SIDE := {"N": 1, "E": 2, "S": 4, "W": 8}
const BASE := {"I": 5, "L": 3, "T": 7}            # I = N|S, L = N|E, T = N|E|S
const DIRS := {1: Vector2i(0, -1), 2: Vector2i(1, 0), 4: Vector2i(0, 1), 8: Vector2i(-1, 0)}
const OPP := {1: 4, 4: 1, 2: 8, 8: 2}
const BOIL03_TRACINGS := {"easy": ["passages", "tower"], "normal": ["house", "passages", "tower"],
	"hard": ["house", "passages", "tower", "foreign"]}


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


static func _ints(a: Variant) -> Array:
	return Zone8Puzzles._ints(a)


static func _strs(a: Variant) -> Array:
	return Zone8Puzzles._strs(a)


# ------------------------------------------------------------ CEL-04 (6.2): the gauges at the door

## The cocks in the order of the screen: A→B, A→C, B→A, B→C, C→A, C→B (as [from, to]).
static func cel04_cocks() -> Array:
	var out: Array = []
	for a in 3:
		for b in 3:
			if a != b:
				out.append([a, b])
	return out


static func cel04_cock_name(c: Array) -> String:
	return "%s→%s" % [NAMES[int(c[0])], NAMES[int(c[1])]]


## One cock a → b: the pressure goes until a is empty or b is full.
static func cel04_pour(v: Dictionary, st: Array, a: int, b: int) -> Array:
	var caps := _ints(v.get("caps", []))
	var s: Array = st.duplicate()
	var q := mini(int(s[a]), int(caps[b]) - int(s[b]))
	s[a] = int(s[a]) - q
	s[b] = int(s[b]) + q
	return s


static func cel04_start(v: Dictionary) -> Array:
	return _ints(v.get("start", []))


## The goal: A = B, C empty (the state of values goal).
static func cel04_done(v: Dictionary, st: Array) -> bool:
	return _ints(st) == _ints(v.get("goal", []))


## The safety valve (normal, hard): limit transfers; 0 — none (easy).
static func cel04_limit(v: Dictionary) -> int:
	return int(v.get("limit", 0))


## The shortest run of cocks [[a, b], …] from the start to the goal (BFS; smoke and tests).
static func cel04_shortest(v: Dictionary) -> Array:
	var start := cel04_start(v)
	var prev := {str(start): null}
	var queue: Array = [start]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		if cel04_done(v, s):
			var out: Array = []
			var k := str(s)
			while prev[k] != null:
				out.push_front(prev[k][1])
				k = str(prev[k][0])
			return out
		for c in cel04_cocks():
			var t := cel04_pour(v, s, int(c[0]), int(c[1]))
			if t != s and not prev.has(str(t)):
				prev[str(t)] = [s, c]
				queue.append(t)
	return []


# ------------------------------------------------------------ BOIL-03 (6.4): Tarn's tracings

static func boil03_tracings(v: Dictionary, level: String) -> Array:
	var t := _strs(v.get("tracings", []))
	return t if not t.is_empty() else Array(BOIL03_TRACINGS.get(level, [])).duplicate()


## The tracings that must snap (not the foreign one).
static func boil03_own(v: Dictionary, level: String) -> Array:
	return boil03_tracings(v, level).filter(func(t: String) -> bool: return t != "foreign")


static func _cross(v: Dictionary, name: String) -> Dictionary:
	return v.get("crosses", {}).get(name, {})


## The vector from the tracing's first cross to its second (its own pair on the scheme, or `d` of the foreign one).
static func boil03_vec(v: Dictionary, tracing: String) -> Vector2i:
	var c := _cross(v, tracing)
	if c.has("d"):
		var d := _ints(c["d"])
		return Vector2i(int(d[0]), int(d[1]))
	var at: Array = c.get("at", [[0, 0], [0, 0]])
	return Vector2i(int(at[1][0]) - int(at[0][0]), int(at[1][1]) - int(at[0][1]))


static func _rot_vec(d: Vector2i, deg: int) -> Vector2i:
	var x := d.x
	var y := d.y
	for _i in posmod(deg / 90, 4):
		var t := x
		x = -y
		y = t
	return Vector2i(x, y)


## The crosses of the scheme: [{at: Vector2i, first: bool, shape, pair}] — the first of a pair is the double one.
static func boil03_scheme(v: Dictionary, level: String) -> Array:
	var out: Array = []
	var names := boil03_tracings(v, level)
	for name in v.get("crosses", {}):
		var c: Dictionary = v["crosses"][name]
		if not c.has("at") or (not names.has(str(name)) and str(name) != "house"):
			continue
		for k in 2:
			out.append({"at": Vector2i(int(c["at"][k][0]), int(c["at"][k][1])), "first": k == 0,
				"shape": str(c.get("shape", "")), "pair": str(name)})
	return out


## Does `tracing` snap with its first cross at `at` turned by `rot` degrees: the second cross on a second cross of the
## scheme (hard — both of the tracing's shape). Rotation only on normal / hard.
static func boil03_snaps(v: Dictionary, level: String, tracing: String, at: Vector2i, rot: int) -> bool:
	if level == "easy" and posmod(rot, 360) != 0:
		return false
	var shape := str(_cross(v, tracing).get("shape", ""))
	var p: Dictionary = {}
	var q: Dictionary = {}
	var to := at + _rot_vec(boil03_vec(v, tracing), rot)
	for c in boil03_scheme(v, level):
		if bool(c["first"]) and c["at"] == at:
			p = c
		if not bool(c["first"]) and c["at"] == to:
			q = c
	if p.is_empty() or q.is_empty():
		return false
	if level == "hard" and not (str(p["shape"]) == shape and str(q["shape"]) == shape):
		return false
	return true


## The start turn of each tracing (normal, hard: values start_rot in the order of `tracings`).
static func boil03_start_rot(v: Dictionary, level: String) -> Dictionary:
	var out := {}
	var names := boil03_tracings(v, level)
	var rots := _ints(v.get("start_rot", []))
	for i in names.size():
		out[str(names[i])] = int(rots[i]) if i < rots.size() else 0
	return out


## All own tracings snapped: `placed` {tracing: [x, y]} with `rot` {tracing: deg}.
static func boil03_done(v: Dictionary, level: String, placed: Dictionary, rot: Dictionary) -> bool:
	for t in boil03_own(v, level):
		var at: Variant = placed.get(t)
		if at == null:
			return false
		if not boil03_snaps(v, level, t, Vector2i(int(at[0]), int(at[1])), int(rot.get(t, 0))):
			return false
	return true


## The one snap of each own tracing: its pair on the scheme, upright (the first / second crosses forbid 180°).
static func boil03_solution(v: Dictionary, level: String) -> Dictionary:
	var placed := {}
	var rot := {}
	for t in boil03_own(v, level):
		var at: Array = _cross(v, t).get("at", [[0, 0]])
		placed[t] = [int(at[0][0]), int(at[0][1])]
		rot[t] = 0
	return {"placed": placed, "rot": rot}


## Outlets of the level ({valve, tower, house}) — the same in BOIL-02.
static func outlets(data: GameData, level: String) -> Dictionary:
	return data.values("PZ-BOIL-03", level).get("outlets", {})


# ------------------------------------------------------------ BOIL-02 (6.5): the steam pipes

static func rot_mask(m: int, r: int) -> int:
	for _i in posmod(r, 4):
		m = ((m << 1) | (m >> 3)) & 15
	return m


## rows ["L1 I0* T2 …"] → [[{kind, rot, fixed}]] (y down).
static func boil02_grid(v: Dictionary) -> Array:
	var grid: Array = []
	for row in v.get("rows", []):
		var cells: Array = []
		for tok in str(row).split(" ", false):
			cells.append({"kind": tok.substr(0, 1), "rot": int(tok.substr(1, 1)), "fixed": tok.ends_with("*")})
		grid.append(cells)
	return grid


static func boil02_size(v: Dictionary) -> int:
	return Array(v.get("rows", [])).size()


static func _key(x: int, y: int) -> String:
	return "%d,%d" % [x, y]


## The turn of a section: the player's `rots` {"x,y": r}, else the start of rows.
static func boil02_rot(v: Dictionary, rots: Dictionary, x: int, y: int) -> int:
	var c: Dictionary = boil02_grid(v)[y][x]
	if bool(c["fixed"]):
		return int(c["rot"])
	return int(rots.get(_key(x, y), c["rot"]))


static func boil02_mask(v: Dictionary, rots: Dictionary, x: int, y: int) -> int:
	var c: Dictionary = boil02_grid(v)[y][x]
	return rot_mask(int(BASE[str(c["kind"])]), boil02_rot(v, rots, x, y))


## The outlets on the edge: {"x,y,side": number}.
static func boil02_ports(v: Dictionary) -> Dictionary:
	var out := {}
	for num in v.get("ports", {}):
		var p: Array = v["ports"][num]
		out["%d,%d,%d" % [int(p[0]), int(p[1]), int(SIDE[str(p[2])])]] = int(num)
	return out


## The steam from the inlet (W side of cell (0, inlet)): {steam: ["x,y"], reached: [numbers], house: [numbers],
## leaks: n, ok}. Sections without steam do not count (6.5 п. 4).
static func boil02_flow(v: Dictionary, outl: Dictionary, rots: Dictionary) -> Dictionary:
	var n := boil02_size(v)
	var ports := boil02_ports(v)
	var inlet := int(v.get("inlet", 0))
	var want := [int(outl.get("valve", 0)), int(outl.get("tower", 0))]
	var house := _ints(outl.get("house", []))
	var out := {"steam": [], "reached": [], "house": [], "leaks": 0, "ok": false}
	if not (boil02_mask(v, rots, 0, inlet) & W):
		return out
	var seen := {_key(0, inlet): true}
	var queue: Array = [Vector2i(0, inlet)]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		var m := boil02_mask(v, rots, c.x, c.y)
		for d in [N, E, S, W]:
			if not (m & d):
				continue
			if c == Vector2i(0, inlet) and d == W:
				continue
			var nx: Vector2i = c + DIRS[d]
			if nx.x >= 0 and nx.x < n and nx.y >= 0 and nx.y < n:
				if boil02_mask(v, rots, nx.x, nx.y) & int(OPP[d]):
					if not seen.has(_key(nx.x, nx.y)):
						seen[_key(nx.x, nx.y)] = true
						queue.append(nx)
				else:
					out["leaks"] = int(out["leaks"]) + 1
			else:
				var num := int(ports.get("%d,%d,%d" % [c.x, c.y, d], -1))
				if want.has(num):
					if not Array(out["reached"]).has(num):
						out["reached"].append(num)
				elif house.has(num):
					if not Array(out["house"]).has(num):
						out["house"].append(num)
				else:
					out["leaks"] = int(out["leaks"]) + 1
	out["steam"] = seen.keys()
	var r: Array = Array(out["reached"]).duplicate()
	r.sort()
	var w2: Array = want.duplicate()
	w2.sort()
	out["ok"] = r == w2 and Array(out["house"]).is_empty() and int(out["leaks"]) == 0
	return out


static func boil02_check(v: Dictionary, outl: Dictionary, rots: Dictionary) -> Dictionary:
	var f := boil02_flow(v, outl, rots)
	return _ok() if bool(f["ok"]) else _bad("leak", {"leaks": int(f["leaks"]), "house": f["house"]})


## The answer of values: {"x,y": r} of the steam sections.
static func boil02_solution(v: Dictionary) -> Dictionary:
	var out := {}
	var a: Dictionary = v.get("answer", {})
	for k in a:
		out[str(k)] = int(a[k])
	return out


# ------------------------------------------------------------ BOIL-01 (6.6): the gear panel

static func boil01_slots(v: Dictionary) -> Array:
	var br: Dictionary = v.get("bridges", {})
	var out: Array = []
	if not Array(br.get("up", [])).is_empty():
		out.append_array(["U1", "U2"])
	if not Array(br.get("low", [])).is_empty():
		out.append("L1")
	return out


static func boil01_easy(v: Dictionary) -> bool:
	return Array(v.get("bridges", {}).get("up", [])).is_empty()


static func _dir_after(d: String, meshes: int) -> String:
	if meshes % 2 == 0:
		return d
	return "ccw" if d == "cw" else "cw"


## The panel run: `fill` {slot: teeth} and the lever ("tower" / "house" / ""). The same order as
## tools/zone10_data.py boil01_eval: both chains → jam; no full chain, a stray wheel, a bridge that does not meet →
## wrong (easy wrong_easy); the tower shaft backwards → wrong_dir; the lever on «дом» (normal, hard) → wrong.
static func boil01_check(v: Dictionary, fill: Dictionary, lever: String) -> Dictionary:
	var br: Dictionary = v.get("bridges", {})
	var et := int(v.get("engine", {}).get("teeth", 0))
	var ed := str(v.get("engine", {}).get("dir", "cw"))
	var ot := int(v.get("tower", {}).get("teeth", 0))
	var od := str(v.get("tower", {}).get("dir", "cw"))
	var up := _ints(br.get("up", []))
	var low := _ints(br.get("low", []))
	var easy := up.is_empty()
	var bad := "wrong_easy" if easy else "wrong"
	var f := {}
	for k in fill:
		if fill[k] != null and int(fill[k]) > 0:
			f[str(k)] = int(fill[k])
	var up_full := not up.is_empty() and f.has("U1") and f.has("U2")
	var low_full := not low.is_empty() and f.has("L1")
	if up_full and low_full:
		return _bad("jam")
	if not up_full and not low_full:
		return _bad(bad)
	var teeth: Array
	var bridges: Array
	var meshes: int
	var stray := false
	if up_full:
		teeth = [et, f["U1"], f["U2"], ot]
		bridges = up
		meshes = 3
		stray = f.has("L1")
	else:
		teeth = [et, f["L1"], ot]
		bridges = low
		meshes = 2
		stray = f.has("U1") or f.has("U2")
	if stray:
		return _bad(bad)
	for i in bridges.size():
		if int(teeth[i]) + int(teeth[i + 1]) != int(bridges[i]):
			return _bad(bad)
	if _dir_after(ed, meshes) != od:
		return _bad("wrong_dir")
	if not easy and lever != "tower":
		return _bad("wrong")
	return _ok()


static func boil01_solution(v: Dictionary) -> Dictionary:
	var a: Dictionary = v.get("answer", {})
	var fill := {}
	for k in a:
		if str(k) != "lever":
			fill[str(k)] = int(a[k])
	return {"fill": fill, "lever": str(a.get("lever", ""))}


## The trap of the level: the other chain filled from the tray (wrong_dir) — smoke's first try on normal / hard.
static func boil01_trap(v: Dictionary) -> Dictionary:
	var br: Dictionary = v.get("bridges", {})
	var low := _ints(br.get("low", []))
	var up := _ints(br.get("up", []))
	var et := int(v.get("engine", {}).get("teeth", 0))
	if low.is_empty() or boil01_easy(v):
		return {"fill": {"L1": 1}, "lever": ""}
	# the chain the answer does not use (tools/zone10_data.py boil01_faults, 6.6 п. 4)
	if v.get("answer", {}).has("U1"):
		return {"fill": {"L1": int(low[0]) - et}, "lever": "tower"}
	var u1 := int(up[0]) - et
	return {"fill": {"U1": u1, "U2": int(up[1]) - u1}, "lever": "tower"}


# ------------------------------------------------------------ CEL-03 (6.9): the rack handles

static func cel03_n(v: Dictionary) -> int:
	return Array(v.get("scheme", [])).size()


static func cel03_turns(v: Dictionary) -> bool:
	return v.has("answer_turn")


## Easy, by step: the handle tapped is the next of the answer.
static func cel03_step_ok(v: Dictionary, seq: Array, pos: int) -> bool:
	var ans := _ints(v.get("answer", []))
	return seq.size() < ans.size() and int(ans[seq.size()]) == pos


## «Потянуть» (normal, hard): the whole order and every turn.
static func cel03_check(v: Dictionary, seq: Array, turns: Array) -> Dictionary:
	if _ints(seq) != _ints(v.get("answer", [])):
		return _bad("wrong")
	if cel03_turns(v) and _strs(turns) != _strs(v.get("answer_turn", [])):
		return _bad("wrong")
	return _ok()


static func cel03_solution(v: Dictionary) -> Dictionary:
	return {"seq": _ints(v.get("answer", [])), "turns": _strs(v.get("answer_turn", []))}


# ------------------------------------------------------------ BIL-03 (6.10): the talk with Julian

static func bil03_slots(v: Dictionary) -> Dictionary:
	return v.get("slots", {})


## Easy: the card in one slot. Normal / hard: both slots at once.
static func bil03_slot_ok(v: Dictionary, slot: String, card: String) -> bool:
	return str(bil03_slots(v).get(slot, "")) == card


static func bil03_check(v: Dictionary, put: Dictionary) -> Dictionary:
	var wrong: Array = []
	for s in bil03_slots(v):
		if str(put.get(s, "")) != str(bil03_slots(v)[s]):
			wrong.append(str(s))
	return _ok() if wrong.is_empty() else _bad("wrong", {"wrong": wrong})


static func bil03_solution(v: Dictionary) -> Dictionary:
	var out := {}
	for s in bil03_slots(v):
		out[str(s)] = str(bil03_slots(v)[s])
	return out


# ------------------------------------------------------------ STUDY-06 (6.11): the bookcase door

static func study06_sided(v: Dictionary) -> bool:
	return v.has("target_side")


## A drag of hook h by one socket: the hooks its links pull move too; nothing moves if one would leave the slot.
## Returns the new positions or [] (no move).
static func study06_move(v: Dictionary, pos: Array, h: int, step: int) -> Array:
	var slots := int(v.get("slots", 3))
	var moving := {h: true}
	var grow := true
	while grow:
		grow = false
		for l in v.get("links", []):
			var a := HOOKS.find(str(l[0]))
			var b := HOOKS.find(str(l[1]))
			if moving.has(a) and not moving.has(b):
				moving[b] = true
				grow = true
	var p: Array = _ints(pos)
	for k in moving:
		p[k] = int(p[k]) + step
		if int(p[k]) < 1 or int(p[k]) > slots:
			return []
	return p


static func study06_start(v: Dictionary) -> Dictionary:
	var side := _strs(v.get("start_side", ["-", "-", "-"]))
	return {"pos": _ints(v.get("start", [])), "side": side}


## The hooks that sit right (socket, and on normal / hard the nose toward the smear).
static func study06_right(v: Dictionary, pos: Array, side: Array) -> Array:
	var out: Array = []
	var tg := _ints(v.get("target", []))
	var ts := _strs(v.get("target_side", []))
	for i in 3:
		if int(pos[i]) != int(tg[i]):
			continue
		if study06_sided(v) and str(side[i]) != str(ts[i]):
			continue
		out.append(i)
	return out


static func study06_check(v: Dictionary, pos: Array, side: Array) -> Dictionary:
	var right := study06_right(v, pos, side)
	return _ok() if right.size() == 3 else _bad("wrong", {"right": right})


## The moves from the start to the target (BFS over drags and flips): [["move", h, step] | ["flip", h]].
static func study06_path(v: Dictionary) -> Array:
	var st := study06_start(v)
	var start := [st["pos"], st["side"]]
	var prev := {str(start): null}
	var queue: Array = [start]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		if bool(study06_check(v, s[0], s[1])["ok"]):
			var out: Array = []
			var k := str(s)
			while prev[k] != null:
				out.push_front(prev[k][1])
				k = str(prev[k][0])
			return out
		var nxt: Array = []
		for h in 3:
			for step in [-1, 1]:
				var p := study06_move(v, s[0], h, step)
				if not p.is_empty():
					nxt.append([[p, s[1]], ["move", h, step]])
			if study06_sided(v):
				var sd: Array = Array(s[1]).duplicate()
				sd[h] = "R" if str(sd[h]) == "L" else "L"
				nxt.append([[s[0], sd], ["flip", h]])
		for t in nxt:
			if not prev.has(str(t[0])):
				prev[str(t[0])] = [s, t[1]]
				queue.append(t[0])
	return []


static func study06_solution(v: Dictionary) -> Dictionary:
	return {"pos": _ints(v.get("target", [])), "side": _strs(v.get("target_side", ["-", "-", "-"]))}


# ------------------------------------------------------------ CEL-01 (6.8): the flour

static func cel01_door(v: Dictionary) -> String:
	return str(v.get("door_rack", "R2"))


# ------------------------------------------------------------ solutions for the screens (tests, review)

## The whole input of a solved screen, in the form Zone10PuzzleScreen.set_answer takes.
static func solution(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-CEL-02":
			return Zone7Puzzles.pier03_targets(v).duplicate()
		"PZ-CEL-04":
			return cel04_shortest(v)
		"PZ-CEL-01":
			return cel01_door(v)
		"PZ-CEL-03":
			return cel03_solution(v)
		"PZ-BOIL-03":
			return boil03_solution(v, level)
		"PZ-BOIL-02":
			return boil02_solution(v)
		"PZ-BOIL-01":
			return boil01_solution(v)
		"PZ-BOIL-04":
			return true
		"PZ-BIL-03":
			return bil03_solution(v)
		"PZ-STUDY-06":
			return study06_solution(v)
		"PZ-CEL-05":
			return true
	return null


## A wrong answer of the same form (smoke: the first try is a mistake on the puzzles with a check).
static func mistake(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-CEL-03":
			var s := cel03_solution(v)
			var seq: Array = s["seq"]
			var t: Variant = seq[0]
			seq[0] = seq[1]
			seq[1] = t
			return s
		"PZ-BOIL-01":
			return boil01_trap(v)
		"PZ-BIL-03":
			var m := bil03_solution(v)
			var ks: Array = m.keys()
			if ks.size() >= 2:
				var a: Variant = m[ks[0]]
				m[ks[0]] = m[ks[1]]
				m[ks[1]] = a
			return m
		"PZ-STUDY-06":
			return study06_start(v)
		"PZ-BOIL-02":
			return {}
	return null
