extends TestCase
## Zone 9 (slice-09-spec v0.2): the checks of every zone-9 puzzle on every level and both value profiles (the answer
## passes, the typical mistake gives its rule), the stages of the secretaire, the documents from values, Ida's lantern,
## the nursery door, the confession, eleven o'clock and the end of the zone with «Ночь 2».

const LEVELS := ["easy", "normal", "hard"]
const PZ9 := ["PZ-NURS-01", "PZ-NURS-02", "PZ-NURS-03", "PZ-BOUD-02", "PZ-BOUD-03"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func _tr(k: String, p: Dictionary) -> String:
	var t := data.ui(k, "ru")
	for key in p:
		t = t.replace("{%s}" % key, str(p[key]))
	return t


func _check(pz: String, v: Dictionary, ans: Variant) -> Dictionary:
	match pz:
		"PZ-NURS-01":
			return Zone9Puzzles.nurs01_check(v, ans)
		"PZ-NURS-02":
			return Zone9Puzzles.nurs02_check(v, ans)
		"PZ-NURS-03":
			return Zone9Puzzles.nurs03_check(v, ans["rails"], ans["ctl"])
		"PZ-BOUD-02":
			return Zone9Puzzles.boud02_check(v, ans)
		"PZ-BOUD-03":
			return Zone9Puzzles.boud03_check(v, ans)
	return {}


func test_answers_pass_mistakes_fail() -> void:
	var rules := {"PZ-NURS-01": "wrong_cube", "PZ-NURS-02": "wrong_mark", "PZ-NURS-03": "stopped",
		"PZ-BOUD-02": "wrong_pose", "PZ-BOUD-03": "wrong_rows"}
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			for pz in PZ9:
				var v := data.values(pz, lvl)
				var ok := _check(pz, v, Zone9Puzzles.solution(data, pz, lvl))
				check(ok.get("ok", false), "%s %s %s: the answer passes (%s)" % [prof, lvl, pz, ok])
				var bad := _check(pz, v, Zone9Puzzles.mistake(data, pz, lvl))
				check(not bad.get("ok", true) and bad.get("rule") == rules[pz], "%s %s %s: the mistake → %s (%s)" % [prof, lvl, pz, rules[pz], bad]))


func test_nurs01_coupling_and_signs() -> void:
	var v := data.values("PZ-NURS-01", "normal")
	var t: Array = [0, 0, 0, 0, 0]
	eq(Zone9Puzzles.nurs01_turn(v, t, 1, 1), [0, 1, 1, 0, 0], "normal: the coupling 2→3 turns the right one along")
	eq(Zone9Puzzles.nurs01_turn(v, t, 2, 1), [0, 0, 1, 0, 0], "the right one turns alone")
	eq(Zone9Puzzles.nurs01_turn(v, t, 0, -1), [3, 0, 0, 0, 0], "back one face")
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var w := data.values("PZ-NURS-01", lvl)
			for faces in w["cubes"]:
				var f: Array = faces
				check(not (f.has("moon") and f.has("wave")) and not (f.has("owl") and f.has("gear")),
					"%s %s: no moon + wave, no owl + gear on one block (%s)" % [prof, lvl, f])
			var r := Zone9Puzzles.nurs01_check(w, Zone9Puzzles.mistake(data, "PZ-NURS-01", lvl))
			eq(Array(r["params"]["wrong"]), [0], "%s %s: block 1 named" % [prof, lvl]))


func test_nurs02_mirror_trap_and_decoys() -> void:
	for lvl in LEVELS:
		var v := data.values("PZ-NURS-02", lvl)
		var ans: Array = Zone9Puzzles.nurs02_solution(v)
		for a in ans:
			if str(a[1]) in ["E", "W"]:
				var mirrored := [str(a[0]), "W" if str(a[1]) == "E" else "E"]
				var r := Zone9Puzzles.nurs02_check(v, [mirrored])
				check(not r["ok"] and Array(r["params"]["wrong"]).has("%s:%s" % mirrored), "%s: the wall «as seen» is wrong (%s)" % [lvl, mirrored])
		for d in v.get("decoy_cupboards", []):
			check(not Zone9Puzzles.nurs02_check(v, ans + [[str(d[0]), str(d[1])]])["ok"], "%s: a cupboard is not an exit (%s)" % [lvl, d])
		check(not Zone9Puzzles.nurs02_check(v, ans.slice(0, ans.size() - 1))["ok"] or ans.size() == 1, "%s: one exit short" % lvl)


