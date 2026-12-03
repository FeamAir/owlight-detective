class_name DeduceScreen
extends PuzzleScreen
## «Доводы из сцены» (PZ-PIER-01, spec 5.2 v1.4, 14.9 п. 9): the question bar on top, the pier scene (a render of the
## 3D blockout, camera CAM-PIER-01; zones from its ID pass — tools/cu_zones.py), three signed points and «Done» at the
## bottom. A tap on a thing — Clara looks at it: a round loupe (the same picture ×2) and her observation line;
## nothing is counted. While the observation is open (until the next tap on the scene or 6 s), a tap on a point puts
## that thing into it (again — replaces); a tap on a filled point without an open observation shows its thing again;
## a long press clears it. A filled point shows the thumbnail of its detail (cut-out with the detail lit, `thumb`)
## and its caption (`caption`). No «Conclusion» button: «Done» checks the three points; three right points are the
## answer — the conclusion appears by itself in the question bar (values auto_conclusion). «Wrong…» is shown in the
## question bar too, the scene is never covered. Ink dots «looked at» by values seen_marks (easy, normal).
## Without the render the scene is drawn by the engine as a placeholder; the zones stay the same.

const LOOK_SECONDS := 6.0
const LOUPE_SHADER := preload("res://scripts/puzzles/loupe.gdshader")
const LONG_PRESS := 0.5
const SOLVE_ANIM := 1.2           # ink thread from the points to the conclusion (A42 placeholder, ≤ 2 s)
const BAND_H := 56.0
const CONCL_W := 300.0            # legacy (a conclusion to pick: values without auto_conclusion)
const DONE_W := 240.0
const GAP := 12.0
const ICON := 112.0
const TOAST_SECONDS := 4.5

var slots: Array = ["", "", ""]   # object ids put into the points
var conclusion := ""
var seen: Array = []              # object ids looked at
var look_obj := ""                # object whose observation is open ("" — none)
var _look_time := 0.0
var _look_at := Vector2.ZERO      # tap point, scene fractions
var _layout: Dictionary
var _scene: Control
var _strip: Control
var _icons: Array = []            # per point: Control (clipped) that draws the cut-out of its thing
var _loupe: TextureRect          # round loupe: the scene ×2 rendered in a SubViewport, circle-masked by a shader
var _loupe_vp: SubViewport
var _loupe_pic: Control
var _look_panel: PanelContainer
var _look_label: Label
var _picker: Control
var _press_t := {}                # point index → time of the press (long press clears)
var _anim := -1.0                 # solve animation 0…1 (−1 — not running)
var _art: Texture2D               # render of the scene (null → placeholder drawing)
var _q: Label                     # the question bar: the question, «Wrong…» for a while, the answer when solved
var _toast_t := 0.0
var _auto: Dictionary = {}
var _intro_label := ""            # first-open line shown under the question bar (easy, normal)
var _intro_t := 0.0
var _tip: Label                   # compact first-open tutorial strip under the question bar (tap — hides; first look — hides)


func _build() -> void:
	_layout = Game.data.layout(pz)
	_auto = DeduceLogic.auto_conclusion(_v)
	_art = Game.data.texture("cu", str(_layout.get("scene", {}).get("art", ""))) if _layout.get("scene", {}).get("art") else null
	var saved: Dictionary = Game.state.puzzle_progress.get(pz, {})
	var s: Variant = saved.get("slots")
	if typeof(s) == TYPE_ARRAY and s.size() == DeduceLogic.SLOTS:
		slots = Array(s)
	conclusion = str(saved.get("conclusion", ""))
	if not (conclusion in DeduceLogic.conclusions(_v)):
		conclusion = ""
	seen = Array(saved.get("seen", []))
	_card_at_top = true
	_card_top = BAND_H + 52.0
	_scene = Control.new()
	_scene.anchor_right = 1.0; _scene.anchor_bottom = 1.0; _scene.offset_bottom = -strip_h()
	_scene.mouse_filter = Control.MOUSE_FILTER_STOP
	_scene.clip_contents = true
	_scene.draw.connect(_draw_scene)
	_scene.gui_input.connect(_scene_input)
	add_child(_scene)
	# question band (taps go through to the scene)
	var band := ColorRect.new()
	band.color = Color(UiKit.LAKE_DUSK, 0.82)
	band.anchor_right = 1.0; band.offset_bottom = BAND_H
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	_q = UiKit.label("", UiKit.FONT_UI + 2, UiKit.LAMP)
	_q.anchor_right = 1.0; _q.offset_left = 260; _q.offset_right = -250; _q.offset_top = 4; _q.offset_bottom = BAND_H
	_q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_q)
	_set_question(question_text(), UiKit.LAMP)
	var task := UiKit.label(Game.t("pz.pier01.task.shown" if DeduceLogic.claims_shown(_v) else "pz.pier01.task.hidden"), UiKit.FONT_UI - 8, UiKit.IVORY)
	task.anchor_right = 1.0; task.offset_left = 260; task.offset_right = -40; task.offset_top = BAND_H + 2; task.offset_bottom = BAND_H + 44
	task.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	task.add_theme_color_override("font_outline_color", UiKit.INK)
	task.add_theme_constant_override("outline_size", 8)
	task.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(task)
	# points and «Conclusion»
	_strip = Control.new()
	_strip.anchor_top = 1.0; _strip.anchor_right = 1.0; _strip.anchor_bottom = 1.0
	_strip.offset_top = -strip_h()
	_strip.mouse_filter = Control.MOUSE_FILTER_STOP
	_strip.draw.connect(_draw_strip)
	_strip.gui_input.connect(_strip_input)
	_strip.resized.connect(_place_icons)
	add_child(_strip)
	for i in DeduceLogic.SLOTS:
		var ic := Control.new()
		ic.clip_contents = true
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.draw.connect(_draw_icon.bind(ic, i))
		_strip.add_child(ic)
		var tr := TextureRect.new()          # the detail's thumbnail (v1.4)
		UiKit.full_rect(tr)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.add_child(tr)
		_icons.append(ic)
	# the loupe and the observation line
	_loupe_vp = SubViewport.new()
	_loupe_vp.transparent_bg = true
	_loupe_vp.disable_3d = true
	_loupe_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_loupe_vp)
	_loupe_pic = Control.new()
	_loupe_pic.draw.connect(_draw_loupe)
	_loupe_vp.add_child(_loupe_pic)
	_loupe = TextureRect.new()
	_loupe.texture = _loupe_vp.get_texture()
	_loupe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_loupe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loupe.visible = false
	var mat := ShaderMaterial.new()
	mat.shader = LOUPE_SHADER
	_loupe.material = mat
	_scene.add_child(_loupe)
	_look_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.9)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 8; sb.content_margin_bottom = 8
	_look_panel.add_theme_stylebox_override("panel", sb)
	_look_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_look_panel.visible = false
	_look_label = UiKit.label("", UiKit.FONT_UI - 2, UiKit.IVORY)
	_look_label.custom_minimum_size.x = 520
	_look_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_look_panel.add_child(_look_label)
	_scene.add_child(_look_panel)
	var done := add_action_button(Game.t("pz.done"), DONE_W)
	done.pressed.connect(check)
	_update_done()
	# first open (easy, normal): Clara's line «Тут всё промокло насквозь. А пальто?» (layouts intro_line_by_level)
	var intro: Variant = _layout.get("scene", {}).get("intro_line_by_level", {}).get(level())
	if intro != null and not Game.state.has("intro." + pz) and Game.data.line(str(intro)).size() > 0:
		Game.state.set_flag("intro." + pz)
		Game.state.note_line(str(intro))
		Audio.play_line(str(intro))
		_intro_label = Game.line(str(intro))
		_intro_t = 5.0
		_look_label.text = _intro_label
		_look_panel.visible = true
		_place_intro.call_deferred()


