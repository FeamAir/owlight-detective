class_name TracksScreen
extends PuzzleScreen
## T16 prints on the gravel (PZ-ALLEY-01, spec 5.3): top-forward view, the path goes up to the lake,
## the main drive with tyre ruts runs along the bottom. Tap a print to mark its whole chain or group
## (tap again to unmark); a marked chain gets a toggle "to the lake / to the drive". "Done" checks the
## marked groups and directions. Round 5 (QA r4 №5): the ground is a photo (wet earth of the path, the lawn, the
## drive — assets/puzzles/alley_*), the prints, pits, gull tracks and ruts are pressed into it by the relief shader
## (ReliefLayer: a raised rim of pushed gravel, a shadowed and a lit inner wall, the floor; the heel deeper), the
## pits hold water. Positions and groups come from TracksLogic.layout as before.

var selected: Array = []
var dirs: Dictionary = {}
var _lay: Dictionary
var _view: Control
var _toggles := {}               # chain id → Button
var _task: Label
var _rel: ReliefLayer            # prints pressed into the ground
var _top: Control                # water in the pits, fog, Clara's ink, labels, the sample
var _tex := {}


func _build() -> void:
	_lay = TracksLogic.layout(_v, level())
	var saved: Dictionary = Game.state.puzzle_progress.get(pz, {})
	selected = Array(saved.get("selected", []))
	dirs = Dictionary(saved.get("dirs", {}))
	explain = str(saved.get("explain", ""))
	_view = Control.new()
	UiKit.full_rect(_view)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.draw.connect(_draw_view)
	_view.gui_input.connect(_input_view)
	add_child(_view)
	_rel = ReliefLayer.add_to(self)
	_rel.draw.connect(_draw_pressed)
	_top = Control.new()
	UiKit.full_rect(_top)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.draw.connect(_draw_top)
	add_child(_top)
	_view.draw.connect(_rel.queue_redraw)
	_view.draw.connect(_top.queue_redraw)
	_task = UiKit.label(Game.t("pz.alley01.task"), UiKit.FONT_UI, UiKit.IVORY)
	_task.add_theme_color_override("font_outline_color", UiKit.INK)
	_task.add_theme_constant_override("outline_size", 8)
	_task.offset_left = 28; _task.offset_top = 190; _task.offset_right = 470; _task.offset_bottom = 520
	add_child(_task)
	for cid in TracksLogic.chain_ids(_v):
		var b := UiKit.button("", 250)
		b.custom_minimum_size.y = UiKit.BIG_TAP
		b.pressed.connect(_toggle_dir.bind(cid))
		b.set_meta("sfx", "")            # _toggle_dir sounds itself (pen_mark)
		add_child(b)
		_toggles[cid] = b
	var done := add_action_button(Game.t("pz.done"), 280)
	done.pressed.connect(_check)
	get_viewport().size_changed.connect(_place_toggles)
	_place_toggles.call_deferred()


func _save_progress() -> void:
	Game.state.puzzle_progress[pz] = {"selected": selected, "dirs": dirs, "explain": explain}


# ------------------------------------------------------------ design space ↔ screen

func _scale() -> float:
	var vs := get_viewport_rect().size
	return minf(vs.x / TracksLogic.W, vs.y / TracksLogic.H)


func _origin() -> Vector2:
	var vs := get_viewport_rect().size
	return (vs - Vector2(TracksLogic.W, TracksLogic.H) * _scale()) * 0.5


func to_screen(p: Vector2) -> Vector2:
	return _origin() + p * _scale()


func to_design(p: Vector2) -> Vector2:
	return (p - _origin()) / _scale()


