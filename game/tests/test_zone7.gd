extends TestCase
## Zone 7 (slice-07-spec v0.2): the checks of every zone-7 puzzle on every level and both value profiles (the answer
## passes, the typical mistake gives its rule), the documents from values, the plates (Ф-IV-2), the fragment scene and
## the end of the zone.

const LEVELS := ["easy", "normal", "hard"]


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


func test_work04_chain_and_feedback() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-WORK-04", lvl)
			var ans: Array = Zone7Puzzles.solution(data, "PZ-WORK-04", lvl)
			check(not ans.has(-1), "%s %s: every wheel of the chain is in the tray" % [prof, lvl])
			check(Zone7Puzzles.work04_check(v, ans)["ok"], "%s %s: the drive turns" % [prof, lvl])
			var r := Zone7Puzzles.work04_check(v, Zone7Puzzles.mistake(data, "PZ-WORK-04", lvl))
			check(not r["ok"] and r["rule"] == "wrong_axle" and int(r["params"]["n"]) == 1, "%s %s: swapped — axle A (%s)" % [prof, lvl, r])
			var empty: Array = []
			for i in int(v["axles"]):
				empty.append(-1)
			check(not Zone7Puzzles.work04_check(v, empty)["ok"], "%s %s: empty axles do not turn" % [prof, lvl])
			check(Zone7Puzzles.work04_chain(v) == Zone7Puzzles._ints(v["answer"]), "%s %s: the chain is the answer of values" % [prof, lvl]))


func test_pier02_weights() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-PIER-02", lvl)
			var ans: Array = Zone7Puzzles.solution(data, "PZ-PIER-02", lvl)
			check(Zone7Puzzles.pier02_check(v, ans)["ok"], "%s %s: the pole comes down" % [prof, lvl])
			var r := Zone7Puzzles.pier02_check(v, Zone7Puzzles.mistake(data, "PZ-PIER-02", lvl))
			check(r["rule"] == "lighter" and int(r["params"]["diff"]) > 0, "%s %s: one weight less — lighter (%s)" % [prof, lvl, r])
			var all: Array = []
			for i in Zone7Puzzles._ints(v["weights"]).size():
				all.append(i)
			check(Zone7Puzzles.pier02_check(v, all)["rule"] == "heavier", "%s %s: all of them — heavier" % [prof, lvl])
			# exactly one set of weights is the pole (2^n sets)
			var ws := Zone7Puzzles._ints(v["weights"])
			var n := 0
			for mask in range(1 << ws.size()):
				var sum := 0
				for i in ws.size():
					if mask & (1 << i):
						sum += int(ws[i])
				if sum == int(v["pole"]):
					n += 1
			check(n == 1, "%s %s: one set weighs as the pole (%d)" % [prof, lvl, n])
			check((v.get("unmarked") != null) == (lvl == "hard"), "%s %s: the unmarked weight only on hard" % [prof, lvl]))


