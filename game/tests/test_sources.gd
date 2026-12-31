extends TestCase
## Brief 99 (QA full-run r1 Б-1, К-1, К-2, С-4): a source of a later mandatory puzzle that only an optional touch gives
## is handed over at the mandatory step of its room (progression.yaml auto_grant): GameState.solve gives what is still
## missing, with Clara's line, on every level; a touched source is not given twice; an old save is healed on load; the
## test start points get the sources the real way; PASS-04 takes the letters of SEC-02 or the ARCH-04 invoice.


func test_gate03_hands_over_the_gate_tape() -> void:
	for lvl in ["easy", "normal", "hard"]:
		var st := new_state(lvl)
		st.solve("PZ-GATE-01")
		var given := st.solve("PZ-GATE-03")
		check(st.clues.has("CL-GATE-2310") and st.snapshots.has("SNAP-GATE-TAPE"), "%s: the gate tape and its card" % lvl)
		check(given.has("CL-GATE-2310") and given.has("SNAP-GATE-TAPE"), "%s: both toasted (given)" % lvl)
		eq(st.auto_lines, ["DLG-GATE-005-AUTO"], "%s: Clara says what she takes" % lvl)
		eq(st.questions.has("Q-GATE-2310"), lvl != "hard", "%s: the question as the recorder gives it (levels)" % lvl)
		check(data.has_line("DLG-GATE-005-AUTO") and data.line("DLG-GATE-005-AUTO")["text_en"] != null, "RU and EN")
		# the recorder afterwards (QA full-run r2 Н-11): its close-up, no «find» line again, nothing new
		var r := Interactions.tap_hotspot(st, "HS-GATE-RECORDER")
		check(not r["lines"].has("DLG-GATE-005") and r["given"].is_empty() and r["kind"] == "closeup",
			"%s: the recorder later — no find line, nothing twice (%s)" % [lvl, r])


func test_touched_source_is_not_handed_twice() -> void:
	var st := new_state("normal")
	st.solve("PZ-GATE-01")
	Interactions.tap_hotspot(st, "HS-GATE-RECORDER")
	check(st.clues.has("CL-GATE-2310"), "the recorder gives the card")
	var given := st.solve("PZ-GATE-03")
	check(not given.has("CL-GATE-2310") and not given.has("SNAP-GATE-TAPE"), "nothing handed over again")
	eq(st.auto_lines, [], "no line when nothing was skipped")


func test_hall_clock_hands_over_the_painting_and_the_timetable() -> void:
	var st := new_state("hard")
	st.solve("PZ-HALL-01")
	check(st.snapshots.has("SNAP-HALL-PAINTING") and st.snapshots.has("SNAP-BUS-SCHEDULE"), "hard too: both snapshots")
	eq(st.auto_lines, ["DLG-HALL-011-AUTO", "DLG-HALL-012-AUTO"], "a line for each")
	var st2 := new_state("normal")
	Interactions.tap_hotspot(st2, "HS-HALL-PAINTING")
	check(st2.snapshots.has("SNAP-HALL-PAINTING"), "the painting's close-up snaps it")
	st2.solve("PZ-HALL-01")
	eq(st2.auto_lines, ["DLG-HALL-012-AUTO"], "only the skipped timetable")


func test_study_dining_gallery_hand_over() -> void:
	var st := new_state("easy")
	st.solve("PZ-STUDY-03")
	for d in ["DOC-CLIP-001", "DOC-CLIP-002", "DOC-CLIP-003", "DOC-CLIP-004"]:
		check(st.documents.has(d), "STUDY-03: %s in «Документы» (MECH-04 of zone 12)" % d)
	eq(st.auto_lines, ["DLG-STUDY-008-AUTO"], "STUDY-03 line")
	st.solve("PZ-DIN-01")
	check(st.snapshots.has("SNAP-DIN-SEATING"), "DIN-01: the place cards (DIN-02 of zone 11)")
	eq(st.auto_lines, ["DLG-DIN-103-AUTO"], "DIN-01 line")
	st.solve("PZ-GAL-01")
	check(st.snapshots.has("SNAP-GAL-TARN"), "GAL-01: Tarn's portrait (MUS-02 of zone 8)")
	eq(st.auto_lines, ["DLG-GAL-003-AUTO"], "GAL-01 line")


func test_old_save_is_healed_on_load() -> void:
	var st := new_state("normal")
	st.solve("PZ-GATE-01")
	st.solve("PZ-GATE-03")
	st.solve("PZ-HALL-01")
	st.snapshots.erase("SNAP-HALL-PAINTING")          # a save made before brief 99: the hall clock done, no painting
	st.clues.erase("CL-GATE-2310")
	st.snapshots.erase("SNAP-GATE-TAPE")
	var st2 := GameState.new(data, "normal")
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "loads")
	check(st2.snapshots.has("SNAP-HALL-PAINTING"), "healed: the painting")
	check(st2.clues.has("CL-GATE-2310") and st2.snapshots.has("SNAP-GATE-TAPE"), "healed: the gate tape")
	check(not st2.documents.has("DOC-CLIP-001"), "STUDY-03 not solved — no cuttings")
	eq(st2.auto_lines, [], "quietly, no lines on load")


