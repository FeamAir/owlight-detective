class_name ExploreScreen
extends Control
## Game screen (дизайн 3.5): panorama, 4 corner buttons (menu, «Мысли», bag, notebook), subtitles,
## toasts, tutorial prompts, fades between viewpoints; opens close-ups, puzzles, documents, dialogue.
## Goal plate (spec 5.7, 13.2 п. 4): when the set of active goals changed and nothing covers the panorama,
## «Новая цель / Ещё» or «Выполнено / Дальше» for ~4 s at the top; a tap opens the notebook on «Дело».

signal request_main_menu
signal slice_finished
signal zone2_finished              # zone 2: the library or the stairs → «Конец зоны 2» (main.gd; a build without zone 3)
signal zone3_finished              # zone 3: Martha in the hall, «Ужин на столе» → «Конец зоны 3» (a build without zone 4)
signal zone4_finished              # zone 4: Martha in the hall, «Пора спать» → Night 1 → «Конец зоны 4» (main.gd)
signal zone5_finished              # zone 5: Martha in the hall at noon, lunch → «Конец зоны 5» (main.gd)
signal zone6_finished              # zone 6: Ida's confession in the library → «Конец зоны 6» (main.gd)
signal zone7_finished              # zone 7: Martha's bell in the gallery → «Конец зоны 7» (main.gd)
signal zone8_finished              # zone 8: the nursery door with the key → «Конец зоны 8» (main.gd)
signal zone9_finished              # zone 9: Martha's «Дальше» in the hall, «Ночь 2» → «Конец зоны 9» (main.gd)
signal zone11_finished             # zone 11: PASS-05 → the tower landing → «Конец зоны 11» (main.gd)
signal zone12_finished             # zone 12: the bells → П39 → «Всё ли собрано?» → «Конец зоны 12» (main.gd)
signal zone13_finished             # zone 13: the accusation → Felix runs → the night → the epilogue (main.gd)
signal zone10_finished             # zone 10: Martha's «Садитесь» in the kitchen after lunch → «Конец зоны 10» (main.gd)

const FADE := 0.35
const GOAL_PLATE_S := 4.0

var pano: PanoramaView
var _overlays: Control
var _hud: Control
var _fade: ColorRect
var _sub_panel: PanelContainer
var _place_top_base := 96.0        # the place caption's own top (the goal plate / a toast push it down)
var _sub_text: RichTextLabel
var _sub_queue: Array = []       # [{id, src}]: src — the zone the line came from (looking at objects), "" — story
var _sub_time := 0.0
var _sub_src := ""               # source of the line on screen
var _sub_id := ""
var _toast: Label
var _toast_queue: Array = []
var _toast_time := 0.0
var _life := HouseLife.new()     # v2.1 «Живой дом»: background phrases of the house (slice_02.yaml life.ambient)
var _life_rng := RandomNumberGenerator.new()
var _ambient: Label              # their strip at the bottom — no subtitle window
var _ambient_time := 0.0
var _tut: Label
var _tut_panel: PanelContainer
var _hint_btn: HintButton
var _bag_btn: Button
var _nb_btn: Button
var _exits: Array = []
var _busy := false
var _map_btn: Button
var _menu_btn: Button
var _place: Label
var _place_tw: Tween
var _goal_plate: PanelContainer
var _goal_label: Label
var _goal_time := 0.0
var _anim_figs: Array = []       # figures playing a leave animation (Martha's car), kept over target refreshes
var _tex_cache := {}             # people sprite image → Texture2D
var dialog: NpcDialog            # talk on screen (tests)
var _route_seen := ""
var _puzzle_arg := ""
var _pending_plate := ""          # a plate hidden by a puzzle / the notebook comes back after it (QA M8)             # zone 2: STUDY-01 — the sample from the cup or the teapot
var scene: ScenePlayer            # zone 2: the scene on screen (entry, Felix) — tests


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
	Game.language_changed.connect(_on_language_changed)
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
	_menu_btn = menu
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
		if (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.pressed):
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
	_ambient = UiKit.label("", UiKit.FONT_UI - 6, UiKit.FOG)
	_ambient.anchor_left = 0.2; _ambient.anchor_right = 0.8
	_ambient.anchor_top = 1.0; _ambient.anchor_bottom = 1.0
	_ambient.offset_top = -24 - UiKit.BIG_TAP - 60; _ambient.offset_bottom = -24 - UiKit.BIG_TAP - 12
	_ambient.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ambient.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ambient.add_theme_color_override("font_outline_color", UiKit.INK)
	_ambient.add_theme_constant_override("outline_size", 6)
	_ambient.visible = false
	_hud.add_child(_ambient)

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
	_map_btn.text = Game.t("hud.map")     # owner notes art-v3 №2: was set once, stayed «Карта» after a switch to EN
	_nb_btn.text = Game.t("hud.notebook") + (" •%d" % nb if nb > 0 else "")
	_bag_btn.text = "%s %d" % [Game.t("hud.bag"), Game.state.inventory.size()] + (" •" if bag > 0 else "")
	if _exits.size() > 0 and Game.state.vp != "":
		_set_targets(Game.state.vp)
	if Game.state.vp != "":
		Audio.refresh_viewpoint(Game.state.vp)  # layers gated by only_if (hall clock after PZ-HALL-01)


# ------------------------------------------------------------ viewpoints

func start(play_enter_lines: bool) -> void:
	if Zone2.entry_unfinished(Game.state):
		Zone2.grant_entry(Game.state)     # left in the middle of the entry scene → after it, in the corridor (spec 10.1)
	var vp_id := Game.state.vp
	NpcLogic.refresh(Game.state)          # on load too: who stands where (never in view — the screen is just built)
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
	var pan_name := Zone5.panorama(Game.state, vp_id)
	pano.set_texture(Game.data.texture("pano", pan_name))   # zone 5: the day twins
	pano.set_light(PanoLight.of(Game.state, pan_name))      # zone 8: the evening tone of the painted day (PanoLight)
	pano.set_projection(vp.get("projection", {}))   # decision 52: per viewpoint; switched while the screen is black
	pano.reset_marks()
	apply_fx(vp_id)
	_set_targets(vp_id)
	_show_place(vp_id)
	Audio.set_viewpoint(vp_id)


## «Живая картинка» of the viewpoint, if the setting «Анимация окружения» is on.
func apply_fx(vp_id: String) -> void:
	pano.set_fx(Game.data.ambient_fx(vp_id), Game.data.fx_mask(vp_id), bool(Game.settings.get("ambient_fx", true)))


## Owner notes art-v3 №2 (mixed languages): everything on this screen that holds a text is rewritten in the new
## language — the HUD, the exit labels and the place caption (open windows are built again when opened).
func _on_language_changed() -> void:
	_refresh_hud()
	if Game.state != null and Game.state.vp != "":
		_set_targets(Game.state.vp)
		if _place.text != "":
			_place.text = Game.t("vp." + Game.state.vp)


## Short caption with the place name when arriving at a viewpoint.
func _show_place(vp_id: String) -> void:
	_place.text = Game.t("vp." + vp_id)
	# above the tutorial plate (smaller) while it is shown, so neither covers the scene centre
	var tut: bool = _tut_panel.visible or not Game.state.tutorial.get("done", false)
	_place.add_theme_font_size_override("font_size", UiKit.FONT_SUB + 8 if tut else UiKit.FONT_TITLE)
	_place.offset_top = 22.0 if tut else 96.0
	_place.offset_bottom = _place.offset_top + 84.0
	_place_top_base = _place.offset_top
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
	pano.badges = tg.get("badges", [])        # zone 2: keyhole / hand / «?» over door zones (spec 1.3)
	_set_figures(vp_id)
	pano.route_to = MapRoute.next_step(Game.data, vp_id, Game.route_to, Game.state) if Game.route_to != "" else ""
	var decals: Array = []
	for ov in vp.get("overlays", []):
		if ov.has("only_if") and not Game.state.cond_ok(ov["only_if"]):
			continue
		if ov.get("kind") == "wallclock":
			# ходики: hands from the active values (time_from), painted body and pendulum (art; stand-ins until drawn)
			var art: Dictionary = ov.get("art", {})
			decals.append({"kind": "wallclock", "sign": "", "yaw": float(ov["yaw"]), "pitch": float(ov["pitch"]), "size_deg": float(ov["size_deg"]),
				"time": PanoramaView.wallclock_time(Game.data, ov, Game.state.difficulty), "art": art,
				"body_tex": _layer_tex(str(art.get("body_image", ""))), "pendulum_tex": _layer_tex(str(art.get("pendulum_image", "")))})
		elif ov.get("kind") == "drawer":
			# zone 6: the drawer of values cell_from [row from top, col from left] at its blockout anchor (cells)
			var rc: Variant = Game.data.value_path(str(ov["cell_from"]), Game.state.difficulty)
			if typeof(rc) == TYPE_ARRAY and rc.size() == 2:
				var cell: Dictionary = ov.get("cells", {}).get("r%dc%d" % [int(rc[0]), int(rc[1])], {})
				if not cell.is_empty():
					decals.append({"kind": "drawer", "sign": "", "yaw": float(cell["yaw"]), "pitch": float(cell["pitch"]),
						"size_deg": float(cell["size_deg"])})
		elif ov.get("kind") == "sign":
			var sg: Dictionary = ov["sign"]
			var arr: Variant = Game.data.value_path(sg["from"], Game.state.difficulty)
			var idx := int(sg.get("index", 0))
			var sign_id: String = str(arr[idx]) if typeof(arr) == TYPE_ARRAY and idx < arr.size() else str(sg.get("missing", ""))
			# relief by level: the puzzle's `medallions` value (slice-01-spec 5.1: easy and normal — more noticeable by
			# style, not size); a sign without one is the plain relief
			var style: Variant = Game.data.value_path(str(sg["from"]).get_slice(".", 0) + ".medallions", Game.state.difficulty)
			# zone 5: `scale` — the sign on a bigger thing (a chapel slab: size_deg is the slab of the anchor)
			decals.append({"kind": "sign", "sign": sign_id, "yaw": float(ov["yaw"]), "pitch": float(ov["pitch"]),
				"size_deg": float(ov["size_deg"]) * float(ov.get("scale", 1.0)),
				"style": str(style) if style != null else "standard"})
	decals.append_array(ValueLayers8.pano_decals(Game.data, Game.state, vp_id))   # zone 8: by values (QA paint r1)
	pano.decals = decals
	pano.shimmer = Game.data.difficulty_profile(Game.state.difficulty).get("highlight") == "shimmer"
	pano.show_debug = Game.debug_overlay_on()


## A picture of res://assets/layers (cached); null while it is not drawn yet.
func _layer_tex(image: String) -> Texture2D:
	if image == "":
		return null
	var path := "res://assets/layers/%s.png" % image
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _tex_cache[path]