func test_pier03_search() -> void:
	for lvl in LEVELS:
		var v := data.values("PZ-PIER-03", lvl)
		var t := Zone7Puzzles.pier03_targets(v)
		check(t.size() == {"easy": 4, "normal": 6, "hard": 8}[lvl], "%s: targets by the spec" % lvl)
		check(not Zone7Puzzles.pier03_done(v, t.slice(1)), "%s: one missing — not done" % lvl)
		check(Zone7Puzzles.pier03_done(v, t), "%s: all found" % lvl)
		for d in v.get("decoys", []):
			check(Zone7Puzzles.pier03_spot_at(v, Vector2(float(d[0]), float(d[1]))) == "", "%s: a decoy is not a target" % lvl)
		for s in t:
			var at: Array = v["spots"][s]["at"]
			check(Zone7Puzzles.pier03_spot_at(v, Vector2(float(at[0]), float(at[1]))) == str(s), "%s: %s found by its place" % [lvl, s])
		check(not t.has("oil") and t.has("water_gate"), "%s: no oil (v0.2); the water gate (LL-5)" % lvl)
		# QA paint r1 Б-1: the tap radius on the screen never below 48 dp; a decoy finds nothing
		var px := Vector2(1000, 450)
		var at0: Array = v["spots"][t[0]]["at"]
		var p0 := Vector2(float(at0[0]), float(at0[1]))
		check(Zone7Puzzles.pier03_spot_near(v, p0 + Vector2(44, 0) / px, px, 48.0) == str(t[0]), "%s: 44 px off — found" % lvl)
		check(Zone7Puzzles.pier03_spot_near(v, p0 + Vector2(0, 80) / px, px, 48.0) != str(t[0]), "%s: 80 px off — not it" % lvl)
		for d in v.get("decoys", []):
			check(Zone7Puzzles.pier03_spot_near(v, Vector2(float(d[0]), float(d[1])), px, 48.0) == "", "%s: a decoy finds nothing" % lvl)
		# decision 70a: N / H — `taps` empty taps in a row (any pace) → a pause growing 3 → 6 → 10 → 10; a new find
		# resets the run and the growth; easy never
		var g: Dictionary = v.get("guess", {})
		check(g.is_empty() == (lvl == "easy"), "%s: the pause against guessing only on N / H" % lvl)
		var st := {}
		var got: Array = []
		for i in 21:
			var pz_ := Zone7Puzzles.pier03_guess(v, st)
			if pz_ > 0.0:
				got.append(pz_)
		check(got == ([] if lvl == "easy" else [3.0, 6.0, 10.0, 10.0]), "%s: 21 empty taps → pauses %s" % [lvl, got])
		for i in 4:
			Zone7Puzzles.pier03_guess(v, st)
		Zone7Puzzles.pier03_guess(v, st, true)                      # a find in between: the run and the growth reset
		var after: Array = []
		for i in 5:
			after.append(Zone7Puzzles.pier03_guess(v, st))
		check(after == ([0.0, 0.0, 0.0, 0.0, 0.0] if lvl == "easy" else [0.0, 0.0, 0.0, 0.0, 3.0]),
			"%s: after a find — 5 in a row again, from 3 s (%s)" % [lvl, after])


func test_pier04_route_and_inventory() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-PIER-04", lvl)
			var wp := Zone7Puzzles.pier04_waypoints(v)
			check(Zone7Puzzles.pier04_check(v, wp)["ok"], "%s %s: the route" % [prof, lvl])
			var bad: Array = wp.duplicate()
			bad.reverse()
			check(not Zone7Puzzles.pier04_check(v, bad)["ok"], "%s %s: reversed — no" % [prof, lvl])
			var tail := Zone7Puzzles.pier04_tail(v)
			check(tail.is_empty() == (lvl != "hard"), "%s %s: the tail of the route only on hard" % [prof, lvl])
			var txt := Zone7.doc_text(data, lvl, "DOC-SHED-INVENTORY", _tr)
			check(txt.contains("Канат") and not txt.contains("{"), "%s %s: the inventory text filled" % [prof, lvl])
			var pv := data.values("PZ-PIER-02", lvl)
			if lvl == "hard":
				check(txt.contains(str(int(pv["unmarked"]))), "%s hard: the unmarked weight in the inventory" % prof)
			var route := Zone7.route_text(data, Zone7Puzzles.pier04_steps_on_chart(v), _tr)
			check(route != "" and not route.contains("{"), "%s %s: the caption of the chart (%s)" % [prof, lvl, route]))


