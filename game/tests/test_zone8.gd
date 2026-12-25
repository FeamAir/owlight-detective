extends TestCase
## Zone 8 (slice-08-spec v0.2): the checks of every zone-8 puzzle on every level and both value profiles (the answer
## passes, the typical mistake gives its rule), Tarn's cipher, the documents from values, the night closures, the
## entry, the nursery door and the end of the zone on both branches of Ф-IV-1.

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


func test_study05_poses_spell_the_plate() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-STUDY-05", lvl)
			var plate := Zone8Puzzles.study05_plate(v)
			eq(plate, Array(v["answer"]), "%s %s: the poses spell the answer" % [prof, lvl])
			eq(plate.size(), int(v["sockets"]), "%s %s: one insert per socket" % [prof, lvl])
			check(Zone8Puzzles.study05_check(v, plate)["ok"], "%s %s: the plate clicks" % [prof, lvl])
			var r := Zone8Puzzles.study05_check(v, Zone8Puzzles.mistake(data, "PZ-STUDY-05", lvl))
			check(not r["ok"] and r["rule"] == "wrong_insert" and r["params"]["wrong"] == [0], "%s %s: one insert turned wrong — socket 1 (%s)" % [prof, lvl, r])
			check(not Zone8Puzzles.study05_check(v, [])["ok"], "%s %s: empty sockets do not click" % [prof, lvl])
			var tray: Array = v["tray"]
			for s in plate:
				check(tray.count(s[0]) >= plate.filter(func(x: Array) -> bool: return x[0] == s[0]).size(), "%s %s: the tray has enough %s" % [prof, lvl, s[0]]))
	# the cipher's rules: «11» is the sign again, never first; 8–10 have no sign
	check(Zone8Puzzles.study05_plate({"poses": [[11, "up"], [12]]}).is_empty(), "«повтор» first — no plate")
	check(Zone8Puzzles.study05_plate({"poses": [[8, "up"], [12]]}).is_empty(), "8 (the wave) — no sign in zone 8")
	eq(Zone8Puzzles.study05_plate({"poses": [[2, "left"], [11, "down"], [12]]}), [["key", "left"], ["key", "down"]], "«повтор» — the same sign")


func test_sec01_lamp_reads_low_and_from_the_side() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-SEC-01", lvl)
			var lamp: Dictionary = v["lamp"]
			var a := Zone8Puzzles.sec01_lamp_for(v, "A")
			var n := Zone8Puzzles.sec01_lamp_for(v, "note")
			check(not a.is_empty() and not n.is_empty(), "%s %s: the telegram and its note read somewhere" % [prof, lvl])
			for az in lamp["az"]:
				check(Zone8Puzzles.sec01_readable(v, str(az), "high").is_empty(), "%s %s: high — all drowns in the gloss (%s)" % [prof, lvl, az])
			var both := Zone8Puzzles.sec01_readable(v, str(a[0]), str(a[1]))
			if lvl == "hard":
				check(not both.has("note"), "hard: the note across needs a lamp of its own")
				check(Zone8Puzzles.sec01_readable(v, str(n[0]), str(n[1])).has("B"), "hard: the note reads with B (north / south)")
			else:
				check(both.has("note"), "%s %s: the note reads with the text" % [prof, lvl])
			check(not Zone8Puzzles.sec01_done(["A"]) or lvl != "hard", "only A is not done")
			check(Zone8Puzzles.sec01_done(["A", "note"]), "A and the note — done")
			if lvl == "easy":
				for az in lamp["az"]:
					for h in lamp["h"]:
						check(not Zone8Puzzles.sec01_readable(v, str(az), str(h)).has("B"), "easy: B is too pale to read"))


