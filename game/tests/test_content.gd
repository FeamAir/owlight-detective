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


## M-11 (QA zone 10 r1): the numbers of the notebook cards come from the values profile (notebook.yaml card_params) —
## the release profile shows its own gate night, rain and tape marks; the clue ids stay as they were (saves).
func test_card_numbers_follow_the_values_profile() -> void:
	var keep_prof := data.values_profile
	var keep_lvl := data.text_level
	check(data.clue("CL-GATE-2310").size() > 0 and data.clue("CL-RAIN").size() > 0, "clue ids kept")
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
	data.values_profile = keep_prof
	data.text_level = keep_lvl


func test_values_profile_falls_back_to_test() -> void:
	eq(data.values("PZ-GATE-01", "normal")["code"], "3756", "normal code")
	eq(data.values("IT-OWL", "hard")["owl_base_signs"], ["key", "moon", "owl", "wave"], "'all' block")
