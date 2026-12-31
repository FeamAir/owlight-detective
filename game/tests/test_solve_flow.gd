extends TestCase
## After a puzzle is solved (spec 5.7, 13.2): reaction tone, the «Opened» line, the goal plate along the three
## orders of spec 5.7.6, goal texts with text_when, saving last_reaction_tag; GATE-01 lock lines by level.


func _rows(st: GameState, before: Array) -> Array:
	return SolveFlow.toast_lines(st, SolveFlow.goal_toast(st, before, st.active_goals()), "ru")


func _ui(key: String, goal_key: String) -> String:
	return data.ui(key, "ru", {"goal": data.ui(goal_key, "ru")})


func _started(level: String) -> GameState:
	var st := new_state(level)
	st.set_flag("line.DLG-INTRO-026")
	st.set_flag("line.DLG-INTRO-028")
	return st


func test_reaction_tone_rules() -> void:
	eq(SolveFlow.pick_tag(0, ""), "clean", "first reaction of the slice: clean")
	eq(SolveFlow.pick_tag(0, "clean"), "story", "clean → story")
	eq(SolveFlow.pick_tag(1, "clean"), "story", "1 error: never «clean» — its lines say «с первого раза» (QA zone9 r1 М-3)")
	eq(SolveFlow.pick_tag(1, "story"), "after_errors", "1 error after story: not clean, and a tone never repeats")
	eq(SolveFlow.pick_tag(2, "clean"), "after_errors", "≥ 2 errors → after_errors")
	eq(SolveFlow.pick_tag(5, "after_errors"), "story", "never after_errors twice in a row")
	eq(SolveFlow.pick_tag(0, "after_errors"), "clean", "after irony, no errors → clean")
	# five puzzles in a row never repeat a tone and use at least two
	var last := ""
	var tones := {}
	for e in [0, 0, 3, 2, 0]:
		var t := SolveFlow.pick_tag(e, last)
		check(t != last, "tone %s repeated" % t)
		tones[t] = true
		last = t
	check(tones.size() >= 2, "at least two tones over the slice")
	for pz in ["PZ-GATE-01", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"]:
		var n := data.node(pz)
		for tag in ["clean", "story", "after_errors"]:
			var errs := 2 if tag == "after_errors" else 0
			var prev := "clean" if tag == "story" else ""
			var r := SolveFlow.pick_reaction(n, errs, prev)
			eq(r["tag"], tag, "%s %s" % [pz, tag])
			check(data.has_line(r["line"]) and data.line(r["line"])["speaker_id"] == "CLARA", "%s %s is Clara's line" % [pz, tag])


func test_reaction_params_like_logic() -> void:
	var t := SolveFlow.reaction_text("REACT-GATE02-2", "PZ-GATE-02", "normal", "ru", data)
	check(t.contains("двух") and not t.contains("{"), "REACT-GATE02-2 filled like LOGIC-GATE-02: " + t)
	check(not SolveFlow.reaction_text("REACT-GATE02-2", "PZ-GATE-02", "hard", "en", data).contains("{"), "EN filled")
	eq(SolveFlow.reaction_text("REACT-PIER01-1", "PZ-PIER-01", "easy", "ru", data), data.line_text("REACT-PIER01-1", "ru"), "plain reaction")


func test_opened_line() -> void:
	var st := new_state("normal")
	eq(SolveFlow.opened_ids("PZ-GATE-01", st), ["GT-P03"], "GATE-01: the gatehouse")
	eq(SolveFlow.opened_text("PZ-GATE-01", st, "ru"), data.ui("pz.card.opened", "ru", {"list": data.ui("opened.gatehouse", "ru")}), "«Открылось: сторожка»")
	eq(SolveFlow.opened_ids("PZ-GATE-03", st), ["IT-STUDY-KEY", "DOC-TICKET"], "GATE-03: key + the ticket to documents")
	eq(SolveFlow.opened_ids("PZ-PIER-01", st), ["CL-COAT-DRY", "CL-HAT", "DOC-PIER-NOTES"], "PIER-01: K2, K3, notes")
	eq(SolveFlow.opened_ids("PZ-ALLEY-01", st), ["CL-PRINTS", "Q-PRINTS"], "ALLEY-01 normal: + question")
	eq(SolveFlow.opened_ids("PZ-ALLEY-01", new_state("hard")), ["CL-PRINTS"], "ALLEY-01 hard: no question (levels)")
	check(SolveFlow.opened_text("PZ-PIER-01", st, "en").contains(data.ui("card.cl_coat_dry", "en")), "clue named by its card")


## QA full-run r1 С-1: the PASS-05 card said «[opened.gt-p36]». Every puzzle's «Opened» line names each thing in words,
## RU and EN, on every level — no raw key, no missing translation.
func test_opened_line_has_no_raw_keys() -> void:
	for level in ["easy", "normal", "hard"]:
		var st := new_state(level)
		for id in data.node_order:
			if str(data.node(id).get("kind", "")) != "puzzle":
				continue
			for lang in ["ru", "en"]:
				var t := SolveFlow.opened_text(str(id), st, lang)
				check(not t.contains("["), "%s %s %s: «%s»" % [id, level, lang, t])


func test_goal_plate_order_gatehouse_first() -> void:
	# spec 5.7.6, order 1 (normal)
	var st := _started("normal")
	eq(_rows(st, []), [_ui("UI-GOAL-NEW", "goal.g01"), _ui("UI-GOAL-ALSO", "goal.s01")], "step 0: after the tutorial")
	var b := st.active_goals()
	st.solve("PZ-GATE-01")
	st.set_flag("vp.VP-GATE-2")          # goto: Clara walks in
	eq(_rows(st, b), [_ui("UI-GOAL-NEW", "goal.g02")], "step 2: GATE-01 → key")
	b = st.active_goals()
	st.solve("PZ-GATE-03")
	eq(_rows(st, b), [_ui("UI-GOAL-NEW", "goal.g03.where"), _ui("UI-GOAL-ALSO", "goal.s01")], "step 5: key → door + the pier")
	b = st.active_goals()
	st.solve("PZ-PIER-01")
	eq(_rows(st, b), [_ui("UI-GOAL-NEW", "goal.s03.where"), _ui("UI-GOAL-ALSO", "goal.s02.where")], "step 6: gravel first, tape «where»")
	b = st.active_goals()
	st.solve("PZ-ALLEY-01")
	eq(_rows(st, b), [_ui("UI-GOAL-DONE", "goal.s03"), _ui("UI-GOAL-NEXT", "goal.s02.where")], "step 7: done + the tape")
	b = st.active_goals()
	st.solve("PZ-GATE-02")
	eq(_rows(st, b), [_ui("UI-GOAL-DONE", "goal.s02"), _ui("UI-GOAL-NEXT", "goal.g03.where")], "step 8: done + the door")


func test_goal_plate_order_lake_first() -> void:
	# spec 5.7.6, order 2 (normal): the gatehouse not seen yet → S-02 without «where»
	var st := _started("normal")
	var b := st.active_goals()
	st.solve("PZ-PIER-01")
	eq(_rows(st, b), [_ui("UI-GOAL-NEW", "goal.s03.where"), _ui("UI-GOAL-ALSO", "goal.s02")], "step 1")
	b = st.active_goals()
	st.solve("PZ-ALLEY-01")
	eq(_rows(st, b), [_ui("UI-GOAL-DONE", "goal.s03"), _ui("UI-GOAL-NEXT", "goal.g01")], "step 2: → the gatehouse")
	b = st.active_goals()
	st.solve("PZ-GATE-01")
	st.set_flag("vp.VP-GATE-2")
	eq(_rows(st, b), [_ui("UI-GOAL-NEW", "goal.g02")], "step 3")
	eq(SolveFlow.goal_text_key(st, "S-02"), "goal.s02.where", "«Дело»: S-02 now with the tape")
	b = st.active_goals()
	st.solve("PZ-GATE-02")
	eq(_rows(st, b), [_ui("UI-GOAL-DONE", "goal.s02"), _ui("UI-GOAL-NEXT", "goal.g02")], "step 4")
	b = st.active_goals()
	st.solve("PZ-GATE-03")
	eq(_rows(st, b), [_ui("UI-GOAL-NEW", "goal.g03.where")], "step 5: nothing left outside → no «Ещё»")


func test_goal_texts_by_level() -> void:
	var st := _started("hard")
	st.solve("PZ-PIER-01")
	st.set_flag("vp.VP-GATE-2")
	# zone 2 (slice-02-spec 2.3; notebook.yaml engine note v1.4): on hard a goal with text_hard names only «what»
	eq(SolveFlow.goal_text_key(st, "S-03"), "goal.s03.hard", "hard: goals without «where» — text_hard")
	eq(SolveFlow.goal_text_key(st, "S-02"), "goal.s02.hard", "hard: S-02 text_hard")
	var e := _started("easy")
	e.solve("PZ-PIER-01")
	eq(SolveFlow.goal_text_key(e, "S-03"), "goal.s03.where", "easy: «where»")
	eq(SolveFlow.goal_text_key(e, "G-01"), "goal.g01", "no text_when → text")
	eq(SolveFlow.goal_toast(e, e.active_goals(), e.active_goals()), [], "no change → no plate")


func test_flow_state_is_saved() -> void:
	var st := new_state("normal")
	st.intro_done = true
	st.last_reaction_tag = "story"
	st.goals_seen = ["G-01", "S-01"]
	var st2 := GameState.new(data)
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "load")
	eq(st2.last_reaction_tag, "story", "last_reaction_tag saved")
	eq(st2.goals_seen, ["G-01", "S-01"], "goals_seen saved")
	var old := st.to_dict()
	old.erase("last_reaction_tag")
	old.erase("goals_seen")
	var st3 := GameState.new(data)
	eq(st3.from_dict(old), "", "old save loads")
	eq(st3.last_reaction_tag, "", "old save: empty tag")
	eq(st3.goals_seen, null, "old save: goals not known yet")