## People and props over the panorama (NpcLogic): sprites with «…» while there is something to ask; each person is a
## tap zone of priority 0 (doors and marks win — spec 14.1 п. 5; zones win only off the figure's own pixels —
## PanoramaView.pick_hotspot, revisit 30.12).
func _set_figures(vp_id: String) -> void:
	var figs: Array = []
	var zones: Array = []
	var st := Game.state
	for pr in NpcLogic.props(st, vp_id):
		var s: Dictionary = pr["sprite"]
		figs.append(_figure("PROP:" + str(pr["patch"]), s, false))
	for p in NpcLogic.present(st, vp_id):
		var s2: Dictionary = p["sprite"]
		var talk := NpcLogic.has_unheard(st, p["dialog"]) or not st.has("met." + str(p["dialog"]))
		var fig := _figure("NPC:" + str(p["npc"]), s2, talk)
		fig["placeholder"] = bool(p.get("placeholder", false))        # zone 2: not rendered yet — a silhouette
		fig["important"] = NpcLogic.has_important(st, p["dialog"])     # «!» — П21
		figs.append(fig)
		var w := float(s2["width_deg"])
		var h := float(s2["height_deg"])
		zones.append({"id": "NPC:" + str(p["npc"]), "yaw": float(s2["yaw"]), "pitch": float(s2["pitch"]),
			"size_deg": maxf(w, 4.0), "priority": 0.0,
			"hit": {"left": maxf(w * 0.5, 2.0), "right": maxf(w * 0.5, 2.0), "up": h * 0.5 + 2.0, "down": h * 0.5}})
	# one «…» per group (Veronica and Felix share the talk): over the first of them
	var seen_dialogs := {}
	for f in figs:
		if f["talk"]:
			var did: String = str(f.get("dialog", ""))
			if seen_dialogs.has(did):
				f["talk"] = false
			seen_dialogs[did] = true
	# v2.0-C.1: the things lying in the world are layers; taken ones are simply not drawn (item_layers.yaml)
	for L in ItemLayers.for_vp(st, vp_id):
		var path := "res://assets/layers/%s.png" % str(L.get("image", ""))
		if not _tex_cache.has(path):
			_tex_cache[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
		if _tex_cache[path] == null:
			continue
		figs.push_front({"id": "LAYER:" + str(L["id"]), "tex": _tex_cache[path], "yaw": float(L["yaw"]), "pitch": float(L["pitch"]),
			"width_deg": float(L["width_deg"]), "height_deg": float(L["height_deg"]), "talk": false, "alpha": 1.0,
			"breathe": false, "phase": 0.0, "dialog": ""})
	# zone 3 (slice-03 5.5): later states of the painted rooms — the clock hands, the library door ajar, the safe open —
	# under everything else (patch_layers.yaml, patches.yaml)
	# the larger changes first, the small things on them last (the key plate on the ajar door of П26, zone 8);
	# push_front below puts the last one under — so the list goes smallest first
	var pls := PatchLayers.top_first(st, PatchLayers.for_vp(st, vp_id))
	for P in pls:
		var ppath := "res://assets/patches/%s.png" % str(P.get("image", ""))
		if not _tex_cache.has(ppath):
			_tex_cache[ppath] = load(ppath) as Texture2D if ResourceLoader.exists(ppath) else null
		if _tex_cache[ppath] == null:
			continue
		figs.push_front({"id": "PATCH:" + str(P["id"]), "tex": _tex_cache[ppath], "yaw": float(P["yaw"]), "pitch": float(P["pitch"]),
			"width_deg": float(P["width_deg"]), "height_deg": float(P["height_deg"]), "talk": false, "alpha": 1.0,
			"breathe": false, "phase": 0.0, "dialog": "",
			# placed through the camera it was rendered with (QA zone 4: the corner quad drifted on wide layers)
			"frame": PanoMath.cam_frame(P["cam"]) if P.has("cam") else {}})
	pano.figures = figs + _anim_figs
	pano.hotspots = pano.hotspots + zones


func _figure(id: String, s: Dictionary, talk: bool) -> Dictionary:
	var img := str(s.get("image", ""))
	if not _tex_cache.has(img):
		var path := "res://assets/people/%s.png" % img
		_tex_cache[img] = load(path) as Texture2D if img != "" and ResourceLoader.exists(path) else null
	var did := ""
	if id.begins_with("NPC:"):
		var npc_id := id.substr(4)
		did = str(NpcLogic.placement(Game.data, npc_id, NpcLogic.where(Game.state, npc_id)).get("dialog", ""))
	return {"id": id, "tex": _tex_cache[img], "yaw": float(s["yaw"]), "pitch": float(s["pitch"]),
		"width_deg": float(s["width_deg"]), "height_deg": float(s["height_deg"]), "talk": talk, "alpha": 1.0,
		"breathe": id.begins_with("NPC:"), "phase": float(abs(id.hash()) % 100) * 0.07, "dialog": did}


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
	enter_lines.append_array(Zone7.on_enter(Game.state, vp_id))   # zone 7: «Четыре» — the first time in the hall
	enter_lines.append_array(Zone8.on_enter(Game.state, vp_id))   # zone 8: «Кабинет пуст»; the doctor heard the salon
	enter_lines.append_array(Zone9.on_enter(Game.state, vp_id))   # zone 9: the nursery / the boudoir the first time
	enter_lines.append_array(Zone10.on_enter(Game.state, vp_id))  # zone 10: the cellar / the boiler room the first time
	enter_lines.append_array(Zone11.on_enter(Game.state, vp_id))  # zone 11: the two nodes of the passages the first time
	enter_lines.append_array(Zone12.on_enter(Game.state, vp_id))  # zone 12: the mechanism room the first time
	lines = Zone6.on_exit(Game.state, from_vp, vp_id) + lines    # zone 6: Martha stays to finish Ida's room (DLG-IDAM6-010)
	NpcLogic.refresh(Game.state)          # people move only while the screen is faded (spec 14.3)
	_anim_figs.clear()
	if Game.route_to == vp_id:
		Game.route_to = ""                # arrived where the map route led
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
	for t in Game.state.get_meta("hook_toasts", []):
		_toast_queue.append(Game.t(str(t)))              # the typewriter behind Felix's door falls silent
	Game.state.set_meta("hook_toasts", [])
	if Zone5.ida_ready(Game.state, from_vp, vp_id):
		say(lines + enter_lines)
		await _ida_scene()
		return
	if Zone6.conf_ready(Game.state, vp_id):
		say(lines + enter_lines)
		await _conf_scene()
		return
	if Zone7.frag_ready(Game.state, vp_id):
		say(lines + enter_lines)
		await _frag_scene()
		return
	if Zone12.tarn_ready(Game.state, vp_id):
		say(lines + enter_lines)
		await _tarn_scene()                   # zone 12 (6.2): Tarn on the bench behind П37
		return
	if Zone7.end_ready(Game.state, vp_id):
		say(lines + enter_lines)
		Game.state_changed.emit()
		open_dialog("SUPPER2", "MARTHA")      # zone 7: Martha's bell — the talk without choices opens by itself
		return
	say(lines + enter_lines)
	Game.state_changed.emit()


# ------------------------------------------------------------ taps

func _on_tapped(p: Dictionary) -> void:
	if _busy:
		return
	var res: Dictionary
	if p["type"] == "hotspot" and str(p["id"]).begins_with("NPC:"):
		_tutorial_event("hotspot")
		talk_to(str(p["id"]).substr(4))
		return
	if _landing_end11(p):
		return                                       # zone 11's end on zone 12's landing (decision 92)
	if p["type"] == "exit":
		var ex: Dictionary = _exits[p["index"]]
		# the only forced meeting (Martha at the gate): walking to the drive, she calls out — the talk opens
		var forced := NpcLogic.forced_dialog(Game.state, Game.state.vp, str(ex.get("to", "")))
		if forced != "" and not (ex.get("gate") != null and not Game.state.gate_open(ex["gate"])):
			open_dialog(forced, "MARTHA")
			return
		if Zone9.lantern_ready(Game.state, Game.state.vp, str(ex.get("to", ""))):
			_lantern_scene()                         # zone 9 (spec 2.1 п. 3): Ida opens with the lantern
			return
		res = Interactions.use_exit(Game.state, ex)
	elif p["type"] == "hotspot":
		_tutorial_event("hotspot")
		if _tap_zone13(str(p["id"])):
			return                                   # zone 13: the observatory before the cards
		if _tap_zone12(str(p["id"])):
			return                                   # zone 12: before the cards, the grate П39
		if _tap_zone11(str(p["id"])):
			return                                   # zone 11: П34, the maze entry, before the cards, the call
		if str(p["id"]) == "HS-CEL-DOOR" and Zone10.in_zone(Game.state):
			_boiler_door()                           # zone 10 (6.3): the valve key goes on the stem by itself
			return
		var th := Zone10.threshold(Game.state, str(p["id"]))
		if not th.is_empty():
			_threshold10(str(p["id"]), th)           # zone 10 (7.3): the open passage — closed until zone 11
			return
		if str(p["id"]) == "HS-GAL-NURSDOOR" and Zone9.in_zone(Game.state):
			var n9 := Zone9.nursery_door(Game.state)    # zone 9: dark without the lantern; with it — in
			if n9["handled"]:
				_nursery9(n9)
				return
		if str(p["id"]) == "HS-GAL-NURSDOOR" and Zone8.in_zone(Game.state):
			var nd := Zone8.nursery_door(Game.state)    # zone 8 (spec 7.3): П28 with the key, then the end
			if nd["handled"]:
				_nursery(nd)
				return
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
	if res.get("sound", "") != "":
		Audio.play(str(res["sound"]))
	match res["kind"]:
		"move":
			if Zone13.entry_by_move(Game.state, str(res["to"])):
				enter_zone13()                                # QA zone 13 r1 Н-2: the grate starts the zone
				return
			_move_to(res["to"], res["lines"])
		"closeup":
			var cu := CloseupScreen.new().setup(res["asset"], res["puzzle"], src)
			var arg := str(res.get("puzzle_arg", ""))
			cu.open_puzzle.connect(func(pz: String) -> void:
				cu.close()
				_puzzle_arg = arg
				open_puzzle(pz))
			cu.child_tapped.connect(func(cid: String) -> void: _on_child(cu, src, cid))
			_open(cu)
			say(res["lines"], src)
		"puzzle":
			say(res["lines"], src)
			_puzzle_arg = str(res.get("puzzle_arg", ""))
			open_puzzle(res["puzzle"])
		"door_open":
			_door_open(res)
		"talk":
			if res.get("knock", false):
				await knock(src)
			say(res["lines"], src)
			open_dialog(str(res.get("dialog", "")), str(res.get("npc", "FELIX")))
		"pickup":
			say(res["lines"], src)
			pickup(str(res["item"]))
		"zone_end":
			say(res["lines"], src)
			finish_zone2()
		"zone_end_confirm":
			_confirm_end2(res)
		"zone3_enter_confirm":
			# brief 97 п. 2: a zone-2 bonus left — «Продолжить» goes through the door into zone 3, «Остаться» stays
			_confirm_end2(res, func() -> void: _handle(Zone2.enter_zone3(Game.state, src)))
		"zone3_enter":
			# decision 55 (slice-03-spec 2.1): no end screen — the clock strikes six, Clara goes through the door
			_check_goals()
			_move_to(str(res["to"]), res["lines"])
		"document":
			_open(DocumentView.new().setup(res["doc"]).with_picture(str(res.get("picture", ""))))
			say(res["lines"], src)
		"line", "locked":
			if res.get("knock", false):
				await knock(src)
			if res["kind"] == "line":
				open_item_card(src)
			say(res["lines"], src)
			if Game.debug_build and res.get("boundary_label", false) and res["lines"].size() > 0 and _is_boundary(res.get("hotspot", "")):
				_toast_queue.append(Game.t("UI-BOUNDARY"))
		"slice_end":
			say(NpcLogic.end_beat(Game.state) + res["lines"])     # Martha leads into the house (spec 14.3)
			_finish_slice()
		"zone_enter":
			enter_house(res)
		"slice_end_confirm":
			_confirm_end(res)
	Game.state_changed.emit()


## Item card (owner 10.12): the thing of a tap shows large in a frame while its line is said (world/item_cards.yaml;
## taps of other kinds, the bag's things and the skipped ones have none). Returns the card or null.
func open_item_card(hs_id: String) -> ItemCard:
	if hs_id == "" or Game.data.item_card(hs_id).is_empty():
		return null
	for c in _overlays.get_children():
		if c is ItemCard and not c.is_queued_for_deletion():
			c.queue_free()
	var card := ItemCard.new().setup(hs_id, pano)
	_open(card)
	return card


# ------------------------------------------------------------ people

## Tap on a person: the talk of their placement.
func talk_to(npc_id: String) -> void:
	var pl := NpcLogic.placement(Game.data, npc_id, NpcLogic.where(Game.state, npc_id))
	if pl.is_empty():
		return
	# v2.0 «Дом живёт»: Veronica speaks first — unless an important topic waits (QA full-run r2 С-5)
	var hk := Zone2.talk_reactions(Game.state, npc_id, str(pl.get("dialog", "")))
	if not hk["lines"].is_empty():
		say(hk["lines"])
		return
	open_dialog(str(pl.get("dialog", "")), npc_id)


## Turns to the person (0.35 s), dims and blurs the panorama, opens the talk (designer.md 7.3).
func open_dialog(did: String, npc_id: String) -> void:
	if _busy or dialog != null or did == "":
		return
	_busy = true
	interrupt_line()
	_sub_queue.clear()
	var target := -1.0
	for f in pano.figures:
		if f["id"] == "NPC:" + npc_id:
			target = float(f["yaw"])
	var tw := create_tween().set_parallel(true)
	if target >= 0.0:
		var to := pano.yaw + PanoMath.yaw_delta(pano.yaw, target)
		tw.tween_method(func(y: float) -> void: pano.look_at_angles(y, pano.pitch), pano.yaw, to, 0.35)
	tw.tween_property(pano, "dim", 0.4, 0.35)
	tw.tween_property(pano, "blur", 0.0025, 0.35)
	await tw.finished
	_busy = false
	dialog = NpcDialog.new().setup(did)
	dialog.ended.connect(_on_dialog_ended)
	_open(dialog)


func _on_dialog_ended(did: String, farewell: bool, on_end: Dictionary, given: Array) -> void:
	dialog = null
	var up := Zone2.update(Game.state)     # zone 2: a talk may complete a condition (EV-P21); zone 3: the key, the bell
	given = given + up["given"]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(pano, "dim", 0.0, 0.35)
	tw.tween_property(pano, "blur", 0.0, 0.35)
	for g in given:
		_toast_given(g)
	if farewell:
		var la: Dictionary = on_end.get("leave_anim", {})
		if not la.is_empty():
			_drive_away(la)
		if on_end.get("sound") != null:
			Audio.play(str(on_end["sound"]))
	if str(up.get("sound", "")) != "":
		Audio.play(str(up["sound"]))
	if not up["lines"].is_empty():
		say(up["lines"])
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	if farewell and str(on_end.get("event", "")) == str(Zone3.end_cfg(Game.data).get("event", "EV-ZONE3-END")) \
			and not Zone3.end_cfg(Game.data).is_empty():
		_end_zone3()
	elif farewell and str(on_end.get("event", "")) == Zone4.NIGHT and Zone4.available(Game.data):
		_end_zone4()
	elif farewell and str(on_end.get("event", "")) == Zone5.LUNCH and Zone5.available(Game.data):
		_end_zone5()
	elif farewell and str(on_end.get("event", "")) == Zone7.SUPPER and Zone7.available(Game.data):
		_end_zone7()
	elif farewell and str(on_end.get("event", "")) == Zone9.NIGHT and Zone9.available(Game.data):
		_end_zone9()
	elif farewell and str(on_end.get("event", "")) == Zone10.SIT and Zone10.available(Game.data):
		_end_zone10()
	elif str(on_end.get("puzzle", "")) != "":
		open_puzzle(str(on_end["puzzle"]))   # zone 10 (BIL-03): Julian's topic leads onto the slots screen
	if did == str(Zone6.slice6(Game.data).get("enter", {}).get("dialog", "AFTN")):
		Zone6.hall_seen(Game.state)        # zone 6: the hall talk was had — a later save does not replay it
		Game.autosave()


## The one leave in view (decision of the director): Martha's car drives through the gate and down the drive
## (2.5 s, sound); input is not blocked. The car sprite of the patch that just switched off moves to `to_yaw`,
## shrinks with the distance and fades.
func _drive_away(la: Dictionary) -> void:
	var src: Dictionary = {}
	for s in Game.data.people_sprites(Game.state.vp):
		if s.get("figure") == "car":
			src = s
	if src.is_empty():
		return
	var f := _figure("ANIM:car", src, false)
	_anim_figs.append(f)
	pano.figures = pano.figures + [f]
	Audio.play(str(la.get("sound", "car_drive_away")))
	var y0 := float(src["yaw"])
	var y1 := y0 + PanoMath.yaw_delta(y0, float(la.get("to_yaw", 0.0)))
	var p0 := float(src["pitch"])
	var w0 := float(src["width_deg"])
	var h0 := float(src["height_deg"])
	var secs := float(la.get("seconds", 2.5))
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var e := t * t * (3.0 - 2.0 * t)
		var k := lerpf(1.0, 0.3, e)
		f["yaw"] = PanoMath.wrap_yaw(lerpf(y0, y1, e))
		f["pitch"] = lerpf(p0, p0 + h0 * 0.25, e)
		f["width_deg"] = w0 * k
		f["height_deg"] = h0 * k
		f["alpha"] = clampf((1.0 - t) / 0.35, 0.0, 1.0), 0.0, 1.0, secs)
	tw.tween_callback(func() -> void:
		_anim_figs.erase(f)
		_set_targets(Game.state.vp))


