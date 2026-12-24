extends SceneTree
## Zone 6 smoke run (slice-06-spec v0.3, decision 55): the real screens of the afternoon of day two, to «Конец зоны 6»,
## on every level. From a save made at the end of zone 5 (slice_06.yaml debug test_starts z6_enter): «Продолжить» →
## the hall at one o'clock, Martha's talk (AFTN) → the gallery: Martha unlocks Ida's door (П25) → Ida's room: the
## chest (the tray, the tag), the bedside (the notebook, the photo), the sewing box, Martha's topic → the catalogue
## (IDA-01) → out of the room (Martha stays to finish) → the workshop: the cabinet (WORK-05: the drawer and the rings,
## F3, the light table) → the window (IDA-03) → the board (CASE-03) → the library: Ida's confession → «Конец зоны 6».
## The branches of Ф-III-1 (spec 11.2 п. 1) by level:
##   normal — the letters (IDA-02) in Ida's room;
##   easy   — the chapel plaque already solved in zone 5 (CHAP-04 in the save);
##   hard   — the chapel plaque now, in zone 6 (the chapel stays open).
## Every puzzle screen with one typical mistake and its reaction (where it has one), then solved.
##   headless:     godot --headless --path game -s res://tests/smoke_zone6.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone6.gd -- --shots=/abs/dir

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
	root.get_texture().get_image().save_png("%s/z6_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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


func _quiet(ex: Node) -> void:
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
	await _frames(4)


func _tap_hs(ex: Node, hs: String) -> void:
	await _quiet(ex)
	ex._on_tapped({"type": "hotspot", "id": hs})
	await _frames(4)


## The talk now open (or opened by a tap): every line, the topic `tid` if given, then the farewell.
func _drive_dialog(ex: Node, tid: String, who: String) -> void:
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null, "the talk with %s opens" % who)
	if dlg == null:
		return
	await _shot("talk_" + who)
	var chose := tid == ""
	for guard in 300:
		if not is_instance_valid(dlg) or not dlg.is_inside_tree():
			break
		var box: Node = dlg.box()
		if box:
			box._advance()
		elif dlg.state == "menu":
			if not chose:
				_expect(dlg.menu_topics().has(tid), "%s: topic %s on the menu (%s)" % [who, tid, str(dlg.menu_topics())])
				dlg.choose(tid)
				chose = true
			else:
				dlg.say_farewell()
		await create_timer(0.05).timeout
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(not is_instance_valid(ex) or ex.dialog == null, "the talk with %s is over" % who)


func _talk(ex: Node, npc: String, tid: String) -> void:
	await _close_all(ex)
	await _quiet(ex)
	ex.talk_to(npc)
	await _drive_dialog(ex, tid, npc)


func _closeup(ex: Node, hs: String) -> Node:
	await _close_all(ex)
	await _tap_hs(ex, hs)
	var cu: Node = _find(ex, "CloseupScreen")
	_expect(cu != null, "%s: the close-up" % hs)
	await _shot(hs)
	return cu


func _child(ex: Node, hs: String, cid: String) -> void:
	var cu: Node = await _closeup(ex, hs)
	if cu == null:
		return
	ex._on_child(cu, hs, cid)
	await _frames(4)
	_strip_clear_of_document(ex)
	await _shot(hs + "_" + cid)
	await _close_all(ex)


static func _bare(t: String) -> String:
	var out := ""
	for ch in t.strip_edges().to_lower():
		if not ch in ".,!?…:;«»\"' ":
			out += ch
	return out


## QA r2 Н-4: Clara's line over a document keeps off its text (Ida's notebook: the last line «Музыканта» was under it).
func _strip_clear_of_document(ex: Node) -> void:
	var n: int = ex._overlays.get_child_count()
	var dv: Node = ex._overlays.get_child(n - 1) if n > 0 else null
	if dv == null or not "doc_id" in dv or ex.current_line().is_empty() or not ex._sub_panel.visible or ex._sub_panel.modulate.a <= 0.0:
		return
	var room: Control = dv.find_child("StripRoom", true, false)
	_expect(room != null, "a document keeps room for the line strip")
	if room == null:
		return
	var body: Control = room.get_parent().get_child(room.get_index() - 1)
	var sc: Node = room.get_parent()
	while sc != null and not sc is ScrollContainer:
		sc = sc.get_parent()
	var view: Rect2 = (sc as Control).get_global_rect() if sc != null else room.get_parent().get_parent().get_global_rect()
	if body.get_global_rect().end.y <= view.end.y:                  # the whole text in view, not scrolled
		_expect(ex._sub_panel.get_global_rect().position.y >= body.get_global_rect().end.y - 1,
			"%s: the line strip below the text (%s / %s)" % [dv.doc_id, ex._sub_panel.get_global_rect(), body.get_global_rect()])


