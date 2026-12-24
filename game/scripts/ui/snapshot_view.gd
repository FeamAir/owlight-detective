class_name SnapshotView
extends Overlay
## A snapshot from the notebook, large (zone 2, spec 7.2): drawn by the engine from the values (Zone2Draw) or the
## rendered picture; «Повернуть снимок» turns it a quarter clockwise (snaps.rotate — a tool, not a hint).

var snap_id := ""
var rotation_q := 0
var _pic: Control


func setup(id: String) -> SnapshotView:
	snap_id = id
	return self


var _tarn: Control                   # ValueLayers over the picture (the stand's marks, Tarn's date and plaque)


func _ready() -> void:
	if Game.state:
		Game.state.set_flag("viewed." + snap_id)    # owner notes v3 17: looked at in the notebook — counts as at hand
	z_index = 100   # above the puzzle's question row, which draws over its board
	add_child(UiKit.dim_layer(0.94))
	var title := UiKit.label(Game.t(Game.data.snapshot(snap_id).get("title", snap_id)), UiKit.FONT_SUB, UiKit.LAMP)
	# a full-width row at the top (QA N1: a label without width wrapped every letter onto its own line)
	title.anchor_left = 0.0; title.anchor_right = 1.0
	title.offset_left = 40; title.offset_right = -40; title.offset_top = 24; title.offset_bottom = 80
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)
	_pic = Control.new()
	_pic.anchor_left = 0.2; _pic.anchor_right = 0.8; _pic.anchor_top = 0.14; _pic.anchor_bottom = 0.84
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pic.draw.connect(_draw_pic)
	add_child(_pic)
	var rot := UiKit.button(Game.t("snaps.rotate"), 360, true)
	rot.anchor_left = 1.0; rot.anchor_right = 1.0; rot.anchor_top = 1.0; rot.anchor_bottom = 1.0
	rot.offset_left = -384; rot.offset_right = -24; rot.offset_top = -24 - UiKit.BIG_TAP; rot.offset_bottom = -24
	rot.pressed.connect(turn)
	add_child(rot)
	add_back_button()


func turn() -> void:
	rotation_q = (rotation_q + 1) % 4
	_pic.queue_redraw()


var _tex_rect: TextureRect
var _owl: OwlBaseView


func _draw_pic() -> void:
	var s := _pic.size
	var side := minf(s.x, s.y)
	var c := s * 0.5
	_pic.draw_set_transform(c, rotation_q * PI / 2.0, Vector2.ONE)
	var r := Rect2(Vector2(-side * 0.7, -side * 0.5), Vector2(side * 1.4, side))
	if snap_id == "SNAP-OWL-BASE":
		# the owl's base: the wooden disc picture with its signs carved in it (the same view as examining the owl)
		if _owl == null:
			_owl = OwlBaseView.new().setup(Game.data.values("IT-OWL", Game.state.difficulty).get("owl_base_signs", []))
			_pic.add_child(_owl)
		_owl.size = Vector2(side, side)
		_owl.position = c - _owl.size * 0.5
		_owl.pivot_offset = _owl.size * 0.5
		_owl.rotation = rotation_q * PI / 2.0
		_owl.redraw()
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if Zone11Snaps.handles(snap_id):
		# zone 11: the place cards of the 14th (decision 80 п. 1 — the names from the values), the maze plan, the periscope
		Zone11Snaps.draw(_pic, Game.data, snap_id, Game.state.difficulty, r, Game.state.clues.has("CL-HIDDEN-FORK"))
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if Zone10Snaps.handles(snap_id):
		# zone 10: the boiler-room scheme with the tracings, the burnt plans — drawn from the values
		Zone10Snaps.draw(_pic, Game.data, snap_id, Game.state.difficulty, r)
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if Zone9Snaps.handles(snap_id):
		# zone 9: the plan with the passages of the doll's house, the rack of its cellar — drawn from the values
		Zone9Snaps.draw(_pic, Game.data, snap_id, Game.state.difficulty, r, Game.t("compass.N").substr(0, 1).to_upper())
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if Zone8Snaps.handles(snap_id):
		# zone 8: Midnight's poses and Tarn's order of the boxes — drawn from the values
		Zone8Snaps.draw(_pic, Game.data, snap_id, Game.state.difficulty, r)
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if Zone7Snaps.handles(snap_id):
		# zone 7 (QA paint r1 С-6): the patent on the light and the two invoices are drawn from the values
		Zone7Snaps.draw(_pic, Game.data, snap_id, Game.state.difficulty, r)
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var sd := Game.data.snapshot(snap_id)
	var asset := str(Dictionary(sd.get("asset_by_level", {})).get(Game.state.difficulty, sd.get("asset", "")))   # the level's picture
	var tex: Texture2D = null
	for kind in ["snap", "cu", "items"]:          # zone 1 snapshots are close-ups / item pictures
		if tex == null and not asset.begins_with("snap_"):
			tex = Game.data.texture(kind, asset)
	if tex != null:
		# a picture file is shown by a TextureRect (draw_texture_rect drew item icons as white squares on the
		# software GL renderer — the same fix as RewardView); the turn is the rect's rotation around its centre
		if _tex_rect == null:
			_tex_rect = TextureRect.new()
			_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_pic.add_child(_tex_rect)
		_tex_rect.texture = tex
		_tex_rect.size = r.size
		_tex_rect.position = c - r.size * 0.5
		_tex_rect.pivot_offset = r.size * 0.5
		_tex_rect.rotation = rotation_q * PI / 2.0
		if ValueLayers.has_layer(asset):
			# the value layers of the picture (the stand's marks, Tarn's date and plaque) — as on the close-up and the card
			if _tarn == null:
				_tarn = ValueLayers.overlay(asset, tex.get_size())
				_pic.add_child(_tarn)
			_tarn.size = r.size
			_tarn.position = c - r.size * 0.5
			_tarn.pivot_offset = r.size * 0.5
			_tarn.rotation = rotation_q * PI / 2.0
			_tarn.queue_redraw()
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	else:
		Zone2Draw.snapshot_draw(_pic, Game.data, snap_id, Game.state.difficulty, Game.lang(), r)
	_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
