class_name Zone11Puzzles
extends RefCounted
## Rules of the zone-11 puzzles (docs/levels/slice-11-spec.md v0.2, 6.1–6.9; brief 80–82) — the same as the solvers
## of tools/zone11_data.py (tests/test_zone11.gd compares them on the values):
##   PASS-04 «Тайник»         — four wheels; the code = the digits of PZ-SEC-02.felix_reg_no (not duplicated);
##   PASS-01 «Провод звонка»   — two places to find (the twist, the peephole), no wrong answer;
##   PASS-03 «Перископ»        — one-sided mirrors in the niches, 4 / 8 positions; the light along the windows;
##   PASS-02 «Метки»           — the turns by the marks: an arrow by the side of the world, «две дуги», «кружок»;
##   PASS-05 «Путь к башне»    — the plan of the maze (values rows), the turns at the forks + the hidden fork;
##   GATE-04 «Лента ворот»     — three slots and the conclusion (chips — the timetable and the tape);
##   DIN-02 «Ужин четырнадцатого» — the seats, who left at a quarter to eight, who could pass unseen.

const COMPASS := ["N", "E", "S", "W"]
const VEC := {"N": Vector2i(0, 1), "E": Vector2i(1, 0), "S": Vector2i(0, -1), "W": Vector2i(-1, 0)}
## v0.4 (4.1, 6.4): into the maze through the south wall of the east node — the course at the entry is S
## (PZ-PASS-02.all.entry_heading; maze_plan hands it to the walker).
const ENTRY := "S"
const TURN := {"L": -1, "S": 0, "R": 1}
const ANG := {0: Vector2i(0, 1), 45: Vector2i(1, 1), 90: Vector2i(1, 0), 135: Vector2i(1, -1),
	180: Vector2i(0, -1), 225: Vector2i(-1, -1), 270: Vector2i(-1, 0), 315: Vector2i(-1, 1)}
const GUESTS := ["TARN", "VERONICA", "JULIAN", "IDA", "CORD", "FELIX"]
const SEATS := ["N1", "N2", "N3", "S1", "S2", "S3"]
const FORKS := {"easy": 3, "normal": 6, "hard": 7}


static func _strs(a: Variant) -> Array:
	var out: Array = []
	if typeof(a) == TYPE_ARRAY:
		for x in a:
			out.append(str(x))
	return out


static func _ints(a: Variant) -> Array:
	var out: Array = []
	if typeof(a) == TYPE_ARRAY:
		for x in a:
			out.append(int(x))
	return out


static func turn(h: String, t: String) -> String:
	return COMPASS[(COMPASS.find(h) + int(TURN.get(t, 0)) + 4) % 4]


static func back(h: String) -> String:
	return COMPASS[(COMPASS.find(h) + 2) % 4]


## 6.4: the turn that takes course h onto the side of the world a ("" — back).
static func turn_of(h: String, a: String) -> String:
	match (COMPASS.find(a) - COMPASS.find(h) + 4) % 4:
		0:
			return "S"
		1:
			return "R"
		3:
			return "L"
	return ""


# ============================================================ PASS-04 «Тайник» (6.1)

static func pass04_answer(data: GameData, level: String) -> Array:
	var out: Array = []
	for c in str(data.values("PZ-SEC-02", level).get("felix_reg_no", "")):
		if c >= "0" and c <= "9":
			out.append(int(c))
	return out


static func pass04_check(answer: Array, wheels: Array) -> Dictionary:
	var wrong: Array = []
	for i in answer.size():
		if i >= wheels.size() or int(wheels[i]) != int(answer[i]):
			wrong.append(i)
	return {"ok": wrong.is_empty(), "rule": "wrong", "params": {"wrong": wrong}}


# ============================================================ PASS-01 «Провод звонка» (6.2)

static func pass01_spots(v: Dictionary) -> Array:
	var out: Array = Dictionary(v.get("spots", {})).keys()
	out.sort()
	return out


