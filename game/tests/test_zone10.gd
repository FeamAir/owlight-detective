extends TestCase
## Zone 10 (slice-10-spec v0.3): the checks of every zone-10 puzzle on every level and both value profiles (the answer
## passes, the typical mistake gives its rule), the cylinders, the pipes, the gears, the hooks, the morning in the
## kitchen, the boiler-room door, the threshold of the passage, lunch, the end of the zone, the hints' front and the
## text numbers taken from the values.

const LEVELS := ["easy", "normal", "hard"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func _check(pz: String, lvl: String, v: Dictionary, ans: Variant) -> Dictionary:
	match pz:
		"PZ-CEL-03":
			return Zone10Puzzles.cel03_check(v, ans["seq"], ans["turns"])
		"PZ-BOIL-01":
			return Zone10Puzzles.boil01_check(v, ans["fill"], str(ans["lever"]))
		"PZ-BOIL-02":
			return Zone10Puzzles.boil02_check(v, Zone10Puzzles.outlets(data, lvl), ans)
		"PZ-BIL-03":
			return Zone10Puzzles.bil03_check(v, ans)
		"PZ-STUDY-06":
			return Zone10Puzzles.study06_check(v, ans["pos"], ans["side"])
	return {}


func test_answers_pass_mistakes_fail() -> void:
	var rules := {"PZ-CEL-03": "wrong", "PZ-BOIL-02": "leak", "PZ-BIL-03": "wrong", "PZ-STUDY-06": "wrong"}
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			for pz in ["PZ-CEL-03", "PZ-BOIL-01", "PZ-BOIL-02", "PZ-BIL-03", "PZ-STUDY-06"]:
				var v := data.values(pz, lvl)
				var ok := _check(pz, lvl, v, Zone10Puzzles.solution(data, pz, lvl))
				check(ok.get("ok", false), "%s %s %s: the answer passes (%s)" % [prof, lvl, pz, ok])
				var bad := _check(pz, lvl, v, Zone10Puzzles.mistake(data, pz, lvl))
				var want: String = rules.get(pz, "wrong_easy" if lvl == "easy" else "wrong_dir")
				check(not bad.get("ok", true) and bad.get("rule") == want, "%s %s %s: the mistake → %s (%s)" % [prof, lvl, pz, want, bad]))


func test_cel04_cylinders() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-CEL-04", lvl)
			var path := Zone10Puzzles.cel04_shortest(v)
			eq(path.size(), int(v["shortest"]), "%s %s: the shortest run" % [prof, lvl])
			var st := Zone10Puzzles.cel04_start(v)
			check(not Zone10Puzzles.cel04_done(v, st), "%s %s: not done at the start" % [prof, lvl])
			for c in path:
				st = Zone10Puzzles.cel04_pour(v, st, int(c[0]), int(c[1]))
			check(Zone10Puzzles.cel04_done(v, st), "%s %s: the run opens the bolt (%s)" % [prof, lvl, st])
			var lim := Zone10Puzzles.cel04_limit(v)
			if lvl == "easy":
				eq(lim, 0, "easy: no safety valve")
			else:
				check(lim >= path.size(), "%s %s: the limit %d lets the shortest run through" % [prof, lvl, lim]))
	var v2 := {"caps": [8, 5, 3]}
	eq(Zone10Puzzles.cel04_pour(v2, [8, 0, 0], 0, 1), [3, 5, 0], "to the brim")
	eq(Zone10Puzzles.cel04_pour(v2, [3, 5, 0], 1, 2), [3, 2, 3], "to the brim of C")
	eq(Zone10Puzzles.cel04_pour(v2, [0, 5, 0], 0, 1), [0, 5, 0], "nothing flows from an empty one")


func test_boil02_flow_and_start() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-BOIL-02", lvl)
			var o := Zone10Puzzles.outlets(data, lvl)
			check(not Zone10Puzzles.boil02_check(v, o, {})["ok"], "%s %s: not solved at the start" % [prof, lvl])
			var f := Zone10Puzzles.boil02_flow(v, o, Zone10Puzzles.boil02_solution(v))
			check(not Array(f["steam"]).is_empty(), "%s %s: the steam runs (%s)" % [prof, lvl, f]))


