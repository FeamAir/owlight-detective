class_name ReliefLayer
extends Control
## A layer that relights the picture under it instead of painting over it (relief.gdshader): signs carved in the
## stone of a painted panorama or close-up (SignDraw.relief). Comes with its own BackBufferCopy placed just before
## it, so it reads the screen as drawn up to this point (not a copy taken earlier in the frame).
## Use ReliefLayer.add_to(parent) and draw on its `draw` signal.

const SHADER := preload("res://scripts/ui/relief.gdshader")

var copy: BackBufferCopy


func _init() -> void:
	UiKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = SHADER
	material = m


## A relief layer added to `parent` (after its current children), with its screen copy right before it.
static func add_to(parent: Node) -> ReliefLayer:
	var rl := ReliefLayer.new()
	rl.copy = BackBufferCopy.new()
	rl.copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	parent.add_child(rl.copy)
	parent.add_child(rl)
	return rl


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and copy != null:
		copy.visible = visible             # no screen copy while there is nothing to relight
