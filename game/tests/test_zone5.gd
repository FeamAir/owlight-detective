extends TestCase
## Zone 5 (slice-05-spec v0.3): the checks of every zone-5 puzzle on every level and both value profiles: the answer
## passes, the typical mistake gives its rule, easy names the first wrong part.

const LEVELS := ["easy", "normal", "hard"]


func _profiles(body: Callable) -> void:
	var was := data.values_profile
	for prof in ["test", "release"]:
		data.values_profile = prof
		body.call(prof)
	data.values_profile = was


func test_work01_door_is_the_library_payload() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var code := Zone5Puzzles.work01_code(data, lvl)
			check(code == Array(data.values("PZ-LIB-02", lvl).get("payload", [])) and code.size() == 4, "%s %s: the door = LIB-02 payload %s" % [prof, lvl, code])
			check(Zone5Puzzles.work01_check(data, lvl, code)["ok"], "%s %s: the code opens" % [prof, lvl])
			var bad: Variant = Zone5Puzzles.mistake(data, "PZ-WORK-01", lvl)
			var r := Zone5Puzzles.work01_check(data, lvl, bad)
			check(not r["ok"] and r["rule"] == "wrong_disc", "%s %s: reversed discs fail" % [prof, lvl])
			check(r["params"].has("index") == (lvl == "easy"), "%s %s: only easy names the disc" % [prof, lvl]))


func test_work02_only_the_clock_key() -> void:
	var v := data.values("PZ-WORK-02", "normal")
	check(Zone5Puzzles.work02_check(v, "IT-CLOCK-KEY")["ok"], "the clock key fits the shaft")
	check(not Zone5Puzzles.work02_check(v, "IT-POKER")["ok"], "the poker does not")


func test_work03_strip_reads_the_answer() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-WORK-03", lvl)
			var signs := Zone5Puzzles.work03_signs(data, v["strip"])
			check(signs == Array(v["answer"]) and signs.size() == int(v["wheels"]), "%s %s: strip %s → %s" % [prof, lvl, v["strip"], signs])
			check(Zone5Puzzles.work03_check(v, signs)["ok"], "%s %s: the read strip punches" % [prof, lvl])
			var r := Zone5Puzzles.work03_check(v, Zone5Puzzles.mistake(data, "PZ-WORK-03", lvl))
			check(not r["ok"] and r["rule"] == "wrong_wheel", "%s %s: reversed wheels jam" % [prof, lvl]))
	# the «again» and «end» marks: 5 · again · 2 → 5 5 2
	check(Zone5Puzzles.work03_numbers([5, 11, 2, 12, 3]) == [5, 5, 2], "11 repeats, 12 ends the strip")


func test_chap02_every_target_its_own_cell() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-CHAP-02", lvl)
			var cells := Zone5Puzzles.chap02_cells(data, lvl)
			var seen := {}
			for k in cells:
				seen[cells[k]] = true
				check(Zone5Puzzles.chap02_target(cells, cells[k]) == k, "%s %s: the spot at %s lights %s" % [prof, lvl, cells[k], k])
			check(cells.size() == 8 and seen.size() == 8, "%s %s: eye + 7 stars, 8 cells" % [prof, lvl])
			var line: Array = v["line"]
			check(Zone5Puzzles.chap02_done(v, line), "%s %s: the line marked → done" % [prof, lvl])
			check(not Zone5Puzzles.chap02_done(v, line.slice(0, line.size() - 1)), "%s %s: one star short → not done" % [prof, lvl])
			var order := Zone5Puzzles.chap02_slab_order(v)
			var uniq := {}
			for s in order:
				uniq[s] = true
			check(uniq.size() == order.size(), "%s %s: the slabs of the line differ %s" % [prof, lvl, order]))
	var ve := data.values("PZ-CHAP-02", "easy")
	var rev: Array = Array(ve["line"]).duplicate()
	rev.reverse()
	check(not Zone5Puzzles.chap02_done(ve, rev), "easy: the marks must follow the line's order")


func test_chap04_board() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-CHAP-04", lvl)
			var opts := Zone5Puzzles.chap04_options(v)
			check(opts.count("pendulum_square") == 1 and opts.size() == (4 if lvl == "easy" else 16), "%s %s: options %s" % [prof, lvl, opts])
			check(Zone5Puzzles.chap04_check(v, Zone5Puzzles.solution(data, "PZ-CHAP-04", lvl))["ok"], "%s %s: the answer" % [prof, lvl])
			var r := Zone5Puzzles.chap04_check(v, Zone5Puzzles.mistake(data, "PZ-CHAP-04", lvl))
			check(not r["ok"] and r["rule"] == "wrong_figure_tarn", "%s %s: Weld marked as Tarn" % [prof, lvl]))