func _place_toggles() -> void:
	for cid in _toggles:
		var b: Button = _toggles[cid]
		var top := Vector2(800, 9999)
		var side := "left"
		for c in TracksLogic.chains(_v):
			if c["id"] == cid:
				side = str(c.get("side", "left"))
		for pr in _lay["prints"]:
			if pr["group"] == cid and (pr["pos"] as Vector2).y < top.y:
				top = pr["pos"]
		var anchor := to_screen(top)
		var x := anchor.x - 250 - 70 if side == "left" else anchor.x + 70
		b.position = Vector2(x, maxf(8.0, anchor.y - UiKit.BIG_TAP * 0.5))
		b.size = Vector2(250, UiKit.BIG_TAP)
		b.visible = (TracksLogic.chain_marked(_lay, selected, cid) if by_print() else cid in selected) and not _done
		var d := str(dirs.get(cid, ""))
		b.text = Game.t("pz.alley01." + d) if d != "" else Game.t("pz.alley01.dir_unset")


# ------------------------------------------------------------ input

var explain := ""                     # normal / hard: the chosen conclusion (slice-01-spec 16.4)
var _swipe := false
var _explain_box: VBoxContainer


func by_print() -> bool:
	return TracksLogic.select_mode(_v, level()) == "print"


func _input_view(ev: InputEvent) -> void:
	if _done or locked():
		return
	if by_print() and ev is InputEventScreenDrag:
		# a swipe along a row marks every print under the finger (never unmarks)
		var h := TracksLogic.hit_mark(_lay, to_design(ev.position))
		if h.begins_with("print:") and not selected.has(h):
			selected.append(h)
			_swipe = true
			_place_toggles()
			_view.queue_redraw()
		accept_event()
		return
	if not (ev is InputEventScreenTouch) or not ev.pressed:
		return
	accept_event()
	tap_design(to_design(ev.position))


## Tap at a design-space point (also used by the smoke test). Returns the group tapped.
func tap_design(p: Vector2) -> String:
	var g := TracksLogic.hit_mark(_lay, p) if by_print() else TracksLogic.hit(_lay, p)
	if g == "":
		return ""
	if g in selected:
		selected.erase(g)
	else:
		selected.append(g)
	Audio.play("track_mark")
	hide_card()
	_place_toggles()
	_view.queue_redraw()
	return g


func _toggle_dir(cid: String) -> void:
	if _done:
		return
	dirs[cid] = TracksLogic.next_dir(str(dirs.get(cid, "")))
	Audio.play("pen_mark")
	_place_toggles()
	_view.queue_redraw()


func _check() -> void:
	if _done:
		return
	var r := TracksLogic.check_prints(_v, _lay, selected, dirs, explain) if by_print() else TracksLogic.check(selected, dirs, _v)
	if r["ok"]:
		finish()
		_place_toggles()
		_view.queue_redraw()
		return
	wrong(r["rule"], r["n"], r["m"])


# ------------------------------------------------------------ drawing