func test_arch02_plates_and_wheels() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-ARCH-02", lvl)
			check(Zone7Puzzles.arch02_check(v, Zone7Puzzles.solution(data, "PZ-ARCH-02", lvl))["ok"], "%s %s: the chest opens" % [prof, lvl])
			var r := Zone7Puzzles.arch02_check(v, Zone7Puzzles.mistake(data, "PZ-ARCH-02", lvl))
			check(r["rule"] == "wrong_wheel", "%s %s: one wheel off" % [prof, lvl])
			check((int(r["params"].get("n", 0)) == 1) == (lvl == "easy"), "%s %s: easy names the wheel (%s)" % [prof, lvl, r])
			check(not Zone7Puzzles.arch02_check(v, v["wheels_start"])["ok"], "%s %s: the start is not the code" % [prof, lvl])
			var plate := Zone7.doc_text(data, lvl, "DOC-MAKER-PLATE", _tr)
			check(plate.contains(Zone7.digits(v["patent_no"])), "%s %s: the patent on the plate" % [prof, lvl])
			if lvl != "easy":
				check(plate.contains(Zone7.digits(v["serial_no"])), "%s %s: the serial on the plate" % [prof, lvl])
			check((v.get("serial_no") != null) == (lvl != "easy"), "%s %s: no serial on easy" % [prof, lvl]))


func test_arch03_one_place() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-ARCH-03", lvl)
			var ans: Dictionary = Zone7Puzzles.solution(data, "PZ-ARCH-03", lvl)
			check(Zone7Puzzles.arch03_check(v, ans)["ok"], "%s %s: on the pinholes" % [prof, lvl])
			check(Zone7Puzzles.arch03_check(v, Zone7Puzzles.mistake(data, "PZ-ARCH-03", lvl))["rule"] == "wrong_place", "%s %s: 180° — no" % [prof, lvl])
			check(not Zone7Puzzles.arch03_fits(v, Zone6Puzzles._pos(v["start"])), "%s %s: the start is not the answer" % [prof, lvl])
			var n := 0
			var g: Array = v.get("grid", [7, 7])
			for rot in Zone7Puzzles.ROTS:
				for fl in [false, true]:
					for x in int(g[0]):
						for y in int(g[1]):
							if Zone7Puzzles.arch03_fits(v, {"rot": rot, "flip": fl, "cell": [x, y]}):
								n += 1
			check(n == 1, "%s %s: one place of 392 (%d)" % [prof, lvl, n]))


func test_arch04_scraps_and_compare() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-ARCH-04", lvl)
			var sc := Zone7Puzzles.arch04_scraps(v)
			check(sc.size() == int(v["pieces"]) + int(v["foreign"]), "%s %s: scraps + foreign" % [prof, lvl])
			var rot := {}
			for s in sc:
				rot[str(s["id"])] = int(s["rot"])
			var aside: Array = []
			if int(v["foreign"]) > 0 or bool(v.get("rotate", false)):
				check(not Zone7Puzzles.arch04_assembled(v, rot, aside), "%s %s: not assembled at the start" % [prof, lvl])
			for s in sc:
				rot[str(s["id"])] = 0
				if bool(s["foreign"]):
					aside.append(str(s["id"]))
			check(Zone7Puzzles.arch04_assembled(v, rot, aside), "%s %s: assembled" % [prof, lvl])
			check(Zone7Puzzles.arch04_check(v, Zone7Puzzles.solution(data, "PZ-ARCH-04", lvl))["ok"], "%s %s: sum and signature" % [prof, lvl])
			check(Zone7Puzzles.arch04_check(v, Zone7Puzzles.mistake(data, "PZ-ARCH-04", lvl))["rule"] == "same_field", "%s %s: a same field" % [prof, lvl])
			check(int(v["sum_true"]) != int(v["sum_altered"]), "%s %s: the sums differ" % [prof, lvl])
			for k in ["doc.arch.invoice", "doc.arch.invoice_folder"]:
				check(not data.ui(k, "ru").contains("Гримм") and not data.ui(k, "en").contains("Grimm"), "%s: no Grimm (v0.2)" % k))


