class_name ValueLayers
extends RefCounted
## Value layers over painted pictures (slice_03.yaml value_layers; spec 10.2): what the engine draws from values / the
## language on top of a painted close-up, so the art never carries a number. One place for every window that shows
## the picture — the close-up (CloseupScreen), the item card of a tap (ItemCard) and the notebook snapshot
## (SnapshotView): QA release-v14 К-3 — the card of the stand and of Tarn's portrait showed the bare painting.
##   cu_jul_stand — Julian's pencil rings with ♠ round the spade bars (PZ-JUL-01), the teacher's red rings (hard), the
##                  coloured dots of the phrase above the notes (PZ-JUL-02; coffee on the smudged ones);
##   cu_gal_tarn  — the canvas date (PZ-MUS-02 veronica_year) and the plaque text gal.plaque.tarn;
##   cu_hall_painting — painting_stars (slice-05-spec v0.4 6.8a, LL-2): 7 small dim stars in the painted night sky at
##                  SNAP-HALL-PAINTING star_pos (fractions of the canvas, y down); the moon and the owl are painted.
## Places are fractions of the painted picture (1600×720), measured on the frames of 2026-12-12; when the artist
## repaints a close-up they move with it.

const ASSETS := ["cu_jul_stand", "cu_gal_tarn", "cu_hall_painting"]

# --- the stand: the open score. Pages as quads (TL, TR, BL, BR); staves of the right page in page v.
const STAND_RIGHT := [Vector2(0.503, 0.215), Vector2(0.678, 0.208), Vector2(0.466, 0.722), Vector2(0.644, 0.764)]
const STAND_LEFT := [Vector2(0.375, 0.222), Vector2(0.494, 0.215), Vector2(0.325, 0.715), Vector2(0.459, 0.722)]
## Three bars a staff on every other staff, in reading order (QA v14 С-7: 10 bars of hard on 8 staves put bar 9 on bar
## 1's place): 12 slots, bar b on row (b − 1) / 3, column (b − 1) % 3. Rows are ≥ 0.21 of the page apart and columns 0.3,
## so the rings (BAR_RING) never touch.
const STAND_ROWS := [0.16, 0.37, 0.59, 0.87]
const STAND_COLS := [0.2, 0.5, 0.8]

# --- Tarn's portrait: the frame, the canvas corner on the plain background, the painted plate under the frame.
const TARN_FRAME := Rect2(0.3625, 0.104, 0.2813, 0.646)
const TARN_DATE_AT := Vector2(0.606, 0.215)        # baseline end of the date: upper right corner of the canvas, background
const TARN_PLATE := Rect2(0.4675, 0.775, 0.0725, 0.0486)

# --- the hall painting «Сова над озером»: the canvas inside the frame (measured on the painted frame, 2026-12-12:
#     x 478…1124, y 126…584 px of 1600 × 720; the moon centre 0.22 / 0.14 and the owl's eye 0.61 / 0.30 of it).
const HALL_CANVAS := Rect2(0.2988, 0.175, 0.4038, 0.636)
const STAR_R := 0.0045                              # the star's core, of the picture's height
const STAR_COL := Color(0.93, 0.92, 0.8, 0.75)


static func has_layer(asset: String) -> bool:
	return asset in ASSETS


static func _game() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Game")


## Draws the asset's layers over pic (the screen rect of the whole picture inside ci).
static func draw(ci: CanvasItem, asset: String, pic: Rect2, font: Font = null) -> void:
	if not has_layer(asset):
		return
	var g := _game()
	if g == null or g.data == null or g.state == null:
		return
	var f: Font = font if font != null else ThemeDB.fallback_font
	match asset:
		"cu_jul_stand":
			draw_score_marks(ci, pic, g.data.values("PZ-JUL-01", g.state.difficulty), g.data.values("PZ-JUL-02", g.state.difficulty))
		"cu_gal_tarn":
			var y: Variant = g.data.values("PZ-MUS-02", g.state.difficulty).get("veronica_year", "")
			draw_tarn(ci, pic, f, str(int(y)) if (y is float or y is int) else str(y), g.t("gal.plaque.tarn"))
		"cu_hall_painting":
			draw_painting_stars(ci, pic, g.data.values("SNAP-HALL-PAINTING", g.state.difficulty))


## A Control over a picture of texture size tex_size shown KEEP_ASPECT (centred) in the control's own rect: add it as a
## sibling of the picture with the same rect (and rotation). Named «ValueLayer» (tests find it).
static func overlay(asset: String, tex_size: Vector2) -> Control:
	var c := Control.new()
	c.name = "ValueLayer"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("asset", asset)
	c.draw.connect(func() -> void:
		var k := minf(c.size.x / maxf(tex_size.x, 1.0), c.size.y / maxf(tex_size.y, 1.0))
		draw(c, asset, Rect2((c.size - tex_size * k) * 0.5, tex_size * k)))
	c.resized.connect(c.queue_redraw)
	return c


static func _quad(q: Array, u: float, v: float) -> Vector2:
	return (q[0] as Vector2).lerp(q[1], u).lerp((q[2] as Vector2).lerp(q[3], u), v)


## Where bar b sits on the right page (picture fraction) — one slot per bar, in order (tests: no two overlap).
static func bar_slot(b: int) -> Vector2:
	var row := mini((b - 1) / 3, STAND_ROWS.size() - 1)
	return _quad(STAND_RIGHT, STAND_COLS[(b - 1) % 3], STAND_ROWS[row])


## Ring radius as a fraction of the picture height: fits between staves two apart and between the two columns.
const BAR_RING := 0.034