func test_sec02_dots_in_the_order_of_the_week() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-SEC-02", lvl)
			eq(Zone8Puzzles.sec02_code(v), Zone8Puzzles._ints(v["answer"]), "%s %s: the dots by the schedule — the answer" % [prof, lvl])
			check(Zone8Puzzles.sec02_check(v, Zone8Puzzles._ints(v["answer"]))["ok"], "%s %s: the bolt moves" % [prof, lvl])
			var r := Zone8Puzzles.sec02_check(v, Zone8Puzzles.mistake(data, "PZ-SEC-02", lvl))
			check(not r["ok"] and r["rule"] == "wrong_ring" and Array(r["params"]["wrong"]).has(0), "%s %s: two rings swapped (%s)" % [prof, lvl, r])
			var days: Array = []
			for d in v["felix_dots"]:
				days.append(Zone8Puzzles.weekday(v, int(d)))
			for d in days:
				check(days.count(d) == 1, "%s %s: one dot per weekday" % [prof, lvl])
			check(not Zone8Puzzles._ints(v["felix_dots"]).has(14), "%s %s: the telegram's day is not a dot" % [prof, lvl]))
	eq(Zone8Puzzles.weekday(data.values("PZ-SEC-02", "easy"), 1), "thu", "1 October 1931 — a Thursday")


func test_sec03_the_sheet() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-SEC-03", lvl)
			var sol := Zone8Puzzles.sec03_solution(v, lvl)
			eq(sol.size(), {"easy": 3, "normal": 5, "hard": 6}[lvl], "%s %s: the phrases of the level" % [prof, lvl])
			check(Zone8Puzzles.sec03_check(v, lvl, sol)["ok"], "%s %s: the sheet holds" % [prof, lvl])
			check(sol["verdict"] == "v_here" and sol["mark"] == "phone", "%s %s: «ТФ» — by telephone; dictated from here" % [prof, lvl])
			eq(str(sol["time"]), "t@" + str(data.values("PZ-SEC-01", lvl)["telegram_time"]), "%s %s: the time of the copy" % [prof, lvl])
			var r := Zone8Puzzles.sec03_check(v, lvl, Zone8Puzzles.mistake(data, "PZ-SEC-03", lvl))
			check(not r["ok"] and r["rule"] == "verdict", "%s %s: «сдали в городе» — the verdict (%s)" % [prof, lvl, r])
			var ledger := data.values("DOC-MARTHA-LEDGER", lvl)
			eq(int(v["meter_now"]), int(ledger["meter"]) + 1, "%s %s: the meter moved once since Martha's note" % [prof, lvl]))


func test_mus01_speed_and_mus02_cipher() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-MUS-01", lvl)
			var ans: float = Zone8Puzzles.solution(data, "PZ-MUS-01", lvl)
			check(Zone8Puzzles.mus01_check(v, ans)["ok"], "%s %s: the voice is clear" % [prof, lvl])
			var n := 0
			for x in v["scale"]:
				if Zone8Puzzles.mus01_check(v, float(x))["ok"]:
					n += 1
			eq(n, 1, "%s %s: one position of the regulator" % [prof, lvl])
			var lo := Zone8Puzzles.mus01_check(v, float(Array(v["scale"])[0]))
			check(lo["rule"] == "slower", "%s %s: the lowest — slower" % [prof, lvl])
			if lvl == "hard":
				near(ans, float(v["box_mark_rpm"]) / 60.0, 0.001, "hard: rpm / 60 — rps")
			var v2 := data.values("PZ-MUS-02", lvl)
			var dials := Zone8Puzzles.tarn_cipher(int(v2["veronica_year"]))
			eq(dials, Zone8Puzzles._ints(v2["answer"]), "%s %s: the year's dials — the answer" % [prof, lvl])
			check(Zone8Puzzles.mus02_check(v2, dials)["ok"], "%s %s: the cylinder of the year" % [prof, lvl])
			var r := Zone8Puzzles.mus02_check(v2, Zone8Puzzles.mistake(data, "PZ-MUS-02", lvl))
			check(not r["ok"] and r["rule"] == "wrong_ring", "%s %s: a wrong year — the holder is empty (%s)" % [prof, lvl, r])
			var re := Zone8Puzzles.mus02_check(v2, Zone8Puzzles.tarn_cipher(1901))
			check(not re["ok"] and re["rule"] == "" and int(re["params"]["replay"]) == 1901, "%s %s: 1901 again — no mistake" % [prof, lvl]))
	eq(Zone8Puzzles.tarn_cipher(1901), [1, 9, 10, 1], "1901 — 1 9 0 1 (0 → 10)")
	eq(Zone8Puzzles.tarn_cipher(1977), [1, 9, 7, 11], "the digit again → 11")
	eq(Zone8Puzzles.tarn_read([1, 9, 10, 1]), 1901, "read back")


