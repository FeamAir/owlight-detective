extends SceneTree
## Zone 5 smoke run (slice-05-spec v0.6, decision 55): the real screens of the morning of day two, to «Конец зоны 5»,
## on every level. From a save made after Night 1 (slice_05.yaml debug test_starts z5_enter): «Продолжить» → the
## morning frame → the kitchen (the clock strikes nine) → the poker again (the orangery door) → the garden gate → the
## workshop yard. The orders of spec 11.2 п. 1 by level:
##   normal — the workshop first, the spare gnomon from the bench → the sundial (the statues stay a bonus, no one waits
##            for them — no confirm card) → the chapel, the memorial plaque;
##   easy   — the workshop, then the statues give the gnomon (the spare stays on the bench) → the sundial → the chapel,
##            the memorial plaque too (no bonus left — no confirm card);
##   hard   — the maze first (the statues → the sundial → the chapel → Ida), the workshop after; the plaque left (the
##            confirm card).
## Then Ida in the maze centre (out of the chapel) → Martha in the hall at noon → (confirm card) → «Конец зоны 5».
## Every puzzle screen with one typical mistake and its reaction (where it has one), then solved.
##   headless:     godot --headless --path game -s res://tests/smoke_zone5.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone5.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var _fail: Array = []
var _shot_n := 0
var _lvl := ""
var _errs_before := 0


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
	root.get_texture().get_image().save_png("%s/z5_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_fail.append(msg)
		printerr("SMOKE FAIL: [%s] %s" % [_lvl, msg])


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
	await _close_all(ex)
	await _quiet(ex)
	ex._move_to(vp, [])
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == vp, "moved to %s (at %s)" % [vp, _g.state.vp])


func _tap_hs(ex: Node, hs: String) -> void:
	await _quiet(ex)
	ex._on_tapped({"type": "hotspot", "id": hs})
	await _frames(4)


func _close_all(ex: Node) -> void:
	for c in ex._overlays.get_children():
		if c.has_method("close") and not c.is_queued_for_deletion():
			c.close()
	await _frames(3)


## The touch zone opens the puzzle's screen (the wiring of hotspots.yaml), then the screen is driven.
func _solve_at(ex: Node, hs: String, pz: String, wrong: Callable) -> void:
	await _close_all(ex)
	await _tap_hs(ex, hs)
	var opened: Node = null
	for c in ex._overlays.get_children():
		if "pz" in c and c.pz == pz:
			opened = c
	_expect(opened != null, "%s opens %s" % [hs, pz])
	await _solve(ex, pz, wrong)       # on the screen the tap opened


## The map over the place (its sheet), a shot, closed again.
func _map_shot(ex: Node, name: String) -> void:
	await _close_all(ex)
	ex.open_map()
	await _frames(4)
	await _shot(name)
	await _close_all(ex)


func _answer(pz: String) -> Variant:
	return Zone5Puzzles.solution(_g.data, pz, _lvl)


## One typical mistake per screen (spec 6.x «Ошибка»): Zone5Puzzles.mistake; the statues and the window have none
## (no wrong state — 6.5, 6.8).
func _mistake(scr: Node, pz: String) -> void:
	var m: Variant = Zone5Puzzles.mistake(_g.data, pz, _lvl)
	if m == null:
		return
	scr.set_answer(m)
	if not scr._done and not scr.locked() and int(_g.state.stats_for(pz)["errors"]) == _errs_before:
		scr.check()


