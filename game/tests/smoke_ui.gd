extends SceneTree
## UI smoke run: drives the real screens through the whole slice and fails on script errors.
##   headless:     godot --headless --path game -s res://tests/smoke_ui.gd
##   screenshots:  xvfb-run godot --path game --rendering-driver opengl3 -s res://tests/smoke_ui.gd -- --shots=/abs/dir
## Exit code 0 = the flow finished; script errors are reported by the engine on stderr.

var shots_dir := ""
var main: Control
var _shot_n := 0
var _next_n := 0
var _fail: Array = []
var _g: Node
var _tones: Array = []          # reaction tones in the main run, in order


## Waits (≤ 3 s) for the goal plate to show `expected` (after a solve card / a move) and returns its text.
func _plate(ex: Node, expected: String) -> String:
	for i in 60:
		if ex.goal_plate_text() == expected:
			break
		await create_timer(0.05).timeout
	return ex.goal_plate_text()


## A point of the scene where a tap picks this thing (the centre if it wins there; zones overlap on the render).
func _pier_zone(id: String) -> Vector2:
	var lay: Dictionary = _g.data.layout("PZ-PIER-01")
	for o in lay["objects"]:
		if o["id"] == id:
			var r: Array = o["rect"]
			var c := Vector2(r[0] + r[2] * 0.5, r[1] + r[3] * 0.5)
			if SearchLogic.hit(lay, _g.state.difficulty, c).get("id", "") == id:
				return c
			for gy in range(1, 10):
				for gx in range(1, 10):
					var p := Vector2(r[0] + r[2] * gx / 10.0, r[1] + r[3] * gy / 10.0)
					if SearchLogic.hit(lay, _g.state.difficulty, p).get("id", "") == id:
						return p
			return c
	return Vector2.ZERO


## Looks at a thing on the PIER-01 scene and puts it into point i (through the screen's own taps).
func _put(scr: Node, id: String, i: int) -> void:
	var o: Dictionary = scr.tap_at(_pier_zone(id))
	_expect(o.get("id", "") == id and scr.look_obj == id, "PIER-01: tap looks at %s (got %s)" % [id, o.get("id", "")])
	scr.tap_claim(i)
	_expect(scr.slots[i] == id and scr.look_obj == "", "PIER-01: %s put into point %d" % [id, i + 1])


func _a() -> Node:
	return root.get_node("Audio")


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
	var img := root.get_texture().get_image()
	_shot_n += 1
	img.save_png("%s/%02d_%s.png" % [shots_dir, _shot_n, name])


func _is(n: Node, cls: String) -> bool:
	return n != null and n.get_script() != null and n.get_script().get_global_name() == cls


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


## Presses "Next ›" on a solved puzzle screen (the real button) and waits.
func _next(scr: Node) -> void:
	# v2.0-C.1: a reward is shown on the velvet and taken first (GATE-03: the study key on its hook)
	# brief 97 п. 3: before it, the opened container's close-up for a moment (reward.show_closeup — GATE-03)
	var flashed := false
	for i in 30:
		if "closeup_flash" in scr and is_instance_valid(scr.closeup_flash):
			flashed = true
			if i == 0:
				await _shot("%s_closeup_flash" % scr.pz.to_lower())
			await create_timer(0.3).timeout
			continue
		if not ("reward_view" in scr) or not is_instance_valid(scr.reward_view):
			break
		if scr.reward_view.waiting():
			await _frames(2)
			await _shot("%s_reward" % scr.pz.to_lower())
			scr.reward_view.take_all()
		await create_timer(0.3).timeout
	await _frames(3)
	var sc_asset := str(scr.node().get("reward", {}).get("show_closeup", {}).get("asset", ""))
	if sc_asset != "":
		_expect(scr.closeup_flashed == sc_asset, "%s: the opened container's close-up was shown before the reward (%s)" % [scr.pz, flashed])
	_expect(scr._done and scr._action != null and scr._action.visible, "%s: Next button after solving" % scr.pz)
	_expect(scr.card_visible() and scr.card_layout()["fits"], "%s: solved card fits on screen %s" % [scr.pz, str(scr.card_layout())])
	var tx: Dictionary = scr.solved_texts()
	_expect(tx["reaction"] != "" and not tx["reaction"].contains("{") and tx["reaction"] == _g.data.line_text(scr.reaction["line"], _g.lang(), PuzzleRules.logic_params(scr.pz, _g.state.difficulty, _g.lang(), _g.data)),
		"%s: solve card shows Clara's reaction %s" % [scr.pz, str(scr.reaction)])
	_expect(tx["why"] == _g.t("pz.card.why") and tx["logic"] == PuzzleRules.logic_text(scr.pz, _g.state.difficulty, _g.lang(), _g.data), "%s: «Почему» + logic line" % scr.pz)
	_expect(tx["opened"].begins_with(_g.t("pz.card.opened", {"list": ""})), "%s: «Открылось»: %s" % [scr.pz, tx["opened"]])
	_expect(_g.state.last_reaction_tag == str(scr.reaction["tag"]), "%s: last_reaction_tag saved" % scr.pz)
	_tones.append(str(scr.reaction["tag"]))
	# «Открыто»: a real tap on an empty spot (not the button) continues, like «Дальше ›» (owner 28.11)
	await create_timer(0.32).timeout
	_next_n += 1
	var p: Vector2 = _screen_points()[[5, 0, 7, 1, 2][_next_n % 5]]   # top edge, corners, left edge — no buttons there
	await _real_tap(p)
	await _frames(5)
	_expect(not is_instance_valid(scr) or scr.is_queued_for_deletion() or not scr.is_inside_tree(), "solved puzzle: a tap at %s continues" % p)


func _move(ex: Node, vp: String) -> void:
	ex._move_to(vp, [])
	await create_timer(1.0).timeout
	_expect(_g.state.vp == vp, "moved to " + vp)


func _tap(ctrl: Control, pos: Vector2) -> void:
	var ev := InputEventScreenTouch.new()
	ev.position = pos
	ev.pressed = true
	ctrl._gui_input(ev)
	ev = InputEventScreenTouch.new()
	ev.position = pos
	ev.pressed = false
	ctrl._gui_input(ev)


## Taps the transition mark leading to `to` through the real picker (on its screen position) and waits.
func _walk(ex: Node, to: String) -> void:
	var mark: Dictionary = {}
	for e in ex.pano.exits:
		if e["to"] == to:
			mark = e
	_expect(not mark.is_empty(), "mark to %s at %s" % [to, _g.state.vp])
	if mark.is_empty():
		return
	ex.pano.look_at_angles(float(mark["yaw"]), clampf(float(mark["pitch"]) + 8.0, -40.0, 40.0))
	await _frames(2)
	var sp: Dictionary = ex.pano.screen_pos(float(mark["yaw"]), float(mark["pitch"]))
	var pk: Dictionary = ex.pano.pick(sp["pos"] + Vector2(0, 40))      # on the label plate under the mark
	_expect(pk["type"] == "exit" and ex._exits[pk["index"]]["to"] == to, "label of the mark to %s is tappable: %s" % [to, str(pk)])
	ex._on_tapped(pk)
	await create_timer(1.0).timeout
	await _skip_scenes(ex)                   # zone 2: the study door plays FELIX_OUT first (spec 1.2 п. 8)
	_expect(_g.state.vp == to, "walked to " + to)


## Zone 2: skips the scenes the explore screen plays (the entry DLG-HALL-001…008, FELIX_OUT) with «Пропустить», the
## porch lines by taps, until the screen is free again (≤ 8 s).
func _skip_scenes(ex: Node) -> void:
	for i in 160:
		if not is_instance_valid(ex):
			return
		var sc: Node = ex.get("scene")
		if sc != null and is_instance_valid(sc):
			if sc.skippable:
				sc.skip()
			else:
				sc.box._advance()
		elif not ex._busy:
			return
		await create_timer(0.05).timeout
	await _frames(3)


## A tap during the short guard after a frame/line appears is not lost: it continues once the guard ends (≤ 0.3 s).
func _check_guard_taps() -> void:
	var tc: Control = load("res://scripts/ui/tap_catcher.gd").new()
	root.add_child(tc)
	await process_frame
	_expect(tc.guard <= 0.3, "tap guard ≤ 0.3 s")
	await _real_tap(root.get_visible_rect().size * 0.5)
	_expect(not tc.is_done(), "tap during the guard waits for the guard")
	await create_timer(0.35).timeout
	_expect(tc.is_done(), "tap during the guard is not lost")
	tc.queue_free()
	var box: Control = load("res://scripts/ui/dialogue_box.gd").new()
	root.add_child(box)
	box.play(["DLG-INTRO-003", "DLG-INTRO-004"], "frame")
	box._shown_chars = 1e9
	await _real_tap(Vector2(10, 10))
	_expect(box._i == 0, "dialogue: tap during the guard waits")
	await create_timer(0.3).timeout
	await _frames(2)
	_expect(box._i == 1, "dialogue: tap during the guard is not lost (line %d)" % box._i)
	box.queue_free()
	await _frames(2)


## Centre, four corners, four edge midpoints of the screen (a few px inside).
func _screen_points() -> Array:
	var sz: Vector2 = root.get_visible_rect().size
	var m := 6.0
	return [sz * 0.5, Vector2(m, m), Vector2(sz.x - m, m), Vector2(m, sz.y - m), Vector2(sz.x - m, sz.y - m),
		Vector2(sz.x * 0.5, m), Vector2(sz.x * 0.5, sz.y - m), Vector2(m, sz.y * 0.5), Vector2(sz.x - m, sz.y * 0.5)]