func test_arch05_tower_door() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-ARCH-05", lvl)
			var need := Zone7Puzzles.arch05_needed(v)
			check(need.has("door"), "%s %s: d1 «door» is needed" % [prof, lvl])
			check(need.size() == ({"easy": 3, "normal": 5, "hard": 1}[lvl]), "%s %s: %s" % [prof, lvl, need])
			for d in v["differences"]:
				check(Zone7Puzzles.arch05_spot_at(v, Zone7Puzzles.spot_frac(v, str(d))) == str(d), "%s %s: %s under its mark" % [prof, lvl, d])
			# QA z7 r1: on the screen (a picture ~770 × 346 px) a finger 40 px off a difference still hits it, the
			# nearest one wins, and an empty corner hits nothing
			var px := Vector2(770, 346)
			for d in v["differences"]:
				var c := Zone7Puzzles.spot_frac(v, str(d))
				for off in [Vector2(40, 0), Vector2(0, 40), Vector2(-28, 28)]:
					check(Zone7Puzzles.arch05_spot_near(v, c + off / px, px, UiKit.TAP * 0.5) == str(d),
						"%s %s: %s hit 40 px off" % [prof, lvl, d])
			check(Zone7Puzzles.arch05_spot_near(v, Vector2(0.97, 0.05), px, UiKit.TAP * 0.5) == "", "%s %s: empty corner" % [prof, lvl])
			if not Zone7Puzzles.arch05_answer_one(v):
				check(Zone7Puzzles.arch05_done(v, need) and not Zone7Puzzles.arch05_done(v, need.slice(1)), "%s %s: done when all found" % [prof, lvl])
				check(Zone7Puzzles.mistake(data, "PZ-ARCH-05", lvl) == null, "%s %s: a search has no wrong answer" % [prof, lvl])
				continue
			# hard: one answer — only the door is right; every other difference is «old», an empty place «same»
			var ok := 0
			for d in v["differences"]:
				var r := Zone7Puzzles.arch05_check(v, Zone7Puzzles.spot_frac(v, str(d)))
				if r["ok"]:
					ok += 1
					check(str(d) == "door", "%s: the answer is the door, not %s" % [prof, d])
				else:
					check(r["rule"] == "old" and int(r["params"]["photo_year_late"]) == int(v["photo_year_late"]), "%s: %s is old (%s)" % [prof, d, r])
			check(ok == 1, "%s hard: one answer (%d)" % [prof, ok])
			check(Zone7Puzzles.arch05_check(v, Zone7Puzzles.solution(data, "PZ-ARCH-05", lvl))["ok"], "%s hard: the solution" % prof)
			check(Zone7Puzzles.arch05_check(v, Zone7Puzzles.mistake(data, "PZ-ARCH-05", lvl))["rule"] == "old", "%s hard: the mistake" % prof)
			check(Zone7Puzzles.arch05_check(v, Vector2(0.97, 0.03))["rule"] == "same", "%s hard: nothing there — same" % prof)
			check(int(v["photo_year"]) < int(v["photo_year_late"]) and int(v["photo_year_late"]) <= 1930, "%s: the years" % prof)
			var t := data.line_text("FB-ARCH05-OLD", "ru", {"photo_year_late": Zone7.num(v["photo_year_late"])})
			check(t.contains(Zone7.num(v["photo_year_late"])) and not t.contains("{"), "%s: FB-ARCH05-OLD names the year «%s»" % [prof, t]))


