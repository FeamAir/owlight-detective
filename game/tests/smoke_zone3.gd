extends SceneTree
## Zone 3 smoke run (slice-03-spec v0.3, decision 55 step 2): the real screens of the evening, to the end, on every
## level. From the library door with both zone-2 branches done (slice_03.yaml debug test_starts z3_enter):
##   the library with the key (the clock strikes six) → LIB-04 → LIB-01 → LIB-02 → the gallery (GAL-01, Ida's door,
##   Julian) → LIB-03 (F2, Tarn's note) → the billiard room (BIL-01) → the study safe (STUDY-04, the IOU) → Julian:
##   «Расписка» (П22, the key) → his door → JUL-01 (the money, the debt book) → Julian: «Деньги» (the admission, the
##   supper bell) → easy / normal: the bonuses BIL-02, JUL-02 → Martha in the hall → (hard: the confirm card) →
##   the supper scene and zone 4 (decision 55: no «Конец зоны 3» screen) → the save. Every puzzle screen with one typical mistake and its reaction, then solved.
##   headless:     godot --headless --path game -s res://tests/smoke_zone3.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone3.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var _fail: Array = []
var _shot_n := 0
var _lvl := ""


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
	root.get_texture().get_image().save_png("%s/z3_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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


## QA release-v14 К-3: every window that shows a picture with value layers (ValueLayers.ASSETS) draws them — the item
## card of a tap and the notebook snapshot (the close-up draws them in its own layer). Shots: each of them.
func _value_layers_everywhere(ex: Node) -> void:
	var vl: GDScript = load("res://scripts/ui/value_layers.gd")       # by path: -s scripts compile before the autoloads
	var assets: Array = vl.get_script_constant_map()["ASSETS"]
	var seen := {}
	for hs: String in _g.data.raw.get("hotspots", {}):
		var a := str(_g.data.item_card(hs).get("asset", ""))
		if a in assets:
			await _close_all(ex)
			var card: Node = ex.open_item_card(hs)
			await _frames(4)
			_expect(card != null and card.find_child("ValueLayer", true, false) != null, "item card %s (%s) draws its value layers" % [hs, a])
			await _shot("card_" + hs)
			seen[a] = true
	for sn: String in _g.data.raw.get("snapshots", {}):
		var a2 := str(_g.data.snapshot(sn).get("asset", ""))
		if a2 in assets:
			await _close_all(ex)
			var v: Node = load("res://scripts/ui/snapshot_view.gd").new().setup(sn)
			ex._open(v)
			await _frames(4)
			_expect(v.find_child("ValueLayer", true, false) != null, "snapshot %s (%s) draws its value layers" % [sn, a2])
			await _shot("snap_" + sn)
			seen[a2] = true
	# zone 5: the close-ups of touch zones (any state) draw the layers in their own layer (CloseupScreen._draw_layer)
	for hs2: String in _g.data.raw.get("hotspots", {}):
		var act: Dictionary = _g.data.hotspot(hs2).get("action", {})
		var cas: Array = [act.get("asset", "")]
		for stt in act.get("states", []):
			cas.append(stt.get("asset", ""))
		for a4 in cas:
			if str(a4) in assets and not seen.has(str(a4)):
				await _close_all(ex)
				var cu: Node = load("res://scripts/ui/closeup_screen.gd").new().setup(str(a4), "", hs2)
				ex._open(cu)
				await _frames(4)
				_expect(cu.is_inside_tree() and vl.has_layer(str(a4)), "close-up %s (%s) draws its value layers" % [hs2, a4])
				await _shot("cu_" + str(a4))
				seen[str(a4)] = true
	await _close_all(ex)
	for a3 in assets:
		_expect(seen.has(a3), "value layers of %s are shown by some card, snapshot or close-up" % a3)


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
	# QA r2 Н-р2-2: the wall comes with the tap (Interactions → puzzle_arg), the screen shows only its bookcases
	if opened != null and pz == "PZ-LIB-04":
		var want := str(_g.data.hotspot(hs).get("action", {}).get("puzzle_arg", ""))
		_expect(str(opened.arg) == want and opened.lib_cases() == opened.LIB_WALLS[want],
			"%s: the wall %s, its bookcases %s (got %s)" % [hs, want, str(opened.LIB_WALLS.get(want)), str(opened.lib_cases())])
	await _solve(ex, pz, wrong)       # on the screen the tap opened


func _answer(pz: String) -> Variant:
	return Zone3Puzzles.solution(_g.data, pz, _lvl)


## One typical mistake per screen (spec 6.x «Ошибка»).
func _mistake(scr: Node, pz: String) -> void:
	var ans: Variant = _answer(pz)
	match pz:
		"PZ-LIB-04":
			scr.set_answer([ans[0], ans[1], int(ans[2]) % 22 + 1])
		"PZ-LIB-01":
			scr.set_answer(["01", ans[1]])
		"PZ-LIB-03", "PZ-JUL-02":
			var rev: Array = Array(ans).duplicate()
			rev.reverse()
			scr.set_answer(rev)
			return
		_:
			pass                                # the screen as it opens (nothing set) is wrong
	if not scr._done:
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
	# the last talk can end the zone: the explore screen is gone then (EndScreen3)
	_expect(not is_instance_valid(ex) or ex.dialog == null, "the talk with %s is over" % npc)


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
		await _zone3(lvl)
	_g.delete_save()
	print("SMOKE ZONE 3: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone3(lvl: String) -> void:
	# QA zone 3 r1 Р5: the real path from the end of zone 2 — both branches done, П21 not yet: Veronica's «Это не
	# прогулка» (G-06) gives the stairs GT-P21, the stairs hand over to zone 3, then down to the library door
	var sp: Dictionary = (_g.data.raw["slice3"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	sp["events"] = Array(sp["events"]).filter(func(e: Variant) -> bool: return str(e) != "EV-P21")
	_g.new_game_at(lvl, sp)
	_g.autosave()
	main._explore(false)
	await _frames(5)
	var ex := _ex()
	_expect(not _g.state.gate_open("GT-P21") and _g.state.active_goals().has("G-06"), "before П21: G-06, the stairs closed")
	await _talk(ex, "VERONICA", "VERONICA.notstroll")
	_expect(_g.state.has("ev.EV-P21") and _g.state.gate_open("GT-P21"), "П21: Veronica lets Clara upstairs (GT-P21 by G-06)")
	await _tap_hs(ex, "HS-HALL-STAIRS")
	await _confirm_zone3(ex)               # the test start leaves KIT-02 and LIV-03 open
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(main._screen == ex and _g.state.vp == "VP-GAL-1" and _g.state.has("ev.EV-ZONE3-ENTER"),
		"the stairs lead into zone 3, the gallery (%s)" % _g.state.vp)
	_expect(Hints.front(_g.state).has("PZ-GAL-01"), "the hints know the gallery (QA r1 Р5): %s" % str(Hints.front(_g.state)))
	await _move(ex, "VP-HALL-1")
	# the library door with the key
	await _tap_hs(ex, "HS-HALL-LIBDOOR")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(main._screen == ex and _g.state.vp == "VP-LIB-1", "the library door leads into the library (%s)" % _g.state.vp)
	_expect(_g.state.has("ev.EV-EVENING-1") and _g.state.active_goals().has("G-08"), "the evening; G-08")
	_expect(ex.queued_lines().has("DLG-EVE-001") or _g.state.has("line.DLG-EVE-001") or ex.current_line().get("id", "") == "DLG-EVE-001",
		"DLG-EVE-001 is said")
	await _shot("library")
	await _tap_hs(ex, "HS-LIB-LECTERN")
	await _close_all(ex)
	await _solve_at(ex, "HS-LIB-CASE-12", "PZ-LIB-04", Callable())
	await _solve_at(ex, "HS-LIB-DESK", "PZ-LIB-01", Callable())
	_expect(_g.state.clues.has("CL-PLANS-FR"), "clue 4 CL-PLANS-FR")
	await _solve_at(ex, "HS-LIB-CASES-S", "PZ-LIB-02", Callable())
	_expect(_g.state.clues.has("CL-WORKSHOP-SIGNS") and not _g.state.inventory.has("IT-CLOCK-CARD"), "the workshop signs; the card stays on the spine")
	# the gallery: the portraits, Ida's door, Julian
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-GAL-1")
	await _shot("gallery")
	await _value_layers_everywhere(ex)
	await _tap_hs(ex, "HS-GAL-BOX")
	await _close_all(ex)
	await _solve_at(ex, "HS-GAL-WALL", "PZ-GAL-01", Callable())
	_expect(_g.state.clues.has("CL-GAL-DATES") and _g.state.clues.has("CL-SIGNS-2"), "the dates and the signs 5–7")
	await _tap_hs(ex, "HS-GAL-IDADOOR")
	await create_timer(1.2).timeout
	_expect(ex.dialog != null and ex.dialog.dialog_id == "IDADOOR", "Ida answers through the door")
	await _shot("ida_door")
	if ex.dialog != null:
		ex.dialog.close()
		await create_timer(0.6).timeout
	await _talk(ex, "JULIAN", "JULIAN.uncle")
	# the library: the volumes → F2
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-LIB-1")
	await _solve_at(ex, "HS-LIB-CASES-S", "PZ-LIB-03", Callable())
	_expect(_g.state.inventory.has("IT-FEATHER-2") and _g.state.documents.has("DOC-PATH-002"), "F2 and Tarn's note")
	_expect(not _g.state.active_goals().has("G-08"), "G-08 closed")
	# the billiard room: the board
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-BIL-1")
	await _shot("billiard")
	await _solve_at(ex, "HS-BIL-BOARD", "PZ-BIL-01", Callable())
	_expect(_g.state.clues.has("CL-SAFE-CODE"), "CL-SAFE-CODE")
	# the study safe
	await _move(ex, "VP-STUDY-2")
	await _solve_at(ex, "HS-STUDY-SAFE", "PZ-STUDY-04", Callable())
	_expect(_g.state.inventory.has("IT-IOU") and _g.state.clues.has("CL-SAFE-EMPTY"), "the IOU; the cash box empty")
	# П22: the IOU → Julian throws the key and goes down
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-GAL-1")
	await _talk(ex, "JULIAN", "JULIAN.iou")
	_expect(_g.state.has("ev.EV-P22") and _g.state.inventory.has("IT-JUL-KEY"), "П22: the key of Julian's room")
	var door := {}
	for e in Interactions.exits_of(_g.state, "VP-GAL-1"):
		if e["to"] == "VP-JUL-1":
			door = e
	ex._handle(Interactions.use_exit(_g.state, door))
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-JUL-1" and _g.state.gate_open("GT-P22"), "the key opens Julian's room (%s)" % _g.state.vp)
	await _shot("julian_room")
	await _solve_at(ex, "HS-JUL-CASE", "PZ-JUL-01", Callable())
	_expect(_g.state.inventory.has("IT-MONEY") and _g.state.clues.has("CL-JULIAN-0030"), "the money; 00:30")
	if lvl != "hard":
		await _solve_at(ex, "HS-JUL-METAL", "PZ-JUL-02", Callable())
	# the admission in the billiard room → the supper bell
	await _move(ex, "VP-GAL-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-BIL-1")
	_expect(NpcLogic.where(_g.state, "JULIAN") == "julian_bil", "Julian in the billiard room")
	await _talk(ex, "JULIAN", "JULIAN.money")
	_expect(_g.state.clues.has("CL-STUDY-SLAM") and _g.state.has("ev.EV-SUPPER-BELL"), "the admission; the supper bell")
	_expect(_g.state.active_goals().has("G-12"), "G-12 «К ужину»")
	if lvl != "hard":
		await _solve_at(ex, "HS-BIL-RACK", "PZ-BIL-02", Callable())
		_expect(_g.state.clues.has("CL-MARKED-DECK"), "the marked deck")
	# Martha in the hall: «Ужин на столе» → «Конец зоны 3»
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-HALL-1")
	_expect(NpcLogic.where(_g.state, "MARTHA") == "hall_supper", "Martha in the hall")
	await _talk(ex, "MARTHA", "")
	if lvl == "hard":
		_expect(main._screen == ex and ex.has_overlay(), "hard: the confirm card (bonuses left)")
		await _shot("end3_confirm")
		ex.finish_zone3()
	# decision 55: no «Конец зоны 3» screen — the supper scene, then zone 4 in the dining room (smoke_zone4 goes on)
	for i in 60:
		if _g.state.has("ev.EV-ZONE4-ENTER"):
			break
		await create_timer(0.05).timeout
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(main._screen == ex and _g.state.vp == "VP-DIN-1" and _g.state.has("ev.EV-ZONE4-ENTER"),
		"Martha's «Дальше» → the supper → zone 4, the dining room (%s)" % _g.state.vp)
	_expect(_g.state.has("line.DLG-SUPPER-001") and not _g.state.slice_ended, "the supper scene; the game goes on")
	await _shot("supper_after")
	var stats := Zone3.end_stats(_g.state)
	_expect(stats["puzzles"] == (8 if lvl == "hard" else 10) and stats["puzzles_total"] == 10, "puzzles %s" % str(stats))
	_expect(_g.load_game() and _g.state.has("ev.EV-ZONE3-END") and _g.state.has("ev.EV-ZONE4-ENTER"), "the save after the hand-over")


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