func _place_intro() -> void:
	if _intro_t <= 0.0 or look_obj != "":
		return
	_look_label.custom_minimum_size.x = 420
	_look_panel.reset_size()
	_look_panel.position = intro_spot(_look_panel.size)


## Where the first-open remark goes: of the free spots along the scene edges (bottom, then the sides) the one that covers
## the least of the scene's things (the coat first of all), so the remark never hides what it talks about.
func intro_spot(psz: Vector2) -> Vector2:
	var sz := _scene.size
	var m := 16.0
	var top := BAND_H + 100.0                 # below the question bar, the task line and the confidence badge
	var cands: Array = [
		Vector2(m, sz.y - psz.y - m), Vector2(sz.x - psz.x - m, sz.y - psz.y - m),
		Vector2((sz.x - psz.x) * 0.5, sz.y - psz.y - m),
		Vector2(m, top), Vector2(sz.x - psz.x - m, top),
	]
	var best: Vector2 = cands[0]
	var best_cost := INF
	for c: Vector2 in cands:
		var cost := intro_cover(Rect2(c, psz))
		if cost < best_cost - 0.5:
			best_cost = cost
			best = c
	return best


## Area of the scene's things (this level) under a rect, px²; the main thing (the first in `main`) weighs ×4.
func intro_cover(r: Rect2) -> float:
	var main := str(_layout.get("scene", {}).get("intro_keep_clear", "coat"))
	var sz := _scene.size
	var cost := 0.0
	for o: Dictionary in _layout.get("objects", []):
		var lv: Variant = o.get("levels")
		if lv != null and not (level() in lv):
			continue
		var orc := _px(o, sz)
		if orc.size.x >= sz.x * 0.9 and orc.size.y >= sz.y * 0.9:
			continue                            # the boards: the whole floor
		var a := orc.intersection(r).get_area() if orc.intersects(r) else 0.0
		cost += a * (4.0 if str(o.get("id", "")) == main else 1.0)
	return cost


# ------------------------------------------------------------ tutorial strip