func test_boil02_straight_sections_symmetric() -> void:
	# v0.4 6.5 п. 6: a straight section at 0 = 2 and 1 = 3 — «Пустить пар» takes either
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-BOIL-02", lvl)
			var o := Zone10Puzzles.outlets(data, lvl)
			var ans := Zone10Puzzles.boil02_solution(v)
			var g: Array = Zone10Puzzles.boil02_grid(v)
			for k in ans.keys():
				var xy: PackedStringArray = str(k).split(",")
				if str(g[int(xy[1])][int(xy[0])]["kind"]) == "I":
					ans[k] = (int(ans[k]) + 2) % 4
			check(Zone10Puzzles.boil02_check(v, o, ans)["ok"], "%s %s: the straight ones turned by 180° still run" % [prof, lvl]))


func test_boil03_tracings_snap_once() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-BOIL-03", lvl)
			var sol: Dictionary = Zone10Puzzles.boil03_solution(v, lvl)
			check(Zone10Puzzles.boil03_done(v, lvl, sol["placed"], sol["rot"]), "%s %s: the solution snaps all" % [prof, lvl])
			check(not Zone10Puzzles.boil03_done(v, lvl, {}, Zone10Puzzles.boil03_start_rot(v, lvl)), "%s %s: nothing laid" % [prof, lvl])
			for t in Zone10Puzzles.boil03_own(v, lvl):
				var at: Array = sol["placed"][t]
				var a := Vector2i(int(at[0]), int(at[1]))
				check(Zone10Puzzles.boil03_snaps(v, lvl, t, a, 0), "%s %s %s: upright on its crosses" % [prof, lvl, t])
				if lvl != "easy":
					check(not Zone10Puzzles.boil03_snaps(v, lvl, t, a, 180), "%s %s %s: upside down does not snap" % [prof, lvl, t])
			if lvl == "hard":
				for c in Zone10Puzzles.boil03_scheme(v, lvl):
					for r in [0, 90, 180, 270]:
						check(not Zone10Puzzles.boil03_snaps(v, lvl, "foreign", c["at"], r), "hard: the foreign tracing snaps nowhere"))


func test_study06_links_and_sides() -> void:
	var v := data.values("PZ-STUDY-06", "normal")
	eq(Zone10Puzzles.study06_move(v, [1, 2, 2], 1, 1), [1, 3, 3], "B leads C")
	eq(Zone10Puzzles.study06_move(v, [1, 2, 2], 2, 1), [1, 2, 3], "C alone")
	eq(Zone10Puzzles.study06_move(v, [1, 4, 3], 1, 1), [], "C at the edge: B does not move")
	check(Zone10Puzzles.study06_sided(v) and not Zone10Puzzles.study06_sided(data.values("PZ-STUDY-06", "easy")), "the nose on normal only")
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var w := data.values("PZ-STUDY-06", lvl)
			var path := Zone10Puzzles.study06_path(w)
			check(not path.is_empty(), "%s %s: the target is reached (%d moves)" % [prof, lvl, path.size()])
			var s := Zone10Puzzles.study06_start(w)
			var pos: Array = s["pos"]
			var side: Array = s["side"]
			for m in path:
				if str(m[0]) == "move":
					pos = Zone10Puzzles.study06_move(w, pos, int(m[1]), int(m[2]))
				else:
					side[int(m[1])] = "R" if str(side[int(m[1])]) == "L" else "L"
			check(Zone10Puzzles.study06_check(w, pos, side)["ok"], "%s %s: the path ends on the grease (%s %s)" % [prof, lvl, pos, side]))