func test_nurs03_switches_and_rails() -> void:
	var v := data.values("PZ-NURS-03", "normal")
	var s: Dictionary = Zone9Puzzles.nurs03_solution(v)
	eq(Zone9Puzzles.nurs03_run(v, s["rails"], s["ctl"]), "tunnel", "normal: the answer runs into the tunnel")
	eq(Zone9Puzzles.nurs03_run(v, s["rails"], {"S1": "left"}), "end", "normal: S1 left — the buffer")
	var r2: Array = Array(s["rails"]).duplicate()
	r2[3] = ""
	eq(Zone9Puzzles.nurs03_run(v, r2, s["ctl"]), "G4", "a gap without its rail — the engine stops there")
	check(not Zone9Puzzles.nurs03_fits("s1", "r") and not Zone9Puzzles.nurs03_fits("r", "r"), "the hump fits nowhere")
	var h := data.values("PZ-NURS-03", "hard")
	var sh: Dictionary = Zone9Puzzles.nurs03_solution(h)
	eq(Zone9Puzzles.nurs03_controls(h), ["A", "S3"], "hard: lever A and S3 (S1 / S2 on the rod)")
	eq(Zone9Puzzles.nurs03_run(h, sh["rails"], sh["ctl"]), "tunnel", "hard: the answer runs")
	eq(Zone9Puzzles.nurs03_run(h, sh["rails"], {"A": "left", "S3": "left"}), "loop", "hard: A left — the loop")
	eq(Zone9Puzzles.nurs03_run(h, sh["rails"], {"A": "right", "S3": "right"}), "end", "hard: S3 right — the buffer")


func test_boud01_stages_and_scale() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-BOUD-01", lvl)
			var sol: Dictionary = Zone9Puzzles.solution(data, "PZ-BOUD-01", lvl)
			check(Zone9Puzzles.boud01_drawer_check(v, sol["drawers"])["ok"], "%s %s: the drawers" % [prof, lvl])
			check(Zone9Puzzles.boud01_scale_check(v, sol["pens"])["ok"], "%s %s: the pens" % [prof, lvl])
			check(Zone9Puzzles.boud01_lock_check(v, sol["lock"])["ok"], "%s %s: the date lock" % [prof, lvl])
			eq(Array(sol["lock"]), [14, 10], "%s %s: 14 · X — the doctor's note" % [prof, lvl])
			check(Zone9Puzzles.boud01_drawer_check(v, Zone9Puzzles.mistake(data, "PZ-BOUD-01", lvl)["drawers"])["rule"] == "drawers",
				"%s %s: two drawers swapped" % [prof, lvl])
			# the petals: from bud to flower
			var petals: Array = v["petals"]
			for i in sol["drawers"].size():
				eq(int(petals[int(sol["drawers"][i]) - 1]), i + 1, "%s %s: drawer %d has %d petals" % [prof, lvl, i + 1, i + 1]))
	eq(Zone9Puzzles.boud01_scale_check(data.values("PZ-BOUD-01", "easy"), [8])["params"], {"diff": 30}, "easy: the needle shows 30")
	var n := data.values("PZ-BOUD-01", "normal")
	eq(Zone9Puzzles.boud01_scale_check(n, [8, 13])["rule"], "lighter", "normal: lighter")
	eq(Zone9Puzzles.boud01_scale_check(n, [24, 30, 19])["rule"], "heavier", "normal: heavier")
	eq(Zone9Puzzles.boud01_scale_check(data.values("PZ-BOUD-01", "hard"), [8])["rule"], "scale_diff", "hard: only «не встал»")
	var st := new_state("normal")
	eq(Zone9.boud01_stage(st), 1, "stage 1 at the start")
	Zone9.boud01_stage_done(st, 1)
	eq(Zone9.boud01_stage(st), 2, "stage 2 after the drawers")
	Zone9.boud01_stage_done(st, 2)
	eq(Zone9.boud01_stage(st), 3, "stage 3 after the tray (kept in the save)")
	var st2 := GameState.new(data)
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "load ok")
	eq(Zone9.boud01_stage(st2), 3, "the stage survives the save")


func test_boud03_feedback_by_level() -> void:
	for lvl in LEVELS:
		var v := data.values("PZ-BOUD-03", lvl)
		var r := Zone9Puzzles.boud03_check(v, Zone9Puzzles.mistake(data, "PZ-BOUD-03", lvl))
		eq(str(r["params"]["row_id"]), "A", "%s: the first wrong row is A" % lvl)
		eq(int(r["params"]["m"]), Array(v["rows_used"]).size(), "%s: m — the rows" % lvl)
		eq(int(r["params"]["n"]), int(r["params"]["m"]) - 1, "%s: all but one right" % lvl)
	check(data.has_line("FB-BOUD03-E") and data.has_line("FB-BOUD03-N") and data.has_line("FB-BOUD03-H"), "the three feedback lines")


