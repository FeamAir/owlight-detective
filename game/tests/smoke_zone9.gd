extends SceneTree
## Zone 9 smoke run (slice-09-spec v0.2, decision 55): the real screens of the late evening of day 2 to «Конец зоны 9»,
## on every level. From a save made on the «Конец зоны 8» screen (slice_09.yaml debug test_starts): «Продолжить» → the
## gallery, ten o'clock (DLG-Z9-001) → the nursery door is dark → Ida's door: the lantern → the nursery: the sign rose,
## the drawing, the blocks (NURS-01), the doll's house (NURS-02), the train (NURS-03, П29) → the boudoir: the secretaire
## in three stages (BOUD-01) → Veronica's confession → the ballerina (BOUD-02, a bonus) → the notebook: «Две утечки»
## (BOUD-03), the board (CASE-04) → eleven, Martha in the hall → «Ночь 2» → «Конец зоны 9».
## The branches by level (Ф-IV-1):
##   normal — the safe's letters (SEC-02 in zone 8); the board before the doll's house: Clara names what is left
##            (DLG-Z9-OPEN-B), then the doll's house and eleven;
##   easy   — the invoice of the archive (ARCH-04); the ballerina left: the confirm card, «Остаться», «Спать»;
##   hard   — the invoice; the ballerina solved — no card.
##   headless:     godot --headless --path game -s res://tests/smoke_zone9.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone9.gd -- --shots=/abs/dir

var shots_dir := ""
var main: Control
var _g: Node
var _fail: Array = []
var _shot_n := 0
var _lvl := ""
var _said := {}                 # lines queued or shown (a queue is cut by the next tap — the state notes only the shown)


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
	root.get_texture().get_image().save_png("%s/z9_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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
	for i in 300:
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
	if is_instance_valid(ex):
		_note(ex)


func _note(ex: Node) -> void:
	for q in ex._sub_queue:
		_said[str(q["id"])] = true
	var c: Dictionary = ex.current_line()
	if not c.is_empty():
		_said[str(c["id"])] = true


func _heard(id: String) -> bool:
	return _g.state.has("line." + id) or _said.has(id)


func _quiet(ex: Node) -> void:
	_note(ex)
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.hide_goal_plate()
	await _frames(2)


func _close_all(ex: Node) -> void:
	for c in ex._overlays.get_children():
		if c.has_method("close") and not c.is_queued_for_deletion():
			c.close()
	await _frames(3)


func _move(ex: Node, vp: String) -> void:
	await _close_all(ex)
	await _quiet(ex)
	ex._move_to(vp, [])
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == vp, "moved to %s (at %s)" % [vp, _g.state.vp])


func _walk(ex: Node, path: Array) -> void:
	for vp in path:
		await _move(ex, str(vp))


## The exit mark of this viewpoint that leads to `to` (as a finger on the mark).
func _tap_exit(ex: Node, to: String) -> void:
	await _quiet(ex)
	ex._set_targets(_g.state.vp)
	var idx := -1
	for i in ex._exits.size():
		if str(ex._exits[i].get("to", "")) == to:
			idx = i
	_expect(idx >= 0, "the exit mark → %s on %s" % [to, _g.state.vp])
	if idx >= 0:
		ex._on_tapped({"type": "exit", "index": idx})
	await create_timer(0.9).timeout
	await _skip_scenes(ex)


func _tap_hs(ex: Node, hs: String) -> void:
	await _quiet(ex)
	ex._on_tapped({"type": "hotspot", "id": hs})
	await _frames(4)
	_note(ex)