func test_mus03_song_and_gaps() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-MUS-03", lvl)
			var ans := Zone8Puzzles.mus03_answer(v)
			eq(ans, Array(v["answer"]), "%s %s: the cut places — the answer of values" % [prof, lvl])
			check(Zone8Puzzles.mus03_check(v, ans)["ok"], "%s %s: the song plays to the end" % [prof, lvl])
			var r := Zone8Puzzles.mus03_check(v, Zone8Puzzles.mistake(data, "PZ-MUS-03", lvl))
			check(not r["ok"] and r["rule"] == "wrong_phrase", "%s %s: the phrases in another order (%s)" % [prof, lvl, r])
			var melody := Zone8Puzzles.hall_melody(data, lvl)
			check(melody.size() >= 4 and not melody.has("?"), "%s %s: the house plays the hall clock's tune %s" % [prof, lvl, melody])
			eq(Zone8Puzzles.box_phrase(data, v, lvl, "house"), melody, "%s %s: the house box" % [prof, lvl]))


func test_texts_and_documents_from_values() -> void:
	data.text_level = "normal"
	data._text_params.clear()
	var p := data.zone_text_params()
	for k in ["telegram_time", "decoy_day", "decoy_time", "line_no", "meter_now", "window_close", "grimm_sum_a", "box_mark_rpm"]:
		check(p.has(k), "text param %s" % k)
	var line := data.line_text("DLG-TARN-1893-003", "ru", {})
	check(line.contains(data.ui("box.name.bird", "ru")) and not line.contains("{"), "Tarn names the boxes: %s" % line)
	data.text_level = "hard"
	data._text_params.clear()
	var lh := data.line_text("DLG-TARN-1893-003", "en", {})
	check(lh.contains(data.ui("box.trait.mill", "en")) and not lh.contains("{"), "hard: by what they are, in English: %s" % lh)
	data.text_level = ""
	data._text_params.clear()
	for lvl in LEVELS:
		var cal := Zone8.doc_text(data, lvl, "DOC-SEC-CALENDAR", _tr)
		check(cal.split("\n").size() >= 6 and cal.contains("●"), "%s: the calendar with Felix's dots" % lvl)
		var sch := Zone8.doc_text(data, lvl, "DOC-SEC-SCHEDULE", _tr)
		eq(sch.split("\n").size(), Array(data.values("PZ-SEC-02", lvl)["schedule"]).size(), "%s: a row per schedule line" % lvl)
		var carb := Zone8.doc_text(data, lvl, "DOC-SEC-CARBON", _tr)
		check(carb.contains("ТФ"), "%s: the carbon read with its mark" % lvl)
		check(carb.contains("ЛЧ") == (lvl != "easy"), "%s: the old telegram read on normal / hard" % lvl)
		var hb := Zone8.doc_text(data, lvl, "DOC-LIB-HANDBOOK", _tr)
		check(hb.split("\n").size() == {"easy": 3, "normal": 6, "hard": 8}[lvl] + 6, "%s: the marks of the directory (%d lines)" % [lvl, hb.split("\n").size()])


func test_snapshots_drawn() -> void:
	for id in ["SNAP-MIDNIGHT-POSES", "SNAP-MUS-1893"]:
		check(Zone8Snaps.handles(id) and str(data.snapshot(id).get("asset", "")).begins_with("snap_"), "%s drawn from values" % id)


func test_night_closures() -> void:
	var st := new_state("normal")
	st.set_flag("ev.EV-ZONE7-END")
	Zone8.enter(st)
	st.vp = "VP-HALL-1"
	for ex in data.viewpoint("VP-HALL-1").get("exits", []):
		if str(ex["to"]) == "VP-ALLEY-1":
			var r := Interactions.use_exit(st, ex)
			check(r["kind"] == "locked" and Array(r["lines"]).has("DLG-HALL-Z8-DOOR"), "the front door is shut for the night (%s)" % [r])
	st.vp = "VP-GAL-1"
	for ex in data.viewpoint("VP-GAL-1").get("exits", []):
		if str(ex["to"]) in ["VP-ARCH-1", "VP-IDA-1"]:
			check(Interactions.use_exit(st, ex)["kind"] == "locked", "the gallery → %s shut" % ex["to"])
	check(MapRoute.neighbours(data, "VP-GAL-1", st).filter(func(x: Variant) -> bool: return str(x) == "VP-ARCH-1").is_empty(),
		"the map route does not lead through a shut door")


