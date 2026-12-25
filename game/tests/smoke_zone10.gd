extends SceneTree
## Zone 10 smoke run (slice-10-spec v0.3, decision 55): the real screens of the morning of day 3 to «Конец зоны 10», on
## every level. From a save made on the «Конец зоны 9» screen (slice_10.yaml debug test_starts): «Продолжить» → that
## screen, «Дальше» → the kitchen, nine o'clock, Martha with the laundry (the morning scene, the cellar key, G-42) →
## the cellar door with the key → the cellar: the night visits (CEL-02), the gauges (CEL-04) → the boiler door by itself
## (CEL-05, П31) → the boiler room: the tracings (BOIL-03), the pipes (BOIL-02), the gear panel (BOIL-01, F6) → the
## passage (Ф-V-1) → one o'clock, Martha's bell → the threshold → Martha in the kitchen, «Садитесь» → «Конец зоны 10».
## The branches by level:
##   normal — the study: Julian in the billiard room (BIL-03 from his topic), the bookcase door (STUDY-06, П32);
##            the firebox left: the confirm card, «Обедать»;
##   easy   — the cellar: the flour from the pantry (CEL-01), the rack handles (CEL-03, П33); the confirm card,
##            «Остаться», then «Обедать»;
##   hard   — the cellar and the burnt plans in the firebox (BOIL-04).
##   headless:     godot --headless --path game -s res://tests/smoke_zone10.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone10.gd -- --shots=/abs/dir