## Figures playing a leave animation (tests).
func animating_figures() -> Array:
	return _anim_figs


# ------------------------------------------------------------ map and notebook

## The zone map is for orientation only: no travel from it (owner 29.11, п. 21 — the player walks by the marks).
func open_map() -> void:
	_open(MapPanel.new())


func open_notebook() -> void:
	var nb := NotebookPanel.new()
	nb.open_puzzle.connect(open_puzzle)          # zone 2: the case board CASE-01
	_open(nb)


func _is_boundary(hs_id: String) -> bool:
	return Game.data.hotspot(hs_id).get("action", {}).get("kind") == "slice_boundary"


func open_puzzle(pz: String) -> void:
	var node := Game.data.node(pz)
	var scr: PuzzleScreen
	var arg := _puzzle_arg
	_puzzle_arg = ""
	match str(node.get("screen", "")):
		# zone 2 (slice-02-spec 11.4)
		"wiring":
			scr = WiringScreen.new().setup(pz)
		"ledger":
			scr = LedgerScreen.new().setup(pz)
		"tiles":
			scr = TilesScreen.new().setup(pz)
		"box":
			scr = BoxScreen.new().setup(pz)
		"differences":
			scr = DifferencesScreen.new().setup(pz)
		"rings":
			scr = RingsScreen.new().setup(pz)
		"apply":
			scr = ApplyScreen.new().setup(pz)
			(scr as ApplyScreen).target = arg if arg != "" else "cup"
		"automaton":
			scr = AutomatonScreen.new().setup(pz)
		"mirror_lens":
			scr = MirrorScreen.new().setup(pz)
		"clockwork":
			scr = ClockworkScreen.new().setup(pz)
		"board":
			if int(node.get("zone", 0)) in [4, 6, 8, 9]:     # zone 8: SEC-03 (slice-08-spec 6.4); zone 9: CASE-04
				scr = Zone4PuzzleScreen.new().setup(pz)     # CASE-02 / CASE-03: Clara's report (slice-04-spec 6.8)
			else:
				scr = BoardScreen.new().setup(pz)
		"code_lock":
			if int(node.get("zone", 0)) == 11:
				scr = Zone11PuzzleScreen.new().setup(pz)    # zone 11 PASS-04: the padlock of the cache (spec 6.1)
			else:
				scr = CodeLockScreen.new().setup(pz)
		"clock_lock":
			scr = ClockLockScreen.new().setup(pz)
		"deduce":
			scr = DeduceScreen.new().setup(pz)
		"tracks":
			scr = TracksScreen.new().setup(pz)
		"compare":
			scr = CompareScreen.new().setup(pz)
		# zone 3 (slice-03-spec 6): one blockout screen, a mode per puzzle
		"lib_cipher", "lib_shelf", "stencil", "portraits", "volumes", "scoreboard", "safe_dial", "violin_lock", \
				"cue_rack", "metallophone":
			scr = Zone3PuzzleScreen.new().setup(pz)
			(scr as Zone3PuzzleScreen).arg = arg
		# zone 4 (slice-04-spec 6): one blockout screen, a mode per puzzle; the doctor's scales are an action
		"door_oil", "torn_notes", "dose_journal", "balance_lock", "cuckoo", "valves", "maze_plan", "scales":
			scr = Zone4PuzzleScreen.new().setup(pz)
		# zone 5 (slice-05-spec 6): one blockout screen, a mode per puzzle
		"sign_discs", "crank", "cipher_wheels", "vice", "guardians", "sundial", "chapel_rings", "chapel_mirror", \
				"chapel_slabs", "memorial":
			scr = Zone5PuzzleScreen.new().setup(pz)
		# zone 6 (slice-06-spec 6): the screen of zone 5 with the modes of zone 6
		"catalogue", "letters", "cabinet", "tracing":
			scr = Zone6PuzzleScreen.new().setup(pz)
			(scr as Zone6PuzzleScreen).arg = arg
		# zone 7 (slice-07-spec 6): the screens of zones 5–6 with the modes of zone 7
		"drive", "hoist", "shed_search", "depth_chart", "hatch", "patent_chest", "skylight", "stove", "tower_door":
			scr = Zone7PuzzleScreen.new().setup(pz)
		# zone 8 (slice-08-spec 6): the screen of zone 5 with the modes of zone 8
		"midnight_card", "carbon", "safe_rings", "phonograph", "cylinder_year", "pianola":
			scr = Zone8PuzzleScreen.new().setup(pz)
		# zone 9 (slice-09-spec 6): the screen of zone 8 with the modes of zone 9
		"cubes", "dollhouse", "train", "secretaire", "ballerina", "leaks_grid":
			scr = Zone9PuzzleScreen.new().setup(pz)
		# zone 10 (slice-10-spec 6): the screen of zone 9 with the modes of zone 10
		"night_search", "gauges", "valve_key", "tracings", "steam_pipes", "gear_panel", "burnt_plans", "flour",\
				"rack_handles", "julian_slots", "bookcase_hooks":
			scr = Zone10PuzzleScreen.new().setup(pz)
		# zone 11 (slice-11-spec 6): the screen of zone 10 with the modes of zone 11
		"bell_wire", "periscope", "fork_marks", "maze_path", "gate_tape", "supper_grid":
			scr = Zone11PuzzleScreen.new().setup(pz)
		# zone 12 (slice-12-spec 6): the screen of zone 11 with the modes of zone 12
		"quiet_door", "quiet_wall", "mech_frame", "mech_lever", "mech_clock", "mech_panel", "mech_bells":
			scr = Zone12PuzzleScreen.new().setup(pz)
		# zone 13 (slice-13-spec 6): the screen of zone 12 with the modes of the finale
		"obs_eyepiece", "obs_scope", "obs_table", "obs_pins", "obs_crown", "accusation", "gift_box":
			scr = Zone13PuzzleScreen.new().setup(pz)
		_:
			push_error("unknown puzzle screen for %s" % pz)
			return
	scr.solved.connect(_on_solved)
	_open(scr)


func _on_solved(pz: String) -> void:
	var given := Game.state.solve(pz)
	Zone5.after_solved(Game.state, pz)      # zone 5: the second gnomon stays in the bag (Ф-III-2 bonus)
	var node := Game.data.node(pz)
	var fl := SolveFlow.flow(node)
	var q: Variant = fl.get("question")
	if q != null and Game.state.give_question(str(q)):      # levels of the question decide (13.2 п. 5)
		given.append(q)
	for g in given:
		_toast_given(g)
	var lines: Array = []
	var solved_line: Variant = node.get("on_solved_line")
	var by_level: Dictionary = node.get("on_solved_line_by_level", {})
	if by_level.has(Game.state.difficulty):
		solved_line = by_level[Game.state.difficulty]      # zone 7 ARCH-05: the hard ending names the late photo
	if solved_line != null:
		lines.append(solved_line)
	lines.append_array(Game.state.auto_lines)               # brief 99: a skipped source handed over («сниму на всякий случай»)
	lines.append_array(Zone8.solved_lines(Game.state, pz))   # zone 8: SEC-03 — «В 22:40…», «…не сходится»
	lines.append_array(Zone9.solved_lines(Game.state, pz))   # zone 9: the doctor's letter — «Положу, как лежало»
	lines.append_array(Zone10.solved_lines(Game.state, pz))  # zone 10: Julian's answers after BIL-03
	var thought := SolveFlow.thought_line(node, Game.state)
	if thought != "":
		lines.append(thought)
	# zone 2: what the solve changed elsewhere (CL-BARREL when the book came with KIT-01, EV-P21-READY, S-08)
	var up := Zone2.update(Game.state)
	for g in up["given"]:
		_toast_given(g)
	lines.append_array(up["lines"])
	if str(up.get("sound", "")) != "":
		Audio.play(str(up["sound"]))          # zone 3: the supper bell
	lines.append_array(Zone2.reactions(Game.state, "solved", pz)["lines"])   # v2.0 «Дом живёт»: the clock strikes
	var asl: Dictionary = node.get("after_solved_line", {})
	if not asl.is_empty() and Game.state.difficulty in Array(asl.get("levels", [])) and Game.state.has(str(asl.get("when", ""))):
		lines.append(str(asl["line"]))     # CASE-01, normal: the bell card was tried in S4 (FB-CASE01-N2)
	var a9 := Zone9.after_solved(Game.state, pz)              # zone 9 (spec 7.3): eleven — Martha in the hall
	for g in a9.get("given", []):
		_toast_given(g)
	if str(a9.get("sound", "")) != "":
		Audio.play(str(a9["sound"]))
	if str(a9.get("line", "")) != "":
		lines.append(str(a9["line"]))
	lines.append_array(_lunch10())                            # zone 10 (7.3): one o'clock — Martha's bell upstairs
	if Zone9.conf_ready(Game.state, pz):
		await _conf9_scene(lines)       # zone 9 (6.4): Veronica comes in right after the secretaire
		return
	var voice := Zone8.solved_scene(Game.state, pz)
	if not voice.is_empty():
		# zone 8 (spec 6.5, 6.6): Tarn's voice on the cylinder — a scene without choices, then Clara's line
		_set_targets(Game.state.vp)
		Game.autosave()
		Game.state_changed.emit()
		await _play_scene(voice, true)
	if Zone13.felix_ready(Game.state, pz) or Zone13.runs_ready(Game.state, pz):
		say(lines)
		_set_targets(Game.state.vp)
		Game.autosave()
		Game.state_changed.emit()
		if Zone13.felix_ready(Game.state, pz):
			await _felix13()             # zone 13 (7.2): Felix at the hatch → the accusation
		else:
			await _runs13()              # zone 13 (7.3, 7.4): Felix runs, the grilles, the night → the epilogue
		return
	if Zone12.bells_ready(Game.state, pz):
		say(lines)
		_set_targets(Game.state.vp)
		Game.autosave()
		Game.state_changed.emit()
		await _bells12()                 # zone 12 (7.3): the bells strike, П39 goes up
		return
	if Zone11.end_ready(Game.state) and pz == Zone11.PASS05:
		say(lines)
		_set_targets(Game.state.vp)
		Game.autosave()
		Game.state_changed.emit()
		_end_zone11()                   # zone 11 (7.3): П36 — the tower landing → «Конец зоны 11»
		return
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
	_pending_plate = ""                       # a newer plate replaces one that waited under an overlay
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
		_toast_queue.append(Game.t("ui.added_bag", {"item": Game.t(Game.data.item(id).get("name_key", id))}))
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
	_toast_queue.append(Game.t("ui.added_notebook", {"item": what}))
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
		var end: Dictionary = Interactions.end_config(Game.state)
		say(NpcLogic.end_beat(Game.state) + [end.get("line_on_enter")])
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


