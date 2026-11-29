class_name ExploreScreen
extends Control
## Game screen (дизайн 3.5): panorama, 4 corner buttons (menu, «Мысли», bag, notebook), subtitles,
## toasts, tutorial prompts, fades between viewpoints; opens close-ups, puzzles, documents, dialogue.
## Goal plate (spec 5.7, 13.2 п. 4): when the set of active goals changed and nothing covers the panorama,
## «Новая цель / Ещё» or «Выполнено / Дальше» for ~4 s at the top; a tap opens the notebook on «Дело».

signal request_main_menu
signal slice_finished

const FADE := 0.35
const GOAL_PLATE_S := 4.0

var pano: PanoramaView
var _overlays: Control
var _hud: Control
var _fade: ColorRect
var _sub_panel: PanelContainer
var _sub_text: RichTextLabel
var _sub_queue: Array = []       # [{id, src}]: src — the zone the line came from (looking at objects), "" — story
var _sub_time := 0.0
var _sub_src := ""               # source of the line on screen
var _sub_id := ""
var _toast: Label
var _toast_queue: Array = []
var _toast_time := 0.0
var _tut: Label
var _tut_panel: PanelContainer
var _hint_btn: HintButton
var _bag_btn: Button
var _nb_btn: Button
var _exits: Array = []
var _busy := false
var _map_btn: Button
var _place: Label
var _place_tw: Tween
var _goal_plate: PanelContainer
var _goal_label: Label
var _goal_time := 0.0


func _ready() -> void:
	UiKit.full_rect(self)
	pano = PanoramaView.new()
	UiKit.full_rect(pano)
	add_child(pano)
	pano.tapped.connect(_on_tapped)
	pano.long_pressed.connect(_on_long_press)
	pano.swiped.connect(func() -> void: _tutorial_event("swipe"))
	_build_hud()
	_overlays = Control.new()
	UiKit.full_rect(_overlays)
	_overlays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlays)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	UiKit.full_rect(_fade)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	Game.state_changed.connect(_refresh_hud)
	Game.hint_ready.connect(func() -> void: _hint_btn.pulse())


# ------------------------------------------------------------ HUD

func _corner_button(text: String, anchor: Vector2, offset: Vector2, w: float) -> Button:
	var b := UiKit.button(text, w)
	b.custom_minimum_size.y = UiKit.BIG_TAP
	b.anchor_left = anchor.x; b.anchor_right = anchor.x; b.anchor_top = anchor.y; b.anchor_bottom = anchor.y
	b.offset_left = offset.x; b.offset_right = offset.x + w
	b.offset_top = offset.y; b.offset_bottom = offset.y + UiKit.BIG_TAP
	_hud.add_child(b)
	return b


