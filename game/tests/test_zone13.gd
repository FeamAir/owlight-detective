extends TestCase
## Zone 13 — the finale (slice-13-spec v0.3): the rules of Zone13Puzzles against the values on every level and both
## value profiles — the answer passes, the trap fails; the same answers as the solvers of tools/zone13_data.py (the
## painting's wall E, the rings round the owl's eye, the seven pins, the code of the feathers sunwise, one card per
## statement); the entry, the cards before the screens, Felix, the refutations, the mistakes of the accusation (decision
## 88), the run and the night, the epilogue (E3 for the optional finds, the gift or «Открою в поезде»), the end of the
## game and «Дело закрыто» (a profile mark), the case page of zone 10.

const LEVELS := ["easy", "normal", "hard"]
const PUZZLES := ["PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04", "PZ-OBS-05", "PZ-CASE-05", "PZ-STUDY-07"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func _check(pz: String, lvl: String, ans: Variant) -> Dictionary:
	match pz:
		"PZ-OBS-02":
			return Zone13Puzzles.obs02_check(data, lvl, ans)
		"PZ-OBS-03":
			return Zone13Puzzles.obs03_check(data, lvl, ans["rot"], bool(ans["mirror"]), str(ans["filter"]))
		"PZ-OBS-04":
			return Zone13Puzzles.obs04_check(data, lvl, ans)
		"PZ-OBS-05":
			var a := Zone13Puzzles.obs05_place_check(data, lvl, ans["placed"])
			var b := Zone13Puzzles.obs05_code_check(data, lvl, ans["drums"])
			return {"ok": a["ok"] and b["ok"]}
		"PZ-CASE-05":
			var c := Zone13Puzzles.case05_check(data, lvl, ans["fill"])
			return {"ok": c["ok"] and str(ans["who"]) == Zone13Puzzles.accused(data, lvl)}
		"PZ-STUDY-07":
			return Zone13Puzzles.study07_check(data, lvl, str(ans["sign"]), ans["melody"], ans["dial"])
	return {}


## QA r1 Н-2: the grate of П39 after «Конец зоны 12» but before the entry starts the zone (not a bare move).
func test_grate_before_entry_is_the_entry() -> void:
	var st := GameState.new(data)
	check(not Zone13.entry_by_move(st, "VP-OBS-1"), "before the end of zone 12: no entry by the grate")
	st.set_flag("ev." + str(Zone12.end_cfg(data).get("event", Zone12.END)))
	check(Zone13.entry_by_move(st, "VP-OBS-1"), "after «Конец зоны 12», not entered: the grate is the entry")
	check(not Zone13.entry_by_move(st, "VP-MECH-1"), "only the way up")
	Zone13.enter(st)
	check(not Zone13.entry_by_move(st, "VP-OBS-1"), "once entered: a plain move")


## QA r2 К-r2-2: the pinholes of OBS-03 stand out of the table — contrast at least 3 : 1 (WCAG relative luminance).
func test_pinholes_contrast() -> void:
	var lum := func(c: Color) -> float:
		var f := func(v: float) -> float: return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
		return 0.2126 * f.call(c.r) + 0.7152 * f.call(c.g) + 0.0722 * f.call(c.b)
	var k: float = (lum.call(Zone13PuzzleScreen.PIN_HOLE) + 0.05) / (lum.call(Zone13PuzzleScreen.TABLE_COL) + 0.05)
	check(k >= 3.0, "pinholes on the table %.1f : 1 (≥ 3)" % k)


func test_answers_pass_mistakes_fail() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			for pz in PUZZLES:
				var ok := _check(pz, lvl, Zone13Puzzles.solution(data, pz, lvl))
				check(bool(ok.get("ok", false)), "%s %s %s: the answer passes (%s)" % [prof, lvl, pz, ok])
				var m: Variant = Zone13Puzzles.mistake(data, pz, lvl)
				if m != null:
					check(not bool(_check(pz, lvl, m).get("ok", true)), "%s %s %s: the trap fails" % [prof, lvl, pz]))


func test_obs02_painting_wall() -> void:
	# 18.1: the painting on the west wall faces east — the sign of E (Шестерня); one in test and release (87 п. 3)
	_profiles(func(prof: String) -> void:
		eq(Zone13Puzzles.sign_at(data, "E"), "gear", prof + ": E — Шестерня")
		eq(Zone13Puzzles.obs02_answer(data, "hard"), {"azimuth": "gear", "altitude": 2, "phase": "full"}, prof + ": hard")
		eq(Zone13Puzzles.obs02_answer(data, "easy"), {"azimuth": "gear"}, prof + ": easy — the bearing alone")
		var wall := Zone13Puzzles.obs02_answer(data, "normal")
		wall["azimuth"] = Zone13Puzzles.sign_at(data, "W")
		check(not Zone13Puzzles.obs02_check(data, "normal", wall)["ok"], prof + ": where it hangs (W) fails"))