## v0.3: the comparison is at the fountain (HS-ALLEY-TOWER), after the photographs; hidden once solved; hard — two photos.
func test_arch05_where_and_photos() -> void:
	var hs := data.hotspot("HS-ALLEY-TOWER")
	check(str(hs.get("vp", "")) == "VP-ALLEY-1", "HS-ALLEY-TOWER on VP-ALLEY-1")
	for lvl in LEVELS:
		var st := new_state(lvl)
		st.set_flag("ev." + Zone7.ENTER)
		check(not Interactions.hotspot_active(st, hs), "%s: hidden before the hatch and the photos" % lvl)
		st.set_flag("gate.GT-P30")
		check(not Interactions.hotspot_active(st, hs), "%s: hidden before the photos" % lvl)
		Interactions.tap_hotspot(st, "HS-ARCH-PHOTOS")
		check(st.snapshots.has("SNAP-ARCH-TOWER-OLD"), "%s: the old photo" % lvl)
		check(st.snapshots.has("SNAP-ARCH-TOWER-LATE") == (lvl == "hard"), "%s: the late photo only on hard" % lvl)
		check(Interactions.hotspot_active(st, hs), "%s: the tower at the fountain after the photos" % lvl)
		st.solve("PZ-ARCH-05")
		check(not Interactions.hotspot_active(st, hs), "%s: hidden once solved" % lvl)
		check(st.clues.has("CL-TOWER-DOOR"), "%s: CL-TOWER-DOOR" % lvl)
	var hc := data.hotspot("HS-CORR-WINDOW")
	check(not str(hc.get("action", {})).contains("PZ-ARCH-05"), "the corridor window no longer opens ARCH-05")
	check(str(data.node("PZ-ARCH-05").get("on_solved_line_by_level", {}).get("hard", "")) == "DLG-ARCH-052-H", "hard ending line")


func test_plates_give_patent_and_felix_topic() -> void:
	for branch in ["HS-STUDY-MIDNIGHT", "HS-HALL-CLOCK"]:
		var st := new_state("normal")
		st.set_flag("ev." + Zone7.ENTER)
		st.solve("PZ-STUDY-02")
		st.solve("PZ-HALL-01")
		var res := Interactions.tap_hotspot(st, branch)
		check(res["kind"] == "document" and res["doc"] == "DOC-MAKER-PLATE", "%s: the plate (%s)" % [branch, res])
		check(st.clues.has("CL-PATENT-NO"), "%s: CL-PATENT-NO" % branch)
	var st2 := new_state("easy")
	st2.set_flag("ev." + Zone7.ENTER)
	st2.give("IT-PUNCH-CARD")
	var r2 := Interactions.tap_hotspot(st2, "HS-STUDY-MIDNIGHT")
	check(r2["lines"].has("DLG-STUDY-Z7-PLATE-E") and r2["lines"].has("DLG-STUDY-Z7"), "easy plate line + «Не при нём» (%s)" % [r2["lines"]])
	var r3 := Interactions.tap_hotspot(st2, "HS-HALL-CLOCK")
	check(r3["lines"].has("DLG-HALL-Z7-MECH"), "the hall plate after Midnight: «the same plate» (%s)" % [r3["lines"]])
	# FELIXSTUDY.archive only after the hatch was seen (11.2 п. 9)
	var dl: Dictionary = data.raw["npcs"]["dialogs"]["FELIXSTUDY"]
	for t in dl["topics"]:
		if str(t["id"]) == "FELIXSTUDY.archive":
			check(not st2.cond_ok(t.get("when")), "no «Мансарда» before the hatch")
			st2.set_flag("seen.hs.HS-GAL-HATCH")
			check(st2.cond_ok(t.get("when")), "«Мансарда» after the hatch")