func _build_hud() -> void:
	_hud = Control.new()
	UiKit.full_rect(_hud)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)
	var menu := _corner_button("≡", Vector2(0, 0), Vector2(32, 24), UiKit.BIG_TAP)
	menu.pressed.connect(open_pause)
	_nb_btn = _corner_button(Game.t("hud.notebook"), Vector2(1, 1), Vector2(-32 - 250, -24 - UiKit.BIG_TAP), 250)
	_nb_btn.pressed.connect(open_notebook)
	_bag_btn = _corner_button(Game.t("hud.bag"), Vector2(1, 1), Vector2(-32 - 250 - 16 - 220, -24 - UiKit.BIG_TAP), 220)
	_bag_btn.pressed.connect(func() -> void: _open(BagPanel.new()))
	_hint_btn = HintButton.new()
	_hint_btn.anchor_left = 1.0; _hint_btn.anchor_right = 1.0
	_hint_btn.offset_left = -32 - UiKit.BIG_TAP; _hint_btn.offset_right = -32; _hint_btn.offset_top = 24; _hint_btn.offset_bottom = 24 + UiKit.BIG_TAP
	_hint_btn.pressed.connect(_on_hint)
	_hud.add_child(_hint_btn)
	# zone map (owner 27.11): bottom-left, opposite the bag and the notebook
	_map_btn = _corner_button(Game.t("hud.map"), Vector2(0, 1), Vector2(32, -24 - UiKit.BIG_TAP), 220)
	_map_btn.pressed.connect(open_map)

	# place name on entering a viewpoint
	_place = UiKit.label("", UiKit.FONT_TITLE, UiKit.LAMP)
	_place.anchor_left = 0.2; _place.anchor_right = 0.8
	_place.offset_top = 96; _place.offset_bottom = 180
	_place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place.add_theme_color_override("font_outline_color", UiKit.INK)
	_place.add_theme_constant_override("outline_size", 14)
	_place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place.modulate.a = 0.0
	_hud.add_child(_place)

	_sub_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.85)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 28; sb.content_margin_right = 28; sb.content_margin_top = 14; sb.content_margin_bottom = 14
	_sub_panel.add_theme_stylebox_override("panel", sb)
	_sub_panel.anchor_left = 0.2; _sub_panel.anchor_right = 0.8; _sub_panel.anchor_top = 1.0; _sub_panel.anchor_bottom = 1.0
	_sub_panel.offset_top = -24 - UiKit.BIG_TAP - 150; _sub_panel.offset_bottom = -24 - UiKit.BIG_TAP - 16
	_sub_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_sub_panel.visible = false
	_sub_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventScreenTouch and ev.pressed:
			_sub_time = 0.0)
	_sub_text = UiKit.rich(UiKit.FONT_SUB)
	_sub_panel.add_child(_sub_text)
	_hud.add_child(_sub_panel)

	_toast = UiKit.label("", UiKit.FONT_UI, UiKit.LAMP)
	_toast.anchor_left = 0.25; _toast.anchor_right = 0.75
	_toast.offset_top = 24; _toast.offset_bottom = 90
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_color_override("font_outline_color", UiKit.INK)
	_toast.add_theme_constant_override("outline_size", 8)
	_hud.add_child(_toast)

	# goal plate: non-blocking, replaces itself (never queues more than one), a tap opens «Дело»
	_goal_plate = PanelContainer.new()
	var gsb := StyleBoxFlat.new()
	gsb.bg_color = Color(UiKit.LAKE_DUSK, 0.92)
	gsb.border_color = UiKit.BRASS
	gsb.set_border_width_all(2)
	gsb.set_corner_radius_all(14)
	gsb.content_margin_left = 28; gsb.content_margin_right = 28; gsb.content_margin_top = 10; gsb.content_margin_bottom = 10
	_goal_plate.add_theme_stylebox_override("panel", gsb)
	_goal_plate.anchor_left = 0.2; _goal_plate.anchor_right = 0.8
	_goal_plate.offset_top = 20; _goal_plate.offset_bottom = 20
	_goal_plate.mouse_filter = Control.MOUSE_FILTER_STOP
	_goal_plate.visible = false
	_goal_plate.gui_input.connect(func(ev: InputEvent) -> void:
		if TapCatcher.is_tap(ev):
			_goal_plate.accept_event()
			hide_goal_plate()
			open_notebook())
	_goal_label = UiKit.label("", UiKit.FONT_UI, UiKit.LAMP)
	_goal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_plate.add_child(_goal_label)
	_hud.add_child(_goal_plate)

	# tutorial prompt on its own plate: readable over any background (placeholder captions, bright sky)
	_tut_panel = PanelContainer.new()
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(UiKit.LAKE_DUSK, 0.9)
	tsb.border_color = Color(UiKit.LAMP, 0.8)
	tsb.set_border_width_all(2)
	tsb.set_corner_radius_all(16)
	tsb.content_margin_left = 32; tsb.content_margin_right = 32; tsb.content_margin_top = 12; tsb.content_margin_bottom = 12
	tsb.shadow_color = Color(0, 0, 0, 0.45)
	tsb.shadow_size = 10
	_tut_panel.add_theme_stylebox_override("panel", tsb)
	_tut_panel.anchor_left = 0.22; _tut_panel.anchor_right = 0.78; _tut_panel.anchor_top = 0.5; _tut_panel.anchor_bottom = 0.5
	_tut_panel.offset_top = -220; _tut_panel.offset_bottom = -220
	_tut_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tut_panel.visible = false
	_tut = UiKit.label("", UiKit.FONT_SUB, UiKit.IVORY)
	_tut.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tut.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tut_panel.add_child(_tut)
	_hud.add_child(_tut_panel)


