extends TestCase
## Zone 12 (slice-12-spec v0.2): the rules of Zone12Puzzles against the values on every level and both value profiles —
## the answer passes, a typical mistake fails; the same answers as the solvers of tools/zone12_data.py (the door's
## order from the owl's base, the notes on the wall, the couplings and the wheel, the clock of the cutting, the panel's
## orders, the bells); the entry, the scene with Tarn, the cards before the screens, the bells and П39, the end.

const LEVELS := ["easy", "normal", "hard"]
const PUZZLES := ["PZ-QUIET-01", "PZ-QUIET-02", "PZ-MECH-01", "PZ-MECH-04", "PZ-MECH-03", "PZ-MECH-05"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func _check(pz: String, lvl: String, ans: Variant) -> Dictionary:
	match pz:
		"PZ-QUIET-01":
			return Zone12Puzzles.quiet01_check(data, lvl, ans)
		"PZ-QUIET-02":
			return Zone12Puzzles.quiet02_check(data, lvl, ans)
		"PZ-MECH-01":
			return Zone12Puzzles.mech01_check(data, lvl, ans["couplings"], int(ans["wheel"]))
		"PZ-MECH-04":
			return Zone12Puzzles.mech04_check(data, lvl, int(ans))
		"PZ-MECH-03":
			return Zone12Puzzles.mech03_check(data, lvl, ans)
		"PZ-MECH-05":
			return Zone12Puzzles.mech05_check(data, lvl, ans)
	return {}


func test_answers_pass_mistakes_fail() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			for pz in PUZZLES:
				var ok := _check(pz, lvl, Zone12Puzzles.solution(data, pz, lvl))
				check(bool(ok.get("ok", false)), "%s %s %s: the answer passes (%s)" % [prof, lvl, pz, ok])
				var bad := _check(pz, lvl, Zone12Puzzles.mistake(data, pz, lvl))
				check(not bool(bad.get("ok", true)), "%s %s %s: the mistake fails" % [prof, lvl, pz]))


func test_door_from_owl_base() -> void:
	# 6.1: the base read from above — [s1, s4, s3, s2] (zone12_data.quiet01_answer)
	_profiles(func(prof: String) -> void:
		eq(Zone12Puzzles.quiet01_answer(data, "normal"),
			["key", "wave", "owl", "moon"] if prof == "test" else ["moon", "owl", "wave", "gear"], prof + ": QUIET-01")
		var base := Zone12Puzzles._strs(data.values("IT-OWL", "normal").get("owl_base_signs", []))
		check(not Zone12Puzzles.quiet01_check(data, "normal", base)["ok"], prof + ": the base as it is — the trap fails"))


func test_wall_notes_spec_examples() -> void:
	# 10.1 / 10.2 test values: the decoded lists of the three levels
	var was := data.values_profile
	data.values_profile = "test"
	eq(Zone12Puzzles.quiet02_answer(data, "easy"), [["feather", "down"], ["key", "up"], ["star", "right"]], "easy")
	eq(Zone12Puzzles.quiet02_answer(data, "normal"), [["wave", "up"], ["moon", "right"], ["moon", "right"], ["star", "up"]], "normal")
	eq(Zone12Puzzles.quiet02_answer(data, "hard"),
		[["pendulum", "right"], ["pendulum", "right"], ["owl", "up"], ["wave", "up"], ["key", "down"]], "hard")
	data.values_profile = was
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-QUIET-02", lvl)
			var dec := Zone12Puzzles.quiet02_decode(v.get("lines", []))
			check(bool(dec["ok"]), "%s %s: the notes end with 12" % [prof, lvl])
			eq(dec["actions"], v.get("answer", []), "%s %s: values answer = the decoded notes" % [prof, lvl]))


func test_lock_steps_text() -> void:
	var was := data.values_profile
	data.values_profile = "test"
	var ru := Zone12Puzzles.lock_steps(data, "easy", "ru")
	check(ru.begins_with(data.ui("sign.feather", "ru")) and ru.contains(data.ui("pz.quiet02.act.down", "ru")), "ru: " + ru)
	var en := Zone12Puzzles.lock_steps(data, "easy", "en")
	check(en.contains(data.ui("pz.quiet02.act.right", "en")), "en: " + en)
	data.values_profile = was


