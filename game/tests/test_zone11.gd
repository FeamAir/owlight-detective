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
			var p5 := Zone11Puzzles.maze_plan(data, lvl)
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


# ------------------------------------------------------------ the logic of the zone (Zone11, slice-11-spec 2, 6.8, 7)

func _enter(level: String) -> GameState:
	var st := new_state(level)
	st.set_flag("ev." + Zone10.END)
	return st


func test_entry_lantern_goals() -> void:
	var st := _enter("normal")
	st.slice_ended = true
	check(not Zone11.pending_entry(st), "on the «Конец зоны 10» screen — its «Дальше» decides")
	st.slice_ended = false
	check(Zone11.pending_entry(st), "a save after it — zone 11 waits")
	var en := Zone11.enter(st)
	eq(str(en["to"]), "VP-KIT-1", "the kitchen")
	eq(Array(en["lines"]), ["DLG-IDA11-001", "DLG-IDA11-002", "DLG-Z11-001"], "Ida gives the lantern back, Clara's thought")
	check(st.inventory.has("IT-LANTERN"), "the lantern")
	check(st.active_goals().has("G-47"), "G-47 (%s)" % [st.active_goals()])
	check(Zone11.pending_entry(st), "the scene not seen yet — again after a load")
	Zone11.entry_seen(st)
	check(not Zone11.pending_entry(st), "seen — not again")
	eq(Zone11.clock_hour(st), 15, "three on the hall clock")
	eq(Zone11.on_enter(st, "VP-PASS-2"), ["DLG-PASS-003", "DLG-PASS-004", "DLG-PASS-005"], "the east node the first time")
	check(Zone11.on_enter(st, "VP-PASS-2").is_empty(), "once")
	st.set_flag("vp.VP-PASS-2")
	var g := st.active_goals()
	check(not g.has("G-47") and g.has("G-48"), "G-47 done, G-48 (%s)" % [g])


func test_p34_with_julian_once() -> void:
	var st := _enter("normal")
	Zone11.enter(st)
	check(not Zone11.p34_open(st), "П34 shut")
	var r := Zone11.open_p34(st)
	check(Zone11.p34_open(st) and st.has("ev." + Zone11.P34), "the latch: GT-P34")
	eq(Array(r["lines"]), ["DLG-PASS-051"], "the door opens")
	eq(str(r["to"]), "VP-BIL-1", "up into the billiard room")
	eq(Array(r["scene"]), ["DLG-JUL11-001", "DLG-JUL11-002", "DLG-JUL11-003"], "Julian: «Вы… откуда?»")
	check(st.has("met.JUL11N"), "the scene was the meeting (texts 5.5)")
	var r2 := Zone11.open_p34(st)
	check(Array(r2["scene"]).is_empty() and Array(r2["lines"]).is_empty(), "once")
	eq(NpcLogic.present(st, "VP-BIL-1").map(func(p: Dictionary) -> String: return str(p["dialog"])), ["JUL11N"],
		"Julian before BIL-03 — the night topic")
	st.solve("PZ-BIL-03")
	NpcLogic.refresh(st)
	eq(NpcLogic.present(st, "VP-BIL-1").map(func(p: Dictionary) -> String: return str(p["dialog"])), ["JUL11"], "after BIL-03")