func _refresh_hud() -> void:
	if Game.state == null:
		return
	_hint_btn.visible = Hints.mode(Game.state) != "none"
	var nb := int(Game.state.news.get("notebook", 0))
	var bag := int(Game.state.news.get("bag", 0))
	_nb_btn.text = Game.t("hud.notebook") + (" •%d" % nb if nb > 0 else "")
	_bag_btn.text = "%s %d" % [Game.t("hud.bag"), Game.state.inventory.size()] + (" •" if bag > 0 else "")
	if _exits.size() > 0 and Game.state.vp != "":
		_set_targets(Game.state.vp)


# ------------------------------------------------------------ viewpoints

func start(play_enter_lines: bool) -> void:
	var vp_id := Game.state.vp
	if play_enter_lines:
		var lines := Interactions.enter_viewpoint(Game.state, vp_id)
		say(lines)
	else:
		Game.state.set_flag("vp." + vp_id)
	_load_vp(vp_id)
	pano.look_at_angles(Game.state.yaw, Game.state.pitch)
	_refresh_hud()
	_update_tutorial()


func _load_vp(vp_id: String) -> void:
	var vp := Game.data.viewpoint(vp_id)
	pano.set_texture(Game.data.texture("pano", vp.get("panorama", "")))
	pano.reset_marks()
	apply_fx(vp_id)
	_set_targets(vp_id)
	_show_place(vp_id)
	Audio.set_viewpoint(vp_id)


## «Живая картинка» of the viewpoint, if the setting «Анимация окружения» is on.
func apply_fx(vp_id: String) -> void:
	pano.set_fx(Game.data.ambient_fx(vp_id), Game.data.fx_mask(vp_id), bool(Game.settings.get("ambient_fx", true)))


## Short caption with the place name when arriving at a viewpoint.
func _show_place(vp_id: String) -> void:
	_place.text = Game.t("vp." + vp_id)
	# above the tutorial plate (smaller) while it is shown, so neither covers the scene centre
	var tut: bool = _tut_panel.visible or not Game.state.tutorial.get("done", false)
	_place.add_theme_font_size_override("font_size", UiKit.FONT_SUB + 8 if tut else UiKit.FONT_TITLE)
	_place.offset_top = 22.0 if tut else 96.0
	_place.offset_bottom = _place.offset_top + 84.0
	if _place_tw:
		_place_tw.kill()
	_place.modulate.a = 0.0
	_place_tw = create_tween()
	_place_tw.tween_property(_place, "modulate:a", 1.0, 0.35)
	_place_tw.tween_interval(1.8)
	_place_tw.tween_property(_place, "modulate:a", 0.0, 0.6)


func place_caption() -> String:
	return _place.text if _place.modulate.a > 0.01 or (_place_tw != null and _place_tw.is_running()) else ""


func _set_targets(vp_id: String) -> void:
	var vp := Game.data.viewpoint(vp_id)
	var tg := Interactions.pano_targets(Game.state, vp_id)
	pano.hotspots = tg["hotspots"]
	_exits = Interactions.exits_of(Game.state, vp_id)
	var ex_list: Array = []
	for e in tg["exits"]:
		var m: Dictionary = e.duplicate()
		m["label"] = Game.t(e["label_key"]) if e.get("label_key") != null else Game.t("vp." + str(e["to"]))
		ex_list.append(m)
	pano.exits = ex_list
	var decals: Array = []
	for ov in vp.get("overlays", []):
		if ov.has("only_if") and not Game.state.cond_ok(ov["only_if"]):
			continue
		if ov.get("kind") == "wallclock":
			decals.append({"kind": "wallclock", "sign": "", "yaw": float(ov["yaw"]), "pitch": float(ov["pitch"]), "size_deg": float(ov["size_deg"])})
		elif ov.get("kind") == "sign":
			var sg: Dictionary = ov["sign"]
			var arr: Variant = Game.data.value_path(sg["from"], Game.state.difficulty)
			var idx := int(sg.get("index", 0))
			var sign_id: String = str(arr[idx]) if typeof(arr) == TYPE_ARRAY and idx < arr.size() else str(sg.get("missing", ""))
			decals.append({"sign": sign_id, "yaw": float(ov["yaw"]), "pitch": float(ov["pitch"]), "size_deg": float(ov["size_deg"])})
	pano.decals = decals
	pano.shimmer = Game.data.difficulty_profile(Game.state.difficulty).get("highlight") == "shimmer"
	pano.show_debug = Game.debug_overlay_on()