static func draw_score_marks(ci: CanvasItem, pic: Rect2, v1: Dictionary, v2: Dictionary) -> void:
	var at := func(p: Vector2) -> Vector2: return pic.position + p * pic.size
	var r := pic.size.y * BAR_RING
	var w := maxf(2.0, r * 0.16)
	var pencil := Color(0.22, 0.2, 0.2, 0.9)
	for b in Array(v1.get("spades", [])):
		var c: Vector2 = at.call(bar_slot(int(b)))
		ci.draw_arc(c, r, 0, TAU, 28, pencil, w)
		_spade(ci, c + Vector2(r * 1.15, -r * 0.95), r * 0.42, pencil)        # the ♠ at the ring's upper right
	for b in Array(v1.get("teacher_circles", [])):
		ci.draw_arc(at.call(bar_slot(int(b))), r, 0, TAU, 28, Color(0.75, 0.15, 0.12), w)
	var phrase: Array = v2.get("phrase", [])
	var smudged: Array = Array(v2.get("smudged", [])).map(func(x: Variant) -> int: return int(x))
	for i in phrase.size():
		var d: Vector2 = at.call(_quad(STAND_LEFT, 0.12 + 0.8 * (i + 0.5) / phrase.size(), 0.07))
		if smudged.has(i + 1):
			ci.draw_circle(d, r * 0.55, Color(0.4, 0.25, 0.12, 0.85))        # coffee
		else:
			ci.draw_circle(d, r * 0.32, Zone3PuzzleScreen.METAL_COLOR.get(str(phrase[i]), Color.WHITE))
			ci.draw_arc(d, r * 0.32, 0, TAU, 16, pencil, 1.5)


static func _spade(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(c + Vector2(-r * 0.45, r * 0.1), r * 0.5, col)
	ci.draw_circle(c + Vector2(r * 0.45, r * 0.1), r * 0.5, col)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.95, 0), c + Vector2(0, -r * 1.1), c + Vector2(r * 0.95, 0)]), col)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, r * 0.2), c + Vector2(-r * 0.4, r * 1.0), c + Vector2(r * 0.4, r * 1.0)]), col)


## The plaque under the frame (QA v14 С-8): never wider than the frame, from the painted plate down to the picture's
## bottom; the text wraps and takes the largest size up to FONT_UI that fits.
static func tarn_plaque_rect(pic: Rect2, font: Font, txt: String) -> Array:
	var maxw := TARN_FRAME.size.x * pic.size.x
	var top := pic.position.y + TARN_PLATE.position.y * pic.size.y
	var maxh := pic.end.y - top - 2.0
	var fs := UiKit.FONT_UI
	var tsz := Vector2.ZERO
	while fs > 10:
		tsz = font.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, maxw - fs, fs)
		if tsz.y + fs * 0.4 <= maxh:
			break
		fs -= 1
	var w := minf(maxw, maxf(TARN_PLATE.size.x * pic.size.x, tsz.x + fs))
	var h := minf(maxh, maxf(TARN_PLATE.size.y * pic.size.y, tsz.y + fs * 0.4))
	var cx := pic.position.x + TARN_PLATE.get_center().x * pic.size.x
	return [Rect2(cx - w * 0.5, top, w, h), fs]


static func draw_tarn(ci: CanvasItem, pic: Rect2, font: Font, year: String, txt: String) -> void:
	# the date: in the canvas corner on the plain background, painted-gold digits
	var fs := clampi(int(pic.size.y * 0.05), 18, UiKit.FONT_UI)
	var end := pic.position + TARN_DATE_AT * pic.size
	var w := font.get_string_size(year, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	# dark umber on the light background of the canvas (QA v14 С-8: readable, not over the coat)
	ci.draw_string(font, Vector2(end.x - w, end.y), year, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#2E2014"))
	var pr_fs := tarn_plaque_rect(pic, font, txt)
	var pr: Rect2 = pr_fs[0]
	var pfs: int = pr_fs[1]
	ci.draw_rect(pr, Color("#B08A3E"))
	ci.draw_rect(pr, Color("#5A4420"), false, 2.0)
	ci.draw_multiline_string(font, Vector2(pr.position.x + pfs * 0.5, pr.position.y + pfs * 0.2 + font.get_ascent(pfs)), txt,
		HORIZONTAL_ALIGNMENT_CENTER, pr.size.x - pfs, pfs, -1, Color("#2A1E14"))


## The screen point of a canvas fraction of the hall painting.
static func painting_point(pic: Rect2, at: Array) -> Vector2:
	var c := Rect2(pic.position + HALL_CANVAS.position * pic.size, HALL_CANVAS.size * pic.size)
	return c.position + Vector2(float(at[0]), float(at[1])) * c.size


## painting_stars: a faint halo and a small four-pointed glint per star — dim, as if painted in the night sky.
static func draw_painting_stars(ci: CanvasItem, pic: Rect2, v: Dictionary) -> void:
	var stars: Dictionary = v.get("star_pos", {})
	var r := maxf(1.5, STAR_R * pic.size.y)
	for sid in stars:
		var p := painting_point(pic, stars[sid])
		ci.draw_circle(p, r * 2.6, Color(STAR_COL, 0.12))
		ci.draw_line(p - Vector2(r * 2.2, 0), p + Vector2(r * 2.2, 0), Color(STAR_COL, 0.35), maxf(1.0, r * 0.35))
		ci.draw_line(p - Vector2(0, r * 2.2), p + Vector2(0, r * 2.2), Color(STAR_COL, 0.35), maxf(1.0, r * 0.35))
		ci.draw_circle(p, r, STAR_COL)