func _ground(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = Game.data.texture("puzzles", name)
	return _tex[name]


## A photo over a rect at about one texture pixel per screen pixel (cropped, not stretched).
func _photo(tex: Texture2D, r: Rect2, at: Vector2 = Vector2.ZERO, mod: Color = Color.WHITE) -> void:
	if tex == null:
		_view.draw_rect(r, mod.darkened(0.6))
		return
	var ts := tex.get_size()
	var k := minf(1.0, minf(ts.x / r.size.x, ts.y / r.size.y))
	var src := Rect2(at, r.size * k)
	src.position = src.position.clamp(Vector2.ZERO, ts - src.size)
	_view.draw_texture_rect_region(tex, r, src, mod)


func _draw_view() -> void:
	refresh_reset.call_deferred()
	var vs := get_viewport_rect().size
	var s := _scale()
	var grass := _ground("alley_grass")
	var earth := _ground("alley_earth")
	_photo(grass, Rect2(Vector2.ZERO, vs), Vector2.ZERO, Color(0.8, 0.82, 0.78))
	var path := Rect2(to_screen(Vector2(TracksLogic.PATH_X.x, 0)), Vector2(TracksLogic.PATH_X.y - TracksLogic.PATH_X.x, 604) * s)
	var drive := Rect2(to_screen(Vector2(0, 596)), Vector2(TracksLogic.W, 124) * s)
	_photo(earth, path, Vector2(300, 60))
	_photo(earth, drive, Vector2(0, 600), Color(0.92, 0.9, 0.88))
	# soft wet edges where the path meets the lawn (no ruler-straight seam)
	for side in [path.position.x, path.end.x]:
		var w := 26.0 * s
		var inner := 1.0 if side == path.position.x else -1.0
		var c0 := Color(0.1, 0.09, 0.07, 0.55)
		var c1 := Color(0.1, 0.09, 0.07, 0.0)
		var x0: float = side
		var x1: float = side + inner * w
		_view.draw_polygon(PackedVector2Array([Vector2(x0, path.position.y), Vector2(x1, path.position.y), Vector2(x1, path.end.y), Vector2(x0, path.end.y)]),
			PackedColorArray([c0, c1, c1, c0]))
	var top := Color(0.1, 0.09, 0.07, 0.5)
	var clear := Color(0.1, 0.09, 0.07, 0.0)
	_view.draw_polygon(PackedVector2Array([drive.position, Vector2(drive.end.x, drive.position.y), Vector2(drive.end.x, drive.position.y + 20 * s), Vector2(drive.position.x, drive.position.y + 20 * s)]),
		PackedColorArray([top, top, clear, clear]))
	if level() != "hard":
		_draw_sample_ground()


## Relief codes: a hole in soft ground lit from the top left.
const RIDGE := Color(0.57, 0.02, 0.0, 0.55)     # pushed-up rim (×1.14, soft)
const WALL_LIT := Color(0.66, 0.04, 0.0, 0.9)     # lower-right inner wall (×1.32)
const WALL_DARK := Color(0.19, 0.0, 0.0, 1.0)    # upper-left inner wall in shadow (×0.38)
const FLOOR := Color(0.31, 0.0, 0.0, 1.0)        # the floor (×0.62)
const FLOOR_DEEP := Color(0.24, 0.0, 0.0, 1.0)   # the heel, pressed deeper (×0.48)


func _draw_pressed() -> void:
	var s := _scale()
	# tyre ruts: long sharp grooves with ridges of pushed gravel (the calibration sample: no water)
	for y in [626.0, 672.0]:
		var a := to_screen(Vector2(0, y))
		var b := to_screen(Vector2(TracksLogic.W, y))
		_rel.draw_line(a - Vector2(0, 14 * s), b - Vector2(0, 14 * s), RIDGE, 5 * s)
		_rel.draw_line(a + Vector2(0, 14 * s), b + Vector2(0, 14 * s), RIDGE, 5 * s)
		_rel.draw_line(a + Vector2(0, 3 * s), b + Vector2(0, 3 * s), WALL_LIT, 22 * s)
		_rel.draw_line(a - Vector2(0, 2 * s), b - Vector2(0, 2 * s), WALL_DARK, 20 * s)
		_rel.draw_line(a + Vector2(0, 2 * s), b + Vector2(0, 2 * s), FLOOR, 14 * s)
	# trampled near the drive: overlapping partial prints, none whole
	var tr: Rect2 = _lay["trampled"]
	for k in 26:
		var p := to_screen(tr.position + Vector2(fposmod(k * 137.0, tr.size.x), fposmod(k * 53.0, tr.size.y)))
		var hr := Vector2(14 + (k % 4) * 4, 10 + (k % 3) * 4) * s
		_dent([_ell(p, hr, k * 0.7)], 4.0 * s, FLOOR)
	# washed pits: soft round dents, slumped edges, no ridge (the water goes on top)
	for pt in _lay["pits"]:
		var c := to_screen(pt["pos"])
		var r: float = pt["r"] * s
		_rel.draw_colored_polygon(_ell(c, Vector2(r + 8 * s, r + 8 * s), 0.0), Color(0.42, 0.0, 0.0, 0.35))
		_dent([_ell(c, Vector2(r, r * 0.92), 0.0)], 5.0 * s, FLOOR, false)
	# fresh prints: a shoe pressed into wet earth — toe, waist, heel; the heel deeper; a sharp rim of pushed gravel
	for pr in _lay["prints"]:
		_draw_print(pr, s)
	# gull tracks (hard): three thin toes pressed in
	for g in _lay["gull"]:
		var c2 := to_screen(g["pos"])
		for a2 in [-0.5, 0.0, 0.5]:
			var d := Vector2(sin(g["rot"] + a2), -cos(g["rot"] + a2)) * 26 * s
			_rel.draw_line(c2 + Vector2(1.5, 1.5) * s, c2 + d + Vector2(1.5, 1.5) * s, WALL_LIT, 6 * s)
			_rel.draw_line(c2, c2 + d, WALL_DARK, 5 * s)
	if level() != "hard":
		_draw_sample_prints()


## A dent of the given shapes: rim (optional), the lit wall shifted to the lower right, the shadow, the floor.
func _dent(shapes: Array, d: float, floor_code: Color, rim: bool = true) -> void:
	if rim:
		for sh in shapes:
			_rel.draw_colored_polygon(_grow(sh, d * 1.3), RIDGE)
	for sh in shapes:
		_rel.draw_colored_polygon(_shift(sh, Vector2(d, d) * 0.7), WALL_LIT)
	for sh in shapes:
		_rel.draw_colored_polygon(sh, WALL_DARK)
	for sh in shapes:
		_rel.draw_colored_polygon(_shift(_grow(sh, -d * 0.55), Vector2(d, d) * 0.55), floor_code)


func _draw_print(pr: Dictionary, s: float) -> void:
	var c := to_screen(pr["pos"])
	var l: float = float(pr["len"]) * s
	var dir := float(pr["dir"])
	var foot := float(pr.get("foot", 1))
	var tilt := 0.08 * foot * dir
	var toe := c + Vector2(0, -0.2 * l * dir)
	var heel := c + Vector2(0, 0.3 * l * dir)
	var sole := [_ell(toe, Vector2(0.2, 0.25) * l, tilt)]
	var d := maxf(2.5, l * 0.05)
	if pr["toe_only"]:
		_dent(sole, d, FLOOR)
	else:
		var waist := _quad(toe + Vector2(0, 0.12 * l * dir), heel - Vector2(0, 0.08 * l * dir), 0.11 * l, 0.09 * l)
		_dent(sole + [waist], d, FLOOR)
		_dent([_ell(heel, Vector2(0.13, 0.15) * l, tilt)], d * 1.2, FLOOR_DEEP)
	# the tread: a few crossing grooves in the sole
	for k in 3:
		var y := -0.15 + k * 0.11
		var a := toe + Vector2(-0.11 * l, y * l * dir)
		var b := toe + Vector2(0.11 * l, (y + 0.03) * l * dir)
		_rel.draw_line(a, b, Color(0.22, 0.0, 0.0, 0.9), maxf(1.5, l * 0.025))


func _ell(c: Vector2, half: Vector2, rot: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * half.x, sin(a) * half.y).rotated(rot))
	return pts


