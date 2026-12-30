extends TestCase
## Zone 3 (slice-03-spec v0.3): the hand-over from zone 2 (no «Конец зоны 2» screen), the checks of the ten puzzles
## on every level and both value profiles (the answer passes, the typical mistakes give their rule), the events of the
## talks (П22, the admission), the supper bell, Martha's end, the statistics, the numbers of the texts, the loan book.

const PUZZLES := ["PZ-LIB-04", "PZ-LIB-01", "PZ-LIB-02", "PZ-GAL-01", "PZ-LIB-03", "PZ-BIL-01", "PZ-STUDY-04",
	"PZ-JUL-01", "PZ-BIL-02", "PZ-JUL-02"]


## A state at the library door with both branches of zone 2 done (slice_03.yaml debug test_starts z3_enter).
func _z3(level: String) -> GameState:
	var st := new_state(level)
	var sp: Dictionary = data.raw["slice3"]["debug"]["test_starts"][0]
	for pz in sp["solved"]:
		st.solve(pz)
	for ev in sp["events"]:
		st.set_flag("ev." + ev)
	for g in sp["give"]:
		st.give(g)
	st.vp = str(sp["vp"])
	NpcLogic.refresh(st)
	return st


## The first touch of the library door / the stairs from the end of zone 2. The zone-2 bonuses are open in the test
## start, so it asks first (brief 97 п. 2: zone3_enter_confirm); «Продолжить» → Zone2.enter_zone3.
func _enter(st: GameState, hs_id: String) -> Dictionary:
	var r := Interactions.tap_hotspot(st, hs_id)
	eq(r["kind"], "zone3_enter_confirm", "%s with the zone-2 bonuses left: the confirm card first" % hs_id)
	check(not st.has("ev.EV-ZONE3-ENTER"), "%s: the card does not enter zone 3 by itself" % hs_id)
	return Zone2.enter_zone3(st, hs_id)


func _check(pz: String, level: String, ans: Variant) -> Dictionary:
	var v := data.values(pz, level)
	match pz:
		"PZ-LIB-04":
			return Zone3Puzzles.lib04_check(v, ans[0], ans[1], ans[2])
		"PZ-LIB-01":
			return Zone3Puzzles.lib01_check(v, ans[0], ans[1])
		"PZ-LIB-02":
			return Zone3Puzzles.lib02_check(v, ans[0], ans[1], ans[2])
		"PZ-GAL-01":
			return Zone3Puzzles.gal01_check(v, ans)
		"PZ-LIB-03":
			return Zone3Puzzles.lib03_check(v, ans)
		"PZ-BIL-01":
			return Zone3Puzzles.bil01_check(v, ans[0], ans[1])
		"PZ-STUDY-04":
			return Zone3Puzzles.study04_check(v, data.values("PZ-BIL-01", level).get("code", []), ans)
		"PZ-JUL-01":
			return Zone3Puzzles.jul01_check(v, ans)
		"PZ-BIL-02":
			return Zone3Puzzles.bil02_check(v, ans)
		"PZ-JUL-02":
			return Zone3Puzzles.jul02_check(v, ans)
	return {}


func test_the_answers_pass_on_every_level_and_profile() -> void:
	var keep := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		for lvl in GameData.LEVELS:
			for pz in PUZZLES:
				var ans: Variant = Zone3Puzzles.solution(data, pz, lvl)
				check(ans != null, "%s %s %s: an answer" % [prof, lvl, pz])
				var r := _check(pz, lvl, ans)
				check(r.get("ok", false), "%s %s %s: the answer passes (%s → %s)" % [prof, lvl, pz, str(ans), str(r)])
	data.values_profile = keep


