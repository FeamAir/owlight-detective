class_name ItemCard
extends Overlay
## Item card (owner 10.12: «предмет должен появляться перед экраном, будто она его взяла»): a thing tapped without a
## close-up of its own shows large in a brass frame over the dimmed panorama; its line runs as the usual subtitle
## (the strip above the bottom row while a window is open). A tap anywhere — or Back — closes it.
## Which taps get one and their pictures: world/item_cards.yaml → tools/cut_cards.py (assets/cu/auto/card_<HS>.jpg) →
## data_build (GameData.item_card). live: the thing is drawn by the engine (the hard-mode wall clock) — the card shows
## the panorama itself seen close, rectilinear, with everything drawn on it.

const FRAME := 6.0                      # brass border, px
const POP_TIME := 0.18

var hotspot := ""
var card: Dictionary = {}
var _src: PanoramaView                  # live card: the panorama of the screen (texture, decals)
var _frame: Panel
var _pic: TextureRect
var _live: PanoramaView
var _values: Control                   # ValueLayers over _pic (same rect)
var _aspect := 1.0
var _closing := false


func setup(hs_id: String, src_pano: PanoramaView = null) -> ItemCard:
	hotspot = hs_id
	card = Game.data.item_card(hs_id)
	_src = src_pano
	return self


## The picture shown (cut / own), null for a live card.
func picture() -> Texture2D:
	return _pic.texture if _pic != null else null


func is_live() -> bool:
	return _live != null


func _ready() -> void:
	var dim := UiKit.dim_layer(0.7)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE      # a tap anywhere reaches the card (_gui_input closes it)
	add_child(dim)
	_frame = Panel.new()
	var box := UiKit._box(UiKit.INK, UiKit.BRASS, int(FRAME), 0)
	box.set_corner_radius_all(10)
	box.shadow_color = Color(0, 0, 0, 0.6)
	box.shadow_size = 18
	_frame.add_theme_stylebox_override("panel", box)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.clip_contents = true
	add_child(_frame)
	var view: Dictionary = card.get("view", {})
	_aspect = float(view.get("tan_w", 1.0)) / maxf(float(view.get("tan_h", 1.0)), 0.0001)
	if bool(card.get("live", false)) and _src != null:
		_live = PanoramaView.new()
		_live.interactive = false
		_live.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frame.add_child(_live)
		_live.mouse_filter = Control.MOUSE_FILTER_IGNORE   # its _ready takes taps; the card's view only shows
		_live.set_texture(_src.get_texture())
		_live.decals = _src.decals
		# zone 5: things the engine lays on the panorama (patch and item layers — the poker by the orangery door);
		#   not the people
		_live.figures = _src.figures.filter(func(f: Dictionary) -> bool:
			return str(f.get("id", "")).begins_with("PATCH:") or str(f.get("id", "")).begins_with("LAYER:"))
		_live.marks_hidden = true
		_live.set_projection({"pannini": 0.0})        # rectilinear, as the cut cards
		_live.vfov = rad_to_deg(2.0 * atan(float(view.get("tan_h", 0.2))))
		_live.look_at_angles(float(view.get("yaw", 0.0)), float(view.get("pitch", 0.0)))
	else:
		_pic = TextureRect.new()
		_pic.texture = Game.data.texture("cu", str(card.get("asset", "")))
		_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frame.add_child(_pic)
		if _pic.texture != null:
			var ts := _pic.texture.get_size()
			_aspect = ts.x / maxf(ts.y, 1.0)
			# the picture's value layers (QA release-v14 К-3: the stand's marks, Tarn's date and plaque on the card too)
			var asset := str(card.get("asset", ""))
			if ValueLayers.has_layer(asset):
				_values = ValueLayers.overlay(asset, ts)
				_frame.add_child(_values)
	add_back_button()
	resized.connect(_layout)
	_layout()
	# «она его взяла»: the thing comes up to the screen
	_frame.pivot_offset = _frame.size * 0.5
	_frame.scale = Vector2(0.86, 0.86)
	_frame.modulate.a = 0.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_frame, "scale", Vector2.ONE, POP_TIME)
	tw.tween_property(_frame, "modulate:a", 1.0, POP_TIME * 0.7)


## The frame: as large as fits between the top and the subtitle strip over the bottom row of buttons, centred.
func _layout() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var top := 36.0
	# the subtitle strip over the bottom row of buttons (explore_screen, a window open): up to two lines of a long line
	var bottom := size.y - (24.0 + UiKit.BIG_TAP + 8.0 + 2.0 * 48.0 + 48.0)
	var max_h := maxf(bottom - top, 200.0)
	var max_w := size.x * 0.62
	var h := minf(max_h, max_w / _aspect)
	var w := h * _aspect
	_frame.size = Vector2(w, h) + Vector2(FRAME, FRAME) * 2.0
	_frame.position = Vector2((size.x - _frame.size.x) * 0.5, top + (max_h - h) * 0.5)
	_frame.pivot_offset = _frame.size * 0.5
	var inner := Rect2(Vector2(FRAME, FRAME), Vector2(w, h))
	for c: Control in [_pic, _live, _values]:
		if c != null:
			c.position = inner.position
			c.size = inner.size


## Frame rect on screen (tests).
func frame_rect() -> Rect2:
	return _frame.get_global_rect()


func _gui_input(ev: InputEvent) -> void:
	var up: bool = (ev is InputEventScreenTouch and not ev.pressed) or (ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT)
	if up:
		accept_event()
		close()


func close() -> void:
	if _closing:
		return
	_closing = true
	super.close()
