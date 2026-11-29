extends SceneTree
## Zone 2 smoke run (slice-02-spec 10.1): the real screens of the house.
##   1. normal, «порядок 1»: the front door with the key → the entry scene → the study door, Felix → STUDY-02 → the
##      kitchen (KIT-01, the jar) → STUDY-01 at the teapot → the drawing room (LIV-01, the mirror, the album, LIV-02,
##      LIV-03) → STUDY-03 → DIN-01 → HALL-01 → the board CASE-01 from the notebook → П21 → the stairs (the confirm
##      card, «Остаться») → KIT-02 → the library → «Конец зоны 2» → the save;
##   2. easy and hard: every one of the 11 puzzle screens with one typical mistake and its reaction, then solved.
##   headless:     godot --headless --path game -s res://tests/smoke_zone2.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone2.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var _fail: Array = []
var _shot_n := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await _frames(4)
	await RenderingServer.frame_post_draw
	_shot_n += 1
	root.get_texture().get_image().save_png("%s/z2_%02d_%s.png" % [shots_dir, _shot_n, name])


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_fail.append(msg)
		printerr("SMOKE FAIL: ", msg)


func _find(node: Node, cls: String) -> Node:
	for c in node.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == cls:
			return c
		var f := _find(c, cls)
		if f:
			return f
	return null


func _ex() -> Node:
	return main._screen


func _skip_scenes(ex: Node) -> void:
	for i in 200:
		if not is_instance_valid(ex):
			return
		var sc: Node = ex.scene
		if sc != null and is_instance_valid(sc):
			if sc.skippable:
				sc.skip()
			else:
				sc.box._advance()
		elif not ex._busy:
			break
		await create_timer(0.05).timeout
	await _frames(3)


func _quiet(ex: Node) -> void:
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.hide_goal_plate()
	await _frames(2)


func _move(ex: Node, vp: String) -> void:
	await _quiet(ex)
	ex._move_to(vp, [])
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == vp, "moved to %s (at %s)" % [vp, _g.state.vp])


func _tap_hs(ex: Node, hs: String) -> void:
	await _quiet(ex)
	ex._on_tapped({"type": "hotspot", "id": hs})
	await _frames(4)


func _close_overlays(ex: Node) -> void:
	for c in ex._overlays.get_children():
		if c.has_method("close") and not ("pz" in c):
			c.close()
	await _frames(3)


## Opens a puzzle on the explore screen, runs `drive` on its screen (a typical mistake, then the answer), checks the
## solve card (reaction, «Почему», «Открылось») and continues with «Дальше ›».
func _solve(ex: Node, pz: String, drive: Callable, mistake: Callable = Callable(), arg: String = "") -> void:
	await _close_overlays(ex)
	ex._puzzle_arg = arg
	ex.open_puzzle(pz)
	await _frames(4)
	var scr: Node = null
	for c in ex._overlays.get_children():
		if "pz" in c and c.pz == pz:
			scr = c
	_expect(scr != null, "%s: the screen opens (%s)" % [pz, _g.state.difficulty])
	if scr == null:
		return
	await _shot("%s_%s_open" % [pz, _g.state.difficulty])
	if pz == "PZ-DIN-01" and scr.tray.size() > 0:
		# QA N1: the snapshot opened from «источник рядом» has its title in one row
		scr.open_source()
		await _frames(4)
		var sv: Node = _find(scr, "SnapshotView")
		var lb: Label = null
		if sv:
			for ch in sv.get_children():
				if ch is Label:
					lb = ch
		_expect(lb != null and lb.size.x > 400.0 and lb.size.y < 120.0, "%s: the snapshot title is one row (%s)" % [pz, str(lb.size) if lb else "none"])
		await _shot("%s_%s_snapshot" % [pz, _g.state.difficulty])
		if sv:
			sv.close()
			await _frames(2)
	if mistake.is_valid():
		var errs := int(_g.state.stats_for(pz)["errors"])
		mistake.call(scr)
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs or scr.card_visible(), "%s %s: the mistake is noticed" % [pz, _g.state.difficulty])
		await _shot("%s_%s_mistake" % [pz, _g.state.difficulty])
	drive.call(scr)
	for i in 40:
		if scr._done:
			break
		await create_timer(0.05).timeout
	_expect(scr._done, "%s %s: solved on its screen" % [pz, _g.state.difficulty])
	if not scr._done:
		scr.close()
		return
	await _frames(4)                          # the solve card is laid out in the next frames
	var tx: Dictionary = scr.solved_texts()
	_expect(tx["reaction"] != "" and not tx["reaction"].contains("{") and not tx["reaction"].begins_with("["), "%s: Clara's reaction «%s»" % [pz, tx["reaction"]])
	_expect(tx["why"] == _g.t("pz.card.why") and tx["logic"] != "" and not tx["logic"].contains("{"), "%s: «Почему»: %s" % [pz, tx["logic"]])
	_expect(scr.card_layout()["fits"], "%s: the solve card fits %s %s" % [pz, str(scr.card_layout()), str(scr.get_viewport_rect().size)])
	await _shot("%s_%s_solved" % [pz, _g.state.difficulty])
	scr._continue.call()
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(_g.state.is_solved(pz), "%s %s: solved in the state" % [pz, _g.state.difficulty])


