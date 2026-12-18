class_name Zone8DocPicture
extends Control
## A zone-8 document whose point is a picture (DocumentView): the office calendar with the inks of the marks
## (DOC-SEC-CALENDAR, builder sec_calendar) or the bottoms of the music boxes (DOC-MUS-PLATE, builder mus_boxes) —
## drawn by Zone8Snaps from the values of the level.

var kind := ""
var level := "normal"


func setup(builder: String, lvl: String) -> Zone8DocPicture:
	kind = builder
	level = lvl
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(0, 460 if kind == "sec_calendar" else 66 * 7 + 10)
	resized.connect(queue_redraw)
	return self


static func handles(builder: String) -> bool:
	return builder in ["sec_calendar", "mus_boxes"]


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var h := 0.0
	if kind == "sec_calendar":
		h = Zone8Snaps.calendar(self, Game.data, level, r)
	elif kind == "mus_boxes":
		h = Zone8Snaps.boxes(self, Game.data, level, r)
	if h > 0.0 and absf(h + 10.0 - custom_minimum_size.y) > 1.0:
		set_deferred("custom_minimum_size", Vector2(0, h + 10.0))
