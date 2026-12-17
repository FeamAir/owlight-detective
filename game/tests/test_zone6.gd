extends TestCase
## Zone 6 (slice-06-spec v0.3): the checks of every zone-6 puzzle on every level and both value profiles (the answer
## passes, the typical mistake gives its rule), the facts by where they lie, Martha leaving, the confession lines.

const LEVELS := ["easy", "normal", "hard"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func test_ida01_answer_and_feedback() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-IDA-01", lvl)
			var ans: Dictionary = Zone6Puzzles.solution(data, "PZ-IDA-01", lvl)
			check(Zone6Puzzles.ida01_full(v, ans) and Zone6Puzzles.ida01_check(v, ans)["ok"], "%s %s: the answer fixes" % [prof, lvl])
			var bad: Dictionary = Zone6Puzzles.mistake(data, "PZ-IDA-01", lvl)
			var r := Zone6Puzzles.ida01_check(v, bad)
			check(not r["ok"] and r["rule"] == "wrong_rows", "%s %s: swapped years fail" % [prof, lvl])
			match lvl:
				"easy":
					check(str(r["params"].get("row", "")) != "", "%s easy: the wrong row is named" % prof)
				"normal":
					check(int(r["params"].get("n", -1)) == Zone6Puzzles.ida01_rows(v).size() - 2, "%s normal: right rows %s" % [prof, r["params"]])
				"hard":
					check(r["params"].is_empty(), "%s hard: only «Неверно»" % prof)
			# the drawer of the 1901 sheet = the bird's row (11.2 п. 3)
			check(Zone6Puzzles._cell(v["answer"]["bird"]["drawer"]) == Zone6Puzzles._cell(v["answer_drawer"]), "%s %s: answer_drawer is the bird's" % [prof, lvl])
			var start := Zone6Puzzles.ida01_start(v)
			check(not Zone6Puzzles.ida01_full(v, start), "%s %s: the table starts unfinished" % [prof, lvl]))


func test_ida01_facts_by_place() -> void:
	for lvl in LEVELS:
		var st := new_state(lvl)
		var all: Array = data.values("PZ-IDA-01", lvl).get("facts", [])
		var desk := Zone6.facts_visible(st).size()
		check(desk == all.filter(func(f: Variant) -> bool: return str(f.get("where", "desk")) == "desk").size(), "%s: only the desk at first" % lvl)
		st.give("DOC-IDA-TAG")
		st.give("DOC-IDA-NOTEBOOK")
		check(Zone6.facts_visible(st).size() == all.size(), "%s: the tag and the notebook add theirs" % lvl)
		for f in all:
			var t := data.ui(str(f["id"]), "ru")
			for k in Zone6.fact_params(data, lvl, f):
				t = t.replace("{%s}" % k, "x")
			check(not t.contains("{"), "%s: %s — every param filled" % [lvl, f["id"]])
	var cards := Zone6.facts_text(data, "easy", "DOC-IDA-CARDS", func(k: String, p: Dictionary) -> String: return data.ui(k, "ru").format(p, "{_}"))
	check(cards.contains("▪"), "the cards show the drawer pictogram")