func test_documents_from_values() -> void:
	var tr := func(k: String, p: Dictionary) -> String: return _tr(k, p)
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			data.text_level = lvl
			for doc in ["DOC-NURS-FRIEZE", "DOC-NURS-DRAWING", "DOC-BOUD-GRIMM-V", "DOC-BOUD-GRIMM-LIST"]:
				var t := Zone9.doc_text(data, lvl, doc, tr)
				check(t != "" and not t.contains("[") , "%s %s %s: built (%s)" % [prof, lvl, doc, t.left(80)])
			var fr := Zone9.doc_text(data, lvl, "DOC-NURS-FRIEZE", tr)
			eq(fr.split("\n").size(), 8, "%s %s: the rose has all eight signs" % [prof, lvl])
			var c := Zone9.doc_text(data, lvl, "DOC-BOUD-GRIMM-V", tr)
			check(c.contains("1930") == (lvl == "hard"), "%s %s: «talks since 1930» only on hard" % [prof, lvl])
			var l := Zone9.doc_text(data, lvl, "DOC-BOUD-GRIMM-LIST", tr)
			check(not l.contains("{"), "%s %s: the list's sums filled (%s)" % [prof, lvl, l.left(120)]))
	data.text_level = ""


func _enter(level: String) -> GameState:
	var st := new_state(level)
	st.set_flag("ev." + Zone8.END)
	return st


func test_entry_lantern_nursery_confession_end() -> void:
	var st := _enter("normal")
	check(Zone9.pending_entry(st), "after the end of zone 8 — zone 9 waits")
	var en := Zone9.enter(st)
	eq(str(en["to"]), "VP-GAL-1", "the gallery")
	eq(Array(en["lines"]), ["DLG-Z9-001"], "«Десять…»")
	check(Zone9.in_zone(st) and st.active_goals().has("G-35"), "G-35 (%s)" % [st.active_goals()])
	check(Zone9.pending_entry(st), "not seen yet")
	Zone9.entry_seen(st)
	check(not Zone9.pending_entry(st), "seen — not again")
	eq(Zone9.clock_hour(st), 22, "ten")
	var nd := Zone9.nursery_door(st)
	check(nd["handled"] and str(nd["to"]) == "" and Array(nd["lines"]) == ["DLG-NURSDOOR-Z9-DARK"], "dark without the lantern (%s)" % [nd])
	check(Zone9.lantern_ready(st, "VP-GAL-1", "VP-IDA-1") and not Zone9.lantern_ready(st, "VP-GAL-1", "VP-LIB-1"), "Ida's door — the lantern")
	eq(Zone9.lantern_start(st), ["DLG-IDA9-001", "DLG-IDA9-002", "DLG-IDA9-003", "DLG-IDA9-004"], "Ida's lines")
	check(st.has(Zone9.IDA_AT_DOOR), "Ida on the threshold")
	Zone9.lantern_done(st)
	check(st.inventory.has("IT-LANTERN") and st.has("ev." + Zone9.LANTERN) and not st.has(Zone9.IDA_AT_DOOR), "the lantern in the bag")
	check(not Zone9.lantern_ready(st, "VP-GAL-1", "VP-IDA-1"), "once")
	var nd2 := Zone9.nursery_door(st)
	check(str(nd2["to"]) == "VP-NURS-1" and st.gate_open("GT-NURS") and st.inventory.has("IT-LANTERN"), "the lantern on its hook; in (%s)" % [nd2])
	eq(Zone9.on_enter(st, "VP-NURS-1"), ["DLG-NURS-001", "DLG-NURS-002", "DLG-NURS-003"], "the nursery the first time")
	check(Zone9.on_enter(st, "VP-NURS-1").is_empty(), "once")
	# the secretaire → Veronica
	check(not Zone9.conf_ready(st, "PZ-NURS-03"), "no confession after the train")
	st.solve("PZ-BOUD-01")
	check(Zone9.conf_ready(st, "PZ-BOUD-01"), "Veronica right after the secretaire")
	eq(Zone9.conf_start(st).size(), 12, "twelve lines, no choices")
	var cd := Zone9.conf_done(st)
	check(st.clues.has("CL-VER-SALE") and Array(cd["lines"]) == ["DLG-BOUD-040"], "CL-VER-SALE; the bridge to the grid (%s)" % [cd])
	check(not Zone9.conf_ready(st, "PZ-BOUD-01"), "once")
	# eleven: the board, the blocks and the doll's house
	st.solve("PZ-CASE-04")
	eq(Zone9.after_solved(st, "PZ-CASE-04").get("line", ""), "DLG-Z9-OPEN-A", "the board with the nursery left: the blocks first")
	st.solve("PZ-NURS-01")
	eq(Zone9.after_solved(st, "PZ-NURS-01").get("line", ""), "DLG-Z9-OPEN-B", "then the doll's house")
	check(not Zone9.end_ready(st), "no end before eleven")
	st.solve("PZ-NURS-02")
	var a := Zone9.after_solved(st, "PZ-NURS-02")
	check(str(a["line"]) == "DLG-Z9-002" and str(a["sound"]) == "clock_strike_11" and st.has("ev." + Zone9.CALL), "eleven (%s)" % [a])
	eq(Zone9.clock_hour(st), 23, "eleven on the hall clock")
	check(Zone9.end_ready(st) and st.active_goals().has("G-41"), "Martha in the hall (G-41) (%s)" % [st.active_goals()])
	var u := Zone9.end_unsolved(st)
	check(not u["all_done"] and Array(u["names"]) == ["pz.title.PZ-BOUD-02"], "the ballerina left (%s)" % [u])
	st.set_flag("ev." + Zone9.NIGHT)
	st.set_flag("met.END9")
	Zone9.cancel_end(st)
	check(not st.has("ev." + Zone9.NIGHT) and not st.has("met.END9"), "«Остаться» takes her «Дальше» back")
	st.give("IT-BLUEPRINT-FRAG")
	Zone9.finish_zone(st)
	check(st.has("ev." + Zone9.END) and st.has("stolen.IT-BLUEPRINT-FRAG") and not st.inventory.has("IT-BLUEPRINT-FRAG"), "the fragment stolen")
	var nf := Zone9.night_frames(data)
	eq(Array(nf["spoken"]).size(), 1, "one spoken frame")
	eq(Array(nf["still"]).map(func(f: Dictionary) -> String: return str(f["frame"])), ["night2_gallery", "night2_ida_desk"], "two still frames")
	var stats := Zone9.end_stats(st)
	check(int(stats["puzzles_total"]) == 7 and int(stats["puzzles"]) == 4, "stats (%s)" % [stats])
	check(not Zone9.nursery_door(st)["handled"], "after the end the door is the door again")


