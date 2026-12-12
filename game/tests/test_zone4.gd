extends TestCase
## Zone 4 (slice-04-spec v0.4): the hand-over from zone 3 (no «Конец зоны 3» screen — the supper), the checks of the
## eight puzzles on every level and both value profiles (the answer passes, the typical mistakes give their rule), the
## doctor's scales, П23, the board CASE-02 in both variants (JULIAN.evening heard / not heard), the end and its
## statistics, the numbers of the texts and the built documents.

const PUZZLES := ["PZ-CONS-01", "PZ-CONS-02", "PZ-DOC-01", "PZ-DOC-02", "PZ-GAL-02", "PZ-CONS-03", "PZ-MAZE-01"]


## A state after «Конец зоны 3» (slice_04.yaml debug test_starts z4_enter), before the supper.
func _z4(level: String) -> GameState:
	var st := new_state(level)
	var sp: Dictionary = data.raw["slice4"]["debug"]["test_starts"][0]
	for pz in sp["solved"]:
		st.solve(pz)
	for ev in sp["events"]:
		st.set_flag("ev." + ev)
	for g in sp["give"]:
		st.give(g)
	st.vp = str(sp["vp"])
	NpcLogic.refresh(st)
	return st


func _check(pz: String, level: String, ans: Variant) -> Dictionary:
	var v := data.values(pz, level)
	match pz:
		"PZ-CONS-01":
			return Zone4Puzzles.cons01_check(v, ans)
		"PZ-CONS-02":
			return Zone4Puzzles.cons02_check(v, ans)
		"PZ-DOC-01":
			return Zone4Puzzles.doc01_check(v, ans[0], ans[1])
		"PZ-DOC-02":
			return Zone4Puzzles.doc02_check(v, ans[0], ans[1])
		"PZ-GAL-02":
			return Zone4Puzzles.gal02_check(v, ans)
		"PZ-CONS-03":
			return Zone4Puzzles.cons03_check(v, ans)
		"PZ-MAZE-01":
			return Zone4Puzzles.maze01_check(v, ans)
	return {}


func test_the_answers_pass_and_mistakes_fail_on_every_level_and_profile() -> void:
	var keep := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		for lvl in GameData.LEVELS:
			for pz in PUZZLES:
				var ans: Variant = Zone4Puzzles.solution(data, pz, lvl)
				var r := _check(pz, lvl, ans)
				check(r.get("ok", false), "%s %s %s: the answer passes (%s → %s)" % [prof, lvl, pz, str(ans), str(r)])
				var bad := _check(pz, lvl, Zone4Puzzles.mistake(data, pz, lvl))
				check(not bad.get("ok", true), "%s %s %s: a mistake fails" % [prof, lvl, pz])
				var rules: Array = Array(data.node(pz).get("feedback_rules", [])).map(func(x: Dictionary) -> String: return str(x["when"]))
				check(rules.has(str(bad.get("rule", ""))), "%s %s %s: the rule %s has its feedback" % [prof, lvl, pz, str(bad.get("rule"))])
	data.values_profile = keep


func test_the_gdscript_checks_agree_with_the_solvers() -> void:
	for lvl in GameData.LEVELS:
		var d1 := Zone4Puzzles.doc01_count(data.values("PZ-DOC-01", lvl))
		check(d1["rows"] == ["sleep_strong"], "%s DOC-01: one dose row «на крепкий сон» (%s)" % [lvl, str(d1)])
		var c3 := data.values("PZ-CONS-03", lvl)
		check(Zone4Puzzles.cons03_valves(c3).size() == 12, "%s CONS-03: 12 valves" % lvl)
		var want: Array = Array(c3.get("answer", [])).map(func(x: Variant) -> String: return str(x))
		var got := Zone4Puzzles.cons03_answer(c3)
		want.sort(); got.sort()
		check(want == got, "%s CONS-03: due plants by the rules = values answer (%s / %s)" % [lvl, str(got), str(want)])
		check(Zone4Puzzles.cons03_check(c3, got.slice(1))["rule"] == "dry", "%s CONS-03: a valve short → dry" % lvl)


