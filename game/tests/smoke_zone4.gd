extends SceneTree
## Zone 4 smoke run (slice-04-spec v0.4, decision 55): the real screens of the evening after supper, to Night 1,
## on every level. From a save made after «Конец зоны 3» (slice_04.yaml debug test_starts z4_enter): «Продолжить» →
## the supper scene → the dining room (the clock strikes eight) → the oil can (pantry) and the poker → the doctor:
## «Осадок» (П23, his room) → CONS-01 (the orangery door) → CONS-02 (the notes) → the forks by level
## (normal: CONS-03 + DOC-01; easy: GAL-02 + DOC-02, the «JULIAN.evening heard» variant of the board; hard: all four,
## the cuckoo weight weighed on the doctor's scales) → MAZE-01 (the garden gate, the plan → the centre) → CASE-02 (the
## report) → Martha in the hall «Пора спать» → (confirm card) → Night 1 → the morning of zone 5 (smoke_zone5 goes on).
## Every puzzle screen with one typical mistake and its reaction, then solved.
##   headless:     godot --headless --path game -s res://tests/smoke_zone4.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone4.gd -- --shots=/abs/dir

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
	root.get_texture().get_image().save_png("%s/z4_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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


func _answer(pz: String) -> Variant:
	return Zone4Puzzles.solution(_g.data, pz, _lvl, Zone4.owned_fn(_g.state))


## One typical mistake per screen (spec 6.x «Ошибка»): Zone4Puzzles.mistake.
func _mistake(scr: Node, pz: String) -> void:
	scr.set_answer(Zone4Puzzles.mistake(_g.data, pz, _lvl, Zone4.owned_fn(_g.state)))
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
	var errs := int(_g.state.stats_for(pz)["errors"])
	_errs_before = errs
	_mistake(scr, pz)
	await _frames(3)
	_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
	await _shot(pz + "_mistake")
	for i in 300:                               # the mechanism pauses after a wrong check (3 → 6 → 10 s)
		if not scr.locked():
			break
		await create_timer(0.05).timeout
	scr.set_answer(_answer(pz))
	if not scr._done:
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
	# the last talk can end the zone: the explore screen is gone then (EndScreen4)
	_expect(not is_instance_valid(ex) or ex.dialog == null, "the talk with %s is over" % npc)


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


func _scales(ex: Node, mass: int) -> void:
	await _close_all(ex)
	await _tap_hs(ex, "HS-DOC-SCALES")
	var scr: Node = null
	for c in ex._overlays.get_children():
		if "pz" in c and c.pz == "ACT-DOC-SCALES":
			scr = c
	_expect(scr != null, "the doctor's scales open")
	if scr:
		await _shot("scales")
		scr.take(mass)
		_expect(Zone4.held_weight(_g.state) == mass, "a weight of %d in hand" % mass)
		scr.close()
		await _frames(3)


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
		await _zone4(lvl)
	_g.delete_save()
	print("SMOKE ZONE 4: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone4(lvl: String) -> void:
	var sp: Dictionary = (_g.data.raw["slice4"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	if lvl == "easy":
		_g.state.set_flag("line.DLG-JULT-021")        # the board variant with jul_said (spec 6.8 v0.4)
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 3» screen of an earlier build
	_g.autosave()
	main._continue()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Продолжить» goes on into zone 4")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-DIN-1" and _g.state.has("ev.EV-AFTER-SUPPER"), "after the supper: the dining room (%s)" % _g.state.vp)
	_expect(_g.state.has("line.DLG-SUPPER-001") and _g.state.active_goals().has("G-13"), "the supper was played; G-13")
	_expect(not _g.state.slice_ended, "the game goes on")
	await _shot("after_supper")
	# the oil can (the pantry is open) and the poker
	await _move(ex, "VP-KIT-1")
	await _tap_hs(ex, "HS-KIT-PANTRY")
	await _take_pickup(ex, "oil_can")
	_expect(_g.state.inventory.has("IT-OIL-CAN"), "the oil can in the bag")
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-LIV-1")
	if not _g.state.inventory.has("IT-POKER"):
		await _tap_hs(ex, "HS-LIV-POKER")
		await _take_pickup(ex, "poker")
	_expect(_g.state.inventory.has("IT-POKER"), "the poker in the bag")
	# П23: the doctor by the fire
	_expect(NpcLogic.where(_g.state, "DOCTOR") == "cord_liv", "the doctor in the drawing room")
	await _talk(ex, "DOCTOR", "CORD.sediment")
	_expect(_g.state.gate_open("GT-P23") and _g.state.clues.has("CL-DOC-SLEEP"), "П23: the doctor's room, «спал с десяти»")
	# CONS-01 → the orangery
	await _solve_cu(ex, "HS-LIV-ORANGERY", "PZ-CONS-01")
	_expect(_g.state.gate_open("GT-P11") and _g.state.vp == "VP-CONS-1", "the orangery door gives (%s)" % _g.state.vp)
	_expect(not _g.state.inventory.has("IT-OIL-CAN") and not _g.state.inventory.has("IT-POKER"), "the oil can and the poker stay at the door")
	await _shot("orangery")
	await _solve_at(ex, "HS-CONS-PALM", "PZ-CONS-02", Callable())
	_expect(_g.state.clues.has("CL-CONS-MEETING"), "CL-CONS-MEETING")
	if lvl != "easy":
		await _tap_hs(ex, "HS-CONS-PIPES")
		await _close_all(ex)
		await _solve_at(ex, "HS-CONS-PIPES", "PZ-CONS-03", Callable())
		_expect(_g.state.clues.has("CL-MAZE-LEGEND"), "CONS-03: the legend of the garden signs")
	# the doctor's room
	await _move(ex, "VP-LIV-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-GAL-1")
	if shots_dir != "":                              # the doctor's door with its mark (QA zone 4 r1 N6)
		ex.pano.yaw = 46.6
		ex.pano.pitch = -5.5
		await _shot("gal_docdoor")
	await _tap_hs(ex, "HS-GAL-DOCDOOR")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-DOC-1", "the doctor's door leads into his room (%s)" % _g.state.vp)
	await _shot("doctor_room")
	await _tap_hs(ex, "HS-DOC-DESK")                 # the journal: the bag in the hall till 22:15
	await _close_all(ex)
	_expect(_g.state.clues.has("CL-BAG-HALL") and _g.state.documents.has("DOC-CORD-JOURNAL"), "the journal; CL-BAG-HALL")
	if lvl != "easy":
		await _solve_at(ex, "HS-DOC-DESK", "PZ-DOC-01", Callable())
	if lvl != "normal":
		await _solve_at(ex, "HS-DOC-KIT", "PZ-DOC-02", Callable())
	_expect(_g.state.clues.has("CL-DROPS-SHORT"), "clue 3: the drops are short")
	if lvl != "normal":
		# GAL-02: hard — take a cuckoo weight off and weigh it on the doctor's scales first
		if lvl == "hard":
			await _move(ex, "VP-GAL-1")
			await _tap_hs(ex, "HS-GAL-CUCKOO")
			await _take_pickup(ex, "cuckoo_weight")
			_expect(_g.state.inventory.has("IT-CUCKOO-WEIGHT"), "hard: the cuckoo weight in the bag")
			await _move(ex, "VP-DOC-1")
		var cw := int(_g.data.values("PZ-GAL-02", lvl)["cuckoo_weight"])
		await _scales(ex, cw)
		await _move(ex, "VP-GAL-1")
		await _solve_cu(ex, "HS-GAL-CUCKOO", "PZ-GAL-02")
		_expect(_g.state.clues.has("CL-MAZE-LEGEND") and not _g.state.inventory.has("IT-DOC-WEIGHT"), "GAL-02: the legend; the weight hangs")
	# MAZE-01: the garden gate → the plan → the centre
	await _move(ex, "VP-ALLEY-1")
	await _tap_hs(ex, "HS-ALLEY-GARDENGATE")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-GARD-1", "the garden gate leads to the maze (%s)" % _g.state.vp)
	await _shot("garden")
	await _solve_cu(ex, "HS-GARD-PLAN", "PZ-MAZE-01")
	_expect(_g.state.vp == "VP-MAZE-C" and _g.state.gate_open("GT-MAZE"), "the centre of the maze (%s)" % _g.state.vp)
	await _tap_hs(ex, "HS-MAZE-DIAL")
	_expect(_g.state.questions.has("Q-GNOMON"), "Q-GNOMON")
	await _close_all(ex)
	# CASE-02 from «Дело»
	await _move(ex, "VP-GARD-1")
	await _move(ex, "VP-ALLEY-1")
	await _move(ex, "VP-HALL-1")
	_expect(_g.state.requirements_met(_g.data.node("PZ-CASE-02")), "the board can be played")
	await _solve(ex, "PZ-CASE-02")
	_expect(_g.state.clues.has("CL-CASE02"), "CL-CASE02 «Оба лгут, но не о том»")
	# Martha in the hall: «Пора спать» → Night 1 → the morning of day two (decision 55: no «Конец зоны 4» screen)
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-HALL-1")
	_expect(NpcLogic.where(_g.state, "MARTHA") == "hall_end4", "Martha in the hall («Пора спать»)")
	_expect(NpcLogic.where(_g.state, "DOCTOR") == "", "the doctor went to his room")
	await _talk(ex, "MARTHA", "")
	if lvl != "hard":
		_expect(main._screen == ex and ex.has_overlay(), "%s: the confirm card (a fork branch left)" % lvl)
		await _shot("end4_confirm")
		ex.finish_zone4()
	for i in 200:
		if _g.state.has("ev.EV-ZONE5-ENTER") and not ex._busy and ex.scene == null:
			break
		var sc: Node = ex.scene if is_instance_valid(ex) else null
		if sc != null and is_instance_valid(sc):
			sc.skip()
		await create_timer(0.05).timeout
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(main._screen == ex and _g.state.vp == "VP-KIT-1" and _g.state.has("ev.EV-ZONE5-ENTER"),
		"Night 1 → zone 5, the kitchen in the morning (%s)" % _g.state.vp)
	_expect(_g.state.has("line.DLG-MORN-001") and not _g.state.slice_ended, "the morning frame; the game goes on")
	await _shot("morning2")
	var stats := Zone4.end_stats(_g.state)
	var want: int = {"normal": 6, "easy": 6, "hard": 8}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 8, "puzzles %s (want %d)" % [str(stats), want])
	_expect(_g.state.has("line.DLG-NIGHT1-001") or _g.state.is_solved("EV-NIGHT1"), "Night 1")
	_expect(_g.load_game() and _g.state.has("ev.EV-ZONE4-END") and _g.state.has("ev.EV-ZONE5-ENTER") and not _g.state.slice_ended,
		"the save after the hand-over")