func _quad(a: Vector2, b: Vector2, wa: float, wb: float) -> PackedVector2Array:
	return PackedVector2Array([a + Vector2(-wa, 0), a + Vector2(wa, 0), b + Vector2(wb, 0), b + Vector2(-wb, 0)])


func _shift(pts: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + d)
	return out


func _grow(pts: PackedVector2Array, d: float) -> PackedVector2Array:
	var c := Vector2.ZERO
	for p in pts:
		c += p
	c /= maxf(1.0, pts.size())
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + (p - c).normalized() * d)
	return out


func _draw_top() -> void:
	var vs := get_viewport_rect().size
	var s := _scale()
	# water standing in the washed pits: clear and dull grey, the overcast sky in it, a thin bright edge
	for pt in _lay["pits"]:
		var c := to_screen(pt["pos"])
		var r: float = pt["r"] * s
		var wc := c + Vector2(1.5, 1.5) * s
		_top.draw_colored_polygon(_ell(wc, Vector2(r * 0.88, r * 0.8), 0.0), Color(0.36, 0.42, 0.45, 0.62))
		_top.draw_colored_polygon(_ell(wc + Vector2(r * 0.12, r * 0.1), Vector2(r * 0.62, r * 0.54), 0.0), Color(0.18, 0.22, 0.24, 0.35))
		_top.draw_colored_polygon(_ell(wc + Vector2(-r * 0.25, -r * 0.25), Vector2(r * 0.3, r * 0.1), -0.4), Color(0.85, 0.88, 0.9, 0.18))
		_top.draw_arc(wc, r * 0.86, PI * 1.1, PI * 1.6, 10, Color(0.9, 0.92, 0.94, 0.3), 1.5)
	if _v.get("fog_layer", false):
		_top.draw_rect(Rect2(Vector2.ZERO, vs), Color(0.86, 0.88, 0.9, 0.16))
	var font := ThemeDB.fallback_font
	_label(font, to_screen(Vector2(760, 34)), Game.t("pz.alley01.lake"), int(26 * s))
	_label(font, to_screen(Vector2(1120, 590)), Game.t("pz.alley01.drive"), int(26 * s))
	for g2 in selected:
		_draw_selection(str(g2), s)
	_draw_sample_text()


