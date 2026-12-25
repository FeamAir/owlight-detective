class_name ValueLayers8
extends RefCounted
## Zone 8 drawn by values over the painting (QA zone 8 paint r1 С-3…С-5; slice-08-spec 6.3, 6.7): one painting for
## every level and both builds, the engine draws what the level changes, on the close-up (ValueLayers → CloseupScreen,
## CloseupLayers behind a screen or a document) and on the panorama (decals «value8», explore_screen → PanoramaView).
##   cu_sec_safe / VP-SEC-1     the safe's rings: PZ-SEC-02.<lvl>.rings (3 / 4 / 5), the middle n of the five places;
##   cu_mus_pianola / VP-MUS-1  the five hammers: R red circle, Y yellow square, G green triangle, B blue diamond,
##                              W white hexagon (Zone8Puzzles.NOTES, the keys of the puzzle screen; Zone8Snaps.note);
##   cu_mus_boxes / VP-MUS-1    the boxes in the glass case: the figures of PZ-MUS-03.<lvl>.boxes — bird, mill, boat,
##                              carousel, the house with the clock (LL-3) always; the owl on Н and С, the drummer on С.
## Places: on the panoramas artist 1's neutral spots (PANO); on the close-ups the painting's own knobs and squares
## (measured) and the blockout's case (art_src/value_places.gd --points=res://art_src/value_points_zone8.gd) —
## fractions of the 1600×720 picture (x, y, radius of the height). Under the rings and the hammers the engine lays the
## surface's own colour (sampled from the picture beside the place), so the painted five knobs and the painted
## squares never show through; on a neutral repaint this is the same colour.

const ASSETS := ["cu_sec_safe", "cu_mus_pianola", "cu_mus_boxes"]

## cu_sec_safe: the five ring places on the door, left to right — measured on the painting (its five knobs; the
## blockout's projection is 0.398…0.603, y 0.43, r 0.046).
const RINGS := [Vector3(0.4169, 0.4292, 0.0396), Vector3(0.4606, 0.4292, 0.0396), Vector3(0.5044, 0.4292, 0.0396),
	Vector3(0.5481, 0.4292, 0.0396), Vector3(0.5913, 0.4292, 0.0396)]
## cu_mus_pianola: the five hammers over the keys, left to right (R Y G B W) — measured on the painting (its five
## squares; the blockout's projection is 0.288…0.725, y 0.544…0.564, r 0.029).
const HAMMERS := [Vector3(0.2438, 0.5625, 0.031), Vector3(0.3519, 0.5660, 0.031), Vector3(0.4731, 0.5695, 0.031),
	Vector3(0.5925, 0.5730, 0.031), Vector3(0.7125, 0.5800, 0.031)]
## cu_mus_boxes: the slots of the glass case (the box's centre; the figure stands on it) — measured by artist 1 on the
## repainted empty case (art_src/value_points_zone8.gd CU_CASE: four on the upper shelf, three on the bottom).
const CASE := {"top_1": Vector3(0.2750, 0.3600, 0.1150), "top_2": Vector3(0.4250, 0.3600, 0.1150),
	"top_3": Vector3(0.5750, 0.3600, 0.1150), "top_4": Vector3(0.7250, 0.3600, 0.1150),
	"low_1": Vector3(0.3100, 0.7170, 0.1110), "low_2": Vector3(0.5000, 0.7170, 0.1110), "low_3": Vector3(0.6900, 0.7170, 0.1110)}
## The slot of each figure: the upper shelf the house, the mill, the boat, the drummer; the lower one the carousel,
## the bird, the owl — the same thing in the same place on every level, an empty place where the level has none.
const SLOT := {"house": "top_1", "mill": "top_2", "boat": "top_3", "drummer": "top_4",
	"carousel": "low_1", "bird": "low_2", "owl": "low_3"}
