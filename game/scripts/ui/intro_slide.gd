class_name IntroSlide
extends Control
## One picture of the intro slideshow (events.yaml EV-INTRO.slides, writer.md 1.2, designer.md 6.2). S1, S2, S4, S5 are
## realistic pictures (assets/intro/<art>, round 4) with a slow push-in; S3 is the owl's wooden base turning over on a
## desk (OwlBaseView: the base picture, its signs carved in it from the values); S6–S7 are views of the painted
## panoramas (`vista`) with a slow push-in. Without a picture a slide falls back to its old 2D composition drawn in code. No words are baked into the pictures: titles
## and lines are laid over by the player. The whole stage goes under the postcard shader (IntroPlayer).

var slide: Dictionary = {}
var t := 0.0                     # seconds since the slide began
var pano: PanoramaView           # vista slides
var _vista: Dictionary = {}
var _signs: Array = []
var _martha: Texture2D
var _car: Texture2D
var _pano_tex: Texture2D
var _pic: Texture2D              # the slide's picture (assets/intro/<art>), null — drawn in code
var owl: OwlBaseView             # S3


func _ready() -> void:
	if str(slide.get("id", "")) == "S3" and ResourceLoader.exists(OwlBaseView.TEX_PATH):
		owl = OwlBaseView.new().setup(_signs)
		owl.anchor_left = 0.5; owl.anchor_right = 0.5; owl.anchor_top = 0.48; owl.anchor_bottom = 0.48
		owl.offset_left = -250; owl.offset_right = 250; owl.offset_top = -250; owl.offset_bottom = 250
		owl.squash = 0.25
		add_child(owl)
	if _vista.is_empty():
		return
	pano = PanoramaView.new()
	UiKit.full_rect(pano)
	pano.interactive = false
	add_child(pano)            # _ready of the view builds its material
	pano.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pano.set_texture(_pano_tex)
	pano.vfov = float(_vista.get("fov", 75))
	pano.look_at_angles(float(_vista.get("yaw", 0)), float(_vista.get("pitch", 0)))
	if str(_vista.get("vp", "")) == "VP-GATE-1":
		pano.figures = _gate_figures()


func setup(sl: Dictionary, signs: Array, pano_tex: Texture2D = null) -> IntroSlide:
	slide = sl
	_signs = signs
	_vista = sl.get("vista", {})
	UiKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pano_tex = pano_tex
	var art := "intro_s3_desk" if str(sl.get("id", "")) == "S3" else str(sl.get("art", ""))
	if _vista.is_empty() and art != "" and Game.data.texture_path("intro", art).begins_with("res://assets/intro/"):
		_pic = Game.data.texture("intro", art)
	if str(sl.get("id", "")) == "S5":
		_martha = _people_tex("martha_gate@VP-GATE-1")
		_car = _people_tex("car_gate@VP-GATE-1")
	return self


static func _people_tex(img: String) -> Texture2D:
	var p := "res://assets/people/%s.png" % img
	return load(p) as Texture2D if ResourceLoader.exists(p) else null


## S7 = the same composition as the game start at the gate: Martha by her car (designer.md 6.2, writer.md С-7).
static func _gate_figures() -> Array:
	var out: Array = []
	for s in Game.data.people_sprites("VP-GATE-1"):
		out.append({"id": str(s["id"]), "tex": _people_tex(str(s["image"])), "yaw": float(s["yaw"]), "pitch": float(s["pitch"]),
			"width_deg": float(s["width_deg"]), "height_deg": float(s["height_deg"]), "talk": false, "alpha": 1.0})
	return out


## A realistic slide: a picture, the owl's base picture or a painted panorama (IntroPlayer softens the postcard look).
func realistic() -> bool:
	return _pic != null or not _vista.is_empty()


func _process(delta: float) -> void:
	t += delta
	if pano:
		# slow push-in (Ken Burns) over the slide
		var k := clampf(t / maxf(float(slide.get("seconds", 4.0)), 0.1), 0.0, 1.0)
		pano.vfov = lerpf(float(_vista.get("fov", 75)), float(_vista.get("zoom_to", _vista.get("fov", 75))), k)
	if owl:
		owl.set_squash(0.25 + 0.75 * clampf(t / 0.6, 0.0, 1.0))      # the owl turns over: the base grows from an edge-on ellipse
	queue_redraw()