## Puzzles whose solve card has no reaction (texts v0.2 gave CEL-02, BOIL-04, CEL-01, BIL-03 theirs) — none now.
const NO_REACTION: Array = []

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
	root.get_texture().get_image().save_png("%s/z10_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


## Screenshots only: the panorama turned to yaw / pitch (name "" — just turn back).
func _view(ex: Node, yaw: float, pitch: float, name: String) -> void:
	if shots_dir == "":
		return
	ex.pano.yaw = yaw
	ex.pano.pitch = pitch
	if name != "":
		await _shot(name)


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
	if pz == "PZ-BOIL-01" and _lvl != "easy":
		# QA r1 В-1: the lever «⌂ / ♜» in view without scrolling (the scroll of the right column shows it)
		var sc: Node = scr.side
		while sc != null and not sc is ScrollContainer:
			sc = sc.get_parent()
		var seen: Rect2 = (sc as Control).get_global_rect() if sc != null else vr
		var lev := 0
		for bt: Node in (scr.side as Node).find_children("*", "Button", true, false):
			if (bt as Button).text in ["⌂", "♜"]:
				lev += 1
				_expect(seen.grow(1).encloses((bt as Control).get_global_rect()), "BOIL-01: the lever «%s» seen without scrolling" % (bt as Button).text)
		_expect(lev == 2, "BOIL-01: the lever «⌂ / ♜» on the panel")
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
		await _zone10(lvl)
	_g.delete_save()
	print("SMOKE ZONE 10: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone10(lvl: String) -> void:
	var study := lvl == "normal"                      # Ф-V-1: the study branch on normal, the cellar on easy / hard
	var sp: Dictionary = (_g.data.raw["slice10"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-GAL-1"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 9» screen
	_g.autosave()
	main._continue()
	await _frames(5)
	var e9: Node = main._screen
	_expect(e9 != null and e9.get_script().get_global_name() == "EndScreen9", "«Продолжить» → «Конец зоны 9»")
	if e9 == null or not e9.has_signal("next_zone"):
		return
	var next_found := false
	for b: Node in e9.find_children("*", "Button", true, false):
		if (b as Button).text == _g.t("ui.next"):
			next_found = true
	_expect(next_found, "«Дальше» on «Конец зоны 9»")
	e9.next_zone.emit()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Дальше» goes on into zone 10")
	await create_timer(1.2).timeout
	# the morning scene over the kitchen: the pantry door of zone 4 is open behind it (revisit: zone 10 blockout 6)
	_expect(ex.scene != null and _g.state.vp == "VP-KIT-1", "the morning scene plays in the kitchen")
	var figs: Array = Array(ex.pano.figures).map(func(f: Dictionary) -> String: return str(f["id"]))
	_expect(PatchLayers.shown(_g.state, "pantry_open") and figs.has("PATCH:pantry_open"),
		"the morning scene: the pantry door open on the kitchen panorama (%s)" % [figs])
	_expect(PatchLayers.for_closeup(_g.state, "cu_kit_pantry").any(func(P: Dictionary) -> bool: return P["id"] == "pantry_morning"),
		"the pantry close-up: the bread shelf empty (pantry_morning)")
	await _shot("morning_scene")
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-KIT-1" and Zone10.in_zone(_g.state), "the kitchen, zone 10 (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z10-001") and _heard("DLG-MARTHA-Z10-006") and not _g.state.has(Zone10.ENTRY_UNSEEN), "the morning scene")
	_expect(_g.state.inventory.has("IT-CELLAR-KEY") and _g.state.clues.has("CL-LAUNDRY"), "the cellar key; the laundry")
	_expect(_g.state.active_goals().has("G-42"), "G-42 (%s)" % str(_g.state.active_goals()))
	_expect(Zone10.clock_hour(_g.state) == 9 and PatchLayers.shown(_g.state, "clock_09"), "nine on the hall clock")
	_expect(not PatchLayers.shown(_g.state, "clock_23"), "the evening clock off")
	await _shot("kitchen")
	# the cellar door: the key works by itself
	await _close_all(ex)
	await _tap_hs(ex, "HS-KIT-CELLAR")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	_expect(_g.state.gate_open("GT-P24") and _g.state.vp == "VP-CEL-1", "П24: down into the cellar (%s)" % _g.state.vp)
	_expect(_heard("DLG-CEL-001"), "the cellar the first time")
	await _shot("cellar")
	# the boiler door before the gauges
	await _close_all(ex)
	await _tap_hs(ex, "HS-CEL-DOOR")
	_expect(_g.state.vp == "VP-CEL-1" and _heard("DLG-CEL-030"), "«Не поддаётся»")
	await _close_all(ex)
	# QA r2 Н-1: with the valve key the door says two lines (030, then «Шток не идёт…» 031); the floor search opened
	#   at once must cut both — the second one waited in the queue and came out over the puzzle
	await _quiet(ex)
	var had_key: bool = _g.state.inventory.has("IT-VALVE-KEY")
	if not had_key:
		_g.state.inventory.append("IT-VALVE-KEY")
	ex._on_tapped({"type": "hotspot", "id": "HS-CEL-DOOR"})
	await _frames(4)
	var waiting: Array = ex.queued_lines() + [str(ex._sub_id)]
	_expect(waiting.has("DLG-CEL-031"), "Н-1: the door with the key — «Шток не идёт» is on its way (%s)" % [waiting])
	if not had_key:
		_g.state.inventory.erase("IT-VALVE-KEY")
	ex.open_puzzle("PZ-CEL-02")
	await _frames(4)
	await create_timer(0.5).timeout
	for id in ["DLG-CEL-030", "DLG-CEL-031"]:
		_expect(not (ex._sub_panel.visible and str(ex._sub_id) == id) and not ex.queued_lines().has(id),
			"Н-1: CEL-02 opens clean — no %s on screen or waiting (%s)" % [id, ex.queued_lines()])
	await _solve(ex, "PZ-CEL-02")
	_expect(_g.state.clues.has("CL-CRUMBS"), "the crumbs (CL-CRUMBS)")
	await _close_all(ex)
	await _tap_hs(ex, "HS-CEL-GAUGES")
	await _solve(ex, "PZ-CEL-04")
	await _close_all(ex)
	await _tap_hs(ex, "HS-CEL-DOOR")
	await create_timer(1.0).timeout
	await _skip_scenes(ex)
	_expect(_g.state.is_solved("PZ-CEL-05") and _g.state.gate_open("GT-P31") and _g.state.vp == "VP-BOIL-1",
		"the valve key on the stem: the boiler room (%s)" % _g.state.vp)
	_expect(_heard("DLG-CEL-032") and _heard("DLG-BOIL-001"), "the stem turns; the boiler room the first time")
	await _shot("boiler")
	await _view(ex, 0.0, 40.0, "boiler_up_000")                   # QA r1 М-2: the shafts from the west wall
	await _view(ex, 270.0, 40.0, "boiler_up_270")
	await _view(ex, 0.0, 0.0, "")
	if lvl == "normal" and shots_dir != "":
		ex.open_map()                                               # QA r1 М-3: «Подвал», the label clear of the steps
		await _frames(6)
		await _shot("map_basement")
		await _close_all(ex)
	await _close_all(ex)
	await _tap_hs(ex, "HS-BOIL-PIPES")
	_expect(_heard("DLG-BOIL-020") and _screen(ex, "PZ-BOIL-02") == null, "the pipes wait for the scheme")
	await _close_all(ex)
	await _solve(ex, "PZ-BOIL-03")
	_expect(_g.state.clues.has("CL-STEAM-ROUTE") and _g.state.snapshots.has("SNAP-BOIL-ROUTE"), "the route of the steam")
	await _close_all(ex)
	await _solve(ex, "PZ-BOIL-02")
	await _close_all(ex)
	await _solve(ex, "PZ-BOIL-01")
	_expect(_g.state.inventory.has("IT-FEATHER-6") and _g.state.clues.has("CL-PATH-F6"), "the sixth feather")
	if lvl == "hard":
		await _close_all(ex)
		await _tap_hs(ex, "HS-BOIL-FIREBOX")
		_expect(_g.state.clues.has("CL-BOILER-WARM"), "the boiler still warm")
		await _solve(ex, "PZ-BOIL-04")
		_expect(_g.state.clues.has("CL-FELIX-PLAN") and _g.state.snapshots.has("SNAP-PLANS-BURNT"), "the burnt plans")
	_expect(not _g.state.has("ev." + Zone10.LUNCH), "no lunch before the passage")
	if study:
		await _study(ex)
	else:
		await _cellar(ex)
	_expect(_g.state.has("ev." + Zone10.LUNCH) and _heard("DLG-Z10-LUNCH-001"), "one o'clock: Martha's bell")
	_expect(Zone10.clock_hour(_g.state) == 13 and _g.state.active_goals().has("G-46"), "one o'clock; G-46 (%s)" % str(_g.state.active_goals()))
	# the threshold: the passage is closed until zone 11
	var hs := "HS-STUDY-BOOKCASE" if study else "HS-CEL-RACKS"
	await _close_all(ex)
	await _tap_hs(ex, hs)
	var th := Zone10.threshold_line(_g.state)
	_expect(_heard(th), "the threshold: «%s»" % th)
	_expect(_g.state.vp == ("VP-STUDY-1" if study else "VP-CEL-1"), "no way on through the passage (%s)" % _g.state.vp)
	await _shot("threshold")
	# the kitchen: Martha's «Садитесь»
	await _close_all(ex)
	await _move(ex, "VP-KIT-1")
	await _talk(ex, "MARTHA", [])
	_expect(_heard("DLG-MARTHA-Z10-020"), "«Садитесь»")
	var card: Node = await _confirm_card(ex)
	_expect(card != null, "something left downstairs: the confirm card")
	if card != null and lvl == "easy":
		_press(card, _g.t("UI-END10-07"))             # «Остаться»
		await _frames(4)
		_expect(main._screen == ex and not _g.state.has("ev." + Zone10.END) and not _g.state.has("ev." + Zone10.SIT),
			"«Остаться»: the morning goes on")
		await _talk(ex, "MARTHA", [])
		card = await _confirm_card(ex)
	if card != null:
		_press(card, _g.t("UI-END10-06"))             # «Обедать»
	for i in 100:
		await create_timer(0.1).timeout
		if not is_instance_valid(ex) or main._screen != ex:
			break
	await _frames(5)
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen10", "«Конец зоны 10»")
	await _shot("end10")
	var stats := Zone10.end_stats(_g.state)
	var want: int = {"normal": 8, "easy": 8, "hard": 9}[lvl]
	_expect(stats["puzzles"] == want and stats["puzzles_total"] == 11, "puzzles %s (want %d)" % [str(stats), want])
	_expect(_g.load_game() and _g.state.has("ev." + Zone10.END) and _g.state.slice_ended, "the save after the end")


## Ф-V-1, the study: Julian's topic leads onto the slots (BIL-03), then the bookcase door (STUDY-06).
func _study(ex: Node) -> void:
	await _close_all(ex)
	await _move(ex, "VP-BIL-1")
	await _talk_to_puzzle(ex, "JULIAN", "JUL10.night", "PZ-BIL-03")
	await _solve(ex, "PZ-BIL-03")
	_expect(_g.state.clues.has("CL-JULIAN-SHELF") and _heard("DLG-JUL10-021"), "Julian: the bookcase (CL-JULIAN-SHELF)")
	await _close_all(ex)
	await _move(ex, "VP-STUDY-1")
	_expect(PatchLayers.shown(_g.state, "bookcase_seam"), "the seam on the bookcase")
	await _close_all(ex)
	await _solve(ex, "PZ-STUDY-06")
	_expect(_g.state.gate_open("GT-P32"), "П32: the bookcase opens")
	await _close_all(ex)
	await _view(ex, 227.0, 0.0, "study1_bookcase_open")        # QA r1 В-5: the layer sharp from VP-STUDY-1


## Ф-V-1, the cellar: the flour from the pantry (CEL-01), then the rack handles (CEL-03).
func _cellar(ex: Node) -> void:
	await _close_all(ex)
	await _move(ex, "VP-CEL-1")
	await _tap_hs(ex, "HS-CEL-RACKS")
	_expect(_heard("DLG-CEL-040") and _screen(ex, "PZ-CEL-01") == null, "the racks: nothing without flour")
	await _close_all(ex)
	await _move(ex, "VP-KIT-1")
	await _tap_hs(ex, "HS-KIT-PANTRY")
	_expect(_g.state.inventory.has("IT-FLOUR") and _heard("DLG-KIT-Z10-010"), "a handful of flour")
	await _close_all(ex)
	await _move(ex, "VP-CEL-1")
	await _solve(ex, "PZ-CEL-01")
	_expect(_g.state.clues.has("CL-DRAFT"), "the draught (CL-DRAFT)")
	await _close_all(ex)
	await _solve(ex, "PZ-CEL-03")
	_expect(_g.state.gate_open("GT-P33"), "П33: the rack moves")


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
	if pz == "PZ-BOIL-01":
		await _column_fits(scr, pz)
		await _buttons_big(scr, pz, "open")
	if pz == "PZ-CEL-02":
		# QA r1 М-6: the boiler door's «Не поддаётся…» does not hang over the floor search
		_expect(not (ex._sub_panel.visible and str(ex._sub_id) == "DLG-CEL-030"), "CEL-02: no stale thought of the boiler door")
	await _shot(pz + "_open")
	if pz == "PZ-CEL-03":
		await _buttons_big(scr, pz, "before the snapshot")
	if pz in ["PZ-CEL-03", "PZ-BOIL-02", "PZ-STUDY-06"]:
		await _sources(scr, pz)
	if pz == "PZ-CEL-03":
		await _column_fits(scr, pz)
		await _buttons_big(scr, pz, "the snapshot attached")
	if pz == "PZ-CEL-02":
		var t0 := str(Zone7Puzzles.pier03_targets(scr._v)[0])
		scr.tap_board(scr.spot_pos(t0))
		_expect(Array(scr.input["found"]).has(t0), "CEL-02: a tap on the %s finds it" % t0)
	if pz == "PZ-CEL-04":
		scr.pour(0, 1)
		_expect(int(scr.input["n"]) == 1, "CEL-04: a cock turned, one transfer")
		scr.reset_gauges()
		_expect(int(scr.input["n"]) == 0, "CEL-04: «Сбросить» — from the start")
	var m: Variant = Zone10Puzzles.mistake(_g.data, pz, _lvl)
	if pz == "PZ-BOIL-02" and _lvl == "easy":
		m = null                                    # easy: the steam is seen at once — there is no «Пустить пар»
	if mistake and m != null:
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		if _lvl == "easy":
			_expect(not scr.locked(), "%s easy: no pause after a mistake (decision 83)" % pz)
		await _shot(pz + "_mistake")
		await _wait_unlock(scr)
	var sol: Variant = Zone10Puzzles.solution(_g.data, pz, _lvl)
	scr.set_answer(sol)
	if not scr._done:
		scr.check()
	if pz == "PZ-BOIL-01" and _lvl == "hard":
		await _frames(2)
		_expect(int(scr.input.get("stage", 1)) == 2 and not scr._done, "BOIL-01 hard: the feather under black grease")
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
	_expect(not str(tx["opened"]).contains("[") and not str(tx["opened"]).contains("opened."),
		"%s: «Открылось» without a raw key «%s» (QA r1 В-3)" % [pz, tx["opened"]])
	if not pz in NO_REACTION:
		_expect(tx["reaction"] != "" and not tx["reaction"].contains("{"), "%s: Clara's reaction «%s»" % [pz, tx["reaction"]])
		_expect(tx["logic"] != "" and not tx["logic"].contains("{"), "%s: «Почему»: %s" % [pz, tx["logic"]])
	await _shot(pz + "_solved")
	scr._continue.call()
	await create_timer(0.6).timeout
	await _skip_scenes(ex)
	_expect(_g.state.is_solved(pz), "%s: solved in the state" % pz)


func _confirm_card(ex: Node) -> Node:
	await _frames(4)
	for c in ex._overlays.get_children():
		if c.get_script() != null and c.get_script().get_global_name() == "Overlay" and not c.is_queued_for_deletion():
			for b: Node in c.find_children("*", "Button", true, false):
				if (b as Button).text == _g.t("UI-END10-06"):
					await _shot("end_confirm")
					return c
	return null


func _press(card: Node, text: String) -> void:
	for b: Node in card.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_expect(false, "the button «%s» on the card" % text)


## QA r2 (мелочи): the lever's note on the gear panel, the fifth row of handles on hard (the snapshot attached) — in
## view on 1600 × 720, no scrolling.
func _column_fits(scr: Node, pz: String) -> void:
	await _frames(3)
	var sc: Node = scr.side.get_parent()
	while sc != null and not (sc is ScrollContainer):
		sc = sc.get_parent()
	if sc != null:
		var need: float = scr.side.get_combined_minimum_size().y
		var parts: Array = []
		for c in scr.side.get_children():
			if c is Control and (c as Control).visible:
				parts.append("%s %.0f" % [c.get_class(), (c as Control).get_combined_minimum_size().y])
		_expect(need <= (sc as Control).size.y + 1.0, "%s: the column fits without scrolling (%.0f of %.0f px: %s)"
			% [pz, need, (sc as Control).size.y, ", ".join(parts)])


## The director (48 dp): every button of the handles' screen at least 96 × 96 px on 1600 × 720; «Приложить» (when
## offered) and the first row of handles in view without scrolling.
func _buttons_big(scr: Node, pz: String, when: String) -> void:
	await _frames(3)
	var sc: Control = null
	var n: Node = scr.side.get_parent()
	while n != null and not (n is ScrollContainer):
		n = n.get_parent()
	sc = n as Control
	for b: Node in scr.find_children("*", "Button", true, false):
		var bt := b as Button
		if not bt.is_visible_in_tree():
			continue
		_expect(bt.size.x >= 96.0 and bt.size.y >= 96.0, "%s (%s): «%s» %.0f × %.0f px (≥ 96)"
			% [pz, when, bt.text, bt.size.x, bt.size.y])
		if sc != null and sc.is_ancestor_of(bt) and (bt.text == _g.t("pz.attach") or bt.text == _g.t("pz.cel03.turn_left")
				and bt.get_parent().get_index() == 0):
			var r := bt.get_global_rect()
			_expect(sc.get_global_rect().encloses(r), "%s (%s): «%s» in view without scrolling" % [pz, when, bt.text])
