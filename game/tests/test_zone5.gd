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
