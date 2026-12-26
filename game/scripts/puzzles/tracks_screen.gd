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
	# round 5b (QA): one photo backing of the fork (assets/puzzles/alley_ground: the leaf-strewn lawn, the muddy path with
	# ragged trampled verges, the gravel drive with the tyre ruts pressed in); the lawn photo fills any margin
	_photo(_ground("alley_grass"), Rect2(Vector2.ZERO, vs), Vector2.ZERO, Color(0.62, 0.64, 0.6))
	var g := _ground("alley_ground")
	if g != null:
		_view.draw_texture_rect(g, Rect2(_origin(), Vector2(TracksLogic.W, TracksLogic.H) * _scale()), false)
	if level() != "hard":
		_draw_sample_ground()


## Relief codes: a hole in soft ground lit from the top left.
const RIDGE := Color(0.57, 0.02, 0.0, 0.55)     # pushed-up rim (×1.14, soft)
const WALL_LIT := Color(0.68, 0.05, 0.0, 0.9)     # lower-right inner wall (×1.32)
const WALL_DARK := Color(0.24, 0.0, 0.0, 1.0)    # upper-left inner wall in shadow (×0.38)
const FLOOR := Color(0.39, 0.01, 0.0, 1.0)        # the floor (×0.62)
const FLOOR_DEEP := Color(0.27, 0.0, 0.0, 1.0)   # the heel, pressed deeper (×0.48)


func _draw_pressed() -> void:
	var s := _scale()
	# (the tyre ruts are pressed into the photo itself — the calibration sample at the bottom of the frame)
	# trampled mud near the drive: many partial, overlapping, shallow prints and smears — none whole
	var tr: Rect2 = _lay["trampled"]
	_rel.draw_colored_polygon(_wobble(_ell(to_screen(tr.get_center()), tr.size * s * Vector2(0.52, 0.62), 0.0), 0.06, 77), Color(0.43, 0.0, 0.0, 0.45))
	for k in 130:
		var u := fposmod(k * 0.6180339 + 0.13, 1.0)
		var v2 := fposmod(k * 0.7548777 + 0.41, 1.0)
		if pow((u - 0.5) * 2.0, 2.0) + pow((v2 - 0.5) * 2.0, 2.0) > 0.85 + 0.3 * fposmod(k * 0.29, 1.0):
			continue                          # thinning out at the edges of the patch
		var p := to_screen(tr.position + Vector2(u * tr.size.x, v2 * tr.size.y))
		var hr := Vector2(4 + (k % 5) * 2.0, 6 + (k % 4) * 2.5) * s
		var sh := _wobble(_ell(p, hr, (fposmod(k * 0.37, 1.0) - 0.5) * 1.6), 0.18, k * 7 + 3)
		if k % 4 == 0:
			_rel.draw_colored_polygon(sh, Color(0.56, 0.03, 0.0, 0.35))            # a lump squeezed up
		else:
			_dent([sh], (0.6 + 0.3 * (k % 3)) * s, Color(0.45, 0.01, 0.0, 0.7), false)
	# washed pits: soft round dents, slumped edges, no ridge (the water goes on top)
	var pi := 0
	for pt in _lay["pits"]:
		var c := to_screen(pt["pos"])
		var r: float = pt["r"] * s
		_rel.draw_colored_polygon(_wobble(_ell(c, Vector2(r + 10 * s, r * 0.92 + 9 * s), 0.0), 0.08, pi * 13 + 2), Color(0.42, 0.0, 0.0, 0.3))
		_dent([_wobble(_ell(c, Vector2(r, r * 0.9), pi * 0.4), 0.07, pi * 13 + 5)], 4.0 * s, FLOOR, false)
		pi += 1
	# fresh prints: a shoe pressed into wet mud — the narrow rounded end (heel) deeper, the wide end shallower;
	# sharp cut edges with mud squeezed up round them; each print a little different (pressure, roll of the foot)
	var i := 0
	for pr in _lay["prints"]:
		_draw_print(pr, s, i)
		i += 1
	# gull tracks (hard): three thin toes pressed in
	for gl in _lay["gull"]:
		var c2 := to_screen(gl["pos"])
		for a2 in [-0.5, 0.0, 0.5]:
			var d := Vector2(sin(gl["rot"] + a2), -cos(gl["rot"] + a2)) * 26 * s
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