static func pass01_done(v: Dictionary, found: Array) -> bool:
	for s in pass01_spots(v):
		if not found.has(s):
			return false
	return true


# ============================================================ PASS-03 «Перископ» (6.3)

static func mirror_reflect(d: String, ang: int) -> String:
	var dv: Vector2 = Vector2(VEC[d])
	var n: Vector2 = Vector2(ANG[(ang % 360 + 360) % 360]).normalized()
	var dot := dv.dot(n)
	if absf(dot) < 0.000001:
		return d
	if dot > 0.0:
		return ""                                          # the dark back: the light is lost
	var r := dv - 2.0 * dot * n
	for k in VEC:
		if r.distance_to(Vector2(VEC[k])) < 0.001:
			return str(k)
	return ""


static func mirror_answer(din: String, dout: String) -> int:
	var v: Vector2i = VEC[dout] - VEC[din]
	for k in ANG:
		if ANG[k] == v:
			return int(k)
	return -1


static func positions(v: Dictionary) -> Array:
	return [45, 135, 225, 315] if int(v.get("positions", 8)) == 4 else [0, 45, 90, 135, 180, 225, 270, 315]


## The niches: {names, pos {name: Vector2i}, win {name: [side…]}, beam}.
static func periscope_layout(v: Dictionary) -> Dictionary:
	var beam := _strs(v.get("beam", []))
	var seg := _ints(v.get("seg", []))
	var names: Array = ["L"]
	for i in range(1, beam.size()):
		names.append("M%d" % i)
	names.append("T")
	var pos := {"L": Vector2i.ZERO}
	var win := {}
	for n in names:
		win[n] = []
	var cur := Vector2i.ZERO
	for i in beam.size():
		var d: String = beam[i]
		var steps := int(seg[i]) if i < seg.size() else 1
		cur += VEC[d] * steps
		pos[names[i + 1]] = cur
		win[names[i]].append(d)
		win[names[i + 1]].append(back(d))
	var dec: Dictionary = v.get("decoy_windows", {})
	for m in dec:
		if win.has(str(m)):
			win[str(m)].append(str(dec[m]))
	return {"names": names, "pos": pos, "win": win, "beam": beam}


## The lantern's light from L: {ok, path [niche…], lost: niche where it went into a wall ("" when ok)}.
static func periscope_run(v: Dictionary, angles: Array) -> Dictionary:
	var lay := periscope_layout(v)
	var at := {}
	for n in lay["pos"]:
		at[lay["pos"][n]] = n
	var lo := Vector2i(999, 999)
	var hi := Vector2i(-999, -999)
	for p in at:
		lo = Vector2i(mini(lo.x, p.x), mini(lo.y, p.y))
		hi = Vector2i(maxi(hi.x, p.x), maxi(hi.y, p.y))
	var beam: Array = lay["beam"]
	var cur := "L"
	var d: String = beam[0] if not beam.is_empty() else "N"
	var path: Array = ["L"]
	for _i in 40:
		if not Array(lay["win"][cur]).has(d):
			return {"ok": false, "path": path, "lost": cur}
		var p: Vector2i = lay["pos"][cur]
		while true:
			p += VEC[d]
			if at.has(p) or p.x < lo.x - 1 or p.y < lo.y - 1 or p.x > hi.x + 1 or p.y > hi.y + 1:
				break
		if not at.has(p) or not Array(lay["win"][at[p]]).has(back(d)):
			return {"ok": false, "path": path, "lost": cur}
		var nxt: String = at[p]
		path.append(nxt)
		if nxt == "T":
			return {"ok": true, "path": path, "lost": ""}
		if nxt == "L":
			return {"ok": false, "path": path, "lost": nxt}
		var i := int(nxt.substr(1)) - 1
		var nd := mirror_reflect(d, int(angles[i]) if i < angles.size() else 0)
		if nd == "":
			return {"ok": false, "path": path, "lost": nxt}
		cur = nxt
		d = nd
	return {"ok": false, "path": path, "lost": cur}


