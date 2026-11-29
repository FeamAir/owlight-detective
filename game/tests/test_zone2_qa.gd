extends TestCase
## QA pass 1 of zone 2 (docs/qa/zone2-pass-1.md): checks that the existing suites do not make. Each test names the
## report item it guards (M…, m… in the report). Tests marked «known bug» fail on adb49ee on purpose — they turn green when the
## bug is fixed.


func _house(level: String, lake: Array = ["PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"]) -> GameState:
	var st := new_state(level)
	NpcLogic.open_dialog(st, "GATE")
	NpcLogic.finish_farewell(st, "GATE")
	st.solve("PZ-GATE-01")
	st.solve("PZ-GATE-03")
	for pz in lake:
		st.solve(pz)
	Interactions.tap_hotspot(st, "HS-ALLEY-FRONTDOOR")
	Zone2.grant_entry(st)
	return st


const ZONE2 := ["PZ-KIT-01", "PZ-KIT-02", "PZ-LIV-01", "PZ-LIV-02", "PZ-LIV-03", "PZ-DIN-01", "PZ-STUDY-01",
	"PZ-STUDY-02", "PZ-STUDY-03", "PZ-HALL-01", "PZ-CASE-01"]


## M7 (known bug): the «Открылось» line of the solve card shows no raw string keys and no entry twice, RU and EN.
func test_opened_line_has_no_raw_keys_or_duplicates() -> void:
	for lvl in ["easy", "normal", "hard"]:
		var st := _house(lvl)
		for pz in ZONE2:
			for lang in ["ru", "en"]:
				var names: Array = []
				for id in SolveFlow.opened_ids(pz, st):
					names.append(SolveFlow.opened_name(str(id), data, lang))
				for n in names:
					check(not str(n).begins_with("[") and not str(n).contains("{"), "%s %s %s: raw key in «Открылось»: %s" % [lvl, pz, lang, n])
				var uniq := {}
				for n in names:
					uniq[n] = true
				check(uniq.size() == names.size(), "%s %s %s: an entry twice in «Открылось»: %s" % [lvl, pz, lang, str(names)])


## m2 (known bug): no developer tags ([ТЕСТ], [TEST], TODO) in texts the player can read.
func test_no_dev_tags_in_player_texts() -> void:
	var bad: Array = []
	var strings: Dictionary = data.raw.get("strings", {})
	var lines: Dictionary = data.raw.get("lines", {})
	for k in strings:
		if str(k).begins_with("debug."):
			continue
		var v: Variant = strings[k]
		if v is Dictionary:
			for lang in ["ru", "en"]:
				var t := str(v.get(lang, ""))
				if t.contains("[ТЕСТ]") or t.contains("[TEST]") or t.contains("TODO"):
					bad.append("%s.%s" % [k, lang])
	for k in lines:
		var ln: Dictionary = lines[k]
		for f in ["text_ru", "text_en"]:
			var t2 := str(ln.get(f, ""))
			if t2.contains("[ТЕСТ]") or t2.contains("[TEST]") or t2.contains("TODO"):
				bad.append("%s.%s" % [k, f])
	eq(bad, [], "player texts with dev tags")


## Section 3 (hints): thoughts (spec 7.3 п. 8) — the bonuses KIT-02 / LIV-03 only when the mandatory ones are over.
func test_hint_bonuses_only_after_mandatory() -> void:
	for lvl in ["easy", "normal"]:
		var st := _house(lvl)
		st.vp = "VP-CORR-1"
		Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")
		var fr := Hints.front(st)
		var mand_left := false
		for id in fr:
			if ZONE2.has(id) and data.node(id).get("mandatory", false):
				mand_left = true
		check(mand_left, "%s: mandatory puzzles are in the front: %s" % [lvl, str(fr)])
		check(not fr.has("PZ-KIT-02") and not fr.has("PZ-LIV-03"), "%s: no bonus while mandatory remain: %s" % [lvl, str(fr)])
	var hard := _house("hard")
	eq(Hints.mode(hard), "none", "hard: no thoughts button")
	var easy := _house("easy")
	eq(Hints.mode(easy), "instant", "easy: instant")
	var normal := _house("normal")
	eq(Hints.mode(normal), "wait", "normal: wait")
	near(Hints.wait_seconds(normal, false), 300.0, 0.1, "normal: 5 min [ТЕСТ]")