func test_frame_couplings_and_wheel() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-MECH-01", lvl)
			eq(Zone12Puzzles.mech01_answer(data, lvl), v.get("answer", []), "%s %s: couplings by the pawls" % [prof, lvl])
			var z := Zone12Puzzles.mech01_wheel(data, lvl)
			check(_ints(v.get("tray", [])).count(z) == 1, "%s %s: the wheel %d once in the tray" % [prof, lvl, z])
			var r := Zone12Puzzles.mech01_check(data, lvl, v.get("answer", []), int(v["gap"]["d"]))
			check(not r["ok"] and not r["wheel_ok"], "%s %s: the trap z = d fails" % [prof, lvl]))


func test_clock_of_the_cutting() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var a := Zone12Puzzles.mech04_answer(data, lvl)
			check(int(a[0]) >= 1 and int(a[0]) <= 12, "%s %s: a 12-hour face (%s)" % [prof, lvl, a])
			var m := int(Zone12Puzzles.solution(data, "PZ-MECH-04", lvl))
			eq(Zone12Puzzles.mech04_face(data, lvl, m), a, "%s %s: the hands reach it" % [prof, lvl])
			check(not Zone12Puzzles.mech04_check(data, lvl, m + 12 * 60 + 60)["ok"], "%s %s: an hour off fails" % [prof, lvl])
			check(Zone12Puzzles.mech04_check(data, lvl, m + 12 * 60)["ok"], "%s %s: a full turn is the same" % [prof, lvl]))


## YAML numbers come through JSON as floats: compare them as ints.
func _ints(a: Variant) -> Array:
	var out: Array = []
	for x in Array(a):
		out.append(int(x))
	return out


func _perms(a: Array) -> Array:
	if a.size() <= 1:
		return [a.duplicate()]
	var out: Array = []
	for i in a.size():
		var rest := a.duplicate()
		var x: Variant = rest.pop_at(i)
		for p in _perms(rest):
			var q: Array = [x]
			q.append_array(p)
			if not out.has(q):
				out.append(q)
	return out


func test_panel_orders_match_solver() -> void:
	# zone12_data: the orders that give the target — test 3 / 3 / 4, release 3 / 3 / 4 (v0.4); the list as-is fails
	var want_n := {"test": {"easy": 3, "normal": 3, "hard": 4}, "release": {"easy": 3, "normal": 3, "hard": 4}}
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var p := Zone12Puzzles.panel(data, lvl)
			var steps: Array = Zone12Puzzles.quiet02_answer(data, lvl).map(func(x: Array) -> String: return str(x[0]))
			var target := Zone12Puzzles.panel_target(data, lvl)
			check(Zone12Puzzles.panel_run(p, steps) != target, "%s %s: the list as it is does not lock" % [prof, lvl])
			var n := 0
			for o in _perms(steps):
				if Zone12Puzzles.panel_run(p, o) == target:
					n += 1
			check(n >= 1, "%s %s: some order locks" % [prof, lvl])
			if want_n.get(prof, {}).has(lvl):
				eq(n, int(want_n[prof][lvl]), "%s %s: orders as the solver" % [prof, lvl]))


## v0.4 (6.7): on hard the wheel's link (under the casing) pushes its lever at each click unless the stop holds it.
func test_panel_wheel_link_hard() -> void:
	_profiles(func(prof: String) -> void:
		var p := Zone12Puzzles.panel(data, "hard")
		var wl: Array = []
		for ln in p["links"]:
			if p["wheels"].has(str(ln["by"][0])):
				wl.append(ln)
		eq(wl.size(), 1, prof + " hard: one link from a wheel")
		if wl.is_empty():
			return
		var w := str(wl[0]["by"][0])
		var t := str(wl[0]["moves"][0])
		var r := Zone12Puzzles.panel_move(p, Zone12Puzzles.panel_start(p), w)
		eq(int(r["state"][t]), 1, "%s hard: a click of %s pushes %s" % [prof, w, t])
		eq(Array(data.values("PZ-MECH-03", "hard").get("cased", [])).map(func(x: Variant) -> int: return int(x)),
			[p["links"].find(wl[0])], prof + " hard: the casing hides the wheel's link"))