# ------------------------------------------------------------ v2.1 «Живой дом»: background phrases

## A background phrase of the person in this viewpoint, as a strip at the bottom (no subtitle window, no voice); a
## talk, a scene, a line on screen or waiting, a window or a busy step skips it (HouseLife.tick).
func _tick_life(delta: float, talk: bool) -> void:
	if _ambient_time > 0.0:
		_ambient_time -= delta
		if _ambient_time <= 0.0 or talk or _sub_time > 0.0:
			_ambient_time = 0.0
			_ambient.visible = false             # a story line or a talk starts: the background phrase steps aside
	if not Zone2.in_house(Game.state):
		return
	var busy := _busy or talk or _view_blocked() or _sub_time > 0.0 or not _sub_queue.is_empty() or _ambient_time > 0.0
	var due := _life.tick(Game.state, Game.state.vp, delta, busy, _life_rng)
	if due.is_empty():
		return
	var text := Game.line(str(due["line"]))
	_ambient.text = "%s: %s" % [Game.t("speaker." + str(due["npc"])), text]
	_ambient.visible = true
	_ambient_time = maxf(3.0, 1.5 + 0.06 * text.length())
	Game.state.note_line(str(due["line"]))


# ------------------------------------------------------------ overlays, subtitles, toasts

const ONE_AT_A_TIME := ["NotebookPanel", "BagPanel", "DocumentView", "SnapshotView", "SettingsPanel", "MapView"]


func _open(ov: Control) -> void:
	# owner notes v3 16: a button that opens a window never stacks a second one of the same kind
	#   (windows opened by a button only — close-ups and puzzles replace each other through their own flow)
	var gname := str(ov.get_script().get_global_name()) if ov.get_script() != null else ""
	if gname in ONE_AT_A_TIME:
		for c in _overlays.get_children():
			if c.get_script() == ov.get_script() and not c.is_queued_for_deletion():
				ov.queue_free()
				return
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


## A puzzle screen opens (QA zone 10 r2 Н-1): the object line on screen goes, and so do the object lines waiting
## after it (the door's DLG-CEL-030 → 031 would come out over the puzzle); story lines stay in the queue.
func cut_object_lines() -> void:
	_sub_queue = _sub_queue.filter(func(q: Dictionary) -> bool: return str(q["src"]) == "")
	if _sub_src != "":
		interrupt_line()


## Waiting line IDs (tests).
func queued_lines() -> Array:
	return _sub_queue.map(func(q: Dictionary) -> String: return q["id"])


var _fit_key := ""


## The strip over a window keeps to max_h: the largest font (FONT_UI − 6 … 18) at which the line's wrapped height fits.
func _fit_sub(max_h: float) -> void:
	var txt := _sub_text.get_parsed_text()
	var key := "%s|%d|%d" % [txt, int(max_h), int(size.x)]
	if key == _fit_key:
		return
	_fit_key = key
	var f: Font = _sub_text.get_theme_font("italics_font")
	if f == null:
		f = ThemeDB.fallback_font
	var sb := _sub_panel.get_theme_stylebox("panel")
	var pad_h := sb.content_margin_top + sb.content_margin_bottom if sb else 28.0
	var avail := (_sub_panel.anchor_right - _sub_panel.anchor_left) * size.x - (sb.content_margin_left + sb.content_margin_right if sb else 56.0)
	var fs := UiKit.FONT_UI - 6
	while fs > 18:
		var h := f.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, avail, fs).y
		if h + pad_h <= max_h:
			break
		fs -= 2
	_sub_text.add_theme_font_size_override("normal_font_size", fs)
	_sub_text.add_theme_font_size_override("italics_font_size", fs)
	sub_font_size = fs


var sub_font_size := 0                 # tests: the font the strip over a window uses now


## Line on screen: {id, src} or {} (tests).
func current_line() -> Dictionary:
	return {"id": _sub_id, "src": _sub_src} if _sub_time > 0.0 else {}


func _process(delta: float) -> void:
	if Game.state == null:
		return
	Game.state.yaw = pano.yaw
	Game.state.pitch = pano.pitch
	pano.interactive = not _view_blocked() and not _busy
	# owner notes art v1 п. 5: no marks over a talk, a scene or any window; the corner buttons step aside for a talk
	var talk := dialog != null or (scene != null and is_instance_valid(scene))
	pano.marks_hidden = _view_blocked() or talk
	# QA r4 №10, 25, 26: the corner buttons and the place caption do not show through a window's dimming or a talk
	var under := talk or _view_blocked()
	for b in [_map_btn, _bag_btn, _nb_btn, _menu_btn]:
		b.visible = not under
	_place.self_modulate.a = 0.0 if under else 1.0
	if under:
		_hint_btn.visible = false
	elif not _hint_btn.visible and Hints.mode(Game.state) != "none":
		_hint_btn.visible = true
	# QA r4 №10, 11: a line said while a puzzle or a window is open is shown over it — a compact strip just above
	# the window's bottom row of buttons — not under its dimming
	var over := _view_blocked()
	var want: Node = self if over else _hud
	if _sub_panel.get_parent() != want:
		_sub_panel.reparent(want, false)
		_sub_text.add_theme_font_size_override("normal_font_size", UiKit.FONT_UI - 6 if over else UiKit.FONT_SUB)
		_sub_text.add_theme_font_size_override("italics_font_size", UiKit.FONT_UI - 6 if over else UiKit.FONT_SUB)
		_fit_key = ""
		_sub_panel.anchor_left = 0.16 if over else 0.2
		_sub_panel.anchor_right = 0.84 if over else 0.8
		_sub_panel.offset_bottom = -24 - UiKit.BIG_TAP - (8 if over else 16)
		_sub_panel.offset_top = _sub_panel.offset_bottom - (40 if over else 134)
	if over and _sub_panel.get_index() != get_child_count() - 1:
		move_child(_sub_panel, -1)
	if not over:
		_sub_panel.modulate.a = 1.0
		_sub_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	if over:
		# QA zone 3 r1 Р8: over a zone-3 puzzle the strip sits in the bottom row between «Назад» and the action, so it
		# never covers the sources (the shelf labels of LIB-01); elsewhere just above that row, as before
		var top_ov: Node = _overlays.get_child(_overlays.get_child_count() - 1) if _overlays.get_child_count() > 0 else null
		# (zone 4 too, QA zone 4 r1 К3: the strip covered the gate of the maze plan)
		# (zone 5 too, QA zone 5 r1 М-6: the strip covered the slabs of CHAP-02, the figures of CHAP-04, the south statue)
		var low := top_ov is Zone3PuzzleScreen or top_ov is Zone4PuzzleScreen or top_ov is Zone5PuzzleScreen
		# (a document too, QA zone 6 r2 Н-4: above the bottom row the strip covered the last line of Ida's notebook;
		#   in the bottom row, right of «Назад», it is over the paper's empty bottom margin — DocumentView keeps one)
		low = low or top_ov is DocumentView
		# the plan on the plate (cu_gard_plan) fills the bottom row up to its gate and the action button is wide: the
		# strip goes to the top edge there, over the empty sky above the centre
		var top := top_ov is CloseupScreen and (top_ov as CloseupScreen).asset == "cu_gard_plan"
		# … and while the screen's feedback card («Неверно») holds that row the strip steps out of sight (the line
		# keeps running and stays in the line log): raised, it would cover the sources again
		var veil := low and top_ov is PuzzleScreen and (top_ov as PuzzleScreen).card_visible()
		# QA full-run r1 С-3: the solve card takes the middle of every puzzle screen — the strip covered its last line
		#   («Открылось: …», the end of «Почему»), often with a thought of the scene before; it steps out of sight too
		veil = veil or (top_ov is PuzzleScreen and (top_ov as PuzzleScreen).solve_card_visible())
		# QA full-run r1 Н-4: the notebook, the pause, the settings and an examined item (the ticket) are reading
		#   windows with text down to the bottom edge and no free row — the strip would sit over their text
		veil = veil or top_ov is NotebookPanel or top_ov is PauseMenu or top_ov is SettingsPanel or top_ov is ItemInspect
		_sub_panel.modulate.a = 0.0 if veil else 1.0
		_sub_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE if veil else Control.MOUSE_FILTER_STOP
		_sub_panel.anchor_left = 0.23 if low or top else 0.16
		_sub_panel.anchor_right = 0.77 if low or top else 0.84
		_sub_panel.anchor_top = 0.0 if top else 1.0
		_sub_panel.anchor_bottom = 0.0 if top else 1.0
		_sub_panel.offset_bottom = 8.0 + UiKit.BIG_TAP if top else (-24 if low else -24 - UiKit.BIG_TAP - 8)
		_sub_panel.offset_top = 8.0 if top else _sub_panel.offset_bottom - (UiKit.BIG_TAP if low else 40)
		# QA zone 6 r1 Н-3/Н-4: a long line grew the strip upwards over the bottom of the board (the last entries of
		#   IDA-01, the last line of a document) — the font steps down until the line fits its strip: the bottom row
		#   over a puzzle, two lines elsewhere
		_fit_sub(UiKit.BIG_TAP if low and not top else 84.0)
	# transition marks never sit under a corner button (director review r3: «Сторожка» under «Карта»)
	var avoid: Array = []
	for b in [_map_btn, _bag_btn, _nb_btn, _menu_btn, _hint_btn]:
		if b.visible:
			avoid.append(Rect2(b.global_position - pano.global_position, b.size))
	pano.avoid_rects = avoid
	if Game.route_to != _route_seen:
		_route_seen = Game.route_to
		pano.route_to = MapRoute.next_step(Game.data, Game.state.vp, Game.route_to, Game.state) if Game.route_to != "" else ""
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
	_tick_life(delta, talk)
	# goal plate (above the toasts; the toasts and the place caption move below it)
	_check_goals()
	if _goal_time > 0.0:
		_goal_time -= delta
		_goal_plate.modulate.a = clampf(_goal_time * 2.0, 0.0, 1.0)
		if _goal_time <= 0.0:
			_goal_plate.visible = false
	# a puzzle / the notebook covers the panorama: no plate and no toast over its title (QA M8) — they wait
	var covered := _view_blocked()
	if covered and _goal_plate.visible:
		_pending_plate = _goal_label.text     # shown again once the overlay closes
		_goal_plate.visible = false
		_goal_time = 0.0
	elif not covered and _pending_plate != "" and not _busy:
		show_goal_plate(_pending_plate)
		_pending_plate = ""
	_toast.visible = not covered
	# toasts — before the layout below (QA full-run r1 Н-3: a new two-line toast was laid out a frame late, over the
	# place caption)
	if covered and _toast_time <= 0.0:
		pass                                  # toasts wait until the overlay closes
	elif _toast_time > 0.0:
		_toast_time -= delta
		_toast.modulate.a = clampf(_toast_time * 2.0, 0.0, 1.0)
	elif not _toast_queue.is_empty():
		_toast.text = _toast_queue.pop_front()
		_toast_time = 2.2
	else:
		_toast.text = ""
	var below := _goal_plate.get_rect().end.y + 8.0 if _goal_plate.visible else 24.0
	_toast.offset_top = below
	_toast.offset_bottom = below + maxf(66.0, _toast.get_combined_minimum_size().y)
	# the place caption never sits under the goal plate or a toast (QA zone 3 r1 Н1: a two-line «Добавлено…» over
	# «Комната Юлиана»): it goes below whichever is shown
	var place_top := _place_top_base
	if _goal_plate.visible:
		place_top = maxf(place_top, below)
	if _toast.visible and _toast.text != "":
		place_top = maxf(place_top, below + maxf(66.0, _toast.get_combined_minimum_size().y) + 16.0)
	_place.offset_top = place_top
	_place.offset_bottom = place_top + 84.0
	_update_tutorial()


