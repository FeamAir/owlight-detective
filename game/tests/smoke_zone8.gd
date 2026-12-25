extends SceneTree
## Zone 8 smoke run (slice-08-spec v0.2, decision 55): the real screens of the evening of day 2 to «Конец зоны 8», on
## every level. From a save made at the end of zone 7 (slice_08.yaml debug test_starts): «Продолжить» → the supper
## of day 2 over its frame → the dining room (DLG-Z8-001) → the night: the front door shut → the study: Midnight reads
## the punched card (STUDY-05, the key plate) → П26 → the secretary's room: the calendar, the diary, the schedule, the
## telephone, the carbon (SEC-01) → the library: the telegraph directory → the telephone (SEC-03) → the salon (П17):
## the boxes, the phonograph (MUS-01, Tarn's voice of 1901), the cylinder of 1893 (MUS-02), the pianola (MUS-03, the
## nursery key) → the living room: the doctor heard the voice → the gallery: the nursery door (П28) → zone 9 (the
## gallery, ten o'clock; decision 55 — no «Конец зоны 8» screen).
## The branches by level (Ф-IV-1, 11.1):
##   normal — ARCH-04 not solved in zone 7: the safe (SEC-02) closes the fork; the salon first, then the nursery door
##            with the key says what is left (DLG-NURSDOOR-Z8-A); Martha's night topics in the kitchen;
##   easy   — ARCH-04 solved: the safe is a bonus left unsolved → the confirm card, «Остаться», the door again,
##            «Закончить»;
##   hard   — ARCH-04 solved: the safe as a bonus, solved — no card.
## Every puzzle screen: its layout on 1600 × 720 (the board and every button inside the screen, buttons ≥ 64 px high),
## one typical mistake and its reaction (where it has one), then solved.
##   headless:     godot --headless --path game -s res://tests/smoke_zone8.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone8.gd -- --shots=/abs/dir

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
	root.get_texture().get_image().save_png("%s/z8_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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
	for g in scr.SOURCES8[pz]:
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
	if pz == "PZ-STUDY-05":
		# Midnight reads the card once to its end: the poses are sketched into the notebook (every level)
		for i in 400:
			if _g.state.snapshots.has("SNAP-MIDNIGHT-POSES"):
				break
			await create_timer(0.05).timeout
		_expect(_g.state.snapshots.has("SNAP-MIDNIGHT-POSES") and _heard("DLG-STUDY-Z8-005"),
			"STUDY-05: the poses read to the end, the sketch in the notebook, the lid's engraving")
	if pz in ["PZ-SEC-02", "PZ-STUDY-05", "PZ-MUS-02"]:
		await _sources(scr, pz)
	if pz == "PZ-SEC-02":
		# QA zone 8–9 paint r2 Н-r2-2: the schedule's card never lies over the painted rings; the buttons ≥ 96 px
		scr.board.queue_redraw()
		await _frames(3)
		var rr: Rect2 = scr.safe_rings_rect()
		_expect(rr.size.x > 0.0, "SEC-02 %s: the rings of the backdrop are on the screen" % _lvl)
		var sr: Rect2 = scr.schedule_rect()
		_expect(sr.size.x > 0.0 and not sr.intersects(rr), "SEC-02 %s: the schedule (%s) clear of the rings (%s)" % [_lvl, sr, rr])
		_expect(sr.end.y + scr.board.global_position.y <= scr.size.y - UiKit.BIG_TAP - 24.0,
			"SEC-02 %s: the schedule above the bottom row (%s)" % [_lvl, sr])
		for b in _all_buttons(scr.side):
			_expect(b.size.x >= 96.0 and b.size.y >= 96.0, "SEC-02 %s: button «%s» %s ≥ 96 px" % [_lvl, b.text, b.size])
		await _shot(pz + "_schedule")
	var m: Variant = Zone8Puzzles.mistake(_g.data, pz, _lvl)
	if mistake and m != null:
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
		if pz == "PZ-SEC-03" and _lvl != "easy":
			# QA r1 В-1: the sheet is checked whole — after a mistake no line stays to tell which was right, a pause
			_expect(Dictionary(scr.input["placed"]).is_empty() and scr.locked(), "SEC-03: the whole sheet back, a pause")
		await _wait_unlock(scr)
	scr.set_answer(Zone8Puzzles.solution(_g.data, pz, _lvl))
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
		await _zone8(lvl)
	_g.delete_save()
	print("SMOKE ZONE 8: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone8(lvl: String) -> void:
	var arch := lvl != "normal"                       # Ф-IV-1: ARCH-04 solved in zone 7 (easy, hard)
	var sp: Dictionary = (_g.data.raw["slice8"]["debug"]["test_starts"][1 if arch else 0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-GAL-1"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 7» screen of an earlier build
	_g.autosave()
	main._continue()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Продолжить» goes on into zone 8")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-DIN-1" and Zone8.in_zone(_g.state), "the dining room, zone 8 (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z8-001") and not _g.state.has(Zone8.ENTRY_UNSEEN), "«Восемь…» (DLG-Z8-001)")
	_expect(_g.state.active_goals().has("G-29") and _g.state.active_goals().has("G-30"), "G-29, G-30 (%s)" % str(_g.state.active_goals()))
	_expect(_g.state.gate_open("GT-P17") and Zone8.clock_hour(_g.state) == 20, "П17 open; eight on the hall clock")
	_expect(_g.state.is_solved("PZ-ARCH-04") == arch, "Ф-IV-1 branch: ARCH-04 %s" % arch)
	await _shot("dining")
	# the night: the front door is shut, the gallery's doors too (1.3)
	await _move(ex, "VP-HALL-1")
	await _tap_exit(ex, "VP-ALLEY-1")
	_expect(_g.state.vp == "VP-HALL-1" and _heard("DLG-HALL-Z8-DOOR"), "the front door shut for the night (%s)" % _g.state.vp)
	if lvl == "normal":
		await _talk_martha(ex)
		await _salon(ex)
		await _move(ex, "VP-GAL-1")
		await _close_all(ex)
		await _tap_hs(ex, "HS-GAL-NURSDOOR")
		_expect(_g.state.gate_open("GT-P28") and not _g.state.inventory.has("IT-NURSERY-KEY"), "П28: the key stays in the lock")
		_expect(_heard("DLG-NURSDOOR-Z8-A") and not _g.state.has("ev." + Zone8.END), "the door: Midnight is left (DLG-NURSDOOR-Z8-A)")
		await _tap_exit(ex, "VP-ARCH-1")
		_expect(_g.state.vp == "VP-GAL-1" and _heard("DLG-GAL-Z8-HATCH"), "the attic shut for the night")
		await _move(ex, "VP-HALL-1")
	await _study_and_secretary(ex, arch)
	if lvl != "normal":
		await _salon(ex)
	# the living room: the doctor heard the voice from the salon (DLG-CORD8-020)
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-LIV-1")
	_expect(_heard("DLG-CORD8-020"), "the doctor heard the voice from the salon")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-GAL-1")
	await _close_all(ex)
	await _tap_hs(ex, "HS-GAL-NURSDOOR")
	if lvl == "easy":
		var card: Node = await _confirm_card(ex)
		_expect(card != null, "the safe left as a bonus: the confirm card")
		if card != null:
			_press(card, _g.t("UI-END8-07"))          # «Остаться»
			await _frames(4)
			_expect(main._screen == ex and not _g.state.has("ev." + Zone8.END), "«Остаться»: the evening goes on")
			await _close_all(ex)
			await _tap_hs(ex, "HS-GAL-NURSDOOR")
			card = await _confirm_card(ex)
		if card != null:
			_press(card, _g.t("UI-END8-06"))          # «Закончить»
	else:
		var none: Node = await _confirm_card(ex)
		_expect(none == null, "no bonus left: no card")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	await create_timer(1.6).timeout
	await _skip_scenes(ex)
	# decision 55: no «Конец зоны 8» screen with zone 9 in the data — the gallery, ten o'clock (slice-09-spec 2.1)
	_expect(main._screen == ex and _g.state.has("ev." + Zone8.END) and Zone9.in_zone(_g.state) and not _g.state.slice_ended,
		"zone 8 goes straight on into zone 9")
	_expect(_g.state.vp == "VP-GAL-1" and _heard("DLG-Z9-001"), "the gallery, «Десять…» (DLG-Z9-001) (%s)" % _g.state.vp)
	await _shot("enter9")
	var stats := Zone8.end_stats(_g.state)
	var want: int = {"normal": 7, "easy": 6, "hard": 7}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 7, "puzzles %s (want %d)" % [str(stats), want])
	_expect(_g.load_game() and _g.state.has("ev." + Zone8.END) and Zone9.in_zone(_g.state), "the save in zone 9")
	_expect(Zone8.clock_hour(_g.state) == 22, "ten on the hall clock")


## Martha in the kitchen: the night and Felix (KIT topics of zone 8).
func _talk_martha(ex: Node) -> void:
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-KIT-1")
	await _talk(ex, "MARTHA", ["MARTHA.night", "MARTHA.felix"])
	_expect(_heard("DLG-KIT-Z8-010"), "Martha on Felix (DLG-KIT-Z8-010)")
	await _move(ex, "VP-DIN-1")
	await _move(ex, "VP-HALL-1")


## The study: Midnight and the plate (П26); the secretary's room: the documents, the carbon, the safe (by branch),
## the directory in the library, the telephone.
func _study_and_secretary(ex: Node, arch: bool) -> void:
	await _move(ex, "VP-CORR-1")
	await _move(ex, "VP-STUDY-1")
	_expect(_heard("DLG-STUDY-Z8-001"), "«Кабинет пуст» (DLG-STUDY-Z8-001)")
	await _tap_exit(ex, "VP-SEC-1")
	_expect(_g.state.vp == "VP-STUDY-1" and not _g.state.gate_open("GT-P26"), "the adjoining door is locked without the plate")
	await _close_all(ex)
	await _tap_hs(ex, "HS-STUDY-MIDNIGHT")
	await _solve(ex, "PZ-STUDY-05")
	_expect(_heard("FB-STUDY05-E" if _lvl == "easy" else "FB-STUDY05-N"), "Midnight's feedback by level")
	_expect(_g.state.inventory.has("IT-KEY-PLATE") and not _g.state.inventory.has("IT-PUNCH-CARD"), "the key plate; the card used")
	await _tap_exit(ex, "VP-SEC-1")
	_expect(_g.state.vp == "VP-SEC-1" and _g.state.gate_open("GT-P26"), "П26: the plate opens the adjoining door (%s)" % _g.state.vp)
	_expect(not _g.state.inventory.has("IT-KEY-PLATE") and _heard("DLG-STUDY-Z8-020"), "the plate stays in the keyhole")
	_expect(Zone8.clock_hour(_g.state) == 21, "nine on the hall clock")
	await _shot("secretary")
	await _doc(ex, "HS-SEC-DESK", "DOC-SEC-CALENDAR")
	_expect(_g.state.documents.has("DOC-SEC-DIARY"), "the diary with the memo")
	await _doc(ex, "HS-SEC-SCHEDULE", "DOC-SEC-SCHEDULE")
	await _close_all(ex)
	await _tap_hs(ex, "HS-SEC-PHONE")
	_expect(_heard("DLG-SEC-030"), "the telephone: the number and the meter (DLG-SEC-030)")
	await _close_all(ex)
	await _tap_hs(ex, "HS-SEC-CORRDOOR")
	_expect(_heard("DLG-SEC-060"), "the door to the corridor is locked (П27)")
	await _close_all(ex)
	await _tap_hs(ex, "HS-SEC-BASKET")
	await _solve(ex, "PZ-SEC-01", false)
	_expect(_g.state.clues.has("CL-TELEGRAM-COPY") and _g.state.documents.has("DOC-SEC-CARBON"), "the carbon read")
	if _lvl != "easy":
		await _close_all(ex)
		await _tap_hs(ex, "HS-SEC-SAFE")
		_expect(_heard("DLG-SEC-040-B" if arch else "DLG-SEC-040"), "the safe: the first thought by the branch")
		await _solve(ex, "PZ-SEC-02")
		_expect(_g.state.clues.has("CL-GRIMM-LETTERS") and _g.state.documents.has("DOC-SEC-GRIMM-1"), "the letters from the safe")
		var gl: String = _g.t("card.cl_grimm_letters")
		_expect(not gl.contains("{"), "the letters' card filled: %s" % gl)
	# the library: the telegraph directory on the lectern
	await _move(ex, "VP-STUDY-1")
	await _move(ex, "VP-CORR-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-LIB-1")
	await _doc(ex, "HS-LIB-LECTERN", "DOC-LIB-HANDBOOK")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-CORR-1")
	await _move(ex, "VP-STUDY-1")
	await _move(ex, "VP-SEC-1")
	await _close_all(ex)
	await _tap_hs(ex, "HS-SEC-PHONE")
	await _solve(ex, "PZ-SEC-03")
	_expect(_g.state.clues.has("CL-PHONE-NIGHT") and _g.state.clues.has("CL-TELEGRAM-PHONE"), "clues 5 and 6")
	_expect(_g.state.questions.has("Q-SEC-CALL"), "Q-SEC-CALL «Кто звонил отсюда?»")
	_expect(_heard("DLG-SEC-052"), "«…не сходится» (DLG-SEC-052)")
	await _move(ex, "VP-STUDY-1")
	await _move(ex, "VP-CORR-1")
	await _move(ex, "VP-HALL-1")


## The salon (П17): the boxes, the phonograph and its cylinders, the pianola and the nursery key.
func _salon(ex: Node) -> void:
	await _move(ex, "VP-LIV-1")
	await _tap_exit(ex, "VP-MUS-1")
	_expect(_g.state.vp == "VP-MUS-1" and _heard("DLG-LIV-Z8-SALON"), "П17: into the salon (%s)" % _g.state.vp)
	await _shot("salon")
	await _doc(ex, "HS-MUS-BOXES", "DOC-MUS-PLATE")
	_expect(_g.state.clues.has("CL-BOX-CLOCK"), "the house box plays the hall clock's tune (CL-BOX-CLOCK)")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MUS-PHONO")
	await _solve(ex, "PZ-MUS-01")
	_expect(_g.state.clues.has("CL-TARN-1901") and not _g.state.inventory.has("IT-PHONO-CRANK"), "Tarn's voice of 1901; the crank used")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MUS-PHONO")
	await _solve(ex, "PZ-MUS-02")
	_expect(_g.state.clues.has("CL-SONG-ORDER") and _g.state.snapshots.has("SNAP-MUS-1893"), "the song's order")
	var so: String = _g.t("card.cl_song_order")
	_expect(not so.contains("{"), "the song's card filled: %s" % so)
	await _close_all(ex)
	await _tap_hs(ex, "HS-MUS-PIANOLA")
	await _solve(ex, "PZ-MUS-03")
	_expect(_g.state.inventory.has("IT-NURSERY-KEY"), "the nursery key from the drawer")
	await _tap_exit(ex, "VP-LIV-1")
	await _move(ex, "VP-HALL-1")


func _confirm_card(ex: Node) -> Node:
	await _frames(4)
	for c in ex._overlays.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == "Overlay" and not c.is_queued_for_deletion():
			for b: Node in c.find_children("*", "Button", true, false):
				if (b as Button).text == _g.t("UI-END8-06"):
					await _shot("end_confirm")
					return c
	return null


func _press(card: Node, text: String) -> void:
	for b: Node in card.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_expect(false, "the button «%s» on the card" % text)


func _all_buttons(n: Node) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is Button and (c as Button).visible:
			out.append(c)
		out.append_array(_all_buttons(c))
	return out