func _label(font: Font, p: Vector2, text: String, fs: int) -> void:
	_top.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, UiKit.INK)
	_top.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.IVORY)


## Owner notes v3 1: on easy / normal a sample — how one person's prints zig-zag (left, right, left…): a patch of the
## same wet earth with four prints pressed in, its caption wrapped (QA r4 №13).
const SAMPLE := Rect2(28, 360, 250, 214)


func _draw_sample_ground() -> void:
	_view.draw_rect(SAMPLE.grow(3), UiKit.BRASS.darkened(0.3))
	_photo(_ground("alley_earth"), SAMPLE, Vector2(40, 40))
	_view.draw_rect(Rect2(SAMPLE.position, Vector2(SAMPLE.size.x, 62)), Color(UiKit.INK, 0.82))


func _draw_sample_prints() -> void:
	for i in 4:
		var c := SAMPLE.position + Vector2(SAMPLE.size.x * 0.5 + (-20 if i % 2 == 0 else 20), SAMPLE.size.y - 30 - i * 34)
		_draw_print({"pos": to_design(c), "len": 44.0 / _scale(), "dir": 1, "foot": -1 if i % 2 == 0 else 1, "toe_only": false}, _scale())


func _draw_sample_text() -> void:
	if level() == "hard":
		return
	_top.draw_multiline_string(ThemeDB.fallback_font, SAMPLE.position + Vector2(8, 24), Game.t("pz.alley01.sample"),
		HORIZONTAL_ALIGNMENT_LEFT, SAMPLE.size.x - 16, 19, 2, UiKit.IVORY)