## The tutorial as a narrow strip right under the task line (not a card over the scene): one or two short lines,
## a tap on it or the first look at a thing hides it.
func show_tip(text: String) -> void:
	if _tip == null:
		_tip = Label.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(UiKit.INK, 0.8)
		sb.border_color = Color(UiKit.LAMP, 0.55)
		sb.border_width_bottom = 2
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 16; sb.content_margin_right = 48; sb.content_margin_top = 4; sb.content_margin_bottom = 6
		_tip.add_theme_stylebox_override("normal", sb)
		_tip.add_theme_color_override("font_color", UiKit.LAMP)
		_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_tip.mouse_filter = Control.MOUSE_FILTER_STOP
		_tip.gui_input.connect(func(ev: InputEvent) -> void:
			if (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.pressed:
				accept_event()
				hide_tip())
		var x := Label.new()
		x.text = "×"
		x.add_theme_font_size_override("font_size", 32)
		x.add_theme_color_override("font_color", Color(UiKit.IVORY, 0.8))
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		x.anchor_left = 1.0; x.anchor_right = 1.0; x.anchor_top = 0.0; x.anchor_bottom = 1.0
		x.offset_left = -40; x.offset_right = -12
		x.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_tip.add_child(x)
		add_child(_tip)
	_tip.text = text
	_tip.visible = true
	_place_tip()
	_place_tip.call_deferred()        # once more after the text is shaped at the new width (the wrap height was stale)


## Between «Back» and the confidence badge / «Reset», right under the task line; the font shrinks to two lines.
func _place_tip() -> void:
	if _tip == null:
		return
	var vs := get_viewport_rect().size
	var left := 260.0
	var right := vs.x - (340.0 if _conf_label != null else 260.0)
	var w := right - left
	var fs := UiKit.fit_font_size(_tip.text, w - 70.0, 66.0, 24, 18)
	_tip.add_theme_font_size_override("font_size", fs)
	_tip.position = Vector2(left, BAND_H + 60.0)      # r5 (QA №21): a clear gap under the task line
	_tip.custom_minimum_size = Vector2(w, 0.0)      # the wrap width first, then the height follows the text
	_tip.size = Vector2(w, 0.0)
	_tip.reset_size()


func hide_tip() -> void:
	if _tip != null:
		_tip.visible = false


func tip_visible() -> bool:
	return _tip != null and _tip.visible


func tip_text() -> String:
	return _tip.text if _tip != null else ""


## The question line (or, while solved, the conclusion that built itself).
func question_text() -> String:
	return Game.t(str(DeduceLogic.logic(_v).get("question", "pz.pier01.question")))


func question_bar_text() -> String:
	return _q.text


func _set_question(text: String, col: Color) -> void:
	_q.text = text
	_q.add_theme_color_override("font_color", col)
	var w := maxf(get_viewport_rect().size.x - 300.0, 400.0)
	_q.add_theme_font_size_override("font_size", UiKit.fit_font_size(text, w, BAND_H + 40.0, UiKit.FONT_UI + 2, 20))


## Result of a check in the question bar (spec 5.2: «Неверно…» — в строке вопроса; the scene stays visible).
func show_feedback(fb: Dictionary) -> void:
	var parts: Array = []
	if str(fb.get("ui", "")) != "":
		parts.append(Game.t(fb["ui"], fb.get("ui_params", {})))
	if str(fb.get("line", "")) != "":
		Game.state.note_line(fb["line"])
		parts.append(Game.line(fb["line"]))
		Audio.play_line(fb["line"])
	if parts.is_empty():
		return
	_set_question(" ".join(parts), UiKit.IVORY)
	_toast_t = TOAST_SECONDS

func _ready() -> void:
	super._ready()
	# «Back» moves to the top-left corner: the bottom strip holds the points
	_back.anchor_top = 0.0; _back.anchor_bottom = 0.0
	_back.offset_top = 8; _back.offset_bottom = 8 + UiKit.TAP
	_back.custom_minimum_size.y = UiKit.TAP
	if not Game.state.has("tut.UI-TUT-10"):
		Game.state.set_flag("tut.UI-TUT-10")
		show_tip(Game.t("UI-TUT-10"))
	_place_icons.call_deferred()
	add_reset_button(4.0, UiKit.TAP)     # v2.0-C.5


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = {"slots": slots, "conclusion": conclusion, "seen": seen}


func strip_h() -> float:
	return float(_layout.get("scene", {}).get("strip_px", 170))


func on_back() -> bool:
	if _picker != null:
		_close_picker()
		return true
	return super.on_back()


func _process(delta: float) -> void:
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0 and not _done and _anim < 0.0:
			_set_question(question_text(), UiKit.LAMP)
	if _intro_t > 0.0:
		_intro_t -= delta
		if _intro_t <= 0.0 and look_obj == "":
			_look_panel.visible = false
	if _look_time > 0.0:
		_look_time -= delta
		if _look_time <= 0.0:
			close_look()
	if _anim >= 0.0 and _anim < 1.0:
		_anim = minf(1.0, _anim + delta / SOLVE_ANIM)
		_strip.queue_redraw()
		if _anim >= 1.0:
			finish()


func _update_done() -> void:
	refresh_reset()
	if _action:
		_action.disabled = not DeduceLogic.can_submit(slots, conclusion, _v) or _anim >= 0.0


# ------------------------------------------------------------ looking

func _scene_input(ev: InputEvent) -> void:
	if _done or _anim >= 0.0 or not (ev is InputEventScreenTouch) or not ev.pressed:
		return
	accept_event()
	tap_at(Vector2(ev.position.x / _scene.size.x, ev.position.y / _scene.size.y))


## Tap at a point of the scene in fractions (also used by the smoke test). Returns the object looked at ({} if none).
func tap_at(p: Vector2) -> Dictionary:
	var obj := SearchLogic.hit(_layout, level(), p, _min_zone())
	if obj.is_empty():
		close_look()
		return obj
	hide_card()
	hide_tip()
	open_look(str(obj["id"]), p)
	return obj


## 48 dp in scene fractions: thin things (rod, lamp post) still get a full-size touch zone.
func _min_zone() -> Vector2:
	var sz := _scene.size if _scene and _scene.size.x > 0.0 else Vector2(1600, 550)
	return Vector2(UiKit.TAP / sz.x, UiKit.TAP / sz.y)


func open_look(obj_id: String, at: Vector2) -> void:
	var obj := DeduceLogic.find_object(_layout, level(), obj_id)
	if obj.is_empty():
		return
	_intro_t = 0.0
	look_obj = obj_id
	_look_at = at
	_look_time = LOOK_SECONDS
	if not (obj_id in seen):
		seen.append(obj_id)
	var ln := str(obj.get("look", ""))
	_look_label.text = Game.line(ln) if ln != "" else ""
	if ln != "":
		Game.state.note_line(ln)
		Audio.play_line(ln)
	Audio.play("search_found")          # the loupe comes up (the same sound for every thing: it tells nothing)
	_place_look()
	_loupe.visible = true
	_look_panel.visible = _look_label.text != ""
	_loupe_pic.queue_redraw()
	_loupe_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_scene.queue_redraw()
	_strip.queue_redraw()


func close_look() -> void:
	look_obj = ""
	_look_time = 0.0
	if _loupe:
		_loupe.visible = false
		_look_panel.visible = false
		_strip.queue_redraw()
		_scene.queue_redraw()


func _loupe_radius() -> float:
	return get_viewport_rect().size.y * 0.15          # circle ~30 % of the screen height


func _place_look() -> void:
	var sz := _scene.size
	var r := _loupe_radius()
	var c := Vector2(_look_at.x * sz.x, _look_at.y * sz.y)
	var centre := c
	if c.y + r > sz.y - 80.0:                          # near the bottom edge: above the tap
		centre.y = c.y - r - 24.0
	centre.x = clampf(centre.x, r + 8.0, sz.x - r - 8.0)
	centre.y = clampf(centre.y, r + 8.0, sz.y - r - 80.0)
	_loupe.position = centre - Vector2(r, r)
	_loupe.size = Vector2(r, r) * 2.0
	_loupe_vp.size = Vector2i(int(r * 2.0), int(r * 2.0))
	_loupe_pic.size = Vector2(r, r) * 2.0
	_look_label.add_theme_font_size_override("font_size", UiKit.FONT_UI - 2)
	_look_panel.reset_size()
	_look_panel.position = look_spot(centre, r, Vector2(maxf(_look_panel.size.x, 560.0), _look_panel.size.y))


## r5 (QA №14): where the remark goes while looking — of the spots round the loupe and the scene's lower corners, the one
## that covers least of the scene's things (the main one ×4, see intro_cover) and never the loupe itself.
func look_spot(centre: Vector2, r: float, psz: Vector2) -> Vector2:
	var sz := _scene.size
	var top := BAND_H + 100.0
	var loupe := Rect2(centre - Vector2(r, r), Vector2(r, r) * 2.0)
	var cands: Array = [
		Vector2(centre.x - psz.x * 0.5, centre.y + r + 8.0), Vector2(centre.x - psz.x * 0.5, centre.y - r - 8.0 - psz.y),
		Vector2(loupe.position.x - psz.x - 12.0, centre.y - psz.y * 0.5), Vector2(loupe.end.x + 12.0, centre.y - psz.y * 0.5),
		Vector2(16.0, sz.y - psz.y - 8.0), Vector2(sz.x - psz.x - 16.0, sz.y - psz.y - 8.0),
		Vector2(16.0, top), Vector2(sz.x - psz.x - 16.0, top),
	]
	var best := Vector2.ZERO
	var best_cost := INF
	for c0: Vector2 in cands:
		var c := Vector2(clampf(c0.x, 8.0, sz.x - psz.x - 8.0), clampf(c0.y, top, sz.y - psz.y - 4.0))
		var rc := Rect2(c, psz)
		var cost := intro_cover(rc)
		if rc.intersects(loupe):
			cost += rc.intersection(loupe).get_area() * 8.0
		if cost < best_cost - 0.5:
			best_cost = cost
			best = c
	return best


func _draw_loupe() -> void:
	var r := _loupe_radius()
	var sz := _scene.size
	var focus := Vector2(_look_at.x * sz.x, _look_at.y * sz.y)
	# the same picture ×2, centred on the tap point (the shader cuts the circle and draws the brass rim)
	_loupe_pic.draw_rect(Rect2(Vector2.ZERO, Vector2(r, r) * 2.0), Color("#56676c"))
	_loupe_pic.draw_set_transform(Vector2(r, r) - focus * 2.0, 0.0, Vector2(2.0, 2.0))
	_paint(_loupe_pic, Rect2(Vector2.ZERO, sz))
	_loupe_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_scene() -> void:
	_paint(_scene, Rect2(Vector2.ZERO, _scene.size))
	_draw_marks()


## Seen marks are on (values deduce.seen_marks; without it — difficulty_profile.seen_marks).
func seen_marks_on() -> bool:
	return DeduceLogic.seen_marks(_v, bool(Game.data.difficulty_profile(level()).get("seen_marks", false)))


func _draw_marks() -> void:
	# seen: an ink dot by the zone (easy, normal — values seen_marks; hard — none)
	if not seen_marks_on():
		return
	for o in SearchLogic.objects(_layout, level()):
		if o.get("background", false) or not (str(o["id"]) in seen):
			continue
		var r := _px(o, _scene.size)
		_scene.draw_circle(r.position + Vector2(r.size.x - 6.0, 6.0), 7.0, Color(UiKit.INK, 0.95))
		_scene.draw_circle(r.position + Vector2(r.size.x - 6.0, 6.0), 4.0, UiKit.LAMP)


# ------------------------------------------------------------ points

func _claim_rect(i: int) -> Rect2:
	var right := _strip.size.x - 24.0 - DONE_W - 16.0         # «Done» is bottom right
	var x0 := 24.0
	var w := (right - _concl_w() - x0 - GAP * 2.0) / 3.0
	return Rect2(Vector2(x0 + i * (w + GAP), 12), Vector2(w, strip_h() - 24.0))


func _concl_w() -> float:
	return 0.0 if not _auto.is_empty() else CONCL_W + GAP * 2.0


func _concl_rect() -> Rect2:
	var right := _strip.size.x - 24.0 - DONE_W - 16.0
	return Rect2(Vector2(right - CONCL_W, 12), Vector2(CONCL_W, strip_h() - 24.0))


func _icon_rect(i: int) -> Rect2:
	var r := _claim_rect(i)
	return Rect2(r.position + Vector2(10, (r.size.y - ICON) * 0.5), Vector2(ICON, ICON))


func _place_icons() -> void:
	for i in _icons.size():
		var ic: Control = _icons[i]
		var r := _icon_rect(i)
		ic.position = r.position
		ic.size = r.size
		ic.queue_redraw()
	_sync_icons()


## Thumbnail of the detail in each filled point (cut-out of the render with the detail lit — tools/cu_zones.py).
func _sync_icons() -> void:
	for i in _icons.size():
		var tr: TextureRect = _icons[i].get_child(0)
		var o := DeduceLogic.find_object(_layout, level(), str(slots[i])) if str(slots[i]) != "" else {}
		tr.texture = Game.data.texture("cu/thumbs", str(o["thumb"])) if not o.is_empty() and o.get("thumb") else null
		tr.visible = tr.texture != null
		_icons[i].queue_redraw()


func _strip_input(ev: InputEvent) -> void:
	if _done or _anim >= 0.0 or not (ev is InputEventScreenTouch):
		return
	for i in DeduceLogic.SLOTS:
		if _claim_rect(i).has_point(ev.position):
			accept_event()
			if ev.pressed:
				_press_t[i] = Time.get_ticks_msec()
			elif _press_t.has(i):
				var held := (Time.get_ticks_msec() - int(_press_t[i])) / 1000.0
				_press_t.erase(i)
				if held >= LONG_PRESS:
					clear_claim(i)
				else:
					tap_claim(i)
			return
	if _auto.is_empty() and _concl_rect().has_point(ev.position) and ev.pressed:
		accept_event()
		open_picker()


## Tap on point i: puts the open observation's thing into it (replaces), or shows its thing again.
func tap_claim(i: int) -> void:
	if _done:
		return
	hide_card()
	if look_obj != "":
		for k in slots.size():               # one thing — one point: a second placement moves it (spec 5.2)
			if k != i and str(slots[k]) == look_obj:
				slots[k] = ""
				_icons[k].queue_redraw()
		slots[i] = look_obj
		Audio.play("pen_mark")
		close_look()
		_sync_icons()
		_update_done()
	elif str(slots[i]) != "":
		var o := DeduceLogic.find_object(_layout, level(), str(slots[i]))
		if not o.is_empty():
			var r: Array = o["rect"]
			open_look(str(slots[i]), Vector2(float(r[0]) + float(r[2]) * 0.5, float(r[1]) + float(r[3]) * 0.5))
	_strip.queue_redraw()


func clear_claim(i: int) -> void:
	if _done or str(slots[i]) == "":
		return
	slots[i] = ""
	Audio.play("paper")
	_sync_icons()
	_strip.queue_redraw()
	_update_done()


func _letter(i: int) -> String:
	var letters := Game.t("pz.pier01.letters")
	return letters.substr(i, 1) if i < letters.length() else str(i + 1)


func conclusion_label(c: String) -> String:
	var i := DeduceLogic.conclusions(_v).find(c)
	return "%s. %s" % [_letter(i), Game.t(DeduceLogic.conclusion_key(_v, c))]


# ------------------------------------------------------------ conclusion list

func open_picker() -> void:
	if _done or _picker != null:
		return
	hide_card()
	close_look()
	Audio.play("paper")
	_picker = Control.new()
	UiKit.full_rect(_picker)
	_picker.mouse_filter = Control.MOUSE_FILTER_STOP
	_picker.gui_input.connect(func(ev: InputEvent) -> void:
		if TapCatcher.is_tap(ev):
			_close_picker())
	_picker.add_child(UiKit.dim_layer(0.55))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.paper_box())
	panel.anchor_left = 0.18; panel.anchor_right = 0.82; panel.anchor_top = 0.5; panel.anchor_bottom = 0.5
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_picker.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	v.add_child(UiKit.label(Game.t("pz.pier01.conclusion"), UiKit.FONT_SUB, UiKit.WALNUT))
	for c in DeduceLogic.conclusions(_v):
		var b := UiKit.button(conclusion_label(c))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 4)
		if c == conclusion:
			b.add_theme_stylebox_override("normal", UiKit._box(UiKit.BRASS.darkened(0.15), UiKit.LAMP, 4, 14))
			b.add_theme_color_override("font_color", UiKit.INK)
		b.set_meta("sfx", "pen_mark")
		b.pressed.connect(pick_conclusion.bind(c))
		v.add_child(b)
	add_child(_picker)