func _draw_print(pr: Dictionary, s: float, idx: int = 0) -> void:
	var c := to_screen(pr["pos"])
	var h := float((idx * 2654435761) % 1000) / 1000.0         # a fixed per-print variation 0…1
	var l: float = float(pr["len"]) * s * (0.95 + 0.1 * h)
	var dir := float(pr["dir"])
	var foot := float(pr.get("foot", 1))
	var tilt := 0.08 * foot * dir + (h - 0.5) * 0.12
	var seed := idx * 31 + 7
	var d := maxf(2.5, l * (0.045 + 0.02 * h))
	# the sole as one outline: wide rounded end (toe, towards dir · −y), a narrower waist, the narrow rounded heel
	var ax := Vector2(0, dir).rotated(tilt)                    # from toe to heel
	var side := Vector2(-ax.y, ax.x)
	var tip := c - ax * 0.47 * l
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for k in 15:
		var t := float(k) / 14.0
		var wdt := 0.0
		if t < 0.18:
			wdt = 0.2 * sqrt(clampf(1.0 - pow((0.18 - t) / 0.18, 2.0), 0.0, 1.0))
		elif t < 0.5:
			wdt = lerpf(0.2, 0.12, (t - 0.18) / 0.32)
		elif t < 0.78:
			wdt = lerpf(0.12, 0.135, (t - 0.5) / 0.28)
		else:
			wdt = 0.135 * sqrt(clampf(1.0 - pow((t - 0.78) / 0.22, 2.0), 0.0, 1.0))
		wdt *= l * (1.0 + 0.04 * sin(t * 9.0 + seed))
		var at := tip + ax * t * l * 0.94
		left.append(at + side * wdt * (1.0 + 0.06 * foot))
		right.append(at - side * wdt * (1.0 - 0.06 * foot))
	right.reverse()
	var sole := _wobble(left + right, 0.025, seed)
	var heel := tip + ax * 0.82 * l
	var toe := tip + ax * 0.16 * l
	# squeezed mud: a few lumps pushed up round the edge (raised, lit)
	for k in 5:
		var a := TAU * float(k) / 5.0 + h * 2.0
		var at2 := c + Vector2(cos(a) * 0.2 * l, sin(a) * 0.52 * l).rotated(tilt)
		_rel.draw_colored_polygon(_wobble(_ell(at2, Vector2(0.05, 0.035) * l * (0.7 + 0.6 * fposmod(h * (k + 3), 1.0)), a), 0.3, seed + k), RIDGE)
	if pr["toe_only"]:
		# only the wide end came out (the rest on firm ground / under the other chain)
		var cut := PackedVector2Array()
		for q in sole:
			if (q - tip).dot(ax) < 0.42 * l:
				cut.append(q)
		_dent([cut if cut.size() > 3 else sole], d, FLOOR)
	else:
		_dent([sole], d, FLOOR)
		# the heel pressed deeper (the narrow end): a darker floor, no extra rim
		_rel.draw_colored_polygon(_shift(_wobble(_ell(heel, Vector2(0.09, 0.1) * l, tilt), 0.06, seed + 9), Vector2(d, d) * 0.4), FLOOR_DEEP)
	_rel.draw_colored_polygon(_shift(_wobble(_ell(toe, Vector2(0.12, 0.08) * l, tilt), 0.1, seed + 4), Vector2(d, d) * 0.5), Color(0.45, 0.02, 0.0, 0.5))