func test_entry_nursery_and_end_both_forks() -> void:
	for arch in [false, true]:
		var st := new_state("normal")
		st.set_flag("ev.EV-ZONE7-END")
		if arch:
			st.solve("PZ-ARCH-04")
		check(Zone8.pending_entry(st), "after zone 7 — zone 8 pending")
		var en := Zone8.enter(st)
		check(Zone8.in_zone(st) and en["to"] == "VP-DIN-1" and str(en["frame"]) == "scene_supper", "the supper of day 2 (%s)" % [en])
		check(st.gate_open("GT-P17"), "П17: the salon open")
		Zone8.entry_seen(st)
		check(not Zone8.pending_entry(st), "seen — not again")
		check(Zone8.clock_hour(st) == 20, "eight on the hall clock")
		check(Zone8.on_enter(st, "VP-STUDY-1") == ["DLG-STUDY-Z8-001"] and Zone8.on_enter(st, "VP-STUDY-1").is_empty(), "«Кабинет пуст» once")
		check(Zone8.on_enter(st, "VP-LIV-1").is_empty(), "the doctor says nothing before MUS-02")
		check(not Zone8.nursery_door(st)["handled"], "no key — the door's own lines")
		st.give("IT-NURSERY-KEY")
		var nd := Zone8.nursery_door(st)
		check(nd["handled"] and not nd["end"] and st.gate_open("GT-P28") and not st.inventory.has("IT-NURSERY-KEY"), "П28: the key stays in the lock")
		eq(Array(nd["lines"]), ["DLG-NURSDOOR-Z8-A"], "Midnight first")
		st.solve("PZ-STUDY-05")
		eq(Array(Zone8.nursery_door(st)["lines"]), ["DLG-NURSDOOR-Z8-B"], "then the telephone")
		st.solve("PZ-SEC-03")
		if not arch:
			eq(Array(Zone8.nursery_door(st)["lines"]), ["DLG-NURSDOOR-Z8-C"], "then the safe (Ф-IV-1)")
			check(not Zone8.is_bonus(st, "PZ-SEC-02"), "without ARCH-04 the safe is not a bonus")
			check(Hints.front(st).has("PZ-SEC-02"), "the hints lead to the safe")
			st.solve("PZ-SEC-02")
		else:
			check(Zone8.is_bonus(st, "PZ-SEC-02") and not Hints.front(st).has("PZ-SEC-02"), "ARCH-04 solved — the safe is a bonus, no hint")
		var e2 := Zone8.nursery_door(st)
		check(e2["handled"] and e2["end"], "the end at the door")
		var u := Zone8.end_unsolved(st)
		check(u["all_done"] != arch, "the confirm card only for the bonus safe (%s)" % [u])
		st.solve("PZ-MUS-02")
		check(Zone8.on_enter(st, "VP-LIV-1") == ["DLG-CORD8-020"], "the doctor heard the voice")
		Zone8.finish_zone(st)
		check(st.has("ev." + Zone8.END) and Zone8.end_stats(st)["puzzles_total"] == 7, "the end and its stats")
		check(Zone8.clock_hour(st) == 22, "ten on the hall clock")
		check(not Zone8.nursery_door(st)["handled"], "after the end the door is the door again")