func _close_picker() -> void:
	if _picker != null:
		_picker.queue_free()
		_picker = null


func pick_conclusion(c: String) -> void:
	if _done:
		return
	conclusion = c
	_close_picker()
	_strip.queue_redraw()
	_update_done()


# ------------------------------------------------------------ check

func details() -> Array:
	var out: Array = []
	for s in slots:
		out.append(DeduceLogic.detail_of(DeduceLogic.find_object(_layout, level(), str(s))) if str(s) != "" else "")
	return out


# ------------------------------------------------------------ v2.0: «Сбросить» and the confidence reset

func _stage_dirty() -> bool:
	for sl in slots:
		if str(sl) != "":
			return true
	return conclusion != "" and _auto.is_empty()


func _reset_snapshot() -> Variant:
	return {"slots": slots.duplicate(), "conclusion": conclusion}


func _reset_restore(snap: Variant) -> void:
	slots = Array(snap["slots"])
	conclusion = str(snap["conclusion"])
	_after_reset()


func _reset_stage() -> void:
	for i in slots.size():
		slots[i] = ""
	if _auto.is_empty():
		conclusion = ""
	_after_reset()


func _after_reset() -> void:
	close_look()
	_sync_icons()
	_update_done()
	_strip.queue_redraw()
	_scene.queue_redraw()
	refresh_reset()


