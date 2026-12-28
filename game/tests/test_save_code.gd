extends TestCase
## The save code of the owner's test run (SaveCode): code → load gives the same state; a damaged code is refused;
## the old format migrates; between builds nothing passed is reset (unknown IDs skipped, a vanished viewpoint moved,
## what lies in the passed part counted done); the buttons exist only with the test values profile.


## A late game: every puzzle of zones 1–12 solved (their clues, items, documents given), at the tower's bells.
func _late_state(level: String = "hard") -> GameState:
	var st := new_state(level)
	st.intro_done = true
	for n in data.raw["progression"]["nodes"]:
		if n.get("kind") == "puzzle" and (n.get("zone") == null or int(n["zone"]) <= 12):
			st.solve(str(n["id"]))
	st.set_flag("ev.EV-ZONE12-ENTER")
	st.vp = "VP-MECH-1"
	st.yaw = 211.25
	st.pitch = -6.5
	st.play_time = 3723.0
	return st


## The state as a comparable dictionary (JSON numbers, no save time).
func _norm(st: GameState) -> Dictionary:
	var d: Dictionary = JSON.parse_string(JSON.stringify(st.to_dict()))
	d.erase("saved_at")
	return d


func test_code_roundtrip_late_zone_keeps_everything() -> void:
	var st := _late_state()
	var code := SaveCode.encode(st, "en")
	print("    save code of a zone-12 save: %d chars" % code.length())
	check(code.begins_with("OWL%d-" % SaveCode.FORMAT), "code starts with its format: " + code.left(8))
	var dec := SaveCode.decode(code)
	check(bool(dec["ok"]), "decoded: %s" % str(dec.get("detail", "")))
	if not bool(dec["ok"]):
		return
	var res := SaveCode.apply(dec["payload"], data)
	check(bool(res["ok"]), "applied")
	var st2: GameState = res["state"]
	eq(_norm(st2), _norm(st), "the whole state back")
	eq(res["lang"], "en", "language")
	eq(res["log"], [], "nothing skipped or counted in the same build")
	var solved := 0
	for pz in st.puzzles():
		if st.is_solved(pz):
			solved += 1
			check(st2.is_solved(pz), "still solved: " + pz)
	check(solved > 80, "the late state has the puzzles of 12 zones solved (%d)" % solved)
	eq(st2.clues, st.clues, "the notebook's clues")
	eq(st2.inventory, st.inventory, "the bag")
	eq(st2.documents, st.documents, "documents")
	eq(st2.difficulty, "hard", "level")
	eq(st2.vp, "VP-MECH-1", "the place")
	near(st2.yaw, 211.25, 1e-4, "the look: yaw")
	near(st2.pitch, -6.5, 1e-4, "the look: pitch")
	# spaces and line breaks a chat adds are ignored
	var wrapped := ""
	for i in range(0, code.length(), 60):
		wrapped += code.substr(i, 60) + "\n "
	check(bool(SaveCode.decode(wrapped)["ok"]), "a wrapped code still loads")


func test_damaged_code_is_refused() -> void:
	var code := SaveCode.encode(_late_state("normal"), "ru")
	var mid := code.length() / 2
	var flipped := code.substr(0, mid) + ("A" if code[mid] != "A" else "B") + code.substr(mid + 1)
	eq(SaveCode.decode(flipped)["err"], "savecode.err.damaged", "one letter changed")
	eq(SaveCode.decode(code.substr(0, code.length() - 30) + code.right(9))["err"], "savecode.err.damaged", "cut in the middle")
	eq(SaveCode.decode(code.substr(0, code.length() / 2))["err"], "savecode.err.damaged", "only its first half")
	eq(SaveCode.decode("")["err"], "savecode.err.format", "empty")
	eq(SaveCode.decode("привет, вот замечание")["err"], "savecode.err.format", "not a code")
	eq(SaveCode.decode(SaveCode.pack({"save": {}}, 9))["err"], "savecode.err.version", "a newer format")
	var junk := Marshalls.raw_to_base64("not gzip".to_utf8_buffer())
	eq(SaveCode.decode("OWL2-%s-%s" % [junk, junk.md5_text().substr(0, 8)])["err"], "savecode.err.damaged", "checksum right, inside junk")
	var bad := SaveCode.decode(SaveCode.pack({"f": 2, "save": {"version": 1, "difficulty": "ultra"}}, 2))
	check(bool(bad["ok"]), "a well-formed code with a bad save decodes …")
	check(not bool(SaveCode.apply(bad["payload"], data)["ok"]), "… and is refused on loading")


func test_old_format_migrates() -> void:
	var st := _late_state("easy")
	var code := SaveCode.pack({"f": 1, "save": st.to_dict(), "lang": "ru"}, 1)
	var dec := SaveCode.decode(code)
	check(bool(dec["ok"]), "format 1 decodes")
	if not bool(dec["ok"]):
		return
	eq(int(dec["payload"]["f"]), SaveCode.FORMAT, "migrated to the current format")
	var res := SaveCode.apply(dec["payload"], data)
	check(bool(res["ok"]), "format 1 loads")
	eq(_norm(res["state"]), _norm(st), "the same state from format 1")


