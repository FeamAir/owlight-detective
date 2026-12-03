extends SceneTree
## Zone 1 visual self-check (decision 41, owner notes art v1 п. 3–5): every zone-1 talk (intro, menu, a line of each
## speaker), VP-GATE-1 in 8 directions + up and down, the windows over the panorama (notebook, bag, reward, scene),
## the pillar and fountain close-ups, a bowl seen close and the GATE-01 lock — on all three levels.
## Checks while shooting: no interface marks over a talk or a window, the corner buttons step aside for a talk.
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_zone1_ui.gd -- --shots=/abs/dir
## Without --shots it runs the checks only (headless is fine). Exit code 1 when a check failed.

var shots_dir := ""
var only_r4 := false              # --only-r4: the round-4 shots only (intro, owl base, ticket, PIER-01)
var main: Control
var _g: Node
var _n := 0
var _fail: Array = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		if a == "--only-r4":
			only_r4 = true
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await _frames(4)
	await RenderingServer.frame_post_draw
	_n += 1
	root.get_texture().get_image().save_png("%s/%02d_%s.png" % [shots_dir, _n, name])


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_fail.append(msg)
		printerr("SHOTS FAIL: ", msg)


func _start(level: String, sp: Dictionary) -> Node:
	_g.new_game_at(level, sp)
	main._explore(false)
	await _frames(6)
	var ex: Node = main._screen
	ex.hide_goal_plate()
	ex._sub_queue.clear()
	ex._sub_time = 0.001
	await _frames(2)
	return ex


func _no_marks(ex: Node, what: String) -> void:
	_expect(ex.pano.marks_on_screen().is_empty(), "%s: no marks over it, got %s" % [what, str(ex.pano.marks_on_screen())])


## Plays the talk's lines up to the menu; shoots the first line of each speaker met on the way.
func _through(ex: Node, dlg: Node, tag: String, seen: Dictionary) -> void:
	for i in 60:
		if not is_instance_valid(dlg) or not dlg.is_inside_tree() or dlg.state == "menu":
			return
		var box: Node = dlg.box()
		if box and box._i >= 0 and box._i < box.lines.size():
			var sp := NpcLogic.speaker_of(_g.data, str(box.lines[box._i]))
			box._shown_chars = 1e9
			if not seen.has(sp):
				seen[sp] = true
				_no_marks(ex, "%s line of %s" % [tag, sp])
				_expect(not ex._map_btn.visible and not ex._nb_btn.visible, "%s: corner buttons hidden during the talk" % tag)
				await _shot("%s_line_%s" % [tag, sp.to_lower()])
			box._advance()
			box._changed_at = 0
		await _frames(2)


