extends TestCase
## Content bundle sanity checks that need the Godot side (assets, text fallback).


func test_all_lines_have_ru_and_en() -> void:
	for id in data.ids("lines"):
		var ln := data.line(id)
		check(ln.get("text_ru") != null, "%s RU" % id)
		check(ln.get("text_en") != null, "%s EN" % id)
		check(ln.has("audio_ru") and ln.has("audio_en"), "%s audio fields (решение №11)" % id)


func test_line_count_matches_spec() -> void:
	# approved lines are counted apart from drafts: the writer approves drafts (spec 12 → 4 / 7.3, then
	# sync_lines_from_spec.py), which moves them from one count to the other without breaking this test
	var approved := 0
	var drafts := 0
	for id in data.ids("lines"):
		match str(data.line(id).get("status", "")):
			"approved": approved += 1
			"draft": drafts += 1
			_: failures.append("line %s: status %s (approved / draft)" % [id, data.line(id).get("status")])
	eq(approved + drafts, data.ids("lines").size(), "every line is approved or a draft")
	check(approved >= 120, "the v1.1 canon (126, minus 6 LEGACY PIER-01 search lines) is approved: %d" % approved)
	var meta: Dictionary = data.raw.get("meta", {}).get("lines", {})
	check(not meta.is_empty(), "data_build.py counted the lines")
	if meta.get("spec_canon") != null:
		eq(approved, int(meta["spec_canon"]), "approved lines = lines of spec sections 4 and 7.3 (run sync_lines_from_spec.py)")
	eq(drafts, int(meta.get("draft", -1)), "drafts as counted by data_build.py")


func test_text_fallbacks() -> void:
	eq(data.line_text("NO-SUCH", "ru"), "[LINE MISSING: NO-SUCH]", "missing line")
	eq(data.ui("UI-FB-COUNT", "ru", {"n": 2, "m": 3}), "Неверно. Верно 2 из 3", "params")
	eq(data.ui("no.key", "en"), "[no.key]", "missing key")


func test_panoramas_exist() -> void:
	for id in data.ids("viewpoints"):
		var p := data.texture_path("pano", data.viewpoint(id)["panorama"])
		check(p != "", "panorama for %s (run gen_placeholders.py)" % id)


func test_hotspots_in_range() -> void:
	for id in data.ids("hotspots"):
		var pos: Dictionary = data.hotspot(id)["pos"]
		check(float(pos["yaw"]) >= 0 and float(pos["yaw"]) < 360, "%s yaw" % id)
		check(absf(float(pos["pitch"])) <= 40.0 + 37.5, "%s pitch reachable with ±40° tilt" % id)
		check(float(pos["size_deg"]) > 0, "%s size" % id)


## M-11 (QA zone 10 r1): the numbers of the notebook cards come from the values profile (values/text_params.yaml) —
## the release profile shows its own gate night, rain and tape marks; the clue ids stay as they were (saves).
func test_card_numbers_follow_the_values_profile() -> void:
	var keep_prof := data.values_profile
	var keep_lvl := data.text_level
	check(data.clue("CL-GATE-2310").size() > 0 and data.clue("CL-RAIN").size() > 0, "clue ids kept")
	eq(data.fmt_duration(165, "ru"), "2 ч 45 мин", "ticket duration")
	eq(data.fmt_duration(120, "en"), "2 h", "whole hours")
	eq(data.fmt_duration(6, "ru"), "6 мин", "under an hour")
	for prof in ["test", "release"]:
		for lvl in ["easy", "normal", "hard"]:
			data.values_profile = prof
			data.text_level = lvl
			var w := "%s/%s" % [prof, lvl]
			var g := data.values("PZ-GATE-02", lvl)
			var tape := data.values("SNAP-GATE-TAPE", lvl)
			for lang in ["ru", "en"]:
				var gate := data.ui("card.cl_gate_2310", lang)
				check(str(g["gate_night"]) in gate and not "{" in gate, "%s %s: gate card %s" % [w, lang, gate])
				var rain := data.ui(str(data.clue("CL-RAIN")["text"]), lang, data.clue("CL-RAIN").get("params", {}))
				check(str(g["rain_start"]) in rain and str(g["rain_end"]) in rain, "%s %s: rain card %s" % [w, lang, rain])
				var t := data.ui("snap.gate_tape", lang)
				check(", ".join(PackedStringArray(tape["marks_14"])) in t and str(tape["marks_15"][0]) in t,
					"%s %s: tape %s" % [w, lang, t])
				var notary := data.ui("card.cl_notary_note", lang)
				check(Zone6.num(data.values("PZ-STUDY-03", lvl)["notary_day"]) in notary, "%s %s: %s" % [w, lang, notary])
				var meter := data.ui("code.meter", lang)
				check(str(data.values("DOC-MARTHA-LEDGER", lvl)["meter_time"]) in meter, "%s %s: %s" % [w, lang, meter])
				check(str(data.values("CL-BARREL", lvl)["emptied"]) in data.ui("card.cl_barrel", lang), "%s %s: barrel" % [w, lang])
				# lines and UI strings (release.yaml header): the gate question and thoughts, the log, the ticket
				check(str(g["gate_night"]) in data.ui("q.gate_2310", lang), "%s %s: q.gate_2310" % [w, lang])
				var l5 := data.line_text("DLG-GATE-005", lang)
				var l13 := data.line_text("DLG-GATE-013", lang)
				check(str(g["gate_night"]) in l5 and not "{" in l5, "%s %s: DLG-GATE-005 %s" % [w, lang, l5])
				check(str(g["gate_night"]) in l13 and str(g["rain_start"]) in l13, "%s %s: DLG-GATE-013 %s" % [w, lang, l13])
				for k in ["doc.weather_log." + lvl, "doc.ticket." + lvl, "frag.j12_rain", "doc.ledger." + lvl, "fact.tea_at_21"]:
					var txt := data.ui(k, lang)
					check(not "{" in txt.replace("{mark_sum}", "").replace("{envelope}", "").replace("{post_fee}", ""), "%s %s: %s filled: %s" % [w, lang, k, txt])
				var r12: Dictionary = data.values_at("PZ-GATE-02.tape.segments.r12", lvl)
				check(str(r12["from"]).right(5) in data.ui("frag.j12_rain", lang), "%s %s: false rain from the tape" % [w, lang])
				var gate3 := data.values("PZ-GATE-03", lvl)
				check(str(gate3["departure"]) in data.ui("doc.ticket." + lvl, lang), "%s %s: ticket departure" % [w, lang])
				check(str(data.values("DOC-MARTHA-LEDGER", lvl)["meter"]) in data.ui("doc.ledger." + lvl, lang), "%s %s: meter" % [w, lang])
	data.values_profile = keep_prof
	data.text_level = keep_lvl