static func pass03_check(v: Dictionary, angles: Array) -> Dictionary:
	var run := periscope_run(v, angles)
	return {"ok": bool(run["ok"]), "rule": "wrong", "params": {}, "run": run}


static func pass03_start(v: Dictionary) -> Array:
	var out: Array = []
	for i in maxi(_strs(v.get("beam", [])).size() - 1, 0):
		out.append(int(positions(v)[0]))
	return out


# ============================================================ PASS-02 «Метки на развилках» (6.4)

static func parse_mark(m: Variant) -> Dictionary:
	var s := str(m)
	if s.contains(">"):
		var p := s.split(">")
		return {"kind": "arrow", "course": p[0].strip_edges(), "arrow": p[1].strip_edges()}
	return {"kind": s.strip_edges()}


## {route, courses}: the rule 6.4 — the course on arriving at each fork, the turn by its mark.
static func pass02_route(marks: Array, start: String = ENTRY) -> Dictionary:
	var h := start
	var last := ""
	var route: Array = []
	var courses: Array = []
	for m in marks:
		var pm := parse_mark(m)
		courses.append(h)
		var t := ""
		match str(pm["kind"]):
			"arrow":
				t = turn_of(h, str(pm["arrow"]))
			"arcs":
				t = last
			"ring":
				t = "S"
		if t == "":
			break
		route.append(t)
		last = t
		h = turn(h, t)
	return {"route": route, "courses": courses}


## The close-up of a fork by its mark (blockout 14.4): cu_pass_fork_<n|e|s|w> (an arrow by its side of the world),
## the first fork — cu_pass_fork_first_<n|e|w> (with the sign of the north), cu_pass_fork_ring / _arcs.
static func fork_picture(mark: Variant, first: bool) -> String:
	var pm := parse_mark(mark)
	match str(pm["kind"]):
		"arrow":
			return "cu_pass_fork_%s%s" % ["first_" if first else "", str(pm["arrow"]).to_lower()]
		"ring", "arcs":
			return "cu_pass_fork_" + str(pm["kind"])
	return ""


static func pass02_answer(v: Dictionary) -> Array:
	return _strs(v.get("answer", []))


static func pass02_check(v: Dictionary, turns: Array) -> Dictionary:
	var ans := pass02_answer(v)
	var wrong: Array = []
	for i in ans.size():
		if i >= turns.size() or str(turns[i]) != str(ans[i]):
			wrong.append(i)
	return {"ok": wrong.is_empty(), "rule": "wrong", "params": {"wrong": wrong}}


## {route_words} — Zone11.route_words (the words by the language of the text, without the autoload).


# ============================================================ PASS-05 «Путь к башне» (6.9): the plan

## {cells {Vector2i: char}, marks {char: [Vector2i…]}, w, h}: rows top = north (y up).
static func maze_parse(v: Dictionary) -> Dictionary:
	var rows := _strs(v.get("rows", []))
	var cells := {}
	var marks := {}
	var w := 0
	for r in rows.size():
		var line: String = rows[r]
		w = maxi(w, line.length())
		for x in line.length():
			var ch := line[x]
			if ch == ".":
				continue
			var p := Vector2i(x, rows.size() - 1 - r)
			cells[p] = ch
			if ch != "#":
				if not marks.has(ch):
					marks[ch] = []
				marks[ch].append(p)
	return {"cells": cells, "marks": marks, "w": w, "h": rows.size()}