func _solve(ex: Node, pz: String, _w: Callable = Callable()) -> void:
	var scr: Node = null
	for c in ex._overlays.get_children():
		if "pz" in c and c.pz == pz:
			scr = c
	if scr == null:
		ex.open_puzzle(pz)
		await _frames(4)
		for c in ex._overlays.get_children():
			if "pz" in c and c.pz == pz:
				scr = c
	_expect(scr != null, "%s: the screen opens" % pz)
	if scr == null:
		return
	await _shot(pz + "_open")
	if pz == "PZ-MAZE-02":                      # QA zone 5 paint r1 Н-7: the guards' words readable in the right column
		var gw: Label = scr.side.find_child("GuardWords", true, false)
		_expect(gw != null and gw.text.contains(_g.t("doc.maze.guards")) and gw.get_theme_font_size("font_size") >= 42,
			"MAZE-02: the guards' words ≥ 4 mm in the column")
	var errs := int(_g.state.stats_for(pz)["errors"])
	_errs_before = errs
	_mistake(scr, pz)
	await _frames(3)
	if Zone5Puzzles.mistake(_g.data, pz, _lvl) != null:
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
	for i in 300:                               # the mechanism pauses after a wrong check (3 → 6 → 10 s)
		if not scr.locked():
			break
		await create_timer(0.05).timeout
	scr.set_answer(_answer(pz))
	if not scr._done:
		scr.check()
	if not scr._done and bool(scr.input.get("open", false)):
		# MAZE-03 (QA zone 5 r1 М-3): the open dial stays to be read, no card over it; «Дальше ›» brings the card
		await _frames(3)
		_expect(not scr.card_visible(), "%s: the open dial is not covered by the card" % pz)
		await _shot(pz + "_open_dial")
		scr.check()
	await _frames(3)
	_expect(scr._done, "%s: solved on its screen (%s)" % [pz, str(scr.input)])
	if not scr._done:
		scr.close()
		return
	await _reward_flow(scr)
	await _frames(4)
	var tx: Dictionary = scr.solved_texts()
	_expect(tx["reaction"] != "" and not tx["reaction"].contains("{") and not tx["reaction"].begins_with("["), "%s: Clara's reaction «%s»" % [pz, tx["reaction"]])
	_expect(tx["logic"] != "" and not tx["logic"].contains("{"), "%s: «Почему»: %s" % [pz, tx["logic"]])
	await _shot(pz + "_solved")
	scr._continue.call()
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(_g.state.is_solved(pz), "%s: solved in the state" % pz)
	if pz in ["PZ-CHAP-02", "PZ-MAZE-03"]:
		# QA zone 5 r1 Б-1, М-3, Н-4: the solved screen opens again in its solved state, to read (nothing to press)
		ex.open_puzzle(pz)
		await _frames(4)
		var rv: Node = null
		for c in ex._overlays.get_children():
			if "pz" in c and c.pz == pz and not c.is_queued_for_deletion():
				rv = c
		_expect(rv != null and rv._done and not _g.state.puzzle_progress.has(pz), "%s: opens again to read" % pz)
		if rv != null:
			if pz == "PZ-CHAP-02":
				var line: Array = _g.data.values(pz, _lvl).get("line", [])
				_expect(Array(rv.input["marked"]).size() >= line.size(), "%s: the marks of the whole line" % pz)
			else:
				_expect(bool(rv.input.get("open", false)), "%s: the dial open" % pz)
			await _shot(pz + "_review")
			rv.close()
			await _frames(3)


func _reward_flow(scr: Node) -> void:
	for i in 60:
		var rv: Node = scr.reward_view if is_instance_valid(scr.reward_view) else null
		if rv == null:
			break
		if i == 0:
			await _frames(3)
			await _shot(scr.pz + "_reward")
		if not is_instance_valid(rv) or rv.is_queued_for_deletion():
			continue
		if rv.waiting():
			rv.take_all()
		var read: Node = _find(rv, "ReadView")
		if read and not read.is_queued_for_deletion():
			await _frames(2)
			if i < 3:
				await _shot(scr.pz + "_read")
			if is_instance_valid(read):
				read.next()
		await create_timer(0.3).timeout
	await _frames(2)
	if scr.solved_texts()["reaction"] == "" and scr._action and scr._action.visible:
		scr._action.pressed.emit()
		await _frames(3)


## A talk through the real dialog: the intro, then the topic `tid` (if given), then the farewell.
func _talk(ex: Node, npc: String, tid: String) -> void:
	await _close_all(ex)
	await _quiet(ex)
	ex.talk_to(npc)
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null, "talk to %s opens" % npc)
	if dlg == null:
		return
	await _shot("talk_" + npc)
	var chose := tid == ""
	for guard in 200:
		if not is_instance_valid(dlg) or not dlg.is_inside_tree():
			break
		var box: Node = dlg.box()
		if box:
			box._advance()
		elif dlg.state == "menu":
			if not chose:
				_expect(dlg.menu_topics().has(tid), "%s: topic %s on the menu (%s)" % [npc, tid, str(dlg.menu_topics())])
				dlg.choose(tid)
				chose = true
			else:
				dlg.say_farewell()
		await create_timer(0.05).timeout
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	# the last talk can end the zone: the explore screen is gone then (EndScreen5)
	# zone 6 follows the lunch: Martha's hall talk (AFTN) may already be open — that is the next zone's talk
	_expect(not is_instance_valid(ex) or ex.dialog == null or _g.state.has("ev." + Zone6.ENTER), "the talk with %s is over" % npc)