func test_work06_only_the_poker() -> void:
	var v := data.values("PZ-WORK-06", "normal")
	check(Zone5Puzzles.work06_check(v, "IT-POKER")["ok"], "the poker goes into the vice")
	check(Zone5Puzzles.work06_check(v, "IT-CLOCK-KEY")["rule"] == "wrong_item", "the clock key does not")


func test_maze02_statues_turn_to_their_sides() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-MAZE-02", lvl)
			var pos := Zone5Puzzles.maze02_start(v)
			var t := Zone5Puzzles.maze02_targets(data, v)
			check(not Zone5Puzzles.maze02_done(data, v, pos), "%s %s: the start is not solved" % [prof, lvl])
			# along the chain from its head: each statue turned until it looks right (it pulls only the next one)
			for k in Zone5Puzzles.STATUES:
				var guard := 0
				while int(pos[k]) != int(t[k]) and guard < 8:
					pos = Zone5Puzzles.maze02_turn(v, pos, k, 1)
					guard += 1
			check(Zone5Puzzles.maze02_done(data, v, pos), "%s %s: N → E → S → W in order solves it: %s" % [prof, lvl, pos])
			check(Zone5Puzzles.maze02_warm(data, v, pos).size() == (4 if lvl == "easy" else 0), "%s %s: warm medallions only on easy" % [prof, lvl]))
	# spec 6.5 (test, normal): turning N by −1 turns E with it, not S
	var v := data.values("PZ-MAZE-02", "normal")
	var p := Zone5Puzzles.maze02_turn(v, Zone5Puzzles.maze02_start(v), "N", -1)
	check(p["N"] == 3 and p["E"] == 5 and p["S"] == 0, "a turn pulls the neighbour only: %s" % p)


func test_maze03_plugs_and_code() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-MAZE-03", lvl)
			var board: Dictionary = Zone5Puzzles.solution(data, "PZ-MAZE-03", lvl)
			check(Zone5Puzzles.maze03_check(data, v, board)["ok"], "%s %s: every plug at its side" % [prof, lvl])
			check(board[7] == "wave", "%s %s: the Wave is left for NW" % [prof, lvl])
			var r := Zone5Puzzles.maze03_check(data, v, Zone5Puzzles.mistake(data, "PZ-MAZE-03", lvl))
			check(not r["ok"] and r["rule"] == "wrong_plug", "%s %s: owl and feather swapped pop out" % [prof, lvl])
			check(r["params"].has("index") == (lvl == "easy"), "%s %s: only easy names the hole" % [prof, lvl])
			var seated := Zone5Puzzles.maze03_seated(data, v)
			check(seated.size() == (4 if lvl == "easy" else 0), "%s %s: seated plugs %s" % [prof, lvl, seated])
			for d in Zone5Puzzles.maze03_drawer(v):
				if str(d).contains("_"):
					check(Zone5Puzzles.side_of(data, str(d)) == -1, "%s %s: decoy %s has no side" % [prof, lvl, d])
			check(Zone5Puzzles.maze03_code(data, v) == Array(v["answer"]), "%s %s: the shadow reads %s" % [prof, lvl, v["answer"]]))


func test_chap01_lock_is_the_dial_code() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var code := Zone5Puzzles.chap01_code(data, lvl)
			check(code == Array(data.values("PZ-MAZE-03", lvl)["answer"]), "%s %s: the lock = the dial %s" % [prof, lvl, code])
			check(Zone5Puzzles.chap01_check(data, lvl, code)["ok"], "%s %s: opens" % [prof, lvl])
			var st := Zone5Puzzles.chap01_start(data, lvl)
			check(st.size() == 3 and st[0] != code[0] and st[1] != code[1] and st[2] != code[2], "%s %s: no ring starts on its answer %s" % [prof, lvl, st])
			var r := Zone5Puzzles.chap01_check(data, lvl, Zone5Puzzles.mistake(data, "PZ-CHAP-01", lvl))
			check(not r["ok"] and r["rule"] == "wrong_ring", "%s %s: reversed rings stay shut" % [prof, lvl]))