## «Done»: the only check. Wrong → reaction by level, nothing is reset; right → ink thread, then the solve card.
func check() -> Dictionary:
	if _done or _anim >= 0.0 or not DeduceLogic.can_submit(slots, conclusion, _v):
		return {}
	close_look()
	var r := DeduceLogic.check(details(), conclusion, _v)
	if r["ok"]:
		hide_card()
		_anim = 0.0
		_toast_t = 0.0
		Audio.play("pen_mark")
		if not _auto.is_empty():
			# the conclusion builds itself in the question bar and stays there
			_set_question(Game.t(str(_auto.get("text", ""))), UiKit.LAMP)
		_update_done()
		return r
	wrong(r["rule"], r["n"], r["m"])
	return r


# ------------------------------------------------------------ drawing: strip

func _draw_strip() -> void:
	var r := Rect2(Vector2.ZERO, _strip.size)
	_strip.draw_rect(r, UiKit.LAKE_DUSK)
	_strip.draw_line(Vector2(0, 0), Vector2(r.size.x, 0), UiKit.BRASS, 3.0)
	var font := ThemeDB.fallback_font
	var cl := DeduceLogic.claims(_v)
	var shown := DeduceLogic.claims_shown(_v)
	for i in DeduceLogic.SLOTS:
		var s := _claim_rect(i)
		var filled := str(slots[i]) != ""
		_strip.draw_rect(s, Color(UiKit.INK, 0.65))
		var accept := look_obj != "" and not _done
		var frame := UiKit.LAMP if accept else Color(UiKit.BRASS, 0.7)
		if filled:
			_strip.draw_rect(s, frame, false, 4.0 if accept else 2.0)
			_strip.draw_rect(_icon_rect(i).grow(2.0), UiKit.BRASS, false, 2.0)
		else:
			_dashed_rect(s, frame, 4.0 if accept else 2.0)     # empty: an ink frame
		var tx := (_icon_rect(i).end.x + 12.0) if filled else s.position.x + 14.0
		var tw := s.end.x - tx - 10.0
		var head := Game.t("pz.pier01.claim." + str(cl[i])) if shown and i < cl.size() else Game.t("pz.pier01.claim.blank", {"n": i + 1})
		var hint := ""
		var hint_col := UiKit.FOG
		if not filled:
			hint = Game.t("pz.pier01.slot_empty")
		else:
			hint = caption_of(str(slots[i]))
			hint_col = UiKit.LAMP
		var both := head + ("\n" + hint if hint != "" else "")
		var fs := UiKit.fit_font_size(both, tw, s.size.y - 16.0, 28, 16, font)
		var hh := UiKit.text_height(head, tw, fs, font)
		var th := hh + (UiKit.text_height(hint, tw, fs, font) if hint != "" else 0.0)
		var top := s.position.y + maxf(6.0, (s.size.y - th) * 0.5) + font.get_ascent(fs)
		_strip.draw_multiline_string(font, Vector2(tx, top), head, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, -1, UiKit.IVORY)
		if hint != "":
			_strip.draw_multiline_string(font, Vector2(tx, top + hh), hint, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, -1, hint_col)
	if _auto.is_empty():
		# legacy «Conclusion» (values without auto_conclusion)
		var c := _concl_rect()
		_strip.draw_rect(c, Color(UiKit.BRASS.darkened(0.55), 0.9))
		_strip.draw_rect(c, UiKit.BRASS, false, 3.0)
		var title := Game.t("pz.pier01.conclusion") + " ▾"
		_strip.draw_string(font, c.position + Vector2(14, 34), title, HORIZONTAL_ALIGNMENT_LEFT, c.size.x - 28, 28, UiKit.LAMP)
		var chosen := conclusion_label(conclusion) if conclusion != "" else "—"
		var cfs := UiKit.fit_font_size(chosen, c.size.x - 28, c.size.y - 52, 22, 14, font)
		_strip.draw_multiline_string(font, c.position + Vector2(14, 48 + font.get_ascent(cfs)), chosen, HORIZONTAL_ALIGNMENT_LEFT, c.size.x - 28, cfs, -1, UiKit.IVORY)
	# solved: Clara's pen ties the three points together (to the answer in the question bar / the conclusion)
	if _anim >= 0.0:
		var end := _concl_rect().get_center() if _auto.is_empty() else Vector2(_strip.size.x * 0.5, -(_strip.get_global_rect().position.y - BAND_H * 0.5))
		for i in DeduceLogic.SLOTS:
			var a := _claim_rect(i).get_center() + Vector2(0, -_claim_rect(i).size.y * 0.5 + 4.0)
			var t := clampf(_anim * 3.0 - i * 0.6, 0.0, 1.0)
			var pts := PackedVector2Array()
			for k in 21:
				var u := t * k / 20.0
				var p := a.lerp(end, u) + Vector2(0, -sin(u * PI) * 40.0)
				pts.append(p)
			if pts.size() > 1:
				_strip.draw_polyline(pts, UiKit.LAMP, 4.0)


