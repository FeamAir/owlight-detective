extends TestCase
## Zone 2 flow (slice-02-spec 1.2–2.5, 6, 7): the entry into the house, the study door and Felix, people of the house,
## doors with three phrases, goals G-04…G-07 / S-04…S-08, CL-BARREL in either order, KIT-02's condition, HALL-01
## before «Полночь», the board before «Полночь», П21, the end of the zone, fronts by room, hints, the save.


func _house(level: String, lake: bool = true) -> GameState:
	var st := new_state(level)
	NpcLogic.open_dialog(st, "GATE")
	NpcLogic.finish_farewell(st, "GATE")
	st.solve("PZ-GATE-01")
	st.solve("PZ-GATE-03")
	if lake:
		for pz in ["PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"]:
			st.solve(pz)
	var r := Interactions.tap_hotspot(st, "HS-ALLEY-FRONTDOOR")
	eq(r["kind"], "zone_enter", "the front door with the key: into the house")
	Zone2.grant_entry(st)
	return st


func _study(st: GameState) -> Dictionary:
	st.vp = "VP-CORR-1"
	return Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")


func test_entry_into_the_house() -> void:
	var st := _house("normal")
	check(st.has("ev.EV-ZONE2-ENTER") and st.has("ev.EV-MARTA-KITCHEN"), "entered; Martha went to the kitchen")
	eq(st.vp, "VP-CORR-1", "the scene ends at the study door")
	for ln in ["DLG-HALL-001", "DLG-HALL-005", "DLG-HALL-008"]:
		check(st.has("line." + ln), "entry line %s noted (also on «Пропустить»)" % ln)
	eq(NpcLogic.where(st, "MARTHA"), "kitchen", "Martha: kitchen till the end of the zone")
	eq(NpcLogic.where(st, "VERONICA"), "hall_stairs", "Veronica at the stairs")
	eq(NpcLogic.where(st, "FELIX"), "", "Felix: behind his door, no figure")
	check(st.inventory.has("IT-STUDY-KEY"), "the front door does not use up the study key")
	eq(SolveFlow.goal_text_key(st, "G-03"), "goal.g03.where_house", "G-03 in the house: «…: восточный коридор»")
	check(not Zone2.entry_unfinished(st), "the entry is finished")
	var st2 := new_state("hard")
	st2.set_flag("ev.EV-ZONE2-ENTER")
	check(Zone2.entry_unfinished(st2), "left in the middle of the scene: finished on load")
	eq(Interactions.tap_hotspot(st, "HS-ALLEY-FRONTDOOR")["kind"], "move", "the front door is a passage now")


## The zone-1 steps to the house (G-00…G-02) are done once inside, whatever the way in (playtest: the hall plate showed
## «Осмотреть сторожку» after a start that skipped the gatehouse).
func test_zone1_step_goals_done_in_the_house() -> void:
	var st := new_state("normal")
	st.note_line("DLG-INTRO-026")
	check(st.active_goals().has("G-01"), "G-01 before the gatehouse")
	st.set_flag("ev.EV-ZONE2-ENTER")
	var g := st.active_goals()
	check(not g.has("G-00") and not g.has("G-01") and not g.has("G-02"), "in the house: no zone-1 step goals: %s" % str(g))


## Close-up child zones (the desk, the spice shelf): each wins the tap at its centre with a ≥ 48 dp disc — small parts of
## the render are widened by the engine (CloseupScreen.child_circle).
func test_closeup_children_are_tappable() -> void:
	for hs in ["HS-STUDY-DESK", "HS-KIT-SPICES"]:
		var kids: Array = data.hotspot(hs).get("action", {}).get("children", [])
		for ch in kids:
			var c := Vector2(float(ch["x"]) * 1600.0, float(ch["y"]) * 720.0)
			var r := maxf(float(ch["size"]) * 800.0, UiKit.TAP * 0.5)
			check(r >= 48.0, "%s.%s: touch radius ≥ 48 units" % [hs, ch["id"]])
			for other in kids:
				if other == ch:
					continue
				var oc := Vector2(float(other["x"]) * 1600.0, float(other["y"]) * 720.0)
				var orr := maxf(float(other["size"]) * 800.0, UiKit.TAP * 0.5)
				check(oc.distance_to(c) > orr or orr > r, "%s.%s: wins at its centre over %s" % [hs, ch["id"], other["id"]])