## Control the GUI routes a touch at `p` to (same hit test as for touches).
func _hover(p: Vector2) -> Control:
	var mm := InputEventMouseMotion.new()
	mm.position = p
	mm.global_position = p
	root.push_input(mm, true)
	return root.gui_get_hovered_control()


## A real tap through the viewport, in the Android order: emulated mouse button, then the screen touch.
func _real_tap(p: Vector2) -> void:
	for pressed in [true, false]:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = pressed
		mb.position = p
		mb.global_position = p
		root.push_input(mb, true)
		var st := InputEventScreenTouch.new()
		st.position = p
		st.pressed = pressed
		root.push_input(st, true)
		await process_frame


## A finger drag through Input (as on Android: touch events + emulated mouse), `steps` moves of equal length.
## Points are in viewport units; Input takes window pixels (the stretch transform maps them).
func _drag(from_v: Vector2, to_v: Vector2, steps: int = 10) -> void:
	var xf := root.get_final_transform()
	var from := xf * from_v
	var to := xf * to_v
	var t := InputEventScreenTouch.new()
	t.position = from
	t.pressed = true
	Input.parse_input_event(t)
	Input.flush_buffered_events()
	await process_frame
	var last := from
	for i in range(1, steps + 1):
		var p := from.lerp(to, float(i) / steps)
		var d := InputEventScreenDrag.new()
		d.position = p
		d.relative = p - last
		last = p
		Input.parse_input_event(d)
		Input.flush_buffered_events()
		await process_frame
	t = InputEventScreenTouch.new()
	t.position = to
	t.pressed = false
	Input.parse_input_event(t)
	Input.flush_buffered_events()
	await _frames(3)


## A list scrolls by a finger drag over its items and by dragging the scroll bar (playtest 29.11 п. 19б).
func _check_scroll(sc: ScrollContainer, name: String) -> void:
	_expect(sc != null and _is(sc, "TouchScroll"), "%s: touch scroll list" % name)
	if sc == null:
		return
	await _frames(3)
	var bar: VScrollBar = sc.get_v_scroll_bar()
	var room := bar.max_value - bar.page
	_expect(room > 20.0, "%s: the list is longer than the screen (%.0f)" % [name, room])
	if room <= 20.0:
		return
	sc.scroll_vertical = 0
	await _frames(2)
	var r := sc.get_global_rect()
	var from := Vector2(r.position.x + r.size.x * 0.4, r.end.y - 30.0)
	await _drag(from, from - Vector2(0, minf(220.0, r.size.y - 60.0)), 12)
	var after_finger := sc.scroll_vertical
	_expect(after_finger > 20, "%s: a finger drag over the items scrolls the list (%d)" % [name, after_finger])
	# the bar: grab it at the top and pull down
	sc.scroll_vertical = 0
	await _frames(2)
	var br := bar.get_global_rect()
	_expect(br.size.x >= 40.0, "%s: scroll bar ≥ 20 dp wide (%.0f)" % [name, br.size.x])
	var g0 := Vector2(br.get_center().x, br.position.y + 30.0)
	await _drag(g0, g0 + Vector2(0, br.size.y * 0.5), 10)
	_expect(sc.scroll_vertical > 20, "%s: dragging the scroll bar scrolls (%d)" % [name, sc.scroll_vertical])


func _intro_sig(intro: Node) -> String:
	var box: Node = _find(intro, "DialogueBox")
	return "%s/%s/%d" % [intro.frame_id, str(box.get_instance_id()) if box else "-", box._i if box else -1]


func _look(ex: Node, name: String, yaws: Array, pitch: float = 0.0) -> void:
	ex._sub_queue.clear()         # subtitles of the arrival lines would cover the view in the pictures
	ex._sub_time = 0.001
	for y in yaws:
		ex.pano.look_at_angles(float(y), pitch)
		ex.pano.reset_marks()
		await _frames(3)
		await _shot("nav_%s_yaw%03d" % [name, int(y)])



## The intro slideshow through real taps (decision 1): every slide is shot, «Пропустить» is always on screen, a tap
## goes to the next slide, the owl's base stays ≥ 2.5 s, the theme and the slide sounds bed play and seek together.
func _intro_slides() -> void:
	var intro: Node = main._screen
	_expect(_is(intro, "IntroPlayer"), "intro slideshow opened")
	if not _is(intro, "IntroPlayer"):
		return
	_expect(_a().track_rel("music") == "music/intro_theme" and _a().track_rel("bed") == "sfx/intro_sfx_bed", "intro: theme and slide sounds bed started")
	var waits := {"S1": 2.2, "S2": 4.6, "S3": 0.8, "S4": 2.6, "S5": 1.6, "S6": 3.4, "S7": 0.9}
	var seen := []
	var guard := 0
	while is_instance_valid(intro) and main._screen == intro and not intro.done and guard < 12:
		guard += 1
		var sid: String = intro.slide_id
		seen.append(sid)
		_expect(intro._skip.is_visible_in_tree(), "intro %s: «Пропустить» visible" % sid)
		await create_timer(float(waits.get(sid, 1.0))).timeout
		await _shot("intro_%s" % sid.to_lower())
		if sid == "S2":
			_expect(intro.shown_text().length() > 10 and intro._badge.text != "", "S2: the letter appears, «Письмо — в блокноте»")
			_expect(_g.state.documents.has("DOC-LETTER"), "S2 gives the letter")
		if sid == "S3":
			_expect(_g.state.inventory.has("IT-OWL") and _g.state.snapshots.has("SNAP-OWL-BASE"), "S3 gives the owl and its snapshot")
			await _real_tap(Vector2(800, 400))
			await _frames(3)
			_expect(intro.slide_id == "S3", "owl base: an early tap waits for 2.5 s")
			await create_timer(2.0).timeout
			await _frames(3)
			_expect(intro.slide_id == "S4", "owl base: the waiting tap goes on at 2.5 s (now %s)" % intro.slide_id)
			continue
		if sid == "S6":
			_expect(_g.state.has("line.DLG-INTRO-028"), "S6: Martha's line about the coat (→ S-01)")
		var before: int = intro.index
		var seeks: int = _a().music_log.size()
		await _real_tap(Vector2(800, 400))
		await _frames(3)
		if not is_instance_valid(intro) or intro.done:
			break
		_expect(intro.index == before + 1, "intro %s: a tap goes to the next slide" % sid)
		if not intro.done:
			_expect(absf(intro.elapsed - float(intro._starts[intro.index])) < 0.6, "intro: the timeline jumps to the next cue (%.2f)" % (intro.elapsed - float(intro._starts[intro.index])))
		_expect(_a().music_log.size() == seeks, "intro: a tap seeks, never restarts the theme")
	for sid in ["S1", "S2", "S3", "S4", "S5", "S6", "S7"]:
		_expect(sid in seen, "intro slide %s shown" % sid)
	await create_timer(0.5).timeout
	await _frames(5)


## «Пропустить» on a fresh game: 0.8 s fade, everything the slides give, straight into the game.
func _intro_skip() -> void:
	main._start_new("easy")
	await _frames(5)
	var intro: Node = main._screen
	await create_timer(0.6).timeout
	var b: Button = intro._skip
	await _real_tap(b.get_global_rect().get_center())
	await _frames(3)
	_expect(intro.skipped, "skip: the button works by a real tap")
	await _shot("intro_skip_fade")
	await create_timer(1.2).timeout
	await _frames(5)
	_expect(_is(main._screen, "ExploreScreen"), "skip → the game")
	var st: GameState = _g.state
	_expect(st.inventory.has("IT-OWL") and st.documents.has("DOC-LETTER") and st.snapshots.has("SNAP-OWL-BASE"), "skip grants the owl, the letter, the snapshot")
	_expect(st.has("line.DLG-INTRO-028") and st.active_goals().has("S-01") and st.active_goals().has("G-00"), "skip: S-01 and G-00 open")


## Real taps on the dialogue plate until the talk shows its menu (or closes).
func _talk_through(dlg: Node) -> void:
	var guard := 0
	while is_instance_valid(dlg) and dlg.is_inside_tree() and dlg.state != "menu" and guard < 40:
		guard += 1
		var box: Node = dlg.box()
		if box:
			box._shown_chars = 1e9
		await _real_tap(Vector2(800, 640))
		await create_timer(0.3).timeout
		await _frames(2)