## Artist 1's neutral places on the panoramas (docs/art/zone8-paint-log.md «Чистые места для движка»: u, v of the
## frame → yaw = (u − 0.5)·360, pitch = (0.5 − v)·180): the rings in the plain strip of the door (u 0.9497…0.9563,
## v 0.5386…0.5474; the slope of the blockout's row), the hammers on their plain felt squares, the boxes standing on
## the empty shelves (the upper on the glass v 0.546, the lower on the bottom v 0.601; the lower row starts right of
## Tarn's plate, u ≤ 0.231). A box with its figure is ~1.9 r high, its foot 0.6 r below the place. {vp: {place:
## [yaw, pitch, size_deg]}}.
const PANO := {
	"VP-SEC-1": {"sec_ring_1": [162.13, -7.53, 0.5], "sec_ring_2": [162.61, -7.63, 0.5], "sec_ring_3": [163.08, -7.74, 0.5],
		"sec_ring_4": [163.56, -7.84, 0.5], "sec_ring_5": [164.03, -7.95, 0.5]},
	"VP-MUS-1": {"mus_hammer_1": [66.46, -17.66, 1.62], "mus_hammer_2": [73.04, -18.54, 1.62], "mus_hammer_3": [80.32, -19.15, 1.62],
		"mus_hammer_4": [88.16, -19.51, 1.62], "mus_hammer_5": [96.05, -19.6, 1.62],
		"mus_case_top_1": [263.97, -6.12, 7.2], "mus_case_top_2": [271.27, -6.12, 7.2], "mus_case_top_3": [278.57, -6.12, 7.2],
		"mus_case_top_4": [285.87, -6.12, 7.2], "mus_case_low_1": [267.95, -16.02, 7.2], "mus_case_low_2": [276.65, -16.02, 7.2],
		"mus_case_low_3": [285.35, -16.02, 7.2]}}

const BRASS := Color("#B8923E")
const BRASS_DARK := Color("#6E5420")
const GOLD := Color("#D2AE52")
const GOLD_DARK := Color("#5C4416")
const WAVE := Color("#3A5A7A")
const BOX_COL := {"house": Color("#6A3A22"), "mill": Color("#3A4A6A"), "boat": Color("#7A4A26"),
	"drummer": Color("#4A5A3A"), "carousel": Color("#3E5A3A"), "bird": Color("#2E4A6E"), "owl": Color("#7A3E22")}


static func has_layer(asset: String) -> bool:
	return asset in ASSETS


static func _lvl(st: GameState) -> String:
	return st.difficulty if st else "hard"


## The number of rings of the level (PZ-SEC-02.<lvl>.rings).
static func ring_count(data: GameData, lvl: String) -> int:
	return int(data.values("PZ-SEC-02", lvl).get("rings", 5))


## The middle n of five places: the ring k of n (0-based) at the fraction of the row of five.
static func ring_slot(k: int, n: int) -> float:
	return 2.0 + float(k) - float(n - 1) * 0.5


## The figures in the case on the level (PZ-MUS-03.<lvl>.boxes), in the order of SLOT.
static func figures(data: GameData, lvl: String) -> Array:
	var boxes: Dictionary = data.values("PZ-MUS-03", lvl).get("boxes", {})
	var out: Array = []
	for f in SLOT:
		if boxes.has(f):
			out.append(f)
	return out


static func draw(ci: CanvasItem, asset: String, pic: Rect2, font: Font, data: GameData, st: GameState) -> void:
	if pic.size.x <= 0.0 or data == null:
		return
	var lvl := _lvl(st)
	var at := func(q: Vector3) -> Vector2: return pic.position + Vector2(q.x, q.y) * pic.size
	var h := pic.size.y
	var tex := data.texture("cu", asset)
	match asset:
		"cu_sec_safe":
			if st and st.is_solved("PZ-SEC-02"):
				return                                   # the door is open (patch sec_safe_open)
			var n := ring_count(data, lvl)
			for q in RINGS:                              # the painted knobs go under the door's own colour
				_cover_disc(ci, at.call(q), float(q.z) * h * 1.25, _sample(tex, Vector2(q.x, q.y - q.z * 2.2)))
			for k in n:
				var q := _lerp_row(RINGS, ring_slot(k, n))
				ring(ci, at.call(q), float(q.z) * h)
		"cu_mus_pianola":
			for i in HAMMERS.size():
				var q: Vector3 = HAMMERS[i]
				var c: Vector2 = at.call(q)
				var r := float(q.z) * h
				var gap := _sample(tex, Vector2(q.x + q.z * 2.0 * pic.size.y / pic.size.x, q.y))
				ci.draw_rect(Rect2(c - Vector2(r, r) * 1.3, Vector2(r, r) * 2.6), gap)
				hammer(ci, c, r, str(Zone8Puzzles.NOTES[i]))
		"cu_mus_boxes":
			for f in figures(data, lvl):
				var q: Vector3 = CASE.get(SLOT[f], Vector3.ZERO)
				if q != Vector3.ZERO:
					music_box(ci, str(f), at.call(q), float(q.z) * h)


## A place between the places of a row (t = 0 … size − 1).
static func _lerp_row(row: Array, t: float) -> Vector3:
	var i := clampi(int(floor(t)), 0, row.size() - 2)
	return (row[i] as Vector3).lerp(row[i + 1], t - float(i))


