extends SceneTree
## Zone 7 smoke run (slice-07-spec v0.2, decision 55): the real screens of day two before supper, to the supper of day
## 2 (the entry of zone 8; «Конец зоны 7» only in a build without zone 8), on every level.
## From a save made at the end of zone 6 (slice_07.yaml debug test_starts z7_enter): «Продолжить» →
## the library: Ida takes the tray (DLG-Z7-001…003) → the hall at four (DLG-Z7-004) → a maker's plate (Ф-IV-2) → the
## workshop: the drive drawing and the doorman (WORK-04, the anchor key) → the jetty: the boathouse (П06) → the hoist
## (PIER-02, the hooked pole), the corner of the coat (PIER-03) → the gallery: the hatch (ARCH-01, П30) → the archive:
## the chest (ARCH-02), the skylight (ARCH-03) → Ida's room: the fragment stays with her (EV-FRAG-IDA) → the gallery:
## Martha's bell (SUPPER2) → the supper of day 2 → zone 8.
## The branches by level:
##   normal — the plate in the hall clock; every bonus and the fork (PIER-04, ARCH-04, ARCH-05 at the fountain): supper without a card;
##   easy   — the plate on Midnight (Felix in the study); no bonus: the confirm card, «Остаться», Martha rings again;
##   hard   — Ida's gear cards (the bottom of the drawing), the unmarked weight in the inventory, the plate on Midnight,
##            Felix's «Мансарда» after the hatch, ARCH-04 (Ф-IV-1), ARCH-05 on two photos (a mistake, then the door);
##            the confirm card, «Ужинать».
## Every puzzle screen: its layout on 1600 × 720 (the board and every button inside the screen, buttons ≥ 64 px high),
## one typical mistake and its reaction (where it has one), then solved; the searches by taps on the real board.
##   headless:     godot --headless --path game -s res://tests/smoke_zone7.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone7.gd -- --shots=/abs/dir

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
	root.get_texture().get_image().save_png("%s/z7_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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


## The real layout of a zone-7 screen on the phone frame (1600 × 720 logical = 2340 × 1080): the board inside the screen,
## every button of the side column inside its width and tall enough to tap, the check button inside the screen.
func _layout(scr: Node, pz: String) -> void:
	await _frames(3)
	var vr: Rect2 = scr.get_viewport_rect()
	var b: Rect2 = (scr.board as Control).get_global_rect()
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
	if pz == "PZ-ARCH-04":
		await _stove(scr)                               # the scraps first: the mistake is a field of the comparison
	var m: Variant = Zone7Puzzles.mistake(_g.data, pz, _lvl)
	if mistake and m != null and not (pz == "PZ-ARCH-03" and _lvl == "easy"):
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		if pz != "PZ-ARCH-01":
			scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
		await _wait_unlock(scr)
	match pz:
		"PZ-PIER-03":
			await _search(scr, Zone7Puzzles.pier03_targets(scr._v))
		"PZ-ARCH-05":
			if Zone7Puzzles.arch05_answer_one(scr._v):
				_expect(_heard("FB-ARCH05-OLD"), "ARCH-05 hard: a difference the late photo has — «на снимке … уже так»")
				scr.set_tab("late")
				await _shot(pz + "_late_tab")
				scr.set_tab("old")
				await _tap_board(scr, scr.spot_pos(str(scr._v["answer"])))    # one mark on the door, then «Ответить»
				_expect(Array(scr.input["mark"]).size() == 2, "ARCH-05 hard: the mark by a tap")
				scr._action.pressed.emit()
			else:
				await _search(scr, Zone7Puzzles.arch05_needed(scr._v))
		"PZ-PIER-04":
			for c in Zone7Puzzles.pier04_waypoints(scr._v):
				await _tap_board(scr, scr.cell_pos(c))
			_expect(Array(scr.input["path"]).size() == Zone7Puzzles.pier04_waypoints(scr._v).size(), "PIER-04: the marks by taps")
			scr.check()
		_:
			scr.set_answer(Zone7Puzzles.solution(_g.data, pz, _lvl))
			if not scr._done:
				scr.check()
	await _frames(3)
	_expect(scr._done, "%s: solved on its screen (%s)" % [pz, str(scr.input)])
	if not scr._done:
		scr.close()
		return
	await _finish(ex, scr, pz)


## The search screens by taps on the board: a decoy finds nothing, every target by its place.
func _search(scr: Node, targets: Array) -> void:
	var dec: Array = scr._v.get("decoys", [])
	var g: Dictionary = scr._v.get("guess", {})
	if scr.pz == "PZ-PIER-03" and DisplayServer.get_name() != "headless":   # the picture shows (a drawn texture freed → white)
		await _frames(2)
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var rr: Rect2 = scr._search_rect()
		var sum := 0.0
		for i in 5:
			for j in 5:
				var f := Vector2(0.3 + i * 0.1, 0.3 + j * 0.1)
				sum += img.get_pixelv(Vector2i(scr.board.get_global_transform() * (rr.position + f * rr.size))).v
		_expect(sum / 25.0 < 0.85, "PIER-03: the painting shows, not a blank sheet (%.2f)" % (sum / 25.0))
	if scr.pz == "PZ-PIER-03" and not g.is_empty():         # decision 70a: 5 empty taps in a row → a pause, no mistake
		var errs := int(_g.state.stats_for(scr.pz)["errors"])
		var r0: Rect2 = scr._search_rect()
		for i in int(g["taps"]):
			scr.tap_board(r0.position + Vector2(0.97, 0.06) * r0.size)
		await _frames(3)
		_expect(scr.locked() and _heard("FB-PIER03-GUESS") and int(_g.state.stats_for(scr.pz)["errors"]) == errs,
			"PIER-03: guessing taps → a pause and «%s», no mistake" % "FB-PIER03-GUESS")
		_expect(scr.card_visible() and str(scr._card_body.text) == _g.line("FB-PIER03-GUESS"),
			"PIER-03: Clara's thought on the bottom card, not in the narrow column (QA r2)")
		_expect(int(scr.input["guess"]["step"]) == 1, "PIER-03: the next pause grows (step %s)" % scr.input["guess"]["step"])
		await _shot("PZ-PIER-03_guess_pause")
		await _wait_unlock(scr)
	if not dec.is_empty():
		var r: Rect2 = scr._search_rect()
		await _tap_board(scr, r.position + Vector2(float(dec[0][0]) * r.size.x, float(dec[0][1]) * r.size.y))
		_expect(Array(scr.input["found"]).is_empty(), "%s: a decoy is not a find" % scr.pz)
	for t in targets:
		if scr._done:
			break
		await _tap_board(scr, scr.spot_pos(str(t)))
	if scr.pz == "PZ-PIER-03":
		_expect(_heard("DLG-SHED-033"), "PIER-03: the water gate seen (DLG-SHED-033)")
		# QA paint r1 Б-1: the painted corner, whole on the board; the silhouettes of every target in the side column
		var r: Rect2 = scr._search_rect()
		_expect(Rect2(Vector2.ZERO, scr.board.size).encloses(r) and absf(r.size.x / r.size.y - 1600.0 / 720.0) < 0.02
			and r.size.y >= 360.0, "PIER-03: the painted corner on the board (%s in %s)" % [r, scr.board.size])
		# (by its shape, not its class: the screen's script can't be named here — it needs the Game autoload to compile)
		var sil: Array = scr.side.get_children().filter(func(c: Node) -> bool: return c.has_method("_sign") and "targets" in c)
		_expect(sil.size() == 1 and Array(sil[0].targets).size() == targets.size(),
			"PIER-03: the list of silhouettes (%d)" % targets.size())


## ARCH-04: the scraps (turned upright, the foreign ones put aside) — the magnet takes them into the invoice.
func _stove(scr: Node) -> void:
	for s in Zone7Puzzles.arch04_scraps(scr._v):
		var k := str(s["id"])
		while int(scr.input["rot"][k]) != 0:
			scr.input["rot"][k] = posmod(int(scr.input["rot"][k]) + 90, 360)
		if bool(s["foreign"]):
			scr.input["aside"].append(k)
	scr.check()                                         # the magnet: assembled → stage 2
	await _frames(3)
	_expect(int(scr.input["stage"]) == 2 and _heard("DLG-ARCH-041"), "ARCH-04: the scraps make the invoice")
	await _layout(scr, "PZ-ARCH-04")
	await _shot("stove_compare")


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
		await _zone7(lvl)
	_g.delete_save()
	print("SMOKE ZONE 7: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone7(lvl: String) -> void:
	var sp: Dictionary = (_g.data.raw["slice7"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-LIB-1"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 6» screen of an earlier build
	_g.autosave()
	main._continue()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Продолжить» goes on into zone 7")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-LIB-1" and Zone7.in_zone(_g.state), "the library, zone 7 (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z7-003") and not _g.state.has(Zone7.ENTRY_UNSEEN), "Ida takes the tray (DLG-Z7-001…003)")
	_expect(_g.state.active_goals().has("G-24"), "G-24 «Привратник»")
	_expect(NpcLogic.where(_g.state, "IDA") == "room7" and NpcLogic.where(_g.state, "FELIX") == "study7",
		"Ida in her room, Felix in the study (%s, %s)" % [NpcLogic.where(_g.state, "IDA"), NpcLogic.where(_g.state, "FELIX")])
	await _shot("library")
	await _move(ex, "VP-HALL-1")
	_expect(_heard("DLG-Z7-004") and Zone7.clock_hour(_g.state) == 16, "the hall at four (DLG-Z7-004)")
	_expect(PatchLayers.shown(_g.state, "clock_16") and not PatchLayers.shown(_g.state, "clock_13")
		and not PatchLayers.shown(_g.state, "clock_22"), "the hall clock layer at four only")
	# Ф-IV-2: the maker's plate — in the hall clock (normal) or on Midnight with Felix in the study (easy, hard)
	if lvl == "normal":
		await _doc(ex, "HS-HALL-CLOCK", "DOC-MAKER-PLATE")
		_expect(_heard("DLG-HALL-Z7-MECH-B"), "the hall plate first: «табличка фабрики» (-B)")
	else:
		await _walk(ex, ["VP-CORR-1", "VP-STUDY-1"])
		await _talk(ex, "FELIX", ["FELIXSTUDY.papers", "FELIXSTUDY.shed"])
		_expect(_heard("DLG-FELS-021"), "Felix: the spares were taken to the workshop")
		await _doc(ex, "HS-STUDY-MIDNIGHT", "DOC-MAKER-PLATE")
		_expect(_heard("DLG-STUDY-Z7"), "«Не при нём» — the punched card stays in the bag")
		_expect(_g.state.inventory.has("IT-PUNCH-CARD") and not _g.state.is_solved("PZ-STUDY-05"), "Midnight waits for zone 8")
		await _walk(ex, ["VP-CORR-1", "VP-HALL-1"])
	_expect(_g.state.clues.has("CL-PATENT-NO"), "CL-PATENT-NO")
	# hard: the bottom of the drive drawing is on Ida's gear cards on her desk
	if lvl == "hard":
		await _walk(ex, ["VP-GAL-1", "VP-IDA-1"])
		_expect(not _g.state.has("ev." + Zone7.FRAG), "no fragment scene before ARCH-03")
		await _talk(ex, "IDA", [])
		_expect(_heard("DLG-IDADOOR-Z7"), "Ida: «Мне нужно побыть одной»")
		await _close_all(ex)
		await _tap_hs(ex, "HS-IDA-DESK")
		var cu: Node = _find(ex, "CloseupScreen")
		_expect(cu != null and Interactions.children_of(_g.state, "HS-IDA-DESK").any(func(c): return c["id"] == "gearcards"),
				"Ida's desk: the gear cards on the close-up")
		# QA z7 r1 Б-1: the cards are seen (the layer ida_gearcards) and a finger on them opens them — no direct call
		_expect(PatchLayers.shown(_g.state, "ida_gearcards"), "hard: the gear cards layer on Ida's desk")
		if cu:
			var gc: Dictionary = Interactions.children_of(_g.state, "HS-IDA-DESK").filter(func(c): return c["id"] == "gearcards")[0]
			var touch := InputEventScreenTouch.new()
			touch.pressed = true
			touch.position = cu.child_circle(gc)[0]
			cu._layer.gui_input.emit(touch)
			await _frames(4)
			await _shot("ida_gearcards")
		_expect(_g.state.documents.has("DOC-IDA-GEARCARDS"), "Ida's gear cards read by a tap on them")
		await _close_all(ex)
		await _walk(ex, ["VP-GAL-1", "VP-HALL-1"])
	# the workshop: the drawing, the doorman
	await _move(ex, "VP-ALLEY-1")
	await _tap_hs(ex, "HS-ALLEY-GARDENGATE")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-WORK-0", "the garden gate leads to the workshop yard (%s)" % _g.state.vp)
	await _move(ex, "VP-WORK-1")
	_expect(PatchLayers.shown(_g.state, "automaton_tray"), "the tray on the shelf by the doorman")
	await _close_all(ex)
	await _tap_hs(ex, "HS-WORK-DRIVE")
	_expect(_g.state.documents.has("DOC-WORK-DRIVE-NOTE"), "the rule in the margin (DOC-WORK-DRIVE-NOTE)")
	_expect(_heard("DLG-WORK-125") == (lvl == "hard"), "hard: «Низ чертежа оторван»")
	await _close_all(ex)
	await _tap_hs(ex, "HS-WORK-AUTOMATON")
	var cua: Node = _find(ex, "CloseupScreen")
	_expect(cua != null and str(cua.puzzle) == "PZ-WORK-04" and _heard("DLG-WORK-121"), "the doorman: «Собрать привод»")
	await _close_all(ex)
	await _solve(ex, "PZ-WORK-04")
	_expect(_heard("FB-WORK04-E" if lvl == "easy" else "FB-WORK04-N"), "the drive's feedback by level")
	_expect(_g.state.inventory.has("IT-ANCHOR-KEY") and _g.state.active_goals().has("G-25"), "the anchor key; G-25")
	_expect(PatchLayers.shown(_g.state, "automaton_arm_up") and not PatchLayers.shown(_g.state, "automaton_tray"), "the arm is up")
	# the jetty: the boathouse (П06)
	await _walk(ex, ["VP-WORK-0", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"])
	await _shot("pier_shed_door")
	await _tap_exit(ex, "VP-SHED-1")
	_expect(_g.state.vp == "VP-SHED-1" and _g.state.gate_open("GT-P06"), "П06: the anchor key opens the boathouse (%s)" % _g.state.vp)
	_expect(not _g.state.inventory.has("IT-ANCHOR-KEY") and _heard("DLG-PIER-Z7-001"), "the key stays in the lock")
	_expect(_heard("DLG-SHED-001") and PatchLayers.shown(_g.state, "shed_open"), "the boathouse inside; shed_open")
	_expect(_g.state.questions.has("Q-SHED") and not _g.state.open_questions().has("Q-SHED"), "Q-SHED closed by the key")
	await _shot("shed")
	if lvl == "hard":
		await _doc(ex, "HS-SHED-CHEST", "DOC-SHED-INVENTORY")
	await _close_all(ex)
	await _tap_hs(ex, "HS-SHED-HOIST")
	await _solve(ex, "PZ-PIER-02")
	var fb: String = {"easy": "FB-PIER02-E", "normal": "FB-PIER02-LIGHT", "hard": "FB-PIER02-N"}[lvl]
	_expect(_heard(fb), "the hoist's feedback %s" % fb)
	_expect(_g.state.inventory.has("IT-HOOK-POLE"), "the hooked pole")
	await _close_all(ex)
	await _tap_hs(ex, "HS-SHED-SEARCH")
	await _solve(ex, "PZ-PIER-03", false)
	_expect(_g.state.clues.has("CL-COAT-SHED") and _g.state.clues.has("CL-WATERGATE"), "CL-COAT-SHED, CL-WATERGATE (LL-5)")
	if lvl == "normal":
		await _close_all(ex)
		await _tap_hs(ex, "HS-SHED-MAP")
		await _solve(ex, "PZ-PIER-04", false)
		_expect(_g.state.clues.has("CL-SHALLOW"), "CL-SHALLOW (bonus)")
	# the gallery: the hatch (П30)
	await _tap_exit(ex, "VP-PIER-1")
	_expect(_g.state.vp == "VP-PIER-1", "out of the boathouse")
	await _walk(ex, ["VP-PATH-1", "VP-ALLEY-2", "VP-ALLEY-1", "VP-HALL-1", "VP-GAL-1"])
	await _close_all(ex)
	await _tap_hs(ex, "HS-GAL-HATCH")
	await _solve(ex, "PZ-ARCH-01")
	_expect(_heard("FB-ARCH01-N"), "a wrong thing to the hatch: FB-ARCH01-N")
	_expect(_g.state.gate_open("GT-P30") and PatchLayers.shown(_g.state, "hatch_open"), "П30: the ladder is down")
	_expect(_g.state.inventory.has("IT-HOOK-POLE"), "the pole stays in the bag (act VI)")
	await _frames(3)
	_expect(not ex.pano.hotspots.any(func(h: Dictionary) -> bool: return str(h["id"]) == "HS-GAL-HATCH"),
		"the open hatch is no longer a touch point, it is the exit mark")
	# QA zone 7 paint r2 (3): turned to Ida's door and the stairs (139° / 151°), their labels never cover each other
	await _close_all(ex)
	ex.pano.look_at_angles(145.0, -6.0)
	await _frames(3)
	var bs: Array = []
	for e in ex.pano.exits:
		var mp: Dictionary = ex.pano.mark_pos(e)
		if mp["visible"]:
			bs.append(ex.pano.mark_bounds(mp["pos"], e))
	var hit := false
	for i in bs.size():
		for j in range(i + 1, bs.size()):
			hit = hit or (bs[i] as Rect2).intersects(bs[j])
	_expect(bs.size() >= 2 and not hit, "the gallery: the exit marks and labels apart (%d on screen)" % bs.size())
	await _shot("gallery_exits")
	await _tap_exit(ex, "VP-ARCH-1")
	_expect(_g.state.vp == "VP-ARCH-1" and _heard("DLG-ARCH-001"), "the archive (%s)" % _g.state.vp)
	await _shot("archive")
	await _close_all(ex)
	await _tap_hs(ex, "HS-ARCH-CHEST")
	_expect(_heard("DLG-ARCH-021"), "the chest with the patent number known (DLG-ARCH-021)")
	await _solve(ex, "PZ-ARCH-02")
	await _close_all(ex)
	await _tap_hs(ex, "HS-ARCH-SKYLIGHT")
	await _solve(ex, "PZ-ARCH-03")
	_expect(_g.state.clues.has("CL-COAUTHOR") and _g.state.snapshots.has("SNAP-ARCH-PATENT"), "CL-COAUTHOR, the snapshot")
	_expect(_g.state.active_goals().has("G-28"), "G-28 «Ида»")
	if lvl != "easy":
		await _close_all(ex)
		await _tap_hs(ex, "HS-ARCH-STOVE")
		await _solve(ex, "PZ-ARCH-04")
		_expect(_g.state.clues.has("CL-ALTERED-INVOICE"), "CL-ALTERED-INVOICE (Ф-IV-1)")
	await _close_all(ex)
	await _tap_hs(ex, "HS-ARCH-PHOTOS")
	_expect(_g.state.snapshots.has("SNAP-ARCH-TOWER-OLD"), "the old photograph of the tower")
	_expect(_g.state.snapshots.has("SNAP-ARCH-TOWER-LATE") == (lvl == "hard"), "the later photograph only on hard")
	await _close_all(ex)
	await _tap_exit(ex, "VP-GAL-1")
	_expect(_g.state.vp == "VP-GAL-1", "down the ladder (%s)" % _g.state.vp)
	if lvl == "hard":
		await _move(ex, "VP-HALL-1")
		await _walk(ex, ["VP-CORR-1", "VP-STUDY-1"])
		await _talk(ex, "FELIX", ["FELIXSTUDY.archive"])
		_expect(_heard("DLG-FELS-031"), "Felix on the attic after the hatch: «ничего интересного»")
		await _walk(ex, ["VP-CORR-1", "VP-HALL-1", "VP-GAL-1"])
	if lvl != "easy":
		# the bonus ARCH-05 (6.9 v0.3): the photograph against the tower from the fountain
		await _move(ex, "VP-ALLEY-1")
		await _close_all(ex)
		await _tap_hs(ex, "HS-ALLEY-TOWER")
		await _solve(ex, "PZ-ARCH-05", lvl == "hard")
		_expect(_g.state.clues.has("CL-TOWER-DOOR"), "CL-TOWER-DOOR (bonus)")
		_expect(_heard("DLG-ARCH-052-H" if lvl == "hard" else "DLG-ARCH-052"), "ARCH-05: the ending line of the level")
		await _move(ex, "VP-GAL-1")
	# Ida's room: the fragment stays with her overnight
	await _close_all(ex)
	await _quiet(ex)
	ex._move_to("VP-IDA-1", [])
	for i in 300:
		var sc: Node = ex.scene if is_instance_valid(ex) else null
		if sc != null and is_instance_valid(sc):
			if i == 6:
				await _shot("fragment_scene")
			sc.box._advance()                     # the scene: read every line (not skipped)
		elif _g.state.has("ev." + Zone7.FRAG) and not ex._busy:
			break
		await create_timer(0.05).timeout
	await _frames(5)
	_expect(_g.state.has("ev." + Zone7.FRAG) and _heard("DLG-FRAGI-010"), "EV-FRAG-IDA: every line")
	_expect(not _g.state.inventory.has("IT-BLUEPRINT-FRAG") and _g.state.snapshots.has("SNAP-BLUEPRINT"), "the sheet with Ida, the copy with Clara")
	_expect(PatchLayers.shown(_g.state, "frag_on_ida_desk"), "the fragment under her lamp")
	# the gallery: Martha's bell → supper
	await _close_all(ex)
	await _quiet(ex)
	ex._move_to("VP-GAL-1", [])
	await create_timer(1.0).timeout
	_expect(NpcLogic.where(_g.state, "MARTHA") == "gal7", "Martha with the bell in the gallery (%s)" % NpcLogic.where(_g.state, "MARTHA"))
	await _drive_dialog(ex, [], "MARTHA_supper")
	_expect(_heard("DLG-SUPPER2-003"), "Clara: «После ужина кабинет опустеет»")
	if lvl != "normal":
		var card: Node = await _confirm_card(ex)
		_expect(card != null, "bonuses left: the confirm card")
		if card != null and lvl == "easy":
			_press(card, _g.t("UI-END7-07"))      # «Остаться»
			await _frames(4)
			_expect(main._screen == ex and not _g.state.has("ev." + Zone7.END), "«Остаться»: the game goes on")
			await _move(ex, "VP-HALL-1")
			await _close_all(ex)
			await _quiet(ex)
			ex._move_to("VP-GAL-1", [])
			await create_timer(1.0).timeout
			await _drive_dialog(ex, [], "MARTHA_supper2")
			card = await _confirm_card(ex)
		if card != null:
			_press(card, _g.t("UI-END7-06"))      # «Ужинать»
	await create_timer(1.6).timeout
	await _skip_scenes(ex)
	await create_timer(1.0).timeout
	# decision 55: no «Конец зоны 7» screen — the supper of day 2 over its frame, then the dining room of zone 8
	_expect(main._screen == ex and Zone8.in_zone(_g.state) and _g.state.vp == "VP-DIN-1",
		"the supper of day 2 → zone 8, the dining room (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z8-001") and not _g.state.has(Zone8.ENTRY_UNSEEN), "«Восемь…» (DLG-Z8-001)")
	await _shot("zone8_entry")
	var stats := Zone7.end_stats(_g.state)
	var want: int = {"normal": 9, "easy": 6, "hard": 8}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 9, "puzzles %s (want %d)" % [str(stats), want])
	_expect(_g.load_game() and _g.state.has("ev." + Zone7.END) and not _g.state.slice_ended and Zone8.in_zone(_g.state),
		"the save after the end of zone 7 is in zone 8")


func _confirm_card(ex: Node) -> Node:
	await _frames(4)
	for c in ex._overlays.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == "Overlay" and not c.is_queued_for_deletion():
			for b: Node in c.find_children("*", "Button", true, false):
				if (b as Button).text == _g.t("UI-END7-06"):
					await _shot("supper_confirm")
					return c
	return null


func _press(card: Node, text: String) -> void:
	for b: Node in card.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_expect(false, "the button «%s» on the card" % text)