func _screen(ex: Node, pz: String) -> Node:
	for c in ex._overlays.get_children():
		if "pz" in c and c.pz == pz and not c.is_queued_for_deletion():
			return c
	return null


func _own() -> Callable:
	return Zone4.owned_fn(_g.state)


## QA zone 6 r2 Н-1: a solved puzzle opened again (`opener` opens it) is only read — the solved answer on the board,
## no second «верная попытка», no reward or solve card, and Back closes it without «решено» (Clara does not repeat
## her conclusion).
func _reopen_solved(ex: Node, pz: String, opener: Callable) -> void:
	var att := int(_g.state.stats_for(pz)["attempts"])
	var lines: int = _g.state.flags.keys().filter(func(k: String) -> bool: return k.begins_with("line.")).size()
	await opener.call()
	await _frames(4)
	var scr: Node = _screen(ex, pz)
	_expect(scr != null, "%s: opens again" % pz)
	if scr == null:
		return
	var emitted := [0]
	scr.solved.connect(func(_p: String) -> void: emitted[0] += 1)
	_expect(scr.reviewing and scr._done and not scr._continue.is_valid() and scr.reward_view == null
			and not scr.card_visible(), "%s: opened again only to read (no solve card, nothing to take)" % pz)
	await _shot(pz + "_reopened")
	_expect(scr.on_back(), "%s: Back is handled" % pz)
	await _frames(4)
	_expect(_screen(ex, pz) == null, "%s: Back closes the solved screen" % pz)
	_expect(emitted[0] == 0, "%s: Back does not report «решено» again" % pz)
	_expect(int(_g.state.stats_for(pz)["attempts"]) == att, "%s: no second correct attempt (%d → %d)"
			% [pz, att, int(_g.state.stats_for(pz)["attempts"])])
	var lines2: int = _g.state.flags.keys().filter(func(k: String) -> bool: return k.begins_with("line.")).size()
	_expect(lines2 == lines, "%s: no line said again (%d new)" % [pz, lines2 - lines])
	await _close_all(ex)


func _wait_unlock(scr: Node) -> void:
	for i in 300:                               # the mechanism pauses after a wrong check (3 → 6 → 10 s)
		if not scr.locked():
			break
		await create_timer(0.05).timeout


## A screen already open (or opened from «Дело»): one typical mistake, then the answer; the reward and the card.
func _solve(ex: Node, pz: String, mistake: bool = true) -> void:
	var scr: Node = _screen(ex, pz)
	if scr == null:
		ex.open_puzzle(pz)
		await _frames(4)
		scr = _screen(ex, pz)
	_expect(scr != null, "%s: the screen opens" % pz)
	if scr == null:
		return
	await _shot(pz + "_open")
	if pz == "PZ-IDA-01":
		await _catalogue_layout(scr)
	elif pz == "PZ-IDA-02":
		await _letters_layout(scr)
	var m: Variant = Zone6Puzzles.mistake(_g.data, pz, _lvl, _own())
	if mistake and m != null and pz != "PZ-WORK-05":
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		scr.check()
		await _frames(3)
		var noticed: bool = int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible()
		if pz == "PZ-IDA-03" and _lvl == "easy":
			noticed = int(_g.state.stats_for(pz)["errors"]) == errs     # easy: the latch — no «Сверить», no mistake
		_expect(noticed, "%s: the mistake is noticed" % pz)
		if scr.card_visible() and scr._card_title.visible and scr._card_body.visible:     # QA r2 Н-2: no «Неверно / Неверно.»
			_expect(_bare(scr._card_title.text) != _bare(scr._card_body.text),
				"%s: the mistake card says one thing once (%s / %s)" % [pz, scr._card_title.text, scr._card_body.text])
		await _shot(pz + "_mistake")
		await _wait_unlock(scr)
	scr.set_answer(Zone6Puzzles.solution(_g.data, pz, _lvl, _own()))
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
	_expect(tx["reaction"] != "" and not tx["reaction"].contains("{"), "%s: Clara's reaction «%s»" % [pz, tx["reaction"]])
	_expect(tx["logic"] != "" and not tx["logic"].contains("{"), "%s: «Почему»: %s" % [pz, tx["logic"]])
	await _shot(pz + "_solved")
	scr._continue.call()
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(_g.state.is_solved(pz), "%s: solved in the state" % pz)


