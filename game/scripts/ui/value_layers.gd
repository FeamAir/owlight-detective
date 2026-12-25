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

const ASSETS := ["cu_jul_stand", "cu_gal_tarn", "cu_hall_painting",
	"cu_maze_statues_day", "cu_maze_top", "cu_maze_dial_day", "cu_chap_glass", "cu_chap_altar_glass", "cu_chap_slabs",
	"cu_work_cipher", "cu_maze_chapel_day", "cu_ida_window"]

# --- zone 6 (slice-06-spec 6.4, QA r1 М-8): Ida's sheets taped to the lower panes of her window (cu_ida_window, the
#     blockout frame of art_src/blockout_zone6.gd: the lower panes x 0.369–0.631, y 0.347–0.83), numbered as on the
#     IDA-03 screen; their drawings from values PZ-IDA-03 sheets_markup.
const IDA_SHEET_W := 0.09            # of the picture's width; square sheets
const IDA_SHEET_Y := 0.47           # upper half of the lower panes: clear of the caption plate
const IDA_SHEET_X := {1: [0.435], 2: [0.435, 0.565], 3: [0.41, 0.5, 0.59]}

# --- zone 5 (slice_05.yaml value_layers; slice-05-spec 5.3, 6.x): places projected from the blockout cameras of
#     art_src/blockout_zone5.gd (_closeups) and its geometry (statues blockout_zone4.gd _plaza, glass _glass, slabs
#     _slabs, altar step _altar, cipher _cipher) — fractions of the 1600 × 720 picture, computed 2026-12-12. When the
#     artist repaints a close-up they move with it.
## cu_maze_statues_day: the east statue's medallion (centre, radius of the picture's height).
const STAT_MED := Vector2(0.4726, 0.8865)
const STAT_MED_R := 0.05
## cu_maze_top: the pedestals N, E, S, W from above; the column (the guards' words round its base).
const TOP_PED := {"N": Vector2(0.5362, 0.3991), "E": Vector2(0.5998, 0.6206), "S": Vector2(0.4637, 0.8429), "W": Vector2(0.4002, 0.6206)}
const TOP_COL := Vector2(0.5, 0.608)
## cu_maze_dial_day: the dial plane, a square ±0.3 m round the gnomon (TL = NW, TR = NE, BL = SW, BR = SE corner).
const DIAL_QUAD := [Vector2(0.3824, 0.3359), Vector2(0.6176, 0.3359), Vector2(0.3291, 0.697), Vector2(0.6709, 0.697)]
const DIAL_HOLE_R := 0.8              # the holes' circle, of the half-square (0.24 m of 0.3)
const DIAL_RINGS := [0.32, 0.56]      # the inner and the middle ring under the lid
## The glass composition (the hall painting's canvas, 1.4 × 1.0 m) on each picture: TL, TR, BL, BR.
const GLASS_QUAD := {"cu_chap_glass": [Vector2(0.4018, 0.1629), Vector2(0.5982, 0.1629), Vector2(0.3945, 0.464), Vector2(0.6055, 0.464)],
	"cu_chap_altar_glass": [Vector2(0.4488, 0.1918), Vector2(0.5512, 0.1918), Vector2(0.448, 0.3514), Vector2(0.552, 0.3514)]}
## The words on the altar step (centre of its top face) on the pictures that show it.
const STEP_AT := {"cu_chap_slabs": Vector2(0.5, 0.372), "cu_chap_altar_glass": Vector2(0.5, 0.955)}
## cu_chap_slabs: the 8 slabs of the arc, west to east (PZ-CHAP-02 slabs in this order); half a slab, of the width.
const SLABS := [Vector2(0.2541, 0.4821), Vector2(0.3115, 0.5678), Vector2(0.3813, 0.6303), Vector2(0.4595, 0.6633),
	Vector2(0.5405, 0.6633), Vector2(0.6187, 0.6303), Vector2(0.6885, 0.5678), Vector2(0.7459, 0.4821)]