## Martha at the gate (spec 14.2, 14.3): the forced meeting when walking to the drive, the menu of 7 topics, a topic,
## the farewell, the car driving away in view.
func _gate_talk(ex: Node) -> void:
	var st: GameState = _g.state
	var martha: Dictionary = {}
	for f in ex.pano.figures:
		if f["id"] == "NPC:MARTHA":
			martha = f
	_expect(not martha.is_empty() and martha["talk"], "Martha stands at the gate with «…»")
	var car: bool = ex.pano.figures.any(func(f: Dictionary) -> bool: return str(f["id"]).begins_with("PROP:"))
	_expect(car, "Martha's car at the gate")
	ex.hide_goal_plate()
	ex.pano.look_at_angles(330.0, 0.0)
	await _frames(4)
	await _shot("npc_gate_martha")
	# walking to the drive without talking: Martha calls out
	var mark: Dictionary = {}
	for e in ex.pano.exits:
		if e["to"] == "VP-ALLEY-1":
			mark = e
	ex.pano.look_at_angles(float(mark["yaw"]), float(mark["pitch"]) + 8.0)
	await _frames(2)
	var pk: Dictionary = ex.pano.pick(ex.pano.screen_pos(float(mark["yaw"]), float(mark["pitch"]))["pos"] + Vector2(0, 40))
	ex._on_tapped(pk)
	await create_timer(0.6).timeout
	_expect(ex.dialog != null and st.vp == "VP-GATE-1", "forced meeting: walking to the drive opens the talk")
	if ex.dialog == null:
		return
	await _shot("npc_gate_intro")
	await _talk_through(ex.dialog)
	_expect(ex.dialog.state == "menu" and ex.dialog.menu_topics().size() == 7, "gate: 7 topics on the menu: %s" % str(ex.dialog.menu_topics()))
	_expect(ex.dialog._tut.visible, "UI-TUT-11 on the first menu")
	await _shot("npc_gate_topics")
	ex.dialog.on_back()          # leave without the farewell: Martha stays
	await create_timer(0.5).timeout
	_expect(ex.dialog == null and NpcLogic.where(st, "MARTHA") == "gate", "Back closes the talk, Martha stays")
	# a real tap on Martha
	ex.pano.look_at_angles(float(martha["yaw"]), float(martha["pitch"]))
	await _frames(3)
	pk = ex.pano.pick(ex.pano.screen_pos(float(martha["yaw"]), float(martha["pitch"]))["pos"])
	_expect(pk["type"] == "hotspot" and pk["id"] == "NPC:MARTHA", "the picker finds Martha: %s" % str(pk))
	await _real_tap(ex.pano.screen_pos(float(martha["yaw"]), float(martha["pitch"]))["pos"])
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null and dlg.state == "menu", "tap on Martha: straight to the menu (intro once)")
	if dlg == null:
		return
	var b: Button = dlg.topic_button("MARTHA.coat")
	var tsc: ScrollContainer = _find(dlg, "TouchScroll")
	await _check_scroll(tsc, "gate: topic list")          # 7 topics scroll by a finger (designer: list with scroll)
	tsc.ensure_control_visible(b)
	await _frames(3)
	await _real_tap(b.get_global_rect().get_center())
	await _frames(3)
	_expect(dlg.state == "topic", "topic chosen by a real tap")
	await _shot("npc_gate_topic_line")
	await _talk_through(dlg)
	_expect(NpcLogic.heard(st, "MARTHA.coat") and dlg.topic_button("MARTHA.coat").text.begins_with("✓"), "heard topic: tick")
	await _shot("npc_gate_topics_heard")
	b = dlg.topic_button("")
	await _real_tap(b.get_global_rect().get_center())
	await _frames(3)
	_expect(dlg.state == "farewell", "farewell chosen")
	await _talk_through(dlg)
	await create_timer(0.5).timeout
	_expect(ex.dialog == null and st.has("ev.EV-MARTA-DRIVE"), "farewell: the talk closes, EV-MARTA-DRIVE")
	_expect(not ex.animating_figures().is_empty(), "the car drives away in view")
	ex.pano.look_at_angles(320.0, 0.0)
	await create_timer(0.5).timeout
	await _shot("gate_car_drives_away")
	await create_timer(2.5).timeout
	_expect(ex.animating_figures().is_empty() and not ex.pano.figures.any(func(f: Dictionary) -> bool: return str(f["id"]) == "NPC:MARTHA"), "car gone, Martha gone")
	_expect(_a().history.any(func(h: Dictionary) -> bool: return h["event"] == "car_drive_away"), "car sound")


## The hosts at the fountain (one screen, two portraits); Martha at the porch; the car behind the fountain bowls.
func _fountain_talk(ex: Node) -> void:
	var st: GameState = _g.state
	var ids: Array = ex.pano.figures.map(func(f: Dictionary) -> String: return f["id"])
	_expect(ids.has("NPC:VERONICA") and ids.has("NPC:FELIX") and ids.has("NPC:MARTHA"), "drive: hosts at the fountain, Martha at the porch: %s" % str(ids))
	ex.hide_goal_plate()
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.pano.look_at_angles(10.0, 0.0)
	await _frames(4)
	await _shot("alley_people_car_behind_fountain")
	ex.talk_to("FELIX")
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null and dlg.dialog_id == "FOUNT", "Felix: the fountain talk")
	if dlg == null:
		return
	_expect(dlg._portraits.has("VERONICA") and dlg._portraits.has("FELIX") and dlg._portraits.has("CLARA"), "two portraits + Clara")
	await _talk_through(dlg)
	await _shot("npc_fountain_topics")
	dlg.choose("FELIX.night")
	await _frames(3)
	await _shot("npc_fountain_felix_alibi")
	await _talk_through(dlg)
	_expect(st.has("line.DLG-FOUNT-030"), "Felix gives his alibi himself")
	dlg.on_back()
	await create_timer(0.5).timeout
	ex.talk_to("MARTHA")
	await create_timer(0.6).timeout
	dlg = ex.dialog
	_expect(dlg != null and dlg.dialog_id == "PORCH", "Martha at the porch")
	if dlg:
		await _talk_through(dlg)
		_expect(dlg.menu_topics()[0] == "MARTHA.car", "porch: «Машина» first")
		await _shot("npc_porch_topics")
		dlg.on_back()
		await create_timer(0.5).timeout


## The fork: prints, Martha's fresh ruts, her car at the porch far away.
func _fork_shots(ex: Node) -> void:
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.hide_goal_plate()
	var ids: Array = ex.pano.figures.map(func(f: Dictionary) -> String: return f["id"])
	_expect(ids.any(func(i: String) -> bool: return i.begins_with("PROP:")), "fork: Martha's car visible at the porch")
	ex.pano.look_at_angles(186.0, -18.0)
	await _frames(4)
	await _shot("fork_ruts")
	ex.pano.look_at_angles(140.0, -5.0)
	await _frames(4)
	await _shot("fork_car_at_porch")


## Map: a tap on a place → card + dashed route along the transitions; no teleport; the mark on the way glows.
func _map_route(ex: Node) -> void:
	ex.open_map()
	await _frames(6)
	var mp: Node = _find(ex, "MapPanel")
	_expect(mp != null, "map opens")
	if mp == null:
		return
	var v = mp.view
	await _real_tap(v.get_global_transform() * v.marker_pos("VP-GATE-1"))
	await create_timer(0.4).timeout
	_expect(_g.state.vp == "VP-PIER-1", "map: no teleport")
	_expect(v.selected == "VP-GATE-1" and v.route() == ["VP-PIER-1", "VP-PATH-1", "VP-ALLEY-2", "VP-ALLEY-1", "VP-GATE-1"], "map: route along the transitions: %s" % str(v.route()))
	var card: Array = v.card_lines()
	_expect(card.size() == 2 and card[0] == _g.t("map.route.title", {"place": _g.t("vp.VP-GATE-1")}) and card[1].contains(_g.t("map.route.sep")), "map: place card + directions: %s" % str(card))
	_expect(mp.route_label.text.contains(card[1]) and mp.close_route.visible, "map side: directions and «Закрыть маршрут»")
	await _shot("map_route_to_gate")
	mp.close()
	await _frames(4)
	_expect(ex.pano.route_to == "VP-PATH-1", "panorama: the mark on the way glows (%s)" % ex.pano.route_to)
	for e in ex.pano.exits:
		if e["to"] == "VP-PATH-1":
			ex.pano.look_at_angles(float(e["yaw"]), float(e["pitch"]) + 10.0)
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	await _frames(4)
	await _shot("pier_route_mark")
	await _walk(ex, "VP-PATH-1")
	_expect(ex.pano.route_to == "VP-ALLEY-2", "route follows the walk (%s)" % ex.pano.route_to)
	ex.open_map()
	await _frames(4)
	mp = _find(ex, "MapPanel")
	if mp:
		mp.close_route.pressed.emit()
		await _frames(2)
		_expect(_g.route_to == "" and not mp.close_route.visible, "«Закрыть маршрут» clears the route")
		mp.close()
		await _frames(3)
	_expect(ex.pano.route_to == "", "no glowing mark without a route")