# ------------------------------------------------------------ tutorial (UI-TUT-01…04, 07)

## Steps by ID (EV-TUTORIAL.steps, v1.4: UI-TUT-01 swipe, -02 tap Martha / a thing, -11 the topic menu (shown in the
## talk itself), -03 notebook, -04 walk by a mark). Walking ends the tutorial once the first tap was learnt.
func _tut_steps() -> Array:
	return Game.data.event("EV-TUTORIAL").get("steps", [])


func _tutorial_event(ev: String) -> void:
	if Game.state == null or Game.state.tutorial.get("done", false):
		return
	var steps := _tut_steps()
	var step := int(Game.state.tutorial.get("step", 0))
	var sid: String = str(steps[step]) if step < steps.size() else ""
	if (sid == "UI-TUT-01" and ev == "swipe") or (sid == "UI-TUT-02" and ev == "hotspot"):
		Game.state.tutorial["step"] = step + 1
	elif ev == "exit" and step > steps.find("UI-TUT-02"):
		Game.state.tutorial["step"] = steps.size()      # walking also ends the notebook prompt


func _update_tutorial() -> void:
	var tut: Dictionary = Game.state.tutorial
	if tut.get("done", false):
		_set_tut("")
		return
	var step := int(tut.get("step", 0))
	var steps := _tut_steps()
	# steps that end by themselves: the topic menu was shown in a talk; the notebook was opened
	while step < steps.size() and ((steps[step] == "UI-TUT-11" and Game.state.has("tut.UI-TUT-11"))
			or (steps[step] == "UI-TUT-03" and Game.state.has("seen.notebook"))):
		step += 1
		tut["step"] = step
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
	_tut_panel.visible = text != "" and dialog == null     # the talk shows its own prompt (UI-TUT-11)


# ------------------------------------------------------------ v2.0: pick-ups, the knock

## A thing of the world (jar, mirror, poker): the card «Взять» / «Оставить» (designer 2.2); taken — into the bag,
## «Добавлено в сумку», gone from the panorama and the close-up (its layer is not drawn any more).
func pickup(it: String, over: Control = null) -> void:
	var rv := RewardView.new().setup([it], [], Game.t(Game.data.item_desc_key(it)), true)
	rv.done.connect(func() -> void:
		Interactions.take_item(Game.state, it)
		Game.autosave()
		if over and is_instance_valid(over) and over.has_method("refresh_layers"):
			over.call("refresh_layers")
		_refresh_layers()
		Game.state_changed.emit())
	_open(rv)


## Owner note 1: Clara knocks first — the door shivers, «[Тук-тук.]» (UI-KNOCK), a short wait — then the voice.
func knock(_src: String) -> void:
	Audio.play("door_knock")
	_toast_queue.append(Game.t("UI-KNOCK"))
	await get_tree().create_timer(0.8).timeout


func _refresh_layers() -> void:
	if pano:
		_set_figures(Game.state.vp)


# ------------------------------------------------------------ zone 2 (slice-02-spec 1.2, 2.5, 6.1)

## A child zone of a close-up (Tarn's desk, the spice shelf): its lines, what it gives, a nested puzzle or document.
func _on_child(cu: CloseupScreen, hs_id: String, cid: String) -> void:
	var res := Interactions.tap_child(Game.state, hs_id, cid)
	for g in res["given"]:
		_toast_given(g)
	say(res["lines"], hs_id + "." + cid)
	match res["kind"]:
		"puzzle":
			cu.close()
			_puzzle_arg = str(res.get("puzzle_arg", ""))
			open_puzzle(res["puzzle"])
		"document":
			_open(DocumentView.new().setup(res["doc"]))
		"pickup":
			pickup(str(res["item"]), cu)
		"snapshot":
			cu.open_snapshot(str(res["snap"]))
	Game.autosave()
	Game.state_changed.emit()


## The front door with the key (spec 1.2 п. 2–7): Martha's «Кабинет» if she is at the porch and it was not asked,
## DLG-ALLEY-006, the door, a fade → the hall facing the clock: DLG-HALL-001…005 → Martha leads to the corridor
## (steps) → DLG-HALL-006…008 → Martha goes to the kitchen under the dialogue → autosave. «Пропустить» gives the same.
func enter_house(res: Dictionary) -> void:
	_busy = true
	var ev := Zone2.entry_event(Game.data)
	var porch: Array = NpcLogic.end_beat(Game.state) + Array(res["lines"])
	if not porch.is_empty():
		await _play_scene(porch, false)
	Audio.play(str(ev.get("door_sound", "door_front")))
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, FADE)
	await tw.finished
	var at: Dictionary = ev.get("at", {"vp": "VP-HALL-1", "yaw": 0})
	Interactions.enter_viewpoint(Game.state, str(at["vp"]))
	NpcLogic.refresh(Game.state)
	_load_vp(str(at["vp"]))
	pano.look_at_angles(float(at.get("yaw", 0)), 0.0)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, FADE)
	await tw2.finished
	var skipped: bool = await _play_scene(Array(ev.get("lines", [])), true)
	var walk: Dictionary = ev.get("guided_walk", {})
	if not skipped and walk.has("to"):
		var tw3 := create_tween()
		tw3.tween_property(_fade, "color:a", 1.0, FADE)
		Audio.footsteps(Game.state.vp, str(walk["to"]))
		await tw3.finished
		Interactions.enter_viewpoint(Game.state, str(walk["to"]))
		_load_vp(str(walk["to"]))
		pano.look_at_angles(float(walk.get("yaw", 0)), 0.0)
		var tw4 := create_tween()
		tw4.tween_property(_fade, "color:a", 0.0, FADE)
		await tw4.finished
		await _play_scene(Array(ev.get("then_lines", [])), true)
	Zone2.grant_entry(Game.state)                 # Martha to the kitchen (under the dialogue), lines noted
	_load_vp(Game.state.vp)
	pano.look_at_angles(Game.state.yaw, 0.0)
	_busy = false
	Game.autosave()
	Game.state_changed.emit()


## Plays a scene; returns true when the player skipped it.
func _play_scene(lines: Array, can_skip: bool) -> bool:
	if lines.is_empty():
		return false
	interrupt_line()
	_sub_queue.clear()
	scene = ScenePlayer.new().setup(lines, can_skip)
	_open(scene)
	var skipped: bool = await scene.finished
	scene = null
	return skipped


## A door opened (П18 with the key, the terrace from inside): its line; П18 — Felix comes out (FELIX_OUT, the
## secretary's door sound), then Clara walks into the study (DLG-STUDY-001).
func _door_open(res: Dictionary) -> void:
	var did := str(res.get("dialog", ""))
	if did == "":
		say(res["lines"])
		if str(res.get("to", "")) != "":
			_move_to(str(res["to"]), [])
		Game.autosave()
		return
	_busy = true
	if not res["lines"].is_empty():
		await _play_scene(res["lines"], false)
	var dl := NpcLogic.dialog(Game.data, did)
	if dl.get("sound_before") != null:
		Audio.play(str(dl["sound_before"]))
	var intro := NpcLogic.open_dialog(Game.state, did)
	await _play_scene(intro, true)
	_busy = false
	var then: Dictionary = dl.get("then", {})
	var to := str(then.get("goto", res.get("to", "")))
	if to != "":
		_move_to(to, [])
	Game.autosave()


## «Конец зоны 2» with something left (spec 2.5): UI-END2-05, on easy / normal the list «Не осмотрено:» by rooms,
## «Продолжить» / «Остаться» (the player stays where they are). go_on — what «Продолжить» does instead of the end screen
## (the continuous game, brief 97 п. 2: through the door into zone 3).
func _confirm_end2(res: Dictionary, go_on: Callable = Callable()) -> void:
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END2-05"), UiKit.FONT_SUB, UiKit.INK))
	if not res["unseen_zones"].is_empty():
		var opt: Array = res.get("optional_zones", [])
		var zones: Array = res["unseen_zones"].map(func(z: String) -> String:
			return Game.t("end.zone." + z) + (" " + Game.t("end2.optional") if opt.has(z) else ""))
		v.add_child(UiKit.label(Game.t("UI-END2-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END2-08"), 260)
	stay.pressed.connect(ov.close)
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END2-07"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		if go_on.is_valid():
			go_on.call()
		else:
			finish_zone2())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


func finish_zone2() -> void:
	_busy = true
	Zone2.finish_zone(Game.state)
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone2_finished.emit()


# ------------------------------------------------------------ zone 3: the end (slice-03-spec 2.2 п. 13)