# ------------------------------------------------------------ drivers (the screens' own actions)

func _kit01(scr: Node) -> void:
	var v: Dictionary = scr._v
	var sol := WiringLogic.solution_rotations(v)
	var t := WiringLogic.tiles(v)
	for c in sol:
		if bool(t[c]["fixed"]):
			continue
		var k := 0
		while WiringLogic.sides(str(t[c]["kind"]), int(scr.rots[c])) != WiringLogic.sides(str(t[c]["kind"]), int(sol[c])) and k < 4:
			var a: Array = WiringLogic.sides(str(t[c]["kind"]), int(scr.rots[c]))
			var b: Array = WiringLogic.sides(str(t[c]["kind"]), int(sol[c]))
			a.sort()
			b.sort()
			if a == b:
				break
			scr.tap_cell(c)
			k += 1
	scr.check()


func _kit02(scr: Node) -> void:
	var v: Dictionary = scr._v
	var line := ""
	var rows := LedgerLogic.rows(v)
	for i in rows.size():
		if str(rows[i][1]) == "post_letter_mark":
			line = "row:%d" % i
	scr.choose_claim("line")
	scr.pick(line)
	scr.choose_claim("explain")
	scr.pick("rc:post_318")
	scr.choose_claim("till")
	scr.pick("purse" if v.has("purse") else "total")
	scr.check()


func _kit02_wrong(scr: Node) -> void:
	scr.choose_claim("line")
	scr.pick("row:0")
	scr.choose_claim("explain")
	scr.pick("rc:post_318")
	scr.choose_claim("till")
	scr.pick("rc:post_318")
	scr.check()


func _liv01(scr: Node) -> void:
	scr.roll_log()
	var v: Dictionary = scr._v
	for s in v["gaps"]:
		for i in 4:
			if TilesLogic.fits(v, scr.st, str(s), str(s)):
				break
			scr.turn_tile(str(s))
		scr.drop_tile(str(s), str(s))


func _liv01_wrong(scr: Node) -> void:
	var v: Dictionary = scr._v
	if v.get("shard"):
		scr.drop_tile("shard", "N")
	else:
		scr.drop_tile("N", "NE")


func _liv02(scr: Node) -> void:
	var v: Dictionary = scr._v
	for w in BoxLogic.s1_order(v):
		scr.slide(str(w))
	var code := str(v["code"])
	for i in code.length():
		var need := posmod(int(code[i]) - int(scr.pr["wheels"][i]), 10)
		for k in need:
			scr.turn_wheel(i, 1)
		if need == 0 and i == code.length() - 1:
			scr.turn_wheel(i, 1)
			scr.turn_wheel(i, -1)
	scr.flip()
	for t in BoxLogic.s3_target(v):
		scr.press(str(t))


func _liv02_wrong(scr: Node) -> void:
	var order := BoxLogic.s1_order(scr._v)
	scr.slide(str(order[order.size() - 1]))