func test_the_hand_over_starts_the_supper() -> void:
	var st := _z4("normal")
	check(Zone4.pending_entry(st), "after «Конец зоны 3» zone 4 is pending")
	var en := Zone4.enter(st)
	check(Array(en["scene"]).size() == 12 and str(en["frame"]) == "scene_supper", "the supper scene: 12 lines over its frame")
	check(str(en["to"]) == "VP-DIN-1" and Array(en["lines"]).has("DLG-EVE-010"), "after it — the dining room, the clock strikes eight")
	check(st.has("ev.EV-AFTER-SUPPER") and st.gate_open("GT-P08"), "after supper: the garden gate is open")
	check(Zone4.pending_entry(st), "closed during the supper scene → it plays again on load (QA r1 С6)")
	Zone4.supper_seen(st)
	check(not Zone4.pending_entry(st) and Zone4.in_zone(st), "zone 4 entered once")
	check(Zone4.clock_hour(st) == 20, "the hall clock: 20")
	check(NpcLogic.where(st, "DOCTOR") == "cord_liv", "the doctor in the drawing room")
	check(NpcLogic.where(st, "MARTHA") == "kitchen4", "Martha in the kitchen")


func test_p23_opens_the_doctors_room_and_the_scales_give_one_weight() -> void:
	var st := _z4("hard")
	Zone4.enter(st)
	st.set_flag("ev.EV-P23")
	var up := Zone4.update(st)
	check(st.gate_open("GT-P23") and st.has("has_clue.CL-DOC-SLEEP"), "П23: the room and the card (%s)" % str(up))
	Zone4.take_weight(st, 200)
	Zone4.take_weight(st, 500)
	check(Zone4.held_weight(st) == 500 and st.inventory.count("IT-DOC-WEIGHT") == 1, "one weight in hand")
	check(Zone4.scales_level(st, [500]) and not Zone4.scales_level(st, [200, 100]), "hard: the cuckoo weight balances 500")
	Zone4.put_weight_back(st)
	check(Zone4.held_weight(st) == 0 and not st.has("has.IT-DOC-WEIGHT"), "put back")


func test_case02_in_both_variants() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-CASE-02", lvl)
		for heard in [true, false]:
			var own := func(src: String) -> bool: return heard or not src.begins_with("line.")
			var pool := Zone4Puzzles.case02_pool(v, lvl, own)
			var blanks := Zone4Puzzles.case02_blanks(v, own)
			var want_pool: int = {"easy": 19, "normal": 33, "hard": 41}[lvl] - (0 if heard else (1 if lvl == "easy" else 2))
			check(pool.size() == want_pool, "%s heard=%s: pool %d (want %d)" % [lvl, str(heard), pool.size(), want_pool])
			check(blanks.size() == {"easy": 13, "normal": 17, "hard": 18}[lvl] - (0 if heard else 1), "%s heard=%s: blanks" % [lvl, str(heard)])
			var sol: Dictionary = Zone4Puzzles.solution(data, "PZ-CASE-02", lvl, own)
			check(Zone4Puzzles.case02_check(v, lvl, own, sol)["ok"], "%s heard=%s: the report passes" % [lvl, str(heard)])
			for bid in sol:
				check(pool.has(sol[bid]), "%s heard=%s: chip %s is given" % [lvl, str(heard), sol[bid]])
			var bad: Dictionary = sol.duplicate()
			bad["doc_where"] = "in_billiard"
			var r := Zone4Puzzles.case02_check(v, lvl, own, bad)
			check(not r["ok"] and r["rule"] == "p3", "%s: a wrong place of the doctor → paragraph 3 (%s)" % [lvl, str(r)])


func test_the_end_and_its_statistics() -> void:
	var st := _z4("easy")
	Zone4.enter(st)
	check(not Zone4.end_ready(st), "the end waits for CASE-02 and MAZE-01")
	st.solve("PZ-CASE-02")
	st.solve("PZ-MAZE-01")
	check(Zone4.end_ready(st), "CASE-02 + MAZE-01 → the end")
	NpcLogic.refresh(st)
	check(NpcLogic.where(st, "MARTHA") == "hall_end4", "Martha in the hall («Пора спать»)")
	check(NpcLogic.where(st, "DOCTOR") == "", "the doctor went to his room")
	check(Zone4.clock_hour(st) == 22, "the hall clock: 22")
	var u := Zone4.end_unsolved(st)
	check(not u["all_done"] and Array(u["rooms"]).size() > 0, "bonuses left are listed by rooms on easy")
	check(Zone4.night_frames(data).size() == 3, "Night 1: three frames")
	Zone4.finish_zone(st)
	check(st.has("ev.EV-ZONE4-END"), "the end event")
	var s := Zone4.end_stats(st)
	check(int(s["puzzles"]) == 2 and int(s["puzzles_total"]) == 8, "stats: 2 of 8 (%s)" % str(s))


