class_name IntroPlayer
extends Control
## Intro slideshow EV-INTRO (круглый стол 29.11 решение 1; writer.md 1.2, designer.md 6): 7 slides, ~30 s, playing
## by itself to one theme (music/intro_theme + the slide sounds bed sfx/intro_sfx_bed mixed on the same timeline, so
## the sounds are always at the cue timecodes of intro_theme.cues.json). A tap goes to the next slide at once with a
## 0.15 s crossfade (picture and both tracks seek together); the owl's base stays ≥ 2.5 s (min_seconds, LL-1).
## «Пропустить» is always on screen: a 0.8 s fade, and everything the slides give is given (Game.grant_intro:
## the letter, the owl, its snapshot, the lines — S-01 opens by DLG-INTRO-028). One postcard shader over all slides.
## The old linear gate conversation is gone: the talk with Martha is in the world (people/npcs.yaml dialogs.GATE).

signal finished

const HAND_CPS := 26.0            # handwriting appears at ~26 chars/s

var slides: Array = []
var index := -1                   # current slide
var elapsed := 0.0                # seconds on the intro timeline (= position of the theme)
var slide_id := ""                # S1…S7 — tests and the debug caption
var skipped := false
var done := false

var _starts: Array = []           # timeline start of each slide
var _total := 0.0
var _stage: Control               # slide pictures (under the postcard shader)
var _post: ColorRect
var _cur: IntroSlide
var _ui: Control                  # titles, lines, badge — over the shader
var _title: Label
var _sub: Label
var _caption: RichTextLabel
var _hand: Label
var _badge: Label
var _skip: Button
var _fade: ColorRect
var _pending_jump := false
var _shown_lines := {}            # line id → time on the slide it appeared
var _debug_label: Label
var _hand_font: FontVariation
var _pano_paths := {}             # vp → texture path (decoded in the background)
var _ev: Dictionary = {}


func _ready() -> void:
	UiKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_ev = Game.data.event("EV-INTRO")
	slides = _ev.get("slides", [])
	var acc := 0.0
	for sl in slides:
		_starts.append(acc)
		acc += float(sl.get("seconds", 4.0))
	_total = acc
	_hand_font = FontVariation.new()
	_hand_font.base_font = ThemeDB.fallback_font
	_hand_font.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.28, 1), Vector2.ZERO)   # slanted «hand»
	_hand_font.variation_embolden = 0.3
	# the panoramas of the vista slides decode in the background while the first slides play
	for sl in slides:
		var vs: Dictionary = sl.get("vista", {})
		if not vs.is_empty():
			var p := Game.data.texture_path("pano", str(Game.data.viewpoint(str(vs["vp"])).get("panorama", "")))
			if p != "":
				_pano_paths[str(vs["vp"])] = p
				ResourceLoader.load_threaded_request(p)
	_stage = Control.new()
	UiKit.full_rect(_stage)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	var copy := BackBufferCopy.new()            # the screen as drawn up to here (relief layers in a slide copy it earlier)
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)
	_post = ColorRect.new()
	UiKit.full_rect(_post)
	_post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://scripts/ui/postcard.gdshader")
	_post.material = mat
	add_child(_post)
	_build_ui()
	for it in _ev.get("give_at_start", []):
		Game.state.give(it)
	Audio.set_screen("intro:slides")
	Audio.play_track("music", str(_ev.get("music", "music/intro_theme")), 0.0, "Music", 0.0)
	Audio.play_track("bed", str(_ev.get("bed", "sfx/intro_sfx_bed")), 0.0, "SFX", -2.0)
	_go(0, float(_ev.get("dissolve_s", 0.6)))