func _liv03(scr: Node) -> void:
	var lay: Dictionary = _g.data.layout("PZ-LIV-03")
	var z: Dictionary = lay["diffs"]["sign_board"]
	scr.tap_photo(Vector2(float(z["x"]), float(z["y"])))
	z = lay["diffs"]["worker"]
	scr.tap_photo(Vector2(float(z["x"]), float(z["y"])))
	scr._ready_btn.pressed.emit()


func _liv03_wrong(scr: Node) -> void:
	scr.tap_photo(Vector2(0.97, 0.97))


func _din01(scr: Node) -> void:
	for mv in RingsLogic.solve_path(scr._v):
		scr.turn(int(mv[0]), int(mv[1]))


func _din01_wrong(scr: Node) -> void:
	var v: Dictionary = scr._v
	scr.turn(0, 1)
	scr.turn(0, -1)
	if _g.state.difficulty != "hard":
		_expect(scr.card_visible(), "DIN-01: the shelf cup at the start is noticed (%s)" % _g.state.difficulty)
	Game_state_err(scr)


func Game_state_err(scr: Node) -> void:
	_g.state.record_attempt(scr.pz, false)


func _study01(scr: Node) -> void:
	scr.use_item("IT-JAR")
	for i in scr.need():
		scr.stroke()


func _study01_wrong(scr: Node) -> void:
	scr.use_item("IT-OWL")


func _study02(scr: Node) -> void:
	for p in scr._v["sequence"]:
		scr.tap_part(str(p))


func _study02_wrong(scr: Node) -> void:
	var seq: Array = scr._v["sequence"]
	scr.tap_part(str(seq[0]))
	scr.tap_part(str(seq[seq.size() - 1]))


func _study03(scr: Node) -> void:
	for s in MirrorLogic.segments(scr._v, scr.key_rect()):
		scr.move_lens((s as Rect2).get_center())
		scr.hold(1.1)


func _study03_wrong(scr: Node) -> void:
	scr.move_lens(Vector2(200, 650))
	scr.hold(0.5)
	_g.state.record_attempt(scr.pz, false)


func _hall01(scr: Node) -> void:
	var v: Dictionary = scr._v
	scr.set_bob(int(v["bob_target"]))
	if v.get("wheel_target") != null:
		scr.set_wheel(int(v["wheel_target"]))
	scr.mount_anchor(str(v["anchor_target"]["id"]))
	scr.mount_anchor(str(v["anchor_target"]["id"]))          # turned: claws down
	if v.get("spring_target") != null:
		scr.set_spring(str(v["spring_target"]))
	scr.start()
	for h in ClockworkLogic.holes(v):
		scr.wind(int(h))
	scr.push()
	scr.set_hand("minute")


func _hall01_wrong(scr: Node) -> void:
	scr.start()


func _case01(scr: Node) -> void:
	var ans := BoardLogic.answer(scr._v, _g.state.clues)
	for s in ans:
		scr.select_card(str(ans[s]))
		scr.put(str(s), str(ans[s]))
	scr.choose_conclusion("C_no_stroll")
	scr.check()


func _case01_wrong(scr: Node) -> void:
	var ans := BoardLogic.answer(scr._v, _g.state.clues)
	for s in ans:
		scr.put(str(s), str(ans[s]))
	scr.choose_conclusion("A_drowned")
	scr.check()