## «Поля Клары» (texts 9: nb.margin.safe_letters after SEC-02, nb.margin.telegram after SEC-03) and the patch layers of
## the zone-8 blockout (spec 5.3; patches.yaml): each shows from its step, the hall clock 20 → 21 → 22.
func test_margin_notes_and_layers() -> void:
	var st := new_state("normal")
	st.set_flag("ev.EV-ZONE7-END")
	Zone8.enter(st)
	var z8 := func() -> Array:
		return NotebookPanel.margin_notes(st).filter(func(k: String) -> bool: return k in ["nb.margin.safe_letters", "nb.margin.telegram"])
	eq(z8.call(), [], "no zone-8 margin notes on entry")
	var on := func(ids: Array) -> Array:
		return ids.filter(func(i: String) -> bool: return PatchLayers.shown(st, i))
	var z8_layers := ["sec_safe_open", "carbon_on_desk", "secret_plate_in_door", "secdoor_open", "terrace_shutters",
		"midnight_ring_up", "salon_door_open", "phono_crank", "cyl_1893_on", "pianola_drawer_open", "nursdoor_unlocked"]
	var clocks := ["clock_13", "clock_16", "clock_18", "clock_19", "clock_20", "clock_21", "clock_22"]
	eq(on.call(z8_layers), ["terrace_shutters"], "entry: only the shutters")
	eq(on.call(clocks), ["clock_20"], "entry: eight on the hall clock")
	st.solve("PZ-STUDY-05")
	st.give("GT-P26")
	eq(on.call(clocks), ["clock_21"], "П26: nine")
	st.set_flag("vp.VP-MUS-1")
	for pz in ["PZ-SEC-01", "PZ-MUS-01", "PZ-MUS-02", "PZ-MUS-03"]:
		st.solve(pz)
	st.give("GT-P28")
	eq(on.call(z8_layers).size(), z8_layers.size() - 1, "all but the safe (%s)" % [on.call(z8_layers)])
	st.solve("PZ-SEC-03")
	eq(z8.call(), ["nb.margin.telegram"], "the telegram after SEC-03")
	st.solve("PZ-SEC-02")
	eq(z8.call(), ["nb.margin.safe_letters", "nb.margin.telegram"], "the number instead of a name after SEC-02")
	check(PatchLayers.shown(st, "sec_safe_open") and not PatchLayers.shown(st, "safe_open"), "the secretary's safe, not the study's")
	Zone8.finish_zone(st)
	eq(on.call(clocks), ["clock_22"], "the end: ten")
	var all := NotebookPanel.margin_notes(st)
	check(all.size() == all.filter(func(k: String) -> bool: return str(k).begins_with("nb.margin.")).size(), "only nb.margin.* keys")


## QA r1 В-6: the confirm card at the nursery door names the safe once the office was walked, not «the office».
func test_end_card_names_the_safe() -> void:
	var st := new_state("easy")
	st.set_flag("ev.EV-ZONE7-END")
	st.solve("PZ-ARCH-04")
	Zone8.enter(st)
	eq(Array(Zone8.end_unsolved(st)["names"]), ["end.zone.LOC-SEC"], "the office not walked — the room")
	st.set_flag("vp.VP-SEC-1")
	eq(Array(Zone8.end_unsolved(st)["names"]), ["pz.title.PZ-SEC-02"], "the office walked — the safe")
	check(data.ui("pz.title.PZ-SEC-02", "ru") != "" and data.ui("pz.title.PZ-SEC-02", "en") != "", "the safe's name in RU and EN")


func test_hard_one_thought_at_the_door() -> void:
	var st := new_state("hard")
	st.set_flag("ev.EV-ZONE7-END")
	Zone8.enter(st)
	st.give("IT-NURSERY-KEY")
	eq(Array(Zone8.nursery_door(st)["lines"]), ["DLG-NURSDOOR-Z8-H"], "hard: one thought for all")


## The end of the zone strikes ten (slice_08.yaml end.sound, fcc95de); the two new rooms have their own loops.
func test_sounds_of_zone8() -> void:
	var au: Dictionary = data.raw["audio"]
	var snd := str(Zone8.end_cfg(data).get("sound", ""))
	check(snd == "clock_strike_10" and au.get("events", {}).has(snd), "the end sound %s in sound_map" % snd)
	for f in au.get("events", {}).get(snd, {}).get("files", []):
		check(ResourceLoader.exists("res://assets/audio/%s.ogg" % f), "the file %s" % f)
	var want := {"VP-SEC-1": "amb/amb_secretary_room_loop", "VP-MUS-1": "amb/amb_salon_room_loop"}
	for vp in want:
		var files: Array = au.get("viewpoints", {}).get(vp, {}).get("ambience", []).map(func(e: Dictionary) -> String: return str(e["file"]))
		check(files.size() == 3 and files[0] == want[vp], "%s: its own loop first (%s)" % [vp, files])


