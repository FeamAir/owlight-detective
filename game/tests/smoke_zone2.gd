extends SceneTree
## Zone 2 smoke run (slice-02-spec 10.1): the real screens of the house.
##   1. normal, «порядок 1»: the front door with the key → the entry scene → the study door, Felix → STUDY-02 → the
##      kitchen (KIT-01, the jar) → STUDY-01 at the teapot → the drawing room (LIV-01, the mirror, the album, LIV-02,
##      LIV-03) → STUDY-03 → DIN-01 → HALL-01 → the board CASE-01 from the notebook → П21 → the stairs (the confirm
##      into zone 3 (decision 55: no end screen) → KIT-02 → the library with the key → the save;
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
	if pz == "PZ-DIN-01" and _g.state.difficulty != "easy" and scr.attach_offered():
		# owner notes v3 16, 18: the picker scrolls above «Назад»; a second tap opens no second window
		scr.open_attach()
		var n1: int = scr.get_child_count()
		scr.open_attach()
		await _frames(4)
		_expect(scr.get_child_count() == n1, "DIN-01: one picker for two taps (%d → %d)" % [n1, scr.get_child_count()])
		await _shot("%s_%s_picker" % [pz, _g.state.difficulty])
		if is_instance_valid(scr._attach_panel):
			scr._attach_panel.queue_free()
		await _frames(2)
	_attach_sources(scr)
	await _frames(2)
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
	for i in 400:                             # a wrong check pauses the mechanism 3 → 6 → 10 s (v2.0-C.2)
		if scr._done:
			break
		await create_timer(0.05).timeout
	_expect(scr._done, "%s %s: solved on its screen" % [pz, _g.state.difficulty])
	if not scr._done:
		scr.close()
		return
	await _reward_flow(scr)
	if str(_g.data.node(pz).get("kind")) == "action":
		# STUDY-01 (v2.0 5.7): an action — no «Почему», no «Решено»; Clara's line, then «Дальше»
		_expect(scr.card_visible() and scr.solved_texts()["reaction"] == "", "%s: an action has no solve card" % pz)
		await _shot("%s_%s_solved" % [pz, _g.state.difficulty])
		scr._continue.call()
		await create_timer(0.6).timeout
		await _skip_scenes(ex)
		_expect(_g.state.is_solved(pz), "%s %s: done in the state" % [pz, _g.state.difficulty])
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


## v2.0-C.1: a thing of the world — the card «Взять» / «Оставить»; «Взять».
func _take_pickup(ex: Node, what: String) -> void:
	await _frames(3)
	var rv: Node = _find(ex, "RewardView")
	_expect(rv != null, "%s: the pick-up card «Взять»" % what)
	if rv:
		await _shot("pickup_" + what)
		rv.take_all()
		await create_timer(1.2).timeout
		await _frames(2)


## v2.0-C.4: on normal / hard the player puts the found source beside the puzzle («Приложить из блокнота»).
func _attach_sources(scr: Node) -> void:
	if not ("sources" in scr) or _g.state.difficulty == "easy":
		return
	for id in scr.sources:
		if scr.owns(str(id)):
			scr.attach(str(id))


## v2.0-C.1 / C.3: the reward on the velvet → «Взять»; the found text → «Дальше»; Clara's conclusion → «Дальше».
func _reward_flow(scr: Node) -> void:
	for i in 60:
		var rv: Node = scr.reward_view if is_instance_valid(scr.reward_view) else null
		if rv == null:
			break
		if i == 0:
			await _frames(3)
			await _shot("%s_%s_reward" % [scr.pz, _g.state.difficulty])
		if not is_instance_valid(rv) or rv.is_queued_for_deletion():
			continue
		if rv.waiting():
			rv.take_all()
		var read: Node = _find(rv, "ReadView")
		if read and not read.is_queued_for_deletion():
			await _frames(2)
			if i < 3:
				await _shot("%s_%s_read" % [scr.pz, _g.state.difficulty])
			if is_instance_valid(read):
				read.next()
		await create_timer(0.3).timeout
	await _frames(2)
	# Clara's conclusion after a read text (C.3): its own «Дальше» before the solve card
	if scr.solved_texts()["reaction"] == "" and str(_g.data.node(scr.pz).get("kind")) != "action" and scr._action and scr._action.visible:
		scr._action.pressed.emit()
		await _frames(3)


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
	if not scr.done_steps.has("till"):
		scr.choose_step("till")
		if LedgerLogic.till_typed(v):
			scr.type_sum(str(LedgerLogic.till_answer(v, _g.state.difficulty)))
		scr.check()
	scr.choose_step("line")
	scr.pick(line)
	if _g.state.difficulty == "easy":
		scr.check()
	scr.choose_step("explain")
	scr.pick("rc:post_318")
	if LedgerLogic.diff_typed(v, _g.state.difficulty):
		scr.picks["diff"] = str(v["answer"]["diff"])       # v2.0.1: «Разница: 50 крон»
	scr.choose_step("explain")
	scr.check()