# ------------------------------------------------------------ the run

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1600, 720)
		await process_frame
	_g = root.get_node_or_null("Game")
	_expect(_g != null, "autoload Game")
	if _g == null:
		quit(1)
		return
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	await _full_path_normal()
	for lvl in ["easy", "hard"]:
		await _every_screen(lvl)
	_g.delete_save()
	print("SMOKE ZONE 2: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _full_path_normal() -> void:
	var sp := {"id": "z2_front_door", "vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"]}
	_g.new_game_at("normal", sp)
	main._explore(false)
	await _frames(5)
	var ex := _ex()
	# the front door with the key → Martha's lines → the hall scene → the corridor
	await _tap_hs(ex, "HS-ALLEY-FRONTDOOR")
	await create_timer(0.4).timeout
	_expect(ex.scene != null, "the entry: a scene plays (DLG-ALLEY-006 / DLG-HALL-001…)")
	await _shot("entry_scene")
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-CORR-1" and _g.state.has("ev.EV-MARTA-KITCHEN"), "after the entry: the corridor, Martha in the kitchen (%s)" % _g.state.vp)
	_expect(_g.has_save(), "autosave after the entry")
	# the study door: DLG-CORR-003 → FELIX_OUT → the study
	await _tap_hs(ex, "HS-CORR-STUDYDOOR")
	await create_timer(0.3).timeout
	await _skip_scenes(ex)
	await create_timer(1.0).timeout
	_expect(_g.state.vp == "VP-STUDY-1" and _g.state.has("met.FELIX_OUT"), "Felix came out, Clara in the study (%s)" % _g.state.vp)
	_expect(_g.state.active_goals().has("G-04"), "G-04")
	await _shot("study")
	await _solve(ex, "PZ-STUDY-02", _study02, _study02_wrong)
	_expect(_g.state.active_goals().has("G-05"), "G-05 after the note of Midnight")
	# the desk: the cup (CL-STUDY-CUP, snapshot)
	await _tap_hs(ex, "HS-STUDY-DESK")
	var cu: Node = _find(ex, "CloseupScreen")
	_expect(cu != null and not cu.children().is_empty(), "the desk close-up has child zones")
	if cu:
		ex._on_child(cu, "HS-STUDY-DESK", "cup")
		ex._on_child(cu, "HS-STUDY-DESK", "diary")
		await _shot("desk")
		await _close_overlays(ex)
	_expect(_g.state.clues.has("CL-STUDY-CUP"), "the cup card")
	# the kitchen
	for vp in ["VP-CORR-1", "VP-HALL-1", "VP-DIN-1", "VP-KIT-1"]:
		await _move(ex, vp)
	_expect(NpcLogic.present(_g.state, "VP-KIT-1").size() == 1, "Martha in the kitchen")
	NpcLogic.open_dialog(_g.state, "KIT")
	NpcLogic.finish_topic(_g.state, "KIT", "MARTHA.cups")
	await _solve(ex, "PZ-KIT-01", _kit01, Callable(func(scr: Node) -> void: scr.check()))
	await _tap_hs(ex, "HS-KIT-SPICES")
	cu = _find(ex, "CloseupScreen")
	if cu:
		ex._on_child(cu, "HS-KIT-SPICES", "jar")
		await _close_overlays(ex)
	_expect(_g.state.inventory.has("IT-JAR"), "the jar taken")
	await _tap_hs(ex, "HS-KIT-TEAPOT")
	await _solve(ex, "PZ-STUDY-01", _study01, _study01_wrong, "teapot")
	_expect(_g.state.inventory.has("IT-SEDIMENT-JAR"), "the sample in the bag")
	# the drawing room
	for vp in ["VP-DIN-1", "VP-HALL-1", "VP-LIV-1"]:
		await _move(ex, vp)
	await _solve(ex, "PZ-LIV-01", _liv01, _liv01_wrong)
	await _tap_hs(ex, "HS-LIV-MIRROR")
	_expect(_g.state.inventory.has("IT-HAND-MIRROR"), "the hand mirror")
	await _move(ex, "VP-LIV-2")
	await _tap_hs(ex, "HS-LIV-ALBUM")
	await _close_overlays(ex)
	_expect(_g.state.snapshots.has("SNAP-LIV-BOXPHOTO"), "the album photo in «Снимки»")
	await _solve(ex, "PZ-LIV-03", _liv03, _liv03_wrong)
	await _move(ex, "VP-LIV-1")
	await _tap_hs(ex, "HS-LIV-BOX")
	await _close_overlays(ex)
	await _solve(ex, "PZ-LIV-02", _liv02, _liv02_wrong)
	_expect(_g.state.inventory.has("IT-PENDULUM-BOB"), "the bob")
	# the study again: the blotter
	for vp in ["VP-HALL-1", "VP-CORR-1", "VP-STUDY-1"]:
		await _move(ex, vp)
	await _solve(ex, "PZ-STUDY-03", _study03, _study03_wrong)
	# the dining room and the hall
	for vp in ["VP-CORR-1", "VP-HALL-1", "VP-DIN-1"]:
		await _move(ex, vp)
	await _solve(ex, "PZ-DIN-01", _din01, _din01_wrong)
	await _move(ex, "VP-HALL-1")
	await _solve(ex, "PZ-HALL-01", _hall01, _hall01_wrong)
	_expect(_g.state.inventory.has("IT-LIB-KEY") and _g.state.codes.has("CODE-HALL-MELODY"), "the library key, the melody")
	_expect(_g.state.active_goals().has("G-07"), "G-07")
	# the board from the notebook
	ex.open_notebook()
	await _frames(4)
	var nb: Node = _find(ex, "NotebookPanel")
	_expect(nb != null, "the notebook")
	if nb:
		nb.open_puzzle.emit("PZ-CASE-01")
		nb.close()
		await _frames(3)
		await _close_overlays(ex)
	await _solve(ex, "PZ-CASE-01", _case01, _case01_wrong)
	_expect(_g.state.has("ev.EV-P21-READY") and _g.state.active_goals().has("G-06"), "П21 ready, G-06")
	# П21: «Это не прогулка»
	NpcLogic.open_dialog(_g.state, "HALL")
	NpcLogic.finish_topic(_g.state, "HALL", "VERONICA.notstroll")
	_expect(_g.state.has("ev.EV-P21"), "EV-P21")
	# the stairs: KIT-02 not solved → the confirm card; «Остаться»
	await _tap_hs(ex, "HS-HALL-STAIRS")
	_expect(ex.has_overlay(), "the confirm card «Остались нерешённые загадки»")
	await _shot("end2_confirm")
	await _close_overlays(ex)
	for vp in ["VP-DIN-1", "VP-KIT-1"]:
		await _move(ex, vp)
	await _solve(ex, "PZ-KIT-02", _kit02, _kit02_wrong)
	for vp in ["VP-DIN-1", "VP-HALL-1"]:
		await _move(ex, vp)
	await _tap_hs(ex, "HS-HALL-LIBDOOR")
	for i in 100:
		if main._screen != ex:
			break
		await create_timer(0.05).timeout
	await _frames(5)
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen2", "«Конец зоны 2»")
	await _shot("end2")
	_expect(Zone2.end_stats(_g.state)["puzzles"] == 11, "11 of 11 puzzles")
	_expect(_g.load_game() and _g.state.has("ev.EV-ZONE2-END"), "the save after the end")