func _take_pickup(ex: Node, what: String) -> void:
	await _frames(3)
	var rv: Node = _find(ex, "RewardView")
	_expect(rv != null, "%s: the pick-up card «Взять»" % what)
	if rv:
		await _shot("pickup_" + what)
		rv.take_all()
		await create_timer(1.2).timeout
		await _frames(2)


## A close-up whose button opens the puzzle (the orangery door, the cuckoo, the plan): the tap shows the close-up.
func _solve_cu(ex: Node, hs: String, pz: String) -> void:
	await _close_all(ex)
	await _tap_hs(ex, hs)
	var cu: Node = _find(ex, "CloseupScreen")
	_expect(cu != null and str(cu.puzzle) == pz, "%s: the close-up with «%s» (%s)" % [hs, pz, str(cu.puzzle) if cu else "none"])
	await _shot(hs + "_closeup")
	await _close_all(ex)
	await _solve(ex, pz)


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1600, 720)
		await process_frame
	_g = root.get_node_or_null("Game")
	_expect(_g != null, "autoload Game")
	if _g == null:
		quit(1)
		return
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	for lvl in ["normal", "easy", "hard"]:
		_lvl = lvl
		_g.delete_save()
		await _zone5(lvl)
	_g.delete_save()
	print("SMOKE ZONE 5: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _workshop(ex: Node) -> void:
	await _solve_cu(ex, "HS-WORK0-DOOR", "PZ-WORK-01")
	_expect(_g.state.gate_open("GT-P10") and _g.state.vp == "VP-WORK-1", "the workshop door opens (%s)" % _g.state.vp)
	await _shot("workshop")
	await _solve_cu(ex, "HS-WORK-CIPHER", "PZ-WORK-02")
	_expect(not _g.state.inventory.has("IT-CLOCK-KEY"), "the clock key stays on the shaft")
	await _solve_cu(ex, "HS-WORK-CIPHER", "PZ-WORK-03")
	_expect(_g.state.clues.has("CL-CABINET-CIPHER"), "CL-CABINET-CIPHER")
	await _solve_cu(ex, "HS-WORK-VICE", "PZ-WORK-06")
	_expect(_g.state.inventory.has("IT-VALVE-KEY") and not _g.state.inventory.has("IT-POKER"), "the boiler-room key; the poker stays in the vice")
	for hs in ["HS-WORK-AUTOMATON", "HS-WORK-CARDS", "HS-WORK-DRIVE", "HS-WORK-CABINET"]:
		await _tap_hs(ex, hs)
		await _close_all(ex)
	_expect(_g.state.clues.has("CL-GEARS-TAKEN") and _g.state.clues.has("CL-CARD-SLOT") and _g.state.has("seen.drawing_pen"),
		"the automaton, the card rack, the drawing pen")


## The bench: the spare gnomon (Ф-III-2) — taken, or left after the statues (DLG-WORK-041).
func _bench(ex: Node, take: bool) -> void:
	await _close_all(ex)
	await _tap_hs(ex, "HS-WORK-GNOMON")
	var cu: Node = _find(ex, "CloseupScreen")
	_expect(cu != null, "the bench close-up")
	if cu == null:
		return
	await _shot("bench")
	if take:
		ex._on_child(cu, "HS-WORK-GNOMON", "gnomon")
		await _take_pickup(ex, "gnomon_spare")
		_expect(_g.state.inventory.has("IT-GNOMON-SPARE"), "the spare gnomon in the bag")
	else:
		ex._on_child(cu, "HS-WORK-GNOMON", "gnomon_left")
		await _frames(3)
		_expect(_find(ex, "RewardView") == null and not _g.state.inventory.has("IT-GNOMON-SPARE"),
			"after the statues the spare stays on the bench")
	await _close_all(ex)


func _maze(ex: Node, statues: bool) -> void:
	_expect(_g.state.vp == "VP-MAZE-C", "the maze centre (%s)" % _g.state.vp)
	_expect(Zone5.panorama(_g.state, "VP-MAZE-C") == "pan_maze_c_day", "the maze by day")
	_expect(not _g.state.has("line.DLG-MAZE-001"), "by day no «Солнце уже село» (QA zone 5 paint r1 М-9: the centre was entered in zone 4)")
	await _shot("maze_day")
	if statues:
		await _solve_cu(ex, "HS-MAZE-STATUES", "PZ-MAZE-02")
		_expect(_g.state.has("seen.z5_stoppers_out") and _g.state.documents.has("DOC-MAZE-GUARDS"), "the stop pins out; the words by the column")
		_expect(_g.state.inventory.has("IT-GNOMON"), "the gnomon from the column")
	await _solve_cu(ex, "HS-MAZE-DIAL", "PZ-MAZE-03")
	_expect(_g.state.clues.has("CL-CHAPEL-CODE") and _g.state.has(Zone5.GNOMON_SET), "the sundial: the chapel code")
	_expect(_g.state.has(Zone5.STATUES_DONE), "Q-STATUES closes")
	await _map_shot(ex, "map_before_chapel")          # QA zone 5 r2 О-4: the closed chapel crossed out
	await _solve_cu(ex, "HS-MAZE-CHAPEL", "PZ-CHAP-01")
	_expect(_g.state.gate_open("GT-P09") and _g.state.vp == "VP-CHAP-1", "the chapel opens (%s)" % _g.state.vp)
	await _shot("chapel")
	await _map_shot(ex, "map_chapel_open")
	await _solve_cu(ex, "HS-CHAP-ALTAR", "PZ-CHAP-02")
	_expect(_g.state.clues.has("CL-SLAB-ORDER"), "CL-SLAB-ORDER")
	await _solve_cu(ex, "HS-CHAP-SLABS", "PZ-CHAP-03")
	_expect(_g.state.inventory.has("IT-WELD-SEAL") and _g.state.documents.has("DOC-PATH-004"), "the seal; the fourth feather's note")
	if _lvl != "hard":
		await _solve_cu(ex, "HS-CHAP-BOARD", "PZ-CHAP-04")
		_expect(_g.state.clues.has("CL-WELD-BROOCH"), "CL-WELD-BROOCH")
	# out of the chapel: Ida by the gap in the hedge
	await _move(ex, "VP-MAZE-C")
	for i in 100:
		if _g.state.has("ev.EV-IDA-MAZE") and ex.scene == null and not ex._busy:
			break
		await _skip_scenes(ex)
	_expect(_g.state.has("ev.EV-IDA-MAZE") and _g.state.questions.has("Q-IDA-BROOCH"), "Ida in the maze; Q-IDA-BROOCH")
	await _shot("after_ida")


func _zone5(lvl: String) -> void:
	var sp: Dictionary = (_g.data.raw["slice5"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 4» screen of an earlier build
	_g.autosave()
	main._continue()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Продолжить» goes on into zone 5")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-KIT-1" and _g.state.has("ev.EV-ZONE5-ENTER"), "the morning: the kitchen (%s)" % _g.state.vp)
	_expect(_g.state.has("line.DLG-MORN-001") and not _g.state.has(Zone5.MORNING_UNSEEN), "the morning frame was played")
	_expect(_g.state.active_goals().has("G-16") and _g.state.active_goals().has("G-17"), "G-16, G-17")
	_expect(Zone5.clock_hour(_g.state) == 9, "the clock: nine")
	await _shot("morning_kitchen")
	# the poker again (left at the orangery door after CONS-01)
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-LIV-1")
	var door_gives := false
	for st5 in _g.data.hotspot("HS-LIV-ORANGERY").get("action", {}).get("states", []):
		door_gives = door_gives or Array(st5.get("give", [])).has("IT-POKER")
	_expect(not door_gives, "the orangery door does not give the poker")
	_expect(not _g.state.inventory.has("IT-POKER") and PatchLayers.shown(_g.state, "poker_orangery"), "the poker lies by the door")
	await _tap_hs(ex, "HS-POKER-AGAIN")
	await _close_all(ex)
	_expect(_g.state.inventory.has("IT-POKER"), "the poker in the bag again (its own touch point by the door)")
	_expect(not Interactions.hotspot_active(_g.state, _g.data.hotspot("HS-POKER-AGAIN")) and not PatchLayers.shown(_g.state, "poker_orangery"), "the poker's point and picture are gone")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-ALLEY-1")
	await _tap_hs(ex, "HS-ALLEY-GARDENGATE")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-WORK-0", "the garden gate leads to the workshop yard (%s)" % _g.state.vp)
	await _shot("work_yard")
	match lvl:
		"normal":
			await _workshop(ex)
			await _bench(ex, true)
			await _move(ex, "VP-WORK-0")
			await _move(ex, "VP-GARD-1")
			_expect(Zone5.panorama(_g.state, "VP-GARD-1") == "pan_gard_n1_day", "the garden by day")
			await _move(ex, "VP-MAZE-C")
			await _maze(ex, false)
			_expect(_g.state.inventory.has("IT-GNOMON-SPARE") == false, "the spare went into the socket")
		"easy":
			await _workshop(ex)
			await _move(ex, "VP-WORK-0")
			await _move(ex, "VP-GARD-1")
			await _move(ex, "VP-MAZE-C")
			await _maze(ex, true)
		"hard":
			await _move(ex, "VP-GARD-1")
			await _move(ex, "VP-MAZE-C")
			await _maze(ex, true)
			await _move(ex, "VP-GARD-1")
			await _move(ex, "VP-WORK-0")
			await _workshop(ex)
			await _bench(ex, false)
	# back to the house: Martha in the hall at noon
	if _g.state.vp == "VP-WORK-1":
		await _move(ex, "VP-WORK-0")
	elif _g.state.vp == "VP-MAZE-C":
		await _move(ex, "VP-GARD-1")
		await _move(ex, "VP-WORK-0")
	await _move(ex, "VP-ALLEY-1")
	await _move(ex, "VP-HALL-1")
	_expect(Zone5.end_ready(_g.state), "the end is ready")
	_expect(NpcLogic.where(_g.state, "MARTHA") == "hall_end5", "Martha in the hall (lunch) — at %s" % NpcLogic.where(_g.state, "MARTHA"))
	await _talk(ex, "MARTHA", "")
	if lvl == "hard":
		_expect(main._screen == ex and ex.has_overlay(), "%s: the confirm card (a bonus left)" % lvl)
		await _shot("end5_confirm")
		ex.finish_zone5()
	for i in 300:
		if main._screen != ex:
			break
		var sc: Node = ex.scene if is_instance_valid(ex) else null
		if sc != null and is_instance_valid(sc):
			if i == 5:
				await _shot("lunch_frame")
			sc.box._advance()                  # the lunch frame: read every line (not skipped)
		await create_timer(0.05).timeout
	await _frames(5)
	var stats := Zone5.end_stats(_g.state)
	var want: int = {"normal": 9, "easy": 10, "hard": 9}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 10, "puzzles %s (want %d)" % [str(stats), want])
	_expect(_g.state.has("line.DLG-LUNCH-001") and _g.state.has("line.DLG-LUNCH-003"), "Martha's call; the lunch frame")
	if Zone6.available(_g.data):
		# decision 55: no «Конец зоны 5» screen — the afternoon of zone 6 begins in the hall (Martha's talk AFTN)
		for i in 60:
			if _g.state.vp == "VP-HALL-1" and _g.state.has("ev." + Zone6.ENTER) and is_instance_valid(ex) and ex.dialog != null:
				break
			await create_timer(0.05).timeout
		_expect(main._screen == ex and _g.state.has("ev.EV-ZONE5-END") and _g.state.has("ev." + Zone6.ENTER), "the lunch goes on into zone 6")
		_expect(_g.state.vp == "VP-HALL-1" and is_instance_valid(ex) and ex.dialog != null, "the hall: Martha's talk opens (%s)" % _g.state.vp)
		await _shot("zone6_hall")
		_expect(_g.load_game() and _g.state.has("ev." + Zone6.ENTER) and not _g.state.slice_ended, "the save in zone 6")
		return
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen5", "«Конец зоны 5»")
	await _shot("end5")
	_expect(_g.load_game() and _g.state.has("ev.EV-ZONE5-END") and _g.state.slice_ended, "the save after the end")