func _move_to(vp_id: String, lines: Array) -> void:
	if _busy:
		return
	_busy = true
	_tutorial_event("exit")
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, FADE)
	Audio.footsteps(Game.state.vp, vp_id)
	await tw.finished
	var first := not Game.state.has("vp." + vp_id)
	var from_vp := Game.state.vp
	var view := Interactions.entry_view(Game.state, from_vp, vp_id, first)
	var enter_lines := Interactions.enter_viewpoint(Game.state, vp_id)
	if view.get("line") != null and not Game.state.has("line." + str(view["line"])):
		enter_lines.append(view["line"])
	_load_vp(vp_id)
	if not view.is_empty():
		pano.look_at_angles(float(view["yaw"]), float(view["pitch"]))
	elif first:
		pano.look_at_angles(float(Game.data.viewpoint(vp_id).get("entry_yaw", 0)), 0.0)
	else:
		# keep the world direction of the gaze (дизайн 2.4): yaw is relative to each viewpoint's heading
		pano.look_at_angles(Game.data.carry_yaw(pano.yaw, from_vp, vp_id), 0.0)
	Game.state.yaw = pano.yaw
	Game.autosave()
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, FADE)
	await tw2.finished
	_busy = false
	say(lines + enter_lines)
	Game.state_changed.emit()


# ------------------------------------------------------------ taps

func _on_tapped(p: Dictionary) -> void:
	if _busy:
		return
	var res: Dictionary
	if p["type"] == "exit":
		res = Interactions.use_exit(Game.state, _exits[p["index"]])
	elif p["type"] == "hotspot":
		_tutorial_event("hotspot")
		res = Interactions.tap_hotspot(Game.state, p["id"])
	else:
		return
	_handle(res)


func _on_long_press(p: Dictionary) -> void:
	if p["type"] != "hotspot":
		return
	var hs := Game.data.hotspot(p["id"])
	var ln: Variant = hs.get("on_first", {}).get("line", hs.get("action", {}).get("line"))
	if ln != null and Game.state.has("seen.hs." + str(p["id"])):
		say([ln], str(p["id"]))


func _handle(res: Dictionary) -> void:
	var src: String = str(res.get("hotspot", ""))
	for g in res["given"]:
		_toast_given(g)
	if res.get("tutorial", "") != "":
		_toast_queue.append(Game.t(res["tutorial"]))
	match res["kind"]:
		"move":
			_move_to(res["to"], res["lines"])
		"closeup":
			var cu := CloseupScreen.new().setup(res["asset"], res["puzzle"])
			cu.open_puzzle.connect(func(pz: String) -> void:
				cu.close()
				open_puzzle(pz))
			_open(cu)
			say(res["lines"], src)
		"puzzle":
			say(res["lines"], src)
			open_puzzle(res["puzzle"])
		"document":
			_open(DocumentView.new().setup(res["doc"]))
			say(res["lines"], src)
		"line", "locked":
			say(res["lines"], src)
			if Game.debug_build and res.get("boundary_label", false) and res["lines"].size() > 0 and _is_boundary(res.get("hotspot", "")):
				_toast_queue.append(Game.t("UI-BOUNDARY"))
		"slice_end":
			say(res["lines"])
			_finish_slice()
		"slice_end_confirm":
			_confirm_end(res)
	Game.state_changed.emit()


# ------------------------------------------------------------ map and notebook

## The zone map is for orientation only: no travel from it (owner 29.11, п. 21 — the player walks by the marks).
func open_map() -> void:
	_open(MapPanel.new())


func open_notebook() -> void:
	_open(NotebookPanel.new())


func _is_boundary(hs_id: String) -> bool:
	return Game.data.hotspot(hs_id).get("action", {}).get("kind") == "slice_boundary"