func test_cards_before_and_supper_topics() -> void:
	var st := _enter("normal")
	Zone11.enter(st)
	eq(Zone11.before(st, "HS-GATE-RECORDER"), {"line": "DLG-GATE11-001", "puzzle": ""}, "the tape before CL-FELIX-2330")
	eq(Zone11.before(st, "HS-DIN-PLACECARDS"), {"line": "DLG-DIN11-001", "puzzle": ""}, "the cards before CL-FELIX-STAYED")
	st.give("CL-FELIX-2330")
	st.give("CL-WATERGATE")
	eq(Zone11.before(st, "HS-GATE-RECORDER"), {"line": "DLG-GATE11-002", "puzzle": "PZ-GATE-04"}, "the tape: the screen")
	st.solve("PZ-GATE-04")
	check(st.clues.has("CL-FELIX-STAYED"), "Felix never left")
	check(Zone11.before(st, "HS-GATE-RECORDER").is_empty(), "solved — the old close-up")
	st.give("CL-DOLLHOUSE-MAP")
	eq(Zone11.before(st, "HS-DIN-PLACECARDS")["puzzle"], "PZ-DIN-02", "the place cards: the screen")
	check(NpcLogic.topics(st, "MARTHA11").is_empty(), "no supper topic before DLG-DIN11-002")
	st.note_line("DLG-DIN11-002")
	for dl in ["MARTHA11", "JUL11N", "CORD11", "IDA11"]:
		var ids: Array = NpcLogic.topics(st, dl).map(func(t: Dictionary) -> String: return str(t["id"]))
		check(ids.any(func(i: String) -> bool: return i.ends_with(".supper")), "%s: «Ужин четырнадцатого» (%s)" % [dl, ids])
	NpcLogic.finish_topic(st, "MARTHA11", "MARTHA11.supper")
	check(Zone11.fact_known(st, "fact.martha.supper_study") and Zone11.fact_known(st, "fact.martha.supper_tray"),
		"Martha's testimony in «Люди»")


func test_call_and_maze_blocks() -> void:
	var st := _enter("normal")
	Zone11.enter(st)
	eq(Zone11.phone(st), {"line": "DLG-HALL11-001"}, "nothing to call about yet")
	eq(Zone11.maze_block(st), "DLG-Z11-OPEN-A", "the maze without the periscope")
	st.give("CL-HIDDEN-FORK")
	eq(Zone11.maze_block(st), "DLG-Z11-OPEN-B", "the maze without a route")
	st.give("CL-FELIX-PLAN")
	eq(Zone11.maze_block(st), "", "the burnt plans give the route (Ф-V-2)")
	var h := _enter("hard")
	Zone11.enter(h)
	eq(Zone11.maze_block(h), "DLG-Z11-OPEN-H", "hard: one thought")
	check(not Zone11.valve_open(st), "the valve before the call")
	for pz in ["PZ-SEC-03", "PZ-GATE-04", "PZ-DIN-02"]:
		st.solve(pz)
	var ph := Zone11.phone(st)
	eq(Array(ph["call"]).size(), 11, "the call: eleven lines")
	eq(str(ph["fade_after"]), "DLG-HALD5-000D", "the pause after «Ждите у аппарата»")
	Zone11.call_done(st)
	check(st.has("ev." + Zone11.CALL) and Zone11.valve_open(st), "EV-HALD-CALL; the valve passes")
	check(st.active_goals().has("G-49") and not st.active_goals().has("G-48"), "G-49 (%s)" % [st.active_goals()])
	check(Zone11.fact_known(st, "fact.hald.call"), "the call in «Люди»")
	check(Zone11.phone(st).is_empty(), "after the call — no line (6.8)")


func test_end_and_stats() -> void:
	var st := _enter("easy")
	st.solve("PZ-BIL-03")                       # the study branch: BIL-03 was zone 10's
	st.give("GT-P32")
	Zone11.enter(st)
	check(not Zone11.end_ready(st), "not before П36")
	for pz in ["PZ-PASS-04", "PZ-PASS-03", "PZ-PASS-02", "PZ-GATE-04", "PZ-DIN-02", "PZ-PASS-05"]:
		st.solve(pz)
	check(st.gate_open("GT-P36") and Zone11.end_ready(st), "PASS-05 → П36")
	eq(Zone11.end_lines(data), ["DLG-Z11-END"], "the tower landing")
	var u := Zone11.end_unsolved(st)
	check(not u["all_done"] and Array(u["puzzles"]) == ["PZ-PASS-01"] and Array(u["names"]) == ["pz.title.PZ-PASS-01"],
		"the bonus wire left (%s)" % [u])
	Zone11.finish_zone(st)
	check(st.has("ev." + Zone11.END) and not st.active_goals().has("G-49"), "the end of zone 11")
	var s := Zone11.end_stats(st)
	check(int(s["puzzles"]) == 6 and int(s["puzzles_total"]) == 7, "stats without BIL-03 of zone 10 (%s)" % [s])
	var h := _enter("hard")
	Zone11.enter(h)
	for pz in ["PZ-PASS-04", "PZ-PASS-03"]:
		h.solve(pz)
	check(Zone11.end_unsolved(h)["names"].is_empty(), "hard: no names")