func _draw() -> void:
	if _pic:
		_push_in()
		var ts := _pic.get_size()
		var k := maxf(size.x / ts.x, size.y / ts.y)         # cover the stage
		draw_texture_rect(_pic, Rect2((size - ts * k) * 0.5, ts * k), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	match str(slide.get("id", "")):
		"S1":
			_draw_office()
		"S2":
			_draw_letter()
		"S3":
			_draw_owl()
		"S4":
			_draw_train()
		"S5":
			_draw_platform()


func _zoom() -> float:
	return 1.0 + 0.06 * clampf(t / maxf(float(slide.get("seconds", 4.0)), 0.1), 0.0, 1.0)


func _push_in() -> void:
	var z := _zoom()
	var c := size * 0.5
	draw_set_transform(c - c * z, 0.0, Vector2(z, z))


# ------------------------------------------------------------ S1 the office

func _draw_office() -> void:
	_push_in()
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#2B241E"))
	# rainy window on the left
	var win := Rect2(w * 0.04, h * 0.08, w * 0.22, h * 0.5)
	draw_rect(win, Color("#3E5260"))
	for i in 24:
		var x := win.position.x + fmod(i * 53.0, win.size.x)
		var y := win.position.y + fmod(i * 97.0 + t * 260.0, win.size.y)
		draw_line(Vector2(x, y), Vector2(x - 3, y + 18), Color(0.8, 0.85, 0.9, 0.5), 2.0)
	draw_rect(win, UiKit.WALNUT, false, 10.0)
	draw_line(Vector2(win.get_center().x, win.position.y), Vector2(win.get_center().x, win.end.y), UiKit.WALNUT, 8.0)
	# desk and the green-shade lamp glow
	draw_rect(Rect2(0, h * 0.72, w, h * 0.28), Color("#4A3426"))
	var lamp := Vector2(w * 0.82, h * 0.2)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-100, 60), lamp + Vector2(100, 60), lamp + Vector2(240, h * 0.52), lamp + Vector2(-240, h * 0.52)]), Color(1.0, 0.86, 0.55, 0.12))
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-110, 60), lamp + Vector2(110, 60), lamp + Vector2(55, -20), lamp + Vector2(-55, -20)]), Color("#2F5A3E"))
	draw_line(lamp + Vector2(0, 60), Vector2(lamp.x, h * 0.72), Color("#6B5A3A"), 10.0)
	# clippings pinned on the wall (no readable words)
	for i in 3:
		var cr := Rect2(w * (0.33 + i * 0.12), h * (0.06 + 0.03 * i), w * 0.09, h * 0.14)
		draw_rect(cr, Color(UiKit.IVORY, 0.55))
		for k in 5:
			draw_line(cr.position + Vector2(10, 18 + k * 16), cr.position + Vector2(cr.size.x - 12, 18 + k * 16), Color(UiKit.INK, 0.35), 3.0)
	# the service card with Clara's portrait, a clip and the owl stamp
	var card := Rect2(w * 0.3, h * 0.3, w * 0.42, h * 0.5)
	draw_set_transform(card.get_center(), deg_to_rad(-2.5), Vector2.ONE)
	var lc := Rect2(-card.size * 0.5, card.size)
	draw_rect(Rect2(lc.position + Vector2(10, 12), lc.size), Color(0, 0, 0, 0.35))
	draw_rect(lc, UiKit.IVORY)
	draw_rect(lc, UiKit.WALNUT, false, 3.0)
	var pr := Rect2(lc.position + Vector2(28, 28), Vector2(lc.size.y * 0.66, lc.size.y - 56))
	draw_rect(pr, Color("#D8C9A8"))
	VectorPortrait.draw_bust(self, "CLARA", pr.grow(-6))
	draw_rect(pr, UiKit.INK, false, 3.0)
	draw_rect(Rect2(pr.position + Vector2(pr.size.x * 0.4, -18), Vector2(22, 70)), Color("#9AA3A8"), false, 5.0)   # clip
	for k in 4:
		draw_line(Vector2(pr.end.x + 30, lc.position.y + 70 + k * 46), Vector2(lc.end.x - 30, lc.position.y + 70 + k * 46), Color(UiKit.INK, 0.4), 3.0)
	var stc := Vector2(lc.end.x - 90, lc.end.y - 80)
	draw_arc(stc, 56, 0, TAU, 40, Color(UiKit.MAPLE, 0.75), 5.0)
	_owl_mark(stc, 30, Color(UiKit.MAPLE, 0.75))
	# the envelope with the owl seal arrives at the end of the slide
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var e := clampf((t - 3.9) / 0.6, 0.0, 1.0)
	if e > 0.0:
		var ep := Vector2(w * 0.62, lerpf(h * 1.2, h * 0.7, e * e * (3.0 - 2.0 * e)))
		var er := Rect2(ep - Vector2(160, 100), Vector2(320, 200))
		draw_rect(er, Color("#E3D3B0"))
		draw_colored_polygon(PackedVector2Array([er.position, Vector2(er.end.x, er.position.y), er.get_center() + Vector2(0, 10)]), Color("#D2BF98"))
		draw_rect(er, UiKit.WALNUT, false, 3.0)
		draw_circle(er.get_center() + Vector2(0, 10), 26, Color("#8E2A22"))
		_owl_mark(er.get_center() + Vector2(0, 10), 14, Color("#C9584A"))