func test_texts_take_their_numbers_from_values() -> void:
	var tr := func(k: String, p: Dictionary) -> String: return data.ui(k, "ru", p)
	for lvl in GameData.LEVELS:
		var p := Zone4.text_params(data, lvl)
		check(p.has("bag_out") and p.has("vial_reading") and p.has("received"), "%s: params" % lvl)
		var j := Zone4.journal_text(data, lvl, tr)
		check(not j.contains("{") and j.contains(str(p["vial_reading"])), "%s: the journal is filled" % lvl)
		var k := Zone4.kit_table_text(data, lvl, tr)
		check(not k.contains("{"), "%s: the prescriptions are filled" % lvl)
		var sch := Zone4.schedule_text(data, lvl, tr)
		check(not sch.contains("{") and sch.split("\n").size() == 9, "%s: the watering chart has 9 rows" % lvl)


# ------------------------------------------------------------ QA zone 4 blockout r1

func test_cons02_field_is_shuffled_and_the_sheets_are_alike() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-CONS-02", lvl)
		var field := Zone4Puzzles.cons02_field(v, hash("PZ-CONS-02" + lvl))
		check(field.size() == Zone4Puzzles.cons02_pieces(v).size(), "%s CONS-02: every piece is in the field" % lvl)
		check(field != Zone4Puzzles.cons02_pieces(v) and Zone4Puzzles.cons02_field_ok(field),
			"%s CONS-02: the field order tells nothing (К2): %s" % [lvl, str(field)])
		check(field == Zone4Puzzles.cons02_field(v, hash("PZ-CONS-02" + lvl)), "%s CONS-02: the same field after a reload" % lvl)
		# the paper A on the second backing sheet and B on the first — as good as the other way round
		var ans: Dictionary = Zone4Puzzles.solution(data, "PZ-CONS-02", lvl)
		var swapped := {}
		for p in ans:
			var pl: Dictionary = Dictionary(ans[p]).duplicate()
			pl["sheet"] = "b" if str(pl["sheet"]) == "a" else "a"
			swapped[p] = pl
		check(Zone4Puzzles.cons02_check(v, swapped)["ok"], "%s CONS-02: the sheets are alike" % lvl)


func test_the_legend_text_by_level() -> void:
	var tr := func(k: String, p: Dictionary) -> String: return data.ui(k, "ru", p)
	var e := MazeLegendView.text_lines(data, "easy", tr)
	check(e.size() == 5 and str(e[0]) == data.ui("doc.maze.legend.rule", "ru") and str(e[1]).begins_with("1 — ")
		and str(e[3]).begins_with("3 — ") and str(e[4]) == data.ui("doc.maze.legend.more", "ru"),
		"easy: the rule, three rows «n — sign», «дальше» (%s)" % str(e))
	var n := MazeLegendView.text_lines(data, "normal", tr)
	check(n.size() == 1, "normal: the rule only — the numbers come from the «Знаки» page (%s)" % str(n))
	var h := MazeLegendView.text_lines(data, "hard", tr)
	check(h.size() == 2 and str(h[1]) == data.ui("doc.maze.legend.upside", "ru"), "hard: the rule and the upside-down sign")
	for lvl in GameData.LEVELS:
		check(not "\n".join(MazeLegendView.text_lines(data, lvl, tr)).contains("{"), "%s: the legend is filled" % lvl)


func test_the_watering_chart_ticks_end_yesterday() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-CONS-03", lvl)
		var t := Zone4Puzzles.cons03_ticks(v)
		var last := 0
		for p in t:
			for d in t[p]:
				last = maxi(last, int(d))
				check(int(d) < int(v.get("today", 15)), "%s: no tick on today" % lvl)
		check(last == int(v.get("today", 15)) - 1, "%s: the ticks go up to the 14th (С2): %d" % [lvl, last])
	var hv := data.values("PZ-CONS-03", "hard")
	var ht := Zone4Puzzles.cons03_ticks(hv)
	check(Array(ht[4]).max() == 13 and Array(ht[9]).max() == 14, "hard: the last ticks of 4 and 9 are those of values")