const SLAB_HALF := 0.0265
## The sign's radius, of half a slab (QA zone 5 paint r1 Н-6: 0.62 gave 3–3.5 mm signs on a phone; 0.85 — ≥ 4 mm, the
## moon's crescent ~65 px on 2340 × 1080, still inside its slab).
const SLAB_SIGN := 0.85
## cu_work_cipher: where the paper strip leaves the printing head; the printed strip is shown pulled out to the right
## along the table (it is 12 cm long — at this distance its dials would be a few pixels).
const STRIP_AT := Vector2(0.372, 0.468)
const BRASS := Color(0.69, 0.54, 0.24)
## cu_maze_chapel_day: the round lock on the door (cu_zones chapel_lock), its radius of the picture's height.
const LOCK_AT := Vector2(0.5, 0.5897)
const LOCK_R := 0.034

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
	return asset in ASSETS or ValueLayers9.has_layer(asset) or ValueLayers8.has_layer(asset)   # zones 9, 8: own files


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
	if ValueLayers9.has_layer(asset):          # zone 9 (slice-09-spec 10): its own file, sprites of artist 2
		ValueLayers9.draw(ci, asset, pic, f, g.data, g.state)
		return
	if ValueLayers8.has_layer(asset):          # zone 8 (QA zone 8 paint r1 С-3…С-5): rings, hammers, the boxes
		ValueLayers8.draw(ci, asset, pic, f, g.data, g.state)
		return
	match asset:
		"cu_jul_stand":
			draw_score_marks(ci, pic, g.data.values("PZ-JUL-01", g.state.difficulty), g.data.values("PZ-JUL-02", g.state.difficulty))
		"cu_gal_tarn":
			var y: Variant = g.data.values("PZ-MUS-02", g.state.difficulty).get("veronica_year", "")
			draw_tarn(ci, pic, f, str(int(y)) if (y is float or y is int) else str(y), g.t("gal.plaque.tarn"))
		"cu_hall_painting":
			draw_painting_stars(ci, pic, g.data.values("SNAP-HALL-PAINTING", g.state.difficulty))
		"cu_maze_statues_day":
			var ped: Array = g.data.values("PZ-MAZE-02", g.state.difficulty).get("pedestals", [])
			if ped.size() > 1:
				var r := STAT_MED_R * pic.size.y
				SignDraw.draw(ci, str(ped[1]), _at(pic, STAT_MED), r * 0.8, Color(0.18, 0.13, 0.06), BRASS.darkened(0.1))
		"cu_maze_top":
			draw_maze_top(ci, pic, f, g.data.values("PZ-MAZE-02", g.state.difficulty), g.t("doc.maze.guards"))
		"cu_maze_dial_day":
			draw_dial(ci, pic, g.data, g.state)
		"cu_chap_glass", "cu_chap_altar_glass":
			draw_glass(ci, asset, pic, g.data, g.state)
			if STEP_AT.has(asset):
				_step_text(ci, pic, f, STEP_AT[asset], g.t("doc.chap.altar"))
		"cu_chap_slabs":
			var slabs: Array = g.data.values("PZ-CHAP-02", g.state.difficulty).get("slabs", [])
			for k in mini(slabs.size(), SLABS.size()):
				SignDraw.draw(ci, str(slabs[k]), _at(pic, SLABS[k]), SLAB_HALF * pic.size.x * SLAB_SIGN, Color(0.25, 0.23, 0.2))
			_step_text(ci, pic, f, STEP_AT[asset], g.t("doc.chap.altar"))
		"cu_maze_chapel_day":
			if not g.state.gate_open("GT-P09"):
				draw_lock(ci, pic, Zone5Puzzles.chap01_start(g.data, g.state.difficulty), _zone_rect(g.data, asset, "chapel_lock"))
		"cu_ida_window":
			draw_ida_sheets(ci, pic, f, g.data.values("PZ-IDA-03", g.state.difficulty))
		"cu_work_cipher":
			if g.state.is_solved("PZ-WORK-02"):          # the machine ran: the strip is printed (6.3 stage 2)
				draw_strip(ci, pic, g.data.values("PZ-WORK-03", g.state.difficulty))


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


# ------------------------------------------------------------ zone 5