## Martha's «Дальше» after «Ужин на столе» (EV-ZONE3-END): bonuses left → the confirm card (UI-END3-05…08, on easy /
## normal «Не осмотрено:» by rooms); «Остаться» takes the end back.
func _end_zone3() -> void:
	var u := Zone3.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone3()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END3-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["rooms"].is_empty():
		var zones: Array = u["rooms"].map(func(z: String) -> String: return Game.t("end.zone." + z))
		v.add_child(UiKit.label(Game.t("UI-END3-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END3-08"), 260)
	stay.pressed.connect(func() -> void:
		Zone3.cancel_end(Game.state)
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END3-07"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone3())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


func finish_zone3() -> void:
	_busy = true
	Zone3.finish_zone(Game.state)
	if Zone4.available(Game.data):
		await enter_zone4()          # decision 55: the continuous game — no «Конец зоны 3» screen, supper begins
		return
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone3_finished.emit()


# ------------------------------------------------------------ zone 4: the entry and the end (slice-04-spec 2.1, 2.2)

## Martha's «Дальше» after «Ужин на столе» (or a save from the «Конец зоны 3» screen): the supper scene over its frame,
## the clock strikes eight (DLG-EVE-010), Clara in the dining room; П08, the doctor downstairs, G-13; autosave.
func enter_zone4() -> void:
	_busy = true
	var en := Zone4.enter(Game.state)
	Game.autosave()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	if not Array(en["scene"]).is_empty():
		interrupt_line()
		_sub_queue.clear()
		scene = ScenePlayer.new().setup_frames([{"frame": en["frame"], "lines": en["scene"]}], true)
		_open(scene)
		# the fade (above the overlays) opens onto the still frame — it stayed black over the whole scene (QA zone 5 r1)
		create_tween().tween_property(_fade, "color:a", 0.0, 0.6)
		await scene.finished
		_fade.color.a = 1.0                  # straight to the new place: the old one does not flash between
		scene = null
	_busy = false
	if str(en.get("sound", "")) != "":
		Audio.play(str(en["sound"]))
	_check_goals()
	_move_to(str(en["to"]), en["lines"])
	Zone4.supper_seen(Game.state)        # seen to its end: a later save no longer replays it (QA zone 4 r1 С6)
	Game.autosave()
	Game.state_changed.emit()


## Martha's «Дальше» after «Пора спать» (EV-NIGHT1): a branch of a fork left → the confirm card (UI-END4-05…08,
## on easy / normal «Не осмотрено:» by rooms); «Остаться» takes the end back.
func _end_zone4() -> void:
	var u := Zone4.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone4()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END4-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["rooms"].is_empty():
		var zones: Array = u["rooms"].map(func(z: String) -> String: return Game.t("end.zone." + z))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END4-08"), 260)
	stay.pressed.connect(func() -> void:
		Zone4.cancel_end(Game.state)
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END4-07"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone4())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


## Night 1 (two still frames, the light under the billiard door goes out), then «Конец зоны 4».
func finish_zone4() -> void:
	_busy = true
	var frames := Zone4.night_frames(Game.data)
	if not frames.is_empty():
		interrupt_line()
		_sub_queue.clear()
		scene = ScenePlayer.new().setup_frames(frames, true)
		_open(scene)
		await scene.finished
		scene = null
	Game.state.solve(Zone4.NIGHT)
	Zone4.finish_zone(Game.state)
	if Zone5.available(Game.data):
		await enter_zone5()          # decision 55: the continuous game — no «Конец зоны 4» screen, the morning begins
		return
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone4_finished.emit()


# ------------------------------------------------------------ zone 5: the entry, Ida, the end (slice-05-spec 2.1, 2.2)

## After Night 1 (or a save from the «Конец зоны 4» screen): the morning frame (DLG-MORN-001), the kitchen — Martha at
## the stove, the clock strikes nine, her lines; G-16, G-17; autosave.
func enter_zone5() -> void:
	_busy = true
	var en := Zone5.enter(Game.state)
	Game.autosave()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	if not Array(en["scene"]).is_empty():
		interrupt_line()
		_sub_queue.clear()
		scene = ScenePlayer.new().setup_frames([{"frame": en["frame"], "lines": en["scene"]}], true)
		_open(scene)
		# the fade (above the overlays) opens onto the still frame — it stayed black over the whole scene (QA zone 5 r1)
		create_tween().tween_property(_fade, "color:a", 0.0, 0.6)
		await scene.finished
		_fade.color.a = 1.0                  # straight to the new place: the old one does not flash between
		scene = null
	_busy = false
	if str(en.get("sound", "")) != "":
		Audio.play(str(en["sound"]))
	_check_goals()
	_move_to(str(en["to"]), en["lines"])
	Zone5.morning_seen(Game.state)
	Game.autosave()
	Game.state_changed.emit()


## Out of the chapel after CHAP-03: Ida by the gap in the hedge with asters (a scene without choices over the centre
## of the maze), then Q-IDA-BROOCH, G-18.
func _ida_scene() -> void:
	var c := Zone5.ida_cfg(Game.data)
	_busy = true
	Game.state.set_flag("seen.z5_ida_here")          # her figure by the gap in the hedge (people_sprites ida_maze)
	NpcLogic.refresh(Game.state)
	_set_targets(Game.state.vp)
	for p in NpcLogic.props(Game.state, Game.state.vp):
		if str(p["npc"]) == "IDA":
			pano.look_at_angles(float(p["sprite"]["yaw"]), 0.0)
	await _play_scene(Array(c.get("lines", [])), true)
	_busy = false
	for g in Zone5.ida_done(Game.state):
		_toast_given(g)
	NpcLogic.refresh(Game.state)
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	_check_goals()


## Martha's «Дальше» at noon (EV-LUNCH): a bonus left → the confirm card (UI-END5-05…07, on easy / normal by rooms);
## «Остаться» takes the end back.
func _end_zone5() -> void:
	var u := Zone5.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone5()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END5-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["rooms"].is_empty():
		var zones: Array = u["rooms"].map(func(z: String) -> String: return Game.t("end.zone." + z))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END5-07"), 260)
	stay.pressed.connect(func() -> void:
		Zone5.cancel_end(Game.state)
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END5-06"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone5())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


## The lunch frame (the hall clock strikes twelve, DLG-LUNCH-002/003), then «Конец зоны 5».
func finish_zone5() -> void:
	_busy = true
	var frames := Zone5.lunch_frames(Game.data)
	if not frames.is_empty():
		interrupt_line()
		_sub_queue.clear()
		scene = ScenePlayer.new().setup_frames(frames, true)
		_open(scene)
		await scene.finished
		scene = null
	Zone5.finish_zone(Game.state)
	if Zone6.available(Game.data):
		await enter_zone6()          # decision 55: the continuous game — no «Конец зоны 5» screen, the afternoon begins
		return
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone5_finished.emit()


# ------------------------------------------------------------ zone 6: the entry, the confession, the end (slice-06-spec 2)

## After the lunch (or a save from the «Конец зоны 5» screen): the hall at one o'clock, Martha by the stairs with her
## bucket and keys — her talk without choices (AFTN) opens by itself; G-20; autosave.
func enter_zone6() -> void:
	_busy = true
	var en := Zone6.enter(Game.state)
	Game.autosave()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	_busy = false
	_check_goals()
	await _move_to(str(en["to"]), [])
	Game.autosave()
	Game.state_changed.emit()
	open_dialog(str(en["dialog"]), str(en["npc"]))


## Into the library after the board: Ida at her desk; the scene without choices in the frame of a talk
## (DLG-IDAC-001…025, 021 only after the photo), then the punched card, the crank, Clara's thought and the end.
func _conf_scene() -> void:
	_busy = true
	for p in NpcLogic.props(Game.state, Game.state.vp):
		if str(p["npc"]) == "IDA":
			pano.look_at_angles(float(p["sprite"]["yaw"]), 0.0)
	await _play_scene(Zone6.conf_lines(Game.state), true)
	_busy = false
	for g in Zone6.conf_done(Game.state):
		_toast_given(g)
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	_check_goals()
	await finish_zone6()


## Clara's thought (DLG-END6-001), then «Конец зоны 6».
func finish_zone6() -> void:
	_busy = true
	var lines: Array = Zone6.end_cfg(Game.data).get("lines", [])
	if not lines.is_empty():
		await _play_scene(lines, true)
	Zone6.finish_zone(Game.state)
	if Zone7.available(Game.data):
		await enter_zone7()          # decision 55: the continuous game — no «Конец зоны 6» screen, Ida takes the tray
		return
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone6_finished.emit()


# ------------------------------------------------------------ zone 7: the entry, the fragment, the supper (slice-07-spec 2)

## Right after the confession (or a save from the «Конец зоны 6» screen): in the library Ida takes the tray to the
## workshop and names Felix in the study (DLG-Z7-001…003, a scene without choices); under the fade her figure is gone;
## G-24; autosave.
func enter_zone7() -> void:
	_busy = true
	var en := Zone7.enter(Game.state)
	Game.autosave()
	if Game.state.vp != str(en["to"]):
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.6)
		await tw.finished
		_busy = false
		await _move_to(str(en["to"]), [])
		_busy = true
	if not Array(en["lines"]).is_empty():
		await _play_scene(Array(en["lines"]), true)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 1.0, 0.4)       # Ida leaves under the fade (spec 2.1 п. 1)
	await tw2.finished
	NpcLogic.refresh(Game.state)
	_load_vp(Game.state.vp)
	var tw3 := create_tween()
	tw3.tween_property(_fade, "color:a", 0.0, 0.4)
	await tw3.finished
	_busy = false
	Zone7.entry_seen(Game.state)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## Into Ida's room after ARCH-03: Clara shows the patent; Ida asks to keep the sheet overnight (DLG-FRAGI-001…010);
## the fragment leaves the bag, its copy stays in «Снимки»; the layer frag_on_ida_desk.
func _frag_scene() -> void:
	_busy = true
	for p in NpcLogic.props(Game.state, Game.state.vp):
		if str(p["npc"]) == "IDA":
			pano.look_at_angles(float(p["sprite"]["yaw"]), 0.0)
	await _play_scene(Zone7.frag_lines(Game.state), true)
	_busy = false
	for g in Zone7.frag_done(Game.state):
		_toast_given(g)
	_load_vp(Game.state.vp)
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	_check_goals()


## Martha's «Дальше» in the gallery (EV-SUPPER2): a bonus left → the confirm card (UI-END7-05…07, on easy / normal by
## rooms); «Остаться» takes the call back (she rings again on the next way into the gallery).
func _end_zone7() -> void:
	var u := Zone7.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone7()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END7-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["rooms"].is_empty():
		var zones: Array = u["rooms"].map(func(z: String) -> String: return Game.t("end.zone." + z))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END7-07"), 260)
	stay.pressed.connect(func() -> void:
		Zone7.cancel_end(Game.state)
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END7-06"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone7())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


## «Конец зоны 7» — or, with zone 8 in the data (decision 55), straight into the supper of day 2.
func finish_zone7() -> void:
	_busy = true
	Zone7.finish_zone(Game.state)
	if Zone8.available(Game.data):
		await enter_zone8()
		return
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone7_finished.emit()


# ------------------------------------------------------------ zone 8: the entry and the nursery door (slice-08-spec 2.1, 7.3)

## After Martha's bell of zone 7 (or a save from the «Конец зоны 7» screen): the supper of day 2 over its frame
## (DLG-SUPPER3-*), then the dining room, the hall clock strikes eight (DLG-Z8-001/002), G-29 / G-30; autosave.
func enter_zone8() -> void:
	_busy = true
	var en := Zone8.enter(Game.state)
	Game.autosave()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	if not Array(en["scene"]).is_empty():
		interrupt_line()
		_sub_queue.clear()
		scene = ScenePlayer.new().setup_frames([{"frame": en["frame"], "lines": en["scene"]}], true)
		_open(scene)
		create_tween().tween_property(_fade, "color:a", 0.0, 0.6)
		await scene.finished
		_fade.color.a = 1.0
		scene = null
	_busy = false
	if str(en.get("sound", "")) != "":
		Audio.play(str(en["sound"]))
	Zone8.entry_seen(Game.state)
	_check_goals()
	await _move_to(str(en["to"]), en["lines"])
	Game.autosave()
	Game.state_changed.emit()


## The nursery door in zone 8: the key turns (П28, it stays in the lock); the end when SEC-03 and Ф-IV-1 are closed,
## else Clara's thought on what is left.
func _nursery(nd: Dictionary) -> void:
	for g in nd["given"]:
		_toast_given(g)
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	if nd["end"]:
		_end_zone8()
		return
	say(nd["lines"], "HS-GAL-NURSDOOR")


## A bonus left (the safe when ARCH-04 was solved in zone 7) → the confirm card (UI-END8-05…07); «Остаться» — the
## door stays unlocked, the next tap asks again.
func _end_zone8() -> void:
	var u := Zone8.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone8()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END8-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["names"].is_empty():
		var zones: Array = u["names"].map(func(k: String) -> String: return Game.t(k))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END8-07"), 260)
	stay.pressed.connect(func() -> void:
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END8-06"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone8())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


## In the nursery it is dark, the clock strikes ten (DLG-END8-001…003) → «Конец зоны 8».
func finish_zone8() -> void:
	_busy = true
	var cfg := Zone8.end_cfg(Game.data)
	if str(cfg.get("sound", "")) != "":
		Audio.play(str(cfg["sound"]))
	var lines: Array = cfg.get("lines", [])
	if not lines.is_empty():
		await _play_scene(lines, true)
	Zone8.finish_zone(Game.state)
	if Zone9.available(Game.data):
		await enter_zone9()          # decision 55: no «Конец зоны 8» screen — the gallery, ten o'clock
		return
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Game.state.slice_ended = true
	Game.autosave()
	zone8_finished.emit()


# ------------------------------------------------------------ zone 9: the lantern, the nursery, the confession, «Ночь 2»

## After the nursery door of zone 8 (or a save from the «Конец зоны 8» screen): the gallery, ten o'clock, a strip of
## light under Ida's door (DLG-Z9-001), G-35; autosave (slice-09-spec 2.1).
func enter_zone9() -> void:
	_busy = true
	var en := Zone9.enter(Game.state)
	for g in en["given"]:
		_toast_given(g)
	Game.autosave()
	Zone9.entry_seen(Game.state)
	_busy = false
	if Game.state.vp != str(en["to"]):
		await _move_to(str(en["to"]), en["lines"])
	else:
		_load_vp(Game.state.vp)
		_set_targets(Game.state.vp)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 0.0, 0.6)
		await tw.finished
		say(en["lines"])
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## Ida's door before the lantern: she comes out on the threshold (DLG-IDA9-001…004), gives the lantern and goes back.
func _lantern_scene() -> void:
	_busy = true
	var lines := Zone9.lantern_start(Game.state)
	_load_vp(Game.state.vp)
	await _play_scene(lines, true)
	_busy = false
	for g in Zone9.lantern_done(Game.state):
		_toast_given(g)
	_load_vp(Game.state.vp)
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	_check_goals()


## The nursery door in zone 9: «Без света туда не пойду» — or the lantern on its hook and Clara walks in.
func _nursery9(nd: Dictionary) -> void:
	for g in nd["given"]:
		_toast_given(g)
	if str(nd["to"]) != "":
		_set_targets(Game.state.vp)
		Game.autosave()
		_move_to(str(nd["to"]), nd["lines"])
		return
	say(nd["lines"], "HS-GAL-NURSDOOR")


## Right after the secretaire: Clara's line on the hidden drawer, then Veronica at her door (DLG-VERCONF-001…012,
## no choices); CL-VER-SALE; Clara's bridge to the grid (DLG-BOUD-040); autosave.
func _conf9_scene(before: Array) -> void:
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	_busy = true
	var lines := before + Zone9.conf_start(Game.state)
	_load_vp(Game.state.vp)
	await _play_scene(lines, true)
	_busy = false
	var cd := Zone9.conf_done(Game.state)
	for g in cd["given"]:
		_toast_given(g)
	_load_vp(Game.state.vp)
	_set_targets(Game.state.vp)
	say(cd["lines"])
	Game.autosave()
	Game.state_changed.emit()
	_check_goals()


## Martha's «Дальше» in the hall (EV-NIGHT2): the ballerina's box left → the confirm card (UI-END9-05…07);
## «Остаться» takes her «Дальше» back (she asks again in the hall).
func _end_zone9() -> void:
	var u := Zone9.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone9()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END9-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["names"].is_empty():
		var zones: Array = u["names"].map(func(k: String) -> String: return Game.t(k))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END9-07"), 260)
	stay.pressed.connect(func() -> void:
		Zone9.cancel_end(Game.state)
		_load_vp(Game.state.vp)
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END9-06"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone9())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


## «Ночь 2» (spec 7.2): Clara falls asleep (a black frame and her line), the gallery, Ida's desk without the sheet —
## still frames; the fragment is gone from the bag (its copy stays) → «Конец зоны 9».
func finish_zone9() -> void:
	_busy = true
	var nf := Zone9.night_frames(Game.data)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	if not Array(nf["spoken"]).is_empty():
		interrupt_line()
		_sub_queue.clear()
		scene = ScenePlayer.new().setup_frames(nf["spoken"], true)
		_open(scene)
		await scene.finished
		scene = null
	for f in nf["still"]:
		await _still_frame(str(f.get("frame", "")), float(f.get("hold_s", 2.5)))
	Zone9.finish_zone(Game.state)
	Game.state.slice_ended = true
	Game.autosave()
	zone9_finished.emit()


## A frame without words held for `hold` seconds (a tap goes on at once).
func _still_frame(frame: String, hold: float) -> void:
	var ov := Overlay.new()
	var plate := ColorRect.new()
	plate.color = Color.BLACK
	UiKit.full_rect(plate)
	ov.add_child(plate)
	var pic := TextureRect.new()
	UiKit.full_rect(pic)
	pic.texture = Game.data.texture("cu", frame)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.set_meta("frame", frame)
	ov.add_child(pic)
	_open(ov)
	still_frame = frame
	Game.set_meta("stills_log", Array(Game.get_meta("stills_log", [])) + [frame])   # smoke_zone9: the screen is gone by the end
	await get_tree().create_timer(hold).timeout
	still_frame = ""
	ov.close()


var still_frame := ""                  # the still frame of «Ночь 2» on screen now


# ------------------------------------------------------------ zone 10: the morning, the boiler door, lunch, the end

## After «Конец зоны 9» («Дальше») or a save from it: the kitchen, nine o'clock, Martha with the laundry — the morning
## scene without choices, the cellar key, G-42; autosave (slice-10-spec 2.1).
func enter_zone10() -> void:
	_busy = true
	var en := Zone10.enter(Game.state)
	for g in en["given"]:
		_toast_given(g)
	Game.autosave()
	Zone10.entry_seen(Game.state)
	_busy = false
	if Game.state.vp != str(en["to"]):
		await _move_to(str(en["to"]), [])
	else:
		_load_vp(Game.state.vp)
		_set_targets(Game.state.vp)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 0.0, 0.6)
		await tw.finished
	if not Array(en["lines"]).is_empty():
		await _play_scene(en["lines"], true)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## The boiler door (A3–A4): shut before CEL-04; then the valve key goes on the stem (CEL-05, П31) → the boiler room.
func _boiler_door() -> void:
	var bd := Zone10.boiler_door(Game.state)
	for g in bd["given"]:
		_toast_given(g)
	var lines: Array = Array(bd["lines"]).filter(func(x: Variant) -> bool: return str(x) != "")
	if str(bd["to"]) == "":
		say(lines, "HS-CEL-DOOR")
		return
	lines.append_array(_lunch10())
	_set_targets(Game.state.vp)
	Game.autosave()
	Game.state_changed.emit()
	_move_to(str(bd["to"]), lines)


## The open passage before lunch's end: the close-up by the lantern and Clara's thought (no way on until zone 11).
func _threshold10(hs: String, th: Dictionary) -> void:
	Game.state.set_flag("seen.hs." + hs)
	var pic := str(th.get("picture", ""))
	if pic != "":
		_open(CloseupScreen.new().setup(pic, "", hs))
	var ln := str(th.get("line", ""))
	if ln != "":
		say([ln], hs)


## Lunch (7.3): BOIL-01, CEL-02 and a passage open → the clock strikes one, Martha's bell, G-46. Lines to say.
func _lunch10() -> Array:
	var a := Zone10.after_solved(Game.state)
	if a.is_empty():
		return []
	for g in a.get("given", []):
		_toast_given(g)
	if str(a.get("sound", "")) != "":
		Audio.play(str(a["sound"]))
	_set_targets(Game.state.vp)
	_check_goals()
	return [str(a["line"])] if str(a.get("line", "")) != "" else []


## Martha's «Садитесь» (END10): Clara's thought, then — a bonus or the other branch left — the confirm card
## (UI-END10-05…07; «Остаться» takes the «Садитесь» back) → «Конец зоны 10».
func _end_zone10() -> void:
	var then := Zone10.end_lines(Game.data)
	if not then.is_empty():
		await _play_scene(then, true)
	var u := Zone10.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone10()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END10-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["names"].is_empty():
		var zones: Array = u["names"].map(func(k: String) -> String: return Game.t(k))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(zones), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END10-07"), 260)
	stay.pressed.connect(func() -> void:
		Zone10.cancel_end(Game.state)
		_load_vp(Game.state.vp)
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END10-06"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone10())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


func finish_zone10() -> void:
	_busy = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Zone10.finish_zone(Game.state)
	Game.state.slice_ended = true
	Game.autosave()
	zone10_finished.emit()


# ------------------------------------------------------------ zone 11: the passages, П34, the call, the end

## After «Конец зоны 10» («Дальше») or a save from it: the kitchen, Ida gives the lantern back (filled up), Clara's
## «Теперь — вниз», G-47; autosave (slice-11-spec 2.1).
func enter_zone11() -> void:
	_busy = true
	var en := Zone11.enter(Game.state)
	Game.autosave()
	_busy = false
	if Game.state.vp != str(en["to"]):
		await _move_to(str(en["to"]), [])
	else:
		_load_vp(Game.state.vp)
		_set_targets(Game.state.vp)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 0.0, 0.6)
		await tw.finished
	# spec v0.4 2.1: no frame of Ida — her voice over the kitchen, then the usual «added to the bag» for the lantern
	var lines: Array = en["lines"]
	if not lines.is_empty():
		await _play_scene(lines.slice(0, 1), true)
	for g in en["given"]:
		_toast_given(g)
	if lines.size() > 1:
		await _play_scene(lines.slice(1), true)
	Zone11.entry_seen(Game.state)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## A tap that zone 11 handles itself: true — handled.
func _tap_zone11(hs: String) -> bool:
	if not Zone11.in_zone(Game.state) or Game.state.has("ev." + Zone11.END):
		return false
	var handled := _tap_zone11_inner(hs)
	if handled:
		_autosnaps11(hs)
	return handled


## The snapshots a handled tap would have taken (the tape, the place cards, the timetable by the phone): the notebook
## keeps the source even when zone 11 speaks instead of the old close-up.
func _autosnaps11(hs: String) -> void:
	var h := Game.data.hotspot(hs)
	for rule in [h.get("action", {}).get("autosnap"), h.get("on_first", {}).get("autosnap")]:
		var snap: Variant = GameState.level_rule(rule, Game.state.difficulty)
		if typeof(snap) == TYPE_STRING and Game.state.give(str(snap)) != "":
			_toast_given(snap)


func _tap_zone11_inner(hs: String) -> bool:
	if hs == str(Zone11.p34_cfg(Game.data).get("hotspot", "HS-PASS-P34")) and not Zone11.p34_open(Game.state):
		_p34_closeup(hs)
		return true
	if hs == "HS-PASS-MAZE":
		if Zone11.end_ready(Game.state):
			_end_zone11()                       # «Остаться» on the card: the way to the landing again → the end
			return true
		var ln := Zone11.maze_block(Game.state)
		if ln != "":
			Game.state.set_flag("seen.hs." + hs)
			say([ln], hs)                       # 6.9: without the periscope / without a route — Clara's line
			return true
		return false
	if hs == str(Zone11.call_cfg(Game.data).get("at", "HS-HALL-PHONE")):
		var ph := Zone11.phone(Game.state)
		if ph.has("call"):
			_hald_call(ph)
			return true
		if str(ph.get("line", "")) != "":
			say([str(ph["line"])], hs)
			return true
		return false
	var b := Zone11.before(Game.state, hs)
	if b.is_empty():
		return false
	Game.state.set_flag("seen.hs." + hs)
	if str(b.get("puzzle", "")) == "":
		say([str(b["line"])], hs)            # 3.2: before the card — Clara's thought, no screen
		return true
	var ln2 := str(b.get("line", ""))
	if ln2 != "":
		Game.state.note_line(ln2)             # DLG-DIN11-002 opens the supper topics (7.1)
		say([ln2], hs)
	NpcLogic.refresh(Game.state)
	open_puzzle(str(b["puzzle"]))
	return true


## П34 from inside (7.2): the steps (DLG-PASS-050), «Отодвинуть щеколду» → the door, Julian's scene once.
func _p34_closeup(hs: String) -> void:
	Game.state.set_flag("seen.hs." + hs)
	var cu := CloseupScreen.new().setup("cu_bil_p34", "", hs)
	var b := UiKit.button("› " + Game.t("pz.p34.latch"), 420, true)
	b.anchor_left = 1.0; b.anchor_right = 1.0; b.anchor_top = 1.0; b.anchor_bottom = 1.0
	b.offset_left = -460; b.offset_right = -24; b.offset_top = -24 - UiKit.BIG_TAP; b.offset_bottom = -24
	b.pressed.connect(func() -> void:
		cu.close()
		open_p34())
	cu.add_child(b)
	_open(cu)
	say(["DLG-PASS-050"], hs)


func open_p34() -> void:
	var r := Zone11.open_p34(Game.state)
	for g in r["given"]:
		_toast_given(g)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()
	if Array(r["scene"]).is_empty():
		_move_to(str(r["to"]), r["lines"])     # the short way into the house: Clara goes up the steps
		return
	await _move_to(str(r["to"]), [])
	await _play_scene(Array(r["lines"]) + Array(r["scene"]), true)
	_set_targets(Game.state.vp)
	Game.autosave()


## The call to Hald (6.8): the lines in order, a pause into black after «Ждите у аппарата», the rest; EV-HALD-CALL,
## G-49, the fact; autosave.
func _hald_call(ph: Dictionary) -> void:
	_busy = true
	var lines: Array = ph["call"]
	var cut := lines.find(str(ph.get("fade_after", "")))
	var first: Array = lines.slice(0, cut + 1) if cut >= 0 else lines
	var rest: Array = lines.slice(cut + 1) if cut >= 0 else []
	await _play_scene(first, true)
	if not rest.is_empty():
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.5)
		await tw.finished
		Game.set_meta("fades_log", Array(Game.get_meta("fades_log", [])) + [str(ph.get("fade_after", ""))])
		await get_tree().create_timer(1.2).timeout
		var tw2 := create_tween()
		tw2.tween_property(_fade, "color:a", 0.0, 0.5)
		await tw2.finished
		await _play_scene(rest, true)
	var given := Zone11.call_done(Game.state)
	for g in given:
		_toast_given(g)
	_busy = false
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## The end (7.3): Clara walks up from the maze into the tower's lower landing — zone 12's own panorama VP-TOW-LANDING
## (decision 92: one landing; slice_11 end.vp), DLG-Z11-END; PASS-01 not found — the card UI-END11-05…07
## («Остаться» keeps Clara on the landing: the zone ends on the next way there) → «Конец зоны 11».
func _end_zone11() -> void:
	var cfg := Zone11.end_cfg(Game.data)
	var vp := str(cfg.get("vp", ""))
	var cu: CloseupScreen = null
	if vp != "" and not Game.data.viewpoint(vp).is_empty():
		for c in _overlays.get_children():                # the maze's close-up (PASS-05 opened from it) stays below
			if c is CloseupScreen and not c.is_queued_for_deletion():
				c.close()
		if Game.state.vp != vp:
			for i in 600:                                 # PASS-05's lines may still be on screen
				if not _busy:
					break
				await get_tree().process_frame
			await _move_to(vp, [])
	elif cfg.has("closeup"):
		cu = CloseupScreen.new().setup(str(cfg["closeup"]), "", "")
		_open(cu)
	var then := Zone11.end_lines(Game.data)
	if not then.is_empty():
		await _play_scene(then, true)
	if cu != null and is_instance_valid(cu):
		cu.close()
	_end_card11()


## «Остаться» on the landing (decision 92): any touch there but the way back down is the way on — the card again.
func _landing_end11(p: Dictionary) -> bool:
	var vp := str(Zone11.end_cfg(Game.data).get("vp", ""))
	if vp == "" or Game.state.vp != vp or not Zone11.end_ready(Game.state):
		return false
	if p["type"] == "exit" and str(_exits[p["index"]].get("to", "")) == "VP-PASS-2":
		return false
	_end_card11()
	return true


func _end_card11() -> void:
	var u := Zone11.end_unsolved(Game.state)
	if u["all_done"]:
		finish_zone11()
		return
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.2
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t("UI-END11-05"), UiKit.FONT_SUB, UiKit.INK))
	if not u["names"].is_empty():
		var names: Array = u["names"].map(func(k: String) -> String: return Game.t(k))
		v.add_child(UiKit.label(Game.t("UI-END4-06") + " " + ", ".join(names), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t("UI-END11-07"), 260)
	stay.pressed.connect(func() -> void:
		Game.autosave()
		ov.close())
	row.add_child(stay)
	var go := UiKit.button(Game.t("UI-END11-06"), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone11())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


func finish_zone11() -> void:
	_busy = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Zone11.finish_zone(Game.state)
	Game.state.slice_ended = true
	Game.autosave()
	zone11_finished.emit()


# ------------------------------------------------------------ zone 12: the tower — Tarn, the mechanism, П39

## After «Конец зоны 11» («Дальше») or a save from it: the tower's lower landing, DLG-Z12-001, G-50; autosave
## (slice-12-spec 2.1).
func enter_zone12() -> void:
	_busy = true
	var en := Zone12.enter(Game.state)
	Game.autosave()
	_busy = false
	if Game.state.vp != str(en["to"]):
		await _move_to(str(en["to"]), [])
	else:
		_load_vp(Game.state.vp)
		_set_targets(Game.state.vp)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 0.0, 0.6)
		await tw.finished
	var lines: Array = en["lines"]
	if not lines.is_empty():
		await _play_scene(lines, true)
	for g in en["given"]:
		_toast_given(g)
	Zone12.entry_seen(Game.state)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## The scene with Tarn (6.2, texts 2.2): a talk without choices; the signet at 012, CL-BELL-HOUR at 014, CL-TARN-ASK
