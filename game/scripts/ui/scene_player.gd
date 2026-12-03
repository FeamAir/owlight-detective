class_name ScenePlayer
extends Overlay
## A short scene without choices (zone 2: the entry into the house DLG-HALL-001…008, Felix coming out FELIX_OUT):
## the lines in the dialogue plate with portraits over the dimmed panorama; a tap goes on; «Пропустить» (skippable)
## ends the scene at once — the caller then grants everything the scene gives (spec 1.2 п. 4).

signal finished(skipped: bool)

var lines: Array = []
var skippable := true
var box: DialogueBox
var _done := false


func setup(line_ids: Array, can_skip: bool = true) -> ScenePlayer:
	lines = line_ids.duplicate()
	skippable = can_skip
	return self


func _ready() -> void:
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
