extends SceneTree
## Zone 13 smoke run — the finale to the end of the game (slice-13-spec v0.3; decisions 87, 88, 90), on every level,
## test values. From a save made on the «Конец зоны 12» screen (slice_13.yaml debug test_starts z13_enter):
## «Продолжить» → that screen, «Дальше» → the observatory (G-53): the rings before the eyepiece (Clara's line, no
## screen), the eyepiece with the glasses (OBS-01; a wrong thing — no mistake), the bearing (OBS-02), the table (OBS-03;
## after a wrong shutter no light on normal / hard), the pins (OBS-04), the feathers turned over in the bag (decision 90),
## the crown (OBS-05) → the documents → Felix at the hatch (G-55) → the accusation: a wrong accused (the refutation, a
## mistake), a wrong sheet (cleared on normal / hard), the chips are clue cards only → Felix runs, the grilles, the night
## → the epilogue (Tarn's box: solved on easy / normal, «Открою в поезде» on hard; the film) → the final screen (the
## mistakes on every level, no score) → the credits → the main menu «Дело закрыто» → «Продолжить» shows the final
## screen again, «Новая игра» keeps the mark.
##   headless:     godot --headless --path game -s res://tests/smoke_zone13.gd
##   screenshots:  xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_zone13.gd -- --shots=/abs/dir

## Puzzles whose solve card has no reaction — none.
const NO_REACTION: Array = []
## Rule 29 / C.4: the screens with sources beside them (easy at once, normal «Приложить», hard a pick of everything).
const SOURCED := ["PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04", "PZ-OBS-05"]
const SETTINGS_SMOKE := "user://settings_smoke13.json"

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


## Screenshots only: the panorama turned to yaw / pitch, then the shot.
func _view(ex: Node, yaw: float, pitch: float, name: String) -> void:
	if shots_dir == "":
		return
	ex.pano.yaw = yaw
	ex.pano.pitch = pitch
	if name != "":
		await _shot(name)