func test_boil04_route_arrows() -> void:
	# 6.7 v0.6: one arrow per fork of the level's route (3 / 6 / 7), L / S / R, not more than two on a scrap
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-BOIL-04", lvl)
			var route: Array = v.get("route", [])
			eq(route.size(), {"easy": 3, "normal": 6, "hard": 7}[lvl], "%s %s: forks" % [prof, lvl])
			check(route.all(func(x: Variant) -> bool: return str(x) in ["L", "S", "R"]), "%s %s: L / S / R" % [prof, lvl])
			var arrows := Zone10Snaps.plans_arrows(v)
			eq(arrows.size(), route.size(), "%s %s: an arrow per fork" % [prof, lvl])
			for a in arrows:
				check(arrows.count(a) <= 2, "%s %s: not more than two arrows on scrap %d (%s)" % [prof, lvl, int(a), arrows]))


func test_cel03_easy_by_step() -> void:
	var v := data.values("PZ-CEL-03", "easy")
	var ans: Array = Zone10Puzzles.cel03_solution(v)["seq"]
	check(Zone10Puzzles.cel03_step_ok(v, [], int(ans[0])), "the first handle")
	check(not Zone10Puzzles.cel03_step_ok(v, [], int(ans[1])), "another first — back")
	check(not Zone10Puzzles.cel03_turns(v) and Zone10Puzzles.cel03_turns(data.values("PZ-CEL-03", "hard")), "turns on normal / hard")


func _enter(level: String) -> GameState:
	var st := new_state(level)
	st.set_flag("ev." + Zone9.END)
	return st


func test_entry_door_lunch_end() -> void:
	var st := _enter("normal")
	check(Zone10.pending_entry(st), "after «Конец зоны 9» — zone 10 waits")
	var en := Zone10.enter(st)
	eq(str(en["to"]), "VP-KIT-1", "the kitchen")
	eq(Array(en["lines"])[0], "DLG-Z10-001", "the morning scene")
	check(st.inventory.has("IT-CELLAR-KEY") and st.clues.has("CL-LAUNDRY") and st.documents.has("DOC-KITCHEN-LAUNDRY"), "the gives of the morning")
	check(st.active_goals().has("G-42"), "G-42 (%s)" % [st.active_goals()])
	Zone10.entry_seen(st)
	check(not Zone10.pending_entry(st), "seen — not again")
	eq(Zone10.clock_hour(st), 9, "nine")
	# the cellar, the first time
	eq(Zone10.on_enter(st, "VP-CEL-1"), ["DLG-CEL-001", "DLG-CEL-002", "DLG-CEL-003"], "the cellar the first time")
	check(Zone10.on_enter(st, "VP-CEL-1").is_empty(), "once")
	# the boiler door: shut, then stuck with the key, then open after the gauges
	st.inventory.erase("IT-VALVE-KEY")
	var d1 := Zone10.boiler_door(st)
	check(d1["handled"] and str(d1["to"]) == "" and Array(d1["lines"]) == ["DLG-CEL-030"], "shut (%s)" % [d1])
	st.give("IT-VALVE-KEY")
	var d2 := Zone10.boiler_door(st)
	eq(Array(d2["lines"]), ["DLG-CEL-030", "DLG-CEL-031"], "the stem does not go")
	st.solve("PZ-CEL-04")
	var d3 := Zone10.boiler_door(st)
	check(str(d3["to"]) == "VP-BOIL-1" and st.gate_open("GT-P31") and st.is_solved("PZ-CEL-05"), "CEL-05 → П31 (%s)" % [d3])
	eq(Array(d3["lines"]), ["DLG-CEL-032"], "the stem turns")
	var d4 := Zone10.boiler_door(st)
	check(str(d4["to"]) == "VP-BOIL-1" and Array(d4["lines"]).is_empty(), "open — straight in")
	# lunch: BOIL-01, CEL-02 and a passage
	for pz in ["PZ-CEL-02", "PZ-BOIL-03", "PZ-BOIL-02", "PZ-BOIL-01"]:
		st.solve(pz)
	check(Zone10.after_solved(st, "PZ-BOIL-01").is_empty(), "no lunch before a passage is open")
	check(Zone10.threshold(st, "HS-CEL-RACKS").is_empty(), "no threshold before the rack moves")
	st.solve("PZ-CEL-01")
	st.solve("PZ-CEL-03")
	check(st.gate_open("GT-P33"), "П33")
	var th := Zone10.threshold(st, "HS-CEL-RACKS")
	eq(str(th.get("picture", "")), "cu_pass_threshold_w", "the west threshold")
	var a := Zone10.after_solved(st, "PZ-CEL-03")
	check(str(a.get("line", "")) == "DLG-Z10-LUNCH-001" and str(a.get("sound", "")) == "martha_bell" and st.has("ev." + Zone10.LUNCH), "the bell (%s)" % [a])
	eq(Zone10.clock_hour(st), 13, "one o'clock")
	check(Zone10.after_solved(st, "PZ-CEL-03").is_empty(), "once")
	check(Zone10.end_ready(st), "Martha in the kitchen")
	var u := Zone10.end_unsolved(st)
	check(not u["all_done"] and Array(u["puzzles"]).has("PZ-BOIL-04"), "the firebox left (%s)" % [u])
	check(not Array(u["puzzles"]).has("PZ-STUDY-06"), "the study's bookcase needs BIL-03 first — not asked")
	st.set_flag("ev." + Zone10.SIT)
	st.set_flag("met.END10")
	Zone10.cancel_end(st)
	check(not st.has("ev." + Zone10.SIT) and not st.has("met.END10"), "«Остаться» takes «Садитесь» back")
	Zone10.finish_zone(st)
	check(st.has("ev." + Zone10.END), "the end of zone 10")
	var stats := Zone10.end_stats(st)
	check(int(stats["puzzles_total"]) == 11 and int(stats["puzzles"]) == 8, "stats (%s)" % [stats])
	check(Zone10.threshold(st, "HS-CEL-RACKS").is_empty(), "after the end — no threshold scene")