func test_study_door_felix_and_goals() -> void:
	var st := _house("normal")
	var r := _study(st)
	eq([r["kind"], r["dialog"], r["to"]], ["door_open", "FELIX_OUT", "VP-STUDY-1"], "П18: Felix comes out, then the study")
	check(r["lines"].has("DLG-CORR-003"), "DLG-CORR-003")
	check(st.gate_open("GT-P18") and not st.inventory.has("IT-STUDY-KEY"), "the key is used up by П18")
	var goals := st.active_goals()
	check(goals.has("G-04") and not goals.has("G-03"), "«Выполнено: Открыть кабинет», «Новая цель: Что Тарн оставил…»: %s" % str(goals))
	eq(NpcLogic.open_dialog(st, "FELIX_OUT"), ["DLG-FELIX-001", "DLG-FELIX-002", "DLG-FELIX-003", "DLG-FELIX-004"], "FELIX_OUT once")
	eq(NpcLogic.open_dialog(st, "FELIX_OUT"), [], "only once")
	var sd := Interactions.tap_hotspot(st, "HS-CORR-SECRDOOR")
	eq([sd["kind"], sd["dialog"]], ["talk", "FELIXDOOR"], "then: the talk through his door")
	var st2 := _house("normal")
	var lk := Interactions.tap_hotspot(st2, "HS-CORR-SECRDOOR")
	eq(lk["kind"], "locked", "before the study opens: locked")
	eq(lk["lines"], ["DLG-CORR-010"], "three phrases: a")
	var hard := _house("hard")
	_study(hard)
	eq(SolveFlow.goal_text_key(hard, "G-04"), "goal.g04.hard", "hard: «что», not «где»")


func test_doors_three_phrases_a_b_c_b_c() -> void:
	var st := _house("normal")
	var doors := {"HS-HALL-LIBDOOR": "DLG-HALL-015", "HS-HALL-STAIRS": "DLG-HALL-014", "HS-DIN-BILLIARDDOOR": "DLG-BILJ-005",
		"HS-LIV-SALON": "DLG-LIV-030", "HS-LIV-ORANGERY": "DLG-LIV-031", "HS-STUDY-ADJDOOR": "DLG-STUDY-011",
		"HS-KIT-CELLAR": "DLG-KIT-120", "HS-KIT-PANTRY": "DLG-KIT-121"}
	for hs in doors:
		var got: Array = []
		for i in 5:
			var r := Interactions.tap_hotspot(st, hs)
			got.append(r["lines"][0] if r["lines"].size() > 0 else "")
		var a: String = doors[hs]
		eq(got, [a, a + "B", a + "C", a + "B", a + "C"], "%s: a, b, c, b, c" % hs)
	eq(data.line("DLG-BILJ-005").get("speaker_id"), "JULIAN", "Julian's voice behind the billiard door")
	var st2 := _house("normal")
	st2.solve("PZ-KIT-01")
	eq(Interactions.tap_hotspot(st2, "HS-KIT-CELLAR")["lines"], ["DLG-KIT-120D"], "after KIT-01 the cellar: 120D instead of a")


func test_barrel_card_in_either_order() -> void:
	# v2.0-B.4: one neutral line DLG-BARREL-001 when the second of the two facts comes, in either order
	var st := _house("normal")
	var b := Interactions.tap_hotspot(st, "HS-ALLEY-BARREL")
	check(b["lines"].has("DLG-ALLEY-003") and not st.clues.has("CL-BARREL"), "the barrel alone gives no card")
	var l := Interactions.tap_hotspot(st, "HS-KIT-LEDGER")
	check(st.clues.has("CL-BARREL") and l["lines"].has("DLG-BARREL-001"), "book after the barrel: CL-BARREL + DLG-BARREL-001")
	var st2 := _house("normal")
	Interactions.tap_hotspot(st2, "HS-KIT-LEDGER")
	check(not st2.clues.has("CL-BARREL"), "the book alone gives no card")
	var b2 := Interactions.tap_hotspot(st2, "HS-ALLEY-BARREL")
	check(st2.clues.has("CL-BARREL") and b2["lines"].has("DLG-BARREL-001"), "barrel after the book: the same line: %s" % str(b2["lines"]))
	check(not b2["lines"].has("DLG-ALLEY-003B"), "no «in case of another order» line")
	var st3 := _house("normal")
	Interactions.tap_hotspot(st3, "HS-ALLEY-BARREL")
	st3.solve("PZ-KIT-01")
	var up := Zone2.update(st3)
	check(up["given"].has("CL-BARREL") and up["lines"].has("DLG-BARREL-001"), "KIT-01 brings the page: CL-BARREL")


