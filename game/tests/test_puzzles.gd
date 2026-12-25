extends TestCase
## GATE-03 (T19), PIER-01 (T08 deduce), ALLEY-01 (T16), GATE-02 (T15): answer checks, reactions by level,
## logic lines. Values: values/test.yaml; cards: test-set-01 and slice-01-spec 5.2–5.5.


func _fb(pz: String, rule: String, level: String, n: int = 0, m: int = 0) -> Dictionary:
	return PuzzleRules.feedback(rule, level, data.node(pz), n, m)


# ------------------------------------------------------------ GATE-03 clock lock

func test_gate03_arrival_is_target_on_every_level() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-GATE-03", lvl)
		eq(ClockLockLogic.arrival(v), ClockLockLogic.target(v), "departure + journey = 09:40 " + lvl)
		eq(ClockLockLogic.fmt(ClockLockLogic.target(v)), "09:40", "target " + lvl)
		check(ClockLockLogic.is_correct(ClockLockLogic.to_min("21:40"), v), "21:40 = 09:40 on a 12-hour dial " + lvl)
		eq(ClockLockLogic.snap(ClockLockLogic.target(v), v), ClockLockLogic.dial(ClockLockLogic.target(v)), "target reachable with the step " + lvl)
	eq(ClockLockLogic.duration(data.values("PZ-GATE-03", "hard")), 168, "hard: 1:20 + 0:06 + 1:22")


func test_gate03_classify() -> void:
	var n := data.values("PZ-GATE-03", "normal")
	var m := func(s: String) -> int: return ClockLockLogic.to_min(s)
	eq(ClockLockLogic.classify(m.call("09:40"), n), "correct", "09:40")
	eq(ClockLockLogic.classify(m.call("06:55"), n), "departure", "departure")
	eq(ClockLockLogic.classify(m.call("02:45"), n), "duration", "journey")
	eq(ClockLockLogic.classify(m.call("09:35"), n), "near", "9:35")
	eq(ClockLockLogic.classify(m.call("09:50"), n), "near", "9:50")
	eq(ClockLockLogic.classify(m.call("08:40"), n), "near", "8:40 (an hour off)")
	eq(ClockLockLogic.classify(m.call("12:00"), n), "now", "hands untouched")
	eq(ClockLockLogic.classify(m.call("04:20"), n), "other", "random")
	var h := data.values("PZ-GATE-03", "hard")
	eq(ClockLockLogic.classify(m.call("10:35"), h), "now", "hard: wall clock")
	eq(ClockLockLogic.classify(m.call("09:15"), h), "ticket_no", "hard: ticket No 0915")
	eq(ClockLockLogic.classify(m.call("06:52"), h), "departure", "hard departure")
	var e := data.values("PZ-GATE-03", "easy")
	eq(ClockLockLogic.classify(m.call("07:40"), e), "departure", "easy departure")
	eq(ClockLockLogic.classify(m.call("02:00"), e), "duration", "easy journey")