## Navigation tour (owner 27.11): every panorama in several directions, marks with labels, place captions,
## the zone map (button and notebook tab) — for orientation only, no travel from it (owner 29.11).
func _tour() -> void:
	var g := _g
	g.new_game_at("normal", {"vp": "VP-GATE-1"})
	main._explore(false)
	await _frames(5)
	var ex: Node = main._screen
	ex._show_place("VP-GATE-1")
	await _frames(10)
	_expect(ex.place_caption() == g.t("vp.VP-GATE-1"), "place caption on entering: " + ex.place_caption())
	await _shot("nav_gate1_caption")
	var gate_mark: Dictionary = ex.pano.exits[1]
	_expect(gate_mark["label"] == g.t("exit.gatehouse") and gate_mark["locked"], "gatehouse mark: label and lock")
	_expect(ex.pano.exits[0]["fresh"], "unvisited target → mark glows")
	await _look(ex, "gate1", [0, 33, 120, 180, 270])
	await _walk(ex, "VP-ALLEY-1")
	await _shot("nav_alley1_arrived")
	await _look(ex, "alley1", [0, 60, 180, 270])
	await _walk(ex, "VP-ALLEY-2")
	await _look(ex, "fork", [0, 60, 190, 300], -20.0)
	await _walk(ex, "VP-PATH-1")
	await _look(ex, "path1", [0, 90, 200])
	await _walk(ex, "VP-PIER-1")
	await _look(ex, "pier1", [0, 160, 300])
	await _map_route(ex)
	await _walk(ex, "VP-ALLEY-2")
	await _walk(ex, "VP-PATH-1")
	await _walk(ex, "VP-PIER-1")
	# map: button on the game screen
	ex.open_map()
	await _frames(6)
	var mp: Node = _find(ex, "MapPanel")
	_expect(mp != null, "map opens from the game screen")
	if mp:
		await _shot("nav_map_pier")
		var v = mp.view
		_expect(v.vp_at(v.marker_pos("VP-GATE-1")) == "VP-GATE-1", "visited gate is on the map")
		_expect(v.vp_at(v.marker_pos("VP-GATE-2")) == "", "not visited gatehouse: only a «?»")
		_expect("VP-GATE-2" in v.known(), "gatehouse known (a mark leads there)")
		# owner 29.11 п. 21: no teleport — a real tap on a visited place keeps the player where they are
		await _real_tap(v.get_global_transform() * v.marker_pos("VP-GATE-1"))
		await create_timer(1.0).timeout
		_expect(g.state.vp == "VP-PIER-1" and ex.has_overlay(), "map: a tap on the gate does not teleport")
		mp.close()
		await _frames(3)
	# notebook → map tab
	ex.open_notebook()
	await _frames(4)
	var nb: Node = _find(ex, "NotebookPanel")
	if nb:
		nb._select("map")
		await _frames(6)
		await _shot("nav_notebook_map")
		_expect(nb.map_view != null and nb.map_view.vp_at(nb.map_view.marker_pos("VP-PIER-1")) == "VP-PIER-1", "notebook map: pier visited")
		await _real_tap(nb.map_view.get_global_transform() * nb.map_view.marker_pos("VP-GATE-1"))
		await create_timer(1.0).timeout
		_expect(g.state.vp == "VP-PIER-1", "notebook map: no teleport either")
		nb.close()
		await _frames(2)
	# gatehouse inside, hard: the wall clock is drawn by the game where the hotspot is
	g.new_game_at("hard", {"vp": "VP-GATE-2", "solved": ["PZ-GATE-01"]})
	main._explore(false)
	await _frames(5)
	ex = main._screen
	var wc := false
	for dc in ex.pano.decals:
		wc = wc or dc.get("kind") == "wallclock"
	_expect(wc, "hard: wall clock overlay in the gatehouse")
	await _look(ex, "gate2_hard", [0, 60, 180, 300])
	await _check_item_cards(ex)


## Owner 10.12: a real tap on a thing without a close-up of its own shows it large in a frame, its line runs as the
## subtitle, a tap closes the card and the panorama answers again. The wall clock (hard, drawn by the game) — a live
## card; the pier's lifebuoy — a card cut from the panorama.
func _check_item_cards(ex: Node) -> void:
	for step in [["VP-GATE-2", "HS-GATE-WALLCLOCK", true], ["VP-PIER-1", "HS-PIER-LIFEBUOY", false]]:
		var hid: String = step[1]
		if _g.state.vp != step[0]:
			_g.new_game_at(_g.state.difficulty, {"vp": step[0], "solved": ["PZ-GATE-01"]})
			main._explore(false)
			await _frames(6)
			ex = main._screen
			await _skip_scenes(ex)
		ex._sub_queue.clear()
		ex._sub_time = 0.001
		var pos: Dictionary = _g.data.hotspot(hid)["pos"]
		ex.pano.look_at_angles(float(pos["yaw"]), float(pos["pitch"]))
		await _frames(3)
		await _real_tap(ex.pano.screen_pos(float(pos["yaw"]), float(pos["pitch"]))["pos"])
		await _frames(8)
		var card: Node = _find(ex, "ItemCard")
		_expect(card != null and card.hotspot == hid, "%s: a real tap shows the item card" % hid)
		if card == null:
			continue
		_expect(card.is_live() == step[2], "%s: live card %s" % [hid, step[2]])
		if not step[2]:
			_expect(card.picture() != null and _g.data.texture_path("cu", str(card.card["asset"])).begins_with("res://assets/cu/auto/"), "%s: card picture cut from the panorama" % hid)
		_expect(ex.current_line().get("src", "") == hid, "%s: its line on screen with the card: %s" % [hid, str(ex.current_line())])
		_expect(not ex.pano.interactive, "%s: the panorama waits under the card" % hid)
		await _shot("item_card_%s" % hid)
		await _real_tap(card.frame_rect().get_center())
		await _frames(4)
		_expect(_find(ex, "ItemCard") == null, "%s: a tap closes the card" % hid)
		_expect(ex.pano.interactive, "%s: the panorama answers again" % hid)


## A real tap (through the viewport) on the house behind the fountain at angles `at` (yaw, pitch).
func _tap_front_door(ex: Node, lvl: String, at: Vector2) -> void:
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.hide_goal_plate()
	ex.pano.look_at_angles(0.0, 3.0)
	await _frames(4)
	var sp: Dictionary = ex.pano.screen_pos(at.x, at.y)
	var pk: Dictionary = ex.pano.pick(sp["pos"])
	_expect(pk["type"] == "hotspot" and pk["id"] == "HS-ALLEY-FRONTDOOR", "%s: the house behind the fountain is the door: %s" % [lvl, str(pk)])
	if lvl == "hard":
		_g.settings["debug_overlay"] = true
		ex._set_targets(_g.state.vp)
		await _shot("alley_hit_zones_debug_hard")
		_g.settings["debug_overlay"] = false
		ex._set_targets(_g.state.vp)
	await _real_tap(sp["pos"])
	await _frames(3)


## The «К дому» mark next to the fountain: a real tap on its label plate opens the door — zone 2: straight into the
## hall even with a puzzle still open (no «enter / stay» card any more, slice-02-spec 8.1 handoff).
func _tap_door_mark(ex: Node, lvl: String) -> void:
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	ex.hide_goal_plate()
	var mark: Dictionary = {}
	for e in ex.pano.exits:
		if e.get("hotspot", "") == "HS-ALLEY-FRONTDOOR":
			mark = e
	_expect(not mark.is_empty() and mark["label"] == _g.t("mark.to_house") and not mark["locked"], "%s: «К дому» mark, open with the key" % lvl)
	if mark.is_empty():
		return
	ex.pano.look_at_angles(float(mark["yaw"]) - 14.0, 0.0)
	await _frames(4)
	await _shot("alley_mark_to_house_%s" % lvl)
	var sp: Dictionary = ex.pano.screen_pos(float(mark["yaw"]), float(mark["pitch"]))
	await _real_tap(sp["pos"] + Vector2(0, 50))           # on the label plate
	await create_timer(0.5).timeout
	await _skip_scenes(ex)
	await create_timer(1.0).timeout
	_expect(not ex.has_overlay(), "%s: no confirm card any more" % lvl)
	_expect(_g.state.vp == "VP-CORR-1" and _g.state.has("ev.EV-ZONE2-ENTER"), "%s: the mark → the door → the house (EV-ZONE2-ENTER, the entry ends at the study door)" % lvl)


## Zone 2 (programmer A stubs): the house walked by its marks — hall → living room → window table → back → dining →
## kitchen → back → corridor → the study (the key from the gatehouse) → alcove → the terrace to the drive; every
## viewpoint shot at several yaws (screenshots: builds/zone2-shots via --shots).
func _house_walk() -> void:
	var g := _g
	g.new_game_at("normal", {"vp": "VP-HALL-1", "solved": ["PZ-GATE-01", "PZ-GATE-03"], "events": ["EV-ZONE2-ENTER"]})
	main._explore(false)
	await _frames(5)
	var ex: Node = main._screen
	_expect(g.state.inventory.has("IT-STUDY-KEY"), "house: the study key in the bag")
	# zone 2 (spec 1.2 п. 7): in the house no zone-1 step goal; the plate names the study door (G-03 «…восточный коридор»)
	var want_g03: String = g.t("UI-GOAL-NEW", {"goal": g.t("goal.g03.where_house")})
	var plate_h: String = await _plate(ex, want_g03)
	_expect(plate_h.begins_with(want_g03) and not g.state.active_goals().has("G-01"), "house: goal plate G-03 (got «%s»)" % plate_h)
	ex.hide_goal_plate()
	await _look(ex, "hall", [0, 50, 90, 180, 270, 315])
	for step in [["VP-LIV-1", [0, 40, 80, 140, 180, 320]], ["VP-HALL-1", []],
			["VP-DIN-1", [0, 45, 290]], ["VP-KIT-1", [0, 40, 95, 135, 205]], ["VP-DIN-1", []], ["VP-HALL-1", []],
			["VP-CORR-1", [0, 52, 180, 270]], ["VP-STUDY-1", [0, 345, 90, 180]], ["VP-STUDY-2", [0, 60, 120, 250, 300]]]:
		await _walk(main._screen, str(step[0]))
		if not step[1].is_empty():
			await _look(main._screen, str(step[0]).to_lower().replace("vp-", ""), step[1])
			await _house_closeups(main._screen, str(step[0]))
	# the terrace from inside (director 11.12): one tap opens it and goes out to the drive
	main._screen._on_tapped({"type": "hotspot", "id": "HS-STUDY-TERRACE"})
	await create_timer(1.5).timeout
	_expect(g.state.gate_open("GT-P19"), "terrace opened from inside")
	_expect(g.state.vp == "VP-ALLEY-1", "one tap: out through the terrace to the drive: %s" % g.state.vp)
	g.delete_save()