func test_start_points_get_sources_the_real_way() -> void:
	# QA full-run r1 Б-1: the zone 13 start gave the painting by hand, so smoke never saw the hole
	var dbg: Dictionary = data.slice().get("debug", {})
	var found := 0
	for sp in Array(dbg.get("start_points", [])) + Array(dbg.get("test_starts", [])):
		if str(sp.get("id", "")) != "z13_enter":
			continue
		found += 1
		check(not Array(sp.get("give", [])).has("SNAP-HALL-PAINTING"), "z13_enter does not hand the painting over")
		var st := new_state("normal")
		for pz in sp.get("solved", []):
			st.solve(str(pz))
		check(st.snapshots.has("SNAP-HALL-PAINTING"), "z13_enter: the painting from HALL-01")
		check(st.documents.has("DOC-CLIP-001"), "z13_enter: the cutting from STUDY-03")
		check(st.clues.has("CL-GATE-2310") and st.snapshots.has("SNAP-GATE-TAPE"), "z13_enter: the gate tape from GATE-03")
	check(found > 0, "the z13_enter start point is there")


func test_pass04_takes_the_letters_or_the_invoice() -> void:
	var keep_data: GameData = Game.data
	var keep_state: GameState = Game.state
	Game.data = data
	for lvl in ["easy", "normal"]:
		var st := new_state(lvl)
		st.give("SNAP-ARCH-INVOICE")                   # Ф-IV-1 closed by ARCH-04, the safe of SEC-02 skipped (С-4)
		Game.state = st
		var scr := Zone11PuzzleScreen.new().setup("PZ-PASS-04") as Zone11PuzzleScreen
		if lvl == "normal":
			check(not scr.src_shown("CL-GRIMM-LETTERS"), "normal: beside only after «Приложить»")
			check(scr.src_attach_offered(), "normal: the invoice can be put beside")
			st.last_puzzle = "PZ-PASS-04"
			eq(Hints.missing_line_z11(st, "PZ-PASS-04"), "HINT-NAV-PASS04-M-INV", "the hint names the invoice in «Снимки»")
			st.set_flag("attached.PZ-PASS-04.SNAP-ARCH-INVOICE")
			eq(Hints.missing_line_z11(st, "PZ-PASS-04"), "", "attached — no «-M»")
		check(scr.src_shown("CL-GRIMM-LETTERS"), "%s: the invoice serves as the number's source" % lvl)
		eq(scr.pass04_source(), "SNAP-ARCH-INVOICE", "%s: the invoice is drawn beside" % lvl)
		st.give("CL-GRIMM-LETTERS")
		if lvl == "easy":
			eq(scr.pass04_source(), "CL-GRIMM-LETTERS", "both found — the letters first")
		scr.free()
	Game.data = keep_data
	Game.state = keep_state


## QA full-run r2 Н-11: a handed-over source counts as touched — the place cards set seen.placecards, so Martha's
## seating topic comes; the hall painting, the timetable, Tarn's portrait and the cuttings do not say their find again.
func test_handed_over_source_counts_as_touched() -> void:
	var st := new_state("normal")
	st.solve("PZ-DIN-01")
	check(st.has("seen.placecards"), "DIN-01: the place cards count as seen")
	var ids: Array = NpcLogic.topics(st, "KIT").map(func(t: Dictionary) -> String: return str(t["id"]))
	check(ids.has("MARTHA.seating"), "Martha's seating topic is on her menu (%s)" % [ids])
	check(Interactions.tap_hotspot(st, "HS-DIN-PLACECARDS")["lines"].is_empty(), "the cards later: no DLG-DIN-103")
	st.solve("PZ-HALL-01")
	check(not Interactions.tap_hotspot(st, "HS-HALL-PAINTING")["lines"].has("DLG-HALL-011"), "the painting: no find line")
	check(not Interactions.tap_hotspot(st, "HS-HALL-PHONE")["lines"].has("DLG-HALL-012"), "the timetable: no find line")
	st.solve("PZ-GAL-01")
	check(not Interactions.tap_hotspot(st, "HS-GAL-TARN")["lines"].has("DLG-GAL-003"), "Tarn's portrait: no find line")
	st.solve("PZ-STUDY-03")
	check(st.has("seen.hs.HS-STUDY-DESK.clips"), "the cuttings count as seen")