## slice-08-texts 2: the corridor window in the evening (zones 8–9, the curtain drawn — the eve_* layers) gives
## DLG-CORR-002-EVE; before zone 8 and from zone 10 on — the day line DLG-CORR-002.
func test_corridor_window_evening_line() -> void:
	var st := new_state("normal")
	st.vp = "VP-CORR-1"
	var lines := func() -> Array: return Array(Interactions.tap_hotspot(st, "HS-CORR-WINDOW")["lines"])
	check(lines.call().has("DLG-CORR-002"), "the day: the tower through the window")
	st.set_flag("ev.EV-ZONE8-ENTER")
	var eve: Array = lines.call()
	check(eve.has("DLG-CORR-002-EVE") and not eve.has("DLG-CORR-002"), "the evening: the curtain drawn (%s)" % [eve])
	check(PatchLayers.shown(st, "eve_corr_1"), "the line goes with the curtain layer eve_corr_1")
	st.set_flag("ev.EV-ZONE10-ENTER")
	check(lines.call().has("DLG-CORR-002"), "zone 10: the day again")


## QA zone 8 paint r1 С-3…С-6: the value layer of zone 8 (ValueLayers8) — every place on the picture and in the view,
## the rings and the figures follow the values of the profile on every level (spec 6.3, 6.7: 3 / 4 / 5 rings; the house
## always, the owl on Н and С, the drummer on С; no dancer), the backdrops of the documents are there.
func test_value_layers8_places_and_levels() -> void:
	for row in [ValueLayers8.RINGS, ValueLayers8.HAMMERS, ValueLayers8.CASE.values()]:
		for p in row:
			var q: Vector3 = p
			check(q.x > 0.0 and q.x < 1.0 and q.y > 0.0 and q.y < 1.0 and q.z > 0.0, "place %s on the picture" % q)
	eq(ValueLayers8.RINGS.size(), 5, "five ring places")
	eq(ValueLayers8.HAMMERS.size(), Zone8Puzzles.NOTES.size(), "a hammer place per note")
	for f in ValueLayers8.SLOT:
		check(ValueLayers8.CASE.has(ValueLayers8.SLOT[f]), "a case place for the %s" % f)
	var anchors: Dictionary = data.raw.get("pano_anchors", {})
	for vp in ValueLayers8.PANO:
		var hs := "HS-SEC-SAFE" if vp == "VP-SEC-1" else "HS-MUS-PIANOLA"
		for id in ValueLayers8.PANO[vp]:
			var p: Array = ValueLayers8.PANO[vp][id]
			check(absf(float(p[1])) < 60.0 and float(p[2]) > 0.0 and float(p[0]) >= 0.0 and float(p[0]) < 360.0, "%s %s: in the view" % [vp, id])
		check(not ValueLayers8.PANO[vp].is_empty(), "%s has places (%s)" % [vp, hs])
	# every ring place in the view lies inside the safe's touch zone, every hammer inside the pianola's, every box inside the case's
	for vp_hs in [["VP-SEC-1", "HS-SEC-SAFE", "sec_ring"], ["VP-MUS-1", "HS-MUS-PIANOLA", "mus_hammer"], ["VP-MUS-1", "HS-MUS-BOXES", "mus_case"]]:
		var h: Dictionary = data.hotspot(vp_hs[1]).get("pos", {})
		for id in ValueLayers8.PANO.get(vp_hs[0], {}):
			if not str(id).begins_with(vp_hs[2]):
				continue
			var p: Array = ValueLayers8.PANO[vp_hs[0]][id]
			var dy := absf(fposmod(float(p[0]) - float(h["yaw"]) + 180.0, 360.0) - 180.0)
			check(dy < float(h.get("size_deg", 20.0)) and absf(float(p[1]) - float(h["pitch"])) < float(h.get("size_deg", 20.0)),
				"%s %s within %s" % [vp_hs[0], id, vp_hs[1]])
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var rings := int(data.values("PZ-SEC-02", lvl)["rings"])
			eq(ValueLayers8.ring_count(data, lvl), rings, "%s %s: the rings of the values" % [prof, lvl])
			eq(rings, {"easy": 3, "normal": 4, "hard": 5}[lvl], "%s %s: 3 / 4 / 5 rings (spec 6.3)" % [prof, lvl])
			var figs := ValueLayers8.figures(data, lvl)
			eq(figs.size(), Dictionary(data.values("PZ-MUS-03", lvl)["boxes"]).size(), "%s %s: a box per box of the values" % [prof, lvl])
			check("house" in figs and "bird" in figs and "mill" in figs and "boat" in figs and "carousel" in figs, "%s %s: the five always (%s)" % [prof, lvl, figs])
			eq("owl" in figs, lvl != "easy", "%s %s: the owl on Н and С only" % [prof, lvl])
			eq("drummer" in figs, lvl == "hard", "%s %s: the drummer on С only" % [prof, lvl])
			check(not figs.has("dancer"), "%s %s: no dancer" % [prof, lvl])
			# the slots of the ring row stay inside the five places and are evenly spaced
			for k in rings:
				var t := ValueLayers8.ring_slot(k, rings)
				check(t >= 0.0 and t <= 4.0, "%s %s: ring %d inside the row" % [prof, lvl, k]))
	var decs := ValueLayers8.pano_decals(data, null, "VP-SEC-1")
	eq(decs.filter(func(d: Dictionary) -> bool: return d["what"] == "ring").size(), 5, "no state: the hard default — 5 rings in the view")
	eq(decs.filter(func(d: Dictionary) -> bool: return d["what"] == "ring_cover").size(), 5, "the five painted knobs covered")
	# the pictures behind the documents differ between the builds where the values do (the calendar dots, the box phrases)
	var seen := {}
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			seen[prof + lvl] = [data.values("PZ-SEC-02", lvl)["felix_dots"], data.values("PZ-MUS-03", lvl)["boxes"]])
	for lvl in LEVELS:
		check(str(seen["test" + lvl][0]) != str(seen["release" + lvl][0]), "%s: the calendar dots differ test / release" % lvl)
		check(str(seen["test" + lvl][1]) != str(seen["release" + lvl][1]), "%s: the box phrases differ test / release" % lvl)
	for d in ["DOC-SEC-CALENDAR", "DOC-SEC-DIARY", "DOC-SEC-SCHEDULE", "DOC-SEC-CARBON", "DOC-MUS-PLATE"]:
		var bd := str(data.document(d).get("backdrop", ""))
		check(bd != "" and data.texture("cu", bd) != null, "%s: a painted backdrop (%s)" % [d, bd])
	eq(str(data.document("DOC-MUS-PLATE").get("picture_by_level", {}).get("easy", "")), "", "easy: no owl box picture (no owl)")