func test_hard_one_thought_after_the_board() -> void:
	var st := _enter("hard")
	Zone9.enter(st)
	st.solve("PZ-CASE-04")
	eq(Zone9.after_solved(st, "PZ-CASE-04").get("line", ""), "DLG-Z9-OPEN-H", "hard: one thought")


func test_hints_front_of_zone9() -> void:
	var st := _enter("normal")
	Zone9.enter(st)
	eq(Hints.front(st)[0], Zone9.LANTERN, "first Ida's lantern")
	Zone9.lantern_done(st)
	check(not Hints.front(st).has(Zone9.LANTERN), "the lantern done")
	check(not Hints.front(st).has("PZ-BOUD-02"), "the ballerina is a bonus — not led to")
	Zone9.boud01_stage_done(st, 1)
	Zone9.boud01_stage_done(st, 2)
	st.last_puzzle = "PZ-BOUD-01"
	st.give("GT-P29")
	var sel := {}
	for i in 3:
		sel = Hints.select(st)
		Hints.commit(st, sel)
		if str(sel.get("stage", "")) == "precise":
			break
	if str(sel.get("target", "")) == "PZ-BOUD-01" and str(sel.get("stage", "")) == "precise":
		eq(str(sel["line"]), "HINT-NAV-BOUD01-P3", "the precise thought of the date lock")
	for pz in ["PZ-NURS-01", "PZ-NURS-02", "PZ-NURS-03", "PZ-BOUD-01", "PZ-BOUD-03", "PZ-CASE-04"]:
		st.solve(pz)
	Zone9.after_solved(st, "PZ-CASE-04")
	eq(Hints.front(st), [Zone9.END], "the end: Martha in the hall")


func test_layers_and_wave_page() -> void:
	var st := _enter("normal")
	Zone9.enter(st)
	check(PatchLayers.shown(st, "ida_light_strip"), "the strip of light under Ida's door")
	Zone9.lantern_done(st)
	check(not PatchLayers.shown(st, "ida_light_strip"), "gone with the lantern")
	st.solve("PZ-NURS-01")
	check(PatchLayers.shown(st, "chest_open"), "the chest open")
	st.solve("PZ-NURS-03")
	st.give("GT-P29")
	check(PatchLayers.shown(st, "train_in_tunnel") and PatchLayers.shown(st, "p29_open"), "the train in the tunnel, П29")
	for k in ["pz.nurs02.walls", "pz.boud01.release", "colour.wave", "compass.NW"]:
		check(not data.ui(k, "ru").begins_with("[") and not data.ui(k, "en").begins_with("["), "the string %s in RU and EN" % k)


