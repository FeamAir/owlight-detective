extends TestCase
## Zone 2 puzzles (slice-02-spec 5.1–5.11, values/test.yaml): answers on three levels, classification of mistakes,
## reactions by level (feedback_mode / feedback_rules), no brute force, logic lines and their parameters.


func _fb(pz: String, rule: String, level: String, n: int = 0, m: int = 0) -> Dictionary:
	return PuzzleRules.feedback(rule, level, data.node(pz), n, m)


func _v(pz: String, lvl: String) -> Dictionary:
	return data.values(pz, lvl)


# ------------------------------------------------------------ KIT-01 wiring

func test_kit01_solution_closes_circuit_on_every_level() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-KIT-01", lvl)
		var start := WiringLogic.start_rotations(v)
		check(not WiringLogic.is_closed(v, start), "%s: the board starts open" % lvl)
		var sol := WiringLogic.solution_rotations(v)
		var tr := WiringLogic.trace(v, sol)
		check(tr["closed"], "%s: the solution rings the bell" % lvl)
		eq(tr["cells"].size(), {"easy": 5, "normal": 9, "hard": 11}[lvl], "%s: path length (spec 5.12)" % lvl)
		eq(WiringLogic.classify(v, sol), "correct", lvl)
		eq(WiringLogic.classify(v, start), "open_circuit", lvl)


func test_kit01_fixed_tiles_and_feedback() -> void:
	var h := _v("PZ-KIT-01", "hard")
	var rots := WiringLogic.start_rotations(h)
	var r := WiringLogic.tap(h, rots, WiringLogic.cell("r2c4"))
	eq(r, {"turned": false, "rule": "fixed_tile"}, "hard: a jumper on a screw does not turn")
	var e := _v("PZ-KIT-01", "easy")
	var re := WiringLogic.start_rotations(e)
	var before := int(re[WiringLogic.cell("r2c1")])
	WiringLogic.tap(e, re, WiringLogic.cell("r2c1"))
	eq(int(re[WiringLogic.cell("r2c1")]), (before + 1) % 4, "a tap turns a quarter")
	for lvl in GameData.LEVELS:
		eq(PuzzleRules.rule_line("fixed_tile", lvl, data.node("PZ-KIT-01")), "FB-KIT01-E1", "%s: screw line on every level" % lvl)
	eq(_fb("PZ-KIT-01", "open_circuit", "normal")["line"], "FB-KIT01-N1", "normal: «Тихо. Где-то разрыв»")
	eq(_fb("PZ-KIT-01", "open_circuit", "hard"), {"ui": "", "ui_params": {}, "line": ""}, "hard: silence")
	eq(_fb("PZ-KIT-01", "open_circuit", "easy"), {"ui": "", "ui_params": {}, "line": ""}, "easy: the glow shows the break, no text")
	check(bool(e.get("glow", false)) and not bool(_v("PZ-KIT-01", "normal").get("glow", true)), "glow only on easy")
	var tr := WiringLogic.trace(e, re)
	check(not tr["closed"] and tr["cells"].size() >= 1, "easy: the current is lit up to the break")


# ------------------------------------------------------------ KIT-02 ledger

func _row_of(v: Dictionary, item: String) -> String:
	var rows := LedgerLogic.rows(v)
	for i in rows.size():
		if str(rows[i][1]) == item:
			return "row:%d" % i
	return ""


func test_kit02_answer_and_arithmetic() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-KIT-02", lvl)
		check(LedgerLogic.till_balances(v), "%s: the till balances to the crown" % lvl)
		var ok := LedgerLogic.check_steps(v, {"line": _row_of(v, "post_letter_mark"), "explain": "rc:post_318"}, ["line", "explain"])
		check(ok["ok"], "%s: the line and the receipt" % lvl)
		check(LedgerLogic.evidence(v).has("rc:post_318"), "%s: the receipt is on the screen" % lvl)
		eq(LedgerLogic.steps(v), ["till", "line", "explain"], "%s: three checks (spec 5.2 v2)" % lvl)
	eq(LedgerLogic.purse_cash(_v("PZ-KIT-02", "normal")), 43, "normal: 200 − 157 = 43")
	eq(LedgerLogic.purse_cash(_v("PZ-KIT-02", "hard")), 37, "hard: 37")
	eq(LedgerLogic.till_answer(_v("PZ-KIT-02", "normal"), "normal"), 43, "normal: type 43")