func test_obs03_rings_and_mirror() -> void:
	var was := data.values_profile
	data.values_profile = "test"
	eq(Zone13Puzzles.obs03_rings(data, "normal"), [["s2"], ["s1", "s3", "s6", "s7"], ["s4", "s5"]], "10.3: the rings by the eye")
	# spec v0.6: the screen reads the distances as data_build does — in heights of the painting, x × 1.411
	data.values_profile = "release"
	eq(Zone13Puzzles.obs03_rings(data, "normal"), [["s1", "s2", "s5"], ["s4", "s6", "s7"], ["s3"]], "v0.6: release rings")
	data.values_profile = was
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			for i in 3:
				var fits: Array = []
				for k in 8:
					if Zone13Puzzles.ring_fits(data, lvl, i, k, true):
						fits.append(k)
				eq(fits, [0], "%s %s ring %d: one turn" % [prof, lvl, i])
			var st := Zone13Puzzles.obs03_start(data, lvl)
			check(not Zone13Puzzles.obs03_check(data, lvl, st, true, "grey")["ok"], "%s %s: the start is not the answer" % [prof, lvl])
			check(not Zone13Puzzles.obs03_check(data, lvl, [0, 0, 0], false, "grey")["ok"], "%s %s: without the second mirror — no" % [prof, lvl])
		check(not Zone13Puzzles.obs03_check(data, "hard", [0, 0, 0], true, "blue")["ok"], prof + " hard: the moon's glass (blue) fails")
		check(Zone13Puzzles.obs03_check(data, "hard", [0, 0, 0], true, "grey")["ok"], prof + " hard: the side's glass (grey)"))


func test_obs04_seven_pins() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var ans := Zone13Puzzles.obs04_answer(data, lvl)
			eq(ans.size(), 7, "%s %s: seven pins" % [prof, lvl])
			eq(Zone13Puzzles.pins(data, lvl).size(), [10, 14, 18][LEVELS.find(lvl)], "%s %s: the count of pins" % [prof, lvl])
		# hard: the true seven carry the window's glints (spec 6.4)
		var glint: Dictionary = data.values("PZ-CHAP-02", "hard").get("glint", {})
		for id in Zone13Puzzles.obs04_answer(data, "hard"):
			var p := Zone13Puzzles.pin(data, "hard", str(id))
			eq(str(p.get("sign", "")), str(glint.get(str(p.get("is", "")), "?")), "%s hard %s: the glint sign" % [prof, id]))


func test_obs05_code_sunwise() -> void:
	# 6.5 / 10.3: test 3 7 7 5 0 2, release 8 8 4 0 6 1; in the order of the feathers' numbers — the trap
	_profiles(func(prof: String) -> void:
		eq(Zone13Puzzles.obs05_code(data, "normal"), [3, 7, 7, 5, 0, 2] if prof == "test" else [8, 8, 4, 0, 6, 1], prof + ": the code")
		eq(Zone13Puzzles.obs05_order(data, "normal"),
			["IT-FEATHER-1", "IT-FEATHER-3", "IT-FEATHER-6", "IT-FEATHER-2", "IT-FEATHER-4", "IT-FEATHER-5"], prof + ": sunwise from the owl")
		var pl := Zone13Puzzles.obs05_placement(data, "normal")
		eq(str(pl.get("N", "")), "IT-SIGNET", prof + ": the signet on N")
		eq(str(pl.get("SW", "")), "IT-WELD-SEAL", prof + ": the seal on SW"))
	eq(Zone13Puzzles.cipher([3, 7, 11, 5, 10, 2]), [3, 7, 7, 5, 0, 2], "9.2")
	eq(Zone13Puzzles.cipher([11, 3]), [], "11 first — unreadable")