## spec v0.5 4.5: the observatory's layers on VP-OBS-1 now — the ones of the chain and of the level.
func _obs_layers(want: Array, why: String) -> void:
	var lv := {"easy": "obs_globe_face_l", "normal": "obs_globe_face_n", "hard": "obs_globe_face_c"}
	var all := ["obs_scope_lens", "obs_scope_aimed", "obs_table_light", "obs_table_filters", "obs_globe_face_l", "obs_globe_face_n",
		"obs_globe_face_c", "obs_globe_pins", "obs_globe_open", "obs_desk_docs", "obs_felix"]
	var exp_on: Array = want.duplicate()
	exp_on.append(lv[_lvl])
	if _lvl == "hard":
		exp_on.append("obs_table_filters")
	var on: Array = all.filter(func(id: String) -> bool: return PatchLayers.shown(_g.state, id))
	exp_on.sort()
	on.sort()
	_expect(on == exp_on, "layers %s: %s (want %s)" % [why, str(on), str(exp_on)])
	var drawn: Array = PatchLayers.for_vp(_g.state, "VP-OBS-1").map(func(e: Dictionary) -> String: return str(e["id"]))
	_expect(exp_on.all(func(id: String) -> bool: return drawn.has(id)), "layers %s drawn on VP-OBS-1 (%s)" % [why, str(drawn)])


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await _frames(4)
	await RenderingServer.frame_post_draw
	_shot_n += 1
	root.get_texture().get_image().save_png("%s/z13_%02d_%s_%s.png" % [shots_dir, _shot_n, _lvl, name])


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
	for bt: Node in (scr as Node).find_children("*", "Button", true, false):
		if not (bt as Control).is_visible_in_tree():
			continue
		var r: Rect2 = (bt as Control).get_global_rect()
		_expect(r.position.x >= vr.position.x - 1 and r.end.x <= vr.end.x + 1, "%s: button «%s» inside the screen width (%s)" % [pz, (bt as Button).text, r])
		# QA zone 13 r1 С-1 (48 dp, as smoke10): every button at least 96 × 96 px — the numbers and the arrows too
		_expect(r.size.x >= 96.0 and r.size.y >= 96.0, "%s %s: button «%s» %.0f × %.0f px (≥ 96)" % [pz, _lvl, (bt as Button).text, r.size.x, r.size.y])
	# QA r2 С-r2-1: on the observatory's screens all the answer needs is in the column without scrolling
	if pz.left(9) in ["PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04", "PZ-OBS-05"]:
		var sn: Node = (scr.side as Node).get_parent()
		while sn != null and not (sn is ScrollContainer):
			sn = sn.get_parent()
		if sn != null:
			var need := 0.0                    # the controls up to the last one (the status line under them may scroll)
			for c: Node in (scr.side as Node).get_children():
				if c is Control and (c as Control).visible and c != scr.info_label:
					need += (c as Control).get_combined_minimum_size().y + 6.0
			_expect(need - 6.0 <= (sn as Control).size.y + 1.0, "%s %s: the controls fit without scrolling (%.0f of %.0f px)"
				% [pz, _lvl, need - 6.0, (sn as Control).size.y])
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
	if srcs.is_empty():
		return                                      # the source not found in this run (the cutting of zone 2 unread)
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
	var was_path: String = _g.settings_path
	var was_closed: bool = bool(_g.settings.get("case_closed", false))
	_g.settings_path = SETTINGS_SMOKE              # the profile mark of this run never touches the player's settings
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	for lvl in ["normal", "easy", "hard"]:
		_lvl = lvl
		_said = {}
		_g.settings["case_closed"] = false
		_g.delete_save()
		await _zone13(lvl)
	_g.delete_save()
	if FileAccess.file_exists(SETTINGS_SMOKE):
		DirAccess.remove_absolute(SETTINGS_SMOKE)
	_g.settings_path = was_path
	_g.settings["case_closed"] = was_closed
	print("SMOKE ZONE 13: %s (%d problems)" % ["OK" if _fail.is_empty() else "FAILED", _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _zone13(lvl: String) -> void:
	var sp: Dictionary = (_g.data.raw["slice13"]["debug"]["test_starts"][0] as Dictionary).duplicate(true)
	_g.new_game_at(lvl, sp)
	_g.state.vp = "VP-MECH-1"
	_g.state.slice_ended = true                       # a save made on the «Конец зоны 12» screen
	_g.autosave()
	main._continue()
	await _frames(5)
	var e12: Node = main._screen
	_expect(e12 != null and e12.get_script().get_global_name() == "EndScreen12", "«Продолжить» → «Конец зоны 12»")
	if e12 == null or not e12.has_signal("next_zone"):
		return
	var next_found := false
	for b: Node in e12.find_children("*", "Button", true, false):
		if (b as Button).text == _g.t("ui.next"):
			next_found = true
	_expect(next_found, "«Дальше» on «Конец зоны 12»")
	e12.next_zone.emit()
	await _frames(5)
	var ex := _ex()
	_expect(ex != null and ex.get_script().get_global_name() == "ExploreScreen", "«Дальше» goes on into zone 13")
	await create_timer(1.2).timeout
	await _skip_scenes(ex)
	_expect(_g.state.vp == "VP-OBS-1" and Zone13.in_zone(_g.state), "the observatory (%s)" % _g.state.vp)
	_expect(_heard("DLG-Z13-001") and _g.state.active_goals().has("G-53"), "«Купол, телескоп…»; G-53 (%s)" % str(_g.state.active_goals()))
	await _shot("observatory")
	if shots_dir != "":
		# QA r2 К-r2-1: the painting as the hall shows it and as the notebook keeps it — to compare with the screens
		var hc: Node = load("res://scripts/ui/closeup_screen.gd").new().setup("cu_hall_painting", "", "")
		ex._open(hc)
		await _frames(4)
		await _shot("hall_painting")
		hc.close()
		var sv: Node = load("res://scripts/ui/snapshot_view.gd").new().setup("SNAP-HALL-PAINTING")
		ex._open(sv)
		await _frames(4)
		await _shot("notebook_painting")
		sv.close()
		await _frames(2)
	await _obs_layers([], "at the start")
	# the cards before the screens (3.2): Clara's line, no screen
	# v0.5 5.1: the rings light up only after OBS-01 (the eyepiece is 4° from them and goes out then)
	var ids0: Array = Interactions.pano_targets(_g.state, "VP-OBS-1")["hotspots"].map(func(h: Dictionary) -> String: return str(h["id"]))
	_expect(not ids0.has("HS-OBS-SCOPE") and ids0.has("HS-OBS-EYEPIECE"), "before OBS-01: the eyepiece, not the rings (%s)" % str(ids0))
	await _tap_hs(ex, "HS-OBS-TABLE")
	_expect(_heard("DLG-OBS-030") and _screen(ex, "PZ-OBS-03") == null, "the table before the rings")
	await _tap_hs(ex, "HS-OBS-GLOBE")
	_expect(_heard("DLG-OBS-040") and _screen(ex, "PZ-OBS-04") == null, "the pins before the table")
	# OBS-01: the glasses; a wrong thing first — no mistake
	await _close_all(ex)
	await _tap_hs(ex, "HS-OBS-EYEPIECE")
	await _frames(4)
	var eye: Node = await _open(ex, "PZ-OBS-01")
	if eye != null:
		var errs := int(_g.state.stats_for("PZ-OBS-01")["errors"])
		eye.use_item("IT-TICKET")
		_expect(int(_g.state.stats_for("PZ-OBS-01")["errors"]) == errs and not eye._done, "OBS-01: a wrong thing — no mistake")
		await _wait_unlock(eye)
	await _solve(ex, "PZ-OBS-01", false)
	_expect(_g.state.clues.has("CL-SCOPE-READY"), "CL-SCOPE-READY")
	await _obs_layers(["obs_scope_lens"], "after OBS-01")
	var ids1: Array = Interactions.pano_targets(_g.state, "VP-OBS-1")["hotspots"].map(func(h: Dictionary) -> String: return str(h["id"]))
	_expect(ids1.has("HS-OBS-SCOPE") and not ids1.has("HS-OBS-EYEPIECE"), "after OBS-01: the rings, the eyepiece gone (%s)" % str(ids1))
	await _close_all(ex)
	await _tap_hs(ex, "HS-OBS-SCOPE")
	await _frames(4)
	await _solve(ex, "PZ-OBS-02")
	_expect(_g.state.clues.has("CL-SCOPE-AIMED"), "CL-SCOPE-AIMED")
	await _obs_layers(["obs_scope_aimed"], "after OBS-02")
	await _close_all(ex)
	await _tap_hs(ex, "HS-OBS-TABLE")
	await _frames(4)
	_expect(_heard("DLG-OBS-033") == (lvl == "hard"), "the rod of glasses after the table only on hard")
	await _solve(ex, "PZ-OBS-03")
	_expect(_g.state.clues.has("CL-STARS-MAP"), "CL-STARS-MAP")
	await _close_all(ex)
	await _tap_hs(ex, "HS-OBS-GLOBE")
	await _frames(4)
	await _solve(ex, "PZ-OBS-04")
	_expect(_g.state.clues.has("CL-GLOBE-PINS") and _g.state.active_goals().has("G-54"), "CL-GLOBE-PINS; G-54 (%s)" % str(_g.state.active_goals()))
	# decision 90: the feathers turn over in the bag — the dial and its hand; F1 its own name
	for it in ["IT-OWLPATH", "IT-FEATHER-2", "IT-FEATHER-3", "IT-FEATHER-4", "IT-FEATHER-5", "IT-FEATHER-6", "IT-SIGNET", "IT-WELD-SEAL"]:
		_expect(_g.state.inventory.has(it), "the bag holds %s for the crown" % it)
	await _close_all(ex)
	# shots of the layers after OBS-04 (after OBS-05 the accusation opens over the panorama at once)
	await _obs_layers(["obs_scope_aimed", "obs_table_light", "obs_globe_pins"], "after OBS-04")
	await _view(ex, 330.0, -8.0, "obs_layers_west")
	await _view(ex, 35.0, -14.0, "obs_layers_east")
	await _view(ex, 0.0, 0.0, "")
	var ii: Node = load("res://scripts/ui/item_inspect.gd").new().setup("IT-OWLPATH")
	ex._open(ii)
	await _frames(3)
	var flip: Node = ii.find_child("Flip", true, false)
	_expect(flip != null, "F1: «Перевернуть»")
	ii.flip()
	await _frames(2)
	_expect(ii.back_on and ii._dial.visible and ii._name_l.text == _g.t("item.feather1"), "F1: its back, its own name")
	_expect(ii.back_mark() == int(_g.data.values("IT-FEATHER-1", lvl).get("back_mark", -1)), "F1: the hand by back_mark")
	await _shot("feather1_back")
	await _close_all(ex)
	var i6: Node = load("res://scripts/ui/item_inspect.gd").new().setup("IT-FEATHER-6")
	ex._open(i6)
	await _frames(3)
	i6.flip()
	_expect(i6.back_on and i6.back_mark() == int(_g.data.values("IT-FEATHER-6", lvl).get("back_mark", -1)), "F6: the back read")
	await _close_all(ex)
	await _tap_hs(ex, "HS-OBS-GLOBE")
	await _frames(4)
	await _solve(ex, "PZ-OBS-05")
	for d in ["DOC-WILL", "DOC-CONFESSION", "DOC-BLUEPRINTS"]:
		_expect(_g.state.documents.has(d), "the globe opens: %s" % d)
	# Felix comes up with the globe's papers (EV-FELIX-ARRIVES may already be set): his layer follows the event
	var after05 := ["obs_scope_aimed", "obs_table_light", "obs_globe_pins", "obs_globe_open", "obs_desk_docs"]
	if _g.state.has("ev." + Zone13.FELIX):
		after05.append("obs_felix")
	await _obs_layers(after05, "after OBS-05")
	# Felix at the hatch → the accusation opens by itself
	var acc: Node = null
	for i in 100:
		await create_timer(0.1).timeout
		await _skip_scenes(ex)
		acc = _screen(ex, "PZ-CASE-05")
		if acc != null:
			break
	_expect(_g.state.has("ev." + Zone13.FELIX) and _heard("DLG-FELIX13-006"), "Felix's scene")
	await _obs_layers(["obs_scope_aimed", "obs_table_light", "obs_globe_pins", "obs_globe_open", "obs_desk_docs", "obs_felix"], "Felix at the hatch")
	_expect(_g.state.active_goals().has("G-55"), "G-55 (%s)" % str(_g.state.active_goals()))
	_expect(acc != null, "the accusation opens after the scene")
	if acc == null:
		return
	await _accuse(ex, acc)
	# Felix runs, the grilles, the night → the epilogue
	for i in 200:
		await create_timer(0.1).timeout
		if not is_instance_valid(ex) or main._screen != ex:
			break
		await _skip_scenes(ex)
	_expect(_g.state.has("ev.EV-TOWER-LOCK") and _g.state.clues.has("CL-ACCUSED"), "the grilles hold; CL-ACCUSED")
	_expect(_g.state.has("ev." + Zone13.NIGHT) and _g.state.has("ev." + Zone13.END), "the night; the end of the zone")
	_expect(Array(_g.get_meta("videos_log", [])).has("vid_felix_grate"), "the film of the run")
	await _epilogue()
	var end: Node = main._screen
	_expect(end != null and end.get_script() != null and end.get_script().get_global_name() == "EndScreen13", "the final screen")
	if end == null or end.get_script().get_global_name() != "EndScreen13":
		return
	await _frames(3)
	await _shot("final")
	var ml: Label = end.find_child("Mistakes", true, false)
	_expect(ml != null and ml.text == _g.t("UI-END13-05", {"n": 2}), "decision 88: the mistakes on %s (%s)" % [lvl, ml.text if ml else "—"])
	var cp: Label = end.find_child("CasePage", true, false)
	var page := "nb.casepage.final.nogift" if lvl == "hard" else "nb.casepage.final"
	_expect(cp != null and cp.text == _g.t(page), "the final case page %s" % page)
	for lb: Node in end.find_children("*", "Label", true, false):
		_expect(not (lb as Label).text.contains("{"), "final screen: label filled «%s»" % (lb as Label).text.left(60))
	_expect(bool(_g.settings.get("case_closed", false)) and FileAccess.file_exists(SETTINGS_SMOKE), "«Дело закрыто» saved for the profile")
	_expect(_g.load_game() and Zone13.game_ended(_g.state), "the save after the end")
	# «Титры» → the credits → the main menu with the mark
	_press(end, _g.t("UI-END13-07"))
	await _frames(4)
	var cr: Node = main._screen
	_expect(cr != null and cr.get_script().get_global_name() == "CreditsScreen", "the credits")
	await _shot("credits")
	if cr != null and cr.has_method("skip"):
		cr.skip()
	await _frames(4)
	var menu: Node = main._screen
	_expect(menu != null and menu.get_script().get_global_name() == "MainMenu", "the credits → the main menu")
	_expect(menu != null and menu.find_child("CaseClosed", true, false) != null, "the main menu: «Дело закрыто»")
	await _shot("menu_closed")
	# no free walk: «Продолжить» shows the final screen again; a new game keeps the mark
	main._continue()
	await _frames(4)
	_expect(main._screen != null and main._screen.get_script().get_global_name() == "EndScreen13", "«Продолжить» → the final screen, not the house")
	_g.new_game("normal")
	_expect(bool(_g.settings.get("case_closed", false)), "a new game keeps «Дело закрыто»")
	main.show_main_menu()
	await _frames(3)


func _open(ex: Node, pz: String) -> Node:
	var scr: Node = _screen(ex, pz)
	if scr == null:
		ex.open_puzzle(pz)
		await _frames(4)
		scr = _screen(ex, pz)
	return scr


## CASE-05 (6.6): a wrong accused — the refutation scene, a mistake (decision 88), «Кто же тогда?», the pause on
## normal / hard; Felix; the chips — clue cards only; a wrong sheet (cleared on normal / hard); the answer.
func _accuse(ex: Node, scr: Node) -> void:
	await _layout(scr, "PZ-CASE-05")
	await _shot("accusation_who")
	scr.accuse_who("julian")
	await _frames(3)
	for i in 100:
		var sc: Node = null
		for c in scr.get_children():
			if c.get_script() != null and c.get_script().get_global_name() == "ScenePlayer" and not c.is_queued_for_deletion():
				sc = c
		if sc == null:
			break
		_note_scene(sc)
		sc.skip()
		await _frames(2)
	_expect(_heard("DLG-CASE05-REF-JUL-1") and _heard("FB-CASE05-WHO"), "Julian refuted; «Кто же тогда?»")
	_expect(int(_g.state.stats_for("PZ-CASE-05")["errors"]) == 1 and scr.card_visible(), "a wrong accused — a mistake")
	_expect(scr.locked() == (_lvl != "easy"), "the pause after a wrong accused only on normal / hard")
	await _wait_unlock(scr)
	scr.accuse_who("felix")
	await _frames(3)
	var chips: Array = scr.chips()
	_expect(not chips.is_empty() and chips.all(func(c: String) -> bool: return c.begins_with("CL-") and not (c in Zone13Puzzles.POOL_EXCLUDE)),
		"the chips are clue cards only (%d)" % chips.size())
	if _lvl == "easy":
		var tray: Array = _g.data.values("PZ-CASE-05", "easy").get("tray", [])
		_expect(chips.all(func(c: String) -> bool: return c in tray) and chips.size() <= 6, "easy: the tray (%s)" % str(chips))
	await _layout(scr, "PZ-CASE-05")
	await _shot("accusation_why")
	var m: Variant = Zone13Puzzles.mistake(_g.data, "PZ-CASE-05", _lvl)
	scr.set_answer(m)
	scr.check()
	await _frames(3)
	_expect(int(_g.state.stats_for("PZ-CASE-05")["errors"]) == 2 and scr.card_visible(), "a wrong sheet — a mistake")
	if _lvl != "easy":
		_expect(Dictionary(scr.input["fill"]).is_empty(), "%s: the sheet cleared after the mistake" % _lvl)
	else:
		_expect(_heard("FB-CASE05-E-1"), "easy: the gap's own reaction")
		# spec v0.4 п. 3: one mistake per gap at most — the same gap missed again is not counted
		var mf := Dictionary(Dictionary(m).get("fill", {}))
		var again := str(mf.get(1, mf.get("1", "")))
		if again != "":
			scr.place_chip(1, again)
			await _frames(3)
			_expect(int(_g.state.stats_for("PZ-CASE-05")["errors"]) == 2, "easy: a second wrong chip in the same gap — no new mistake")
	_expect(scr.locked() == (_lvl != "easy"), "the pause after a wrong sheet only on normal / hard")
	await _wait_unlock(scr)
	scr.set_answer(Zone13Puzzles.solution(_g.data, "PZ-CASE-05", _lvl))
	if not scr._done:
		scr.check()
	await _frames(3)
	_expect(scr._done, "CASE-05: solved")
	if scr._done:
		await _finish(ex, scr, "PZ-CASE-05")


func _note_scene(sc: Node) -> void:
	for ln in sc.lines:
		_said[str(ln)] = true


## The epilogue: the scenes skipped one by one, Tarn's box solved (easy / normal) or «Открою в поезде» (hard), the film.
func _epilogue() -> void:
	var seen_gift := false
	for i in 1200:
		var ep: Node = main._screen
		if ep == null or ep.get_script() == null:
			await create_timer(0.05).timeout
			continue
		var cls: String = ep.get_script().get_global_name()
		if cls == "EndScreen13":
			break
		if cls != "EpiloguePlayer":
			await create_timer(0.05).timeout
			continue
		if is_instance_valid(ep.scene):
			_note_scene(ep.scene)
			ep.scene.skip()
		elif is_instance_valid(ep.gift) and not ep.gift.is_queued_for_deletion():
			var gf: Node = ep.gift
			if not seen_gift:
				seen_gift = true
				await _layout(gf, "PZ-STUDY-07")
				await _shot("gift")
				if _lvl == "hard":
					gf.open_later()
				else:
					var bad := int(_g.state.stats_for("PZ-STUDY-07")["errors"])
					gf.pick_sign("owl")
					_expect(int(_g.state.stats_for("PZ-STUDY-07")["errors"]) == bad + 1, "the box: a wrong sign — a mistake")
					await _wait_unlock(gf)
					gf.set_answer(Zone13Puzzles.solution(_g.data, "PZ-STUDY-07", _lvl))
					gf.check()
			else:
				var rv: Node = gf.reward_view if is_instance_valid(gf.reward_view) else null
				if rv != null:
					if rv.waiting():
						rv.take_all()
					var read: Node = _find(rv, "ReadView")
					if read and not read.is_queued_for_deletion():
						read.next()
				elif gf._done and gf._continue.is_valid():
					gf._continue.call()
		await create_timer(0.05).timeout
	_expect(_heard("DLG-EPI-001") and _heard("DLG-EPI-073"), "the epilogue E1 … E6")
	if _lvl == "hard":
		_expect(_heard("DLG-EPI-GIFT-SKIP") and not _g.state.is_solved("PZ-STUDY-07"), "hard: «Открою в поезде»")
	else:
		_expect(_g.state.is_solved("PZ-STUDY-07") and _g.state.inventory.has("IT-TARN-LOUPE"), "the gift opened: Tarn's spectacles")
	_expect(Array(_g.get_meta("videos_log", [])).has("vid_final"), "the final film")
	await _frames(3)


func _solve(ex: Node, pz: String, mistake: bool = true) -> void:
	var scr: Node = await _open(ex, pz)
	_expect(scr != null, "%s: the screen opens" % pz)
	if scr == null:
		return
	await _layout(scr, pz)
	await _shot(pz + "_open")
	if pz in SOURCED:
		await _sources(scr, pz)
	var m: Variant = Zone13Puzzles.mistake(_g.data, pz, _lvl)
	if mistake and m != null:
		var errs := int(_g.state.stats_for(pz)["errors"])
		scr.set_answer(m)
		scr.check()
		await _frames(3)
		_expect(int(_g.state.stats_for(pz)["errors"]) > errs and scr.card_visible(), "%s: the mistake is noticed" % pz)
		await _shot(pz + "_mistake")
		if _lvl != "easy":
			if scr.mode == "obs_crown":
				_expect(str(scr.input["drums"]) == str([0, 0, 0, 0, 0, 0]), "%s %s: the drums back to 0" % [pz, _lvl])
			else:
				_expect(str(scr.input) == str(scr._fresh()), "%s %s: the sheet cleared after the mistake (%s)" % [pz, _lvl, str(scr.input)])
			if scr.mode == "obs_table":
				_expect(scr._dark13 and not scr._lit, "%s %s: no light after a wrong shutter" % [pz, _lvl])
		_expect(scr.locked() == (_lvl != "easy"), "%s %s: the pause after a mistake only on normal / hard" % [pz, _lvl])
		await _wait_unlock(scr)
	var sol: Variant = Zone13Puzzles.solution(_g.data, pz, _lvl)
	scr.set_answer(sol)
	if not scr._done:
		await _layout(scr, pz + " (answer set)")          # the second stage (the drums) and the attached sources
		await _shot(pz + "_answer")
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