func test_panel_ratchet_and_wheels() -> void:
	var p := Zone12Puzzles.panel(data, "normal")
	var st := Zone12Puzzles.panel_start(p)
	var lever := str(p["levers"].keys()[0])
	st = Zone12Puzzles.panel_move(p, st, lever)["state"]
	eq(int(st[lever]), 1, "a lever moves")
	eq(Zone12Puzzles.panel_move(p, st, lever)["state"], st, "a ratchet: not twice")
	var wheel := str(p["wheels"].keys()[0])
	for i in 5:
		st = Zone12Puzzles.panel_move(p, st, wheel)["state"]
	eq(int(st[wheel]), 3, "a wheel stops at 3")


func test_bells_by_melody() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			eq(Zone12Puzzles.mech05_answer(data, lvl), _ints(data.values("PZ-MECH-05", lvl).get("answer", [])),
				"%s %s: the handles of the melody" % [prof, lvl])
			for i in range(1, 6):
				var sh := Zone12Puzzles.handle_shape(data, lvl, i)
				check((sh == "") == (lvl != "easy"), "%s %s: handle %d shape %s (v0.3: shapes on easy only)" % [prof, lvl, i, sh])
			# v0.3: handle k rings the bell (k + shift) of the ring; the bell over a handle's place (normal, hard) is not
			#   the one it rings; the wires are seen on easy and normal, boxed on hard
			var keys := Zone12Puzzles._strs(data.values("PZ-MECH-05", lvl).get("keys", []))
			var ring := Zone12Puzzles.bells_ring(data, lvl)
			eq(ring, Zone12Puzzles._strs(data.values("PZ-MECH-05", lvl).get("bells", [])), "%s %s: the ring = values bells" % [prof, lvl])
			for i in keys.size():
				eq(str(ring[Zone12Puzzles.bell_of(data, lvl, i + 1)]), str(keys[i]), "%s %s: handle %d → its bell" % [prof, lvl, i + 1])
				if lvl != "easy":
					check(str(ring[i]) != str(keys[i]), "%s %s: handle %d not under its bell" % [prof, lvl, i + 1])
			check(Zone12Puzzles.wires_visible(data, lvl) == (lvl != "hard"), "%s %s: the wires" % [prof, lvl])
		eq(Zone12Puzzles.shift(data, "normal"), 2 if prof == "test" else 3, prof + ": the shift (10.1 / 10.2)"))


func _enter(level: String) -> GameState:
	var st := new_state(level)
	st.set_flag("ev." + Zone11.END)
	return st


func test_entry_and_goal() -> void:
	var st := _enter("normal")
	st.slice_ended = true
	check(not Zone12.pending_entry(st), "on the «Конец зоны 11» screen — its «Дальше» decides")
	st.slice_ended = false
	check(Zone12.pending_entry(st), "a save after it — zone 12 waits")
	var en := Zone12.enter(st)
	eq(str(en["to"]), "VP-TOW-LANDING", "the lower landing")
	eq(Array(en["lines"]), ["DLG-Z12-001"], "Clara's thought")
	check(st.active_goals().has("G-50"), "G-50 (%s)" % [st.active_goals()])
	Zone12.entry_seen(st)
	check(not Zone12.pending_entry(st), "seen — not again")
	eq(Zone12.on_enter(st, "VP-MECH-1"), ["DLG-MECH-001", "DLG-MECH-002"], "the mechanism room before Tarn")
	check(Zone12.on_enter(st, "VP-MECH-1").is_empty(), "once")


func test_tarn_scene() -> void:
	for lvl in LEVELS:
		var st := _enter(lvl)
		Zone12.enter(st)
		check(not Zone12.tarn_ready(st, "VP-QUIET-1"), lvl + ": not before the door")
		st.solve("PZ-QUIET-01")
		check(st.gate_open("GT-P37"), lvl + ": QUIET-01 → GT-P37")
		check(not st.active_goals().has("G-50"), lvl + ": G-50 closed")
		check(Zone12.tarn_ready(st, "VP-QUIET-1"), lvl + ": the scene waits in the chamber")
		var lines := Zone12.tarn_lines(st)
		check(lines.has("DLG-QUIET-016") == (lvl != "hard") and lines.has("DLG-QUIET-015-H") == (lvl == "hard"),
			lvl + ": 016 / 015-H by the level")
		var parts := Zone12.tarn_parts(st)
		var got: Array = []
		for part in parts:
			got.append_array(Zone12.tarn_give(st, part["gives"]))
		check(got.has("IT-SIGNET") and got.has("CL-BELL-HOUR") and got.has("CL-TARN-ASK"), lvl + ": the gifts (%s)" % [got])
		eq(str(Array(parts[0]["lines"]).back()), "DLG-QUIET-012", lvl + ": the signet at 012")
		Zone12.tarn_done(st)
		check(st.has("ev." + Zone12.TARN) and st.active_goals().has("G-51"), lvl + ": G-51 (%s)" % [st.active_goals()])
		check(not Zone12.tarn_ready(st, "VP-QUIET-1"), lvl + ": once")
		check(NpcLogic.where(st, "TARN") != "", lvl + ": Tarn stays on the bench")