## Caption of the detail of a thing (layouts caption → ui string; 2–3 words, names what is seen).
func caption_of(obj_id: String) -> String:
	var o := DeduceLogic.find_object(_layout, level(), obj_id)
	var key := str(o.get("caption", ""))
	return Game.t(key) if key != "" else ""


func _dashed_rect(r: Rect2, col: Color, width: float) -> void:
	var pts := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for k in 4:
		_strip.draw_dashed_line(pts[k], pts[k + 1], col, width, 10.0)


func _draw_icon(ic: Control, i: int) -> void:
	var oid := str(slots[i])
	if oid == "":
		return
	var o := DeduceLogic.find_object(_layout, level(), oid)
	if o.is_empty():
		return
	if (ic.get_child(0) as TextureRect).texture != null:
		return                               # v1.4 thumbnail shown by the TextureRect (_sync_icons)
	var sz := _scene.size
	var zr := _px(o, sz)
	# fallback: cut-out of the scene by the thing's zone, fitted into the icon
	var k := minf(ic.size.x / maxf(zr.size.x, 1.0), ic.size.y / maxf(zr.size.y, 1.0))
	k = minf(k, 2.5)
	var off := ic.size * 0.5 - zr.get_center() * k
	ic.draw_rect(Rect2(Vector2.ZERO, ic.size), Color("#3b3027"))
	ic.draw_set_transform(off, 0.0, Vector2(k, k))
	_paint(ic, Rect2(Vector2.ZERO, sz))
	ic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ------------------------------------------------------------ drawing: scene (placeholder art)