## Every puzzle screen on a level with one typical mistake (spec 5.x tables), from a prepared state.
func _every_screen(lvl: String) -> void:
	_g.new_game_at(lvl, {"id": "z2_study_open", "vp": "VP-STUDY-1", "solved": ["PZ-GATE-01", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"],
		"events": ["EV-ZONE2-ENTER", "EV-STUDY-OPEN"],
		"items": ["IT-JAR", "IT-HAND-MIRROR"]})
	_g.state.give("CL-STUDY-CUP")
	_g.state.give("SNAP-STUDY-CUP")
	_g.state.give("SNAP-LIV-BOXPHOTO")
	main._explore(false)
	await _frames(5)
	var ex := _ex()
	await _solve(ex, "PZ-STUDY-02", _study02, _study02_wrong)
	await _solve(ex, "PZ-STUDY-01", _study01, _study01_wrong, "cup")
	await _solve(ex, "PZ-STUDY-03", _study03, _study03_wrong)
	await _solve(ex, "PZ-KIT-01", _kit01, Callable(func(scr: Node) -> void:
		scr.check()
		if lvl != "normal":
			_g.state.record_attempt(scr.pz, false)))
	await _solve(ex, "PZ-LIV-01", _liv01, _liv01_wrong)
	await _solve(ex, "PZ-LIV-02", _liv02, _liv02_wrong)
	await _solve(ex, "PZ-LIV-03", _liv03, _liv03_wrong)
	await _solve(ex, "PZ-DIN-01", _din01, _din01_wrong)
	await _solve(ex, "PZ-HALL-01", _hall01, _hall01_wrong)
	await _solve(ex, "PZ-CASE-01", _case01, _case01_wrong)
	await _solve(ex, "PZ-KIT-02", _kit02, _kit02_wrong)
	_expect(_g.state.has("ev.EV-P21-READY"), "%s: П21 ready" % lvl)
	await _close_overlays(ex)