func test_zone4_hints_queue() -> void:
	for lvl in GameData.LEVELS:
		var st := _z4(lvl)
		Zone4.enter(st)
		var fr := Hints.front(st)
		check(not fr.is_empty() and str(fr[0]) == "EV-P23", "%s: after supper — the doctor first (%s)" % [lvl, str(fr)])
		for id in fr:
			check(int(data.node(str(id)).get("zone", 0)) == 4, "%s: only zone 4 in the queue (%s)" % [lvl, str(id)])
		check(str(Hints.select(st)["line"]).begins_with("HINT-NAV-P23"), "%s: the line of П23" % lvl)
		# everything but the end: Martha
		for id in ["EV-P23"]:
			st.set_flag("ev." + id)
		for pz in ["PZ-DOC-01", "PZ-CONS-01", "PZ-CONS-02", "PZ-GAL-02", "PZ-MAZE-01", "PZ-CASE-02"]:
			st.solve(pz)
		fr = Hints.front(st)
		check(str(fr[0]) == "EV-NIGHT1", "%s: then Martha (%s)" % [lvl, str(fr)])
		check(Hints.select(st)["line"] == "HINT-NAV-END4-P1", "%s: «Поздно. Марта ждёт в холле»" % lvl)
	var st2 := _z4("normal")
	Zone4.enter(st2)
	st2.set_flag("ev.EV-P23")
	st2.solve("PZ-DOC-01")
	st2.solve("PZ-CONS-01")
	st2.solve("PZ-CONS-02")
	var s2 := Hints.front(st2)
	check(str(s2[0]) in ["PZ-GAL-02", "PZ-CONS-03"], "the key to the signs before the maze (%s)" % str(s2))
	check(s2.find("PZ-MAZE-01") < s2.find("PZ-CASE-02"), "the maze before the board")


func test_opened_names_of_zone4_gates() -> void:
	for g in ["GT-P11", "GT-MAZE"]:
		var n := SolveFlow.opened_name(g, data, "ru")
		check(not n.begins_with("opened."), "%s has a name in «Открылось» (N1): %s" % [g, n])


## QA zone4-blockout-r1 Н11 / Н12 (slice-04-texts 13.1, 1): every zone 4 puzzle has its pz.title (RU and EN) for its
## screen; after the supper the place cards say DIN-110, not DIN-103.
func test_zone4_titles_and_place_cards_after_supper() -> void:
	for pz in ["PZ-CONS-01", "PZ-CONS-02", "PZ-DOC-01", "PZ-DOC-02", "PZ-GAL-02", "PZ-CONS-03", "PZ-MAZE-01"]:
		for lang in ["ru", "en"]:
			var t := data.ui("pz.title." + pz, lang)
			check(t != "" and not t.begins_with("["), "pz.title.%s %s: %s" % [pz, lang, t])
	var st := _z4("normal")
	st.set_flag("ev.EV-SUPPER")
	var r := Interactions.tap_hotspot(st, "HS-DIN-PLACECARDS")       # first look after the supper
	check(r["lines"].has("DLG-DIN-110") and not r["lines"].has("DLG-DIN-103"), "place cards after supper: %s" % str(r["lines"]))
	var st2 := _z4("normal")
	st2.flags.erase("ev.EV-SUPPER")
	var r0 := Interactions.tap_hotspot(st2, "HS-DIN-PLACECARDS")     # seen before the supper: DIN-103
	if not st2.has("ev.EV-SUPPER"):
		check(r0["lines"].has("DLG-DIN-103") and not r0["lines"].has("DLG-DIN-110"), "place cards before supper: %s" % str(r0["lines"]))
		st2.set_flag("ev.EV-SUPPER")
		var r1 := Interactions.tap_hotspot(st2, "HS-DIN-PLACECARDS")
		check(r1["lines"].has("DLG-DIN-110"), "seen before, looked again after supper: %s" % str(r1["lines"]))