func _px(o: Dictionary, sz: Vector2) -> Rect2:
	var r: Array = o["rect"]
	return Rect2(float(r[0]) * sz.x, float(r[1]) * sz.y, float(r[2]) * sz.x, float(r[3]) * sz.y)


## Draws the pier scene into `ci` in the rectangle `area` (the scene, the loupe and the point icons share it).
func _paint(ci: CanvasItem, area: Rect2) -> void:
	var sz := area.size
	if _art != null:
		ci.draw_texture_rect(_art, Rect2(Vector2.ZERO, sz), false)
		return
	ci.draw_rect(Rect2(Vector2.ZERO, sz), Color("#56676c"))
	ci.draw_rect(Rect2(Vector2.ZERO, Vector2(sz.x, sz.y * 0.22)), Color("#7d8c8e"))
	var deck := PackedVector2Array([Vector2(sz.x * 0.10, sz.y * 0.55), Vector2(sz.x, sz.y * 0.52), Vector2(sz.x, sz.y), Vector2(0, sz.y)])
	ci.draw_colored_polygon(deck, Color("#3b3027"))
	for k in 9:
		var y := sz.y * (0.56 + k * 0.05)
		ci.draw_line(Vector2(0, y), Vector2(sz.x, y - 6), Color("#2a221b"), 3.0)
	ci.draw_line(Vector2(sz.x * 0.10, sz.y * 0.40), Vector2(sz.x, sz.y * 0.36), Color("#2a221b"), 6.0)   # railing
	for o in SearchLogic.objects(_layout, level()):
		if o.get("background", false):
			continue
		_draw_object(ci, str(o.get("shape", "")), _px(o, sz))
	ci.draw_rect(Rect2(Vector2.ZERO, Vector2(sz.x, sz.y * 0.3)), Color(0.85, 0.88, 0.9, 0.12))       # fog