## A contour made uneven (soft ground never takes a perfect shape): every point moved in or out by a fixed noise.
func _wobble(pts: PackedVector2Array, amp: float, seed: int) -> PackedVector2Array:
	var c := Vector2.ZERO
	for p in pts:
		c += p
	c /= maxf(1.0, pts.size())
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		var t := TAU * i / n
		var k := 1.0 + amp * (0.6 * sin(t * 2.0 + seed * 1.7) + 0.4 * sin(t * 5.0 + seed * 0.9))
		out.append(c + (pts[i] - c) * k)
	return out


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
	# water standing in the washed pits: flat and still — the overcast sky in it (light at the far side, darker near),
	# a little muddy at the edge, the wet dark mud round it; no glassy highlights
	var pi := 0
	for pt in _lay["pits"]:
		var c := to_screen(pt["pos"])
		var r: float = pt["r"] * s
		var wc := c + Vector2(1.0, 1.5) * s
		_top.draw_colored_polygon(_wobble(_ell(c, Vector2(r + 7 * s, r * 0.9 + 6 * s), pi * 0.4), 0.08, pi * 13 + 5), Color(0.08, 0.06, 0.04, 0.28))
		var shape := _wobble(_ell(wc + Vector2(0, r * 0.06), Vector2(r * 0.76, r * 0.66), pi * 0.4), 0.07, pi * 13 + 5)
		_top.draw_colored_polygon(shape, Color(0.25, 0.25, 0.23, 0.64))          # flat still water, dull
		# the sky in it: a soft paler patch off to one side, no hard highlight
		var cloud := _wobble(_ell(wc + Vector2(-r * 0.18, -r * 0.06), Vector2(r * 0.42, r * 0.26), -0.3 + pi * 0.5), 0.2, pi * 5 + 1)
		_top.draw_colored_polygon(cloud, Color(0.6, 0.63, 0.64, 0.22))
		_top.draw_polyline(shape + PackedVector2Array([shape[0]]), Color(0.12, 0.09, 0.07, 0.55), 1.2 * s, true)
		pi += 1
	if _v.get("fog_layer", false):
		_top.draw_rect(Rect2(Vector2.ZERO, vs), Color(0.86, 0.88, 0.9, 0.16))
	var font := ThemeDB.fallback_font
	_label(font, to_screen(Vector2(760, 34)), Game.t("pz.alley01.lake"), int(26 * s))
	_label(font, to_screen(Vector2(296, 592)), Game.t("pz.alley01.drive"), int(26 * s))   # r5b: clear of «Готово»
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
	_photo(_ground("alley_ground"), SAMPLE, Vector2(620, 40))
	_view.draw_rect(Rect2(SAMPLE.position, Vector2(SAMPLE.size.x, 62)), Color(UiKit.INK, 0.82))


func _draw_sample_prints() -> void:
	for i in 4:
		var c := SAMPLE.position + Vector2(SAMPLE.size.x * 0.5 + (-20 if i % 2 == 0 else 20), SAMPLE.size.y - 30 - i * 34)
		_draw_print({"pos": to_design(c), "len": 44.0 / _scale(), "dir": 1, "foot": -1 if i % 2 == 0 else 1, "toe_only": false}, _scale(), 90 + i)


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
	_explain_box.offset_left = -24 - 420; _explain_box.offset_right = -24; _explain_box.offset_top = 110   # decision 92: 4 × 96 end above «Готово»
	_explain_box.add_theme_constant_override("separation", 6)
	add_child(_explain_box)
	_explain_box.add_child(UiKit.label(Game.t("pz.alley01.explain.question"), UiKit.FONT_UI - 6, UiKit.LAMP))
	for c in Array(_v.get("explain", {}).get("conclusions", [])):
		var b := UiKit.button(Game.t("pz.alley01.explain." + str(c)), 420, false)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(420, UiKit.TAP)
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