## Clara walks from E (course entry_heading, ENTRY without it): `turns` at the forks, then `hidden` at H ("" — stop there).
## {end: "P" | "V" | "H" | "dead" | "more", at, forks [cell…], path [cell…]}.
static func maze_walk(v: Dictionary, turns: Array, hidden: String = "") -> Dictionary:
	var mz := maze_parse(v)
	var cells: Dictionary = mz["cells"]
	var p: Vector2i = Array(mz["marks"].get("E", [Vector2i.ZERO]))[0]
	var h := str(v.get("entry_heading", ENTRY))
	var path: Array = [p]
	var forks: Array = []
	var ti := 0
	for _i in 400:
		var q: Vector2i = p + VEC[h]
		if not cells.has(q):
			return {"end": "dead", "at": p, "forks": forks, "path": path}
		p = q
		path.append(p)
		var k := str(cells[p])
		var outs: Array = []
		for dd in COMPASS:
			if dd != back(h) and cells.has(p + VEC[dd]):
				outs.append(dd)
		if k == "P":
			return {"end": "P", "at": p, "forks": forks, "path": path}
		if k == "H":
			if hidden == "":
				return {"end": "H", "at": p, "forks": forks, "path": path}
			h = turn(h, hidden)
			if not outs.has(h):
				return {"end": "dead", "at": p, "forks": forks, "path": path}
			continue
		if outs.size() >= 2:
			forks.append(p)
			if ti >= turns.size():
				return {"end": "more", "at": p, "forks": forks, "path": path}
			h = turn(h, str(turns[ti]))
			ti += 1
			if not outs.has(h):
				return {"end": "dead", "at": p, "forks": forks, "path": path}
			continue
		if outs.is_empty():
			return {"end": "V" if k == "V" and hidden == "" else "dead", "at": p, "forks": forks, "path": path}
		if k == "V" and hidden == "" and ti == turns.size():
			return {"end": "V", "at": p, "forks": forks, "path": path}
		h = str(outs[0])
	return {"end": "dead", "at": p, "forks": forks, "path": path}


## The forks along the true route (F1…Fn) — the plan's numbering.
## PZ-PASS-05.<level> with the course at the entry (PZ-PASS-02 entry_heading) — what the walker needs.
static func maze_plan(data: GameData, level: String) -> Dictionary:
	var v := data.values("PZ-PASS-05", level).duplicate()
	v["entry_heading"] = entry_heading(data, level)
	return v


static func entry_heading(data: GameData, level: String) -> String:
	var h := str(data.values("PZ-PASS-02", level).get("entry_heading", ENTRY))
	return h if VEC.has(h) else ENTRY


static func maze_forks(data: GameData, level: String) -> Array:
	var v := maze_plan(data, level)
	return maze_walk(v, pass02_answer(data.values("PZ-PASS-02", level)))["forks"]


static func hidden_turn(data: GameData, level: String) -> String:
	return str(data.values("PZ-PASS-03", level).get("hidden_turn", "R"))


## «Идти»: the turns at the forks + the turn at the hidden fork. {ok, rule, walk, at_valve}.
static func pass05_check(data: GameData, level: String, turns: Array, hidden: String) -> Dictionary:
	var v := maze_plan(data, level)
	var w := maze_walk(v, turns, hidden)
	var to_valve := maze_walk(v, turns)
	return {"ok": str(w["end"]) == "P", "rule": "wrong", "params": {}, "walk": w,
		"at_valve": str(to_valve["end"]) == "V"}


# ============================================================ GATE-04 «Лента ворот, ещё раз» (6.6)

static func gate04_chips(data: GameData, level: String) -> Array:
	var bus := data.values("SNAP-BUS-SCHEDULE", level)
	var tape := data.values("SNAP-GATE-TAPE", level)
	var out: Array = []
	for k in [[bus, "to_town"], [bus, "to_gate"], [tape, "marks_14"], [tape, "marks_15"]]:
		out.append_array(_strs(Dictionary(k[0]).get(k[1], [])))
	return out


static func gate04_slots(data: GameData, level: String) -> Dictionary:
	var bus := data.values("SNAP-BUS-SCHEDULE", level)
	var town := _strs(bus.get("to_town", []))
	var gate := _strs(bus.get("to_gate", []))
	return {"s1": town[-1] if not town.is_empty() else "", "s2": gate[-1] if not gate.is_empty() else "",
		"s3": "CL-WATERGATE", "concl": "A"}