func test_chap03_slabs_follow_the_line() -> void:
	_profiles(func(prof: String) -> void:
		for lvl in LEVELS:
			var v := data.values("PZ-CHAP-03", lvl)
			var want := Zone5Puzzles.chap02_slab_order(data.values("PZ-CHAP-02", lvl))
			check(Array(v["answer"]) == want, "%s %s: the slabs = the glints along the line" % [prof, lvl])
			check(Zone5Puzzles.chap03_check(v, want)["ok"], "%s %s: the niche opens" % [prof, lvl])
			var r := Zone5Puzzles.chap03_check(v, Zone5Puzzles.mistake(data, "PZ-CHAP-03", lvl))
			check(not r["ok"] and r["rule"] == "wrong_slab", "%s %s: reversed slabs spring back" % [prof, lvl])
			check(r["params"].has("index") == (lvl == "easy"), "%s %s: only easy names the slab" % [prof, lvl]))


## slice-05-spec v0.4 6.8a: the stars of LL-2 are a layer over the painted hall painting — on the canvas, in its sky,
## off the painted moon and owl; the snapshot of the painting is the painting itself (with the layer).
func test_painting_stars_layer() -> void:
	check(ValueLayers.has_layer("cu_hall_painting"), "the hall painting has a value layer")
	check(str(data.snapshot("SNAP-HALL-PAINTING").get("asset", "")) == "cu_hall_painting", "the snapshot shows the painting")
	var pic := Rect2(Vector2.ZERO, Vector2(1600, 720))
	var canvas := Rect2(ValueLayers.HALL_CANVAS.position * pic.size, ValueLayers.HALL_CANVAS.size * pic.size)
	var moon := ValueLayers.painting_point(pic, [0.22, 0.14])
	_profiles(func(prof: String) -> void:
		var v := data.values("SNAP-HALL-PAINTING", "normal")
		var stars: Dictionary = v.get("star_pos", {})
		check(stars.size() == 7, "%s: 7 stars" % prof)
		for sid in stars:
			var p := ValueLayers.painting_point(pic, stars[sid])
			check(canvas.has_point(p) and p.y < canvas.position.y + canvas.size.y * 0.5, "%s %s on the canvas sky: %s" % [prof, sid, p])
			check(p.distance_to(moon) > 40.0, "%s %s off the moon" % [prof, sid])
		check(Array(v.get("eye", [])) == [0.61, 0.31], "%s: the eye is the painted one" % prof))


# ------------------------------------------------------------ the zone's flow (Zone5, slice_05.yaml)

## A state after Night 1 (slice_05.yaml debug test_starts z5_enter), before the morning.
func _z5(level: String) -> GameState:
	var st := new_state(level)
	var sp: Dictionary = data.raw["slice5"]["debug"]["test_starts"][0]
	for pz in sp["solved"]:
		st.solve(pz)
	for ev in sp["events"]:
		st.set_flag("ev." + ev)
	for g in sp["give"]:
		st.give(g)
	st.vp = str(sp["vp"])
	NpcLogic.refresh(st)
	return st


func test_the_hand_over_starts_the_morning() -> void:
	var st := _z5("normal")
	check(Zone5.available(data) and Zone5.pending_entry(st), "after Night 1 zone 5 is pending")
	check(not Zone4.pending_entry(st), "zone 4 is not pending any more")
	check(Zone5.panorama(st, "VP-GARD-1") == "pan_gard_n1_dusk", "before the morning — the dusk garden")
	var en := Zone5.enter(st)
	check(str(en["frame"]) == "scene_morning2" and Array(en["scene"]) == ["DLG-MORN-001"], "the morning frame")
	check(str(en["to"]) == "VP-KIT-1" and Array(en["lines"]).size() == 6 and str(en["sound"]) == "clock_strike_9",
		"the kitchen, the clock strikes nine, Martha's six lines")
	check(Zone5.pending_entry(st), "the frame not seen to its end → it plays again on load")
	Zone5.morning_seen(st)
	check(not Zone5.pending_entry(st) and Zone5.in_zone(st), "zone 5 entered once")
	check(Zone5.clock_hour(st) == 9, "the hall clock: nine")
	check(NpcLogic.where(st, "MARTHA") == "kitchen5", "Martha at the stove (%s)" % NpcLogic.where(st, "MARTHA"))
	check(Zone5.panorama(st, "VP-GARD-1") == "pan_gard_n1_day" and Zone5.panorama(st, "VP-MAZE-C") == "pan_maze_c_day",
		"the garden and the maze by day")
	check(Zone5.panorama(st, "VP-KIT-1") == str(data.viewpoint("VP-KIT-1")["panorama"]), "the rest — their own panoramas")