func _talk(ex: Node, npc: String, tag: String, topic: String) -> void:
	ex.talk_to(npc)
	await create_timer(0.6).timeout
	var dlg: Node = ex.dialog
	_expect(dlg != null, "%s: talk opens" % tag)
	if dlg == null:
		return
	var seen := {}
	await _through(ex, dlg, tag + "_intro", seen)
	_no_marks(ex, tag + " menu")
	await _shot("%s_menu" % tag)
	if topic != "" and dlg.topic_button(topic) != null:
		dlg.choose(topic)
		await _frames(3)
		await _through(ex, dlg, tag + "_topic", {})
	dlg.on_back()
	await create_timer(0.6).timeout
	_expect(ex.dialog == null and ex._map_btn.visible, "%s: after the talk the corner buttons are back" % tag)


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	if only_r4:
		await _round4()
		_g.delete_save()
		print("SHOTS: %d shots, %d checks failed" % [_n, _fail.size()])
		quit(1 if not _fail.is_empty() else 0)
		return

	# --- the talks of zone 1 (normal)
	var ex: Node = await _start("normal", {"id": "after_intro", "vp": "VP-GATE-1"})
	ex.pano.look_at_angles(330.0, 0.0)
	await _frames(3)
	_expect(not ex.pano.marks_on_screen().is_empty(), "gate: marks are drawn when nothing covers the view")
	await _shot("gate1_before_talk")
	await _talk(ex, "MARTHA", "gate", "MARTHA.coat")
	ex = await _start("normal", {"vp": "VP-ALLEY-1"})
	await _talk(ex, "FELIX", "fount", "FELIX.night")
	ex.talk_to("VERONICA")
	await create_timer(0.6).timeout
	if ex.dialog:
		var tv := ""
		for t in NpcLogic.topics(_g.state, "FOUNT"):
			if str(t["id"]).begins_with("VERONICA."):
				tv = str(t["id"])
				break
		if tv != "":
			ex.dialog.choose(tv)
			await _frames(3)
			await _through(ex, ex.dialog, "fount_topic_ver", {})
		ex.dialog.on_back()
		await create_timer(0.6).timeout
	ex = await _start("normal", {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"]})     # Martha is back at the porch
	await _talk(ex, "MARTHA", "porch", "MARTHA.car")

	# a scene in the dialogue plate with portraits (DialogueBox «portraits» mode) over the panorama
	ex = await _start("normal", {"vp": "VP-ALLEY-1"})
	var sc: Node = load("res://scripts/ui/scene_player.gd").new().setup(["DLG-FOUNT-030", "DLG-INTRO-028"], true)
	ex.scene = sc
	ex._open(sc)
	await _frames(4)
	sc.box._shown_chars = 1e9
	_no_marks(ex, "scene")
	await _shot("scene_portraits_mode")
	sc.skip()
	ex.scene = null
	await _frames(3)

	# windows over the panorama: no marks under them
	ex.pano.look_at_angles(0.0, -10.0)
	await _frames(3)
	ex.open_notebook()
	await _frames(4)
	_no_marks(ex, "notebook")
	await _shot("window_notebook")
	ex.on_back()
	await _frames(3)
	ex.pickup("IT-OWL")
	await _frames(6)
	_no_marks(ex, "reward view")
	await _shot("window_reward")
	for c in ex._overlays.get_children():
		c.queue_free()
	await _frames(3)
	_expect(not ex.pano.marks_on_screen().is_empty(), "marks come back after the windows close")

	# --- by level: VP-GATE-1 all round, the pillars, the lock, the fountain
	for lvl in ["easy", "normal", "hard"]:
		ex = await _start(lvl, {"vp": "VP-GATE-1"})
		if lvl == "normal":
			for y in [0, 45, 90, 135, 180, 225, 270, 315]:
				ex.pano.look_at_angles(float(y), 0.0)
				ex.pano.reset_marks()
				await _frames(3)
				await _shot("gate1_yaw%03d" % y)
			for p in [35, -35]:
				ex.pano.look_at_angles(0.0, float(p))
				await _frames(3)
				await _shot("gate1_pitch%+d" % p)
		ex.pano.look_at_angles(0.0, 6.0)
		ex.pano.reset_marks()
		await _frames(3)
		await _shot("gate1_pillars_%s" % lvl)
		ex.pano.vfov = 30.0                 # closer: is the sign readable, does it sit in the painted stone
		await _frames(3)
		await _shot("gate1_pillars_zoom_%s" % lvl)
		ex.pano.vfov = 75.0
		ex._on_tapped({"type": "hotspot", "id": "HS-GATE-PILLARS"})
		await _frames(6)
		await _shot("cu_pillars_%s" % lvl)
		ex.on_back()
		await _frames(3)
		ex.open_puzzle("PZ-GATE-01")
		await _frames(6)
		await _shot("gate01_lock_%s" % lvl)
		for c in ex._overlays.get_children():
			c.queue_free()
		await _frames(3)
		ex = await _start(lvl, {"vp": "VP-ALLEY-1", "solved": ["PZ-GATE-01"]})
		ex._on_tapped({"type": "hotspot", "id": "HS-ALLEY-FOUNTAIN"})
		await _frames(6)
		await _shot("cu_fountain_%s" % lvl)
		var cu: Node = null
		for c in ex._overlays.get_children():
			if c.get_script() != null and c.get_script().get_global_name() == "CloseupScreen":
				cu = c
		_expect(cu != null, "fountain close-up opens (%s)" % lvl)
		if cu:
			# a real tap on each painted bowl opens that bowl (the touch places follow the painting)
			for s in cu.bowls():
				var ev := InputEventScreenTouch.new()
				ev.pressed = true
				ev.position = cu.bowls()[s]["tap"]
				cu._layer_input(ev)
				_expect(cu._bowl_zoom == s, "%s: tap on the painted bowl opens %s (got %s)" % [lvl, s, cu._bowl_zoom])
				if s == "owl" or lvl == "normal":
					await _shot("cu_bowl_%s_%s" % [s, lvl])
				cu._bowl_zoom = ""
				cu._layer.queue_redraw()
			if lvl == "hard":
				cu._bowl_zoom = "birdbath"
				cu._layer.queue_redraw()
				await _shot("cu_bowl_birdbath_hard")
		for c in ex._overlays.get_children():
			c.queue_free()
		await _frames(3)
	await _round4()
	_g.delete_save()
	print("SHOTS: %d shots, %d checks failed" % [_n, _fail.size()])
	quit(1 if not _fail.is_empty() else 0)


## Round 4: the intro pictures S1–S5 (S3 — the owl's base turning over, then carved), the owl's base when examined
## and as the notebook snapshot, the ticket (examined, at the key box GATE-03, full screen), PIER-01 on first opening.
func _round4() -> void:
	# nav marks never under the corner buttons: every zone-1 viewpoint, 16 directions, three pitches
	for vp in ["VP-GATE-1", "VP-GATE-2", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"]:
		var ex0: Node = await _start("normal", {"vp": vp, "solved": ["PZ-GATE-01"]})
		var bad := 0
		for yi in 16:
			for pt in [-15.0, 0.0, 15.0]:
				ex0.pano.look_at_angles(yi * 22.5, pt)
				await _frames(2)
				var under: Array = ex0.pano.marks_under_buttons()
				_expect(under.is_empty(), "%s yaw %.1f pitch %.0f: a mark under a corner button %s" % [vp, yi * 22.5, pt, str(under)])
				if not under.is_empty() and bad < 2:
					bad += 1
					await _shot("marks_under_%s_%03d" % [vp.to_lower(), int(yi * 22.5)])
		_expect(not ex0.pano.avoid_rects.is_empty(), "%s: the corner buttons are known to the panorama" % vp)
		if vp == "VP-GATE-1":
			ex0.pano.look_at_angles(90.0, 0.0)
			await _frames(3)
			await _shot("marks_gate1_yaw090")
	for lvl in ["normal", "hard"]:
		main._start_new(lvl)
		await _frames(6)
		var intro: Node = main._screen
		for i in 5:
			intro.set_process(false)          # the timeline stands still: one slide at a time
			intro.elapsed = float(intro._starts[i]) + 0.5
			intro._go(i, 0.0)
			await _frames(4)
			var sl: Node = intro._cur
			sl.t = 3.0
			sl._process(0.0)
			await _frames(4)
			if lvl == "normal" or i == 2:
				await _shot("intro_%s_%s" % [str(intro.slide_id).to_lower(), lvl])
			if i == 2:
				_expect(sl.owl != null and is_equal_approx(sl.owl.squash, 1.0), "S3: the owl's base picture, turned over")
		var ex: Node = await _start(lvl, {"vp": "VP-GATE-1"})
		ex._open(load("res://scripts/ui/item_inspect.gd").new().setup("IT-OWL"))
		await _frames(4)
		var insp: Node = ex._overlays.get_child(ex._overlays.get_child_count() - 1)
		insp._show_base()
		await _frames(4)
		await _shot("owl_base_inspect_%s" % lvl)
		insp.close()
		await _frames(2)
		ex._open(load("res://scripts/ui/snapshot_view.gd").new().setup("SNAP-OWL-BASE"))
		await _frames(4)
		await _shot("owl_base_snapshot_%s" % lvl)
		for c in ex._overlays.get_children():
			c.queue_free()
		await _frames(2)
		ex._open(load("res://scripts/ui/item_inspect.gd").new().setup("IT-TICKET"))
		await _frames(4)
		await _shot("ticket_inspect_%s" % lvl)
		for c in ex._overlays.get_children():
			c.queue_free()
		await _frames(2)
		ex = await _start(lvl, {"vp": "VP-GATE-1", "solved": ["PZ-GATE-01"]})
		ex.open_puzzle("PZ-GATE-03")
		await _frames(6)
		await _shot("gate03_ticket_%s" % lvl)
		for c in ex._overlays.get_children():
			c.queue_free()
		await _frames(2)
	for lvl in ["easy", "normal", "hard"]:
		var ex: Node = await _start(lvl, {"vp": "VP-PIER-1", "solved": ["PZ-GATE-01"]})
		ex.open_puzzle("PZ-PIER-01")
		await _frames(8)
		var ded: Node = null
		for c in ex._overlays.get_children():
			if c.get_script() != null and c.get_script().get_global_name() == "DeduceScreen":
				ded = c
		_expect(ded != null, "PIER-01 opens (%s)" % lvl)
		if ded:
			_expect(ded.tip_visible() and not ded.card_visible(), "PIER-01 %s: the tutorial is a strip, not a card" % lvl)
			await _shot("pier01_first_open_%s" % lvl)
			ded.tap_at(Vector2(0.58, 0.55))
			await _frames(4)
			_expect(not ded.tip_visible(), "PIER-01: the first look hides the tutorial strip")
			await _shot("pier01_look_coat_%s" % lvl)
		for c in ex._overlays.get_children():
			c.queue_free()
		await _frames(2)
