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
		var till := "purse" if v.has("purse") else "total"
		var ok := {"line": _row_of(v, "post_letter_mark"), "explain": "rc:post_318", "till": till}
		eq(LedgerLogic.classify(v, ok)["rule"], "correct", lvl)
		check(LedgerLogic.evidence(v).has("rc:post_318"), "%s: the receipt is on the screen" % lvl)
	eq(LedgerLogic.purse_cash(_v("PZ-KIT-02", "normal")), 43, "normal: 200 − 157 = 43")
	eq(LedgerLogic.purse_cash(_v("PZ-KIT-02", "hard")), 37, "hard: 37")


func test_kit02_mistakes_by_level() -> void:
	var e := _v("PZ-KIT-02", "easy")
	var n := _v("PZ-KIT-02", "normal")
	var mark_e := _row_of(e, "post_letter_mark")
	eq(LedgerLogic.classify(e, {"line": "total", "explain": "rc:post_318", "till": "total"})["rule"], "total_row", "«Итого» as the odd row")
	eq(LedgerLogic.classify(e, {"line": mark_e, "explain": "fee:letter", "till": "total"})["rule"], "fee_as_explain", "the fee as explanation")
	eq(LedgerLogic.classify(e, {"line": mark_e, "explain": "rc:post_318", "till": "rc:post_318"})["rule"], "till_wrong", "receipt in the till")
	eq(LedgerLogic.classify(n, {"line": _row_of(n, "kerosene"), "explain": "rc:post_318", "till": "purse"})["rule"], "kerosene", "normal: paraffin")
	eq(_fb("PZ-KIT-02", "fee_as_explain", "easy")["line"], "FB-KIT02-E1", "easy E1")
	eq(_fb("PZ-KIT-02", "till_wrong", "easy")["line"], "FB-KIT02-E2", "easy E2")
	eq(_fb("PZ-KIT-02", "total_row", "easy")["line"], "FB-KIT02-E3", "easy E3")
	var c := LedgerLogic.classify(n, {"line": _row_of(n, "kerosene"), "explain": "rc:post_318", "till": "purse"})
	eq([c["n"], c["m"]], [2, 3], "normal: right 2 of 3")
	eq(_fb("PZ-KIT-02", "kerosene", "normal", 2, 3), {"ui": "UI-FB-COUNT", "ui_params": {"n": 2, "m": 3}, "line": "FB-KIT02-N1"},
		"normal: count + «Прейскурант я прочла до конца?»")
	eq(_fb("PZ-KIT-02", "fee_as_explain", "normal", 2, 3)["line"], "", "normal: other mistakes — the count only")
	eq(_fb("PZ-KIT-02", "kerosene", "hard")["ui"], "UI-FB-WRONG", "hard: only «Неверно»")
	var h := _v("PZ-KIT-02", "hard")
	eq(LedgerLogic.classify(h, {"line": _row_of(h, "post_postcard"), "explain": "rc:post_318", "till": "purse"})["rule"] != "correct", true, "hard: the postcard is no answer")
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
			if lvl == "easy" and str(name).begins_with("circle"):
				continue                      # spec 11.4: circles checked on normal and hard
			check(str(dc[name]) != str(v["code"]), "%s: the code is no decoy reading %s %s" % [lvl, name, dc[name]])
		check(dc.size() >= 2 + 2 * (Array(v["s2_signs"].keys()).filter(func(w: String) -> bool: return w != "lid").size()),
			"%s: circle walks from every wall, both ways" % lvl)
	eq(BoxLogic.code(_v("PZ-LIV-02", "hard"), data), "3142", "hard v1.0: 3142")


func test_liv02_three_stages() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-02", lvl)
		var pr := BoxLogic.new_progress(v)
		var order := BoxLogic.s1_order(v)
		var wrong := BoxLogic.slide(v, pr, str(order[order.size() - 1]))
		eq(wrong["rule"], "s1_order", "%s: the highest first — back" % lvl)
		for w in order:
			BoxLogic.slide(v, pr, str(w))
		eq(int(pr["stage"]), 2, "%s: stage 2" % lvl)
		var code := str(v["code"])
		for i in code.length():
			var res := {}
			for k in int(code[i]):
				res = BoxLogic.turn_wheel(v, pr, i, 1, data)
			if int(code[i]) == 0 and i == code.length() - 1:
				res = BoxLogic.turn_wheel(v, pr, i, 10, data)
		eq(int(pr["stage"]), 3, "%s: the code opens the base" % lvl)
		var target := BoxLogic.s3_target(v)
		var last := {}
		for t in target:
			last = BoxLogic.press(v, pr, str(t))
		check(last["ok"] and BoxLogic.solved(pr), "%s: the rosettes of the photo" % lvl)