## Every close-up zone of a house viewpoint opens its rendered picture (no empty screens) — shot for the owner.
func _house_closeups(ex: Node, vp_id: String) -> void:
	for hid in _g.data.viewpoint(vp_id).get("hotspots", []):
		var act: Dictionary = _g.data.hotspot(hid).get("action", {})
		if act.get("kind") != "closeup":
			continue
		ex._sub_queue.clear()
		ex._sub_time = 0.001
		ex._on_tapped({"type": "hotspot", "id": hid})
		await _frames(5)
		var cu: Node = _find(ex, "CloseupScreen")
		_expect(cu != null, "%s: close-up opens" % hid)
		await _shot("zone2_%s" % str(act.get("asset", hid)))
		if cu:
			cu.close()
		await _frames(3)


## Playtest 29.11 п. 7: 20 taps on the locked terrace door queue one line, not 20; another object cuts it.
func _check_object_lines(ex: Node) -> void:
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	await _frames(2)
	var terr: Dictionary = _g.data.hotspot("HS-ALLEY-TERRACE")["pos"]
	ex.pano.look_at_angles(float(terr["yaw"]), float(terr["pitch"]))
	await _frames(3)
	var c: Vector2 = ex.pano.screen_pos(float(terr["yaw"]), float(terr["pitch"]))["pos"]
	for i in 20:
		await _real_tap(c)
	await _frames(2)
	var cur: Dictionary = ex.current_line()
	_expect(cur.get("src", "") == "HS-ALLEY-TERRACE", "terrace: its line is on screen: %s" % str(cur))
	_expect(ex.queued_lines().is_empty(), "20 taps on the terrace door → no queue: %s" % str(ex.queued_lines()))
	await _shot("terrace_line_once")
	var tw: Dictionary = _g.data.hotspot("HS-ALLEY-TOWERDOOR")["pos"]
	ex.pano.look_at_angles(float(tw["yaw"]), float(tw["pitch"]))
	await _frames(3)
	await _real_tap(ex.pano.screen_pos(float(tw["yaw"]), float(tw["pitch"]))["pos"])
	await _frames(3)
	cur = ex.current_line()
	_expect(cur.get("src", "") == "HS-ALLEY-TOWERDOOR", "another object cuts the terrace line: %s" % str(cur))
	_expect(not ex.queued_lines().has(_g.data.hotspot("HS-ALLEY-TERRACE")["action"]["line"]), "terrace line not waiting")
	# the rain barrel (п. 8 — opened an empty screen): a real tap opens its rendered close-up
	var bar: Dictionary = _g.data.hotspot("HS-ALLEY-BARREL")["pos"]
	ex.pano.look_at_angles(float(bar["yaw"]), float(bar["pitch"]))
	await _frames(3)
	await _real_tap(ex.pano.screen_pos(float(bar["yaw"]), float(bar["pitch"]))["pos"])
	await _frames(5)
	var cu: Node = _find(ex, "CloseupScreen")
	_expect(cu != null and cu.asset == "cu_alley_barrel", "barrel: a real tap opens its close-up")
	if cu:
		_expect(_g.data.texture_path("cu", "cu_alley_barrel").begins_with("res://assets/cu/"), "barrel close-up: rendered picture")
		await _shot("closeup_barrel")
		cu.close()
		await _frames(3)
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	await _frames(2)


## Visible texts under a node: labels, buttons, rich labels (parsed).
func _texts(n: Node, out: Array = []) -> Array:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return out
	if n is Label and (n as Label).text.strip_edges() != "":
		out.append((n as Label).text)
	elif n is Button and (n as Button).text.strip_edges() != "":
		out.append((n as Button).text)
	elif n is RichTextLabel and (n as RichTextLabel).get_parsed_text().strip_edges() != "":
		out.append((n as RichTextLabel).get_parsed_text())
	for c in n.get_children():
		_texts(c, out)
	return out


## Texts in the other language: Cyrillic on EN; on RU an English word (3+ Latin letters).
func _foreign(texts: Array, lang: String) -> Array:
	var re := RegEx.new()
	re.compile("[А-Яа-яЁё]" if lang == "en" else "[A-Za-z]{3,}")
	return texts.filter(func(t: String) -> bool: return re.search(t) != null)


func _one_language(where: String, root_n: Node, ex: Node, lang: String) -> void:
	var texts := _texts(root_n)
	if ex != null:
		for m in ex.pano.exits:
			texts.append(str(m.get("label", "")))
	var bad := _foreign(texts, lang)
	_expect(bad.is_empty(), "language %s, %s: all texts in one language (foreign: %s)" % [lang, where, str(bad)])