func test_case05_pool_and_slots() -> void:
	var st := new_state("hard")
	for c in ["CL-FELIX-STAYED", "CL-CASE04", "CL-PLANS-FR", "CL-GATE-2310"]:
		st.give(c)
	st.give("DOC-WILL")
	var pool := Zone13Puzzles.case05_pool(st)
	check(pool.has("CL-FELIX-STAYED") and pool.has("CL-GATE-2310"), "hard: the cards of the notebook (%s)" % [pool])
	check(not pool.has("CL-CASE04") and not pool.has("DOC-WILL"), "no results of the boards, no documents")
	eq(Zone13Puzzles.case05_pool(st), pool, "hard: the same mix every time")
	var e := new_state("easy")
	e.give("CL-FELIX-STAYED")
	e.give("CL-BELL")
	eq(Zone13Puzzles.case05_pool(e), ["CL-FELIX-STAYED"], "easy: the tray — what is found of it")
	for lvl in LEVELS:
		eq(Zone13Puzzles.case05_slots(data, lvl).size(), [3, 6, 8][LEVELS.find(lvl)], lvl + ": the gaps")
	# 19.1: a true card in the wrong gap fails; the easy reaction of the gap
	var fill := {1: "CL-PLANS-FR", 2: "CL-FELIX-STAYED", 3: "CL-TWO-LEAKS"}
	var r := Zone13Puzzles.case05_check(data, "easy", fill)
	check(not r["ok"] and not r["right"][1] and r["right"][3], "easy: gaps 1, 2 swapped — wrong (%s)" % [r])
	eq(Zone13Puzzles.case05_fb_easy(data, "easy", 2), "FB-CASE05-E-2", "easy: the reaction of gap 2")


func _enter(level: String) -> GameState:
	var st := new_state(level)
	st.set_flag("ev." + Zone12.END)
	return st


func test_entry_and_blocked() -> void:
	var st := _enter("normal")
	st.slice_ended = true
	check(not Zone13.pending_entry(st), "on the «Конец зоны 12» screen — its «Дальше» decides")
	st.slice_ended = false
	check(Zone13.pending_entry(st), "a save after it — zone 13 waits")
	var en := Zone13.enter(st)
	eq(str(en["to"]), "VP-OBS-1", "the observatory")
	eq(Array(en["lines"]), ["DLG-Z13-001"], "Clara's thought")
	check(st.active_goals().has("G-53"), "G-53 (%s)" % [st.active_goals()])
	Zone13.entry_seen(st)
	check(not Zone13.pending_entry(st), "seen — not again")
	eq(Zone13.blocked_line(st, "HS-OBS-SCOPE"), "DLG-OBS-020", "the rings before the eyepiece")
	eq(Zone13.blocked_line(st, "HS-OBS-TABLE"), "DLG-OBS-030", "the table before the bearing")
	eq(Zone13.blocked_line(st, "HS-OBS-GLOBE"), "DLG-OBS-040", "the pins before the table")
	st.solve("PZ-OBS-01")
	eq(Zone13.blocked_line(st, "HS-OBS-SCOPE"), "", "after OBS-01 the rings open")
	eq(Zone13.then_line(st, "DLG-OBS-031"), "", "the glass rod line — hard only")
	var h := _enter("hard")
	eq(Zone13.then_line(h, "DLG-OBS-031"), "DLG-OBS-033", "hard: the glass rod after the table")


func _to_case(level: String) -> GameState:
	var st := _enter(level)
	Zone13.enter(st)
	for c in ["CL-SCOPE-READY", "CL-SCOPE-AIMED", "CL-STARS-MAP", "CL-GLOBE-PINS", "CL-LOCK-SET"]:
		st.give(c)
	for pz in ["PZ-OBS-01", "PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04", "PZ-OBS-05"]:
		st.solve(pz)
	return st


func test_felix_refutation_mistakes() -> void:
	var st := _to_case("normal")
	check(Zone13.felix_ready(st, "PZ-OBS-05"), "Felix after the globe")
	eq(Zone13.felix_lines(data)[0], "DLG-OBS-053", "the steps on the stair first")
	Zone13.felix_done(st)
	check(st.has("ev." + Zone13.FELIX) and Zone13.case_open(st), "the accusation opens")
	check(st.active_goals().has("G-55"), "G-55 (%s)" % [st.active_goals()])
	var r := Zone13.refutation(st, "julian")
	eq(Array(r["lines"]), ["DLG-CASE05-REF-JUL-1", "DLG-CASE05-REF-JUL-2", "FB-CASE05-WHO"], "Julian's refutation")
	eq(Array(r["cards"]), ["CL-DIARY-LAST", "CL-JULIAN-SHELF"], "the cards that clear him")
	eq(Zone13.accusation_mistakes(st), 0, "no mistakes yet")
	st.record_attempt("PZ-CASE-05", false)
	st.record_attempt("PZ-CASE-05", false)
	eq(Zone13.accusation_mistakes(st), 2, "a wrong accused and a wrong sheet")
	eq(int(Zone13.final_stats(st)["mistakes"]), 2, "the final screen counts them on normal too (decision 88)")