func _kit02_wrong(scr: Node) -> void:
	var v: Dictionary = scr._v
	scr.choose_step("till")
	if LedgerLogic.till_typed(v):
		scr.type_sum(str(LedgerLogic.till_answer(v, _g.state.difficulty)))
	scr.check()
	scr.choose_step("line")
	scr.pick("row:0")
	scr.choose_step("explain")
	scr.pick("rc:post_318")
	if LedgerLogic.diff_typed(v, _g.state.difficulty):
		scr.picks["diff"] = "52"
	scr.check()
	if _g.state.difficulty == "easy":
		_g.state.record_attempt(scr.pz, false)


func _liv01(scr: Node) -> void:
	await _unlock(scr)
	scr.roll_log()
	if not Dictionary(scr.st["placed"]).is_empty():
		scr.do_reset()
	var v: Dictionary = scr._v
	for s in v["gaps"]:
		for i in 4:
			if TilesLogic.fits(v, scr.st, str(s), str(s)):
				break
			scr.turn_tile(str(s))
		scr.drop_tile(str(s), str(s))


func _liv01_wrong(scr: Node) -> void:
	var v: Dictionary = scr._v
	scr.roll_log()
	if not TilesLogic.check_each(v, _g.state.difficulty):
		# v2.0 5.3: normal / hard — checked when every gap is full: fill them shifted by one
		var gaps: Array = v["gaps"]
		for i in gaps.size():
			scr.drop_tile(str(gaps[(i + 1) % gaps.size()]), str(gaps[i]))
		return
	if v.get("shard"):
		scr.drop_tile("shard", "N")
	else:
		scr.drop_tile("N", "NE")


func _liv02(scr: Node) -> void:
	var v: Dictionary = scr._v
	await _unlock(scr)
	if scr.stage() == 1:
		if not Array(scr.pr["s1"]).is_empty():
			scr.do_reset()                   # «Сбросить»: the panels back
		for w in BoxLogic.s1_order(v):
			scr.slide(str(w), str(v["s1_dirs"][w]))
	_attach_sources(scr)
	var code := str(v["code"])
	for i in code.length():
		var need := posmod(int(code[i]) - int(scr.pr["wheels"][i]), 10)
		for k in need:
			scr.turn_wheel(i, 1)
	scr.try_code()
	_attach_sources(scr)
	scr.flip()
	scr.press_cells(BoxLogic.s3_target(v))


## A wrong check paused the mechanism (lock_delay_s): wait it out like a player.
func _unlock(scr: Node) -> void:
	for i in 240:
		if not scr.locked():
			return
		await create_timer(0.1).timeout


func _liv02_wrong(scr: Node) -> void:
	var order := BoxLogic.s1_order(scr._v)
	scr.slide(str(order[order.size() - 1]), "nowhere")
	if _g.state.difficulty != "easy":
		_g.state.record_attempt(scr.pz, false)      # normal / hard: no answer before the last panel (v2.0)


func _liv03(scr: Node) -> void:
	var lay: Dictionary = _g.data.layout("PZ-LIV-03")
	for i in 60:                                       # «Не торопиться»: wait the pause out
		if scr.clock >= float(scr.pr["paused_until"]):
			break
		await create_timer(0.1).timeout
	await _unlock(scr)
	for id in DifferencesLogic.diffs(scr._v):
		var rc: Array = scr.rects().get(id, [])
		if rc.size() == 4:
			scr.tap_photo(Vector2(float(rc[0]) + float(rc[2]) * 0.5, float(rc[1]) + float(rc[3]) * 0.5))
			continue
		var z: Dictionary = lay["diffs"].get(id, {})
		if not z.is_empty():
			scr.tap_photo(Vector2(float(z["x"]), float(z["y"])))
	if scr._ready_btn:
		scr._ready_btn.pressed.emit()


