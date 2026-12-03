class_name PortraitView
extends Control
## A speaker's portrait in a dialog (дизайн 3.9, owner notes art v1 п. 4). The painted picture when there is one
## (DialogueBox.portrait_texture: res://assets/portraits/<portrait>_<emotion>.png → <portrait>_<default>.png →
## <portrait>.png; transparent PNG, bust or half-body, painted facing the middle of the screen from its side — never
## mirrored), else the draft VectorPortrait. The picture keeps its aspect and stands on the bottom edge of this slot,
## centred in it: no circle crop, no stretching; the head stays in the upper part, above the text plate.
## The listener is dimmed 40 % (set_lit).

const DIM := 0.6

var speaker := ""
var emotion := ""
var lit := true
var _pic: TextureRect
var _vec: VectorPortrait


func _init(sp: String = "", emo: String = "") -> void:
	speaker = sp
	emotion = emo
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_pic = TextureRect.new()
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_SCALE
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pic)
	_vec = VectorPortrait.new(speaker)
	UiKit.full_rect(_vec)
	add_child(_vec)
	resized.connect(_layout)
	show_speaker(speaker, emotion)


## Shows this speaker with this emotion (the picture of the emotion, else the default one, else the vector draft).
func show_speaker(sp: String, emo: String = "") -> void:
	speaker = sp
	emotion = emo
	if _pic == null:
		return
	var tex := DialogueBox.portrait_texture(sp, emo)
	_pic.texture = tex
	_pic.visible = tex != null
	_vec.speaker = sp
	_vec.visible = tex == null
	_vec.queue_redraw()
	_layout()


## True when the painted picture is shown (not the vector draft).
func has_picture() -> bool:
	return _pic != null and _pic.texture != null


## Screen rect of the shown portrait (the picture at its aspect, or the whole slot for the draft) — tests, layout.
func shown_rect() -> Rect2:
	if has_picture():
		return Rect2(global_position + _pic.position, _pic.size)
	return get_global_rect()


func set_lit(on: bool) -> void:
	lit = on
	modulate = Color(1, 1, 1) if on else Color(DIM, DIM, DIM)      # the vector draft keeps lit = true: dimmed once


func _layout() -> void:
	if _pic == null or _pic.texture == null or size.y <= 0.0:
		return
	var ts := _pic.texture.get_size()
	var h := size.y
	var w := h * ts.x / maxf(ts.y, 1.0)
	if w > size.x:
		w = size.x
		h = w * ts.y / maxf(ts.x, 1.0)
	_pic.size = Vector2(w, h)
	_pic.position = Vector2((size.x - w) * 0.5, size.y - h)