func test_threshold_lines_by_level() -> void:
	var st := _enter("normal")
	Zone10.enter(st)
	st.give("GT-P33")
	eq(Zone10.threshold_line(st), "DLG-Z10-OPEN-A", "the feather first")
	st.give("IT-FEATHER-6")
	eq(Zone10.threshold_line(st), "DLG-Z10-OPEN-B", "then the crumbs")
	st.give("CL-CRUMBS")
	eq(Zone10.threshold_line(st), "DLG-Z10-THRESH", "all done")
	var h := _enter("hard")
	Zone10.enter(h)
	eq(Zone10.threshold_line(h), "DLG-Z10-OPEN-H", "hard: one thought")


func test_hints_front_of_zone10() -> void:
	var st := _enter("normal")
	Zone10.enter(st)
	Zone10.entry_seen(st)
	var fr := Hints.front(st)
	check(fr.has("PZ-CEL-02") and not fr.has("PZ-BOIL-04"), "the cellar; the firebox is a bonus (%s)" % [fr])
	check(fr.has("PZ-BIL-03") and fr.has("PZ-CEL-03"), "both branches of Ф-V-1 until one opens")
	st.give("GT-P33")
	check(not Hints.front(st).has("PZ-BIL-03"), "the west passage open — the study branch is not led to")
	for pz in ["PZ-CEL-02", "PZ-CEL-04", "PZ-CEL-05", "PZ-BOIL-03", "PZ-BOIL-02", "PZ-BOIL-01", "PZ-CEL-01", "PZ-CEL-03"]:
		st.solve(pz)
	Zone10.after_solved(st)
	eq(Hints.front(st)[0], Zone10.END, "after the bell: Martha in the kitchen")