## QA r1 Б-1, Б-2, М-2…М-4 on the real screen (not set_answer): the table's heads, every cell inside the screen, the
## row names whole and different, the entries with drawer pictograms of ≥ 4 mm in the scrolled column; a cell and a
## strip chosen by their buttons.
func _catalogue_layout(scr: Node) -> void:
	await _frames(3)
	var vr: Rect2 = scr.get_viewport_rect()
	var tbl: GridContainer = scr.table
	_expect(tbl != null and tbl.get_child_count() == 4 * (1 + Zone6Puzzles.ida01_rows(scr._v).size()), "IDA-01: the table with its heads")
	if tbl == null:
		return
	var names := {}
	for c: Control in tbl.get_children():
		_expect(vr.grow(1).encloses(c.get_global_rect()), "IDA-01: %s inside the screen (%s)" % [c.name, c.get_global_rect()])
		if c is Label and str(c.name).begins_with("row_"):
			var l := c as Label
			names[l.text] = true
			_expect(l.get_line_count() * l.get_line_height() <= l.size.y + 1, "IDA-01: the row name «%s» whole" % l.text)
			_expect(not l.text.begins_with("The"), "IDA-01: the row name without the article (%s)" % l.text)
	_expect(names.size() == Zone6Puzzles.ida01_rows(scr._v).size(), "IDA-01: the row names differ (%s)" % str(names.keys()))
	# QA r1 Н-3/Н-4: Clara's line over the screen keeps to the bottom row — never over the table
	var ex := _ex()
	if ex != null and not ex.current_line().is_empty() and ex._sub_panel.modulate.a > 0.0:
		await _frames(2)
		_expect(ex._sub_panel.get_global_rect().position.y >= tbl.get_global_rect().end.y - 1,
			"IDA-01: the line strip below the table (%s / %s)" % [ex._sub_panel.get_global_rect(), tbl.get_global_rect()])
		# QA r2 Н-4: and below the side column (the bottom row of the drawer pictogram)
		var col: Node = scr.side
		while col != null and not col is ScrollContainer:
			col = col.get_parent()
		if col != null:
			_expect(ex._sub_panel.get_global_rect().position.y >= (col as Control).get_global_rect().end.y - 1,
				"IDA-01: the line strip below the side column (%s / %s)" % [ex._sub_panel.get_global_rect(), (col as Control).get_global_rect()])
	var heads: Array = tbl.get_children().slice(0, 4).map(func(h: Control) -> String: return (h as Label).text)
	_expect(heads == ["automaton", "year", "mech", "drawer"].map(func(k: String) -> String: return _g.t("pz.ida01.col." + k)),
		"IDA-01: the heads %s" % str(heads))
	var icons: Array = scr.side.find_children("drawer_icon*", "", true, false)
	for ic: Control in icons:
		_expect(ic.size.x >= 6 * scr.DRAWER_CELL, "IDA-01: the drawer pictogram %s, cells ≥ 4 mm" % str(ic.size))
	var facts := Zone6.facts_visible(_g.state).filter(func(f: Dictionary) -> bool: return str(f.get("drawer", "")) == "answer")
	_expect(icons.size() == facts.size(), "IDA-01: a pictogram for every drawer entry (%d / %d)" % [icons.size(), facts.size()])
	for lb: Node in scr.side.find_children("*", "Label", true, false):
		_expect(not (lb as Label).text.contains(".0 "), "IDA-01: no «.0» in «%s»" % (lb as Label).text.left(60))
	# a free cell of the drawer column and a strip by their buttons
	var row := ""
	for r in Zone6Puzzles.ida01_rows(scr._v):
		if not Zone6Puzzles.ida01_preset(scr._v).has(r):
			row = r
			break
	var cell: Button = tbl.find_child("%s_drawer" % row, false, false)
	_expect(cell != null and not cell.disabled, "IDA-01: the drawer cell of %s" % row)
	if cell:
		cell.pressed.emit()
		await _frames(2)
		_expect(Array(scr.input["sel"]) == [row, "drawer"], "IDA-01: the cell chosen by its button")
		var chips: Array = scr.side.find_children("*", "Button", true, false)
		_expect(not chips.is_empty(), "IDA-01: the strips of the drawer column")
		if not chips.is_empty():
			(chips[0] as Button).pressed.emit()
			await _frames(2)
			_expect(Array(scr.input["table"][row]["drawer"]).size() == 2, "IDA-01: a strip laid into the cell")
	await _shot("PZ-IDA-01_layout")