func _draw_selection(g: String, s: float) -> void:
	var ink := Color(UiKit.LAMP, 0.95)
	if g.contains(":"):
		# print mode: one mark per print / pit / gull track
		var kind := g.split(":")[0]
		var i := int(g.split(":")[1])
		var src: Array = _lay["prints"] if kind == "print" else _lay.get(kind, [])
		if i < src.size():
			var c0 := to_screen(src[i]["pos"])
			var rr: float = (float(src[i].get("len", 60.0)) * 0.5 if kind == "print" else 34.0) * s
			_top.draw_arc(c0, rr, 0, TAU, 24, ink, 3.0)
		return
	var pts := PackedVector2Array()
	for pr in _lay["prints"]:
		if pr["group"] == g:
			var c := to_screen(pr["pos"])
			_top.draw_arc(c, float(pr["len"]) * 0.5 * s, 0, TAU, 28, ink, 3.0)
			pts.append(c)
	if pts.size() > 1:
		_top.draw_polyline(pts, Color(ink, 0.5), 2.0)
	match g:
		"pits":
			for pt in _lay["pits"]:
				_top.draw_arc(to_screen(pt["pos"]), (pt["r"] + 12) * s, 0, TAU, 24, ink, 3.0)
		"gull":
			for gg in _lay["gull"]:
				_top.draw_arc(to_screen(gg["pos"]), 34 * s, 0, TAU, 24, ink, 3.0)
		"trampled":
			var r: Rect2 = _lay["trampled"]
			_top.draw_rect(Rect2(to_screen(r.position), r.size * s), ink, false, 3.0)
		"ruts":
			var r2: Rect2 = _lay["ruts"]
			_top.draw_rect(Rect2(to_screen(r2.position), r2.size * s), ink, false, 3.0)


# ------------------------------------------------------------ v2.0: «Сбросить» (slice-01-spec 16.2)

func _ready() -> void:
	super._ready()
	add_reset_button()
	_build_explain()
	if _conf_label:
		# QA pass 4 С-3: the scale goes top-left, off the chains' «↑ к озеру» buttons
		_conf_label.anchor_left = 0.0; _conf_label.anchor_right = 0.0
		_conf_label.offset_left = 28; _conf_label.offset_right = 410; _conf_label.offset_top = 100; _conf_label.offset_bottom = 136
		_conf_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if by_print():
		_task.text = Game.t("pz.alley01.task.print")


func _stage_dirty() -> bool:
	return not selected.is_empty() or not dirs.is_empty() or explain != ""


func _reset_snapshot() -> Variant:
	return {"selected": selected.duplicate(), "dirs": dirs.duplicate()}


func _reset_restore(snap: Variant) -> void:
	selected = Array(snap["selected"])
	dirs = Dictionary(snap["dirs"])
	_place_toggles()
	_view.queue_redraw()


func _reset_stage() -> void:
	selected = []
	dirs = {}
	explain = ""
	_sync_explain()
	_place_toggles()
	_view.queue_redraw()


# ------------------------------------------------------------ «Что это значит?» (normal / hard, slice-01-spec 16.4)

func _build_explain() -> void:
	if not by_print() or not (level() in Array(_v.get("explain", {}).get("levels", []))):
		return
	# QA pass 4 С-3: on the right, clear of the result card (bottom centre) and of «Готово» (bottom right)
	_explain_box = VBoxContainer.new()
	_explain_box.anchor_left = 1.0; _explain_box.anchor_right = 1.0
	_explain_box.offset_left = -24 - 420; _explain_box.offset_right = -24; _explain_box.offset_top = 150
	_explain_box.add_theme_constant_override("separation", 6)
	add_child(_explain_box)
	_explain_box.add_child(UiKit.label(Game.t("pz.alley01.explain.question"), UiKit.FONT_UI - 6, UiKit.LAMP))
	for c in Array(_v.get("explain", {}).get("conclusions", [])):
		var b := UiKit.button(Game.t("pz.alley01.explain." + str(c)), 420, false)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(420, 56)
		b.add_theme_font_size_override("font_size", UiKit.FONT_UI - 12)
		b.set_meta("id", str(c))
		b.pressed.connect(choose_explain.bind(str(c)))
		_explain_box.add_child(b)
	_sync_explain()


func choose_explain(c: String) -> void:
	if _done or locked():
		return
	explain = c
	_sync_explain()
	refresh_reset()


func _sync_explain() -> void:
	if _explain_box == null:
		return
	for b in _explain_box.get_children():
		if b is Button:
			(b as Button).modulate = Color(1, 1, 0.7) if str(b.get_meta("id")) == explain else Color(1, 1, 1)