## Owner notes art-v3 №2: after switching the language in the game (pause → settings), every button and mark on the
## panorama, the bag, the notebook and a talk are in the new language — and back again.
func _check_language_switch() -> void:
	_g.settings["lang"] = "ru"
	_g.new_game_at("normal", {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"], "items": ["IT-OWL", "IT-TICKET"]})
	main._explore(false)
	await _frames(6)
	var ex: Node = main._screen
	ex.hide_goal_plate()
	for lang in ["en", "ru"]:
		ex.open_pause()
		await _frames(3)
		var pm: Node = ex._overlays.get_child(ex._overlays.get_child_count() - 1)
		var sp: Node = pm.open_settings()
		await _frames(3)
		for b in _find_all(sp, "Button"):
			if (b as Button).text == _g.t("settings.language"):
				(b as Button).pressed.emit()
				break
		await _frames(3)
		_expect(_g.lang() == lang, "settings: the language button switches to %s" % lang)
		_one_language("settings", sp, null, lang)
		sp.close()
		pm.close()
		await _frames(4)
		_one_language("panorama HUD and marks", ex, ex, lang)
		ex._open(load("res://scripts/ui/bag_panel.gd").new())
		await _frames(4)
		_one_language("bag", ex._overlays, null, lang)
		await _clear_overlays(ex)
		ex.open_notebook()
		await _frames(4)
		_one_language("notebook", ex._overlays, null, lang)
		await _clear_overlays(ex)
		ex.talk_to("FELIX")
		await create_timer(0.6).timeout
		if ex.dialog != null:
			var box: Node = ex.dialog.box()
			if box:
				box._shown_chars = 1e9
			await _frames(3)
			_one_language("talk", ex.dialog, null, lang)
		await _clear_overlays(ex)
		await _frames(3)
	_g.settings["lang"] = "ru"


func _find_all(n: Node, cls: String, out: Array = []) -> Array:
	if n.is_class(cls):
		out.append(n)
	for c in n.get_children():
		_find_all(c, cls, out)
	return out


func _clear_overlays(ex: Node) -> void:
	if ex.dialog != null and is_instance_valid(ex.dialog):
		ex.dialog.close()
		await create_timer(0.6).timeout
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)


## Round 7: the difficulty screen on the three phone shapes, RU and EN — every card's text inside its card, the
## common line and the «can't change» note clear of each other and of the buttons, all on screen.
func _check_difficulty_layout() -> void:
	for sz in [Vector2i(1600, 720), Vector2i(1920, 1080), Vector2i(2400, 1080)]:
		root.size = sz
		for lang in ["ru", "en"]:
			_g.settings["lang"] = lang
			main._choose_difficulty()
			await _frames(4)
			var rep: Dictionary = main._screen.layout_report()
			var tag := "difficulty %s %dx%d" % [lang, sz.x, sz.y]
			var scr: Rect2 = rep["screen"]
			for lvl in rep["cards"]:
				var card: Rect2 = rep["cards"][lvl]["card"]
				var desc: Rect2 = rep["cards"][lvl]["desc"]
				_expect(desc.end.y <= card.end.y - 12.0, "%s: %s text inside its card (%.0f ≤ %.0f)" % [tag, lvl, desc.end.y, card.end.y - 12.0])
				_expect(card.end.y <= (rep["common"] as Rect2).position.y, "%s: %s card above the common line" % [tag, lvl])
			for k in ["common", "note", "back", "start"]:
				var r: Rect2 = rep[k]
				_expect(scr.encloses(r), "%s: %s on screen" % [tag, k])
			for k in ["back", "start"]:
				_expect(not (rep["note"] as Rect2).intersects(rep[k]), "%s: the note clear of %s" % [tag, k])
				_expect((rep["common"] as Rect2).end.y <= (rep[k] as Rect2).position.y, "%s: the common line above %s" % [tag, k])
	_g.settings["lang"] = "ru"
	root.size = Vector2i(1600, 720)
	await _frames(2)


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1600, 720)      # the phone's landscape base (the dummy display is square otherwise)
		await process_frame
	var g: Node = root.get_node_or_null("Game")
	_g = g
	_expect(g != null, "autoload Game present")
	if g == null:
		quit(1)
		return
	g.delete_save()
	g.settings["lang"] = "ru"
	g.settings["text_speed"] = "instant"
	g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	await _shot("main_menu")
	_expect(_a().track_rel("music") == "music/menu_loop", "main menu: menu_loop music")

	# difficulty → prologue
	main._choose_difficulty()
	await _frames(3)
	var diff: Control = main._screen
	diff._pick("normal")
	await _shot("difficulty")
	await _check_difficulty_layout()
	main._choose_difficulty()
	await _frames(3)
	main._start_new("normal")
	await _frames(5)
	await _intro_slides()
	await _check_guard_taps()
	_expect(_is(main._screen, "ExploreScreen"), "intro finished into the game screen")
	var st: GameState = g.state
	_expect(st.inventory.has("IT-OWL") and st.inventory.has("IT-TICKET"), "owl and ticket in bag after the intro")
	_expect(st.documents.has("DOC-LETTER") and st.snapshots.has("SNAP-OWL-BASE"), "letter and owl base snapshot after the intro")
	_expect(st.active_goals().has("G-00") and not st.active_goals().has("G-01"), "first goal G-00 «Поговорить с Мартой»: %s" % str(st.active_goals()))
	_expect(absf(PanoMath.yaw_delta(st.yaw, 340.0)) < 1.0, "start at the gate facing Martha (yaw 340): %.1f" % st.yaw)
	await _gate_talk(main._screen)
	_expect(st.has("line.DLG-INTRO-026") and st.has("line.DLG-GATEM-090"), "gate farewell played (G-01, «к озеру никто не ходил»)")
	_expect(st.active_goals().has("G-01") and not st.active_goals().has("G-00"), "goal G-01 open, G-00 closed")

	var ex = main._screen
	await _frames(10)
	# the tutorial prompts are not driven here; the first goal plate comes right after the last of them
	_expect(ex.goal_plate_text() == "", "no goal plate during the tutorial")
	st.tutorial["done"] = true
	var plate0: String = await _plate(ex, g.t("UI-GOAL-NEW", {"goal": g.t("goal.g01")}) + "\n" + g.t("UI-GOAL-ALSO", {"goal": g.t("goal.s01")}))
	_expect(plate0 == g.t("UI-GOAL-NEW", {"goal": g.t("goal.g01")}) + "\n" + g.t("UI-GOAL-ALSO", {"goal": g.t("goal.s01")}), "first plate after the tutorial: " + plate0)
	await _shot("explore_gate1_goal_plate")
	ex.hide_goal_plate()
	await _shot("explore_gate1")
	g.settings["debug_overlay"] = true
	ex._set_targets(st.vp)
	ex.pano.look_at_angles(10, 3)
	await _shot("explore_gate1_debug")
	g.settings["debug_overlay"] = false
	ex._set_targets(st.vp)

	# tap pillars through the real picker (yaw 0, pitch 5)
	ex.pano.look_at_angles(0, 5)
	await _frames(2)
	var centre: Vector2 = ex.pano.size * 0.5
	var p: Dictionary = ex.pano.pick(centre + Vector2(0, -40))
	_expect(p["type"] == "hotspot" and p["id"] == "HS-GATE-PILLARS", "picker finds pillars: %s" % str(p))
	ex._on_tapped(p)
	await _frames(5)
	await _shot("closeup_pillars")
	ex.on_back()
	await _frames(3)
	_expect(not ex.has_overlay(), "back closes close-up")

	# lock → code lock screen (angles from the data = from the 3D blockout)
	var lock_pos: Dictionary = _g.data.hotspot("HS-GATE-LOCK")["pos"]
	ex.pano.look_at_angles(float(lock_pos["yaw"]), float(lock_pos["pitch"]))
	await _frames(2)
	p = ex.pano.pick(ex.pano.size * 0.5)
	_expect(p["id"] == "HS-GATE-LOCK", "picker finds the lock: %s" % str(p))
	ex._on_tapped(p)
	await _frames(5)
	var lock: Node = _find(ex, "CodeLockScreen")
	_expect(lock != null, "code lock opened")
	if lock:
		lock._digits = [5, 7, 3, 6]
		lock._check()
		await _frames(3)
		await _shot("lock_wrong")
		lock._digits = [3, 7, 5, 6]
		for d in lock._drums:
			d.queue_redraw()
		lock._check()
		await _frames(30)
		await _shot("lock_solved")
		var body: Label = lock._card_body
		_expect(body.text.ends_with("пяти и шести."), "lock: logic line complete: " + body.text)
		_expect(lock.solved_texts()["opened"] == g.t("pz.card.opened", {"list": g.t("opened.gatehouse")}), "lock: «Открылось: сторожка»")
		# one mistake above (5736): never the «с первого раза» clean line (QA zone9-blockout r1 М-3) — the story one
		_expect(lock.reaction["tag"] == "story", "first reaction of the slice after a mistake: story, not clean")
		await _next(lock)
	_expect(st.is_solved("PZ-GATE-01") and st.gate_open("GT-P03"), "GATE-01 solved by the screen")

	# the door opened — Clara walks straight in (spec 5.7.1), then the goal plate «New goal: the key»
	var want: String = g.t("UI-GOAL-NEW", {"goal": g.t("goal.g02")})
	var plate: String = await _plate(ex, want)
	_expect(st.vp == "VP-GATE-2", "GATE-01: straight into the gatehouse (goto)")
	_expect(st.has("line.DLG-GATE-004") or ex.queued_lines().has("DLG-GATE-004"), "gatehouse first-entry line")
	_expect(plate == want, "plate after GATE-01: " + plate)
	await _shot("explore_gate2_goal_plate")
	ex._on_tapped({"type": "hotspot", "id": "HS-GATE-RECORDER"})
	await _frames(5)
	await _shot("closeup_gate_tape")
	ex.on_back()
	ex._on_tapped({"type": "hotspot", "id": "HS-GATE-WEATHERLOG"})
	await _frames(5)
	await _shot("document_weather_log")
	ex.on_back()
	# GATE-03 (T19): clock lock — wrong (departure) then 09:40
	ex._on_tapped({"type": "hotspot", "id": "HS-GATE-KEYBOX"})
	await _frames(5)
	var clock: Node = _find(ex, "ClockLockScreen")
	_expect(clock != null, "clock lock opened")
	if clock:
		await _shot("gate03_open")
		_expect(clock.ticket != null and clock.ticket.get_global_rect().end.x < clock._centre().x - clock._radius(), "GATE-03: the ticket lies left of the dial")
		clock.ticket.tapped.emit()
		await _frames(4)
		var tov: Node = clock.get_child(clock.get_child_count() - 1)
		_expect(tov != clock.ticket and _find(tov, "TicketView") != null, "GATE-03: a tap on the ticket opens it on the whole screen")
		await _shot("ticket_full_normal")
		if tov.has_method("close"):
			tov.close()
			await _frames(2)
		clock.set_time(ClockLockLogic.to_min("06:55"))
		clock._check()
		await _frames(3)
		_expect(st.has("line.FB-GATE03-N1"), "GATE-03 normal: departure → N1")
		await _shot("gate03_wrong")
		clock.set_time(ClockLockLogic.to_min("09:40"))
		clock._check()
		await _frames(40)
		await _shot("gate03_solved")
		await _next(clock)
	_expect(st.inventory.has("IT-STUDY-KEY") and not st.inventory.has("IT-TICKET"), "key obtained, ticket → documents")
	_expect(st.documents.has("DOC-TICKET"), "DOC-TICKET in documents")

	# hints on normal: request, wait (debug fast), open
	ex._on_hint()
	await _frames(3)
	_expect(st.hint["pending"], "normal: waiting started")
	await _shot("hint_waiting")
	Hints.tick(st, 1000.0)
	ex._on_hint()
	await _frames(3)
	var card: Node = _find(ex, "HintCard")
	_expect(card != null, "ready card")
	if card:
		await _shot("hint_ready")
		card.think.emit()
		card.close()
	await _frames(3)
	await _shot("hint_thought")
	ex.on_back()
	_expect(st.thoughts_log.size() == 1, "thought journaled")

	# notebook and bag
	ex._open(load("res://scripts/ui/notebook_panel.gd").new())
	await _frames(4)
	await _shot("notebook_case")
	var nb: Node = _find(ex, "NotebookPanel")
	nb._select("clues")
	await _shot("notebook_clues")
	nb._select("questions")
	await _frames(2)
	nb.close()
	ex._open(load("res://scripts/ui/bag_panel.gd").new())
	await _frames(3)
	await _shot("bag")
	var bag: Node = _find(ex, "BagPanel")
	bag._tap("IT-OWL")
	bag._tap("IT-OWL")
	await _frames(3)
	var insp: Node = _find(ex, "ItemInspect")
	_expect(insp != null, "item inspect")
	if insp:
		insp._show_base()
		await _shot("owl_base")
		insp.close()
	bag.close()
	await _frames(2)

	# pause menu & settings language switch
	ex.open_pause()
	await _frames(3)
	await _shot("pause")
	ex.on_back()
	g.set_language("en")
	ex._set_targets(st.vp)
	ex.say(["DLG-GATE-004"])
	await _frames(6)
	await _shot("subtitle_en")
	g.set_language("ru")

	main._explore(false)
	await _frames(2)
	ex = main._screen

	# debug visuals are off in a non-debug build even if the setting was left on
	var was_debug: bool = g.debug_build
	g.debug_build = false
	g.settings["debug_overlay"] = true
	ex._set_targets(st.vp)
	_expect(not ex.pano.show_debug, "release build: no hotspot outlines / HS-IDs")
	g.debug_build = was_debug
	g.settings["debug_overlay"] = false
	ex._set_targets(st.vp)

	# PIER-01 (T08 deduce): «Has the coat been lying here all night?» — look, put things into points, conclusion, Done
	await _move(ex, "VP-PIER-1")
	ex._on_tapped({"type": "hotspot", "id": "HS-PIER-SCENE"})
	await _frames(5)
	var ded: Node = _find(ex, "DeduceScreen")
	_expect(ded != null, "deduce screen opened")
	if ded:
		_expect(ded.tip_visible() and ded.tip_text() == g.t("UI-TUT-10") and not ded.card_visible(), "PIER-01: tutorial UI-TUT-10 on the first opening, as a strip (no card over the scene)")
		_expect(not ded._look_panel.visible or ded.intro_cover(Rect2(ded._look_panel.position, ded._look_panel.size)) == 0.0,
			"PIER-01: the first-open remark covers none of the things %s" % str(Rect2(ded._look_panel.position, ded._look_panel.size)))
		_expect(st.has("line.DLG-PIER-031"), "PIER-01 normal: first-open line DLG-PIER-031")
		_expect(ded._art != null, "PIER-01: the scene is the render of the blockout")
		_expect(ded.question_bar_text() == g.t("pz.pier01.question"), "question in the bar")
		await _shot("pier01_open_normal")
		var o: Dictionary = ded.tap_at(_pier_zone("oilskin"))
		_expect(o.get("id", "") == "oilskin" and st.has("line.DLG-PIER-025") and ded.look_obj == "oilskin", "PIER-01: a look at the oilskin")
		_expect(not ded.card_visible() and not ded.tip_visible() and ded._action.disabled and st.stats_for("PZ-PIER-01")["attempts"] == 0, "a look counts nothing")
		await _shot("pier01_look")
		ded.tap_claim(1)
		_put(ded, "leaves", 0)
		await _shot("pier01_two_points")
		# leave and come back: points are kept
		ded.on_back()
		await _frames(3)
		ex._on_tapped({"type": "hotspot", "id": "HS-PIER-SCENE"})
		await _frames(5)
		ded = _find(ex, "DeduceScreen")
		_expect(ded != null and ded.slots == ["leaves", "oilskin", ""], "PIER-01: points kept after leaving: %s" % str(ded.slots if ded else []))
		ded.tap_claim(1)                       # a filled point without an open look shows its thing again
		_expect(ded.look_obj == "oilskin", "tap on a filled point shows its thing")
		ded.close_look()
		_put(ded, "coat_hem", 2)
		_expect(not ded._action.disabled, "Done ready: three points, no conclusion to pick (v1.4)")
		_expect(ded.caption_of("coat_hem") == g.t("pz.pier01.cap.coat_under"), "point shows the caption of its detail")
		var r: Dictionary = ded.check()
		await _frames(3)
		_expect(not r["ok"] and ded.question_bar_text() == g.t("UI-FB-WRONG") and ded.confidence_now() == [4, 5],
			"PIER-01 normal v1.5: «Неверно», −1 уверенности (4 of 5): %s %s" % [ded.question_bar_text(), str(ded.confidence_now())])
		_expect(not ded.card_visible(), "the result does not cover the scene")
		_expect(ded.slots == ["leaves", "oilskin", "coat_hem"], "keep_right: nothing reset after a mistake")
		await _shot("pier01_wrong_normal")
		_put(ded, "coat", 1)
		r = ded.check()
		_expect(r.get("ok", false), "PIER-01: leaves + dry top + damp underside")
		_expect(ded.question_bar_text() == g.t("pz.pier01.concl.D"), "the conclusion builds itself in the question bar")
		await create_timer(ded.SOLVE_ANIM * 0.5).timeout
		await _shot("pier01_ink_thread")
		await create_timer(ded.SOLVE_ANIM * 0.6 + 0.2).timeout
		await _frames(10)
		_expect(ded._done, "PIER-01 solved after the ink thread")
		await _shot("pier01_solve_card")
		await _next(ded)
	_expect(st.is_solved("PZ-PIER-01") and st.documents.has("DOC-PIER-NOTES") and st.clues.has("CL-COAT-DRY") and st.clues.has("CL-HAT"), "PIER-01 solved: notes + K2 + K3")
	want = g.t("UI-GOAL-NEW", {"goal": g.t("goal.s03.where")}) + "\n" + g.t("UI-GOAL-ALSO", {"goal": g.t("goal.s02.where")})
	plate = await _plate(ex, want)
	_expect(plate == want, "plate after PIER-01: " + plate)
	await _shot("pier01_goal_plate")

	# ALLEY-01 (T16): tracks — wrong directions, then right (v1.4: from the fork VP-ALLEY-2)
	await _move(ex, "VP-ALLEY-2")
	await _fork_shots(ex)
	ex._on_tapped({"type": "hotspot", "id": "HS-ALLEY-GRAVEL"})
	await _frames(5)
	var tracks: Node = _find(ex, "TracksScreen")
	_expect(tracks != null, "tracks screen opened")
	if tracks:
		await _shot("alley01_open")
		# v1.5.1 (slice-01-spec 16.4): normal — every fresh print is marked, then the directions and the conclusion
		var prs: Array = tracks._lay["prints"]
		for i in prs.size():
			_expect(tracks.tap_design(prs[i]["pos"]) == "print:%d" % i, "tap marks print %d" % i)
		await _shot("alley01_prints")
		tracks._toggle_dir("A")
		tracks._toggle_dir("B")       # B → to the lake: wrong
		tracks.choose_explain("went_and_back")
		tracks._check()
		await _frames(3)
		_expect(tracks.card_visible() and tracks._card_title.text == g.t("UI-FB-WRONG") and tracks.confidence_now() == [4, 5],
			"ALLEY-01 normal v1.5: «Неверно», no «n of 2», −1 уверенности")
		await _shot("alley01_wrong")
		tracks._toggle_dir("B")
		tracks._check()
		await _frames(30)
		await _shot("alley01_solved")
		await _next(tracks)
	_expect(st.is_solved("PZ-ALLEY-01") and st.clues.has("CL-PRINTS"), "ALLEY-01 solved")
	_expect(st.questions.has("Q-PRINTS"), "ALLEY-01: question Q-PRINTS (normal)")
	want = g.t("UI-GOAL-DONE", {"goal": g.t("goal.s03")}) + "\n" + g.t("UI-GOAL-NEXT", {"goal": g.t("goal.s02.where")})
	plate = await _plate(ex, want)
	_expect(plate == want, "plate after ALLEY-01: " + plate)

	# GATE-02 (T15): compare documents from the weather recorder close-up
	await _move(ex, "VP-GATE-2")
	ex._on_tapped({"type": "hotspot", "id": "HS-GATE-WEATHERREC"})
	await _frames(5)
	var cu2: Node = _find(ex, "CloseupScreen")
	_expect(cu2 != null and cu2.puzzle == "PZ-GATE-02", "weather recorder offers «compare»")
	if cu2:
		cu2.open_puzzle.emit("PZ-GATE-02")
		await _frames(5)
	var cmp: Node = _find(ex, "CompareScreen")
	_expect(cmp != null, "compare screen opened")
	if cmp:
		await _shot("gate02_open")
		# decision 92: the weather log is the first tab and opens as its own sheet (all entries, no scroll, «Закрыть»)
		_expect(cmp._tabs.keys().size() > 0 and str(cmp._tabs.keys()[0]) == "journal", "GATE-02: the weather log is the first tab (v1.4)")
		(cmp._tabs["journal"] as Button).pressed.emit()
		await _frames(3)
		_expect(cmp.journal_open(), "GATE-02: «Журнал погоды» opens the sheet (decision 92)")
		var jsheet: Control = cmp.find_child("JournalSheet", true, false)
		_expect(jsheet != null and jsheet.find_children("*", "ScrollContainer", true, false).is_empty(), "GATE-02: the log sheet has no scroll")
		await _shot("gate02_journal_sheet")
		for bt in (cmp._sheet as Node).find_children("*", "Button", true, false):
			if (bt as Button).text == g.t("btn.close"):
				(bt as Button).pressed.emit()
		await _frames(3)
		_expect(not cmp.journal_open() and cmp._doc == "notes", "GATE-02: «Закрыть» closes the sheet back to the notes")
		var sx: int = cmp.tape_scroll_x()
		cmp.jump_to_day(14)
		await _frames(2)
		_expect(cmp.tape_scroll_x() < sx, "GATE-02: date chip «14» scrolls the tape back")
		await _shot("gate02_sheet_day14")
		# r5 (QA №7): the weather log (3 rows) now fits whole; the bridge notes (5–7 rows) are the list that scrolls
		cmp._show_doc("notes")
		await _frames(3)
		var sel_before: Array = cmp.selected.duplicate()
		await _check_scroll(_find(cmp, "TouchScroll"), "GATE-02 «Записи с мостков»")
		_expect(cmp.selected == sel_before, "GATE-02: scrolling the list marks nothing: %s" % str(cmp.selected))
		await _shot("gate02_list_scrolled")
		_find(cmp, "TouchScroll").scroll_vertical = 0
		_expect(cmp.tap_tape_hour(CompareLogic.tape_hour("12 Oct 15:00")) == "r12", "tape: rain of the 12th")
		cmp.toggle("top_dry")
		cmp._pick_conclusion("D_after_rain_end")
		await _frames(3)
		await _shot("gate02_selected")
		cmp._check()
		await _frames(3)
		_expect(cmp._card_title.text == g.t("UI-FB-WRONG") and cmp.confidence_now()[0] == 4,
			"GATE-02 normal v1.5: «Неверно», no «N of 3»: " + cmp._card_title.text)
		_expect(cmp.selected.is_empty(), "normal: selection reset after a mistake")
		await _shot("gate02_wrong")
		cmp._show_doc("journal")
		cmp.tap_tape_hour(CompareLogic.tape_hour("15 Oct 01:00"))
		cmp._show_doc("notes")
		cmp.toggle("hat_dry")
		cmp._pick_conclusion("D_after_rain_end")
		cmp._check()
		await _frames(30)
		await _shot("gate02_solved")
		await _next(cmp)
	_expect(st.is_solved("PZ-GATE-02") and st.clues.has("CL-RAIN"), "GATE-02 solved")
	want = g.t("UI-GOAL-DONE", {"goal": g.t("goal.s02")}) + "\n" + g.t("UI-GOAL-NEXT", {"goal": g.t("goal.g03.where")})
	plate = await _plate(ex, want)
	_expect(plate == want, "plate after GATE-02: " + plate)
	for i in range(1, _tones.size()):
		_expect(_tones[i] != _tones[i - 1], "reaction tones never repeat in a row: %s" % str(_tones))
	_expect(_tones.size() == 5, "five solve cards in the run: %s" % str(_tones))

	# notebook «Solved»: titles, no PZ IDs
	ex._open(load("res://scripts/ui/notebook_panel.gd").new())
	await _frames(3)
	var nb2: Node = _find(ex, "NotebookPanel")
	nb2._select("solved")
	await _frames(3)
	await _shot("notebook_solved")
	var solved_text := ""
	for c in nb2._content.get_children():
		if c is Label:
			solved_text += c.text + "\n"
	_expect(not solved_text.contains("PZ-") and solved_text.contains("Ящик с ключами"), "Solved tab shows titles, not IDs")
	nb2._select("log")
	await _frames(4)
	await _check_scroll(nb2._scroll, "notebook: line log")
	await _shot("notebook_log_scrolled")
	nb2.close()
	await _frames(2)
	var dv: Node = load("res://scripts/ui/document_view.gd").new().setup("DOC-WEATHER-LOG")
	ex._open(dv)
	await _frames(4)
	var dsc: ScrollContainer = _find(dv, "TouchScroll")
	if dsc and dsc.get_v_scroll_bar().max_value - dsc.get_v_scroll_bar().page > 20.0:
		await _check_scroll(dsc, "document: weather log")
	else:
		_expect(dsc != null, "document: touch scroll list")
	dv.close()
	await _frames(2)

	# fountain close-up with bowl zoom
	await _move(ex, "VP-ALLEY-1")
	await _fountain_talk(ex)
	await _shot("explore_alley")
	await _check_object_lines(ex)
	ex._on_tapped({"type": "hotspot", "id": "HS-ALLEY-FOUNTAIN"})
	await _frames(5)
	await _shot("closeup_fountain")
	var cu: Node = _find(ex, "CloseupScreen")
	if cu:
		cu._bowl_zoom = "owl"
		cu._layer.queue_redraw()
		await _shot("closeup_bowl_owl")
		cu.close()
	# front door with the key, everything solved → into the house (zone 2: no end screen, no confirm card), by a REAL
	# tap on the house behind the fountain (playtest 29.11 п. 9/20: every tap there went to the fountain)
	await _tap_front_door(ex, "normal", Vector2(-4, 5))
	await create_timer(1.0).timeout
	_expect(ex.get("scene") != null, "zone 2: the entry plays Martha's lines (PORCH / ALLEY-006, then DLG-HALL-001…008)")
	await _skip_scenes(ex)
	await create_timer(1.0).timeout
	# zone 2 (spec 1.2 п. 5–7): Martha leads to the corridor, the scene ends at the study door
	_expect(_is(main._screen, "ExploreScreen") and g.state.vp == "VP-CORR-1" and g.state.has("ev.EV-MARTA-KITCHEN"),
		"the front door leads into the house, the entry ends at the study door: %s" % g.state.vp)
	_expect(g.state.active_goals()[0] == "G-03" and SolveFlow.goal_text_key(g.state, "G-03") == "goal.g03.where_house"
		and not g.state.active_goals().has("G-01") and not g.state.active_goals().has("G-02"),
		"real path: in the house the main goal is «Открыть кабинет Тарна: восточный коридор»: %s" % str(g.state.active_goals()))
	_expect(g.state.solved_count() == 5 and g.state.clues_found(Interactions.end_config(g.state)["clues_counted"]) == 5, "5 of 5 puzzles, 5 of 5 clues")
	await _shot("zone2_hall_after_door")

	# save/continue roundtrip through the real file
	_expect(g.has_save(), "autosave written")
	_expect(g.load_game() and g.state.vp == "VP-CORR-1", "save loads in the corridor")
	g.delete_save()

	# easy / hard: each new puzzle screen opens, one typical mistake gets the level's reaction
	for lvl in ["easy", "hard"]:
		g.new_game_at(lvl, {"vp": "VP-GATE-2", "solved": ["PZ-GATE-01", "PZ-PIER-01"]})
		main._explore(false)
		await _frames(3)
		var ex2: Node = main._screen
		for pz in ["PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"]:
			# the start solves PIER-01 (the lake path behind it); a solved screen reopens as a review (QA full-run r2
			# С-6) — so for its own mistakes it is unsolved while open, solved again after
			if pz == "PZ-PIER-01":
				g.state.flags.erase("solved.PZ-PIER-01")
			ex2.open_puzzle(pz)
			await _frames(4)
			var scr: Node = ex2._overlays.get_child(ex2._overlays.get_child_count() - 1)
			match pz:
				"PZ-GATE-03":
					scr.set_time(ClockLockLogic.to_min("07:40" if lvl == "easy" else "10:35"))
					scr._check()
				"PZ-PIER-01":
					_expect(_is(scr, "DeduceScreen"), "PIER-01 %s: deduce screen" % lvl)
					if lvl == "easy":
						_put(scr, "hat", 0)                  # dry hat in «it rained» (E6)
						_put(scr, "coat", 1)
					else:
						_put(scr, "bucket", 0)
						_put(scr, "eave_dry", 1)             # hard: dry under the eave — not the coat
					_put(scr, "coat_hem", 2)
					await _shot("pier01_%s_points" % lvl)
					scr.check()
				"PZ-ALLEY-01":
					for pt in scr._lay["pits"].slice(0, 1):
						scr.tap_design(pt["pos"])
					for pr in scr._lay["prints"]:
						if pr["group"] == "A":
							scr.tap_design(pr["pos"])
							break
					scr._toggle_dir("A")
					scr._check()
				"PZ-GATE-02":
					scr.toggle("hem_damp")
					scr.tap_tape_hour(CompareLogic.tape_hour("15 Oct 01:00") if lvl == "easy" else CompareLogic.tape_hour("15 Oct 02:00"))
					scr._pick_conclusion("D_after_rain_end")
					scr._check()
			await _frames(4)
			var expect_line := {"easy": {"PZ-GATE-03": "FB-GATE03-E1", "PZ-PIER-01": "FB-PIER01-E6", "PZ-ALLEY-01": "FB-ALLEY01-E1", "PZ-GATE-02": "FB-GATE02-E2"}}
			if lvl == "easy":
				_expect(g.state.has("line." + expect_line["easy"][pz]), "%s easy reaction %s" % [pz, expect_line["easy"][pz]])
			elif pz == "PZ-PIER-01":
				_expect(scr.question_bar_text() == g.t("UI-FB-WRONG") and not scr.card_visible(), "PIER-01 hard: only «Неверно», in the question bar")
			else:
				_expect(scr._card_title.text == g.t("UI-FB-WRONG") and scr._card_body.text == "", "%s hard: only «Неверно»" % pz)
			await _shot("%s_%s_wrong" % [pz.to_lower().replace("pz-", ""), lvl])
			if pz == "PZ-PIER-01" and lvl == "hard":
				# a second mistake, then right: ≥ 2 errors → the wry reaction (after_errors)
				scr.tap_at(_pier_zone("sou_wester"))       # the wet double of the hat: rain, not dry
				scr.tap_claim(1)
				scr.check()
				_put(scr, "hat", 1)
				_expect(scr.check().get("ok", false), "PIER-01 hard: bucket + hat + underside")
				await create_timer(scr.SOLVE_ANIM + 0.3).timeout
				await _frames(10)
				_expect(scr._done and scr.reaction.get("tag", "") == "after_errors", "≥ 2 errors → after_errors: %s" % str(scr.reaction))
				await _shot("pier01_hard_solve_card")
			scr.close()
			await _frames(2)
			if pz == "PZ-PIER-01":
				g.state.set_flag("solved.PZ-PIER-01")
	# every level: zone 1 hands over to the house through a real tap on the door (the portico behind the fountain) or
	# on the «К дому» mark, a puzzle at the lake still open (zone 2: no confirm card); then back out and in again
	for lvl in ["easy", "normal", "hard"]:
		g.new_game_at(lvl, {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01"]})
		main._explore(false)
		await _frames(5)
		var exd: Node = main._screen
		if lvl == "normal":
			await _tap_door_mark(exd, lvl)
		else:
			await _tap_front_door(exd, lvl, Vector2(3, 7) if lvl == "hard" else Vector2(0, 2))
			await create_timer(0.5).timeout
			await _skip_scenes(exd)
			await create_timer(1.0).timeout
			_expect(g.state.has("ev.EV-ZONE2-ENTER") and g.state.vp == "VP-CORR-1", "%s: a real tap on the door → the house" % lvl)
		await _shot("zone2_enter_%s" % lvl)
		if g.state.vp == "VP-CORR-1":
			await _walk(main._screen, "VP-HALL-1")
		await _walk(main._screen, "VP-ALLEY-1")
		await _tap_front_door(main._screen, lvl, Vector2(0, 2))
		await create_timer(2.0).timeout
		_expect(g.state.vp == "VP-HALL-1", "%s: after the entry the door is a plain passage" % lvl)
	await _house_walk()
	await _intro_skip()
	await _tour()
	await _check_language_switch()
	g.delete_save()
	print("SMOKE: %d checks failed" % _fail.size())
	quit(1 if not _fail.is_empty() else 0)