func test_hints_front_of_zone11() -> void:
	var st := _enter("normal")
	Zone11.enter(st)
	Zone11.entry_seen(st)
	eq(Hints.front(st)[0], Zone11.ENTER, "the way in first")
	st.set_flag("vp.VP-PASS-1")
	st.give("GT-P33")
	var fr := Hints.front(st)
	check(fr.has("PZ-PASS-04") and not fr.has("PZ-PASS-01") and not fr.has(Zone11.ENTER), "the cache; the wire is a bonus (%s)" % [fr])
	check(fr.has("PZ-BIL-03"), "BIL-03 when zone 10 did not have it")
	st.give("CL-PHONE-NIGHT")
	st.give("CL-GATE-2310")
	st.solve("EV-ZONE10-ENTER")
	st.last_puzzle = "PZ-BIL-03"
	var sel := Hints.select(st)
	eq(str(sel["line"]), "HINT-NAV-BIL03-A1-Z11", "BIL-03 in zone 11 — its own line (decision 81)")
	st.solve("PZ-BOIL-04")
	check(not Hints.front(st).has("PZ-PASS-02"), "the burnt plans gave the route — the marks not led to")
	st.last_puzzle = "PZ-PASS-04"
	eq(Hints.missing_line_z11(st, "PZ-PASS-04"), "HINT-NAV-PASS04-M-REG", "normal: the number from the letters — in the notebook")
	st.set_flag("attached.PZ-PASS-04.CL-GRIMM-LETTERS")
	eq(Hints.missing_line_z11(st, "PZ-PASS-04"), "", "attached — no «-M»")


func test_text_params_and_route_words() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var p := Zone11.text_params(data, lvl)
			eq(str(p.get("telegram_time", "")), Zone11.num(data.values("PZ-SEC-01", lvl).get("telegram_time", "")), "%s %s: {telegram_time}" % [prof, lvl])
			var ru := Zone11.route_words(data, lvl, "ru")
			var en := Zone11.route_words(data, lvl, "en")
			eq(ru.split(",").size(), Array(data.values("PZ-PASS-02", lvl)["answer"]).size(), "%s %s: a word per fork «%s»" % [prof, lvl, ru])
			check(ru != en, "%s %s: the words by the language" % [prof, lvl]))


## Owner's coordinator (after the blockout): the first look into a node of the passages comes from the geometry —
## Clara faces the way she walked in, the opposite of the mark that leads back (within 5°).
func test_passage_entry_views_follow_geometry() -> void:
	for vid in ["VP-PASS-1", "VP-PASS-2"]:
		var vp := data.viewpoint(vid)
		var ef: Dictionary = vp.get("entry_from", {})
		for ex in vp.get("exits", []):
			var frm := str(ex["to"])
			check(ef.has(frm), "%s: a first look from %s" % [vid, frm])
			if ef.has(frm):
				var want := PanoMath.wrap_yaw(float(ex["yaw"]) + 180.0)
				var d := absf(PanoMath.wrap_yaw(float(ef[frm]["yaw"]) - want + 180.0) - 180.0)
				check(d <= 5.0, "%s from %s: faces the way in (%s, want ≈ %s)" % [vid, frm, ef[frm]["yaw"], want])


func test_hall_clock_from_values() -> void:
	_profiles(func(prof: String) -> void:
		var st := new_state("normal")
		st.set_flag("ev." + Zone11.ENTER)
		var hc := str(data.values(Zone11.ENTER, "normal").get("hall_clock", ""))
		eq(hc, "15:00", "%s: the hall clock of zone 11 in values" % prof)
		eq(Zone11.clock_hour(st), 15, "%s: three o'clock" % prof)
		eq(str(data.values(Zone11.ENTER, "normal").get("clock", "")), "13:30", "%s: the entry after lunch" % prof))