func _build_ui() -> void:
	_ui = Control.new()
	UiKit.full_rect(_ui)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	_title = UiKit.label("", UiKit.FONT_TITLE, UiKit.IVORY)
	_title.anchor_left = 0.03; _title.anchor_right = 0.79; _title.offset_top = 40; _title.offset_bottom = 130    # left of «Пропустить»
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_color_override("font_outline_color", UiKit.INK)
	_title.add_theme_constant_override("outline_size", 12)
	_ui.add_child(_title)
	_sub = UiKit.label("", UiKit.FONT_SUB, UiKit.LAMP)
	_sub.anchor_left = 0.03; _sub.anchor_right = 0.79; _sub.offset_top = 132; _sub.offset_bottom = 190
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.add_theme_color_override("font_outline_color", UiKit.INK)
	_sub.add_theme_constant_override("outline_size", 10)
	_ui.add_child(_sub)
	_hand = UiKit.label("", 50, UiKit.INK)
	_hand.add_theme_font_override("font", _hand_font)
	_hand.anchor_left = 0.24; _hand.anchor_right = 0.78; _hand.anchor_top = 0.2; _hand.anchor_bottom = 0.75
	_hand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ui.add_child(_hand)
	var plate := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiKit.LAKE_DUSK, 0.82)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 28; sb.content_margin_right = 28; sb.content_margin_top = 12; sb.content_margin_bottom = 12
	plate.add_theme_stylebox_override("panel", sb)
	plate.anchor_left = 0.15; plate.anchor_right = 0.85; plate.anchor_top = 1.0; plate.anchor_bottom = 1.0
	plate.offset_top = -170; plate.offset_bottom = -40
	plate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption = UiKit.rich(UiKit.FONT_SUB)
	plate.add_child(_caption)
	plate.visible = false
	_ui.add_child(plate)
	_badge = UiKit.label("", UiKit.FONT_UI, UiKit.LAMP)
	_badge.anchor_left = 0.0; _badge.anchor_top = 1.0; _badge.anchor_bottom = 1.0
	_badge.offset_left = 40; _badge.offset_right = 700; _badge.offset_top = -80; _badge.offset_bottom = -30
	_badge.add_theme_color_override("font_outline_color", UiKit.INK)
	_badge.add_theme_constant_override("outline_size", 8)
	_ui.add_child(_badge)
	_skip = UiKit.button(Game.t(str(_ev.get("skip_key", "intro.skip"))), 260)
	_skip.anchor_left = 1.0; _skip.anchor_right = 1.0
	_skip.offset_left = -300; _skip.offset_right = -40; _skip.offset_top = 28; _skip.offset_bottom = 28 + UiKit.TAP
	_skip.pressed.connect(skip)
	_ui.add_child(_skip)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	UiKit.full_rect(_fade)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)          # over everything; ignores touches, so «Пропустить» stays pressable


func caption_plate() -> PanelContainer:
	return _caption.get_parent()


## Starts slide i with a crossfade of `xfade` seconds; gives what the slide gives.
func _go(i: int, xfade: float) -> void:
	if i >= slides.size():
		_finish()
		return
	index = i
	var sl: Dictionary = slides[i]
	slide_id = str(sl.get("id", ""))
	Audio.stop_voice()
	Game.grant_slide(Game.state, sl)
	var tex: Texture2D = null
	var vs: Dictionary = sl.get("vista", {})
	if not vs.is_empty() and _pano_paths.has(str(vs["vp"])):
		tex = ResourceLoader.load_threaded_get(_pano_paths[str(vs["vp"])]) as Texture2D
		_pano_paths.erase(str(vs["vp"]))
	var signs: Array = Game.data.values("IT-OWL", Game.state.difficulty).get("owl_base_signs", [])
	var nxt := IntroSlide.new().setup(sl, signs, tex)
	nxt.modulate.a = 0.0
	_stage.add_child(nxt)
	var old := _cur
	_cur = nxt
	var tw := create_tween()
	tw.tween_property(nxt, "modulate:a", 1.0, maxf(xfade, 0.01))
	if old:
		tw.tween_callback(old.queue_free)
	var tones := {"sepia": [Vector3(1.0, 0.85, 0.62), 0.55], "dusk": [Vector3(0.95, 0.82, 0.7), 0.45], "cold": [Vector3(0.78, 0.88, 0.95), 0.4]}
	var tn: Array = tones.get(str(sl.get("tone", "sepia")), tones["sepia"])
	var mat := _post.material as ShaderMaterial
	mat.set_shader_parameter("tint", tn[0])
	# round 4: realistic pictures (and the painted panoramas) keep their tones — no posterizing or ink hatching, a
	# lighter tone; the full postcard look stays for a slide still drawn in code
	var real := nxt.realistic()
	mat.set_shader_parameter("tint_amount", float(tn[1]) * (0.4 if real else 1.0))
	mat.set_shader_parameter("levels", 255.0 if real else 6.0)
	mat.set_shader_parameter("hatch_amount", 0.0 if real else 0.5)
	mat.set_shader_parameter("grain", 0.03 if real else 0.05)
	_shown_lines.clear()
	_title.text = ""
	_sub.text = ""
	_hand.text = ""
	_badge.text = ""
	caption_plate().visible = false
	_set_debug_caption(sl)


## Seconds on the current slide.
func slide_time() -> float:
	return elapsed - float(_starts[index]) if index >= 0 else 0.0


func _process(delta: float) -> void:
	if done or index < 0:
		return
	elapsed += delta
	var sl: Dictionary = slides[index]
	var st := slide_time()
	if _pending_jump and st >= float(sl.get("min_seconds", 0.0)):
		_pending_jump = false
		_jump_next()
		return
	if elapsed >= float(_starts[index]) + float(sl.get("seconds", 4.0)):
		if index + 1 >= slides.size():
			_finish()
		else:
			_go(index + 1, float(_ev.get("dissolve_s", 0.6)))
		return
	_update_texts(sl, st)


