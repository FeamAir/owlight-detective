class_name IntroPlayer
extends Control
## Intro slideshow EV-INTRO (круглый стол 29.11 решение 1; writer.md 1.2, designer.md 6): 7 slides, ~30 s, playing
## by itself to one theme (music/intro_theme + the slide sounds bed sfx/intro_sfx_bed mixed on the same timeline, so
## the sounds are always at the cue timecodes of intro_theme.cues.json). A tap goes to the next slide at once with a
## 0.15 s crossfade (picture and both tracks seek together); the owl's base stays ≥ 2.5 s (min_seconds, LL-1).
## «Пропустить» is always on screen: a 0.8 s fade, and everything the slides give is given (Game.grant_intro:
## the letter, the owl, its snapshot, the lines — S-01 opens by DLG-INTRO-028). One postcard shader over all slides.
## The old linear gate conversation is gone: the talk with Martha is in the world (people/npcs.yaml dialogs.GATE).
## A voiced line is said to the end (owner 04.12): the next line and the next slide wait for its voice (its real length,
## + VOICE_GAP_S); meanwhile the theme loops the slide's own cue and the slides bed hushes. Without a voice — the old
## timing by the slide's seconds.

signal finished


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
var _badge: Label
var _vig: TextureRect             # the soft darkening under the text
var _block: VBoxContainer         # titles and phrases of the slide
var _phrases: Dictionary = {}     # line id → RichTextLabel on this slide
var _stack: MarginContainer       # speech and thought phrases lie one over another here: a dissolve, no jump
var _fonts: Dictionary = {}
var _align := HORIZONTAL_ALIGNMENT_CENTER
var text_at := "bottom"           # tests
var _skip: Button
var _fade: ColorRect
var _pending_jump := false
var _shown_lines := {}            # line id → time on the slide it appeared
var _debug_label: Label
var _pano_paths := {}             # vp → texture path (decoded in the background)
var _ev: Dictionary = {}
var _st := 0.0                    # seconds on the current slide (the slide may outlast its cue while a voice is said)
var _at: Array = []               # time on the slide each line begins (schedule)
var _len := 0.0                   # the current slide's length: its seconds, or longer to say its voice
var _hold := 0.0                  # time on the slide until which the voice now playing (+ the gap) holds things
var _overrun := false             # the slide outlasted its cue: the theme loops the cue, the bed is hushed

const VOICE_GAP_S := 0.5          # a pause after a voiced line before the next line or slide
const HOLD_SLACK_S := 1.5         # a voice that reports playing longer than its file (+ this) no longer holds the slide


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


const CREAM := Color("#F4E8CC")         # warm paper under a lamp (owner notes art-v3 п. 5)
const NAME_COL := Color("#E8B877")      # the speaker's name
const PHRASE_SIZE := 44                 # ≈ 22 sp: a book read on a phone
const FONT_DIR := "res://assets/fonts/pt_serif/"   # PT Serif, SIL OFL 1.1 (OFL.txt next to the fonts)


static func _font(file: String) -> Font:
	var p := FONT_DIR + file
	return load(p) as Font if ResourceLoader.exists(p) else ThemeDB.fallback_font