## at 017; at the end EV-TARN-FOUND (G-51), autosave.
func _tarn_scene() -> void:
	_busy = true
	for part in Zone12.tarn_parts(Game.state):
		await _play_scene(Array(part["lines"]), true)
		for g in Zone12.tarn_give(Game.state, Array(part["gives"])):
			_toast_given(g)
	for g in Zone12.tarn_done(Game.state):
		_toast_given(g)
	_busy = false
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## A tap that zone 12 handles itself: true — handled.
func _tap_zone12(hs: String) -> bool:
	if not Zone12.in_zone(Game.state) or Game.state.has("ev." + Zone12.END):
		return false
	var p39 := Zone12.p39(Game.state, hs)
	if not p39.is_empty():
		Game.state.set_flag("seen.hs." + hs)
		if p39.has("confirm"):
			_p39_window(p39)
		else:
			say([str(p39["line"])], hs)          # before the bells: the grate is shut (DLG-MECH-060)
		return true
	var ln := Zone12.blocked_line(Game.state, hs)
	if ln == "":
		return false
	Game.state.set_flag("seen.hs." + hs)
	say([ln], hs)                                 # 3.2: before the card — Clara's thought, no screen
	return true


## The bells (7.3): sfx.z12.bells, DLG-Z12-010 (the solved line) was said; the grate goes up, DLG-Z12-011, GT-P39.
func _bells12() -> void:
	var b := Zone12.bells(Game.state)
	if str(b["sfx"]) != "":
		Audio.play(str(b["sfx"]))
	for g in b["given"]:
		_toast_given(g)
	if not Array(b["lines"]).is_empty():
		await _play_scene(Array(b["lines"]), true)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## «Всё ли собрано?» (UI-P39-CHECK, bible 5.7): the not yet found optional things; «Подняться» → «Конец зоны 12»,
