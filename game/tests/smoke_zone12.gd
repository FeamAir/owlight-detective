extends SceneTree
## Zone 12 smoke run (slice-12-spec v0.2, decision 85): the real screens of the tower to «Конец зоны 12», on every
## level, test values. From a save made on the «Конец зоны 11» screen (slice_12.yaml debug test_starts z12_enter):
## «Продолжить» → that screen, «Дальше» → the lower landing (G-50): the hatch, the door (QUIET-01) → Clara walks in →
## the scene with Tarn (the signet, CL-BELL-HOUR, CL-TARN-ASK, G-51) → the notes on the wall (QUIET-02) → Tarn's topics
## → up the newel stair: the cards before the screens (Clara's lines), the drive (MECH-01), the high lever with the
## pole (MECH-02), the clock (MECH-04), the «lock» panel (MECH-03), the bells (MECH-05) → П39 up → the window «Всё ли
## собрано?» («Ещё не сейчас» on hard, then «Подняться») → «Конец зоны 12».
##   headless:     godot --headless --path game -s res://tests/smoke_zone12.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone12.gd -- --shots=/abs/dir

## Puzzles whose solve card has no reaction — none.
const NO_REACTION: Array = []
## Rule 29 / C.4: the screens with sources beside them (easy at once, normal «Приложить», hard a pick of everything).
const WIDE := ["PZ-QUIET-01", "PZ-MECH-01", "PZ-MECH-03"]   # the long side lists (QA Н-7)
const SOURCED := ["PZ-QUIET-01", "PZ-QUIET-02", "PZ-MECH-04", "PZ-MECH-03", "PZ-MECH-05"]
## QA zone12-blockout-r1 С-3, С-5: these sources are in hand at the zone's start — the smoke must go through them
const MUST_SOURCE := ["PZ-MECH-04", "PZ-MECH-05"]