## A zone of world/cu_zones.yaml in fractions of the picture (Rect2() when there is none).
static func _zone_rect(data: GameData, asset: String, zone: String) -> Rect2:
	var z: Dictionary = data.raw.get("cu_zones", {}).get(asset, {}).get("zones", {}).get(zone, {})
	if z.is_empty():
		return Rect2()
	return Rect2(float(z.get("x", 0)), float(z.get("y", 0)), float(z.get("w", 0)), float(z.get("h", 0)))


static func _at(pic: Rect2, f: Vector2) -> Vector2:
	return pic.position + f * pic.size


static func _step_text(ci: CanvasItem, pic: Rect2, font: Font, at: Vector2, txt: String) -> void:
	var fs := int(maxf(10.0, pic.size.y * 0.026))
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := _at(pic, at) + Vector2(-w * 0.5, fs * 0.35)
	ci.draw_string(font, p + Vector2(1, 1), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.95, 0.92, 0.85, 0.5))
	ci.draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.22, 0.2, 0.17))


## The plaza from above: the sign of each pedestal's medallion, the guards' words round the column.
static func draw_maze_top(ci: CanvasItem, pic: Rect2, font: Font, v: Dictionary, words: String) -> void:
	var ped: Array = v.get("pedestals", [])
	var keys := ["N", "E", "S", "W"]
	for i in mini(ped.size(), 4):
		SignDraw.draw(ci, str(ped[i]), _at(pic, TOP_PED[keys[i]]), pic.size.y * 0.02, Color(0.18, 0.13, 0.06), BRASS)
	var fs := int(maxf(10.0, pic.size.y * 0.022))
	var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := _at(pic, TOP_COL) + Vector2(-w * 0.5, pic.size.y * 0.06)
	ci.draw_string(font, p + Vector2(1, 1), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.6))
	ci.draw_string(font, p, words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.95, 0.9, 0.75))


## A point of the dial plane: side index (0 N … 7 NW, clockwise from the noon line) at radius rr of the half-square.
static func _dial_pt(pic: Rect2, side: float, rr: float) -> Vector2:
	var a := TAU * side / 8.0
	var u := 0.5 + 0.5 * rr * sin(a)
	var w := 0.5 - 0.5 * rr * cos(a)          # north (the chapel) is away from the camera: the top of the quad
	return _at(pic, _quad(DIAL_QUAD, u, w))


## The sundial: the plugs seated from the start (easy), once the gnomon is in — its shadow to the NW; after MAZE-03 —
## the outer ring locked (every sign on its side), the lid gone, the inner and middle rings, the shadow across all three
## (the code of the chapel — SNAP-MAZE-DIAL).
static func draw_dial(ci: CanvasItem, pic: Rect2, data: GameData, st: GameState) -> void:
	var v := data.values("PZ-MAZE-03", st.difficulty)
	var solved := st.is_solved("PZ-MAZE-03")
	var r := pic.size.y * 0.024
	var ink := Color(0.16, 0.12, 0.05)
	var outer := {}
	if solved:
		for sg in Zone5Puzzles.SIGNS:
			outer[Zone5Puzzles.side_of(data, sg)] = sg
	else:
		outer = Zone5Puzzles.maze03_seated(data, v)
	for h in outer:
		SignDraw.draw(ci, str(outer[h]), _dial_pt(pic, float(h), DIAL_HOLE_R), r, ink, BRASS.lightened(0.2))
	var shadow := float(Zone5Puzzles.SIDES.find(str(v.get("shadow", "NW"))))
	# the gnomon's shadow: a see-through band under the signs, so the code stays readable (QA zone 5 r1 М-3)
	if solved or st.has("seen.z5_gnomon_set"):
		var tip := _dial_pt(pic, shadow, 1.0 if solved else DIAL_HOLE_R * 0.8)
		ci.draw_line(_dial_pt(pic, 0.0, 0.0), tip, Color(0.08, 0.06, 0.03, 0.3), maxf(3.0, r * 1.2))
	if solved:
		var rings: Dictionary = v.get("rings", {})
		for ri in 2:
			var arr: Array = rings.get("inner" if ri == 0 else "middle", [])
			for k in mini(arr.size(), 8):
				var lit := k == int(shadow) and bool(v.get("glint_on_shadow", false))
				var at := _dial_pt(pic, float(k), DIAL_RINGS[ri])
				if lit:                                   # easy only (spec 6.6; QA zone 5 r2 О-5)
					ci.draw_arc(at, r * 1.05, 0, TAU, 24, Color(0.1, 0.07, 0.03), maxf(1.5, r * 0.12))   # under the shadow
				SignDraw.draw(ci, str(arr[k]), at, r * 0.8, ink, Color(1.0, 0.86, 0.5) if lit else BRASS)