## The talk now open (or opened by a tap): every line, the topics `tids` in turn, then the farewell.
func _drive_dialog(ex: Node, tids: Array, who: String) -> void:
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null, "the talk with %s opens" % who)
	if dlg == null:
		return
	await _shot("talk_" + who)
	var left := tids.duplicate()
	for guard in 400:
		if not is_instance_valid(dlg) or not dlg.is_inside_tree():
			break
		var box: Node = dlg.box()
		if box:
			box._advance()
		elif dlg.state == "menu":
			if not left.is_empty():
				var tid := str(left.pop_front())
				_expect(dlg.menu_topics().has(tid), "%s: topic %s on the menu (%s)" % [who, tid, str(dlg.menu_topics())])
				dlg.choose(tid)
			else:
				dlg.say_farewell()
		await create_timer(0.05).timeout
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(not is_instance_valid(ex) or ex.dialog == null, "the talk with %s is over" % who)


func _talk(ex: Node, npc: String, tids: Array) -> void:
	await _close_all(ex)
	await _quiet(ex)
	ex.talk_to(npc)
	await _drive_dialog(ex, tids, npc)


func _screen(ex: Node, pz: String) -> Node:
	for c in ex._overlays.get_children():
		if "pz" in c and c.pz == pz and not c.is_queued_for_deletion():
			return c
	return null


func _wait_unlock(scr: Node) -> void:
	for i in 300:                               # the mechanism pauses after a wrong check (3 → 6 → 10 s)
		if not scr.locked():
			break
		await create_timer(0.05).timeout


## The real layout of a zone-8 screen on the phone frame (1600 × 720 logical = 2340 × 1080): the board inside the screen,
## every button of the side column inside its width and tall enough to tap, the check button inside the screen.
func _layout(scr: Node, pz: String) -> void:
	await _frames(3)
	var vr: Rect2 = scr.get_viewport_rect()
	# the board of zone 4 (SEC-03) is the text in a scroll: the scroll is what the screen shows
	var bc: Control = scr.board
	for i in 3:
		if bc.get_parent() is ScrollContainer:
			bc = bc.get_parent()
			break
		if bc.get_parent() is Control:
			bc = bc.get_parent()
	if not bc is ScrollContainer:
		bc = scr.board
	var b: Rect2 = bc.get_global_rect()
	_expect(vr.grow(1).encloses(b) and b.size.x > 400 and b.size.y > 300, "%s: the board inside the screen (%s)" % [pz, b])
	for bt: Node in (scr.side as Node).find_children("*", "Button", true, false):
		var r: Rect2 = (bt as Control).get_global_rect()
		_expect(r.position.x >= vr.position.x - 1 and r.end.x <= vr.end.x + 1, "%s: button «%s» inside the screen width (%s)" % [pz, (bt as Button).text, r])
		_expect(r.size.y >= 64, "%s: button «%s» tall enough (%s)" % [pz, (bt as Button).text, r.size])
	if scr._action != null and scr._action.visible:
		_expect(vr.grow(1).encloses(scr._action.get_global_rect()), "%s: the check button inside the screen" % pz)
	for lb: Node in (scr.side as Node).find_children("*", "Label", true, false):
		_expect(not (lb as Label).text.contains("{") and not (lb as Label).text.contains("[pz."), "%s: label filled «%s»" % [pz, (lb as Label).text.left(60)])