## «Ещё не сейчас» → DLG-Z12-OPEN-A, Clara free, П39 stays open.
func _p39_window(p39: Dictionary) -> void:
	var cf: Dictionary = p39.get("confirm", {})
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.6))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.paper_box())
	card.anchor_left = 0.2; card.anchor_right = 0.8; card.anchor_top = 0.15
	ov.add_child(card)
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(UiKit.label(Game.t(str(cf.get("title", "UI-P39-CHECK-01"))), UiKit.FONT_SUB, UiKit.INK))
	v.add_child(UiKit.label(Game.t(str(cf.get("text", "UI-P39-CHECK-02"))), UiKit.FONT_UI, UiKit.INK))
	var missing: Array = p39.get("missing", [])
	if missing.is_empty():
		v.add_child(UiKit.label(Game.t(str(cf.get("empty", "UI-P39-CHECK-04"))), UiKit.FONT_UI, UiKit.WALNUT))
	else:
		v.add_child(UiKit.label(Game.t(str(cf.get("list", "UI-P39-CHECK-03"))), UiKit.FONT_UI, UiKit.WALNUT))
		if Game.state.difficulty != "hard":
			var names: Array = missing.map(func(k: String) -> String: return Game.t(k))
			v.add_child(UiKit.label(", ".join(names), UiKit.FONT_UI, UiKit.WALNUT))
		else:
			v.add_child(UiKit.label(str(missing.size()), UiKit.FONT_UI, UiKit.WALNUT))
	var row := HBoxContainer.new()
	var stay := UiKit.button(Game.t(str(cf.get("stay", "UI-P39-CHECK-06"))), 300)
	stay.pressed.connect(func() -> void:
		ov.close()
		Game.autosave()
		var sl := str(p39.get("stay", ""))
		if sl != "":
			say([sl]))
	row.add_child(stay)
	var go := UiKit.button(Game.t(str(cf.get("go", "UI-P39-CHECK-05"))), 300, true)
	go.pressed.connect(func() -> void:
		ov.close()
		finish_zone12())
	row.add_child(go)
	v.add_child(row)
	_open(ov)


func finish_zone12() -> void:
	_busy = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	Zone12.finish_zone(Game.state)
	Game.state.slice_ended = true
	Game.autosave()
	zone12_finished.emit()


# ------------------------------------------------------------ zone 13: the observatory, the accusation (the finale)

## After «Конец зоны 12» («Дальше») or a save from it: up through П39 into the observatory, DLG-Z13-001, G-53;
## autosave (slice-13-spec 2.1). A save after the globe and before the accusation opens the accusation again.
func enter_zone13() -> void:
	_busy = true
	var en := Zone13.enter(Game.state)
	Game.autosave()
	_busy = false
	if Game.state.vp != str(en["to"]):
		await _move_to(str(en["to"]), [])
	else:
		_load_vp(Game.state.vp)
		_set_targets(Game.state.vp)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 0.0, 0.6)
		await tw.finished
	var lines: Array = en["lines"]
	if not lines.is_empty():
		await _play_scene(lines, true)
	for g in en["given"]:
		_toast_given(g)
	Zone13.entry_seen(Game.state)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()


## A save in zone 13 opened: Felix's scene not played yet after the globe — play it; the accusation waits — open it;
## the run done but not the night — the night.
func resume_zone13() -> void:
	if not Zone13.in_zone(Game.state) or Game.state.has("ev." + Zone13.END):
		return
	if Zone13.felix_ready(Game.state, Zone13.OBS05):
		await _felix13()
	elif Zone13.runs_ready(Game.state, Zone13.CASE05) or Zone13.night_ready(Game.state):
		await _runs13()
	elif Zone13.case_open(Game.state):
		open_puzzle(Zone13.CASE05)     # the autosave before the accusation (spec 12): the page opens again


## A tap that zone 13 handles itself: true — handled.
func _tap_zone13(hs: String) -> bool:
	if not Zone13.in_zone(Game.state) or Game.state.has("ev." + Zone13.END):
		return false
	var ln := Zone13.blocked_line(Game.state, hs)
	if ln == "":
		return false
	Game.state.set_flag("seen.hs." + hs)
	say([ln], hs)                                 # 3.2: before the previous puzzle — Clara's thought, no screen
	return true


## Felix at the hatch (7.2): the lines, EV-FELIX-ARRIVES (G-55), autosave before the accusation (12), then the
## accusation opens (it lives in the notebook too).
func _felix13() -> void:
	_busy = true
	await _play_scene(Zone13.felix_lines(Game.data), true)
	for g in Zone13.felix_done(Game.state):
		_toast_given(g)
	_busy = false
	_set_targets(Game.state.vp)
	_check_goals()
	Game.autosave()
	Game.state_changed.emit()
	open_puzzle(Zone13.CASE05)


## Felix runs (7.3): the lines, the film placeholder (vid_felix_grate) over the tower vestibule, Clara's line; the
## grilles hold (EV-TOWER-LOCK, CL-ACCUSED); the night (7.4) — the lines, a fade to dawn; autosave; the epilogue.
func _runs13() -> void:
	_busy = true
	if Zone13.runs_ready(Game.state, Zone13.CASE05):
		var r := Zone13.felix_runs(Game.state)
		await _play_scene(Array(r["lines"]), true)
		var cu: CloseupScreen = null
		if str(r["closeup"]) != "":
			cu = CloseupScreen.new().setup(str(r["closeup"]), "", "")
			_open(cu)
			await get_tree().process_frame
			for bt: Node in cu.find_children("*", "Button", true, false):
				(bt as Button).visible = false          # QA zone 13 r2: a scene frame — no «Назад» under the line
		Game.set_meta("videos_log", Array(Game.get_meta("videos_log", [])) + [str(r["video"])])
		await _play_scene(Array(r["after"]), true)
		if is_instance_valid(cu):
			cu.close()
		for g in r["given"]:
			_toast_given(g)
		Game.autosave()
	if Zone13.night_ready(Game.state):
		await _play_scene(Zone13.night_lines(Game.data), true)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.6)
		await tw.finished
		Game.set_meta("fades_log", Array(Game.get_meta("fades_log", [])) + ["EV-NIGHT-WAIT"])
		await get_tree().create_timer(1.0).timeout
		for g in Zone13.night_done(Game.state):
			_toast_given(g)
		Game.autosave()
	_busy = false
	if Zone13.end_ready(Game.state):
		finish_zone13()
		return
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.6)
	_set_targets(Game.state.vp)
	_check_goals()
	Game.state_changed.emit()


## EV-ZONE13-END: the epilogue (main.gd) — no free walk after it (decision 87 п. 5).
func finish_zone13() -> void:
	_busy = true
	if _fade.color.a < 1.0:
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.6)
		await tw.finished
	Zone13.finish_zone(Game.state)
	Game.state.slice_ended = true
	Game.autosave()
	zone13_finished.emit()