## QA r1 М-5, М-6: the pieces in the right column (each in its own square, none overlapping), a piece taken by a tap.
func _letters_layout(scr: Node) -> void:
	await _frames(3)
	var ps: Array = scr.tray_pieces
	_expect(not ps.is_empty(), "IDA-02: the pieces in the tray")
	for i in ps.size():
		for j in range(i + 1, ps.size()):
			_expect(not (ps[i] as Control).get_global_rect().grow(-1).intersects((ps[j] as Control).get_global_rect().grow(-1)),
				"IDA-02: pieces %d and %d apart" % [i + 1, j + 1])
	if ps.is_empty():
		return
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	var first: Control = ps[0]
	var pid := str(first.name).trim_prefix("piece_")
	first.gui_input.emit(ev)
	await _frames(2)
	_expect(str(scr.input["sel"]) == pid, "IDA-02: a tap takes the piece (%s)" % str(scr.input["sel"]))
	first = null
	scr.input["sel"] = ""
	scr._refresh()
	await _frames(2)


## The plan cabinet: the drawer and the rings (a mistake: the rings reversed — FB by level, the pause), the drawer opens,
## «Взять» F3 with its note, then the light table (normal / hard: a mistake turned 90°) → the fragment.
func _cabinet(ex: Node) -> void:
	await _close_all(ex)
	await _tap_hs(ex, "HS-WORK-CABINET")
	var scr: Node = _screen(ex, "PZ-WORK-05")
	_expect(scr != null, "the cabinet opens WORK-05")
	if scr == null:
		return
	_expect(_g.state.has("line.DLG-WORK-100"), "DLG-WORK-100: the drawer from the grid")
	await _shot("cabinet_front")
	var ans: Dictionary = Zone6Puzzles.solution(_g.data, "PZ-WORK-05", _lvl)
	var bad: Dictionary = Zone6Puzzles.mistake(_g.data, "PZ-WORK-05", _lvl)
	var errs := int(_g.state.stats_for("PZ-WORK-05")["errors"])
	scr.set_answer({"drawer": ans["drawer"], "rings": bad["rings"]})
	scr.check()
	await _frames(3)
	_expect(int(_g.state.stats_for("PZ-WORK-05")["errors"]) > errs and scr.card_visible() and scr.locked() == (_lvl != "easy"),
		"the rings reversed: noticed, the pause (none on easy, decision 89)")
	var want_fb := "FB-WORK05-E" if _lvl == "easy" else "FB-WORK05-N"
	_expect(_g.state.has("line." + want_fb), "the feedback %s" % want_fb)
	await _shot("cabinet_mistake")
	await _wait_unlock(scr)
	scr.set_answer(ans)
	scr.check()
	await _frames(3)
	_expect(scr.stage() == "take" and _g.state.has(Zone6.STAGE2), "the drawer is open (%s)" % scr.stage())
	await _shot("cabinet_open")
	scr.check()                                   # «Взять»
	await _frames(3)
	_expect(_g.state.inventory.has("IT-FEATHER-3") and _g.state.documents.has("DOC-PATH-003"), "F3 and its note")
	_expect(scr.stage() == "table", "the light table")
	if _lvl != "easy":
		errs = int(_g.state.stats_for("PZ-WORK-05")["errors"])
		scr.set_answer(bad)
		scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for("PZ-WORK-05")["errors"]) > errs and _g.state.has("line.FB-WORK05-SHEETS-N"), "the tracings turned: «Зажим соскользнул»")
		await _wait_unlock(scr)
	await _shot("lighttable")
	scr.set_answer(ans)
	scr.check()
	await _frames(3)
	_expect(scr._done, "the tracings clip together")
	if scr._done:
		await _finish(ex, scr, "PZ-WORK-05")
	_expect(_g.state.inventory.has("IT-BLUEPRINT-FRAG") and _g.state.snapshots.has("SNAP-BLUEPRINT"), "the fragment and its copy")
	# the panorama: the drawer of values pulled out (cabinet_drawer_open), the tracings gone with the fragment
	ex._set_targets("VP-WORK-1")
	var drawer: Array = ex.pano.decals.filter(func(dc: Dictionary) -> bool: return dc.get("kind") == "drawer")
	var rc: Array = _g.data.value_path("PZ-IDA-01.answer_drawer", _lvl)
	var cell: Dictionary = _g.data.viewpoint("VP-WORK-1")["overlays"][0]["cells"].get("r%dc%d" % [int(rc[0]), int(rc[1])], {})
	_expect(drawer.size() == 1 and not cell.is_empty() and is_equal_approx(float(drawer[0]["yaw"]), float(cell["yaw"])),
		"the drawer %s is pulled out on the panorama" % str(rc))
	_expect(not PatchLayers.shown(_g.state, "lighttable_sheets"), "the tracings left the light table with the fragment")
	_expect(PatchLayers.shown(_g.state, "ida_table_filled") and PatchLayers.shown(_g.state, "idadoor_open"),
		"Ida's table filled, her door open")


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
		await _zone6(lvl)
	_g.delete_save()
	print("SMOKE ZONE 6: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _to_workshop(ex: Node) -> void:
	await _move(ex, "VP-GAL-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-ALLEY-1")
	await _tap_hs(ex, "HS-ALLEY-GARDENGATE")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-WORK-0", "the garden gate leads to the workshop yard (%s)" % _g.state.vp)
	await _move(ex, "VP-WORK-1")


func _to_ida(ex: Node) -> void:
	await _move(ex, "VP-WORK-0")
	await _move(ex, "VP-ALLEY-1")
	await _move(ex, "VP-HALL-1")
	await _move(ex, "VP-GAL-1")
	await _close_all(ex)
	await _tap_exit(ex, "VP-IDA-1")                 # the door stays ajar: a passage into her room
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-IDA-1", "the open door leads into Ida's room (%s)" % _g.state.vp)


func _zone6(lvl: String) -> void:
	var sp: Dictionary = (_g.data.raw["slice6"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	if lvl == "easy":                                  # Ф-III-1 closed in zone 5: the chapel plaque is solved
		sp["solved"] = Array(sp["solved"]) + ["PZ-CHAP-04"]
	_g.new_game_at(lvl, sp)
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 5» screen of an earlier build
	_g.autosave()
	main._continue()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Продолжить» goes on into zone 6")
	await create_timer(1.6).timeout
	_expect(_g.state.vp == "VP-HALL-1" and _g.state.has("ev.EV-ZONE6-ENTER"), "the afternoon: the hall (%s)" % _g.state.vp)
	_expect(Zone6.clock_hour(_g.state) == 13, "the clock: one")
	var hall_layers: Array = PatchLayers.for_vp(_g.state, "VP-HALL-1").map(func(e: Dictionary) -> String: return str(e["id"]))
	_expect(hall_layers.has("clock_13") and not hall_layers.has("clock_22"), "the hall clock layer at one (%s)" % str(hall_layers))
	_expect(NpcLogic.where(_g.state, "MARTHA") == "hall6", "Martha by the stairs (%s)" % NpcLogic.where(_g.state, "MARTHA"))
	await _drive_dialog(ex, "", "MARTHA_hall")
	_expect(_g.state.has("line.DLG-AFTN-005") and not _g.state.has(Zone6.HALL_UNSEEN), "the hall talk was had")
	_expect(_g.state.active_goals().has("G-20"), "G-20 «Комната Иды»")
	_expect(NpcLogic.where(_g.state, "MARTHA") == "gal6", "Martha waits at Ida's door (%s)" % NpcLogic.where(_g.state, "MARTHA"))
	_expect(NpcLogic.where(_g.state, "IDA") == "lib6", "Ida in the library (%s)" % NpcLogic.where(_g.state, "IDA"))
	await _shot("hall")
	# П25: the door of Ida's room — Martha unlocks it
	await _move(ex, "VP-GAL-1")
	await _shot("gallery_martha")
	await _close_all(ex)
	await _tap_hs(ex, "HS-GAL-IDADOOR")
	await _drive_dialog(ex, "", "MARTHA_p25")
	_expect(_g.state.gate_open("GT-P25") and _g.state.has("line.DLG-IDADOOR-Z6"), "П25: Martha unlocked the door")
	_expect(not _g.state.active_goals().has("G-20"), "G-20 done")
	await _frames(3)
	_expect(not ex.pano.hotspots.any(func(h: Dictionary) -> bool: return str(h["id"]) == "HS-GAL-IDADOOR"),
		"the open door is no longer a touch point, it is the exit mark")
	await _tap_exit(ex, "VP-IDA-1")
	await create_timer(0.9).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-IDA-1", "Ida's room (%s)" % _g.state.vp)
	_expect(NpcLogic.where(_g.state, "MARTHA") == "ida6", "Martha dusting in Ida's room")
	await _shot("ida_room")
	# the room: the chest (the tray, the tag), the bedside (the notebook, the photo), the sewing box
	await _closeup(ex, "HS-IDA-CHEST")
	await _close_all(ex)
	_expect(_g.state.clues.has("CL-GEAR-TRAY") and _g.state.documents.has("DOC-IDA-TAG"), "the gear tray, Tarn's tag")
	await _child(ex, "HS-IDA-BEDSIDE", "notebook")
	await _child(ex, "HS-IDA-BEDSIDE", "photo")
	_expect(_g.state.documents.has("DOC-IDA-NOTEBOOK") and _g.state.has("line.DLG-IDAR-040"), "the notebook, the photo")
	await _closeup(ex, "HS-IDA-SEWING")
	await _close_all(ex)
	await _talk(ex, "MARTHA", "MARTHA.tray")
	_expect(_g.state.has("line.DLG-IDAM6-004"), "Martha: the tray was Tarn's gift")
	# the catalogue
	var cu: Node = await _closeup(ex, "HS-IDA-DESK")
	_expect(cu != null and str(cu.puzzle) == "PZ-IDA-01", "the desk: «Заполнить таблицу»")
	await _close_all(ex)
	ex.open_puzzle("PZ-IDA-01")
	await _frames(4)
	var sc1: Node = _screen(ex, "PZ-IDA-01")
	if sc1:
		_expect(Zone6.facts_visible(_g.state).size() == Array(_g.data.values("PZ-IDA-01", lvl)["facts"]).size(), "every entry read")
	await _solve(ex, "PZ-IDA-01")
	_expect(_g.state.clues.has("CL-CABINET-DRAWER") and _g.state.active_goals().has("G-21"), "CL-CABINET-DRAWER, G-21")
	await _reopen_solved(ex, "PZ-IDA-01", func() -> void: ex.open_puzzle("PZ-IDA-01"))
	# the letters (normal)
	if lvl == "normal":
		await _child(ex, "HS-IDA-DESK", "pocket")
		_expect(_g.state.has(Zone6.POCKET) and _g.state.active_goals().has("S-19"), "the pocket: S-19")
		await _solve(ex, "PZ-IDA-02", false)
		_expect(_g.state.clues.has("CL-GRANDMA") and _g.state.documents.has("DOC-IDA-LETTER-1"), "CL-GRANDMA, the letters")
		await _reopen_solved(ex, "PZ-IDA-02", func() -> void:        # the pocket tapped again (QA r2 Н-1)
			var cu_desk: Node = await _closeup(ex, "HS-IDA-DESK")
			if cu_desk:
				ex._on_child(cu_desk, "HS-IDA-DESK", "pocket"))
	# out of the room: Martha stays to finish
	await _move(ex, "VP-GAL-1")
	_expect(_g.state.has(Zone6.MARTHA_LEFT) and _g.state.has("line.DLG-IDAM6-010"), "Martha: «Я потом закончу»")
	await _to_workshop(ex)
	await _cabinet(ex)
	_expect(not _g.state.active_goals().has("G-21"), "G-21 done")
	if lvl == "hard":                                  # Ф-III-1 by the chapel plaque, now
		await _move(ex, "VP-WORK-0")
		await _move(ex, "VP-GARD-1")
		await _move(ex, "VP-MAZE-C")
		await _move(ex, "VP-CHAP-1")
		await _close_all(ex)
		await _tap_hs(ex, "HS-CHAP-BOARD")
		var cub: Node = _find(ex, "CloseupScreen")
		if cub:
			cub.close()
		await _frames(3)
		ex.open_puzzle("PZ-CHAP-04")
		await _frames(4)
		var scb: Node = _screen(ex, "PZ-CHAP-04")
		_expect(scb != null, "the chapel plaque opens in zone 6")
		if scb:
			scb.set_answer(Zone5Puzzles.solution(_g.data, "PZ-CHAP-04", lvl))
			scb.check()
			await _frames(3)
			if scb._done:
				await _finish(ex, scb, "PZ-CHAP-04")
		_expect(_g.state.clues.has("CL-WELD-BROOCH"), "CL-WELD-BROOCH in zone 6")
		await _move(ex, "VP-MAZE-C")
		await _move(ex, "VP-GARD-1")
		await _move(ex, "VP-WORK-0")
		await _move(ex, "VP-WORK-1")
	await _to_ida(ex)
	_expect(NpcLogic.where(_g.state, "MARTHA") != "ida6", "Martha is gone from the room")
	# the window
	var cuw: Node = await _closeup(ex, "HS-IDA-WINDOW")
	_expect(cuw != null and str(cuw.puzzle) == "PZ-IDA-03", "the window: «Приложить фрагмент»")
	await _close_all(ex)
	await _solve(ex, "PZ-IDA-03")
	_expect(_g.state.clues.has("CL-SAME-DESIGN") and _g.state.clues.has("CL-IDA-TRACING-OLD"), "the tracing matched")
	_expect(_g.state.inventory.has("IT-BLUEPRINT-FRAG"), "the fragment stays in the bag")
	# the board
	_expect(_g.state.requirements_met(_g.data.node("PZ-CASE-03")), "the board can be played")
	await _close_all(ex)
	await _solve(ex, "PZ-CASE-03")
	_expect(_g.state.clues.has("CL-CASE03") and _g.state.active_goals().has("G-23"), "CL-CASE03, G-23")
	# the library: the confession
	await _move(ex, "VP-GAL-1")
	await _move(ex, "VP-HALL-1")
	await _close_all(ex)
	await _quiet(ex)
	ex._move_to("VP-LIB-1", [])
	for i in 400:
		if main._screen != ex:
			break
		var sc: Node = ex.scene if is_instance_valid(ex) else null
		if sc != null and is_instance_valid(sc):
			if i == 8:
				await _shot("confession")
			sc.box._advance()                     # the scene: read every line (not skipped)
		await create_timer(0.05).timeout
	await _frames(5)
	_expect(_g.state.has("ev.EV-IDA-CONF") and _g.state.inventory.has("IT-PUNCH-CARD") and _g.state.inventory.has("IT-PHONO-CRANK"), "the punched card, the crank")
	_expect(_g.state.has("line.DLG-IDAC-021"), "DLG-IDAC-021 — the photo was looked at")
	_expect(_g.state.has("line.DLG-END6-001") and _g.state.questions.has("Q-PUNCH-CARD"), "Clara's thought; Q-PUNCH-CARD")
	var stats := Zone6.end_stats(_g.state)
	var want: int = {"normal": 5, "easy": 4, "hard": 4}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 5, "puzzles %s (want %d)" % [str(stats), want])
	if Zone7.available(_g.data):
		# decision 55: the continuous game — no «Конец зоны 6» screen; Ida takes the tray, zone 7 begins in the library
		var nxt: Node = main._screen
		_expect(nxt == ex and _g.state.has("ev." + Zone7.ENTER) and _g.state.vp == "VP-LIB-1",
			"zone 7 goes on from the library (%s, %s)" % [nxt.get_script().get_global_name() if nxt else "-", _g.state.vp])
		_expect(_g.state.has("line.DLG-Z7-001") and _g.state.active_goals().has("G-24"), "Ida takes the tray; G-24")
		_expect(NpcLogic.where(_g.state, "IDA") == "room7", "Ida went to her room (%s)" % NpcLogic.where(_g.state, "IDA"))
		await _shot("zone7_entry")
		_expect(_g.load_game() and _g.state.has("ev.EV-ZONE6-END") and not _g.state.slice_ended, "the save goes on into zone 7")
		return
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen6", "«Конец зоны 6»")
	await _shot("end6")
	_expect(_g.load_game() and _g.state.has("ev.EV-ZONE6-END") and _g.state.slice_ended, "the save after the end")