func test_the_garden_gate_and_the_garden_exits_by_day() -> void:
	var st := _z5("easy")
	var before := Interactions.exits_of(st, "VP-GARD-1").map(func(e: Dictionary) -> String: return str(e["to"]))
	check(before.has("VP-ALLEY-1") and not before.has("VP-WORK-0"), "zone 4: the garden leads to the drive (%s)" % str(before))
	Zone5.enter(st)
	var after := Interactions.exits_of(st, "VP-GARD-1").map(func(e: Dictionary) -> String: return str(e["to"]))
	check(after.has("VP-WORK-0") and not after.has("VP-ALLEY-1"), "zone 5: through the workshop yard (%s)" % str(after))
	var maze := Interactions.exits_of(st, "VP-MAZE-C").map(func(e: Dictionary) -> String: return str(e["to"]))
	check(not maze.has("VP-CHAP-1"), "the chapel door is shut")
	st.set_flag("gate.GT-P09")
	maze = Interactions.exits_of(st, "VP-MAZE-C").map(func(e: Dictionary) -> String: return str(e["to"]))
	check(maze.has("VP-CHAP-1"), "GT-P09 → into the chapel")


func test_the_gnomon_fork() -> void:
	# the spare from the bench: the statues stay a bonus no one waits for
	var st := _z5("normal")
	Zone5.enter(st)
	st.give("IT-GNOMON-SPARE")
	check(st.requirements_met(data.node("PZ-MAZE-03")), "the spare opens the sundial")
	check(Zone5.set_gnomon(st, "IT-GNOMON-SPARE") and st.has(Zone5.GNOMON_SET) and st.has(Zone5.STATUES_DONE),
		"the spare in the socket; Q-STATUES closes")
	check(not Zone5.set_gnomon(st, "IT-GNOMON"), "no second gnomon in the bag")
	st.solve("PZ-MAZE-03")
	Zone5.after_solved(st, "PZ-MAZE-03")
	check(not st.inventory.has("IT-GNOMON-SPARE"), "the spare stays in the socket")
	check(not Array(Zone5.end_unsolved(st)["puzzles"]).has("PZ-MAZE-02"), "the statues are not a bonus left at the end")
	# the statues after the spare was taken: the original and the tin (DOC-MAZE-BONUS)
	var st2 := _z5("hard")
	Zone5.enter(st2)
	st2.give("IT-GNOMON-SPARE")
	st2.set_flag("taken.IT-GNOMON-SPARE")
	st2.solve("PZ-MAZE-02")
	var up := Zone5.update(st2)
	check(Array(up["lines"]) == ["DLG-MAZE-103"] and st2.documents.has("DOC-MAZE-BONUS"), "the column: the rod and the tin (%s)" % str(up))
	check(Zone5.set_gnomon(st2, "IT-GNOMON"), "the original goes in")
	st2.solve("PZ-MAZE-03")
	Zone5.after_solved(st2, "PZ-MAZE-03")
	check(st2.inventory.has("IT-GNOMON-SPARE") and not st2.inventory.has("IT-GNOMON"), "the unused spare comes back to the bag")
	# the statues first: DLG-MAZE-101, the spare stays on the bench
	var st3 := _z5("easy")
	Zone5.enter(st3)
	st3.solve("PZ-MAZE-02")
	check(Array(Zone5.update(st3)["lines"]) == ["DLG-MAZE-101"], "the column opens: the rod")


func test_ida_in_the_maze_after_the_chapel() -> void:
	var st := _z5("normal")
	Zone5.enter(st)
	check(not Zone5.ida_ready(st, "VP-CHAP-1", "VP-MAZE-C"), "not before CHAP-03")
	st.solve("PZ-CHAP-03")
	check(not Zone5.ida_ready(st, "VP-GARD-1", "VP-MAZE-C"), "only on the way out of the chapel")
	check(Zone5.ida_ready(st, "VP-CHAP-1", "VP-MAZE-C"), "out of the chapel → Ida")
	var given := Zone5.ida_done(st)
	check(st.has("ev.EV-IDA-MAZE") and st.questions.has("Q-IDA-BROOCH") and given.has("Q-IDA-BROOCH"), "EV-IDA-MAZE, Q-IDA-BROOCH")
	check(not Zone5.ida_ready(st, "VP-CHAP-1", "VP-MAZE-C"), "once")


