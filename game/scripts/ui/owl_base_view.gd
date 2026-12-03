class_name OwlBaseView
extends Control
## The owl's wooden base as a picture (assets/items/owl_base.png, art round 3) with its signs carved into the wood:
## SignDraw.relief on a ReliefLayer — the painted carvings (assets/signs/relief_<sign>_prominent.png) when they exist,
## the engine relief otherwise. Signs from values IT-OWL.owl_base_signs (LL-1 source), clockwise from the top.
## Used when examining the owl (ItemInspect), on intro slide S3 (turning over: `squash` 0…1) and for the notebook
## snapshot SNAP-OWL-BASE (SnapshotView).

const TEX_PATH := "res://assets/items/owl_base.png"
const DISC := 0.97          # radius of the wooden disc in the picture, of half its side
const RING := 0.6           # sign centres, of the disc radius (as the engine drawing had: 140 of 230)
const SIGN := 0.24          # sign size (SignDraw r), of the disc radius

var signs: Array = []
var squash := 1.0           # vertical scale of the disc (1 — seen from below; the signs show only then)
var _tex: Texture2D
var _relief: ReliefLayer


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex = load(TEX_PATH) as Texture2D if ResourceLoader.exists(TEX_PATH) else null


func setup(sign_ids: Array) -> OwlBaseView:
	signs = sign_ids
	return self


func _ready() -> void:
	_relief = ReliefLayer.add_to(self)
	_relief.draw.connect(_draw_signs)
	resized.connect(redraw)


func redraw() -> void:
	queue_redraw()
	if _relief:
		_relief.queue_redraw()


func set_squash(k: float) -> void:
	if not is_equal_approx(k, squash):
		squash = k
		redraw()


## The disc's rect inside the view (square side × squash, centred).
func disc_rect() -> Rect2:
	var side := minf(size.x, size.y)
	var sz := Vector2(side, side * clampf(squash, 0.02, 1.0))
	return Rect2((size - sz) * 0.5, sz)


func centre() -> Vector2:
	return size * 0.5


func radius() -> float:
	return minf(size.x, size.y) * 0.5 * DISC


## Centre of sign i (clockwise from the top).
func sign_pos(i: int) -> Vector2:
	var a := -PI / 2.0 + TAU * i / maxf(1.0, signs.size())
	return centre() + Vector2(cos(a), sin(a)) * radius() * RING


func _draw() -> void:
	var r := disc_rect()
	if _tex:
		draw_texture_rect(_tex, r, false)
	else:
		draw_set_transform(centre(), 0.0, Vector2(1.0, r.size.y / maxf(r.size.x, 1.0)))
		draw_circle(Vector2.ZERO, radius(), Color(0.45, 0.33, 0.2))
		draw_arc(Vector2.ZERO, radius(), 0, TAU, 64, UiKit.INK, 5.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_signs() -> void:
	if squash < 0.999:
		return
	for i in signs.size():
		SignDraw.relief(_relief, str(signs[i]), sign_pos(i), radius() * SIGN, "prominent", false)