func test_run_night_end() -> void:
	var st := _to_case("hard")
	Zone13.felix_done(st)
	st.solve("PZ-CASE-05")
	check(Zone13.runs_ready(st, "PZ-CASE-05"), "Felix runs after the accusation")
	var r := Zone13.felix_runs(st)
	check(st.has("ev.EV-TOWER-LOCK") and st.clues.has("CL-ACCUSED"), "the grilles hold; CL-ACCUSED")
	eq(str(r["video"]), "vid_felix_grate", "the film of the run")
	eq(Array(r["after"]), ["DLG-Z13-RUN-001"], "Clara after the film")
	check(Zone13.night_ready(st) and not Zone13.end_ready(st), "the night next")
	Zone13.night_done(st)
	check(Zone13.end_ready(st), "after the night — the end of the zone")
	Zone13.finish_zone(st)
	check(Zone13.in_epilogue(st) and not Zone13.game_ended(st), "the epilogue")
	var ids: Array = Zone13.epilogue_scenes(st).map(func(s: Dictionary) -> String: return str(s["id"]))
	eq(ids, ["E1", "E2", "E5", "E6"], "no optional find — no E3")
	st.give("CL-WIRE-TUG")
	ids = Zone13.epilogue_scenes(st).map(func(s: Dictionary) -> String: return str(s["id"]))
	eq(ids, ["E1", "E2", "E3", "E5", "E6"], "E3 for the bell wire tug")
	eq(Zone13.optional_lines(st), ["DLG-EPI-OPT-WIRE"], "Martha's line")
	eq(Zone13.final_casepage(st), "nb.casepage.final.nogift", "the box shut — the page without the gift")
	st.solve("PZ-STUDY-07")
	check(st.inventory.has("IT-TARN-LOUPE") and st.documents.has("DOC-GIFT-NOTE"), "the gift: the spectacles and the note")
	eq(Zone13.final_casepage(st), "nb.casepage.final", "the box opened")
	var settings := {"case_closed": false}
	Zone13.game_end(st, settings)
	check(Zone13.game_ended(st) and st.slice_ended and bool(settings["case_closed"]), "the case is closed for the profile")
	check(not Zone13.in_epilogue(st), "no epilogue again")


func test_final_stats_whole_game() -> void:
	var st := new_state("normal")
	var s := Zone13.final_stats(st)
	check(int(s["puzzles_total"]) > 50 and int(s["optional_total"]) > 0, "the whole game counted (%s)" % [s])
	eq(int(s["puzzles"]), 0, "nothing solved")


func test_text_params() -> void:
	var p := Zone13.text_params(data, "normal")
	check(p.has("felix_reg_no") and p.has("telegram_time"), "the numbers of the accusation (%s)" % [p])
	var raw: String = str(data.raw["strings"]["pz.case05.s3"]["ru"])
	check(raw.contains("{felix_reg_no}"), "the text takes the number from values")


func test_zone10_case_page() -> void:
	eq(EndScreen10.casepage_key(new_state("normal")), "nb.casepage.zone10", "zone 10 case page")
	eq(EndScreen10.casepage_key(new_state("hard")), "nb.casepage.zone10.hard", "zone 10 case page, hard")


## QA full-run r1 Н-2 (director): the questions of the call and the number close with the accusation (CASE-05) — no
## earlier answer in zones 12–13 (spec 13 8.1); the closing notes exist in RU and EN and keep the number a parameter.
func test_call_and_number_questions_close_on_case05() -> void:
	for lvl in LEVELS:
		var st := new_state(lvl)
		st.give_question("Q-SEC-CALL")
		st.give_question("Q-REG-NO")
		st.solve("PZ-PASS-04")
		st.solve("PZ-OBS-05")
		check(st.open_questions().has("Q-SEC-CALL") and st.open_questions().has("Q-REG-NO"), "%s: open up to the accusation" % lvl)
		st.solve("PZ-CASE-05")
		check(not st.open_questions().has("Q-SEC-CALL"), "%s: Q-SEC-CALL closed by CASE-05" % lvl)
		check(not st.open_questions().has("Q-REG-NO"), "%s: Q-REG-NO closed by CASE-05" % lvl)
	for q in ["Q-SEC-CALL", "Q-REG-NO"]:
		var qd := data.question(q)
		eq(str(qd.get("closes_on", "")), "solved.PZ-CASE-05", q + ": closes_on")
		var key := str(qd["notes"][0]["text"])
		var s: Dictionary = data.raw.get("strings", {}).get(key, {})
		check(str(s.get("ru", "")) != "" and str(s.get("en", "")) != "", "%s: RU and EN" % key)
	check(str(data.raw.get("strings", {}).get("q.reg_no.closed", {}).get("ru", "")).contains("{felix_reg_no}"), "the number from values")