func test_kit02_three_checks_and_batches() -> void:
	var e := _v("PZ-KIT-02", "easy")
	var n := _v("PZ-KIT-02", "normal")
	var h := _v("PZ-KIT-02", "hard")
	check(not LedgerLogic.till_typed(e) and LedgerLogic.check_till(e, "easy", 0), "easy: the sum is written — «Сходится?»")
	check(LedgerLogic.till_typed(n) and not LedgerLogic.check_till(n, "normal", 42), "normal: 42 is not the purse")
	check(LedgerLogic.check_till(h, "hard", 37) and not LedgerLogic.check_till(h, "hard", 38), "hard: 37, the button is not money")
	eq(LedgerLogic.batches(e, "easy"), [["till"], ["line"], ["explain"]], "easy: every step alone")
	eq(LedgerLogic.batches(n, "normal"), [["till"], ["line", "explain", "diff"]], "normal v2.0.1: line + receipt + difference in one batch")
	eq(LedgerLogic.batch_of(h, "hard", "explain"), ["line", "explain", "diff"], "hard: the same")
	check(LedgerLogic.diff_typed(n, "normal") and not LedgerLogic.diff_typed(e, "easy"), "the difference is typed on normal / hard")
	var okn := {"line": _row_of(n, "post_letter_mark"), "explain": "rc:post_318", "diff": str(n["answer"]["diff"])}
	check(LedgerLogic.check_steps(n, okn, ["line", "explain", "diff"])["ok"], "normal: the right batch")
	okn["diff"] = "52"
	eq(LedgerLogic.check_steps(n, okn, ["line", "explain", "diff"])["rule"], "diff_wrong", "normal: 52 is the row, not the difference")
	check(LedgerLogic.reset_all(n, "normal"), "normal: at zero all steps start over (reset_scope)")
	var mark_e := _row_of(e, "post_letter_mark")
	eq(LedgerLogic.check_steps(e, {"line": "total"}, ["line"])["rule"], "total_row", "«Итого» as the odd row")
	eq(LedgerLogic.check_steps(e, {"line": mark_e, "explain": "fee:letter"}, ["explain"])["rule"], "fee_as_explain", "the fee as explanation")
	eq(LedgerLogic.check_steps(n, {"line": _row_of(n, "kerosene"), "explain": "rc:post_318"}, ["line", "explain"])["rule"], "kerosene", "normal: paraffin")
	eq(_fb("PZ-KIT-02", "fee_as_explain", "easy")["line"], "FB-KIT02-E1", "easy E1")
	eq(_fb("PZ-KIT-02", "total_row", "easy")["line"], "FB-KIT02-E3", "easy E3")
	var fn := _fb("PZ-KIT-02", "kerosene", "normal")
	check(fn.get("confidence", false) and fn["ui"] == "UI-FB-WRONG" and fn["line"] == "FB-KIT02-N1",
		"normal: «Неверно» + N1 and −1 confidence, no count: %s" % str(fn))
	check(_fb("PZ-KIT-02", "line_wrong", "hard").get("confidence", false), "hard: confidence")
	check(LedgerLogic.check_steps(h, {"line": _row_of(h, "post_postcard"), "explain": "rc:post_318"}, ["line", "explain"])["rule"] != "", "hard: the postcard is no answer")
	eq(LedgerLogic.margin(n, [_row_of(n, "bread"), _row_of(n, "milk")])["total"], 12, "Clara's margin adds up")


# ------------------------------------------------------------ LIV-01 tiles

func test_liv01_every_tile_one_socket() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-01", lvl)
		var st := TilesLogic.new_state(v)
		for t in TilesLogic.tile_list(v):
			if t["shard"]:
				continue
			var fits := 0
			for s in v["gaps"]:
				for r in (range(4) if lvl == "hard" else [int(st["rot"][t["id"]])]):
					var s2 := st.duplicate(true)
					s2["rot"][t["id"]] = r
					if TilesLogic.fits(v, s2, t["id"], str(s)):
						fits += 1
			eq(fits, 1, "%s: tile %s fits one socket in one rotation" % [lvl, t["id"]])
		eq(Array(v["gaps"]).size(), {"easy": 4, "normal": 6, "hard": 7}[lvl], "%s: gaps" % lvl)


func test_liv01_play_and_feedback() -> void:
	var e := _v("PZ-LIV-01", "easy")
	var st := TilesLogic.new_state(e)
	eq(TilesLogic.drop(e, st, "N", "NE"), {"ok": false, "rule": "wrong_socket"}, "the owl tile bounces from NE")
	for s in e["gaps"]:
		eq(TilesLogic.drop(e, st, str(s), str(s))["ok"], true, "easy: %s goes home" % s)
	check(TilesLogic.solved(e, st), "easy solved")
	var h := _v("PZ-LIV-01", "hard")
	var sh := TilesLogic.new_state(h)
	eq(TilesLogic.drop(h, sh, "N", "N"), {"ok": false, "rule": "wrong_socket"}, "hard: turned tiles do not fit as they lie")
	for i in 3:
		TilesLogic.turn(h, sh, "N")
	eq(TilesLogic.drop(h, sh, "N", "N")["ok"], true, "hard: the owl at 90° + 3 quarter turns fits")
	eq(TilesLogic.drop(h, sh, "shard", "S"), {"ok": false, "rule": "shard"}, "the shard fits nowhere")
	eq(_fb("PZ-LIV-01", "wrong_socket", "easy")["line"], "FB-LIV01-E1", "easy E1")
	eq(_fb("PZ-LIV-01", "wrong_socket", "normal")["line"], "FB-LIV01-E1", "normal E1")
	eq(_fb("PZ-LIV-01", "wrong_socket", "hard"), {"ui": "", "ui_params": {}, "line": ""}, "hard: only the knock")
	eq(_fb("PZ-LIV-01", "shard", "hard")["line"], "FB-LIV01-H1", "hard: the shard line")