func test_values_profile_falls_back_to_test() -> void:
	eq(data.values("PZ-GATE-01", "normal")["code"], "3756", "normal code")
	eq(data.values("IT-OWL", "hard")["owl_base_signs"], ["key", "moon", "owl", "wave"], "'all' block")


## «Страница дела» (notebook.yaml casepage, revisit: zone 4 «not wired»): nothing at the start; each entry from its
## step, in the order of the list; the service line of CASE-01 is never shown; zone 10 and the final page by variant.
func test_casepage_entries_follow_the_steps() -> void:
	var st := new_state("normal")
	eq(NotebookPanel.casepage_entries(st), [], "no case page entries at the start")
	st.solve("PZ-KIT-01")
	st.give("GT-P18")
	eq(NotebookPanel.casepage_entries(st), ["nb.casepage.p18", "nb.casepage.kit01"], "П18 and KIT-01, in list order")
	st.solve("PZ-CASE-01")
	check(not NotebookPanel.casepage_entries(st).has("nb.casepage.case01"), "the CASE-01 service line is not shown")
	st.set_flag("ev.EV-ZONE8-END")
	check(not NotebookPanel.casepage_entries(st).has("nb.casepage.zone8.safe"), "zone 8: the safe line only after SEC-02")
	st.solve("PZ-SEC-02")
	check(NotebookPanel.casepage_entries(st).has("nb.casepage.zone8.safe"), "zone 8: the safe line after SEC-02")
	st.set_flag("ev.EV-ZONE10-END")
	st.set_flag("ev.EV-ZONE13-END")
	var e := NotebookPanel.casepage_entries(st)
	check(e.has("nb.casepage.zone10") and not e.has("nb.casepage.zone10.hard"), "zone 10 on normal: the plain page")
	check(e.has("nb.casepage.final.nogift") and not e.has("nb.casepage.final"), "the end without STUDY-07: nogift")
	var h := new_state("hard")
	h.set_flag("ev.EV-ZONE10-END")
	h.set_flag("ev.EV-ZONE13-END")
	h.solve("PZ-STUDY-07")
	var eh := NotebookPanel.casepage_entries(h)
	check(eh.has("nb.casepage.zone10.hard") and not eh.has("nb.casepage.zone10"), "zone 10 on hard: its own page")
	check(eh.has("nb.casepage.final") and not eh.has("nb.casepage.final.nogift"), "the end with STUDY-07: the gift")
	for k in NotebookPanel.casepage_entries(st) + eh:
		check(Game.t(str(k)) != str(k), "%s has a text" % k)


## QA full-run r1 Н-1: «Хроника ночи» kept the events of an hour in data order («22:15 саквояж» before «22:00 Ида»):
## inside an hour they go by the minutes, events of one minute keep the data order, an empty hour shows «HH:00».
func test_chronicle_sorted_inside_the_hour() -> void:
	var keep_data: GameData = Game.data
	var keep_state: GameState = Game.state
	var diary: Dictionary = data.raw.get("diary", {})
	var keep_ch: Variant = diary.get("chronicle")
	Game.data = data
	Game.state = new_state("normal")
	diary["chronicle"] = {"from": "21:00", "to": "23:00", "events": [
		{"at": "22:15", "text": "t.c"}, {"at": "22:00", "text": "t.a"}, {"at": "22:00", "text": "t.b"},
		{"at": "21:40", "text": "t.z"}]}
	var rows := NotebookPanel.chronicle_rows()
	diary["chronicle"] = keep_ch
	Game.data = keep_data
	Game.state = keep_state
	eq(rows.map(func(r: Array) -> String: return str(r[0])), ["21:40", "22:00", "22:00", "22:15", "23:00"], "times in order")
	check(str(rows[1][1]).contains("t.a") and str(rows[2][1]).contains("t.b"), "one minute: data order (%s)" % [rows])