func open_puzzle(pz: String) -> void:
	var node := Game.data.node(pz)
	var scr: PuzzleScreen
	match str(node.get("screen", "")):
		"code_lock":
			scr = CodeLockScreen.new().setup(pz)
		"clock_lock":
			scr = ClockLockScreen.new().setup(pz)
		"deduce":
			scr = DeduceScreen.new().setup(pz)
		"tracks":
			scr = TracksScreen.new().setup(pz)
		"compare":
			scr = CompareScreen.new().setup(pz)
		_:
			push_error("unknown puzzle screen for %s" % pz)
			return
	scr.solved.connect(_on_solved)
	_open(scr)


func _on_solved(pz: String) -> void:
	var given := Game.state.solve(pz)
	var node := Game.data.node(pz)
	var fl := SolveFlow.flow(node)
	var q: Variant = fl.get("question")
	if q != null and Game.state.give_question(str(q)):      # levels of the question decide (13.2 п. 5)
		given.append(q)
	for g in given:
		_toast_given(g)
	var lines: Array = []
	if node.get("on_solved_line") != null:
		lines.append(node["on_solved_line"])
	var thought := SolveFlow.thought_line(node, Game.state)
	if thought != "":
		lines.append(thought)
	var to: Variant = fl.get("goto")
	if to != null and str(to) != Game.state.vp and not Game.data.viewpoint(str(to)).is_empty():
		# the door opened — Clara walks straight in (5.7.1); the first-entry line plays there
		_set_targets(Game.state.vp)
		Game.autosave()
		Game.state_changed.emit()
		_move_to(str(to), lines)
		return
	say(lines)
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()


# ------------------------------------------------------------ goal plate

## Compares the active goals with the ones the last plate reflected and shows the plate when they changed.
## Waits while something covers the panorama (a puzzle with its solve card, the notebook…), during a move and
## until the tutorial is over (the first plate comes after UI-TUT-04, not on top of it).
func _check_goals() -> void:
	var st := Game.state
	if st == null or not st.intro_done or st.slice_ended or not st.tutorial.get("done", false):
		return
	if _busy or has_overlay():
		return
	var now := st.active_goals()
	var before: Array = st.goals_seen if st.goals_seen != null else []
	if now == before:
		return
	st.goals_seen = now.duplicate()
	var rows := SolveFlow.goal_toast(st, before, now)
	if not rows.is_empty():
		show_goal_plate("\n".join(SolveFlow.toast_lines(st, rows, Game.lang())))


func show_goal_plate(text: String) -> void:
	_goal_label.text = text
	_goal_plate.visible = true
	_goal_plate.offset_top = 20; _goal_plate.offset_bottom = 20      # height back to the text (anchors keep the width)
	_goal_time = GOAL_PLATE_S


func hide_goal_plate() -> void:
	_goal_time = 0.0
	_goal_plate.visible = false


func goal_plate_text() -> String:
	return _goal_label.text if _goal_plate.visible else ""


func _toast_given(id: String) -> void:
	var what := id
	if id.begins_with("IT-"):
		_toast_queue.append(Game.t("hud.added_bag", {"what": Game.t(Game.data.item(id).get("name_key", id))}))
		return
	if id.begins_with("CL-"):
		var c := Game.data.clue(id)
		what = Game.t(c.get("text", id), c.get("params", {}))
	elif id.begins_with("DOC-"):
		what = Game.t(Game.data.document(id).get("title", id))
	elif id.begins_with("SNAP-"):
		what = Game.t(Game.data.snapshot(id).get("title", id))
	elif id.begins_with("CODE-"):
		what = Game.t(Game.data.code(id).get("title", id))
	elif id.begins_with("Q-"):
		what = Game.t(Game.data.question(id).get("text", id))
	elif id.begins_with("GT-"):
		return
	_toast_queue.append(Game.t("hud.added_notebook", {"what": what}))
	_tutorial_event("notebook_added")