static func _glass_pt(asset: String, pic: Rect2, uv: Array) -> Vector2:
	return _at(pic, _quad(GLASS_QUAD[asset], float(uv[0]), float(uv[1])))


## The chapel glass: the 7 faceted stars at LL-2's places; the lead line from the owl's eye through the stars of the
## level's line (easy — from the start, numbered; normal / hard — once the spot found the eye); the marks «star → slab»
## (the glint's sign) of the stars lit (PZ-CHAP-02 progress, all of the line once solved).
static func draw_glass(ci: CanvasItem, asset: String, pic: Rect2, data: GameData, st: GameState) -> void:
	var v := data.values("PZ-CHAP-02", st.difficulty)
	var src := data.values(str(v.get("stars_from", "SNAP-HALL-PAINTING")), st.difficulty)
	var stars: Dictionary = src.get("star_pos", {})
	var line: Array = v.get("line", [])
	var solved := st.is_solved("PZ-CHAP-02")
	var prog: Dictionary = st.puzzle_progress.get("PZ-CHAP-02", {}) if typeof(st.puzzle_progress.get("PZ-CHAP-02")) == TYPE_DICTIONARY else {}
	var marked: Array = line.duplicate() if solved else Array(prog.get("marked", []))
	var show_line := str(v.get("line_visible", "after_eye")) == "from_start" or solved or st.has("seen.z5_glass_eye")
	var r := maxf(2.0, pic.size.y * (0.006 if asset == "cu_chap_glass" else 0.004))
	if show_line:
		var prev := _glass_pt(asset, pic, Array(src.get("eye", [0.61, 0.31])))
		for i in line.size():
			if not stars.has(line[i]):
				continue
			var p := _glass_pt(asset, pic, stars[line[i]])
			ci.draw_line(prev, p, Color(0.12, 0.12, 0.13, 0.9), maxf(1.0, r * 0.4))
			prev = p
	var glint: Dictionary = v.get("glint", {})
	for sid in stars:
		var p := _glass_pt(asset, pic, stars[sid])
		ci.draw_circle(p, r * 1.8, Color(0.75, 0.85, 1.0, 0.25))
		ci.draw_circle(p, r, Color(0.85, 0.92, 1.0))
		if show_line and bool(v.get("numbered_marks", false)) and line.has(sid):
			ci.draw_string(ThemeDB.fallback_font, p + Vector2(r * 1.6, -r * 1.2), str(line.find(sid) + 1),
				HORIZONTAL_ALIGNMENT_LEFT, -1, int(maxf(9.0, r * 3.0)), Color(1, 0.9, 0.6))
		if marked.has(sid) and glint.has(sid):
			# QA zone 5 r1 Б-1: the mark «star → slab» large enough to read (was r × 1.6 ≈ 0.5–1.2 mm on a phone)
			var mr := maxf(r * 1.6, pic.size.y * 0.022)
			var mp := p + Vector2(mr * 1.3, -mr * 1.3)
			ci.draw_line(p, mp, Color(1.0, 0.86, 0.5, 0.8), maxf(1.0, mr * 0.08))
			SignDraw.draw(ci, str(glint[sid]), mp, mr, Color(0.2, 0.15, 0.05), Color(1.0, 0.86, 0.5))