## The fork close-ups of the blockout (14.4) for every mark of the values, both profiles: the picture exists.
func test_fork_pictures_for_every_mark() -> void:
	eq(Zone11Puzzles.fork_picture("N>E", true), "cu_pass_fork_first_e", "the first fork: the arrow and the north sign")
	eq(Zone11Puzzles.fork_picture("S>W", false), "cu_pass_fork_w", "an arrow by its side")
	eq(Zone11Puzzles.fork_picture("ring", false), "cu_pass_fork_ring", "the ring")
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var marks: Array = data.values("PZ-PASS-02", lvl).get("marks", [])
			for i in marks.size():
				var pic := Zone11Puzzles.fork_picture(marks[i], i == 0)
				check(data.texture_path("cu", pic) != "", "%s %s F%d %s: %s exists" % [prof, lvl, i + 1, marks[i], pic])
			if str(data.values("PZ-PASS-02", lvl).get("end", "")) == "dash":
				check(data.texture_path("cu", "cu_pass_valve_dash") != "", "%s %s: the valve with the dash" % [prof, lvl]))


## spec v0.4 A6 п. 1 (5.1): from the moved VP-PASS-1 (x −14.1) the tap points stay apart — neighbours ≥ 14°, no
## more than 3 in any 90° window (the exits and the zones together); the same for VP-PASS-2.
func test_passage_tap_points_spread() -> void:
	for vid in ["VP-PASS-1", "VP-PASS-2"]:
		var vp := data.viewpoint(vid)
		var ys: Array = []
		for hid in vp.get("hotspots", []):
			ys.append(float(data.hotspot(hid)["pos"]["yaw"]))
		for ex in vp.get("exits", []):
			ys.append(float(ex["yaw"]))
		for i in ys.size():
			for j in range(i + 1, ys.size()):
				var d := absf(PanoMath.wrap_yaw(float(ys[i]) - float(ys[j]) + 180.0) - 180.0)
				check(d >= 14.0, "%s: %s° and %s° are %.1f° apart (≥ 14)" % [vid, ys[i], ys[j], d])
		for y0 in range(0, 360, 2):
			var n := 0
			for y in ys:
				if PanoMath.wrap_yaw(float(y) - y0) < 90.0:
					n += 1
			check(n <= 3, "%s: %d points in the window %d…%d°" % [vid, n, y0, y0 + 90])


## QA full-run r1 Н-2 (slice-11-spec 8.2): the grease question closes with the cache (PASS-04), the passage question
## with the way to the tower (PASS-05) — with their pencil notes; before that both stay open.
func test_grease_and_passage_questions_close() -> void:
	for lvl in LEVELS:
		var st := new_state(lvl)
		st.give_question("Q-GREASE")
		st.give_question("Q-PASSAGE")
		check(st.open_questions().has("Q-GREASE") and st.open_questions().has("Q-PASSAGE"), "%s: both open at first" % lvl)
		st.solve("PZ-PASS-04")
		check(not st.open_questions().has("Q-GREASE"), "%s: Q-GREASE closed by PASS-04" % lvl)
		check(st.open_questions().has("Q-PASSAGE"), "%s: Q-PASSAGE still open after PASS-04" % lvl)
		st.solve("PZ-PASS-05")
		check(not st.open_questions().has("Q-PASSAGE"), "%s: Q-PASSAGE closed by PASS-05" % lvl)
		for q in ["Q-GREASE", "Q-PASSAGE"]:
			var notes: Array = data.question(q).get("notes", [])
			check(notes.size() == 1 and st.cond_ok(notes[0].get("when")) and not data.ui(str(notes[0]["text"]), "en").begins_with("["),
				"%s %s: the closing note shows" % [lvl, q])