## The engine's reading of the values agrees with the values' own answers (the solvers of tools/zone3_data.py).
func test_derived_answers_agree_with_values() -> void:
	var keep := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		for lvl in GameData.LEVELS:
			var l4 := data.values("PZ-LIB-04", lvl)
			eq(Zone3Puzzles.lib04_decode(l4["card_back"]), str(l4["answer"]), "%s %s: the card back reads as the label" % [prof, lvl])
			var l1 := data.values("PZ-LIB-01", lvl)
			eq(Zone3Puzzles.lib01_missing(l1), [str(l1["answer"]["number"])], "%s %s: one number missing" % [prof, lvl])
			var l2 := data.values("PZ-LIB-02", lvl)
			eq(Zone3Puzzles.lib02_payload(l2), Array(l2["payload"]), "%s %s: the four signs under the Owl" % [prof, lvl])
			var j1 := data.values("PZ-JUL-01", lvl)
			eq(Zone3Puzzles.jul01_code(j1), str(j1["code"]), "%s %s: the spades in the order played" % [prof, lvl])
			eq(str(j1["code"]).length(), int(j1["wheels"]), "%s %s: one digit per wheel" % [prof, lvl])
			var b1 := data.values("PZ-BIL-01", lvl)
			eq(Zone3Puzzles.bil01_game(b1).size(), 2, "%s %s: two strings are the game" % [prof, lvl])
			var anc: Dictionary = data.values("PZ-GAL-01", lvl)["ancestors"]
			var l3 := data.values("PZ-LIB-03", lvl)
			eq(Zone3Puzzles.lib03_order(l3, anc), Array(l3["answer"]).map(func(x: Variant) -> int: return int(x)),
				"%s %s: the volumes by the year of birth" % [prof, lvl])
			var b2 := data.values("PZ-BIL-02", lvl)
			for i in Array(b2["rings"]).size():
				var n := 0
				for r in 15:
					var got := Zone3Puzzles.bil02_at(b2["rings"][i], b2["slots"], r)
					got.sort()
					var w: Array = Array(b2["answer"][i]).map(func(x: Variant) -> int: return int(x))
					w.sort()
					if got == w:
						n += 1
				eq(n, 1, "%s %s: ring %d has one right turn" % [prof, lvl, i + 1])
	data.values_profile = keep


func test_typical_mistakes_give_their_rule() -> void:
	for lvl in GameData.LEVELS:
		var l4 := data.values("PZ-LIB-04", lvl)
		var a := Zone3Puzzles.label_parts(str(l4["answer"]))
		eq(Zone3Puzzles.lib04_check(l4, a[0], a[1], a[2] + 1)["params"]["part_key"], "lib.part.book", "%s LIB-04: the book number" % lvl)
		eq(Zone3Puzzles.lib04_check(l4, a[0], a[1] + 1, a[2])["params"]["part_key"], "lib.part.shelf", "%s LIB-04: the shelf" % lvl)
		var l1 := data.values("PZ-LIB-01", lvl)
		var ans: Dictionary = l1["answer"]
		eq(Zone3Puzzles.lib01_check(l1, "40", str(ans["entry"]))["rule"], "out_of_section", "%s LIB-01: 40 is not in the section" % lvl)
		eq(Zone3Puzzles.lib01_check(l1, "01", str(ans["entry"]))["rule"], "on_shelf", "%s LIB-01: 01 stands on the shelf" % lvl)
		for e in l1["loan_entries"]:
			if bool(e["returned"]) and str(e["label"]).ends_with("." + str(ans["number"])):
				eq(Zone3Puzzles.lib01_check(l1, str(ans["number"]), str(e["id"]))["rule"], "returned_row", "%s LIB-01: a returned row" % lvl)
		var l2 := data.values("PZ-LIB-02", lvl)
		var s2: Dictionary = l2["answer"]
		eq(Zone3Puzzles.lib02_check(l2, int(s2["spine"]), int(s2["cell"]) + 1, "front")["rule"], "owl_slot", "%s LIB-02: the dot off the Owl" % lvl)
		eq(Zone3Puzzles.lib02_check(l2, int(s2["spine"]), int(s2["cell"]), "back")["ok"], false, "%s LIB-02: the wrong side" % lvl)
		var g := data.values("PZ-GAL-01", lvl)
		var place: Dictionary = Zone3Puzzles.solution(data, "PZ-GAL-01", lvl)
		var fr: Array = place.keys()
		fr.sort()
		if fr.has("P7") and fr.has("P8"):
			var sw := place.duplicate()
			sw["P7"] = place["P8"]
			sw["P8"] = place["P7"]
			eq(Zone3Puzzles.gal01_check(g, sw)["rule"], "sex", "%s GAL-01: man and wife swapped" % lvl)
		var b1 := data.values("PZ-BIL-01", lvl)
		eq(Zone3Puzzles.bil01_check(b1, Zone3Puzzles.bil01_pocketed(b1) - 1, Zone3Puzzles.bil01_game(b1))["rule"], "pocketed", "%s BIL-01" % lvl)
		eq(Zone3Puzzles.bil01_check(b1, Zone3Puzzles.bil01_pocketed(b1), [0])["rule"], "rails", "%s BIL-01: one string" % lvl)
		var j1 := data.values("PZ-JUL-01", lvl)
		var norep := Zone3Puzzles.jul01_code(j1, false)
		var pad := norep
		while pad.length() < int(j1["wheels"]):
			pad += "0"
		eq(Zone3Puzzles.jul01_check(j1, pad)["rule"], "no_repeat", "%s JUL-01: the repeat forgotten" % lvl)
		var st4: Array = Zone3Puzzles.solution(data, "PZ-STUDY-04", lvl)
		st4[0] = ["L" if str(st4[0][0]) == "R" else "R", st4[0][1]]
		eq(Zone3Puzzles.study04_check(data.values("PZ-STUDY-04", lvl), data.values("PZ-BIL-01", lvl)["code"], st4)["rule"],
			"direction", "%s STUDY-04: the right numbers, a wrong turn" % lvl)