# ------------------------------------------------------------ the panoramas

## The decals «value8» of a viewpoint on the level: [{kind, what, yaw, pitch, size_deg, …}].
static func pano_decals(data: GameData, st: GameState, vp: String) -> Array:
	var places: Dictionary = PANO.get(vp, {})
	if places.is_empty():
		return []
	var lvl := _lvl(st)
	var out: Array = []
	var dec := func(what: String, p: Array, extra: Dictionary) -> void:
		var d := {"kind": "value8", "what": what, "sign": "", "yaw": float(p[0]), "pitch": float(p[1]), "size_deg": float(p[2])}
		d.merge(extra)
		out.append(d)
	if places.has("sec_ring_1") and not (st and st.is_solved("PZ-SEC-02")):
		var row: Array = []
		for k in 5:
			var p: Array = places["sec_ring_%d" % (k + 1)]
			row.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
			dec.call("ring_cover", p, {})
		var n := ring_count(data, lvl)
		for k in n:
			var q := _lerp_row(row, ring_slot(k, n))
			dec.call("ring", [q.x, q.y, q.z], {})
	if places.has("mus_hammer_1"):
		for k in 5:
			dec.call("hammer", places["mus_hammer_%d" % (k + 1)], {"note": str(Zone8Puzzles.NOTES[k])})
	for f in figures(data, lvl):
		var key := "mus_case_" + str(SLOT[f])
		if places.has(key):
			dec.call("box", places[key], {"figure": str(f)})
	return out


## One decal at its place on screen (c) of diameter px (PanoramaView._draw_world; pano — its texture to sample the
## surface under the covers).
static func draw_decal(ci: CanvasItem, dc: Dictionary, c: Vector2, px: float, pano: Texture2D) -> void:
	var r := px * 0.5
	if r < 0.75:
		return                                           # the view is not laid out yet / too far to show
	match str(dc.get("what", "")):
		"ring_cover":
			_cover_disc(ci, c, r * 1.25, _sample_pano(pano, float(dc["yaw"]), float(dc["pitch"]) + float(dc["size_deg"]) * 1.1))
		"ring":
			ring(ci, c, r)
		"hammer":
			var gap := _sample_pano(pano, float(dc["yaw"]) + float(dc["size_deg"]) * 1.0, float(dc["pitch"]))
			ci.draw_rect(Rect2(c - Vector2(r, r) * 1.3, Vector2(r, r) * 2.6), gap)
			hammer(ci, c, r, str(dc.get("note", "R")))
		"box":
			music_box(ci, str(dc.get("figure", "")), c, r)


# ------------------------------------------------------------ the surface under a cover

static var _images: Dictionary = {}