## The printed strip (6.3): a paper band with a row of small dials, one hand each; the face by level (dial_face).
static func draw_strip(ci: CanvasItem, pic: Rect2, v: Dictionary) -> void:
	var strip: Array = v.get("strip", [])
	if strip.is_empty():
		return
	var rr := pic.size.y * 0.03
	var gap := rr * 0.35
	var start := _at(pic, STRIP_AT)
	var band := Rect2(start + Vector2(0, -rr - gap), Vector2(strip.size() * (rr * 2 + gap) + gap, rr * 2 + gap * 2))
	ci.draw_line(start, band.position + Vector2(0, band.size.y * 0.5), Color(0.93, 0.9, 0.82), maxf(2.0, rr * 0.3))
	ci.draw_rect(band, Color(0.93, 0.9, 0.82))
	var face := str(v.get("dial_face", "numerals_all"))
	var ink := Color(0.1, 0.1, 0.1)
	var font := ThemeDB.fallback_font
	var fs := int(maxf(7.0, rr * 0.42))
	for i in strip.size():
		var c := band.position + Vector2(gap + rr + i * (rr * 2 + gap), band.size.y * 0.5)
		ci.draw_arc(c, rr, 0, TAU, 28, ink, 1.5)
		for h in range(1, 13):
			var a := TAU * h / 12.0 - PI / 2
			var dir := Vector2(cos(a), sin(a))
			if face == "numerals_all" or (face == "marks_quarters" and h % 3 == 0):
				ci.draw_string(font, c + dir * rr * 0.7 + Vector2(-fs * 0.3, fs * 0.35), str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
			else:
				ci.draw_line(c + dir * rr * 0.95, c + dir * rr * (0.72 if h % 3 == 0 else 0.84), ink, 2.0 if h % 3 == 0 else 1.0)
		var ha := TAU * int(strip[i]) / 12.0 - PI / 2
		ci.draw_line(c, c + Vector2(cos(ha), sin(ha)) * rr * 0.78, ink, 2.0)
		ci.draw_circle(c, 2.0, ink)


## The chapel lock (6.7): three rings, the engraved «shadow» line up, the sign under it on each ring (values start).
static func draw_lock(ci: CanvasItem, pic: Rect2, under_line: Array, zone: Rect2 = Rect2()) -> void:
	var c := _at(pic, LOCK_AT)
	var r := LOCK_R * pic.size.y
	if zone.size != Vector2.ZERO:                    # the render's zone (cu_zones chapel_lock) wins over the constant
		c = _at(pic, zone.get_center())
		r = zone.size.y * 0.5 * pic.size.y
	ci.draw_line(c, c + Vector2(0, -r), Color(0.1, 0.08, 0.04, 0.7), 1.5)
	for i in mini(under_line.size(), 3):
		var rr := r * (0.35 + 0.3 * i)
		ci.draw_arc(c, rr + r * 0.15, 0, TAU, 24, Color(0.3, 0.22, 0.08), 1.0)
		SignDraw.draw(ci, str(under_line[i]), c + Vector2(0, -rr), maxf(2.0, r * 0.12), Color(0.16, 0.12, 0.05), BRASS.lightened(0.2))


## cu_ida_window: Ida's sheets on the glass, a bit translucent (the light through them), their numbers above.
static func draw_ida_sheets(ci: CanvasItem, pic: Rect2, font: Font, v: Dictionary) -> void:
	var sheets: Array = v.get("sheets", [])
	var xs: Array = IDA_SHEET_X.get(sheets.size(), [])
	var side := IDA_SHEET_W * pic.size.x
	for i in mini(sheets.size(), xs.size()):
		var c := _at(pic, Vector2(float(xs[i]), IDA_SHEET_Y))
		var r := Rect2(c - Vector2(side, side) * 0.5, Vector2(side, side))
		TracingDraw.sheet(ci, r, v.get("sheets_markup", {}).get(str(sheets[i]), []), v.get("grid", [7, 7]),
			Color(0.2, 0.22, 0.35), Color(0.97, 0.95, 0.88, 0.88), maxf(2.0, side / 60.0))
		if sheets.size() > 1:
			ci.draw_string(font, r.position + Vector2(0, -8), "№%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1,
				int(maxf(18.0, pic.size.y * 0.035)), Color(0.97, 0.95, 0.88))