## A text of the intro: book serif, cream, a soft shadow — no outline, no plate (owner notes art-v3 п. 5).
func _book_label(size_px: int, font: Font, col: Color = CREAM) -> Label:
	var l := UiKit.label("", size_px, col)
	l.add_theme_font_override("font", font)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 3)
	l.add_theme_constant_override("shadow_outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _book_rich() -> RichTextLabel:
	var r := UiKit.rich(PHRASE_SIZE, CREAM)
	r.add_theme_font_override("normal_font", _fonts["regular"])
	r.add_theme_font_override("italics_font", _fonts["italic"])
	r.add_theme_font_override("bold_font", _fonts["bold"])
	r.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	r.add_theme_constant_override("shadow_offset_x", 2)
	r.add_theme_constant_override("shadow_offset_y", 3)
	r.add_theme_constant_override("shadow_outline_size", 10)
	r.add_theme_constant_override("line_separation", 6)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return r


func _build_ui() -> void:
	_fonts = {"regular": _font("PT_Serif-Web-Regular.ttf"), "italic": _font("PT_Serif-Web-Italic.ttf"),
		"bold": _font("PT_Serif-Web-Bold.ttf")}
	_ui = Control.new()
	UiKit.full_rect(_ui)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	# a soft darkening where the text stands (no hard plate): a gradient from the slide's text edge
	_vig = TextureRect.new()
	UiKit.full_rect(_vig)
	_vig.stretch_mode = TextureRect.STRETCH_SCALE
	_vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_vig)
	_block = VBoxContainer.new()
	_block.add_theme_constant_override("separation", 14)
	_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_block)
	_title = _book_label(UiKit.FONT_TITLE, _fonts["bold"])
	_block.add_child(_title)
	_sub = _book_label(UiKit.FONT_SUB + 4, _fonts["italic"], CREAM.darkened(0.06))
	_block.add_child(_sub)
	_stack = MarginContainer.new()
	_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_block.add_child(_stack)
	_badge = _book_label(UiKit.FONT_UI, _fonts["italic"], NAME_COL)
	_badge.anchor_left = 1.0; _badge.anchor_right = 1.0; _badge.anchor_top = 1.0; _badge.anchor_bottom = 1.0
	_badge.offset_left = -560; _badge.offset_right = -40; _badge.offset_top = -80; _badge.offset_bottom = -30
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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