static func _image(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var key := tex.resource_path if tex.resource_path != "" else str(tex.get_rid())
	if not _images.has(key):
		var img := tex.get_image()
		if img != null and img.is_compressed():
			img.decompress()
		_images[key] = img
	return _images[key]


## The colour of the picture at uv (a 5×5 mean); a dark neutral when there is no picture.
static func _sample(tex: Texture2D, uv: Vector2) -> Color:
	var img := _image(tex)
	if img == null:
		return Color(0.2, 0.18, 0.15)
	var w := img.get_width()
	var hh := img.get_height()
	var cx := clampi(int(uv.x * w), 2, w - 3)
	var cy := clampi(int(uv.y * hh), 2, hh - 3)
	var acc := Color(0, 0, 0, 0)
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			acc += img.get_pixel(cx + dx, cy + dy)
	acc = acc / 25.0
	acc.a = 1.0
	return acc


## The panorama's colour at a local yaw / pitch (equirectangular, yaw 0 in the middle: pano_bake.py).
static func _sample_pano(tex: Texture2D, yaw: float, pitch: float) -> Color:
	return _sample(tex, Vector2(fposmod(0.5 + yaw / 360.0, 1.0), 0.5 - pitch / 180.0))


static func _cover_disc(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(c, r, col)


# ------------------------------------------------------------ the things

## A brass dial of the safe: the rim, the face, the pointer up.
static func ring(ci: CanvasItem, c: Vector2, r: float) -> void:
	ci.draw_circle(c, r, BRASS_DARK)
	ci.draw_circle(c, r * 0.84, BRASS)
	ci.draw_circle(c + Vector2(-r * 0.2, -r * 0.25), r * 0.35, BRASS.lightened(0.25))
	ci.draw_line(c, c + Vector2(0, -r * 0.7), BRASS_DARK, maxf(1.0, r * 0.12))
	ci.draw_arc(c, r * 0.84, 0, TAU, 28, BRASS_DARK, maxf(1.0, r * 0.06))


## A pianola hammer: the felt head in the note's colour and shape (as the keys of the puzzle screen).
static func hammer(ci: CanvasItem, c: Vector2, r: float, n: String) -> void:
	Zone8Snaps.note(ci, c, r * 0.8, n)


## A music box with its figure on the lid (spec 13.2 п. 6: the owl sitting with folded wings, the bird in flight with
## open wings, horses on the carousel, the boat on waves, the mill's arms not like a sail).
static func music_box(ci: CanvasItem, f: String, c: Vector2, r: float) -> void:
	var w := r * 1.7
	var bh := r * 0.75
	var col: Color = BOX_COL.get(f, Color("#5A3A22"))
	var box := Rect2(c.x - w * 0.5, c.y - bh * 0.2, w, bh)
	ci.draw_rect(box, col)
	ci.draw_rect(Rect2(box.position, Vector2(w, bh * 0.18)), col.lightened(0.2))
	ci.draw_rect(box, col.darkened(0.45), false, maxf(1.0, r * 0.04))
	var base := Vector2(c.x, box.position.y)              # the figure stands on the lid
	figure(ci, f, base, r * 1.15)


## A gold figure of height ~h standing at base (its foot).
static func figure(ci: CanvasItem, f: String, base: Vector2, h: float) -> void:
	var lw := maxf(1.0, h * 0.05)
	var up := func(x: float, y: float) -> Vector2: return base + Vector2(x * h, -y * h)
	match f:
		"owl":                                            # sitting, wings folded: egg body, head, ear tufts
			_ellipse(ci, up.call(0, 0.32), Vector2(0.2, 0.32) * h, GOLD)
			_ellipse(ci, up.call(0, 0.74), Vector2(0.17, 0.15) * h, GOLD)
			ci.draw_colored_polygon(PackedVector2Array([up.call(-0.15, 0.82), up.call(-0.1, 0.98), up.call(-0.05, 0.84)]), GOLD)
			ci.draw_colored_polygon(PackedVector2Array([up.call(0.15, 0.82), up.call(0.1, 0.98), up.call(0.05, 0.84)]), GOLD)
			ci.draw_circle(up.call(-0.065, 0.75), h * 0.045, GOLD_DARK)
			ci.draw_circle(up.call(0.065, 0.75), h * 0.045, GOLD_DARK)
			ci.draw_line(up.call(-0.12, 0.45), up.call(-0.1, 0.12), GOLD_DARK, lw)
			ci.draw_line(up.call(0.12, 0.45), up.call(0.1, 0.12), GOLD_DARK, lw)
		"bird":                                           # flying, wings spread wide, on a stem
			ci.draw_line(up.call(0, 0), up.call(0, 0.5), GOLD, lw * 1.4)
			_ellipse(ci, up.call(0, 0.6), Vector2(0.16, 0.08) * h, GOLD)
			ci.draw_colored_polygon(PackedVector2Array([up.call(-0.04, 0.62), up.call(-0.55, 0.95), up.call(-0.3, 0.6)]), GOLD)
			ci.draw_colored_polygon(PackedVector2Array([up.call(0.04, 0.62), up.call(0.55, 0.95), up.call(0.3, 0.6)]), GOLD)
			ci.draw_colored_polygon(PackedVector2Array([up.call(0.14, 0.62), up.call(0.26, 0.7), up.call(0.22, 0.58)]), GOLD)
		"carousel":                                       # a canopy on a pole, little horses round it
			ci.draw_line(up.call(0, 0), up.call(0, 0.8), GOLD, lw * 1.4)
			ci.draw_colored_polygon(PackedVector2Array([up.call(-0.42, 0.72), up.call(0, 0.98), up.call(0.42, 0.72)]), GOLD)
			ci.draw_rect(Rect2(up.call(-0.42, 0.72), Vector2(0.84, 0.06) * h), GOLD_DARK)
			for x in [-0.3, 0.0, 0.3]:
				ci.draw_line(up.call(x, 0.7), up.call(x, 0.25), GOLD, lw)
				_horse(ci, up.call(x, 0.32), h * 0.16)
		"boat":                                           # a hull and a mast with a square sail over waves
			var wv := PackedVector2Array()
			for k in 9:
				wv.append(up.call(-0.5 + k * 0.125, 0.05 + (0.05 if k % 2 == 0 else 0.0)))
			ci.draw_polyline(wv, WAVE, lw * 1.6)
			ci.draw_colored_polygon(PackedVector2Array([up.call(-0.42, 0.28), up.call(0.42, 0.28), up.call(0.3, 0.1), up.call(-0.3, 0.1)]), GOLD)
			ci.draw_line(up.call(0, 0.28), up.call(0, 0.95), GOLD_DARK, lw)
			ci.draw_rect(Rect2(up.call(-0.24, 0.85), Vector2(0.48, 0.48) * h), Color("#E8DFC6"))
		"mill":                                           # a tower and four thin lattice arms in an X, no sail
			ci.draw_colored_polygon(PackedVector2Array([up.call(-0.18, 0), up.call(0.18, 0), up.call(0.11, 0.6), up.call(-0.11, 0.6)]), GOLD)
			var hub: Vector2 = up.call(0, 0.62)
			for k in 4:
				var a := PI * 0.25 + k * PI * 0.5
				var tip := hub + Vector2(cos(a), sin(a)) * h * 0.42
				ci.draw_line(hub, tip, GOLD_DARK, lw * 1.2)
				var side := Vector2(cos(a + PI * 0.5), sin(a + PI * 0.5)) * h * 0.06
				ci.draw_line(hub.lerp(tip, 0.35) + side, tip + side, GOLD, lw * 0.8)
			ci.draw_circle(hub, h * 0.05, GOLD_DARK)
		"drummer":                                        # a little soldier with a drum and two sticks
			ci.draw_rect(Rect2(up.call(-0.08, 0.35), Vector2(0.16, 0.35) * h), GOLD)
			ci.draw_circle(up.call(0, 0.8), h * 0.1, GOLD)
			ci.draw_rect(Rect2(up.call(-0.07, 0.98), Vector2(0.14, 0.1) * h), GOLD_DARK)
			ci.draw_line(up.call(-0.05, 0.35), up.call(-0.05, 0.0), GOLD, lw * 1.4)
			ci.draw_line(up.call(0.05, 0.35), up.call(0.05, 0.0), GOLD, lw * 1.4)
			ci.draw_rect(Rect2(up.call(-0.2, 0.42), Vector2(0.4, 0.2) * h), Color("#B84A3A"))
			ci.draw_line(up.call(-0.2, 0.42), up.call(0.2, 0.22), GOLD, lw)
			ci.draw_line(up.call(-0.2, 0.22), up.call(0.2, 0.42), GOLD, lw)
			ci.draw_line(up.call(-0.12, 0.58), up.call(-0.3, 0.75), GOLD_DARK, lw)
			ci.draw_line(up.call(0.12, 0.58), up.call(0.3, 0.75), GOLD_DARK, lw)
		"house":                                          # a little house with a clock face in the gable (LL-3)
			ci.draw_rect(Rect2(up.call(-0.32, 0.5), Vector2(0.64, 0.5) * h), GOLD)
			ci.draw_colored_polygon(PackedVector2Array([up.call(-0.4, 0.5), up.call(0, 0.95), up.call(0.4, 0.5)]), GOLD)
			ci.draw_rect(Rect2(up.call(-0.08, 0.28), Vector2(0.16, 0.28) * h), GOLD_DARK)
			ci.draw_circle(up.call(0, 0.66), h * 0.13, Color("#F0E6C8"))
			ci.draw_arc(up.call(0, 0.66), h * 0.13, 0, TAU, 20, GOLD_DARK, lw)
			ci.draw_line(up.call(0, 0.66), up.call(0, 0.75), GOLD_DARK, lw)
			ci.draw_line(up.call(0, 0.66), up.call(0.07, 0.66), GOLD_DARK, lw)


static func _ellipse(ci: CanvasItem, c: Vector2, rr: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 20:
		var a := TAU * k / 20.0
		pts.append(c + Vector2(cos(a) * rr.x, sin(a) * rr.y))
	ci.draw_colored_polygon(pts, col)


static func _horse(ci: CanvasItem, c: Vector2, s: float) -> void:
	_ellipse(ci, c, Vector2(s * 0.9, s * 0.45), GOLD)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s * 0.6, -s * 0.2), c + Vector2(s * 1.1, -s * 0.9),
		c + Vector2(s * 1.3, -s * 0.6), c + Vector2(s * 0.9, -s * 0.05)]), GOLD)
	ci.draw_line(c + Vector2(-s * 0.5, s * 0.3), c + Vector2(-s * 0.6, s * 0.9), GOLD, maxf(1.0, s * 0.2))
	ci.draw_line(c + Vector2(s * 0.5, s * 0.3), c + Vector2(s * 0.6, s * 0.9), GOLD, maxf(1.0, s * 0.2))
