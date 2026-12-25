class_name CloseupLayers
extends Control
## The layers of a painted close-up used as a backdrop (a puzzle screen, a document — QA zone 8 paint r1 С-6): the
## patch layers of its state (world/patch_layers.yaml `closeup:` — the carbon on the desk, the safe open, the crank in
## the phonograph…), then the value layer (ValueLayers: the safe's rings, the hammers, the boxes of the level). Laid
## over the backdrop's TextureRect the way CloseupScreen lays them (KEEP_ASPECT_COVERED), in its dimming (modulate).

var asset := ""
var _bg: TextureRect
var _patches: Control
var _values: Control


func setup(asset_name: String, bg: TextureRect) -> CloseupLayers:
	asset = asset_name
	_bg = bg
	name = "CloseupLayers"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self


## A dimmed close-up with its layers behind a document (k — its brightness).
static func backdrop(asset_name: String, k: float) -> Control:
	var box := Control.new()
	box.name = "Backdrop"
	UiKit.full_rect(box)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	UiKit.full_rect(bg)
	bg.texture = Game.data.texture("cu", asset_name)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.modulate = Color(k, k, k)
	box.add_child(bg)
	box.add_child(CloseupLayers.new().setup(asset_name, bg))
	return box


func _ready() -> void:
	UiKit.full_rect(self)
	if _bg != null:
		modulate = _bg.modulate
	_patches = Control.new()
	_patches.name = "Patches"
	UiKit.full_rect(_patches)
	_patches.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_patches)
	if ValueLayers.has_layer(asset):
		_values = Control.new()
		_values.name = "Values"
		UiKit.full_rect(_values)
		_values.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_values.draw.connect(func() -> void: ValueLayers.draw(_values, asset, pic_rect(), ThemeDB.fallback_font))
		add_child(_values)
	resized.connect(_layout)
	_layout.call_deferred()


## The picture's rect on screen (KEEP_ASPECT_COVERED, as the backdrop).
func pic_rect() -> Rect2:
	if _bg == null or _bg.texture == null or size.x <= 0.0:
		return Rect2()
	var ts := _bg.texture.get_size()
	var k := maxf(size.x / ts.x, size.y / ts.y)
	return Rect2((size - ts * k) * 0.5, ts * k)


## Lays the patch layers of the state now and redraws the values (a solved puzzle opens the safe — call again).
func _layout() -> void:
	if _patches == null:
		return
	for ch in _patches.get_children():
		_patches.remove_child(ch)
		ch.queue_free()
	var pic := pic_rect()
	if pic.size.x > 0.0 and Game.state != null:
		for P in PatchLayers.for_closeup(Game.state, asset):
			var path := "res://assets/patches/%s.png" % str(P.get("image", ""))
			if not ResourceLoader.exists(path):
				continue
			var pr: Array = P.get("rect", [0, 0, 0, 0])
			var tr := TextureRect.new()
			tr.texture = load(path) as Texture2D
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_SCALE
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.position = pic.position + Vector2(float(pr[0]), float(pr[1])) * pic.size
			tr.size = Vector2(float(pr[2]), float(pr[3])) * pic.size
			_patches.add_child(tr)
	if _values:
		_values.queue_redraw()


func refresh() -> void:
	_layout()


## Patch layers laid now (tests).
func patch_count() -> int:
	return _patches.get_child_count() if _patches else 0


## True when this close-up has a value layer (tests).
func has_values() -> bool:
	return _values != null