## The text block and its darkening for the slide's text_at (events.yaml): bottom / left / top / right.
func _place_text(at: String) -> void:
	text_at = at
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0.78), Color(0, 0, 0, 0.42), Color(0, 0, 0, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 64
	var b := _block
	var al := HORIZONTAL_ALIGNMENT_LEFT
	match at:
		"bottom_left":
			gt.fill = GradientTexture2D.FILL_RADIAL
			gt.fill_from = Vector2(0.0, 1.0)
			gt.fill_to = Vector2(0.62, 0.35)
			b.anchor_left = 0.03; b.anchor_right = 0.32; b.anchor_top = 0.5; b.anchor_bottom = 1.0
			b.alignment = BoxContainer.ALIGNMENT_END
		"left", "right":
			var left := at == "left"
			gt.fill_from = Vector2(0.0 if left else 1.0, 0.5)
			gt.fill_to = Vector2(0.55 if left else 0.45, 0.5)
			b.anchor_left = 0.025 if left else 0.75; b.anchor_right = 0.25 if left else 0.975
			b.anchor_top = 0.18; b.anchor_bottom = 0.92
			b.alignment = BoxContainer.ALIGNMENT_CENTER
		"top":
			gt.fill_from = Vector2(0.5, 0.0)
			gt.fill_to = Vector2(0.5, 0.5)
			b.anchor_left = 0.06; b.anchor_right = 0.78; b.anchor_top = 0.0; b.anchor_bottom = 0.45
			b.alignment = BoxContainer.ALIGNMENT_BEGIN
		_:
			gt.fill_from = Vector2(0.5, 1.0)
			gt.fill_to = Vector2(0.5, 0.42)
			b.anchor_left = 0.08; b.anchor_right = 0.86; b.anchor_top = 0.45; b.anchor_bottom = 1.0
			b.alignment = BoxContainer.ALIGNMENT_END
			al = HORIZONTAL_ALIGNMENT_CENTER
	b.offset_left = 0; b.offset_right = 0; b.offset_top = 40 if at == "top" else 0; b.offset_bottom = -56 if at.begins_with("bottom") else 0
	_vig.texture = gt
	for l in [_title, _sub]:
		(l as Label).horizontal_alignment = al
	_align = al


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
	var shown := sl.duplicate()
	shown["seconds"] = _slide_len_for(sl)     # the push-in spans the slide as long as it really stays
	var nxt := IntroSlide.new().setup(shown, signs, tex)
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
	_st = 0.0
	_hold = 0.0
	_overrun = false
	var sc := schedule(sl, _voice_lengths(sl))
	_at = sc["at"]
	_len = float(sc["seconds"])
	_shown_lines.clear()
	for id in _phrases:
		(_phrases[id] as Node).queue_free()
	_phrases.clear()
	_title.text = ""
	_sub.text = ""
	_title.visible = false
	_sub.visible = false
	_stack.visible = false
	_badge.text = ""
	_place_text(str(sl.get("text_at", "bottom")))
	_vig.modulate.a = 0.0
	_set_debug_caption(sl)


## When each line of a slide begins and how long the slide stays: {at: [s…], seconds: s}. voice — seconds of each
## line's voice (0 — none). Lines spread over the slide's seconds as before; a voiced line holds the next line and the
## slide's end until it is said + gap. Pure: tests/test_npcs.gd checks it against the real voice files.
static func schedule(sl: Dictionary, voice: Array, gap: float = VOICE_GAP_S) -> Dictionary:
	var lines: Array = sl.get("lines", [])
	var secs := float(sl.get("seconds", 4.0))
	var at: Array = []
	var end := secs
	var free_from := 0.0
	for k in lines.size():
		var t := maxf(0.4 + k * (secs - 0.6) / lines.size(), free_from)
		at.append(t)
		free_from = t
		var d := float(voice[k]) if k < voice.size() else 0.0
		if d > 0.0:
			free_from = t + d + gap
			end = maxf(end, free_from)
	return {"at": at, "seconds": end}


## Seconds of the voice of each line of a slide as it will sound now (language, voice on/off); letters are not voiced.
func _voice_lengths(sl: Dictionary) -> Array:
	var out: Array = []
	for id in sl.get("lines", []):
		var silent := str(Game.data.line(str(id)).get("style", "speech")) == "letter"
		out.append(0.0 if silent else Audio.line_length(str(id)))
	return out


func _slide_len_for(sl: Dictionary) -> float:
	return float(schedule(sl, _voice_lengths(sl))["seconds"])


## Seconds on the current slide.
func slide_time() -> float:
	return _st if index >= 0 else 0.0


func _process(delta: float) -> void:
	if done or index < 0:
		return
	_st += delta
	var sl: Dictionary = slides[index]
	var st := _st
	var cue := maxf(float(sl.get("seconds", 4.0)), 0.1)
	if Audio.voice_playing():
		_hold = minf(st + VOICE_GAP_S, _len + HOLD_SLACK_S)
	if st < cue:
		elapsed = float(_starts[index]) + st
	else:
		# the slide waits for its voice: the theme stays in this slide's cue (a loop), the slide sounds hush
		if not _overrun:
			_overrun = true
			Audio.fade_track("bed", -60.0, 0.4)
		var pos := fmod(st, cue)
		if float(_starts[index]) + pos < elapsed - 0.001:
			Audio.seek_track("music", float(_starts[index]), float(_ev.get("tap_crossfade_s", 0.15)))
		elapsed = float(_starts[index]) + pos
	if _pending_jump and st >= float(sl.get("min_seconds", 0.0)):
		_pending_jump = false
		_jump_next()
		return
	if st >= maxf(_len, _hold) and _shown_lines.size() >= _voiced_count(sl):
		if index + 1 >= slides.size():
			_finish()
		else:
			if _overrun:          # back on the theme's timeline: the next slide starts at its cue
				var to := float(_starts[index + 1])
				elapsed = to
				var xf := float(_ev.get("dissolve_s", 0.6))
				Audio.seek_track("music", to, xf)
				Audio.seek_track("bed", to, xf)
			_go(index + 1, float(_ev.get("dissolve_s", 0.6)))
		return
	_update_texts(sl, st)


## Lines of the slide (all must have begun before the slide ends).
func _voiced_count(sl: Dictionary) -> int:
	return (sl.get("lines", []) as Array).size()


## Owner notes art-v3 п. 5: every phrase appears whole — a calm fade-in over text_fade_s (0.6–0.8 s) at the moment its
## voice starts; no shimmer, no letter-by-letter. Titles at 0 and 1.5 s; lines spread over the slide. The letter's lines
## stay one under another; a new speech or thought dissolves the one before it. The darkening comes up with the text.
func fade_in(st: float, at: float) -> float:
	var x := clampf((st - at) / maxf(float(_ev.get("text_fade_s", 0.7)), 0.01), 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _update_texts(sl: Dictionary, st: float) -> void:
	var titles: Array = sl.get("titles", [])
	var first_at := INF
	if titles.size() > 0:
		_title.text = Game.t(str(titles[0]))
		_title.visible = true
		_title.modulate.a = fade_in(st, 0.0)
		first_at = 0.0
	if titles.size() > 1 and st >= 1.5:
		_sub.text = Game.t(str(titles[1]))
		_sub.visible = true
		_sub.modulate.a = fade_in(st, 1.5)
	var lines: Array = sl.get("lines", [])
	var secs := float(sl.get("seconds", 4.0))
	if _at.size() != lines.size():
		_at = schedule(sl, [])["at"]
	var times: Array = _at
	if not times.is_empty():
		first_at = minf(first_at, times[0])
	for k in lines.size():
		var id := str(lines[k])
		var at: float = times[k]
		if st < at:
			continue
		var ln := Game.data.line(id)
		var style := str(ln.get("style", "speech"))
		if not _shown_lines.has(id):
			if st < _hold and style != "letter":
				continue              # the voice before it is still being said (or its pause)
			if st - at > 0.05 and _hold > 0.0:
				# it waited for the voice before it: this line and the ones after it move on by as much
				var late := st - at
				for j in range(k, times.size()):
					times[j] = float(times[j]) + late
				_len += late
				at = times[k]
			_shown_lines[id] = at
			if style != "letter":
				Audio.play_line(id)
			var r := _book_rich()
			r.horizontal_alignment = _align
			var body := UiKit.escape_bb(Game.line(id))
			if style == "letter" or style == "thought":
				r.text = "[i]%s[/i]" % body
			else:
				r.text = "[color=#%s]%s:[/color] %s" % [NAME_COL.to_html(false), Game.speaker_name(id), body]
			if style == "letter":
				_block.add_child(r)       # the letter's lines stand one under another
			else:
				if "vertical_alignment" in r:
					r.set("vertical_alignment", VERTICAL_ALIGNMENT_BOTTOM if text_at.begins_with("bottom") else VERTICAL_ALIGNMENT_CENTER)
				_stack.add_child(r)
				_stack.visible = true
			_phrases[id] = r
		var a := fade_in(st, at)
		# a speech or thought gives way to the next phrase (a soft dissolve); the letter's lines stay
		if style != "letter" and k + 1 < lines.size() and st >= times[k + 1]:
			a = 1.0 - fade_in(st, times[k + 1])
		(_phrases[id] as Control).modulate.a = a
	_vig.modulate.a = fade_in(st, first_at) if first_at < INF else 0.0
	if sl.get("badge") != null and st >= secs * 0.7:
		_badge.text = "✎ " + Game.t(str(sl["badge"]))
		_badge.modulate.a = fade_in(st, secs * 0.7)


## The words on screen now (tests): titles and every phrase that has begun to show.
func shown_text() -> String:
	var parts: Array = []
	for l in [_title, _sub]:
		if (l as Label).visible and (l as Label).text != "":
			parts.append((l as Label).text)
	for id in _phrases:
		parts.append((_phrases[id] as RichTextLabel).get_parsed_text())
	return "\n".join(parts)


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