## QA zone 8–9 paint r2: the test start z8_enter is the moment right before the entry of zone 8 (zone 7's day light) —
## main.gd plays the entry for it as the game does after Martha's bell; after the entry the zone is evening. The
## secretary's office and the salon are painted for the evening (pan_*_eve): no engine tone over them, the day rooms
## of the house get it.
func test_z8_enter_start_turns_evening_with_the_entry() -> void:
	var sp: Dictionary = data.raw["slice8"]["debug"]["test_starts"][0]
	var st := new_state("normal")
	for ev in sp.get("events", []):
		st.set_flag("ev." + str(ev))
	check(Zone8.pending_entry(st), "z8_enter: the entry of zone 8 still to play")
	eq(PanoLight.zone_light(st), "day", "before the entry: zone 7's day")
	Zone8.enter(st)
	Zone8.entry_seen(st)                   # the screen marks it when the supper scene is over
	eq(PanoLight.zone_light(st), "evening", "after the entry: evening")
	check(not Zone8.pending_entry(st), "the entry played once")
	for vp in ["VP-SEC-1", "VP-MUS-1"]:
		var pan := str(data.viewpoint(vp)["panorama"])
		check(pan.ends_with("_eve"), "%s painted for the evening (%s)" % [vp, pan])
		eq(PanoLight.of(st, pan), "", "%s: its own evening painting, no tone on top" % vp)
	eq(PanoLight.of(st, str(data.viewpoint("VP-STUDY-1")["panorama"])), "evening", "Tarn's study (day painting): toned")
