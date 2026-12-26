extends SceneTree
## Zone 11 smoke run (slice-11-spec v0.3, decisions 80–82): the real screens of the afternoon of day 3 to «Конец зоны
## 11», on every level, test values. From a save made on the «Конец зоны 10» screen (slice_11.yaml debug test_starts):
## «Продолжить» → that screen, «Дальше» → the kitchen: Ida gives Clara's lantern back (G-47) → down into the passages
## (G-48): the cache (PASS-04), the latch of П34 (Julian's scene once), the periscope (PASS-03), the marks (PASS-02) →
## the house: the tape (GATE-04, Clara's line before the card), the place cards (DIN-02, the supper topics, the
## testimonies by level) → the maze before the call (the lines without the periscope / a route; the valve —
## DLG-P36-001) → the call to Hald (the pause into black) → the maze (PASS-05) → the tower landing → «Конец зоны 11».
## The branches by level:
##   normal — the study start (BIL-03 and П32 in zone 10); the wire left: the confirm card, «Дальше»;
##   easy   — the cellar start (П33): BIL-03 from Julian's topic in zone 11, the wire (PASS-01) solved — no card;
##   hard   — the cellar start: BIL-03 in zone 11; the wire left: the card, «Остаться», then «Дальше».
##   headless:     godot --headless --path game -s res://tests/smoke_zone11.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone11.gd -- --shots=/abs/dir

## Puzzles whose solve card has no reaction — none (texts v0.1 gave every zone-11 puzzle its own).
const NO_REACTION: Array = []
## Rule 29 / C.4: the screens with sources beside them (easy at once, normal «Приложить», hard a pick of everything).
const SOURCED := ["PZ-PASS-04", "PZ-PASS-02", "PZ-GATE-04", "PZ-DIN-02"]

var shots_dir := ""
var main: Control
var _g: Node
var _fail: Array = []
var _shot_n := 0
var _lvl := ""
var levels: Array = ["normal", "easy", "hard"]   # --levels=easy,hard: one run for several levels (the lock is busy)
var _prof := ""
var profiles: Array = []                          # --values=test,release: the values profiles (default: the build's)
var _said := {}                 # lines queued or shown (a queue is cut by the next tap — the state notes only the shown)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--levels="):
			levels = Array(a.substr(9).split(",", false))
		elif a.begins_with("--values="):
			profiles = Array(a.substr(9).split(",", false))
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
	root.get_texture().get_image().save_png("%s/z11_%02d_%s%s_%s.png" % [shots_dir, _shot_n, _prof + "_" if profiles.size() > 1 else "", _lvl, name])


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_fail.append(msg)
		printerr("SMOKE FAIL: [%s%s] %s" % [_prof + " " if profiles.size() > 1 else "", _lvl, msg])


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
## QA r2: GATE-04's column — «Приложить» (while offered) and the four slots — fits without scrolling, buttons ≥ 96 px.
func _gate_fits(scr: Node, when: String) -> void:
	scr.select_slot("")
	await _frames(3)
	var col: Control = scr.side.get_parent().get_parent()
	var h: float = scr.side.get_combined_minimum_size().y
	_expect(h <= col.size.y + 1.0, "GATE-04 %s, %s: the column fits without scrolling (%d > %d)" % [_lvl, when, h, col.size.y])
	for b in scr.side.find_children("*", "Button", true, false):
		_expect(b.size.y >= 95.5, "GATE-04 %s, %s: «%s» at least 96 px high (%d)" % [_lvl, when, b.text, b.size.y])