func test_cards_before_screens() -> void:
	var st := _enter("normal")
	Zone12.enter(st)
	eq(Zone12.blocked_line(st, "HS-MECH-SETDIAL"), "DLG-MECH-040", "the clock before the drive")
	eq(Zone12.blocked_line(st, "HS-MECH-PANEL"), "DLG-MECH-034", "the panel before the drive")
	eq(Zone12.blocked_line(st, "HS-MECH-KEYS"), "DLG-MECH-050", "the bells before the lock")
	st.solve("PZ-MECH-01")
	check(st.clues.has("CL-MECH-RUN"), "MECH-01 → CL-MECH-RUN")
	eq(Zone12.blocked_line(st, "HS-MECH-SETDIAL"), "DLG-MECH-041", "the clock before Tarn's hour")
	eq(Zone12.blocked_line(st, "HS-MECH-PANEL"), "DLG-MECH-033", "the panel before the high lever")
	st.give("CL-BELL-HOUR")
	eq(Zone12.blocked_line(st, "HS-MECH-SETDIAL"), "", "the clock opens")
	check(st.requirements_met(data.node("PZ-MECH-04")), "MECH-04 ready")


func test_bells_p39_and_end() -> void:
	var st := _enter("easy")
	Zone12.enter(st)
	st.give("IT-HOOK-POLE")
	for pz in ["PZ-QUIET-01", Zone12.TARN, "PZ-QUIET-02", "PZ-MECH-01", "PZ-MECH-02", "PZ-MECH-04", "PZ-MECH-03"]:
		if pz == Zone12.TARN:
			Zone12.tarn_done(st)
		else:
			st.solve(pz)
	check(st.active_goals().has("G-52"), "G-52 after the lock (%s)" % [st.active_goals()])
	eq(Zone12.p39(st, "HS-MECH-GRATE").get("line", ""), "DLG-MECH-060", "the grate shut before the bells")
	check(Zone12.p39(st, "HS-MECH-FRAME").is_empty(), "another hotspot — not the grate")
	st.solve(Zone12.MECH05)
	check(Zone12.bells_ready(st, Zone12.MECH05), "the bells wait")
	var b := Zone12.bells(st)
	check(st.gate_open("GT-P39") and str(b["sfx"]) == "sfx.z12.bells", "GT-P39, the sound (%s)" % [b])
	var w := Zone12.p39(st, "HS-MECH-GRATE")
	check(w.has("confirm") and str(w["stay"]) == "DLG-Z12-OPEN-A", "the window «Всё ли собрано?» (%s)" % [w])
	for k in w.get("missing", []):                    # QA С-4: every name is a string, not a raw key
		check(data.raw.get("strings", {}).has(str(k)), "the window names %s by a string" % k)
	Zone12.finish_zone(st)
	check(st.has("ev." + Zone12.END) and not st.active_goals().has("G-52"), "the end of zone 12")
	var s := Zone12.end_stats(st)
	check(int(s["puzzles"]) == 7 and int(s["puzzles_total"]) == 7 and int(s["clues"]) >= 7, "stats (%s)" % [s])


func test_hints_front_of_zone12() -> void:
	var st := _enter("easy")
	Zone12.enter(st)
	eq(str(Hints.front(st)[0]), "PZ-QUIET-01", "the door first")
	st.solve("PZ-QUIET-01")
	eq(str(Hints.front(st)[0]), Zone12.TARN, "then Tarn")


func test_text_params() -> void:
	_profiles(func(prof: String) -> void:
		var p := Zone12.text_params(data, "normal")
		eq(str(p.get("found_at", "")), str(data.values("DOC-CLIP-001", "normal").get("found_at", "")), prof + ": {found_at}"))