## Spec 10.2 / 11.2 п. 6a (v0.2): the invoice of ARCH-04 is from 1927 in both sets — the zone-7 snapshot and card
## read the year from the number (the picture has no year drawn).
func test_invoice_year_is_1927_in_both_sets() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var p := Zone7.text_params(data, lvl)
			eq(str(p.get("invoice_year", "")), "1927", "%s %s: the invoice year" % [prof, lvl])
			eq(int(data.values("PZ-BOUD-03", lvl)["first_year"]), 1927, "%s %s: the list's first year" % [prof, lvl])
			eq(int(data.values("PZ-SEC-02", lvl)["letters_years"][0]), 1927, "%s %s: the first letter" % [prof, lvl])
			for k in ["snap.arch_invoice", "card.cl_altered_invoice"]:
				for lang in ["ru", "en"]:
					var t := data.ui(k, lang).replace("{invoice_year}", str(p["invoice_year"]))
					check(t.contains("1927") and not t.contains("1928"), "%s %s %s %s: «%s»" % [prof, lvl, k, lang, t])
			eq(str(data.values("PZ-ARCH-04", lvl)["invoice_no"]).left(5), "1927/", "%s %s: the number on the snapshot" % [prof, lvl]))


## slice-09-spec 10 «Роспись одна для обеих сборок»: the zone-9 close-ups carry the values as layers (ValueLayers9) —
## every place on the picture, enough places for the biggest level, and the layer's inputs differ test / release.
func test_value_layers_places_and_profiles() -> void:
	for a in ValueLayers9.ASSETS:
		check(ValueLayers.has_layer(a), "value layer of " + a)
	var places := {"CARS": ValueLayers9.CARS, "CUBES": ValueLayers9.CUBES, "FLOWERS": ValueLayers9.FLOWERS,
		"PENS": ValueLayers9.PENS, "POSES": ValueLayers9.POSES}
	for k in places:
		for p in places[k]:
			var q: Vector3 = p
			check(q.x > 0.0 and q.x < 1.0 and q.y > 0.0 and q.y < 1.0 and q.z > 0.0, "%s place %s on the picture" % [k, q])
	for q in [ValueLayers9.WEIGHT]:
		check(q.x > 0.0 and q.x < 1.0 and q.y > 0.0 and q.y < 1.0, "place %s on the picture" % q)
	var keep := data.values_profile
	var seen := {}
	for prof in ["test", "release"]:
		data.values_profile = prof
		for lvl in ["easy", "normal", "hard"]:
			var cars := Zone9.drawing_signs(data, lvl)
			var cubes: Array = data.values("PZ-NURS-01", lvl).get("cubes", [])
			var b1 := data.values("PZ-BOUD-01", lvl)
			var lid := Zone9Puzzles.boud02_lid(data.values("PZ-BOUD-02", lvl))
			check(cars.size() <= ValueLayers9.CARS.size() and cubes.size() <= ValueLayers9.CUBES.size(), "%s %s: car / cube places" % [prof, lvl])
			check(Array(b1.get("petals", [])).size() <= ValueLayers9.FLOWERS.size(), "%s %s: flower places" % [prof, lvl])
			check(Array(b1.get("pens", [])).size() <= ValueLayers9.PENS.size(), "%s %s: pen places" % [prof, lvl])
			seen["%s/%s" % [prof, lvl]] = [cars, cubes, b1.get("petals"), b1.get("pens"), lid]
	data.values_profile = keep
	for lvl in ["easy", "normal", "hard"]:
		var t: Array = seen["test/" + lvl]
		var r: Array = seen["release/" + lvl]
		for i in t.size():
			check(str(t[i]) != str(r[i]), "%s: layer input %d is the same in test and release — one painting would not differ" % [lvl, i])
	# the sprites artist 2 painted (docs/art/zone9-paint-log.md «Спрайты значений») are there under the names the layer asks
	for sid in data.ids("signs"):
		check(ResourceLoader.exists(ValueLayers9.sprite_path("drawing_wagon_" + str(sid))), "wagon sprite of " + str(sid))
	for n in range(1, 9):
		check(ResourceLoader.exists(ValueLayers9.sprite_path("inlay_flower_%d" % n)), "flower sprite of %d petals" % n)
	check(ResourceLoader.exists(ValueLayers9.sprite_path("cube_face")), "blank cube face sprite")