func test_text_params_from_values() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var p := Zone10.text_params(data, lvl)
			eq(str(p.get("lunch_time", "")), Zone10.num(data.values("EV-Z10-LUNCH", lvl).get("clock", "")), "%s %s: {lunch_time}" % [prof, lvl])
			eq(str(p.get("felix_back_time", "")), Zone10.num(data.values("SNAP-BUS-SCHEDULE", lvl).get("felix_seen", "")), "%s %s: {felix_back_time}" % [prof, lvl])
			var o: Dictionary = data.values("PZ-BOIL-03", lvl)["outlets"]
			eq(str(p.get("route_valve", "")), Zone10.num(o["valve"]), "%s %s: the valve outlet" % [prof, lvl]))
	for k in ["DLG-JUL10-023", "fact.felix.back"]:
		for lang in ["ru", "en"]:
			var t := data.ui(k, lang) if data.ui(k, lang) != "" else data.line_text(k, lang)
			check(t != "", "%s %s: the text exists" % [k, lang])


## QA r1 В-3: the solve card of STUDY-06 / CEL-03 names the passage, never a raw key «[opened.gt-p32]».
func test_opened_names_of_the_passages() -> void:
	for gt in ["GT-P32", "GT-P33"]:
		for lang in ["ru", "en"]:
			var n := SolveFlow.opened_name(gt, data, lang)
			check(n != "" and not n.contains("[") and not n.contains("opened."), "%s %s: «%s»" % [gt, lang, n])


## QA zone 10 r2 (slice-13-texts 8.3): F6's description names the moon on easy / normal; on hard the sign is smeared
## (item.feather6.desc2.hard) — the moon would give the SE side of OBS-05 away.
## Decision 88 (spec 13 19.4): the card and the icon too — on hard nothing about F6 shows the moon.
func test_feather6_desc_hides_the_moon_on_hard() -> void:
	for lvl in LEVELS:
		data.text_level = lvl
		for key in [data.item_desc_key("IT-FEATHER-6"), str(data.clue("CL-PATH-F6").get("text", ""))]:
			for lang in ["ru", "en"]:
				var t := data.ui(key, lang).to_lower()
				var moon := t.contains("лун") or t.contains("moon")
				check(moon == (lvl != "hard"), "%s %s: F6 %s — %s" % [lvl, lang, key, t])
		var icon := data.item_icon_name("IT-FEATHER-6")
		if lvl == "hard":
			check(icon.begins_with("item_feather6_hard"), "hard: F6's icon is the smeared one (%s)" % icon)
			var tex := data.item_texture("IT-FEATHER-6")
			check(tex != null and tex != data.texture("items", "item_feather6"), "hard: not the moon icon")
		else:
			eq(icon, "item_feather6", "%s: the moon icon" % lvl)
	data.text_level = ""


## QA zone 10 r2 Н-3: from VP-STUDY-1 the bookcase's leaf (≈ 3.9 m) is nearer than the safe (5.8 m) — its layer goes
## over safe_open though it is the larger one (patches.yaml over:); elsewhere the smaller stays on top.
func test_bookcase_layer_over_the_safe() -> void:
	var st := new_state("normal")
	st.solve("PZ-STUDY-04")
	st.solve("PZ-STUDY-06")
	var ids: Array = PatchLayers.top_first(st, PatchLayers.for_vp(st, "VP-STUDY-1")).map(
		func(p: Dictionary) -> String: return str(p["id"]))
	check(ids.has("bookcase_open") and ids.has("safe_open"), "both layers shown (%s)" % [ids])
	check(ids.find("bookcase_open") < ids.find("safe_open"), "the leaf over the safe (top first: %s)" % [ids])


## QA full-run r2 Н-10: after П32 the panorama shows the bookcase swung open — its tap opens the open close-up
## (cu_study_bookcase_open) with «Вот куда уходили по ночам», not the card cut from the old, closed panorama.
func test_open_bookcase_tap_shows_the_open_closeup() -> void:
	var st := new_state("normal")
	st.solve("PZ-STUDY-06")
	check(st.gate_open("GT-P32"), "П32 open")
	st.vp = "VP-STUDY-1"
	var r := Interactions.tap_hotspot(st, "HS-STUDY-BOOKCASE")
	eq([r["kind"], r["asset"]], ["closeup", "cu_study_bookcase_open"], "the open close-up")
	check(r["lines"].has("DLG-STUDY-060"), "Clara's line")