func test_gearcards_hard_only() -> void:
	for lvl in LEVELS:
		var st := new_state(lvl)
		st.set_flag("ev." + Zone7.ENTER)
		var kids := Interactions.children_of(st, "HS-IDA-DESK").map(func(c: Dictionary) -> String: return str(c["id"]))
		check(kids.has("gearcards") == (lvl == "hard"), "%s: Ida's gear cards on her desk only on hard" % lvl)
		check(PatchLayers.shown(st, "ida_gearcards") == (lvl == "hard"), "%s: the cards are seen (layer) only on hard" % lvl)
		var torn := PatchLayers.for_closeup(st, "cu_work_drive").map(func(e: Dictionary) -> String: return str(e["id"]))
		check(torn.has("work_drive_torn") == (lvl == "hard") and (lvl != "hard" or ResourceLoader.exists(
			"res://assets/patches/work_drive_torn_at_cu_work_drive.png")), "%s: the drive drawing torn (close-up layer) only on hard" % lvl)
	# QA z7 r1 Б-1: the tap point lies on the cards of the layer, not on the lamp
	var gc: Dictionary = {}
	for c in data.hotspot("HS-IDA-DESK")["action"]["children"]:
		if c["id"] == "gearcards":
			gc = c
	var rect: Array = []
	for e in data.raw["patch_layers"]["ida_gearcards"]["shown_in"]:
		if e.get("closeup") == "cu_ida_desk":
			rect = e["rect"]
	check(rect.size() == 4 and Rect2(rect[0], rect[1], rect[2], rect[3]).has_point(Vector2(gc["x"], gc["y"])),
		"the gearcards point on the cards layer (%s in %s)" % [gc, rect])
	var txt := Zone7.doc_text(data, "hard", "DOC-IDA-GEARCARDS", _tr)
	for s in data.values("PZ-WORK-04", "hard")["drawing"]["ida_cards"]:
		check(txt.contains(str(int(s))), "the cards carry %s" % s)


func test_entry_fragment_and_end() -> void:
	var st := new_state("normal")
	st.set_flag("ev.EV-ZONE6-END")
	check(Zone7.pending_entry(st), "after zone 6 — zone 7 pending")
	var en := Zone7.enter(st)
	check(Zone7.in_zone(st) and en["to"] == "VP-LIB-1" and Array(en["lines"]).has("DLG-Z7-001"), "the entry scene (%s)" % [en])
	check(Zone7.on_enter(st, "VP-HALL-1") == ["DLG-Z7-004"] and Zone7.on_enter(st, "VP-HALL-1").is_empty(), "«Четыре» once in the hall")
	st.give("IT-BLUEPRINT-FRAG")
	st.give("SNAP-BLUEPRINT")
	check(not Zone7.frag_ready(st, "VP-IDA-1"), "no scene before ARCH-03")
	st.solve("PZ-ARCH-03")
	check(Zone7.frag_ready(st, "VP-IDA-1") and not Zone7.frag_ready(st, "VP-GAL-1"), "Ida's room after ARCH-03")
	Zone7.frag_done(st)
	check(not st.inventory.has("IT-BLUEPRINT-FRAG") and st.snapshots.has("SNAP-BLUEPRINT"), "the sheet stays with Ida, the copy with Clara")
	check(not Zone7.end_ready(st, "VP-GAL-1"), "no supper before PIER-03")
	st.solve("PZ-PIER-03")
	check(Zone7.end_ready(st, "VP-GAL-1") and not Zone7.end_ready(st, "VP-HALL-1"), "the gallery after the scene and PIER-03")
	var u := Zone7.end_unsolved(st)
	check(not u["all_done"] and u["rooms"].has("LOC-SHED"), "bonuses left are named by rooms (%s)" % [u])
	st.set_flag("ev." + Zone7.SUPPER)
	Zone7.cancel_end(st)
	check(Zone7.end_ready(st, "VP-GAL-1"), "«Остаться» — Martha rings again")
	Zone7.finish_zone(st)
	check(st.has("ev." + Zone7.END) and Zone7.end_stats(st)["puzzles_total"] == 9, "the end and its stats")