func test_ida02_magnet() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-IDA-02", lvl)
			var pieces := Zone6Puzzles.ida02_pieces(v)
			check(pieces.size() == int(v["pieces"]) + int(v["decoys"]), "%s %s: pieces + decoys" % [prof, lvl])
			var sew: Array = v.get("sewing", [])
			check(Zone6Puzzles.ida02_available(v, false).size() == pieces.size() - sew.size(), "%s %s: the sewing box holds %s" % [prof, lvl, sew])
			# QA r1 М-5: the frames are alike — an empty one takes either letter, then belongs to it
			check(Zone6Puzzles.ida02_fits("a0", "a", 0, 0) and Zone6Puzzles.ida02_fits("a0", "b", 0, 0), "an empty frame takes either letter")
			check(Zone6Puzzles.ida02_fits("a0", "b", 0, 0, {"a1": ["b", 1]}) and not Zone6Puzzles.ida02_fits("a0", "a", 0, 0, {"a1": ["b", 1]}),
				"a letter goes to the frame it has begun in")
			check(not Zone6Puzzles.ida02_fits("b0", "b", 0, 0, {"a1": ["b", 1]}) and Zone6Puzzles.ida02_fits("b0", "a", 0, 0, {"a1": ["b", 1]}),
				"a frame of one letter does not take the other")
			check(not Zone6Puzzles.ida02_fits("a0", "a", 1, 0), "the torn edge: own place only")
			check(not Zone6Puzzles.ida02_fits("a1", "a", 1, 90) and not Zone6Puzzles.ida02_fits("d0", "a", 0, 0), "turned / decoy do not stick")
			var rot := Zone6Puzzles.ida02_start_rot(v)
			var turned := rot.values().any(func(x: Variant) -> bool: return int(x) != 0)
			check(turned == bool(v.get("rotation", false)), "%s %s: rotation by level" % [prof, lvl])
			var sol: Dictionary = Zone6Puzzles.solution(data, "PZ-IDA-02", lvl)
			check(Zone6Puzzles.ida02_done(v, sol["placed"]), "%s %s: all letter pieces placed → done" % [prof, lvl]))


func test_work05_lever_and_sheets() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-WORK-05", lvl)
			var ans: Dictionary = Zone6Puzzles.solution(data, "PZ-WORK-05", lvl)
			check(Array(ans["drawer"]) == Zone6Puzzles._cell(data.values("PZ-IDA-01", lvl)["answer_drawer"]), "%s %s: the drawer from IDA-01" % [prof, lvl])
			check(str(ans["rings"]) == str(Array(data.values("PZ-WORK-03", lvl)["answer"]).map(func(x: Variant) -> String: return str(x))), "%s %s: the rings from WORK-03" % [prof, lvl])
			check(Zone6Puzzles.work05_check(data, lvl, ans["drawer"], ans["rings"])["ok"], "%s %s: the cabinet opens" % [prof, lvl])
			var start := Zone6Puzzles.work05_start(v)
			var r := Zone6Puzzles.work05_check(data, lvl, ans["drawer"], start)
			check(not r["ok"] and r["rule"] == ("wrong_ring" if lvl == "easy" else "wrong_code"), "%s %s: the start rings fail (%s)" % [prof, lvl, r])
			var other: Array = [1, 1] if Array(ans["drawer"]) != [1, 1] else [1, 2]
			var r2 := Zone6Puzzles.work05_check(data, lvl, other, ans["rings"])
			check(not r2["ok"] and r2["rule"] == ("wrong_drawer" if lvl == "easy" else "wrong_code"), "%s %s: the wrong drawer (%s)" % [prof, lvl, r2])
			var sh: Dictionary = v.get("sheets", {})
			check(Zone6Puzzles.work05_sheets_check(sh, ans["sheets"])["ok"], "%s %s: the tracings close at the target" % [prof, lvl])
			check(not Zone6Puzzles.work05_sheets_check(sh, Zone6Puzzles._pos(v["sheets_start"]))["ok"], "%s %s: not at the start" % [prof, lvl])
			var n := 0
			var g: Array = sh.get("grid", [7, 7])
			for rot in Zone6Puzzles.ROTS:
				for fl in [false, true]:
					for x in int(g[0]):
						for y in int(g[1]):
							if Zone6Puzzles.sheets_whole_at(sh, int(rot), fl, [x, y]):
								n += 1
			check(n == 1, "%s %s: one place of the 392 closes both marks (%d)" % [prof, lvl, n]))