static func gate04_check(data: GameData, level: String, put: Dictionary) -> Dictionary:
	var want := gate04_slots(data, level)
	var wrong: Array = []
	for k in want:
		if str(put.get(k, "")) != str(want[k]):
			wrong.append(k)
	return {"ok": wrong.is_empty(), "rule": "wrong", "params": {"wrong": wrong}}


# ============================================================ DIN-02 «Ужин четырнадцатого» (6.7)

static func din02_seats(v: Dictionary) -> Dictionary:
	var s: Dictionary = v.get("seats", {})
	var out := {}
	for row in ["N", "S"]:
		var names := _strs(s.get(row, []))
		for i in names.size():
			out["%s%d" % [row, i + 1]] = names[i]
	return out


## Step 3 by the rule: nobody at the table faced the door; who left and was not in the study.
static func din02_who(v: Dictionary, seats: Dictionary, left: Array) -> Array:
	for k in seats:
		if str(k).begins_with("N") and not left.has(seats[k]):
			return []                                      # a witness at the table faced the door
	var study := _strs(v.get("in_study", []))
	var out: Array = []
	for g in GUESTS:
		if left.has(g) and not study.has(g):
			out.append(g)
	return out


## {ok, rule, params {step}}: the first wrong step (easy checks a step at a time — the screen calls it per step).
static func din02_check(v: Dictionary, seats: Dictionary, left: Array, who: String) -> Dictionary:
	var want := din02_seats(v)
	for k in want:
		if str(seats.get(k, "")) != str(want[k]):
			return {"ok": false, "rule": "wrong", "params": {"step": 1}}
	var wl := _strs(v.get("left_1945", []))
	var l2: Array = left.duplicate()
	l2.sort()
	wl.sort()
	if l2 != wl:
		return {"ok": false, "rule": "wrong", "params": {"step": 2}}
	if who != str(v.get("answer", "")):
		return {"ok": false, "rule": "wrong", "params": {"step": 3}}
	return {"ok": true, "rule": "", "params": {}}


## The names of the guests — Zone11Snaps.guest_name (UI; this class stays free of the autoload for the tests).


# ------------------------------------------------------------ solutions for the screens (tests, review)

static func solution(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-PASS-04":
			return pass04_answer(data, level)
		"PZ-PASS-01":
			return pass01_spots(v)
		"PZ-PASS-03":
			return _ints(v.get("answer", []))
		"PZ-PASS-02":
			return pass02_answer(v)
		"PZ-PASS-05":
			return {"turns": pass02_answer(data.values("PZ-PASS-02", level)), "hidden": hidden_turn(data, level)}
		"PZ-GATE-04":
			return gate04_slots(data, level)
		"PZ-DIN-02":
			return {"seats": din02_seats(v), "left": _strs(v.get("left_1945", [])), "who": str(v.get("answer", ""))}
	return null


## A wrong answer of the same form (smoke: the first try is a mistake).
static func mistake(data: GameData, pz: String, level: String) -> Variant:
	var s: Variant = solution(data, pz, level)
	match pz:
		"PZ-PASS-04":
			var a: Array = Array(s).duplicate()
			a[0] = (int(a[0]) + 1) % 10
			return a
		"PZ-PASS-03":
			var m: Array = Array(s).duplicate()
			m[0] = (int(m[0]) + 180) % 360
			return m
		"PZ-PASS-02":
			var r: Array = Array(s).duplicate()
			r[0] = "S" if str(r[0]) != "S" else "L"
			return r
		"PZ-PASS-05":
			var d: Dictionary = Dictionary(s).duplicate(true)
			d["hidden"] = "L" if str(d["hidden"]) == "R" else "R"
			return d
		"PZ-GATE-04":
			var g: Dictionary = Dictionary(s).duplicate()
			g["concl"] = "B"
			return g
		"PZ-DIN-02":
			var w: Dictionary = Dictionary(s).duplicate(true)
			w["who"] = "JULIAN"
			return w
	return null