func _liv03_wrong(scr: Node) -> void:
	scr.tap_photo(Vector2(0.97, 0.97))


func _din01(scr: Node) -> void:
	await _unlock(scr)
	scr.reset()
	for mv in RingsLogic.solve_path(scr._v):
		scr.turn(int(mv[0]), int(mv[1]))
	scr.pull()


func _din01_wrong(scr: Node) -> void:
	scr.turn(0, 1)
	scr.pull()                               # v2.0 5.6: «Потянуть» checks; wrong → a pause


func Game_state_err(scr: Node) -> void:
	_g.state.record_attempt(scr.pz, false)


func _study01(scr: Node) -> void:
	scr.use_item("IT-JAR")
	scr.stroke()                             # v2.0 5.7: one swipe


func _study01_wrong(scr: Node) -> void:
	scr.use_item("IT-OWL")


func _study02(scr: Node) -> void:
	await _unlock(scr)
	if not scr.steps.is_empty():
		scr.do_reset()
	for p in scr._v["sequence"]:
		scr.tap_part(str(p))


func _study02_wrong(scr: Node) -> void:
	var seq: Array = scr._v["sequence"]
	scr.tap_part(str(seq[seq.size() - 2]))
	scr.tap_part("beak")
	if _g.state.difficulty == "easy":
		return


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
	await _unlock(scr)
	if ClockworkLogic.voice_strict(v):
		# hard (v2.0 5.10): «Подвес» → «Ход» → «Голос» in the order of the note's back
		scr.set_spring(str(v["spring_target"]))
		scr.set_bob(int(v["bob_target"]))
		scr.set_fork(str(v["fork_target"]))
		scr.start()
		await _frames(2)
		await _shot("PZ-HALL-01_hard_going")
		scr.set_wheel(str(v["wheel_target"]))
		scr.mount_anchor(str(v["anchor_target"]["id"]))
		scr.mount_anchor(str(v["anchor_target"]["id"]))
		scr.start()
		await _frames(2)
		await _shot("PZ-HALL-01_hard_voice")
		for a in v["voice_answer_hard"]:
			match str(a):
				"release_strike_stop": scr.release()
				"minute_to_12": scr.set_hand("minute")
				_: scr.wind(int(str(a).trim_prefix("wind_hole_")))
		return
	scr.set_bob(int(v["bob_target"]))
	if v.get("wheel_target") != null:
		scr.set_wheel(str(v["wheel_target"]))
	if v.get("fork_target") != null:
		scr.set_fork(str(v["fork_target"]))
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
	var v: Dictionary = scr._v
	for who in BoardLogic.versions(v):
		_g.state.set_flag("heard." + str(BoardLogic.vdef(v, who).get("topic", "")))
	scr.rebuild()
	var ans := BoardLogic.answer(v, _g.state)
	for who in BoardLogic.versions(v):
		var d := BoardLogic.vdef(v, who)
		if d.has("two_step"):
			var cm: Array = d["two_step"]["combine"]
			scr.combine_pick = [str(cm[0]), str(cm[1])]
			scr.do_combine()
		var o: Array = ans["objections"][who]
		scr.pick_phrase(str(who), str(o[0]))
		scr.pick_clue(str(o[1]) if str(o[1]) != "" else str(d["refute"][0]))
		scr.go()
	await _frames(3)
	await _shot("%s_%s_report" % [scr.pz, _g.state.difficulty])
	ans = BoardLogic.answer(v, _g.state)
	for k in ans["fills"]:
		scr.fill(str(k), str(ans["fills"][k]))
	if str(v.get("check")) == "whole_report":
		scr.go()
	else:
		for p in BoardLogic.paragraphs(v):
			scr.certify(str(p))