# ------------------------------------------------------------ LIV-02 box

func test_liv02_codes_and_owl_base() -> void:
	var owl: Array = data.values("IT-OWL", "normal").get("owl_base_signs", [])
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-02", lvl)
		eq(BoxLogic.code(v, data), str(v["code"]), "%s: arrows → walls → signs → numbers" % lvl)
		var first := [str(v["s2_signs"][v["s2_arrows"][0]]), str(v["s2_signs"][v["s2_arrows"][1]])]
		check(first != owl.slice(0, 2), "%s: the code does not start like the owl's base" % lvl)
		var dc := BoxLogic.decoy_codes(v, data)
		for name in dc:
			check(str(dc[name]) != str(v["code"]), "%s: the code is no decoy reading %s %s" % [lvl, name, dc[name]])
		if lvl != "easy":
			var arrows: Array = v["s2_arrows"]
			var uniq := {}
			for a in arrows:
				uniq[a] = true
			check(uniq.size() < arrows.size(), "%s: two arrows look at one wall (a repeated digit)" % lvl)
	eq(BoxLogic.code(_v("PZ-LIV-02", "normal"), data), "1143", "normal v2.0: 1143")
	eq(BoxLogic.code(_v("PZ-LIV-02", "hard"), data), "31124", "hard v2.0: 31124")


func _solve_s1(v: Dictionary, pr: Dictionary) -> void:
	for w in BoxLogic.s1_order(v):
		BoxLogic.slide(v, pr, str(w), str(v["s1_dirs"][w]))


func test_liv02_three_stages() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-02", lvl)
		var pr := BoxLogic.new_progress(v)
		var order := BoxLogic.s1_order(v)
		var w0 := str(order[0])
		if lvl == "easy":
			eq(BoxLogic.slide(v, pr, str(order[order.size() - 1]), "up")["rule"], "s1_order", "easy: the highest first — back at once")
			eq(BoxLogic.slide(v, pr, w0, "nowhere")["rule"], "s1_dir", "easy: the wrong way — back at once")
		else:
			# normal / hard: no answer until the last panel (no step-by-step feedback)
			var r1 := BoxLogic.slide(v, pr, w0, "nowhere")
			check(r1["ok"] and not r1["checked"], "%s: a wrong way is not told at once" % lvl)
			for k in range(1, order.size()):
				BoxLogic.slide(v, pr, str(order[k]), str(v["s1_dirs"][order[k]]))
			eq([int(pr["stage"]), Array(pr["s1"]).size()], [1, 0], "%s: checked after the last — all back" % lvl)
		pr["s1"] = []
		_solve_s1(v, pr)
		eq(int(pr["stage"]), 2, "%s: stage 2" % lvl)
		var code := str(v["code"])
		for i in code.length():
			BoxLogic.turn_wheel(pr, i, int(code[i]))
		check(BoxLogic.try_code(v, pr, data)["ok"], "%s: «Открыть» with the code" % lvl)
		eq(int(pr["stage"]), 3, "%s: the code opens the base" % lvl)
		BoxLogic.flip(pr)
		var last := BoxLogic.press(v, pr, BoxLogic.s3_target(v))
		check(last["ok"] and BoxLogic.solved(pr), "%s: the flowers of the photo" % lvl)