func test_ida03_one_sheet_one_place() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-IDA-03", lvl)
			var ans: Dictionary = Zone6Puzzles.solution(data, "PZ-IDA-03", lvl)
			check(Zone6Puzzles.ida03_check(v, ans["sheet"], ans["pos"])["ok"], "%s %s: the fragment on grandfather's sheet" % [prof, lvl])
			var bad: Dictionary = Zone6Puzzles.mistake(data, "PZ-IDA-03", lvl)
			check(Zone6Puzzles.ida03_check(v, bad["sheet"], bad["pos"])["rule"] == "wrong_sheet", "%s %s: turned 180° — no" % [prof, lvl])
			var n := 0
			var g: Array = v.get("grid", [7, 7])
			for s in v.get("sheets", []):
				for rot in Zone6Puzzles.ROTS:
					for fl in [false, true]:
						for x in int(g[0]):
							for y in int(g[1]):
								if Zone6Puzzles.ida03_cover(v, str(s), int(rot), fl, [x, y]):
									n += 1
			check(n == 1, "%s %s: one match on the window (%d)" % [prof, lvl, n]))


func test_case03_both_branches() -> void:
	for lvl in LEVELS:
		for have in [["CL-GRANDMA"], ["CL-WELD-BROOCH"]]:
			var st := new_state(lvl)
			for c in have:
				st.give(c)
			var own := Zone4.owned_fn(st)
			var v := data.values("PZ-CASE-03", lvl)
			var ans: Dictionary = Zone6Puzzles.solution(data, "PZ-CASE-03", lvl, own)
			check(Zone4Puzzles.case02_check(v, lvl, own, ans)["ok"], "%s %s: the report holds" % [lvl, have])
			check(str(ans["brooch_proof"]) == str(have[0]).to_lower().replace("-", "_"), "%s %s: the proof is the owned card (%s)" % [lvl, have, ans["brooch_proof"]])
			var r := Zone4Puzzles.case02_check(v, lvl, own, Zone6Puzzles.mistake(data, "PZ-CASE-03", lvl, own))
			check(not r["ok"] and r["rule"] == "p1", "%s: the marks swapped — paragraph 1" % lvl)
			check(not Zone4Puzzles.case02_pool(v, lvl, own).has("cl_grandma" if have[0] == "CL-WELD-BROOCH" else "cl_weld_brooch"), "%s: only owned cards on the board" % lvl)


func test_martha_leaves_and_confession_lines() -> void:
	# QA r1 М-9: Ida speaks the confession with a portrait (the vector draft until painted), on the left as the others
	check(data.speaker("IDA").get("portrait") != null and str(data.speaker("IDA").get("side", "")) == "left", "Ida has a portrait in scenes")
	var st := new_state("normal")
	st.set_flag("ev." + Zone6.ENTER)
	check(Zone6.on_exit(st, "VP-IDA-1", "VP-GAL-1").is_empty(), "no leaving before П25")
	st.give("GT-P25")
	check(Zone6.on_exit(st, "VP-IDA-1", "VP-GAL-1") == ["DLG-IDAM6-010"], "the first exit: Martha stays to finish")
	check(Zone6.on_exit(st, "VP-IDA-1", "VP-GAL-1").is_empty(), "once")
	check(not Zone6.conf_lines(st).has("DLG-IDAC-021"), "no photo — no DLG-IDAC-021")
	st.note_line("DLG-IDAR-040")
	check(Zone6.conf_lines(st).has("DLG-IDAC-021"), "the photo seen — DLG-IDAC-021")
	check(not Zone6.conf_ready(st, "VP-LIB-1"), "no confession before the board")
	st.solve("PZ-CASE-03")
	check(Zone6.conf_ready(st, "VP-LIB-1") and not Zone6.conf_ready(st, "VP-HALL-1"), "the library after the board")
	var given := Zone6.conf_done(st)
	check(given.has("IT-PUNCH-CARD") and given.has("IT-PHONO-CRANK") and st.has("closed.CL-CARD-SLOT"), "the card and the crank (%s)" % [given])
	check(Zone6.end_ready(st), "the end follows the scene")


func test_p25_gate_by_martha() -> void:
	var st := new_state("easy")
	st.set_flag("ev." + Zone6.ENTER)
	st.set_flag("ev.EV-P25")
	Zone6.update(st)
	check(st.gate_open("GT-P25") and st.is_solved("EV-P25"), "EV-P25 opens Ida's door")