func test_gate03_feedback_by_level() -> void:
	eq(_fb("PZ-GATE-03", "departure", "easy"), {"ui": "", "ui_params": {}, "line": "FB-GATE03-E1"}, "easy E1")
	eq(_fb("PZ-GATE-03", "duration", "easy")["line"], "FB-GATE03-E2", "easy E2")
	eq(_fb("PZ-GATE-03", "near", "easy")["line"], "FB-GATE03-E3", "easy E3")
	eq(_fb("PZ-GATE-03", "now", "easy")["line"], "FB-GATE03-E4", "easy E4")
	eq(_fb("PZ-GATE-03", "other", "easy"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": ""}, "easy other: Wrong")
	eq(_fb("PZ-GATE-03", "departure", "normal"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "FB-GATE03-N1"}, "normal N1")
	eq(_fb("PZ-GATE-03", "near", "normal")["line"], "FB-GATE03-N2", "normal N2")
	eq(_fb("PZ-GATE-03", "duration", "normal"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": ""}, "normal journey: only Wrong")
	eq(_fb("PZ-GATE-03", "departure", "hard"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": ""}, "hard: only Wrong")


func test_gate03_hands() -> void:
	var n := data.values("PZ-GATE-03", "normal")
	var t := ClockLockLogic.to_min("09:55")
	# minute hand dragged past 12 → next hour
	eq(ClockLockLogic.fmt(ClockLockLogic.drag_minute(t, TAU * 5.0 / 60.0, n)), "10:05", "carry over 12")
	eq(ClockLockLogic.fmt(ClockLockLogic.drag_minute(ClockLockLogic.to_min("10:05"), TAU * 55.0 / 60.0, n)), "09:55", "back over 12")
	eq(ClockLockLogic.fmt(ClockLockLogic.drag_minute(t, TAU * 41.0 / 60.0, n)), "09:40", "snaps to 5 min on normal")
	eq(ClockLockLogic.fmt(ClockLockLogic.drag_hour(ClockLockLogic.to_min("12:40"), TAU * 9.0 / 12.0)), "09:40", "hour hand")
	near(ClockLockLogic.hour_angle(ClockLockLogic.to_min("03:00")), PI / 2.0, 0.001, "hour hand at 3")
	eq(ClockLockLogic.snap(ClockLockLogic.to_min("09:44"), data.values("PZ-GATE-03", "easy")), ClockLockLogic.to_min("09:40"), "easy step 10")


func test_gate03_logic_line() -> void:
	eq(PuzzleRules.logic_text("PZ-GATE-03", "normal", "ru", data), data.line_text("LOGIC-GATE-03", "ru"), "normal RU = canon")
	eq(PuzzleRules.logic_text("PZ-GATE-03", "normal", "en", data), data.line_text("LOGIC-GATE-03", "en"), "normal EN = canon")
	eq(PuzzleRules.logic_text("PZ-GATE-03", "easy", "ru", data), "Семь сорок и ещё два часа в пути — поезд пришёл в девять сорок. Тарн ждал меня.", "easy RU uses the easy ticket")
	check(not PuzzleRules.logic_text("PZ-GATE-03", "hard", "en", data).contains("{"), "hard EN filled")


# ------------------------------------------------------------ PIER-01 deduce («доводы из сцены», spec 5.2, 13.1)

func _lay() -> Dictionary:
	return data.layout("PZ-PIER-01")


func _obj(id: String) -> Dictionary:
	for o in _lay()["objects"]:
		if o["id"] == id:
			return o
	return {}


func _centre(id: String) -> Vector2:
	var r: Array = _obj(id)["rect"]
	return Vector2(float(r[0]) + float(r[2]) * 0.5, float(r[1]) + float(r[3]) * 0.5)


func _pv(lvl: String) -> Dictionary:
	return data.values("PZ-PIER-01", lvl)


## Check of three things (object ids) and a conclusion on a level.
func _dc(objs: Array, concl: String, lvl: String) -> Dictionary:
	var det: Array = []
	for o in objs:
		det.append(DeduceLogic.detail_of(_obj(o)))
	return DeduceLogic.check(det, concl, _pv(lvl))


func test_pier01_hit_and_details() -> void:
	# v1.4 scene: zones from the ID pass of the render (tools/cu_zones.py); one priority rule (14.9 п. 1)
	eq(SearchLogic.hit(_lay(), "normal", _centre("hat"))["id"], "hat", "hat on the coat wins over the coat (priority 2)")
	eq(SearchLogic.hit(_lay(), "normal", _centre("coat_hem"))["id"], "coat_hem", "the turned-back corner is its own zone")
	var cr: Array = _obj("coat")["rect"]
	eq(SearchLogic.hit(_lay(), "normal", Vector2(float(cr[0]) + 0.02, float(cr[1]) + float(cr[3]) * 0.6))["id"], "coat", "coat body")
	eq(SearchLogic.hit(_lay(), "normal", Vector2(0.97, 0.97))["id"], "boards", "bare boards → background")
	check(SearchLogic.hit(_lay(), "easy", _centre("lamp_post")).get("id", "") != "lamp_post", "lamp only from normal")
	eq(SearchLogic.hit(_lay(), "normal", _centre("lamp_post"))["id"], "lamp_post", "normal: lamp")
	eq(SearchLogic.hit(_lay(), "hard", _centre("sou_wester"))["id"], "sou_wester", "hard: sou'wester")
	check(SearchLogic.hit(_lay(), "normal", _centre("sou_wester")).get("id", "") != "sou_wester", "sou'wester only on hard")
	eq(SearchLogic.hit(_lay(), "easy", _centre("oilskin"))["id"], "oilskin", "the wet oilskin on every level (reference)")
	eq(SearchLogic.hit(_lay(), "hard", _centre("eave_dry"))["id"], "eave_dry", "hard: dry boards under the eave")
	# priority beats size: a bigger zone with a higher priority wins (same rule as the panoramas)
	var lay := {"objects": [{"id": "big", "rect": [0.0, 0.0, 0.5, 0.5], "priority": 2}, {"id": "small", "rect": [0.1, 0.1, 0.1, 0.1]},
		{"id": "fig", "rect": [0.0, 0.0, 0.05, 0.05], "priority": 0}, {"id": "bg", "rect": [0, 0, 1, 1], "background": true}]}
	eq(SearchLogic.hit(lay, "normal", Vector2(0.15, 0.15))["id"], "big", "higher priority wins over a smaller zone")
	eq(SearchLogic.hit(lay, "normal", Vector2(0.02, 0.02))["id"], "big", "a figure (priority 0) never wins over a zone")
	eq(SearchLogic.hit(lay, "normal", Vector2(0.8, 0.8))["id"], "bg", "background last")
	# per level: Л 7 + background, Н 8 + background, С 10 + background (spec 5.2)
	eq(SearchLogic.objects(_lay(), "easy").size(), 8, "easy: 7 things + boards")
	eq(SearchLogic.objects(_lay(), "normal").size(), 9, "normal: 8 things + boards")
	eq(SearchLogic.objects(_lay(), "hard").size(), 11, "hard: 10 things + boards")
	for id in ["net_box", "lifebuoy", "rope", "gull", "feather", "rod", "last_post", "boathouse", "leaf_1"]:
		check(_obj(id).is_empty(), "%s removed from the screen (v1.4)" % id)
	eq(DeduceLogic.detail_of(_obj("coat")), "coat_top", "coat body = dry top")
	eq(DeduceLogic.detail_of(_obj("coat_hem")), "hem_damp", "turned corner = damp underside")
	for lvl in GameData.LEVELS:
		var thumbs := {}
		for o in SearchLogic.objects(_lay(), lvl):
			check(str(o.get("look", "")) != "" and data.has_line(o["look"]), "%s has a look line" % o["id"])
			check(data.texture_path("cu/thumbs", str(o.get("thumb", ""))).begins_with("res://assets/cu/thumbs/"), "%s: thumbnail rendered" % o["id"])
			check(not data.ui(str(o.get("caption", "")), "ru").begins_with("["), "%s: caption string" % o["id"])
			check(not thumbs.has(o["thumb"]), "%s %s: thumbnails differ" % [lvl, o["id"]])
			thumbs[o["thumb"]] = true
	check(data.texture_path("cu", str(_lay()["scene"]["art"])).begins_with("res://assets/cu/"), "scene = render of the blockout")
	for lvl in GameData.LEVELS:
		var v := _pv(lvl)
		check(DeduceLogic.claims_shown(v), lvl + ": points signed on every level (v1.4)")
		eq(DeduceLogic.conclusions(v), [], lvl + ": no conclusion to pick")
		check(not DeduceLogic.auto_conclusion(v).is_empty(), lvl + ": the conclusion builds itself")
		check(not DeduceLogic.can_submit(["coat", "", "coat_hem"], "", v), lvl + ": Done needs three points")
		check(DeduceLogic.can_submit(["puddle", "coat", "coat_hem"], "", v), lvl + ": three points → Done (no conclusion)")
	check(DeduceLogic.seen_marks(_pv("easy")) and DeduceLogic.seen_marks(_pv("normal")) and not DeduceLogic.seen_marks(_pv("hard")),
		"seen marks: easy, normal — yes; hard — no")
	check(data.has_line(str(DeduceLogic.auto_conclusion(_pv("normal"))["line"])), "auto conclusion «why» line")
	check(not data.ui(str(DeduceLogic.auto_conclusion(_pv("normal"))["text"]), "ru").begins_with("["), "auto conclusion text")


func test_pier01_check_shown() -> void:
	for lvl in GameData.LEVELS:
		check(_dc(["puddle", "coat", "coat_hem"], "", lvl)["ok"], lvl + ": puddle + dry top + damp underside")
		check(_dc(["bucket", "hat", "coat_hem"], "", lvl)["ok"], lvl + ": hat proves «dry» as well as the top")
		for rain in ["leaves", "boards", "puddle", "bucket", "oilskin"]:
			check(_dc([rain, "coat", "coat_hem"], "", lvl)["ok"], "%s: %s proves rain" % [lvl, rain])
		check(not _dc(["puddle", "oilskin", "coat_hem"], "", lvl)["ok"], lvl + ": the wet oilskin is not «dry»")
		eq(_dc(["puddle", "coat", "coat_hem"], "", lvl)["parts"].size(), 3, lvl + ": three parts, no conclusion part")
	check(_dc(["sou_wester", "coat", "coat_hem"], "", "hard")["ok"], "hard: sou'wester proves rain")
	check(not _dc(["puddle", "eave_dry", "coat_hem"], "", "hard")["ok"], "hard: dry under the eave is not the coat")
	# the underside is the only «from below» on every level
	var lg := DeduceLogic.logic(_pv("hard"))
	eq(Array(lg["answer"]["from_below"]), ["hem_damp"], "from_below: only the damp underside")
	check("oilskin_wet" in lg["answer"]["rain"] and not ("oilskin_wet" in lg["answer"]["dry"]), "oilskin: rain yes, dry no")
	check(not ("eave_dry" in lg["answer"]["dry"]), "eave_dry: not dry of the coat")
	# one rule per situation (5.2 «Обратная связь»), the first wrong point from the top — each once on easy / hard
	var cases := [
		[["lamp_post", "coat", "coat_hem"], "normal", "fog"],
		[["hat", "coat", "coat_hem"], "easy", "not_rain"],
		[["puddle", "oilskin", "coat_hem"], "easy", "wet_thing"],
		[["puddle", "coat_hem", "coat_hem"], "easy", "hem_in_dry"],
		[["puddle", "eave_dry", "coat_hem"], "hard", "not_coat"],
		[["puddle", "lamp_post", "coat_hem"], "normal", "not_dry"],
		[["puddle", "coat", "boards"], "easy", "boards_now"],
		[["puddle", "coat", "bucket"], "easy", "rain_not_below"],
		[["puddle", "coat", "hat"], "easy", "dry_not_below"],
		[["puddle", "coat", "lamp_post"], "normal", "not_below"],
		[["lamp_post", "oilskin", "boards"], "normal", "fog"],
	]
	for c in cases:
		var r := _dc(c[0], "", c[1])
		eq(r["rule"], c[2], "%s %s" % [c[1], str(c[0])])
		check(not r["ok"], "wrong: %s" % c[2])
	var lines := {"not_rain": "FB-PIER01-E6", "fog": "FB-PIER01-E7", "wet_thing": "FB-PIER01-E8", "hem_in_dry": "FB-PIER01-E9",
		"not_dry": "FB-PIER01-E10", "boards_now": "FB-PIER01-E11", "rain_not_below": "FB-PIER01-E12",
		"dry_not_below": "FB-PIER01-E13", "not_below": "FB-PIER01-E14", "not_coat": "FB-PIER01-E16"}
	for rule in lines:
		eq(_fb("PZ-PIER-01", rule, "easy"), {"ui": "", "ui_params": {}, "line": lines[rule]}, "easy line for " + rule)
	# normal: «N of 3»
	var r2 := _dc(["puddle", "coat", "boards"], "", "normal")
	eq([r2["n"], r2["m"]], [2, 3], "normal: two of three right")
	eq(_fb("PZ-PIER-01", r2["rule"], "normal", r2["n"], r2["m"]), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "", "confidence": true}, "normal v1.5: «Неверно» − 1 уверенности, no count")
	# hard: only «Неверно»
	var r3 := _dc(["puddle", "eave_dry", "coat_hem"], "", "hard")
	eq(_fb("PZ-PIER-01", r3["rule"], "hard", r3["n"], r3["m"]), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "", "confidence": true}, "hard: only «Неверно»")


# ------------------------------------------------------------ ALLEY-01 tracks

func test_alley01_layout() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-ALLEY-01", lvl)
		var lay := TracksLogic.layout(v, lvl)
		var per := {}
		for p in lay["prints"]:
			per[p["group"]] = int(per.get(p["group"], 0)) + 1
			var pos: Vector2 = p["pos"]
			check(pos.x > TracksLogic.PATH_X.x and pos.x < TracksLogic.PATH_X.y and pos.y > TracksLogic.PATH_Y.x and pos.y < TracksLogic.PATH_Y.y, "%s print inside the path %s" % [lvl, pos])
		for c in v["chains"]:
			eq(int(per.get(c["id"], 0)), int(c["prints"]), "%s chain %s prints" % [lvl, c["id"]])
		eq(lay["pits"].size(), int(v["washed_pits"]), "%s washed pits" % lvl)
		eq(lay["gull"].size() > 0, lvl == "hard", "%s gull tracks only on hard" % lvl)
		for pt in lay["pits"]:
			eq(TracksLogic.hit(lay, pt["pos"]), "pits", "%s pit is tappable" % lvl)
		for p2 in lay["prints"]:
			if TracksLogic.hit(lay, p2["pos"]) == p2["group"]:
				continue
			check(lvl == "hard", "%s print at %s taps its chain" % [lvl, p2["pos"]])
	var toe: Array = TracksLogic.layout(data.values("PZ-ALLEY-01", "hard"), "hard")["prints"].filter(func(p: Dictionary) -> bool: return p["toe_only"])
	eq(toe.size(), 3, "hard: three prints of B without a heel")
	check(toe.all(func(p: Dictionary) -> bool: return p["group"] == "B"), "toe-only prints are B")
	var lay_n := TracksLogic.layout(data.values("PZ-ALLEY-01", "normal"), "normal")
	eq(TracksLogic.hit(lay_n, Vector2(100, 650)), "ruts", "tyre ruts")
	eq(TracksLogic.hit(lay_n, Vector2(800, 560)), "trampled", "trampled by the drive")
	eq(TracksLogic.layout(data.values("PZ-ALLEY-01", "easy"), "easy"), TracksLogic.layout(data.values("PZ-ALLEY-01", "easy"), "easy"), "deterministic")


func test_alley01_check() -> void:
	var v := data.values("PZ-ALLEY-01", "normal")
	var ok := TracksLogic.check(["A", "B"], {"A": "to_pier", "B": "to_alley"}, v)
	check(ok["ok"], "A to the lake, B to the drive")
	eq(TracksLogic.check(["B", "A"], {"A": "to_pier", "B": "to_alley"}, v)["ok"], true, "order does not matter")
	var r := TracksLogic.check(["A", "B", "pits"], {"A": "to_pier", "B": "to_alley"}, v)
	eq([r["rule"], r["n"]], ["pits", 1], "pits marked")
	eq(TracksLogic.check(["A", "B", "ruts"], {"A": "to_pier", "B": "to_alley"}, v)["rule"], "ruts", "ruts")
	eq(TracksLogic.check(["A", "B", "trampled"], {"A": "to_pier", "B": "to_alley"}, v)["rule"], "trampled", "trampled")
	r = TracksLogic.check(["A"], {"A": "to_pier"}, v)
	eq([r["rule"], r["n"]], ["one_chain", 0], "one chain")
	r = TracksLogic.check(["A", "B"], {"A": "to_alley", "B": "to_pier"}, v)
	eq([r["rule"], r["n"], r["m"]], ["direction", 1, 2], "directions swapped: 1 of 2")
	eq(TracksLogic.check(["A", "B"], {"A": "to_pier"}, v)["rule"], "direction", "direction not set")
	eq(TracksLogic.check(["A", "B", "gull"], {"A": "to_pier", "B": "to_alley"}, data.values("PZ-ALLEY-01", "hard"))["rule"], "gull", "hard: gull")
	eq(TracksLogic.next_dir(""), "to_pier", "toggle from unset")
	eq(TracksLogic.next_dir("to_pier"), "to_alley", "toggle")


func test_alley01_feedback_by_level() -> void:
	eq(_fb("PZ-ALLEY-01", "pits", "easy")["line"], "FB-ALLEY01-E1", "E1")
	eq(_fb("PZ-ALLEY-01", "ruts", "easy")["line"], "FB-ALLEY01-E2", "E2")
	eq(_fb("PZ-ALLEY-01", "trampled", "easy")["line"], "FB-ALLEY01-E3", "E3")
	eq(_fb("PZ-ALLEY-01", "one_chain", "easy")["line"], "FB-ALLEY01-E4", "E4")
	eq(_fb("PZ-ALLEY-01", "direction", "easy")["line"], "FB-ALLEY01-E5", "E5")
	eq(_fb("PZ-ALLEY-01", "direction", "normal", 1, 2), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "", "confidence": true}, "normal v1.5: no «n of 2»")
	eq(_fb("PZ-ALLEY-01", "gull", "hard"), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "", "confidence": true}, "hard: Wrong")


# ------------------------------------------------------------ GATE-02 compare

func test_gate02_fragments() -> void:
	var snap := data.values("SNAP-GATE-TAPE", "hard")
	var e := CompareLogic.fragments(data.values("PZ-GATE-02", "easy"), snap)
	eq(e.size(), 2 + 5, "easy: tape (day 14, night) + 5 notes")
	eq(CompareLogic.docs(data.values("PZ-GATE-02", "easy"), snap), ["tape", "journal", "notes"], "easy: the log shown as a legend (v1.4)")
	check(not CompareLogic.journal_selectable(data.values("PZ-GATE-02", "easy")), "easy: the log is not selectable")
	eq(CompareLogic.docs(data.values("PZ-GATE-02", "normal"), snap), ["tape", "journal", "notes"], "normal: three, the log first")
	eq(CompareLogic.docs(data.values("PZ-GATE-02", "hard"), snap), ["tape", "journal", "notes", "gate"], "hard: four")
	# v1.4: easy — the tape from the 12th, the sample r12 ↔ j12 is drawn but neither end can be picked
	var ev := data.values("PZ-GATE-02", "easy")
	check(not e.any(func(f: Dictionary) -> bool: return f["id"] == "r12"), "easy: the sample segment is not a fragment")
	eq(CompareLogic.sample(ev), {"tape": "r12", "journal": "j12_rain"}, "easy: sample pair")
	eq(CompareLogic.tape_hit(CompareLogic.tape_zones(ev), CompareLogic.tape_hour("12 Oct 15:00")), "", "easy: tap on the sample picks nothing")
	eq(CompareLogic.tape_days(ev), [12, 13, 14, 15], "easy: date chips 12 · 13 · 14 · 15")
	eq(CompareLogic.tape_days(data.values("PZ-GATE-02", "hard")), [10, 11, 12, 13, 14, 15], "hard: from the 10th")
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-GATE-02", lvl)
		var marks := CompareLogic.copy_marks(v)
		check(not marks.is_empty() and marks.max() <= CompareLogic.tape_hour("14 Oct 18:00"), lvl + ": Tarn's ticks only up to the evening of the 14th")
		check(not CompareLogic.copy_marks(v).has(CompareLogic.tape_hour("15 Oct 18:00")), lvl + ": no tick on the 15th")
	var gate_ids: Array = CompareLogic.gate_marks(snap).map(func(m: Dictionary) -> String: return m["id"])
	eq(gate_ids, ["gate_14_1730", "gate_14_2310", "gate_15_0855"], "gate tape marks incl. 08:55 (v1.2)")


func test_gate02_check() -> void:
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-GATE-02", lvl)
		var rain: String = v["answer"]["rain"][0]
		check(CompareLogic.check([rain, "top_dry"], "D", v)["ok"], lvl + ": rain + top dry, D")
		check(CompareLogic.check(["hat_dry", rain], "D", v)["ok"], lvl + ": hat dry works too, any order")
		var r := CompareLogic.check([rain, "top_dry"], "C_during_rain", v)
		eq([r["rule"], r["n"], r["m"]], ["wrong_conclusion", 2, 3], lvl + ": right pieces, wrong conclusion → E5, 2 of 3")
		eq(CompareLogic.check([rain, "hem_damp"], "D", v)["rule"], "hem", lvl + ": damp hem → E2")
		eq(CompareLogic.check([rain, "puddle"], "D", v)["rule"], "rain_evidence", lvl + ": puddle → E3")
		eq(CompareLogic.check([rain, "coat_folded"], "D", v)["rule"], "folded", lvl + ": folded → E4")
		eq(CompareLogic.check(["top_dry", "hat_dry"], "D", v)["rule"], "tape_wrong", lvl + ": no tape → E1")
	var e := data.values("PZ-GATE-02", "easy")
	eq(CompareLogic.check(["day14", "top_dry"], "D", e)["rule"], "tape_wrong", "easy: day of the 14th → E1")
	var keep := CompareLogic.check(["day14", "top_dry"], "D", e)
	eq([keep["keep"], keep["keep_conclusion"], keep["n"]], [["top_dry"], true, 2], "easy keeps the right parts")
	var n := data.values("PZ-GATE-02", "normal")
	eq(CompareLogic.check(["r12", "top_dry"], "D", n)["rule"], "tape_wrong", "normal: rain of the 12th")
	eq(CompareLogic.check(["j14_dry", "top_dry"], "D", n)["rule"], "journal", "normal: journal «14 Oct dry»")
	var h := data.values("PZ-GATE-02", "hard")
	check(not CompareLogic.check(["night", "top_dry"], "D", h)["ok"], "hard: 'night' alone is not a fragment")
	eq(CompareLogic.check(["night_start", "top_dry"], "D", h)["rule"], "tape_wrong", "hard: pen went up = only the start")
	eq(CompareLogic.check(["night_mid", "top_dry"], "D", h)["rule"], "tape_wrong", "hard: pen high")
	eq(CompareLogic.check(["gate_15_0855", "top_dry"], "D", h)["rule"], "decoy_doc", "hard: 08:55 trap (v1.2)")
	eq(CompareLogic.check(["j14_forecast", "top_dry"], "D", h)["rule"], "decoy_doc", "hard: forecast")
	check(CompareLogic.check(["night_end", "hat_dry"], "D", h)["ok"], "hard: pen came down + hat")
	check(not CompareLogic.can_submit(["night_end"], "D"), "Done needs two fragments")
	check(not CompareLogic.can_submit(["night_end", "top_dry"], ""), "Done needs a conclusion")


func test_gate02_tape_zones() -> void:
	var h := data.values("PZ-GATE-02", "hard")
	var zones := CompareLogic.tape_zones(h)
	var by := {}
	for z in zones:
		by[z["id"]] = z
	var px := CompareScreen.PX_PER_H
	for id in ["night_start", "night_mid", "night_end", "r10", "r12"]:
		check((by[id]["to"] - by[id]["from"]) * px >= 95.0, "hard zone %s ≥ 48 dp wide" % id)
	var t_end := CompareLogic.tape_hour("15 Oct 02:00")
	eq(CompareLogic.tape_hit(zones, t_end), "night_end", "02:00 → pen came down")
	eq(CompareLogic.tape_hit(zones, CompareLogic.tape_hour("14 Oct 23:15")), "night_start", "23:15 → pen went up")
	eq(CompareLogic.tape_hit(zones, CompareLogic.tape_hour("15 Oct 00:40")), "night_mid", "middle of the night")
	eq(CompareLogic.tape_hit(zones, CompareLogic.tape_hour("13 Oct 12:00")), "", "dry day: nothing")
	eq(CompareLogic.tape_hit(CompareLogic.tape_zones(data.values("PZ-GATE-02", "easy")), CompareLogic.tape_hour("15 Oct 01:00")), "night", "easy night")


## v1.4 (spec 5.4 «Выводы по уровням»): conclusions by time, by level; letters in display order; parameters filled.
func test_gate02_conclusions_v14() -> void:
	var e := data.values("PZ-GATE-02", "easy")
	eq(CompareLogic.conclusions(e), ["A_evening", "C_during_rain", "D_after_rain_end"], "easy: three conclusions, no B")
	eq(CompareLogic.conclusions(data.values("PZ-GATE-02", "normal"))[1], "B_late_evening", "normal: B late evening")
	var h := data.values("PZ-GATE-02", "hard")
	eq(CompareLogic.conclusions(h)[1], "B_gate_night", "hard: B — the gate at night")
	check(ClockLockLogic.to_min(str(h["gate_night"])) < ClockLockLogic.to_min(str(h["rain_start"])), "gate night before the rain")
	for lvl in GameData.LEVELS:
		var v := data.values("PZ-GATE-02", lvl)
		for c in CompareLogic.conclusions(v):
			var t := GameData.fill(data.ui(CompareLogic.conclusion_key(v, c), "ru"), CompareLogic.conclusion_params(v))
			check(not t.begins_with("[") and not t.contains("{"), "%s %s: text with parameters: %s" % [lvl, c, t])
		check(CompareLogic.check([v["answer"]["rain"][0], "top_dry"], "D_after_rain_end", v)["ok"], lvl + ": D by its id")
	var td := GameData.fill(data.ui(CompareLogic.conclusion_key(h, "D_after_rain_end"), "ru"), CompareLogic.conclusion_params(h))
	check(td.contains("02:00"), "D names the end of the rain: " + td)
	var tb := GameData.fill(data.ui(CompareLogic.conclusion_key(h, "B_gate_night"), "ru"), CompareLogic.conclusion_params(h))
	check(tb.contains("23:10"), "hard B names the gate time: " + tb)
	# the thought DLG-GATE-013 only on hard and only after the gate tape was seen
	var node := data.node("PZ-GATE-02")
	var st := new_state("hard")
	eq(SolveFlow.thought_line(node, st), "", "hard, gate tape not seen: no thought")
	st.set_flag("line.DLG-GATE-005")
	eq(SolveFlow.thought_line(node, st), "DLG-GATE-013", "hard, gate tape seen: the thought")
	var sn := new_state("normal")
	sn.set_flag("line.DLG-GATE-005")
	eq(SolveFlow.thought_line(node, sn), "", "normal: never")


## v1.4 ticket (spec 5.5 п. 8, 14.6): fields by level from the values, no arrival, decoys only where planned.
func test_ticket_fields_by_level() -> void:
	var ids := func(lvl: String) -> Array:
		return TicketView.fields(data.values("PZ-GATE-03", lvl), lvl).map(func(f: Dictionary) -> String: return f["id"])
	eq(ids.call("easy"), ["date", "train", "departure", "duration"], "easy: no train No, carriage, seat")
	check("train_no" in ids.call("normal") and "seat" in ids.call("normal") and not ("price" in ids.call("normal")), "normal: decoys train / carriage / seat")
	for k in ["legs", "ticket_no", "price"]:
		check(k in ids.call("hard"), "hard: " + k)
	for lvl in GameData.LEVELS:
		check(not ("arrival" in ids.call(lvl)), lvl + ": no arrival field")
		var v := data.values("PZ-GATE-03", lvl)
		for f in TicketView.fields(v, lvl):
			check(not str(f["label"]).begins_with("["), "%s %s: label string" % [lvl, f["id"]])
			if f["id"] == "departure":
				eq(f["value"], str(v["departure"]), lvl + ": departure from the values")
	var fe := TicketView.fields(data.values("PZ-GATE-03", "easy"), "easy")
	eq(fe[3]["value"], TicketView.fmt_duration(120), "easy duration formatted")
	eq(TicketView.fmt_duration(120, "ru"), "2 ч", "whole hours")
	eq(TicketView.fmt_duration(165, "ru"), "2 ч 45 мин", "hours and minutes")
	eq(TicketView.fmt_duration(6, "ru"), "6 мин", "minutes only")
	var legs: Array = TicketView.fields(data.values("PZ-GATE-03", "hard"), "hard").filter(func(f: Dictionary) -> bool: return f["id"] == "legs")[0]["legs"]
	eq(legs.size(), 3, "hard: three legs on the face")
	eq(legs[0][1], TicketView.fmt_duration(80), "leg 1: 1 h 20 min")


func test_gate02_feedback_and_logic() -> void:
	eq(_fb("PZ-GATE-02", "tape_wrong", "easy")["line"], "FB-GATE02-E1", "E1")
	eq(_fb("PZ-GATE-02", "hem", "easy")["line"], "FB-GATE02-E2", "E2")
	eq(_fb("PZ-GATE-02", "rain_evidence", "easy")["line"], "FB-GATE02-E3", "E3")
	eq(_fb("PZ-GATE-02", "folded", "easy")["line"], "FB-GATE02-E4", "E4")
	eq(_fb("PZ-GATE-02", "wrong_conclusion", "easy")["line"], "FB-GATE02-E5", "E5")
	eq(_fb("PZ-GATE-02", "wrong_conclusion", "normal", 2, 3), {"ui": "UI-FB-WRONG", "ui_params": {}, "line": "", "confidence": true}, "normal v1.5: no «N of 3»")
	eq(_fb("PZ-GATE-02", "decoy_doc", "hard")["ui"], "UI-FB-WRONG", "hard: Wrong")
	eq(PuzzleRules.logic_text("PZ-GATE-02", "normal", "ru", data), "Лента погоды: ночной дождь кончился около двух. А верх пальто сухой — под дождём оно не лежало. Его принесли потом.", "LOGIC-GATE-02 RU (5.4)")
	eq(PuzzleRules.logic_text("PZ-GATE-02", "hard", "en", data), "The weather tape: the night rain stopped at around two. But the top of the coat is dry — it never lay out in the rain. It was brought later.", "LOGIC-GATE-02 EN")
	eq(PuzzleRules.logic_text("PZ-PIER-01", "easy", "ru", data), data.line_text("LOGIC-PIER-01", "ru"), "LOGIC-PIER-01")
	eq(PuzzleRules.logic_text("PZ-ALLEY-01", "hard", "en", data), data.line_text("LOGIC-ALLEY-01", "en"), "LOGIC-ALLEY-01")


# ------------------------------------------------------------ texts fit the card

func test_solved_card_fits() -> void:
	# the solve card (spec 13.2 п. 1): reaction + «Почему» + logic + «Открылось» on three screen sizes, every tone
	var st := GameState.new(data, "normal")
	for vs in [Vector2(1600, 720), Vector2(1600, 900), Vector2(1280, 720)]:
		for pz in ["PZ-GATE-01", "PZ-GATE-02", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01"]:
			for lvl in GameData.LEVELS:
				st.difficulty = lvl
				for lang in ["ru", "en"]:
					var logic := PuzzleRules.logic_text(pz, lvl, lang, data)
					var opened := SolveFlow.opened_text(pz, st, lang)
					for r in data.node(pz)["on_solved_flow"]["reactions"]:
						var react := SolveFlow.reaction_text(r["line"], pz, lvl, lang, data)
						var m := PuzzleScreen.solved_card_metrics(react, data.ui("pz.card.why", lang), logic, opened, vs)
						check(m["fits"], "%s %s %s %s at %s fits (%d of %d px)" % [pz, lvl, lang, r["tag"], vs, int(m["height"]), int(m["max_h"])])
						check(int(m["logic_size"]) >= 26, "%s %s %s at %s: logic font %d" % [pz, lvl, lang, vs, m["logic_size"]])
						check(not react.contains("{") and not react.contains("["), "%s reaction filled: %s" % [r["line"], react])


func test_logic_lines_fit_the_card() -> void:
	# the "solved" card of a puzzle screen: 63.5 % of the width, ≤ 46 % of the height (PuzzleScreen)
	for vs in [Vector2(1600, 720), Vector2(1600, 900), Vector2(1280, 720)]:
		var width: float = vs.x * (PuzzleScreen.CARD_RIGHT - PuzzleScreen.CARD_LEFT) - PuzzleScreen.CARD_PAD.x * 2.0 - 6.0
		var max_h: float = vs.y * 0.46 - PuzzleScreen.CARD_PAD.y * 2.0 - 6.0 - 50.0
		for pz in ["PZ-GATE-01", "PZ-GATE-02", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01"]:
			for lvl in GameData.LEVELS:
				for lang in ["ru", "en"]:
					var text := PuzzleRules.logic_text(pz, lvl, lang, data)
					var sz := UiKit.fit_font_size(text, width, max_h)
					check(sz >= 26, "%s %s %s at %s: font %d" % [pz, lvl, lang, vs, sz])
					check(UiKit.text_height(text, width, sz) <= max_h, "%s %s %s fits at %s" % [pz, lvl, lang, vs])


# ------------------------------------------------------------ decision 89: no pause after a mistake on easy

func test_no_pause_on_easy_in_any_zone() -> void:
	check(not PuzzleScreen.pause_on_level("easy"), "easy: no pause after a mistake (decision 89)")
	check(PuzzleScreen.pause_on_level("normal") and PuzzleScreen.pause_on_level("hard"), "normal / hard: the pause stays")
	# the pause has one gate: no screen may lock itself past PuzzleScreen.lock_pause() or redefine it
	var own_lock := RegEx.create_from_string("(^|[^A-Za-z0-9_])_lock(\\.visible)?\\s*=[^=]")
	var dir := DirAccess.open("res://scripts/puzzles")
	for f in dir.get_files():
		if not f.ends_with(".gd") or f == "puzzle_screen.gd":
			continue
		var src := FileAccess.get_file_as_string("res://scripts/puzzles/" + f)
		check(not src.contains("func lock_pause") and not src.contains("func locked(") and own_lock.search(src) == null,
			"%s: the pause only through PuzzleScreen.lock_pause (decision 89)" % f)