func _sources(scr: Node, pz: String) -> void:
	if pz == "PZ-GATE-04":
		await _gate_fits(scr, "before «Приложить»")
	if pz == "PZ-PASS-02":
		await _frames(2)
		var col: Control = scr.side.get_parent().get_parent()
		_expect(scr.side.get_combined_minimum_size().y <= col.size.y + 1.0,
			"PASS-02 %s: the right column fits without scrolling (%d > %d, QA r2 Н-5)" % [_lvl, scr.side.get_combined_minimum_size().y, col.size.y])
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
	for prof in (profiles if not profiles.is_empty() else [_g.data.values_profile]):
		_g.data.values_profile = str(prof)
		for lvl in levels:
			_lvl = str(lvl)
			_prof = str(prof)
			_said = {}
			_g.delete_save()
			await _zone11(str(lvl))
	_g.delete_save()
	print("SMOKE ZONE 11: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone11(lvl: String) -> void:
	var study := lvl == "normal"                      # Ф-V-1: the study start on normal, the cellar on easy / hard
	var sp: Dictionary = (_g.data.raw["slice11"]["debug"]["test_starts"][1 if study else 0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-KIT-1"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 10» screen
	_g.autosave()
	main._continue()
	await _frames(5)
	var e10: Node = main._screen
	_expect(e10 != null and e10.get_script().get_global_name() == "EndScreen10", "«Продолжить» → «Конец зоны 10»")
	if e10 == null or not e10.has_signal("next_zone"):
		return
	var next_found := false
	for b: Node in e10.find_children("*", "Button", true, false):
		if (b as Button).text == _g.t("ui.next"):
			next_found = true
	_expect(next_found, "«Дальше» on «Конец зоны 10»")
	e10.next_zone.emit()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Дальше» goes on into zone 11")
	await create_timer(1.2).timeout
	_expect(ex.scene != null and _g.state.vp == "VP-KIT-1", "Ida's scene plays in the kitchen")
	await _shot("lantern_scene")
	await _skip_scenes(ex)
	_expect(Zone11.in_zone(_g.state) and not _g.state.has(Zone11.ENTRY_UNSEEN), "zone 11, the scene seen")
	_expect(_heard("DLG-IDA11-001") and _heard("DLG-Z11-001"), "Ida gives the lantern back; «Теперь — вниз»")
	_expect(_g.state.inventory.has("IT-LANTERN") and _g.state.active_goals().has("G-47"), "the lantern; G-47 (%s)" % str(_g.state.active_goals()))
	_expect(Zone11.clock_hour(_g.state) == 15, "three o'clock")
	_expect(_g.state.is_solved("PZ-BIL-03") == study, "BIL-03 by the branch")
	# the hall: the phone before the call, the place cards before the card
	await _move(ex, "VP-HALL-1")
	await _tap_hs(ex, "HS-HALL-PHONE")
	_expect(_heard("DLG-HALL11-001") and not _g.state.has("ev." + Zone11.CALL), "«Звонить пока не с чем»")
	await _move(ex, "VP-DIN-1")
	await _tap_hs(ex, "HS-DIN-PLACECARDS")
	_expect(_heard("DLG-DIN11-001") and _screen(ex, "PZ-DIN-02") == null, "the place cards before Felix stayed")
	# down into the passages
	if study:
		await _move(ex, "VP-STUDY-1")
		await _tap_exit(ex, "VP-PASS-2")
		_expect(_g.state.vp == "VP-PASS-2", "П32: down into the east node")
		_expect(_heard("DLG-PASS-005"), "the main passage: «здесь ходят»")
		await _move(ex, "VP-PASS-1")
	else:
		await _move(ex, "VP-CEL-1")
		await _tap_exit(ex, "VP-PASS-1")
		_expect(_g.state.vp == "VP-PASS-1", "П33: down into the west node")
		_expect(_heard("DLG-PASS-001"), "the west node the first time")
	_expect(not _g.state.active_goals().has("G-47") and _g.state.active_goals().has("G-48"), "G-48 (%s)" % str(_g.state.active_goals()))
	await _shot("pass1")
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-CACHE")
	await _solve(ex, "PZ-PASS-04")
	_expect(_g.state.clues.has("CL-FRAG-FOUND") and _g.state.clues.has("CL-BREAD-CACHE"), "the stolen sheet in the cache")
	if lvl == "easy":
		await _close_all(ex)
		await _tap_hs(ex, "HS-PASS-WIRE")
		await _solve(ex, "PZ-PASS-01", false)
		_expect(_g.state.clues.has("CL-WIRE-TUG"), "the bell wire tugged from the passage")
	# П34 from inside
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-P34")
	_expect(_heard("DLG-PASS-050"), "the steps to П34")
	var latch := false
	for c in ex._overlays.get_children():
		for b: Node in c.find_children("*", "Button", true, false):
			if (b as Button).text.contains(_g.t("pz.p34.latch")):
				latch = true
				(b as Button).pressed.emit()
	_expect(latch, "«Отодвинуть щеколду»")
	await create_timer(1.2).timeout
	await _skip_scenes(ex)
	_expect(_g.state.gate_open("GT-P34") and _g.state.vp == "VP-BIL-1", "П34: up into the billiard room (%s)" % _g.state.vp)
	_expect(_heard("DLG-PASS-051") and _heard("DLG-JUL11-001") and _heard("DLG-JUL11-003"), "Julian: «Вы… откуда?»")
	await _shot("p34_julian")
	if not study:
		await _talk_to_puzzle(ex, "JULIAN", "JUL11.night", "PZ-BIL-03")
		await _solve(ex, "PZ-BIL-03")
		_expect(_g.state.clues.has("CL-FELIX-2330"), "Julian: Felix «back» at {felix_back_time}")
	# the east node: the maze before the periscope, the periscope, the marks
	await _move(ex, "VP-PASS-1")
	await _move(ex, "VP-PASS-2")
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-MAZE")
	var open_a := "DLG-Z11-OPEN-H" if lvl == "hard" else "DLG-Z11-OPEN-A"
	_expect(_heard(open_a) and _screen(ex, "PZ-PASS-05") == null, "the maze without the periscope: %s" % open_a)
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-MIRRORS")
	await _solve(ex, "PZ-PASS-03")
	_expect(_g.state.clues.has("CL-HIDDEN-FORK"), "the hidden fork behind the grate")
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-MAZE")
	if lvl != "hard":
		_expect(_heard("DLG-Z11-OPEN-B") and _screen(ex, "PZ-PASS-05") == null, "the maze without a route")
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-MARKS")
	await _solve(ex, "PZ-PASS-02")
	_expect(_g.state.clues.has("CL-FORK-ROUTE"), "the route by the marks")
	var card_txt: String = _g.t("card.cl_fork_route")
	_expect(not card_txt.contains("{") and card_txt.contains(_g.t("pz.pass02.route.right")), "the route in words «%s»" % card_txt)
	# the maze before the call: the valve
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-MAZE")
	await _frames(4)
	var m5: Node = _screen(ex, "PZ-PASS-05")
	if m5 == null:
		ex.open_puzzle("PZ-PASS-05")
		await _frames(4)
		m5 = _screen(ex, "PZ-PASS-05")
	_expect(m5 != null and _g.state.snapshots.has("SNAP-PASS-PLAN"), "the maze screen; the plan in «Снимки»")
	if m5 != null:
		await _layout(m5, "PZ-PASS-05")
		m5.set_answer({"turns": Zone11Puzzles.solution(_g.data, "PZ-PASS-05", lvl)["turns"], "hidden": ""})
		m5.check()
		await _frames(3)
		_expect(_g.state.has(Zone11.AT_VALVE) and not m5._done and not m5.card_visible(), "the valve before the call — no mistake")
		_expect(_heard("DLG-P36-001"), "the valve: DLG-P36-001")
		var mr: Array = m5.maze_rects()
		_expect(Rect2(mr[1]).has_area() and not Rect2(mr[0]).intersects(mr[1]) and Rect2(Vector2.ZERO, m5.board.size).encloses(mr[1]),
			"PASS-05 %s: the valve's picture beside the plan, not over it (QA r1 К-1)" % lvl)
		await _shot("valve")
		m5.close()
		await _frames(3)
	# the house: the tape, the place cards, the supper topics
	await _move(ex, "VP-GATE-2")
	await _tap_hs(ex, "HS-GATE-RECORDER")
	await _frames(4)
	_expect(_heard("DLG-GATE11-002"), "the tape again — with the card")
	await _solve(ex, "PZ-GATE-04")
	_expect(_g.state.clues.has("CL-FELIX-STAYED"), "Felix never left")
	await _move(ex, "VP-DIN-1")
	await _tap_hs(ex, "HS-DIN-PLACECARDS")
	await _frames(4)
	_expect(_heard("DLG-DIN11-002") and _screen(ex, "PZ-DIN-02") != null, "the place cards: the screen")
	await _close_all(ex)
	await _move(ex, "VP-KIT-1")
	await _talk(ex, "MARTHA", ["MARTHA11.supper"])
	_expect(Zone11.fact_known(_g.state, "fact.martha.supper_tray"), "Martha's testimony")
	await _move(ex, "VP-DIN-1")
	ex.open_puzzle("PZ-DIN-02")
	await _frames(4)
	var din: Node = _screen(ex, "PZ-DIN-02")
	if din != null:
		match lvl:
			"easy":
				_expect(din.testimony_shown("fact.martha.supper_tray"), "DIN-02 easy: the testimony beside at once")
			"normal":
				_expect(not din.testimony_shown("fact.martha.supper_tray") and din.testimony_candidates().has("fact.martha.supper_tray"),
					"DIN-02 normal: the testimony offered for «Приложить»")
				din.attach_testimony("fact.martha.supper_tray")
				_expect(din.testimony_shown("fact.martha.supper_tray"), "DIN-02 normal: attached")
			"hard":
				_expect(not din.testimony_shown("fact.martha.supper_tray") and din.testimony_candidates().is_empty(),
					"DIN-02 hard: from memory")
	await _solve(ex, "PZ-DIN-02")
	_expect(_g.state.clues.has("CL-DIN-1945"), "only Felix could reach the door")
	# the call
	await _move(ex, "VP-HALL-1")
	await _tap_hs(ex, "HS-HALL-PHONE")
	await create_timer(0.5).timeout
	await _skip_scenes(ex)
	for i in 100:
		if not ex._busy:
			break
		await _skip_scenes(ex)
	_expect(_g.state.has("ev." + Zone11.CALL) and _heard("DLG-HALD5-007"), "the call to Hald")
	_expect(Array(_g.get_meta("fades_log", [])).has("DLG-HALD5-000D"), "the pause into black after «Ждите у аппарата»")
	_expect(_g.state.active_goals().has("G-49") and not _g.state.active_goals().has("G-48"), "G-49 (%s)" % str(_g.state.active_goals()))
	_expect(not _g.t("fact.hald.call").contains("{"), "the fact of the call filled")
	_g.set_meta("fades_log", [])
	# the maze
	await _move(ex, "VP-PASS-2")
	await _close_all(ex)
	await _tap_hs(ex, "HS-PASS-MAZE")
	await _frames(4)
	_expect(Zone11.maze_block(_g.state) == "" and Zone11.valve_open(_g.state), "the maze and the valve open after the call")
	await _solve(ex, "PZ-PASS-05")
	_expect(_g.state.gate_open("GT-P36"), "П36")
	await create_timer(1.0).timeout
	if is_instance_valid(ex):
		await _skip_scenes(ex)
	_expect(_heard("DLG-Z11-END"), "the tower landing: DLG-Z11-END")
	# decision 92: one landing — the end walks into zone 12's panorama, no close-up of its own
	_expect(_g.state.vp == "VP-TOW-LANDING" and (not is_instance_valid(ex) or _find(ex, "CloseupScreen") == null),
		"the end on zone 12's landing VP-TOW-LANDING (at %s)" % _g.state.vp)
	var card: Node = null
	if lvl != "easy":
		card = await _confirm_card(ex)
		_expect(card != null, "the wire left: the confirm card")
	if card != null and lvl == "hard":
		_press(card, _g.t("UI-END11-07"))             # «Остаться»
		await _frames(4)
		_expect(main._screen == ex and not _g.state.has("ev." + Zone11.END), "«Остаться»: the zone goes on")
		await _close_all(ex)
		_expect(_g.state.vp == "VP-TOW-LANDING", "«Остаться»: Clara on the landing (at %s)" % _g.state.vp)
		await _tap_exit(ex, "VP-PASS-2")                # back down to the passages…
		_expect(_g.state.vp == "VP-PASS-2", "the way back from the landing (at %s)" % _g.state.vp)
		await _close_all(ex)
		await _tap_hs(ex, "HS-PASS-MAZE")              # …and up again: the card
		await create_timer(0.6).timeout
		await _skip_scenes(ex)
		card = await _confirm_card(ex)
	if card != null:
		_press(card, _g.t("UI-END11-06"))
	for i in 100:
		await create_timer(0.1).timeout
		if not is_instance_valid(ex) or main._screen != ex:
			break
	await _frames(5)
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen11", "«Конец зоны 11»")
	await _shot("end11")
	var stats := Zone11.end_stats(_g.state)
	var want: Array = {"normal": [6, 7], "easy": [8, 8], "hard": [7, 8]}[lvl]
	_expect(stats["puzzles"] == want[0] and stats["puzzles_total"] == want[1], "puzzles %s (want %s)" % [str(stats), str(want)])
	_expect(_g.load_game() and _g.state.has("ev." + Zone11.END) and _g.state.slice_ended, "the save after the end")


## A talk whose topic ends on a puzzle screen (BIL-03): the topic, then the screen instead of the menu.
func _talk_to_puzzle(ex: Node, npc: String, tid: String, pz: String) -> void:
	await _quiet(ex)
	ex.talk_to(npc)
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null, "the talk with %s opens" % npc)
	if dlg == null:
		return
	for guard in 400:
		if not is_instance_valid(dlg) or not dlg.is_inside_tree():
			break
		var box: Node = dlg.box()
		if box:
			box._advance()
		elif dlg.state == "menu":
			_expect(dlg.menu_topics().has(tid), "%s: topic %s (%s)" % [npc, tid, str(dlg.menu_topics())])
			dlg.choose(tid)
		await create_timer(0.05).timeout
	await _frames(4)
	_expect(_screen(ex, pz) != null, "%s: the topic opens %s" % [npc, pz])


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
	if pz in SOURCED:
		await _sources(scr, pz)
	var z10 := pz == "PZ-BIL-03"                    # BIL-03 in zone 11 is the zone-10 screen (julian_slots)
	var m: Variant = Zone10Puzzles.mistake(_g.data, pz, _lvl) if z10 else Zone11Puzzles.mistake(_g.data, pz, _lvl)
	if pz == "PZ-PASS-03" and _lvl == "easy":
		m = null                                    # easy: the light is seen at once — there is no «Зажечь фонарь»
	if pz == "PZ-DIN-02":
		var snaps: GDScript = load("res://scripts/ui/zone11_snaps.gd")   # at run time: it needs the Game autoload
		var cs: Vector2 = snaps.card_size(scr.din_snap_rect())
		var font := ThemeDB.fallback_font
		for g in Zone11Puzzles.GUESTS:
			var nm: String = snaps.guest_name(str(g))
			var fs: int = snaps.name_size(nm, cs)
			_expect(fs >= 11 and font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= cs.x - 8,
				"DIN-02: «%s» whole on its card of the snapshot (%d px, QA r1 С-2)" % [nm, fs])
	if pz == "PZ-GATE-04":
		await _gate_fits(scr, "after attaching")
		var gr: Array = scr.gate_rects()
		var gsz: int = scr.gate_text_size()
		_expect(scr._gate_text_h(gr[2], gsz) <= Rect2(gr[2]).size.y and gsz >= 16,
			"GATE-04 %s: the sentences and A–D fit the board (size %d, QA r1 К-2)" % [_lvl, gsz])
		_expect(not Rect2(gr[0]).intersects(gr[2]) and not Rect2(gr[1]).intersects(gr[2]), "GATE-04: the sources beside the text")
		_expect(Zone2Draw.snapshot_text(_g.data, "SNAP-GATE-TAPE", _lvl, "ru").contains(str(_g.data.values("SNAP-GATE-TAPE", _lvl)["marks_14"][1])),
			"GATE-04: the tape is drawn with its marks (QA r1 К-2)")
		var bus: Dictionary = _g.data.values("SNAP-BUS-SCHEDULE", _lvl)
		var bh := Zone2Draw.text_height(Zone2Draw.snapshot_text(_g.data, "SNAP-BUS-SCHEDULE", _lvl, "ru"), Rect2(gr[1]).size.x - 40, 14)
		_expect(bh <= Rect2(gr[1]).size.y - 28 and not Array(bus.get("to_gate", [])).is_empty(), "GATE-04: the whole timetable fits its frame")
	if pz == "PZ-PASS-02":
		var fr2: Array = scr.fork_rects()
		_expect(not Rect2(fr2[0]).intersects(fr2[1]), "PASS-02: the fork's frame beside the plan (QA r1 К-1)")
		_expect(not Rect2(fr2[0]).intersects(fr2[2]) and not Rect2(fr2[1]).intersects(fr2[2]) and Rect2(fr2[2]).size.y >= 180.0,
			"PASS-02: the plaque large beside the plan, under the frame (%s, decision 92)" % [fr2[2]])
		_expect(str(scr.frame_picture()).begins_with("cu_pass_fork_first_"), "PASS-02: the first fork's close-up (%s)" % scr.frame_picture())
	if pz == "PZ-PASS-01":
		var s0 := str(Zone11Puzzles.pass01_spots(scr._v)[0])
		scr.tap_board(scr.wire_spot_pos(s0))
		_expect(Array(scr.input["found"]).has(s0), "PASS-01: a tap on the %s finds it" % s0)
	if mistake and m != null:
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
		if pz == "PZ-PASS-03":
			_expect(scr.beam_shown().is_empty(), "PASS-03 %s: no beam after the mistake (decision 80 п. 3)" % _lvl)
		if _lvl != "easy" and pz in ["PZ-PASS-04", "PZ-PASS-02", "PZ-GATE-04", "PZ-DIN-02", "PZ-PASS-05"]:
			_expect(str(scr.input) == str(scr._fresh()), "%s %s: the sheet cleared after the mistake (%s)" % [pz, _lvl, str(scr.input)])
		if _lvl == "easy":
			_expect(not scr.locked(), "%s easy: no pause after a mistake (decision 89)" % pz)
		else:
			_expect(scr.locked(), "%s: the pause after a mistake" % pz)
		await _wait_unlock(scr)
	var sol: Variant = Zone10Puzzles.solution(_g.data, pz, _lvl) if z10 else Zone11Puzzles.solution(_g.data, pz, _lvl)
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


func _confirm_card(ex: Node) -> Node:
	await _frames(4)
	for c in ex._overlays.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == "Overlay" and not c.is_queued_for_deletion():
			for b: Node in c.find_children("*", "Button", true, false):
				if (b as Button).text == _g.t("UI-END11-06"):
					await _shot("end_confirm")
					return c
	return null


func _press(card: Node, text: String) -> void:
	for b: Node in card.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_expect(false, "the button «%s» on the card" % text)