var shots_dir := ""
var main: Control
var _g: Node
var _fail: Array = []
var _shot_n := 0
var _lvl := ""
var _said := {}                 # lines queued or shown (a queue is cut by the next tap — the state notes only the shown)
var levels: Array = ["normal", "easy", "hard"]   # --levels=hard: one run for some levels (the lock is busy)
var lang := "ru"                                  # --lang=en: QA full-run r1 С-2 — the EN column of MECH-01 on hard


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--levels="):
			levels = Array(a.substr(9).split(",", false))
		elif a.begins_with("--lang="):
			lang = a.substr(7)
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
	root.get_texture().get_image().save_png("%s/z12_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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


## QA Н-7 + the director (48 dp): on the long-list screens every side button ≥ 96 × 96 px and the column in view
## without scrolling (hard: QUIET-01 «Приложить» + 4 discs, MECH-01 7 couplings + 7 wheels, MECH-03 6 controls).
func _column_fits(scr: Node, pz: String) -> void:
	await _frames(3)
	var n: Node = scr.side.get_parent()
	while n != null and not (n is ScrollContainer):
		n = n.get_parent()
	if n == null:
		return
	var sc := n as Control
	_expect(scr.side.get_combined_minimum_size().y <= sc.size.y + 1.0, "%s %s: the column fits without scrolling (%.0f of %.0f px)"
		% [pz, _lvl, scr.side.get_combined_minimum_size().y, sc.size.y])
	for b: Node in (scr.side as Node).find_children("*", "Button", true, false):
		var r := (b as Control).get_global_rect()
		_expect(r.size.x >= 96.0 and r.size.y >= 96.0, "%s %s: «%s» %.0f × %.0f px (≥ 96)" % [pz, _lvl, (b as Button).text, r.size.x, r.size.y])
		_expect(sc.get_global_rect().grow(1).encloses(r), "%s %s: «%s» in view" % [pz, _lvl, (b as Button).text])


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
	_expect(not srcs.is_empty() or not (pz in MUST_SOURCE), "%s %s: its source is in hand (%s)" % [pz, _lvl, scr.src_keys()])
	if srcs.is_empty():
		return                                      # the source not found in this run
	if pz == "PZ-MECH-05" and _lvl == "hard":
		_expect(not scr.src_attach_offered() and not srcs.any(func(id: String) -> bool: return scr.src_shown(id)),
			"PZ-MECH-05 hard: the tune from the notebook only (6.8)")
		return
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
	_g.settings["lang"] = lang
	_g.settings["text_speed"] = "instant"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	for lvl in levels:
		_lvl = lvl
		_said = {}
		_g.delete_save()
		await _zone12(lvl)
	_g.delete_save()
	print("SMOKE ZONE 12: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone12(lvl: String) -> void:
	var sp: Dictionary = (_g.data.raw["slice12"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-PASS-2"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 11» screen
	_g.autosave()
	main._continue()
	await _frames(5)
	var e11: Node = main._screen
	_expect(e11 != null and e11.get_script().get_global_name() == "EndScreen11", "«Продолжить» → «Конец зоны 11»")
	if e11 == null or not e11.has_signal("next_zone"):
		return
	var next_found := false
	for b: Node in e11.find_children("*", "Button", true, false):
		if (b as Button).text == _g.t("ui.next"):
			next_found = true
	_expect(next_found, "«Дальше» on «Конец зоны 11»")
	e11.next_zone.emit()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Дальше» goes on into zone 12")
	await create_timer(1.2).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-TOW-LANDING" and Zone12.in_zone(_g.state), "the lower landing (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z12-001") and _g.state.active_goals().has("G-50"), "«Дверь…»; G-50 (%s)" % str(_g.state.active_goals()))
	await _shot("landing")
	await _tap_hs(ex, "HS-TOW-HATCH")
	_expect(_heard("DLG-Z12-002"), "the hatch bolted from outside")
	# the door (QUIET-01) → the chamber → Tarn
	await _close_all(ex)
	await _tap_hs(ex, "HS-TOW-DOOR")
	await _frames(4)
	await _solve(ex, "PZ-QUIET-01")
	for i in 100:
		await create_timer(0.1).timeout
		if _g.state.has("ev." + Zone12.TARN) and not ex._busy:
			break
		await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-QUIET-1", "Clara walks into the chamber (%s)" % _g.state.vp)
	_expect(_g.state.has("ev." + Zone12.TARN) and _heard("DLG-QUIET-026"), "the scene with Tarn")
	_expect(_heard("DLG-QUIET-016") == (lvl != "hard") and _heard("DLG-QUIET-015-H") == (lvl == "hard"), "016 / 015-H by the level")
	_expect(_g.state.inventory.has("IT-SIGNET") and _g.state.clues.has("CL-BELL-HOUR") and _g.state.clues.has("CL-TARN-ASK"),
		"the signet and the cards of the scene")
	_expect(_g.state.active_goals().has("G-51"), "G-51 (%s)" % str(_g.state.active_goals()))
	await _shot("quiet")
	await _close_all(ex)
	await _tap_hs(ex, "HS-QUIET-BOWL")
	await _close_all(ex)
	await _tap_hs(ex, "HS-QUIET-WALL")
	await _frames(4)
	await _solve(ex, "PZ-QUIET-02")
	_expect(_g.state.clues.has("CL-LOCK-MODE"), "CL-LOCK-MODE")
	var card_txt: String = _g.t("card.cl_lock_mode")
	_expect(not card_txt.contains("{") and card_txt.contains(_g.t("pz.quiet02.act." + str(Zone12Puzzles.quiet02_answer(_g.data, lvl)[0][1]))),
		"the lock list filled «%s»" % card_txt)
	_expect(not _g.t("doc.clip001").contains("{found_at}"), "the cutting's time filled")
	await _talk(ex, "TARN", ["TARN12.felix", "TARN12.path"] + ([] if lvl == "hard" else ["TARN12.hint.lock"]))
	_expect(_heard("DLG-TARN12-001") and _heard("DLG-TARN12-010"), "Tarn's topics")
	if lvl != "hard":
		_expect(_heard("DLG-TARN12-021"), "the hint after the notes")
	# up into the mechanism room
	await _tap_exit(ex, "VP-TOW-LANDING")
	await _tap_exit(ex, "VP-MECH-1")
	# QA Н-2: the first tap on the stair is Clara's look up it, on the landing; the next one goes up
	_expect(_g.state.vp == "VP-TOW-LANDING" and _heard("DLG-Z12-004"), "the stair: the line on the landing (%s)" % _g.state.vp)
	await _tap_exit(ex, "VP-MECH-1")
	_expect(_g.state.vp == "VP-MECH-1" and _heard("DLG-MECH-001"), "the mechanism room (%s)" % _g.state.vp)
	await _shot("mech")
	await _tap_hs(ex, "HS-MECH-SETDIAL")
	_expect(_heard("DLG-MECH-040") and _screen(ex, "PZ-MECH-04") == null, "the clock before the drive")
	await _tap_hs(ex, "HS-MECH-GRATE")
	_expect(_heard("DLG-MECH-060"), "the grate shut")
	await _tap_hs(ex, "HS-MECH-FRAME")
	await _frames(4)
	await _solve(ex, "PZ-MECH-01")
	_expect(_g.state.clues.has("CL-MECH-RUN"), "CL-MECH-RUN")
	await _close_all(ex)
	_g.state.give("IT-HOOK-POLE")                     # PIER-02 (zone 7) — the start point keeps the bag of zone 11
	await _tap_hs(ex, "HS-MECH-HIGHLEVER")
	await _frames(4)
	await _solve(ex, "PZ-MECH-02", false)
	_expect(_g.state.clues.has("CL-MODE-LEVER"), "CL-MODE-LEVER")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MECH-SETDIAL")
	await _frames(4)
	await _solve(ex, "PZ-MECH-04")
	_expect(_g.state.clues.has("CL-BELLS-ARMED"), "CL-BELLS-ARMED")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MECH-KEYS")
	_expect(_heard("DLG-MECH-050") and _screen(ex, "PZ-MECH-05") == null, "the bells before the lock")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MECH-PANEL")
	await _frames(4)
	await _solve(ex, "PZ-MECH-03")
	_expect(_g.state.clues.has("CL-LOCK-SET") and _g.state.active_goals().has("G-52"), "CL-LOCK-SET; G-52")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MECH-KEYS")
	await _frames(4)
	await _solve(ex, "PZ-MECH-05")
	for i in 60:
		await create_timer(0.1).timeout
		if not ex._busy:
			break
		await _skip_scenes(ex)
	_expect(_g.state.has("ev." + Zone12.BELLS) and _g.state.gate_open("GT-P39"), "the bells: П39 up")
	_expect(_heard("DLG-Z12-011"), "the grate goes up")
	await _shot("p39_open")
	await _close_all(ex)
	await _tap_hs(ex, "HS-MECH-GRATE")
	var card: Node = await _p39_card(ex)
	_expect(card != null, "the window «Всё ли собрано?»")
	if card != null and lvl == "hard":
		_press(card, _g.t("UI-P39-CHECK-06"))         # «Ещё не сейчас»
		await _frames(4)
		_expect(main._screen == ex and not _g.state.has("ev." + Zone12.END), "«Ещё не сейчас»: the zone goes on")
		await _close_all(ex)
		await _tap_hs(ex, "HS-MECH-GRATE")
		card = await _p39_card(ex)
	if card != null:
		_press(card, _g.t("UI-P39-CHECK-05"))
	for i in 100:
		await create_timer(0.1).timeout
		if not is_instance_valid(ex) or main._screen != ex:
			break
	await _frames(5)
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen12", "«Конец зоны 12»")
	await _shot("end12")
	var stats := Zone12.end_stats(_g.state)
	_expect(stats["puzzles"] == 7 and stats["puzzles_total"] == 7, "puzzles %s" % str(stats))
	_expect(_g.load_game() and _g.state.has("ev." + Zone12.END) and _g.state.slice_ended, "the save after the end")


func _p39_card(ex: Node) -> Node:
	await _frames(4)
	for c in ex._overlays.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == "Overlay" and not c.is_queued_for_deletion():
			for b: Node in c.find_children("*", "Button", true, false):
				if (b as Button).text == _g.t("UI-P39-CHECK-05"):
					await _shot("p39_confirm")
					return c
	return null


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
	if pz in WIDE:
		await _column_fits(scr, pz)
	await _shot(pz + "_open")
	if pz in SOURCED:
		await _sources(scr, pz)
	if pz == "PZ-MECH-05" and _lvl == "hard":
		scr.board.queue_redraw()                      # the director after QA r2: the plate's mark readable on a phone
		await _frames(3)
		var br := Rect2(Vector2.ZERO, scr.board.size)
		_expect(scr.plate_font >= 24 and br.encloses(scr.plate_rect),
			"PZ-MECH-05 hard: the «лестница» mark %d px (≥ 24), the plate %s inside the board %s" % [scr.plate_font, scr.plate_rect, br])
	if pz == "PZ-MECH-04" and scr.src_shown("DOC-CLIP-001"):
		var ct: String = scr.clip_text()                # QA r2 С-3: the cutting itself beside the clock, its time filled
		_expect(not ct.contains("{") and ct.length() > 60, "PZ-MECH-04 %s: the cutting's text beside it «%s»" % [_lvl, ct.left(50)])
	var m: Variant = Zone12Puzzles.mistake(_g.data, pz, _lvl)
	if mistake and m != null:
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
		if _lvl != "easy":
			_expect(str(scr.input) == str(scr._fresh()), "%s %s: the sheet cleared after the mistake (%s)" % [pz, _lvl, str(scr.input)])
		_expect(scr.locked() == (_lvl != "easy"), "%s %s: the pause after a mistake only on normal / hard" % [pz, _lvl])
		await _wait_unlock(scr)
	var sol: Variant = Zone12Puzzles.solution(_g.data, pz, _lvl)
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
	if not pz in NO_REACTION:
		_expect(tx["reaction"] != "" and not tx["reaction"].contains("{"), "%s: Clara's reaction «%s»" % [pz, tx["reaction"]])
		_expect(tx["logic"] != "" and not tx["logic"].contains("{"), "%s: «Почему»: %s" % [pz, tx["logic"]])
	await _shot(pz + "_solved")
	scr._continue.call()
	await create_timer(0.6).timeout
	if is_instance_valid(ex):                     # PASS-05 on easy: the zone may end right away
		await _skip_scenes(ex)
	_expect(_g.state.is_solved(pz), "%s: solved in the state" % pz)


func _press(card: Node, text: String) -> void:
	for b: Node in card.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_expect(false, "the button «%s» on the card" % text)
