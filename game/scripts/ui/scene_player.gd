class_name ScenePlayer
extends Overlay
## A short scene without choices (zone 2: the entry into the house DLG-HALL-001…008, Felix coming out FELIX_OUT):
## the lines in the dialogue plate with portraits over the dimmed panorama; a tap goes on; «Пропустить» (skippable)
## ends the scene at once — the caller then grants everything the scene gives (spec 1.2 п. 4).

signal finished(skipped: bool)

var lines: Array = []
var frames: Array = []              # zone 4: still frames [{frame, lines}] — the picture of the line on screen
var skippable := true
var box: DialogueBox
var _done := false
var _pic: TextureRect
var _sounded := {}                  # frame → its sound already played


func setup(line_ids: Array, can_skip: bool = true) -> ScenePlayer:
	lines = line_ids.duplicate()
	skippable = can_skip
	return self


## Zone 4 (slice-04-spec 2.1, 9.5): a scene over still frames (supper, Night 1) — [{frame, lines}]; the frame of the
## line on screen is shown (a dark plate while the picture is not painted).
func setup_frames(frame_list: Array, can_skip: bool = true) -> ScenePlayer:
	frames = frame_list.duplicate(true)
	lines = []
	for f in frames:
		lines.append_array(Array(f.get("lines", [])))
	skippable = can_skip
	return self


func _frame_of(line_id: String) -> String:
	for f in frames:
		if Array(f.get("lines", [])).has(line_id):
			return str(f.get("frame", ""))
	return ""


func _show_frame(name: String) -> void:
	if _pic == null or name == "":
		return
	_pic.texture = Game.data.texture("cu", name)
	_pic.set_meta("frame", name)
	for f in frames:                    # zone 4: a frame's own sound (Night 1: the hall clock strikes three), once
		if str(f.get("frame", "")) == name and str(f.get("sound", "")) != "" and not _sounded.has(name):
			_sounded[name] = true
			Audio.play(str(f["sound"]))


func _ready() -> void:
	if not frames.is_empty():
		var plate := ColorRect.new()
		plate.color = UiKit.LAKE_DUSK.darkened(0.5)
		UiKit.full_rect(plate)
		add_child(plate)
		_pic = TextureRect.new()
		UiKit.full_rect(_pic)
		_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_pic)
		_show_frame(str(frames[0].get("frame", "")))
	add_child(UiKit.dim_layer(0.25))
	box = DialogueBox.new()
	add_child(box)
	box.finished.connect(func() -> void: _end(false))
	if skippable:
		var b := UiKit.button(Game.t("intro.skip"), 300)
		b.anchor_left = 1.0; b.anchor_right = 1.0
		b.offset_left = -324; b.offset_right = -24; b.offset_top = 24; b.offset_bottom = 24 + UiKit.BIG_TAP
		b.pressed.connect(skip)
		add_child(b)
		box.move_log_button(-340.0)        # «Журнал реплик» steps left of «Пропустить» (they overlapped)
	if not frames.is_empty():
		box.line_shown.connect(func(id: String) -> void: _show_frame(_frame_of(id)))
	box.play(lines, "portraits")


func skip() -> void:
	for ln in lines:
		if not Game.state.has("line." + str(ln)):
			Game.state.note_line(str(ln))
	_end(true)


func _end(skipped: bool) -> void:
	if _done:
		return
	_done = true
	Audio.stop_voice()
	finished.emit(skipped)
	close()


func on_back() -> bool:
	if skippable:
		skip()
	return true