func _draw_object(ci: CanvasItem, shape: String, r: Rect2) -> void:
	var c := r.get_center()
	match shape:
		"boathouse":
			ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.25), r.size * Vector2(1, 0.75)), Color("#4a3a2c"))
			ci.draw_colored_polygon(PackedVector2Array([r.position + Vector2(-10, r.size.y * 0.27), Vector2(c.x, r.position.y), r.position + Vector2(r.size.x + 10, r.size.y * 0.27)]), Color("#2f2620"))
			ci.draw_rect(Rect2(Vector2(c.x - r.size.x * 0.18, r.position.y + r.size.y * 0.5), Vector2(r.size.x * 0.36, r.size.y * 0.5)), Color("#2a1f18"))
			ci.draw_circle(Vector2(c.x + r.size.x * 0.12, r.position.y + r.size.y * 0.72), 7, UiKit.BRASS)   # padlock
			ci.draw_line(r.position + Vector2(r.size.x, r.size.y * 0.3), r.position + Vector2(r.size.x + 24, r.size.y * 0.75), Color("#777"), 5.0)   # gutter
		"oilskin":
			# hard: a fisherman's oilskin, wet all over (dark, drops at the hem)
			ci.draw_colored_polygon(PackedVector2Array([r.position + Vector2(r.size.x * 0.3, 0), r.position + Vector2(r.size.x * 0.7, 0), r.end, r.position + Vector2(0, r.size.y)]), Color("#6f5d22"))
			for k in 4:
				ci.draw_circle(Vector2(r.position.x + r.size.x * (0.2 + 0.2 * k), r.end.y + 6), 3.0, Color("#b9d3dd"))
		"bucket":
			var top := r.size.y * 0.28
			ci.draw_colored_polygon(PackedVector2Array([r.position + Vector2(0, top), r.position + Vector2(r.size.x, top), r.end - Vector2(r.size.x * 0.12, 0), Vector2(r.position.x + r.size.x * 0.12, r.end.y)]), Color("#9aa3a6"))
			_wavy(ci, Vector2(r.position.x + 4, r.position.y + top + 6), r.size.x - 8, Color("#d8ecf4"))
		"post":
			ci.draw_rect(r, Color("#2b241f"))
			if r.position.y < 20:
				ci.draw_rect(Rect2(r.position + Vector2(-6, -4), Vector2(r.size.x + 12, 22)), Color("#d9d6c4", 0.7))   # misted lamp glass
		"ring":
			var rr := minf(r.size.x, r.size.y) * 0.45
			ci.draw_arc(c, rr * 0.72, 0, TAU, 32, Color("#e8e3d6"), rr * 0.5)
			for k in 4:
				var a := TAU * k / 4.0 + 0.4
				ci.draw_arc(c, rr * 0.72, a, a + 0.5, 6, Color("#c0442e"), rr * 0.5)
		"coil":
			for k in 4:
				ci.draw_arc(c, minf(r.size.x, r.size.y) * (0.15 + 0.1 * k), 0, TAU, 24, Color("#7b6544"), 6.0)
		"tarp_box":
			ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.3), r.size * Vector2(1, 0.7)), Color("#5b4a35"))
			ci.draw_rect(Rect2(r.position + Vector2(-6, r.size.y * 0.15), Vector2(r.size.x + 12, r.size.y * 0.45)), Color("#1f2a24"))
		"souwester":
			ci.draw_circle(c, r.size.y * 0.35, Color("#7a6324"))
			ci.draw_arc(c + Vector2(0, r.size.y * 0.1), r.size.x * 0.48, 0.2, PI - 0.2, 12, Color("#7a6324"), 8.0)
		"rod":
			ci.draw_line(Vector2(r.position.x, r.end.y), Vector2(r.end.x + 30, r.position.y), Color("#8a6a3e"), 4.0)
			ci.draw_circle(Vector2(r.position.x + 6, r.end.y - 30), 8, Color("#555"))
		"puddle":
			var pts := PackedVector2Array()
			for i in 24:
				var a := TAU * i / 24.0
				pts.append(c + Vector2(cos(a) * r.size.x * (0.42 + 0.05 * sin(a * 3.0)), sin(a) * r.size.y * 0.22))
			ci.draw_colored_polygon(pts, Color("#8fa9b6"))
			ci.draw_line(c + Vector2(-r.size.x * 0.15, -4), c + Vector2(r.size.x * 0.1, -8), Color(1, 1, 1, 0.8), 4.0)
		"leaf":
			Silhouettes.leaf(ci, c, minf(r.size.x, r.size.y) * 0.36, Color("#b5482a") if int(c.x) % 2 == 0 else Color("#c9a02f"), true)
		"hat":
			ci.draw_circle(c + Vector2(0, r.size.y * 0.12), r.size.x * 0.46, Color("#4b4038"))
			ci.draw_circle(c + Vector2(0, r.size.y * 0.05), r.size.x * 0.24, Color("#5a4c42"))
			ci.draw_arc(c + Vector2(0, r.size.y * 0.05), r.size.x * 0.26, 0, TAU, 24, Color("#2a201a"), 5.0)
		"coat":
			ci.draw_rect(r, Color("#5c6266"))
			ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.45), Vector2(r.size.x, 10)), Color("#43494c"))   # belt
			for k in 14:
				var x := r.position.x + 8 + k * (r.size.x - 16) / 13.0
				ci.draw_line(Vector2(x, r.position.y + 6), Vector2(x + 3, r.position.y + 14), Color("#9aa2a6"), 2.0)   # dry nap
		"hem":
			var band := Rect2(r.position, Vector2(r.size.x, r.size.y * 0.38))
			ci.draw_rect(band, Color("#3a3f42"))
			var pts2 := PackedVector2Array()
			for i in 13:
				pts2.append(Vector2(band.position.x + band.size.x * i / 12.0, band.position.y + 3 + (i % 3) * 4))
			ci.draw_polyline(pts2, Color("#2c3134"), 3.0)
		"gull":
			ci.draw_circle(c, r.size.y * 0.3, Color("#eeeeea"))
			ci.draw_line(c, c + Vector2(r.size.x * 0.45, -r.size.y * 0.2), Color("#eeeeea"), 8.0)
		"feather":
			var a2 := c - Vector2(r.size.x * 0.4, -r.size.y * 0.1)
			var b2 := c + Vector2(r.size.x * 0.4, -r.size.y * 0.1)
			ci.draw_line(a2, b2, Color("#c9c9c4"), r.size.y * 0.16)
			ci.draw_line(a2, b2, Color("#777"), 2.0)


func _wavy(ci: CanvasItem, p: Vector2, w: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 13:
		pts.append(p + Vector2(w * i / 12.0, sin(i * 1.4) * 3.0))
	ci.draw_polyline(pts, col, 3.0)