func _case01_wrong(scr: Node) -> void:
	var v: Dictionary = scr._v
	for who in BoardLogic.versions(v):
		_g.state.set_flag("heard." + str(BoardLogic.vdef(v, who).get("topic", "")))
	scr.rebuild()
	var who0 := str(BoardLogic.versions(v)[0])
	var d := BoardLogic.vdef(v, who0)
	var right := str(d["wrong"])
	var other := "a" if right != "a" else "c"
	scr.pick_phrase(who0, other)
	scr.pick_clue(str(_g.state.clues[0]))
	scr.go()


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
	# the desk: the cup (CL-STUDY-CUP, snapshot), the drawer with the sketch of Midnight (v2.0-D)
	await _tap_hs(ex, "HS-STUDY-DESK")
	var cu: Node = _find(ex, "CloseupScreen")
	_expect(cu != null and not cu.children().is_empty(), "the desk close-up has child zones")
	if cu:
		await _frames(3)
		await _shot("desk_first_look")
		ex._on_child(cu, "HS-STUDY-DESK", "cup")
		ex._on_child(cu, "HS-STUDY-DESK", "diary")
		ex._on_child(cu, "HS-STUDY-DESK", "sketch")
		await _shot("desk")
		await _close_overlays(ex)
	_expect(_g.state.clues.has("CL-STUDY-CUP"), "the cup card")
	_expect(_g.state.snapshots.has("SNAP-MIDNIGHT-SKETCH"), "the sketch found in the desk")
	await _solve(ex, "PZ-STUDY-02", _study02, _study02_wrong)
	_expect(_g.state.active_goals().has("G-05"), "G-05 after the note of Midnight")
	# the kitchen
	for vp in ["VP-CORR-1", "VP-HALL-1", "VP-DIN-1", "VP-KIT-1"]:
		await _move(ex, vp)
	_expect(NpcLogic.present(_g.state, "VP-KIT-1").size() == 1, "Martha in the kitchen")
	# QA pass 3 K4: the sheets on the wall open in the readable viewer
	await _tap_hs(ex, "HS-KIT-NOTICES")
	var nt: Node = _find(ex, "CloseupScreen")
	_expect(nt != null and nt.subviews().size() == 2, "the notices: two readable sheets")
	if nt:
		nt.open_subview("price_list")
		await _frames(4)
		_expect(_find(nt, "DocumentView") != null, "the price list opens as a document")
		await _shot("notices_pricelist")
		nt.open_subview("postal_fees")
		await _frames(4)
		await _shot("notices_postal")
	await _close_overlays(ex)
	NpcLogic.open_dialog(_g.state, "KIT")
	NpcLogic.finish_topic(_g.state, "KIT", "MARTHA.cups")
	await _solve(ex, "PZ-KIT-01", _kit01, Callable(func(scr: Node) -> void: scr.check()))
	await _tap_hs(ex, "HS-KIT-SPICES")
	cu = _find(ex, "CloseupScreen")
	if cu:
		await _frames(4)
		var jar_layer := false
		for ch in cu._things.get_children():
			jar_layer = jar_layer or ch is TextureRect
		_expect(jar_layer, "the jar stands on the shelf before it is taken (owner notes v3 3)")
		await _shot("spices_before_take")
		ex._on_child(cu, "HS-KIT-SPICES", "jar")
		await _take_pickup(ex, "jar")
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
	await _take_pickup(ex, "mirror")
	_expect(_g.state.inventory.has("IT-HAND-MIRROR"), "the hand mirror")
	await _tap_hs(ex, "HS-LIV-ALBUM")             # v2.1-B.5: the album is on VP-LIV-1 now
	var al: Node = _find(ex, "CloseupScreen")
	if al:
		await _frames(3)
		await _shot("album")
		_expect(not _g.state.snapshots.has("SNAP-LIV-BOXPHOTO"), "the album gives no photo by itself (QA pass 3 K5)")
		ex._on_child(al, "HS-LIV-ALBUM", "photo_box")
	await _close_overlays(ex)
	_expect(_g.state.snapshots.has("SNAP-LIV-BOXPHOTO"), "the album photo in «Снимки»")
	await _solve(ex, "PZ-LIV-03", _liv03, _liv03_wrong)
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
	# the case diary (designer 6): the bag, the chronicle, a clue card, chapter 1; the bag panel of the HUD
	ex.open_notebook()
	await _frames(4)
	var nb2: Node = _find(ex, "NotebookPanel")
	_expect(nb2 != null, "the notebook as a case diary")
	if nb2:
		for tab in ["case", "people", "clues", "chronicle", "materials", "bag"]:
			nb2._select(tab)
			await _frames(4)
			await _shot("notebook_" + tab)
		nb2.close()
		await _frames(2)
	ex._bag_btn.pressed.emit()
	await _frames(4)
	await _shot("bag_panel")
	await _close_overlays(ex)
	# П21: «Это не прогулка»
	NpcLogic.open_dialog(_g.state, "HALL")
	NpcLogic.finish_topic(_g.state, "HALL", "VERONICA.notstroll")
	_expect(_g.state.has("ev.EV-P21"), "EV-P21")
	# decision 55 (slice-03-spec 2.1): the stairs hand over to zone 3 — no confirm card, no «Конец зоны 2» screen;
	# the clock strikes six, Clara goes up to the gallery
	for c in ex._overlays.get_children():      # the solved case board stays open on its «Дальше ›» card
		if c.has_method("close"):
			c.close()
	await _frames(3)
	await _tap_hs(ex, "HS-HALL-STAIRS")
	await _confirm_zone3(ex)               # KIT-02 and LIV-03 are still open here
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(main._screen == ex and not ex.has_overlay(), "the stairs: no end screen after «Продолжить» %s" % [ex._overlays.get_children().map(func(c): return c.name)])
	_expect(_g.state.vp == "VP-GAL-1" and _g.state.has("ev.EV-ZONE2-END") and _g.state.has("ev.EV-ZONE3-ENTER"),
		"the stairs lead into zone 3 (%s)" % _g.state.vp)
	await _shot("zone3_gallery")
	# a zone-2 bonus can still be played in the evening
	for vp in ["VP-HALL-1", "VP-DIN-1", "VP-KIT-1"]:
		await _move(ex, vp)
	await _solve(ex, "PZ-KIT-02", _kit02, _kit02_wrong)
	for vp in ["VP-DIN-1", "VP-HALL-1"]:
		await _move(ex, vp)
	await _tap_hs(ex, "HS-HALL-LIBDOOR")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-LIB-1" and _g.state.gate_open("GT-P20") and not _g.state.inventory.has("IT-LIB-KEY"),
		"the library opens with the key (%s)" % _g.state.vp)
	_expect(Zone2.end_stats(_g.state)["puzzles"] == 10, "10 of 10 puzzles of zone 2 (STUDY-01 is an action)")
	_expect(_g.load_game() and _g.state.has("ev.EV-ZONE2-END") and _g.state.vp == "VP-LIB-1", "the save in zone 3")