func _tap_board(scr: Node, pos: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = pos
	(scr.board as Control).gui_input.emit(ev)
	await _frames(2)


## A screen already open (or opened here): its layout, one typical mistake, then the answer; the reward and the card.
## Decision 73 (rule 29 / C.4): the calendar and the memo beside the safe — easy at once; normal after «Приложить из
## блокнота» (only the matching ones offered); hard after a pick among everything found (a wrong one — «Не то»).
## Rule 29 (decision 73; QA r1 В-3): the sources beside SEC-02, STUDY-05 and MUS-02 — easy at once; normal: only
## after «Приложить», the picker offers the matching ones; hard: everything found, a wrong pick — «Не то».
func _sources(scr: Node, pz: String) -> void:
	var srcs: Array = scr.src_keys().filter(func(k: String) -> bool: return scr.src_owned(k) != "")
	if _lvl == "easy":
		_expect(srcs.all(func(id: String) -> bool: return scr.src_shown(id)) and not scr.src_attach_offered(),
			"%s easy: the sources beside it at once" % pz)
		return
	_expect(not srcs.any(func(id: String) -> bool: return scr.src_shown(id)) and scr.src_attach_offered(),
		"%s %s: nothing beside it before «Приложить»" % [pz, _lvl])
	await _shot(pz + "_before_attach")
	var all_ids: Array = []
	for g in scr.sources_table()[pz]:
		all_ids.append_array(g)
	var cands: Array = scr.src_candidates()
	if _lvl == "normal":
		_expect(cands.all(func(id: String) -> bool: return id in all_ids), "%s normal: only the matching sources offered" % pz)
	else:
		var wrong: Array = cands.filter(func(id: String) -> bool: return not (id in all_ids))
		_expect(not wrong.is_empty(), "%s hard: the picker holds everything found" % pz)
		if not wrong.is_empty():
			_expect(not scr.src_attach(str(wrong[0])) and scr.card_visible(), "%s hard: a wrong pick — «Не то»" % pz)
			await _frames(2)
	for k in srcs:
		var id: String = scr.src_owned(k)
		_expect(scr.src_attach(id) and scr.src_shown(str(k)), "%s %s: %s attached and shown" % [pz, _lvl, id])
	_expect(not scr.src_attach_offered(), "%s %s: «Приложить» gone when everything found is beside it" % [pz, _lvl])
	_expect(not scr.card_visible(), "%s %s: no «Не то» card after the right sources (decision 76, QA r2 М-r2-4)" % [pz, _lvl])
	await _frames(2)
	await _shot(pz + "_attached")


func _owned() -> Callable:
	return Zone4.owned_fn(_g.state)


func _solve(ex: Node, pz: String, mistake: bool = true) -> void:
	var scr: Node = _screen(ex, pz)
	if scr == null:
		ex.open_puzzle(pz)
		await _frames(4)
		scr = _screen(ex, pz)
	_expect(scr != null, "%s: the screen opens" % pz)
	if scr == null:
		return
	await _layout(scr, pz)
	await _shot(pz + "_open")
	if pz in ["PZ-NURS-01", "PZ-BOUD-01"]:
		await _sources(scr, pz)
	if pz == "PZ-NURS-02":
		# the back wall and the roof off, the floor lifted: the cellar and its rack sketched (6.2)
		_expect(not scr._action.visible, "NURS-02: no «Нанести» before the plan")
		scr.next_stage()
		scr.next_stage()
		await _frames(2)
		_expect(_g.state.snapshots.has("SNAP-DOLL-CELLAR") and _heard("DLG-NURS-026") and scr._action.visible,
			"NURS-02: the cellar under the floor, its rack sketched; «Нанести»")
		await _layout(scr, pz)
		await _shot(pz + "_plan")
	var m: Variant = Zone9Puzzles.mistake(_g.data, pz, _lvl, _owned())
	if mistake and m != null:
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		if pz == "PZ-NURS-02" and _lvl == "easy":
			# easy checks each mark as it is set: the wrong one is wiped at once, Clara names the side
			scr.input["marks"] = []
			var w: Array = m[0]
			scr.toggle_mark(str(w[0]), str(w[1]))
			_expect(Array(scr.input["marks"]).is_empty() and _heard("DLG-NURS-021"), "NURS-02 easy: the wrong mark wiped, «где запад?»")
		else:
			scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
		await _wait_unlock(scr)
	var sol: Variant = Zone9Puzzles.solution(_g.data, pz, _lvl, _owned())
	if pz == "PZ-BOUD-01":
		# three stages on one thing, saved after each (T21)
		for st in [1, 2, 3]:
			_expect(scr.sec_stage() == st, "BOUD-01: stage %d (%d)" % [st, scr.sec_stage()])
			scr.set_answer(sol)
			scr.check()
			await _frames(3)
			if st < 3:
				_expect(_g.load_game() and Zone9.boud01_stage(_g.state) == st + 1, "BOUD-01: stage %d kept in the save" % (st + 1))
				await _layout(scr, pz)
				await _shot("%s_stage%d" % [pz, st + 1])
	elif pz == "PZ-CASE-04":
		scr.set_answer(sol)
		scr.check()
	else:
		scr.set_answer(sol)
		if not scr._done:
			scr.check()
	await _frames(3)
	_expect(scr._done, "%s: solved on its screen (%s)" % [pz, str(scr.input)])
	if not scr._done:
		scr.close()
		return
	await _finish(ex, scr, pz)


func _finish(ex: Node, scr: Node, pz: String) -> void:
	for i in 60:
		var rv: Node = scr.reward_view if is_instance_valid(scr.reward_view) else null
		if rv == null:
			break
		if rv.waiting():
			rv.take_all()
		var read: Node = _find(rv, "ReadView")
		if read and not read.is_queued_for_deletion():
			read.next()
		await create_timer(0.3).timeout
	await _frames(4)
	var tx: Dictionary = scr.solved_texts()
	if not str(pz) in ["PZ-ARCH-01"]:
		_expect(tx["reaction"] != "" and not tx["reaction"].contains("{"), "%s: Clara's reaction «%s»" % [pz, tx["reaction"]])
		_expect(tx["logic"] != "" and not tx["logic"].contains("{"), "%s: «Почему»: %s" % [pz, tx["logic"]])
	await _shot(pz + "_solved")
	scr._continue.call()
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(_g.state.is_solved(pz), "%s: solved in the state" % pz)


func _doc(ex: Node, hs: String, doc: String) -> void:
	await _close_all(ex)
	await _tap_hs(ex, hs)
	_expect(_g.state.documents.has(doc), "%s: %s read" % [hs, doc])
	var n: int = ex._overlays.get_child_count()
	var dv: Node = ex._overlays.get_child(n - 1) if n > 0 else null
	_expect(dv != null and "doc_id" in dv and str(dv.doc_id) == doc, "%s: the document %s on the screen" % [hs, doc])
	# QA r1: the text keeps clear of the scroll bar (the route line of the shed inventory ran under it)
	var room: Control = dv.find_child("StripRoom", true, false) if dv else null
	if room:
		var sc: Node = room.get_parent()
		while sc != null and not sc is ScrollContainer:
			sc = sc.get_parent()
		if sc:
			var body: Control = room.get_parent().get_child(room.get_index() - 1)
			_expect(body.get_global_rect().end.x <= (sc as Control).get_global_rect().end.x - TouchScroll.BAR,
				"%s: the text clear of the scroll bar" % doc)
			if ex._sub_panel.visible:                    # ...and of Clara's thought in the bottom row
				_expect((sc as Control).get_global_rect().end.y <= ex._sub_panel.get_global_rect().position.y + 1,
					"%s: no line of the text under the line strip" % doc)
	await _shot(hs)
	await _close_all(ex)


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
		_said = {}
		_g.delete_save()
		await _zone9(lvl)
	_g.delete_save()
	print("SMOKE ZONE 9: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone9(lvl: String) -> void:
	var arch := lvl != "normal"                       # Ф-IV-1: ARCH-04 solved in zone 7 (easy, hard)
	var sp: Dictionary = (_g.data.raw["slice9"]["debug"]["test_starts"][1 if arch else 0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-GAL-1"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 8» screen of an earlier build
	_g.autosave()
	main._continue()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Продолжить» goes on into zone 9")
	await create_timer(1.2).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-GAL-1" and Zone9.in_zone(_g.state), "the gallery, zone 9 (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z9-001") and not _g.state.has(Zone9.ENTRY_UNSEEN), "«Десять…» (DLG-Z9-001)")
	_expect(_g.state.active_goals().has("G-35"), "G-35 (%s)" % str(_g.state.active_goals()))
	_expect(Zone9.clock_hour(_g.state) == 22 and PatchLayers.shown(_g.state, "ida_light_strip"), "ten; the strip of light")
	await _shot("gallery")
	# the nursery is dark; Ida gives the lantern at her door
	await _close_all(ex)
	await _tap_hs(ex, "HS-GAL-NURSDOOR")
	_expect(_heard("DLG-NURSDOOR-Z9-DARK") and _g.state.vp == "VP-GAL-1", "«Без света туда не пойду»")
	await _tap_exit(ex, "VP-IDA-1")
	_expect(_g.state.vp == "VP-GAL-1" and _g.state.inventory.has("IT-LANTERN") and _g.state.has("ev." + Zone9.LANTERN),
		"Ida's lantern (%s)" % _g.state.vp)
	_expect(_heard("DLG-IDA9-004") or _g.state.has("line.DLG-IDA9-001"), "Ida's lines")
	await _tap_exit(ex, "VP-IDA-1")
	_expect(_heard("DLG-IDADOOR-Z9"), "Ida's door again: «Не сейчас»")
	await _close_all(ex)
	await _tap_hs(ex, "HS-GAL-NURSDOOR")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-NURS-1" and _g.state.gate_open("GT-NURS") and _g.state.inventory.has("IT-LANTERN"),
		"the lantern on its hook; the nursery (%s)" % _g.state.vp)
	_expect(_heard("DLG-NURS-001"), "the nursery the first time (DLG-NURS-001)")
	await _shot("nursery")
	await _doc(ex, "HS-NURS-FRIEZE", "DOC-NURS-FRIEZE")
	_expect(_g.state.clues.has("CL-SIGNS-3"), "the sign rose (CL-SIGNS-3)")
	await _doc(ex, "HS-NURS-DRAWING", "DOC-NURS-DRAWING")
	await _close_all(ex)
	await _tap_hs(ex, "HS-NURS-CHEST")
	await _solve(ex, "PZ-NURS-01")
	_expect(_g.state.inventory.has("IT-FEATHER-5") and _g.state.clues.has("CL-PATH-F5"), "the fifth feather")
	if lvl != "normal":
		await _dollhouse(ex)
	await _close_all(ex)
	await _tap_hs(ex, "HS-NURS-TRAIN")
	await _solve(ex, "PZ-NURS-03")
	_expect(_g.state.gate_open("GT-P29"), "П29: the bolt moved")
	await _tap_exit(ex, "VP-BOUD-1")
	_expect(_g.state.vp == "VP-BOUD-1" and _heard("DLG-BOUD-001"), "the boudoir (%s)" % _g.state.vp)
	await _shot("boudoir")
	await _close_all(ex)
	await _tap_hs(ex, "HS-BOUD-SECRETAIRE")
	await _solve(ex, "PZ-BOUD-01")
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(_g.state.has("ev." + Zone9.CONF) and _g.state.clues.has("CL-VER-SALE"), "Veronica's confession (CL-VER-SALE)")
	_expect(_g.state.documents.has("DOC-BOUD-GRIMM-V") and _g.state.documents.has("DOC-BOUD-GRIMM-LIST"), "the contract and the list")
	_expect(_heard("DLG-VERCONF-001") and _heard("DLG-BOUD-040"), "her lines; «С какого года?»")
	if lvl != "easy":
		await _close_all(ex)
		await _tap_hs(ex, "HS-BOUD-BOX")
		await _solve(ex, "PZ-BOUD-02")
		_expect(_g.state.documents.has("DOC-BOUD-DOCTOR") and _heard("DLG-BOUD-022"), "the doctor's letter; «Положу, как лежало»")
	# the notebook: the grid «Две утечки», then the board
	await _close_all(ex)
	_expect(_g.state.requirements_met(_g.data.node("PZ-BOUD-03")), "the grid can be played")
	await _solve(ex, "PZ-BOUD-03")
	_expect(_g.state.clues.has("CL-TWO-LEAKS") and _heard("DLG-BOUD-050"), "two leaks (CL-TWO-LEAKS)")
	_expect(_g.state.requirements_met(_g.data.node("PZ-CASE-04")), "the board can be played")
	await _solve(ex, "PZ-CASE-04")
	_expect(_g.state.clues.has("CL-CASE04"), "the board (CL-CASE04)")
	if lvl == "normal":
		_expect(_heard("DLG-Z9-OPEN-B") and not _g.state.has("ev." + Zone9.CALL), "the doll's house left: Clara says so")
		await _move(ex, "VP-NURS-1")
		await _dollhouse(ex)
	_expect(_g.state.has("ev." + Zone9.CALL) and _heard("DLG-Z9-002"), "eleven: Martha in the hall (DLG-Z9-002)")
	_expect(Zone9.clock_hour(_g.state) == 23 and _g.state.active_goals().has("G-41"), "eleven on the hall clock; G-41")
	# the hall: Martha puts the lamps out → «Ночь 2»
	await _move(ex, "VP-GAL-1")
	await _move(ex, "VP-HALL-1")
	_g.set_meta("stills_log", [])
	await _talk(ex, "MARTHA", [])
	if lvl == "easy":
		var card: Node = await _confirm_card(ex)
		_expect(card != null, "the ballerina left as a bonus: the confirm card")
		if card != null:
			_press(card, _g.t("UI-END9-07"))          # «Остаться»
			await _frames(4)
			_expect(main._screen == ex and not _g.state.has("ev." + Zone9.END) and not _g.state.has("ev." + Zone9.NIGHT),
				"«Остаться»: the evening goes on")
			await _talk(ex, "MARTHA", [])
			card = await _confirm_card(ex)
		if card != null:
			_press(card, _g.t("UI-END9-06"))          # «Спать»
	elif is_instance_valid(ex) and main._screen == ex:
		var none: Node = await _confirm_card(ex)
		_expect(none == null, "no bonus left: no card")
	for i in 200:
		await create_timer(0.1).timeout
		if not is_instance_valid(ex) or main._screen != ex:
			break
		var sc: Node = ex.scene
		if sc != null and is_instance_valid(sc) and sc.skippable:
			sc.skip()
	var stills: Array = Array(_g.get_meta("stills_log", [])).duplicate()
	_expect(stills == ["night2_gallery", "night2_ida_desk"], "«Ночь 2»: the gallery, Ida's desk (%s)" % [stills])
	await _frames(5)
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen9", "«Конец зоны 9»")
	await _shot("end9")
	var stats := Zone9.end_stats(_g.state)
	var want: int = {"normal": 7, "easy": 6, "hard": 7}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 7, "puzzles %s (want %d)" % [str(stats), want])
	_expect(_g.load_game() and _g.state.has("ev." + Zone9.END) and _g.state.slice_ended, "the save after the end")
	_expect(_g.state.has("stolen.IT-BLUEPRINT-FRAG") and not _g.state.inventory.has("IT-BLUEPRINT-FRAG")
		and _g.state.snapshots.has("SNAP-BLUEPRINT"), "the fragment gone; its copy stays")


## The doll's house: the walls, the floor, the plan.
func _dollhouse(ex: Node) -> void:
	await _close_all(ex)
	await _tap_hs(ex, "HS-NURS-DOLLHOUSE")
	await _solve(ex, "PZ-NURS-02")
	_expect(_g.state.clues.has("CL-DOLLHOUSE-MAP") and _g.state.snapshots.has("SNAP-DOLL-PLAN"), "the passages on the plan")
	await create_timer(0.6).timeout
	await _skip_scenes(ex)


func _confirm_card(ex: Node) -> Node:
	await _frames(4)
	for c in ex._overlays.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == "Overlay" and not c.is_queued_for_deletion():
			for b: Node in c.find_children("*", "Button", true, false):
				if (b as Button).text == _g.t("UI-END9-06"):
					await _shot("end_confirm")
					return c
	return null


func _press(card: Node, text: String) -> void:
	for b: Node in card.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_expect(false, "the button «%s» on the card" % text)