func _confirm_end(res: Dictionary) -> void:
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	for ln in res["lines"]:
		Game.state.note_line(ln)
		var r := UiKit.rich(UiKit.FONT_SUB, UiKit.INK)
		r.text = "[i]%s[/i]" % UiKit.escape_bb(Game.line(ln))
		v.add_child(r)
	if not res["unseen_zones"].is_empty():
		var zones: Array = res["unseen_zones"].map(func(z: String) -> String: return Game.t("end.zone." + z))
		v.add_child(UiKit.label(Game.t("end.unseen", {"list": ", ".join(zones)}), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END-08"), 260)
	stay.pressed.connect(ov.close)
	row.add_child(stay)
	var enter := UiKit.button(Game.t("UI-END-07"), 300, true)
	enter.pressed.connect(func() -> void:
		ov.close()
		var end: Dictionary = Game.data.slice().get("end", {})
		say([end.get("line_on_enter")])
		_finish_slice())
	row.add_child(enter)
	v.add_child(row)
	_open(ov)


func _finish_slice() -> void:
	_busy = true
	Audio.play("door_front")              # into the house; the end screen plays slice_end
	Game.state.set_flag("ev.EV-SLICE-END")
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	slice_finished.emit()


# ------------------------------------------------------------ «Мысли»

func _on_hint() -> void:
	var r := Hints.request(Game.state, Game.current_puzzle)
	match r["action"]:
		"show":
			_open(HintCard.new().setup("thought", r["lines"]))
		"wait_started":
			Audio.play("hint_wait")
			say(r["lines"])
			if not Game.state.has("tut.UI-TUT-08"):
				Game.state.set_flag("tut.UI-TUT-08")
				_toast_queue.append(Game.t("UI-TUT-08"))
		"busy":
			_open(HintCard.new().setup("waiting"))
		"ready":
			var card := HintCard.new().setup("ready")
			card.think.connect(func() -> void:
				var lines := Hints.open_ready(Game.state, Game.current_puzzle)
				_open(HintCard.new().setup("thought", lines))
				Game.state_changed.emit())
			_open(card)
	Game.state_changed.emit()


# ------------------------------------------------------------ overlays, subtitles, toasts

func _open(ov: Control) -> void:
	_overlays.add_child(ov)
	_overlays.mouse_filter = Control.MOUSE_FILTER_IGNORE


func has_overlay() -> bool:
	return _overlays.get_child_count() > 0


func _view_blocked() -> bool:
	for c in _overlays.get_children():
		if not (c is Overlay) or c.blocks_view:
			return true
	return false


func on_back() -> void:
	if has_overlay():
		var top := _overlays.get_child(_overlays.get_child_count() - 1)
		if top.has_method("on_back"):
			top.on_back()
		else:
			top.queue_free()
	else:
		open_pause()


func open_pause() -> void:
	var p := PauseMenu.new()
	p.main_menu.connect(func() -> void:
		Game.state.yaw = pano.yaw
		Game.state.pitch = pano.pitch
		Game.autosave()
		request_main_menu.emit())
	p.settings_changed.connect(func() -> void:
		apply_fx(Game.state.vp)
		_set_targets(Game.state.vp)
		_refresh_hud())
	_open(p)


## Shows lines as subtitles one after another (дизайн 3.5: 1.5 s + 60 ms per char, min 3 s; tap closes).
## Lines from looking at objects (src = the zone, playtest 29.11 п. 7): a repeated tap on the same object while
## its line is shown or waiting is ignored; a tap on another object interrupts the object line on screen (and
## its voice) and replaces a waiting one — at most one object's lines wait. Story lines (src "") are never cut.
func say(lines: Array, src: String = "") -> void:
	var ids: Array = []
	for ln in lines:
		if ln != null and str(ln) != "":
			ids.append(str(ln))
	if ids.is_empty():
		return
	if src != "":
		if (_sub_time > 0.0 and _sub_src == src) or _sub_queue.any(func(q: Dictionary) -> bool: return q["src"] == src):
			return
		_sub_queue = _sub_queue.filter(func(q: Dictionary) -> bool: return q["src"] == "")
		if _sub_time > 0.0 and _sub_src != "":
			interrupt_line()
	for id in ids:
		_sub_queue.append({"id": id, "src": src})


## Cuts the line on screen and its voice (the next waiting line, if any, follows at once).
func interrupt_line() -> void:
	_sub_time = 0.0
	_sub_src = ""
	_sub_panel.visible = false
	Audio.stop_voice()


## Waiting line IDs (tests).
func queued_lines() -> Array:
	return _sub_queue.map(func(q: Dictionary) -> String: return q["id"])


## Line on screen: {id, src} or {} (tests).
func current_line() -> Dictionary:
	return {"id": _sub_id, "src": _sub_src} if _sub_time > 0.0 else {}


func _process(delta: float) -> void:
	if Game.state == null:
		return
	Game.state.yaw = pano.yaw
	Game.state.pitch = pano.pitch
	pano.interactive = not _view_blocked() and not _busy
	# subtitles
	if _sub_time > 0.0:
		_sub_time -= delta
		if _sub_time <= 0.0:
			_sub_panel.visible = false
			_sub_src = ""
			if _sub_queue.is_empty():
				Audio.stop_voice()
	elif not _sub_queue.is_empty():
		var q: Dictionary = _sub_queue.pop_front()
		var id: String = q["id"]
		_sub_src = q["src"]
		_sub_id = id
		Game.state.note_line(id)
		var ln := Game.data.line(id)
		var text := UiKit.escape_bb(Game.line(id))
		if ln.get("style") == "thought":
			_sub_text.text = "[color=#F2C98A]◔[/color] [i]%s[/i]" % text
		else:
			_sub_text.text = "[color=#F2C98A]%s:[/color] %s" % [Game.speaker_name(id), text]
		_sub_panel.visible = true
		_sub_time = maxf(3.0, 1.5 + 0.06 * Game.line(id).length())
		var voice := Audio.play_line(id)          # temporary voice, if there is a file; the next line stops it
		if voice > 0.0:
			_sub_time = maxf(_sub_time, voice + 0.4)
	# goal plate (above the toasts; the toasts and the place caption move below it)
	_check_goals()
	if _goal_time > 0.0:
		_goal_time -= delta
		_goal_plate.modulate.a = clampf(_goal_time * 2.0, 0.0, 1.0)
		if _goal_time <= 0.0:
			_goal_plate.visible = false
	var below := _goal_plate.get_rect().end.y + 8.0 if _goal_plate.visible else 24.0
	_toast.offset_top = below
	_toast.offset_bottom = below + 66.0
	if _goal_plate.visible and _place.offset_top < below:
		_place.offset_top = below
		_place.offset_bottom = below + 84.0
	# toasts
	if _toast_time > 0.0:
		_toast_time -= delta
		_toast.modulate.a = clampf(_toast_time * 2.0, 0.0, 1.0)
	elif not _toast_queue.is_empty():
		_toast.text = _toast_queue.pop_front()
		_toast_time = 2.2
	else:
		_toast.text = ""
	_update_tutorial()


# ------------------------------------------------------------ tutorial (UI-TUT-01…04, 07)

func _tutorial_event(ev: String) -> void:
	if Game.state == null or Game.state.tutorial.get("done", false):
		return
	var step := int(Game.state.tutorial.get("step", 0))
	if (step == 0 and ev == "swipe") or (step == 1 and ev == "hotspot"):
		Game.state.tutorial["step"] = step + 1
	elif ev == "exit" and step >= 2:
		Game.state.tutorial["step"] = 4      # walking also ends the notebook prompt


func _update_tutorial() -> void:
	var tut: Dictionary = Game.state.tutorial
	if tut.get("done", false):
		_set_tut("")
		return
	var step := int(tut.get("step", 0))
	if step == 2 and Game.state.has("seen.notebook"):
		tut["step"] = 3
		step = 3
	var steps: Array = Game.data.event("EV-TUTORIAL").get("steps", [])
	if step < steps.size():
		_set_tut(Game.t(steps[step]))
	else:
		tut["done"] = true
		_set_tut("")
		var then: Dictionary = Game.data.event("EV-TUTORIAL").get("then_once", {})
		if Game.state.difficulty in then.get("levels", []):
			_toast_queue.append(Game.t(then.get("ui", "UI-TUT-07")))


func _set_tut(text: String) -> void:
	if _tut.text != text:
		_tut.text = text
	_tut_panel.visible = text != ""