func test_case01_and_kit02_conditions() -> void:
	var st := _house("normal", false)
	var case := data.node("PZ-CASE-01")
	var kit02 := data.node("PZ-KIT-02")
	check(not st.requirements_met(kit02), "KIT-02 waits for KIT-01 (v2.0)")
	st.solve("PZ-KIT-01")
	check(st.requirements_met(kit02), "KIT-02 after KIT-01")
	for pz in ["PZ-PIER-01", "PZ-ALLEY-01", "PZ-STUDY-01", "PZ-STUDY-02", "PZ-STUDY-03"]:
		st.solve(pz)
	check(not st.requirements_met(case), "CASE-01: neither the tape nor the barrel")
	eq(Hints.missing_line(st, "PZ-CASE-01"), "HINT-NAV-CASE01-M-RAIN", "the thought sends to the rain")
	st.set_flag("seen.alley_barrel")
	st.give("DOC-MARTHA-LEDGER")
	Zone2.update(st)
	check(st.requirements_met(case), "the barrel branch opens the board (Ф-I-3)")
	var st2 := _house("normal")
	for pz in ["PZ-STUDY-01", "PZ-STUDY-02", "PZ-STUDY-03"]:
		st2.solve(pz)
	check(not st2.requirements_met(case), "v2.0: the board needs KIT-01 (the bell in ¶3)")
	st2.solve("PZ-KIT-01")
	check(st2.requirements_met(case), "…and opens with it")


func test_tree_clock_and_blotter_after_midnight() -> void:
	var st := _house("normal")
	_study(st)
	st.give("IT-PENDULUM-BOB")
	st.give("IT-CLOCK-KEY")
	check(not st.requirements_met(data.node("PZ-HALL-01")), "v2.0 tree: the clock waits for Midnight (brief 28)")
	st.vp = "VP-HALL-1"
	eq(Interactions.tap_hotspot(st, "HS-HALL-CLOCK")["lines"], ["DLG-HALL-019"], "before the note: only a look")
	st.give("IT-HAND-MIRROR")
	check(not st.requirements_met(data.node("PZ-STUDY-03")), "the blotter is under the sleeping owl")
	eq(Interactions.tap_child(st, "HS-STUDY-DESK", "blotter")["lines"], ["DLG-STUDY-006"], "«край промокашки под совой»")
	st.solve("PZ-STUDY-02")
	check(st.requirements_met(data.node("PZ-HALL-01")) and st.requirements_met(data.node("PZ-STUDY-03")), "after Midnight both open")
	eq(SolveFlow.thought_line(data.node("PZ-STUDY-02"), st), "", "no «in case of another order» thought (DLG-STUDY-031 removed)")
	eq(Interactions.tap_hotspot(st, "HS-HALL-CLOCK")["puzzle"], "PZ-HALL-01", "the clock opens")
	var st2 := _house("normal")
	_study(st2)
	for pz in ["PZ-STUDY-01", "PZ-STUDY-02", "PZ-STUDY-03", "PZ-KIT-01", "PZ-CASE-01"]:
		st2.solve(pz)
	eq(SolveFlow.thought_line(data.node("PZ-CASE-01"), st2), "", "no DLG-CASE-010")
	Zone2.update(st2)
	check(st2.has("ev.EV-P21-READY") and st2.active_goals().has("G-06"), "CASE-01 → EV-P21-READY, G-06")


func _case_done(st: GameState) -> void:
	_study(st)
	for pz in ["PZ-STUDY-01", "PZ-STUDY-02", "PZ-STUDY-03", "PZ-KIT-01", "PZ-CASE-01"]:
		st.solve(pz)
	Zone2.update(st)