## Titles (the second 1.5 s later), lines spread over the slide: letters in handwriting appearing, speech and thoughts
## on the subtitle plate (voice if there is a file); the «saved to notebook» badge after the letter.
func _update_texts(sl: Dictionary, st: float) -> void:
	var titles: Array = sl.get("titles", [])
	if titles.size() > 0:
		_title.text = Game.t(str(titles[0]))
		_title.modulate.a = clampf(st / 0.4, 0.0, 1.0)
	if titles.size() > 1 and st >= 1.5:
		_sub.text = Game.t(str(titles[1]))
		_sub.modulate.a = clampf((st - 1.5) / 0.4, 0.0, 1.0)
	var lines: Array = sl.get("lines", [])
	var secs := float(sl.get("seconds", 4.0))
	var hand := ""
	for k in lines.size():
		var id := str(lines[k])
		var at := 0.4 + k * (secs - 0.6) / lines.size()
		if st < at:
			continue
		if not _shown_lines.has(id):
			_shown_lines[id] = st
			var ln := Game.data.line(id)
			if ln.get("style") != "letter":
				Audio.play_line(id)
		var ln2 := Game.data.line(id)
		var text := Game.line(id)
		if ln2.get("style") == "letter":
			var n := int((st - float(_shown_lines[id])) * HAND_CPS)
			hand += ("\n\n" if hand != "" else "") + text.substr(0, mini(n, text.length()))
		else:
			var body := UiKit.escape_bb(text)
			if ln2.get("style") == "thought":
				_caption.text = "[i]%s[/i]" % body
			else:
				_caption.text = "[color=#F2C98A]%s:[/color] %s" % [Game.speaker_name(id), body]
			caption_plate().visible = true
	_hand.text = hand
	# S4: Clara writes in the notebook at the bottom right; the letter is in the middle of the sheet
	if slide_id == "S4":
		_hand.anchor_left = 0.51; _hand.anchor_right = 0.85; _hand.anchor_top = 0.72; _hand.anchor_bottom = 0.96
		_hand.add_theme_font_size_override("font_size", 38)
	else:
		_hand.anchor_left = 0.26; _hand.anchor_right = 0.78; _hand.anchor_top = 0.18; _hand.anchor_bottom = 0.78
		_hand.add_theme_font_size_override("font_size", 54)
	if sl.get("badge") != null and st >= secs * 0.7:
		_badge.text = "✎ " + Game.t(str(sl["badge"]))


## Tap: the next slide now (0.15 s crossfade, the tracks seek with it); on the owl's base not before min_seconds.
func tap() -> void:
	if done:
		return
	var sl: Dictionary = slides[index]
	if slide_time() < float(sl.get("min_seconds", 0.0)):
		_pending_jump = true
		return
	_jump_next()


func _jump_next() -> void:
	if index + 1 >= slides.size():
		_finish()
		return
	var to := float(_starts[index + 1])
	elapsed = to
	var xf := float(_ev.get("tap_crossfade_s", 0.15))
	Audio.seek_track("music", to, xf)
	Audio.seek_track("bed", to, xf)
	_go(index + 1, xf)


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		accept_event()
		tap()


## «Пропустить»: everything the slides give, 0.8 s fade of the picture and the music, then the game.
func skip() -> void:
	if done:
		return
	skipped = true
	done = true
	Game.grant_intro(Game.state)
	var secs := float(_ev.get("skip_fade_s", 0.8))
	Audio.stop_track("music", secs)
	Audio.stop_track("bed", secs)
	Audio.stop_voice()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, secs)
	await tw.finished
	finished.emit()


func _finish() -> void:
	if done:
		return
	done = true
	Game.grant_intro(Game.state)
	Audio.stop_track("bed", 1.0)
	Audio.stop_track("music", 2.0)       # the held chord fades into the gate panorama
	finished.emit()


## Owner build with the debug overlay on: which slide this is.
func _set_debug_caption(sl: Dictionary) -> void:
	if not Game.debug_overlay_on():
		if _debug_label:
			_debug_label.visible = false
		return
	if _debug_label == null:
		_debug_label = UiKit.label("", UiKit.FONT_UI - 8, Color(1, 1, 0.7))
		_debug_label.position = Vector2(24, 16)
		_debug_label.size = Vector2(1100, 40)
		_debug_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ui.add_child(_debug_label)
	_debug_label.text = "intro %s · %s · %.1f s" % [sl.get("id", ""), sl.get("art", ""), float(sl.get("seconds", 0))]
	_debug_label.visible = true


## Collect the background loads that were not used (skip before the vista slides) so nothing is left in flight.
func _exit_tree() -> void:
	for vp in _pano_paths:
		ResourceLoader.load_threaded_get(_pano_paths[vp])
	_pano_paths.clear()


func on_back() -> void:
	skip()      # Android Back on the intro = «Пропустить»
