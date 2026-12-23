extends TestCase
## Zone 11 (slice-11-spec v0.2): the rules of Zone11Puzzles against the values on every level and both value profiles —
## the answer passes, a typical mistake fails; the same answers as the solvers of tools/zone11_data.py (the periscope's
## light, the turns by the marks, the walk through the maze plan, the gate slots, the supper grid), the burnt plans'
## route = the marks' route, the place cards drawn from the values (test ≠ release).

const LEVELS := ["easy", "normal", "hard"]
const PUZZLES := ["PZ-PASS-04", "PZ-PASS-03", "PZ-PASS-02", "PZ-PASS-05", "PZ-GATE-04", "PZ-DIN-02"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func _check(pz: String, lvl: String, ans: Variant) -> Dictionary:
	var v := data.values(pz, lvl)
	match pz:
		"PZ-PASS-04":
			return Zone11Puzzles.pass04_check(Zone11Puzzles.pass04_answer(data, lvl), ans)
		"PZ-PASS-03":
			return Zone11Puzzles.pass03_check(v, ans)
		"PZ-PASS-02":
			return Zone11Puzzles.pass02_check(v, ans)
		"PZ-PASS-05":
			return Zone11Puzzles.pass05_check(data, lvl, ans["turns"], str(ans["hidden"]))
		"PZ-GATE-04":
			return Zone11Puzzles.gate04_check(data, lvl, ans)
		"PZ-DIN-02":
			return Zone11Puzzles.din02_check(v, ans["seats"], ans["left"], str(ans["who"]))
	return {}


func test_answers_pass_mistakes_fail() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			for pz in PUZZLES:
				var ok := _check(pz, lvl, Zone11Puzzles.solution(data, pz, lvl))
				check(bool(ok.get("ok", false)), "%s %s %s: the answer passes (%s)" % [prof, lvl, pz, ok])
				var bad := _check(pz, lvl, Zone11Puzzles.mistake(data, pz, lvl))
				check(not bool(bad.get("ok", true)), "%s %s %s: the mistake fails" % [prof, lvl, pz]))


func test_reg_number_code() -> void:
	_profiles(func(prof: String) -> void:
		eq(Zone11Puzzles.pass04_answer(data, "normal"), [4, 3, 2, 7] if prof == "test" else [5, 8, 3, 4], prof + ": PASS-04"))


func test_periscope_unique() -> void:
	# 6.3: from 4 / 8 positions exactly one setting brings the light to T (the same as zone11_data.periscope_solutions)
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-PASS-03", lvl)
			var pos := Zone11Puzzles.positions(v)
			var k := Zone11Puzzles._strs(v.get("beam", [])).size() - 1
			var n := 0
			var total := int(pow(pos.size(), k))
			for code in total:
				var a: Array = []
				var c := code
				for i in k:
					a.append(pos[c % pos.size()])
					c /= pos.size()
				if Zone11Puzzles.periscope_run(v, a)["ok"]:
					n += 1
			eq(n, 1, "%s %s: one mirror setting of %d" % [prof, lvl, total])
			if lvl != "easy":
				check(total >= 300, "%s %s: space %d ≥ 300" % [prof, lvl, total]))


func test_marks_route_and_burnt_plans() -> void:
	# 6.4: the turns by the marks = the answer = the pencil arrows of the burnt plans (BOIL-04.<lvl>.route)
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-PASS-02", lvl)
			eq(Zone11Puzzles.pass02_route(v.get("marks", []))["route"], Zone11Puzzles.pass02_answer(v), "%s %s: marks" % [prof, lvl])
			eq(Zone11Puzzles._strs(data.values("PZ-BOIL-04", lvl).get("route", [])), Zone11Puzzles.pass02_answer(v),
				"%s %s: BOIL-04 route = PASS-02 answer" % [prof, lvl])
			eq(Zone11Puzzles.maze_forks(data, lvl).size(), int(Zone11Puzzles.FORKS[lvl]), "%s %s: forks on the plan" % [prof, lvl]))


func test_maze_walk() -> void:
	# 6.9: the route reaches the valve; the other turn at the hidden fork — a dead end; a wrong turn — a dead end
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var p5 := data.values("PZ-PASS-05", lvl)
			var route := Zone11Puzzles.pass02_answer(data.values("PZ-PASS-02", lvl))
			var hid := Zone11Puzzles.hidden_turn(data, lvl)
			eq(str(Zone11Puzzles.maze_walk(p5, route)["end"]), "V", "%s %s: to the valve" % [prof, lvl])
			eq(str(Zone11Puzzles.maze_walk(p5, route, hid)["end"]), "P", "%s %s: to П36" % [prof, lvl])
			eq(str(Zone11Puzzles.maze_walk(p5, route, "L" if hid == "R" else "R")["end"]), "dead", "%s %s: the other way" % [prof, lvl])
			var bad: Array = route.duplicate()
			bad[0] = "S" if str(bad[0]) != "S" else "L"
			eq(str(Zone11Puzzles.maze_walk(p5, bad)["end"]), "dead", "%s %s: a wrong first turn" % [prof, lvl])
			var res := Zone11Puzzles.pass05_check(data, lvl, route, hid)
			check(bool(res["ok"]) and bool(res["at_valve"]), "%s %s: «Идти»" % [prof, lvl]))


func test_gate_slots_from_values() -> void:
	_profiles(func(prof: String) -> void:
		var s := Zone11Puzzles.gate04_slots(data, "normal")
		eq(str(s["s1"]), "19:50" if prof == "test" else "19:55", prof + ": the evening bus")
		eq(str(s["s2"]), "23:25" if prof == "test" else "23:45", prof + ": the last bus")
		eq(Zone11Puzzles.gate04_chips(data, "normal").size(), 9, prof + ": nine time chips")
		check(not Zone11Puzzles.gate04_chips(data, "normal").has(str(data.values("SNAP-BUS-SCHEDULE", "normal").get("felix_seen", ""))),
			prof + ": felix_seen is not a chip"))


func test_seating_snapshot_from_values() -> void:
	# decision 80 п. 1: the painted place cards are blank — the snapshot is drawn from PZ-DIN-02.all.seats; test ≠ release
	var seats := {}
	_profiles(func(prof: String) -> void:
		seats[prof] = Zone11Puzzles.din02_seats(data.values("PZ-DIN-02", "normal"))
		eq(Dictionary(seats[prof]).size(), 6, prof + ": six places")
		check(Zone11Snaps.handles("SNAP-DIN-SEATING"), "the seating snapshot is drawn in code"))
	check(seats["test"] != seats["release"], "the seating of test ≠ release")
	var who := Zone11Puzzles.din02_who(data.values("PZ-DIN-02", "normal"), seats["test"],
		Zone11Puzzles._strs(data.values("PZ-DIN-02", "normal").get("left_1945", [])))
	eq(who, ["FELIX"], "only Felix could pass unseen")