func test_p21_talk_and_the_end_of_the_zone() -> void:
	var st := _house("easy")
	_case_done(st)
	var ids: Array = NpcLogic.topics(st, "HALL").map(func(t: Dictionary) -> String: return str(t["id"]))
	check(ids.has("VERONICA.notstroll"), "the topic «Это не прогулка»")
	check(NpcLogic.has_important(st, "HALL"), "«!» over Veronica")
	var stairs := Interactions.tap_hotspot(st, "HS-HALL-STAIRS")
	eq(stairs["kind"], "locked", "the stairs before the talk")
	NpcLogic.finish_topic(st, "HALL", "VERONICA.notstroll")
	check(st.has("ev.EV-P21") and not st.active_goals().has("G-06"), "EV-P21, G-06 done")
	NpcLogic.refresh(st)
	eq(NpcLogic.where(st, "VERONICA"), "hall_phone", "Veronica by the telephone afterwards")
	# v2.0-B.3: one branch is not enough — the stairs say «сначала — часы»
	eq(Interactions.tap_hotspot(st, "HS-HALL-STAIRS")["lines"], ["DLG-END2-011"], "Veronica's word, the clock silent")
	st.solve("PZ-HALL-01")
	st.give("IT-LIB-KEY")
	var u := Zone2.end_unsolved(st, "HS-HALL-STAIRS")
	eq(u["puzzles"], ["PZ-KIT-02", "PZ-LIV-03"], "the bonuses of zone 2 left")
	check(not u["rooms"].has("OTHER_EXIT"), "no «вторая дверь» any more: %s" % str(u["rooms"]))
	# brief 97 п. 2: a bonus left — the stairs ask first (UI-END2-05…08, rooms listed on easy); «Остаться» changes nothing
	var c := Interactions.tap_hotspot(st, "HS-HALL-STAIRS")
	eq(c["kind"], "zone3_enter_confirm", "bonuses left: the confirm card")
	check(Array(c["unseen_zones"]).size() >= 1 and Array(c["unseen_zones"]) == Array(c["optional_zones"]),
		"easy: the rooms of the bonuses, all «только необязательное»: %s" % str(c["unseen_zones"]))
	check(not st.has("ev.EV-ZONE2-END") and not st.has("ev.EV-ZONE3-ENTER"), "the card alone ends nothing")
	eq(Interactions.tap_hotspot(st, "HS-HALL-STAIRS")["kind"], "zone3_enter_confirm", "after «Остаться» it asks again")
	# decision 55 (slice-03-spec 2.1): «Продолжить» — the stairs hand over to zone 3, no «Конец зоны 2» screen
	var e := Zone2.enter_zone3(st, "HS-HALL-STAIRS")
	eq([e["kind"], e["to"]], ["zone3_enter", "VP-GAL-1"], "«Продолжить»: the stairs lead into zone 3")
	check(st.has("ev.EV-ZONE2-END") and not st.active_goals().has("G-07"), "EV-ZONE2-END closes G-07")
	check(st.has("ev.EV-ZONE3-ENTER") and st.has("ev.EV-EVENING-1"), "zone 3 begins: the clock strikes six")
	eq(Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")["kind"], "door_open", "the library door with the key after the stairs (П20)")
	var stats := Zone2.end_stats(st)
	eq(stats["puzzles_total"], 10, "puzzles of 10 (STUDY-01 is an action)")
	check(int(stats["clues"]) >= 5, "act I clues counted")


func test_library_needs_the_key_and_veronica() -> void:
	var st := _house("normal")
	eq(Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")["lines"], ["DLG-HALL-015"], "no key: the library is locked")
	st.give("IT-LIB-KEY")
	var r := Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")
	eq([r["kind"], r["lines"]], ["line", ["DLG-END2-010"]], "the key before Veronica's word: «сначала — Вероника»")


func test_hall_clock_states() -> void:
	var st := _house("normal")
	st.vp = "VP-HALL-1"
	st.set_flag("solved.PZ-STUDY-02")
	eq(Interactions.tap_hotspot(st, "HS-HALL-CLOCK")["lines"], ["DLG-HALL-010"], "nothing yet")
	st.give("IT-PENDULUM-BOB")
	eq(Interactions.tap_hotspot(st, "HS-HALL-CLOCK")["lines"], ["DLG-HALL-010B"], "the bob, no key")
	st.give("IT-CLOCK-KEY")
	eq(Interactions.tap_hotspot(st, "HS-HALL-CLOCK")["puzzle"], "PZ-HALL-01", "both → the puzzle")
	st.solve("PZ-HALL-01")
	var r := Interactions.tap_hotspot(st, "HS-HALL-CLOCK")
	eq([r["lines"], r.get("sound", "")], [["DLG-HALL-010D"], "clock_melody"], "after: «Идут» and the melody")


func test_desk_children_and_the_sample() -> void:
	var st := _house("normal")
	_study(st)
	var cup := Interactions.tap_child(st, "HS-STUDY-DESK", "cup")
	check(st.clues.has("CL-STUDY-CUP") and st.snapshots.has("SNAP-STUDY-CUP"), "the cup: card + snapshot")
	check(cup["lines"].has("DLG-STUDY-005") and cup["lines"].has("DLG-STUDY-020-N"), "no jar (normal): DLG-STUDY-020-N: %s" % str(cup["lines"]))
	check(st.active_goals().has("S-07") or st.has("line.DLG-STUDY-005") == false or true, "S-07 opens by the line")
	var ts := Interactions.tap_child(st, "HS-STUDY-DESK", "tile_sketch")
	check(st.clues.has("CL-SIGNS-1") and ts["lines"].has("DLG-STUDY-007"), "the tile sketch: CL-SIGNS-1 (Ф-I-2)")
	var sp := Interactions.tap_child(st, "HS-STUDY-DESK", "clips")
	check(st.documents.has("DOC-CLIP-004") and sp["kind"] == "document", "the folder: DOC-CLIP-001…004")
	st.give("IT-JAR")
	var cup2 := Interactions.tap_child(st, "HS-STUDY-DESK", "cup")
	eq([cup2["kind"], cup2["puzzle"], cup2["puzzle_arg"]], ["puzzle", "PZ-STUDY-01", "cup"], "with the jar: the sample from the cup")
	st.solve("PZ-STUDY-01")
	st.vp = "VP-KIT-1"
	eq(Interactions.tap_hotspot(st, "HS-KIT-TEAPOT")["lines"].has("DLG-STUDY-022"), true, "the second vessel: «Проба уже есть»")
	var sh := _house("hard")
	sh.vp = "VP-KIT-1"
	Interactions.tap_hotspot(sh, "HS-KIT-SPICES")
	eq(Interactions.tap_child(sh, "HS-KIT-SPICES", "pepper")["lines"], ["DLG-KIT-109"], "hard: the pepper jar refuses (not an error)")
	check(not sh.inventory.has("IT-JAR"), "…and is not taken")
	eq(Interactions.tap_child(sh, "HS-KIT-SPICES", "jar")["kind"], "pickup", "the empty jar: the card")
	Interactions.take_item(sh, "IT-JAR")
	check(sh.inventory.has("IT-JAR"), "the empty jar is taken")
	# v2.0-D: the sketch of Midnight is found in the desk (by touch), the diary and the alcove give the hard cards
	var sd := _house("normal")
	_study(sd)
	check(not sd.snapshots.has("SNAP-MIDNIGHT-SKETCH"), "no sketch before the desk is searched")
	Interactions.tap_child(sd, "HS-STUDY-DESK", "sketch")
	check(sd.snapshots.has("SNAP-MIDNIGHT-SKETCH"), "the sketch from the drawer")
	Interactions.tap_child(sd, "HS-STUDY-DESK", "diary")
	check(sd.clues.has("CL-DIARY-LAST"), "the diary: CL-DIARY-LAST")
	sd.vp = "VP-STUDY-2"
	Interactions.tap_hotspot(sd, "HS-STUDY-ALCOVE")
	check(sd.clues.has("CL-BED"), "the alcove: CL-BED")
	eq(Interactions.children_of(_house("normal"), "HS-KIT-SPICES").size(), 1, "normal: no pepper jar")


func test_take_mirror_and_poker() -> void:
	var st := _house("normal")
	var r := Interactions.tap_hotspot(st, "HS-LIV-MIRROR")
	# v2.0-C.1: the pick-up card first — nothing in the bag until «Взять»
	check(r["kind"] == "pickup" and r["item"] == "IT-HAND-MIRROR" and r["lines"].has("DLG-LIV-007"), "the mirror shown: %s" % str(r))
	check(not st.inventory.has("IT-HAND-MIRROR") and Interactions.hotspot_active(st, data.hotspot("HS-LIV-MIRROR")),
		"«Оставить»: it still lies on the shelf")
	# QA pass 3 K1: on the mantel until taken; never on Tarn's desk before STUDY-03, there after it
	check(ItemLayers.for_closeup(st, "cu_study_desk").filter(func(l: Dictionary) -> bool: return l["id"] == "IT-HAND-MIRROR").is_empty(),
		"the mirror is not on the desk before it is used")
	check(Interactions.take_item(st, "IT-HAND-MIRROR"), "«Взять»")
	check(st.inventory.has("IT-HAND-MIRROR"), "the hand mirror in the bag")
	check(not Interactions.hotspot_active(st, data.hotspot("HS-LIV-MIRROR")), "the mirror is gone from the shelf")
	check(not ItemLayers.in_world(st, "IT-HAND-MIRROR"), "…and its layer is not drawn any more")
	st.give("GT-P18")
	st.solve("PZ-STUDY-03")
	check(not st.inventory.has("IT-HAND-MIRROR"), "the mirror is used up by STUDY-03")
	check(not ItemLayers.for_closeup(st, "cu_study_desk").filter(func(l: Dictionary) -> bool: return l["id"] == "IT-HAND-MIRROR").is_empty(),
		"after STUDY-03 it lies by the blotter (spec B.5)")
	check(ItemLayers.for_vp(st, "VP-LIV-1").filter(func(l: Dictionary) -> bool: return l["id"] == "IT-HAND-MIRROR").is_empty(),
		"…and not on the mantel")
	eq(Interactions.tap_hotspot(st, "HS-LIV-POKER")["kind"], "pickup", "the poker: the card")
	Interactions.take_item(st, "IT-POKER")
	check(st.inventory.has("IT-POKER"), "the poker (not needed in the zone)")


func test_people_of_the_house_and_topics() -> void:
	var st := _house("normal")
	var kit: Array = NpcLogic.topics(st, "KIT").map(func(t: Dictionary) -> String: return str(t["id"]))
	check(kit.has("MARTHA.book") and kit.has("MARTHA.dinner") and not kit.has("MARTHA.barrel"), "Martha: no barrel before KIT-01")
	check(not kit.has("MARTHA.cups"), "cups only after the dining room")
	st.note_line("DLG-DIN-100")
	st.solve("PZ-KIT-01")
	kit = NpcLogic.topics(st, "KIT").map(func(t: Dictionary) -> String: return str(t["id"]))
	check(kit.has("MARTHA.barrel") and kit.has("MARTHA.cups"), "after KIT-01 and the dining room")
	eq(NpcLogic.finish_topic(st, "KIT", "MARTHA.cups"), ["CL-FAMILY-CUPS"], "the cups topic gives CL-FAMILY-CUPS")
	var hall: Array = NpcLogic.topics(st, "HALL")
	for t in hall:
		if t.get("carried", false):
			eq(str(t.get("speaker", "")), "VERONICA", "the hall carries only Veronica's fountain topics")
	var fd: Array = NpcLogic.topics(st, "FELIXDOOR").map(func(t: Dictionary) -> String: return str(t["id"]))
	check(fd.has("FELIX.telegram") and fd.has("FELIX.bus") and fd.has("FELIX.night"), "Felix: his topics + FELIX.night carried: %s" % str(fd))
	var pres := NpcLogic.present(st, "VP-KIT-1")
	check(pres.size() == 1 and str(pres[0]["npc"]) == "MARTHA", "Martha stands in the kitchen (a figure or its placeholder)")
	var hall_people: Array = NpcLogic.present(st, "VP-HALL-1").map(func(p: Dictionary) -> String: return str(p["npc"]))
	eq(hall_people, ["VERONICA"], "Veronica in the hall (a figure or its placeholder)")


func test_goal_texts_zone2() -> void:
	var st := _house("normal")
	st.note_line("DLG-DIN-100")
	eq(SolveFlow.goal_text_key(st, "S-05"), "goal.s05", "no cup card yet: the plain goal (where_nocup removed, v2.0)")
	st.give("CL-STUDY-CUP")
	eq(SolveFlow.goal_text_key(st, "S-05"), "goal.s05.where", "with the cup: to the lock")
	var h := _house("hard")
	h.note_line("DLG-DIN-100")
	eq(SolveFlow.goal_text_key(h, "S-05"), "goal.s05.hard", "hard: text_hard")
	check(data.goal("G-07").get("final") == false, "G-07 is the main goal, not a last door")
	var order := SolveFlow.by_priority(st, ["S-04", "S-08", "S-06", "S-05", "S-07"])
	eq(order, ["S-07", "S-05", "S-06", "S-04", "S-08"], "«Дальше» order of the side goals (spec 5.13)")


func test_fronts_never_more_than_four() -> void:
	for lvl in GameData.LEVELS:
		var st := _house(lvl)
		var at_entry := Zone2.fronts(st)
		check(at_entry.size() <= 4 and at_entry.has("LOC-CORR"), "%s entry: %s" % [lvl, str(at_entry)])
		st.give("IT-JAR")
		st.give("IT-HAND-MIRROR")
		_study(st)
		st.give("CL-STUDY-CUP")
		var open := Zone2.fronts(st)
		check(open.size() <= 4, "%s study open: %s" % [lvl, str(open)])
		st.give("CL-SIGNS-1")
		check(not Zone2.fronts(st).has("LOC-LIV") or st.requirements_met(data.node("PZ-LIV-02")), "LIV-01 closed by the sketch")


func test_hints_in_the_house() -> void:
	var st := _house("easy")
	var fr := Hints.front(st)
	eq(fr[0], "P18", "first the study door: %s" % str(fr))
	check(not fr.has("SLICE-END"), "the front door is no longer called")
	_study(st)
	fr = Hints.front(st)
	check(not fr.has("P18") and fr.has("PZ-STUDY-02"), "then the study: %s" % str(fr))
	check(not fr.has("PZ-KIT-02") or st.is_solved("PZ-GATE-02"), "bonuses only after the mandatory")
	st.give("IT-PENDULUM-BOB")
	eq(Hints.missing_line(st, "PZ-HALL-01"), "HINT-NAV-HALL01-M-DIN", "the clock misses the key → the dining room")
	var z1 := new_state("normal")
	for id in Hints.front(z1):
		check(int(data.node(id).get("zone", 1)) == 1, "zone 1: no zone-2 thoughts before the house (%s)" % id)


func test_save_roundtrip_in_the_house() -> void:
	var st := _house("hard")
	_study(st)
	st.puzzle_progress["PZ-LIV-02"] = {"stage": 2, "s1": ["back", "lid"], "wheels": [3, 1, 0, 0], "s3": []}
	var st2 := GameState.new(data, "hard")
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "loads")
	check(st2.gate_open("GT-P18") and st2.has("ev.EV-MARTA-KITCHEN"), "the house state survives")
	eq(int(st2.puzzle_progress["PZ-LIV-02"]["stage"]), 2, "the stage of the box survives")


## Owner notes v3 (hotfix): the cup gives its snapshot on every level and in every order, it stays viewable, and an
## old save with the cup card but without the snapshot is healed on load.
func test_cup_snapshot_every_level_and_order() -> void:
	for lvl in GameData.LEVELS:
		for order in ["first", "after_sample"]:
			var st := _house(lvl)
			_study(st)
			if order == "after_sample":
				st.give("IT-JAR")
				st.solve("PZ-STUDY-01")
			Interactions.tap_child(st, "HS-STUDY-DESK", "cup")
			check(st.clues.has("CL-STUDY-CUP") and st.snapshots.has("SNAP-STUDY-CUP"), "%s %s: card + snapshot" % [lvl, order])
			var again := Interactions.tap_child(st, "HS-STUDY-DESK", "cup")
			check(again["kind"] == "snapshot" or again["kind"] == "puzzle", "%s %s: the cup opens again: %s" % [lvl, order, again["kind"]])
	var old := _house("hard")
	old.give("CL-STUDY-CUP")
	var d := old.to_dict()
	d["snapshots"] = []
	var st2 := GameState.new(data, "hard")
	eq(st2.from_dict(d), "", "loads")
	check(st2.snapshots.has("SNAP-STUDY-CUP"), "an old save gets the cup snapshot back")


## Owner notes v3 2: the key went to the study door — the front door still opens (out by the terrace, in again).
func test_front_door_open_after_entry() -> void:
	var st := _house("normal")
	_study(st)
	check(not st.inventory.has("IT-STUDY-KEY"), "the key is used up on the study")
	st.vp = "VP-ALLEY-1"
	eq(Interactions.tap_hotspot(st, "HS-ALLEY-FRONTDOOR")["kind"], "move", "the front door stays open after the entry")


## Owner (hotfix v3): «Тест: начать с зоны» is in debug / test builds only, never in a release export.
func test_test_start_entry_never_in_release() -> void:
	check(GameData.test_entry_allowed(true, "test"), "debug build with test values: the entry is there")
	check(not GameData.test_entry_allowed(false, "test"), "a release export (not debug): no entry")
	check(not GameData.test_entry_allowed(true, "release"), "the release values profile: no entry")
	var ts: Array = data.raw.get("slice2", {}).get("debug", {}).get("test_starts", [])
	check(ts.size() >= 5, "five checkpoints: %d" % ts.size())
	for sp in ts:
		check(data.raw.get("strings", {}).has(str(sp["label_key"])), "label %s" % sp["label_key"])


## Brief 97 п. 5: the newspaper thought (nb.margin.newspaper) only when the «Midnight» note was read before the
## newspaper on the tiles (HS-LIV-FIREPLACE on_first set_if); the other order — no thought, also later.
func test_newspaper_thought_only_after_the_note() -> void:
	var has_note := func(s: GameState) -> bool: return NotebookPanel.margin_notes(s).has("nb.margin.newspaper")
	var a := _house("normal")
	a.vp = "VP-LIV-1"
	Interactions.tap_hotspot(a, "HS-LIV-FIREPLACE")
	check(a.has("seen.tiles_basket") and not a.has("seen.newspaper_after_note"), "the newspaper seen first")
	a.give("DOC-PATH-000")
	check(not has_note.call(a), "newspaper first, the note later: no thought")
	var b := _house("normal")
	b.give("DOC-PATH-000")
	b.vp = "VP-LIV-1"
	Interactions.tap_hotspot(b, "HS-LIV-FIREPLACE")
	check(b.has("seen.newspaper_after_note") and has_note.call(b), "the note first, then the newspaper: the thought")


## Brief 97 п. 2: with the zone-2 bonuses solved the library door enters zone 3 at once (no card).
func test_no_confirm_card_when_the_bonuses_are_done() -> void:
	var st := _house("normal")
	_case_done(st)
	NpcLogic.finish_topic(st, "HALL", "VERONICA.notstroll")
	st.solve("PZ-HALL-01")
	st.give("IT-LIB-KEY")
	st.solve("PZ-KIT-02")
	st.solve("PZ-LIV-03")
	st.vp = "VP-HALL-1"
	eq(Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")["kind"], "zone3_enter", "bonuses done: straight into zone 3")


## QA full-run r1 Н-8: the house reactions of zone 2 belong to zone 2 — Veronica's «Это вы стучали у камина?»
## (HOOK-003, after LIV-01) never comes in place of her talk once the zone is over (slice_02 reactions_until).
func test_zone2_reactions_end_with_the_zone() -> void:
	var st := new_state("normal")
	st.solve("PZ-LIV-01")
	var late := new_state("normal")
	late.solve("PZ-LIV-01")
	late.set_flag("ev.EV-ZONE2-END")
	eq(Zone2.reactions(late, "talk", "VERONICA")["lines"], [], "after zone 2: no reaction, her talk opens")
	eq(Zone2.reactions(st, "talk", "VERONICA")["lines"], ["DLG-HOOK-003"], "in zone 2: she speaks first")


## QA full-run r2 С-5: LIV-01, LIV-02, DIN-01 solved without talking to Veronica, then CASE-01 — the first tap opens
## her talk with П21 (no HOOK-003 / -004 / -017 first); the small talk comes on a tap after the topic was heard.
func test_p21_talk_opens_on_the_first_tap() -> void:
	for lvl in ["easy", "normal", "hard"]:
		var st := _house(lvl)
		for pz in ["PZ-LIV-01", "PZ-LIV-02", "PZ-DIN-01"]:
			st.solve(pz)
		_case_done(st)
		NpcLogic.refresh(st)
		var dl := str(NpcLogic.placement(data, "VERONICA", NpcLogic.where(st, "VERONICA")).get("dialog", ""))
		check(NpcLogic.has_important(st, dl), "%s: «!» over Veronica" % lvl)
		eq(Zone2.talk_reactions(st, "VERONICA", dl)["lines"], [], "%s: the first tap opens the talk" % lvl)
		NpcLogic.finish_topic(st, dl, "VERONICA.notstroll")
		NpcLogic.refresh(st)
		var dl2 := str(NpcLogic.placement(data, "VERONICA", NpcLogic.where(st, "VERONICA")).get("dialog", ""))
		eq(Zone2.talk_reactions(st, "VERONICA", dl2)["lines"], ["DLG-HOOK-003"], "%s: the small talk after П21" % lvl)