## GAL-01: on hard the two decoy plaques fit no frame (both born after the last canvas).
func test_gal01_decoys_fit_nowhere() -> void:
	var g := data.values("PZ-GAL-01", "hard")
	for d in g["decoy_plaques"]:
		for f in g["frames"]:
			check(Zone3Puzzles.gal01_fit(g, f, str(d["id"])) != "", "decoy %s does not fit %s" % [d["id"], f])
	eq(Zone3Puzzles.gal01_tray(g).size(), 10, "hard: 8 plaques + 2 decoys in the box")
	eq(Zone3Puzzles.gal01_tray(data.values("PZ-GAL-01", "easy")).size(), 4, "easy: 4 in the box")


func test_entry_through_the_library_door() -> void:
	var st := _z3("normal")
	check(not st.has("ev.EV-ZONE2-END"), "zone 2 not ended yet")
	var r := _enter(st, "HS-HALL-LIBDOOR")
	eq([r["kind"], r["to"]], ["zone3_enter", "VP-LIB-1"], "the key opens the library: zone 3")
	eq(r["lines"], ["DLG-EVE-001"], "the clock strikes six: Clara's thought")
	eq(r.get("sound", ""), "clock_melody", "the melody of the hall clock")
	check(st.has("ev.EV-ZONE2-END") and st.has("ev.EV-ZONE3-ENTER") and st.has("ev.EV-EVENING-1"), "the events of the entry")
	check(st.gate_open("GT-P20") and not st.inventory.has("IT-LIB-KEY"), "П20: the key used up")
	check(st.gate_open("GT-P16"), "the billiard room opens with the evening")
	check(st.active_goals().has("G-08"), "G-08 «Что Тарн оставил в библиотеке?»")
	eq(NpcLogic.where(st, "JULIAN"), "julian_gal", "Julian in the gallery")
	eq(Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")["kind"], "move", "then a passage")
	eq([Interactions.tap_hotspot(st, "HS-HALL-STAIRS")["kind"], Interactions.tap_hotspot(st, "HS-HALL-STAIRS")["to"]],
		["move", "VP-GAL-1"], "the stairs lead up")


## The whole zone by its logic on every level: requirements in the order of the spec, the talks, the bell, the end.
func test_the_zone_to_the_end() -> void:
	for lvl in GameData.LEVELS:
		var st := _z3(lvl)
		eq(_enter(st, "HS-HALL-STAIRS")["kind"], "zone3_enter", "%s: up the stairs into zone 3" % lvl)
		eq(Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")["kind"], "door_open", "%s: then the library with the key" % lvl)
		for pz in ["PZ-LIB-04", "PZ-LIB-01", "PZ-LIB-02", "PZ-GAL-01", "PZ-LIB-03", "PZ-BIL-01", "PZ-STUDY-04"]:
			check(st.requirements_met(data.node(pz)), "%s: %s open in its turn" % [lvl, pz])
			st.solve(pz)
			Zone2.update(st)
		check(st.inventory.has("IT-FEATHER-2") and st.inventory.has("IT-IOU"), "%s: F2 and the IOU" % lvl)
		check(not st.active_goals().has("G-08"), "%s: G-08 closed by F2" % lvl)
		check(not st.requirements_met(data.node("PZ-JUL-01")), "%s: Julian's room shut before П22" % lvl)
		eq(NpcLogic.where(st, "JULIAN"), "julian_gal", "%s: Julian still in the gallery" % lvl)
		check(NpcLogic.has_important(st, "GALJUL"), "%s: «!» over Julian (the IOU)" % lvl)
		NpcLogic.finish_topic(st, "GALJUL", "JULIAN.iou")
		Zone2.update(st)
		check(st.inventory.has("IT-JUL-KEY") and st.gate_open("GT-P22") == false, "%s: the key thrown (the door opens with it)" % lvl)
		NpcLogic.refresh(st)
		eq(NpcLogic.where(st, "JULIAN"), "julian_bil", "%s: Julian went down to the billiard room" % lvl)
		check(st.requirements_met(data.node("PZ-JUL-01")) == false, "%s: the case needs the room" % lvl)
		st.vp = "VP-GAL-1"
		var door := {}
		for ex in data.viewpoint("VP-GAL-1")["exits"]:
			if ex["to"] == "VP-JUL-1":
				door = ex
		var r := Interactions.use_exit(st, door)
		eq(r["kind"], "door_open", "%s: the key opens Julian's door" % lvl)
		check(st.gate_open("GT-P22") and not st.inventory.has("IT-JUL-KEY"), "%s: П22 open, the key used" % lvl)
		st.solve("PZ-JUL-01")
		Zone2.update(st)
		check(st.inventory.has("IT-MONEY") and st.clues.has("CL-JULIAN-0030"), "%s: the money and 00:30" % lvl)
		check(not st.has("ev.EV-SUPPER-BELL"), "%s: no bell before the admission" % lvl)
		var lines: Array = NpcLogic.topic(st, "BILJUL", "JULIAN.money")["lines"]
		check(lines.has("DLG-JCONF-011-H") == (lvl == "hard"), "%s: the hard admission (lines_by_level)" % lvl)
		NpcLogic.finish_topic(st, "BILJUL", "JULIAN.money")
		var up := Zone2.update(st)
		check(st.clues.has("CL-STUDY-SLAM"), "%s: CL-STUDY-SLAM" % lvl)
		check(st.has("ev.EV-SUPPER-BELL") and up["lines"].has("DLG-SUP-002") and up["sound"] == "supper_bell", "%s: the bell: %s" % [lvl, str(up)])
		check(st.active_goals().has("G-12"), "%s: G-12 «К ужину»" % lvl)
		eq(NpcLogic.where(st, "MARTHA"), "hall_supper", "%s: Martha in the hall" % lvl)
		var u := Zone3.end_unsolved(st)
		eq(u["puzzles"], ["PZ-BIL-02", "PZ-JUL-02"], "%s: the bonuses left" % lvl)
		eq(u["rooms"].is_empty(), lvl == "hard", "%s: rooms named on easy / normal only" % lvl)
		NpcLogic.open_dialog(st, "SUP")
		var on_end := NpcLogic.finish_farewell(st, "SUP")
		eq(on_end.get("event"), "EV-ZONE3-END", "%s: Martha's «Дальше» ends the zone" % lvl)
		Zone3.cancel_end(st)
		check(not st.has("ev.EV-ZONE3-END"), "%s: «Остаться» takes it back" % lvl)
		for pz in ["PZ-BIL-02", "PZ-JUL-02"]:
			check(st.requirements_met(data.node(pz)), "%s: bonus %s open" % [lvl, pz])
			st.solve(pz)
		Zone3.finish_zone(st)
		check(not st.active_goals().has("G-12"), "%s: G-12 closed" % lvl)
		var stats := Zone3.end_stats(st)
		eq([stats["puzzles"], stats["puzzles_total"], stats["clues"]], [10, 10, 10], "%s: 10 of 10, 10 clues" % lvl)


func test_numbers_of_the_texts_come_from_values() -> void:
	for lvl in GameData.LEVELS:
		new_state(lvl)                    # sets the level of the texts (GameData.text_level)
		var p := Zone3.text_params(data, lvl)
		eq(p["iou_sum"], str(int(data.values("PZ-STUDY-04", lvl)["iou_sum"])), "%s: {iou_sum}" % lvl)
		eq(p["shelf_label"], str(data.values("PZ-LIB-04", lvl)["answer"]), "%s: {shelf_label}" % lvl)
		var doc := data.ui("doc.iou", "ru")
		check(doc.contains(p["iou_sum"]) and not doc.contains("{"), "%s: the IOU text filled: %s" % [lvl, doc])
		var ln := data.line_text("LOGIC-BIL-01", "en")
		check(not ln.contains("{pocketed}"), "%s: the logic line filled: %s" % [lvl, ln])
		check(data.line_text("FB-LIB04-E1", "ru", {"part": "полка"}).contains("полка"), "%s: FB-LIB04-E1 names the part" % lvl)


func test_loan_book_rows() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-LIB-01", lvl)
		var txt := Zone3.loanbook_text(data, lvl, func(k: String, pp: Dictionary) -> String: return data.ui(k, "ru", pp))
		eq(txt.split("\n").size(), 1 + Array(v["loan_entries"]).size() + (int(v["pages"]) - 1), "%s: a row per entry (+ page rule)" % lvl)
		check(txt.contains("Ф.Р.") and txt.contains("Строительные планы усадьбы"), "%s: F.R. and the plans" % lvl)


## Ida's door: her voice, the door picture; Julian greets again (intro_again).
func test_door_dialog_and_intro_again() -> void:
	var st := _z3("normal")
	_enter(st, "HS-HALL-STAIRS")
	st.vp = "VP-GAL-1"
	var r := Interactions.tap_hotspot(st, "HS-GAL-IDADOOR")
	eq([r["kind"], r.get("dialog", ""), r.get("npc", "")], ["talk", "IDADOOR", "IDA"], "Ida answers through the door")
	eq(str(NpcLogic.dialog(data, "IDADOOR").get("door_image", "")), "door_ida", "a door instead of a portrait")
	check(data.texture_path("cu", "door_ida").begins_with("res://assets/cu/"), "the door picture door_ida exists")
	eq(NpcLogic.open_dialog(st, "GALJUL"), ["DLG-JULT-001"], "Julian: the first meeting")
	eq(NpcLogic.open_dialog(st, "GALJUL"), ["DLG-JULT-002"], "Julian: «Опять вы»")


## CL-WORKSHOP-SIGNS: «Хроника мастерской…», after Tarn's note «Знаки двери мастерской» (spec 6.3 «После решения»).
func test_workshop_signs_card_after_the_note() -> void:
	var st := new_state("normal")
	st.give("CL-WORKSHOP-SIGNS")
	eq(Zone3.clue_text_key(st, "CL-WORKSHOP-SIGNS"), "card.cl_workshop_signs", "before the note")
	st.give("DOC-PATH-002")
	eq(Zone3.clue_text_key(st, "CL-WORKSHOP-SIGNS"), "card.cl_workshop_signs.door", "after the note")


## Director 11.12: every library cabinet's number reads in a close-up — the brass plate is whole in at least one
## close-up of its wall, and the engine's digits (CloseupScreen.plate_labels, 0.8 of the plate) are ≥ 28 px on a
## 2340×1080 phone (the 1600×720 picture covers the screen: × 1.5, 30 px cut off each side).
func test_library_cabinet_numbers_read_on_a_phone() -> void:
	var walls := {"cu_lib_cases_n": [1, 2, 3, 4], "cu_lib_cases_e": [5, 6, 7], "cu_lib_cases_s": [8, 9, 10, 11],
		"cu_lib_case12": [12]}
	var k := maxf(2340.0 / 1600.0, 1080.0 / 720.0)
	var cut := (1600.0 * k - 2340.0) * 0.5
	for a in walls:
		var zones: Dictionary = data.raw["cu_zones"].get(a, {}).get("zones", {})
		for n in walls[a]:
			var z: Dictionary = zones.get("plate_%d" % n, {})
			check(not z.is_empty(), "%s: plate %d in the ID pass" % [a, n])
			if z.is_empty():
				continue
			var x0 := float(z["x"]) * 1600.0 * k - cut
			var x1 := (float(z["x"]) + float(z["w"])) * 1600.0 * k - cut
			check(x0 > 0.0 and x1 < 2340.0 and float(z["y"]) > 0.002, "%s: plate %d whole on the phone" % [a, n])
			var px := float(z["h"]) * 720.0 * k * 0.8
			check(px >= 28.0, "%s: number %d is %.0f px high on the phone (≥ 28)" % [a, n, px])


## Coordinator 11.12: after the admission Julian's farewell goes round DLG-JULB-001 → 001B → 001C → 001; the line
## does not move until the farewell is said (the screen asks for the lines before it plays them).
func test_julian_farewell_goes_round() -> void:
	var st := _z3("normal")
	eq(NpcLogic.farewell_lines(st, "BILJUL"), [], "no farewell line before the admission")
	st.set_flag("ev.EV-JCONF")
	var heard := []
	for k in 4:
		var a := NpcLogic.farewell_lines(st, "BILJUL")
		eq(NpcLogic.farewell_lines(st, "BILJUL"), a, "asking again does not move the circle")
		heard.append_array(a)
		NpcLogic.finish_farewell(st, "BILJUL")
	eq(heard, ["DLG-JULB-001", "DLG-JULB-001B", "DLG-JULB-001C", "DLG-JULB-001"], "the circle of three")
	var st2 := GameState.new(data)
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "load ok")
	eq(NpcLogic.farewell_lines(st2, "BILJUL"), ["DLG-JULB-001B"], "the circle survives the save")


## QA zone 3 r1 Р5: Veronica's «Это не прогулка» (EV-P21) closes G-06 and gives its unlock GT-P21 — the stairs, the
## gallery puzzle's requirement; an old save with EV-P21 and no gate gets it on entering zone 3.
func test_p21_talk_gives_the_stairs_gate() -> void:
	var st := _z3("normal")
	st.flags.erase("ev.EV-P21")
	st.flags.erase("gate.GT-P21")
	check(not st.gate_open("GT-P21"), "no stairs before П21")
	NpcLogic.open_dialog(st, "HALL")
	var given := NpcLogic.finish_topic(st, "HALL", "VERONICA.notstroll")
	check(st.has("ev.EV-P21") and st.gate_open("GT-P21") and given.has("GT-P21"), "П21 gives GT-P21 (%s)" % str(given))
	check(not st.active_goals().has("G-06"), "G-06 closed")
	var old := _z3("normal")
	old.flags.erase("gate.GT-P21")
	Zone3.enter(old, "HS-HALL-LIBDOOR", Interactions._result())
	check(old.gate_open("GT-P21"), "an old save gets the stairs on entering zone 3")
	check(old.requirements_met(data.node("PZ-GAL-01")), "the gallery puzzle can be played")


## QA zone 3 r1 Р6 / r2: the later states of the painted rooms are layers (patches.yaml + patch_layers.yaml): the
## hall clock at six on entering zone 3, at seven with the bell; the library door ajar after П20; the safe open on
## both study viewpoints after STUDY-04 — and none of them in zone 2.
func test_patch_layers_follow_the_evening() -> void:
	var st := _z3("normal")
	var ids := func(vp: String) -> Array:
		return PatchLayers.for_vp(st, vp).map(func(e: Dictionary) -> String: return str(e["id"]))
	st.flags.erase("ev.EV-EVENING-1")
	st.flags.erase("gate.GT-P20")
	eq(ids.call("VP-HALL-1"), [], "zone 2: the hall as painted")
	st.set_flag("ev.EV-EVENING-1")
	eq(ids.call("VP-HALL-1"), ["clock_18"], "the clock strikes six")
	eq(PatchLayers.for_closeup(st, "cu_hall_clock").size(), 1, "the clock close-up shows six too")
	st.set_flag("gate.GT-P20")
	check(ids.call("VP-HALL-1").has("libdoor_ajar"), "after П20 the library door stands ajar")
	st.set_flag("ev.EV-SUPPER-BELL")
	check(ids.call("VP-HALL-1").has("clock_19") and not ids.call("VP-HALL-1").has("clock_18"), "the bell: seven, not six")
	eq(ids.call("VP-STUDY-1"), [], "the safe closed before STUDY-04")
	st.set_flag("solved.PZ-STUDY-04")
	eq(ids.call("VP-STUDY-1"), ["safe_open"], "STUDY-1: the safe open")
	eq(ids.call("VP-STUDY-2"), ["safe_open"], "STUDY-2: the safe open")
	for e in PatchLayers.for_vp(st, "VP-HALL-1") + PatchLayers.for_vp(st, "VP-STUDY-1"):
		check(ResourceLoader.exists("res://assets/patches/%s.png" % str(e["image"])), "picture of %s" % str(e["image"]))


## QA zone 3 r2 Н-р2-3: the debug start «before the board» has STUDY-01 solved — so it has the cup's clue, and the
## buffet (DIN-01) opens from it.
func test_z2_before_board_start_has_the_cup() -> void:
	for list in ["start_points", "test_starts"]:
		for sp in data.raw["slice2"]["debug"][list]:
			if str(sp.get("id")) != "z2_before_board":
				continue
			var st := new_state("normal")
			for pz in sp.get("solved", []):
				st.solve(pz)
			for ev in sp.get("events", []):
				st.set_flag("ev." + ev)
			for g in sp.get("give", []):
				st.give(g)
			check(st.clues.has("CL-STUDY-CUP"), "%s z2_before_board: CL-STUDY-CUP" % list)
			check(st.requirements_met(data.node("PZ-DIN-01")), "%s z2_before_board: DIN-01 opens" % list)


## QA release-v14 С-7 / С-8: every bar of every level has its own place on the stand (rings and ♠ never overlap, bar
## 9 is not on bar 1's place), in reading order; Tarn's plaque stays within the frame's width and inside the picture.
func test_value_layer_places() -> void:
	var pic := Rect2(0, 0, 1600, 720)
	var r := ValueLayers.BAR_RING * pic.size.y
	for lvl in ["easy", "normal", "hard"]:
		if true:
			var v := data.values("PZ-JUL-01", lvl)
			var n := int(v.get("bars", 0))
			check(n <= ValueLayers.STAND_ROWS.size() * ValueLayers.STAND_COLS.size(), "%s: %d bars fit the stand" % [lvl, n])
			var pts: Array = []
			for b in range(1, n + 1):
				pts.append(ValueLayers.bar_slot(b) * pic.size)
			for i in pts.size():
				for j in range(i + 1, pts.size()):
					check((pts[i] as Vector2).distance_to(pts[j]) > 2.4 * r, "%s: bars %d and %d apart" % [lvl, i + 1, j + 1])
					var later_lower: bool = (pts[j] as Vector2).y > (pts[i] as Vector2).y + r or \
						(absf((pts[j] as Vector2).y - (pts[i] as Vector2).y) < r and (pts[j] as Vector2).x > (pts[i] as Vector2).x)
					check(later_lower, "%s: bar %d reads after bar %d" % [lvl, j + 1, i + 1])
	for w in [1600.0, 880.0, 705.0]:
		var p := Rect2(0, 0, w, w * 0.45)
		var pr: Rect2 = ValueLayers.tarn_plaque_rect(p, ThemeDB.fallback_font, "Аврелий Тарн\nПисан в год, когда родилась дочь")[0]
		check(pr.size.x <= ValueLayers.TARN_FRAME.size.x * w + 0.5 and pr.end.y <= p.end.y, "plaque within the frame at %d: %s" % [w, pr])