func test_liv02_photo_turned_and_mistakes() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-02", lvl)
		var got: Array = []
		for c in v["s3_photo"].values():
			got.append(BoxLogic.photo_to_base(str(c), int(v["s3_rotation"])))
		got.sort()
		eq(got, BoxLogic.s3_target(v), "%s: the photo turned back gives the answer" % lvl)
	var n := _v("PZ-LIV-02", "normal")
	var unrot: Array = []
	for c in n["s3_photo"].values():
		unrot.append(str(c))
	unrot.sort()
	eq(BoxLogic.classify_s3(n, unrot), "s3_unrotated", "normal: read without turning")
	var dn := BoxLogic.decoy_codes(n, data)
	eq(BoxLogic.classify_code(n, str(dn["circle_cw_front"]), data), "s2_order_or_circle", "normal: round the walls from the front")
	eq(BoxLogic.classify_code(n, str(dn["circle_ccw_left"]), data), "s2_order_or_circle", "normal: from the left wall, backwards")
	eq(BoxLogic.classify_code(n, BoxLogic.decoy_codes(n, data)["dots"], data), "s2_dots", "normal: the dots")
	eq(_fb("PZ-LIV-02", "s1_order", "easy")["line"], "FB-LIV02-E1", "easy E1")
	eq(_fb("PZ-LIV-02", "s1_order", "normal")["line"], "FB-GEN-01", "normal «Сбилось»")
	eq(_fb("PZ-LIV-02", "s2_order_or_circle", "normal"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "FB-LIV02-N1"}, "normal N1")
	eq(_fb("PZ-LIV-02", "s2_dots", "easy")["line"], "FB-LIV02-E3", "easy E3")
	eq(_fb("PZ-LIV-02", "s3_unrotated", "normal")["line"], "FB-LIV02-N2", "normal N2")
	eq(_fb("PZ-LIV-02", "s3_mirror", "normal")["line"], "FB-GEN-02", "normal: mirror")
	eq(_fb("PZ-LIV-02", "s2_dots", "hard"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": ""}, "hard: only «Неверно»")
	eq(PuzzleRules.logic_params("PZ-LIV-02", "hard", "ru", data), {"max_dots": "пяти"}, "LOGIC-LIV-02-S1 {max_dots} hard")


# ------------------------------------------------------------ LIV-03 differences

func test_liv03_main_difference_solves_and_spam() -> void:
	var lay := data.layout("PZ-LIV-03")
	for lvl in GameData.LEVELS:
		var v := _v("PZ-LIV-03", lvl)
		eq(DifferencesLogic.diffs(v).size(), {"easy": 3, "normal": 5, "hard": 7}[lvl], "%s: N of M" % lvl)
		for id in DifferencesLogic.diffs(v):
			var z := DifferencesLogic.zone(lay, str(id))
			check(not z.is_empty() and float(z["r"]) >= 0.07, "%s: %s has a ≥ 48 dp zone" % [lvl, id])
		var pr := DifferencesLogic.new_progress()
		var z2 := DifferencesLogic.zone(lay, "sign_board")
		var r := DifferencesLogic.tap(v, lay, pr, Vector2(float(z2["x"]), float(z2["y"])), 0.0)
		eq([r["kind"], r["solved"]], ["found", false], "%s: another difference does not solve" % lvl)
		var zw := DifferencesLogic.zone(lay, "worker")
		r = DifferencesLogic.tap(v, lay, pr, Vector2(float(zw["x"]), float(zw["y"])), 1.0)
		eq([r["kind"], r["solved"]], ["found", true], "%s: the second master solves" % lvl)
	var v2 := _v("PZ-LIV-03", "normal")
	var pr2 := DifferencesLogic.new_progress()
	var empty := Vector2(0.95, 0.95)
	DifferencesLogic.tap(v2, lay, pr2, empty, 0.0)
	DifferencesLogic.tap(v2, lay, pr2, empty, 1.0)
	var r3 := DifferencesLogic.tap(v2, lay, pr2, empty, 2.0)
	check(r3["slow"], "3 misses in 10 s → «Не торопиться»")
	eq(DifferencesLogic.tap(v2, lay, pr2, Vector2(float(lay["diffs"]["worker"]["x"]), float(lay["diffs"]["worker"]["y"])), 3.0)["kind"], "paused", "a 2 s pause")
	eq(DifferencesLogic.tap(v2, lay, pr2, Vector2(float(lay["diffs"]["worker"]["x"]), float(lay["diffs"]["worker"]["y"])), 4.5)["kind"], "found", "after the pause")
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
		pr["wheel"] = int(v["wheel_target"])
	if v.get("spring_target") != null:
		pr["spring"] = str(v["spring_target"])


func test_hall01_two_stages_on_every_level() -> void:
	for lvl in GameData.LEVELS:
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
		eq(ClockworkLogic.start(v, pr)["ok"], true, "%s: stage 1" % lvl)
		var holes := ClockworkLogic.holes(v)
		ClockworkLogic.wind(v, pr, int(holes[0]))
		eq(ClockworkLogic.push(v, pr)["rule"], "one_hole", "%s: one hole — goes but silent" % lvl)
		ClockworkLogic.wind(v, pr, int(holes[1]))
		eq(ClockworkLogic.set_hand(v, pr, "hour")["rule"], "hour_hand", "%s: the hour hand on 12" % lvl)
		eq(ClockworkLogic.push(v, pr)["ok"], true, "%s: swing" % lvl)
		eq(ClockworkLogic.set_hand(v, pr, "minute")["done"], true, "%s: minute hand on 12 → strikes" % lvl)
		eq(ClockworkLogic.dial_time(v, pr), "04:00", "%s: 3:50 → 4:00" % lvl)
	eq(_fb("PZ-HALL-01", "anchor", "easy")["line"], "FB-HALL01-E1", "easy E1")
	eq(_fb("PZ-HALL-01", "bob", "normal")["line"], "FB-HALL01-N2", "normal N2")
	eq(_fb("PZ-HALL-01", "one_hole", "hard")["line"], "FB-HALL01-N3", "hard N3 (behaviour, same as normal)")
	eq(_fb("PZ-HALL-01", "hour_hand", "easy")["line"], "FB-HALL01-E4", "easy E4")


func test_hall01_requires_only_bob_and_key() -> void:
	var st := new_state("normal")
	st.give("IT-PENDULUM-BOB")
	st.give("IT-CLOCK-KEY")
	check(st.requirements_met(data.node("PZ-HALL-01")), "bob + key — no CL-OWLPATH-1 (decision 4)")
	var given := st.solve("PZ-HALL-01")
	for id in ["IT-LIB-KEY", "IT-CLOCK-CARD", "IT-OWLPATH", "DOC-PATH-001", "CL-HALL-DIAL", "CODE-HALL-MELODY"]:
		check(given.has(id), "HALL-01 gives %s" % id)
	check(not st.inventory.has("IT-PENDULUM-BOB") and st.inventory.has("IT-CLOCK-KEY"), "the bob stays in the clock, the key stays")


# ------------------------------------------------------------ CASE-01 board

func _owned_all(st: GameState) -> void:
	for c in ["CL-RAIN", "CL-BARREL", "CL-COAT-DRY", "CL-HAT", "CL-PRINTS", "CL-SEDIMENT", "CL-NOTARY-NOTE", "CL-GATE-2310",
			"CL-BELL", "CL-STUDY-CUP", "CL-BELL-WIRE", "CL-SIGNS-1"]:
		st.give(c)


func test_case01_answer_on_every_level() -> void:
	for lvl in GameData.LEVELS:
		var v := _v("PZ-CASE-01", lvl)
		var st := new_state(lvl)
		_owned_all(st)
		var ans := BoardLogic.answer(v, st.clues)
		eq(ans.size(), BoardLogic.slots(v).size(), "%s: every slot has a card in the pool" % lvl)
		eq(BoardLogic.check(v, ans, "C_no_stroll")["rule"], "correct", "%s: В" % lvl)
		for c in ["A_drowned", "B_left_at_gate", "D_evening_walk"]:
			check(BoardLogic.check(v, ans, c)["rule"] != "correct", "%s: %s is refuted" % [lvl, c])
	eq(BoardLogic.slots(_v("PZ-CASE-01", "easy")), ["S2", "S4", "S5"], "easy: three slots suffice")


func test_case01_feedback_and_logic_line() -> void:
	var e := _v("PZ-CASE-01", "easy")
	var ok := {"S2": "CL-COAT-DRY", "S4": "CL-SEDIMENT", "S5": "CL-NOTARY-NOTE"}
	eq(BoardLogic.check(e, ok, "A_drowned")["rule"], "concl_A", "slots right, A")
	eq(_fb("PZ-CASE-01", "concl_A", "easy")["line"], "FB-CASE01-E2", "easy E2")
	eq(_fb("PZ-CASE-01", "concl_B", "easy")["line"], "FB-CASE01-E3", "easy E3")
	eq(_fb("PZ-CASE-01", "concl_D", "easy")["line"], "FB-CASE01-E4", "easy E4")
	var gate := {"S2": "CL-GATE-2310", "S4": "CL-SEDIMENT", "S5": "CL-NOTARY-NOTE"}
	var r := BoardLogic.check(e, gate, "C_no_stroll")
	eq([r["rule"], r["wrong_slots"]], ["gate_card", ["S2"]], "easy: the gate card marked")
	eq(_fb("PZ-CASE-01", "gate_card", "easy")["line"], "FB-CASE01-E1", "easy E1")
	var n := _v("PZ-CASE-01", "normal")
	var nans := {"S1": "CL-BARREL", "S2": "CL-HAT", "S3": "CL-PRINTS", "S4": "CL-SEDIMENT", "S5": "CL-NOTARY-NOTE"}
	eq(BoardLogic.check(n, nans, "C_no_stroll")["rule"], "correct", "normal: the barrel in S1, the hat in S2")
	var bad := nans.duplicate()
	bad["S4"] = "CL-BELL"
	var rn := BoardLogic.check(n, bad, "C_no_stroll")
	eq([rn["n"], rn["m"]], [5, 6], "normal: right 5 of 6")
	eq(_fb("PZ-CASE-01", "concl_B", "normal")["line"], "FB-CASE01-N1", "normal N1")
	eq(_fb("PZ-CASE-01", "wrong_slot", "hard")["ui"], "UI-FB-WRONG", "hard: «Неверно»")
	eq(PuzzleRules.logic_line_id("PZ-CASE-01", "normal", data, {"s1_card": "CL-BARREL"}), "LOGIC-CASE-01-B", "S1 barrel → -B")
	eq(PuzzleRules.logic_line_id("PZ-CASE-01", "normal", data, {"s1_card": "CL-RAIN"}), "LOGIC-CASE-01", "S1 tape")
	eq(PuzzleRules.logic_line_id("PZ-CASE-01", "easy", data, {"owned": ["CL-BARREL"]}), "LOGIC-CASE-01-B", "easy: by ownership")
	check(not PuzzleRules.logic_text("PZ-CASE-01", "normal", "ru", data, {"s1_card": "CL-RAIN"}).contains("{"), "rain words filled")
	var h := _v("PZ-CASE-01", "hard")
	var st := new_state("hard")
	_owned_all(st)
	var pool := BoardLogic.pool(h, st.clues, data.ids("clues"))
	check(pool.has("CL-BELL-WIRE") and pool.has("CL-SIGNS-1"), "hard: decoys of pool C in the ribbon")
	var hans := BoardLogic.answer(h, st.clues)
	hans["S4"] = "CL-STUDY-CUP"
	eq(BoardLogic.check(h, hans, "C_no_stroll")["rule"], "correct", "hard: the cup card in S4 is fair")


# ------------------------------------------------------------ solve flow of every zone-2 puzzle

func test_every_zone2_puzzle_has_three_reactions_and_logic() -> void:
	for id in data.node_order:
		var n := data.node(id)
		if n.get("kind") != "puzzle" or int(n.get("zone", 1)) != 2:
			continue
		var tags: Array = []
		for r in SolveFlow.flow(n).get("reactions", []):
			tags.append(str(r["tag"]))
			check(data.has_line(str(r["line"])), "%s: reaction line %s" % [id, r["line"]])
		eq(tags, ["clean", "story", "after_errors"], "%s: three tones (13.2)" % id)
		for lvl in GameData.LEVELS:
			var t := PuzzleRules.logic_text(id, lvl, "ru", data, {"owned": ["CL-RAIN"]})
			check(t != "" and not t.contains("{") and not t.begins_with("["), "%s %s: logic line «%s»" % [id, lvl, t])