func test_lock_line_by_level() -> void:
	for c in [["easy", "DLG-GATE-002-E"], ["normal", "DLG-GATE-002-N"], ["hard", "DLG-GATE-002"]]:
		var st := new_state(c[0])
		var r := Interactions.tap_hotspot(st, "HS-GATE-LOCK")
		eq(r["lines"], [c[1]], "%s: first look at the lock" % c[0])
		check(st.has("seen.lock_engraving"), "engraving seen")


## QA full-run r2 С-6 (state side; the screens — smoke_buttons «solved, opened again»): solving any puzzle of any zone
## a second time gives nothing — no item (a spent key never comes back), card, document, snapshot, gate or question.
func test_no_puzzle_rewards_twice() -> void:
	for level in ["easy", "normal", "hard"]:
		var st := new_state(level)
		for id in data.node_order:
			if str(data.node(id).get("kind", "")) != "puzzle":
				continue
			st.solve(str(id))
			for it in st.inventory.duplicate():
				st.remove_item(str(it))        # the rewards spent meanwhile (the study key in its door)
			var before := [st.inventory.duplicate(), st.clues.size(), st.documents.size(), st.snapshots.size(), st.questions.size()]
			var again := st.solve(str(id))
			check(again.is_empty(), "%s %s: solved again gives %s" % [level, id, again])
			eq([st.inventory, st.clues.size(), st.documents.size(), st.snapshots.size(), st.questions.size()], before,
				"%s %s: nothing new the second time" % [level, id])