func _owl_mark(c: Vector2, r: float, col: Color) -> void:
	draw_circle(c + Vector2(0, r * 0.3), r * 0.55, col)
	draw_circle(c + Vector2(0, -r * 0.45), r * 0.42, col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.4, -r * 0.6), c + Vector2(-r * 0.25, -r * 1.05), c + Vector2(-r * 0.1, -r * 0.7)]), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.4, -r * 0.6), c + Vector2(r * 0.25, -r * 1.05), c + Vector2(r * 0.1, -r * 0.7)]), col)


# ------------------------------------------------------------ S2 the letter

func _draw_letter() -> void:
	_push_in()
	draw_rect(Rect2(Vector2.ZERO, size), Color("#231C17"))
	var paper := Rect2(size.x * 0.18, size.y * 0.06 + 40.0 * maxf(0.0, 1.0 - t / 0.6), size.x * 0.64, size.y * 0.9)
	draw_set_transform(paper.get_center(), deg_to_rad(1.2), Vector2.ONE)
	var lp := Rect2(-paper.size * 0.5, paper.size)
	draw_rect(Rect2(lp.position + Vector2(12, 14), lp.size), Color(0, 0, 0, 0.4))
	draw_rect(lp, Color("#EADDBF"))
	for i in 7:   # stains of old paper
		draw_circle(lp.position + Vector2(fmod(i * 211.0, lp.size.x), fmod(i * 137.0, lp.size.y)), 30.0 + i * 6.0, Color(0.6, 0.45, 0.25, 0.06))
	# the whole letter, small and faint (it is read in the notebook)
	for k in 14:
		var y := lp.position.y + 70.0 + k * 34.0
		var x1 := lp.end.x - 60.0 - fmod(k * 73.0, 180.0)
		draw_line(Vector2(lp.position.x + 60, y), Vector2(x1, y), Color(UiKit.INK, 0.18), 3.0)
	_owl_mark(lp.position + Vector2(lp.size.x - 70, 60), 26, Color(UiKit.WALNUT, 0.5))
	# a gloved hand holding the top right corner
	draw_circle(lp.position + Vector2(lp.size.x - 20, 40), 60, Color("#4A3A2E"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ------------------------------------------------------------ S3 the owl's base

func _draw_owl() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#2A231D"))
	var c := size * Vector2(0.5, 0.48)
	var turn := clampf(t / 0.6, 0.0, 1.0)            # the owl turns over: the base grows from an edge-on ellipse
	var ry := 220.0 * (0.25 + 0.75 * turn)
	draw_set_transform(c, 0.0, Vector2(1.0, ry / 220.0))
	draw_circle(Vector2.ZERO, 236, Color(0.3, 0.22, 0.14))
	draw_circle(Vector2.ZERO, 220, Color(0.45, 0.33, 0.2))
	draw_arc(Vector2.ZERO, 220, 0, TAU, 64, UiKit.INK, 5.0)
	draw_arc(Vector2.ZERO, 70, 0, TAU, 32, Color(UiKit.INK, 0.6), 3.0)
	if turn >= 1.0:
		for i in _signs.size():
			var a := -PI / 2 + TAU * i / _signs.size()
			SignDraw.draw(self, _signs[i], Vector2(cos(a), sin(a)) * 130, 56, UiKit.IVORY, Color(0.25, 0.18, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ------------------------------------------------------------ S4 the train

func _draw_train() -> void:
	var w := size.x
	var h := size.y
	var win := Rect2(w * 0.08, h * 0.08, w * 0.84, h * 0.58)
	# outside: mist sky, far hills, trees, poles (parallax 40 / 120 / 400 px/s)
	draw_rect(win, Color("#8A9AA0"))
	var hills := PackedVector2Array([Vector2(win.position.x, win.end.y)])
	for i in 13:
		var x := win.position.x + win.size.x * i / 12.0
		hills.append(Vector2(x, win.position.y + win.size.y * (0.45 + 0.12 * sin(i * 1.7 + t * 0.12))))
	hills.append(win.end)
	draw_colored_polygon(hills, Color("#6E7F7C"))
	for i in 10:
		var x2 := win.position.x + fposmod(i * 190.0 - t * 120.0, win.size.x + 200.0) - 100.0
		var base := win.end.y - 20.0
		draw_colored_polygon(PackedVector2Array([Vector2(x2 - 40, base), Vector2(x2 + 40, base), Vector2(x2, base - 160.0 - (i % 3) * 30.0)]), Color("#3F4D45"))
	for i in 3:
		var x3 := win.position.x + fposmod(i * 520.0 - t * 400.0, win.size.x + 300.0) - 150.0
		draw_line(Vector2(x3, win.position.y), Vector2(x3, win.end.y), Color("#2C2622"), 12.0)
	# raindrops on the glass
	for i in 40:
		var p := win.position + Vector2(fmod(i * 131.0, win.size.x), fmod(i * 71.0 + t * (20.0 + i % 5 * 6.0), win.size.y))
		draw_circle(p, 3.0 + i % 3, Color(0.9, 0.95, 1.0, 0.35))
	# the compartment: frame, table, ticket at an angle (not readable) and the owl
	draw_rect(Rect2(0, 0, w, win.position.y), Color("#4A3426"))
	draw_rect(Rect2(0, win.end.y, w, h - win.end.y), Color("#4A3426"))
	draw_rect(Rect2(0, 0, win.position.x, h), Color("#4A3426"))
	draw_rect(Rect2(win.end.x, 0, w - win.end.x, h), Color("#4A3426"))
	draw_rect(win, UiKit.WALNUT, false, 14.0)
	draw_rect(Rect2(w * 0.05, h * 0.74, w * 0.9, h * 0.06), Color("#6B4A33"))
	draw_set_transform(Vector2(w * 0.25, h * 0.82), deg_to_rad(-14), Vector2.ONE)
	draw_rect(Rect2(-90, -40, 180, 80), Color("#D9C79C"))
	draw_rect(Rect2(-90, -40, 180, 80), UiKit.WALNUT, false, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_owl_mark(Vector2(w * 0.4, h * 0.79), 36, Color("#8A7A5E"))
	# Clara's notebook page (her handwriting is laid over by the player)
	draw_set_transform(Vector2(w * 0.68, h * 0.84), deg_to_rad(3), Vector2.ONE)
	draw_rect(Rect2(-300, -110, 600, 220), Color("#EFE6CF"))
	draw_rect(Rect2(-300, -110, 600, 220), UiKit.WALNUT, false, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ------------------------------------------------------------ S5 the platform

func _draw_platform() -> void:
	_push_in()
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#A9B4B4"))
	for i in 5:    # fog bands
		draw_rect(Rect2(0, h * (0.15 + i * 0.1), w, h * 0.08), Color(1, 1, 1, 0.06))
	# the platform edge and rails
	draw_colored_polygon(PackedVector2Array([Vector2(0, h * 0.62), Vector2(w, h * 0.58), Vector2(w, h), Vector2(0, h)]), Color("#6F6A60"))
	draw_line(Vector2(0, h * 0.62), Vector2(w, h * 0.58), Color("#D8D2C0"), 8.0)
	draw_line(Vector2(0, h * 0.7), Vector2(w, h * 0.66), Color("#3A3A38"), 5.0)
	# a board on a post with an owl silhouette instead of a station name; no clock in the frame
	var post := Vector2(w * 0.2, h * 0.58)
	draw_line(post, post + Vector2(0, -h * 0.36), Color("#3A3330"), 12.0)
	var board := Rect2(post + Vector2(-110, -h * 0.42), Vector2(220, 120))
	draw_rect(board, Color("#4E5A56"))
	draw_rect(board, Color("#2C2622"), false, 6.0)
	_owl_mark(board.get_center() + Vector2(0, 14), 34, Color("#D8D2C0"))
	# Martha by the old car — the figures of the 3D blockout
	if _car:
		var cs := _car.get_size()
		var ch := h * 0.3
		draw_texture_rect(_car, Rect2(Vector2(w * 0.46, h * 0.62 - ch), Vector2(ch * cs.x / cs.y, ch)), false, Color(0.85, 0.88, 0.9))
	if _martha:
		var ms := _martha.get_size()
		var mh := h * 0.42
		draw_texture_rect(_martha, Rect2(Vector2(w * 0.4, h * 0.64 - mh), Vector2(mh * ms.x / ms.y, mh)), false)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.85, 0.88, 0.9, 0.18))   # mist over everything