## Every puzzle screen on a level with one typical mistake (spec 5.x tables), from a prepared state.
func _every_screen(lvl: String) -> void:
	_g.new_game_at(lvl, {"id": "z2_study_open", "vp": "VP-STUDY-1", "solved": ["PZ-GATE-01", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"],
		"events": ["EV-ZONE2-ENTER", "EV-STUDY-OPEN"],
		"items": ["IT-JAR", "IT-HAND-MIRROR"]})
	_g.state.give("CL-STUDY-CUP")
	_g.state.give("SNAP-STUDY-CUP")
	_g.state.give("SNAP-LIV-BOXPHOTO")
	_g.state.give("SNAP-MIDNIGHT-SKETCH")      # v2.0-D: found in the desk drawer
	_g.state.give("CL-DIARY-LAST")
	_g.state.give("CL-BED")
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


## Brief 97 п. 2: a zone-2 bonus left — the library door / the stairs show the confirm card; «Продолжить».
func _confirm_zone3(ex: Node) -> void:
	await _frames(4)
	var pressed := false
	for b: Node in ex.find_children("*", "Button", true, false):
		if (b as Button).text == _g.t("UI-END2-07") and (b as Button).is_visible_in_tree():
			(b as Button).pressed.emit()
			pressed = true
			break
	_expect(pressed, "a zone-2 bonus left: the confirm card with «Продолжить» (brief 97 п. 2)")
	await _frames(4)