## Section 2 (progression): the barrel branch (Ф-I-3, no GATE-02) reaches both ends of the zone on every level; KIT-02 opens only
## after CASE-01 there.
func test_barrel_branch_reaches_both_ends_on_every_level() -> void:
	for lvl in ["easy", "normal", "hard"]:
		var st := _house(lvl, ["PZ-PIER-01", "PZ-ALLEY-01"])
		st.vp = "VP-CORR-1"
		Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")
		check(not st.requirements_met(data.node("PZ-KIT-02")), "%s: KIT-02 closed without GATE-02/CASE-01" % lvl)
		for pz in ["PZ-STUDY-01", "PZ-STUDY-03", "PZ-STUDY-02"]:
			st.solve(pz)
		check(not st.requirements_met(data.node("PZ-CASE-01")), "%s: the board waits for the rain or the barrel" % lvl)
		st.vp = "VP-KIT-1"
		Interactions.tap_hotspot(st, "HS-KIT-LEDGER")
		st.vp = "VP-ALLEY-1"
		Interactions.tap_hotspot(st, "HS-ALLEY-BARREL")
		Zone2.update(st)
		check(st.clues.has("CL-BARREL"), "%s: CL-BARREL from the book + the barrel" % lvl)
		check(not st.clues.has("CL-RAIN"), "%s: the barrel gives no rain card" % lvl)
		check(st.requirements_met(data.node("PZ-CASE-01")), "%s: the board opens on the barrel branch" % lvl)
		var ans := BoardLogic.answer(data.values("PZ-CASE-01", lvl), st.clues)
		check(not ans.is_empty(), "%s: the board has an answer from owned cards: %s" % [lvl, str(ans)])
		st.solve("PZ-CASE-01")
		Zone2.update(st)
		check(st.requirements_met(data.node("PZ-KIT-02")), "%s: KIT-02 after CASE-01" % lvl)
		check(st.has("ev.EV-P21-READY"), "%s: П21 ready" % lvl)
		NpcLogic.finish_topic(st, "HALL", "VERONICA.notstroll")
		st.vp = "VP-HALL-1"
		var stairs := Interactions.tap_hotspot(st, "HS-HALL-STAIRS")
		check(str(stairs["kind"]).begins_with("zone_end"), "%s: the stairs end the zone: %s" % [lvl, stairs["kind"]])
		st.give("IT-LIB-KEY")
		var lib := Interactions.tap_hotspot(st, "HS-HALL-LIBDOOR")
		check(str(lib["kind"]).begins_with("zone_end"), "%s: the library ends the zone: %s" % [lvl, lib["kind"]])


## Section 4 (save): leaving in the middle of the entry scene and loading the save — the scene is finished, Clara is at the
## study door, Martha is in the kitchen.
func test_save_in_the_middle_of_the_entry_scene() -> void:
	for lvl in ["easy", "normal", "hard"]:
		var st := _house(lvl)
		st.flags.erase("ev.EV-MARTA-KITCHEN")          # the app was closed under the dialogue of the entry scene
		st.vp = "VP-HALL-1"
		var st2 := GameState.new(data, lvl)
		eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "%s: loads" % lvl)
		check(Zone2.entry_unfinished(st2), "%s: the save knows the scene was not finished" % lvl)
		Zone2.grant_entry(st2)
		eq(st2.vp, "VP-CORR-1", "%s: after load — at the study door" % lvl)
		eq(NpcLogic.where(st2, "MARTHA"), "kitchen", "%s: Martha in the kitchen" % lvl)
		check(st2.inventory.has("IT-STUDY-KEY"), "%s: the key is kept" % lvl)


## M2 (known bug, design): LIV-02 stage 3 — the photo shows the rosette shapes the fingers point at, the base
## shows the same six distinct shapes, so the answer is read by shape and the turn of the photo does not matter. The
## spec (5.4 v1.0.1) relies on the turn: «без поворота» must give a different (wrong) pair.
func test_liv02_stage3_needs_the_turn() -> void:
	for lvl in ["normal", "hard"]:
		var v := data.values("PZ-LIV-02", lvl)
		var _rot := int(v.get("s3_rotation", 0))
		var shapes_on_photo: Array = []
		for f in v.get("s3_photo", {}):
			# what the photo DRAWS at the finger (director M2: all rosettes of the photo alike — only places)
			shapes_on_photo.append(Zone2Draw.photo_rosette(str(v["s3_photo"][f])))
		var shapes_of_answer: Array = []
		for t in BoxLogic.s3_target(v):
			shapes_of_answer.append(Zone2Draw.ROSETTES.get(str(t), "?"))
		shapes_on_photo.sort()
		shapes_of_answer.sort()
		check(shapes_on_photo != shapes_of_answer,
			"%s: the circled shapes on the photo %s are the answer's shapes — no reading of the turn needed" % [lvl, str(shapes_on_photo)])