func test_liv02_photo_turned_and_mistakes() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-02", lvl)
		var got: Array = []
		for c in v["s3_photo"].values():
			got.append(BoxLogic.rot_cell(str(c), int(v["s3_rotation"]), BoxLogic.grid(v).x))
		got.sort()
		eq(got, BoxLogic.s3_target(v), "%s: the photo turned gives the answer" % lvl)
	var n := _v("PZ-LIV-02", "normal")
	var unrot: Array = []
	for c in n["s3_photo"].values():
		unrot.append(str(c))
	unrot.sort()
	eq(BoxLogic.classify_s3(n, unrot), "s3_unrotated", "normal: read without turning")
	var dn := BoxLogic.decoy_codes(n, data)
	eq(BoxLogic.classify_code(n, str(dn["shift"]), data), "s2_order", "normal: the order of stage 1")
	eq(BoxLogic.classify_code(n, str(dn["dots"]), data), "s2_dots", "normal: the dots")
	# a wrong pair locks the base: the box turns lid up, the stage starts again from the flip; the hint after two
	var pr := BoxLogic.new_progress(n)
	pr["stage"] = 3
	BoxLogic.flip(pr)
	var w1 := BoxLogic.press(n, pr, unrot)
	check(not w1["ok"] and not bool(pr["flipped"]) and not w1["hint"], "normal: the 1st wrong pair locks, no hint yet")
	BoxLogic.flip(pr)
	check(BoxLogic.press(n, pr, ["r1c1", "r2c2"])["hint"], "normal: DLG-LIV-016 after the 2nd wrong pair")
	eq(_fb("PZ-LIV-02", "s1_order", "easy")["line"], "FB-LIV02-E1", "easy E1")
	eq(_fb("PZ-LIV-02", "s1_order", "normal")["line"], "FB-GEN-01", "normal «Сбилось»")
	eq(_fb("PZ-LIV-02", "s2_order", "normal"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "FB-LIV02-N1"}, "normal N1")
	eq(_fb("PZ-LIV-02", "s2_dots", "easy")["line"], "FB-LIV02-E3", "easy E3")
	eq(_fb("PZ-LIV-02", "s3_unrotated", "normal")["line"], "FB-LIV02-N2", "normal N2")
	eq(_fb("PZ-LIV-02", "s3_mirror", "normal")["line"], "FB-GEN-02", "normal: mirror")
	eq(_fb("PZ-LIV-02", "s2_dots", "hard"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": ""}, "hard: only «Неверно»")
	eq(PuzzleRules.logic_params("PZ-LIV-02", "hard", "ru", data), {"max_dots": "пяти"}, "LOGIC-LIV-02-S1 {max_dots} hard")


func test_anti_brute_confidence_and_pause() -> void:
	var st := new_state("normal")
	eq(AntiBrute.conf_max(data, "normal"), 5, "normal: 5")
	eq(AntiBrute.conf_max(data, "hard"), 3, "hard: 3")
	eq(AntiBrute.conf_max(data, "easy"), 0, "easy: no price")
	for k in 4:
		check(not AntiBrute.spend(st, "PZ-CASE-01")["reset"], "normal: wrong %d — no reset yet" % (k + 1))
	var z := AntiBrute.spend(st, "PZ-CASE-01")
	eq([z["reset"], z["line"], AntiBrute.confidence(st, "PZ-CASE-01")], [true, "FB-CONF-RESET", 5], "at zero: the stage resets, full again")
	for k in 5:
		z = AntiBrute.spend(st, "PZ-CASE-01")
	eq(z["line"], "FB-CONF-RESET-2", "the second time: FB-CONF-RESET-2")
	eq([AntiBrute.lock_delay(st, "PZ-LIV-02"), AntiBrute.lock_delay(st, "PZ-LIV-02"), AntiBrute.lock_delay(st, "PZ-LIV-02"),
		AntiBrute.lock_delay(st, "PZ-LIV-02")], [3.0, 6.0, 10.0, 10.0], "pauses 3 → 6 → 10")
	AntiBrute.right_action(st, "PZ-LIV-02")
	eq(AntiBrute.lock_delay(st, "PZ-LIV-02"), 3.0, "a right action clears the streak")
	check(AntiBrute.wrong_resets_input(data, "hard") and not AntiBrute.wrong_resets_input(data, "easy"), "inputs back on normal / hard")
	var st2 := GameState.new(data, "normal")
	st2.from_dict(st.to_dict())
	eq(AntiBrute.confidence(st2, "PZ-CASE-01"), AntiBrute.confidence(st, "PZ-CASE-01"), "the scale survives a save")
	for pz in ["PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02", "PZ-KIT-02", "PZ-CASE-01"]:
		for lvl in ["normal", "hard"]:
			check(AntiBrute.uses_confidence(data.node(pz), lvl), "%s %s: «уверенность»" % [pz, lvl])
			check(_fb(pz, "x", lvl)["ui"] != "UI-FB-COUNT", "%s %s: no «N of M»" % [pz, lvl])


# ------------------------------------------------------------ LIV-03 differences

func test_liv03_main_difference_solves_and_spam() -> void:
	var lay := data.layout("PZ-LIV-03")
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-03", lvl)
		eq(DifferencesLogic.diffs(v).size(), {"easy": 5, "normal": 8, "hard": 12}[lvl], "%s: 5 / 8 / 12 (v2.0 5.5)" % lvl)
		var pr := DifferencesLogic.new_progress()
		pr["found"] = ["worker"]
		check(not DifferencesLogic.is_solved(v, pr), "%s: the main one alone does not solve (v2.0)" % lvl)
		pr["found"] = DifferencesLogic.diffs(v).duplicate()
		check(DifferencesLogic.is_solved(v, pr), "%s: all found — solved" % lvl)
		if lvl == "easy":
			pr["found"] = ["worker", "sign_board", "cat"]
			check(DifferencesLogic.is_solved(v, pr), "easy: the main + two more")
		else:
			pr["found"] = DifferencesLogic.diffs(v).slice(0, DifferencesLogic.diffs(v).size() - 1)
			check(not DifferencesLogic.is_solved(v, pr), "%s: all but one — not yet" % lvl)
	var v2 := _v("PZ-LIV-03", "normal")
	var pr2 := DifferencesLogic.new_progress()
	var empty := Vector2(0.97, 0.97)
	DifferencesLogic.tap(v2, lay, pr2, empty, 0.0)
	DifferencesLogic.tap(v2, lay, pr2, empty, 1.0)
	var r3 := DifferencesLogic.tap(v2, lay, pr2, empty, 2.0)
	check(r3["slow"], "3 misses in 5 s → «Не торопиться»")
	var w := Vector2(float(lay["diffs"]["worker"]["x"]), float(lay["diffs"]["worker"]["y"]))
	eq(DifferencesLogic.tap(v2, lay, pr2, w, 3.0)["kind"], "paused", "a 3 s pause")
	eq(DifferencesLogic.tap(v2, lay, pr2, w, 5.5)["kind"], "found", "after the pause")
	eq(PuzzleRules.rule_line("miss", "hard", data.node("PZ-LIV-03")), "FB-LIV03-E1", "miss line")


# ------------------------------------------------------------ DIN-01 rings

func test_din01_spec_moves_open_the_lock() -> void:
	var moves := {"easy": [[0, 2], [1, 1], [2, 4]], "normal": [[0, 2], [1, -1], [2, 4]], "hard": [[0, 6], [2, 4], [1, 3]]}
	for lvl in GameData.LEVELS:
		var v := _v("PZ-DIN-01", lvl)
		var pos := [0, 0, 0]
		var open := false
		for mv in moves[lvl]:
			for k in absi(int(mv[1])):
				open = RingsLogic.turn(v, pos, int(mv[0]), signi(int(mv[1])))["open"]
		check(open, "%s: the spec moves open the lock (spec 5.6)" % lvl)
		eq(RingsLogic.window(v, pos), Array(v["tarn_cup"][lvl]), "%s: Tarn's border in the window" % lvl)
		check(not RingsLogic.solve_path(v).is_empty(), "%s: reachable with the pins" % lvl)


func test_din01_pins_shelf_cup_and_drift() -> void:
	var n := _v("PZ-DIN-01", "normal")
	var pos := [0, 0, 0]
	RingsLogic.turn(n, pos, 0, 1)
	eq(pos, [1, 1, 0], "normal: the outer ring drags the middle one")
	var h := _v("PZ-DIN-01", "hard")
	var ph := [0, 0, 0]
	RingsLogic.turn(h, ph, 2, 1)
	eq(ph, [0, 7, 1], "hard: the inner drags the middle backwards")
	var e := _v("PZ-DIN-01", "easy")
	var pe := [0, 0, 0]
	eq(RingsLogic.shelf_cup(e, pe), 0, "easy: the start shows the first cup of the shelf")
	var pd := [2, 1, 4]
	var r := RingsLogic.turn(n, pd, 2, 1)
	r = RingsLogic.turn(n, pd, 2, -1)
	eq(r["open"], true, "back on target opens")
	var pm := [1, 1, 4]
	var r2 := RingsLogic.turn(n, pm, 0, 1)
	eq(pm, [2, 2, 4], "outer right, middle pulled off")
	eq(r2["rule"], "middle_drift", "normal: FB-DIN01-N2")
	eq(_fb("PZ-DIN-01", "shelf_cup", "easy")["line"], "FB-DIN01-E1", "easy E1")
	eq(_fb("PZ-DIN-01", "shelf_cup", "normal")["line"], "FB-DIN01-N1", "normal N1")
	eq(_fb("PZ-DIN-01", "shelf_cup", "hard"), {"ui": "", "ui_params": {}, "line": ""}, "hard: nothing")


# ------------------------------------------------------------ STUDY-01 apply

func test_study01_jar_on_cup_or_teapot() -> void:
	for lvl in GameData.LEVELS:
		var st := new_state(lvl)
		check(not st.requirements_met(data.node("PZ-STUDY-01")), "%s: needs the jar" % lvl)
		st.give("IT-JAR")
		check(st.requirements_met(data.node("PZ-STUDY-01")), "%s: with the jar" % lvl)
		st.solve("PZ-STUDY-01")
		check(st.inventory.has("IT-SEDIMENT-JAR") and not st.inventory.has("IT-JAR"), "%s: the jar becomes the sample" % lvl)
		eq(str(data.node("PZ-STUDY-01").get("kind")), "action", "%s: STUDY-01 is an action, not a puzzle (v2.0 5.7)" % lvl)
		check(not st.puzzles().has("PZ-STUDY-01"), "%s: not counted among the puzzles" % lvl)
		check(st.clues.has("CL-SEDIMENT"), "%s: CL-SEDIMENT" % lvl)
	eq(_fb("PZ-STUDY-01", "wrong_item", "easy")["line"], "FB-GEN-02", "another thing: «Не то»")
	eq(_v("PZ-STUDY-01", "hard").get("hint_line"), null, "hard: no hint line at the vessel")


# ------------------------------------------------------------ STUDY-02 automaton

func test_study02_order_unique_and_step_feedback() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-STUDY-02", lvl)
		var seq: Array = v["sequence"]
		var steps: Array = []
		var r := {}
		for p in seq:
			r = AutomatonLogic.tap(v, steps, str(p))
		check(r["done"], "%s: the sketch order wakes Midnight" % lvl)
		check(AutomatonLogic.fits_sketch(v, seq), "%s: the answer fits the sketch" % lvl)
		var steps2: Array = []
		AutomatonLogic.tap(v, steps2, str(seq[0]))
		var bad := AutomatonLogic.tap(v, steps2, str(seq[seq.size() - 1]))
		eq([bad["ok"], bad["rule"], bad["step"], steps2.size()], [false, "step", 2, 0], "%s: wrong at step 2 — all back" % lvl)
	var h := _v("PZ-STUDY-02", "hard")
	check(not AutomatonLogic.rule_holds(str(h["false_rule"]), h["sequence"]), "hard: the crossed-out rule is false")
	eq(_fb("PZ-STUDY-02", "step", "easy")["line"], "FB-STUDY02-E1", "easy: the number of the step")
	eq(_fb("PZ-STUDY-02", "step", "normal")["line"], "FB-GEN-01", "normal «Сбилось»")
	eq(_fb("PZ-STUDY-02", "step", "hard"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": ""}, "hard «Неверно»")
	eq(PuzzleRules.logic_line_id("PZ-STUDY-02", "easy", data), "LOGIC-STUDY-02-E", "logic by level")
	eq(PuzzleRules.logic_line_id("PZ-STUDY-02", "hard", data), "LOGIC-STUDY-02-H", "logic by level")
	check(data.line_text("FB-STUDY02-E1", "ru", {"step": 3}).contains("3"), "{step} filled")


# ------------------------------------------------------------ STUDY-03 mirror

func test_study03_lens_reads_key_line() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-STUDY-03", lvl)
		var pr := MirrorLogic.new_progress(v)
		var key := Rect2(Vector2(400, 200), Vector2(1000, 60))
		var off := Rect2(Vector2(400, 420), MirrorLogic.lens_size(v))
		check(not MirrorLogic.hold(v, pr, off, key, 5.0), "%s: over another imprint — nothing" % lvl)
		var segs := MirrorLogic.segments(v, key)
		eq(segs.size(), int(v["key_segments"]), "%s: parts of the line" % lvl)
		var done := false
		for s in segs:
			var ls := MirrorLogic.lens_size(v)
			var lens := Rect2((s as Rect2).get_center() - ls * 0.5, ls)
			done = MirrorLogic.hold(v, pr, lens, key, 1.1)
		check(done, "%s: held over every part → read" % lvl)
	var h := _v("PZ-STUDY-03", "hard")
	var ph := MirrorLogic.new_progress(h)
	var keyh := Rect2(Vector2(400, 200), Vector2(1000, 60))
	var first: Rect2 = MirrorLogic.segments(h, keyh)[0]
	check(not MirrorLogic.hold(h, ph, Rect2(first.get_center() - MirrorLogic.lens_size(h) * 0.5, MirrorLogic.lens_size(h)), keyh, 3.0),
		"hard: one part is not enough")
	for lang in ["ru", "en"]:
		check(data.ui("doc.notary.main", lang).length() > 20, "doc.notary.main %s" % lang)


# ------------------------------------------------------------ HALL-01 clockwork

func _stage1_right(v: Dictionary, pr: Dictionary) -> void:
	pr["bob"] = int(v["bob_target"])
	pr["anchor"] = str(v["anchor_target"]["id"])
	pr["dir"] = str(v["anchor_target"]["dir"])
	if v.get("wheel_target") != null:
		pr["wheel"] = str(v["wheel_target"])
	if v.get("fork_target") != null:
		pr["fork"] = str(v["fork_target"])
	if v.get("spring_target") != null:
		pr["spring"] = str(v["spring_target"])


func test_hall01_two_stages_on_every_level() -> void:
	for lvl in ["easy", "normal"]:
		var v := _v("PZ-HALL-01", lvl)
		var pr := ClockworkLogic.new_progress(v)
		eq(ClockworkLogic.start(v, pr)["rule"], "anchor", "%s: nothing mounted — does not go" % lvl)
		_stage1_right(v, pr)
		pr["bob"] = 1 if int(v["bob_target"]) != 1 else 3
		eq(ClockworkLogic.start(v, pr)["rule"], "bob", "%s: bob off its mark — ticks and stops" % lvl)
		pr["dir"] = "up"
		pr["bob"] = int(v["bob_target"])
		eq(ClockworkLogic.start(v, pr)["rule"], "anchor", "%s: claws up" % lvl)
		_stage1_right(v, pr)
		eq(ClockworkLogic.start(v, pr)["next"], "voice", "%s: «Механизм» → «Голос»" % lvl)
		var holes := ClockworkLogic.holes(v)
		ClockworkLogic.wind(v, pr, int(holes[0]))
		eq(ClockworkLogic.push(v, pr)["rule"], "one_hole", "%s: one hole — goes but silent" % lvl)
		ClockworkLogic.wind(v, pr, int(holes[1]))
		eq(ClockworkLogic.set_hand(v, pr, "hour")["rule"], "hour_hand", "%s: the hour hand on 12" % lvl)
		eq(ClockworkLogic.push(v, pr)["ok"], true, "%s: swing" % lvl)
		eq(ClockworkLogic.set_hand(v, pr, "minute")["done"], true, "%s: minute hand on 12 → strikes" % lvl)
		eq(ClockworkLogic.dial_time(v, pr), "04:00", "%s: 3:50 → 4:00" % lvl)


## v2.0 5.10 (owner note 16): hard — «Подвес», «Ход», «Голос» in a strict order from the back of the note.
func test_hall01_hard_three_stages() -> void:
	var v := _v("PZ-HALL-01", "hard")
	eq(ClockworkLogic.stages(v), ["suspension", "going", "voice"], "hard: three stages")
	var pr := ClockworkLogic.new_progress(v)
	eq(ClockworkLogic.slots(v, pr), ["spring", "bob", "fork"], "«Подвес»: spring, bob, fork")
	pr["spring"] = "short_bent"
	pr["bob"] = int(v["bob_target"])
	pr["fork"] = str(v["fork_target"])
	eq(ClockworkLogic.start(v, pr)["rule"], "anchor", "the bent spring — does not go")
	pr["spring"] = str(v["spring_target"])
	eq(ClockworkLogic.start(v, pr)["next"], "parts", "«Подвес» → «Ход»")
	eq(ClockworkLogic.slots(v, pr), ["wheel", "anchor"], "«Ход»: wheel, anchor")
	pr["wheel"] = str(v["wheel_target"])
	pr["anchor"] = "claws_wide"
	pr["dir"] = "down"
	eq(ClockworkLogic.start(v, pr)["rule"], "anchor", "the wide anchor spans too many teeth")
	pr["anchor"] = str(v["anchor_target"]["id"])
	eq(ClockworkLogic.start(v, pr)["next"], "voice", "«Ход» → «Голос»")
	var ans: Array = v["voice_answer_hard"]
	eq(ans, ["wind_hole_8", "wind_hole_4", "release_strike_stop", "minute_to_12"], "the note's order, the passport's holes")
	ClockworkLogic.voice_action(v, pr, "wind_hole_4")
	ClockworkLogic.voice_action(v, pr, "wind_hole_8")
	ClockworkLogic.voice_action(v, pr, "release_strike_stop")
	var r := ClockworkLogic.voice_action(v, pr, "minute_to_12")
	check(not r["ok"] and Array(pr["seq"]).is_empty(), "going before strike — wrong, the order starts over")
	var r2 := {}
	for a in ans:
		r2 = ClockworkLogic.voice_action(v, pr, str(a))
	check(r2["done"] and ClockworkLogic.solved(pr), "the strict order — the clock strikes")
	pr = ClockworkLogic.new_progress(v)
	pr["stage"] = 2
	for a in ["wind_hole_8", "wind_hole_4", "minute_to_12"]:
		r = ClockworkLogic.voice_action(v, pr, a)
	eq(r["rule"], "strike_stop", "the strike stop not released (FB-HALL01-N5)")
	eq(_fb("PZ-HALL-01", "strike_stop", "hard")["line"], "FB-HALL01-N5", "hard N5")
	eq(_fb("PZ-HALL-01", "anchor", "easy")["line"], "FB-HALL01-E1", "easy E1")
	eq(_fb("PZ-HALL-01", "bob", "normal")["line"], "FB-HALL01-N2", "normal N2")
	eq(_fb("PZ-HALL-01", "one_hole", "hard")["line"], "FB-HALL01-N3", "hard N3 (behaviour, same as normal)")
	eq(_fb("PZ-HALL-01", "hour_hand", "easy")["line"], "FB-HALL01-E4", "easy E4")


func test_hall01_requires_midnight_bob_and_key() -> void:
	var st := new_state("normal")
	st.give("IT-PENDULUM-BOB")
	st.give("IT-CLOCK-KEY")
	check(not st.requirements_met(data.node("PZ-HALL-01")), "v2.0 tree: no clock before Midnight's note (owner note 13)")
	st.set_flag("solved.PZ-STUDY-02")
	check(st.requirements_met(data.node("PZ-HALL-01")), "Midnight + bob + key")
	var given := st.solve("PZ-HALL-01")
	for id in ["IT-LIB-KEY", "IT-CLOCK-CARD", "IT-OWLPATH", "DOC-PATH-001", "CL-HALL-DIAL", "CODE-HALL-MELODY"]:
		check(given.has(id), "HALL-01 gives %s" % id)
	check(not st.inventory.has("IT-PENDULUM-BOB") and st.inventory.has("IT-CLOCK-KEY"), "the bob stays in the clock, the key stays")


# ------------------------------------------------------------ CASE-01 board

func _owned_all(st: GameState) -> void:
	for c in ["CL-RAIN", "CL-BARREL", "CL-COAT-DRY", "CL-HAT", "CL-PRINTS", "CL-SEDIMENT", "CL-NOTARY-NOTE", "CL-GATE-2310",
			"CL-BELL", "CL-STUDY-CUP", "CL-BELL-WIRE", "CL-SIGNS-1", "CL-DIARY-LAST", "CL-BED"]:
		st.give(c)
	for d in ["DOC-NOTARY-DECOY2", "DOC-MARTHA-LEDGER", "DOC-PATH-000"]:
		st.give(d)
	for t in ["MARTHA.theory", "VERONICA.theory", "FELIX.theory", "JULIAN.theory"]:
		st.set_flag("heard." + t)


func test_case01_board_v2_on_every_level() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-CASE-01", lvl)
		var st := new_state(lvl)
		_owned_all(st)
		var pr := BoardLogic.new_progress()
		var ans := BoardLogic.answer(v, st)
		for who in BoardLogic.versions(v):
			var o: Array = ans["objections"][who]
			if BoardLogic.vdef(v, who).has("two_step"):
				eq(BoardLogic.object(v, pr, who, o[0], "CL-DIARY-LAST")["rule"], "julian_step", "%s: Julian needs the inference" % lvl)
				check(BoardLogic.combine(v, pr, "CL-BED", "CL-DIARY-LAST")["ok"], "%s: diary + bed → asleep at the desk" % lvl)
			var r := BoardLogic.object(v, pr, who, o[0], o[1])
			check(r["ok"], "%s: %s refuted by %s" % [lvl, who, o])
		eq(int(pr["stage"]), 2, "%s: all versions refuted → the report" % lvl)
		pr["fills"] = ans["fills"]
		if str(v.get("check")) == "whole_report":
			check(BoardLogic.check_report(v, pr, lvl, st.clues)["ok"], "%s: the whole report" % lvl)
		else:
			for p in BoardLogic.paragraphs(v):
				check(BoardLogic.check_para(v, pr, str(p), lvl, st.clues)["ok"], "%s: ¶ %s certified" % [lvl, p])
		check(BoardLogic.solved(pr), "%s: solved" % lvl)


func test_case01_versions_need_the_talk_and_refute_one_phrase() -> void:
	var v := _v("PZ-CASE-01", "normal")
	var st := new_state("normal")
	check(not BoardLogic.heard(st, v, "FELIX"), "not asked: «Ещё не спрашивала»")
	st.set_flag("heard.FELIX.theory")
	check(BoardLogic.heard(st, v, "FELIX"), "after the talk the version is on the board")
	for who in BoardLogic.versions(v):
		var d := BoardLogic.vdef(v, who)
		var wrongs := 0
		for ph in d["phrases"]:
			if str(ph) == str(d["wrong"]):
				wrongs += 1
		eq(wrongs, 1, "%s: exactly one wrong phrase" % who)
	var pr := BoardLogic.new_progress()
	eq(BoardLogic.object(v, pr, "VERONICA", "c", "CL-NOTARY-NOTE")["rule"], "version_wrong_phrase", "a true phrase (the dinner)")
	eq(BoardLogic.object(v, pr, "VERONICA", "b", "CL-PRINTS")["rule"], "version_wrong_clue", "the right phrase, the wrong clue")
	check(BoardLogic.object(v, pr, "VERONICA", "b", "CL-NOTARY-NOTE")["ok"], "the notary note refutes «he meant to leave»")
	eq(_fb("PZ-CASE-01", "version_wrong_phrase", "easy")["line"], "FB-CASE01-T1", "easy: names the phrase")
	var fn := _fb("PZ-CASE-01", "p3", "normal")
	check(fn.get("confidence", false) and fn["line"] == "FB-CASE01-R", "normal: «Неверно» + R, −1 confidence")
	check(_fb("PZ-CASE-01", "version_wrong_clue", "hard").get("confidence", false), "hard: confidence")
	eq(_fb("PZ-CASE-01", "p1", "easy")["line"], "FB-CASE01-P1", "easy: names the paragraph")


func test_case01_report_branches_and_chips() -> void:
	var v := _v("PZ-CASE-01", "normal")
	var st := new_state("normal")
	st.give("CL-BARREL")
	var bl := BoardLogic.blanks(v, "p1", "normal", st.clues)
	eq(str(bl[0]["sentence"]), "rain_barrel", "no tape: the barrel sentence")
	st.give("CL-RAIN")
	eq(str(BoardLogic.blanks(v, "p1", "normal", st.clues)[0]["sentence"]), "rain_tape", "the tape owned: the tape sentence")
	var people := BoardLogic.chips(v, "person", st, BoardLogic.new_progress())
	check(not people.has("notary") and people.has("veronica"), "the notary chip only after the note: %s" % str(people))
	st.give("CL-NOTARY-NOTE")
	check(BoardLogic.chips(v, "person", st, BoardLogic.new_progress()).has("notary"), "the notary chip after the note")
	var pr := BoardLogic.new_progress()
	pr["stage"] = 2
	pr["fills"] = {"p1.rain": "02:00", "p1.dry": "CL-HAT", "p1.when": "before_rain"}
	var r := BoardLogic.check_para(v, pr, "p1", "normal", st.clues)
	eq([r["ok"], r["rule"], r["wrong"]], [false, "p1", ["p1.when"]], "¶1: «before the rain» is wrong")
	BoardLogic.reset_stage(pr)
	check(Dictionary(pr["fills"]).is_empty(), "the confidence at zero: the report starts over")


# ------------------------------------------------------------ solve flow of every zone-2 puzzle

func test_every_zone2_puzzle_has_three_reactions_and_logic() -> void:
	for id in data.node_order:
		var n := data.node(id)
		if n.get("kind") != "puzzle" or int(n.get("zone", 1)) != 2:      # STUDY-01 — an action (v2.0)
			continue
		var tags: Array = []
		for r in SolveFlow.flow(n).get("reactions", []):
			tags.append(str(r["tag"]))
			check(data.has_line(str(r["line"])), "%s: reaction line %s" % [id, r["line"]])
		eq(tags, ["clean", "story", "after_errors"], "%s: three tones (13.2)" % id)
		for lvl in GameData.LEVELS:
			var t := PuzzleRules.logic_text(id, lvl, "ru", data, {"owned": ["CL-RAIN"]})
			check(t != "" and not t.contains("{") and not t.begins_with("["), "%s %s: logic line «%s»" % [id, lvl, t])