func test_between_builds_nothing_passed_is_lost() -> void:
	var st := _late_state()
	var p: Dictionary = JSON.parse_string(JSON.stringify(SaveCode.payload(st, "ru")))   # a copy: st stays the original
	var save: Dictionary = p["save"]
	# the old build had an item and a clue this one does not, and a viewpoint that is gone
	save["clues"].append("CL-GONE-IN-THIS-BUILD")
	save["inventory"].append("IT-GONE-IN-THIS-BUILD")
	save["vp"] = "VP-GONE-1"
	p["vp_at"] = SaveCode.vp_place(data, "VP-MECH-1")
	# a half-done puzzle whose values changed since
	save["puzzle_progress"]["PZ-OBS-01"] = {"stale": true}
	p["fp"] = {"PZ-OBS-01": "00000000"}
	# a puzzle of zone 5 that the old build did not have (new here) and a prerequisite of a solved puzzle left open
	var new_pz := ""
	var needed := ""
	for n in data.raw["progression"]["nodes"]:
		if n.get("kind") == "puzzle" and n.get("zone") != null:
			if new_pz == "" and int(n["zone"]) == 5:
				new_pz = str(n["id"])
			var req: Variant = n.get("requires")
			if needed == "" and int(n["zone"]) == 8 and typeof(req) == TYPE_DICTIONARY:
				for dep in req.get("all_of", []):
					if data.node(str(dep)).get("kind") == "puzzle":
						needed = str(dep)
	check(new_pz != "" and needed != "", "test puzzles found (%s, %s)" % [new_pz, needed])
	for pz in [new_pz, needed]:
		save["flags"].erase("solved." + pz)
		save["solved_order"].erase(pz)
	p["known"]["nodes"].erase(new_pz)
	p["known"]["nodes"].erase(needed)
	var res := SaveCode.apply(p, data)
	check(bool(res["ok"]), "loads")
	var st2: GameState = res["state"]
	check(not st2.clues.has("CL-GONE-IN-THIS-BUILD") and not st2.inventory.has("IT-GONE-IN-THIS-BUILD"), "unknown IDs skipped")
	eq(st2.vp, "VP-MECH-1", "the vanished viewpoint → the nearest of the same place")
	check(not st2.puzzle_progress.has("PZ-OBS-01") and not st2.is_solved("PZ-OBS-01"), "changed puzzle: input dropped, still unsolved")
	check(st2.is_solved(new_pz), "a puzzle new in this build inside the passed part counted solved: " + new_pz)
	check(st2.is_solved(needed), "a new prerequisite of a solved puzzle counted solved: " + needed)
	var log := "\n".join(res["log"])
	check(log.contains("counted solved " + new_pz) and log.contains("counted solved " + needed), "both written to the log:\n" + log)
	for pz in st.puzzles():
		if st.is_solved(pz):
			check(st2.is_solved(pz), "nothing solved is reset: " + pz)
	for c in st.clues:
		check(st2.clues.has(c), "nothing found is lost: " + c)


func test_buttons_only_in_test_builds() -> void:
	var was := data.values_profile
	data.values_profile = "test"
	check(SaveCode.allowed(data), "test values: the save code buttons are there")
	data.values_profile = "release"
	check(not SaveCode.allowed(data), "release values: no save code buttons")
	data.values_profile = was
	# the real menus of the game with the release values: neither button
	var g: Node = Engine.get_main_loop().root.get_node_or_null("Game")
	if g == null:
		return
	var gwas: String = g.data.values_profile
	for prof in ["release", "test"]:
		g.data.values_profile = prof
		var mm: Control = load("res://scripts/ui/main_menu.gd").new()
		var pm: Control = load("res://scripts/ui/pause_menu.gd").new()
		Engine.get_main_loop().root.add_child(mm)
		Engine.get_main_loop().root.add_child(pm)
		var has_load := mm.find_child("LoadCode", true, false) != null
		var has_save := pm.find_child("SaveCode", true, false) != null
		eq(has_load, prof == "test", "main menu «Загрузить код» with %s values" % prof)
		eq(has_save, prof == "test", "pause «Код сохранения» with %s values" % prof)
		mm.free()
		pm.free()
	g.data.values_profile = gwas


## A code made by game/tools/save_code.py (encode) — the tool and the game read each other's codes.
const PY_CODE := "OWL2-H4sIAJthMmsC/yWOuwrCMBiF3+XMaWnczOYgrh3EQZESTFKC8U/JrZTSdzfa6VzgfJwVBuLAEGXRECuKDtF6guAMyhpjX9mlBQLkw0c6MJSpplvfXE7Xc8NrscgZ4ti1HYOlFPygPFVWClkzGCfHCPFA9K5o1fb3fdhxPDcGJ2msuJD/4EGm+qHWb/Iz7dZMP92+y4DlaagAAAA=-6ffa58d6"


func test_code_from_the_python_tool_loads() -> void:
	var dec := SaveCode.decode(PY_CODE)
	check(bool(dec["ok"]), "the tool's code decodes: %s" % str(dec.get("detail", "")))
	if not bool(dec["ok"]):
		return
	var res := SaveCode.apply(dec["payload"], data)
	check(bool(res["ok"]), "the tool's code loads")
	var st: GameState = res["state"]
	check(st.is_solved("PZ-GATE-01") and st.vp == "VP-GATE-1" and st.difficulty == "normal", "its state")


## A puzzle the old build had and the owner left open stays open — even if a solved one needs it (a test start).
func test_old_puzzles_stay_as_left() -> void:
	var st := _late_state()
	st.flags.erase("solved.PZ-PIER-01")
	st.solved_order.erase("PZ-PIER-01")
	var res := SaveCode.apply(SaveCode.decode(SaveCode.encode(st, "ru"))["payload"], data)
	check(not (res["state"] as GameState).is_solved("PZ-PIER-01"), "PZ-PIER-01 (in the old build, left open) stays open")
	eq(res["log"], [], "nothing counted")