## QA zone 7 paint r1 С-6: the snapshots show what they are about — the value ones are drawn, the photographs are the
## prints of the level (not the box with blank cards, not the window, not the empty light table).
func test_snapshots_show_their_thing() -> void:
	for id in ["SNAP-ARCH-PATENT", "SNAP-ARCH-INVOICE", "SNAP-BLUEPRINT"]:
		check(Zone7Snaps.handles(id) and str(data.snapshot(id).get("asset", "")).begins_with("snap_"), "%s drawn from values" % id)
	for lvl in LEVELS:
		var a := str(Dictionary(data.snapshot("SNAP-ARCH-TOWER-OLD").get("asset_by_level", {})).get(lvl, ""))
		check(a == "arch_tower_old_" + lvl and data.texture("snap", a) != null, "%s: the old print of the level (%s)" % [lvl, a])
	check(data.texture("snap", str(data.snapshot("SNAP-ARCH-TOWER-LATE").get("asset", ""))) != null, "the late print")
	# revisit 18.12: hard — the drive drawing torn at the bottom; the tower titles name the year from values
	var wd: Dictionary = data.snapshot("SNAP-WORK-DRIVE").get("asset_by_level", {})
	check(str(wd.get("hard", "")) == "work_drive_torn" and data.texture("snap", "work_drive_torn") != null and not wd.has("easy"),
		"SNAP-WORK-DRIVE: torn only on hard (%s)" % wd)
	_profiles(func(prof: String) -> void:
		var was := data.text_level
		data.text_level = "hard"
		var v := data.values("PZ-ARCH-05", "hard")
		for k in ["snap.arch_tower_old", "snap.arch_tower_late"]:
			var t := data.ui(k, "ru")
			var y := Zone7.num(v["photo_year" if k.ends_with("old") else "photo_year_late"])
			check(t.contains(y) and not t.contains("{"), "%s %s: «%s» names %s" % [prof, k, t, y])
		data.text_level = was)

	# decision 71 п. 6: Felix's registration number — the stamp on the folder's invoice (ARCH-04 screen, SNAP-ARCH-INVOICE)
	# and the {felix_reg_no} of the texts that SEC-02's letters and PASS-04 use read one values key, on every level
	var regs := []
	_profiles(func(prof: String) -> void:
		var raw_no := str(data.raw["values"][prof]["PZ-SEC-02"]["all"]["felix_reg_no"])
		regs.append(raw_no)
		var was := data.text_level
		for lvl in ["easy", "normal", "hard"]:
			data.text_level = lvl
			var tp := str(data.zone_text_params().get("felix_reg_no", ""))
			check(Zone7.felix_reg_no(data) == raw_no and tp == raw_no, "%s %s: stamp %s, texts %s, values %s" % [
				prof, lvl, Zone7.felix_reg_no(data), tp, raw_no])
			for lang in ["ru", "en"]:
				check(data.ui("doc.arch.invoice_stamp", lang).contains(raw_no), "%s %s: the stamp text names %s" % [prof, lang, raw_no])
			check(not Array(data.values("PZ-ARCH-04", lvl)["fields"]).has("stamp")
				and Array(data.values("PZ-ARCH-04", lvl)["differ"]) == ["sum", "signature"], "%s %s: ARCH-04 answer unchanged" % [prof, lvl])
		data.text_level = was)
	check(regs.size() == 2 and regs[0] != regs[1], "felix_reg_no: test %s ≠ release" % str(regs))
	# QA: the snapshot «Два счёта» cut the release sum («960 кро») — every line of both invoices fits, test/release, RU/EN
	var lang_was := str(Game.settings.get("lang", "ru"))
	var data_was: GameData = Game.data
	Game.data = data
	_profiles(func(prof: String) -> void:
		var v := data.values("PZ-ARCH-04", "hard")
		var p := {"invoice_no": str(v["invoice_no"]), "sum_true": Zone7.num(v["sum_true"]), "sum_altered": Zone7.num(v["sum_altered"])}
		for lang in ["ru", "en"]:
			Game.settings["lang"] = lang
			var fs := Zone7Snaps.invoice_font_size(p, 205.0, 26)
			var widest := 0.0
			for k in ["doc.arch.invoice", "doc.arch.invoice_folder"]:
				for ln in Game.t(k, p).split("\n"):
					widest = maxf(widest, ThemeDB.fallback_font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			check(fs >= 12 and widest <= 205.0, "%s %s: the invoice lines fit (%d px, size %d)" % [prof, lang, widest, fs]))
	Game.settings["lang"] = lang_was
	Game.data = data_was