func test_the_end_and_its_statistics() -> void:
	var st := _z5("easy")
	Zone5.enter(st)
	check(not Zone5.end_ready(st), "the end waits for Ida, WORK-03 and WORK-06")
	for pz in ["PZ-WORK-01", "PZ-WORK-02", "PZ-WORK-03", "PZ-WORK-06"]:
		st.solve(pz)
	st.solve("PZ-CHAP-03")
	Zone5.ida_done(st)
	check(Zone5.end_ready(st), "Ida + the workshop → the end")
	NpcLogic.refresh(st)
	check(NpcLogic.where(st, "MARTHA") == "hall_end5", "Martha in the hall at noon (%s)" % NpcLogic.where(st, "MARTHA"))
	var u := Zone5.end_unsolved(st)
	check(not u["all_done"] and Array(u["puzzles"]).has("PZ-CHAP-04") and Array(u["rooms"]).size() > 0,
		"bonuses left are listed by rooms on easy (%s)" % str(u))
	var lf := Zone5.lunch_frames(data)
	check(lf.size() == 1 and str(lf[0]["sound"]) == "clock_strike_12", "the lunch frame: the clock strikes twelve")
	for ln in lf[0]["lines"]:
		check(data.has_line(str(ln)), "the lunch line %s exists" % ln)
	check(not Array(NpcLogic.dialog(data, "END5").get("intro", [])).has(lf[0]["lines"][0]), "the lunch is not in Martha's call")
	Zone5.finish_zone(st)
	check(st.has("ev.EV-ZONE5-END") and Zone5.clock_hour(st) == 12, "the end event; the clock strikes twelve")
	var s := Zone5.end_stats(st)
	check(int(s["puzzles"]) == 5 and int(s["puzzles_total"]) == 10, "stats: 5 of 10 (%s)" % str(s))
	Zone5.cancel_end(st)
	check(not st.has("ev.EV-ZONE5-END") and not st.is_solved("EV-ZONE5-END"), "«Остаться» takes the end back")
	var h := _z5("hard")
	check(not bool(data.raw["slice5"]["end"]["confirm_if_unsolved"]["list_unsolved"]["hard"]), "hard: no list of rooms")
	Zone5.enter(h)
	check(Array(Zone5.end_unsolved(h)["rooms"]).is_empty(), "hard: the card names no rooms")


func test_zone5_hints_queue() -> void:
	for lvl in GameData.LEVELS:
		var st := _z5(lvl)
		Zone5.enter(st)
		var fr := Hints.front(st)
		check(not fr.is_empty() and str(fr[0]) == "PZ-WORK-01", "%s: the morning — the workshop door first (%s)" % [lvl, str(fr)])
		for id in fr:
			check(int(data.node(str(id)).get("zone", 0)) == 5, "%s: only zone 5 in the queue (%s)" % [lvl, str(id)])
		# the sundial without a gnomon: the nearer branch of the fork
		st.vp = "VP-MAZE-C"
		check(Hints.missing_line_z5(st, "PZ-MAZE-03") == "HINT-NAV-GNOMON-P-STATUES", "%s: in the maze — the statues" % lvl)
		st.set_flag("gate.GT-P10")
		st.vp = "VP-WORK-1"
		check(Hints.missing_line_z5(st, "PZ-MAZE-03") == "HINT-NAV-GNOMON-P-BENCH", "%s: in the workshop — the bench" % lvl)
		for pz in ["PZ-WORK-01", "PZ-WORK-02", "PZ-WORK-03", "PZ-WORK-06", "PZ-MAZE-03", "PZ-CHAP-01", "PZ-CHAP-02", "PZ-CHAP-03"]:
			st.solve(pz)
		check(str(Hints.front(st)[0]) == Zone5.IDA, "%s: then back through the maze — Ida" % lvl)
		Zone5.ida_done(st)
		check(str(Hints.front(st)[0]) == Zone5.END, "%s: then Martha (%s)" % [lvl, str(Hints.front(st))])
	for line in ["HINT-NAV-GNOMON-P-STATUES", "HINT-NAV-GNOMON-P-BENCH", "HINT-NAV-END5-M-HOUSE"]:
		check(data.has_line(line), "the hint line %s exists" % line)


func test_puzzle_screens_take_the_answers() -> void:
	# every zone-5 node names a screen the explore screen can open (Zone5PuzzleScreen modes)
	for pz in ["PZ-WORK-01", "PZ-WORK-02", "PZ-WORK-03", "PZ-WORK-06", "PZ-MAZE-02", "PZ-MAZE-03", "PZ-CHAP-01",
			"PZ-CHAP-02", "PZ-CHAP-03", "PZ-CHAP-04"]:
		var scr := str(data.node(pz).get("screen", ""))
		var s := Zone5PuzzleScreen.new()
		check(s.has_method("_side_" + scr) and s.has_method("_draw_" + scr), "%s: the screen %s is built" % [pz, scr])
		s.free()
